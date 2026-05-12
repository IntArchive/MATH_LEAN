-- import Mathlib
-- open Set

-- -- theorem inter_closure_eq_empty_of_open
-- --     {α : Type*} [TopologicalSpace α]
-- --     {U A : Set α}
-- --     (hU : IsOpen U) (hUA : U ∩ A = ∅) :
-- --     U ∩ closure A = ∅ := by
-- --   have hA : A ⊆ Uᶜ := by
-- --     intro x hx
-- --     have h : x ∉ U := by
-- --       intro hx'
-- --       have h' : x ∈ U ∩ A := Set.mem_inter hx' hx
-- --       rw [hUA] at h'
-- --       exact h'
-- --     exact h
-- --   have h_closure : closure A ⊆ Uᶜ := by
-- --     have h1 : A ⊆ Uᶜ := hA
-- --     have h2 : closure A ⊆ Uᶜ := by
-- --       -- Use the fact that the closure of A is contained in the closure of Uᶜ
-- --       have h3 : IsClosed Uᶜ := isClosed_compl_iff.mpr hU
-- --       have h4 : A ⊆ Uᶜ := h1
-- --       have h5 : closure A ⊆ closure (Uᶜ) := closure_mono h4
-- --       have h6 : closure (Uᶜ) = Uᶜ := by
-- --         -- Since Uᶜ is closed, the closure of Uᶜ is Uᶜ itself
-- --         exact?
-- --       rw [h6] at h5
-- --       exact h5
-- --     exact h2
-- --   have h_main : U ∩ closure A = ∅ := by
-- --     apply Set.eq_empty_of_subset_empty
-- --     intro x hx
-- --     have h1 : x ∈ U := hx.1
-- --     have h2 : x ∈ closure A := hx.2
-- --     have h3 : x ∈ Uᶜ := h_closure h2
-- --     have h4 : x ∉ U := h3
-- --     exact h4 h1
-- --   exact h_main


-- -- theorem square_equation_solution {x y : ℝ} (h : x ^ 2 + y ^ 2 = 2 * x - 4 * y - 5) : x + y = -1 := by
-- --   have h₁ : (x - 1)^2 + (y + 2)^2 = 0 := by
-- --     have h₂ : x ^ 2 + y ^ 2 = 2 * x - 4 * y - 5 := h
-- --     have h₃ : (x - 1) ^ 2 + (y + 2) ^ 2 = 0 := by
-- --       nlinarith [sq_nonneg (x - 1 + (y + 2)), sq_nonneg (x - 1 - (y + 2)),
-- --         sq_nonneg (x + y + 1), sq_nonneg (x + y - 1)]
-- --     exact h₃

-- --   have h₂ : x = 1 := by
-- --     have h₃ : (x - 1) ^ 2 + (y + 2) ^ 2 = 0 := h₁
-- --     have h₄ : (x - 1) ^ 2 = 0 := by
-- --       nlinarith [sq_nonneg (y + 2), sq_nonneg (x - 1)]
-- --     have h₅ : x - 1 = 0 := by
-- --       nlinarith
-- --     have h₆ : x = 1 := by linarith
-- --     exact h₆

-- --   have h₃ : y = -2 := by
-- --     have h₄ : (x - 1) ^ 2 + (y + 2) ^ 2 = 0 := h₁
-- --     have h₅ : (y + 2) ^ 2 = 0 := by
-- --       nlinarith [sq_nonneg (x - 1), sq_nonneg (y + 2)]
-- --     have h₆ : y + 2 = 0 := by
-- --       nlinarith
-- --     have h₇ : y = -2 := by linarith
-- --     exact h₇

-- --   have h₄ : x + y = -1 := by
-- --     rw [h₂, h₃]
-- --     <;> norm_num
-- --     <;> linarith
-- --   exact h₄


import Mathlib.Topology.Basic
import Mathlib.Data.Set.Basic
open Topology

variable {X : Type*} [TopologicalSpace X]
variable {U A : Set X}

/-- If U is open and disjoint from A, then U is also disjoint from the closure of A. -/
theorem disjoint_of_open_and_disjoint_of_closure (hU : IsOpen U) (h : U ∩ A = ∅) :
    U ∩ closure A = ∅ := by
  -- We prove the set is empty by showing no element belongs to it.
  rw [Set.not_nonempty_iff_eq_empty]
  intro x ⟨hxU, hxcl⟩
  -- Since x ∈ closure A, every open neighbourhood of x meets A.
  -- In particular, U is an open neighbourhood of x.
  rw [mem_closure_iff] at hxcl
  specialize hxcl U hU hxU
  -- This gives a point y in U ∩ A, contradicting the assumption that U ∩ A = ∅.
  rcases hxcl with ⟨y, hyA, hyU⟩
  -- Combine hyU and hyA to get y ∈ U ∩ A, then use the disjointness hypothesis.
  have : y ∈ U ∩ A := ⟨hyU, hyA⟩
  rw [h] at this
  exact Set.not_mem_empty y this
