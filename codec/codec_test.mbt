///|
test "parses a structured rules origin document" {
  let input =
    #|{"agreement":{"id":"RCEP","version":"2026.1","effective_date":"2026-01-01","members":["CN","JP"],"accumulation":"regional"},
    #|"products":[{"id":"phone","code":"8517.13","value_units":10000,"origin":"originating","region":"CN"}],
    #|"materials":[{"id":"chip","code":"8542.31","quantity":1,"value_units":4000,"origin":"originating","region":"JP"}],
    #|"edges":[{"parent":"phone","child":"chip","quantity":1,"value_units":4000}],
    #|"processes":[],"rules":[{"kind":"ctc","id":"phone-ctc","threshold_basis_points":0,"formula":"build_down","required_kinds":[],"required_region":"","forbidden_kinds":[]}]}
  let document = try! @codec.parse_document(input)
  inspect(document.agreement.id, content="RCEP")
  inspect(document.materials.length(), content="1")
  inspect(document.rules[0].kind, content="ctc")
}

///|
test "renders a decision as stable JSON" {
  let document = @codec.InputDocument::{
    agreement: @codec.AgreementInput::{
      id: "RCEP",
      version: "2026.1",
      effective_date: "2026-01-01",
      members: ["CN"],
      accumulation: "none",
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
    materials: [],
    edges: [],
    processes: [],
    rules: [],
  }
  let output = try! @codec.evaluate_document(document)
  inspect(output.status, content="Qualified")
  inspect(
    output.to_json_string(),
    content="{\"status\":\"Qualified\",\"missing_fields\":[],\"rule_evaluations\":[]}",
  )
}
