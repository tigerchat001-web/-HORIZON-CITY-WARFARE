# External 3D asset acquisition gate

## Primary source: Poly Haven

The official Poly Haven Public API README and Terms of Service state that its 3D assets are CC0 1.0, including commercial use, and that attribution is not required for downloaded/self-hosted assets. The API itself requires a project-identifying User-Agent. If the live API is called from a shipped product, a visible Poly Haven credit is required; this project downloads and self-hosts assets and does not call the API at runtime.

- API documentation/source: https://github.com/Poly-Haven/Public-API
- Terms: https://github.com/Poly-Haven/Public-API/blob/master/ToS.md
- Models: https://polyhaven.com/models

## Candidate workflow

Run **Harvest Poly Haven GLB candidates** from GitHub Actions on the feature branch. It searches the official model catalogue for 21 building/vehicle classes, selects available glTF files, downloads file dependencies, checks file sizes and glTF JSON, computes SHA-256 hashes, and records source metadata and author details.

The harvested files remain in \`godot/assets/polyhaven_candidates/\`. They are NOT automatically assigned to production catalogue slots: a semantic search result might be a small prop rather than a complete building.

## Mandatory production approval

For each candidate:
1. Inspect the actual geometry and confirm the subject matches the intended building/vehicle.
2. Import it in Godot 4.8 and check materials, scale, orientation, collision and Android performance.
3. Render the catalogue thumbnail from that exact imported model in Godot. Never use a generic/stock image as a substitute.
4. Record SHA-256, source URL, CC0 license and author metadata in the final manifest.
5. Reject duplicate geometry/content where distinct models are required.
6. Only after review, move the approved model and its rendered thumbnail into production catalogue paths.

Poly Haven may have no suitable glTF for a target class. Such gaps remain unassigned and must be sourced individually from providers whose per-asset license explicitly permits commercial game use, or authored as bespoke models.
