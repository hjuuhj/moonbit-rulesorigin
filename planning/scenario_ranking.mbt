///|
pub(all) struct CandidateRanking {
  candidate_id : String
  qualified : Bool
  rank : Int
  score : Int
  risk : Int
  cost : Int
  rvc : Int
} derive(Debug, Eq)

///|
pub fn CandidateRanking::label(self : CandidateRanking) -> String {
  self.rank.to_string() +
  "." +
  self.candidate_id +
  " score=" +
  self.score.to_string() +
  " risk=" +
  self.risk.to_string()
}

///|
pub fn CandidateRanking::is_preferred(self : CandidateRanking) -> Bool {
  self.rank == 1 && self.qualified
}

///|
fn candidate_score(candidate : ScenarioResult) -> Int {
  let qualification = if candidate.qualified { 100000 } else { 0 }
  let risk_penalty = candidate.risk_score() * 100
  let cost_bonus = if candidate.value_delta_units < 0 {
    -candidate.value_delta_units
  } else {
    0
  }
  qualification + candidate.rvc_basis_points + cost_bonus - risk_penalty
}

///|
fn ranking_for(candidate : ScenarioResult, rank : Int) -> CandidateRanking {
  {
    candidate_id: candidate.substitution_id,
    qualified: candidate.qualified,
    rank,
    score: candidate_score(candidate),
    risk: candidate.risk_score(),
    cost: candidate.cost_score(),
    rvc: candidate.rvc_basis_points,
  }
}

///|
pub fn ScenarioPortfolio::ranking(
  self : ScenarioPortfolio,
) -> Array[CandidateRanking] {
  let ordered = self.candidates.copy()
  for i in 0..<ordered.length() {
    for j in (i + 1)..<ordered.length() {
      if candidate_score(ordered[j]) > candidate_score(ordered[i]) {
        let item = ordered[i]
        ordered[i] = ordered[j]
        ordered[j] = item
      }
    }
  }
  let result : Array[CandidateRanking] = []
  for index, candidate in ordered {
    result.push(ranking_for(candidate, index + 1))
  }
  result
}

///|
pub fn ScenarioPortfolio::rank_lines(self : ScenarioPortfolio) -> Array[String] {
  let result : Array[String] = []
  for ranking in self.ranking() {
    result.push(ranking.label())
  }
  result
}

///|
pub fn ScenarioPortfolio::preferred(
  self : ScenarioPortfolio,
) -> CandidateRanking? {
  let rankings = self.ranking()
  if rankings.length() == 0 {
    None
  } else {
    Some(rankings[0])
  }
}

///|
pub fn ScenarioPortfolio::qualified_ranking(
  self : ScenarioPortfolio,
) -> Array[CandidateRanking] {
  let result : Array[CandidateRanking] = []
  for ranking in self.ranking() {
    if ranking.qualified {
      result.push(ranking)
    }
  }
  result
}

///|
pub fn ScenarioPortfolio::rank_of(
  self : ScenarioPortfolio,
  candidate_id : String,
) -> Int {
  for ranking in self.ranking() {
    if ranking.candidate_id == candidate_id {
      return ranking.rank
    }
  }
  0
}

///|
pub fn ScenarioPortfolio::score_of(
  self : ScenarioPortfolio,
  candidate_id : String,
) -> Int {
  for ranking in self.ranking() {
    if ranking.candidate_id == candidate_id {
      return ranking.score
    }
  }
  0
}

///|
pub fn ScenarioPortfolio::ranking_summary(self : ScenarioPortfolio) -> String {
  let rankings = self.ranking()
  if rankings.length() == 0 {
    return "ranking:empty"
  }
  let preferred = rankings[0]
  "ranking:preferred=" +
  preferred.candidate_id +
  ";qualified=" +
  self.qualified_ranking().length().to_string() +
  ";total=" +
  rankings.length().to_string()
}

///|
pub fn ScenarioPortfolio::has_safe_choice(self : ScenarioPortfolio) -> Bool {
  for ranking in self.ranking() {
    if ranking.qualified && ranking.risk == 0 {
      return true
    }
  }
  false
}

///|
pub fn ScenarioPortfolio::risk_ceiling(
  self : ScenarioPortfolio,
  maximum : Int,
) -> Array[CandidateRanking] {
  let result : Array[CandidateRanking] = []
  for ranking in self.ranking() {
    if ranking.risk <= maximum {
      result.push(ranking)
    }
  }
  result
}

///|
pub fn ScenarioPortfolio::cost_floor(
  self : ScenarioPortfolio,
  maximum : Int,
) -> Array[CandidateRanking] {
  let result : Array[CandidateRanking] = []
  for ranking in self.ranking() {
    if ranking.cost <= maximum {
      result.push(ranking)
    }
  }
  result
}
