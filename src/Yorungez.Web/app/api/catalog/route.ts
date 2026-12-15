import snapshot from "../../../public/pwa/catalog.json";
import { createHash } from "node:crypto";
const payload = JSON.stringify(snapshot);
const headers = {
  "Cache-Control": "public, max-age=86400",
  "Content-Type": "application/json",
  ETag: 'W/"' + createHash("sha256").update(payload).digest("hex") + '"',
};

export async function GET(request: Request) {
  if (request.headers.get("If-None-Match") === headers.ETag) return new Response(null, { status: 304, headers });
  // Versioned public assets are verified at build time. A cold identity/API host
  // must never sit on the map's first-frame critical path.
  return new Response(payload, { headers });
}
