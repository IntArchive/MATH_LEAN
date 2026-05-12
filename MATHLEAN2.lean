-- import Mathlib

-- open scoped Interval
-- open MeasureTheory

-- noncomputable section

-- def K : Set ℝ := Set.Icc (-1 : ℝ) 1

-- def InX (f : ℝ → ℝ) : Prop :=
--   ContinuousOn f K

-- def a (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

-- /-- Same function as in the statement, but written in clipped form. -/
-- def xn (n : ℕ) (t : ℝ) : ℝ :=
--   max (-1) (min 1 ((-((n : ℝ) + 1)) * t))

-- def rho (f g : ℝ → ℝ) : ℝ :=
--   ∫ t in (-1 : ℝ)..1, |f t - g t|

-- def RhoCauchy (u : ℕ → ℝ → ℝ) : Prop :=
--   ∀ ε > 0, ∃ N : ℕ, ∀ m ≥ N, ∀ n ≥ N, rho (u m) (u n) < ε

-- def RhoConvergesTo (u : ℕ → ℝ → ℝ) (x : ℝ → ℝ) : Prop :=
--   ∀ ε > 0, ∃ N : ℕ, ∀ n ≥ N, rho (u n) x < ε

-- def RhoComplete : Prop :=
--   ∀ u : ℕ → ℝ → ℝ, (∀ n, InX (u n)) → RhoCauchy u →
--     ∃ x, InX x ∧ RhoConvergesTo u x

-- /-! ### Basic facts about `xn` -/

-- theorem continuous_xn (n : ℕ) : Continuous (xn n) := by
--   have hlin : Continuous fun t : ℝ => (-((n : ℝ) + 1)) * t := by
--     simpa using (continuous_const.mul continuous_id)
--   unfold xn
--   exact continuous_const.max (continuous_const.min hlin)

-- theorem xn_inX (n : ℕ) : InX (xn n) := by
--   exact (continuous_xn n).continuousOn

-- theorem abs_xn_le_one (n : ℕ) (t : ℝ) : |xn n t| ≤ 1 := by
--   refine abs_le.mpr ?_
--   constructor
--   · unfold xn
--     exact le_max_left _ _
--   · unfold xn
--     exact max_le (by norm_num) (min_le_left _ _)

-- theorem a_antitone : Antitone a := by
--   intro m n hmn
--   dsimp [a]
--   have hm : 0 < (m : ℝ) + 1 := by positivity
--   have hmn' : (m : ℝ) + 1 ≤ (n : ℝ) + 1 := by
--     exact_mod_cast Nat.succ_le_succ hmn
--   exact one_div_le_one_div_of_le hm hmn'

-- theorem a_pos (n : ℕ) : 0 < a n := by
--   dsimp [a]
--   positivity

-- theorem a_le_one (n : ℕ) : a n ≤ 1 := by
--   dsimp [a]
--   have h1 : (1 : ℝ) ≤ (n : ℝ) + 1 := by positivity
--   simpa using (one_div_le_one_div_of_le (by positivity : 0 < (1 : ℝ)) h1)

-- theorem mul_a_eq_one (n : ℕ) : ((n : ℝ) + 1) * a n = 1 := by
--   have hnpos : 0 < ((n : ℝ) + 1) := by positivity
--   have hn0 : ((n : ℝ) + 1) ≠ 0 := ne_of_gt hnpos
--   unfold a
--   field_simp [hn0]

-- theorem xn_eq_one_of_le_neg_a {n : ℕ} {t : ℝ} (h : t ≤ - a n) : xn n t = 1 := by
--   have hpos : 0 < ((n : ℝ) + 1) := by positivity
--   have hm : ((n : ℝ) + 1) * t ≤ ((n : ℝ) + 1) * (- a n) := by
--     exact mul_le_mul_of_nonneg_left h (le_of_lt hpos)
--   have hmulneg : ((n : ℝ) + 1) * (- a n) = -1 := by
--     nlinarith [mul_a_eq_one n]
--   have h1 : (1 : ℝ) ≤ (-((n : ℝ) + 1)) * t := by
--     nlinarith
--   unfold xn
--   rw [min_eq_left h1, max_eq_right (by norm_num)]

-- theorem xn_eq_neg_one_of_a_le {n : ℕ} {t : ℝ} (h : a n ≤ t) : xn n t = -1 := by
--   have hpos : 0 < ((n : ℝ) + 1) := by positivity
--   have hm : ((n : ℝ) + 1) * a n ≤ ((n : ℝ) + 1) * t := by
--     exact mul_le_mul_of_nonneg_left h (le_of_lt hpos)
--   have hmul : ((n : ℝ) + 1) * a n = 1 := mul_a_eq_one n
--   have h1 : (-((n : ℝ) + 1)) * t ≤ (-1 : ℝ) := by
--     nlinarith
--   unfold xn
--   rw [min_eq_right (le_trans h1 (by norm_num)), max_eq_left h1]

-- /-! ### Support control for `|xn m - xn n|` -/

-- theorem support_sub_xn_subset {m n : ℕ} (hmn : m ≤ n) :
--     Function.support (fun t => |xn m t - xn n t|) ⊆ Set.Ioc (- a m) (a m) := by
--   intro t ht
--   have hleftzero : t ≤ - a m → |xn m t - xn n t| = 0 := by
--     intro htm
--     have hneg : - a m ≤ - a n := by
--       have : a n ≤ a m := a_antitone hmn
--       nlinarith
--     have htn : t ≤ - a n := le_trans htm hneg
--     rw [xn_eq_one_of_le_neg_a htm, xn_eq_one_of_le_neg_a htn]
--     norm_num
--   have hrightzero : a m ≤ t → |xn m t - xn n t| = 0 := by
--     intro htm
--     have htn : a n ≤ t := le_trans (a_antitone hmn) htm
--     rw [xn_eq_neg_one_of_a_le htm, xn_eq_neg_one_of_a_le htn]
--     norm_num
--   constructor
--   · by_contra hnot
--     have hle : t ≤ - a m := not_lt.mp hnot
--     exact ht (hleftzero hle)
--   · by_contra hgt
--     exact ht (hrightzero (le_of_not_gt hgt))

-- theorem support_sub_xn_subset_big {m n : ℕ} (hmn : m ≤ n) :
--     Function.support (fun t => |xn m t - xn n t|) ⊆ Set.Ioc (-1 : ℝ) 1 := by
--   intro t ht
--   have hsmall := support_sub_xn_subset hmn ht
--   constructor
--   · have hneg : (-1 : ℝ) ≤ - a m := by
--       nlinarith [a_le_one m]
--     exact lt_of_le_of_lt hneg hsmall.1
--   · exact le_trans hsmall.2 (a_le_one m)

-- /-! ### Cauchy estimate -/

-- theorem rho_xn_le_of_le {m n : ℕ} (hmn : m ≤ n) :
--     rho (xn m) (xn n) ≤ 4 / ((m : ℝ) + 1) := by
--   let f : ℝ → ℝ := fun t => |xn m t - xn n t|
--   have hfcont : Continuous f := by
--     simpa [f] using (((continuous_xn m).sub (continuous_xn n)).abs)
--   have hfint : IntervalIntegrable f volume (- a m) (a m) := by
--     exact hfcont.intervalIntegrable _ _
--   have h2int : IntervalIntegrable (fun _ : ℝ => (2 : ℝ)) volume (- a m) (a m) := by
--     exact continuous_const.intervalIntegrable _ _
--   have hsupp1 : Function.support f ⊆ Set.Ioc (- a m) (a m) := by
--     simpa [f] using support_sub_xn_subset hmn
--   have hsupp2 : Function.support f ⊆ Set.Ioc (-1 : ℝ) 1 := by
--     simpa [f] using support_sub_xn_subset_big hmn
--   have hEq1 : ∫ t in (- a m)..(a m), f t = ∫ t, f t := by
--     simpa using
--       (intervalIntegral.integral_eq_integral_of_support_subset (μ := volume) hsupp1)
--   have hEq2 : ∫ t in (-1 : ℝ)..1, f t = ∫ t, f t := by
--     simpa using
--       (intervalIntegral.integral_eq_integral_of_support_subset (μ := volume) hsupp2)
--   have hab : - a m ≤ a m := by
--     nlinarith [a_pos m]
--   have hbound : ∀ t ∈ Set.Icc (- a m) (a m), f t ≤ 2 := by
--     intro t ht
--     dsimp [f]
--     calc
--       |xn m t - xn n t| ≤ |xn m t| + |xn n t| := by
--         simpa [sub_eq_add_neg, abs_neg] using (abs_add (xn m t) (-xn n t))
--       _ ≤ 1 + 1 := by
--         have hm1 := abs_xn_le_one m t
--         have hn1 := abs_xn_le_one n t
--         linarith
--       _ = 2 := by norm_num
--   calc
--     rho (xn m) (xn n) = ∫ t in (- a m)..(a m), f t := by
--       unfold rho
--       rw [hEq2, ← hEq1]
--     _ ≤ ∫ t in (- a m)..(a m), (2 : ℝ) := by
-- exact intervalIntegral.integral_mono_on hab hfint h2int hbound
--     _ = ((a m) - (- a m)) * 2 := by
--       simp
--     _ = 4 / ((m : ℝ) + 1) := by
--       have hmpos : 0 < ((m : ℝ) + 1) := by positivity
--       have hm0 : ((m : ℝ) + 1) ≠ 0 := ne_of_gt hmpos
--       unfold a
--       field_simp [hm0]
--       ring

-- theorem xn_rhoCauchy : RhoCauchy xn := by
--   intro ε hε
--   obtain ⟨N, hN⟩ := exists_nat_one_div_lt (show 0 < ε / 4 by positivity)
--   refine ⟨N, ?_⟩
--   intro m hm n hn
--   have hεN : 4 / ((N : ℝ) + 1) < ε := by
--     nlinarith [hN]
--   by_cases hmn : m ≤ n
--   · have hρ : rho (xn m) (xn n) ≤ 4 / ((m : ℝ) + 1) := rho_xn_le_of_le hmn
--     have hmono : 4 / ((m : ℝ) + 1) ≤ 4 / ((N : ℝ) + 1) := by
--       have hpos : 0 < ((N : ℝ) + 1) := by positivity
--       have hmN : (N : ℝ) + 1 ≤ (m : ℝ) + 1 := by
--         exact_mod_cast Nat.succ_le_succ hm
--       have hinv : 1 / ((m : ℝ) + 1) ≤ 1 / ((N : ℝ) + 1) := by
--         exact one_div_le_one_div_of_le hpos hmN
--       nlinarith
--     exact lt_of_le_of_lt (le_trans hρ hmono) hεN
--   · have hnm : n ≤ m := le_of_not_ge hmn
--     have hρ : rho (xn m) (xn n) ≤ 4 / ((n : ℝ) + 1) := by
--       calc
--         rho (xn m) (xn n) = rho (xn n) (xn m) := by
--           simp [rho, abs_sub_comm]
--         _ ≤ 4 / ((n : ℝ) + 1) := rho_xn_le_of_le hnm
--     have hmono : 4 / ((n : ℝ) + 1) ≤ 4 / ((N : ℝ) + 1) := by
--       have hpos : 0 < ((N : ℝ) + 1) := by positivity
--       have hnN : (N : ℝ) + 1 ≤ (n : ℝ) + 1 := by
--         exact_mod_cast Nat.succ_le_succ hn
--       have hinv : 1 / ((n : ℝ) + 1) ≤ 1 / ((N : ℝ) + 1) := by
--         exact one_div_le_one_div_of_le hpos hnN
--       nlinarith
--     exact lt_of_le_of_lt (le_trans hρ hmono) hεN

-- /-! ### The sequence does not converge in `X` -/

-- theorem xn_not_rhoConvergesTo (x : ℝ → ℝ) (hx : InX x) :
--     ¬ RhoConvergesTo xn x := by
--   intro hxconv

--   have hKnhds : K ∈ nhds (0 : ℝ) := by
--     refine Filter.mem_of_superset
--       (Set.Ioo_mem_nhds (by norm_num : (-1 : ℝ) < 0) (by norm_num : (0 : ℝ) < 1)) ?_
--     intro t ht
--     constructor <;> linarith

--   have hx0 : ContinuousAt x 0 := by
--     exact hx.continuousAt hKnhds

--   let V : Set ℝ := Set.Ioo (x 0 - (1 / 2 : ℝ)) (x 0 + (1 / 2 : ℝ))

--   have hV : V ∈ nhds (x 0) := by
--     dsimp [V]
--     exact Set.Ioo_mem_nhds (by linarith) (by linarith)

--   have hEV : ∀ᶠ t in nhds (0 : ℝ), t ∈ K ∧ x t ∈ V := by
--     filter_upwards [hKnhds, hx0.eventually_mem hV] with t htK htV
--     exact ⟨htK, htV⟩

--   rcases Filter.Eventually.exists_Ioo_subset hEV with ⟨l, u, h0I, hI⟩
--   have hl0 : l < (0 : ℝ) := h0I.1
--   have h0u : (0 : ℝ) < u := h0I.2

--   have hI_K : Set.Ioo l u ⊆ K := by
--     intro t ht
--     exact (hI ht).1

--   have hI_V : Set.Ioo l u ⊆ {t : ℝ | x t ∈ V} := by
--     intro t ht
--     exact (hI ht).2

--   have hu_le_one : u ≤ 1 := by
--     by_contra hu'
--     have hu1 : (1 : ℝ) < u := lt_of_not_ge hu'
--     have hmid : ((1 + u) / 2 : ℝ) ∈ Set.Ioo l u := by
--       constructor
--       · linarith [hl0, h0u]

-- theorem xn_rhoCauchy : RhoCauchy xn := by
--   intro ε hε
--   obtain ⟨N, hN⟩ := exists_nat_one_div_lt (show 0 < ε / 4 by positivity)
--   refine ⟨N, ?_⟩
--   intro m hm n hn
--   have hεN : 4 / ((N : ℝ) + 1) < ε := by
--     nlinarith [hN]
--   by_cases hmn : m ≤ n
--   · have hρ : rho (xn m) (xn n) ≤ 4 / ((m : ℝ) + 1) := rho_xn_le_of_le hmn
--     have hmono : 4 / ((m : ℝ) + 1) ≤ 4 / ((N : ℝ) + 1) := by
--       have hpos : 0 < ((N : ℝ) + 1) := by positivity
--       have hmN : (N : ℝ) + 1 ≤ (m : ℝ) + 1 := by
--         exact_mod_cast Nat.succ_le_succ hm
--       have hinv : 1 / ((m : ℝ) + 1) ≤ 1 / ((N : ℝ) + 1) := by
--         exact one_div_le_one_div_of_le hpos hmN
--       nlinarith
--     exact lt_of_le_of_lt (le_trans hρ hmono) hεN
--   · have hnm : n ≤ m := le_of_not_ge hmn
--     have hρ : rho (xn m) (xn n) ≤ 4 / ((n : ℝ) + 1) := by
--       calc
--         rho (xn m) (xn n) = rho (xn n) (xn m) := by
--           simp [rho, abs_sub_comm]
--         _ ≤ 4 / ((n : ℝ) + 1) := rho_xn_le_of_le hnm
--     have hmono : 4 / ((n : ℝ) + 1) ≤ 4 / ((N : ℝ) + 1) := by
--       have hpos : 0 < ((N : ℝ) + 1) := by positivity
--       have hnN : (N : ℝ) + 1 ≤ (n : ℝ) + 1 := by
--         exact_mod_cast Nat.succ_le_succ hn
--       have hinv : 1 / ((n : ℝ) + 1) ≤ 1 / ((N : ℝ) + 1) := by
--         exact one_div_le_one_div_of_le hpos hnN
--       nlinarith
--     exact lt_of_le_of_lt (le_trans hρ hmono) hεN

-- /-! ### The sequence does not converge in `X` -/

-- theorem xn_not_rhoConvergesTo (x : ℝ → ℝ) (hx : InX x) :
--     ¬ RhoConvergesTo xn x := by
--   intro hxconv

--   have hKnhds : K ∈ nhds (0 : ℝ) := by
--     refine Filter.mem_of_superset
--       (Set.Ioo_mem_nhds (by norm_num : (-1 : ℝ) < 0) (by norm_num : (0 : ℝ) < 1)) ?_
--     intro t ht
--     constructor <;> linarith

--   have hx0 : ContinuousAt x 0 := by
--     exact hx.continuousAt hKnhds

--   let V : Set ℝ := Set.Ioo (x 0 - (1 / 2 : ℝ)) (x 0 + (1 / 2 : ℝ))

--   have hV : V ∈ nhds (x 0) := by
--     dsimp [V]
--     exact Set.Ioo_mem_nhds (by linarith) (by linarith)

--   have hEV : ∀ᶠ t in nhds (0 : ℝ), t ∈ K ∧ x t ∈ V := by
--     filter_upwards [hKnhds, hx0.eventually_mem hV] with t htK htV
--     exact ⟨htK, htV⟩

--   rcases Filter.Eventually.exists_Ioo_subset hEV with ⟨l, u, h0I, hI⟩
--   have hl0 : l < (0 : ℝ) := h0I.1
--   have h0u : (0 : ℝ) < u := h0I.2

--   have hI_K : Set.Ioo l u ⊆ K := by
--     intro t ht
--     exact (hI ht).1

--   have hI_V : Set.Ioo l u ⊆ {t : ℝ | x t ∈ V} := by
--     intro t ht
--     exact (hI ht).2

--   have hu_le_one : u ≤ 1 := by
--     by_contra hu'
--     have hu1 : (1 : ℝ) < u := lt_of_not_ge hu'
--     have hmid : ((1 + u) / 2 : ℝ) ∈ Set.Ioo l u := by
--       constructor
--       · linarith [hl0, h0u]

-- · linarith
--     have hk : ((1 + u) / 2 : ℝ) ∈ K := hI_K hmid
--     linarith

--   have hneg_one_le_l : -1 ≤ l := by
--     by_contra hl'
--     have hl1 : l < (-1 : ℝ) := lt_of_not_ge hl'
--     have hmid : ((l - 1) / 2 : ℝ) ∈ Set.Ioo l u := by
--       constructor
--       · linarith
--       · linarith [hl0, h0u]
--     have hk : ((l - 1) / 2 : ℝ) ∈ K := hI_K hmid
--     linarith

--   let f : ℕ → ℝ → ℝ := fun n t => |xn n t - x t|

--   have hcontAbs : ∀ n, ContinuousOn (f n) K := by
--     intro n
--     dsimp [f]
--     exact (((continuous_xn n).continuousOn.sub hx).abs)

--   by_cases h0x : 0 ≤ x 0
--   · rcases hxconv (u / 16) (by nlinarith [h0u]) with ⟨N, hN⟩
--     obtain ⟨M, hM⟩ := exists_nat_one_div_lt (show 0 < u / 4 by nlinarith [h0u])

--     let k := max N M
--     have hkN : N ≤ k := by
--       dsimp [k]
--       exact le_max_left N M
--     have hkM : M ≤ k := by
--       dsimp [k]
--       exact le_max_right N M

--     have hconvk : rho (xn k) x < u / 16 := by
--       exact hN k hkN

--     have hM' : a M < u / 4 := by
--       simpa [a] using hM

--     have hsmall : a k < u / 4 := by
--       exact lt_of_le_of_lt (a_antitone hkM) hM'

--     have hsubK : Set.Icc (u / 4) (u / 2) ⊆ K := by
--       intro t ht
--       constructor
--       · linarith [ht.1, h0u]
--       · linarith [ht.2, hu_le_one]

--     have hfiSub : IntervalIntegrable (f k) volume (u / 4) (u / 2) := by
--       have hcontSub : ContinuousOn (f k) (Set.Icc (u / 4) (u / 2)) :=
--         (hcontAbs k).mono hsubK
--       have hle : u / 4 ≤ u / 2 := by
--         nlinarith [h0u]
--       exact hcontSub.intervalIntegrable_of_Icc hle

--     have hfiWhole : IntervalIntegrable (f k) volume (-1) 1 := by
--       simpa [K] using (hcontAbs k).intervalIntegrable_of_Icc (by norm_num : (-1 : ℝ) ≤ 1)

--     have hbound : ∀ t ∈ Set.Icc (u / 4) (u / 2), (1 / 2 : ℝ) ≤ f k t := by
--       intro t ht
--       have htI : t ∈ Set.Ioo l u := by
--         constructor
--         · linarith [hl0, h0u, ht.1]
--         · linarith [h0u, ht.2]
--       have hxtV : x t ∈ V := hI_V htI
--       have hxt : -(1 / 2 : ℝ) < x t := by
--         have hxleft : x 0 - (1 / 2 : ℝ) < x t := hxtV.1
--         linarith
--       have hat : a k ≤ t := by
--         linarith [hsmall, ht.1]
--       have hxn : xn k t = -1 := xn_eq_neg_one_of_a_le hat
--       dsimp [f]
--       rw [hxn]
--       have hneg : (-1 : ℝ) - x t < 0 := by
--         linarith
--       rw [abs_of_neg hneg]
--       linarith

--     have hconstInt : IntervalIntegrable (fun _ : ℝ => (1 / 2 : ℝ)) volume (u / 4) (u / 2) := by
--       exact continuous_const.intervalIntegrable _ _

--     have hmonoSub :
--         ∫ t in (u / 4)..(u / 2), (1 / 2 : ℝ) ≤ ∫ t in (u / 4)..(u / 2), f k t := by
--       have hle : u / 4 ≤ u / 2 := by
--         nlinarith [h0u]
--       exact intervalIntegral.integral_mono_on hle hconstInt hfiSub hbound

--     have hnonneg : 0 ≤ᵐ[volume.restrict (Set.Ioc (-1 : ℝ) 1)] f k := by
--       filter_upwards with t
--       dsimp [f]
--       exact abs_nonneg _

--     have hmonoWhole : ∫ t in (u / 4)..(u / 2), f k t ≤ ∫ t in (-1 : ℝ)..1, f k t := by
--       have hca : (-1 : ℝ) ≤ u / 4 := by
--         linarith [h0u]
--       have hab : u / 4 ≤ u / 2 := by
--         nlinarith [h0u]
--       have hbd : u / 2 ≤ 1 := by
--         linarith [hu_le_one]
--       exact intervalIntegral.integral_mono_interval hca hab hbd hnonneg hfiWhole

--     have hconst :
--         ∫ t in (u / 4)..(u / 2), (1 / 2 : ℝ) = u / 8 := by
--       simp
--       ring

--     have hlower : u / 8 ≤ rho (xn k) x := by
--       calc
--         u / 8 = ∫ t in (u / 4)..(u / 2), (1 / 2 : ℝ) := by
--           symm
--           exact hconst
--         _ ≤ ∫ t in (u / 4)..(u / 2), f k t := hmonoSub
--         _ ≤ ∫ t in (-1 : ℝ)..1, f k t := hmonoWhole
--         _ = rho (xn k) x := by
--           simp [rho, f]

--     linarith [hlower, hconvk, h0u]

--   · have hx0le : x 0 ≤ 0 := le_of_not_ge h0x

--     rcases hxconv ((-l) / 16) (by nlinarith [hl0]) with ⟨N, hN⟩
--     obtain ⟨M, hM⟩ := exists_nat_one_div_lt (show 0 < (-l) / 4 by nlinarith [hl0])

--     let k := max N M
--     have hkN : N ≤ k := by
--       dsimp [k]
--       exact le_max_left N M
--     have hkM : M ≤ k := by
--       dsimp [k]
--       exact le_max_right N M

--     have hconvk : rho (xn k) x < (-l) / 16 := by
--       exact hN k hkN

--     have hM' : a M < (-l) / 4 := by
--       simpa [a] using hM

--     have hsmall : a k < (-l) / 4 := by
--       exact lt_of_le_of_lt (a_antitone hkM) hM'

--     have hsubK : Set.Icc (l / 2) (l / 4) ⊆ K := by
--       intro t ht
--       constructor
--       · linarith [hneg_one_le_l, ht.1]
--       · linarith [ht.2, hl0]

--     have hfiSub : IntervalIntegrable (f k) volume (l / 2) (l / 4) := by
--       have hcontSub : ContinuousOn (f k) (Set.Icc (l / 2) (l / 4)) :=
--         (hcontAbs k).mono hsubK
--       have hle : l / 2 ≤ l / 4 := by
--         linarith [hl0]
--       exact hcontSub.intervalIntegrable_of_Icc hle

--     have hfiWhole : IntervalIntegrable (f k) volume (-1) 1 := by
--       simpa [K] using (hcontAbs k).intervalIntegrable_of_Icc (by norm_num : (-1 : ℝ) ≤ 1)

--     have hbound : ∀ t ∈ Set.Icc (l / 2) (l / 4), (1 / 2 : ℝ) ≤ f k t := by
--       intro t ht
--       have htI : t ∈ Set.Ioo l u := by
--         constructor
--         · linarith [hl0, ht.1]
--         · linarith [h0u, ht.2]
--       have hxtV : x t ∈ V := hI_V htI
--       have hxt : x t < (1 / 2 : ℝ) := by
--         have hxright : x t < x 0 + (1 / 2 : ℝ) := hxtV.2
--         linarith
--       have hla : l / 4 < - a k := by
--         linarith [hsmall]
--       have htle : t ≤ - a k := by
--         linarith [ht.2, hla]
--       have hxn : xn k t = 1 := xn_eq_one_of_le_neg_a htle
--       dsimp [f]
--       rw [hxn]
--       have hpos : 0 < (1 : ℝ) - x t := by
--         linarith
--       rw [abs_of_pos hpos]
--       linarith

--     have hconstInt : IntervalIntegrable (fun _ : ℝ => (1 / 2 : ℝ)) volume (l / 2) (l / 4) := by
--       exact continuous_const.intervalIntegrable _ _

--     have hmonoSub : ∫ t in (l / 2)..(l / 4), (1 / 2 : ℝ) ≤ ∫ t in (l / 2)..(l / 4), f k t := by
--       have hle : l / 2 ≤ l / 4 := by
--         linarith [hl0]
--       exact intervalIntegral.integral_mono_on hle hconstInt hfiSub hbound

--     have hnonneg : 0 ≤ᵐ[volume.restrict (Set.Ioc (-1 : ℝ) 1)] f k := by
--       filter_upwards with t
--       dsimp [f]
--       exact abs_nonneg _

--     have hmonoWhole :
--         ∫ t in (l / 2)..(l / 4), f k t ≤ ∫ t in (-1 : ℝ)..1, f k t := by
--       have hca : (-1 : ℝ) ≤ l / 2 := by
--         linarith [hneg_one_le_l]
--       have hab : l / 2 ≤ l / 4 := by
--         linarith [hl0]
--       have hbd : l / 4 ≤ 1 := by
--         linarith [hl0]
--       exact intervalIntegral.integral_mono_interval hca hab hbd hnonneg hfiWhole

--     have hconst :
--         ∫ t in (l / 2)..(l / 4), (1 / 2 : ℝ) = (-l) / 8 := by
--       simp
--       ring

--     have hlower : (-l) / 8 ≤ rho (xn k) x := by
--       calc
--         (-l) / 8 = ∫ t in (l / 2)..(l / 4), (1 / 2 : ℝ) := by
--           symm
--           exact hconst
--         _ ≤ ∫ t in (l / 2)..(l / 4), f k t := hmonoSub
--         _ ≤ ∫ t in (-1 : ℝ)..1, f k t := hmonoWhole
--         _ = rho (xn k) x := by
--           simp [rho, f]

--     linarith [hlower, hconvk, hl0]

-- /-! ### Consequences -/

-- theorem witness_not_complete :
--     ∃ u : ℕ → ℝ → ℝ,
--       (∀ n, InX (u n)) ∧ RhoCauchy u ∧ ∀ x, InX x → ¬ RhoConvergesTo u x := by
--   refine ⟨xn, xn_inX, xn_rhoCauchy, ?_⟩
--   intro x hx
--   exact xn_not_rhoConvergesTo x hx

-- theorem not_rhoComplete : ¬ RhoComplete := by
--   intro hcomplete
--   rcases hcomplete xn xn_inX xn_rhoCauchy with ⟨x, hx, hxconv⟩
--   exact (xn_not_rhoConvergesTo x hx) hxconv

/-
  Incompleteness of (C[-1,1], ρ) where ρ(f,g) = ∫_{-1}^{1} |f(t) - g(t)| dt.

  We exhibit the Cauchy sequence
      x_n(t) = 1        if t ∈ [-1, -1/n]
               -n·t     if t ∈ [-1/n,  1/n]
              -1        if t ∈ [ 1/n,  1]
  and show its only possible L¹-limit is the sign function, which is
  discontinuous at 0, contradicting membership in C[-1,1].
-/

-- import Mathlib.Topology.ContinuousMap.Basic
-- import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
-- import Mathlib.MeasureTheory.Integral.Bochner.Basic
-- import Mathlib.Analysis.SpecificLimits.Basic
-- import Mathlib.Topology.MetricSpace.Basic
-- import Mathlib.Order.Bounds.Basic

-- noncomputable section

-- open Real MeasureTheory intervalIntegral Set Filter Topology

-- /-! ## 1.  The ambient space -/

-- /-- Shorthand for continuous functions on the closed interval [-1, 1]. -/
-- abbrev X := C(Set.Icc (-1 : ℝ) 1, ℝ)

-- /-! ## 2.  The L¹ pseudo-metric -/

-- /-- The L¹ distance between two continuous functions on [-1,1]. -/
-- def rho (f g : X) : ℝ :=
--   ∫ t in (-1 : ℝ)..1, |f ⟨t, sorry⟩ - g ⟨t, sorry⟩|

-- -- Basic non-negativity
-- lemma rho_nonneg (f g : X) : 0 ≤ rho f g :=
--   intervalIntegral.integral_nonneg (by norm_num) (fun t _ => abs_nonneg _)

-- -- Symmetry
-- lemma rho_comm (f g : X) : rho f g = rho g f := by
--   simp [rho, abs_sub_comm]

-- /-! ## 3.  The approximating sequence x_n -/

-- /-- The n-th term of our Cauchy sequence (n : ℕ, n ≥ 1). -/
-- def xFun (n : ℕ) (hn : 0 < n) (t : ℝ) : ℝ :=
--   if t ≤ -(1 / (n : ℝ)) then  1
--   else if t ≥  (1 / (n : ℝ)) then -1
--   else -(n : ℝ) * t

-- /-- xFun is continuous on ℝ for each n ≥ 1. -/
-- lemma xFun_continuous (n : ℕ) (hn : 0 < n) : Continuous (xFun n hn) := by
--   unfold xFun
--   apply continuous_if_le
--   · exact continuous_const
--   · exact continuous_id.neg
--   · exact continuous_const
--   · intro t ht
--     simp at ht
--     apply continuous_if_le
--     · exact continuous_id
--     · exact continuous_const
--     · exact continuous_const
--     · intro s hs
--       simp only [neg_mul]
--       linarith [hs, ht]
--     · exact (continuous_const.mul continuous_id).neg

-- /-- Package xFun as an element of X = C(Icc (-1) 1, ℝ). -/
-- def x_n (n : ℕ) (hn : 0 < n) : X :=
--   ⟨fun ⟨t, _⟩ => xFun n hn t,
--    (xFun_continuous n hn).continuousOn.restrict⟩

-- /-! ## 4.  The sequence is Cauchy -/

-- /-- ρ(x_n, x_m) = |1/n - 1/m| for n, m ≥ 1.
--     (The proof splits the integral over [-1,-1/n], [-1/n,-1/m], [-1/m,1/m],
--      [1/m,1/n], [1/n,1] when n < m and evaluates each piece.) -/
-- lemma rho_xn_xm (n m : ℕ) (hn : 0 < n) (hm : 0 < m) :
--     rho (x_n n hn) (x_n m hm) = |1 / (n : ℝ) - 1 / (m : ℝ)| := by
--   sorry

-- /-- The sequence (x_n) is Cauchy in (X, ρ). -/
-- theorem xn_cauchy : ∀ ε > 0, ∃ N : ℕ, ∀ n m : ℕ, N ≤ n → N ≤ m →
--     ∀ (hn : 0 < n) (hm : 0 < m), rho (x_n n hn) (x_n m hm) < ε := by
--   intro ε hε
--   -- Choose N > 2/ε so that 1/N < ε/2
--   obtain ⟨N, hN⟩ := exists_nat_gt (2 / ε)
--   refine ⟨N + 1, ?_⟩
--   intro n m hn hm hn' hm'
--   rw [rho_xn_xm n m hn' hm']
--   have h1 : (1 : ℝ) / n ≤ 1 / (N + 1) := by
--     apply div_le_div_of_nonneg_left one_pos (by positivity)
--     exact_mod_cast hn
--   have h2 : (1 : ℝ) / m ≤ 1 / (N + 1) := by
--     apply div_le_div_of_nonneg_left one_pos (by positivity)
--     exact_mod_cast hm
--   have hN' : 2 / (↑N + 1 : ℝ) < ε := by
--     have : (N : ℝ) < 2 / ε := hN
--     rw [lt_div_iff hε] at this
--     linarith [show (0 : ℝ) < N + 1 by positivity]
--   calc |1 / ↑n - 1 / ↑m|
--       ≤ 1 / ↑n + 1 / ↑m    := abs_sub_abs_le_abs_sub _ _ |>.trans (by linarith [abs_nonneg (1/↑n - 1/↑m)])
--     _ ≤ 1 / (↑N + 1) + 1 / (↑N + 1) := by linarith
--     _ = 2 / (↑N + 1)        := by ring
--     _ < ε                    := hN'

-- /-! ## 5.  The only possible limit is the sign function -/

-- /-- The sign function (the "would-be" limit). -/
-- def signFun (t : ℝ) : ℝ :=
--   if t < 0 then 1 else if t > 0 then -1 else 0

-- /-- If f : X satisfies ρ(x_n, f) → 0, then f = signFun a.e. on [-1,1].
--     More precisely, f(t) = 1 for t ∈ (-1,0) and f(t) = -1 for t ∈ (0,1). -/
-- lemma limit_must_be_sign (f : X)
--     (hlim : Filter.Tendsto (fun n : ℕ => rho (x_n n (Nat.succ_pos _)) f)
--                            Filter.atTop (nhds 0)) :
--     (∀ t : ℝ, t ∈ Set.Ioo (-1 : ℝ) 0 → f ⟨t, by constructor <;> linarith [t.2]⟩ = 1) ∧
--     (∀ t : ℝ, t ∈ Set.Ioo (0 : ℝ) 1  → f ⟨t, by constructor <;> linarith [t.2]⟩ = -1) := by
--   /- Sketch:
--      For each a ∈ (0,1), choose n with 1/n < a.  Then x_n equals 1 on [-1,-a]
--      and -1 on [a,1].  So ρ(x_n, f) ≥ ∫_{-1}^{-a} |1-f| + ∫_a^1 |-1-f|.
--      Since ρ(x_n,f)→0 we get both integrals → 0.  Since f is continuous,
--      pointwise values follow. -/
--   sorry

-- /-! ## 6.  The sign function is not in X -/

-- /-- signFun is not continuous at 0. -/
-- lemma signFun_not_continuous_at_zero : ¬ ContinuousAt signFun 0 := by
--   rw [ContinuousAt, tendsto_nhds]
--   push_neg
--   refine ⟨Set.Ioo (-1/2) (1/2), ?_, ?_⟩
--   · exact isOpen_Ioo
--   · -- signFun 0 = 0 but signFun approaches ±1 near 0
--     simp [signFun]
--     intro h
--     -- In every neighbourhood of 0 there are points t > 0 where signFun t = -1
--     have : (-1 : ℝ) ∈ Set.Ioo (-1/2 : ℝ) (1/2) := by
--       constructor <;> norm_num
--     -- ... which leads to a contradiction with h
--     sorry

-- /-- Any continuous f : X agreeing with signFun on (-1,0) and (0,1) is discontinuous at 0. -/
-- lemma sign_limit_not_continuous (f : X)
--     (h1 : ∀ t : ℝ, t ∈ Set.Ioo (-1 : ℝ) 0 →
--             f ⟨t, by constructor <;> linarith [t.2]⟩ = 1)
--     (hm1 : ∀ t : ℝ, t ∈ Set.Ioo (0 : ℝ) 1 →
--              f ⟨t, by constructor <;> linarith [t.2]⟩ = -1) :
--     False := by
--   /- f is continuous (it is in C[-1,1]).  But lim_{t→0⁻} f(t) = 1 (from h1)
--      while lim_{t→0⁺} f(t) = -1 (from hm1), so f cannot be continuous at 0. -/
--   have hcont : ContinuousOn (fun t => f ⟨t, sorry⟩) (Set.Icc (-1) 1) :=
--     f.2.continuousOn.comp continuousOn_id (by simp [Set.mapsTo_univ])
--   -- Left-hand limit equals 1
--   have hleft : Filter.Tendsto (fun t => f ⟨t, sorry⟩)
--       (nhdsWithin 0 (Set.Iio 0)) (nhds 1) := by
--     sorry
--   -- Right-hand limit equals -1
--   have hright : Filter.Tendsto (fun t => f ⟨t, sorry⟩)
--       (nhdsWithin 0 (Set.Ioi 0)) (nhds (-1)) := by
--     sorry
--   -- Continuity forces both limits to agree with f(0)
--   have hcont0 : ContinuousAt (fun t => f ⟨t, sorry⟩) 0 := by
--     exact hcont.continuousAt (Icc_mem_nhds (by norm_num) (by norm_num))
--   -- But 1 ≠ -1 gives the contradiction
--   have h1ne : (1 : ℝ) ≠ -1 := by norm_num
--   apply h1ne
--   have := hcont0.tendsto
--   have lim_left  := Filter.Tendsto.mono_left hleft  nhdsWithin_le_nhds
--   have lim_right := Filter.Tendsto.mono_left hright nhdsWithin_le_nhds
--   exact tendsto_nhds_unique lim_left lim_right

-- /-! ## 7.  Main theorem: (X, ρ) is not complete -/

-- /-- The metric space (C[-1,1], ρ) is not complete. -/
-- theorem ContinuousFunctions_L1_not_complete :
--     ¬ ∀ (s : ℕ → X),
--         (∀ ε > 0, ∃ N, ∀ n m, N ≤ n → N ≤ m → rho (s n) (s m) < ε) →
--         ∃ x : X, Filter.Tendsto (fun n => rho (s n) x) Filter.atTop (nhds 0) := by
--   intro hcomplete
--   -- Apply completeness to our Cauchy sequence
--   have hcauchy : ∀ ε > 0, ∃ N, ∀ n m, N ≤ n → N ≤ m →
--       rho (x_n (n + 1) (Nat.succ_pos n)) (x_n (m + 1) (Nat.succ_pos m)) < ε := by
--     intro ε hε
--     obtain ⟨N, hN⟩ := xn_cauchy ε hε
--     exact ⟨N, fun n m hn hm => hN (n + 1) (m + 1) (Nat.succ_pos n) (Nat.succ_pos m)
--       (Nat.le_succ_of_le hn) (Nat.le_succ_of_le hm)⟩
--   obtain ⟨x, hx⟩ := hcomplete (fun n => x_n (n + 1) (Nat.succ_pos n)) hcauchy
--   -- The limit x must equal the sign function on (−1,0) and (0,1)
--   obtain ⟨h1, hm1⟩ := limit_must_be_sign x hx
--   -- But then x is discontinuous at 0 — contradiction
--   exact sign_limit_not_continuous x h1 hm1

-- end

/-
Copyright (c) 2020 Joseph Myers. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Joseph Myers
-/
/-
Copyright (c) 2020 Joseph Myers. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Joseph Myers
-/
module
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Arctan
public import Mathlib.Geometry.Euclidean.Angle.Unoriented.Affine
/-!
# Right-angled triangles

This file proves basic geometric results about distances and angles in (possibly degenerate)
right-angled triangles in real inner product spaces and Euclidean affine spaces.

## Implementation notes

Results in this file are generally given in a form with only those non-degeneracy conditions
needed for the particular result, rather than requiring affine independence of the points of a
triangle unnecessarily.

## References

* https://en.wikipedia.org/wiki/Pythagorean_theorem

-/
public section
noncomputable section
open scoped EuclideanGeometry
open scoped Real
open scoped RealInnerProductSpace
namespace InnerProductGeometry
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
/-- Pythagorean theorem, if-and-only-if vector angle form. -/
theorem norm_add_sq_eq_norm_sq_add_norm_sq_iff_angle_eq_pi_div_two (x y : V) :
    ‖x + y‖ * ‖x + y‖ = ‖x‖ * ‖x‖ + ‖y‖ * ‖y‖ ↔ angle x y = π / 2 := by
  rw [norm_add_sq_eq_norm_sq_add_norm_sq_iff_real_inner_eq_zero]
  exact inner_eq_zero_iff_angle_eq_pi_div_two x y
/-- Pythagorean theorem, vector angle form. -/
theorem norm_add_sq_eq_norm_sq_add_norm_sq' (x y : V) (h : angle x y = π / 2) :
    ‖x + y‖ * ‖x + y‖ = ‖x‖ * ‖x‖ + ‖y‖ * ‖y‖ :=
  (norm_add_sq_eq_norm_sq_add_norm_sq_iff_angle_eq_pi_div_two x y).2 h
/-- Pythagorean theorem, subtracting vectors, if-and-only-if vector angle form. -/
theorem norm_sub_sq_eq_norm_sq_add_norm_sq_iff_angle_eq_pi_div_two (x y : V) :
    ‖x - y‖ * ‖x - y‖ = ‖x‖ * ‖x‖ + ‖y‖ * ‖y‖ ↔ angle x y = π / 2 := by
  rw [norm_sub_sq_eq_norm_sq_add_norm_sq_iff_real_inner_eq_zero]
  exact inner_eq_zero_iff_angle_eq_pi_div_two x y
/-- Pythagorean theorem, subtracting vectors, vector angle form. -/
theorem norm_sub_sq_eq_norm_sq_add_norm_sq' (x y : V) (h : angle x y = π / 2) :
    ‖x - y‖ * ‖x - y‖ = ‖x‖ * ‖x‖ + ‖y‖ * ‖y‖ :=
  (norm_sub_sq_eq_norm_sq_add_norm_sq_iff_angle_eq_pi_div_two x y).2 h
/-- An angle in a right-angled triangle expressed using `arccos`. -/
theorem angle_add_eq_arccos_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) :
    angle x (x + y) = Real.arccos (‖x‖ / ‖x + y‖) := by
  rw [angle, inner_add_right, h, add_zero, real_inner_self_eq_norm_mul_norm]
  by_cases hx : ‖x‖ = 0; · simp [hx]
  rw [div_mul_eq_div_div, mul_self_div_self]
