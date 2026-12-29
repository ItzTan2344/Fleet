# Measurements

29 December 2026, Windows 11, 12 threads, Blood 0.0.26. Private memory, and CPU as a share of one core.
Agent processes are not counted for either app. Taken with `scripts/measure.ps1` or the same counters.

| | Memory | CPU |
|---|---|---|
| Agent Desk, idle, 1,000 messages loaded | 91-94 MB | 0.2-0.3% |
| Agent Desk, scrolling hard | not taken | 3.4% |
| Agent Desk, Claude replying | 93 MB | 2.5-3.1% |
| T3 Code, one agent working | 828-891 MB | 24-82% |

Not a like-for-like race: T3 Code was showing a busier conversation and does far more.
Frame times were not measured. Repeat after each milestone, since features cost memory.
