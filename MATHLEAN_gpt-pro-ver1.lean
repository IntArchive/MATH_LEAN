import Mathlib

open scoped Interval
open MeasureTheory

noncomputable section

def a (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

/-- Lean's `xn 0` is the textbook's `x₁`. -/
def xn (n : ℕ) (t : ℝ) : ℝ :=
  max (-1) (min 1 (-((n : ℝ) + 1) * t))

def rho (f g : ℝ → ℝ) : ℝ :=
  ∫ t in (-1 : ℝ)..1, |f t - g t|

def RhoCauchy (u : ℕ → ℝ → ℝ) : Prop :=
  ∀ ε > 0, ∃ N : ℕ, ∀ m ≥ N, ∀n ≥ N, rho (u m) (u n) < ε

def RhoConvergesTo (u : ℕ → ℝ → ℝ) (x : ℝ → ℝ) : Prop :=
  ∀ ε > 0, ∃ N : ℕ, ∀ n ≥ N, rho (u n) x < ε

theorem continuous_xn (n : ℕ) : Continuous (xn n) := by
  unfold xn
  continuity

theorem abs_xn_le_one (n : ℕ) (t : ℝ) : |xn n t| ≤ 1 := by
  refine abs_le.mpr ?_
  constructor
  · unfold xn
    exact le_max_left _ _
  · unfold xn
    exact max_le (by norm_num) (min_le_left _ _)

theorem a_antitone : Antitone a := by
  intro m n hmn
  dsimp [a]
  have hm : 0 < (m : ℝ) + 1 := by positivity
  have hmn' : (m : ℝ) + 1 ≤ (n : ℝ) + 1 := by
    exact_mod_cast Nat.succ_le_succ hmn
  exact one_div_le_one_div_of_le hm hmn'

theorem a_le_one (n : ℕ) : a n ≤ 1 := by
  dsimp [a]
  have h1 : (1 : ℝ) ≤ (n : ℝ) + 1 := by positivity
  simpa using (one_div_le_one_div_of_le (show 0 < (1 : ℝ) by positivity) h1)

theorem xn_eq_one_of_le_neg_a {n : ℕ} {t : ℝ} (h : t ≤ - a n) : xn n t = 1 := by
  have hpos : 0 < (n : ℝ) + 1 := by positivity
  have h' : ((n : ℝ) + 1) * t ≤ ((n : ℝ) + 1) * (- a n) := by
    exact mul_le_mul_of_nonneg_left h (le_of_lt hpos)
  have h'' : ((n : ℝ) + 1) * (- a n) = -1 := by
    field_simp [a, hpos.ne']
  have h1 : (1 : ℝ) ≤ -((n : ℝ) + 1) * t := by
    nlinarith
  unfold xn
  simp [min_eq_left h1]

theorem xn_eq_neg_one_of_a_le {n : ℕ} {t : ℝ} (h : a n ≤ t) : xn n t = -1 := by
  have hpos : 0 < (n : ℝ) + 1 := by positivity
  have h' : ((n : ℝ) + 1) * a n ≤ ((n : ℝ) + 1) * t := by
    exact mul_le_mul_of_nonneg_left h (le_of_lt hpos)
  have h'' : ((n : ℝ) + 1) * a n = 1 := by
    field_simp [a, hpos.ne']
  have h1 : -((n : ℝ) + 1) * t ≤ (-1 : ℝ) := by
    nlinarith
  unfold xn
  have hmin : min (1 : ℝ) (-((n : ℝ) + 1) * t) = -((n : ℝ) + 1) * t := by
    exact min_eq_right (le_trans h1 (by norm_num))
  simp [hmin, max_eq_left h1]

theorem support_sub_xn_subset {m n : ℕ} (hmn : m ≤ n) :
    Function.support (fun t => |xn m t - xn n t|) ⊆ Set.Ioc (- a m) (a m) := by
  intro t ht
  have hleftzero : t ≤ - a m → |xn m t - xn n t| = 0 := by
    intro htm
    have hneg : - a m ≤ - a n := by
      have : a n ≤ a m := a_antitone hmn
      nlinarith
    have htn : t ≤ - a n := le_trans htm hneg
    rw [xn_eq_one_of_le_neg_a htm, xn_eq_one_of_le_neg_a htn]
    norm_num
  have hrightzero : a m ≤ t → |xn m t - xn n t| = 0 := by
    intro htm
    have htn : a n ≤ t := le_trans (a_antitone hmn) htm
    rw [xn_eq_neg_one_of_a_le htm, xn_eq_neg_one_of_a_le htn]
    norm_num
  constructor
  · by_contra hle

exact ht (hleftzero hle)
  · by_contra hgt
    exact ht (hrightzero (le_of_not_gt hgt))

theorem support_sub_xn_subset_big {m n : ℕ} (hmn : m ≤ n) :
    Function.support (fun t => |xn m t - xn n t|) ⊆ Set.Ioc (-1 : ℝ) 1 := by
  intro t ht
  have hsmall := support_sub_xn_subset hmn ht
  constructor
  · have hneg : (-1 : ℝ) ≤ - a m := by
      nlinarith [a_le_one m]
    exact lt_of_le_of_lt hneg hsmall.1
  · exact le_trans hsmall.2 (a_le_one m)

theorem rho_xn_le_of_le {m n : ℕ} (hmn : m ≤ n) :
    rho (xn m) (xn n) ≤ 4 / ((m : ℝ) + 1) := by
  let f : ℝ → ℝ := fun t => |xn m t - xn n t|
  have hfcont : Continuous f := by
    simpa [f] using ((continuous_xn m).sub (continuous_xn n)).abs
  have hfint : IntervalIntegrable f volume (- a m) (a m) := by
    exact hfcont.continuousOn.intervalIntegrable
  have h2int : IntervalIntegrable (fun _ : ℝ => (2 : ℝ)) volume (- a m) (a m) := by
    exact continuous_const.continuousOn.intervalIntegrable
  have hsupp1 : Function.support f ⊆ Set.Ioc (- a m) (a m) := by
    simpa [f] using support_sub_xn_subset hmn
  have hsupp2 : Function.support f ⊆ Set.Ioc (-1 : ℝ) 1 := by
    simpa [f] using support_sub_xn_subset_big hmn
  have hEq1 : ∫ t in (- a m)..(a m), f t = ∫ t, f t := by
    simpa using
      (intervalIntegral.integral_eq_integral_of_support_subset (μ := volume) hsupp1)
  have hEq2 : ∫ t in (-1 : ℝ)..1, f t = ∫ t, f t := by
    simpa using
      (intervalIntegral.integral_eq_integral_of_support_subset (μ := volume) hsupp2)
  have hab : - a m ≤ a m := by
    have hapos : 0 ≤ a m := by
      dsimp [a]
      positivity
    nlinarith
  have hbound : ∀ t ∈ Set.Icc (- a m) (a m), f t ≤ 2 := by
    intro t ht
    dsimp [f]
    calc
      |xn m t - xn n t| ≤ |xn m t| + |xn n t| := by
        simpa using abs_sub_le (xn m t) (xn n t)
      _ ≤ 1 + 1 := by
        have hm1 := abs_xn_le_one m t
        have hn1 := abs_xn_le_one n t
        linarith
      _ = 2 := by norm_num
  calc
    rho (xn m) (xn n) = ∫ t in (- a m)..(a m), f t := by
      unfold rho
      rw [hEq2, ← hEq1]
    _ ≤ ∫ t in (- a m)..(a m), (2 : ℝ) := by
      exact intervalIntegral.integral_mono_on hab hfint h2int hbound
    _ = ((a m) - (- a m)) * 2 := by
      simp
    _ = 4 / ((m : ℝ) + 1) := by
      have hm : ((m : ℝ) + 1) ≠ 0 := by positivity
      field_simp [a, hm]
      ring

theorem xn_rhoCauchy : RhoCauchy xn := by
  intro ε hε
  obtain ⟨N, hN⟩ := exists_nat_one_div_lt (show 0 < ε / 4 by positivity)
  refine ⟨N, ?_⟩
  intro m n hm hn
  have hεN : 4 / ((N : ℝ) + 1) < ε := by
    nlinarith
  by_cases hmn : m ≤ n
  · have hρ : rho (xn m) (xn n) ≤ 4 / ((m : ℝ) + 1) := rho_xn_le_of_le hmn
    have hmono : 4 / ((m : ℝ) + 1) ≤ 4 / ((N : ℝ) + 1) := by
      have hpos : 0 < (N : ℝ) + 1 := by positivity
      have hmN : (N : ℝ) + 1 ≤ (m : ℝ) + 1 := by
        exact_mod_cast Nat.succ_le_succ hm

have hinv : 1 / ((m : ℝ) + 1) ≤ 1 / ((N : ℝ) + 1) := by
        exact one_div_le_one_div_of_le hpos hmN
      nlinarith
    exact lt_of_le_of_lt (le_trans hρ hmono) hεN
  · have hnm : n ≤ m := le_of_not_ge hmn
    have hρ : rho (xn m) (xn n) ≤ 4 / ((n : ℝ) + 1) := by
      calc
        rho (xn m) (xn n) = rho (xn n) (xn m) := by
          simp [rho, abs_sub_comm]
        _ ≤ 4 / ((n : ℝ) + 1) := rho_xn_le_of_le hnm
    have hmono : 4 / ((n : ℝ) + 1) ≤ 4 / ((N : ℝ) + 1) := by
      have hpos : 0 < (N : ℝ) + 1 := by positivity
      have hnN : (N : ℝ) + 1 ≤ (n : ℝ) + 1 := by
        exact_mod_cast Nat.succ_le_succ hn
      have hinv : 1 / ((n : ℝ) + 1) ≤ 1 / ((N : ℝ) + 1) := by
        exact one_div_le_one_div_of_le hpos hnN
      nlinarith
    exact lt_of_le_of_lt (le_trans hρ hmono) hεN

theorem xn_not_rhoConvergesTo
    {x : ℝ → ℝ} (hx : ContinuousOn x (Set.Icc (-1 : ℝ) 1)) :
    ¬ RhoConvergesTo xn x := by
  -- 1. use continuity of x at 0 to get δ > 0 with
  --    |x t - x 0| < 1/2 whenever |t| < δ;
  -- 2. apply convergence with ε = δ/4 to get N;
  -- 3. choose k with a k < δ/2 using `exists_nat_one_div_lt`,
  --    then take n := N + k;
  -- 4. if 0 ≤ x 0, integrate on [a n, δ], where xn n = -1 and
  --    |xn n t - x t| ≥ 1/2;
  -- 5. if x 0 ≤ 0, integrate on [-δ, -a n], where xn n = 1 and
  --    |xn n t - x t| ≥ 1/2;
  -- 6. in both cases, `rho (xn n) x ≥ δ/4`, contradiction.
