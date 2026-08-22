///|
pub(all) struct CommandResult {
  exit_code : Int
  stdout : String
  stderr : String
}

///|
fn help_text() -> String {
  let text =
    #|moonbit-rulesorigin - rules-of-origin decision engine
    #|
    #|Usage:
    #|  moon run cmd/rulesorigin -- --json '<document>'
    #|  moon run cmd/rulesorigin -- --jsonl '<document>' '<document>' ...
    #|
    #|Options:
    #|  --json   evaluate one structured JSON document
    #|  --jsonl  evaluate each remaining argument as one JSON document
    #|  --demo   run the bundled structured example
    #|  --benchmark  run the deterministic evaluator benchmark fixture
    #|  --help   show this help
  text
}

///|
fn demo_document() -> @codec.InputDocument {
  {
    agreement: @codec.AgreementInput::{
      id: "RCEP",
      version: "2026.1",
      effective_date: "2026-01-01",
      members: ["CN", "JP"],
      accumulation: "regional",
    },
    products: [
      @codec.ProductInput::{
        id: "phone",
        code: "8517.13",
        value_units: 10000,
        origin: "originating",
        region: "CN",
      },
    ],
    materials: [
      @codec.MaterialInput::{
        id: "chip",
        code: "8542.31",
        quantity: 1,
        value_units: 4000,
        origin: "originating",
        region: "JP",
      },
    ],
    edges: [
      @codec.EdgeInput::{
        parent: "phone",
        child: "chip",
        quantity: 1,
        value_units: 4000,
      },
    ],
    processes: [],
    rules: [
      @codec.RuleInput::{
        kind: "cts",
        id: "phone-cts",
        threshold_basis_points: 0,
        formula: "build_down",
        required_kinds: [],
        required_region: "",
        forbidden_kinds: [],
      },
    ],
  }
}

///|
fn evaluate_one(input : String) -> (String, String) {
  try {
    let document = @codec.parse_document(input)
    let output = @codec.evaluate_document(document)
    (output.to_json_string(), "")
  } catch {
    error => ("", error.message())
  }
}

///|
fn join_lines(lines : Array[String]) -> String {
  let builder = StringBuilder(size_hint=lines.length() * 32)
  for index, line in lines {
    if index > 0 {
      builder.write_char('\n')
    }
    builder.write_string(line)
  }
  builder.to_string()
}

///|
pub fn run(args : Array[String]) -> CommandResult {
  if args.length() == 0 || args[0] == "--help" || args[0] == "-h" {
    return { exit_code: 0, stdout: help_text(), stderr: "" }
  }
  if args[0] == "--demo" {
    let output = try @codec.evaluate_document(demo_document()) catch {
      error => return { exit_code: 70, stdout: "", stderr: error.message() }
    } noraise {
      value => value
    }
    return { exit_code: 0, stdout: output.to_json_string(), stderr: "" }
  }
  if args[0] == "--benchmark" {
    let summary = @benchmarks.BenchmarkRunner::run(
      @benchmarks.BenchmarkFixture::small(),
    )
    return { exit_code: 0, stdout: summary.render(), stderr: "" }
  }
  if args[0] == "--json" {
    if args.length() != 2 {
      return {
        exit_code: 64,
        stdout: "",
        stderr: "--json expects exactly one document",
      }
    }
    let (output, error) = evaluate_one(args[1])
    if error != "" {
      { exit_code: 65, stdout: "", stderr: error }
    } else {
      { exit_code: 0, stdout: output, stderr: "" }
    }
  } else if args[0] == "--jsonl" {
    if args.length() < 2 {
      return {
        exit_code: 64,
        stdout: "",
        stderr: "--jsonl expects at least one document",
      }
    }
    let outputs : Array[String] = []
    let errors : Array[String] = []
    for input in args[1:] {
      let (output, error) = evaluate_one(input)
      if error != "" {
        errors.push(error)
      } else {
        outputs.push(output)
      }
    }
    if errors.length() > 0 {
      { exit_code: 65, stdout: join_lines(outputs), stderr: join_lines(errors) }
    } else {
      { exit_code: 0, stdout: join_lines(outputs), stderr: "" }
    }
  } else {
    { exit_code: 64, stdout: "", stderr: "unknown option: " + args[0] }
  }
}
