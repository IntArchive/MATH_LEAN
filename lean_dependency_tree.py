#!/usr/bin/env python3
"""Build and visualize a lightweight dependency tree for Lean4 theorems.

What this script does
---------------------
- Finds a theorem/lemma declaration in a Lean file.
- Extracts its parameters, assumptions, and proof-side lemma references.
- Recursively expands referenced lemmas by searching the current project and
  optionally the Mathlib source tree.
- Draws the result as a rooted tree.

Important limitation
--------------------
This is a pragmatic source-based analyzer, not a full Lean elaborator.
It works well on many typical theorem/proof blocks, including the example in
this chat, but it does not replace Lean's kernel or elaborator.
For maximum precision, you would normally combine this with Lean-generated
information (for example via a custom Lean command or server plugin).

Usage
-----
python lean_dependency_tree.py \
    --file path/to/MyFile.lean \
    --root inter_closure_eq_empty_of_open \
    --project-root . \
    --mathlib-root .lake/packages/mathlib/Mathlib \
    --out tree.png

If --root is omitted, the last theorem/lemma in the file is used.

Dependencies
------------
- Python 3.10+
- matplotlib

Optional:
- if you want a better layout, you can install networkx and adapt the drawer,
  but this script intentionally stays standard-library-only + matplotlib.
"""

from __future__ import annotations

import argparse
import dataclasses
import os
import re
from pathlib import Path
from typing import Dict, Iterable, List, Optional, Sequence, Set, Tuple


DECL_START_RE = re.compile(
    r"(?m)^(?P<indent>\s*)(?:private\s+)?(?:lemma|theorem|def|example)\s+(?P<name>[A-Za-z_][\w'.]*)\b"
)
# TOP_DECL_RE = re.compile(
#     r"(?m)^\s*(?:private\s+)?(?:lemma|theorem|def|example|structure|inductive|class|abbrev)\b"
# )

# KEYWORDS = {
#     "by",
#     "exact",
#     "apply",
#     "intro",
#     "intros",
#     "have",
#     "let",
#     "show",
#     "from",
#     "simpa",
#     "rw",
#     "rwa",
#     "constructor",
#     "cases",
#     "rcases",
#     "obtain",
#     "refine",
#     "suffices",
#     "fun",
#     "calc",
#     "assumption",
#     "simp",
#     "norm_num",
#     "linarith",
#     "ring",
#     "omega",
#     "tauto",
#     "trivial",
#     "ext",
#     "aesop",
#     "dsimp",
#     "fsimp",
#     "match",
#     "exists",
#     "all_goals",
#     "first",
#     "solve_by_elim",
#     "use",
#     "clear",
#     "rename_i",
#     "subst",
#     "revert",
#     "generalize",
#     "constructor",
#     "simp_all",
#     "haveI",
#     "exact?",
#     "apply?",
# }

NAME_RE = re.compile(r"[A-Za-z_][\w'.]*")
PROOF_DEP_RE = re.compile(
    r"\b(?:exact|apply|from|simpa(?:\s+using)?|rw|rwa|have|suffices)\b[^\n;]*?\b([A-Za-z_][\w'.]*)"
)
TERM_DEP_RE = re.compile(r"[:=]\s*([A-Za-z_][\w'.]*)")
USING_RE = re.compile(r"\busing\s+([A-Za-z_][\w'.]*)")


@dataclasses.dataclass
class Declaration:
    name: str
    kind: str
    file: Path
    start: int
    end: int
    raw: str
    header: str
    body: str


@dataclasses.dataclass
class TreeNode:
    label: str
    kind: str = "node"
    source: Optional[Declaration] = None
    children: List["TreeNode"] = dataclasses.field(default_factory=list)

    def add(self, child: "TreeNode") -> None:
        self.children.append(child)


def strip_comments(text: str) -> str:
    """Remove line and block comments while preserving line count reasonably well."""
    out: List[str] = []
    i = 0
    n = len(text)
    depth = 0
    while i < n:
        if i + 1 < n and text[i : i + 2] == "/-":
            depth += 1
            out.append("  ")
            i += 2
            while i < n and depth > 0:
                if i + 1 < n and text[i : i + 2] == "/-":
                    depth += 1
                    out.append("  ")
                    i += 2
                elif i + 1 < n and text[i : i + 2] == "-/":
                    depth -= 1
                    out.append("  ")
                    i += 2
                else:
                    out.append("\n" if text[i] == "\n" else " ")
                    i += 1
            continue
        if i + 1 < n and text[i : i + 2] == "--":
            # Skip to end of line.
            while i < n and text[i] != "\n":
                out.append(" ")
                i += 1
            continue
        out.append(text[i])
        i += 1
    return "".join(out)


