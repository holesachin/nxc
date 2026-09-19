# Laptop freezes under load: investigation

**Investigated:** 2026-09-19, Asia/Kolkata (UTC+05:30)  
**Host:** `nixos`, HP Victus 15-fb3xxx  
**Status:** Multiple failure modes confirmed; no single explanation established for every reported freeze.

## Executive summary

The user reports desktop jitter, slowdowns, and occasional freezes requiring a forced shutdown during tests or CPU-heavy work, sometimes with only one core busy. This also happens without manually using llama.cpp.

CPU saturation alone does not explain these symptoms. Ordinary CPU-bound work should normally share CPU time with interactive applications. However, CPU percentage says nothing about storage stalls, memory reclaim, graphics-driver waits, or firmware problems.

The strongest evidence is:

1. **Repeated NVMe command timeouts and controller resets**, across two historical kernel versions. Root and home are on this SSD. Storage stalls can make the entire desktop appear frozen.
2. **Global memory exhaustion, including an incident without llama.cpp present.** At least four retained kernel OOM events exhausted virtually all swap.
3. **No active early-OOM monitoring:** `systemd-oomd` runs, but `oomctl` lists zero monitored cgroups.
4. **A separate background embedding-cache problem:** llama.cpp accumulated approximately 7 GiB of prompt cache before one OOM. This explains a contributor to those later memory incidents, not every freeze.
5. Thermal and hybrid-GPU issues remain possible, but the retained logs do not establish them as the cause.

**Priority:** back up important data, obtain privileged SSD health information, then test storage and memory hypotheses separately. Do not change several kernel parameters at once.

## 1. Scope and limits

Performed read-only inspection of repository configuration, runtime sysfs/procfs data, systemd state, retained journals, filesystem error counters, and upstream documentation/source. No stress test, SSD self-test, scrub, firmware update, service restart, or new configuration change was performed for this report.

Two earlier user-requested edits remain in the working tree:

- `hosts/nixos/default.nix`: `amdgpu.gttsize=10240` → `amdgpu.gttsize=3072`.
- `hosts/nixos/desktop.nix`: `services.thermald.enable = false`.

**Those edits were not fully reflected in the inspected runtime:** `/proc/cmdline` still contains `amdgpu.gttsize=10240`; thermald remains enabled but inactive. Running and booted system-generation paths also differ. Repository edits, activated services, and booted kernel parameters must be tracked separately.

Unrelated pre-existing tmux changes were not modified.

Limitations:

- No precise user-confirmed timestamp or triggering command for a particular freeze.
- No temperature, memory-pressure, or disk-latency recording from the unlogged hard freezes.
- SMART/NVMe admin commands require root. The attempted read-only SMART query was blocked by `sudo: a password is required`.
- A forced reset can prevent the final fault from reaching the journal. Missing errors do not prove absence of a kernel/driver failure.
- Historical failures occurred on older kernels; recurrence on the current kernel has not been demonstrated.

## 1.1 Fixes tried and results

Only the following two configuration changes were requested and made during this investigation. Neither has a demonstrated effect on freezes yet.

| Change | Location | Validation performed | Runtime status / observed result | How to revert |
|---|---|---|---|---|---|
| Reduce AMD GTT setting from 10240 to 3072 MiB (3 GiB) | `hosts/nixos/default.nix`, `boot.kernelParams` | Nix evaluation returned `amdgpu.gttsize=3072`; diff check passed | **Edited, not active in the inspected boot.** `/proc/cmdline` still says `10240`. No post-reboot comparison or improvement established. The parameter is deprecated; reducing it does not reclaim a permanently reserved 7 GiB. | Restore `amdgpu.gttsize=10240`, rebuild the boot configuration, and reboot; or boot a retained previous generation. |
| Disable thermald | `hosts/nixos/desktop.nix`, `services.thermald.enable` | Nix evaluation returned `false`; diff check passed | **Edited, not reflected in inspected unit enablement.** Runtime unit remained enabled but inactive, having exited with `Unsupported cpu model or platform`. No improvement established. | Restore `services.thermald.enable = true` and rebuild/switch, or restore a previous system generation. |

