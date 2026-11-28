# Testing a match in Roblox Studio

This folder starts the tests that need a running Roblox server. It exercises actual map geometry and characters, starts the game for local play and coordinates automated matches that need several real clients. A **harness** is the code that sets up one such scenario, drives it and collects observations.

## Start with one client

Open the local test place and choose **Test → Play**. The [server entrypoint](init.server.luau) waits for game startup and up to 60 seconds for the first client. It runs the [server specs](../specs-server/README.md) through TestEZ and writes the result to Output and the `ServerTestReport` attribute on Workspace. Look for discovered cases and zero failures, skips or errors. If the server is still waiting for a player, check the `ServerTestStartup` attribute. [Smoke test procedure](../../../docs/testing.md#run-the-studio-smoke-suites)

## Follow a multiplayer test

[RoundHarness](RoundHarness.luau) starts the game after the initial tests. For ordinary play, the two clients can choose roles and start a round in the test panel. For a scripted scenario, the server sets up the starting conditions, each [client runner](../client/README.md) observes its player and the harness checks agreement. For example, the [aircraft arrival scenario](AircraftArrivalHarness.luau) checks the transition from Ground's head start to active combat.

Use the [testing guide](../../../docs/testing.md) for the exact scenario, client count and report to collect. Some saved scenarios belong to earlier versions of the rules, so use the [compatibility table](../../../docs/testing.md#staged-fixture-compatibility) when reproducing a historical result. These runners live only in the local test place.
