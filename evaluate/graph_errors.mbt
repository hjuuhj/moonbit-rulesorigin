///|
pub(all) suberror GraphError {
  DuplicateNode(String)
  UnknownNode(String)
  InvalidEdge(String)
  Cycle(Array[String])
  WrongRoot(String)
} derive(Debug, Eq)
