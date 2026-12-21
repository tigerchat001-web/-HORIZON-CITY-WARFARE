# Production GLB and catalogue-thumbnail audit

**Audit basis:** recursive Git tree of `feature/11-city-production-world`, checked 2026-12-22.

## Current repository evidence

| Requirement | Verified files | Status |
|---|---:|---|
| Candidate source glTF files | 21 | STAGING ONLY |
| Production/converted GLB files | 0 | BLOCKED |
| Image files in candidate folders | 94 | TEXTURES ONLY; not catalogue thumbnails |
| Exact-model preview PNG files (`*_preview.png`) | 0 | BLOCKED |
| Reviewed catalogue model-to-thumbnail assignments | 0 | BLOCKED |

The 21 glTF files are unreviewed Poly Haven search candidates. The previous harvester accepted the first search result with a downloadable glTF without checking whether its name matched the requested asset class. The completed run log proves the resulting mismatches: for example, a helicopter query returned a military crate, a hospital query returned a medical box, and a school query returned a school desk. These are not valid building/vehicle models and must not be assigned to the catalogue.

The harvester has now been changed to fail closed on semantic name/slug matching, quarantine legacy mismatches, and avoid converting rejected candidates. The Blender converter now requires mesh geometry, exports GLB, and renders a review PNG from the same imported model. These changes are committed to the feature branch; the new GitHub Actions run must complete before their execution is verified.

## Road and transport surface coverage

Roads are part of the production model audit, not exempt scenery. The Godot native model factory now contains separate multi-part meshes for:
- Local asphalt road (kerbs, pedestrian strips and lane markings)
- Avenue (median, sidewalks and street lights)
- Highway (shoulders, barriers and lane dashes)
- Dirt/rural road (earth bed, wheel ruts and stones)
- Mountain pass (retaining walls and safety rails)
- Snow road (packed snow, snow banks and route markers)
- Industrial road (heavy-duty slab, drains and safety kerbs)
- Coastal road (seawall, walkway and posts)
- Bridge (deck, girders, piers and rails)
- Airport runway (edge lines and centerline)
- Railway (ballast, sleepers, dual rails and signal)

The native 11-city world seeds biome-specific road styles in all 10 non-player cities; New Horizon uses the local asphalt road. The native construction menu exposes the road variants and runway. The WebView game now renders every existing road tile with asphalt, kerbs, shoulders, lane paint, drainage and junction crosswalks; railway tiles include ballast, sleepers, dual rails and a signal. This applies to the road/rail tiles in the existing city maps, not only newly built roads.

These are native procedural road meshes, so they are not counted as downloaded third-party GLB assets. They still require Godot headless geometry checks, WebView/Android runtime visual checks, and confirmation that every seeded road instance renders in all eleven cities before acceptance.

## Release gate

Do not mark the asset requirement complete until every catalogue building/vehicle type has:
1. A dedicated GLB with valid structure, mesh geometry, and a unique geometry/content hash.
2. A recorded source and licence/attribution.
3. A thumbnail rendered from that exact GLB, not a generic illustration or a different model.
4. A manifest entry linking catalogue key, model path, SHA-256, thumbnail path, and licence.
5. Successful Godot import plus visual review confirming the model actually depicts the requested building or vehicle.

Helicopters, aircraft, ships, factories, ports, military installations, and all other catalogue types require their own suitable assets. A related prop (crate, desk, box, lamp, or crane) is not an acceptable substitute for the complete requested model.

**Conclusion: production asset gate remains BLOCKED. The 21 staged glTFs are not counted as delivered models; the 94 image files are not counted as thumbnails.**
