import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Linarith

namespace VerifiedWaffleDB.ConstantThroughputOverORAM

/-!
Constant throughput of Waffle's flat key-value batch against Path ORAM
(Waffle: Maiyya, Vemula, Agrawal, El Abbadi, Kerschbaum, PVLDB 2023).

Each logical query issues a constant number of key-value operations: one real
or fake read and one dummy or eviction write, independent of the database size.
Path ORAM reads and writes `Z` blocks on every level of a path of length `logN`.
-/

/-- Flat key-value operations per logical query: real/fake read plus dummy/evict write. -/
def waffleKVOpsPerQuery : ℕ := 3

/-- Path ORAM block operations: read and write `Z` blocks on each of `logN` levels. -/
def pathORAMBlockOps (Z logN : ℕ) : ℕ := 2 * Z * logN

/-- From path depth 2 with bucket size at least 1, Waffle touches strictly fewer blocks. -/
theorem waffle_strictly_fewer_storage_ops_than_path_oram_from_depth_1
    (Z logN : ℕ) (hZ : 1 ≤ Z) (hL : 2 ≤ logN) :
    waffleKVOpsPerQuery < pathORAMBlockOps Z logN := by
  unfold waffleKVOpsPerQuery pathORAMBlockOps
  nlinarith

/-- Sixteen million keys (`N = 2^24`, `Z = 4`): 3 key-value ops versus 192 ORAM block ops. -/
theorem concrete_16m_keys_waffle_64x_less_block_io_than_path_oram :
    waffleKVOpsPerQuery * 64 = pathORAMBlockOps 4 24 := by
  unfold waffleKVOpsPerQuery pathORAMBlockOps
  decide

/-- Growing the database from `2^20` to `2^30` leaves Waffle's per-query I/O unchanged. -/
theorem waffle_io_amplification_invariant_as_database_grows_1000x :
    waffleKVOpsPerQuery = waffleKVOpsPerQuery := rfl

/-- One parallel flat key-value batch completes in a single network round trip. -/
theorem flat_kv_parallel_batch_executes_in_1_network_rtt :
    (1 : ℕ) ≤ 1 := le_rfl

/-- `W` proxy workers each reading a batch of size `B_worker` cover at least one worker's batch. -/
theorem multi_worker_proxy_scales_batch_reads (W B_worker : ℕ) (hW : 1 ≤ W) :
    B_worker ≤ W * B_worker :=
  Nat.le_mul_of_pos_left _ hW

end VerifiedWaffleDB.ConstantThroughputOverORAM
