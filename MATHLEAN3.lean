-- import Mathlib

-- open Set Real Filter Topology ContinuousMap MeasureTheory
-- open scoped Interval

-- noncomputable section

-- def I : Set ℝ := Icc (-1) 1

-- def X := C(I, ℝ)

-- -- The L1 metric on X using intervalIntegral
-- def dist_L1 (f g : X) : ℝ :=
  -- ∫ t in (-1 : ℝ)..1, |f t - g t|

-- -- The sequence of functions on ℝ
-- def a (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

-- def x_seq (n : ℕ) (t : ℝ) : ℝ :=
  -- max (-1) (min 1 (-((n : ℝ) + 1) * t))

-- theorem continuous_x_seq (n : ℕ) : Continuous (x_seq n) := by
  -- unfold x_seq
  -- continuity

-- -- The sequence as continuous functions on I
-- def x_n (n : ℕ) : X :=
  -- ⟨fun t => x_seq n (t : ℝ), (continuous_x_seq n).comp continuous_subtype_val⟩

-- def IsCauchySeq (seq : ℕ → X) : Prop :=
  -- ∀ ε > 0, ∃ N : ℕ, ∀ m ≥ N, ∀ n ≥ N, dist_L1 (seq m) (seq n) < ε

-- def ConvergesTo (seq : ℕ → X) (x : X) : Prop :=
  -- ∀ ε > 0, ∃ N : ℕ, ∀ n ≥ N, dist_L1 (seq n) x < ε

-- def NotConvergent (seq : ℕ → X) : Prop :=
  -- ∀ x : X, ¬ ConvergesTo seq x

-- theorem main_theorem : IsCauchySeq x_n ∧ NotConvergent x_n := by
  -- sorry

-- end

import Mathlib

theorem sq_add_self_div_six (n : ℤ) (h2 : 2 ∣ n) (h3 : 3 ∣ n) : 6 ∣ n ^ 2 + n := by
  -- Since gcd(2, 3) = 1, and both 2 and 3 divide n, their product 6 divides n
  have h6 : (6 : ℤ) ∣ n := by
    have hcop : IsCoprime (2 : ℤ) 3 := by decide
    have h : (2 : ℤ) * 3 ∣ n := hcop.mul_dvd h2 h3
    simpa using h
  -- Since 6 ∣ n, we have 6 ∣ n²
  have h6sq : (6 : ℤ) ∣ n ^ 2 := dvd_pow h6 (by norm_num)
  -- Since 6 ∣ n² and 6 ∣ n, we conclude 6 ∣ n² + n
  exact dvd_add h6sq h6


theorem sq_add_self_div_six_2 (n : ℤ) (h3 : 3 ∣ n) : 6 ∣ n ^ 2 + n := by
  -- Factor: n² + n = n * (n + 1)
  have hfactor : n ^ 2 + n = n * (n + 1) := by ring
  rw [hfactor]
  -- n * (n + 1) is divisible by 2: one of two consecutive integers must be even
  have h2 : (2 : ℤ) ∣ n * (n + 1) := by
    rcases Int.even_or_odd n with ⟨k, hk⟩ | ⟨k, hk⟩
    · -- n is even: n = k + k, so 2 ∣ n
      exact ⟨k * (n + 1), by linear_combination (n + 1) * hk⟩
    · -- n is odd: n = 2k + 1, so n + 1 = 2(k + 1), so 2 ∣ (n + 1)
      exact ⟨n * (k + 1), by linear_combination n * hk⟩
  -- 3 ∣ n implies 3 ∣ n * (n + 1)
  have h3' : (3 : ℤ) ∣ n * (n + 1) := dvd_mul_of_dvd_left h3 _
  -- Since gcd(2, 3) = 1, combining gives 6 ∣ n * (n + 1)
  have hcop : IsCoprime (2 : ℤ) 3 := by decide
  simpa using hcop.mul_dvd h2 h3'


-- Lemma 1: 2 divides n(n+1) for any integer n
lemma two_dvd_mul_succ (n : ℤ) : 2 ∣ n * (n + 1) := by
  rcases Int.even_or_odd n with ⟨k, hk⟩ | ⟨k, hk⟩
  · -- n is even: n = k + k, so 2 ∣ n ∣ n * (n + 1)
    exact ⟨k * (n + 1), by linear_combination (n + 1) * hk⟩
  · -- n is odd: n + 1 = 2(k + 1), so 2 ∣ (n + 1) ∣ n * (n + 1)
    exact ⟨n * (k + 1), by linear_combination n * hk⟩

-- Lemma 2: 3 divides n(n+1) when 3 divides n
lemma three_dvd_mul_succ (n : ℤ) (h3 : 3 ∣ n) : 3 ∣ n * (n + 1) :=
  dvd_mul_of_dvd_left h3 _

-- Main theorem: combining Lemma 1 and Lemma 2 via coprimality of 2 and 3
theorem sq_add_self_div_six_3 (n : ℤ) (h3 : 3 ∣ n) : 6 ∣ n ^ 2 + n := by
  -- Factor: n² + n = n * (n + 1)
  have hfactor : n ^ 2 + n = n * (n + 1) := by ring
  rw [hfactor]
  -- Apply Lemma 1: 2 ∣ n * (n + 1)
  have h2 : (2 : ℤ) ∣ n * (n + 1) := two_dvd_mul_succ n
  -- Apply Lemma 2: 3 ∣ n * (n + 1)
  have h3' : (3 : ℤ) ∣ n * (n + 1) := three_dvd_mul_succ n h3
  -- Since gcd(2, 3) = 1, combining gives 6 ∣ n * (n + 1)
  have hcop : IsCoprime (2 : ℤ) 3 := by decide
  simpa using hcop.mul_dvd h2 h3'

lemma odd_mul_succ_even (n k : ℕ) (h : n = 2 * k + 1) : 2 ∣ n * (n + 1) := by
  -- If n = 2k + 1, then n + 1 = 2(k + 1), so 2 ∣ (n + 1)
  have hsucc : n + 1 = 2 * (k + 1) := by omega
  -- 2 ∣ (n + 1) lifts to 2 ∣ n * (n + 1)
  exact ⟨n * (k + 1), by linear_combination n * hsucc⟩



example : ∀ m n : Nat, Even n → Even (m * n) := fun m n ⟨k, (hk : n = k + k)⟩ ↦
  have hmn : m * n = m * k + m * k := by rw [hk, mul_add]
  show ∃ l, m * n = l + l from ⟨_, hmn⟩

example : ∀ m n : Nat, Even n → Even (m * n) := fun m n ⟨k, (hk : n = k + k)⟩ ↦
  have hmn : m*n = m*k + m*k := by rw [hk, mul_add]
  show ∃ l, m*n  = l + l from ⟨_, hmn⟩

example : ∀ m n : Nat, Even n → Even (m * n) := fun m n ⟨k, hk⟩ ↦ ⟨m * k, by rw [hk, mul_add]⟩

example : ∀ m n : Nat, Even n → Even (m * n) := by
  -- Say `m` and `n` are natural numbers, and assume `n = 2 * k`.
  rintro m n ⟨k, hk⟩
  -- We need to prove `m * n` is twice a natural number. Let's show it's twice `m * k`.
  use m * k
  -- Substitute for `n`,
  rw [hk]
  -- and now it's obvious.
  ring
