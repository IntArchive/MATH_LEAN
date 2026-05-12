import os
import sys
import re
from collections import defaultdict
from pathlib import Path
from typing import Dict, List, Optional, Set

import matplotlib.pyplot as plt
import networkx as nx
from tree_sitter import Language, Parser
import ctypes

# ----------------------------------------------------------------------
# 1. Setup tree-sitter with Lean grammar
# ----------------------------------------------------------------------
# Load the compiled shared library
lib = ctypes.cdll.LoadLibrary("build/lean.so")

# Get the language function pointer
# The function name follows the pattern: tree_sitter_{language_name}
lib.tree_sitter_lean.restype = ctypes.c_void_p

# Pass the function pointer to Language
LEAN_LANGUAGE = Language(lib.tree_sitter_lean())

# Create parser
parser = Parser(LEAN_LANGUAGE)

# ----------------------------------------------------------------------
# 2. Known tactic names (used to filter out false dependencies)
# ----------------------------------------------------------------------
TACTICS = {
    "intro", "intros", "have", "let", "rw", "rewrite", "simp", "exact",
    "apply", "refine", "by", "assumption", "contradiction", "cases",
    "induction", "constructor", "split", "ext", "use", "show", "suffices",
    "calc", "positivity", "linarith", "ring", "norm_num", "aesop",
    "unfold", "dsimp", "change", "set", "clear", "rename", "generalize",
    "revert", "subst", "nth_rewrite", "iterate", "repeat", "try", "fail",
    "done", "sorry", "admit", "decide", "trivial", "tauto", "omega"
}

# ----------------------------------------------------------------------
# 3. Data structures
# ----------------------------------------------------------------------
class LemmaInfo:
    """Holds information about a theorem/lemma."""
    def __init__(self, name: str, params: List[str], hypotheses: List[str],
                 used_lemmas: List[str], file_path: Path):
        self.name = name
        self.params = params
        self.hypotheses = hypotheses
        self.used_lemmas = used_lemmas
        self.file_path = file_path

class LemmaDatabase:
    """Manages loading lemma definitions on demand."""
    def __init__(self, mathlib_root: Path):
        self.mathlib_root = mathlib_root
        self.cache: Dict[str, LemmaInfo] = {}
        self.name_to_file: Dict[str, Path] = {}

    def get(self, name: str) -> Optional[LemmaInfo]:
        """Return LemmaInfo for the given name, or None if not found."""
        if name in self.cache:
            return self.cache[name]
        file = self._find_file(name)
        if file is None:
            return None
        info = self._parse_file(file)
        if info and info.name == name:
            self.cache[name] = info
            return info
        return None

    def _find_file(self, name: str) -> Optional[Path]:
        """Search for a file that defines `name`."""
        if not self.name_to_file:
            for root, _, files in os.walk(self.mathlib_root):
                for f in files:
                    if f.endswith(".lean"):
                        path = Path(root) / f
                        self._parse_file_and_index(path)
        return self.name_to_file.get(name)

    def _parse_file_and_index(self, path: Path):
        """Parse file and add all defined lemmas to the index."""
        try:
            with open(path, "r", encoding="utf-8") as f:
                code = f.read()
        except:
            return
        definitions = extract_definitions(code, path)
        for def_name, info in definitions.items():
            self.name_to_file[def_name] = path
            if def_name not in self.cache:
                self.cache[def_name] = info

    def _parse_file(self, path: Path) -> Optional[LemmaInfo]:
        """Parse a single file and return its first definition."""
        try:
            with open(path, "r", encoding="utf-8") as f:
                code = f.read()
        except:
            return None
        defs = extract_definitions(code, path)
        for info in defs.values():
            return info
        return None

# ----------------------------------------------------------------------
# 4. Tree-sitter based extraction
# ----------------------------------------------------------------------
def extract_definitions(code: str, file_path: Path) -> Dict[str, LemmaInfo]:
    """Parse Lean code with tree-sitter and return a dict name->LemmaInfo."""
    tree = parser.parse(bytes(code, "utf-8"))
    root_node = tree.root_node
    definitions = {}

    def walk(node):
        if node.type == "command":
            # Check if this is a theorem/lemma declaration
            modifier = node.child_by_field_name("modifier")
            if modifier and modifier.text.decode() in ("theorem", "lemma"):
                # Extract name
                name_node = node.child_by_field_name("name")
                if not name_node:
                    return
                name = name_node.text.decode()

                params = []
                hypotheses = []
                used_lemmas = []

                # Find the declaration node
                decl = node.child_by_field_name("declaration")
                if decl:
                    binders = decl.children_by_field_name("binder")
                    for binder in binders:
                        binder_text = binder.text.decode().strip()
                        if binder_text.startswith("{") or binder_text.startswith("("):
                            if ":" in binder_text:
                                hypotheses.append(binder_text)
                            else:
                                params.append(binder_text)
                        else:
                            params.append(binder_text)

                # Extract proof block to find used lemmas
                proof_node = node.child_by_field_name("proof")
                if proof_node:
                    identifiers = []
                    _collect_identifiers(proof_node, identifiers)
                    local_vars = _extract_local_variables(proof_node)

                    for id_node in identifiers:
                        ident = id_node.text.decode()
                        if ident in TACTICS:
                            continue
                        if ident in local_vars:
                            continue
                        if len(ident) == 1 and ident.islower():
                            continue
                        used_lemmas.append(ident)

                used_lemmas = list(dict.fromkeys(used_lemmas))
                definitions[name] = LemmaInfo(name, params, hypotheses, used_lemmas, file_path)
        for child in node.children:
            walk(child)

    walk(root_node)
    return definitions

