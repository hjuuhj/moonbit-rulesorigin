///|
fn sample_json() -> String {
  (
    #|{"agreement":{"id":"RCEP","version":"2026.1","effective_date":"2026-01-01","members":["CN"],"accumulation":"none"},"products":[{"id":"phone","code":"8517.13","value_units":10000,"origin":"originating","region":"CN"}],"materials":[],"edges":[],"processes":[],"rules":[]}
  )
}

///|
test "json command returns a machine readable decision" {
  let result = @cli.run(["--json", sample_json()])
  inspect(result.exit_code, content="0")
  inspect(result.stdout.contains("Qualified"), content="true")
  inspect(result.stderr, content="")
}

///|
test "jsonl command preserves one output per input" {
  let result = @cli.run(["--jsonl", sample_json(), sample_json()])
  inspect(result.exit_code, content="0")
  inspect(result.stdout.split("\n").length(), content="2")
}

///|
test "help is available without a document" {
  let result = @cli.run(["--help"])
  inspect(result.exit_code, content="0")
  inspect(result.stdout.contains("--jsonl"), content="true")
}

///|
test "bundled demo is runnable" {
  let result = @cli.run(["--demo"])
  inspect(result.exit_code, content="0")
  inspect(result.stdout.contains("Qualified"), content="true")
}

///|
test "benchmark command executes the real evaluator fixture" {
  let result = @cli.run(["--benchmark"])
  inspect(result.exit_code, content="0")
  inspect(result.stdout.contains("evaluate.Evaluator"), content="true")
  inspect(result.stdout.contains("operations=20"), content="true")
  inspect(result.stderr, content="")
}
