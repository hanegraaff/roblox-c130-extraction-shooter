# P39 — Darken the protected lobby in the C-130 view

**Milestone** v1.1 · **Dependencies** P31, P36, P37 · **Requirements** R06, R22, R24, R35. [Roadmap](../roadmap.md#path-to-version-11-release)

The waiting lobby at the edge of the battlefield should read as a dark structure when the operator pans toward it. Keep the exterior silhouette recognizable and exposed Ground targets brighter than the scenery.

## Work and acceptance

1. **A1 · Establish a reference.** From repeatable orbital positions that show the lobby, capture both weapon zooms. Identify which visible lobby surfaces, lights or art cause the brightness. Use the [Sandbreak comparison](31-bunker-thermal-contrast.md) as a measurement example and tune the lobby against its actual surroundings.
2. **A2 · Apply and measure a local treatment.** Scope the correction to the lobby in the operator’s thermal view. Handle parts and materials that arrive after the view activates. At the same poses and zooms, compare before/after grayscale values on the bright lobby surfaces, nearby scenery and an exposed battlefield target. Review silhouette, openings and white-target readability. Verify native cover occlusion and protected lobby occupants.
3. **A3 · Verify isolation and cleanup.** Use two actual Studio clients to compare the operator’s dark exterior with the normal lobby interior, including the settled bust and red pedestal. Exercise role switch and replay. Add client regression coverage for restoration and late loading. Verify the server retains lobby protection and original physical properties.

Run the [project checks](../docs/testing.md). Record the selected lobby material treatment, poses, samples and side-by-side images in the asset guide and completion record.

## Completion record

### 2026-11-29 · Candidate and verification

The protected lobby uses an operator-local brightness multiplier of `0.85` over the world tint of `0.45`. The client reuses 17 original legacy color maps with tintable surfaces, tints authored surfaces directly, and mutes the lobby light and deploy sign while the thermal view owns them. The first `0.55` tuning pass nearly merged the hall wall with the dark backdrop. The selected value restores separation while removing the glare. [Lobby asset guide](../assets/blender/lobby-interior/README.md#operator-thermal-materials)

| Criterion | Observed result |
| --- | --- |
| A1 · Reference | Compared the baseline `1b52028` and the candidate at 30° GAU-23 and 40° M102 in Studio Operator preview. The southeast eye was `(216, 140, 288)` with focus `(360, 0, 66)`. The lobby's baked masonry and ceiling maps produced the bright wall and roof in the reference. The northeast eye was `(216, 140, −288)` with focus `(360, 0, −66)`, using the candidate with its lobby scope disabled locally as a supplemental control. [Southeast comparison](../docs/evidence/p39/thermal-southeast.jpg) · [Northeast comparison](../docs/evidence/p39/thermal-northeast.jpg) |
| A2 · Local treatment and cover | At both southeast zooms, median 8-bit grayscale fell from 189 to 73 on the main roof and 173 to 61 on the wall. The exposed white target stayed at 236 and the nearby terrain moved from 77 to 78. The hall and wings kept distinct outlines. The native exterior ray into the hall hit `LobbyMainSouthWall`, the hall-to-theater ray passed through the doorway, and the server rejected a lobby aim endpoint. The operator's white Ground highlight used native `Occluded` depth mode. [Sample rectangles and settings](../docs/evidence/p39/rendered-comparison.json) · [Native report](../docs/evidence/p39/native-two-client.json) |
| A3 · Isolation and cleanup | Two actual Studio clients verified both weapon FOVs and compared the local materials, bust key light, red pedestal and sign. The server kept the original artwork and physical properties and preserved the protected occupants. The clients restored the normal lobby at round end, then exchanged roles on replay. The same-client rendered comparison after leaving Operator preview shows the settled bust, red pedestal and theater doorway. Two native smoke cases cover current and late lobby components, restoration and resource cleanup. [Lobby before and after](../docs/evidence/p39/lobby-interior.jpg) · [Client regression cases](../tests/studio/specs-client/ThermalCosmetics.spec.luau) |

The independent tester ran `StudioTestService:ExecuteMultiplayerTestAsync(2, { kind = "P39" })` on Studio `0.748.0.7481526`, with the local `tests.rbxlx` document synced to `PlayersVsC130Tests` on port 34872. The three P39 cases, 224 server smoke cases and 30 smoke cases per client passed with zero failures or skips. The tester matched seven synced script fingerprints and the 17-entry palette to the tested source, reproduced all 56 grayscale values, and reviewed the rendered comparisons. A disposable second two-client run captured the dark exterior and exposed Ground avatar on the operator's client while the Ground client's inspection camera showed the full-color lobby and protected operator avatar in the same active round. The technical writer checked the player, architecture, client, asset and testing guides. [Studio procedure](../docs/testing.md#verify-lobby-thermal-contrast) · [Two-client views](../docs/evidence/p39/two-client-views.jpg) · [Visual run record](../docs/evidence/p39/two-client-visual.json)

`python3 scripts/verify.py` passed on macOS 27.2.1 arm64. It ran 100 unit, 110 integration, 27 tooling and 82 asset regression tests, seven P16 audits, strict analysis, format, lint and deliberate rejection probes. Both built places reconstructed the 2,432 lobby meshes and their 17 palette bindings. The artifact inspector checked 14,739 release and 14,838 test transforms and verified that the 83-script release build excludes test content.

| Build | SHA-256 |
| --- | --- |
| `build/game.rbxlx` | `b8e1d7abe3c2d108360f18619364945ae691635533ca0a39bd8e22581cc767d9` |
| `build/tests.rbxlx` | `16855c1d01082678960dc7082c45f2c6688ba250fae15689d3107824a9b50370` |

The tested local commit `1b35dab96c5d7c9c9349ca79a052994b10c2eff5` and GitHub commit `298f23ac635bc91c7a15d9d1ae1ba8335355db23` share source tree `d3bedc313f7018ee4f0048a86bcbdceaad85534b`. The matched solo comparisons used the same tint and assets before a type-narrowing refactor of the light and sign property setter. The two-client captures used the final runtime source. Later changes add documentation and evidence. [GitHub candidate](https://github.com/hanegraaff/roblox-c130-extraction-shooter/commit/298f23ac635bc91c7a15d9d1ae1ba8335355db23)

The implementation and evidence are available for review. [Pull request #102](https://github.com/hanegraaff/roblox-c130-extraction-shooter/pull/102)
