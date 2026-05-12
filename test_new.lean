import Mathlib
open Set Filter Topology

/-- In a first-countable topological space X, a point x is in the closure of A iff
    there exists a sequence in A that converges to x. -/
theorem closure_iff_seq_limit {X : Type _} [TopologicalSpace X] [FirstCountableTopology X] {A : Set X} {x : X} :
    x ∈ closure A ↔ ∃ (u : ℕ → X), (∀ n, u n ∈ A) ∧ Tendsto u atTop (𝓝 x) := by
  constructor
  · intro hx
    have hcount : (𝓝 x).IsCountablyGenerated := by infer_instance
    rcases hcount.exists_antitone_basis with ⟨V, hVbasis⟩
    let hVanti : Antitone V := hVbasis.antitone
    let hb : (𝓝 x).HasBasis (fun _ : ℕ => True) V := hVbasis.toHasBasis
    have mem_V : ∀ n, V n ∈ 𝓝 x := fun n => hb.mem_of_mem trivial
    have nonempty_inter : ∀ n, (V n ∩ A).Nonempty := by
      intro n
      exact (mem_closure_iff_nhds.mp hx) (V n) (mem_V n)
    choose u hu using nonempty_inter
    have hu_mem_A : ∀ n, u n ∈ A := fun n => (hu n).2
    have hu_mem_V : ∀ n, u n ∈ V n := fun n => (hu n).1
    have h_tendsto : Tendsto u atTop (𝓝 x) := by
      apply tendsto_nhds.mpr
      intro U hU
      rcases hb.mem_iff.mp hU with ⟨i, _, hi⟩
      apply Filter.eventually_atTop.mpr
      refine ⟨i, fun n hn => hi (hVanti hn (hu_mem_V n))⟩
    exact ⟨u, hu_mem_A, h_tendsto⟩
  · intro ⟨u, hu, hlim⟩
    exact hlim.mem_closure (eventually_of_forall hu)
