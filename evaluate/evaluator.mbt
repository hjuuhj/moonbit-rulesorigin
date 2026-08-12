///|
pub enum Evaluator {}

///|
fn evidence_for_materials(
  materials : Array[@core.MaterialNode],
) -> Array[EvidenceRef] {
  let evidence : Array[EvidenceRef] = []
  for material in materials {
    let status = match material.origin {
      @core.OriginStatus::Unknown => @core.EvidenceStatus::Missing
      _ => @core.EvidenceStatus::Declared
    }
    evidence.push(
      EvidenceRef::new(
        id="material:{material.id}",
        subject="{material.id}",
        status~,
        note="material origin fact",
      ),
    )
  }
  evidence
}

///|
fn unknown_materials(materials : Array[@core.MaterialNode]) -> Array[String] {
  let missing : Array[String] = []
  for material in materials {
    if material.origin == @core.OriginStatus::Unknown {
      missing.push("material.{material.id}.origin")
    }
  }
  missing
}

///|
fn material_is_originating(
  material : @core.MaterialNode,
  product : @core.Product,
  agreement : @core.AgreementVersion,
) -> Bool {
  match material.origin {
    @core.OriginStatus::Originating => true
    @core.OriginStatus::NonOriginating =>
      @rules.AccumulationPolicy::new(
        mode=agreement.accumulation,
        members=agreement.members,
      ).allows(region=product.region, supplier_region=material.region)
    @core.OriginStatus::Unknown => false
  }
}

///|
fn tariff_shift_passes(
  rule : @rules.TariffShiftRule,
  input_code : String,
  output_code : String,
) -> Bool {
  try rule.matches(input_code~, output_code~, exception=false) catch {
    _ => false
  } noraise {
    value => value
  }
}

///|
fn rvc_passes(rule : @rules.RvcRule, originating : Int, total : Int) -> Bool {
  try rule.passes(originating_units=originating, total_units=total) catch {
    _ => false
  } noraise {
    value => value
  }
}

