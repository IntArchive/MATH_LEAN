import Mathlib
import Mathlib.Data.Set.Basic

open Set Metric

/-! ### Auxiliary lemmas -/

lemma dist_ge_of_not_mem_ball {X : Type*} [MetricSpace X]
    {x y : X} {r : ℝ} (h : y ∉ ball x r) : r ≤ dist x y := by
  by_contra! hlt
  exact h (by
    rw [mem_ball, dist_comm]
    exact hlt)

lemma dist_lt_of_mem_ball {X : Type*} [MetricSpace X]
    {x z : X} {r : ℝ} (h : z ∈ ball x r) : dist x z < r := by
  simpa [mem_ball] using h

lemma dist_symm_lt_of_mem_ball {X : Type*} [MetricSpace X]
    {x z : X} {r : ℝ} (h : z ∈ ball x r) : dist z x < r := by
  simpa [mem_ball, dist_comm] using h

lemma dist_xy_lt_sum {X : Type*} [MetricSpace X]
    {x y z : X} {r₁ r₂ : ℝ}
    (hx : dist x z < r₁ / 2) (hy : dist z y < r₂ / 2) :
    dist x y < (r₁ / 2) + (r₂ / 2) := by
  have := dist_triangle x z y
  linarith

/-! ### Main theorem -/

theorem ball_disjoint {X : Type*} [MetricSpace X]
    {x y : X} {r₁ r₂ : ℝ}
    (h1 : y ∉ ball x r₁) (h2 : x ∉ ball y r₂) :
    ball x (r₁ / 2) ∩ ball y (r₂ / 2) = ∅ := by
  apply eq_empty_of_forall_notMem
  intro z hz
  rcases hz with ⟨hzx, hzy⟩
  -- Convert membership to distance bounds
  have hx : dist x z < r₁ / 2 :=
    dist_lt_of_mem_ball hzx
  have hy : dist z y < r₂ / 2 :=
    dist_symm_lt_of_mem_ball hzy
  -- Triangle inequality bound
  have hxy_lt : dist x y < (r₁ / 2) + (r₂ / 2) :=
    dist_xy_lt_sum hx hy
  -- Lower bounds from assumptions
  have hxy_ge₁ : r₁ ≤ dist x y :=
    dist_ge_of_not_mem_ball h1
  have hxy_ge₂ : r₂ ≤ dist x y :=
    by
      -- same lemma, but note direction
      have := dist_ge_of_not_mem_ball h2
      simpa [dist_comm] using this
  -- Contradiction
  linarith