The earlier assistant supplied rebuild/reboot commands but did not execute them. No full system build, activation, or reboot was performed by the assistant. Do not interpret “evaluation passed” as “the fix was deployed” or “the freeze is fixed.”

**Diagnostics attempted, not fixes:**

- Read-only SMART query: blocked because sudo required a password; SSD health remains unverified.
- Btrfs device-stat reads: completed; current counters were zero. No repair or counter reset was performed.
- Historical journal and resource inspection: completed; exposed both NVMe reset incidents and independent OOM incidents.
- Kernel versions 6.18.44 and 6.18.49 were found in historical logs, and 6.18.52 is running. This is **not** a controlled kernel A/B test performed during this investigation.

**Suggested but not tried/applied by the assistant:** APST disablement, SSD/BIOS firmware updates, embedding-cache/batch changes, memory limits, oomd enrollment, Nix parallelism limits, GPU environment cleanup, alternative kernel boot, fan-profile changes, and CPU C-state workarounds. No outcomes should be claimed for them.

### Future experiment log

Record one change per experiment. Preserve the previous boot generation and avoid the `nixup` alias during rollback-sensitive testing: it deletes older generations and runs garbage collection before rebuilding.

| Date/time and boot ID | Single change | Exact workload / AC / displays | Baseline symptom or count | Result and monitoring evidence | Kept or reverted |
|---|---|---|---|---|---|
| Not yet run | — | — | — | — | — |

A short successful run is inconclusive for an intermittent failure. If a workload does freeze, record whether console switching or SSH still works and preserve the relevant journal window before another change.

## 2. Hardware and runtime baseline

| Component | Observed |
|---|---|
| Laptop / board | HP Victus 15-fb3xxx / 8DD0 |
| BIOS | F.02, dated 2024-11-20; latest available version not verified |
| CPU | AMD Ryzen 5 8645HS, 6 cores / 12 threads |
| Usable RAM | Approximately 14.8 GiB |
| Swap | Approximately 7.4 GiB zram, zstd; no disk-backed swap observed |
| Graphics | Radeon 760M + NVIDIA RTX 3050 Laptop, 6 GiB VRAM |
| Current kernel | 6.18.52, PREEMPT_DYNAMIC build |
| NVIDIA driver | 595.71.05 |
| Desktop | Hyprland 0.55.4 |
| SSD | WD PC SN5000S SDEPNSJ-512G-1006, 512 GB nominal |
| SSD firmware / PCI ID | HPS1N5A / 15b7:5036 |
| Filesystems | Btrfs `/` and `/home`, separate partitions on the same SSD |
| CPU frequency driver | `amd-pstate-epp` |
| Active CPU policy | `performance` governor and EPP in sampled policies |
| NVMe I/O timeout | 30 seconds |
| NVMe default APST latency budget | 100000 microseconds |

At a later idle snapshot, approximately 8.5 GiB RAM was available and memory/IO pressure averages were zero. That describes the snapshot, not the state during historical freezes.

## 3. Confirmed storage failures

### Timeline

All times below are local IST. Timeout-message counts include the final reset message and describe the inspected windows, not distinct hardware failures.

| Controller reset | Boot ID | Kernel | Timeout messages in nearby window |
|---|---|---|---:|
| 2026-08-28 03:13:49 | `624c1570235d49c68bc341e2e3b5ea17` | 6.18.44 | 47 |
| 2026-08-30 19:57:24 | `7189f4adcb714a27981bfe20ce9662db` | 6.18.44 | 34 |
| 2026-09-09 03:15:04 | `50a84c97b86841969c9d76b9ad43ef79` | 6.18.49 | 47 |

Representative September 9 evidence:

```text
nvme nvme0: ... timeout, aborting req_op:WRITE(1) ...
nvme nvme0: ... timeout, aborting req_op:READ(0) ...
nvme nvme0: ... timeout, reset controller
I/O error, dev nvme0n1, sector 10540776 op 0x0:(READ) ...
```

