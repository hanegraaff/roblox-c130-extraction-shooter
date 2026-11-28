# The battlefield layout

This folder describes where the game takes place. [Battlefield.model.json](Battlefield.model.json) is the map Rojo opens in Studio. It supplies the circular ground, protected lobby location, building sites, terrain recipe and named positions for players and pickups. [MedkitAnchors.model.json](MedkitAnchors.model.json) supplies the five health-case positions. A **stud** is a Roblox unit of distance.

## From the map file to a round

1. In Studio's **Explorer**, open **Workspace → World → Battlefield** in Edit mode. The [Rojo mapping](../../default.project.json) combines the base layout with the lobby, stock scenery and medkit positions.
2. Start Play. [GameRuntime](../../src/server/GameRuntime.luau) installs the detailed landmark models. This explains why a simple building in the base file can become a furnished hangar or radar station during a round.
3. [MapService](../../src/server/MapService.luau) records the assembled battlefield for reset. [TerrainRecipe](../../src/server/TerrainRecipe.luau) writes the ground materials and relief from the stored recipe. A new round can restore the same map after buildings have been damaged.

## Coordinates and anchors

An **anchor** here is a named position another system can look up. For example, `Anchors/LauncherHangar` tells the server where to place a launcher inside Salt Flats. Changing its location means checking the floor underneath, the space for an avatar and whether a player can reach the pickup in Play. The nine Ground positions sit inside Sandbreak, while the lobby and operator positions are outside the 720-stud combat disk. [Placement and validation](../../src/server/MapService.luau)

## Buildings and panel identities

A landmark has parts that stay in place, such as stairs, and panels the server can replace when damaged. Panel names let combat and reset find the same wall throughout a round. A damaged panel may leave a real opening in the wall. Check it by walking or aiming through the opening and by looking through it from the operator's sights. The [model guide](../models/README.md) shows where the intact and damaged versions live.

## Terrain authoring and restoration

The terrain recipe describes height and material in four-stud cells. For changes to district boundaries or routes, follow the [district scenery guide](../imports/districts/README.md). When reviewing a layout in Studio, check a route at avatar height as well as from above. The [level contract](../../architecture.md#level-interchange-boundary-target-architecture) explains which positions and settings belong to the level and which rules are shared across the game.

<details>
<summary>Look up a named object in the base map</summary>

| Authored object | Contract |
| --- | --- |
| `GroundDisk` | Anchored cylinder, top Y=0, radius 360. |
| `GroundSpawn` | Neutral local-development SpawnLocation at `(0,0.05,120)`. Runtime character ownership disables automatic competitive respawns. |
| `Anchors/Ground01`–`Ground09` | Invisible, noncolliding/nonqueryable 3×3 grid: X=−20/0/20, Z=108/120/132, Y=3. Ground05 is the safe return pose. |
| `Anchors/LauncherHangar`, `LauncherRadar`, `LauncherDepot`, `LauncherSeedship` | One weapon inside the eastern hangar door, one outside each radar/depot entrance and one inside the Seedship. Seedship pickup center is `(0, 5.6, 214)`. |
| `Anchors/Lobby`, `Anchors/Operator` | `(520,3,0)` and `(520,3,−15)` on the separate protected deck. Both anchors and the entire deck must remain outside the combat disk. |
| `Permanent`, `Breakable` | Unique names become runtime `CoverId` and folder kind becomes `CoverKind`. Solid cover in these groups sits outside the structural panel registry. |
| `SpawnShelterPanels`, `PanelRegistries/SpawnShelter` | The base map has 42 roof and 34 wall panels around the Ground spawn points. In Play, Sandbreak supplies the replacement panels. The descriptor points to the direct `SpawnShelterPanels` Folder. Pristine geometry must protect all nine spawn anchors; later damage can open it. |
| `Routes` | Stock-material parking stripes and faded road dashes. |
| `MarsBoulders` | Native boulders and small scree at the southern crater and ridges. Larger boulders supply cover. |
| `Buildings` | In the base layout, Foundry and Warehouse are 64×48 studs each; Outpost is 32×48. All have two usable floors and stairs. |
| `GroundCameraInteriors` | Optional Folder of local camera metadata. Each Configuration has a room-oriented `Frame` (CFrame), full `Size` (Vector3 in studs) and `MaxDistanceStuds` (number). The Outpost's workshop and upstairs command room each use a five-stud cap. |
| `TerrainRecipe` | Material and relief rasters and the exact `TerrainBounds` ownership box. `TerrainRecipe.restore` writes native smooth terrain at runtime. |
| `AimEnvelope/MinimumY`, `MaximumY` | NumberValues authoring inclusive aircraft aim-height bounds in world studs, currently −1 and 64. These are configuration, not visible/colliding geometry. AircraftService validates/captures them and retains independent selected-muzzle obstruction checks. |

</details>
