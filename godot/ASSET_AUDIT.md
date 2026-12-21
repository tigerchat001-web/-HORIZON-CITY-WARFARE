# Production GLB and catalogue-thumbnail audit

**Audit basis:** complete recursive Git tree of branch `feature/11-city-production-world`, checked 2026-12-22.

## Findings

| Requirement | Verified files | Status |
|---|---:|---|
| GLB models (.glb) | 0 | BLOCKED |
| glTF models (.gltf) | 0 | BLOCKED |
| Catalogue thumbnail images (.png/.jpg/.jpeg/.webp) | 0 | BLOCKED |
| Per-building model-to-thumbnail manifest | 0 | BLOCKED |
| Verified asset licences / attribution records | 0 | BLOCKED |

There are 83 building types in the current Godot geometry smoke-test list. That test verifies multi-part procedural geometry signatures only. It does **not** prove that final GLB assets exist, that assets are visually distinct under review, or that a thumbnail depicts the exact in-game model.

## Release gate

Do not mark the asset requirement complete until every catalogue building has:
1. A dedicated GLB with a unique content hash and valid glTF structure.
2. A recorded source and licence/attribution.
3. A thumbnail rendered from that exact imported GLB, not a generic illustration or a different model.
4. A manifest entry linking catalogue key, model path, SHA-256, thumbnail path, and licence.
5. Successful Godot import plus visual review of the model and its thumbnail.

Helicopters, aircraft, ships, factories, ports, military installations, and all other catalogue types must be represented by their actual dedicated assets; a procedural fallback is not evidence of delivery.

**Conclusion: asset gate remains BLOCKED. No production GLB or thumbnail has been claimed or fabricated in this audit.**
