# Starting conditions for tests

A **fixture** gives a test a known starting point. The [development settings](DevelopmentSettings.luau) here let the local test place identify itself and hand game startup to its test runner. That gives the runner time to finish its initial checks before a round begins.

To see the difference, open the two place files in Studio's Explorer. Only the test place has **ServerStorage → DevelopmentSettings**. The [test mapping](../../test.project.json) installs it there and under the server's fixtures folder. The [production mapping](../../default.project.json) uses the ordinary match settings. To see where the test round actually starts, follow the [server runner](../studio/server/README.md).
