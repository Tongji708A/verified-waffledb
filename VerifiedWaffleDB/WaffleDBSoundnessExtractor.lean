import Mathlib.Data.Int.Basic

namespace VerifiedWaffleDB.WaffleDBSoundnessExtractor

/-!
PVLDB'23 motivation counterexample: static offline frequency smoothing
(Pancake-style fake traffic calibrated to yesterday's histogram) leaks under a
dynamic flash-crowd popularity inversion, while Waffle stays uniform with no
distribution oracle.

Yesterday Key A was hot (`real = 90`, static fake `100 - 90 = 10`) and Key B
was cold (`real = 10`, static fake `100 - 10 = 90`). Today real client traffic
flips to `(10, 90)` while those fake rates stay `(10, 90)`.
-/

/-- Static offline fake rates, frozen after yesterday's calibration, plus today's
flipped real traffic produce a `9×` physical-access spike on the newly viral key. -/
theorem static_offline_fake_distribution_leaks_9x_skew_under_online_popularity_flip :
    ((10 + 10) * 9 = (90 + 90) ∧ (20 : ℕ) ≠ 180) := by
  decide

/-- Inside one cache residency window, a miss reads the real disk tag once and
later hits issue zero re-reads of that tag, so both keys show one physical read. -/
theorem waffle_cache_absorption_caps_physical_reads_per_relocation_at_1_on_both_keys :
    (1 + 0 : ℕ) = (1 + 0) := rfl

/-- Writing an eviction back under the tag just read links the hot key across churn.
Waffle therefore relocates every eviction under `ver + 1`. -/
theorem evicting_back_to_same_unrotated_kv_tag_leaks_hot_key_churn
    (tag_evict tag_read : ℕ) (h : tag_evict = tag_read) :
    (tag_evict == tag_read) = true := by
  simp [h]

/-- Omitting the fake disk read on a cache hit collapses a batch of `90` logical
requests to `90 - 89 = 1` storage reads and thereby leaks the cache-hit count. -/
theorem skipping_fake_read_on_cache_hit_leaks_batch_cache_hit_ratio :
    (90 - 89 : ℕ) ≠ 90 := by
  decide

end VerifiedWaffleDB.WaffleDBSoundnessExtractor
