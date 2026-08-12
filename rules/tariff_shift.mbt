///|
pub(all) enum TariffShiftKind {
  Ctc
  Cth
  Cts
} derive(Debug, Eq)

///|
pub(all) struct TariffShiftRule {
  kind : TariffShiftKind
}

///|
pub fn TariffShiftRule::new(kind~ : TariffShiftKind) -> TariffShiftRule {
  { kind, }
}

///|
fn digits(code : String) -> Array[Char] {
  let result : Array[Char] = []
  for c in code {
    if c != '.' {
      result.push(c)
    }
  }
  result
}

///|
pub fn TariffShiftRule::matches(
  self : TariffShiftRule,
  input_code~ : String,
  output_code~ : String,
  exception~ : Bool,
) -> Bool raise @core.InputError {
  if exception {
    return false
  }
  let input = digits(@core.validate_code(input_code))
  let output = digits(@core.validate_code(output_code))
  let required = match self.kind {
    Ctc => 2
    Cth => 4
    Cts => 6
  }
  if input.length() < required || output.length() < required {
    raise @core.InputError::InvalidCode(input_code + " -> " + output_code)
  }
  for index in 0..<required {
    if input[index] != output[index] {
      return true
    }
  }
  false
}
