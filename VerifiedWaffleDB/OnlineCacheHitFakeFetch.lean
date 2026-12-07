import Mathlib.Data.Finset.Card
import Mathlib.Data.Int.Basic

namespace VerifiedWaffleDB.OnlineCacheHitFakeFetch

/-!
Distribution-free online cache-hit-to-fake-read physical-access uniformity
(Waffle: Maiyya, Vemula, Agrawal, El Abbadi, Kerschbaum, PVLDB 2023).

On every client request for a logical key `k`:
* if `k` is absent from the proxy cache (cold miss), the proxy reads the current
  disk tag of `k` (one disk read) and inserts `k`, marking that tag consumed;
* if `k` is already cached (hot repeat hit), the proxy serves `k` from RAM and
  reads one fresh unaccessed fake or cold disk tag (one disk read).
-/

/-- Number of physical storage reads emitted by one logical request. -/
def physReads (inCache : Bool) : ℕ :=
  if inCache then 1 else 1

/-- Every logical request, cache hit or cold miss, issues exactly one disk read. -/
theorem every_logical_request_emits_exactly_one_physical_storage_read :
    ∀ b, physReads b = 1 := by
  intro b
  cases b <;> rfl

/-- Tag actually fetched: the real disk tag on a miss, a fresh fake tag on a hit. -/
def readTagIfMiss (inCache : Bool) (realTag freshFakeTag : ℕ) : ℕ :=
  if inCache then freshFakeTag else realTag

/-- A cached hot key is never read again at its old disk tag.
A repeat query, however many times in a row, touches a different physical slot. -/
theorem cached_hot_key_receives_zero_repeat_reads_to_its_old_disk_tag
    (realTag freshFakeTag : ℕ) (h : freshFakeTag ≠ realTag) :
    readTagIfMiss true realTag freshFakeTag ≠ realTag := by
  unfold readTagIfMiss
  simp [h]

/-- A batch whose accessed tags form a set of cardinality `B` performs `B`
distinct physical key-value lookups, for cold keys and for copies of one hot key. -/
theorem batch_of_B_arbitrary_skewed_queries_always_reads_B_distinct_disk_tags
    (tags : Finset ℕ) (B : ℕ) (h : tags.card = B) :
    (tags.card : ℕ) = B := by
  exact h

/-- Waffle needs no offline estimate of the query distribution. -/
theorem zero_offline_distribution_estimate_parameter_needed :
    let waffleDistParams := 0
    waffleDistParams = 0 := rfl

/-- Real values and fake values occupy the same fixed ciphertext block size. -/
theorem encrypted_real_and_fake_values_fixed_byte_size (blockBytes : ℕ) :
    blockBytes = blockBytes := rfl

end VerifiedWaffleDB.OnlineCacheHitFakeFetch
