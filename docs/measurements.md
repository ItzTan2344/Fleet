# Measurements

29 December 2026, Windows 11, 12 threads, Blood 0.0.26. Private memory, and CPU as a share of one core.
Agent processes are not counted for either app. Taken with `scripts/measure.ps1` or the same counters.

| | Memory | CPU |
|---|---|---|
| Fleet, idle, 1,000 messages loaded | 91-94 MB | 0.2-0.3% |
| Fleet, scrolling hard | not taken | 3.4% |
| Fleet, Claude replying | 93 MB | 2.5-3.1% |
| T3 Code, one agent working | 828-891 MB | 24-82% |

Not a like-for-like race: T3 Code was showing a busier conversation and does far more.
Frame times were not measured. Repeat after each milestone, since features cost memory.

## After projects and saved chats, same day

| | Memory | CPU |
|---|---|---|
| Fleet, idle, 1,000 messages loaded | 94 MB | under 0.1% |
| Fleet, scrolling | 93 MB | 1.6% |
| Fleet, Claude replying | 94 MB | 5% |

The two scrolling runs used different window sizes and wheel timing, so do not compare them with each other.

## After tool activity and stopping, same day

| | Memory | CPU |
|---|---|---|
| Fleet, idle, 1,000 messages loaded | 94 MB | under 0.1% |
| Fleet, scrolling | 95 MB | 2.3% |
| Fleet, Claude working and replying | 94 MB | 1.9% |

The 5 seconds of "working and replying" may include Claude starting up, so it can read lower than pure streaming.

## After everyday comfort, same day

| | Memory | CPU |
|---|---|---|
| Fleet, idle, 1,000 messages loaded | 93 MB | under 0.1% |
| Fleet, scrolling | 93 MB | 1% |
| Fleet, Claude replying | 96 MB | 3.4% |

Every other message was a formatted reply. The wheel turned about 12 times a second, slower than a hard scroll by
hand, so do not compare the scrolling row with the ones above.

## After more agents, same day

| | Memory | CPU |
|---|---|---|
| Fleet, idle, 1,000 messages loaded | 92 MB | under 0.1% |
| Fleet, scrolling | 93 MB | 2.7% |
| Fleet, Codex replying | 93 MB | 1.2% |

All three in a Codex chat where every other message was a formatted reply. The wheel turned about 60 times a second,
so do not compare the scrolling row with the ones above. The replying row covers 5 seconds. Antigravity was not
measured.

## After bigger tools, same day

| | Memory | CPU |
|---|---|---|
| Fleet, idle, 1,000 messages loaded | 92 MB | under 0.1% |
| Fleet, replying | 93 MB | 1.2% |
| Tool server, one per ready agent | 1 MB | under 0.1% |

The reply came from the stand-in agent, at about 30 words a second for 5 seconds. Scrolling was not measured again.

## After helper steps, late work, links and dropped files, 2026-12-29

| | Memory | CPU |
|---|---|---|
| Fleet, idle, 1,000 messages loaded | 93 MB | under 0.1% |
| Same, with an agent kept ready | 93 MB | 0.1% |

Over 12 seconds each, with the stand-in agent. The second row has the new timer that asks once a second for late work.
Scrolling and replying were not measured again.

## After chat search, 2026-12-30

| | Memory | CPU |
|---|---|---|
| Fleet, idle after searching 1,000 settled chats and reopening a match | 94 MB | 0.0% |

Measured over 10 seconds in the native window with synthetic chats and no agents running.
The search regression script peaked at 85 MB for the headless app.

## What agents and the check add, 2026-12-30

| | Memory |
|---|---|
| Fleet itself, agents working | 136 MB |
| One Claude or Codex chat with its tool servers | about 300-450 MB |
| One Blood build from nothing | 1.8-2 GB |
| Four headless scripts at once | 632 MB |
| `check.ps1`, one build and six scripts at a time | 2 GB at most, 38% CPU |