def find_declarations(text: str, file: Path) -> List[Declaration]:
    """Extract theorem/lemma/def/example blocks by a line-based heuristic."""
    clean = strip_comments(text)
    matches = list(DECL_START_RE.finditer(clean))
    decls: List[Declaration] = []
    for idx, m in enumerate(matches):
        start = m.start()
        end = matches[idx + 1].start() if idx + 1 < len(matches) else len(clean)
        raw = text[start:end].rstrip()
        kind = re.match(r"\s*(?:private\s+)?(lemma|theorem|def|example)", clean[start:], re.M)
        kind_str = kind.group(1) if kind else "theorem"
        # Split header/body at the first := or := by.
        split_pos = None
        for pat in (r":=\s*by\b", r":=", r"where\b"):
            mm = re.search(pat, clean[start:end])
            if mm:
                split_pos = start + mm.start()
                break
        if split_pos is None:
            split_pos = end
        header = text[start:split_pos].strip()
        body = text[split_pos:end].strip()
        decls.append(
            Declaration(
                name=m.group("name"),
                kind=kind_str,
                file=file,
                start=start,
                end=end,
                raw=raw,
                header=header,
                body=body,
            )
        )
    return decls


class DeclarationIndex:
    def __init__(self, roots: Sequence[Path]):
        self.roots = [r for r in roots if r.exists()]
        self.by_name: Dict[str, Declaration] = {}
        self.all_decls: List[Declaration] = []
        self._build()

    def _build(self) -> None:
        seen_files: Set[Path] = set()
        for root in self.roots:
            if root.is_file() and root.suffix == ".lean":
                files = [root]
            else:
                files = sorted(p for p in root.rglob("*.lean") if p.is_file())
            for path in files:
                if path in seen_files:
                    continue
                seen_files.add(path)
                try:
                    text = path.read_text(encoding="utf-8", errors="ignore")
                except OSError:
                    continue
                decls = find_declarations(text, path)
                for d in decls:
                    self.all_decls.append(d)
                    # Keep first occurrence; the project-local file is usually more relevant.
                    self.by_name.setdefault(d.name, d)

    def resolve(self, name: str) -> Optional[Declaration]:
        return self.by_name.get(name)


def parse_binders(header: str) -> Tuple[List[str], List[str], List[str], List[str]]:
    """Return explicit params, assumptions, typeclass binders, and theorem name line.

    This is a heuristic parser that looks at binder chunks like:
    {α : Type*}
    (hUA : U ∩ A = ∅)
    [TopologicalSpace α]
    """
    # Remove the declaration keyword and theorem name.
    s = header.strip()
    s = re.sub(r"^(?:private\s+)?(?:lemma|theorem|def|example)\s+[A-Za-z_][\w'.]*\s*", "", s)

    binders: List[str] = []
    current = []
    depth = 0
    for ch in s:
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth = max(0, depth - 1)
        current.append(ch)
    # Split conservatively by spaces between closed binder chunks.
    # We only want complete chunks wrapped in {...}, (...), [...].
    chunks = re.findall(r"\{[^{}]*\}|\([^()]*\)|\[[^\[\]]*\]", s, flags=re.S)
    if not chunks:
        return [], [], [], []

    params: List[str] = []
    assumptions: List[str] = []
    typeclasses: List[str] = []
    others: List[str] = []

    for chunk in chunks:
        chunk_str = " ".join(chunk.split())
        if chunk.startswith("{"):
            params.append(chunk_str)
        elif chunk.startswith("["):
            typeclasses.append(chunk_str)
        elif chunk.startswith("("):
            # Distinguish assumptions from parameters via whether a ':' is present.
            if ":" in chunk_str:
                assumptions.append(chunk_str)
            else:
                params.append(chunk_str)
        else:
            others.append(chunk_str)
    return params, assumptions, typeclasses, others


def proof_text(decl: Declaration) -> str:
    s = decl.body.strip()
    if s.startswith(":="):
        s = s[2:].strip()
    if s.startswith("by"):
        s = s[2:].strip()
    return s


