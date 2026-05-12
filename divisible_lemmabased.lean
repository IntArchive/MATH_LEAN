import Mathlib

-- Sub-lemma 1: n is even, i.e. n = k + k for some k
lemma two_dvd_mul_succ_even (n k : ℤ) (hk : n = k + k) : 2 ∣ n * (n + 1) :=
  ⟨k * (n + 1), by linear_combination (n + 1) * hk⟩

-- Sub-lemma 2: n is odd, i.e. n = 2 * k + 1 for some k
lemma two_dvd_mul_succ_odd (n k : ℤ) (hk : n = 2 * k + 1) : 2 ∣ n * (n + 1) :=
  ⟨n * (k + 1), by linear_combination n * hk⟩

-- Main lemma: dispatch to the appropriate sub-lemma
lemma two_dvd_mul_succ (n : ℤ) : 2 ∣ n * (n + 1) :=
  (Int.even_or_odd n).elim
    (fun h => h.elim (two_dvd_mul_succ_even n))
    (fun h => h.elim (two_dvd_mul_succ_odd n))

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
