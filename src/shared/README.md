# Code the server and players can both use

Roblox puts this folder in **ReplicatedStorage**, a container whose contents are available to the server and every player's device. It lets both sides use the same vocabulary and calculations. For example, when the operator changes sights, the camera and the server's checks can both read the same aircraft rules. Ownership of the weapon and the decision to accept a shot live on the [server](../server/README.md).

## Find the rule behind what you see

| If you are working on… | Start here |
| --- | --- |
| The map edge or the plane's path | [MapRules](MapRules.luau) describes the combat circle and samples the orbit at a given angle. [AircraftPanRules](AircraftPanRules.luau) bounds the operator's camera focus within the level square. |
| A Ground camera or aiming change | [GroundCameraRules](GroundCameraRules.luau) calculates room boundaries, zoom transitions and the screen row for the reticle. The [client camera](../client/GroundIndoorCamera.luau) applies those calculations to the player's actual view. |
| How a combat bar fills | [PlayerPresentation](PlayerPresentation.luau) converts health and loaded ammunition to fractions of their capacity and computes elapsed reload or cooldown progress from a server deadline. |
| An adjustable game setting | [BalanceSchema](BalanceSchema.luau) defines fields and limits used by the balance panel and its server handlers. |
| Starting or stopping a controller | [Lifecycle](Lifecycle.luau) starts a group of components and releases what they own when they stop. |

Most rules take ordinary values and return a result. You can test what happens at the exact map boundary or at a doorway on your computer. Start with the [unit tests](../../tests/unit/README.md), then use Studio for behavior that depends on a real camera or Roblox object.

## Compiled material metadata

Imports also carry information both sides need to read. [AssetMaterial](AssetMaterial.luau) reads the recorded properties of an imported surface. [AssetMesh](AssetMesh.luau) checks the geometry information stored with an imported mesh. The [Outpost import guide](../../assets/imports/military-outpost/README.md) shows where those records come from.
