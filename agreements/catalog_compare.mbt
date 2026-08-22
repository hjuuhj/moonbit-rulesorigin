///|
pub(all) struct RuleSetDiff {
  agreement_id : String
  left_version : String
  right_version : String
  added : Array[String]
  removed : Array[String]
  changed : Array[String]
  member_changes_list : Array[String]
} derive(Debug, Eq)

///|
fn descriptor_ids(ruleset : RuleSet) -> Array[String] {
  ruleset.rule_ids()
}

///|
pub fn AgreementCatalog::compare(
  self : AgreementCatalog,
  agreement_id~ : String,
  left_version~ : String,
  right_version~ : String,
) -> RuleSetDiff {
  let left = match self.find(agreement_id~, version=left_version) {
    Some(value) => value
    None => RuleSet::empty()
  }
  let right = match self.find(agreement_id~, version=right_version) {
    Some(value) => value
    None => RuleSet::empty()
  }
  let added : Array[String] = []
  let removed : Array[String] = []
  let changed : Array[String] = []
  for id in descriptor_ids(right) {
    if !left.has_rule(id) {
      added.push(id)
    } else {
      let before = left.rule(id)
      let after = right.rule(id)
      match before {
        Some(a) =>
          match after {
            Some(b) if !a.same_as(b) => changed.push(id)
            _ => ()
          }
        None => ()
      }
    }
  }
  for id in descriptor_ids(left) {
    if !right.has_rule(id) {
      removed.push(id)
    }
  }
  let member_changes_list : Array[String] = []
  for region in right.members {
    if !left.members.contains(region) {
      member_changes_list.push("added:" + region)
    }
  }
  for region in left.members {
    if !right.members.contains(region) {
      member_changes_list.push("removed:" + region)
    }
  }
  {
    agreement_id,
    left_version,
    right_version,
    added,
    removed,
    changed,
    member_changes_list,
  }
}

///|
pub fn RuleSetDiff::added_ids(self : RuleSetDiff) -> Array[String] {
  self.added.copy()
}

///|
pub fn RuleSetDiff::removed_ids(self : RuleSetDiff) -> Array[String] {
  self.removed.copy()
}

///|
pub fn RuleSetDiff::changed_ids(self : RuleSetDiff) -> Array[String] {
  self.changed.copy()
}

///|
pub fn RuleSetDiff::member_changes(self : RuleSetDiff) -> Array[String] {
  self.member_changes_list.copy()
}

///|
pub fn RuleSetDiff::is_empty(self : RuleSetDiff) -> Bool {
  self.added.length() == 0 &&
  self.removed.length() == 0 &&
  self.changed.length() == 0 &&
  self.member_changes_list.length() == 0
}

///|
pub fn RuleSetDiff::change_count(self : RuleSetDiff) -> Int {
  self.added.length() +
  self.removed.length() +
  self.changed.length() +
  self.member_changes_list.length()
}

///|
pub fn RuleSetDiff::message(self : RuleSetDiff) -> String {
  if self.is_empty() {
    return "no rule or member changes"
  }
  "rule catalog changed in " +
  self.agreement_id +
  " from " +
  self.left_version +
  " to " +
  self.right_version
}
