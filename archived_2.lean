import Mathlib.Topology.MetricSpace.Basic
import Mathlib.Data.Set.Basic
/-!
# Disjoint Open Balls in a Metric Space

## Statement
Given a metric space (X, d), x y : X, and radii r₁ r₂ : ℝ such that
  • y ∉ B(x, r₁)   ⟺  d(x, y) ≥ r₁
  • x ∉ B(y, r₂)   ⟺  d(y, x) ≥ r₂

Prove:  B(x, r₁/2) ∩ B(y, r₂/2) = ∅

## Proof sketch
Suppose z ∈ B(x, r₁/2) ∩ B(y, r₂/2). Then:
  d(x,z) < r₁/2   and   d(y,z) < r₂/2
Triangle inequality gives:
  d(x,y) ≤ d(x,z) + d(z,y) < r₁/2 + r₂/2 ≤ d(x,y)  — contradiction.

## Key API notes (Mathlib)
  `Metric.mem_ball  : z ∈ ball x r ↔ dist z x < r`   (point first, center second)
  `Metric.mem_ball' : z ∈ ball x r ↔ dist x z < r`   (center first, point second)
-/

open Metric Set

variable {X : Type*} [MetricSpace X]

/-! ### Helper Lemmas -/

/--
**Lemma 1**: If y ∉ B(x, r) then r ≤ d(x, y).

Proof: `ball x r = {z | dist z x < r}`, so y ∉ ball x r means ¬(dist y x < r),
i.e. dist y x ≥ r.  Symmetry of d gives d(x,y) ≥ r.
-/
lemma le_dist_of_not_mem_ball {x y : X} {r : ℝ} (h : y ∉ ball x r) :
    r ≤ dist x y := by
  -- `mem_ball` unfolds to `dist y x < r`; negating gives `dist y x ≥ r`
  have hyx : r ≤ dist y x := by
    simpa [mem_ball, not_lt] using h
  -- flip via symmetry of the metric
  rwa [dist_comm] at hyx

/--
**Lemma 2**: If z ∈ B(x, r₁/2) and z ∈ B(y, r₂/2) then d(x,y) < r₁/2 + r₂/2.

Proof: d(x,z) < r₁/2 and d(y,z) < r₂/2; triangle inequality closes the goal.
-/
lemma dist_lt_sum_halves {x y z : X} {r₁ r₂ : ℝ}
    (hxz : z ∈ ball x (r₁ / 2))
    (hzy : z ∈ ball y (r₂ / 2)) :
    dist x y < r₁ / 2 + r₂ / 2 := by
  -- mem_ball' : z ∈ ball x r ↔ dist x z < r  (center on the left of dist)
  have h1 : dist x z < r₁ / 2 := mem_ball'.mp hxz
  have h2 : dist y z < r₂ / 2 := mem_ball'.mp hzy
  -- d(x,y) ≤ d(x,z) + d(z,y)
  have tri : dist x y ≤ dist x z + dist z y := dist_triangle x z y
  -- d(z,y) = d(y,z) < r₂/2; combine with linarith
  linarith [dist_comm y z]

/--
**Lemma 3** (arithmetic): r₁ ≤ D and r₂ ≤ D → r₁/2 + r₂/2 ≤ D.
-/
lemma half_sum_le_of_both_le {r₁ r₂ D : ℝ} (h₁ : r₁ ≤ D) (h₂ : r₂ ≤ D) :
    r₁ / 2 + r₂ / 2 ≤ D := by linarith

/-! ### Main Theorem -/

/--
**Main theorem**: y ∉ B(x,r₁) and x ∉ B(y,r₂) imply B(x, r₁/2) ∩ B(y, r₂/2) = ∅.
-/
theorem ball_half_inter_empty
    {x y : X} {r₁ r₂ : ℝ}
    (hy_not : y ∉ ball x r₁)
    (hx_not : x ∉ ball y r₂) :
    ball x (r₁ / 2) ∩ ball y (r₂ / 2) = ∅ := by
  -- Step 1: y ∉ B(x,r₁) ⟹ r₁ ≤ d(x,y)
  have h₁ : r₁ ≤ dist x y :=
    le_dist_of_not_mem_ball hy_not
  -- Step 2: x ∉ B(y,r₂) ⟹ r₂ ≤ d(y,x) = d(x,y)
  have h₂ : r₂ ≤ dist x y := by
    have hyx : r₂ ≤ dist y x := le_dist_of_not_mem_ball hx_not
    rwa [dist_comm] at hyx
  -- Step 3: arithmetic consequence — r₁/2 + r₂/2 ≤ d(x,y)
  have hge : r₁ / 2 + r₂ / 2 ≤ dist x y :=
    half_sum_le_of_both_le h₁ h₂
  -- Step 4: prove the set equality by showing membership is always False
  ext z
  simp only [mem_inter_iff, mem_empty_iff_false, iff_false, not_and]
  -- Goal: z ∈ ball x (r₁/2) → z ∉ ball y (r₂/2)
  intro hzx hzy
  -- Step 5: if z is in both half-balls, triangle ineq gives d(x,y) < r₁/2 + r₂/2
  have hlt : dist x y < r₁ / 2 + r₂ / 2 :=
    dist_lt_sum_halves hzx hzy
  -- Step 6: contradicts Step 3
  linarith

/-! ### Corollary: pointwise formulation -/

/--
**Corollary**: No point z can simultaneously satisfy d(x,z) < r₁/2 and d(y,z) < r₂/2.
-/
lemma no_point_in_both_half_balls
    {x y : X} {r₁ r₂ : ℝ}
    (hy_not : y ∉ ball x r₁)
    (hx_not : x ∉ ball y r₂)
    (z : X) :
    ¬ (dist x z < r₁ / 2 ∧ dist y z < r₂ / 2) := by
  intro ⟨hxz, hyz⟩
  -- Convert distance bounds to ball membership using mem_ball'
  have hmem : z ∈ ball x (r₁ / 2) ∩ ball y (r₂ / 2) :=
    ⟨mem_ball'.mpr hxz, mem_ball'.mpr hyz⟩
  -- The intersection is empty by the main theorem
  rw [ball_half_inter_empty hy_not hx_not] at hmem
  -- z ∈ ∅ is absurd
  exact Set.notMem_empty z hmem


