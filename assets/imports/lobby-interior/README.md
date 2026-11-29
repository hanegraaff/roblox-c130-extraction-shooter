# Waiting lobby import

The player first appears facing a stone bust between the theater and gallery. Turn around to find the red **Deploy Now** button. This folder supplies the native lobby art, collision and bust lighting under **Workspace → World → Battlefield → LobbyStation**. To move a doorway, check that its visible frame and its walkable opening still line up. To move the pedestal, check its art, body collider and prompt attachment together. [Art assembly](LobbyArt.rbxm) · [Collision model](LobbyCollision.model.json) · [Bust light](LobbyLighting.model.json)

<a name="approved-source-and-placement"></a>

## Approved inputs and placement

| Input | SHA-256 |
| --- | --- |
| [Lobby Blender scene](../../blender/lobby-interior/waiting-lobby.blend) | `cc51db4d870b632a778d17645a8a535c6b181c1b464ac0c1ba78166a53f3a035` |
| [Lobby GLB](../../exports/lobby-interior/waiting-lobby.glb) | `0a8d13a81792af61d12d083e12c1f5122a8bbed1128282ad0a92531beed0a62c` |
| [Lobby placement catalog](../../blender/lobby-interior/assembly.json) | `c2232736a26c6c968b14b9c73e5f54ccbc29dd1c118017acb48b9230e8fbe301` |
| [Bust GLB at `62cd82c`](../../exports/lobby-bust/lobby-bust.glb) | `842661e46702b8730fc334026941069bb1c34341a74fb3fcb280aaff1ee7ad90` |
| [Native lobby model](LobbyArt.rbxm) | `9b4e2fbf9a3c84b3c4ea6459b6f20b655f371f6b4cd6537d63556a5ecdb8932c` |
| [Native collision and pedestal](LobbyCollision.model.json) | `1efba3f5d954a4995e223645b493176790771a7c67b11e53b1f129b6e447b26c` |
| [Native bust light](LobbyLighting.model.json) | `db1bc61e9f1fa7ace90a97c21c4859c1185053c4c9f03675bbaffcb4be729ef5` |

The room layout comes from the approved Blender assembly at `ec43139`. The current canvases show the original photographs for portraits 1 and 5 and the approved oil renditions for 2, 3, 4, and 6. All four oils are upright 1,086 × 1,448 PNGs on 7.65 × 10.20-stud canvases. The GLB includes one 34-part bust around the foot pivot at Blender `(0, 31.5, 2.65)`. The current reimport checks that room baseline as well as the pedestal. [Current Blender reimport](../../../docs/evidence/p36/blender-reimport.json) · [P22 portrait comparison](../../../docs/evidence/p22/blender-oil-comparison.jpg)

One Blender unit is one stud. Blender `(x, y, z)` becomes Roblox `(520 + x, z, −y)`. The staged GLBs are already Y-up. Apply the measured importer correction before the site translation `(520, 0, 0)`. The Lobby and Operator anchors are at `(520, 3, 0)` and `(520, 3, −15)`. Face Roblox −Z from the waiting anchor to see the bust ahead, theater on the left, and gallery on the right. [Placement catalog](../../blender/lobby-interior/assembly.json)

## Rebuild and inspect

Run from the repository root:

```sh
python3 scripts/lobby_interior/stage_import.py
python3 scripts/lobby_interior/native_config.py lobby-pilot.glb > build/lobby-import/lobby-pilot.native.json
python3 scripts/lobby_interior/prepare_collision.py --check
python3 scripts/verify.py
```

Staging validates the lobby manifest hashes and catalog-bound pedestal dimensions, then embeds the exact four PNGs referenced by the GLB. It writes 14 GLBs and `import-index.json` under ignored `build/lobby-import/`. The index binds batch hashes to the source and lists part names, materials and transforms. The room batches preserve 2,432 mesh placements and 411,534 triangles. The 22-piece pilot contains portrait 4, its stretcher and frame. The canvas center is Roblox `(584.218, 9.1, −20.6)`, and its narrow dimension is along Roblox X. [Staging tool](../../../scripts/lobby_interior/stage_import.py) · [Native configuration tool](../../../scripts/lobby_interior/native_config.py)

Both Rojo builds read the engine-native `LobbyArt.rbxm`. The host artifact check compares mesh identities and native data with the archived original capture, checks the six canvas bindings and screen, and verifies the authored collision and bust light in both builds. Keep a single `LobbyStation` declaration in each Rojo project. Adding the station to the base `Battlefield.model.json` as well creates a duplicate during the Rojo 7.7.1 build. [Artifact checks](../../../scripts/inspect_build.py)

