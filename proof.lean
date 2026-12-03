import Mathlib
import Aesop
open Set

set_option maxHeartbeats 0

open BigOperators Real Nat Topology Rat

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

theorem lean_workbook_plus_38007 (A : Matrix (Fin 3) (Fin 3) (ℝ)) : A.trace = (Matrix.transpose A).trace := by sorry

theorem binomial_integrality (n k : ℕ) (h₁ : k ≥ 0) (h₂ : k ≤ n) : (n.factorial : ℤ) / (k.factorial * (n - k).factorial : ℤ) = (n.choose k : ℤ) := by sorry

theorem matrix_spectrum_transpose {A : Matrix (Fin n) (Fin n) α} [CommRing α] [IsDomain α] :
    {μ : α | ∃ (v : Fin n → α), v ≠ 0 ∧ A.mulVec v = μ • v} = {μ : α | ∃ (v : Fin n → α), v ≠ 0 ∧ (Matrix.transpose A).mulVec v = μ • v} := by sorry

theorem binomial_coefficient_is_integer (n k : ℕ) (h : k ≤ n) : 
    (Nat.factorial n) / (Nat.factorial k * Nat.factorial (n - k)) = Nat.choose n k := by sorry
  
theorem is_strictly_decreasing_Ln : ∀ (n : ℕ), (Real.sqrt ((n + 1 : ℕ)!)) ^ (1 / (n + 1 : ℕ)) - (Real.sqrt (n ! : ℝ)) ^ (1 / (n : ℝ)) > (Real.sqrt ((n + 2 : ℕ )!)) ^ (1 / (n + 2 : ℕ )) - (Real.sqrt ((n + 1 : ℕ )!)) ^ (1 / (n + 1 : ℝ)) := by sorry

