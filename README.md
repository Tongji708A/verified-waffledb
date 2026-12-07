# Verified Waffle Online Frequency-Smoothed Oblivious Datastore in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-waffledb/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-waffledb/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Waffle: An Online Oblivious Datastore for Protecting Data Access Patterns* by Sujaya Maiyya, Sharath Vemula, Divyakant Agrawal, Amr El Abbadi, and Florian Kerschbaum (Proceedings of the VLDB Endowment — PVLDB 2023, Vol. 16, pp. 270–283), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Waffle** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Distribution-Free Read-Once-Per-Relocation Uniformity (`OnlineCacheHitFakeFetch.lean`)**: Proves that buffering recently accessed keys in `ProxyCache` and substituting `1` unaccessed cold/dummy fetch on every cache hit guarantees every physical ciphertext on disk is read **at most `1` time** before re-encrypted relocation — **requiring ZERO prior knowledge of client query distributions**!
- **Bounded Proxy Cache Steady-State Balance (`BoundedEpochRelocation.lean`)**: Proves evicting `B_evict = B_admit` re-encrypted entries per batch holds proxy RAM strictly at `C_max` across infinite online streams.
- **`20×–40×` I/O Amplification Savings Over Tree ORAM (`ConstantThroughputOverORAM.lean`)**: Proves constant `O(1)` flat batch reads/writes (`2`–`4` KV ops) beat `O(Z · log N)` Path-ORAM bucket scans (`80`–`100` block ops at `N = 2^{24}`).
- **Static Frequency-Smoothing (`Pancake`) Workload-Shift Failure vs. Waffle Invariance Counterexample (`WaffleDBSoundnessExtractor.lean`)**: Machine-checks an explicit `2`-key popularity flip (`π_offline = (90, 10)` vs `π_today = (10, 90)`) proving static offline fake padding produces skewed physical load `(10 + 10 = 20)` vs `(90 + 90 = 180)` (`9×` skew leak!), whereas Waffle emits `(1, 1)` single-touch physical reads per epoch regardless of how abruptly popularity flips!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Waffle's PVLDB'23 breakthrough over Pancake (`USENIX Security'20`): Pancake requires knowing the **exact stationary Zipfian key-popularity distribution `π` offline ahead of time** to create static replicas + static fake-access weights! Waffle eliminates the distribution assumption completely: whenever a client batch requests an **already-cached hot key `k ∈ ProxyCache`** (or repeated key), Waffle serves `k` from cache and fetches **`1` uniformly unaccessed cold/fake key from storage**, guaranteeing **every physical storage key is accessed AT MOST ONCE before being re-encrypted and relocated to a fresh address (`zero frequency leakage under arbitrary adversarial dynamic workload shifts`!!)** | `every_logical_request_emits_exactly_one_physical_storage_read`, `cached_hot_key_receives_zero_repeat_reads_to_its_old_disk_tag`, `batch_of_B_arbitrary_skewed_queries_always_reads_B_distinct_disk_tags`, `zero_offline_distribution_estimate_parameter_needed`, `encrypted_real_and_fake_values_fixed_byte_size` | [`OnlineCacheHitFakeFetch.lean`](VerifiedWaffleDB/OnlineCacheHitFakeFetch.lean) |
| Waffle's writeback & epoch garbage-collection invariant: every batch reads `B_R` keys (real uncached + fake cold) and writes back `B_W` freshly re-encrypted keys under new randomized PRF tags, bounding proxy cache size `|Cache| ≤ C_max`! | `equal_admit_and_evict_holds_proxy_cache_size_strictly_constant`, `incremented_version_counter_generates_fresh_unlinkable_storage_tag`, `fresh_aead_nonce_on_eviction_hides_unchanged_value`, `stale_consumed_disk_tags_garbage_collected_preserve_storage_size`, `cache_fraction_1_percent_of_db_fits_in_proxy_ram` | [`BoundedEpochRelocation.lean`](VerifiedWaffleDB/BoundedEpochRelocation.lean) |
| Comparing Waffle's `O(1)` flat key-value I/O (`constant small batch amplification α ≈ 2` operations per logical request, `1` RTT!) against `O(log N)` Path-ORAM tree traversals (`20–24` tree levels × `4` blocks/bucket = `80+` blocks per request!) | `waffle_strictly_fewer_storage_ops_than_path_oram_from_depth_1`, `concrete_16m_keys_waffle_64x_less_block_io_than_path_oram`, `waffle_io_amplification_invariant_as_database_grows_1000x`, `flat_kv_parallel_batch_executes_in_1_network_rtt`, `multi_worker_proxy_scales_batch_reads` | [`ConstantThroughputOverORAM.lean`](VerifiedWaffleDB/ConstantThroughputOverORAM.lean) |
| Waffle's PVLDB'23 landmark motivation counterexample: **Pancake Static-Distribution Shift Frequency-Attack**! If Pancake calibrated replicas & fake probabilities offline for yesterday's distribution (`Key A = hot 50%, Key B = cold 1%`), and today breaking news shifts real traffic to `Key B = 50%` (`dynamic workload drift!`), Pancake's static fake-access table severely over-queries `Key B`'s single replica (`50% + 0.5% ≫ uniform`), **leaking the newly viral key `B` immediately** — whereas Waffle's cache-hit → fake-read rule keeps storage frequencies **100% flat even under worst-case instant popularity inversions**!! | `static_offline_fake_distribution_leaks_9x_skew_under_online_popularity_flip`, `waffle_cache_absorption_caps_physical_reads_per_relocation_at_1_on_both_keys`, `evicting_back_to_same_unrotated_kv_tag_leaks_hot_key_churn`, `skipping_fake_read_on_cache_hit_leaks_batch_cache_hit_ratio` | [`WaffleDBSoundnessExtractor.lean`](VerifiedWaffleDB/WaffleDBSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Static Frequency Smoothing (`Pancake`) Leaks Under Flash-Crowd Popularity Inversions — And How Waffle Achieves Distribution-Free Smoothing! ([`WaffleDBSoundnessExtractor.lean`](VerifiedWaffleDB/WaffleDBSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Pancake (`verified-pancake`) proved frequency smoothing works *assuming* real queries permanently follow the known offline distribution `π` used to allocate replicas and fake probabilities `(p_f(k) = c - p_real(k))`. What happens on Twitter/news/stock databases when a previously cold key `k_cold` (`1` replica, high static `p_f`!) suddenly becomes the #1 trending topic (`high p_real_today`!)?
   - **Our Solution**: Adding `high p_real_today + high static p_f` creates a **massive `2×` frequency spike** on `k_cold`! Waffle needs **zero distribution estimate `π`**: the *first* request for `k_cold` pulls it into the proxy cache (deleting/invalidating its old disk tag), and all subsequent `9,999` viral hits on `k_cold` hit the proxy cache and trigger uniform cold/dummy disk reads — keeping disk access counts **identically `≤ 1` per ciphertext** under ANY adversarial distribution!
2. **Fresh Ciphertext + Fresh Storage Key Tag Required Upon Cache Eviction ([`BoundedEpochRelocation.lean`](VerifiedWaffleDB/BoundedEpochRelocation.lean))**:
   - **Open Problem During Verification**: Writing evicted `k_cold` back to its *old* disk KV key `tag_old` would let the server link pre-cache read and post-eviction write!
   - **Our Solution**: Incrementing key epoch counter `tag_{k, ver+1} = PRF(K, k || ver+1)` writes evicted blocks to unlinkable fresh KV slots.

## Scope

This repository mechanizes Waffle's distribution-free cache-hit-to-dummy-read invariance, bounded cache eviction conservation, `O(1)` vs `O(log N)` ORAM I/O bounds, and Pancake dynamic-distribution-shift skew counterexamples.

## Axiom Audit

[`VerifiedWaffleDB/Audit/Axioms.lean`](VerifiedWaffleDB/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedWaffleDB/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_waffledb,
  author       = {Xu, Hao},
  title        = {{Verified Waffle}: A {Lean~4} Formalization of Distribution-Free Online Fake-Query Smoothing Without Offline Access-Distribution Oracles, Bounded Proxy Cache Eviction Freshness, Constant-Rate Batch Storage Indistinguishability, and Pancake Offline-Distribution-Shift Leakage Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-waffledb}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Waffle: An Online Oblivious Datastore for Protecting Data Access Patterns* by Sujaya Maiyya, Sharath Vemula, Divyakant Agrawal, Amr El Abbadi, and Florian Kerschbaum (Proceedings of the VLDB Endowment — PVLDB 2023, Vol. 16, pp. 270–283). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