/-- An angle in a right-angled triangle expressed using `arcsin`. -/
theorem angle_add_eq_arcsin_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x ≠ 0 ∨ y ≠ 0) :
    angle x (x + y) = Real.arcsin (‖y‖ / ‖x + y‖) := by
  have hxy : ‖x + y‖ ^ 2 ≠ 0 := by
    rw [pow_two, norm_add_sq_eq_norm_sq_add_norm_sq_real h, ne_comm]
    refine ne_of_lt ?_
    rcases h0 with (h0 | h0)
    · exact
        Left.add_pos_of_pos_of_nonneg (mul_self_pos.2 (norm_ne_zero_iff.2 h0)) (mul_self_nonneg _)
    · exact
        Left.add_pos_of_nonneg_of_pos (mul_self_nonneg _) (mul_self_pos.2 (norm_ne_zero_iff.2 h0))
  rw [angle_add_eq_arccos_of_inner_eq_zero h,
    Real.arccos_eq_arcsin (div_nonneg (norm_nonneg _) (norm_nonneg _)), div_pow, one_sub_div hxy]
  nth_rw 1 [pow_two]
  rw [norm_add_sq_eq_norm_sq_add_norm_sq_real h, pow_two, add_sub_cancel_left, ← pow_two, ← div_pow,
    Real.sqrt_sq (div_nonneg (norm_nonneg _) (norm_nonneg _))]
