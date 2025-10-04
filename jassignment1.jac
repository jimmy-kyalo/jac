"""Calculator app demonstrating: graph, obj, scale-agnostic executors, and a mock yLLM explainer."""

class ValueObj {
	def init(self: ValueObj, name: str, value = None) {
		self.name = name;
		self.value = value;
	}

	def set(self: ValueObj, v) {
		self.value = v;
	}

	def get(self: ValueObj) {
		return self.value;
	}
}


class Node {
	def init(self: Node, id: str, op: str, inputs: list) {
		self.id = id;
		self.op = op;
		self.inputs = inputs; # list of refs: either "obj:<name>" or node id
		self.value = None;
	}
}


class Graph {
	def init(self: Graph) {
		self.nodes = {};
		self.objs = {};
	}

	def register_obj(self: Graph, obj: ValueObj) {
		self.objs[obj.name] = obj;
	}

	def add_node(self: Graph, node: Node) {
		self.nodes[node.id] = node;
	}

	def get_ref_value(self: Graph, ref: str) {
		# if ref starts with obj:, look up object; else treat as node id
		if ref.startswith("obj:") {
			name = ref.split(":", 2)[1];
			if name in self.objs {
				return self.objs[name].get();
			}
			raise RuntimeError(f"Unknown obj '{name}'");
		} else {
			if ref in self.nodes {
				return self.nodes[ref].value;
			}
			raise RuntimeError(f"Unknown node '{ref}'");
		}
	}

	def evaluate(self: Graph, target_id: str, executor) {
		# simple topological evaluation (recursive)
		if target_id not in self.nodes {
			raise RuntimeError(f"Target node '{target_id}' not found in graph");
		}

		def eval_node(nid: str) {
			node = self.nodes[nid];
			if node.value is not None {
				return node.value;
			}
			# ensure inputs are evaluated
			inputs_values = [];
			for ref in node.inputs {
				if ref.startswith("obj:") {
					inputs_values.append(self.get_ref_value(ref));
				} else {
					inputs_values.append(eval_node(ref));
				}
			}
			# delegate computation to executor (scale-agnostic)
			val = executor.exec(node, inputs_values);
			node.value = val;
			return val;
		}

		return eval_node(target_id);
	}

	def reset_values(self: Graph) {
		for k in self.nodes.keys() {
			self.nodes[k].value = None;
		}
	}
}


class Executor {
	def init(self: Executor) {
		# abstract base
	}

	def exec(self: Executor, node: Node, inputs: list) {
		raise NotImplementedError("Executor subclasses must implement exec") ;
	}
}


class LocalExecutor(Executor) {
	def exec(self: LocalExecutor, node: Node, inputs: list) {
		op = node.op;
		# support simple arithmetic ops
		if op == "const" {
			return inputs[0];
		} elif op == "add" {
			return inputs[0] + inputs[1];
		} elif op == "sub" {
			return inputs[0] - inputs[1];
		} elif op == "mul" {
			return inputs[0] * inputs[1];
		} elif op == "div" {
			# simple zero-check
			if inputs[1] == 0 {
				raise RuntimeError("Division by zero");
			}
			return inputs[0] / inputs[1];
		} elif op == "neg" {
			return -inputs[0];
		} elif op == "pow" {
			return inputs[0] ** inputs[1];
		}
		raise RuntimeError(f"Unsupported op '{op}' in LocalExecutor");
	}
}


class RemoteExecutor(Executor) {
	def init(self: RemoteExecutor) {
		# In a real system this would talk to a remote worker. Here we mock.
		self.delegate = LocalExecutor();
	}
"""Calculator app demonstrating: graph, obj, scale-agnostic executors, and a mock yLLM explainer."""

class ValueObj {
	def init(self: ValueObj, name: str, value = None) {
		self.name = name;
		self.value = value;
	}

	def set(self: ValueObj, v) {
		self.value = v;
	}

	def get(self: ValueObj) {
		return self.value;
	}
}


class Node {
	def init(self: Node, id: str, op: str, inputs: list) {
		self.id = id;
		self.op = op;
		self.inputs = inputs; # list of refs: either "obj:<name>" or node id
		self.value = None;
	}
}


class Graph {
	def init(self: Graph) {
		self.nodes = {};
		self.objs = {};
	}

	def register_obj(self: Graph, obj: ValueObj) {
		self.objs[obj.name] = obj;
	}

	def add_node(self: Graph, node: Node) {
		self.nodes[node.id] = node;
	}

	def get_ref_value(self: Graph, ref: str) {
		# if ref starts with obj:, look up object; else treat as node id
		if ref.startswith("obj:") {
			name = ref.split(":", 2)[1];
			if name in self.objs {
				return self.objs[name].get();
			}
			raise RuntimeError(f"Unknown obj '{name}'");
		} else {
			if ref in self.nodes {
				return self.nodes[ref].value;
			}
			raise RuntimeError(f"Unknown node '{ref}'");
		}
	}