def extract_dependencies(decl: Declaration, index: DeclarationIndex) -> List[str]:
    """Heuristically extract theorem/lemma names used in the proof."""
    body = proof_text(decl)
    if not body:
        return []

    local_names = set()
    params, assumptions, typeclasses, _ = parse_binders(decl.header)
    for item in params + assumptions + typeclasses:
        for tok in NAME_RE.findall(item):
            local_names.add(tok)
    # Add theorem name itself to avoid self-reference.
    local_names.add(decl.name)

    candidates: List[str] = []
    patterns = [PROOF_DEP_RE, TERM_DEP_RE, USING_RE]
    for pat in patterns:
        for m in pat.finditer(body):
            candidates.append(m.group(1))

    # Also scan for any declared names appearing in the body.
    # This catches simple term proofs like: closure_minimal hA hU.isClosed_compl
    for name in index.by_name.keys():
        if name in local_names:
            continue
        # Avoid tiny/very generic names that produce noise.
        if len(name) < 4:
            continue
        if re.search(rf"\b{re.escape(name)}\b", body):
            candidates.append(name)

    # Deduplicate while keeping order.
    seen: Set[str] = set()
    deps: List[str] = []
    for name in candidates:
        if name in seen or name in local_names:
            continue
        seen.add(name)
        deps.append(name)
    return deps


def build_tree(
    root_decl: Declaration,
    index: DeclarationIndex,
    max_depth: int = 50,
    _stack: Optional[List[str]] = None,
) -> TreeNode:
    if _stack is None:
        _stack = []

    node = TreeNode(label=f"{root_decl.kind} {root_decl.name}", kind=root_decl.kind, source=root_decl)
    params, assumptions, typeclasses, _ = parse_binders(root_decl.header)

    # Layer 1: parameters / assumptions / typeclass instances.
    for p in params:
        node.add(TreeNode(label=f"param {p}", kind="param"))
    for a in assumptions:
        node.add(TreeNode(label=f"assumption {a}", kind="assumption"))
    for tc in typeclasses:
        node.add(TreeNode(label=f"instance {tc}", kind="instance"))

    if max_depth <= 0:
        return node

    deps = extract_dependencies(root_decl, index)
    for dep in deps:
        if dep in _stack:
            node.add(TreeNode(label=f"{dep} (cycle)", kind="cycle"))
            continue
        dep_decl = index.resolve(dep)
        if dep_decl is None:
            node.add(TreeNode(label=f"lemma {dep} (external / unresolved)", kind="external"))
            continue
        # Recurse into the lemma/theorem body.
        child = build_tree(dep_decl, index, max_depth=max_depth - 1, _stack=_stack + [root_decl.name])
        child.label = f"{dep_decl.kind} {dep_decl.name}"
        node.add(child)
    return node


def tree_to_levels(root: TreeNode) -> List[List[TreeNode]]:
    levels: List[List[TreeNode]] = []
    queue: List[Tuple[TreeNode, int]] = [(root, 0)]
    while queue:
        node, depth = queue.pop(0)
        if depth >= len(levels):
            levels.append([])
        levels[depth].append(node)
        for child in node.children:
            queue.append((child, depth + 1))
    return levels

def layout_tree(root: TreeNode) -> Dict[int, Tuple[float, float]]:
    """Return a node-position map using a left-to-right layout."""
    pos: Dict[int, Tuple[float, float]] = {}
    x_cursor = 0.0

    VERTICAL_GAP = 7.0      # controls vertical spacing (between siblings)
    HORIZONTAL_GAP = 1.0    # controls horizontal spacing (depth direction)

    def dfs(node: TreeNode, depth: int) -> float:
        nonlocal x_cursor

        if not node.children:
            y = x_cursor
            x = depth * HORIZONTAL_GAP
            pos[id(node)] = (x, -y)
            x_cursor += VERTICAL_GAP
            return y

        child_ys = [dfs(c, depth + 1) for c in node.children]
        y = sum(child_ys) / len(child_ys)
        x = depth * HORIZONTAL_GAP
        pos[id(node)] = (x, -y)
        return y

    dfs(root, 0)
    return pos


