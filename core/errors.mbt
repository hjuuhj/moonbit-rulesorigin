///|
pub(all) suberror InputError {
  EmptyIdentifier(String)
  NegativeValue(String)
  InvalidCode(String)
  InvalidDate(String)
  InvalidPercentage(String)
} derive(Debug, Eq)

///|
pub fn InputError::message(self : InputError) -> String {
  match self {
    EmptyIdentifier(field) => "empty identifier: " + field
    NegativeValue(field) => "negative value: " + field
    InvalidCode(value) => "invalid code: " + value
    InvalidDate(value) => "invalid date: " + value
    InvalidPercentage(value) => "invalid percentage: " + value
  }
}

///|
pub fn validate_identifier(
  value : String,
  field : String,
) -> String raise InputError {
  if value == "" {
    raise InputError::EmptyIdentifier(field)
  }
  value
}

///|
fn validate_non_negative(value : Int, field : String) -> Int raise InputError {
  if value < 0 {
    raise InputError::NegativeValue(field)
  }
  value
}

///|
pub fn validate_code(value : String) -> String raise InputError {
  if value == "" {
    raise InputError::InvalidCode(value)
  }
  for c in value {
    if !((c >= '0' && c <= '9') || c == '.') {
      raise InputError::InvalidCode(value)
    }
  }
  value
}

///|
pub fn validate_date(value : String) -> String raise InputError {
  if value.length() != 10 {
    raise InputError::InvalidDate(value)
  }
  value
}
