#!/usr/bin/env python3
"""Fetch a small, pinned set of official Kenney CC0 GLBs as review-only candidates.

The game-kit repositories are pinned to immutable commits. Their READMEs explicitly
state that bundled 3D models are CC0; repository MIT licenses cover code, not assets.
No model is auto-approved or assigned to a gameplay catalogue entry.
"""
import hashlib, json, urllib.request
from pathlib import Path

ROOT = Path("godot/assets/polyhaven_candidates")
MANIFEST = ROOT / "candidate_manifest.json"
MAX_BYTES = 8 * 1024 * 1024
SOURCES = [
    {
        "repo": "KenneyNL/Starter-Kit-City-Builder",
        "commit": "4535092b740b378b700efd9df9e27a631815b84a",
        "license_url": "https://github.com/KenneyNL/Starter-Kit-City-Builder/blob/4535092b740b378b700efd9df9e27a631815b84a/README.md",
        "license_evidence": "Pinned upstream README states: Sprites and 3D Models (CC0 licensed); assets included in package are CC0 1.0.",
        "assets": [
            ("parking_garage_kenney", "models/building-garage.glb", "parking garage building"),
            ("small_building_a_kenney", "models/building-small-a.glb", "generic small city building A"),
            ("small_building_b_kenney", "models/building-small-b.glb", "generic small city building B"),
            ("small_building_c_kenney", "models/building-small-c.glb", "generic small city building C"),
            ("small_building_d_kenney", "models/building-small-d.glb", "generic small city building D"),
            ("road_corner_kenney", "models/road-corner.glb", "road corner modular piece"),
            ("road_intersection_kenney", "models/road-intersection.glb", "road intersection modular piece"),
            ("road_split_kenney", "models/road-split.glb", "road split modular piece"),
            ("road_straight_kenney", "models/road-straight.glb", "straight road modular piece"),
            ("road_straight_lights_kenney", "models/road-straight-lightposts.glb", "straight road with light posts"),
        ],
    },
    {
        "repo": "KenneyNL/Starter-Kit-Racing",
        "commit": "2f2e5f2646dda89cb21d4e8539bab60c6e955dc8",
        "license_url": "https://github.com/KenneyNL/Starter-Kit-Racing/blob/2f2e5f2646dda89cb21d4e8539bab60c6e955dc8/README.md",
        "license_evidence": "Pinned upstream README states: 3D Models (CC0 licensed); assets included in package are CC0 1.0.",
        "assets": [
            ("motorcycle_kenney", "models/vehicle-motorcycle.glb", "motorcycle vehicle"),
            ("truck_green_kenney", "models/vehicle-truck-green.glb", "green utility truck"),
            ("truck_purple_kenney", "models/vehicle-truck-purple.glb", "purple utility truck"),
            ("truck_red_kenney", "models/vehicle-truck-red.glb", "red utility truck"),
            ("truck_yellow_kenney", "models/vehicle-truck-yellow.glb", "yellow utility truck"),
        ],
    },
]

def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": "HorizonCityWarfare-CC0-Harvester/1.0"})
    with urllib.request.urlopen(req, timeout=90) as response:
        data = response.read(MAX_BYTES + 1)
    if len(data) > MAX_BYTES:
        raise ValueError("asset exceeds 8 MiB safety limit")
    return data

def main():
    ROOT.mkdir(parents=True, exist_ok=True)
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8")) if MANIFEST.exists() else {"candidates": []}
    candidates = manifest.setdefault("candidates", [])
    known = {x.get("asset_id") for x in candidates}
    downloaded, skipped, errors = [], [], []

    for source in SOURCES:
        for asset_id, source_path, description in source["assets"]:
            if asset_id in known:
                skipped.append(asset_id)
                continue
            url = f"https://raw.githubusercontent.com/{source['repo']}/{source['commit']}/{source_path}"
            try:
                raw = fetch(url)
                if len(raw) < 1024 or raw[:4] != b"glTF":
                    raise ValueError("download is not a valid GLB v2 payload")
                digest = hashlib.sha256(raw).hexdigest()
                folder = ROOT / asset_id
                folder.mkdir(parents=True, exist_ok=True)
                original = folder / "source.glb"
                original.write_bytes(raw)
                item = {
                    "asset_id": asset_id,
                    "name": description,
                    "query": description,
                    "source": "Kenney",
                    "source_repository": source["repo"],
                    "source_commit": source["commit"],
                    "source_file": source_path,
                    "source_url": f"https://github.com/{source['repo']}/blob/{source['commit']}/{source_path}",
                    "license": "CC0-1.0",
                    "license_evidence": source["license_evidence"],
                    "license_evidence_url": source["license_url"],
                    "downloaded_bytes": len(raw),
                    "source_sha256": digest,
                    "source_glb_path": str(original).replace("\\\\", "/"),
                    "review_status": "UNREVIEWED_NOT_ASSIGNED",
                    "glb_status": "DOWNLOADED_SOURCE_GLB_UNREVIEWED",
                    "thumbnail_status": "PENDING_RENDER_FROM_EXACT_MODEL",
                }
                candidates.append(item)
                known.add(asset_id)
                downloaded.append({"asset_id": asset_id, "bytes": len(raw), "sha256": digest})
                print("KENNEY_CC0_DOWNLOADED", asset_id, len(raw), digest)
            except Exception as exc:
                errors.append({"asset_id": asset_id, "error": str(exc)})
                print("KENNEY_DOWNLOAD_ERROR", asset_id, str(exc))

    manifest["sources"] = sorted(set(manifest.get("sources", []) + [
        "Kenney official Godot Starter Kit City Builder (pinned commit; CC0 3D assets)",
        "Kenney official Godot Starter Kit Racing (pinned commit; CC0 3D assets)",
    ]))
    manifest["kenney_last_run"] = {
        "downloaded_count": len(downloaded),
        "skipped_existing_count": len(skipped),
        "error_count": len(errors),
        "downloaded": downloaded,
        "skipped_existing": skipped,
        "errors": errors,
    }
    manifest["candidate_count"] = len(candidates)
    MANIFEST.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\\n", encoding="utf-8")
    print(json.dumps(manifest["kenney_last_run"], indent=2))
    if errors:
        raise SystemExit(1)

if __name__ == "__main__":
    main()