August 30 also records block-device read errors. The inspected event windows were August 28 03:10–03:16, August 30 19:53–20:00, and September 9 03:12–03:18.

### Interpretation

This is stronger evidence than an assumption that CPU load causes the freezes. Applications need storage for executable pages, libraries, files, and filesystem metadata even when substantial RAM is available. A stalled root/home device can block applications and desktop services.

**Confirmed:** commands timed out and the driver reset the controller.  
**Not confirmed:** failing NAND, an APST bug, firmware defect, PCIe instability, or whether a broader system stall contributed to the timeouts. These possibilities require further discrimination.

Additional checks:

- No matching suspend/resume, OOM, or scheduled maintenance event was found in the inspected reset windows.
- This weakens an immediate suspend-resume or scheduled TRIM/GC explanation; it does not exclude normal power-state transitions or unscheduled I/O.
- Btrfs device counters for `/` and `/home` currently report zero read/write/flush/corruption/generation errors. This is reassuring, but does not erase the historical block-layer errors or constitute an SSD health test.
- Sampled SSD temperatures were around 44–46 °C, not measurements from a failure.
- Current PCI runtime power control is `on`, status `active`, with zero runtime-suspended time. **PCI runtime suspend and NVMe autonomous power states are different mechanisms.** This does not establish that APST is disabled.
- The actual APST feature table has not been read; the module latency parameter alone is insufficient to prove its active state.
- Historical boots allocated a 64 MiB NVMe host memory buffer. No evidence establishes a host-memory-buffer defect; do not conflate unrelated Windows/other-firmware reports with this machine.

### Research relevance

ArchWiki documents the same timeout/reset pattern for some NVMe power-saving failures. Linux v6.18 source confirms that a zero APST latency budget disables APST. That justifies a controlled diagnostic test, **not a claim that this exact SSD/firmware is affected by a known APST defect**. The v6.18 source is a reference baseline, not a complete audit of the running 6.18.52 stable patches.

## 4. Confirmed memory exhaustion, including without llama.cpp

### August 20: no llama.cpp in the OOM task list

At **2026-08-20 16:45:02**, a global OOM killed a Brave process:

```text
Free swap  = 176kB
Total swap = 7803900kB
Out of memory: Killed process 700796 (brave) ...
```

The kernel's task list contained **no `llama-server`**. Larger resident-plus-swapped processes included:

| Process | Resident MiB | Swapped MiB |
|---|---:|---:|
| Nix | 772 | 889 |
| OpenCode instance | 548 | 246 |
| OpenCode instance | 479 | 304 |
| OpenCode instance | 485 | 273 |
| OpenCode instance | 500 | 206 |
| Zen | 417 | 216 |
| Node instance | 17 | 569 |
| Another Node instance | 15 | 568 |

These are individual process figures, not a non-overlapping system-memory accounting total. Shared mappings can overlap. The selected OOM victim is not necessarily the largest consumer; OOM adjustments affect selection.

This independently confirms the user's point: **llama.cpp is not necessary for memory exhaustion on this laptop.**

### September 16: background embedding cache and build pressure

Three global OOMs occurred at **05:43:40, 07:44:27, and 16:14:30**. Free swap was **244 KiB, 40 KiB, and zero**, respectively.

Before the first event:

```text
Sep 16 05:42:44 llama-server:
cache state: 604 prompts, 7146.070 MiB (limits: 8192.000 MiB, ...)
```

The first OOM task table attributed approximately **3.1 GiB resident + 5.6 GiB swapped** to llama-server. Its logs identify an 8192 MiB prompt-cache limit. This is stronger evidence of its contribution than merely observing it was killed.

`~/.config/systemd/user/qwen3-embedding.service` starts with the user session and restarts after failure. Agentmemory embedding activity was visible around the incident, so not manually launching llama.cpp does not mean the service is unused. The service also enables CUDA unified memory and has no systemd memory cap. Unified memory is a possible additional pressure source, not a proven explanation for all its allocations.