/-- An angle in a right-angled triangle expressed using `arctan`. -/
theorem angle_add_eq_arctan_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x ≠ 0) :
    angle x (x + y) = Real.arctan (‖y‖ / ‖x‖) := by
  rw [angle_add_eq_arcsin_of_inner_eq_zero h (Or.inl h0), Real.arctan_eq_arcsin, ←
    div_mul_eq_div_div, norm_add_eq_sqrt_iff_real_inner_eq_zero.2 h]
  nth_rw 3 [← Real.sqrt_sq (norm_nonneg x)]
  rw_mod_cast [← Real.sqrt_mul (sq_nonneg _), div_pow, pow_two, pow_two, mul_add, mul_one, mul_div,
    mul_comm (‖x‖ * ‖x‖), ← mul_div, div_self (mul_self_pos.2 (norm_ne_zero_iff.2 h0)).ne', mul_one]
/-- An angle in a non-degenerate right-angled triangle is positive. -/
theorem angle_add_pos_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x = 0 ∨ y ≠ 0) :
    0 < angle x (x + y) := by
  rw [angle_add_eq_arccos_of_inner_eq_zero h, Real.arccos_pos,
    norm_add_eq_sqrt_iff_real_inner_eq_zero.2 h]
  by_cases hx : x = 0; · simp [hx]
  rw [div_lt_one (Real.sqrt_pos.2 (Left.add_pos_of_pos_of_nonneg (mul_self_pos.2
    (norm_ne_zero_iff.2 hx)) (mul_self_nonneg _))), Real.lt_sqrt (norm_nonneg _), pow_two]
  simpa [hx] using h0
