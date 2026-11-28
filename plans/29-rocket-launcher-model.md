# P29 — Rocket launcher model in play

**Depends on** P25 and rocket launcher reference art. **Requirements** R27. [Roadmap](../roadmap.md#public-mvp-launch) · [Requirements](../requirements.md)

The same original launcher is recognizable on the ground and in a player’s hands.

## Work

- Use the approved [depot launcher references](../src/images/rocket-launcher/). Match the muted sand, graphite and teal exterior. Use the carried view to judge the prop's size against a Roblox avatar. Save one editable master at `assets/blender/rocket-launcher/rocket-launcher.blend`. Create pickup and equipped presentations from it with an avatar-sized grip and a consistent visual firing point.
- Use LauncherRuntime and LauncherGeometry for placement, equipping and transfer. Each of the four existing sites keeps its own identity, ready time and drop/recovery behavior. Register the export, materials and managed source in the manifest.

## Acceptance

The owner’s 2026-11-28 direction moves the multi-client portions of A2 and A3 to the final MVP test. Record those results against the final candidate. The separate desktop and phone fit review in A1 remains pending.

1. **A1 · Asset and fit.** Verify a clean build and inspect all four pickup placements. Check grip, clipping, floor contact, scale and muzzle effect alignment from desktop and phone views.
2. **A2 · Transfer and fire.** Use three Studio clients to pick up, aim, fire, hand off while cooling, lose a carrier and recover a launcher. Check the visible held/dropped state on both Ground clients, one owner, the correct firing origin and independent readiness.
3. **A3 · Replay.** Check that each site resets with one loaded launcher and that old held models and effects disappear.

Run the applicable [project checks](../docs/testing.md) and record the source revision, environment and observed results for each criterion.

## Documentation

Document the shared master, the two presentations and how to check fit and attachments.

## Completion record

### 2026-11-28 · Candidate and verification

The four map launchers share one original sealed depot model. `LauncherGeometry` clones the native template for a floor-fitted pickup or a welded Tool with a lower hand grip. The muzzle and launch sound use the modeled nose when the short visual path clears cover. The authoritative rocket sweep still starts at the validated character head and uses the existing aim, hit and damage rules. The candidate is available in draft for local testing. [Blender master and export recipe](../assets/blender/rocket-launcher/README.md) · [PR #89](https://github.com/hanegraaff/roblox-c130-extraction-shooter/pull/89)

| Criterion | Verification and observed result |
| --- | --- |
| A1 · Asset and fit | Three `DepotLauncherPackageTests` cases passed. Blender 5.3.0 reopened the master and reimported all 126 visual meshes and ten materials. The audit measured a maximum bounds difference of 0.000000060 studs, outward faces and zero external dependencies. A disposable re-export reproduced the GLB, native model and audit byte for byte. The clean Rojo builds contain the model and all three placement frames. The four native floor contacts, equipped grip and clipping, and rendered desktop and phone fit remain open. |
| A2 · Transfer and fire | The independent tester reviewed the validated head-origin sweep and passed all 102 host integration cases. Source review found that the cosmetic convergence segment could cross offset cover. The correction tests that path with a bounded spherecast after accepted fire and falls back to the head origin if blocked. The tester confirmed the source correction. The native `Launcher.spec.luau` regression and the `P29-depot-launcher` three-client cases for muzzle alignment, held and dropped replicas, cooldown handoff, and recovery after a carrier's death remain open. |
| A3 · Replay | The host verifier confirmed test isolation and checked the release and test assets. The `P29-depot-launcher` replay case exercises one loaded launcher at each original site and removal of prior held models and effects. Actual replay and cleanup remain open. |

The independent tester checked the asset package, the standalone unit and integration suites, the Blender reimport and the cover-path correction. The technical writer reviewed the player guide, source and export instructions, and three-client test procedure against the candidate. [Player guide](../README.md) · [Studio procedure](../docs/testing.md#verify-the-depot-launcher-model)

The local candidate `22386998e2491b0351ff78e0bd95ce8d673a3077` and GitHub candidate `25de54f3fa0028c8f5936a318d15843df77175d4` share tree `b81078bcab24616e985b324fbe6554d72006ea31`. A clean checkout on macOS 27.2.1 arm64 ran `python3 scripts/setup.py` and `python3 scripts/prepare_release.py`. Its full `python3 scripts/verify.py` passed 97 unit, 102 integration, 27 tooling and 78 asset tests, along with pinned-tool, formatting, lint, strict types, expected rejection, geometry reconstruction and test-isolation gates. The artifact inspector checked 14,601 release and 14,688 test transforms. The release contains 78 runtime scripts. [Candidate GitHub Verify](https://github.com/hanegraaff/roblox-c130-extraction-shooter/actions/runs/46145994332)

| Artifact | SHA-256 |
| --- | --- |
| `build/game.rbxlx` | `543057dedc1bc670d345d568e76aa7da730a4e42f4a855112ccd12f5a6cb29f6` |
| `build/tests.rbxlx` | `24720a262a7349f3a110c602d785eae92b50a0579250e3af8cef8c82a9f0b00e` |

For Studio 0.748.0.7481526, MCP reported only the published `C130 P17 Import` place in Edit. The native local file picker stopped responding during the attempt to open `build/tests.rbxlx`. The separate local test document remained unavailable, so the Studio smoke report, three-client result and rendered desktop and phone checks are pending. Resume with the local file in Edit and run the six-case `P29` scenario with three actual clients plus the rendered review. [Studio procedure](../docs/testing.md#verify-the-depot-launcher-model)

### 2026-11-28 · Pickup floor fit correction

The owner reported poor ground rendering while the carried model worked. Studio showed that the original `GroundContact` frame placed the authored body below the surface even though the marker itself appeared 0.012 studs above it. The corrected Blender marker points into the body from its resting side. Regeneration changed the native attachment and retained the visual geometry and held grip. The host package test checks the marker axis. The native harness checks the bottom of the art bounds against the supporting plane at all four sites.

In a one-client local `game.rbxlx` Play session, the production `LauncherGeometry` loaded the corrected Rojo-built template as a temporary fixture. At Radar, Hangar, Depot and Seedship, the visible bottom moved from 1.111 studs below the floor to 0.012 studs above it. The teal plate rose to about 1.095 studs above the floor, and the gameplay pivot stayed at the original site. A desktop client capture showed the corrected Radar pickup. The session returned to Edit. The three-client scenario and phone review remain open. [Studio procedure](../docs/testing.md#verify-the-depot-launcher-model)

`python3 scripts/verify.py` passed on the corrected source tree `4e6c003dff2d43500b4f19c9fcaeb740aa4c79e7`, with 97 unit, 102 integration, 27 tooling and 78 asset tests. Blender 5.3.0 reopened and reimported all 126 meshes. The rebuilt `build/tests.rbxlx` has SHA-256 `3d574a35374e6586a1a4678789b17c33a7c79fcbdf9a7e61e54202bb9d4ba9fa`. The rebuilt `build/game.rbxlx` has SHA-256 `6245a043dcde6d3da3f26efd478b016b9fd1625bc4f123439cffa5b0ff51f334`.

### 2026-11-28 · Final MVP test deferral

The owner directed that multi-client testing happen during the final MVP test. Carry the three-client pickup, aim/fire, held and dropped replication, cooldown handoff, carrier loss/recovery and replay/cleanup cases into that session. Run the existing P29 scenario against the final candidate and record the source, client count and results here.

PR #89 merged the implementation into main at `896902594c5a483eb41e79e2d942fc2fc51a6d53`. The historical automated and one-client floor-fit results above remain the available evidence. The multi-client cases await the final MVP test. Desktop and phone grip, clipping, scale and muzzle presentation review also remains pending.

### 2026-11-28 · Integrated candidate retests

The owner requested closure of the remaining launcher checks before the listing preview. The three-client baseline on integrated source `7c874b95be5eeb59368df71ff0e7e82c5465e06e` stopped after two passing cases. A diagnostic run measured an unobstructed 4.881-stud head-to-muzzle offset, outside the previous four-stud visual limit. The projectile appeared at the head. The correction admits offsets of up to six studs and keeps the validated head-origin sweep and both solid-cover checks. The native regression covers a clear 4.9-stud offset, blocked paths and the distant fallback. [Baseline report](../docs/evidence/p29/native-original.json) · [Muzzle diagnostic](../docs/evidence/p29/muzzle-diagnostic.json)

The next run on `14e0056f0c01ed8a087e68e870c132e511c98e77` passed all six `P29-depot-launcher` cases with three Studio clients and two completed rounds. The rocket appeared at the measured muzzle, hit the aircraft and reduced shared health from 2,000 to 1,850. Rendered review still found the Depot pickup partly buried in visible cobblestone in both views. The Terrain ray hits were flat at Y = 0, which explains why the numerical fit check passed. [Muzzle-fix report](../docs/evidence/p29/native-muzzle-fix.json) · [Depot desktop before](../docs/evidence/p29/depot-before-desktop.jpg) · [Depot phone before](../docs/evidence/p29/depot-before-phone.jpg) · [Equipped Radar launcher on phone](../docs/evidence/p29/equipped-radar-phone.jpg)

### 2026-11-28 · Final Studio verification

The Depot anchor moved five studs east to `(162, 3, 198)` on the parking asphalt beside the same crates and stairs. The other three pickup areas retain their existing positions. The authored layout and generated Battlefield anchor agree. The native regression checks the Depot pickup’s center and four corners against level asphalt at deployment and replay. [Terrain inspection](../docs/evidence/p29/depot-terrain-diagnosis.json)

| Criterion | Verification and observed result |
| --- | --- |
| A1 · Asset and fit | Blender 5.3.0 reopened the master and reimported 126 meshes and ten materials with outward normals, matching landmarks and no external dependencies. The native test measured all four initial art gaps at about 0.012 studs. Rendered Ground views covered each pickup and the equipped Radar model on desktop and simulated phone. On the final candidate, the whole Depot prop rested on visible asphalt in both views and the phone showed the touch pickup control. The native grip and muzzle alignment assertions passed. [Blender report](../docs/evidence/p29/blender-reimport.json) · [Depot desktop after](../docs/evidence/p29/depot-after-desktop.jpg) · [Depot phone after](../docs/evidence/p29/depot-after-phone.jpg) · [Visual metadata](../docs/evidence/p29/depot-visual-review.json) |
| A2 · Transfer and fire | Both Ground clients observed 126 visible held parts and agreed on ownership through the drop, cooldown handoff and carrier-death recovery. The real rocket appeared at the muzzle with zero measured origin error. It hit the aircraft once for 150 damage. The launcher kept its reload deadline on handoff, and the other three launchers remained ready. [Native result](../docs/evidence/p29/native-final.json) |
| A3 · Replay | Round 2 restored one loaded model at each of the four authored sites and removed the prior held models and projectiles. The Depot’s complete footprint returned to flat asphalt. [Native result](../docs/evidence/p29/native-final.json) |

`python3 scripts/verify.py` passed on macOS 27.2.1 arm64 with 101 unit, 103 integration, 27 tooling and 81 asset tests. It checked 14,726 release and 14,813 test transforms and verified that the release contains 80 runtime scripts and excludes the test harness. Studio 0.748.0.7481526 ran `ExecuteMultiplayerTestAsync(3, { kind = "P29", reviewSeconds = 18 })` in the local `tests.rbxlx`. All six cases passed with three actual clients, two completed rounds, zero failures and zero skips. Server smoke passed 219 cases and each client passed 24. The review used a 1081 × 653 desktop viewport and a 750 × 381 landscape iPhone 17 Pro simulation.

Tested commit `46bca08c858091ac29263462e4524741e0484ac1` and GitHub source commit `c8df7fbe07a42b9321a69b684f7f3e9f78fb1eb4` share tree `a23d2d8219ff73580990a239e7584ecb15dc7d8b`. The local Rojo server ran on port 34872. When the test document’s Rojo panel could not be raised, the tester applied the exact committed changes to the local test document through Studio MCP, then matched 207 script fingerprints and five anchor transforms against the rebuilt artifact. The technical writer reviewed the architecture and asset guide against the visual muzzle rule. [Studio candidate parity](../docs/evidence/p29/final-artifact-parity.json)

Two follow-up runs on the same candidate passed six cases and two completed rounds with three clients each. Recordings from the desktop carrier and the simulated iPhone carrier show the rocket or its exhaust as reloading starts. The synchronized native position samples established exact muzzle alignment. The local test document returned to Edit after the runs. [Desktop firing frame](../docs/evidence/p29/launcher-firing-desktop.jpg) · [Phone firing frame](../docs/evidence/p29/launcher-firing-phone.jpg) · [Desktop run](../docs/evidence/p29/native-firing-desktop.json) · [Phone run](../docs/evidence/p29/native-firing-phone.json)

The closure fixes and evidence are available for review in [PR #95](https://github.com/hanegraaff/roblox-c130-extraction-shooter/pull/95). The original launcher implementation is already integrated through PR #89.

| Artifact | SHA-256 |
| --- | --- |
| `build/game.rbxlx` | `0615e7decc396e9df4a3a2f33e3302612c7922e6c137b4634d17ff09b9d69bc2` |
| `build/tests.rbxlx` | `fb7e48493d7f5fc2add4fc7f063dadc25e7f56bcb72b493806fc298cee89f5db` |