The third event included multiple `cc1plus` processes consuming hundreds of MiB each and a Nix process around **873 MiB resident + 788 MiB swapped**. Thus builds also materially contributed.

Upstream llama.cpp documents `--cache-ram`, with an 8192 MiB default and `0` to disable the prompt cache. This is a more directly evidenced knob for the cache growth than speculative batch-size changes alone.

### Why zram does not make this harmless

Zram swap is compressed data stored in physical RAM, not an extra physical 7.4 GiB. Compression effectiveness varies with the workload. At the first September OOM, the kernel reported very large zram allocator usage, including about 5.10 GiB attributed to `mm/zsmalloc.c` in allocation profiling.

Reclaim, compression/decompression, and repeated file-page refaults can make the desktop unresponsive before the kernel finally kills a process. Disk reads during such pressure are not evidence of disk-backed swap: only zram swap was observed.

## 5. Missing early memory-pressure protection

Observed `oomctl` output:

```text
Swap Monitored CGroups:
Memory Pressure Monitored CGroups:
```

Both lists are empty. The pinned NixOS module defaults `systemd.oomd.enable` to true, while `enableRootSlice`, `enableSystemSlice`, and `enableUserSlices` default to false. Evaluated configuration matches that state.

Therefore an active oomd process currently provides **no configured early intervention**. The kernel OOM killer remains active, but often acts only after severe pressure.

**Important scope hazard:** the compositor runs in `/user.slice/user-1000.slice/session-2.scope`, not its own systemd user app service. Broad oomd enrollment can select a session scope and terminate desktop applications together. Do not enable global killing blindly. Isolate heavy jobs into separate scopes/services and inspect cgroup ownership before choosing policy.

Nix build settings are also permissive: `max-jobs = auto` (12 here) and `cores = 0` (all available cores per cooperating builder). Multiple builds can overlap; this is not a global 12-thread limit. It can amplify memory and I/O load. It is not proof that every failure was a Nix build.

## 6. Secondary hypotheses and negative findings

### Graphics / hybrid GPU — plausible, unconfirmed locally

A public HP Victus report uses the same Ryzen 8645HS / Radeon 760M / RTX 3050 combination and describes hard freezes with `DMCUB`, `flip_done timed out`, and `commit wait timed out` errors. It is a different Victus submodel and software environment.

No such signatures, NVIDIA Xid errors, or matching GPU-reset messages were found in the searched retained kernel journal. That lowers confidence in applying those workarounds here. The linked AMD tracker could not be retrieved, so its diagnosis/fix status was not verified.

The configuration globally exports NVIDIA offload variables and uses both GPUs. An external HDMI display is also configured; a dGPU-connected output can legitimately keep NVIDIA active. GPU activity alone is not proof of faulty offloading or a freeze cause.

Hyprland's sampled main thread used `SCHED_RR`, priority 1, and its allowed CPUs were `0-11`. It was not pinned to a single CPU. This weakens a simple foreground-task-versus-compositor CPU-affinity explanation, without excluding driver waits or other scheduling problems.

### Thermal / firmware — needs synchronized measurements

Samples ranged from approximately 62 °C to 83–86 °C CPU temperature. Fans responded, reaching roughly 5200–5400 RPM during earlier inspection. Neither a warm sample nor NBFC's profile-defined “Critical Mode” proves hardware thermal throttling or a thermal shutdown.

Actual hardware identifies as **15-fb3xxx**, while NBFC selects **15-fb0xxx**. Compatibility should be verified; a similar model name is not proof of compatible embedded-controller registers. Do not experiment with EC register writes or disable fan safeguards under load.

Thermald exits with `Unsupported cpu model or platform`. Removing this ineffective daemon does not remove firmware/hardware thermal protection and is not a demonstrated freeze fix.

`performance` governor/EPP requests favor performance. A `scaling_cur_freq` snapshot around 4.25 GHz does **not** prove all cores remain awake or cannot enter idle states. Earlier wording overstated that conclusion.

No retained matching machine-check, hardware-error, soft/hard-lockup, or RCU-stall report was found in the inspected searches. Absence of logs after a hard hang is not a clean hardware test.

