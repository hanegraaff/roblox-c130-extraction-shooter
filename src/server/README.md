# The game server

Everyone in a match shares one Roblox server. This folder contains the code that decides who plays each role, when combat begins, whether a shot lands and when the round ends. A player can press a button on their own device, but the server has the roster, clock and world geometry needed to decide what happens for everyone.

## Follow a round

1. The [server entrypoint](init.server.luau) starts the game. [GameRuntime](GameRuntime.luau) installs the landmarks and starts the systems that use them. In the local test place, the test runner starts that same runtime after its initial checks.
2. [MatchService](MatchService.luau) follows the roster from the lobby through deployment, combat and results. [MatchRuntime](MatchRuntime.luau) connects those rules to Roblox players, characters and the round state that clients can read.
3. [AircraftService](AircraftService.luau) places the C-130 in orbit. [AircraftHealth](AircraftHealth.luau) tracks its health for this round, and [GameRuntime](GameRuntime.luau) coordinates combat, damage and the return to a fresh battlefield.

When a second player joins under the default preset, `MatchService` starts the shared lobby clock. `LobbyDeploymentPrompt` mounts the red pedestal's interaction for that countdown. A valid press and timer expiry both flow through `MatchService.deploy`. Roles lock after the map is ready and the current roster still meets the minimum. Follow the prompt owner to change reach or placement checks, and the service to change the countdown or eligibility rules. [LobbyDeploymentPrompt](LobbyDeploymentPrompt.luau) · [Round-state contract](../../architecture.md#implemented-round-ownership)

## Landmark launchers

Imagine two players reaching the same launcher. [LauncherRuntime](LauncherRuntime.luau) receives the pickup requests and checks each player's role, position and reach in the live world. [LauncherService](LauncherService.luau) keeps the owner and reload deadline for that site. The successful claim gives one player a Roblox Tool and removes the floor pickup. Dropping it puts a pickup back into the world with the same reload deadline. Follow this pair of files when changing pickup or transfer behavior.

<a name="p06-ground-combat"></a>

## Ground equipment

The rifle follows the same division of work. [GroundCombatService](GroundCombatService.luau) tracks ammunition and reloads. [GroundCombatRuntime](GroundCombatRuntime.luau) connects it to the equipped rifle and checks a shot against the world.

When a Ground player reloads, `GroundCombatRuntime` publishes the rifle's loaded ammo, magazine capacity and timing. `CombatRuntime` publishes the operator weapons' readiness and configured capacities. The aircraft health snapshot carries the round ID so the client can match it to the right plane after replay. The client uses these facts to size the bars. [GroundCombatRuntime](GroundCombatRuntime.luau) · [CombatRuntime](CombatRuntime.luau) · [Client combat bars](../client/README.md#read-the-combat-bars)

## Battlefield medkits

For the five single-use health cases, start with [MedkitService](MedkitService.luau) for who can use a case and [MedkitRuntime](MedkitRuntime.luau) for placement, prompts and restoration.

## Progressive panel destruction

A wall can look damaged while still stopping a shot. [PanelDamageRules](PanelDamageRules.luau) translates earned hits into a damage stage. [DestructionRuntime](DestructionRuntime.luau) applies the resulting change to the building, including the surfaces a player or shot can pass through. The server resolves shots against the cover present at the start of a simulation step. An opening can affect the next shot. [Combat order and authority](../../architecture.md)

<a name="imported-material-panels-and-outpost-reconstruction-p17"></a>

## Buildings and reset

[OutpostReconstruction](OutpostReconstruction.luau) assembles the military depot from its stored parts. Salt Flats, Vesper, Sandbreak and the Seedship have their own reconstruction modules in this folder. [MapService](MapService.luau) captures the assembled map so a new round can restore intact cover and starting positions. To change the art, begin with the [model templates](../../assets/models/README.md). To change the behavior of damage across buildings, begin with the panel rules above.

Run a rule change against the [service integration tests](../../tests/integration/README.md). For something that depends on Roblox geometry or what two players see, use the [Studio test guide](../../docs/testing.md).
