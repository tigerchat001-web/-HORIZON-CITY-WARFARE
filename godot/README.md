# Iron Horizon — Godot native 3D module

This is a parallel native-engine foundation for the existing Three.js/WebView game. The existing web build and the 11-city simulation remain intact while gameplay systems are ported and validated in Godot.

## Engine target

The verified stable engine release for this repository's current development date is **Godot 4.8 Stable**. There is no verified Godot 5 stable release to target. Do not label this project Godot 5 or use an unverified engine build.

## Building visual standard

- Each building type has a dedicated procedural model recipe in `scripts/building_factory.gd`.
- Models are composed from multiple named mesh components, not a single box.
- Factories, ports, airports, hospitals, stadiums, utilities, mines, housing and civic buildings have different silhouettes and functional substructures.
- Shared primitive helper functions are only construction tools; they do not make all buildings share one model.
- This module is an initial visual foundation, not a claim that every production asset is already a final artist-authored GLB.

## Run

Open this folder in Godot 4.8 and run `scenes/main.tscn`. The scene displays a 15-type building showcase.

## Next integration gates

1. Port the 11-city regional state and trade simulation without changing its economy rules.
2. Replace temporary procedural components with reviewed, individually authored/licensed GLB assets as they become available.
3. Generate catalogue thumbnails from the exact in-game model scenes and enforce unique model identity in CI.
4. Add Android export templates and run device-level performance/rendering tests before switching the Android app to Godot.


## Native simulation integration status

The native project now initializes all eleven city records from `scripts/regional_world.gd`, renders the city districts in the Godot scene, advances the AI economy on a simulation clock, and includes native route construction, cargo reservation, delivery, and trade-ledger logic. These systems are under parity testing; the legacy JavaScript implementation remains the reference until the native regression suite and gameplay integration are complete.

Run the native simulation regression test with:

```sh
godot --headless --path godot --script res://tests/regional_world_smoke.gd
```

## Production asset audit

See [ASSET_AUDIT.md](ASSET_AUDIT.md). The current repository tree contains no GLB/GLTF model files and no image files for catalogue thumbnails. Procedural Godot meshes are temporary runtime geometry, not substitutes for individually authored and licensed production assets.