### Abrupt shutdowns without a recorded cause

Boots ending around **September 10 03:05 and 05:11** lack a normal shutdown sequence, and following boots report unclean journals/filesystems. Their final logs do not identify an OOM or GPU fault. The precise cause of these hard-stop incidents remains unresolved.

## 7. Corrections to earlier interpretations

- An OOM victim is not automatically the cause; inspect the task table and event context.
- The recorded OOMs cannot explain every unlogged forced shutdown.
- `amdgpu.gttsize=10240` is an allocation-size limit/configuration, **not 10 GiB permanently reserved at boot**. Reducing it to 3 GiB is not established as a freeze fix.
- Aggregate “560 GiB read” over a multi-day session is not proof of a swap storm at a particular time.
- High sampled frequency and `performance` EPP do not prove idle-state failure.
- Normal idle RAM availability cannot rule out historical memory exhaustion.
- Full CPU utilization should normally permit interactive scheduling; it does not guarantee responsiveness when a shared kernel, memory, storage, or graphics resource stalls.

## 8. Next steps: ordered, reversible, and evidence-driven

### A. Protect data and obtain SSD health evidence

1. Back up important files to a separate device/location. Verify a sample can be restored.
2. Obtain read-only controller information; do not start a stress test or firmware flash.

From the repository, diagnostic tools can be made available temporarily using its pinned input:

```bash
nix shell --inputs-from . nixpkgs#smartmontools nixpkgs#nvme-cli
sudo smartctl -x /dev/nvme0
sudo nvme smart-log /dev/nvme0
sudo nvme error-log /dev/nvme0 -e 16
sudo nvme get-feature /dev/nvme0 -f 0x0c -H
sudo nvme id-ctrl /dev/nvme0 -H
```

Record critical warnings, media/data-integrity errors, temperature/throttle counters, error-log details, power-state table, and firmware. Unsafe-shutdown counts may reflect the forced power-offs rather than explain them. A clean SMART report does not rule out power-state or controller-firmware problems. Redact serial numbers before sharing publicly.

Check HP's exact product/board support for BIOS and OEM SSD firmware updates. No compatible newer release was verified in this investigation. Do not flash firmware intended for a retail WD model or another OEM variant.

### B. Capture the next ordinary occurrence

Record the exact test/build command, time, AC/battery state, connected monitors, and whether the pointer, audio, console switch, and remote SSH still work. A working SSH session helps distinguish display failure from a broader stall, but is not definitive.

Before running the normal workload, use separate terminals for bounded monitoring:

```bash
# PSI and available memory; stop after ten minutes.
timeout 600 bash -c 'while :; do
  date --iso-8601=seconds
  grep -E "MemAvailable|SwapFree|Dirty|Writeback" /proc/meminfo
  for resource in cpu memory io; do
    echo "[$resource]"
    cat "/proc/pressure/$resource"
  done
  sleep 2
done' | tee "$HOME/freeze-pressure.log"

# Another terminal: low-rate scheduler/swap/IO overview.
vmstat -w 2 300 | tee "$HOME/freeze-vmstat.log"

# Another terminal: kernel messages until manually stopped.
journalctl -kf -o short-iso | tee "$HOME/freeze-kernel.log"
```

These are proposed commands, not background collectors installed by this investigation. Local logging may stop when the SSD stalls. If SSH already works over a trusted connection, collecting output on another machine is more resilient; do not expose a new public SSH service for this purpose.

Interpretation:

- Rising memory PSI plus collapsing available memory/swap: reclaim pressure.
- Rising IO PSI with NVMe timeouts/reset: storage path becomes the leading suspect.
- Graphics timeout messages while remote interaction remains responsive: investigate display/driver path.
- High temperatures with falling effective CPU throughput: inspect thermal/power limits; frequency alone is insufficient.
- Complete silence: cause remains unknown; plan persistent crash capture or hardware diagnostics rather than guessing.

### C. Storage power-state A/B test, only after backup and health review

A candidate **single-variable** diagnostic boot parameter is:

