///|
fn parse_origin(value : String) -> @core.OriginStatus raise CodecError {
  match value {
    "originating" => @core.OriginStatus::Originating
    "non_originating" => @core.OriginStatus::NonOriginating
    "unknown" => @core.OriginStatus::Unknown
    _ => raise CodecError::InvalidValue("origin", value)
  }
}

///|
fn parse_accumulation(
  value : String,
) -> @core.AccumulationMode raise CodecError {
  match value {
    "none" => @core.AccumulationMode::None
    "bilateral" => @core.AccumulationMode::Bilateral
    "regional" => @core.AccumulationMode::Regional
    "cross_border_processing" => @core.AccumulationMode::CrossBorderProcessing
    _ => raise CodecError::InvalidValue("accumulation", value)
  }
}

///|
fn parse_rule(input : RuleInput) -> @rules.OriginRule raise CodecError {
  match input.kind {
    "ctc" | "cth" | "cts" => {
      let tariff_kind = if input.kind == "cth" {
        @rules.TariffShiftKind::Cth
      } else if input.kind == "cts" {
        @rules.TariffShiftKind::Cts
      } else {
        @rules.TariffShiftKind::Ctc
      }
      @rules.OriginRule::TariffShift(
        @rules.TariffShiftRule::new(kind=tariff_kind),
      )
    }
    "rvc" => {
      let formula = if input.formula == "build_up" {
        @rules.RvcFormula::BuildUp
      } else {
        @rules.RvcFormula::BuildDown
      }
      try
        @rules.RvcRule::new(
          id=input.id,
          formula~,
          threshold_basis_points=input.threshold_basis_points,
        )
      catch {
        error => raise CodecError::Rule(error.message())
      } noraise {
        rule => @rules.OriginRule::RegionalValueContent(rule)
      }
    }
    "processing" =>
      try
        @rules.ProcessingRule::new(
          id=input.id,
          required_kinds=input.required_kinds,
          required_region=input.required_region,
        )
      catch {
        error => raise CodecError::Rule(error.message())
      } noraise {
        rule => @rules.OriginRule::Processing(rule)
      }
    "minimal_processing" =>
      try
        @rules.MinimalProcessingRule::new(
          id=input.id,
          forbidden_kinds=input.forbidden_kinds,
        )
      catch {
        error => raise CodecError::Rule(error.message())
      } noraise {
        rule => @rules.OriginRule::MinimalProcessing(rule)
      }
    "complete_acquisition" => @rules.OriginRule::CompleteAcquisition(input.id)
    _ => raise CodecError::InvalidValue("rule.kind", input.kind)
  }
}

///|
pub fn parse_document(input : String) -> InputDocument raise CodecError {
  try @json.parse(input) catch {
    error => raise CodecError::Json(error.to_string())
  } noraise {
    json =>
      try @json.from_json(json) catch {
        error => raise CodecError::Json(error.to_string())
      } noraise {
        document => document
      }
  }
}

///|
pub fn evaluate_document(
  document : InputDocument,
) -> DecisionOutput raise CodecError {
  let accumulation = parse_accumulation(document.agreement.accumulation)
  let agreement = try
    @core.AgreementVersion::new(
      id=document.agreement.id,
      version=document.agreement.version,
      effective_date=document.agreement.effective_date,
      members=document.agreement.members,
      accumulation~,
    )
  catch {
    error => raise CodecError::Core(error.message())
  } noraise {
    value => value
  }
  guard document.products.length() > 0 else {
    raise CodecError::InvalidValue(
      "products", "at least one product is required",
    )
  }
  let bom = @evaluate.Bom::new(root=document.products[0].id)
  for product in document.products {
    let origin = parse_origin(product.origin)
    let value = try
      @core.Product::new(
        id=product.id,
        code=product.code,
        value_units=product.value_units,
        origin~,
        region=product.region,
      )
    catch {
      error => raise CodecError::Core(error.message())
    } noraise {
      value => value
    }
    try bom.add_product(value) catch {
      _ => raise CodecError::Graph("duplicate product: {product.id}")
    } noraise {
      _ => ()
    }
  }
  for material in document.materials {
    let origin = parse_origin(material.origin)
    let value = try
      @core.MaterialNode::new(
        id=material.id,
        code=material.code,
        quantity=material.quantity,
        value_units=material.value_units,
        origin~,
        region=material.region,
      )
    catch {
      error => raise CodecError::Core(error.message())
    } noraise {
      value => value
    }
    try bom.add_material(value) catch {
      _ => raise CodecError::Graph("invalid material: {material.id}")
    } noraise {
      _ => ()
    }
  }
  for edge in document.edges {
    try
      bom.add_edge(
        parent=edge.parent,
        child=edge.child,
        quantity=edge.quantity,
        value_units=edge.value_units,
      )
    catch {
      _ => raise CodecError::Graph("invalid edge: {edge.parent}->{edge.child}")
    } noraise {
      _ => ()
    }
  }
  for process in document.processes {
    let value = try
      @core.ProcessStep::new(
        id=process.id,
        node_id=process.node_id,
        kind=process.kind,
        country=process.country,
        sequence=process.sequence,
      )
    catch {
      error => raise CodecError::Core(error.message())
    } noraise {
      value => value
    }
    try bom.add_process(value) catch {
      _ => raise CodecError::Graph("invalid process: {process.id}")
    } noraise {
      _ => ()
    }
  }
  let rules : Array[@rules.OriginRule] = []
  for rule in document.rules {
    let parsed_rule = parse_rule(rule)
    rules.push(parsed_rule)
  }
  let decision = @evaluate.Evaluator::evaluate(bom, agreement, rules)
  let outputs : Array[RuleOutput] = []
  for evaluation in decision.rule_evaluations() {
    outputs.push({
      rule_id: evaluation.rule_id(),
      status: match evaluation.status() {
        @evaluate.RuleStatus::Passed => "Passed"
        @evaluate.RuleStatus::Failed => "Failed"
        @evaluate.RuleStatus::Missing => "Missing"
      },
      reason: evaluation.reason(),
    })
  }
  {
    status: match decision.status() {
      @core.DecisionStatus::Qualified => "Qualified"
      @core.DecisionStatus::NotQualified => "NotQualified"
      @core.DecisionStatus::InsufficientInformation => "InsufficientInformation"
    },
    missing_fields: decision.missing_fields(),
    rule_evaluations: outputs,
  }
}

///|
pub fn DecisionOutput::to_json_string(self : DecisionOutput) -> String {
  ToJson::to_json(self).stringify()
}
