import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yorungez/app/app.dart';
import 'package:yorungez/app/providers.dart';
import 'package:yorungez/catalogue/data/catalogue_repository.dart';
import 'package:yorungez/sky/data/device_location.dart';
import 'package:yorungez/sky/data/mobile_services.dart';
import 'package:yorungez/sky/presentation/sky_screen.dart';

class _PendingDeviceLocation implements DeviceLocationSource {
  final permission = Completer<bool>();
  final fix = Completer<Position>();
  final requests = <bool>[];

  @override
  Future<bool> permitted({required bool request}) {
    requests.add(request);
    return permission.future;
  }

  @override
  Future<Position?> recent() async => null;

  @override
  Future<Position> current() => fix.future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Catalogue catalogue;
  setUpAll(() async => catalogue = await CatalogueRepository().load());
  test('only notice version and audio preference are persisted', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = MobilePreferences();
    expect(await prefs.onboardingComplete(), isFalse);
    await prefs.completeOnboarding();
    await prefs.setMusic(false);
    expect(await prefs.musicEnabled(), isFalse);
    expect((await SharedPreferences.getInstance()).getKeys(), {
      'sky.privacyNoticeVersion',
      'sky.musicEnabled',
    });
  });
  for (final outcome in ['fix', 'denied', 'timeout']) {
    testWidgets(
      'returning sky resolves startup GPS before showing location choices ($outcome)',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'sky.privacyNoticeVersion': 1,
          'sky.musicEnabled': false,
        });
        const poseChannel = MethodChannel('yorungez/pose');
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          poseChannel,
          (_) async => null,
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            poseChannel,
            null,
          ),
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        final location = _PendingDeviceLocation();
        final container = ProviderContainer(
          overrides: [
            catalogueProvider.overrideWith((ref) async => catalogue),
            deviceLocationProvider.overrideWithValue(location),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const YorungezApp(),
          ),
        );
        await tester.pump();
        final chooser = find.text('Choose a location for your sky');
        final progress = find.byType(CircularProgressIndicator);
        expect(location.requests, [false]);
        expect(chooser, findsNothing);
        expect(progress, findsOneWidget);

        location.permission.complete(outcome != 'denied');
        await tester.pump();
        if (outcome != 'denied') {
          expect(chooser, findsNothing);
          expect(progress, findsOneWidget);
        }

        if (outcome == 'fix') {
          location.fix.complete(
            Position(
              latitude: 41.0082,
              longitude: 28.9784,
              timestamp: DateTime.now(),
              accuracy: 10,
              altitude: 0,
              altitudeAccuracy: 10,
              heading: 0,
              headingAccuracy: 0,
              speed: 0,
              speedAccuracy: 0,
            ),
          );
          await tester.pump();
          for (
            var i = 0;
            i < 30 && container.read(skyFrameProvider) == null;
            i++
          ) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 100)),
            );
            await tester.pump();
          }
          expect(container.read(skyFrameProvider)?.observer.device, isTrue);
          expect(chooser, findsNothing);
        } else {
          if (outcome == 'timeout') {
            location.fix.completeError(TimeoutException('Test GPS timeout'));
          }
          await tester.pump();
          expect(chooser, findsOneWidget);
          expect(find.text('Enter coordinates'), findsOneWidget);
          expect(progress, findsNothing);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );
  }
  testWidgets(
    'sky keeps the screen awake only while active and releases it on exit',
    (tester) async {
      SharedPreferences.setMockInitialValues({'sky.musicEnabled': false});
      const channel = MethodChannel('yorungez/screen');
      final calls = <bool>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call.arguments as bool);
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final container = ProviderContainer(
        overrides: [catalogueProvider.overrideWith((ref) async => catalogue)],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const YorungezApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(calls.last, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pumpAndSettle();
      expect(calls.last, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(calls.last, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      expect(calls, [true, false, true, false]);
      container.dispose();
    },
  );
  for (final entry in [
    ('en', const Size(844, 390)),
    ('tr', const Size(320, 640)),
  ]) {
    testWidgets(
      'first launch is sky/privacy, optional permission flow at ${entry.$1} large text',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = entry.$2;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final container = ProviderContainer(
          overrides: [catalogueProvider.overrideWith((ref) async => catalogue)],
        );
        container.read(localeProvider.notifier).select(entry.$1);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: const YorungezApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SkyScreen), findsOneWidget);
        expect(
          find.text(
            entry.$1 == 'en' ? 'Before we explore' : 'Keşfe başlamadan',
          ),
          findsOneWidget,
        );
        final next = find.text(entry.$1 == 'en' ? 'Continue' : 'Devam et');
        await tester.ensureVisible(next);
        await tester.tap(next);
        await tester.pumpAndSettle();
        expect(
          find.text(
            entry.$1 == 'en'
                ? 'Choose how to explore'
                : 'Nasıl keşfedeceğini seç',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        container.dispose();
      },
    );
  }
}