```text
nvme_core.default_ps_max_latency_us=0
```

Use a temporary GRUB entry edit for one boot, or a dedicated reversible NixOS boot configuration. Do not simultaneously disable PCIe ASPM, CPU C-states, GPU power management, and NVMe APST: that prevents attribution and can increase heat/power use.

Verify the actual APST feature after boot. Compare the same ordinary workload and keep event counts and timestamps. Failure recurrence weakens the hypothesis; a short successful session is not proof because recorded events were days apart. Disabling APST can increase idle power and temperature. Revert by booting the unchanged entry/removing the parameter.

No APST setting has been changed by this investigation.

### D. Memory-pressure containment, independently of storage

- For the background embedding service, evaluate `--cache-ram 0` or a deliberately small cache, plus measured service-specific memory limits. Validate embedding behavior before treating that as settled configuration.
- Avoid prescribing arbitrary memory limits that make normal requests fail or cause restart loops.
- Run heavy test jobs in a separate cgroup. Example starting budget, to be adjusted for the actual workload:

```bash
systemd-run --user --scope \
  -p MemoryHigh=5G -p MemoryMax=6G -p MemorySwapMax=1G \
  -p CPUWeight=50 -- your-test-command
```

`your-test-command` is a placeholder executable. Exceeding the hard budget can kill the job; `MemoryHigh` can slow it through reclaim. This is containment, not proof of the cause and not a whole-system guarantee. CPUWeight is relative and depends on the cgroup hierarchy.

- Consider measured Nix build parallelism limits separately. More concurrent compiler processes can exhaust RAM even with a capable CPU.
- Configure oomd only after separating workloads and understanding which cgroups may be killed. Verify nonempty monitoring lists using `oomctl`; do not count a running daemon as protection.

### E. If freezes persist without storage errors or memory pressure

Compare an alternate supported kernel/firmware generation, then graphics configuration, one variable at a time with rollback available. For a graphics test, document whether the internal panel and external display are driven by different GPUs. Do not blindly apply C-state/AMDGPU debug parameters from unrelated reports.

If evidence suggests hardware faults, use vendor diagnostics/memory testing after saving work and backing up data. This report has not ruled out hardware faults.

## 9. Reproducing the main evidence

Use absolute dates/boot IDs rather than `-b -1`, which changes after each reboot:

```bash
# Controller reset history, across retained boots.
journalctl _TRANSPORT=kernel --no-pager \
  --grep='nvme.*reset controller|I/O error, dev nvme'

# Historical OOM without llama.cpp; includes kernel task table.
journalctl _TRANSPORT=kernel --no-pager \
  --since '2026-08-20 16:44:00' --until '2026-08-20 16:46:00'

# Later OOM timeline.
journalctl -k -b fa09126d39cb45caa292ccc66bcb6c0e --no-pager \
  --grep='Out of memory|Free swap|Total swap'

# Cache growth immediately before the first September OOM.
journalctl -b fa09126d39cb45caa292ccc66bcb6c0e \
  _COMM=llama-server --until '2026-09-16 05:43:40' \
  --grep='cache state:' --no-pager -n 3

# Current safeguard and filesystem status; these are not historical tests.
oomctl
btrfs device stats /
btrfs device stats /home
```

Journal retention may eventually remove this evidence. Save relevant narrow extracts before rotation if pursuing a vendor/kernel bug report. Avoid publishing full application journals: they can contain prompts, credentials, and private paths.

## 10. References and source confidence

Reviewed during this investigation on 2026-09-19:

