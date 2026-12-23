# Production GLB and catalogue-thumbnail audit

**Audit basis:** recursive Git tree of `feature/11-city-production-world`, checked 2026-12-22.

## Historical baseline before production downloads

The snapshot below records the earlier state before the production models in `godot/assets/production_models/` were added. The current result and remaining gaps appear in the final update at the end of this file.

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


## Matokeo ya sasa — 2026-12-23

**Hali:** faili za asset na thumbnail zimepita ukaguzi wa production model; utekelezaji ndani ya gameplay bado haujakamilika. Baseline ya awali hapo juu ni historia, si hali ya sasa.

| Ukaguzi | Matokeo |
|---|---|
| GLB halisi zenye geometry | 39/39; 39 SHA-256 tofauti, jumla ya 106,310,028 bytes (~101.39 MiB) |
| Uhalali wa GLB na geometry | 39/39 zinafunguka na kuwa na mesh/primitive, vertices na triangles; hakuna faili tupu |
| Godot import/smoke test | PASS: 39/39 zilipakiwa kama `PackedScene` zenye mesh surfaces katika Godot 4.7.2 |
| Thumbnails zinazolingana | 39/39 PNG za 512×512 zilitolewa kutoka GLB husika; contact sheets za civic, industry, transport na military zilikaguliwa |
| Leseni | Catalog imeweka CC0 1.0/public-domain CC0 na ushahidi wa chanzo kwa kila modeli; leseni inaruhusu commercial game use |
| Building catalog smoke test | PASS: aina 92 zina signatures tofauti za multi-part geometry |
| Regional world smoke test | PASS: state ya miji 11, construction, recruitment, trade/economy, research na save/load |

Orodha ya majina, source/download URLs, leseni, ukubwa, hash, geometry, njia za GLB na thumbnail ziko kwenye [`catalog.json`](assets/production_models/catalog.json) na [`ASSET_SOURCES.md`](assets/production_models/ASSET_SOURCES.md). Seti ina role 21 za msingi na nyongeza 18 za maombi ya mtumiaji, ikiwemo road, curved railway, waterfall, locomotive, freight car, tanker, ships/port props na military models.

### Mambo yanayozuia tamko la kukamilika kwa game nzima

- Hakuna artillery model iliyothibitishwa; Air Base kamili haipo (hangar pekee), na Naval Base kamili haipo (pier na meli ni assets tofauti).
- Assets hizi bado hazijaunganishwa kwenye gameplay (`runtime_integrated: false`). Barabara na reli nyingi za world zinaendelea kuwa procedural; GLB za road segment na curved rail ni nyongeza, si mbadala wa kila tile.
- Soldier ina takriban 400,000 triangles; inahitaji LOD/optimization kabla ya matumizi mengi kwenye Android.
- Editor import command ilirudi exit code 0 na modeli 39 zili-import, lakini log pia ina parse error kwenye `godot/scripts/world.gd:98` (`displayed` type inference) na texture iliyokosekana kwenye legacy Poly Haven candidate `modular_factory_facade`. Smoke tests maalum za GLB na tests mbili za project zilipita; parse error na legacy texture warning hazikusababishwa na mabadiliko ya asset hizi.

**Hitimisho la sasa:** `39/39` GLB na thumbnails zimehakikiwa na Godot smoke tests zimepita. Asset deliverable ipo tayari kwa kuunganishwa, lakini usiweke alama kuwa kila asset ya game nzima imekamilika mpaka gaps, runtime integration, Soldier optimization na project parse error zishughulikiwe.
