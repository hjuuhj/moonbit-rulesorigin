///|
test "benchmark fixtures are deterministic and cover acceptance statuses" {
  let small = @benchmarks.BenchmarkFixture::small()
  let deep = @benchmarks.BenchmarkFixture::deep_bom()
  let boundary = @benchmarks.BenchmarkFixture::boundary_rvc()
  inspect(small.cases().length(), content="3")
  inspect(deep.node_count(), content="8")
  inspect(boundary.status_counts("qualified"), content="1")
  let summary = @benchmarks.BenchmarkRunner::run(small)
  inspect(summary.case_count, content="3")
  inspect(summary.failed_cases, content="0")
  inspect(summary.operation_count, content="20")
  inspect(summary.throughput(), content="6")
}

///|
test "benchmark runner reports expected failure cases without timing claims" {
  let fixture = @benchmarks.BenchmarkFixture::boundary_rvc()
  let summary = @benchmarks.BenchmarkRunner::run(fixture)
  inspect(summary.case_count, content="2")
  inspect(summary.failed_cases, content="1")
  inspect(summary.status_counts("qualified"), content="1")
  inspect(summary.status_counts("not_qualified"), content="1")
  inspect(summary.render().contains("wall_clock=not-measured"), content="true")
  inspect(
    summary.render(),
    content="fixture=boundary-rvc cases=2 passed=1 failed=1 operations=4 engine=evaluate.Evaluator wall_clock=not-measured",
  )
}

///|
test "benchmark fixture validation exposes operation mismatches" {
  let fixture = @benchmarks.BenchmarkFixture::boundary_rvc()
  inspect(fixture.validation_issues().length(), content="1")
  let summary = @benchmarks.BenchmarkRunner::run(fixture)
  inspect(summary.regression_rate(), content="5000")
  inspect(summary.operation_mismatch_count(), content="1")
}

///|
test "benchmark replay digest detects changed case outcomes" {
  let fixture = @benchmarks.BenchmarkFixture::small()
  let first = @benchmarks.BenchmarkRunner::run(fixture)
  let second = @benchmarks.BenchmarkRunner::run(fixture)
  let digest = first.digest()
  inspect(digest.case_count, content="3")
  inspect(digest.same_as(second.digest()), content="true")
  inspect(digest.signature.length() > 0, content="true")
  inspect(first.replay_message(second), content="replay:identical")
}

///|
test "benchmark report exposes rates and reproducibility notes" {
  let fixture = @benchmarks.BenchmarkFixture::small()
  let summary = @benchmarks.BenchmarkRunner::run(fixture)
  let report = summary.report()
  inspect(report.status, content="passed")
  inspect(report.pass_rate, content="100")
  inspect(report.is_reproducible(), content="true")
  inspect(report.lines()[0], content="benchmark=small-real-world@2026.08")
}

///|
test "benchmark runner executes the evaluator instead of echoing fixture expectations" {
  let summary = @benchmarks.BenchmarkRunner::run(
    @benchmarks.BenchmarkFixture::small(),
  )
  inspect(summary.engine_executed(), content="true")
  inspect(summary.results()[0].engine_executed, content="true")
  inspect(summary.operation_count, content="20")
  inspect(summary.all_passed(), content="true")
}
