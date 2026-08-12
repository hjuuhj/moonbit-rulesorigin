///|
pub(all) struct BomEdge {
  parent : String
  child : String
  quantity : Int
  value_units : Int
}

///|
pub(all) struct Bom {
  root : String
  mut nodes : Map[String, String]
  mut products : Map[String, @core.Product]
  mut materials : Map[String, @core.MaterialNode]
  mut processes : Map[String, @core.ProcessStep]
  mut edges : Array[BomEdge]
  order : Array[String]
}

///|
pub fn Bom::new(root~ : String) -> Bom {
  {
    root,
    nodes: Default::default(),
    products: Default::default(),
    materials: Default::default(),
    processes: Default::default(),
    edges: [],
    order: [],
  }
}

///|
pub fn Bom::add_product(
  self : Bom,
  product : @core.Product,
) -> Unit raise GraphError {
  self.add_node(product.id, "product")
  self.products[product.id] = product
  if product.id != self.root && self.order.length() == 0 {
    self.order.push(product.id)
  }
}

///|
pub fn Bom::add_material(
  self : Bom,
  material : @core.MaterialNode,
) -> Unit raise GraphError {
  self.add_node(material.id, "material")
  self.materials[material.id] = material
}

///|
pub fn Bom::add_process(
  self : Bom,
  process : @core.ProcessStep,
) -> Unit raise GraphError {
  if self.processes.contains(process.id) {
    raise GraphError::InvalidEdge("duplicate process: {process.id}")
  }
  if !self.nodes.contains(process.node_id) {
    raise GraphError::UnknownNode(process.node_id)
  }
  self.processes[process.id] = process
}

///|
pub fn Bom::root_product(self : Bom) -> @core.Product? {
  self.products.get(self.root)
}

///|
pub fn Bom::material(self : Bom, id : String) -> @core.MaterialNode? {
  self.materials.get(id)
}

///|
pub fn Bom::processes(self : Bom) -> Array[@core.ProcessStep] {
  self.processes.values().collect()
}

///|
pub fn Bom::edges(self : Bom) -> Array[BomEdge] {
  self.edges.copy()
}

///|
pub fn Bom::materials(self : Bom) -> Array[@core.MaterialNode] {
  self.materials.values().collect()
}

///|
fn Bom::add_node(
  self : Bom,
  id : String,
  kind : String,
) -> Unit raise GraphError {
  if self.nodes.contains(id) {
    raise GraphError::DuplicateNode(id)
  }
  self.nodes[id] = kind
  self.order.push(id)
}

///|
pub fn Bom::add_edge(
  self : Bom,
  parent~ : String,
  child~ : String,
  quantity~ : Int,
  value_units~ : Int,
) -> Unit raise GraphError {
  if !self.nodes.contains(parent) {
    raise GraphError::UnknownNode(parent)
  }
  if !self.nodes.contains(child) {
    raise GraphError::UnknownNode(child)
  }
  if parent == child || quantity < 0 || value_units < 0 {
    raise GraphError::InvalidEdge("{parent}->{child}")
  }
  self.edges.push({ parent, child, quantity, value_units })
}

///|
pub fn Bom::validate(self : Bom) -> Unit raise GraphError {
  if !self.nodes.contains(self.root) {
    raise GraphError::WrongRoot(self.root)
  }
  ignore(self.topological_order())
}

///|
pub fn Bom::topological_order(self : Bom) -> Array[String] raise GraphError {
  let incoming : Map[String, Int] = Default::default()
  let outgoing : Map[String, Array[String]] = Default::default()
  for id, _ in self.nodes {
    incoming[id] = 0
    outgoing[id] = []
  }
  for edge in self.edges {
    incoming[edge.child] = incoming[edge.child] + 1
    outgoing[edge.parent].push(edge.child)
  }
  let ready : Array[String] = []
  for id in self.order {
    if incoming[id] == 0 {
      ready.push(id)
    }
  }
  let result : Array[String] = []
  let mut index = 0
  while index < ready.length() {
    let node = ready[index]
    index = index + 1
    result.push(node)
    for child in outgoing[node] {
      incoming[child] = incoming[child] - 1
      if incoming[child] == 0 {
        ready.push(child)
      }
    }
  }
  if result.length() != self.nodes.length() {
    let cycle_nodes : Array[String] = []
    for id in self.order {
      if incoming[id] > 0 {
        cycle_nodes.push(id)
      }
    }
    raise GraphError::Cycle(cycle_nodes)
  }
  let reversed = result.rev()
  reversed
}