def draw_tree(root: TreeNode, out_path: Path, title: Optional[str] = None) -> None:
    import matplotlib.pyplot as plt

    pos = layout_tree(root)
    fig_h = max(32, 1.2 * (1 + len(tree_to_levels(root))))
    fig_w = max(32, 1.4 * (1 + max(len(level) for level in tree_to_levels(root))))
    fig, ax = plt.subplots(figsize=(fig_w, fig_h))
    ax.axis("off")
    if title:
        ax.set_title(title, fontsize=14)

    # Draw edges first.
    def draw_edges(node: TreeNode):
        x0, y0 = pos[id(node)]
        for child in node.children:
            x1, y1 = pos[id(child)]
            ax.plot([x0, x1], [y0, y1], linewidth=1.0)
            draw_edges(child)

    draw_edges(root)

    # Draw nodes.
    def draw_nodes(node: TreeNode):
        x, y = pos[id(node)]
        bbox = dict(boxstyle="round,pad=0.35", facecolor="white", edgecolor="black", linewidth=1)
        if node.kind == "assumption":
            bbox = dict(boxstyle="round,pad=0.35", facecolor="#fff4d6", edgecolor="black", linewidth=1)
        elif node.kind == "param":
            bbox = dict(boxstyle="round,pad=0.35", facecolor="#e8f3ff", edgecolor="black", linewidth=1)
        elif node.kind == "instance":
            bbox = dict(boxstyle="round,pad=0.35", facecolor="#eef9e8", edgecolor="black", linewidth=1)
        elif node.kind == "external":
            bbox = dict(boxstyle="round,pad=0.35", facecolor="#f4f4f4", edgecolor="gray", linewidth=1)
        elif node.kind == "cycle":
            bbox = dict(boxstyle="round,pad=0.35", facecolor="#ffd9d9", edgecolor="black", linewidth=1)
        ax.text(x, y, node.label, ha="center", va="center", fontsize=9, bbox=bbox)
        for child in node.children:
            draw_nodes(child)

    draw_nodes(root)
    ax.set_ylim(min(y for _, y in pos.values()) - 1.0, 1.0)
    ax.set_xlim(-1.0, max(x for x, _ in pos.values()) + 1.0)
    fig.tight_layout()
    fig.savefig(out_path, dpi=220, bbox_inches="tight")
    plt.close(fig)


def find_last_decl(text: str, file: Path) -> Optional[Declaration]:
    decls = find_declarations(text, file)
    return decls[-1] if decls else None


def locate_project_roots(file: Path, project_root: Optional[Path], mathlib_root: Optional[Path]) -> List[Path]:
    roots: List[Path] = []
    if project_root is not None:
        roots.append(project_root)
    else:
        roots.append(file.parent)
    if mathlib_root is not None:
        roots.append(mathlib_root)
    return roots


def main() -> None:
    parser = argparse.ArgumentParser(description="Build and draw Lean theorem dependency trees.")
    parser.add_argument("--file", required=True, type=Path, help="Lean file to analyze")
    parser.add_argument("--root", type=str, default=None, help="Root theorem/lemma name")
    parser.add_argument("--project-root", type=Path, default=None, help="Project root to search for Lean files")
    parser.add_argument("--mathlib-root", type=Path, default=None, help="Mathlib source root (e.g. .lake/packages/mathlib/Mathlib)")
    parser.add_argument("--out", type=Path, default=Path("lean_dependency_tree.png"), help="Output image path")
    parser.add_argument("--max-depth", type=int, default=20, help="Maximum recursion depth")
    args = parser.parse_args()

    file_text = args.file.read_text(encoding="utf-8", errors="ignore")
    local_decls = find_declarations(file_text, args.file)
    if not local_decls:
        raise SystemExit(f"No theorem/lemma/def/example declarations found in {args.file}")

    if args.root is None:
        root_decl = local_decls[-1]
    else:
        root_decl = next((d for d in local_decls if d.name == args.root), None)
        if root_decl is None:
            raise SystemExit(f"Root declaration '{args.root}' not found in {args.file}")

    roots = locate_project_roots(args.file, args.project_root, args.mathlib_root)
    index = DeclarationIndex(roots)

    # Ensure the current file's declarations win over any duplicated imported names.
    for d in local_decls:
        index.by_name[d.name] = d

    tree = build_tree(root_decl, index, max_depth=args.max_depth)
    draw_tree(tree, args.out, title=f"Lean dependency tree: {root_decl.name}")
    print(f"Saved tree to: {args.out}")


if __name__ == "__main__":
    main()
