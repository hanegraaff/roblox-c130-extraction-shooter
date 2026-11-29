# P40 — Qualify the version 1.1 release candidate

**Milestone** v1.1 · **Dependencies** P36–P39 integrated on one revision · **Requirement** R36. [Roadmap](../roadmap.md#path-to-version-11-release)

## Acceptance

1. **A1 · Reconstruct the candidate.** From a clean checkout, run the [full project checks](../docs/testing.md) and rebuild the standard game and test places. Record commit, build hashes, asset manifest revision, preset, test counts and production isolation.
2. **A2 · Play the combined changes.** Run two actual Studio clients on that revision. Start at the minimum, inspect the fully loaded bust and pedestal, have one player press Deploy Now while the other waits, and verify both deploy and reach aircraft arrival. Verify the two health bars, reduced HUD and operator lobby contrast at both zooms. Return to the lobby, swap roles and deploy by timer on replay. Include desktop and phone captures and reference the individual feature records. Resolve candidate regressions and repeat the affected checks.
3. **A3 · Prepare release and rollback.** Summarize player-visible changes and record the candidate, prior restorable production version, compatible asset references, preset and any outstanding live checks. Follow the [release runbook](../docs/release.md) for the selected audience. Publication requires owner authorization for the named experience, place and audience. When authorized, verify a fresh Roblox-client join, deployment, presentation and replay on the published version and record its version ID. Public access also requires [P35 qualification](35-public-launch.md).

## Completion record

### A1 · Reconstruct the candidate

On November 29, 2026, `python3 scripts/setup.py` and `python3 scripts/prepare_release.py` passed from a clean detached checkout of `063fb677654ce84a4b1b711ca7140b751b75573f`, tree `d055079dd8471387387180f4ee2c386d99ade914` on macOS arm64 with Python 3.15.2. The source integrates P36 through P39. The preparation command ran `python3 scripts/verify.py`, rebuilt both mappings and audited the resulting places. It matched all 83 runtime scripts to Git in both builds. The production mapping excluded the development settings, test runners, fixtures and packages. The pinned lint, format and type checks passed. The release inspection rejected its malformed artifact controls as expected.

The host run passed 100 standalone unit cases, 110 standalone service integration cases, 27 Python tooling tests, 82 Python asset tests, 7 P16 audit cases and 3 P17 asset contract checks. The deliberate failing, zero-discovery and invalid-type probes were rejected. The existing files at the standard build paths matched the clean build byte for byte. [Candidate metadata, exact checks and fingerprints](../docs/evidence/p40/candidate.json)

| Artifact | SHA-256 |
| --- | --- |
| `build/game.rbxlx` | `b8e1d7abe3c2d108360f18619364945ae691635533ca0a39bd8e22581cc767d9` |
| `build/tests.rbxlx` | `16855c1d01082678960dc7082c45f2c6688ba250fae15689d3107824a9b50370` |
| `assets/manifest.json`, schema 1 | `5d713c49dd3b16942b45358d8f802c6fee9329e1b5b57a7642ea82f20ce4799f` |

The candidate uses the shipped **Default** preset for offline qualification. Two eligible players start a 120-second lobby clock. Deployment begins a 20-second Scatter, then aircraft arrival starts the 600-second combat clock. The live preset name and revision still need confirmation on the authorized destination. [Default values](../docs/balance.md#what-you-can-tune)

### A2 · Play the combined changes

The independent tester used the local **PlayersVsC130Tests** document in Studio `0.748.0.7481526`, with place and universe IDs of zero and Rojo on port `34872`. Before the test, all 83 runtime scripts and 115 test scripts matched the candidate’s loaded sources. The disposable Studio SDK probe started one actual client, then added a second with `StudioTestService:AddPlayers(1)`. It used the ordinary match runtime with the shipped settings. [Studio source parity](../docs/evidence/p40/studio-source-parity.json) · [Combined playtest procedure](../docs/testing.md#verify-the-v11-candidate-together)

The desktop run passed 10 of 10 integrated cases, 224 of 224 native server smoke cases and 30 of 30 native client smoke cases on each of the two actual clients. No case failed or was skipped. The first client saw **Waiting for players 1/2**. Both later saw the same lobby deadline and loaded the native bust, shadow light and pedestal. Only the second client walked up and pressed **E** on the native prompt, about 102 seconds before that deadline. Both entered Scatter in distinct roles with the same 20-second arrival deadline. The server and both clients then reached Active with the full 600-second combat clock.

The Ground client observed its personal bar and the projected bar above the live aircraft, with the equipped rifle’s compact ammo bar. The operator observed the compact aircraft meter and verified the lobby’s subdued material tint and muted lobby lights at the selected 30° and 40° fields of view. The Ground client retained the ordinary lobby presentation. The probe ended the first round through the normal surrender path. Both clients saw the result and returned to the protected lobby with its original materials and light. After the full 120-second replay clock, they began round 2 with roles swapped and no second prompt activation. [Desktop native report](../docs/evidence/p40/studio-desktop-default.json)

### A3 · Release and rollback preparation

Version 1.1 lets one eligible player deploy the whole group early from the red **Deploy Now** pedestal once the lobby reaches its minimum. Replays also deploy when the timer expires. The bust retains its shadow detail as the lobby loads. In combat, health follows the Ground avatar and visible aircraft, with compact ammo and readiness bars and fewer persistent readouts. The protected lobby sits darker in the operator’s thermal view at both zooms. [P36](36-lobby-deploy-now.md#completion-record) · [P37](37-lobby-bust-shading.md#completion-record) · [P38](38-combat-hud.md#completion-record) · [P39](39-lobby-thermal.md#completion-record)

Creator Dashboard on November 29 showed **C-130 Assault**, universe `10776653720`, start place `72732833195348`, with a ten-player limit. The audience was **Public**, with access for ages 16+ subject to Roblox content maturity restrictions. Version History, filtered to published versions, showed version **79**, published November 28, 2026 at 5:28 p.m. local time. Use version 79 for rollback and recheck the version immediately before release. Its Git source and upload hash are unverified. Restoring a version creates a saved revision. Publishing that revision and checking a fresh Roblox client are separate rollback steps. [Audience](https://create.roblox.com/dashboard/creations/experiences/10776653720/manage-audience) · [Place access](https://create.roblox.com/dashboard/creations/experiences/10776653720/places/72732833195348/access) · [Version History](https://create.roblox.com/dashboard/creations/experiences/10776653720/places/72732833195348/version-history) · [Roblox restore procedure](https://create.roblox.com/docs/projects/version-history#restore-to-a-previous-version)

The candidate receipt resolves 10,555 mesh references, 187 texture references and three Creator Store audio references to committed provenance. All three ID lists match the previous local release receipt at `84041e46bd33834886a6511d3bc1c97a17f8b8c5`. The candidate adds no cloud asset IDs. Destination grants, moderation and live asset loading need verification for the selected audience. [Inventory fingerprints](../docs/evidence/p40/candidate.json) · [Release runbook](../docs/release.md#verify-the-destination-and-prepare-rollback)

Publication and fresh Roblox-client join, deployment, presentation and replay remain open. Updating the current public place requires owner authorization and P35 qualification. The real six- and ten-player sessions, preset propagation, restart and rollback, performance, latency/convergence and memory soak remain outstanding. An invited-tester release requires a named private destination, the intended audience and explicit authorization. [P35](35-public-launch.md#acceptance) · [Release smoke](../docs/release.md#publish-and-smoke-test-the-exact-build)