	def evaluate(self: Graph, target_id: str, executor) {
		# simple topological evaluation (recursive)
		if target_id not in self.nodes {
			raise RuntimeError(f"Target node '{target_id}' not found in graph");
		}

		def eval_node(nid: str) {
			node = self.nodes[nid];
			if node.value is not None {
				return node.value;
			}
			# ensure inputs are evaluated
			inputs_values = [];
			for ref in node.inputs {
				if ref.startswith("obj:") {
					inputs_values.append(self.get_ref_value(ref));
				} else {
					inputs_values.append(eval_node(ref));
				}
			}
			# delegate computation to executor (scale-agnostic)
			val = executor.exec(node, inputs_values);
			node.value = val;
			return val;
		}

		return eval_node(target_id);
	}

	def reset_values(self: Graph) {
		for k in self.nodes.keys() {
			self.nodes[k].value = None;
		}
	}
}


class Executor {
	def init(self: Executor) {
		# abstract base
	}

	def exec(self: Executor, node: Node, inputs: list) {
		raise NotImplementedError("Executor subclasses must implement exec") ;
	}
}


class LocalExecutor(Executor) {
	def exec(self: LocalExecutor, node: Node, inputs: list) {
		op = node.op;
		# support simple arithmetic ops
		if op == "const" {
			return inputs[0];
		} elif op == "add" {
			return inputs[0] + inputs[1];
		} elif op == "sub" {
			return inputs[0] - inputs[1];
		} elif op == "mul" {
			return inputs[0] * inputs[1];
		} elif op == "div" {
			# simple zero-check
			if inputs[1] == 0 {
				raise RuntimeError("Division by zero");
			}
			return inputs[0] / inputs[1];
		} elif op == "neg" {
			return -inputs[0];
		} elif op == "pow" {
			return inputs[0] ** inputs[1];
		}
		raise RuntimeError(f"Unsupported op '{op}' in LocalExecutor");
	}
}


class RemoteExecutor(Executor) {
	def init(self: RemoteExecutor) {
		# In a real system this would talk to a remote worker. Here we mock.
		self.delegate = LocalExecutor();
	}

	def exec(self: RemoteExecutor, node: Node, inputs: list) {
		print(f"[RemoteExecutor] executing node {node.id} op={node.op}");
		# mock network latency or offload by delegating to local exec
		return self.delegate.exec(node, inputs);
	}
}


class yLLM {
	def init(self: yLLM, name: str = "yLLM-mock") {
		self.name = name;
	}

	def explain(self: yLLM, graph: Graph, target_id: str) {
		lines = [];
		lines.append(f"Explanation by {self.name}:");
		if target_id not in graph.nodes {
			lines.append("Target node not found in graph.");
			return "\n".join(lines);
		}
		# walk dependencies and describe operations
		visited = set();

		def describe(nid: str) {
			if nid in visited {
				return;
			}
			visited.add(nid);
			node = graph.nodes[nid];
			# describe inputs first
			for ref in node.inputs {
				if not ref.startswith("obj:") {
					describe(ref);
				}
			}
			inp_desc = [];
			for ref in node.inputs {
				if ref.startswith("obj:") {
					name = ref.split(":", 2)[1];
					val = graph.objs[name].get();
					inp_desc.append(f"{name}={val}");
				} else {
					inp_desc.append(f"{ref}");
				}
			}
			lines.append(f"Node {nid}: op={node.op}, inputs=[{', '.join(inp_desc)}], computed={node.value}");
		}

		describe(target_id);
		# final summary
		lines.append(f"Final target: {target_id} = {graph.nodes[target_id].value}");
		return "\n".join(lines);
	}
}


with entry: __main__ {
	# Build a sample computation: (a + b) * (c - d) / e
	graph = Graph();

	a = ValueObj("a", 2);
	b = ValueObj("b", 3);
	c = ValueObj("c", 10);
	d = ValueObj("d", 4);
	e = ValueObj("e", 2);

	graph.register_obj(a);
	graph.register_obj(b);
	graph.register_obj(c);
	graph.register_obj(d);
	graph.register_obj(e);

	# nodes: n1 = a + b, n2 = c - d, n3 = n1 * n2, n4 = n3 / e
	n1 = Node("n1", "add", ["obj:a", "obj:b"]);
	n2 = Node("n2", "sub", ["obj:c", "obj:d"]);
	n3 = Node("n3", "mul", ["n1", "n2"]);
	n4 = Node("n4", "div", ["n3", "obj:e"]);

	graph.add_node(n1);
	graph.add_node(n2);
	graph.add_node(n3);
	graph.add_node(n4);

	# Choose an executor (Local or Remote)
	local = LocalExecutor();
	remote = RemoteExecutor();

	# Evaluate with local executor
	graph.reset_values();
	result_local = graph.evaluate("n4", local);
	print(f"Result (LocalExecutor): {result_local}");

	# Get an explanation via the mock yLLM
	explainer = yLLM("yLLM-calculator-v1");
	explanation = explainer.explain(graph, "n4");
	print("--- Explanation ---");
	print(explanation);

	# Demonstrate scale-agnostic swap: evaluate again with remote executor (mock)
	graph.reset_values();
	result_remote = graph.evaluate("n4", remote);
	print(f"Result (RemoteExecutor mock): {result_remote}");

	print("Done.");
}

