import Mathlib.Topology.Basic
import Mathlib.Topology.Closure
open Set



example {X : Type _} [TopologicalSpace X] {U A : Set X} {x : X} (h1 : x ∈ U) (h : U ⊆ A) : x ∈ A := by
  exact h h1

example {X : Type _} [TopologicalSpace X] {U A : Set X} (hU : IsOpen U) (h : U ∩ A = ∅) : U ∩ closure A = ∅ := by
  -- A is contained in the complement of U because U and A are disjoint
  have hA_subset_compl : A ⊆ Compl.compl U := by
     intro x hx hxU
     have hx_inter : x ∈ U ∩ A := And.intro hxU hx
     rw [h] at hx_inter
     exact hx_inter.elim
  -- The complement of U is closed because U is open
  have h_compl_closed : IsClosed (Uᶜ) := hU.isClosed_compl
  -- The closure of A is the smallest closed set containing A, so it lies inside Uᶜ
  have h_closure_subset : closure A ⊆ Uᶜ := closure_minimal hA_subset_compl h_compl_closed
  -- Hence U and the closure of A are disjoint
  apply Set.eq_empty_iff_forall_notMem.mpr
  intro x hx
  rcases hx with ⟨hxU, hx_cl⟩
  have hx_compl : x ∈ Uᶜ := h_closure_subset hx_cl
  exact hx_compl hxU
/- -/
