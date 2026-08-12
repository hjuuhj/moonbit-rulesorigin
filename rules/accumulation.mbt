///|
pub(all) struct AccumulationPolicy {
  mode : @core.AccumulationMode
  members : Array[String]
}

///|
pub fn AccumulationPolicy::new(
  mode~ : @core.AccumulationMode,
  members~ : Array[String],
) -> AccumulationPolicy {
  { mode, members }
}

///|
fn contains_member(members : Array[String], region : String) -> Bool {
  for candidate in members {
    if candidate == region {
      return true
    }
  }
  false
}

///|
pub fn AccumulationPolicy::allows(
  self : AccumulationPolicy,
  region~ : String,
  supplier_region~ : String,
) -> Bool {
  match self.mode {
    @core.AccumulationMode::None => region == supplier_region
    @core.AccumulationMode::Bilateral
    | @core.AccumulationMode::Regional
    | @core.AccumulationMode::CrossBorderProcessing =>
      contains_member(self.members, region) &&
      contains_member(self.members, supplier_region)
  }
}