The check used to start four builds and tests together and then all 23 scripts, about 3.6 GB by the four-script figure.
With 4 workers instead of 12, a build took 18 s either way and used 48 s of CPU instead of 68 s. One run each.

## Three real chats at once, 2026-12-30

Two Claude chats and one Codex chat, reading code and running the tests in a fresh checkout. The headless app with real
agents, counting every process under it for three minutes.

| | Memory |
|---|---|
| Fleet itself | 41-50 MB |
| The three agents and their tool servers | about 550 MB |
| Highest total, during one `blood test` | 2.2 GB, 1.6 GB of it the compiler |
| After the agents closed for being idle | 48 MB |

| `blood test` | Compiler memory | Time |
|---|---|---|
| Fresh checkout, with 12, 4 or 2 workers | 1.9-2 GB | 21-31 s |
| After an edit to `src/app/main.blood` | 1.1 GB | 6 s |
| Nothing changed | 650 MB | 4 s |
| Two fresh checkouts at once | 3.9 GB | 31 s for both |
| The same through `scripts\test.ps1` | 1.9 GB | 49 s for both |

One run each. Blood does not let two checkouts share a store, but it accepts a copy.

## New worktrees start from a copied store, 2026-12-30

The whole of `check.ps1`, counting every process under it. Here 1.5 GB is 1,536 MB:

| | Memory | Above 1.5 GB | Time |
|---|---|---|---|
| From nothing | 1,958 MB | 5.5 s | 100 s |
| New worktree, store copied from the main checkout | 1,478 MB | never | 74 s |
| That worktree, after an edit to `src/store/store.blood` | 1,515 MB | never | 59 s |

| Tests after an edit to a test file | Memory | Time |
|---|---|---|
| All 85 | 1.7 GB | 8 s |
| `-k` with 4-6 tests | about 400 MB | 5 s |
| All 85, six at a time | 1.0 GB | 75 s |

One run each. With about 8 tests or more, Blood compiles them as one program. Not worth using: six tests at a time
(from nothing 1.6 GB and 150 s), `BLOOD_TEST_COHORT=0` (2.4 GB and 75 s). No help: fewer workers,
`BLOOD_QUERY_CACHE_MB`, `BLOOD_TEST_CC=clang`, `BLOOD_TEST_VM=1`.

## Blood 0.0.27 against 0.0.26, 2026-12-30

Compiler memory for the same steps on the same code. One run each, except the 0.0.27 rows marked twice.

| | 0.0.26 | 0.0.27 |
|---|---|---|
| Tests, from nothing (twice) | 1,958 MB, 22 s | 1,985-1,993 MB, 24 s |
| Tests, nothing changed | 643 MB, 4 s | 536 MB, 4 s |
| Tests, after an edit to a test file | 1,743 MB, 8 s | 1,767 MB, 8 s |
| Tests, after an edit to `src/store/store.blood`, first time | 2,090 MB, 20 s | 1,965 MB, 19 s |
| Release build of the app, first time (twice) | 1,987 MB, 20 s | 1,710 MB, 20 s |
| Release build of the app, after an edit (twice) | 680 MB, 3 s | 501-508 MB, 3 s |

The first builds after the update took up to three times as long, while Blood compiled its own libraries again.
Starting from a copied store still works: 557 MB for the tests in a new checkout.

## The new look, 2026-12-30

| | Before | After |
|---|---|---|
| Fleet, idle, 1,000 messages loaded | 95 MB, 0% | 95 MB, 0.2% |
| Fleet, idle, empty chat | 96 MB | 92 MB |
| 200 wheel steps through 5,000 messages, no window (three times) | 2.1-2.2 s of CPU, 82-83 MB | 2.5-2.8 s of CPU, 85-86 MB |

One run of 10 seconds each for the idle rows. The time per wheel step grows with the length of the chat, before and after,
because every frame adds up the height of every line. With 100 messages the 200 steps take 0.6 s.

With the gliding wheel, real window, 1,000 messages, 12 notches a second, one run: 5.5% CPU while scrolling against 4.1% in
the version before the new look, and 0% at rest for both. The glide moves four times as far per notch.

