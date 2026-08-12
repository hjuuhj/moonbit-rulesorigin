///|
pub(all) struct AgreementInput {
  id : String
  version : String
  effective_date : String
  members : Array[String]
  accumulation : String
} derive(@json.FromJson, ToJson, Debug, Eq)

///|
pub(all) struct ProductInput {
  id : String
  code : String
  value_units : Int
  origin : String
  region : String
} derive(@json.FromJson, ToJson, Debug, Eq)

///|
pub(all) struct MaterialInput {
  id : String
  code : String
  quantity : Int
  value_units : Int
  origin : String
  region : String
} derive(@json.FromJson, ToJson, Debug, Eq)

///|
pub(all) struct EdgeInput {
  parent : String
  child : String
  quantity : Int
  value_units : Int
} derive(@json.FromJson, ToJson, Debug, Eq)

///|
pub(all) struct ProcessInput {
  id : String
  node_id : String
  kind : String
  country : String
  sequence : Int
} derive(@json.FromJson, ToJson, Debug, Eq)

///|
pub(all) struct RuleInput {
  kind : String
  id : String
  threshold_basis_points : Int
  formula : String
  required_kinds : Array[String]
  required_region : String
  forbidden_kinds : Array[String]
} derive(@json.FromJson, ToJson, Debug, Eq)

///|
pub(all) struct InputDocument {
  agreement : AgreementInput
  products : Array[ProductInput]
  materials : Array[MaterialInput]
  edges : Array[EdgeInput]
  processes : Array[ProcessInput]
  rules : Array[RuleInput]
} derive(@json.FromJson, ToJson, Debug, Eq)

///|
pub(all) struct DecisionOutput {
  status : String
  missing_fields : Array[String]
  rule_evaluations : Array[RuleOutput]
} derive(@json.FromJson, ToJson, Debug, Eq)

///|
pub(all) struct RuleOutput {
  rule_id : String
  status : String
  reason : String
} derive(@json.FromJson, ToJson, Debug, Eq)
