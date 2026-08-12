///|
test "evidence preserves source and status" {
  let evidence = try! @core.Evidence::new(
    id="decl-1",
    kind=@core.EvidenceKind::SupplierDeclaration,
    source_reference="supplier://acme/decl-1",
    provider="Acme Components",
    status=@core.EvidenceStatus::Verified,
    note="valid for 2026",
  )
  inspect(evidence.id, content="decl-1")
  inspect(evidence.source_reference, content="supplier://acme/decl-1")
  debug_inspect(evidence.status, content="Verified")
}