Evenness of the glide on a 144 Hz screen, where Blood shows a picture every 14 ms. Counted are steps more than a third off that.

| | By the clock | With `Pace` |
|---|---|---|
| 16 notches a second | 173 of 515 | 36 of 515 |
| About 30 notches a second | 285 of 451 | 55 of 451 |

## Search jumps and own-copy handoff, 2026-12-30

| Run | Private memory | CPU |
|---|---|---|
| Fleet, idle with empty data, 10 seconds | 96 MB | 0.0% of one core |
| Headless search script | 86 MB peak | 0.5 s |
| Headless Changes script | 79 MB peak | 0.3 s |

The headless measurements exclude the agent and the background search process.

## Blood 0.0.28 against 0.0.27, 2026-12-30

The same steps on the same code, the tests from two empty stores each. Memory counts the compiler and its linkers.

| | 0.0.27 | 0.0.28 |
|---|---|---|
| Tests, from nothing | 2,108-2,137 MB, 34-38 s | 2,127-2,129 MB, 40 s |
| Tests, nothing changed | 563-564 MB, 4-8 s | 517-526 MB, 4 s |
| Tests, after an edit to a test file | 2,074-2,108 MB, 30-41 s | 2,100-2,121 MB, 23-24 s |
| Release build of the app, first time | 1,805 MB, 39 s | 1,806 MB, 41 s |
| Release build of the app, after an edit | 506 MB, 6 s | 517 MB, 6 s |
| 200 wheel notches through 5,000 messages, no window (three times) | 2.8-3.1 s of CPU, 85 MB | 2.8-2.9 s of CPU, 85 MB |
| One notch in the real window | 96 points | 100 points |

So no real change in memory. The very first run took 65 s, while Blood compiled its own libraries again. Do not compare the times
with the tables above. The compiler was slower for both versions in this session.

## Frames while scrolling, 2026-12-31

The real window with a chat of 1,000 messages, 70 wheel notches 60 ms apart, on built-in Intel graphics and a 144 Hz screen.
Time from one turn of the main loop to the next while something moves, in runs that alternate between the two builds:

| | Middle | Slowest tenth above | Over 16.7 ms (60 a second), counted from 17.5 |
|---|---|---|---|
| Before | 13.9 to 14.2 ms | 21 to 23 ms | 24 to 27% |
| With `backdrop.blood` | 7.4 to 8.4 ms | 17 to 18 ms | 10% |

Without the usual backgrounds until the very end of a glide it is 6 to 8%, but then the text switches back to ClearType as it comes to rest. With no large box
at all it is 2 to 3%, so that is the floor on this machine. Idle CPU stays at 0% and memory at 96 MB, 1 MB more than before.

## Message receipts, 2026-12-31

| Run | Private memory | CPU |
|---|---|---|
| Windows app, idle with a saved Read receipt, 10 seconds | 96 MB | 0.0% of one core |
| Headless receipt script | 72 MB peak | 0.2 s |

## Windows notifications, 2026-12-31

The Windows app with a saved chat and no agent running used 96 MB of private working set and 0.0% of one core
over 10 seconds. Separate runs showed all three banners with the test thread title.

## Cached line heights and zero-clone chat borrowing, 2026-12-31

200 wheel notches through 5,000 messages, no window (three runs):

| | CPU | Peak memory | `input` median | `draw` median |
|---|---|---|---|---|
| Before (Blood 0.0.28 baseline) | 2.8-2.9 s | 85 MB | — | — |
| After (`HeightCache` + borrowed `Chat`) | 0.4-0.5 s | 81-82 MB | 210-240 us | 260-310 us |

## Slash skill picker, 2027-01-01

| Run | Private memory | CPU |
|---|---|---|
| Windows app, idle with isolated data, 10 seconds | 97 MB | 0.0% of one core |
| Headless skill picker across three agents | 72 MB peak | 0.2 s |
