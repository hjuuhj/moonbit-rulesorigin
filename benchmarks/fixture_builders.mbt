///|
pub fn BenchmarkFixture::small() -> BenchmarkFixture {
  BenchmarkFixture::new(
    name="small-real-world",
    version="2026.08",
    cases=[
      BenchmarkCase::new(
        id="phone-rvc",
        description="phone RVC threshold",
        node_count=3,
        rule_count=2,
        expected_status="qualified",
        expected_operations=6,
        values=[4000, 3000, 3000],
      ),
      BenchmarkCase::new(
        id="phone-cth",
        description="phone tariff shift",
        node_count=2,
        rule_count=3,
        expected_status="qualified",
        expected_operations=6,
        values=[5000, 5000],
      ),
      BenchmarkCase::new(
        id="phone-missing",
        description="missing declaration",
        node_count=4,
        rule_count=2,
        expected_status="insufficient_information",
        expected_operations=8,
        values=[2500, 2500, 2500, 2500],
      ),
    ],
    metadata=[("domain", "rules-of-origin"), ("currency", "minor-units")],
  )
}

///|
pub fn BenchmarkFixture::deep_bom() -> BenchmarkFixture {
  BenchmarkFixture::new(
    name="deep-multi-level-bom",
    version="2026.08",
    cases=[
      BenchmarkCase::new(
        id="assembly-1",
        description="three-level assembly",
        node_count=8,
        rule_count=4,
        expected_status="qualified",
        expected_operations=32,
        values=[1000, 1100, 1200, 1300],
      ),
    ],
    metadata=[("depth", "3"), ("purpose", "graph-regression")],
  )
}

///|
pub fn BenchmarkFixture::boundary_rvc() -> BenchmarkFixture {
  BenchmarkFixture::new(
    name="boundary-rvc",
    version="2026.08",
    cases=[
      BenchmarkCase::new(
        id="rvc-exact",
        description="exact 60 percent threshold",
        node_count=2,
        rule_count=1,
        expected_status="qualified",
        expected_operations=2,
        values=[6000, 4000],
      ),
      BenchmarkCase::new(
        id="rvc-below",
        description="one basis point below threshold",
        node_count=2,
        rule_count=1,
        expected_status="not_qualified",
        expected_operations=3,
        values=[5999, 4001],
      ),
    ],
    metadata=[("threshold_basis_points", "6000"), ("rounding", "integer")],
  )
}

///|
pub fn BenchmarkFixture::conflict_declarations() -> BenchmarkFixture {
  BenchmarkFixture::new(
    name="conflict-declarations",
    version="2026.08",
    cases=[
      BenchmarkCase::new(
        id="conflict-1",
        description="two active supplier declarations",
        node_count=3,
        rule_count=3,
        expected_status="insufficient_information",
        expected_operations=9,
        values=[1000, 2000, 7000],
      ),
      BenchmarkCase::new(
        id="conflict-2",
        description="missing evidence",
        node_count=3,
        rule_count=2,
        expected_status="insufficient_information",
        expected_operations=6,
        values=[2000, 3000, 5000],
      ),
    ],
    metadata=[("diagnostic", "conflict-and-evidence")],
  )
}

///|
pub fn BenchmarkFixture::procurement_options() -> BenchmarkFixture {
  BenchmarkFixture::new(
    name="procurement-options",
    version="2026.08",
    cases=[
      BenchmarkCase::new(
        id="option-cn",
        description="regional supplier option",
        node_count=5,
        rule_count=4,
        expected_status="qualified",
        expected_operations=20,
        values=[1500, 1500, 2000, 2000, 3000],
      ),
      BenchmarkCase::new(
        id="option-us",
        description="outside member region",
        node_count=5,
        rule_count=4,
        expected_status="not_qualified",
        expected_operations=20,
        values=[1500, 1500, 2000, 2000, 3000],
      ),
      BenchmarkCase::new(
        id="option-unknown",
        description="unknown origin option",
        node_count=5,
        rule_count=4,
        expected_status="insufficient_information",
        expected_operations=20,
        values=[1500, 1500, 2000, 2000, 3000],
      ),
    ],
    metadata=[("purpose", "sensitivity-analysis")],
  )
}