1. [Linux v6.18 NVMe core source](https://github.com/torvalds/linux/blob/v6.18/drivers/nvme/host/core.c) — APST latency policy and disabling behavior; primary source, versioned baseline.
2. [Linux v6.18 NVMe PCI source](https://github.com/torvalds/linux/blob/v6.18/drivers/nvme/host/pci.c) — timeout/reset handling and power-saving diagnostic guidance; not proof of a model-specific bug.
3. [ArchWiki: NVMe controller failure / APST](https://wiki.archlinux.org/title/Solid_state_drive/NVMe#Controller_failure_due_to_broken_APST_support) — general symptom/workaround reference, not SN5000S certification.
4. [systemd-oomd upstream manual source](https://github.com/systemd/systemd/blob/main/man/systemd-oomd.service.xml) — enrollment requirements and warnings about killing session scopes.
5. [Pinned NixOS oomd module](https://github.com/NixOS/nixpkgs/blob/b67c7a60c3732edd4b947a7df8af06215851a614/nixos/modules/system/boot/systemd/oomd.nix) — actual option defaults used by this configuration.
6. [Linux PSI documentation](https://docs.kernel.org/accounting/psi.html) — CPU, memory, and IO stall accounting.
7. [Linux zram documentation](https://docs.kernel.org/admin-guide/blockdev/zram.html) — compressed memory-backed block devices and statistics.
8. [Linux AMD P-State documentation](https://docs.kernel.org/admin-guide/pm/amd-pstate.html) and [CPUFreq documentation](https://docs.kernel.org/admin-guide/pm/cpufreq.html) — policy/frequency interpretation, not evidence of throttling here.
9. [llama.cpp server documentation](https://github.com/ggml-org/llama.cpp/tree/master/tools/server) — `--cache-ram` behavior, corroborated by local startup/cache logs.
10. [HP Victus / Ryzen 8645HS freeze report](https://github.com/pop-os/pop/issues/3972) — anecdotal related-hardware report; different machine/software and unmatched local error signature. Linked AMD issue could not be independently retrieved.
11. [NBFC profile used here](https://github.com/nbfc-linux/nbfc-linux/blob/main/share/nbfc/configs/HP%20Victus%2015-fb0xxx.json) — identifies model target and profile temperature thresholds; does not establish fb3xxx compatibility.

## 11. Follow-up: 2026-09-19 16:24 IST

Requested uptime check followed by a fresh log review. No reboot has occurred since the initial investigation.

| Check | Result |
|---|---|
| Uptime | 2 days, 1 hour, 29 minutes at 16:24:15 |
| Boot start / ID | Approximately September 17 14:55 IST / `2051c5cfbfb840168802aec4c957294a` |
| Running kernel | Still 6.18.52 |
| GTT change | Still not booted: `/proc/cmdline` contains `amdgpu.gttsize=10240` |
| Thermald | Still enabled but inactive; configured disablement not reflected in runtime enablement |
| Critical kernel signatures, entire current boot | No matching OOM, NVMe timeout/controller reset, block I/O error, searched GPU timeout/reset, lockup, or hardware-error messages |
| System error-priority events since 04:51 IST | No entries |
| Failed system / user units | None |
| Kernel warnings since 04:51 IST | Only the repeated `IPv6: MLD: clamping QRV from 1 to 2!` message in the inspected warning/error output; no evidence links it to freezes |
| Memory | Approximately 8.1 GiB available; about 1.7 GiB logical swap used |
| Zram physical allocation | Approximately 729 MiB at the sample, not 1.7 GiB additional disk swap |
| Pressure | Memory averages zero; IO approximately 0–0.01%; CPU sample approximately 94–97% idle |
| Temperatures | CPU approximately 65 °C; SSD approximately 49–50 °C |
| Btrfs device counters | All inspected counters still zero on `/` and `/home` |
| Early OOM monitoring | Still zero monitored cgroups |
| Embedding service | Active, zero restarts this boot, memory limits still unlimited |
| Embedding prompt cache | Approximately 1446 MiB, with the same 8192 MiB configured limit |

**Interpretation:** no new logged recurrence of the previously identified critical failures in this boot, and no current sustained memory/IO pressure in the sample. This is not proof that all intermittent jitter is absent, nor proof of a successful fix: the requested GTT change has not been booted and the known memory-policy risks remain.

**Bottom line:** investigate the confirmed SSD stalls and independently contain confirmed memory exhaustion. The evidence does not justify blaming CPU saturation, llama.cpp alone, or one unverified AMD workaround for every freeze.