/-- An angle in a right-angled triangle is at most `π / 2`. -/
theorem angle_add_le_pi_div_two_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) :
    angle x (x + y) ≤ π / 2 := by
  rw [angle_add_eq_arccos_of_inner_eq_zero h, Real.arccos_le_pi_div_two]
  exact div_nonneg (norm_nonneg _) (norm_nonneg _)
/-- An angle in a non-degenerate right-angled triangle is less than `π / 2`. -/
theorem angle_add_lt_pi_div_two_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x ≠ 0) :
    angle x (x + y) < π / 2 := by
  rw [angle_add_eq_arccos_of_inner_eq_zero h, Real.arccos_lt_pi_div_two,
    norm_add_eq_sqrt_iff_real_inner_eq_zero.2 h]
  exact div_pos (norm_pos_iff.2 h0) (Real.sqrt_pos.2 (Left.add_pos_of_pos_of_nonneg
    (mul_self_pos.2 (norm_ne_zero_iff.2 h0)) (mul_self_nonneg _)))
/-- The cosine of an angle in a right-angled triangle as a ratio of sides. -/
theorem cos_angle_add_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) :
    Real.cos (angle x (x + y)) = ‖x‖ / ‖x + y‖ := by
  rw [angle_add_eq_arccos_of_inner_eq_zero h,
    Real.cos_arccos (le_trans (by simp) (div_nonneg (norm_nonneg _) (norm_nonneg _)))
      (div_le_one_of_le₀ _ (norm_nonneg _))]
  rw [mul_self_le_mul_self_iff (norm_nonneg _) (norm_nonneg _),
    norm_add_sq_eq_norm_sq_add_norm_sq_real h]
  exact le_add_of_nonneg_right (mul_self_nonneg _)