def _collect_identifiers(node, out_list):
    """Recursively collect all identifier nodes under a given node."""
    if node.type == "identifier":
        out_list.append(node)
    for child in node.children:
        _collect_identifiers(child, out_list)

def _extract_local_variables(proof_node) -> Set[str]:
    """Extract local variable names introduced in the proof (e.g., via intro)."""
    local_vars = set()
    def walk(node):
        if node.type == "tactic":
            child = node.child_by_field_name("intro")
            if child:
                for c in child.children:
                    if c.type == "identifier":
                        local_vars.add(c.text.decode())
        for child in node.children:
            walk(child)
    walk(proof_node)
    return local_vars

# ----------------------------------------------------------------------
# 5. Recursive tree building
# ----------------------------------------------------------------------
class TreeNode:
    def __init__(self, name: str, node_type: str, info: Optional[LemmaInfo] = None):
        self.name = name
        self.type = node_type  # "root", "parameter", "hypothesis", "lemma"
        self.info = info
        self.children: List["TreeNode"] = []

    def __repr__(self):
        return f"{self.name} ({self.type})"

def build_tree(root_lemma: str, db: LemmaDatabase) -> Optional[TreeNode]:
    """Recursively build the tree starting from root_lemma."""
    info = db.get(root_lemma)
    if info is None:
        print(f"Warning: Could not find definition for {root_lemma}")
        return TreeNode(root_lemma, "lemma")

    node = TreeNode(root_lemma, "lemma", info)

    for param in info.params:
        node.children.append(TreeNode(param, "parameter"))
    for hyp in info.hypotheses:
        node.children.append(TreeNode(hyp, "hypothesis"))

    for used in info.used_lemmas:
        simple_name = used.split(".")[-1]
        child = build_tree(simple_name, db)
        if child:
            node.children.append(child)

    return node

def graph_from_tree(root: TreeNode, graph: nx.DiGraph = None, parent=None):
    if graph is None:
        graph = nx.DiGraph()
    graph.add_node(root.name, type=root.type)
    if parent is not None:
        graph.add_edge(parent, root.name)
    for child in root.children:
        graph_from_tree(child, graph, root.name)
    return graph

def visualize_tree(root: TreeNode, output_file="tree.png"):
    graph = graph_from_tree(root)
    pos = nx.spring_layout(graph)
    plt.figure(figsize=(12, 8))
    nx.draw(graph, pos, with_labels=True, node_size=3000,
            node_color="lightblue", font_size=10, font_weight="bold",
            arrows=True)
    plt.title("Dependency Tree")
    plt.savefig(output_file)
    plt.show()

# ----------------------------------------------------------------------
# 6. Main program
# ----------------------------------------------------------------------
if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python lean_dep_tree.py <target_theorem> <mathlib_root> [file_to_parse]")
        print("Example: python lean_dep_tree.py inter_closure_eq_empty_of_open /path/to/mathlib4/Mathlib example.lean")
        sys.exit(1)

    target = sys.argv[1]
    mathlib_root = Path(sys.argv[2])
    if not mathlib_root.exists():
        print(f"Mathlib root not found: {mathlib_root}")
        sys.exit(1)

    db = LemmaDatabase(mathlib_root)

    if len(sys.argv) >= 4:
        local_file = Path(sys.argv[3])
        if local_file.exists():
            with open(local_file, "r", encoding="utf-8") as f:
                local_code = f.read()
            local_defs = extract_definitions(local_code, local_file)
            for name, info in local_defs.items():
                db.cache[name] = info
                db.name_to_file[name] = local_file

    root_node = build_tree(target, db)
    if root_node is None:
        print(f"Could not find definition for {target}")
        sys.exit(1)

    visualize_tree(root_node, "dependency_tree.png")
    print("Tree saved to dependency_tree.png")
