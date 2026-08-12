///|
pub(all) enum DecisionStatus {
  Qualified
  NotQualified
  InsufficientInformation
} derive(Debug, Eq)

///|
pub(all) enum OriginStatus {
  Originating
  NonOriginating
  Unknown
} derive(Debug, Eq)

///|
pub(all) enum EvidenceStatus {
  Verified
  Declared
  Missing
  Conflicting
} derive(Debug, Eq)

///|
pub(all) enum AccumulationMode {
  None
  Bilateral
  Regional
  CrossBorderProcessing
} derive(Debug, Eq)