/-- The sine of an angle in a right-angled triangle as a ratio of sides. -/
theorem sin_angle_add_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x ≠ 0 ∨ y ≠ 0) :
    Real.sin (angle x (x + y)) = ‖y‖ / ‖x + y‖ := by
  rw [angle_add_eq_arcsin_of_inner_eq_zero h h0,
    Real.sin_arcsin (le_trans (by simp) (div_nonneg (norm_nonneg _) (norm_nonneg _)))
      (div_le_one_of_le₀ _ (norm_nonneg _))]
  rw [mul_self_le_mul_self_iff (norm_nonneg _) (norm_nonneg _),
    norm_add_sq_eq_norm_sq_add_norm_sq_real h]
  exact le_add_of_nonneg_left (mul_self_nonneg _)
/-- The tangent of an angle in a right-angled triangle as a ratio of sides. -/
theorem tan_angle_add_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) :
    Real.tan (angle x (x + y)) = ‖y‖ / ‖x‖ := by
  by_cases h0 : x = 0; · simp [h0]
  rw [angle_add_eq_arctan_of_inner_eq_zero h h0, Real.tan_arctan]
/-- The cosine of an angle in a right-angled triangle multiplied by the hypotenuse equals the
adjacent side. -/
theorem cos_angle_add_mul_norm_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) :
    Real.cos (angle x (x + y)) * ‖x + y‖ = ‖x‖ := by
  rw [cos_angle_add_of_inner_eq_zero h]
  by_cases hxy : ‖x + y‖ = 0
  · have h' := norm_add_sq_eq_norm_sq_add_norm_sq_real h
    rw [hxy, zero_mul, eq_comm,
      add_eq_zero_iff_of_nonneg (mul_self_nonneg ‖x‖) (mul_self_nonneg ‖y‖), mul_self_eq_zero] at h'
    simp [h'.1]
  · exact div_mul_cancel₀ _ hxy
/-- The sine of an angle in a right-angled triangle multiplied by the hypotenuse equals the
opposite side. -/
theorem sin_angle_add_mul_norm_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) :
    Real.sin (angle x (x + y)) * ‖x + y‖ = ‖y‖ := by
  by_cases h0 : x = 0 ∧ y = 0; · simp [h0]
  rw [not_and_or] at h0
  rw [sin_angle_add_of_inner_eq_zero h h0, div_mul_cancel₀]
  rw [← mul_self_ne_zero, norm_add_sq_eq_norm_sq_add_norm_sq_real h]
  refine (ne_of_lt ?_).symm
  rcases h0 with (h0 | h0)
  · exact Left.add_pos_of_pos_of_nonneg (mul_self_pos.2 (norm_ne_zero_iff.2 h0)) (mul_self_nonneg _)
  · exact Left.add_pos_of_nonneg_of_pos (mul_self_nonneg _) (mul_self_pos.2 (norm_ne_zero_iff.2 h0))
