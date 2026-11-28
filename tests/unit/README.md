# Testing one game rule

Unit tests answer small questions with known inputs and expected results. If the plane is exactly at the edge of its orbit, where should it appear? How much earned damage does a panel retain when firing stops? These cases run locally with Lune, a Luau runner, so you can try many boundaries without opening Studio.

Open [MapRules.spec.luau](MapRules.spec.luau) alongside [MapRules.luau](../../src/shared/MapRules.luau) to compare the map boundary with a point just outside it. For a timing example, [PanelDamageRules.spec.luau](PanelDamageRules.spec.luau) checks sustained and interrupted hits.

From the repository root after setup, run the unit suite. The report should show discovered, passing cases and zero failures.

```sh
lune run scripts/run_tests.luau unit
```

For a rule that depends on several systems sharing the same clock, see the [integration tests](../integration/README.md). For a visible opening in a real wall, see the [server Studio specs](../studio/specs-server/README.md).
