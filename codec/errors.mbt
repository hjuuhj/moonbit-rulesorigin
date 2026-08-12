///|
pub(all) suberror CodecError {
  Json(String)
  InvalidValue(String, String)
  Core(String)
  Graph(String)
  Rule(String)
} derive(Debug, Eq)

///|
pub fn CodecError::message(self : CodecError) -> String {
  match self {
    Json(message) => "json: " + message
    InvalidValue(field, value) => "invalid " + field + ": " + value
    Core(message) => "core: " + message
    Graph(message) => "graph: " + message
    Rule(message) => "rule: " + message
  }
}
