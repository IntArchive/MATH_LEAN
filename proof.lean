import Mathlib
open Set

/-- If `U ∩ A = ∅`, then `A ⊆ Uᶜ`. -/
lemma subset_compl_of_inter_eq_empty
    {α : Type*}
    {U A : Set α}
    (hUA : U ∩ A = ∅) :
    A ⊆ Uᶜ := by
  intro x hxA hxU
  have hx : x ∈ U ∩ A := ⟨hxU, hxA⟩
  rw [hUA] at hx
  exact hx

/-- If `U` is open and `A ⊆ Uᶜ`, then `closure A ⊆ Uᶜ`. -/
lemma closure_subset_compl_of_open
    {α : Type*} [TopologicalSpace α]
    {U A : Set α}
    (hU : IsOpen U)
    (hA : A ⊆ Uᶜ) :
    closure A ⊆ Uᶜ :=
  closure_minimal hA hU.isClosed_compl

/-- If `closure A ⊆ Uᶜ`, then `U ∩ closure A = ∅`. -/
lemma inter_closure_eq_empty_of_subset_compl
    {α : Type*} [TopologicalSpace α]-- ← added this instance
    {U A : Set α}
    (hclosure : closure A ⊆ Uᶜ) :
    U ∩ closure A = ∅ := by
  ext x
  constructor
  · intro hx
    exact False.elim ((hclosure hx.2) hx.1)
  · intro hx
    cases hx

/-- If `U` is open and `U ∩ A = ∅`, then `U ∩ closure A = ∅`. -/
theorem inter_closure_eq_empty_of_open
    {α : Type*} [TopologicalSpace α]
    {U A : Set α}
    (hU : IsOpen U) (hUA : U ∩ A = ∅) :
    U ∩ closure A = ∅ :=
  inter_closure_eq_empty_of_subset_compl
    (closure_subset_compl_of_open hU
      (subset_compl_of_inter_eq_empty hUA))
