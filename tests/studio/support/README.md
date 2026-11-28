# Helpers shared by Studio tests

A server and its simulated players sometimes need to measure the same thing or agree that a scenario works with the current rules. The [test mapping](../../../test.project.json) gives both sides a copy of these helpers.

- [HarnessCompatibility](HarnessCompatibility.luau) checks a scenario name before it starts. For an archived scenario it explains which procedure to use. The [compatibility table](../../../docs/testing.md#staged-fixture-compatibility) lists the supported choices.
- [P11Metrics](P11Metrics.luau) summarizes frame times and memory readings from repeatable tests. For example, the 95th-percentile frame time describes how long all but the slowest five percent of measured frames took. The [unit tests](../../unit/P11Metrics.spec.luau) show how the helper treats invalid and out-of-range samples.

Use the [server runner](../server/README.md) or [client runner](../client/README.md) to see where the measurements come from.