During lobby import testing, Rojo live sync created the 2,432 visual instances in the local test document with empty `MeshId` and zero `MeshSize`. The generated place files still serialized their expected IDs and native sizes. For native art acceptance, open the built place directly or use the documented native archive mount in the local test document. Confirm loaded mesh IDs and sizes in Studio before Play. [Lobby validation and source record](../../../plans/22-integrate-lobby.md#completion-record)

The collision recipe generates three floor sections and separate walls, thresholds, ceiling, and furnishing colliders. The anchored visual meshes leave physical contact to those colliders. The test build also exposes collision at `ServerStorage.Tests.Fixtures.LobbyCollision` for isolated Workspace tests. [Lobby geometry specs](../../../tests/studio/specs-server/LobbyGeometry.spec.luau) · [Studio acceptance procedures](../../../docs/testing.md#verify-the-p22-waiting-lobby)

## Bust lighting

With the high-quality room shadows active, the hall blocks the directional sunlight that defines the bust's face and shirt. The native `BustKey` spotlight follows the approach of the Blender room's high side key. Its front-facing mount sits at `(513, 22, −23)` and aims at `(520, 14, −30)`. The light has a 60° cone, a 22-stud range, brightness `0.7`, a warm tint of RGB `(255, 246, 234)` and shadow casting enabled so the bust retains its own shadows. The six gallery canvases and the Deploy Now pedestal sit beyond its range. [Blender room lighting](../../../scripts/lobby_interior/rooms.py) · [Rendering diagnosis](../../../plans/37-lobby-bust-shading.md#completion-record)

Tune the spotlight in `LobbyLighting.model.json`. Its invisible, anchored mount has shadow casting, collision, touch and queries disabled. Aim at the face and upper shirt, then compare the brow, chin and collar at the spawn and from up close. Update the asset manifest SHA-256 and any revised tuning values asserted by the client spec. Regenerate the test source fingerprint with `python3 scripts/p17_harness.py --write`, then run `python3 scripts/verify.py` and the Studio rendering checks. [Light model](LobbyLighting.model.json) · [Asset manifest](../../manifest.json) · [Client lobby art spec](../../../tests/studio/specs-client/LobbyArt.spec.luau) · [Studio rendering procedure](../../../docs/testing.md#verify-the-lobby-bust-lighting)

## Deploy Now pedestal

The scene exports nine editable pedestal meshes and four wall-sign meshes. Both places reconstruct the native Blocks, Cylinders and Ball from the catalog as children of `LobbyCollision.DeployPedestal.DeployPedestalArt`. A room-facing Roblox SurfaceGui supplies the lettering and down arrow above the cap. Built-in Roblox materials and color values let both places reconstruct the pedestal locally. Its invisible body collider has a 3.20 × 2.85-stud footprint. `DeployNowAnchor` sits just above the red cap at Roblox `(520, 4.32, 9.73)` and points into the room along −Z. The server creates the prompt on this attachment when the lobby is eligible. [Pedestal source](../../../scripts/lobby_interior/pedestal.py) · [Prompt owner](../../../src/server/LobbyDeploymentPrompt.luau)

After changing the pedestal recipe, rebuild the Blender master, GLB and catalog, then regenerate the native model with `python3 scripts/lobby_interior/prepare_collision.py`. Refresh the collision model's manifest hash and run the host and Studio checks. The Blender reimport checks both approaches against the furnished room. The Studio spec verifies the placement with actual Workspace geometry. [Local Studio Edit close-up](../../../docs/evidence/p36/pedestal-close.jpg) · [Local Studio Edit room view](../../../docs/evidence/p36/pedestal-layout.jpg) · [Play verification procedure](../../../docs/testing.md#verify-the-lobby-countdown-and-deploy-now)

<details>
<summary>Mesh import and texture records</summary>

## Native capture and texture provenance

The [original capture](LobbyArt.import.rbxm) and upload ledger record the 14 Blender geometry batches and the first portrait pilot. The current staging command generates new batches for the approved oil revision. The original batch asset IDs identify the earlier uploads. [Upload ledger](../../../docs/evidence/p22/upload-operations.json)

For a new calibration, select the authorized Roblox import workspace in Edit mode, confirm the owner and access, and import the framed pilot first. Measure a known dimension and orientation before calibrating the other batches. Use the hash-checked JSON from `native_config.py` and call the Edit-only capture function with the decoded configuration, numeric model ID, and calibrated correction `CFrame`. The function checks the native centers and intrinsic `MeshSize`, adds the site translation, and returns an unparented folder of cloned native parts and a receipt. The caller owns cleanup and export. [Native capture function](../../../scripts/lobby_interior/capture_native.luau) · [Native reconstruction guide](../../../.agents/skills/import-blender-to-roblox/references/native-reconstruction.md)

The current model was assembled from the existing calibrated native meshes. In Studio Edit, `finish_native.luau` takes the folder of 14 captured batches, a table mapping oil portrait number to `{ assetId, sha256 }`, and the same pair for the screen. It uses those images as direct `MeshPart.TextureID` bindings. For portraits 2, 4, and 6, the native canvas turns a quarter turn about its inward normal and swaps its local display extents to retain the framed position while displaying the new PNG upright. The native mesh IDs and intrinsic data are preserved. The finalizer returns an unparented `LobbyArt` folder and receipt for an authorized export. [Native finalizer](../../../scripts/lobby_interior/finish_native.luau) · [Native assembly receipt](../../../docs/evidence/p22/native-oil-assembly.json)

The receipt records native owner and destination evidence alongside the image IDs and hashes in the asset manifest. The oil images were also checked visibly on their native canvases in a separate one-client Studio preview. Check loaded images in both managed builds during acceptance, since a preload result alone cannot establish the rendered canvas appearance. [Asset manifest](../../manifest.json) · [Studio oil texture proof](../../../docs/evidence/p22/roblox-oil-texture-test.json)

Studio Edit views show the placed entrances, fixtures and walls in the native assembly. [Arrival](../../../docs/evidence/p22/roblox-oil-arrival-edit.jpg) · [Theater](../../../docs/evidence/p22/roblox-oil-theater-edit.jpg) · [Gallery east](../../../docs/evidence/p22/roblox-oil-gallery-east-edit.jpg) · [Gallery south](../../../docs/evidence/p22/roblox-oil-gallery-south-edit.jpg)

</details>