/-- The tangent of an angle in a right'' starts on column 21, but all commands should start at the beginning of the line.

Note: This linter can be disabled with `set_option linter.style.whitespace false`-angled triangle multiplied by the adjacent side equals
the opposite side. -/
theorem tan_angle_add_mul_norm_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x ≠ 0 ∨ y = 0) :
    Real.tan (angle x (x + y)) * ‖x‖ = ‖y‖ := by
  rw [tan_angle_add_of_inner_eq_zero h]
  rcases h0 with (h0 | h0) <;> simp [h0]
/-- A side of a right-angled triangle divided by the cosine of the adjacent angle equals the
hypotenuse. -/
theorem norm_div_cos_angle_add_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x ≠ 0 ∨ y = 0) :
    ‖x‖ / Real.cos (angle x (x + y)) = ‖x + y‖ := by
  rw [cos_angle_add_of_inner_eq_zero h]
  rcases h0 with (h0 | h0)
  · rw [div_div_eq_mul_div, mul_comm, div_eq_mul_inv, mul_inv_cancel_right₀ (norm_ne_zero_iff.2 h0)]
  · simp [h0]
/-- A side of a right-angled triangle divided by the sine of the opposite angle equals the
hypotenuse. -/
theorem norm_div_sin_angle_add_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x = 0 ∨ y ≠ 0) :
    ‖y‖ / Real.sin (angle x (x + y)) = ‖x + y‖ := by
  rcases h0 with (h0 | h0); · simp [h0]
  rw [sin_angle_add_of_inner_eq_zero h (Or.inr h0), div_div_eq_mul_div, mul_comm, div_eq_mul_inv,
    mul_inv_cancel_right₀ (norm_ne_zero_iff.2 h0)]
