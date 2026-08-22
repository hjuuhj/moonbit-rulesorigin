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
  let chars : Array[Char] = []
  for c in value {
    chars.push(c)
  }
  if chars.length() != 10 || chars[4] != '-' || chars[7] != '-' {
    raise InputError::InvalidDate(value)
  }
  for index in 0..<chars.length() {
    if index != 4 && index != 7 && !(chars[index] >= '0' && chars[index] <= '9') {
      raise InputError::InvalidDate(value)
    }
  }
  let year = (chars[0].to_int() - '0'.to_int()) * 1000 +
    (chars[1].to_int() - '0'.to_int()) * 100 +
    (chars[2].to_int() - '0'.to_int()) * 10 +
    chars[3].to_int() -
    '0'.to_int()
  let month = (chars[5].to_int() - '0'.to_int()) * 10 +
    chars[6].to_int() -
    '0'.to_int()
  let day = (chars[8].to_int() - '0'.to_int()) * 10 +
    chars[9].to_int() -
    '0'.to_int()
  let leap = year % 400 == 0 || (year % 4 == 0 && year % 100 != 0)
  let maximum = match month {
    1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
    4 | 6 | 9 | 11 => 30
    2 => if leap { 29 } else { 28 }
    _ => 0
  }
  if year == 0 || month < 1 || month > 12 || day < 1 || day > maximum {
    raise InputError::InvalidDate(value)
  }
  value
}
