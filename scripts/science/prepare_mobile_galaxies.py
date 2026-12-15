"""Prepare the shared offline discovery supplement from pinned OpenNGC inputs."""

import argparse
import csv
import hashlib
import json
from pathlib import Path
import re

from prepare_overlays import coords

ROOT = Path(__file__).resolve().parents[2]
CATALOGUE = ROOT / "data/catalog"
ADDENDUM = {
    "url": "https://raw.githubusercontent.com/mattiaverga/OpenNGC/be3cd6c5498806a2fbb2f7e0452ef802dbb02be0/database_files/addendum.csv",
    "sha256": "c93f983dda6780b76b7b2e9271a856a892627710148a982ee98101a54c642fdd",
}
OBSERVING_SELECTION = """
IC0010 IC0342 IC1101 IC4651 NGC0055 NGC0253 NGC0300 NGC0404 NGC0891
NGC1023 NGC1097 NGC1232 NGC1300 NGC1316 NGC1365 NGC1399 NGC1404 NGC1512
NGC1566 NGC1672 NGC1705 NGC2442 NGC2683 NGC2841 NGC2903 NGC2997 NGC3079
NGC3115 NGC3169 NGC3227 NGC3310 NGC3344 NGC3521 NGC3628 NGC4038 NGC4039
NGC4214 NGC4244 NGC4449 NGC4565 NGC4631 NGC4656 NGC4697 NGC4725 NGC4945
NGC5005 NGC5033 NGC5102 NGC5128 NGC5189 NGC5248 NGC5253 NGC5746 NGC5907
NGC6744 NGC6822 NGC6946 NGC7318A NGC7318B NGC7331 NGC7479 NGC7814
""".split()
NAMED_TYPES = {"G", "GPair", "GGroup", "OCl", "GCl", "Cl+N", "PN", "Neb",
               "HII", "RfN", "SNR", "DrkN", "*Ass"}
# Use the identification in NASA's Hubble Messier catalog for the disputed M102.
MESSIER_CROSS_IDS = {"NGC5866": 102}


def load_records(path, source):
    if hashlib.sha256(path.read_bytes()).hexdigest() != source["sha256"]:
        raise ValueError(f"{path.name} does not match the pinned OpenNGC source")
    with path.open(encoding="utf-8-sig", newline="") as stream:
        return {row["Name"]: row for row in csv.DictReader(stream, delimiter=";")}


def object_id(identifier):
    return f"dso-{identifier.lower().replace(' ', '-')}"


def display_designation(identifier):
    match = re.fullmatch(r"(NGC|IC|Mel|HCG|PGC|UGC|C|B)(\d+)(.*)", identifier)
    if match:
        prefix, number, suffix = match.groups()
        return f"{'Melotte' if prefix == 'Mel' else prefix} {int(number)}{suffix}"
    return identifier


def aliases_for(row):
    aliases = [row["Name"]]
    for key in ("Common names", "Identifiers"):
        aliases.extend(value.strip() for value in row[key].split(",") if value.strip())
    return list(dict.fromkeys(aliases))


def make_object(row):
    identifier = row["Name"]
    designation = display_designation(identifier)
    messier = MESSIER_CROSS_IDS.get(identifier) or int(row["M"] or 0)
    aliases = aliases_for(row)
    if messier:
        aliases.extend((f"M {messier}", f"Messier {messier}"))
    return {
        "id": object_id(identifier),
        "name": f"M{messier}" if messier else designation,
        "designation": designation,
        "aliases": aliases,
        "type": row["Type"],
        "raHoursJ2000": coords(row["RA"]),
        "decDegreesJ2000": coords(row["Dec"]),
        "magnitude": float(row["V-Mag"]) if row["V-Mag"] else None,
        "majorArcminutes": float(row["MajAx"]) if row["MajAx"] else None,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-dir", type=Path, default=ROOT / ".local/expansion")
    source_dir = parser.parse_args().source_dir
    manifest = json.loads((CATALOGUE / "overlays-manifest.json").read_text("utf-8"))
    source = next(row for row in manifest["sources"] if row["url"].endswith("/NGC.csv"))
    ngc = load_records(source_dir / "NGC.csv", source)
    addendum = load_records(source_dir / "addendum.csv", ADDENDUM)
    records = ngc | addendum
    base = json.loads((CATALOGUE / "overlays.json").read_text("utf-8"))["deepSky"]
    base_ids = {row["id"] for row in base}
    selected = set(OBSERVING_SELECTION) | set(MESSIER_CROSS_IDS) | {"M040", "Mel022"}
    selected.update(
        row["Name"] for row in records.values()
        if row["Type"] in NAMED_TYPES and row["Common names"] and row["RA"] and row["Dec"]
    )
    objects = []
    for identifier in sorted(selected):
        if object_id(identifier) in base_ids:
            continue
        record = make_object(records[identifier])
        if identifier in addendum:
            record["sourceUrl"] = ADDENDUM["url"]
        objects.append(record)

    if {row["name"] for row in base + objects if re.fullmatch(r"M\d+", row["name"])} != {
        f"M{i}" for i in range(1, 111)
    }:
        raise ValueError("Shared catalogue must cover all 110 Messier designations")

    aliases_by_id = {
        object_id(identifier): aliases_for(row)
        for identifier, row in sorted(ngc.items()) if object_id(identifier) in base_ids
    }
    payload = {"schemaVersion": 1, "source": source, "addendum": ADDENDUM,
               "aliasesById": aliases_by_id, "deepSky": objects}
    output = CATALOGUE / "mobile-deep-sky.json"
    output.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
                      encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