/-- A side of a right-angled triangle divided by the tangent of the opposite angle equals the
adjacent side. -/
theorem norm_div_tan_angle_add_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x = 0 ∨ y ≠ 0) :
    ‖y‖ / Real.tan (angle x (x + y)) = ‖x‖ := by
  rw [tan_angle_add_of_inner_eq_zero h]
  rcases h0 with (h0 | h0)
  · simp [h0]
  · rw [div_div_eq_mul_div, mul_comm, div_eq_mul_inv, mul_inv_cancel_right₀ (norm_ne_zero_iff.2 h0)]
/-- An angle in a right-angled triangle expressed using `arccos`, version subtracting vectors. -/
theorem angle_sub_eq_arccos_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) :
    angle x (x - y) = Real.arccos (‖x‖ / ‖x - y‖) := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [sub_eq_add_neg, angle_add_eq_arccos_of_inner_eq_zero h]
/-- An angle in a right-angled triangle expressed using `arcsin`, version subtracting vectors. -/
theorem angle_sub_eq_arcsin_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x ≠ 0 ∨ y ≠ 0) :
    angle x (x - y) = Real.arcsin (‖y‖ / ‖x - y‖) := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [or_comm, ← neg_ne_zero, or_comm] at h0
  rw [sub_eq_add_neg, angle_add_eq_arcsin_of_inner_eq_zero h h0, norm_neg]
/-- An angle in a right-angled triangle expressed using `arctan`, version subtracting vectors. -/
theorem angle_sub_eq_arctan_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x ≠ 0) :
    angle x (x - y) = Real.arctan (‖y‖ / ‖x‖) := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [sub_eq_add_neg, angle_add_eq_arctan_of_inner_eq_zero h h0, norm_neg]
/-- An angle in a non-degenerate right-angled triangle is positive, version subtracting
vectors. -/
theorem angle_sub_pos_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x = 0 ∨ y ≠ 0) :
    0 < angle x (x - y) := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [← neg_ne_zero] at h0
  rw [sub_eq_add_neg]
  exact angle_add_pos_of_inner_eq_zero h h0
/-- An angle in a right-angled triangle is at most `π / 2`, version subtracting vectors. -/
theorem angle_sub_le_pi_div_two_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) :
    angle x (x - y) ≤ π / 2 := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [sub_eq_add_neg]
  exact angle_add_le_pi_div_two_of_inner_eq_zero h
/-- An angle in a non-degenerate right-angled triangle is less than `π / 2`, version subtracting
vectors. -/
theorem angle_sub_lt_pi_div_two_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x ≠ 0) :
    angle x (x - y) < π / 2 := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [sub_eq_add_neg]
  exact angle_add_lt_pi_div_two_of_inner_eq_zero h h0
/-- The cosine of an angle in a right-angled triangle as a ratio of sides, version subtracting
vectors. -/
theorem cos_angle_sub_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) :
    Real.cos (angle x (x - y)) = ‖x‖ / ‖x - y‖ := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [sub_eq_add_neg, cos_angle_add_of_inner_eq_zero h]
/-- The sine of an angle in a right-angled triangle as a ratio of sides, version subtracting
vectors. -/
theorem sin_angle_sub_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x ≠ 0 ∨ y ≠ 0) :
    Real.sin (angle x (x - y)) = ‖y‖ / ‖x - y‖ := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [or_comm, ← neg_ne_zero, or_comm] at h0
  rw [sub_eq_add_neg, sin_angle_add_of_inner_eq_zero h h0, norm_neg]
/-- The tangent of an angle in a right-angled triangle as a ratio of sides, version subtracting
vectors. -/
theorem tan_angle_sub_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) :
    Real.tan (angle x (x - y)) = ‖y‖ / ‖x‖ := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [sub_eq_add_neg, tan_angle_add_of_inner_eq_zero h, norm_neg]
/-- The cosine of an angle in a right-angled triangle multiplied by the hypotenuse equals the
adjacent side, version subtracting vectors. -/
theorem cos_angle_sub_mul_norm_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) :
    Real.cos (angle x (x - y)) * ‖x - y‖ = ‖x‖ := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [sub_eq_add_neg, cos_angle_add_mul_norm_of_inner_eq_zero h]
/-- The sine of an angle in a right-angled triangle multiplied by the hypotenuse equals the
opposite side, version subtracting vectors. -/
theorem sin_angle_sub_mul_norm_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) :
    Real.sin (angle x (x - y)) * ‖x - y‖ = ‖y‖ := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [sub_eq_add_neg, sin_angle_add_mul_norm_of_inner_eq_zero h, norm_neg]
/-- The tangent of an angle in a right-angled triangle multiplied by the adjacent side equals
the opposite side, version subtracting vectors. -/
theorem tan_angle_sub_mul_norm_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x ≠ 0 ∨ y = 0) :
    Real.tan (angle x (x - y)) * ‖x‖ = ‖y‖ := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [← neg_eq_zero] at h0
  rw [sub_eq_add_neg, tan_angle_add_mul_norm_of_inner_eq_zero h h0, norm_neg]
/-- A side of a right-angled triangle divided by the cosine of the adjacent angle equals the
hypotenuse, version subtracting vectors. -/
theorem norm_div_cos_angle_sub_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x ≠ 0 ∨ y = 0) :
    ‖x‖ / Real.cos (angle x (x - y)) = ‖x - y‖ := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [← neg_eq_zero] at h0
  rw [sub_eq_add_neg, norm_div_cos_angle_add_of_inner_eq_zero h h0]
/-- A side of a right-angled triangle divided by the sine of the opposite angle equals the
hypotenuse, version subtracting vectors. -/
theorem norm_div_sin_angle_sub_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x = 0 ∨ y ≠ 0) :
    ‖y‖ / Real.sin (angle x (x - y)) = ‖x - y‖ := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [← neg_ne_zero] at h0
  rw [sub_eq_add_neg, ← norm_neg, norm_div_sin_angle_add_of_inner_eq_zero h h0]
/-- A side of a right-angled triangle divided by the tangent of the opposite angle equals the
adjacent side, version subtracting vectors. -/
theorem norm_div_tan_angle_sub_of_inner_eq_zero {x y : V} (h : ⟪x, y⟫ = 0) (h0 : x = 0 ∨ y ≠ 0) :
    ‖y‖ / Real.tan (angle x (x - y)) = ‖x‖ := by
  rw [← neg_eq_zero, ← inner_neg_right] at h
  rw [← neg_ne_zero] at h0
  rw [sub_eq_add_neg, ← norm_neg, norm_div_tan_angle_add_of_inner_eq_zero h h0]
end InnerProductGeometry
namespace EuclideanGeometry
open InnerProductGeometry
variable {V : Type*} {P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P]
  [NormedAddTorsor V P]
/-- **Pythagorean theorem**, if-and-only-if angle-at-point form. -/
theorem dist_sq_eq_dist_sq_add_dist_sq_iff_angle_eq_pi_div_two (p₁ p₂ p₃ : P) :
    dist p₁ p₃ * dist p₁ p₃ = dist p₁ p₂ * dist p₁ p₂ + dist p₃ p₂ * dist p₃ p₂ ↔
      ∠ p₁ p₂ p₃ = π / 2 := by
  erw [dist_comm p₃ p₂, dist_eq_norm_vsub V p₁ p₃, dist_eq_norm_vsub V p₁ p₂,
    dist_eq_norm_vsub V p₂ p₃, ← norm_sub_sq_eq_norm_sq_add_norm_sq_iff_angle_eq_pi_div_two,
    vsub_sub_vsub_cancel_right p₁, ← neg_vsub_eq_vsub_rev p₂ p₃, norm_neg]
/-- An angle in a right-angled triangle expressed using `arccos`. -/
theorem angle_eq_arccos_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2) :
    ∠ p₂ p₃ p₁ = Real.arccos (dist p₃ p₂ / dist p₁ p₃) := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [angle, dist_eq_norm_vsub' V p₃ p₂, dist_eq_norm_vsub V p₁ p₃, ← vsub_add_vsub_cancel p₁ p₂ p₃,
    add_comm, angle_add_eq_arccos_of_inner_eq_zero h]
