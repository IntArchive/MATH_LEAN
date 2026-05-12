-- import Mathlib.Topology.Basic
-- import Mathlib.Topology.Closure
--
-- variable {X : Type*} [TopologicalSpace X]
-- variable {A U : Set X}
--
-- /--
-- Given U is an open set and U ∩ A = ∅.
-- Prove that U ∩ closure A = ∅.
-- -/
-- theorem open_disjoint_closure (hU : IsOpen U) (h_disjoint : U ∩ A = ∅) : U ∩ closure A = ∅ := by
--   -- Since U ∩ A = ∅, we know that A is a subset of the complement of U.
--   have hA_sub_Uc : A ⊆ Uᶜ := by
--     intro a ha hu
--     -- If a were in U, it would be in U ∩ A, which is empty.
--     have h_in : a ∈ U ∩ A := ⟨hu, ha⟩
--     rw [h_disjoint] at h_in
--     exact h_in
--   -- Since U is open, its complement Uᶜ is closed.
--   have hUc_closed : IsClosed Uᶜ := hU.isClosed_compl
--   -- The closure of A is the smallest closed set containing A.
--   -- Therefore, closure A is also a subset of Uᶜ.
--   have h_closure_sub_Uc : closure A ⊆ Uᶜ := closure_minimal hA_sub_Uc hUc_closed
--   -- Now we show that U ∩ closure A is empty.
--   apply Set.eq_empty_of_subset_empty
--   intro x hx
--   have hx_U : x ∈ U := hx.1
--   have hx_closure : x ∈ closure A := hx.2
--   -- Since x is in closure A, it must be in Uᶜ.
--   have hx_Uc : x ∈ Uᶜ := h_closure_sub_Uc hx_closure
--   -- But x is in U and in Uᶜ, which is a contradiction.
--   exact hx_Uc hx_U
--

-- import Mathlib
-- open Set

-- /-- If `U` is open and `U ∩ A = ∅`, then `U ∩ closure A = ∅`. -/
-- theorem inter_closure_eq_empty_of_open
--     {α : Type*} [TopologicalSpace α]
--     {U A : Set α}
--     (hU : IsOpen U) (hUA : U ∩ A = ∅) :
--     U ∩ closure A = ∅ := by
--   -- First, show that `A ⊆ Uᶜ`.
--   have hA : A ⊆ Uᶜ := by
--     intro x hxA hxU
--     have hx : x ∈ U ∩ A := ⟨hxU, hxA⟩
--     rw [hUA] at hx
--     exact hx
--   -- Since `Uᶜ` is closed and contains `A`, it also contains `closure A`.
--   have hclosure : closure A ⊆ Uᶜ := by
--     exact closure_minimal hA hU.isClosed_compl
--   -- Hence `U` and `closure A` are disjoint.
--   ext x
--   constructor
--   · intro hx
--     exact False.elim ((hclosure hx.2) hx.1)
--   · intro hx
--     cases hx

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

-- import Mathlib

-- variable {n : Type*} [Fintype n] [DecidableEq n]
-- variable {R : Type*} [CommRing R]

-- /-!
-- ## Helper: IsUnit is preserved under transposition for square matrices

-- A matrix `M` is invertible if and only if `Mᵀ` is, because
-- `det(Mᵀ) = det(M)` (and a matrix is a unit iff its det is a unit).
-- -/
-- private theorem isUnit_transpose_iff {M : Matrix n n R} :
--     IsUnit Mᵀ ↔ IsUnit M := by
--   simp only [Matrix.isUnit_iff_isUnit_det, Matrix.det_transpose]

-- /-!
-- ## Main theorem: σ(A) = σ(Aᵀ)

-- The spectrum of a square matrix coincides with the spectrum of its transpose.
-- -/
-- theorem Matrix.spectrum_eq_spectrum_transpose (A : Matrix n n R) :
--     spectrum R Aᵀ = spectrum R A := by
--   ext μ
--   simp only [spectrum.mem_iff, not_iff_not]
--   -- Key algebraic identity: (A - μ·1)ᵀ = Aᵀ - μ·1
--   -- because the identity matrix is symmetric: 1ᵀ = 1
--   have transpose_char_matrix :
--       Aᵀ - algebraMap R (Matrix n n R) μ • 1 =
--       (A  - algebraMap R (Matrix n n R) μ • 1)ᵀ := by
--     simp [Matrix.transpose_sub, Matrix.transpose_smul, Matrix.transpose_one]
--   -- Rewrite using the identity, then apply det invariance
--   rw [transpose_char_matrix, isUnit_transpose_iff]