///|
fn evaluate_rule(
  bom : Bom,
  agreement : @core.AgreementVersion,
  rule_id : String,
  rule : @rules.OriginRule,
) -> RuleEvaluation {
  let materials = bom.materials()
  let evidence = evidence_for_materials(materials)
  match rule {
    @rules.OriginRule::CompleteAcquisition(_) => {
      let missing = unknown_materials(materials)
      match bom.root_product() {
        None =>
          RuleEvaluation::new(
            rule_id~,
            status=RuleStatus::Missing,
            reason="root product is missing",
            evidence~,
          )
        Some(_) if missing.length() > 0 =>
          RuleEvaluation::new(
            rule_id~,
            status=RuleStatus::Missing,
            reason="one or more material origins are unknown",
            evidence~,
          )
        Some(product) => {
          let mut passed = true
          for material in materials {
            if !material_is_originating(material, product, agreement) {
              passed = false
            }
          }
          if passed {
            RuleEvaluation::new(
              rule_id~,
              status=RuleStatus::Passed,
              reason="all materials qualify under the agreement",
              evidence~,
            )
          } else {
            RuleEvaluation::new(
              rule_id~,
              status=RuleStatus::Failed,
              reason="a material is not originating under the agreement",
              evidence~,
            )
          }
        }
      }
    }
    @rules.OriginRule::TariffShift(shift_rule) =>
      match bom.root_product() {
        None =>
          RuleEvaluation::new(
            rule_id~,
            status=RuleStatus::Missing,
            reason="root product is missing",
            evidence~,
          )
        Some(product) => {
          let mut passed = true
          for material in materials {
            if !tariff_shift_passes(shift_rule, material.code, product.code) {
              passed = false
            }
          }
          if passed {
            RuleEvaluation::new(
              rule_id~,
              status=RuleStatus::Passed,
              reason="all material tariff classifications satisfy the shift",
              evidence~,
            )
          } else {
            RuleEvaluation::new(
              rule_id~,
              status=RuleStatus::Failed,
              reason="at least one material does not satisfy the tariff shift",
              evidence~,
            )
          }
        }
      }
    @rules.OriginRule::RegionalValueContent(rvc_rule) =>
      match bom.root_product() {
        None =>
          RuleEvaluation::new(
            rule_id~,
            status=RuleStatus::Missing,
            reason="root product is missing",
            evidence~,
          )
        Some(product) => {
          let mut originating = 0
          let mut total = product.value_units
          for material in materials {
            total = total + material.value_units
            if material_is_originating(material, product, agreement) {
              originating = originating + material.value_units
            }
          }
          if total == 0 {
            RuleEvaluation::new(
              rule_id~,
              status=RuleStatus::Missing,
              reason="the RVC denominator is zero",
              evidence~,
            )
          } else if rvc_passes(rvc_rule, originating, total) {
            RuleEvaluation::new(
              rule_id~,
              status=RuleStatus::Passed,
              reason="regional value content reaches the threshold",
              evidence~,
            )
          } else {
            RuleEvaluation::new(
              rule_id~,
              status=RuleStatus::Failed,
              reason="regional value content is below the threshold",
              evidence~,
            )
          }
        }
      }
    @rules.OriginRule::Processing(process_rule) =>
      if process_rule.matches(bom.processes()) {
        RuleEvaluation::new(
          rule_id~,
          status=RuleStatus::Passed,
          reason="required processing steps are present",
          evidence~,
        )
      } else {
        RuleEvaluation::new(
          rule_id~,
          status=RuleStatus::Failed,
          reason="required processing steps are missing",
          evidence~,
        )
      }
    @rules.OriginRule::MinimalProcessing(minimal_rule) =>
      if minimal_rule.matches(bom.processes()) {
        RuleEvaluation::new(
          rule_id~,
          status=RuleStatus::Failed,
          reason="a forbidden minimal operation is present",
          evidence~,
        )
      } else {
        RuleEvaluation::new(
          rule_id~,
          status=RuleStatus::Passed,
          reason="no forbidden minimal operation is present",
          evidence~,
        )
      }
  }
}

///|
fn rule_label(rule : @rules.OriginRule) -> String {
  match rule {
    @rules.OriginRule::CompleteAcquisition(id) => id
    @rules.OriginRule::TariffShift(_) => "tariff-shift"
    @rules.OriginRule::RegionalValueContent(rvc_rule) => rvc_rule.id
    @rules.OriginRule::Processing(process_rule) => process_rule.id
    @rules.OriginRule::MinimalProcessing(minimal_rule) => minimal_rule.id
  }
}

///|
pub fn Evaluator::evaluate(
  bom : Bom,
  agreement : @core.AgreementVersion,
  rules : Array[@rules.OriginRule],
) -> Decision {
  let evaluations : Array[RuleEvaluation] = []
  let missing : Array[String] = []
  try bom.validate() catch {
    _ => missing.push("bom.graph")
  } noraise {
    _ => ()
  }
  for rule in rules {
    let evaluation = evaluate_rule(bom, agreement, rule_label(rule), rule)
    evaluations.push(evaluation)
    if evaluation.status == RuleStatus::Missing {
      for field in unknown_materials(bom.materials()) {
        if !missing.contains(field) {
          missing.push(field)
        }
      }
      if evaluation.reason == "root product is missing" {
        missing.push("bom.root_product")
      }
    }
  }
  let mut has_failed = false
  let mut has_missing = missing.length() > 0
  for evaluation in evaluations {
    if evaluation.status == RuleStatus::Failed {
      has_failed = true
    }
    if evaluation.status == RuleStatus::Missing {
      has_missing = true
    }
  }
  let final_status = if has_failed {
    @core.DecisionStatus::NotQualified
  } else if has_missing {
    @core.DecisionStatus::InsufficientInformation
  } else {
    @core.DecisionStatus::Qualified
  }
  Decision::new(final_status~, evaluations~, missing~)
}