/-- An angle in a right-angled triangle expressed using `arcsin`. -/
theorem angle_eq_arcsin_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2)
    (h0 : p₁ ≠ p₂ ∨ p₃ ≠ p₂) : ∠ p₂ p₃ p₁ = Real.arcsin (dist p₁ p₂ / dist p₁ p₃) := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [← @vsub_ne_zero V, @ne_comm _ p₃, ← @vsub_ne_zero V _ _ _ p₂, or_comm] at h0
  rw [angle, dist_eq_norm_vsub V p₁ p₂, dist_eq_norm_vsub V p₁ p₃, ← vsub_add_vsub_cancel p₁ p₂ p₃,
    add_comm, angle_add_eq_arcsin_of_inner_eq_zero h h0]
/-- An angle in a right-angled triangle expressed using `arctan`. -/
theorem angle_eq_arctan_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2)
    (h0 : p₃ ≠ p₂) : ∠ p₂ p₃ p₁ = Real.arctan (dist p₁ p₂ / dist p₃ p₂) := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [ne_comm, ← @vsub_ne_zero V] at h0
  rw [angle, dist_eq_norm_vsub V p₁ p₂, dist_eq_norm_vsub' V p₃ p₂, ← vsub_add_vsub_cancel p₁ p₂ p₃,
    add_comm, angle_add_eq_arctan_of_inner_eq_zero h h0]
/-- An angle in a non-degenerate right-angled triangle is positive. -/
theorem angle_pos_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2)
    (h0 : p₁ ≠ p₂ ∨ p₃ = p₂) : 0 < ∠ p₂ p₃ p₁ := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [← @vsub_ne_zero V, eq_comm, ← @vsub_eq_zero_iff_eq V, or_comm] at h0
  rw [angle, ← vsub_add_vsub_cancel p₁ p₂ p₃, add_comm]
  exact angle_add_pos_of_inner_eq_zero h h0
/-- An angle in a right-angled triangle is at most `π / 2`. -/
theorem angle_le_pi_div_two_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2) :
    ∠ p₂ p₃ p₁ ≤ π / 2 := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [angle, ← vsub_add_vsub_cancel p₁ p₂ p₃, add_comm]
  exact angle_add_le_pi_div_two_of_inner_eq_zero h
/-- An angle in a non-degenerate right-angled triangle is less than `π / 2`. -/
theorem angle_lt_pi_div_two_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2)
    (h0 : p₃ ≠ p₂) : ∠ p₂ p₃ p₁ < π / 2 := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [ne_comm, ← @vsub_ne_zero V] at h0
  rw [angle, ← vsub_add_vsub_cancel p₁ p₂ p₃, add_comm]
  exact angle_add_lt_pi_div_two_of_inner_eq_zero h h0
/-- The cosine of an angle in a right-angled triangle as a ratio of sides. -/
theorem cos_angle_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2) :
    Real.cos (∠ p₂ p₃ p₁) = dist p₃ p₂ / dist p₁ p₃ := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [angle, dist_eq_norm_vsub' V p₃ p₂, dist_eq_norm_vsub V p₁ p₃, ← vsub_add_vsub_cancel p₁ p₂ p₃,
    add_comm, cos_angle_add_of_inner_eq_zero h]
/-- The sine of an angle in a right-angled triangle as a ratio of sides. -/
theorem sin_angle_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2)
    (h0 : p₁ ≠ p₂ ∨ p₃ ≠ p₂) : Real.sin (∠ p₂ p₃ p₁) = dist p₁ p₂ / dist p₁ p₃ := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [← @vsub_ne_zero V, @ne_comm _ p₃, ← @vsub_ne_zero V _ _ _ p₂, or_comm] at h0
  rw [angle, dist_eq_norm_vsub V p₁ p₂, dist_eq_norm_vsub V p₁ p₃, ← vsub_add_vsub_cancel p₁ p₂ p₃,
    add_comm, sin_angle_add_of_inner_eq_zero h h0]
/-- The tangent of an angle in a right-angled triangle as a ratio of sides. -/
theorem tan_angle_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2) :
    Real.tan (∠ p₂ p₃ p₁) = dist p₁ p₂ / dist p₃ p₂ := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [angle, dist_eq_norm_vsub V p₁ p₂, dist_eq_norm_vsub' V p₃ p₂, ← vsub_add_vsub_cancel p₁ p₂ p₃,
    add_comm, tan_angle_add_of_inner_eq_zero h]
/-- The cosine of an angle in a right-angled triangle multiplied by the hypotenuse equals the
adjacent side. -/
theorem cos_angle_mul_dist_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2) :
    Real.cos (∠ p₂ p₃ p₁) * dist p₁ p₃ = dist p₃ p₂ := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [angle, dist_eq_norm_vsub' V p₃ p₂, dist_eq_norm_vsub V p₁ p₃, ← vsub_add_vsub_cancel p₁ p₂ p₃,
    add_comm, cos_angle_add_mul_norm_of_inner_eq_zero h]
/-- The sine of an angle in a right-angled triangle multiplied by the hypotenuse equals the
opposite side. -/
theorem sin_angle_mul_dist_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2) :
    Real.sin (∠ p₂ p₃ p₁) * dist p₁ p₃ = dist p₁ p₂ := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [angle, dist_eq_norm_vsub V p₁ p₂, dist_eq_norm_vsub V p₁ p₃, ← vsub_add_vsub_cancel p₁ p₂ p₃,
    add_comm, sin_angle_add_mul_norm_of_inner_eq_zero h]
/-- The tangent of an angle in a right-angled triangle multiplied by the adjacent side equals
the opposite side. -/
theorem tan_angle_mul_dist_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2)
    (h0 : p₁ = p₂ ∨ p₃ ≠ p₂) : Real.tan (∠ p₂ p₃ p₁) * dist p₃ p₂ = dist p₁ p₂ := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [ne_comm, ← @vsub_ne_zero V, ← @vsub_eq_zero_iff_eq V, or_comm] at h0
  rw [angle, dist_eq_norm_vsub V p₁ p₂, dist_eq_norm_vsub' V p₃ p₂, ← vsub_add_vsub_cancel p₁ p₂ p₃,
    add_comm, tan_angle_add_mul_norm_of_inner_eq_zero h h0]
/-- A side of a right-angled triangle divided by the cosine of the adjacent angle equals the
hypotenuse. -/
theorem dist_div_cos_angle_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2)
    (h0 : p₁ = p₂ ∨ p₃ ≠ p₂) : dist p₃ p₂ / Real.cos (∠ p₂ p₃ p₁) = dist p₁ p₃ := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [ne_comm, ← @vsub_ne_zero V, ← @vsub_eq_zero_iff_eq V, or_comm] at h0
  rw [angle, dist_eq_norm_vsub' V p₃ p₂, dist_eq_norm_vsub V p₁ p₃, ← vsub_add_vsub_cancel p₁ p₂ p₃,
    add_comm, norm_div_cos_angle_add_of_inner_eq_zero h h0]
/-- A side of a right-angled triangle divided by the sine of the opposite angle equals the
hypotenuse. -/
theorem dist_div_sin_angle_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2)
    (h0 : p₁ ≠ p₂ ∨ p₃ = p₂) : dist p₁ p₂ / Real.sin (∠ p₂ p₃ p₁) = dist p₁ p₃ := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [eq_comm, ← @vsub_ne_zero V, ← @vsub_eq_zero_iff_eq V, or_comm] at h0
  rw [angle, dist_eq_norm_vsub V p₁ p₂, dist_eq_norm_vsub V p₁ p₃, ← vsub_add_vsub_cancel p₁ p₂ p₃,
    add_comm, norm_div_sin_angle_add_of_inner_eq_zero h h0]
/-- A side of a right-angled triangle divided by the tangent of the opposite angle equals the
adjacent side. -/
theorem dist_div_tan_angle_of_angle_eq_pi_div_two {p₁ p₂ p₃ : P} (h : ∠ p₁ p₂ p₃ = π / 2)
    (h0 : p₁ ≠ p₂ ∨ p₃ = p₂) : dist p₁ p₂ / Real.tan (∠ p₂ p₃ p₁) = dist p₃ p₂ := by
  rw [angle, ← inner_eq_zero_iff_angle_eq_pi_div_two, real_inner_comm, ← neg_eq_zero, ←
    inner_neg_left, neg_vsub_eq_vsub_rev] at h
  rw [eq_comm, ← @vsub_ne_zero V, ← @vsub_eq_zero_iff_eq V, or_comm] at h0
  rw [angle, dist_eq_norm_vsub V p₁ p₂, dist_eq_norm_vsub' V p₃ p₂, ← vsub_add_vsub_cancel p₁ p₂ p₃,
    add_comm, norm_div_tan_angle_add_of_inner_eq_zero h h0]
end EuclideanGeometry
