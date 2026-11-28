# Testing game systems together

These tests run the real game services together with inputs the test can control, such as a clock or roster. That makes it possible to settle close calls consistently. For example, if an injured player tries to use a medkit just as lethal damage arrives, the test can arrange both events and check which takes effect. [Medkit and match interaction](MedkitService.spec.luau)

To follow a full round, read [MatchService.spec.luau](MatchService.spec.luau) beside the [match service](../../src/server/MatchService.luau). To follow an item across players, read [LauncherService.spec.luau](LauncherService.spec.luau) and look for pickup, drop and reload checks. Each case supplies its own starting state.

From the repository root after setup, run the service suite and look for the discovered and passed totals.

```sh
lune run scripts/run_tests.luau integration
```

When the question involves an avatar, a wall, or two devices receiving the same update, use the [Studio tests](../studio/server/README.md). Those run in the Roblox engine.
