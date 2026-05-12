import unittest
from pathlib import Path
from lean_dependency_tree import (
    strip_comments,
    find_declarations,
    parse_binders,
    Declaration,
    DeclarationIndex,
    extract_dependencies
)

class TestLeanDependencyTree(unittest.TestCase):
    def test_strip_comments(self):
        text = "theorem foo : a = b := by -- inline comment\n  sorry /- block \n comment -/"
        stripped = strip_comments(text)
        self.assertNotIn("--", stripped)
        self.assertNotIn("inline comment", stripped)
        self.assertNotIn("/-", stripped)
        self.assertNotIn("block", stripped)
        self.assertIn("theorem foo : a = b := by", stripped)
        self.assertIn("sorry", stripped)
        # Check that newlines are mostly preserved
        self.assertEqual(stripped.count("\n"), text.count("\n"))

    def test_parse_binders(self):
        header = "theorem my_thm {α : Type*} (hUA : U ∩ A = ∅) [TopologicalSpace α] : α"
        params, assumptions, typeclasses, others = parse_binders(header)
        
        self.assertEqual(params, ["{α : Type*}"])
        self.assertEqual(assumptions, ["(hUA : U ∩ A = ∅)"])
        self.assertEqual(typeclasses, ["[TopologicalSpace α]"])

    def test_find_declarations(self):
        lean_code = """
import Mathlib

/-! A test file -/

theorem first_thm (x : Nat) : x = x := by
  rfl

def my_def : Nat := 0
"""
        decls = find_declarations(lean_code, Path("dummy.lean"))
        self.assertEqual(len(decls), 2)
        
        self.assertEqual(decls[0].name, "first_thm")
        self.assertEqual(decls[0].kind, "theorem")
        self.assertTrue("x : Nat" in decls[0].header)
        self.assertTrue("rfl" in decls[0].body)
        
        self.assertEqual(decls[1].name, "my_def")
        self.assertEqual(decls[1].kind, "def")

if __name__ == '__main__':
    unittest.main()
