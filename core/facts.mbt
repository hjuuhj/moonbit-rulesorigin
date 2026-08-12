///|
pub(all) struct Product {
  id : String
  code : String
  value_units : Int
  origin : OriginStatus
  region : String
}

///|
pub fn Product::new(
  id~ : String,
  code~ : String,
  value_units~ : Int,
  origin~ : OriginStatus,
  region? : String = "",
) -> Product raise InputError {
  let checked_id = validate_identifier(id, "product.id")
  let checked_code = validate_code(code)
  let checked_value = validate_non_negative(value_units, "product.value_units")
  {
    id: checked_id,
    code: checked_code,
    value_units: checked_value,
    origin,
    region,
  }
}

///|
pub(all) struct MaterialNode {
  id : String
  code : String
  quantity : Int
  value_units : Int
  origin : OriginStatus
  supplier : String
  declaration_id : String?
  region : String
}

///|
pub fn MaterialNode::new(
  id~ : String,
  code~ : String,
  quantity~ : Int,
  value_units~ : Int,
  origin~ : OriginStatus,
  supplier? : String = "",
  declaration_id? : String? = None,
  region? : String = "",
) -> MaterialNode raise InputError {
  let checked_id = validate_identifier(id, "material.id")
  let checked_code = validate_code(code)
  let checked_quantity = validate_non_negative(quantity, "material.quantity")
  let checked_value = validate_non_negative(value_units, "material.value_units")
  {
    id: checked_id,
    code: checked_code,
    quantity: checked_quantity,
    value_units: checked_value,
    origin,
    supplier,
    declaration_id,
    region,
  }
}

///|
pub(all) struct ProcessStep {
  id : String
  node_id : String
  kind : String
  country : String
  sequence : Int
  duration_hours : Int?
}

///|
pub fn ProcessStep::new(
  id~ : String,
  node_id~ : String,
  kind~ : String,
  country~ : String,
  sequence~ : Int,
  duration_hours? : Int? = None,
) -> ProcessStep raise InputError {
  let checked_id = validate_identifier(id, "process.id")
  let checked_node_id = validate_identifier(node_id, "process.node_id")
  let checked_kind = validate_identifier(kind, "process.kind")
  let checked_sequence = validate_non_negative(sequence, "process.sequence")
  {
    id: checked_id,
    node_id: checked_node_id,
    kind: checked_kind,
    country,
    sequence: checked_sequence,
    duration_hours,
  }
}

///|
pub(all) struct SupplierDeclaration {
  id : String
  supplier : String
  material_id : String
  origin : OriginStatus
  region : String
  valid_from : String
  valid_until : String?
  evidence_ids : Array[String]
}

///|
pub fn SupplierDeclaration::new(
  id~ : String,
  supplier~ : String,
  material_id~ : String,
  origin~ : OriginStatus,
  region~ : String,
  valid_from~ : String,
  valid_until? : String? = None,
  evidence_ids? : Array[String] = [],
) -> SupplierDeclaration raise InputError {
  let checked_id = validate_identifier(id, "declaration.id")
  let checked_material_id = validate_identifier(
    material_id, "declaration.material_id",
  )
  let checked_valid_from = validate_date(valid_from)
  {
    id: checked_id,
    supplier,
    material_id: checked_material_id,
    origin,
    region,
    valid_from: checked_valid_from,
    valid_until,
    evidence_ids,
  }
}

///|
pub(all) struct AgreementVersion {
  id : String
  version : String
  effective_date : String
  members : Array[String]
  accumulation : AccumulationMode
}

///|
pub fn AgreementVersion::new(
  id~ : String,
  version~ : String,
  effective_date~ : String,
  members~ : Array[String],
  accumulation~ : AccumulationMode,
) -> AgreementVersion raise InputError {
  let checked_id = validate_identifier(id, "agreement.id")
  let checked_version = validate_identifier(version, "agreement.version")
  let checked_date = validate_date(effective_date)
  {
    id: checked_id,
    version: checked_version,
    effective_date: checked_date,
    members,
    accumulation,
  }
}
