## December 2nd, 2026 at 6:38:00 p.m. EST — scribe `2855fea642d2a63e1c6ab13bb7d203b412c1512f` land(#3164, #3170): Scribe 0.1 (446) — remove recording title jump after scroll release, move title permanently to right side bar, sync live translations schema

- **Implementation commits:** #3164 `0d2d8b703` red, `303c03a35` green (cherry-picked from `5bf9682f4` / `275bd9cf7`); #3170 live production `translations` schema sync `e6bd3136f`; Build 446 cut `284d2ffb9`; landed merge `2855fea64` (also inherited by Build 447 `0bff3a9ae`)
- **Change:** deleted `RecordingLiveViewsHeaderLine` and removed `recordingTranscriptIsScrolling` environment/animation from `RecordingView`'s top `safeAreaInset` so nothing jumps back in when releasing a thumb from a scroll; added `RecordingChapterPillRule` so chapters stay steady through scroll; added `ScribeSideBarFormat.Token.title` + `partsNamingTheRecording` + `RecordingTimestampGutter.Words` title support so the recording title lives permanently on the right vertical bar above the ticking time; synced live production `instant.schema.ts` and `instant.perms.ts` (`ee51f1984`, drift 0)
- **Issues:** [#3164](https://issues.pisspoursoftware.xyz/issues/3164), [#3175](https://issues.pisspoursoftware.xyz/issues/3175), [#3170](https://issues.pisspoursoftware.xyz/issues/3170), [#2985](https://issues.pisspoursoftware.xyz/issues/2985), [#2920](https://issues.pisspoursoftware.xyz/issues/2920)
- **Details:**
  - Focused M5 tests (`unit-3164-446`): 103/103 PASS across 9 suites (`SharedModelsTests` 18/18, `RecordingFeatureTests` 45/45, `PlaybackFeatureTests` 25/25, `ArchitectureTests` 15/15); `evolve.sh verify` drift 0; `whats_new.py check --build 446` PASS; `watch_graph.py check` PASS (`68.86 MB < 69.65 MB`)
  - Device installs (`build-446`): iPhone Scribe + Playback installed (device locked, not launched `#1478`); iPad Scribe + Playback installed & launched (25 s launch-crash check PASS `#2409`); Loft Apple TV Scribe TV installed (not launched `#2575`); Watch (`arm64_32 69.14 MB < 70 MB`) & Vision Pro kept at `~/scribe-builds/0.1-446-2855fea64/`; Mac `Scribe.app` assembled cleanly at `~/scribe-builds/0.1-446-2855fea64/mac/Scribe.app` (`laptop-self` SSH install failed on missing/locked signing identity `0FAC12A3E69F738170564A1C551045F26EAE4664`); GitHub tag `app/vakyume/0.1+446` published
  - Smoke recording (`#2400`): PASS 11/11 on take [`3818d404-bd62-43c7-a46f-053d664e2b5a`](https://og.pisspoursoftware.xyz/recording/3818d404-bd62-43c7-a46f-053d664e2b5a) (`start 3.4 s` at quiet load `9.3`, `first line 9.0 s`, `10` final lines, `0.94` expected words, `59.6 s` audio, `58.7 s` length, `85.5 MB` peak RAM, no error notices, stop finished; `smoke-passed.json` written, not held); 3 earlier `record_once` runs (`aac0b6e3` `26.9 s`, `33425d32` `17.8 s`, `31f9e75c` `18.7 s`) logged as `#2920` evidence
  - Owed post-landing `design-iterate` review (>8.5) recorded on `#3164` per `#2768`; status stays `VerificationNeeded` awaiting Michael's device confirmation
- **Files:** `Sources/RecordingFeature/RecordingView.swift`, `Sources/RecordingFeature/RecordingChapterPill.swift`, `Sources/RecordingFeature/RecordingScreenViews.swift`, `Sources/RecordingFeature/RecordingLiveViewsHeaderLine.swift` (deleted), `Sources/SharedModels/ScribeSideBarFormats.swift`, `Sources/SharedModels/ScribeSideBarParts.swift`, `Sources/ScribeSharedAppCore/ScribeSideBarsSettingsSection.swift`, `instant.schema.ts`, `instant.perms.ts`, `WHATS-NEW.md`, `Xcode/ScribeSharediOS/project.yml`, `Xcode/ScribeVideos/project.yml`, tests
- **User context (verbatim):**
  > Overrule and skip the line and get fixed title scroll in, uh, to the next build, please.
  > And then remove the title jumping in after I release my thumb from a scroll. ([Recording 529 #802](https://og.pisspoursoftware.xyz/recording/a6050e11-90e9-426c-bb58-066f39c129eb/section/3676dd1b-1fc2-48f6-b503-2578024a5e34?t=5941.91))
- **SpecStory:** unavailable — Antigravity implementation sub-agent `scribe-neon-xhigh` (T3 Code delegated from thread `34e29d9d-9170-4b80-a8d1-93711ab9e963`); no SpecStory capture

## December 1st, 2026 at 5:15:00 p.m. EST — instant-data-swift `0ecdbf7c` (last implementation commit before the v1.9.89 release record) release(#1805): v1.9.89, structural attrs-hash caching across reconnects and cold relaunches

- **Implementation commits:** #1805 structural `attrs-hash` caching `886c1c5d` red, `0ecdbf7c` green
- **Change:** send cached `attrs-hash` on WebSocket `init`, hydrate `serverAttributes` when `init-ok` returns `attrs-unchanged?: true` (skipping redundant SQLite attribute application), and persist updated `attrs` + `attrs-hash` in `instant_sync_metadata` on `init-ok` and `refresh-ok` with zero schema migration and full Instant Cloud backward compatibility
- **Issues:** [#1805](https://issues.pisspoursoftware.xyz/issues/1805)
- **Details:**
  - Measured on M5 build queue (`attrs-hash-1805`): `InstantInitialAttributeSyncTests` 4/4 pass, `InstantLiveRefreshAttributeContextReuseTests` 2/2 pass, `InstantLiveFrameDecodeTests` 4/4 pass (10/10 in 3 suites, `0.315 s`)
  - Live M5 self-hosted server WS bench: `:init-ok` `1,110,452 -> 709` bytes (`-99.94%`, `56.3 -> 5.0 ms`), stale hash auto-recovers (`1,110,452` bytes)
- **Files:** `Sources/InstantSwiftDataCore/InstantLiveTransport.swift`, `Sources/InstantSwiftDataCore/InstantRuntimeLiveSession.swift`, `Sources/InstantSwiftDataCore/InstantRuntime.swift`, `Tests/InstantSwiftDataCoreTests/InstantInitialAttributeSyncTests.swift`, `docs/releases/v1.9.89.md`

## November 26th, 2026 at 10:52:27 a.m. EST — scribe `dcd3239cfcf8130b56e7489dd541f53e68dd4033` land(#2995): share-scrub 16, pictures-only broadcasts, the stream's reviewer, the share's memory (changelog `767598d81`)

- **Implementation commits:** 37 commits of agent/claude/pictures-only-2995, red then green, from `6ed9dcae8` to `bf72be9e3`, landed by the merge queue as `dcd3239cf`
- **Change:** a broadcast with no words heard is scrubbed as pictures alone into a silent video; the private stream shows a frame only after the rules and the semantic reviewer; a share's memory hides what any picture hid in every picture that shows it; the reviewer leaves Scribe's side stamp alone; the scrubber's installer stages what its app imports
- **Issues:** [#2995](https://issues.pisspoursoftware.xyz/issues/2995), [#2730](https://issues.pisspoursoftware.xyz/issues/2730)
- **Details:** scrubber and private stream installed on production as bf72be9e3 (rollback `install.sh --rollback 20261126-100643`); the uploader not installed (sending is his word); measured over Recording 508's 1071 frames: frames still reading a hidden value by tesseract 945 before the memory pass, 207 after
- **SpecStory:** unavailable — Claude Code sub-agent pictures-only-2995 of session c0de4d90 (T3 Code, no claude.ai link), account pp; no SpecStory capture

## November 19th, 2026 at 7:15:44 p.m. EST — instant-data-swift `38ef3945` (last implementation commit before the v1.9.88 release record) release(#2551): v1.9.88, six hot paths made cheaper with identical output

- **Implementation commits:** #2553 owner probe by key `71b45060` red, `b14ee729` green; #2554 attribute context kept by identity `9cd4e0cc`, `3c5d5f90`; #2209 a disk-only prune installs its revision `3d5438e4`, `1dc85ae9`; #1497 acknowledgement uses the saved body `86881346`, `9a6dec7e`, `38ef3945`; #2555 slot size without all shards `477fb526`, `fa084f28`; #2556 save read-back by columns `77db5ff8`, `6d55288d`
- **Change:** each change makes existing work cheaper with the same rows, stored bytes and answers (#2551's rule: "No compromising functionality or throttling. Only optimizing what's already there")
- **Issues:** [#2551](https://issues.pisspoursoftware.xyz/issues/2551), [#2553](https://issues.pisspoursoftware.xyz/issues/2553), [#2554](https://issues.pisspoursoftware.xyz/issues/2554), [#2209](https://issues.pisspoursoftware.xyz/issues/2209), [#1497](https://issues.pisspoursoftware.xyz/issues/1497), [#2555](https://issues.pisspoursoftware.xyz/issues/2555), [#2556](https://issues.pisspoursoftware.xyz/issues/2556)
- **Details:**
  - Measured on the M5 build queue: owner probe 398 -> 0 full-scan steps (2 probes, 200 results) and 48.1-48.6 -> 4.6-4.7 us a probe on a phone-shaped store; attrs value comparisons 100 -> 1 and 9 -> 1; whole-store reload after a disk-only prune 1 -> 0; bodies decoded per acknowledgement 1 -> 0; shards read 64 -> at most 2 (test bound); save reads of generated json 1 -> 0
  - Whole InstantSwiftDataCoreTests bundle: 1,801 tests, 74 issues (44 known issues); a like-for-like rerun of the failing suites on v1.9.87 and on this tree (m5 `lib-opt-2551-baseline`, `lib-opt-2551-subset`) fails the same tests on both: the upstream-submodule parity tests (no `upstream/instant` checkout), the segmenter's @unchecked Sendable lint (InstantAudioSegmenter.swift:268), the actor-hop pin and the RealSize fixture's old unloaded table; three timing and CPU-ratio tests failed only inside the full parallel bundle and pass in the rerun; the 10,000-row acceptance test's counts moved by design (`38ef3945`)
- **Files:** `Sources/InstantSwiftDataCore/SQLitePersistenceStore.swift`, `InstantLiveRefreshApplication.swift`, `InstantRuntime.swift`, `ShardedCollections.swift`, `TripleIndexes.swift`, their tests, `docs/releases/v1.9.88.md`
- **User context (verbatim):**
  > No compromising functionality or throttling. Only optimizing what's already there
- **SpecStory:** unavailable — Claude Code sub-agent lib-opt of session 33ce8039 (T3 Code, no claude.ai link), account al; no SpecStory capture

## November 17th, 2026 at 12:00:39 a.m. EST — `e6688e332` merge(#2411): the gate after its first night (landings 07d48e8b5, 7b0cc1aa0, 59888d32b, 5d3ec0f19, f8e2e8da0, c4334eaa9, 3dce23f28, e6688e332; support-2411's 8ffa3b124)

- **Implementation commits:** `07d48e8b5` packages seeded; `7b0cc1aa0` fast = changed targets' own tests; `59888d32b` reuse of a green build.sh run, the landing's issue as BUILD_ISSUE, the worker cancels an unfollowed job (#2461); `5d3ec0f19` a release's tests in the warm slots, platform compiles (iOS, watchOS, visionOS, tvOS); `f8e2e8da0` a repair of main's red compile goes first; `c4334eaa9` only a release's gate carries BUILD_RELEASE, two compiles at once, lock before queueing, worktrees cap 260 GiB (#2410); `3dce23f28` DerivedData beside each platform's checkout; `e6688e332` ScribeSharedSupportTests serial (#2464)
- **Change:** the tests gate as it runs on landings and releases after 2026-11-16's measurements; support-2411's ScribeSharedSupportTests fixes landed by tests-2411 (`8ffa3b124`)
- **Issues:** [#2411](https://issues.pisspoursoftware.xyz/issues/2411), [#2461](https://issues.pisspoursoftware.xyz/issues/2461), [#2464](https://issues.pisspoursoftware.xyz/issues/2464), [#2410](https://issues.pisspoursoftware.xyz/issues/2410)
- **Details:**
  - Measured: release gate waits 68-190 s after 5d3ec0f19 (before: 35+ min, main's lane); compile gate on the 342 watchOS break: cold red 374 s, warm red 72 s; support-2411's gate 3215 s
  - Storage: 33.2 GiB removed by du, df +41.9 GiB; worktrees 196 -> 123.8 GiB (~/Sync/audit/storage-2411/)
- **Files:** `scripts/tests/`, `scripts/land/land.py`, `scripts/build-jobs/`, `scripts/storage-guard/storage-budget.json`, `Tests/known-failing.txt`
- **User context (verbatim):**
  > Test first
  > Say only what you measured, and how; name what you could not measure.
- **SpecStory:** unavailable — Claude Code sub-agent tests-2411 of session https://claude.ai/code/session_01Q9pVPXQGJVb78cST6St2KS (account pp); no SpecStory capture

## 2026-11-16 23:50:57 EST — scribe `3c2943cd3c08a2b1e19ea82631ff605b120dbe5d` (merge of agent/claude/probe-steps-2416: red `2a8303d6e`, `ab0a21c7a`, green `1f7ff3ddd`, changelog `0e1bb41dc`)
Feature (#2416): scribe diagnostics frames-probe prints the phone's own steps between a frame's capture and its link (capture -> row written -> its scan began -> its send began -> file linked, and capture -> linked) from the phone's recording.media.frames.minute lines in this Mac's diagnostics journal, with why each scan began, what was sent, failed, waited and rescued; from every build, the routine lines it held back each minute (scans, uploads, frame rows) and its server question's failures; and names the build that sent no minute line (Recording 456: 0.1 (341) f66f8c3af). M5: red as expected, green 22 of 22, the mirror suite 2,158 passing with tsc at 0 errors.

## 2026-11-16 21:12:00 EST — scribe `114bfdc943d354f3f74e8c9304e26625aaf6ba49` (merge of rec-2411)
Fix and tests (#2411): an inserted row's right-ribbon mark by binary search, not a read of every row (decorationBeforeNewest 69.5 M -> 23.6 M instructions at 5,000 rows); RecordingFeatureTests from 43 failing of 1,603 (seed, M5) to 2 of 1,613, both listed (#2456, #2465); #1993's record-start tests on quiet lanes under the main serial executor.

## 2026-11-16 20:22:36 EST — scribe `d11031018b848ce02f35d3b1d116a24a9d781b0c` (merge of arch-misc-2411: 2709e89d6..611fb0423)
Tests (#2411): ten suites' 29 seed failures fixed at their causes on the M5 (fast gate on 88fa2cf15 green for every fixed target): the internal Vision Pro build signs with HealthKit again, a repeated synced media card id no longer traps, What's New's links open; 15 architecture and tool checks follow the commits that moved them; 11 load-dependent tests now wait on what they test (a stallable twin disk, queue backpressure, controlled clocks, commit progress). Listed flaky: #2452, #2466.

## 2026-11-16 20:00:28 EST — scribe `785bdb43fe7552e5970811b5849c9dbe1e057db9` (merge of list-app-2411)
Tests (#2411): RecordingListFeatureTests 715 of 715 and AppFeatureTests 453 of 455 pass (seed: 16 and 7 failing); a pending local recording no longer leaves the list at the next page; the test logger has a log queue per test; the playback stamp's clear reads the controlled client id; two window tests that hang only under load are listed flaky under #2464.

## November 16th, 2026 at 6:19:17 p.m. EST — technoplato/scribe `606ac0ab1b518b392dfe22837553de78bd5d4c54` merge(#2411): landings and releases run the tests

- **Implementation commit:** `606ac0ab1b518b392dfe22837553de78bd5d4c54` (branch tests-2411: red/green pairs for suites.py, land, auto_release, the installer, the ratchet, the release scope, the nightly run)
- **Change:** scripts/tests/suites.py reads the suites from the tree; land runs gate --fast; the release cut runs gate --release; the installer compiles a production build only from a tree with a green release run; Tests/known-failing.txt is a ratchet seeded with the seed run's 130 failures; com.scribe.tests-nightly runs the whole set at 03:10 and files what breaks
- **Issues:** [#2411](https://issues.pisspoursoftware.xyz/issues/2411), [#2319](https://issues.pisspoursoftware.xyz/issues/2319)
- **Details:**
  - Seed run of origin/main 4a1ddb0d9 on the M5: root package 9754 cases, 130 failing in 14 targets (1899 s, load 400-550); lists in ~/Sync/audit/tests-2411/
  - Found: auto_release.py has cut nothing since build 329, so releases by hand are what the installer's check guards
  - Measured: test_suites 47 OK, test_land 62 OK, test_auto_release 9 OK, installer 302 OK (the M5, build.sh)
- **Files:**
  - `scripts/tests/suites.py`, `test_suites.py`, `com.scribe.tests-nightly.plist`, `install-nightly.sh` — the gate
  - `scripts/land/land.py`, `scripts/releases/auto_release.py`, `scripts/install_scribe_all_devices.py` and their tests — where it runs
  - `Tests/known-failing.txt`, `AGENTS.md` — the list and the rule
- **User context (verbatim):**
  > Test first
  > Say only what you measured, and how; name what you could not measure.
- **SpecStory:** unavailable — Claude Code sub-agent tests-2411 of session https://claude.ai/code/session_014dLSvJhmwiNfVFHv39oidt (account al); no SpecStory capture

## 2026-11-16 16:14:35 EST — scribe `f3128d8f255527eef0a4d674f15fbc9bd26dc8b9` (merge of ts-2411: 9f1a9cba6..9ecf2ed65)
Tests (#2411): the mirror's and the schema's TypeScript suites pass whole on the M5 (mirror 2090 of 2091 with 1 skipped, schema 684 of 684, both tscs 0 errors; seed 17 failures and 43 type errors): the cheap model's quota gate takes the caller's clock, the design door asks its own tools' client declaration, Start Broadcast is no toolbox place, the wiki, search and the performance page link issues through og, and stale tests updated.

## 2026-11-16 12:17:52 EST — scribe `8caabaecb9aac81666a6439b20905bbeccf03261` (merge of agent/claude/frames-view-2416-land: red `296eff0d3`, green `b176073d5`, red `1e17f1a6c`, test `96ad7df8f`, green `321e8be3b`, changelog `bfd5a3024`, test `2def5a696`)
Fix (#2416): a watching device gets each new frame's file as soon as its row names one (ScribeMediaCacheLane: newest first, four at a time, by its stored path, each file looked for once per playback; no main-actor re-projection after a picture lands), and its playback decodes each picture's row once and keeps it (ScribeRecordingDetailPictures, PreparedAttachment): at 2,700 frames a frame's delivery took the observation 314 ms before and 81 ms after, a line's 314 and 69 (debug, the M5), and the media cache's per-delivery pass 46 ms became the lane's 1 ms offer.

## 2026-11-16 10:36:12 EST — scribe `dd93e9a4b5b831599cfb06a72cb67405dcf2c755` (merge of agent/claude/frames-probe-2416: red `1878c6e57`, green `88671cdb1`, changelog `337ca38d5`)
Fix (#2416): scribe frames-probe never takes the mirror's room on the app's rate limit: its pages of production's rows come 0.5 s apart, and a page refused for the limit waits as long as Instant asks (at most 4 tries and 20 s of waits, each said); its second run in two minutes had been refused while the mirror's own reads were.

## 2026-11-16 10:30:30 EST — scribe `7784b006871e18d425eae80c129c7ed8db1e1057` (merge of agent/claude/frames-probe-2416: red `7d7c6ea2c`, `19fb67f81`, green `513a80f39`, changelog `c23edeacd`)
Feature (#2416): scribe frames-probe, how long his screen frames take from his phone to this Mac, stage by stage (capture to link on the phone, link to the file on the Mac, the download, the whole way), with their cadence, size, frames with no file on the server, bursts of links, a growing backlog and inline previews; it reads production's attachment rows itself, read only, in pages bounded at 5 s, and the mirror's files.

## 2026-11-13 21:02:58 EST — scribe `81daede36a15947ab5f7ad9fcb3a4d0b42adfa0d` (merge of agent/claude/recording-issues-2303: red `86f93d7aa`, green `5056f6a37`, fixes `c1de17952`, `08c8ed8af`, `bd44af614`; main merged `ec31caf88`)
Feature (#2303): a recording's Chat view lists the issues his lines in it mention above the threads, each with its agents as At Work's rows (the row shared, AgentRow), read from issueMentions then agentRuns; a tap opens the agent's live chat; design round 4 lowest line 9.0; the chat's bar contrast landed first as #2368.

## 2026-11-13 20:24:10 EST — scribe `cba4d668c4e23e597287175115cbe45464d34de7` (merge of agent/claude/chat-bar-contrast-2368: fix `6b45177bd`, references `52b9caf64` and `f0508a4cf`)
Fix (#2368): the agent chat's run bar and progress line say their words in the primary colour (on a sheet's dark glass the secondary grey read 3.96:1, #2303's design review); its snapshots gain a light look at AX5; design round 2 lowest line 9.0.

## 2026-11-12 22:17:42 EST — scribe `d7d7efddd112c6603d88577facd43b8caee72d11` (merge of agent/camera-entitlements-2343: red `9e787a8fb`, green `a115b938e`, docs `8ec127a29`)
Feature (#2343): the Vision Pro's enterprise camera and room entitlements, wired dark: they sign only an internal build (Release with SCRIBE_ENTERPRISE_APIS=YES) and count in code only with a valid Apple license that approves them; Apple grants them only to organization or Enterprise teams.

## 2026-11-12 10:49:28 EST — scribe `84e5673d356ee0a832c39de19f140ddc74990500`
Docs (#2303): ADR 0121 section 12: an Issue's agents and a recording's, read from the rows that exist (agentRuns by issueNumber with sessions and subagent children; a recording through its issueMentions), one definition in the Foldkit issues core for issues show, issues recording and the Issue page (technoplato/foldkit 1e5d0666b), and why no agentRuns.issue link yet.

## 2026-11-12 10:48:49 EST — scribe `018af5d0ed7fa1395cf80b5561d1b3c0e4282834`
Fix (#2303): agents-sync reads agent-run's paused state as paused (statusOfRegistry had no case; 19 runs read unknown on their Issues); red 1bfd0ab0d.

## 2026-11-12 10:39:45 EST — scribe `0b9f3484c7f8882b26d2ba6b6e7f8b45873fe9ba`
Fix (#2303): apply-plan resends a refused chunk one step at a time and leaves out the links of refused rows, so one session update the mirror had overtaken no longer refuses every agent row and ends the sync on Instant's 400 (graph-sync failed every agents run 10:28 to about 10:37 on 2026-11-12); red f0b6a996a.

## 2026-11-12 08:52:01 EST — scribe `812dd76f6a890d5e21df6c646b041a875e3a38b1` (merge of agent/claude/agent-chat-1652: cut `6d6e07a87`)
Cut (#1652): Scribe 0.1 (325) from main after #1652's landing: CURRENT_PROJECT_VERSION 324 to 325 and build 325's plain block and stories, written by build_notes.py from its 108 commits and verified.

## 2026-11-12 08:25:56 EST — scribe `9fa4c8b700230e31e5fad25caae790532902ef5f` (merge of agent/claude/agent-chat-1652)
Feature (#1652): an agent's live chat from his threads, At Work and one app link (scribe-shared://agent/<name>); his words reach the agent (agentCommands message-agent, agent-run --steer) and stay in the thread; the chat's top shows its progress; the Mac stores one agent name and handle (agent-identity.ts), links check-ins to their threads, and graph-sync runs main's code from skills-live. Design review round 3, lowest line 9.0.

## 2026-11-12 06:26:55 EST — scribe `904905b8f8714bc4fab238d99923b8268c21991a`
Feature (#2239): the scryyyyybe SDK over Instant: an app on a phone sends its events as sealed rows (TypeScript scryyyyybe/instant, Swift ScryyyyybeInstant), a Babel plugin writes file and line into React Native calls, and only the sdk command on the machine opens the rows; live on the build machine against a self-hosted Instant, 63 of 63 and 3 of 3 events.

## 2026-11-12 01:19:35 EST — scribe `af122a22188d917fa955d755c17cacdcff5938ea` (merge of agent/claude/scrubber-2157: docs `32b806607`)
Proof (#2157): Recording 409's remade broadcast shows a date of birth, an age, a mapped name or his label in 0 of its 1,821 pictures, 2,293 video frames, captions and description (counts only, M5); the audit and ADR 0122 amendment C's table. The remade video stays private.

## 2026-11-12 00:01:46 EST — scribe `bf82ffbc9743714c62e29ee91a8be999c8035438` (merge of agent/claude/scrubber-2157: red `ded182b79`, green `b9039bd63`, docs `1fe872a75`; changelog after it)
Fix (#2157): a label never says a number of the value it hides (the remade broadcast read "[Number 2]" over an age of two); the audit of Recording 409's broadcast, ADR 0122 amendment C, FEATURES item 10. M5: 790 tests, 0 fail; strict set 0 / 0.

## 2026-11-11 23:31:47 EST — scribe `74a2a5d6a185c5403ba8912b8aa5eb4087b2fce0`
Fix (#2292): a link to a thread or message that has not reached this device yet is a loading state that says what it waits for; only a lookup that finds none says not available (thread or message, never both), a failed one shows the error's own words, each with Try Again; the threads panel's task is keyed by the recording, so a recording that takes the playback screen's place has its threads followed (his iPhone, build 321: the spinner never ended and the error sat over it); design round 3 passed (lowest line 9); red 4b2158520, changelog 6dd322a83.

## 2026-11-11 23:05:51 EST — scribe `ec0af979e19ab377069be5912bd36d32a6493b1b`
Fix (#2285): a laptop-only word names a suite, not a test function: `swift test --filter ArchitectureTests` goes to the M5 (the word Resize was in CameraFeedBoundaryTests/thePanelSendsAPinchOrAResizeOnlyWhenItEnds()); the suites of macOS 26 layout keep the laptop until Michael says.

## 2026-11-11 22:59:02 EST — scribe `6463d0f2d000dda92783c00fa40ca84868e90c92`
Feature (#2285): snapshot tests run on the M5 and their reference pictures are drawn there: swift-snapshot-testing 1.19.7 (1.19.1's comparison ended whole test bundles on macOS 27), 226 pictures drawn again on the M5 and each compared with the one it replaced, `snapshot` off laptop-only.txt, and scripts/build-jobs/draw-pictures.sh to draw a picture there; the composer's typed-text picture, which differed in 10 of 14 M5 runs, is a known intermittent issue (#2300).

## 2026-11-11 21:31:59 EST — scribe `b3b82ebc9e9003043d4f33c6288978ec7a68a4b6`
Feature (#2285): no build takes a laptop slot: a build tool queued for the laptop is refused whatever BUILD_REMOTE, BUILD_WHY, BUILD_SIM or BUILD_EXCLUSIVE says and goes to the M5's line; a script that names one, and an install that cannot leave, need their reason; every agent's brief says so.

## 2026-11-11 22:26:41 EST — scribe `fd74b476a1d26e5346527a823cdc924e46aef958` (merge of agent/claude/scrubber-2157: fix `b87014712`, changelog)
Fix (#2157): the scrubber's installer puts in place an image helper built on the M5 (--helper, its lowest macOS checked against the mini's) and builds none on the mini.

## 2026-11-11 22:22:51 EST — scribe `dcaaea3bb0c3fe0a5b02bed1d22ba40ebe1288fb` (merge of agent/claude/scrubber-2157: red `36498a03f`, green `53ff4538b`, changelog)
Fix (#2157): the scrub's version is declared once (pipeline.ts, share-scrub 4) and a broadcast's video is made only from it; scribe-broadcast remake --key K makes a finished broadcast's video again as a dry run of its own in fresh shares, sending nothing. M5: 789 tests, 0 fail; strict set 0 leaks, 0 over-redactions. Nothing installed yet; the video stays private.

## 2026-11-11 22:18:53 EST — scribe `6038ef26c0203433ae5fe61dcbb99747217848f1`
Merge (#2254): a reset stopwatch leaves the Stopwatches list and stands in Recents (TimersBoard sorts idle stopwatches into the Recents with the idle countdowns, newest first, one per kind, length and label), shown by its name with a stopwatch symbol where a countdown shows its length; his yes, decision b2fe3937. Design round 3 passed (lowest line 9.0).

## 2026-11-11 22:16:24 EST — scribe `23b53e4bb43278b50f03e60be59b0ff9a5c71510` (merge of agent/claude/scrubber-2157: red `4f602434d`, green `fc3bed064`, changelog)
Fix (#2157): a share's picture is read twice (at its own size and at three times it) and text Vision's detector finds that no read gave is filled; each read is judged as its own text, a place is filled once, and a second read is asked about only where it read a row the first did not. M5: on all 1,497 frames of Recording 409, 0 frames show a date of birth, an age, a mapped name or his label at the picture's size or twice it; 785 tests, 0 fail; strict set 0 leaks, 0 over-redactions. Nothing installed yet; the video stays private.

## 2026-11-11 21:51:26 EST — scribe `931435d0d3e161763ffa6da4422e021ba15700ce`
Feature (#2244): the Vision Pro gets the iPhone's broadcast button and long press, on the receiver he started from Record My View; one route rule for iPhone, iPad and Vision Pro, and every ReplayKit gate names visionOS (an architecture test holds it).

## 2026-11-11 21:50:49 EST — scribe `602316c0b416ce71aa708da4ecbe398d82d74826`
Merge (#2228): every counting Live Activity shows its title and its whole count: each count laid out in the room of its own figures (ScribeCountFigures, ScribeCountRoom); the collapsed island carries a long count across the camera, one line a side; a running stopwatch keeps room for the hours it reaches; the minimal holds the whole count on one or two rows; the recording's expanded island holds its title, Pause and Stop; a paused recording's compact time in orange. Design round 7 passed (lowest line 9.0).

## 2026-11-11 21:04:18 EST — scribe `8342f7a38393c25cfedbaba56f44fb207b4978ad` (merge of agent/claude/scrubber-2157: red `4a528becc`, `5e9f93417`, `a911029d5`, `6be94f249`, green `70e66844d`, changelog)
Fix (#2157): what a frame's own rules let through on Recording 409's broadcast: his own name as the speaker's label is filled with a top hat (decision f83a71a7); a block that holds text in miniature (the band of small earlier frames) is filled whole at any size; a scrap beside a row is not the row's text; a share's picture starts from what its lines redact, a short value where its line's words stand around it. The must-redact set gains Scribe's Lines screen upright. M5: 779 tests, 0 fail; strict set 0 leaks, 0 over-redactions; on all 1,497 frames (first look) each of those in 0 frames. Nothing installed yet; frames Vision reads thin are next; the video stays private.

## 2026-11-11 21:03:42 EST — scribe `4a098f64f32c038e492ef6bb012e5a2146905b4f` (merge of agent/claude/label-1682: red `ba72de87a`, green `203de3098`, changelog `f1a528142`; plan `372bd69ea`)
Fix (#1682, ADR 0153): each final line names the engine that wrote it (RecognizedSection.transcriber, LineTranscriber: Your Mac with the model its result named, Deepgram, On This iPhone, Apple), stamped where the engine emits the result, and a recording's transcriber is derived from its lines instead of the transcriptions row's constant "Deepgram" (Recording 415 said Deepgram while Your Mac wrote all 13 lines). transcriptionSegments.provider and model (optional, written only when known) pushed to production at 21:03 before the landing; the mirror's meta.json and transcript.jsonl and the follow-along feed read the lines.

## 2026-11-11 20:02:16 EST — scribe `d4dee89e62a1ff377d7ba7ed8e1660fb0f7567d6` (merge of agent/claude/m5-builds-2285: plan amendment 4, red `de5936755`, green `2c6008021`, docs, the audit)
Fix (#2285, #2200): the M5's slots are its limit. With every job sent there it was still judged by the old mini's start rules (30% idle CPU in one 2-second sample a minute; no start for 120 s after another): measured 18:29 to 19:24, 1.65 jobs ran on average of 4 slots while 8.5 waited, and a slot was free while a job waited in all 55 minutes. What a start waits for now comes from the machine's row in machines.conf: the M5 needs a free slot, room on disk and memory (25% free after 18% is set aside for each job started in the last 120 s); the old mini keeps its rules; the line stays ordered by class. Queue suite 66 of 66 on the M5; audits/2026-11-11-builds-on-m5-2285.md.

## 2026-11-11 19:32:07 EST — scribe `2b0914563d649ab2a1a0bcb49244868345364110` (merge of agent/claude/m5-builds-2285: red `f7942472f` and `876535368`, green `9c1948266` and `905efda81`, docs, the guide's red and green, a test fix)
Fix (#2285, #2260): the Mac app is compiled on the M5, then signed and installed at home. scripts/install_scribe_shared_app.sh has two halves (--assemble-only, unsigned and without an identity; --install-assembled, which signs with the installing Mac's identity), and the installer's run on the M5 assembles the app, sends it home and asks home to install it. Proved with build 322's Mac app: 402 s on the M5 from an empty .build, 14 s to send, 7 s to sign and install; the laptop's compile of 321 had been cancelled after 4,575 s. Also: the agents guide's source keeps the Mac-wide rule "Builds run on the M5, never on the laptop".

## 2026-11-11 18:28:00 EST — scribe `03a19b52cb086ac4c3cc30512e9d6abab93a34a4` (merge of agent/claude/m5-builds-2285: plan, red `ec8ef17c3` and `d4dcd0063`, green `8b82a17e4`, `1e81b0571` and `22b7b2097`, docs)
Feature (#2285): the M5 is the one build host. machines.conf says what each Mac takes (the M5 every job that can leave, the old mini only a job that names it, the laptop only what is bound to it); a job a build machine can run waits in that machine's line and never starts on the laptop, busy or unreachable; every laptop job says why; a build typed for the laptop needs its reason (BUILD_WHY); a job nobody placed is refused with both choices. Before it the laptop ran an eighth of the day's jobs and 1.9 times the M5's run-minutes at a load of 260; of the 68 jobs queued in the 87 minutes after, it ran 4.

## 2026-11-11 19:09:47 EST — scribe `73d0082ec57d7409d47e335e6815baa7d7c5954d` (merge of agent/claude/scrubber-2157: red `0ef9eb15e`, red `3ee0e060d`, green `386d29310`, changelog)
Fix (#2157): the share scrubber's text causes behind Recording 409's broadcast leaks: a picture's wrapped rows are read as one text and each finding drawn back on its rows (a line still being said is scrubbed as a finished one); a date of birth in words, cut off, or by the question it answers; a person's age unless a thing is the subject; lines read with the two lines before them, in the captions and the clip's mutes too. M5: 766 tests, 0 fail; strict set 100% precision and recall. Nothing installed yet; the band of small frames and the speaker label follow; the video stays private.

## 2026-11-11 18:05:37 EST — scribe `29e3b952ef3cf92b6ab5ea45b6d4828eb470181a` (merge of agent/claude/tv-look-2284: feat `24a7f8c9b`, audit `7f5787c04`)
Feature (#2284): the loft Apple TV joins scripts/devices/devices.conf (loft-tv, tvos, 00008110-001111A90C02601E, reach m5): every release builds Scribe TV and the M5 installs it on the Loft; and audits/2026-11-11-apple-tv-2284.md (paired with the M5 only, no Apple TV on his team until 16:53, the TV app uncompiled for weeks, no sign-in, copies of the shared screens, a seamed icon).

## 2026-11-11 18:05:37 EST — scribe `97a4740a5d30a40a333987f5c31664a69fbd34fc` (merge of agent/claude/tv-look-2284: green `caf3b11d4`, plan amendment 3)
Fix (#2284, #2287): Scribe TV compiles for tvOS: instant-data-swift pinned 1.9.85, and eight gates the TV app had outgrown (the ribbon's drag, the debug overlay's sliders and drag, the bench's battery reads, RangeShareView's text selection and ShareLink, ScribeTargetSize at 66 pt, no voice-actions model on the TV, the notification router's two plain values on every platform); tvOS Simulator Debug and device Release builds pass on the M5.

## 2026-11-11 18:05:37 EST — scribe `8b1e6883d43ecd6797046eb4265589376a50d7ff` (merge of agent/claude/tv-look-2284: green `dbcb53ded`, plan amendment 1)
Tooling (#2284): scripts/visionos/compile-check.py --platform tvos compiles Scribe TV on the M5 like the Vision Pro app (one table of platforms; test_compile_check.py).

## 2026-11-11 17:15:23 EST — instant-data-swift `dab43982219ee5af8ecd0470255b177a1e320204` (merge of agent/claude/tv-instant-2287: plan `1e08280a`, green `fa1f3d8a`, release record `530b94c1`; tag v1.9.85)
Release (#2287): v1.9.85, the library compiles for tvOS: the browser sign-in authorizer leaves the tvOS build (tvOS has no web authentication presentation) and Sign in with Apple's cancel runs from tvOS 18; red, a tvOS compile with five errors, and green, InstantSwiftData and InstantSwiftDataMedia building for tvOS, both on the M5; a consuming app's first tvOS build (#2284) found it.

## 2026-11-11 16:59:31 EST — scribe `096305092b68355057ed7417878d55d165ee9088`
Fix (#2088): the Mac server's install says the live models load at its start and stay loaded (its health label after the restart, the warm-up's comment and its memory summary, which said the models unload after 600 s); deployed to the mini with 781642706 at 17:10:02 EST, which loaded its models in 460 ms at the start and answered every check stream with models ready after 0.0-0.1 s.

## 2026-11-11 17:08:55 EST — scribe `7c4f7b6f29319534962a79bfc77d084ce5d75632` (merge of agent/claude/app-actions-2281: red `3d3cad261`, green `c6fbf9f1c`, changelog `58fb423c7`)
Feature (#2281): the app icon's menu offers Stop Recording while a recording is live and Stop Broadcast in Start Broadcast's place while a broadcast runs, by one rule for what a system surface may ask of the live recording (the list refuses by it, the menu offers only what it takes); the Live Activity's and Control Center's controls no longer go unanswered while the recording is full screen.

## 2026-11-11 16:54:15 EST — scribe `dbe397f2d997c73775f0c9266497cd2a8e04d42c`
Fix (#2088): the Mac's live transcription server keeps its models loaded while it runs and loads them when it starts (ModelHost.Residency .resident, ModelHost.Lifecycle), so a recording's first line never waits for a reload: Recording 415's stream waited 39.7 s for one after the ten-minute unload and showed its first line 29.5 s late; On This iPhone keeps its idle let-go; mini: TranscriptionEngineTests 79 and ScribeTranscriptionTests 13 pass.

## 2026-11-11 16:24:26 EST — scribe `c0907906ac640fd3450a2fccd7816ae8e7cadd7c` (merge of agent/claude/right-ribbon-950: #950 red `65313cdd3`, green `581e6d742`, red `1adb55f5d`, green `53ea656b2`, red `ae4f2c103`, green `bd70b9eee`, last fix `2dab1dd31`; #2253 red `529a94dd0`, green `e3101095e`, red `d0fd5c082`, green `73cda6eec`, red `aa0c2e7b2`, green `f0aacff24`, last fix `c25fef007`)
Feature (#950, #2253): the right ribbon on the live recording screen: a thin strip of what happened down the words' right edge, each mark from its row's own summary in its kind's colour, what went on drawn over its stretch; a press shows the moment's picture, kind, time and line, and a tap on the card goes there (two steps); its own package, swift-ribbon. The Playground opens to its areas again (playgroundSessions.area and .summary, pushed with drift 0; scribe design session new needs both), every round and lab saying in a line what it is. Design review: ribbon round 4 and Playground round 6, each's lowest line 9.

## 2026-11-11 16:22:16 EST — scribe `4373618c4d873a9d75500ba53f73d511a6e5227a` (merge of agent/claude/speaker-split-2158: red `eb016966b`, green `d1c973492`, red `d4e4ee3a1`, green `d273cae1a`; failover red `e67756408`, green `d5d453cd2`; changelog `272ecdbc7`, landed `006e00f89`)
Fix (#2158): a line that is clearly his voice goes out under his number at once, on a speaker the stream just made (0.6 or more against his voice, 0.15 ahead, his print not under 0.25; the slot still hears the line, so the 8 s give-back is unchanged), and every engine the speech failover attaches knows every speaker number the session's finals carried. Replay of Recording 410 3680-5200 s: his line time under his number 100% (main 97.3%), no new false merge; server package 629/629.

## 2026-11-11 16:10:50 EST — scribe `f0e32e5cd171dc095b2a9e61564dc9375bb6ca1e` (merge of agent/claude/visionpro-2275: red `06e4d63e6`, green `7cdbe2ec5`, audit `3f06194dc`, changelog `4f4942265`)
Fix (#2275): Vision Pro pictures reach the recording: the media coordinator holds a local observation of the scan's rows (attachments without a file) so the library keeps them in memory until their file is linked, and the scan sends this device's rows before its server question (#621), which timed out with a 500 on every scan of Recording 413; the photo watcher looks in Photos 1, 2 and 5 s after the system says a screenshot was taken, hands over one Photos never reported, and logs photo-library.screenshot.unseen when Photos holds none; each asset goes once.

## 2026-11-11 16:04:01 EST — scribe `7ba54ad9f97174fa03a305bc81a00b643d647792` (correction, supersedes the two entries below)
For 7ba54ad9f (#2278) the red commit is `70f8287c7` and the green `1de340d00`. The entry below and the one under it named `7ba54ad9f` and `9ae6f6538` as its red by mistake; `9ae6f6538` is #869's red for a66a8a3ae.

## 2026-11-11 16:03:49 EST — scribe `7ba54ad9f97174fa03a305bc81a00b643d647792` (correction)
Correction to the entry for 7ba54ad9f below: its red commit is `7ba54ad9f` (red(#2278)), not `9ae6f6538` (that is #869's red for a66a8a3ae).

## 2026-11-11 16:03:34 EST — scribe `7ba54ad9f97174fa03a305bc81a00b643d647792` (merge of agent/claude/mirror-load-869: red `9ae6f6538`, green `1de340d00`; fix `b5999f031` corrects the size in comments and tests, landed as `3142c65b7`)
Fix (#2278): the Mac mirror refuses, once and before any decode, a decoded copy past what a WAV's 32-bit sizes can hold, and never retries it: Recording 405's 4,371,973,932-byte row had been decoded whole and failed at the header 341 times since 11-09 (~44 s and ~4.3 GB written each); installed 21:01:39 UTC, one refusal and no try since. The RF64 WAV past 4 GiB waits for an attach upload that streams.

## 2026-11-11 16:03:34 EST — scribe `3c99017833bd1b2cfbbc8fd3d10c3483dff68b11` (merge of agent/claude/mirror-load-869: red `9ae6f6538`, green `a66a8a3ae`)
Fix (#869): the agents board leaves a run the registry says finished before its window unread (brief, log, exit file, transcript): 49-52 MB -> 26-29 MB read per board, and the board thread's heap no longer settles at 190-217 MB.

## 2026-11-11 15:53:50 EST — scribe `0efa18e28436bc4f3b43f7154e0429a983b5cbb9` (merge of agent/claude/settings-freeze-2273: red `916cdacae`, green `56d60ebf7`, changelog `2e5523feb`)
Fix (#2273): Broadcast Settings no longer freezes Scribe on iPhone: the broadcast feature keeps what the app fills in (what is live, his saved choices) unobserved, so the app's computed broadcastStart no longer tells SwiftUI the Broadcast section changed on every read (build 318's watchdog kill, 0x8BADF00D at 15:16:20, had the main thread in that read).

## 2026-11-11 15:44:34 EST — scribe `16c8c6141e53c56ef40a8354959518ab3a2e55b1`
Fix (#2244): simulator builds of the app compile again (their SDKs ship no ScreenCaptureKit); the Vision app embeds a broadcast receiver so Record My View lists Scribe.

## 2026-11-11 15:44:34 EST — scribe `58c6d9290aec1f4ea0443b099a3c29ba32c9ac8a`
Feature (#2244): a start request's picker follows the broadcast's route: on Vision Pro the voice command, Siri and Shortcuts put up the in-app capture's picker.

## 2026-11-11 15:35:43 EST — scribe `ada2e7aa98b1b4d80e3ff91477bab36749cccd95` (merge of agent/claude/catalog-wav-2226: red `125814061`, green `85926bfff`, plan amendment `1f8001afb`; changelog `33d69976e`)
Fix (#2226): the ShazamKit catalog's caches take the long WAV header (RF64 past 4 GiB, Core Audio's JUNK-then-ds64 layout) and wav_data reads RF64 and BW64, so a recording longer than 12 h 25 min is signed to its end; installed on the old mini 15:30:21: Recording 405 signed through 45,541.416 s (was 34,386.005) and 10 of 10 clips from its last 6 minutes recognized as it (offset error median 3 ms).

## 2026-11-11 15:18:26 EST — scribe `7f7f3bc25f26ab5defe8f216b6ef88ac27e30d08` (merge of agent/claude/dragbar-2129: tests `f3e8dc12b`, `4fcbde093`, changelog `cba8f76a7`)
Test (#2129): the guards for the frames handle over a now-playing card, after its fix (5bdb0d652). A picture test of the screen frames, their handle and the song card, with frames put into the thumbnail cache at the band's decode size (whole frames overflowed its 8 MB and two drew gray); recorded and repeated on the laptop, 38 tests in 4 suites pass. An opt-in iPhone simulator test that drags the handle 60 points: before the fix the card case stayed at 56 points, after it both cases went 56 to 85; the half travel is #2272.

## 2026-11-11 15:03:01 EST — scribe `8a4850301278bd9d66c3e8501d4394e8e45ebc77` (merge of agent/claude/mirror-load-869: red `c6403e50d`, red `e62df2f92`, green `1613edf6e`; changelog `364dd413c`)
Fix (#869): the mirror's agents board reads only the live files a running claude names or that changed within its window, on its own worker thread, and the activity sweep looks at the live folder off the loop; at load 183-215 the board held the mirror's loop 4.3-9.0 s every 15 s (82% of 148.7 s of lateness in a 270 s profile), reading all 20,417 live files each time.

## 2026-11-11 14:53:11 EST — scribe `000d58f76584992f2c67ff57200525274a399031`
Fix (#2244): the in-app screen capture starts one stream at a time, and its silent end is logged as the app's, not the extension's memory limit.

## 2026-11-11 14:27:16 EST — scribe `e24e0246f355b62c4b3e1b4e6f010aaf170c1b98`
Feature (#2244): the broadcast can capture inside the app with ScreenCaptureKit (iOS, iPadOS, visionOS 27), feeding the same broadcast core as the ReplayKit extension; Vision Pro's route is the in-app capture, iPhone and iPad keep ReplayKit until he chooses (ADR 0152).

## 2026-11-11 14:19:39 EST — scribe `d0487ceb7de65a70dfa8dfabb30069111ecb5ac0` (merge of agent/claude/broadcast-shortcuts-2240: red `792893f21` green `5c859cabd` (the package), red `7b4b51a7b` green `8e3b4b935` (the app), test `c5f4aad51`, fix `d4ebf4758`, test `cf5251011`, docs `71155989d`; follow-up `df1c01f58501e0d495f0332edba1434d131799fa` at 14:26:13 moved its What's New lines to Build 318)
Feature (#2240): Start Broadcast from outside the app: an App Shortcut for the Action Button, Siri, Spotlight and Shortcuts (Screen Frames and Save Screen Recording to Photos as optional choices), a Control Center control, Start Broadcast and Broadcast Settings in the Home Screen menu, and a Broadcast section first on Settings > Recording; each opens the live recording (starting one when none is live) with the system's broadcast sheet up, one tap left. A new local package, Packages/swift-broadcast-start (the request, the decision, a reducer declared once, the picker as a dependency). Proven on the m5: the package's 32 tests, the app's broadcast suites on the merged tree, the Xcode host app and widget built with the installer's frozen package versions (the App Intents metadata lists the shortcut's four phrases), the Watch's modules for watchOS; design round 2 scored 9. Not measured: his phone.

## 2026-11-11 14:10:21 EST — foldkit `a5d9246db0f2caabf10a64a15858b3cd15a23086` (technoplato/main: red `febc5eea3`, green `7a2b7870e`, changelog `a5d9246db`)
Fix (Scribe #2264): the issues tracker's sync hands a released claim to the agent still running on the Issue (the latest of them to claim it, else the newest to start) and releases to nobody only when none runs there; it had released #2141 to nobody three times on 2026-11-11 while game-ui-2141c worked on. Issues CLI 1.21.0 installed 14:13:46 from it.

## 2026-11-11 13:41:30 EST — scribe `2533cebfea908e404c62943b20f3ef5a95eeb68a` (merge of agent/claude/resume-guard-2264: red `07bdbf947`, green `a02220952`)
Fix (#2264): agent-run's line_began leaves out registry rows with no id (22 in the live registry): f4e9343d1's install made every --resume raise KeyError from 13:38:47 to 13:41:44; installed 13:41:44.

## 2026-11-11 13:38:18 EST — scribe `f4e9343d1eeaab961b3c053731a4270e6cb646f9` (merge of agent/claude/resume-guard-2264: red `9d422efd3`, green `4631087c1`; plan `6123f2781`)
Fix (#2264): agent-run never resumes a run whose place another run took (exit 6; a held start in that state moves to agents/held-superseded/ and is never asked about), and never gives a Claude login a model it stopped at its limit until quota-axi shows that limit back (exit 5, before the hold, the pre-plan check and the claim); auto reads model windows (model:fable); an attempt's reason comes from its own output. Found from the #2130 lead's watchdog, which resumed game-ui-2141b on a spent Fable week every 15 minutes and took #2141's claim from game-ui-2141c (stopped 12:58 with its own switch).

## 2026-11-11 14:07:44 EST — scribe `64c10fc8edb1bfb0bb0c04d20c13bfbc9e0b1753` (merge of agent/claude/onboarding-2241-entitlements: red `7ef3d879c`, red `e47cde483`, red `5b52681fa`, green `f0661cd80`)
Feature (#2241): StoreKit 2 client for the trial and the plans (not linked into the app): a purchase reads its own transaction, an ended plan the history, and the changes stream wakes at a paid plan's end; a macOS harness hosts StoreKitTest (24 tests, 3 known issues of the test session).

## 2026-11-11 14:01:57 EST — scribe `9dc645276e8cde4bab5fa7d63252637f8fd05fcc` (merge of agent/claude/game-ui-2141: `e074f883e`, `8daf0267b`)
Test (#2141): the layout harness shows Just Answers over the preview deck (RECORDING_LAYOUT_HOST=justAnswers) and a UI test flings cards inside XCTHitchMetric; on the iOS 27.2 simulator it runs but records no hitch measurements, so the swipe's hitch number waits for a device.

## 2026-11-11 13:31:02 EST — scribe `830b19ac664847a79c40af8eda6d414ac46046df` (merge of agent/claude/game-ui-2141: the Minted Screens sheet, reds and greens `e4ada4172`, `67693e23f`, `d01b45f97`, `a544e68f2`; the harness's dark proof `04eeec921`)
Feature (#2141, the UI queue's entry for #2136, item 3): the Minted Screens sheet. Once this session has minted a screen, the recording's menu holds Minted Screens: the minted screenshots and frames newest first under a line for this device's App Attest key; each row says what signed it, who owns it, the build, its last check in plain words, with Check and Share Picture and Proof. MintedScreenRow and MintedScreensKeyLine are pure and tested over the mint package's signed fixture. Design round 5: 9.0 (after 3.0, 5.0, 5.0, 8.5), with the real sheet pictured on a simulator in light and dark.

## 2026-11-11 13:13:01 EST — scribe `9d2650e66f5f918961c291652789eb978fef8c10` (merge of agent/claude/onboarding-2241: red `2cacca527`, gate red `75f90bf6c` green `fe462df96`, green `e49587d14`, adapter red `e98161f26` green `453c3d368`, design-round greens `efdb91d95` `b879ef1f2` `8c777e105` `cffe9cb02` `3846769e2`)
Feature (#2241): the first-run screens (every step drawn from its declaration; whole words at the largest text size; three sentences a screen; refusals and failed pairings as warnings; the trial on one screen with its billed price prominent), the launch gate in the app with its switch off, #2238's pairing client behind the flow's interface, watchOS 10 and tvOS 17 declared for the onboarding package; design review passed at round nine (82 screens, lowest line 9.0, review-2241-r9).

## 2026-11-11 12:47:30 EST — scribe `8d3271e0600760f4cb6ad3d9cc75407b8ca0ad54` (cut of Scribe 0.1 (317): `d8e507667`; release commit `ddc449d2d547043358ddde59289b6ce6ff94aac7`, origin release/317-playground-drift)
Release (#1989): build 317, the first Vision Pro build since 232. Its release commit adds #2253's playgroundSessions.area and .summary and their update rule, already on production, so the drift gate matches the fresh pull. Installed on the Vision Pro over Wi-Fi at 12:39 (built unsigned on the M5, signed on the laptop), read back 0.1 (317).

## 2026-11-11 12:31:10 EST — scribe `bffcde0f5b8444948c4f92d182526ab556c6e2fc` (merge of agent/visionpro-install-1989: red `527ee5c9e`, green `6691e33fb`)
Fix (#1989): the Vision Pro app compiles again. swift-game-of-life and swift-ink declared visionOS 1 and link instant-data-swift, which declares visionOS 2, so Xcode refused the package graph; two views called sensoryFeedback, which visionOS starts at 26. A test reads every package manifest so the first can not come back unseen.

## 2026-11-11 11:28:16 EST — scribe `c82f857391a86065f8017deb00138324580a2573` (merge of agent/claude/ab-sheet-2125: green `09b66946a`)
Fix (#2125): a press that leaves a screen with a sheet open (the Action Button, Siri, a new-recording link, the Mac menu, the floating bar over a sheet) closes the sheet first and acts once it has slid away (500 ms on the controlled clock): the playback screen, scoped through TCA's optional scope, never drew its two sheets closed when the press closed them and removed it in one turn, and an empty sheet stayed over the new recording (Recording 409). 125 RecordingList tests on the M5, 4 of 4 UI tests on the iOS 27.0 simulator; the device trigger itself was not reproduced on the simulator.

## 2026-11-11 11:27:27 EST — scribe `1a236df7afca55ee1aebed62e2de89ff3ca689f2`
Fix (#2258): a size picked from the screen frames' long-press opens a band his Collapse When Frames Stop wait had folded, at that size, for his wait from the pick (build 315: his picks reached his settings while the band stayed its chip, the newest frame 34 minutes old); RecordingFrameBandTests 16 of 16 on the M5.

## 2026-11-11 11:08:33 EST — scribe `31329e94da1e0bf357092b2aee18830ea0705188` (merge of agent/claude/selfhost-2238: green `3972e5999`)
Feature (#2238): scryyyyybe status says the transcriber's state in the tool's own sentence from words.json (transcriberSentence, one function of the tool; the local page holds the same sentences through its own transcriberView). Live on the M5: "Transcriber: none on this computer yet, so a paired phone transcribes by itself." 111 of 111 node tests. Changelog da298917f.

## 2026-11-11 11:05:50 EST — scribe `20d1dce6948a437a1008c3df6f1ad87d3bdc0155` (merge of agent/claude/selfhost-2238: docs `8bc0aa4bd`)
Docs (#2238): the pairing protocol (v0), sessions, topics and the threat model move from the work's plan file into the repository as selfhost/PROTOCOL.md, with the Swift clients as built (PairingClient, SessionClient, ChannelTopics); selfhost/README.md says where things are, what runs where, and how each live proof is run with its last measurement; the Swift package's and the schema's references point there. Changelog 83f5ee018.

## 2026-11-11 11:05:51 EST — scribe `242ce9e9422547274a4c06d583c8cab5fd7ad847` (merge of agent/claude/selfhost-2238: docs `bb2a3db9b`)
Docs (#2238): the install site's not-yet list says what is left of transcription off the Mac: Windows, and proof on Intel or AMD Linux; on Linux, up --with speech adds the open transcriber, proved on ARM Linux so far. Redeployed and checked through his sign-in.

## 2026-11-11 11:00:43 EST — scribe `dc043c495` (merge of agent/claude/chooser-2249: red `8695ea8d4`, green `9a673d256`, red `76989109e`, green `5e75c4b95`, docs `5a8212ff0`)
Fix (#2249): the mirror's thread chooser keeps each Claude login's quota reading off the post's path (used as is under 90 s, used at once up to an hour while read again, waited on at most 5 s only when there is none), and each choice's record in events.jsonl names the login or path that answered, the logins at their limits with their windows, and the unread ones. Found live at 10:41: 87 s after an install, under load, all five reads inside the mirror passed 5 s and the ask went on unmeasured.

## 2026-11-11 10:53:39 EST — scribe `0df8f339b6e5ae8a033cf2b4f9a6dc98f16adac0` (merge of agent/claude/selfhost-2238: green `bde1fb4ad`)
Feature (#2238): optional services, and the open transcriber as the first. up --with speech adds speaches (faster-whisper) with its image (541,841,230 bytes ARM, 852,434,223 Intel or AMD) and model (292,997,233 bytes) said before anything is fetched; the tools use it when no Mac transcriber answers; up --without speech removes it and keeps its model; down takes every profile; Apple's plan leaves optional services out and says so (Docker only for now). Live on the M5 from no image and no model: 835 MB said, ready in 24 s; a test phone's speech came back exact (engine open, last words 1.6 s after the sound ended); neither phrase in the database's files. 110 of 110 node tests. Changelog ae50c956f.

## 2026-11-11 10:53:40 EST — scribe `6ac09e5602375565f2cb53dced7b12cd321b2637` (merge of agent/claude/selfhost-2238: red `52ab85353`)
Mistake (#2238, logged on #844): this merge carries only the red tests of optional services, under the feature's name. Its commit was refused (a check-in part over 30 words) but a pipe through tail hid the refusal from an && chain that then landed and deployed. Main was red about two minutes, until 0df8f339b (above) carried the implementation; the install site was redeployed from that commit.

## 2026-11-11 10:42:36 EST — scribe `d26559b5d119af3b026076e79c4a65370becbc19` (merge of agent/claude/selfhost-2238: red `b2f560ea4`, green `ee400c05d`)
Feature (#2238): the open engine transcribes a paired phone's speech where the Mac's transcriber cannot run (Linux, Windows): linear16 cut into utterances (half a second of quiet, eight seconds at most), each sent as a WAV to an OpenAI-shaped server, speaches with faster-whisper; the Mac's transcriber is chosen first when present, and the open engine takes linear16 only (audioNotSupported otherwise). Settings given in the environment now win over saved ones at up. Live on the M5 (selfhost/test/live-open.sh, LIVE-OPEN-OK): speaches 542 MB (ARM) / 852 MB (Intel or AMD), model faster-whisper-base.en 280 MB fetched in 3 s; a test phone's 4.4 s of speech came back exact, first words 5.9 s after the sound began and the last 1.4 s after it ended (no partial words: speaches' realtime socket failed in this build); neither phrase in the database's files. 106 of 106 node tests. Changelog 2c5460a23.

## 2026-11-11 10:40:01 EST — scribe `49b5a036d` (merge of agent/claude/chooser-2249: red `b0a9c8298`, green `34f2814de`)
Fix (#2249): the live mirror reads every Claude login's quota under launchd. quota-axi is a Node script (`#!/usr/bin/env node`) and launchd gives the mirror PATH=/usr/bin:/bin:/usr/sbin:/sbin, so after 55d20af7a every read there failed ("env: node: No such file or directory") and the thread chooser fell back to the declared order, unmeasured; cheap-model.ts now puts the node the mirror runs on first on quota-axi's PATH and names a failed read in its progress lines.

## 2026-11-11 10:39:10 EST — scribe `6c4d3de30b5f76516f1d38499d65082803d680fd`
Fix and docs (#2248): the tracker mirror and its nightly check run from skills-live, the worktree land keeps at main (f040162da; the shared checkout they ran from sits at 2026-11-04, #1849, #2097); ADR 0121 section 10 and the scribe-schema skill's one query (ce6dde157). Backfill: 2,982 of 2,982 recording mentions name their recording, 2,940 linked, mentionCount recounts on 2,246 of 2,246 Issues.

## 2026-11-11 10:34:10 EST — scribe `d5ad333ba1f1340d338525011abfd5fd5c372e0f` (merge of agent/claude/selfhost-2238: red `a51aae1ec`, red `94ee47cf6`, green `4b778e7c7`)
Fix and feature (#2238): the self-hosted tool's local page says whether a transcriber is on this computer (none, asking, ok, not answering and why), in sentences words.json holds for both the page and scryyyyybe up. Found and fixed on the way: the status's own ask of the transcriber made sessions hear nothing. Measured in the tools container (Node 24.22.2): Node's fetch keeps a connection to the transcriber open about four seconds, and a WebSocket opened to the same address in that time rode it and failed in 6 ms (3 s after a fetch: failed; 5, 9 and 11 s: opened); the status asked every ten seconds, so four live runs on the M5 heard nothing. The ask now goes over node:http with no kept connection; the engine asks for words only (features=) and logs its stream's opening, end and cause. LIVE-TRANSCRIBE-OK twice in a row after: the exact sentence back, first words 755-756 ms after the sound began, last 70-86 ms after it ended. The install site's not-yet list drops file storage (done). 102 of 102 node tests. Changelog c8ab7b99a.

## 2026-11-11 10:29:17 EST — scribe `55d20af7a33bb60423ad6f059689d5af889c3b0d` (merge of agent/claude/chooser-2249: red `a5cb03908`, green `d362adafb`, docs `6dab600fc`)
Fix (#2249): the mirror's thread chooser asks the Claude logins quota-axi measures with room, most quota left first (the interactive login last, unreadable ones after), never a login at its limit, then Gemini 3.8 Flash through AGY, within its 15 s; when nothing answers the why names every login and model and the mirror's log warns (thread.no-model). At 09:21 it had asked only accountOrder's first two (halfjew22, ld), both at their weekly limits, never strangelearning (38% left), and Recording 411's book page opened a new thread. cheap-model.ts no longer reads accountOrder (unused since #1793) or stops at two logins; ADR 0131 amended.

## 2026-11-11 10:25:39 EST — instant-data-swift `0e368cab6bea2c80450308bab27116f0921e9997` (merge of agent/claude/first-write-2046: red `468d4ce2`, green `3ae53b77`, release v1.9.84)
Fix (#2046): a validation refusal names what the server found missing and the write it refused. A first-offer "Missing required attribute recordings/startedAtMs ..." refusal logged every refused* field empty (the hint is records, not a rule's input); InstantMutationRefusal now reads the records (namespace, entities, missing attributes, check "required attributes") and names every refused write's namespaces and links. Tagged v1.9.84.

## 2026-11-11 10:25:39 EST — scribe `c9557ce0b7d90c85aa3c83d75d04c491f82d8321` (merge of agent/claude/first-write-2046: red `e7102ce6d`, green `8a47b3998`)
Fix (#2046): a new recording's first moment waits for the recording's create on this device and goes out after it. Measured on his iPhone: the refused first write on 6 recordings since 11-06 was the Record tap's runtime event, whose link keeps its fact on the recording, sent before the create (a queue time stamped before a jammed gate; or committed first). RecordingCreates: the list marks a new (or journal-replayed) create pending in its reduce, the library marks it made, moments and sounds wait (logged once past 5 s), and the runtime-event writer takes no queue time of its own.

## 2026-11-11 10:21:50 EST — scribe `6f7611d370412295d530d7c52714056c64c6ee6a` (merge of agent/claude/game-ui-2141: My Ink and a painted frame's page red `8c9b8db62`, green `2aee24f0f`; the canvas red `0935bdc21`, green `842aa5119`, its review fixes `8b0433856`, `679f1cf3e`, `21b061301`, `f80390ad5`; My Ink's way in red `c52ae6773`, green `23735978e`)
Feature (#2141, the UI queue's entry for #2194): ink's screens in the app and their way in. My Ink (the ink in zeros and ones, where it comes from, Paint, who counts, the painted frames), a painted frame's page, and the 32 by 48 canvas (drag to paint, pinch or buttons to zoom up to eight times, its cost always in view; on a phone it takes what the measured parts under it leave, so at the largest text the cost and Finish fit one screen). My Ink is a place (scribe-shared://ink, "open my ink", app.open --to ink) that opens as a sheet over any screen, and a My Ink button sits at the top of Just Answers. Design rounds: ink-home 9.0, ink-canvas round 5 9.0 (after 7.0, 8.5, 8.0, 8.5), ink-way 9.0; 99 app tests on the merged tree, the app root built for iOS.

## 2026-11-11 10:11:22 EST — scribe `49e381ef766d69c5d7c034c6cf5d11ff9770d52f` (merge of agent/claude/selfhost-2238: red `e345650d6`, green `1fce91370`)
Feature (#2238): the scribe mirror finds Instant at one address, scripts/scribe-mirror/instant-origin.ts: hosted Instant unless SCRIBE_INSTANT_API_URI names a self-hosted server (scryyyyybe up's, or Scribe's own after Instant Cloud closes on 2027-08-31), with the socket following from it. All eight sites read it (two admin clients in cli.ts, three other admin clients, the core client's endpoints, the request counter); mac-health.ts writes the same rule out because it runs as a lone copy (#701), held equal by a test. With nothing named every address is exactly the one used before. Tests: 4 + 35 new and mac-health; the whole mirror suite's 5 failures before the last fix explained (one mine, fixed: the lone copy; the rest pre-existing or load-flaky); tsc's 7 errors are in three untouched test files. Changelog eea7cf80d.

## 2026-11-11 09:59:02 EST — scribe `d63deef5d897a201c42bc32dbbb2fa3972edfdf7` (merge of agent/claude/selfhost-2238: red `414c849a4`, green `703f74f9b`)
Fix (#2238): the install archive is served under a name made from its own SHA-256 (scryyyyybe-<16 hex>.tar.gz) and install.sh fetches exactly that name. Measured before: after a redeploy Cloudflare's edge answered the fixed name scryyyyybe.tar.gz with the earlier build's archive (cf-cache-status HIT, age 4,039 s, max-age 14400) beside the new install.sh, whose hash check then refused it, for up to four hours after every deploy. After: on the laptop against a local copy of the built site, one GET of the named archive, hash checked, 9 entries unpacked; through Cloudflare, the installer names scryyyyybe-f8cc194fcc91228d.tar.gz and the served bytes match its hash. 99 of 99 node tests. Changelog 9db9d40b8.

## 2026-11-11 09:59:02 EST — scribe `9f6d2834dbd20bc3f6730ba280be3e44ea90a212` (merge of agent/claude/selfhost-2238: red `7fdb0635c`, green `31f833142`)
Feature (#2238): file storage for the self-hosted Instant: versitygw 1.11 (35 MB, S3-compatible, files in a folder; upstream's MinIO images are gone) as a fourth service in both runtimes, the server told where it is from inside and where a phone opens it (signed links name the Mac's Bonjour name), and up makes every declared secret from the description. Live on the M5 (selfhost/test/live-storage.sh): 1,048,652 bytes up through Instant's own upload in 1.04-1.28 s and back by the signed link in 0.21 s, and in 0.28 s from another Mac on the network; a changed signature and an unsigned listing both 403; the contents in storage and not in the database. Found, upstream's behavior: deleted files' bytes stay 32 days for the sweeper, and a signed link lasts 7 days, so an old link opens a deleted file until it expires. Changelog 9db9d40b8.

## 2026-11-11 09:51:10 EST — scribe `43d57aaa7eab6b4ff1ac2e30e38dd0578b3f0ac9`
Feature (#2248): a tracker mention names the recording it came from (issueMentions.recordingID, set once, and the link recording; production schema pushed 09:48:51, drift 0), written by the tracker mirror with the Issue's recounted mentionCount, a held row's link in the next write (Instant judges a held row's link by the row before the transaction); the nightly check names a mention without it; red 167085c02, green 6bcfd9fef and 5d2a4f62c, changelog 089d226bf.

## 2026-11-11 09:42:21 EST — scribe `4f1f74356af8496b143274ca950582fbb87238fc` (merge of agent/claude/selfhost-2238: red `b24fd0946`, green `5f8ed1ec7`, feat `f1983011c`)
Feature (#2238): a paired phone's speech is transcribed on the machine it is paired with. The self-hosted tool gains the apple engine (selfhost/tool/transcriber.mjs: a session's audio to the Mac's own scribe-transcription over its Deepgram-shaped /v1/listen, words back the way the latest audio came), engines made from the session's hello, and an answer that names the engine or says noTranscriber; scryyyyybe up finds the transcriber on the computer's 127.0.0.1 at every up and hands the tools its address (Docker on a Mac: host.docker.internal, measured working in Colima; Apple's container tool: no route to the host's loopback, measured, named as the open item). Live on the M5 (selfhost/test/live-transcribe.sh): the transcriber built from main, models downloaded and loaded in 71 s (1.3 GB), a test phone paired in 322 ms and sent 4.4 s of speech made by say in 45 sealed frames over topics; it came back 'The quick brown fox jumps over the lazy dog and my own computer writes it down.', the last words 568 ms after the sound ended; neither phrase is in the database's files. 96 of 96 node tests. Changelog 518a07426.

## 2026-11-11 09:41:34 EST — scribe `5bdb0d652cf86b5ff86fe14a2d37980221fa50f1` (merge of agent/claude/dragbar-2129-fix: red `fd30f418e`, green `8468f3468`, changelog `49be95c00`)
Fix (#2129): the frames handle under the screen pictures drags again while a now-playing card shows under it. The card's platter glow (its artwork scaled 1.5x and blurred) stood far past the card's edges and took the handle's touches, since clipShape cuts drawing, not hit testing; the glow now takes no touch (allowsHitTesting(false)), no pixel changes. Red on main 57b457422: 2 of 3 clicks just outside the card reached nothing (m5); green 3 of 3, the card's 58 tests in 6 suites pass (mini, m5). The simulator drag test and the picture test land next.

## 2026-11-11 09:23:43 EST — scribe `82e516f4f06dcece2d0eff89eac9c6405fae1f8c` (merge of agent/claude/selfhost-2238: red `1a0cdd80c`, green `6a2a8d357`)
Feature (#2238): a paired session's frames ride Instant's topics in Swift too, with rows as the fallback. Packages/swift-scribe-pairing gains ChannelTopics (in-memory rooms holding the server's two rules: never back to the sender, only from inside the room; and Instant's realtime socket over URLSessionWebSocketTask, writing what upstream Reactor.js writes, signed in within five seconds, rejoining after a drop) and SessionClient (the phone's session, now in the package for the app to call). Live on the M5 against the self-hosted Instant, Swift phone and Node machine on one machine: 20 of 20 frames there and back in 3 ms in the middle and 7 ms at worst over topics, 268 and 279 ms over rows; a search of Postgres's data folder finds the channel id and none of the words said. Found: Instant's init-ok carries the whole attribute catalog, 910,425 bytes for Scribe's 3,097 attributes, so each connect costs a phone about 0.9 MB and URLSession's 1 MiB message limit had to be raised. 69 of 69 tests five runs in a row; compiles for iOS 17. Changelog 7f5cd909b.

## 2026-11-11 08:44:32 EST — scribe `9d1c81eec651b75d6ed030d4ad8a33d08a571d7f` (merge of agent/claude/selfhost-2238: red `9d383c734`'s parent, green `9d383c734`)
Feature (#2238): the phone's side of pairing in Swift, Packages/swift-scribe-pairing: protocol v0 (Noise XXpsk3 for pairing, KK for sessions, X25519, ChaChaPoly, SHA-256) with CryptoKit, byte for byte the Node tool's (both held to selfhost/vectors/pairing-v0.json and selfhost/wordlist.txt); the pairing client and its seams as controlled dependencies; a first transport over Instant's HTTP API. 60 of 60 tests on the mini; compiles for iOS 17 on the M5; the Swift phone paired with the Node machine through the live self-hosted Instant on the M5, 3 of 3 sealed frames answered at 263-273 ms (row polling at 250 ms), and a search of Postgres's data folder finds the channel id and neither the words said nor the phone's name. Changelog 75889a704.

## 2026-11-11 07:55:17 EST — scribe `1707e052b9847c6bd948136ee3d7d41b9e5f16c9` (merge of agent/claude/selfhost-2238: feat `ba0369454`, `484e1f246`)
Feature (#2238): the local onboarding page (served by the tool at 127.0.0.1:28880: what runs, what was downloaded and what comes later with sizes, pairing with QR, six words and a countdown) and the install site (selfhost/site, every fact read from the file that owns it); a newer copy of the tool brings a self-hosted Instant's schema and rules up to date at the next up. The installed copy's up took 26 s in Apple's container tool on the M5. 87 of 87 node tests.

## 2026-11-11 07:41:20 EST — scribe `39d1e249d73a5b62aa2eeeb672a481ffe81b7b27` (merge of agent/claude/selfhost-2238: fixes `ce5acad66`, `0e9ecf64d`, `b95e0a361`)
Fix (#2238): up closes a fresh self-hosted Instant's two doors to the local network (making apps without signing in answered 200 before, refused after; dashboard sign-ups off); the tool's local API answers only this computer's own page and command; the command proved on Linux (Ubuntu 24.04 arm64: up 16 s, status, doctor, pair, forget).

## 2026-11-11 07:33:10 EST — scribe `f5ae3e3c7eb01e57ccbfd4911b6c8dc86b86ee29` (merge of agent/claude/selfhost-2238: test `0ccf208e5`, feat `0a5703fbf`)
Feature (#2238): a paired session's sealed frames ride Instant's topics, nothing stored: 60 of 60 answered, 8.4-9.4 ms in the middle, 12.6-13.1 ms for the slowest 1 in 20, against 125-155 ms for rows, which stay as the fallback. Measured: a sealed 530-byte frame row costs 6,430 bytes of table and 14,893 bytes of write-ahead log.

## 2026-11-11 07:26:26 EST — scribe `9f5259c16a6a61d42cd793f6daedfc307b4c647f` (merge of agent/claude/selfhost-2238: feat `5e5087704`, test `59492d05a`)
Feature (#2238): the installer script (fetch one archive, check its SHA-256, unpack into the home folder, run scryyyyybe up), the tool's sentences over its API, tests for the machine's side of pairing over a stand-in for Instant, download progress per image.

## 2026-11-11 07:17:17 EST — scribe `8806d72d828abdb164598a5eb1835ea89cec615f` (merge of agent/claude/selfhost-2238: green `756dd5b3e`)
Feature (#2238): scryyyyybe up brings a self-hosted Instant up in Docker (15 s) and in Apple's container tool (27 s) on the M5 from one description, sets it up with Scribe's schema (192 entities plus 2 for pairing) and rules with no dashboard, and pairs a phone from either side (249-522 ms); down --remove leaves no container or volume.

## 2026-11-11 07:02:02 EST — scribe `d2601a80145756627a9541ab2bb4264e7485f17f` (merge of agent/claude/selfhost-2238: green `e566d06e6`, `0f1c9cb81`)
Feature (#2238): the self-hosted services declared once (selfhost/services.json) with both container setups generated from it and a test against drift; pairing protocol v0 in Node with public test vectors (34 node tests).

## 2026-11-11 08:48:38 EST — scribe `68511f9a82291358bdaac35d6f560e136f865f8c` (merge of agent/claude/voice-cmd-2131: greens `bcb6b928d`, `af46cfb96`)
Fix (#2131): the voice-actions benchmark runs open sentences first, as the phone does (a rescore of the #1898 audit's stored on-device run: 276 to 285 of 424, 9 fixed, 0 broken), and screen.open's ids are the ones the on-device model knew, made from each place's first spoken name (screenDiagnostics, screenSync), with "sync" and "account" as first names. Measured on this Mac's on-device model, 121 phrasings of the #1898 audit: 65 of 121 before #2131, 70 as first shipped, 71 now; three playback phrasings of liveRecording.show lost. Tests: the 13 voice suites on the mini (170 + 5 + 4), the package on the M5 (114 + 8 + 5).

## 2026-11-11 08:40:41 EST — scribe `52028854f0a4f38deb5ab44835b618be5907b1af` (merge of agent/claude/chain-frames-2135: red `8d4aa72ee`, green `232088bed`)
Feature (#2195): painted frames are on Solana devnet and proven there. The frames program (FramPHKAwmfEyRGSkmda6MRhWfCeNTvukfSBLeg3ji8Z) is upgraded to main's build with them: slot 521116342, one try, 178,608 bytes read back equal to the build made clean from main on the M5; cost 0.15338128 SOL of devnet money. One painted frame's whole life ran there: a second one minted and voided inside its 60-second window, ink's own test checkerboard minted over two owners' leaves, two copies bought by their buyers' own signatures at one cent, both owners' claims (25,198 and 47,011 lamports), the maker's collect and the bond's return; five wrong moves only simulated and refused; the payout rule held as read back. The base proof ran again on the new build with a second registration refused. All four of the issue's criteria are satisfied. deployments.json keeps painted frames' life on its build's proof and the spec's section 12 is generated from it; e2e.mjs keeps its made-up frames when it goes on; spec section 6.1 and ADR 0145 amended. Node tests 44 of 44; changelog a04841bae. Not measured: a real phone's assertion on chain, more than two owners on devnet, a day's window.

## 2026-11-11 08:33:09 EST — scribe `56a4c70eae2b56e744d5e95b875c47ca448630b9`
Feature (#2239): the developer SDK's Swift half on main: the Swift package sdk/swift-scryyyyybe (a client of closures with live, preview, noop and recording values, its queue as an actor, drop-in shims; no third-party dependency), SwiftSyntax 604 as a second opinion on the Swift rewrite (465 of 465 calls agree over the repository's 3,899 .swift files; it found declarations counted as calls, fixed), print(…, to:) left with its reason, Scribe.Logger(_: OSLog). On the build machine: sdk/cli 101/101, sdk/typescript 174/174, Swift 52 + 26 tests, the Swift sample app's proof (try, build, events with file:line, undo); changelog 96f49b65c.

## 2026-11-11 07:46:14 EST — scribe `4dc395af7c26ab76ab6c56b6e6667e7c19957412`
Feature (#2239): the developer SDK's one page of docs, the Swift sample app and its proof script, formatting with the project's own formatter, and a second run that changes nothing (98 tests in sdk/cli).

## 2026-11-11 07:34:34 EST — scribe `74d6e7c0261c4dd239a985d659f1270f84a70e88`
Feature (#2239): the developer SDK's contract (sdk/SPEC.md), its command (keys kept as SHA-256, a local receiver on 127.0.0.1, scan, try on a throwaway branch, report, undo, doctor, the wizard), the TypeScript rewrite on TypeScript's own compiler and the lexer-guarded Swift rewrite, the TypeScript SDK and its proof on a sample app (93 tests in sdk/cli, 174 in sdk/typescript).

## 2026-11-11 08:29:04 EST — scribe `40a9c0a1a21dc4eed772643660772d1989c9cb6e` (merge of agent/claude/notes-gate-2000: green `7c67968e3`)
Fix (#2000): the release-notes check reads which screens and Settings rows a build holds from the commit it is compiled from (scripts/scribe-mirror/place-links.json at the head the gate is given), not from the build's tag, which the installer makes only after every device. Build 315's gate (2026-11-11 07:52) asked the lookup about an untagged build, which read build 314 and withheld five true lines (the Mode choice, the Mint Screenshots switch, a Try step, two stories) from TestFlight, the Instant copy and the release notes. Replayed on 315's notes with the real lookup: 5 false before, 0 after; test_build_notes.py 47 of 47, scripts/whats-new 96 of 96. Red 7a81c0f3e.

## 2026-11-11 08:18:24 EST — scribe `fcde696cf48205c1a473b27b8a647c231ac7982a` (merge of agent/claude/chain-frames-2135: greens `d37f27cff`, `e64f4035b`, `f4d14d256`, `3a7fdacb5`)
Feature (#2195): painted frames run on the frames program, not yet on devnet. One module in the one program (tags 48 to 53, declared once, so interface.json, the IDL, the spec's tables, the wallet's embed and the Node client come from the declarations): mint_painted (the frame's owner mints a picture over its owners' leaves, with a bond and a window), buy_copy (after the window, at the money module's price list, signed and paid by the buyer), claim (an owner proves their leaf with an RFC 9162 inclusion proof and takes their share less what they took), void_painted (the resolver, inside the window), set_paint_rules and return_bond; the payout rule (ADR 0148 decision 12) is asserted after every instruction that moves lamports. Tests: 139 Rust tests on the M5 (painted frames' 38, 24 of them on chain named for the issue's four criteria), Node 42 + 54 + 26, the whole swift-wallet package (134, 120 and 75), which rebuilds painted frames' 16 pinned transactions byte for byte. Program 178,608 bytes; mint_painted 9,352 compute units, buy_copy 6,904, claim 1,948 to 3,733. Changelog d0223b0e0.

## 2026-11-11 07:45:47 EST — scribe `46c52a0ed20b5d67100101cde54d6bfc7c2c2745` (merge of agent/claude/sweep-links-2099: green `b2645f8e8`)
Fix (#2099): scribe sweep no longer calls a line unanswered once it was linked into a thread (link.sent's segments) or a status or reply was posted on it (reply.sent's segment), read from the records the mirror already writes in a recording's events.jsonl. For the listener's sweep (--recording) a thread that holds a status or reply is an acknowledgement, answered or not; the day's sweep still asks for an answer or a hand-off. An ask he dictated into another session or app (route evidence) prints as ELSEWHERE, not GAP. Measured on Recording 410 with --from 0 and Haiku: 855 of 1,141 lines open and 7 GAP before; 740 open, 3 GAP and 3 ELSEWHERE after. Not covered: lines the app links itself (#2245), voice commands to the app (#2246).

## 2026-11-11 07:06:23 EST — scribe `b5d11802b151f2035eda47bbd0f31e2ffb921310` (merge of agent/claude/voice-cmd-2131: green `e0187c1b0`)
Fix (#2131): "Open the purpose screen." opens on the phone at once. A sentence that is an open verb and a screen's name runs its command in the reducer turn that hears the line, with no model and no "Scribe" (VoiceOpenRequests in the voice-actions package); the names are declared once on the place (ScribeAppPlace.spokenNames), and "Open recording." closes the screen over the live recording. Measured before on his iPhone, build 313 (Recording 409): the line on the phone 0.92 s after his last word, the on-device model's "No command" at 1.69 s, Purpose open at 18.1 s by the Mac listener (9.0 s for "Open recording."). Tests on the M5: the package 114 + 5 + 5, the app's voice suites 168 + 5 + 4. Not measured: the after on his phone.

## 2026-11-11 06:41:37 EST — scribe `16a400fa46fdda7c583e86c559e210bf68a43c4e` (merge of agent/claude/chain-frames-2135: green `1049d6e24`)
Feature (#2135, with #2136's money module): the frames program on Solana devnet (FramPHKAwmfEyRGSkmda6MRhWfCeNTvukfSBLeg3ji8Z) is upgraded to the build that carries the money module (tags 32, 37, 38, 40): slot 521087216, one try, 148,592 bytes read back from the chain equal to the build; cost 0.22309144 SOL of devnet money. Proven on it: every base instruction again (the checker passes 5 of 5 lines) and one real life of the module on a real screen frame: the market opened by the owner's signature, two copies bought by their buyers' signatures at one cent, the first holder credited. chain/frames/deployments.json keeps a proof for each deployed build and the spec's section 12 is generated from all of them; mint-e2e.mjs funds its buyers the rent and the deposit; rpc.mjs keeps a busy node busy when its last answer is late. Node tests 33 of 33; changelog 0c90d0048. Not done: a real phone's assertion on chain, a withdrawal, more than two copies.

## 2026-11-11 06:03:12 EST — scribe `57b4574225263994f471d687ac52fd28b70e0b93` (merge of agent/claude/game-ui-2141: green `fc113eb0c`)
Feature (#2141, the UI queue's entry for #2136): the Sign Every Broadcast Frame switch in the broadcast button's long press: a toggle after Save Screen Recording to Photos that keeps the menu open; Recording.Action.broadcastFrameSigningToggled writes the preference (no default changes); turned off with a chain open, the chain ends at once. Design round 2: 9.0, the lowest line (6 screenshots of the real menu on a simulator).

## 2026-11-11 05:41:35 EST — scribe `a2aaf6a405f16537ddaf010bc8b19a0ddf57570c` (merge of agent/claude/game-ui-2141: green `16ab4d92f`)
Feature (#2141, the UI queue's entry for #2136): the Mint Screenshots row in Settings: one switch on Settings > Recording on iPhone and iPad for the setting as stored (no default changes), with a plain line saying which screenshots get a proof file and what the proof says; Settings search finds it; the place table gains setting:mintsScreenshots; a picture test for the Cut-Off Recordings row. Design round 1: 9.0, the lowest line (4 pictures of the running code).

## 2026-11-11 05:14:22 EST — scribe `95483ca77d217d715b006b9ca6dd190496aad11e` (merge of agent/claude/ink-core-2194: docs `5af961d31`)
Docs (#2194): a correction and the lane's progress entry. The door's comments, the plan and the change log said the old minter's pass took the mirror's memory from 231 MB to 778 MB; the readings were right and the cause was not: with the cheap pass installed the mirror stood at 634 and 802 MB ten and eleven minutes after its start, so the mirror grows by itself (#2234). Measured of the pass itself: 100.5 MB of lists and 4.4 s before, about 2 MB and 0.8 s after (first pass by itself 05:10:21: nothing new in 267 recordings). PROGRESS.md has the lane's entry: ink is whole below its screens. No code changed.

## 2026-11-11 05:03:08 EST — scribe `a4024642e2d21542e9cbe1f8c8f70537dfd71c0d` (merge of agent/claude/game-ui-2141: green `f36915655`)
Feature (#2141): the mode's row in Settings: a Mode picker on Settings > Account and Device (and the Mac's General tab) whose choices are AppMode's cases; it writes the setting, the root follows it, so a choice switches the app and closes Settings; Settings search finds it; the place table gains setting:appMode. With it, a test that every call that can be spoken is an action an agent can send by name. Design round 1: 9.0, the lowest line (4 pictures of the running code).

## 2026-11-11 04:59:38 EST — scribe `f1780b9b9a38fd0fa640b62b8a65da11df8ccc6f` (merge of agent/claude/ink-core-2194: green `31c481f21`)
Fix (#2194): a pass of the mirror's minter is cheap, and a start of the mirror is no reason for one: mint --all opens a recording's lists only when they were written after its row was last minted (the row's own time says what was counted), leaves a recording still arriving when the minter sends its quiet period, and never opens the transcript of a recording with no frame that mints; the minter waits ten minutes after a start. Measured before, on the installed mirror: 100.5 MB of lists read each pass, memory 231 MB to 778 MB. Also ADR 0148's lines for it, plan amendment 4, a guard test that the app has ink's live value linked, and two wording fixes; 248 of 248 ink tests; changelog 4de1db967. Installed in the mirror at 05:00.

## 2026-11-11 04:45:42 EST — scribe `3ba8327c11f5b9554e33ca4b00fa4b9762c56b1c` (merge of agent/claude/ink-live-2194: greens `1331b5d2a`, `9b5a0721e`, `2a7c1a565`)
Feature (#2194): ink's live rows: InkLive inside Packages/swift-ink (the three rows as entity models held to instant.schema.ts by a drift test; InkClient.instant: three bounded live reads split by change rate, register and buy as one upsert each kept once and never waiting for the server, mint refusing because under ink/0 the Mac counts) and three small edits of glue in the hub (ScribeInkInstant.swift, the attribute catalog, the root manifest). On the joined tree on the M5: the package 49, 64, 69 and 12 tests; swift build --target ScribeSharedSupport; InstantFreeModulesTests 3 of 3; InkLive compiles for the iOS simulator and watchOS 10; changelog 84ed3c0b4. No view yet: nothing of ink shows in a build.

## 2026-11-11 04:08:01 EST — scribe `311cda3e2d01d3fdd814ef9e5c56e24c7b5fc09b` (merge of agent/claude/ink-core-2194: greens `b4250493c`, `791b8da0a`, `d00e5e315`)
Feature (#2194): ink's reducers, who counts, and the Mac mints by itself: InkFeature (InkHome, InkCanvas, PaintedFrames as TCA reducers, each declared once; no view; 64 tests), InkClient.counter (a screen offers Mint only where the device can count; under ink/0 the Mac's door counts and the ink comes with the feed), and the mirror's minter (ten quiet minutes after a recording ends, the mirror asks its own door for a recount through the function scribe ink mint --all reaches; counts only; 238 of 238 ink tests); changelog ef9167f11. The minter is in the source, not installed by this landing.

## 2026-11-11 01:42:57 EST — scribe `cf994cfd3d2bb1079ea44cfff46887fc0bacf590` (merge of agent/claude/ink-core-2194: green `6c371d334`)
Feature (#2194): InkClient, the app's door to its ink rows, as a dependency: InkFeed (rows only, nothing worked out), feed, mint, register and buy, an in-memory value and a made-up preview; it imports no Instant and no Scribe module (80 tests on the build Mac).

## 2026-11-11 03:47:57 EST — scribe `0aa033d755e45153e3cff6f8ad5a84acc03812b6` (merge of agent/claude/game-ui-2141: green `b73be3ffc`)
Feature (#2141): the app's mode in the app: it opens as Scribe or as Just Answers and keeps the choice (the setting appMode); one switch in both modes (the drawer's first row, a button at the top of Just Answers); each mode is a place whose link comes from its case's name (scribe-shared://mode/just-answers, scribe-shared://mode/scribe); Just Answers shows the live deck 409 over Scribe, which keeps running under it; a switch closes the sheets in front (ADR 0149). Design round 8: 9.0, the lowest line (15 pictures of the running code). Not measured on a device yet.

## 2026-11-11 03:39:07 EST — scribe `a31a98c07ba04cfc704e93988526bed2b53b2479`
Feature (#2140): the game's teller in the mirror checks a guest's signed swipe against devnet (the frames/1 message's signature, the channel's count and lamports at the deck's rate, the signer's deposit) and writes covered with the card's split, or refused with why, in one admin transaction; main 4ed518f79.

## 2026-11-11 01:03:05 EST — scribe `11553c68ad4eb19aca9cbeb68d5e0f7540f54f7e`
Feature (#2194): ink works from the terminal: InkCore (ink's rules as pure Swift: a frame's bit under a published rule, the mint as a recount, a painted frame's cost in zeros and ones, editions, the split, owners' leaves, the payout rule; 67 tests on the build Mac) and scribe ink mint | balance | paint | list | show | buy through the mirror as his account (217 of 217); installed 01:07 and run in production under rule ink/0 (frames already recorded, not signed; play money): 124 recordings gave 33,904 frames, three frames painted and shown to him; changelog 05b430fc6.

## 2026-11-11 00:19:10 EST — scribe `d3b7fb37d6cc744c5165b06f4a9e20c7cedc0af6`
Feature (#2194): ink is bits (ADR 0148): a frame gives a zero or a one by a published question, a painted frame costs the bits its canonical bytes spell, only a recording's counts are ever kept or shown; one vectors file every implementation reads, the mirror's copy of the rules (155 of 155) and the picture code (16 of 16); nothing wired or installed by it.

## 2026-11-11 01:22:25 EST — scribe `3a66ad67aa672d6e3cae6de42def342a260b5d78`
Merge (#2142): a swipe's game field is never named like a word the chain reads, nor named twice (the #2163 review's finding 6): SwipeMessage.FixedWord, which the body and the reader are written from; a reserved or repeated field name is refused when the message is made and does not read back as a swipe; the golden swipe message is unchanged; ADR 0113 amendment K point 3; on the tree joined with main 599a2a548 329 tests in swift-wallet pass on the M5; the app's own package was not run; an iPhone, energy and mainnet are not measured.

## 2026-11-11 01:17:16 EST — scribe `58e9bcb883aeb3a7d71eb5c6dce9485b01869786`
Merge (#2142): docs only: the wallet's quote and capped program call run on devnet (ADR 0113 amendment K point 12, the wallet's README): --quote said fee 10,000 and takes 1,757,520 lamports in 0.44 s and moved nothing, the capped call took exactly that and returned final in 1.28 s, a repeat was refused unsigned by the node's simulation; devnet coins only; evidence ~/Sync/audit/wallet-sign-2142/devnet2.

## 2026-11-11 01:11:15 EST — scribe `c9fc6ea8d71069b0be38ba3ef504b499fcf81c46`
Merge (#2142): a program call is one signed transaction and says what it takes before the key signs (the #2163 review's finding 5): WalletEngine.call journals the signed bytes under ProgramCall.id before broadcast and a retry sends them again, across launches; the node simulates first (wouldFail), the quote (fee, lamports out of the payer) comes with quoteCall and is capped by maximumLamportsOut; a spoken line calls no program; the call waits for the node five seconds at most; scribe wallet call prints fee and takes, --quote, --max-lamports; ADR 0113 amendment K point 12; on the tree joined with main 11553c68a 326 tests in swift-wallet, 57 in swift-screen-mint and the app package's LiveValuesAreLinkedTests pass; not yet run against devnet; an iPhone, energy and mainnet are not measured.

## 2026-11-11 01:07:22 EST — scribe `b386ca8d544e20004d8c41ad68a5bb8c95507bae` (merge of agent/claude/game-ui-2141-land: green `cc0c45de4`)
Feature (#2141): the swipe deck and Just Answers, drawn, on main: one deck of cards for the game and for catch-up (SwipeDeck over SwipeDeckCore: a stack, a card that follows the finger, a label for its lean, a spring back or a flight off, buttons, keys and VoiceOver for every call), the game's questions on it over GameDeck (the reveal in its own place above the next card, where each card's words were said), AppMode in the settings with its catalog entry. Design round 4: 9.0 on both screens (66 pictures of the running code). Nothing in the app shows it yet; the mode's switch lands next.

## 2026-11-11 00:50:28 EST — scribe `5d5730c968988af8535bb5fc99ed671b8c0673bd`
Merge (#2142): a program description that arrives as a row is checked before use, and only the built-in one is signed from (the #2163 review's finding 2): WalletCore.PublishedProgramDescription reads a programDescriptions row only when it is whole (its text hashes to its pin and describes the program its key names) and calls it builtIn only when it describes exactly what this build describes for that network; builtIn() throws for any other; ADR 0113 amendment K point 11; on the tree joined with main eae11c046 315 tests in swift-wallet pass on the M5; no Swift reads the entity yet; what an unbundled contract must prove is asked of him through the lead; an iPhone, energy and mainnet are not measured.

## 2026-11-11 00:45:38 EST — scribe `eae11c04690e162e34a9c6c369d987d1dcb70f52` (merge of agent/claude/game-core-2140: green `18884993d`; ink's files from agent/claude/ink-core-2194 at `c12e8d3f5`)
Feature (#2140, #2194): the ink module in the schema (inkMints, paintedFrames, paintedFrameCopies, two links; ADR 0148) and a rule fix: a swipe links only the card it names (its owner could point a counted swipe at another card and read that card's reveal; shown on bd40c50a). Pushed to production 2026-11-11 00:44 by evolve.sh with the standing approval: 96 additive steps, drift 0; ink-matrix 115 of 115 and game-matrix 46 of 46 on bd40c50a first; schema tests 613 of 613. No library change.

## 2026-11-11 00:41:10 EST — scribe `d0ae469fca1f0b6761a6f12b71add6018e35109e`
Merge (#2142): only the terminal signs a frames message for a program id the wallet's table does not list (the #2163 review's finding 1): a signed frame or swipe names its program and no network, so WalletEngine.signMessage refuses, under the signed broadcast, a swipe and a tap, a program that is the frames program on no network of FramesProgram.deployments (MessageSigningError.programNotListed); FramesProgram.network(of:); SolanaPublicKey.framesProgram written by scripts/wallet/embed-frames-idl from the table; ADR 0113 amendment K points 3 and 9; 307 tests in swift-wallet and 57 in swift-screen-mint pass on the M5; the app's own package was not run; an iPhone, energy and mainnet are not measured. Its change-log entry landed as 71d99324b.

## 2026-11-11 00:32:12 EST — scribe `bdb835444a241cf3eb5baf0d7856d4d085d15632`
Merge (#2142): no authority signs what opens like a frames program message unless it is exactly one naming the signing key (the #2163 review's finding 4): WalletEngine.signMessage reads text whose first bytes are scribe-frames/ as the typed message before the authority's own check, so the terminal and a tap no longer sign a swipe or a frame written by hand for another key; MessageSigningError.notExactlyAFramesMessage; ADR 0113 amendment K point 3; on the tree joined with main 09f264510 304 tests in swift-wallet and 57 in swift-screen-mint pass on the M5; a swipe's count and price stay the game's ledger; an iPhone, energy and mainnet are not measured.

## 2026-11-11 00:22:20 EST — scribe `ddc509a55845940947745297adc10d9ba13c6aa7`
Merge (#2142): the wallet knows the frames program's money module (scripts/wallet/embed-frames-idl run again: open_market, buy_screen_copy, credit_holders, set_mint_rules, accounts Schedule and Market; ProgramDescription.instruction gains remaining:, the accounts after the declared ones), FramesProgramTests rebuild all 27 golden transactions of v1.json and mint-v1.json and hold each of the 19 instructions by discriminator; ADR 0113 amendment K point 10 records the wallet's devnet round trip of 2026-11-11 (sign, register_frame_signed, the frame account read back); on the tree joined with main d3b7fb37d 301 tests in swift-wallet pass on the M5; an iPhone, energy and mainnet are not measured.

## 2026-11-11 00:17:10 EST — scribe `af080c5e146b4fb249187e9a790d9891abb5a8db` and `27e82bac1914f9bb9a3da484267b2241b56aa678` (merges of agent/claude/game-core-2140: red `a1011066b`, green `d8525d4f0`; docs `8764d18bf`)
Fix (#2140): a deck added again never rewrites a card's split (a dry run on production's deck 409 planned 56 counted splits back to zero; nothing was written); deck 409 then got the devnet rate (lamportsPerCent 120351 from chain/frames/deployments.json) at 00:23, its splits intact. Docs: the game's reads on deck 409, measured (audits/2026-11-10-game-core-2140.md, docs/PERFORMANCE.md). No library change.

## 2026-11-11 00:12:50 EST — scribe `c6f8c5df8bba0f727fa0a6cc025373d4fff42e3d`
Feature (#2135): the frame-ownership program is on Solana devnet (FramPHKAwmfEyRGSkmda6MRhWfCeNTvukfSBLeg3ji8Z, slot 520990564; the bytes on chain read back equal to the build) and proven there: a real screen frame registered by hash only under a salted name from its owner's offline signature, a stand-in device's assertion, a second key's agreement paying one US cent, collect, deposit, three signed swipes settled, a withdrawal requested, the treasury paid out; every signature in chain/frames/deployments.json, from which the spec's section 12 is generated; the client waits out a busy public node (HTTP 429), bounded.

## 2026-11-10 23:32:47 EST — scribe `efb6c0c7620e28a625c5560c9c247480822fb4f5`
Fix (#2135): the frames program after its adversarial review: a withdrawal request lapses, a swipe signs lamports so settling reads no rate, the withdrawal delay has a ceiling, the treasury holds settled stakes apart from what it pays out, only a device-asserted frame can be agreed with, and the scripts refuse mainnet by its genesis hash; each with its failing test first; 67 of 67 Rust tests and 16 of 16 Node tests.

## 2026-11-10 23:01:37 EST — scribe `f31219be3d9b8d48df8aeb1c49d8d41604feb8de`
Feature (#2135): the frame-ownership program for Solana, green: a frame's hash signed by the wallet's key is owned by its first signer (by transaction signature, or by an offline message checked through the Ed25519 precompile), a registered P-256 device key can assert the same message, and whoever agrees later pays a share that starts at one US cent; instructions, accounts, events and errors declared once, with the interface, IDL, spec tables, Node client and test harness derived; 64 of 64 tests against the built program in LiteSVM and 15 pinned transactions equal to the SDK's.

## 2026-11-11 00:09:55 EST — scribe `79641dff7b763218b24ed8f3e32ca56ab401d03a` (merge of agent/claude/game-core-2140: red `c8a9f43a6`, green `0b54649ca`)
Feature (#2140): a swipe signs lamports (chain-frames' message of 23:33): SwipePrice, the signature's and the ledger's running lamports, the deck's rate; gameSwipes.lamports and gameDecks.lamportsPerCent pushed to production 2026-11-11 00:08 by evolve.sh with the standing approval (2 additive attributes and the game's rules, drift 0; game-matrix 45 of 45 on bd40c50a first); and the live SwipeSigner: the built-in wallet signs the frames program's own message (equal to its committed vector byte for byte) through the device's ledger. Package 65 tests, hub 10 tests on the M5. No library change.

## 2026-11-11 00:05:56 EST — scribe `515c985d64c488de6be4fa36595f1a4bded28a07`
Merge (#2142): scribe wallet call and account use the frames program's own description when no file is given (call: --program optional, the built-in WalletCore.FramesProgram at its id on the network, --address for a local validator, a network with no id refused; account: a frames account read by the kind its first byte names; held through the command line to the program lane's golden register_frame instruction); on the tree joined with main 3749ebeac 299 tests in swift-wallet and 57 in swift-screen-mint pass on the old mini; a call against a validator or devnet is not measured.

## 2026-11-10 23:55:50 EST — scribe `18b84d27f09c15a0f7abf0bc97764aaa7d47b9d5` and `996334da659625e8643e2f064d34605fbcfb2e37` (merges of agent/claude/game-core-2140: reds `a0bbd3761` `9ea0baa64`, greens `bc476a0bc` `88a85abc9`)
Feature (#2140): the game's teller in the mirror: a swipe made in the app moves its card's split. One live window of the newest 12 swipes on the house's cards; the cards of one window answer are read in one request and their moved splits written in one transaction (twelve reads at the mirror's start met Instant's rate limit at 23:52, found in the installed mirror's log and fixed). Installed in the mirror at 23:55 with its own flags. node --test: 8 of 8, with the door and the main loop 22 of 22. No library change.

## 2026-11-10 23:54:13 EST — scribe `0d363271aca74e4161e1bf6d29de1eadb13cbf3d`
Merge (#2142): the frames program is built into the wallet from its own description (WalletCore.FramesProgram, generated from the program lane's IDL and deployments files; each of its 15 golden transactions is rebuilt byte for byte; one program id per network), and a swipe signs lamports (SwipeMessage, 240 fixed bytes, equal to the program's own vector); on main 0d363271a 295 tests in swift-wallet and 57 in swift-screen-mint pass on the M5; a devnet transaction, an iPhone and energy are not measured.

## 2026-11-10 23:44:14 EST — scribe `c849814d26fe13f9c0f210f705bfe5179b031489` (merge of agent/claude/game-core-2140 at `282e1de68`: reds `4ed5834f7` `5fb524b2e` `ef014d7d0` `078f6a3ee`, greens `229603215` `ee7e35ea0` `7409b023f` `31ad8fa90`; earlier part landed in `c3b9b9c87`)
Feature (#2140): the game of life is live over Instant. GameOfLifeLive (in Packages/swift-game-of-life): the four rows as entity models, a deck read as five reads split by change rate (deck, cards, own swipes once, a live window of the newest 24, the one reveal), a swipe kept offline as one upsert with its card link; GameClient.liveValue at the composition root and the rows in the attribute catalog; SwipeLedger and the ledger-backed signer (one swipe is one count and one price); GameDeck re-attaches a held signature and its reveal says what each call proved. Measured on the M5 and the mini: 8 live tests on the library's real local store, 15 deck, 37 core, 3 signer, GameRowsSchemaTests 2 of 2, the four manifest and query guards 13 of 13. No library change.

## 2026-11-10 23:33:53 EST — scribe `2a7d6da6482d7147ef466542956a41884273efd2`
Merge (#2142): the minted screens' signer is the built-in wallet (MintWalletSigner.wallet(_:program:) in a new target ScreenMintWallet of swift-screen-mint; the app's live value, no longer none): the owner is the wallet's Solana account, and a frame's bytes are parsed before they are signed under the frame signing mode; 50 package tests and the app's LiveValuesAreLinkedTests pass on the M5 mini; the Keychain read per frame on an iPhone and energy are not measured.

## 2026-11-10 23:02:12 EST — scribe `a44f2d26eb97fcd0f8ba9041f6d8d5ee95b93cef` (merge of agent/claude/wallet-sign-2142 at `c8093c8f4`: reds `c59fa0c14` `86c0ce688` `c76ebfa94` `2ec4631ee` `096335d4f`, greens `f535a23f1` `88417d2d5` `f58ea75d5` `fadef2d3c` `fed9e4e6c`; changelog `c8093c8f4`)
Feature (#2142): the wallet signs messages and builds any Solana program's call: WalletClient.signMessage and signFrame (Solana off-chain messages only, the frame mode only a frame its key owns, the swipe authority only its player's swipe), SwipeMessage, a frame with no owner (64 zeros, nobody signs it), scribe wallet sign, verify, call and account (call on test networks only), and transactions compiled from an Anchor IDL equal to vectors Solana's own Rust crates made; the whole swift-wallet package 288 of 288 on the mini on the merged tree (2142-merged).

## 2026-11-10 22:25:49 EST — scribe `0466582b9edd6a7b907b41c148d617e0c0cb3496` (merge of agent/claude/game-core-2140 at `2de0e2108`: red `63735f34d`, green `2de0e2108`; changelog `9c5487104` landed in `20173494a`)
Feature (#2140): the other lanes' schema asks in one push, pushed to production 22:23:58 by evolve.sh with the standing approval, drift 0: gameSwipes.channel, programDescriptions (a program's IDL as a row), twelve optional mint fields on recordingAttachments and appAttestKeys; 71 additive steps, proved on bd40c50a first (43, 4 and 14 of their matrices).

## 2026-11-10 22:09:51 EST — scribe `0f2fd045287c84166fc0d9666142bf8f154e6615` (merge of agent/claude/game-core-2140 at `bb956c7cf`: red `5743e781e`, green `bb956c7cf`)
Fix (#2140): each run of scribe game is its own request (its wire carries when it was asked), so the mirror's once-per-request guard no longer swallows a rerun.

## 2026-11-10 22:07:59 EST — scribe `9e97a13b43da87eeddaadd5dbf9e5b7e0da12562` (merge of agent/claude/game-core-2140 at `d5d839244`: red `605615ef3`, green `d5d839244`)
Fix (#2140): scribe game copies or compares an attribute Instant reads back as null as absent, so reason cards are no longer refused.

## 2026-11-10 22:04:54 EST — scribe `0f42f1749c11279990a82201bf963eec87a82228` (merge of agent/claude/game-core-2140 at `d88b70bae`: red `c83700067`, green `d88b70bae`)
Fix (#2140): scribe game prints what it did line by line, and a dry run says nothing was written.

## 2026-11-10 22:02:11 EST — scribe `014f8049c2f54e82758b79e0883cb7bdcba00347` (merge of agent/claude/game-core-2140 at `3eafc532a`: red `d580d718e`, green `3efa9d134`, changelog `3eafc532a`)
Feature (#2140): scribe game add, answers, answer, list, show and tally through the mirror as his account; the mirror's install stages the schema files its commands import, derived from the imports.

## 2026-11-10 21:50:32 EST — scribe `bb8c9e27bb0ff7f8d82efe9c88acfdc02645f32f` (merge of agent/claude/game-core-2140 at `67344cfdf`: red `ccbc504df`, green `6f0674362`; red `8927d4f2e`, green `1c86ee010`; changelog `67344cfdf`)
Feature (#2140): GameDeck deals one swipe per card (state.dealt), and his account opens a deck (gameDecks' rules from the schema's one declaration of his account), pushed to production 21:50:01, drift 0.

## 2026-11-10 21:39:52 EST — scribe `6ab9919b855ca6d2224b1cbba58cd9ddb7c2bf52` (merge of agent/claude/game-core-2140 at `555424d65`: red `9cca43f2d`, green `426d9fe2b`; red `784764b59`, green `c4d75594c`; changelog `555424d65`)
Feature (#2140): GameDeck in the cards' shape, a guest's swipe signing its price (stake or penalty), and a signed swipe's running totals and a deck's three prices in Instant, pushed to production 21:38:43, drift 0.

## 2026-11-10 21:31:03 EST — scribe `7d910a83bcc96cb572a807a017a2d5fcd55326e7` (merge of agent/claude/game-core-2140 at `9cd0e3018`: red `9cf31ea83`, green `0845765b4`; red `e4d04c47a`, green `e9bb7c18d`)
Feature (#2140): the game of life's client (GameClient, SwipeSigner) and GameDeck reducer (@Declared, 41 tests), and the game module in Instant (gameDecks, gameCards, gameSwipes, gameReveals; the house is the card's owner read through a link) pushed to production 21:29:52 by evolve.sh with the standing approval, drift 0; game-matrix 40 of 40 on bd40c50a.

## 2026-11-10 20:55:00 EST — scribe `c755ecca8158678142eddeb7b036adfdc7cb3554` (merge of agent/claude/game-core-2140 at `2f156d7bc`: red `7cb312b30`, green `9765d5950`)
Feature (#2140): GameOfLifeCore, the game of life (#2130) as types and its rules as pure functions: a call is yes/no or human/AI, the top half of a card is what others think and the bottom half mine, a swipe id derived from player, card and slot whose 16 bytes the chain carries, only free or verified swipes counted, nothing revealed before the player's own swipe counts. 26 tests on the Mac mini.

## 2026-11-10 20:54:39 EST — scribe `b48029643db943b3532b940c103a553a7ab72368` (merge of agent/claude/game-ui-2141 at `c61b6cded`: red `e82ab88f4`, green `61c013e63`)
Feature (#2141): the swipe deck's rules, a new standalone package (Packages/swift-swipe-deck, SwipeDeckCore): the quadrant a swipe starts in, the lean, the call with a flick's momentum and a dead band at the diagonals, the rubber band, the tilt and the exit. 35 of 35 tests on the mini. Not yet linked by the app.

## 2026-11-10 02:55:19 EST — scribe `fb54544ec8c8a4908a4474ced519eeef119e3e8a`
Docs (#2060): build 313's Try line within 30 words, so the notes check passes.

## 2026-11-10 02:54:54 EST — scribe `9bad7aa5a4e25c336d332ed84d9c396d02f9913d`
Cut (#2060): Scribe 0.1 (313) from main after the timers sync: CURRENT_PROJECT_VERSION 312 to 313 and build 313's plain block (the same timers on every device, each device's earlier timers brought in once).

## 2026-11-10 02:52:04 EST — scribe `2285c1359d144b56b7cc864fb8ea9aa2f9b58ae2`
Fix (#2060): a device's first launch on the timers' rows does not reconcile the empty list read before its old timers came in.

## 2026-11-10 02:27:26 EST — scribe `00c9a21bf6d1a4d4f1854ebc7aad6528f0831098`
Feature (#2060): timers and stopwatches on every device: the account's timeTimers rows (ScribeTimersInstantKey), a change writing only its own fields (InstantTimer.mutations), nothing reconciled before the rows first answer, the old timers.json brought in once.

## 2026-11-10 01:10:19 EST — scribe `58925e0bf15af73a810bdd0796b248c256facf81`
Cut (#2060): Scribe 0.1 (312) from main after #2060's landing: CURRENT_PROJECT_VERSION 311 to 312 and build 312's plain block (the timers bar off the top bar, the Live Activity's small time with hours, a time of day after "for", a cancelled timer no twin).

## 2026-11-10 01:07:20 EST — scribe `584ead57b30b4bb764e8e6923650892890c0db88`
Fix (#2060, #2113, #2114): the timers bar never covers a screen's top bar (under the music and the chapter on the live recording screen, under the toolbar elsewhere, its name and time whole); the timers' Live Activity keeps its hours in its compact and minimal places (the Mac's menu bar); "timer for 9.03 pm" starts a timer until then; a cancelled timer is no twin. Design round 3 passed at 9.0.

## 2026-11-09 03:22:45 EST — scribe `e882a9a69465ac3d27cfdd268a9936b05fd7b195` (merge of agent/claude/cut-310-2029 at `0e2820a05`)
Release (#2029): cut Scribe 0.1 (310) from main e06fd923a: build 309 plus #2029's film and song Live Activity (#2077's longest-then-oldest rule) and #2092's stale-take launch guard and the Watch's Offline row; What's New 310 written from its commits and checked by hand. Read back: iPhone 03:43:03 (20 min 18 s), iPad 03:43:04, Watch 03:52:51, Mac 04:01:50; TestFlight distributed 03:50:14; GitHub release held, tag local.

## 2026-11-09 02:54:00 EST — scribe `e06fd923adfae5602ed53da7583ad79e5ec48178`
Feature (#2029, #2077): a Live Activity for each recognized film or song, made from its now-playing card: several at once beside the recording's, the system drawing the time and bar (told only what drawing cannot follow), a film as its title and year with its poster tall, a tap opening what its card opens; of two catalog items heard together the longest, then oldest, shows (#2077). Design rounds 1-5 (lowest line 9.0); tests, iOS and watchOS (the Watch app) compiles passed; also fixes main's stale place table (#2060). Known: the simulator's expanded island draws nothing for a still film or a no-length song (#2095).

## 2026-11-08 23:39:35 EST — scribe `9c6b230fe3b9cfecd731171238e03ea013d8836c` (merge of agent/claude/watch-recording-2092-clock at `f0c6b363c`: test `f0c6b363c`)
Test (#2092, criterion 2: the Watch's live clock shows the current recording's time): Recording 389's session as the launch guard leaves it (.stopping on the recording screen, the row's stamp cleared by another device, its audio never delivered) restores to the list with no microphone and no recording screen, so no clock shows the old recording's 2:41:31; Record then starts a new recording at 0. Test only. DeviceSessionRestoreTests 34 passed on the mini; a mutation (the screen step reopening the recording screen for a finished Stop) failed only the new test, on 2 assertions.

## 2026-11-08 21:00:22 EST — scribe `bf5f5945dcb5349da85be3d01570fa3c777e8447` (merge of agent/claude/watch-recording-2092 at `16c12c9a1`: red `ffafc790d`, green `aeef14212`, docs `537672f9f`)
Fix (#2092): a launch on the iPhone, iPad or Watch never starts the microphone on a take the app closed on 30 minutes or more before it (UnfinishedRecordingSweep.resumeWindow, decided once at the composition root before anything reads the session); its Stop is finished instead. Build 308's install relaunch made the Watch continue Recording 389 by itself, 50 hours after its cut-off (Recording 403 #23-31: "Is this a new recording?" ... "did I take over?"). The Watch also stops drawing Offline from a network path that cannot see its iPhone route (TN3135). Red on the mini (3 issues against the stub), green 30 tests, watchOS compile of ScribeSharedAppCore passed in 357 s; the Mac's launch path waits for his desktop hours.

## 2026-11-08 20:49:16 EST — scribe `f56663ec348a6ee7ca44eeeeaa3fb012bcd49973`
Feature (#2087): storage-cleanup skill: one command writes a manifest of regenerable build output, caches and merged worktrees, and --remove re-checks and deletes each row; tonight it took the laptop from 185.4 to 205.3 GiB free (54 rows, 31.89 GiB by du).

## 2026-11-08 19:44:07 EST — scribe `6c0ebcff39b9eaea819f9d03305b888402e6d3d0` (merge of agent/claude/cut-308 at `4353f234c`)
Fix (#2086): build 308's Watch compiles: #2011's install clock views and its Settings section are left out of watchOS, where their clock formats need watchOS 11 and the package's floor is 10 (red: a watchOS compile of ScribeWidgets failed on c93846ec2 in 166 s; green: passed in 21 s); 308 then read back on the iPhone, iPad, Watch and Mac.

## 2026-11-08 19:27:40 EST — scribe `c93846ec2638aedbf114ec753ca5be7ef1d1f5f9` (merge of agent/claude/cut-308 at `a85956911`)
Release (#2086): cut Scribe 0.1 (308) from main 7de2bf8de: build 307 plus #2011's Installed For stopwatch Live Activity, its switch on by default; What's New 308 written from its commits and checked by hand, naming the Live Activities not in it (#2060 round 7, #2029). Built from 6c0ebcff3: iPhone 19:57:16, iPad 19:57:42, Watch 19:58:38 (install watch), Mac 20:13:00; TestFlight distributed 20:29:26; release held (decision 04c5ece9), tag local.

## 2026-11-08 19:49:43 EST — scribe `518fed69d3d3ebb4af432c09d52766eb0d1c710d` (merge of agent/claude/stopwatch-timers-2060 at `169dcb19f`)
Feature (#2060): stopwatches and the next timers in the one timers Live Activity, folded to fit 160 points at his text size (design round 7 passed, 9.0); a lock-screen press redrawn from the tap's moment before the store writes, Pause/Resume one switch, no update animation (Recording 401 #8-9: "instant immediate feedback"); Time in the drawer ("Maybe call it time"); the bar's Stop and Lap, Start and X (Recording 400 #5); the stopwatch started last leads.

## 2026-11-08 19:05:39 EST — scribe `8691e2db5f9c3f091ac53495f6680c662210c0b9` (merge of agent/claude/stopwatch-2011 at `cb9f88870`; ADR number fixed in `7de2bf8de`)
Feature (#2011): Scribe's own stopwatch Live Activity of how long it has been installed: the system draws it to the hundredth in every presentation (Lock Screen, expanded, compact halves against the camera, minimal), Clock's colors and circles, the build and the days where Clock shows its lap, a switch declared once in the settings catalog (on by default, each device's own), relevance under the recording's and the timers'; the switch read through a dependency so the widgets link no SharedModels (#1817). Shipped on Michael's decision 281e5fa7 by the commander's order; round 5 scored 7; follow-ups #2085 (VoiceOver's hours after a change of the clocks) and #2049.

## 2026-11-08 16:15:08 EST — scribe `47bed2a99272a9fe254d9b6ef40641bdb6867e05`
Feature (#2060): stopwatches beside the timers, any number at once: a kind, laps and a Show in Recording switch; "stopwatch named laundry" and "remind me in 10 minutes to call mom" by voice; scribe timer through the toolbox's app.action from the timers panel's declared actions; one shared Live Activity (Recording 398 #548); the timeTimers schema pushed after the landing (drift 0).

## 2026-11-08 15:14:36 EST — scribe `b9ee682938896e44b088b3a7654f9f9ceed14a1c`
Feature (#2068): the scrubber redacts exactly what is private, proved by a strict synthetic benchmark (leaks and over-redactions of equal weight, precision and recall per medium, one label per entity, no time hidden, his landscape recording screen as frames tagged and untagged): live on the mini 84.1/98.3% to 100/100%; 40 of his real broadcast frames' median covered 45.3% to 9.0%, p50 303 ms a frame; the private stream at two frames a second; installed on the mini 96eb369a6 (the installer's import closure).

## 2026-11-08 14:21:00 EST — instant-data-swift `c50aaefd` (test), on v1.9.83 `8ccdde75` (release of merge `306cde58`)
Test (#2005, ADR 0015 L3): the 10k-row benchmark compares allocated bytes. Optimized on the Mac mini (2005-l3-bench-release2, three runs): counting 13.9-14.5 ms, 24,034 allocations, 6.5 MB; linking every child as rows 37.8 ms, 19,052 allocations, 13.8 MB; 10,000 rows into 100 sections 2.4-2.6 ms. Counting is 2.7x faster at half the bytes but allocates 26% more often (a small snapshot per counted child), so the allocation-count check failed and now compares bytes. v1.9.83 itself (release `8ccdde75`, tag pushed) carries L3 for Scribe #2005 slice 2.

## 2026-11-08 13:59:37 EST — instant-data-swift `306cde58e3d717c5f9b524042f66d0a5db8abfe7` (merge: red `e8657c69`, green `fe808434`, docs `e390a165`, changelog `12a7052e`)
Feature (#2005, ADR 0015 L3): rows count a relation's children and group into sections when a query is read, with nothing stored: `Relation.count(where:)` on a reverse relation or a forward many-link, `InstantFetchRequest(query, counting:)` (one to three counts), `query.counting(_:)` with `snapshot.count(_:)`, and `InstantFetchRequest(query).sectioned(by:)` into SQLiteData-shaped sections (a section's count is its group's). Counted on the device (Instant answers aggregates for admin queries only); a counted include goes on the wire without its nested bound, narrowed to what its counts read. Mac mini job 2005-l3-bench-release: green 18 tests in 4 suites pass; red's stubs fail 13 of the 15 new tests. Debug benchmark, 1,000 rows and 10,000 children: counting 46.5 ms and 232,803 allocations, linking every child 80.5 ms and 409,683; 10,000 rows into 100 sections 2.9 ms. Unblocks the recording rows' picture and thread counts (Scribe #2005 slice 2).

## 2026-11-08 13:57:38 EST — scribe `e6af4c0f6dd2eca3c20a0ea77a7837b47eede8eb`
Fix (#2056): the Watch's iPhone link comes from what WatchConnectivity's callbacks said; every other WCSession call runs on one serial queue bounded at 5 s and named when it holds (his Watch's list stopped running effects after calling WCSession on Swift's pool); what each side wants the other to have goes over at every session change and when the app comes to the front; landed as merge e548d7917.

## 2026-11-08 13:25:04 EST — scribe `d6b93023b0a540ed2cc2d4eed3b9cd9fd3d24d21`
Docs (#2067): the rule rewritten everywhere agents read it, his words on top: every post comes through at once, a delivery kind decides ding or quiet, his hold only on his own words; ADR 0141, ADR 0137 superseded in part, FEATURES item 8.

## 2026-11-08 13:07:48 EST — scribe `fdf292e1fb6348d0e259d6cfd1b49af5c8c3f7f7`
Fix (#2067): the mirror writes every agent post at once while he records, with a delivery derived from what it is (delivery.ts): a ding for an answer to something he asked or a question only he can answer, quiet=1 and a passive push for the rest; only his hold keeps posts, on his own words (--his-words). Measured on live Recording 398 after the install: written at once, delivery quiet, Instant write 383 ms.

## 2026-11-08 12:25:51 EST — scribe `cc07c912ab7b018a6d6aec182cc85a6d89f4d042` (merge: plan `00b19f1fc`, refactor `6a150eb32`, red `99b3f9c68`, green `67b1079ae`, docs `3a326a237`, changelog `71ea85ef1`)
Feature (#2058): the word animation is a setting, Fade its default on every device: LiveWordsTake's declaration moves to LiveWordsTakes (Foundation only, below SharedModels, re-exported; the Watch links an enum, no motion), ScribeSettings.wordAnimation in the settings catalog (old files and unknown takes read Fade), recordingList.wordAnimationChosen and Recording.State.liveWordsTake; the Settings row, its preview cards and the live row come from the UI lane (#1393). 75 tests in 10 suites on the mini.

## 2026-11-08 10:18:15 EST — scribe `3713372a9518878c3a031a4e3c289624954e52bb`
Fix (#1817): the Watch app 5.51 MB smaller: its widget links no SharedModels (6,073,616 -> 1,045,944 bytes; RecordingCaptureStatus and ScribeIdentity are leaf modules SharedModels re-exports, ScribeLaunchCaptureWait its own module), the screen stream's three modules leave the Watch (Xcode reads a dependency's platform condition on each edge alone), and an upload refused at the Watch step logs a finding on #1817.

## 2026-11-08 08:10:30 EST — scribe `a741ea167c07eed5f242765bf2aea79853052c1f`
Deploy (#2053): the Mac server runs 47139b1b3 (was 19e2da1bd), carrying only #2022's Mac learner; its labels read 2,331 -> 73 lineSpeakers rows a pass (170.2 -> 44.5 KB on the wire); audit 2022 section 7b; undo ~/Sync/audit/deploy-2053/undo.sh, rehearsed before the deploy.

## 2026-11-08 08:03:55 EST — instant-data-swift `e9426a0fab4dea3a79d45d47619c2658bfa071cb` (merge: test `3e759fcd`, changelog `80d89549`)
Test (#2037): with no network path, a dropped socket's next write publishes the cause, no network (the drop is stored as errored with its failure and, per upstream parity, not published; a write that adds an outbox row publishes it on the path as it is). Passes on v1.9.82 as released; no product change. It withdraws #2037's earlier note that with no network path the line never shows: during a recording it shows at the next write. Left: while nothing writes (a paused recording) the drop is not published until something else is.

## 2026-11-08 07:49:24 EST — scribe `2721c98ab82ee546e60bb51e800dd7529a962247` (merge: red `a2e3fcf0b`, green `a3691487c`, green `e83b74d34`, tests `b68be3893` `b50f5f939` `cdcb4673c` `0b4fb0357`, pin `fe3b60c50`, green `886498aa8` `c271453f5` `ca164f98a` `141734c32`, docs `8d1d8af29`, changelog `aa4b36943` `b63e9d991`, merges of main `35f573d30` `4a8dea44d`, audit)
Feature (#2037): the recording screen says why changes are not reaching Instant in one quiet line (a weak connection, no connection, Instant not answering, a rate limit with its time, a sign-in, a repair, other), that syncing resumes by itself and that nothing is lost, never a card; library v1.9.82's typed interruption pinned and mapped in one switch. Every cause two caption rows on an iPhone; design rounds 7, 8.5, 8.5, 9.0 by reviewers who did not build it. Tests: 56 in 10 suites on the merged tree (2037-app-merged2). Open, the next library slice: no network path at all shows nothing yet, and a dead server reads as weak (the 5 s open timeout).

## 2026-11-08 06:47:04 EST — scribe `ea51b5a69` (303's cut), landed by `9458b47a77881a0c8d78583cab07fd3930724f7d`; its changelog `3109b1b50`, landed by `79125793670691ee3171b98fe7fc6a586121032c`
Release (#2051): Scribe 0.1 (303) cut from main as it stood (46913c5ac; 302 was #2028's cut at c828aa048, so the number is 303), with #2010 (words as they're spoken: Reveal), #2043 landing A (his Record ends a canned take), #2035 (the devices encode no kept copy; the Mac does), #2036 (a saved line rewrites its row alone; pages), #1924 (a closed threads panel does no work), #1083 (Recording.State in slices and boxes), #2031 (interims that change a shown word counted) and #1999 (the place table), on instant-data-swift 1.9.81, after the drift gate passed before any device; the notes written from its commits and rewritten by hand (verify 12 supported, 2 unclear, the gate withheld nothing). One main-lane run over Wi-Fi: the Mac 06:09:57, the Watch 06:24:50 and the iPad 06:35:31 read 303; the iPhone was out of reach, so the install watch holds the kept 303 for it; the installer built the iPad's shared build last with the iPhone away and the Watch in reach (#2052). TestFlight 303 distributed 06:43:28 (the Watch 73.89 MB as Apple thins it); the GitHub release held on decision 04c5ece9.

## 2026-11-08 06:22:13 EST — scribe `87e1d4ec75ee157de69a58ec5bec025f63004c49`
Fix (#2022): the iPhone's voice learner follows only the lines he moved by hand (lineSpeakers where source == named; a pass reads only those) and the title numbers read the newest 50 recordings by start (both the live follow and its one-shot full-row read); the Mac's learner reads his hand moves alone too. Before, on build 300's drive: the learner's follow 428.7 KB an answer, 17.2% of the Instant text received, the titles 284-385.6 KB, about 880 KB of every reconnect's re-answer; throwaway app: 379.0 -> 11.7 KB and 320.9 -> 25.8 KB an answer (merge of df80148f3 and 5528e76a1).

## 2026-11-08 05:30:36 EST — scribe `46913c5acc8a57bc405f056602e9945f3740e6b7` (merge: tests `dd62e7c51`, `5b6f264c7` and `63ddf9046`, red `d4121f2ed`, green `5aa2c09c6`, red `a7c35161f`, green `479e9e804`, fix `64b3cdb9a`, main merged `ab3a801a0` and `97e50d9e8`, docs `0dad7b3c8`, `64102a280` and `f09228559`, changelog `cedbd49dc`)
Performance (#1083), landed but not measured: Recording.State in slices and boxes. TCA 1.26.1's @ObservableState copies the whole struct on every write through a tracked property, so the fields the recording's frequent actions write live in small observable slices behind copy-on-write boxes (six children boxed too), each reached through one accessor that notifies as the macro's does without copying the recording; every field keeps its name, type and access, and a box clones when another copy shares it. Release, the Mac mini: one copy of the live state 134 -> 39 retains (7,768 -> 1,544 bytes), each frequent action's own reducer 18/9/16/18/15 -> 0 whole copies (a tick, a level, an interim, the timeline query's answer, a final); the bench: copies an action 17-21 -> 17 (TCA's own), -20% an action. Landed without a device measurement by the coordinator's call (no build from a branch); the after is the first cut from main that carries it (docs/PERFORMANCE.md). TCA's per-send task list (x3.9 per send over 20,000 sends) is upstream's and not filed.

## 2026-11-08 04:20:43 EST — scribe `c806455c1bfc341a4a908785eb3abd2957a2a6b9` (merge: fix `528008db1`, changelog `488a97e28`)
Fix (#2035): the Watch app compiles again. 49594db17 left the audio keeper's write of its awaited-copies list outside the file's AVFoundation-and-not-watchOS guard, naming a format declared in a file the Watch does not build, so the Watch target, and every iPhone build that embeds it, failed to compile; the body now sits inside the same guard (the keeper runs only where its live environment is built). Verified by build.sh 2037-e2e2 (the iPhone Debug app with its Watch app for the simulator: BUILD SUCCEEDED).

## 2026-11-08 03:40:56 EST — scribe `a4d85d1446e0de2e4dd7f96aa8462acc273c12ac` (merge: red `1041f8a2c`, green `79f207d39`, green `bd40097df`, red `b39416f38`, green `552a8b8c1`, docs `77e055183`, changelog `4f6b9854c`, main merged in `c1b17e80b`)
Fix (#1924): a closed threads panel costs nothing during a recording. The live recording's last reducer called a mutating method on the threads after every action, which gave the threads' TCA state a new identity and woke every view that read the threads store (the closed inspector's list 317 updates in 50.7 s on the iPad, 338 in 47.6 s on the iPhone); it now reads first and writes only a change. The inspector builds its panel only while it shows and for one second after a close, so it slides away with its list as before (an iPad simulator probe: built only while shown, it slid away empty). Audit: audits/2026-11-07-threads-panel-1924.md.

## 2026-11-08 03:31:13 EST — scribe `a967e31964ae1b41bbb5c1ffae85019492a5f775` (merge: docs `f9ba672d3`, changelog `5ecb5fc89`)
Build machine (#1842, ADR 0104 amendment D, installed): the mini's new admission went in at 02:01:31 with the floor held at 25 GB until 02:37:29, because a build.sh waiter keeps its old 20 GiB gate until its job starts and the 15 GB floor rests near 21 GB free. First numbers: 10 of the 20 starts before the install cold by size; at the 15 GB floor 0 of 7, with 0 refused, 0 clears and 0 failed for space.

## 2026-11-08 02:16:00 EST — instant-data-swift `e5ee6ed1b689955bc756ff29c425e404f0d46728` (merge: plan `643e160c`, red `ba50e4ae`, green `02388736`, tests `74acc5ed` and `d71fd071`, changelog `0325ba8c`, skill `b6a12db7`, fix `91186166`, release `cba0cdc8`; tag v1.9.82)
Library (#2037): v1.9.82. InstantConnectionStatus.interruption says why changes are not reaching the server (no network, a weak network, the server not reachable, a rate limit with its retry time, a refused sign-in, a local repair, other), from the error and the network path as it is when the status is made; every cause keeps the queued changes. A rate limit (type rate-limited, status 400 over the socket, 429 over HTTP) keeps writes queued and queries registered and waits for the hint's retry time, where the 400 read as a refusal before. A failed reconnect attempt publishes its cause; a dropped socket still reads closed while the reconnect runs (upstream parity). Measured on the consuming app's drive of 2026-11-07: 28 drops, all with the path up on cellular, no rate limit.

## 2026-11-08 01:58:43 EST — scribe `ef72b7cb7d57917457750266939dd23aec7f90c4` (merge: red `f778b02b0`, green `da5e98d8a`, docs `02a46dfd2`, main merged `7c613d008`, red `5db1e2f26`, green `479e21798`, docs `095d7bb1c`, changelog `068478ce9`)
Build machine (#1842, ADR 0104 amendment D): the Mac mini's admission sizes a job from its slot's cache: warm (3 GB) only on about a whole SwiftPM build of its repository (Xcode derived data in .build does not count), else a cold build (26.7 GB for Scribe); a job that does not fit beside its slot's part-filled cache clears that cache, its own slot's only, and builds cold (the 07:08 lockout of 2026-11-07 is the first test); a job in the other slot reserves what it may still write; a repository whose jobs passed three times adding nothing to .build is known small (the stopwatch lane, pinned to the mini, would otherwise never fit beside the warm Scribe cache); the floor 15 GB and build.sh's gate 13 GiB under it.

## 2026-11-08 01:10:21 EST — scribe `f4aa74d70d6495f91a28b534f9cf09794c6f15ad` (merge of docs 3ce506d61 and its changelog 2423c3500)
Measurement (#2021): the app rebuilt with the TCA patch (finished child tasks leave a long-living effect's send list) keeps no finished tasks per line: on the same simulator and 449-line schedule, live task allocations stay flat (2,986 after all lines, against 16,526 without the patch), malloc 110.7 -> 98.7 MB. The fork for Scribe and the upstream PR wait on Michael.

## 2026-11-08 01:05:06 EST — scribe `8fd8be6fef92492b3fd6d1789d305cb29d686a4b` (merge: plan `41eefcec8` landed by `0807f5a9b`, red `63497b230`, fix `5968dfd33`, fix `061a774fd`, green `1dae1faa5`, docs `05b8d48d8`, changelog `dfd5f5ff6`)
Performance (#2036, P0): a spoken line costs about the same at 5,000 lines as at 100 on the recording screen. On his iPhone in the drive's take (Recording 393, build 300) the hitch time rose from about 2 to 4.5 ms a second past 1,000 lines; the phone's Time Profiler named four walks of every line per spoken line: each final's saved answer derived every line (its words come back under the ids the query derives), the screen built and compared the list of every row, the VoiceOver rotor read every row in the section's body, and TCA's notify check compared every row. Now the answer rewrites its line alone, the lazy stack walks pages of about 128 rows, the rotor reads only for VoiceOver, a card placed between the newest rows takes its line in place, and the window's fields are ordered so the check answers at once. Mac mini, -Onone: SwiftUI's work per spoken line 506.0 -> 80.6 M instructions at 5,000 lines, the reducer's 1,149.4 -> 283.7 M; the device number waits on the next canned take (#2009). Left: about 8 k instructions a row per answer (its comparison with the last answer, TCA's presentation copies).

## 2026-11-08 00:52:11 EST — scribe `9d0acb4f659e12bb5141d4b2049a5a105ad19133`
Feature (#2035): devices other than the Mac encode no kept AAC copy: a device lists the finished WAVs it awaits copies for, a Mac tool converts each with afconvert at the listed format and returns it with a SHA-256 receipt, and a WAV is removed only once its copy matches the receipt; a WAV past 4 GiB is read to its end.

## 2026-11-08 00:43:41 EST — scribe `94b68cc9c` (red), `be6cf278f` (green), landed by `abea4c005`, changelog `f3aedf3f2` landed by `f0f3624a7`
Feature (#2010 slice 4's model): LiveWordsOpenLine, the live screen's open segment as words that each know when they appeared: each text the segment shows is folded in with the moment it arrived by the Playground lab's rules (a correction takes the old word's place, the final settles the line, a paced take shows only the words due by a moment, the same text again changes nothing). Pure and take-agnostic, ahead of his pick for the live screen (plan amendment 66). Verified on the Mac mini: LiveWordsMotionTests 27 of 27. Michael, typed 2026-11-07 08:16: "The words kind of just flash into existing".

## 2026-11-08 00:40:54 EST — scribe `589504703d28ee93d57d29ce5a7c12b9340abf10` (merge: red `a3846f2d2`, green `0b7e87a6a`, hosting `a9caa487d`, fix `4b137c0b0`, docs `7b767b1df`, changelog `022fa197a`); foldkit main `7218c08bc` (red `59b9e56e2`, green `6bc9bd09b`, red `5719f8a48`, green `1d0d9befd`)
Feature (#2002): me.pisspoursoftware.xyz is each signed-in user's own page. Cloudflare Access (the issues site's app) lets a person in, the origin on the laptop checks the login again with the issues site's verifier and reads only that login's own folder (the SHA-256 of the email); his understanding profile, its count and history moved there from the performance page, whose /understanding now redirects; scripts/me/me_export.py writes the folders from the one profile, ~/Scribe/understanding-profile.md. Measured live: signed out 302 to Access, the origin refuses no login, a forged one and the email header alone, the #1547 sweep passes; signed in as him not measurable here.

## 2026-11-08 00:01:15 EST — scribe `6357be9410ee84c8ea7028792772481ef67f4337` (merge: plan `b85d66ab4`, red `e4994dfc2`, green `9ccf3c5fd`, docs `612996e4a`, installer red `0646becf9` and green `de1285a6d`, red `39ffca606` and green `5847704cd`, changelog) and `bc9c7765fbfd963e69d2dc98984fdd381f359aca` (red `4f7990790`, green `a047cee25`)
Feature (#1999): every card and catch-up that names a screen, a menu or a setting of the app carries its link (decision f4f0242a), from one table the app derives from its own types (ScribePlaceLinks: ScribeDeepLink.namedPlaces and ScribeSettingsSearch.rows, written to scripts/scribe-mirror/place-links.json by its test; decision 7e9e6e6f). The mirror links places where every answer is finalized (scribe reply, scribe checkin, each part of the catch-up card at his Stop) and reads the build on his phone from its tag, so a place it lacks gets no link and says which build brings it; statuses stay words (the app draws them as plain text). scribe place prints a place's links (--json found/inBuild/firstBuild for #2000, --each, --root). The installer now ships place-links.json; the mirror was installed from main. Measured: of the last 50 agent cards naming a place, 2 carried links before; 50 of 50 through the linker on build 301 (42 link and 8 say "arrives in build 300" on 299).

## 2026-11-07 23:34:57 EST — scribe `aeba6be1f70240f85893d2cadceb16e17422e532` (merge: plan `8c1a4c5fb`, the trace tools `22c110238`, room.py red `947a09769` and green `60855dae6`, the phone's count red `673f0b08b` and green `2499a2139`, docs `5949875dd`), changelog landed by `51e883a67`
Measurement and diagnostics (#2031): a canned take already gets live-like interims (8.1-8.7 a final line on the phone's ledger against his live 7.5-8.3; on the phone's engine they change a word 27% of the time against his 16-22%); what a clean canned file lacked is his room (61 dB of quiet against his car's 5.7), so room.py mixes his measured car or home into any canned file (then 9.5 words and 7.1 interims a line, his highway's 7.1); a Mac trace measures any file before the phone; every energy.ledger row now counts interims that change a word (volatileRevisions, wordsRevised).

## 2026-11-07 23:09:47 EST — scribe `075690b03b320dc2ac554e01eef57497c2e0c70d`
Feature (#2043): a canned take never holds Record: each take records from its own input (the microphone, or the launch canned file beside it, no process-wide swap), and his Record from the Action button, Siri and Shortcuts, widgets and links, or a bar tap ends a live canned take (StopTrigger newRecordingOverCannedAudio) and starts his recording on the microphone; autostart and agent takes stay canned; the bound, screen-awake hold, ledger, canned line and take guard follow the take. Landed in 3cfef7a97 with 86346b3c9 (the bar and menu Record beside a canned take wait for their design round).

## 2026-11-07 23:04:06 EST — scribe `55e00bc86` `ad7ae7108` (red), `56613fc30` (green), plan `9b2fa5d94` `1cb846be1`, landed by `16d9d1c6b` with changelog `93738bb05`
Feature (#2010): words as they're spoken, rounds 2 and 3 of the Playground lab through the design-iterate gate (a 10-line rubric from his words; one reviewer per take who built nothing; the score its lowest line): every take 9. A revised word takes the place of the word on screen and continues its arrival (a longest-common-subsequence diff, each result paced as it arrives); a line's period fades in on its own; the open line at 65% ink deepening over 450 ms; Japanese typesetting, applied before the renderer, keeps a lone last word from pulling the word before it down; the seven takes made gentle (Reveal in Soft Glow's place); the gate's pictures in LiveWordsPictures. Plan amendment 66: a take on the live screen, his pick. Verified on the Mac mini: LiveWordsMotionTests 23 of 23, PlaygroundLabTests 11, PlaygroundListsTests 6; iOS simulator compile on the laptop. Michael, typed 2026-11-07 08:16: "The words kind of just flash into existing".

## 2026-11-07 22:58:40 EST — scribe `7f41f4f54521` (pin instant-data-swift 1.9.81) and changelog `860f0d6a2`, landed by `060f29ec7523bd227fbddf500ce96c13cff4973e`
Fix (#2028): the app pins instant-data-swift 1.9.81 (tag on ec9d8b917): a replayed write the server refuses because this device's newer write already landed resolves as accepted, so the Not Synced card counts only true refusals. Measured on his iPhone, build 300: 16 replay refusals in 17:47-19:24, every refused row held newer on the server. The ten pin files and build 302's What's New; the installer's tests pass (175).

## 2026-11-07 22:30:48 EST — scribe `6291d36c0cdcfc4e83d4887c91ce3d7cb31bbb03` (merge of docs e1e24a9c1 and its changelog c0a9c010d)
Measurement (#2021, #2022): memory on long recordings. The 1,034 MB an hour was a window artifact (a fall-back's Neural Engine spike and a log gap); the fall-back spike is the on-device speech models running (964 MB; loaded once in 0.87 s, 0.01 s after); the steady 45-50 MB an hour grows only with the recording screen and is TCA 1.x keeping the finished tasks of every effectful action the long-living speech stream sends (soak: about 37 a line; TCA's own test 1,366 -> 17 bytes an action with a patch, branch agent/memory-2021/finished-child-tasks ff2c699f08 in the local TCA clone; the fork waits on Michael). audits/2026-11-07-memory-2021.md.

## 2026-11-07 22:09:43 EST — scribe `dc9d7c1b8d325c100e4314742849e38182a017c3` (merge: the power write-up), changelog landed by `5efb782d4ba70aa4ca0685516aeed51662a74142`
Measurement (#2020): a long canned take off the charger on his iPhone: 16.9% of the battery an hour with Scribe on screen (build 301, a clean hour), the energy model led by the display, and nothing grows within the hour; window A (build 300) 19.7% an hour with his own use mixed in. Not measured: iOS's own accounting and a screen-off hour.

## 2026-11-07 21:37:46 EST — scribe `ca7f31ab6` (301's cut), landed by `28d4a0b0531ad794f45f384fb3858976e546cb99`; its notes fix `684d5d722` and changelog `eb3dbb936`, landed by `2500020f1a389da58a439e1de58e68aeb1559dcf`
Release (#2039): Scribe 0.1 (301) cut from main as it stood, with #2005 (a recording's start on a 12-hour clock), #1971 (Opened <screen> on the timeline), #2010 (the Playground's live-words lab), #2004 (@Declared and the timers, its first Release device build) and #2015/#1856 (a film from Your Mac's catalog), on instant-data-swift 1.9.80, after the drift gate passed before any device; the notes written from the build's commits and verified 15 of 15. One main-lane run over Wi-Fi: the iPhone (21:01:10), the iPad (21:02:16), the Mac (21:20:29); the Watch and Vision Pro out of reach (the install watch holds 301 for the Watch); TestFlight distributed 21:29:30 with the Watch at 73.69 MB as Apple thins it; the GitHub release held on doubt 04c5ece9; keep five pruned one app.

## 2026-11-07 21:37:10 EST — scribe `db238399822e96a92f5dd59a92ef29cae2a98875` (merge of 13 commits: red/green pairs and docs), changelog landed by `ba5409d6c0d1d21ccd622aacef28aba4f3c8a0f2`
Measurement tools (#2009, #2020): after the drive, each tested first: a desk walk take for #2032 (drive start --agent-control, drive mark walk-started|walk-ended, its window left out); memory from the samples that split out the Neural Engine; every pulled copy kept and read once; device-lab.py reads runloop hang reports (build 300's three hangs: a launch commit and two window rotations); drive report --power for the unplugged power profile (window A: 19.7% an hour, the model's Live Activity term its largest behind).

## 2026-11-07 21:29:30 EST — scribe `6f5d46f83fcc2c34fcf5c2a513e99900cd17081a` (merge of red and green for the late listing, and its changelog)
Fix (#2027): the Mac mirror's listener state moves from a process listing that answered after its beat stopped waiting, so a slow ps delays only the listener state, never the heartbeat.

## 2026-11-07 21:14:24 EST — scribe `dc5d062c3bcc9775eaf85d9784c20f8d1fdc80d5` (merge of red and green pairs for the heartbeat's listing and the copy's hole, and their changelog)
Fix (#2027): the Mac mirror's heartbeat never waits behind a slow process listing (ps took 25.95 s at load 200), and a compressed copy's hole the server lacks is read once instead of 500 rows every 5 s; the copy window follows the newest landed so a late hole still arrives.

## 2026-11-07 21:12:50 EST — scribe `48fa060536855623e64876611f9cdca1b8b280a5`
Data repair (#2018): rows that named a client now carry the client's id instead (97 of the 161 listed rows, written through apply-plan.mjs and read back, each backed up whole first); client-scrub.ts plans the change, tests first, and leaves fields the rules keep fixed.

## 2026-11-07 21:07:38 EST — scribe `b289d77f3e18321e3b102668500954cb9a42afd3` (merge of the UI walk's red, green and docs commits)
Feature (#2032): a seeded, deterministic UI walk through the app on a phone, run from the Mac beside a canned take: the app's own links over the cable or Wi-Fi (devicectl --payload-url, no relaunch, the app's pid read before each step), 51 steps from the app's place table and the screen links the app printed on its timeline, each step's main-thread turns, hitches, hangs, CPU and memory from a light trace and the app's own samples, and a run score per build that metrics.py --compare --write puts in docs/PERFORMANCE.md.

## 2026-11-07 20:49:10 EST — scribe `03e4f7d816edcc809880126ba280604c6bfeec12` (merge of red 0b76168e9, green 1e0770a93 and its changelog)
Fix (#2027): the Mac mirror follows a recording's compressed copy through a 4-segment window on the socket instead of a 5 s HTTP poll, leaving Instant's admin query bucket (21.9 of its 36.5 queries a minute; 36 of the evening's 37 copy failures were that limit).

## 2026-11-07 20:39:47 EST — scribe `314013435688e261c549d8c652b5015dab42fd7e` (merge of red 894c11206, green 18d0ea5e6, green acd06c32c, red a166a1f76, green 8c7253d96, 2af3e9fe5, b7be8023e and its changelog)
Feature and fix (#2015, #1856): a film Your Mac recognizes is its own. Each catalog film is declared once as a things row of kind film keyed by its Wikidata id (Toy Story 1-5 as #1-#5 of Toy Story; Moana 2016, Moana 2, Moana 2026), and its catalog item's thing, poster, release and directors, the mini's catalog pieces (media_catalog.py refresh, no audio signed again), its page videos.pisspoursoftware.xyz/films/<slug> and the phone's RecognizedSong.thingID, ownPage and length derive from it; 5 past film rows backfilled. One play is one hearing: the Mac places each custom-catalog match where its signature ends and reports the match reaching each span's end; the phone tells another play by where the film should be now (Recording 370: 16 reports, 3 plays).

## 2026-11-07 20:27:20 EST — scribe `f3fc056d7be2eeba12c7a2af588669c958b8b1a0` (merge of red 1945d7812, green 69765d988 and its changelog)
Diagnostics (#2027): the Mac mirror counts each Instant request by caller (an agent's command by name, its own job by the namespace it touches), so the app's admin budget, a token bucket per app for queries and one for transacts that the realtime socket never touches, says who spends it.

## 2026-11-07 20:05:50 EST — scribe `a536efd2638c9bf43579564e484bd1300ddfd5bc` (merge of red a97d7a745, green 9f9e063b9, docs 551731fa4, changelog 18dd4f25f)
Fix (#2027): the Mac mirror reads a line the phone delivers late the moment it lands (a window of the 16 newest-landed ids; line 296 of Recording 393 had waited 704 s for a restart), its socket's give-up never counts a sleep and never fires while Instant's HTTP fails, and every stall and start is logged with its cause; the evening's stalls themselves were the Mac's network on the iPhone's tether.

## 2026-11-07 19:49:48 EST — scribe `95176b5bb1c705ac43f32e27dd16a2fb74a4e6ce` (merge of 23 commits: red/green pairs and docs), changelog landed by `633891defeba8444261ba946dfc113452d148540`
Measurement (#2009): the drive-home canned take on build 300 (Recording 393, 17:01:44 on), the microphone proved closed ten times (no audio I/O thread in Scribe's process). The drive tools learned from the car, each tested first: start over a paused take, 16-bit screenshots and the privacy dot, a loop that survives a bad cycle and resumes with the install lock, and a report that leaves out the audio keeper's passes and compares windows on the same cores and the same screen. Verdicts to the arrival (19:34): Instant bytes per line grew x1.41, library ms per write flat (6.4 -> 8.8), Serious heat at minute 7, 28 reconnect minutes; main-thread and hitch growth open as the cores differed; memory 48 MB a recording hour plus 964 MB at each speech failover. Write-up: audits/2026-11-07-drive-2009.md, docs/PERFORMANCE.md.

## 2026-11-07 19:08:33 EST — scribe `a6e85c2ca` (red), `d642d91b2` (green), `933915ec7` (docs), changelog `c8fc63b64`, landed by `9b265e21782ef2975c0add645e77892c78dd27eb`
Feature (#2004): one declaration per feature (decision 7e9e6e6f): Packages/swift-declared, `@Declared` reads a reducer's Action and State and writes its case table, O(1) case index, agent constructors and screen path; `.declared()` marks each action in a debug build (16-byte enqueue, read in the background with FoldKit's rhythm rules) and is the reducer itself in release (Mac mini, 10,485,760 actions: bare 33.17 ns, declared 33.30 ns, 0 marks); the timers declared, so the root's agent control reaches them; ADR 0138 and the audit of 27 hand-kept registries (2,017 entries, 17 drifted).

## 2026-11-07 19:01:33 EST — scribe `adea7a2b777d5c88187ba2239b41edb0dcb8835f` (merge), `1e8bf1e23` (red), `be4887c92` (green), `24f50aa84` (docs)
Fix (#2023, #2026): the hold's words name the take's Stop ("the Stop of Recording 393"), never "his Stop", and `scribe hold on --until stop` warns that a canned or test take that stops itself lifts it too, so such a hold is --for; the listener's step says so. The mirror cannot tell his tap from such a Stop (Instant carries no stop trigger; #2026 holds the canonical fix). The mirror runs main adea7a2b7 (installed 19:01).

## 2026-11-07 18:40:00 EST — scribe `65beb3ebd` (green), `cd2175689` (green), `9d997d0e7` (green), `478a7a9cb` (green), landed by `f4330e186` with its changelog
Privacy (#2018, ADR 0140): Scribe's session tooling keeps no client's session. The status mod keeps a client session's live file as client work by id only; the board and scribe route name client work by id; agent-run refuses a Scribe run in a client's folder before anything starts and never prints the path; agent-progress-check names no client; the chat uploader refuses a transcript whole when any line touches client work and reads session files only from Scribe's logins; agents-sync reads its sources from the account list and keeps its old keep-out of ~/Development/jobs.

## 2026-11-07 18:36:46 EST — scribe `639b45a1daf838fa65c4ddcda7b1fadaf4866316` (merge), `5cf6fe6dc` (red), `b717c92e3` (green)
Fix (#2023): `scribe hold off` says "writing what waited" only when it writes: one releaseDue check for the release timer and hold off (the live probe at 18:31, with Recording 393 live, printed it while all 21 posts rightly kept waiting). The mirror runs main 639b45a1d (installed 18:35; backups app.before-2023-* and app.before-2023b-*).

## 2026-11-07 18:27:23 EST — scribe `5d52ad6ec1441bb044b8d9b0394de312f3954b34` (merge), `ba0414b07` (red), `e6bed9b7f` (green), `9b1995eaa` (docs), `e32ba41f4` (red), `92d0dc8f4` (green)
Feature (#2023): his hold: `scribe hold on [--until stop | --for 4h] [--why "the drive"] | off | status` holds every answer card and notice to his phone with nothing live (a drive, a meeting), until his next Stop on a take, its time, 12 hours at most, or hold off; one PostGate (post-hold.ts) says what posts wait for, for the post server and the outbox alike; at its end one card per thread and one notice, "while you were away (the drive)"; acknowledgements and --he-asked still go; the listener sets it when he says he is leaving (2026-11-07 17:01: two check-ins reached his iPhone in the car with nothing live).

## 2026-11-07 18:13:00 EST — scribe `e632b4180` (red), `dd97a17e2` (green), `5bf6f0b53` (the audit tool), `afe26d787` (red), `95be3ede3` (green), `7b3a1157e` (scribe clients), `0066f70cf` (red), `1827e5dc1` (green), `d135bee83` (red), `65f1fbb01` (green), `ccd79c686` (red), `c124a278d` (green), `9fb49a4c1` (docs), `6aa23cc88` (green), landed by `a2a83b765` with its changelog
Privacy (#2018, ADR 0140): one declaration of client work, read at run time from the Client work sections of ~/AGENTS.md and ~/PROJECTS.md (every folder in the clients' home is a client; declared ones may appear in Scribe, any other is sealed; ids, never names). The feedback scan withholds a line naming a client or one scribe route says went outside Scribe before any model reads it; the rule store's door refuses a client's rule; feedback.scope is live in production (drift 0); cards, questions and notices refuse a sealed client's name as they arrive and at the write; the plan check and FAQ copies write no client's name. A rule he dictated to a client's agent had reached his catch-up card.

## 2026-11-07 17:35:09 EST — scribe `469c16413` (red), `9a6b9811b` (green), `d6be63cf3` (red), `a6a59fcd4` (green), `aa3a0ef5e` (the skill), `dd72b5d3d` (red), `f905b1da9` (green), `a3e62fa84` (the audit), landed by `54c022728` with its changelog `560a2a4bd`
Feature (#2006): design review in rounds, released only above 8.5. The design-iterate skill (a rubric first from his words, rounds of pictures of the real screen in the Playground, a reviewer who did not build it, the round's score its lowest line out of 10) and a gate in land that refuses a landing changing SwiftUI view code without a passing round, derived from the Swift and from scribe design list (no hand-kept list). 47 of main's 725 landings since 2026-11-03 change view code; the proof round on #2005's 12-hour start scored 6.0 by its lowest line (mean 9.06). Verified: 51 land, 7 scores and 11 coverage tests. Michael, typed 2026-11-07 08:05:01: "Fire this through design review with a rubric for what design agent wants to see and a score. Only release when score above 8.5."

## 2026-11-07 10:38:16 EST — scribe `19e54fbf6` `a0d1b8658` (red), `5451fe71a` (green), `86b636f9e` (fix), landed by `466fe4357` with changelogs `85ba1a17f` `e21c0e48b`
Feature (#2010): the Playground's Words as They're Spoken lab: a model of the recognizer's results as words that each know when they appeared (a word keeps its moment while the recognizer keeps it; capitals and punctuation set aside), today's look and seven takes drawn by one TextRenderer from each word's age (Fade, Blur In, Rise, Steady Pace, Hold Steady, Ink Settles, Soft Glow), one canned sample in step, a filmstrip preview; its own LiveWordsMotion product, not on the Watch; the live screen unchanged until the design gate. Fix (#2005): the row's start as one AttributedString, so Xcode's previews draw it. Verified on the Mac mini: 12 of 12, 11, 6, 25 of 25; iOS simulator compile. Michael, typed 2026-11-07 08:16: "The words kind of just flash into existing".

## 2026-11-07 10:00:48 EST — scribe `9da49ccd0` (red), `39fede548` (green), landed by `0b01d5439` with its changelog
Feature (#2005 slice 1, plan amendment 64): the home screen's top card reads the same 12-hour start as the row it stands for (9:12 PM, never the device's 21:12), with the row's spoken start for VoiceOver. Verified on the Mac mini: RecordingRowPresentationTests 16 of 16. Plan amendment 65 (#2010) landed with it, plan and claims only.

## 2026-11-07 09:54:27 EST — scribe `c94c5d7b0` (300's cut), landed by `bb59cff3e6e716647d649da3d85d8e69d5db7b8e`; its notes fix `fcb8b6da7`, landed by `b9627d21e13635e84e65f52e7224a41eec5035cb`; its changelog `c661c5cac`, landed by `b4132f75bd0da2171f3162a7409faa8076a1653f`
Release (#2001): Scribe 0.1 (300) cut from main with #1962's Action Button row and four more visible changes (#1674, #1961, #1909, #1976), on instant-data-swift 1.9.80, after the drift gate passed before any device; every note line verified against the build's commits, and a later change's line (#1971) moved off 300 to 301. Shipped in one run in build.sh's main lane: the iPhone (09:24:47), the Mac (09:40:29); TestFlight distributed 09:48:56 with the Watch at 73.61 MB as Apple thins it; the Watch and iPad left to the install watch; the GitHub release held on doubt 04c5ece9; keep five pruned 292 and 293.

## 2026-11-07 09:45:55 EST — scribe `e2f1a12c0` (red), `41b9bb266` (green), landed by `573bab598` with its changelog `1a17b0696`
Feature (#2005 slice 1): a recording row's start reads on a 12-hour clock whatever the device's 24-hour setting (9:12 PM, not 21:12), the clock in subheadline semibold monospaced digits and its AM or PM in caption2 semibold grey, in its locale's order from Foundation's attributed time; at accessibility sizes the start stands on its own line under the title; VoiceOver reads "Started at 9:12 PM". Verified on the Mac mini: 24 of 24 row tests (four new). Michael, typed 2026-11-07 08:05: "Also let's make it clearer what the recording start time is with am/pm display and different text styling."

## 2026-11-07 09:17:53 EST — scribe `6a9abfebaf1e5eff287aa460287cafe95594bab6`
Tools (#2009): a canned-audio drive experiment: a synthetic fixture of statements only, a detached capture script that holds the device's install lock and proves the microphone closed, its runbook, and its audit with the hypotheses. No app code.

## 2026-11-07 09:13:26 EST — scribe `e51121bde` `2e4e65081` `3bccb3bf2` `0ee33dd1e` `582dcdb25` (red), `0ff31c4f8` `7157cff78` `1682c903e` `84f7caefd` `8011ea5bd` `782c1f628` `121d7a5b1` (green), `e1f254b8b` (docs), landed by `62e751746`, `35cd1aaeb` and `035876e32` with its changelog `7f1ef44dc`
Feature (#2000, ADR 0139): a build's notes and cards come from the commits built into it. Haiku writes each build's What's New from its commits; a second, independent Haiku pass verifies every sentence against the build's own changes (the place check through #1999's lookup is one of its checks); a production cut runs it beside the compile and withholds what is false from TestFlight, the Instant copy, the GitHub release and the install notice, never holding the build; a check-in leads with where the work is and says "not in any build yet"; each cut marks the issues its commits name and fixes or lists stale ones. Measured: builds 285-299's 101 shipped lines, 1 false (290's, corrected); the incident replayed, 15 of 15 refused; the last 50 cards, 5 true refusals, 0 false. Michael, typed 2026-11-07 07:48: "Well shit if our release notes are wrong that’s a huge problem."

## 2026-11-07 08:28:10 EST — scribe `b13b24c4e` (red), `bb72eedfd` (green), landed by `1a4481a1c` with its changelog `1aaf5d4c3` (landed by `6b3c38e56`)
Feature (#2004): derive, don't bolt on, in the guide and the pre-plan check (decision 7e9e6e6f): the check asks a plan that adds a hand-kept registry, mapping, table or sync step for its source (a rewrite, never a refusal; on 737 real briefs 3 flagged, 1 real, 2 false alarms, 0.1 ms a brief); every agent-run brief carries the rule; his guiding line (decision c768c61a) opens ~/Scribe/AGENTS.md, the Scribe repo's AGENTS.md and ~/Scribe/CLAUDE.md (the installer takes it from the template). Installed and proven live.

## 2026-11-07 08:08:02 EST — scribe red (amendment 62), `c89d106ff` (green), `1f268fbbd` (docs), landed by `38fe91cb4`
Fix (#1971): a tap on an item's link to one of Scribe's own screens writes Opened <the screen's title> on the timeline, as a screen visit's row reads, not Attachment tapped. Verified on the laptop: AppActionRowsTests 8 of 8.

## 2026-11-07 07:54:03 EST — scribe red (amendment 61), `1b76aae46` (green), `07a5d3d04` (docs), landed by `6b72e27ca`
Fix (#1976): the Home Screen menu keeps its one item that follows what happens (Open Current Recording, Resume Playback or Start New Recording); Open Latest Recording and the fixed Search Recordings go, with the per-tick pass over every row. Verified on the laptop: the menu test and AppInfoPlistTests 15 of 15.

## 2026-11-07 07:29:43 EST — scribe red (amendment 60), `977c9afed` and `55f6f8518` (green), `db1f5d2a6` (docs), landed by `ed29fc7a0` with its changelog `18af6f5c5` (landed by `88acb1a7a`)
Feature (#1909): the list and the map in step, second part: on iPad a recording tapped in the list while the map shows beside it is chosen on the map (route framed, card with Open, row marked), and a second tap opens it (RecordingList.Action.sidebarRowTapped; chooseOnMap shared with the pin's tap). Verified on the laptop: 12 of 12 list and map tests; AppFeatureVoiceActionsTests 44 of 44.

## 2026-11-07 07:15:31 EST — scribe `ef5d28730` (revert), `2a70e64bc` (docs), landed by `c4b5056fe72124fedc4123a317b3a6fb58b9834d` with its changelog `e2c9a29f4`
Revert (#1842): the Mac mini's 15 GB floor (0edbcc25d) ran six minutes (installed 07:06:56, reverted on the mini 07:12:31) and is reverted on main: admission counted slot 1's 18.6 GB part-filled cache as cold (26.7 GB to come plus the 3 GB guard) and no eviction takes the cache of the slot a job leases, so 1083-red2 and uifb1909-green2 were refused at 29.4 GB free, a lockout. No job failed for space. The build tools equal 8cac3153a again; ADR 0104 amendment C records the attempt and what a lower floor needs (clear a job's own part-filled cache, or credit it by size), both the operator's call.

## 2026-11-07 07:06:25 EST — scribe `d40d11ff2` (red), `8c3544d84` (green), `a9d319cf9` (docs), landed by `0edbcc25d0a52038bc7dbe9d03084b81e9e2cfdc` with its changelog `ca085697e`
Fix (#1842): the Mac mini's build floor is 15 GB, not 25, so one warm Scribe cache (24.3-24.5 GB) stays between jobs instead of being evicted after nearly every one (8 of 10 starts cold on 2026-11-07); admission sizes each job from the journal (each repository's largest one-job build: Scribe 24.7 GB, instant-data-swift 11.2 GB, plus 2 GB beside it; warm only on about a whole cache), so a cold or part-cached job that would reach the 3 GB disk guard is refused and the laptop runs it; build.sh's gate is 13 GiB, under the floor; the second slot keeps 40 GiB. ADR 0104 amendment C.

## 2026-11-07 06:50:17 EST — scribe red (amendment 59), `bafa54a20` (green), `0fe7574a3` (pictures), `5824194db` (#1875's six fields in the round trip), `ce7ad2fa6` (docs), landed by `fcdad15a1` with its changelog `45733deaa` (landed by `ff4baffde`)
Feature (#1962): Settings > Recording's Action Button section after Cut-Off Recordings, on iPhone and iPad and in the Mac's Recording tab: a picker of Always Record and Toggle and what each does; search finds it; the settings round trip lists it and #1875's six While Paused fields as this device's own, so its guard passes again. Verified on the laptop: ScribeSettingsSearchTests and the row's pictures, ActionButtonModeTests, ScribeSettingsRowRoundTripTests 10 of 10.

## 2026-11-07 06:06:12 EST — scribe `debdfb9a2` (red), `f1f925dd5` (green), `1422931fa` (red), `856c8f11d` (green), `b4714fb2a` (docs), landed by `bc5771c7414626281c79febd347580708e25ca84` with its changelog `8920ce583`
Fix (#1991): the Mac mini's build worker reads a slot's lease under its lock in the same step as it moves the slot's cache out (its 30-s tick had read the lease unlocked, measured for seconds and deleted the .build a job had just leased; 40 of 193 slot evictions since 2026-10-30 ended inside a job's time in that slot); a job holds its caches from its start to its finish; nothing held goes under an unmet floor (floor-unmet, once); a test helper is stopped only when its slot path and start time tie it to a job that finished 10 minutes before (pid 32157, 16.4 h past its job, stopped by the first tick after the 06:05 install); build_jobs.py helpers and audit measure it.

## 2026-11-07 05:44:14 EST — scribe red (amendment 58), `1de8f3b92`, `8c50fbfbd` and `a33e82837` (green), `74cefe99e` (pictures), `f28db00bf` (docs), landed by `6560752fd` with its changelog `5623fac38` (landed by `6a0c63534`)
Feature (#1961): every recognition its own card: this phone's Scribe Playback play first, then songs and films newest first, then other plays; two or more side by side in a row that scrolls sideways (an iPad's column shares the row, an iPhone pages with the next peeking), ending in Collapse, which folds them into chips with Expand; the choice is kept on each device (@Shared appStorage). Verified: 46 of 46 and 44 of 44 logic tests (mini), every bar picture (laptop).

## 2026-11-07 05:15:21 EST — scribe `e7cf3a6f5` (red), `3b523f947` (green), `8e5c186f0` (docs), landed by `45bd148e588524d87da401f3c1c3ef349daf134d`
Fix (#1990): a short question id is looked for among every question's id (ids only, up to 20,000, refused loudly beyond), then read whole; with 1,074 questions the 1,000-row scan missed the newest. ADR 0095 amendment A as built: the words page shows typed passages, and his 14 learning questions of 8a017cdd are kept and measured (14/14 listed and answered, 15/15 passages resolve).

## 2026-11-07 04:50:00 EST — scribe `3cf6d7564` (red), `da0c73636` (green), `0e8181959` (docs), landed by `db23add1998e03949fa2ad2eca2535b194d5f36f` with its changelog `9b607c487`
Feature (#1990, #1176, #1905): scribe qa add and link keep a question Michael typed in the Claude chat: each passage copied from the session's own file through the decision add --typed gate, the question and each passage named by his words so one message's questions are rows of their own, printed with its claude-code link in qa list and show, and read again by qa check. No schema change (sourceMoments already held typed moments under questions).

## 2026-11-07 04:48:54 EST — scribe `979bb4377acc5e299c235a75cd70e1c118f98586`
Fix (#1310): two RecordingList owner tests expect the word count the app keeps, one per recognized word (RecordingList 13 to 11 on the mini), with #1310's change log and progress entry.

## 2026-11-07 04:35:25 EST — scribe `e5f651ffeecca74905c7fd5733f978fc36af6ba0`
Fix (#1310): the host device icon is a controlled dependency (live the detection, tests a laptop's), AppFeature expectations follow the lane and the now-playing note, the now-playing cost count follows #1393. Final census on the mini: main's ten test bundles 186 failing to 68, nothing skipped, no crash.

## 2026-11-07 04:11:16 EST — scribe `19769452c06b23e75a7fc266a67c62b4ab72ecab`
Fix (#1310): RecordingList tests set the clock, playback stop, build info and date they read; six ArchitectureTests guards follow later decisions; the agent chat reads tool inputs only up to 64 levels (a 400-level one crashed); no test forces a requirement with try! (14 sites, one the bundle crasher).

## 2026-11-07 03:55:45 EST — scribe `7c5c1ac7f5cce0c704e31598c285b8889c1ccb52`
Fix (#1310): Stop hands a standalone recording's promoted open line to its parent before the terminal value (the SIGTRAP that ended every RecordingFeatureTests run, skipped since 10-25), and 97 live test fixtures hold the now-playing note the app's live recordings hold.

## 2026-11-07 04:42:44 EST — scribe `84a89ac2b` (red), `db50db4a5`, `31f30902c`, `328d1a8ff`, `8dab6a7f5`, `804e0892c` and `c2ce93c96` (green), `1805bd5f7`, `b707a0a8a` and `0750658b6` (tests and pictures), `ece815ba0` (docs), landed by `67b00922` with its changelog `53cf5eaee` (landed by `09ba36ae8`)
Feature (#1674): the now-playing card like the media Live Activity: a dark platter lit by its artwork's colors (plain with Reduce Transparency or Increase Contrast), artwork in its own shape (a video's wide), white words and a 6-point bar, a round X; back 15, pause and forward 30 for a play Scribe Playback on this phone handed over (one seek helper with the drag; Scribe's pause through MediaPauseClient); an item of Your Mac's catalogs says Video, Podcast, Book or Recording, never Song. Verified: 43 of 43 and 44 of 44 logic tests (mini), 42 pictures (laptop).

## 2026-11-07 04:08:00 EST — scribe `96eb5115030efcc2f17e9e12fbd9b66e0779f785` (docs), landed by `d3bf48d053f730c1aa329951fba4afa33e4da49d` with its changelog `ef56da277`
Docs (#1988, #1269, #1268): the agents' clean-up guide says the release agent deletes no build by hand: the release's keep-five step does, and every build keeps its symbols/ and uuids.txt. The line it replaces said to keep the new build and one back (under it, releases 143-145 had deleted 141-143's apps, #1268); it is listed in the guide's superseded.tsv, so the coverage test still accounts for it (red without the row, 9/9 with it).

## 2026-11-07 04:01:59 EST — scribe `1d20f0aff` (299's cut), landed by `45a71046f6b10c64cfb03f1dbb0d63b254c5a732`; its changelog `b249c59cb`, landed by `e999a1e3cfea0a9ca458ebaf62b61aaac6986049`
Release (#1987): Scribe 0.1 (299) cut from main with #1975's broadcast pause fix, the only app code since 298, and shipped in one run on instant-data-swift 1.9.80 after the drift gate passed before any device: the iPhone (03:35:08), the Watch through the install watch (03:36:14), the Mac (03:58:05); TestFlight distributed 03:44:49 with the Watch at 73.56 MB as Apple thins it; the GitHub release held on doubt 04c5ece9.

## 2026-11-07 03:38:27 EST — scribe `c61f0ea10` and `d196414b7` (red), `2fe06e611` and `74cdb8496` (green), `bee1d3ad9` and `e601b7078` (docs), landed by `161910922f0fa71bd25fc7e9393bcecb46d1b180` with its changelog `152cf9ddd`
Release tooling (#1988): the keep-five rule runs by itself: install_scribe_all_devices.py runs scripts/keep_five_builds.py last in every release that kept a build, and a failure there is a warning that never stops an install. The five newest builds that hold an app keep their apps; older builds lose only the apps in ios/, watch/ and vision/; the app the install watch would put on each device stays (the Vision Pro's 232); a withdrawn build is not one of the five; an app another process holds stays; each removal is journaled with its size and the commit to rebuild from. Every build keeps its symbols/ and uuids.txt (#1992 asks how long). Applied once by hand 03:24-03:28: 90 apps of builds 217-291 removed, 42.55 GiB by the journal; free disk 101.53 -> 135.50 GiB; all 139 symbols/ folders unchanged (88.94 GiB). Rides the first cut from main after the landing (299's release ran from a tree cut before it; its plan at 03:57 removes only 292's iPhone app, 0.62 GiB).

## 2026-11-07 03:29:50 EST — scribe `bdf711e2d14305787748fc9dbcf9ca9ef68ad1d6`
Docs (#1969, #1965): PERFORMANCE.md's key metrics normalized to use and hangs per build; performance-budget.md's normalized rows. Measured: a minute of talking behind 16.3 -> 11.8 CPU-seconds (248 -> 270); the library per save 9.1 -> 5.0 ms (248 -> 293).

## 2026-11-07 03:29:50 EST — scribe `99a13a85cf77b154d197594739d497792d89e178`
Fix (#1969, #1965): a hang's Scribe frame is never the linker's deduplicated-symbol placeholder.

## 2026-11-07 03:20:42 EST — scribe `d8d63aaf78f0a1f75096d7bcdd8509a3c2a58924`
Fix (#1969, #1965): a hang pull records when it pulled, so minutes after the newest hang report count as known (until 15 minutes before the pull).

## 2026-11-07 03:20:41 EST — scribe `21cd1cbc9478067fbcef3a0669036310682df406`
Feature (#1969, #1965): key_metrics.py measures the key metrics normalized to use per build, device and scene (phone work per minute of talking and of silence, screen-thread time per line, data per word, the sync library per save and per received frame, battery per recording hour, freezes per hour in front by heaviest stack); performance.pisspoursoftware.xyz shows each with a plain name and a budget.

## 2026-11-07 02:50:10 EST — scribe `a53e783bf` (297's cut) and `7491f66f7` (its stories), landed by `fb41d0ee27392c962401c73c07c49c8cf5e4cc40` and `4c74defc6bfd93308ca2a1ce5d4055c27fbeeded`; `9bca6a59f` (298's cut), landed by `6fd1cbe4fc37341d66f3637a5c5454ba5b2f356f`; their changelog landed by `844320bd84f88acf4024d407bde09a8eefb94893`
Release (#1984): Scribe 0.1 (297) cut from main and installed on the Mac (01:53:36), after its first run met the drift gate on #496's owner-scoped rules and 297 moved to main; 297's iPhone run met the gate on #1880's per-device answer settings, so Scribe 0.1 (298) was cut from main and shipped in one run on instant-data-swift 1.9.80: the iPhone (02:18:47), the Watch through the install watch (02:29:00), the Mac (02:45:18); TestFlight distributed 02:24:08 with the Watch at 73.51 MB as Apple thins it; the GitHub release held on doubt 04c5ece9.

## 2026-11-07 02:12:28 EST — scribe `df369ed50` (red), `14443ddfb` (green), `013bcafb9` and `a0835e105` (docs), landed by `c87be13d373a627a4b9b34702b3e1d44303afe63` with its changelog `c3bbb510a` (landed by `c4b03b5cf`)
Fix (#1975): a screen broadcast started or running during a pause shows as live on its button and keeps its frames at the pause (While Paused's Photos and Screenshots), with no audio and no words: Pause had detached the take's reader of the broadcast (#260) and nothing read it until Resume. A paused lane with no audio reads it on iPhone and iPad; Resume hands it back without ending it; a paused tap asks for no new recording. Mini: no failure only with the fix against the base; 92/92 on the tree with main. Rides build 299; not yet seen on a device.

## 2026-11-07 01:59:44 EST — scribe `3fe1c8f52` and `f7f9f3970` (red), `67acb4060` and `b77deceb0` (green), `07b25b6d6`, `efddad53b` and `9feeb0959` (tests), `11457a19d` (pictures), landed by `9d7cecf896161ee63c8117e4c916c4ec5ab9c4c0` with its changelog `214a1e138` (landed by `90900fb1f`)
Fix (#1981, #1909, #1918, #1911): the Recording Map no longer freezes the iPad (its camera frames the map by itself only until it first rests, then holds until another recording is chosen; the grouping's cells snap to powers of two; build 295 froze 5+ minutes with the main thread 100% in layout), the recording chosen on the map is the iPad list's selection (mapChosenRecordingID), the layout harness's six stale Playground pictures are redrawn, and the strip's glide check flicks at 4,000 pt/s (an iPad simulator: 305 s of frames against one width's 102 s).

## 2026-11-07 01:55:22 EST — scribe `78d1814e456d765b625c1096c58197ebb462640b` (green), landed by `01d163b894b7641955e86ed946ab33e00c451964` with its changelog `73048d7c5`
Tests (#1982): two AppFeatureTests that guard his rules pass again: three controls with no voice command get their reasons (Expand Selection to Here in live and playback points at a word, #1679; the Watch's Diagnostics button, where no voice-actions model runs, #1919, #1803), and the spoken Stop test says the phone is online, since a spoken Stop is the Stop button's own action (#1592) and a Stop with words reads the network path for the welcome's offline quest (#1662). Both failed on main 9b7b8e1a4 and pass at the green commit on the Mac mini; test-only.

## 2026-11-07 01:15:53 EST — scribe `6c9e2b2e0b10258bc2a59d96664ffb842884a2f1`
Feature (#1880): the listener's answer settings (read answers aloud, Start Reading, answer notifications and the tone and haptic while recording) are each device's own value in its settings row (four optional settingsDevices attributes, pushed to production 01:44 with evolve.sh, drift 0): the device applies a row's value at once and writes his toggles there; the mirror sets one device's value only after his spoken yes. Red eb878a970; fixes 65e5fb85c, 435407e69; docs 75e95c194; landed e64240631.

## 2026-11-07 01:22:43 EST — scribe `4a32574d5` (red), `16b270b7b` (green), `24bf63a4a` (docs), landed by `3b38f825919aab2d8228e9969747d0be37033fab` with its changelog `f4af2a902`
Diagnostics (#1972, amendment 3): Play that asks the player to start says so (playback.play.requested), and so does the player's start (playback.play.started), with the audio played, so a device's own clock gives the seconds from Play to first audio; production builds run no agent control, and a Play that started wrote no line before. No state change. Lands after the 297 cut, so 298 carries it.

## 2026-11-07 01:18:40 EST — scribe `ad8e281308948481282e1247ae1e4a89bb7e8af8`
Security (#496): the nine agent tables are owner-scoped in production (pushed 2026-11-07 00:52 EST; perms 1dc7d3ed0257 -> c7b8ad39f122, only the ten namespaces) and $streams is admin-only; the stream-era media path is gone from the app and ScribeCLI (about 540 lines). prod-live-matrix 47 of 49 after the push (the 2 misses a race, cleared row by row); undo: rollback-rules.sh with the pre-push backup (ADR 0136, "Pushed").

## 2026-11-07 01:02:21 EST — scribe `922efc46c3e1942b647e0a0187e6c3c96c61f71d`
Fix (#1977): the Mac transcription server honours transcribe=false: a stream that asks for no words (a paused recording's custom catalogs, #1960) runs its sound features alone, with no models opened and no words made; deploy-mini.sh --guard restarts the server only when nothing is live, and a rollback before the restart no longer restarts it.

## 2026-11-07 01:03:27 EST — scribe `086d07987` (the cut), landed by `796de7a0a05068d29619b0bda7305aa9ed25fa31`; its changelog landed by `c01366d62cf8586c7d457d2a275d9b50c015b669`
Release (#1983): Scribe 0.1 (296) cut from main (CURRENT_PROJECT_VERSION 295 -> 296, What's New 296 dated) and shipped on instant-data-swift 1.9.80: the Mac first (296 at 00:26:54), then the iPhone (00:47:39) and the Watch through the install watch (00:49:43); TestFlight distributed 00:56:15 with the Watch at 73.44 MB as Apple thins it; the GitHub release held on doubt 04c5ece9.

## 2026-11-07 01:02:25 EST — scribe `4b574d333a513fbb7e3b12d22537a068e36d59ab`
Fix (#1959): a device writes a setting only when he changes it there: the settings follower reads the shared settings as they are (his Watch read copies of its own half-applied writes as his edits at 14:09:37), a migration writes only where the server has no value, and scribe settings set and undo learn Side Bars, Picture Sizes and the frames fold.

## 2026-11-07 01:02:25 EST — scribe `392acfb6eb89366de4ecd6b2cce76ee604a1dbea`
Rules (#1959): the server refuses a settings change from his Watches unless it is spoken, an agent's, or a word he spelled out there; pushed to production 23:56:34 (1dc7d3ed0257, drift 0).

## 2026-11-07 01:01:53 EST — scribe `a1fcc7d10` and `3e0ff032e` (red), `3e66619a4`, `0943ed6bd`, `7ac513b55` and `9090fcf1c` (green), `7c4e09fe3` (docs), landed by `31a1961c81d39126ca5bf8d5b128cc8e04dd5b1b` with its changelog `4351210fb`
Fix (#1972): Recording 390's audio never left the iPad, which recorded it in Low Data Mode, where the compressed copy's upload waited with no line; Stop sent no WAV (the finished copy is the audio that travels, #1236), and a launch that recorded nothing never resent the copy, so the phone read Downloading and refused Play 12 times silently. Now a copy-carried row with no copy on Scribe reads Audio Not Sent Yet (the bar: No Audio), Play looks once more (5 s) and plays the copy or shows why, a stopped recording's copy goes on any network but none (#651's rule for a stopped recording's chunks), the launch sends a copy left in the spool, and every hold and failure of the copy says why once (ADR 0091 amendment E).

## 2026-11-07 00:22:33 EST — scribe `01da168cc7a37f1789092330925ccdb8abb81080`
Feature (#1880): a setting he says to Claude changes only after his yes: a scribe settings set or undo named by his spoken line is only asked, as the quiet acknowledgement card (#1980), and written on his own short yes after it within 3 minutes (scribe settings confirm); his no, talk, an app's sound, a yes from before the card, or silence change nothing; his words for the ask and the yes go in the recording's events with the change. Red 4cbbfb1fb; docs 9d3bbabc5 (ADR 0055 amendment, FEATURES item 9, the settings skill); installed into the running mirror.

## 2026-11-06 23:38:20 EST — scribe `42b091fb49e3a25011d74f5e141a7773fa22e595`
Fix (#1960): a paused recording streams its microphone to Your Mac for the custom catalogs alone (transcribe=false, no words kept, no file), so his films match while paused as they do while recording; Recording 390 matched Toy Story 3, 22 and 10 times recording and 0 in both pauses before. Apple's catalog and the sounds stay on the device. The server's words-off stream is #1977.

## 2026-11-06 23:35:59 EST — scribe `cf76a659c` (red), `bc184f8a9` (green), `b9ec66301` and `1d288e40b` (docs), landed by `817c633756c7eb9050011ce6f5bac2b64f5093be`; its changelog landed by `b67ba958ad1ba9274a25a69c603b5f1dda937934`
Feature (#1962): Start or Resume Recording, the press the Action button sends, follows a new setting, ScribeSettings.actionButtonMode: Always Record (the default, the press before the setting: a recording that records stays) or Toggle (it pauses); a paused recording resumes and nothing live is Record's in both, so #1886's wait for the launch restore holds. One exhaustive table in SharedModels (ActionButtonMode.press(finding:)); the catalog entry and the mirror's copy for scribe settings; recordingList.actionButtonModeChosen sets it from a terminal. Gate 1962-gate on the mini: the table and seven press tests red then green, the relaunch tests green in both. The Settings row is queued on #1393.

## 2026-11-06 23:10:22 EST — instant-data-swift `4a04c758406448c9542c981f235b2896b7255d8f`
Plan (#1942): 2026-11-06-ack-proof-1942 amendment 1: the claims on PROGRESS.md and docs/releases/v1.9.80.md for the proof's entries (plan and claims only).

## 2026-11-06 22:43:17 EST — instant-data-swift `2a4b625251044fb971ce58a46f5f58ae66a38c4e` (rebased 23:09:43 from the tested `3bcc5c01`, the same tree)
Test (#1942): the proof of v1.9.80's late keep, one self-contained file on v1.9.79's API: a write passes its 6 s deadline with no frame being applied; a session whose applier took a frame 3 s before it is kept (ack-late-kept), one that took none is replaced. Mac mini, debug: red on `9f599964` (tag v1.9.79's tree plus the file: the slow session replaced, two connections), green on `3bcc5c01` (both pass); the quiet test passes on both, since v1.9.79 already replaced a quiet session. No source change: no tag, no pin.

## 2026-11-06 22:42:42 EST — instant-data-swift `4a23931d32c8a9970800ca764f1749afddc86e24`
Plan (#1942): 2026-11-06-ack-proof-1942: prove v1.9.80's late keep and the quiet session's replacement on both releases (plan and the claim on the new test file only).

## 2026-11-06 23:00:52 EST — scribe `f54704bfc33d853be292c9c76bd2b6ce8c6bda77`
Feature (#1673 slice 2): the Playground's tap targets, Figma-style: playgroundAttempts.tapTargetsJSON pushed to production 22:59-23:00 with his standing approval (schema a6fed5b6ef5d to 7594084f187a, rules 91085af7c8ee to 316b09d577a4, drift 0, #496's held rules untouched; playground-matrix 107/107), scribe design link (a variant's newest attempt or an id; a rect or a drawing's cells), the attempt's page pushes a target's screen and outlines targets after a missed tap; #426's audio-upload schema test fixed (mini: uifb1673-green2).

## 2026-11-06 21:54:30 EST — scribe `a3f77b3df` (cut 294), landed by `ea93630ab8ccb5c540cfa9c1e75bf20468c3afdc`; `3d4313b00` (cut 295), landed by `305a14a6e38f1c0d17fb781e18f2e5529c6e918d`; their changelog `ff31d056e`, landed by `bed460ff5`
Release (#1958): Scribe 0.1 (294) was cut for the Mac first, carrying only the instant-data-swift 1.9.80 pin (#1942), and the Mac read 294 at 21:42:28; its iPhone and iPad half was refused by the schema drift gate after the 21:40 schema push (#426), so 0.1 (295) was cut from main as it stood, one number for one commit: the iPad read 295 at 22:19:39 and the Mac at 22:45:10, TestFlight distributed it at 22:31:42, the Watch as App Store Connect thins it is 73.03 MB (+0.08 MB), and the GitHub release stays held (#1934).

## 2026-11-06 22:36:03 EST — scribe `a04707dce4f1458de6876c357fe755638b8bd3d4`
Fix (#1964, #1963): a setting is read once per layout pass, not once per row or block: the home list's rows compare their id with the stored cut-off offer before reading Continue Cut-Off Recordings (388 ms hang on 293), and Playback's blocks take the text size from blocks(_:) (484 and 288 ms hangs on 284); PerBlockSharedReadTests keeps both reads out of the per-item path (mini: uifb1964-green).

## 2026-11-06 22:27:57 EST — scribe `e8ff7b48b` (red), `11d73d567` (green), `a0f25b8fb` (comments) and `4a31eca25` (docs), landed by `47e4981de451facef7a840f8f758abf3fa39bded`; its changelog landed by `ad85d6d55`
Perf (#1878, amendment 2): the debug overlay's floating pill (the recordings list) runs Installed For's 30-a-second TimelineView only while some of Installed For shows; SwiftUI measures, hidden, the words before it with its first character and an ellipsis against the cut line. 007fd4336 had moved only the resting label to the render server; on his iPad (builds 284-287, settled list minutes) the pill's ticking held the main thread at a median 8.3-9.9% of a core and 156 run-loop turns a second (0.56% and 28 without Installed For). Simulator harness: the cut pill 0.90 ms/s against 46.70 (idle 0.80), pixels 0 of 151,200 apart. Rides build 296.

## 2026-11-06 22:23:44 EST — scribe `a31e6eeb20d0805dfa3685935d1145dcfeb99b9f`
Feature (#426 slice 2, #1911): the photo viewer's trash button moves a recording's picture to Recently Deleted with no dialog (next picture shows, closes after the last); the take and Playback take it off at once and put it back on a failed local write; Recently Deleted lists pictures with Recover; recordingAttachments.deletedAtMs written one local update a row through PictureTrashClient, never the durability lane (mini: uifb426-green3, green4); the glide UI check reads frames by place and flicks left.

## 2026-11-06 21:40:48 EST — scribe `00962e4d5a13a1f42a3983429ff37fe265bd1c98`
Schema (#426, #1911): recordingAttachments.deletedAtMs (optional, indexed) and its rule keepsPictureDeletion (only the recording's owners change it), pushed to production 21:40 with his standing approval (rules 68094110bf60 to 91085af7c8ee, schema dd2a87f8d28c to a6fed5b6ef5d, drift 0, #496's held rules untouched; matrix 14/14 on bd40c50a); modules.ts joins two modules' foreign attributes on one entity; the strip's glide UI test.

## 2026-11-06 21:07:55 EST — instant-data-swift `43aa91aae01958f42fdfdacad7c2b92e2828599c`
Docs (#1942): FOOTGUNS F65's fourth piece: a missed acknowledgement on a session that still delivers frames is late, not lost; the deadline asks whether the session went quiet (the guard tests named).

## 2026-11-06 21:07:07 EST — instant-data-swift `6f814c406ef63b483e841368959faccdd6cdf5de`
Plan (#1942): 2026-11-06-ack-session-1942 amendment 1: the claim on docs/FOOTGUNS.md for F65's fourth piece (plan and claims only).

## 2026-11-06 21:28:30 EST — scribe `3858e090512d88ba173a41739fecf1de5bcfa4bd`
Feature (#1807 slice 2, #1957, #1908): each scrub he lets go of while listening back, or on the now-playing card, is one synced row from where it played to where it went (two within 2 s fold), listening back syncs, play-pause says Played or Paused; the launch restore keeps a recording a link opened; recording links open in front of every sheet; the calendar's counts sit under their own dates. Production validKind gained scrub (drift 0).

## 2026-11-06 21:04:09 EST — scribe `e2ec8032e1b3a444a6063f4679c4e9e2010adf49`
Changelog (#1942): the entry for 4698df28b (pin instant-data-swift 1.9.80); the claim on CHANGELOG.md appended.

## 2026-11-06 20:58:54 EST — scribe `4698df28b9660808cd95f49c78eb59fb367d212b`
Fix (#1942): pin instant-data-swift 1.9.80 in the ten pin files: one late answer no longer tears down a live session that still delivers frames (installer tests 155 pass; mini job 1942-pin: SyncViewFeatureTests, 20, pass on the pin). A build cut is the commander's call.

## 2026-11-06 20:35:35 EST — scribe `9d2c515648349d4f38770ca4767d810cf017f759`
Plan (#1942): 2026-11-06-ack-session-1942: pin instant-data-swift 1.9.80 (plan, claims and channel only).

## 2026-11-06 20:49:14 EST — instant-data-swift `d4899f052a0bf308cc956c29f94c70ee55994ff5`
Release (#1942): v1.9.80 (tag on this commit): the release record docs/releases/v1.9.80.md and PROGRESS.md's landing entry: the Mac's measurement that drove it, upstream's behaviour, what #296, #1383 and #1270 keep, the mini jobs (red, green, the whole bundle: 1,759 tests, its two unlisted failures v1.9.79's two) and the Mac's before numbers.

## 2026-11-06 20:30:25 EST — instant-data-swift `d10f9b13e2f2d288df4bd1866b38e2caa02569ab`
Fix (#1942): one late answer no longer tears down a session that still delivers frames: while the applier took a frame within one 6 s interval, the claim admission keeps the claims past their deadline in the transaction that would reclaim them; a write kept 120 s is given up as before; a session that delivers nothing is still replaced (255 tests in 9 suites pass on the mini).

## 2026-11-06 20:20:37 EST — instant-data-swift `7a8f53c5d81b9420c98c06247a4d7201313127f1`
Test (#1942): red: a late answer on a session that still delivers frames keeps the session; a late answer is kept only to the 120 s deferral limit; a quiet session is still replaced (the first two fail on the mini as the Mac did, the guard passes).

## 2026-11-06 20:17:05 EST — instant-data-swift `80588602121dc36c6ea13589b935c8c8563e6a3d`
Plan (#1942): 2026-11-06-ack-session-1942 and its claims (plan only).

## 2026-11-06 19:40:04 EST — scribe `c1ff27cc9c8fec7b3ac9b0aa6a1cee25e91a9b95`
Changelog (#1956): the entry for eea526580 (build 293) and its progress entry; claims on CHANGELOG.md and PROGRESS.md appended.

## 2026-11-06 19:02:25 EST — scribe `eea526580168bc2f1ce8280394cbc15c9e901d30`
Release (#1956): Scribe 0.1 (293) cut at ba02bc2e1 (CURRENT_PROJECT_VERSION 293, What's New 293 dated) and landed; built at this commit, installed and read back as 293 on the iPad and the Mac, and distributed on TestFlight; the GitHub release held (#1934).

## 2026-11-06 18:55:49 EST — scribe `167bc8c820a2844d780b954e9be5bdd2fde4c066`
Fix (#1954, #1921): the install watch reads a device again when another install took its lock, so an older build a release run left on a device in reach (289 over 291 on his iPad, 2026-11-06 16:11) is put right the next minute; the device lock file keeps the last holder's words. Reinstalled as LaunchAgent com.scribe.install-watch from this commit.

## 2026-11-06 18:52:23 EST — scribe `cc0c2fb5eef3ffe956a82a70d20bea2a4be7f9cd`
Docs (#1954): docs/install-watch.md (what the install watch does, where to look, rolling back by writing withdrawn in each newer kept build's folder, what is measured and what is not); the scribe-builds skill's 2-minute iPhone retry is now the watch's, for every device; the change log and progress entry.

## 2026-11-06 18:42:55 EST — scribe `013bc89043fedfe0587fd3b27726e62dcdc7ca37`
Feature (#1954): the install watch (scripts/install-watch, LaunchAgent com.scribe.install-watch, one pass a minute) puts the newest kept production build on each of his devices the moment it is back, iPhone first between the heads-up notices, never older over newer (#1921), never Debug; builds 286-292 never reached his iPhone because each release tried it once while he was away. install_target now holds a per-device install lock shared by every release run and the watch.

## 2026-11-06 18:48:35 EST — scribe `7aacb0efcbfa97ddd7fd174d78a9c92c1060758f`
Fix (#1955): at his Stop a thread's waiting agent posts go as one card in one write (the first answer's id and quote, every answer whole and in order under its time and author, the later ids in its tag so they still resolve), oldest thread first, and the waiting notices as one notice; one answer in a thread goes as before (green aaf75440a, ADR 0137 section 6). The real queue of 34 waiting during Recording 389 replays as 8 cards and 1 notice, not 27 and 7; the mirror is installed from it.

## 2026-11-06 18:38:43 EST — scribe `240f80b4f2eeae90a26c0a6188d6ee17e6e6ac2e`
Changelog (#1946): the entry for ad126b2cb and its progress entry; the plan's claims released; #1945's progress entry says build 293.

## 2026-11-06 18:37:44 EST — scribe `ad126b2cb20e2751fc610cb4aa0a9bacaa7414ad`
Feature (#1946): the Watch's Diagnostics shows This recording while a recording is on screen: its newest line and how long ago, up to three clock stops with why and whether Scribe was behind, and when Scribe was last behind (WatchRecordingDiagnostics over recordingContinuity(now:)); pictured on watchOS 27 simulators, 40 mm and 49 mm; What's New build 293 also takes #1945's lines from 292.

## 2026-11-06 17:51:07  — scribe `65947ddbdab6ad4ab2586a987ac740d1b5d5942e`
Changelog (#1945): the entry for f6a766618 and its progress entry; ui-watch-1945 releases its claims (plan amendment 2 at 7f5f9099f claimed CHANGELOG.md and PROGRESS.md).

## 2026-11-06 17:49:12  — scribe `f6a766618b01a8492d189566e8dcad9be5136468`
Fix (#1945): on the Watch the live words fill the screen under the clock and follow the newest line, and Stop and Pause hide while it records until a scroll (crown or finger) or a tap brings them back for 4 s (WatchLiveControls under Recording; WatchSessionHeader; the words' bottom margin 8 points either way after the first after pictures showed no word on the 40 mm with the buttons up). Pictures on watchOS 27 simulators, 40 mm and 49 mm; Debug app +248 KB.

## 2026-11-06 17:47:43 EST — scribe `59a66dfcb48fa557519b799a47dd6bbeb76e0151`
Fix (#1455): the pre-plan check never calls a stale copy of the rule store clear: partial (exit 6), with "stale: N minutes, K of M rules" on its verdict's line; the store is asked again after Instant's own retry time (4 tries, 20 s) before the copy; the mirror's store read is 3 queries, not 24, and its rate-limit refusal carries the retry time; agent-run starts a partial check's agent and treats a verdict it does not know as a check that could not run.

## 2026-11-06 17:25:32 EST — scribe `39371ea3c7c3485b3a93bf852a407c859c9e77fa`
Feature (#1926): the notification watcher (scripts/notification-watch, installed as ~/Scribe/tools/notification-watch with a 10-minute LaunchAgent): every notification he gets counted from the records each sender and device keeps, repeats, bursts and sounds while he records found, each judged by his own words, fixes ranked by what they remove; read-only. Audit audits/2026-11-06-notifications-1926.md: 566 from midnight to 17:00, 80% check-ins, 53% repeated before #1925 and 4% after.

## 2026-11-06 16:53:11 EST — scribe `9a411337f58385abdeb14ccdb151fb8ba9675b83`
Feature (#1946): the Watch's Diagnostics data: RecordingContinuity and SceneHistory (SharedModels) say how a recording runs against real time (its newest line on the capture clock, each clock stop with its cause and whether Scribe was behind, the behind stretches, the phone link); the list records each scene change and gives recordingContinuity(now:). The screen rows go to the UI lane (#1393).

## 2026-11-06 16:38:49 EST — scribe `4a2c93bb2e436f5a5aa780405aac3adda0b8089c`
Feature (#1946): scribe watch recording [N|id]: how a Watch recording ran against real time, from this Mac's own copies: the last line, every stretch where its clock stood still (the capture gap and the minute samples), its cause, Scribe behind and suspended, the microphone restarts and their refusals, the audio a stop holds, the phone and server links, late deliveries, speech outages (Recording 389: 14:46:02-15:18:46, another session took the Watch's microphone while Scribe was behind; nothing was recorded).

## 2026-11-06 14:24:14 EST — scribe `db846c75e00e3e3a8a52cf05b833af8dc35cbf02`
Cut (#1803): Scribe 0.1 (289) from main after the Watch cut; CURRENT_PROJECT_VERSION 288 to 289 and build 289's plain block. 289 reached the iPad only; 291, cut after it, was distributed by App Store Connect at 72.64 MB on Apple's figure.

## 2026-11-06 14:21:54 EST — scribe `1307e03805d2f9c236aeafabc4e7faf992d73e04`
Fix (#1803): the Watch app leaves out the language-model adapters and the design playground it never ran (2.1 MB: AnyLanguageModel, JSONSchema, EventSource and the playground's pictures), and an upload stops at 287's 75,184,353 bytes on Apple's figure, the smallest size App Store Connect refused (ITMS-90389).

## 2026-11-06 12:41:15 EST — scribe `6fa8b987152b8bc18a7101e85fd1128509e1502c`
Fix (#1803): an upload stops only at a size Apple refused on its own figure; Apple distributed 286 at 75,018,081 bytes, so a first line at 75,000,000 was taken back before any upload used it.

## 2026-11-06 12:28:26 EST — scribe `f3d3c3e4f2a628279175df285fc84940a624c1f8`
Fix (#1803): every TestFlight upload measures the Watch app with Apple's own ipatool (the largest thinned variant, the figure App Store Connect reads) before anything leaves the Mac; our old count read 533,516 bytes high (the universal asset catalog).

## 2026-11-06 14:33:43 EST — scribe `f4db33d59fe974192967b6c4f52d9021c6de6f27`
Cut (#496): Scribe 0.1 (290) from main: every agent row the app saves names its owner (the stamp the owner-scoped rules need on every device); CURRENT_PROJECT_VERSION 289 to 290 and build 290's plain block.

## 2026-11-06 14:26:21 EST — scribe `9bbeab8cadc8be1e08e12918d137886729345d71`
Feature (#496): agent rows name their owner: the app (ScribeAgentOwnedRow at every agent write) and scribe-mirror (planPost, planLink) stamp ownerUserID, the mirror's new threads and responses name their recording; the backfill script (applied 14:38, 16,742 rows); ADR 0136. Rules unchanged until every device runs it.

## 2026-11-06 13:22:34 EST — scribe `2e81eb2eac90945a05e70948ffa404a21716725f`
Feature (#496): the nine agent tables carry an optional, indexed ownerUserID (ADR 0136), pushed to production 13:21-13:22 with drift 0; and the agent-tables matrix (six kinds of caller, red 259 of 372 under the old rules).

## 2026-11-06 15:37:56 EST — scribe `42a4f400d` (plan), `a1ed2555bd6591353a12fa1f6255cf8025c27a64` (pin); its changelog landed by `7318751e5`
Fix (#696): Scribe pins instant-data-swift 1.9.79 in its ten pin files, so the shipped library can verify a held write against the server's own rows and complete or discard it; Scribe calls none of it yet and no screen changes. The next cut carries it.

## 2026-11-06 15:06:42 EST — instant-data-swift `e48ab65d` (red), `9d26d2ca` (green), docs `339ca746`, release `ae2c6b99f0337a2e2c0f2c8349f688f5d09e1899` (v1.9.79); its changelog landed by `1fd335e9`
Feature (#696, criteria from #134): a held write (a retained mutation whose local cache effect is unknown) is verified against the rows the server's own answer carried, never this device's view of them, and settled only on that evidence: completed when the server holds every value it set (or a later accepted write of this device set it), discarded when it never left the device or the server refused it, otherwise kept held with the reason. Each settlement records its verification beside the kept row; the body is never touched. Upgrade guidance: docs/held-writes.md.

## 2026-11-06 14:39:01 EST — scribe `6b138f0e6eb1bad96fdcc5908983388f14c5f5b8`
Fix (#1931): a paused recording's rows show in the order they happened (rows at one recording moment by the wall clock, then id), so a picture taken during a long pause lands at the bottom where he looks; the photo watcher's lines carry #1931 (what Photos added and where each went, the comparison fallback when PhotoKit cannot describe a change, waits over 5 s, drops, refusals); scripts/perf/paused_pictures.py reads a recording's pauses (Recording 384: 4 placed, 4 on the Mac 8 to 35 s later).

## 2026-11-06 14:13:01 EST — scribe `26c61a7c671a82f0148e424749e55789e93ed526`
Fix (#1607): a recording's whole chapter pass counts chapters where the talk changes, in a short recording too (rule 3's usual number an hour is not a target): Recording 387 (7.5 minutes) got 1-2 chapters from the first new whole pass where the old made 3, now 3 in each of three dry runs, and Recordings 348 and 344 keep 16 and 8; reinstalled on the laptop 14:12; the first live recording under the new writer (388, 28 s) got no live chapter.

## 2026-11-06 13:55:40 EST — scribe `b74cdccc76a775ea6df66233f30e49e789cc7217`
Fix (#1927): the current recording bar on every thread and every other sheet a recording, its playback or the root opens (one covering placement in Styleguide, the list hands its bar down, each sheet lays it with one modifier, a test fails for a sheet without it); Jump back closes the sheets in front.

## 2026-11-06 13:41:54 EST — scribe `14803b415c46e0fde48a66864b22ac20e7f1898e`
Fix (#1607): a recording's chapters name a stretch of thought and idle talk gets none: a chapter holds at least 4 lines, 40 words and a minute in the live and whole passes (fold_short), and both Grok questions say not every line is a chapter and a title is never one line restated or a list of what was said, with bad and good example titles; dry replays on Recordings 348 and 344: live chapters 7.3-15.7 to 1.4-2.1 every ten minutes, one-line chapters 14-23% to none, restating headings 76-89% to 0-33%; ADR 0106 decision 9; installed on the laptop 13:41.

## 2026-11-06 12:57:38 EST — scribe `9208d1d81` (red), `829ebe905` (green), `720ca9c5c` (red), `21cb8de73` (green), docs `3a5c58aba`, landed by `3a77163be8582e2fc21bb1d45b7e9ab7924d4bac`; changelog `10d49d0b4` landed by `b33b1e5d6`
Fix (#1515): the one-time sweep after build 218 ran on production. The clipboard clear reads each window again and empties only what the plan exported, and both restores put a value back only where its row holds none. After a backup and a rehearsal with its restore on the throwaway app: 0 of 889 recordings, 838 transcriptions and 73 shared recordings hold a build copy, 1,159 values are reached through their link, 640 of 640 clipboard copies are rows, and 99 windows stay for his Vision Pro on build 188 (#1936). Leftovers #1936-#1941.

## 2026-11-06 12:52:10 EST — scribe `fbb336062` (plan amendment 3), `625d088ba` (pin 1.9.78), docs `a029e8f34`, cut 286 `cd9015528`, landed by `7861108a3a1f965e9675b2fe3c960e63279fcf26`; changelog `693083e77` and the audit `f519016fb` landed by `9f3255e8d`
Fix (#1916): a long recording without its sound on the Mac gets ready to play in two reads in a row, not five (instant-data-swift 1.9.78), and Scribe 0.1 (286) carries it. On 286 Recording 370 (7 h) was ready 3.4 s after its copy was found and 366 (12.8 h, unfinished copy) 6.8 s, both on the first try (285: 10.3 s, and 366 on its third try); a busy-client harness went from 11.0-12.0 s to 6.0-6.3 s at every length. Both still fail while a slow write acknowledgement replaces the Mac's live session (measured, filed as its own defect). The audit: audits/2026-11-06-mac-longplay-1916.md.

## 2026-11-06 12:52:10 EST — instant-data-swift `b42666e7` (red), `4294224f` (green), `fa809f1c` (ADR 0021), release `020518a4` (v1.9.78) landed by `acb99685`; its changelog landed by `ac6913f7`
Perf (#1916): a player opening a progressive media stream waits for two reads in a row, not five: the first refresh reads the URLs a player asks for first alongside the listing, and a finished stream read under 2 s ago is not read again. Mini jobs 1916-lib-red2 (the four new or restated tests fail), 1916-lib-green2 (17 reader tests pass), 1916-lib-media2 (42 tests in 3 suites, 5 in 2).

## 2026-11-06 12:47:55 EST — scribe `c12f58f511fc0782cab00568ecae0c766f224f20`
Fix (#1932): the performance page's exporter reads every build's release tag, app/vakyume/<marketing>+N (build 1 is 1.0+1) and build 78's scribe-0.1-78, as ADR 0135 (#1934) names them.

## 2026-11-06 12:36:42 EST — scribe `40a82667376d5e1bbab05387e336faf7872d81e9`
Fix (#1932): an issue reads as landed only by git (Scribe's commits between builds; instant-data-swift's fix commits between version tags, carried by the first Scribe build that pins that version), never by the tracker's live landing builds, which differed from read to read; the ledger's row keeps its column order.

## 2026-11-06 12:22:39 EST — scribe `c787cce336933a1e6ba9c72c2a2d291f75790a6d`
Fix (#1932): every number in the performance page's data has the same keys (value, minutes, isFew, note, url, or a reason), so the Foldkit page decodes it with one strict schema.

## 2026-11-06 11:46:31 EST — scribe `481d24d972679d3675dbb2cb16ce28098d0713fe`
Feature (#1932): performance.pisspoursoftware.xyz's data: scripts/perf/performance_export.py writes one file per build and device (every metric over recording minutes, minutes not recording and canned runs, with its minutes or why it was not measured) and every performance issue's evidence (proven on a device only from docs/PERFORMANCE.md's new evidence table), run by the metrics LaunchAgent after its watch every 30 minutes.

## 2026-11-06 10:25:31 EST — scribe `40511255a2646bd1804ac472b90ae49586900bbd`
Fix (#1917): Stop seals the words of every final line, never fewer than the running count, on the recording and its transcription, and a gap fill's last line after Stop seals again (Recording 370's row said 552 of its 30,059 words: its take restarted its tally at zero on a relaunch); every recording's stored count was recounted from production and the short ones raised (231 rows for 210 recordings; none of 885 short after).

## 2026-11-06 10:17:32 EST — scribe `31008edbc4b56efa89db1d3ee484cf7ddf97ec2d`
Fix (#1920): an amount typed with a decimal comma ("0,001") is refused instead of read as en-US grouping, which sent a thousand times the amount meant, in the app, the terminal and by voice; and (#1899) a Solana private key or BIP39 phrase inside a longer copied text is removed from what the clipboard capture records, the rule the agent-chat uploader already follows.

## 2026-11-06 10:00:56 EST — scribe `509f23fd8` (red), `af991f2cf` (green), docs `7798bb41f`, landed by `d5b8ff1fef6ebdc817bdda04555dd18542a9a0c3`; its changelog landed by `7b1937a84`
Feature (#1925): an agent's check-in tells a piece of work's story once, at the top of its thread (the quoted request with its link, what the agent took it to mean, the fix, the issue it is recorded as), and each later card there says only the work's name, linked to that card by an app link that draws no preview box, then what is done and what is left. What the thread already shows is read from the mirror's thread file, so a story not shown, or one that changed, is told again in full. Before: 56.1% of check-in characters in 25 threads repeated a line already in the thread. The agents guide (rule 4a, the core template, the listener's cards) and FEATURES.md item 43 say the same.

## 2026-11-06 09:55:34 EST — scribe `696e87299` (red), `c92fefda1` (green), `096240402` (pin 1.9.77), docs `4a214225e`, landed by `0c604b8bb0fc1928637cd908031151582e549186`; cut 285 `9f19fc70e` landed by `3a27192d0`; its changelog landed by `22a241647`
Fix (#1916): long recordings play on the Mac from their compressed copy. instant-data-swift 1.9.77 lists a copy longer than 64 segments from its last 64 rows, read by their derived ids, where it read every row 500 a page before AVPlayer had a playlist (811, 4,203 and 7,695 segments: 2, 9 and 16 reads; on the Mac AVFoundation gave up after 20 s on every retry). A copy that still cannot load says so in plain words with Scribe's next step. Mac mini jobs 1916-app-red, 1916-app-green and 1916-pin-check pass as stated.

## 2026-11-06 09:55:34 EST — instant-data-swift `b04dd179` (red), `5645a2ec` (green), `215a0f87` (ADR 0021), landed by `56f92176d783a9fad1722bda3985d9b6b4dab9b0`; release `7da79e35` (v1.9.77) landed by `0dad696c`; its changelog landed by `275c7af6`
Perf (#1916): a long progressive media stream lists from its last rows, read by id, and a break is found by splitting: reads grow with a stream's breaks and the logarithm of its length, never its length. On streams not read for a while the server answered 64 rows by id in 171-315 ms where the last 64 by streamID and index took 0.9-6.6 s. Census of a live app's 221 streams: 212 on their grid, 8 broken only in their last two segments.

## 2026-11-06 09:27:01 EST — scribe `1fd8ecc60` (red), `677e5187d` (green), `35b43b598` (harness test), `ca3478dee` (fix), `925c4572f` and docs `03ce433e5`, `92a3226b3`, landed by `007fd4336fe201d7e911858d973db2004a25b0db`; its changelog landed by `32cd3ffef`
Perf (#1878): the debug overlay's left bar (iOS 26+) draws its words in parts with UIKit and Core Animation's render server changes Installed For's milliseconds on a 30 s schedule, as the right bar's stamp does (#412), where a TimelineView drew the whole line 30 times a second (build 270's trace: SwiftUI's display link 51.2 ms/s of the main thread). Same words, font, color and 30 changes a second. Simulator harness 27 of 27: main thread TimelineView 57.79 -> 1.05 ms/s (idle 1.13).

## 2026-11-06 09:24:28 EST — scribe `34402ed0b0353089c58b03dadf14db597f206270`
Docs (#1901): the iPad's first canned-audio profile (build 284) in docs/PERFORMANCE.md and audits/2026-11-06-ipad-profile-1901.md: five of six stated hypotheses held; during speech the recording screen hitches 2.3 times a second from the sidebar rows (#1923), each store action's SwiftUI update, the build bar ticker (#1878) and a closed threads panel (#1924); long recordings do not play on the Mac (#1916).

## 2026-11-06 09:06:54 EST — scribe `df7afcb16f863d8a5da89a92d826e3aa330ed795`
Diagnostics (#1726): the phone's decisions.answer.sent line names the point its tap wrote (agree, disagree, yes, no, or none), because the Mac's round fills a missing point with no note and the row alone cannot say who wrote it; Decisions home 18 of 18 on the mini. A debug line only.

## 2026-11-06 08:56:17 EST — scribe `9b7e8d4fc651deb95d9566d7f554f838b7dc22c8`
Security (#1899): the agent-chat uploader removes Solana private keys and BIP39 recovery phrases from every message and tool call before anything is saved (a key inside any text, matched by its own public half so transaction ids stay; a phrase by its checksum); the #1899 audit records the measured mainnet test, both transfers final.

## 2026-11-06 08:48:43 EST — scribe `d3f2cee7349f0f3d22b240bb5598593c63c4ebf5`
Fix (#1914): the Mac mirror keeps a slow Instant socket instead of killing it: a socket still connecting is not judged, Instant's 5 s server pings count, an open socket is replaced only after 10 s with nothing, and a deadline that ran late behind a busy loop reads its socket first (since the #1826 fix: 79 replacements in 21 bursts and 5 restarts in 21.2 h; each new socket was judged 5 s after it was made, before it had connected).

## 2026-11-06 08:37:48 EST — scribe `6f65c21236b5ee661a7782ee4d3c216d5f7dbd2c`
Test (#1726): a measured answer end to end through the real Instant client and rules on the throwaway app bd40c50a (DecisionsLiveTests): the phone's tap on Agree reaches the Mac as agree, a changed mind to Disagree moves it, his own words alone clear it (the library's nil clears the attribute on the server), and a Yes keeps the yes-or-no scale's point; 2 of 2 passed on the mini (3.079 s and 11.313 s). Test only.

## 2026-11-06 08:19:33 EST — scribe `b4018ed42ffdd3568780eb03c2ae820ec25fbe79` and `cfa5d40e7f192c6bd8d0f2c1515f6f0a8f6d956d`
Xcode previews for every UI module (#1684: a library product per module, AGENTS.md preview steps; a real screen renders in 17-20 s after an edit) and the pause rows' laptop pictures (#1807).

## 2026-11-06 07:11:02 EST — scribe `67c56465ac8cd66d78f70350dbdc019d94bf940b` and `0208edf303866d7d538ddcd13118668b6f998ed8`
The calendar of recordings opens from Calendar beside Recording Map (#1908, slice 1b), and the logger's Instant lane is its own target, so 21 modules that only log stop building the Instant library (#1393, his "SPM modularization for quicker build times"). Both checked on the mini.

## 2026-11-06 07:04:02 EST — scribe `b0eae999580254e47d7883ab1170873549c53dbe`
Feature (#1898): a spoken send's recipient that names no speaker whole is read by the voice model against the people he can pay (only a reply made wholly of listed names counts), and the send always asks aloud (ADR 0113 amendment J); the voice-command audit measured 276 of 424 ordinary phrasings for the 53 voice commands on the on-device model, and found that all 82 of his speakers' names made it refuse the question as an unsupported language.

## 2026-11-06 06:55:46 EST — scribe `629c10b2fb29e5aaf77baebb556020af11fe2bda` (#1885 red `83240766d`, green `69e564a0e`, `efd09acfc`, `b805e53d9`; #1902 red `ac281e0a1`, `6b159e2ee`, green `732510743`, docs `4c9ddf1a0`), its changelog `1a482edf7`
Each screen he opens while recording is a link on the live timeline, and each action he takes is a plain-words row (#1885, #1902). The link to the screen in front is derived from navigation state, the inverse of the opener; a screen he stays on 2 s while the device records lands as a screen row that opens it again, and it prints its web link when a web page opens the screen. Each gesture of his while recording is one action row in the action's own @Doc words with its message URI (ADR 0007): @DocumentedActions now adds a DocumentedAction conformance and keeps #if around a case's arm, and a walker reads the deepest case. Production's validKind gained screen and action. Final run on the Mac mini: every touched suite passed; the only failures are 15 tests that fail on main without this change.

## 2026-11-06 06:50:02 EST — scribe `f7446b4a2b3a6028cf2e8e51096b1e97eed09317` (red `c1f7efca6`, red `6cdbb5a19`, green `1f54b6b36`, docs `e83fbd399`), its changelog `4271b94b81373daf04dc367b8a9ea891cde9f205`
Fix (#7): a recording made on the Watch takes the next number of his library, never "Recording 001". The Watch never followed his numbered titles, so it numbered from its 12-row window (3 of his 8 numbered Watch recordings were 001). The iPhone now hands its ten newest numbered titles to the Watch in the WatchConnectivity application context (versioned, written only when they change); the Watch counts them for the next number and the duplicate rule, and a 1 it guessed moves once it learns an earlier recording (ADR 0132). App-only; no library change.

## 2026-11-06 06:31:35 EST — scribe `1c2580ee3e5efb6391390fae4106476077c151f4`, `57b9b1e51385ff5ddb376e37d22f92d3d33f7f3e`, `587d4819d96740854cdfb12c75c83036e79314e7` and `29c995363fc8ffdc72a5e4390c48ddd4a5ca339d`
His iPad drawings and P1 asks (#1393): the photo viewer swipes again after a zoom (#426, UI test on an iPhone simulator), the frame strip glides after a flick (#1911), the Recording Map groups close recordings into counted pins and names each once (#1909, RecordingMapCore), and a calendar of recordings as its own module (#1908, RecordingCalendarFeature; its button follows). Checked in one combined mini run.

## 2026-11-06 06:13:39 EST — scribe `5643c95ac1527332673583dc8fee621403bbb947`
Fix (#1380): a launch iOS makes in the background with a take still capturing (an install on the locked phone, a background task) says at once that the mic waits for Scribe: the Live Activity keeps the take with an alert and the outage notification goes out once, under a background task (at once when locked, else after 5 s behind); AppFeature shows the same wait until the restore continues the take; a second background launch alerts nothing new.

## 2026-11-06 06:01:40 EST — scribe `79d0abb1c5bc602615505538515aa51c8df41068` (red `b496e942e`, green `630c2be71`, red `8d2e576ce`, green `92122314b`, red `f60defe11`, green `7320a2624`, green `11e79462e`), its changelog landed by `2aff1e850ee3fda4a316d81b28598742560d72e5`
Feature (#1899): `scribe wallet import` takes a Solana private key from the Mac clipboard into the login keychain (halves checked, cleared after, address printed only); the CLI signs on mainnet under SendAuthorization.terminal after printing what it is about to sign, `--from` names the paying key; Scribe records a copied private key or recovery phrase as a note, never the secret. Tests 61/61, 89/89, 42/42, 7/7, 9/9.

## 2026-11-06 05:49:20 EST — scribe `cbe78f6dfc9cad219dae5d9f36a7aaf04742ae7c`
Fix (#1907, #1865): the share scrubber hides only what is private: every app's rows through the text pass with only the found words filled, small pictures, maps, codes and faces whole, no capitalized-word guess, no times or dates; on his 22 uploaded broadcasts 4.2% -> 74.5% of the pictures' text readable; a fixed must-redact set of fake identities passes (recall 100% in every medium, 98.7% of mundane words kept); clips read their audio in one query per stretch and wait out Instant's rate limit.

## 2026-11-06 05:29:53 EST — scribe `8e4124ddf7a04f86d6ac6c145a71633da7dcb605`
Fix (#1309): a launch's timeline line ends when the recordings list's first page has come, so a launch with nothing to restore says when its list came (diagnostics only).

## 2026-11-06 05:28:05 EST — scribe `83971a8342853ebe35b9a618ead1b0bad4ce54e6` (red `c2ded1b48`, green `b127a1033`), its changelog `5d8723bd9e4bec9419874271d9369d0ad18105a9`
Feature (#1890): the phone side of "the Mac offline is a state, not an error": a Mac that missed twelve beats (a minute of the mirror's 5 s beat; twice the worst healthy beat sampled, 29.5 s) reads "Offline since" a time in gray in Settings > Listener and "Mac offline", then "Mac back" for a minute, in the home screen's At work, and only while the phone's own heartbeat to Instant answers (one round-trip read of the account's freshest daemon every 15 s while those screens show, bounded at 5 s, never a write); otherwise it reads unknown and says why. 70 tests in 4 suites passed on the Mac mini, 17 of them new.

## 2026-11-06 04:53:50 EST — scribe `7b8b78534` (red), `27f44fd70` (green) and `79a9f9e9b` (docs), landed by `d33e1fecb9d2be5930d6f850205f844c2180c44b`; its changelog landed by `043d7a676`
Perf (#1877): the storage walk (20 s after launch, then every 10 minutes, and Settings' Measure Now) places each file by its top-level folder's path prefix instead of standardizing every file's URL; the same sums. Before on the phone: a median of 2.2 to 5.3 CPU-seconds per walk (energy ledger, builds 272-277); the mini: 3,000 files, 60.7 ms to 26.6.

## 2026-11-06 04:53:50 EST — scribe `ce55b9e69`, landed by `22721a928c31adf8a9c93c889044f10dc69fdab7`
Test fix (#1878): the layout harness compiles again: CaptureHotPathExercises.swift imports AudioCaptureClient, where #1900's 75452c2ac moved AudioLevelMeter; every harness test build from main had failed at its line 274.

## 2026-11-06 04:14:44 EST — scribe `f73be2c2c67561a2476694c6ce9eea659cd1f4d2`
Fix (#1886): Start or Resume Recording that reaches the app before its scene is active waits for the launch restore and resumes the paused take, where it started a second recording.

## 2026-11-06 03:49:32 EST — scribe `2ab915ae38cf0b341de4018ff02deecd768b3d12` (merge of red 39f113f68, green dcafc0d90, red 50a2de69e, green 02a6a5643, fix ed85d7d21, docs 13e41baf8, cut f2411a509)
Feature (#1183): the Voices choice holds from the moment it changes, mid-recording: the voice gate reads the account's choice at every microphone buffer (pulled by the capture's own loop, #488), the system-audio lane never starts under Only Me and follows a change, the paused microphone reads it too; ADR 0097 amendment B; cut Scribe 0.1 (279).

## 2026-11-06 03:43:17 EST — scribe `e377c8238` (red), `10173297f` (green) and `f4256c665` (docs), landed by `dbf4891361f039e570b7f5a255b73eaae5524b90`; its changelog landed by `56b343827`
Tooling (#1903, #1849): the agents-guide installer installs only origin/main's guide. It fetches, fast-forwards the live tree (~/Sync/worktrees/skills-live), copies origin/main's committed files, links every harness's guide skills into the live tree, and refuses before any change a source behind origin/main, dirty in what it installs or holding unlanded changes; its old default, the shared checkout, was 1,444 commits behind and would have rolled every agent's guide back.

## 2026-11-06 03:24:16 EST — scribe `8cd5a80485a74aab4337b47f9bf797779704c754` and `74f8ec2c38dd89b404b8410066fcbb8c8b96cd04`
Batches 4 and 5 (#1393: #1689 #1758 #1718 #1790 #1742 #1780 #1719 #1672 #1791 #1687) and the pause marks (#1807, P0): Catch Up asks his questions first, wallet transactions open, panels resize by hand, question drafts show in full, sideways frames show whole, agent pictures join Photos, a broadcast's ended row plays its recording; each pause shows in Lines and Playback as Paused and Resumed rows derived from its gap. Checked on the mini together (failures match main's). Landed by merges 8cd5a8048 and 74f8ec2c3.

## 2026-11-06 03:05:17 EST — scribe `b9958eab8ddeac4b2bdf767e24826d5e3621cd1c` and `08b17d1e2c483bda27df87953e656e88429850be`
One Playground (#1673, #1642, P0): the drawer's Playground is the one home; Settings' ten labs join it (PlaygroundLab), its first screen lists what is being tried now above what is built, each lab one tap away, and Settings' row, "open playground" and scribe-shared://settings/playground open it. Green on the mini (the Playground's suites; seven AppFeature tests fail on main as well). Landed by merge 08b17d1e2.

## 2026-11-06 02:58:41 EST — scribe `ee75c7036` (red), `cfc9b4a24` (green), `61422b71e` and `d57a47553` (briefing red, green), `78906c954` (docs), landed by `5724740894ff8c7bf7305b63df163c52738cb58e`; `852bad055` (guide) landed by `10902369fa5ca9d2a0c1ab8ad0edb6ba83bad297`; `85c343a99` (red) and `4f2b98aec` (green) landed by `a5074071a9ec9e9c86917b2bd56fc9ed6579f693`; its changelog landed by `b7dfcfe2e`
Tooling (#1903, #1904, #1899, #1910): agents' check-ins for Michael come in four parts (his words quoted by the tool from the issue's first mention with the link to the moment, a summary, the fix he named or the one assumed, what is done and what is left), and commits that only keep the books post nothing, by his typed words of 2026-11-05 22:50 (decision 78c94abc); a mirror's "send it again" keeps a check-in. His rules went into the guide with his words: four parts, five whys for Yyyyy, no babysitting, the Point-Free way for every feature. The withdrawn wallet rules left every guide (logged on #1899).

## 2026-11-06 02:39:20 EST — scribe `3aac2b95f` (red), `7c6c2c555` (green), `5a9619636`, `900a42000` and `7ef3e1c48` (tests), `f66955c74` (docs), landed by `4430d666255805b587f7c9b676360f63c1ea8c25`; its changelog landed by `17d65c87eec01bf701d3fd143e3677700ccb04c8`
Investigation (#1897): App Attest for Instant entities. Signing and checking each change need no fork: the phone signs an RFC 8785 record of the change with an Apple-vouched Secure Enclave key and any reader checks it offline (scripts/attest/change.mjs). Hosted Instant's rules cannot hash or check a signature (a sha256() rule is refused at save) but hold a signed row to its shape, 19 of 19 cases on a throwaway ephemeral app (scripts/attest/hosted-rules.mjs); a forged assertion of the right length passes them and the reader refuses it. Refusing at the door needs the fork (#1805). Audit: audits/2026-11-05-app-attest-instant-1897.md; every next stage is his decision.

## 2026-11-06 02:33:17 EST — scribe `75d2983d6f065b3e23b9edc0747e374044e798d5` (red), `99ebad557ed48dd006faab0156bc7acdbac5d9b6` (green) and `c4fd440c46a967f9263069d2ecd94de30b6b7375` (docs), landed by `485f0949c749881bc4046d2fcd3af513d4503dbe`; its changelog `07dbd865e`, landed by `e4b3a94d1`
Fix (#1905): the decision log and the feedback store key an entry by his words, not the message they came in: a typed entry is its message and the words it quotes, a said one its first and last line. add on words an entry holds is a retry (exit 0) only when it asks for nothing the entry lacks, and a refusal (exit 1) naming the entry otherwise; before, "already kept" with exit 0 swallowed the second and third decisions of one message. Entries made before keep their ids (found by their words); nothing is rewritten. ADR 0103 amendment; decisions-door 29/29, full mirror suite 1254 of 1256 (2 vocabulary failures are on main).

## 2026-11-06 02:20:07 EST — scribe `58c28762a` (red), `968b14704b6454140f3b5c2dfea9a7dda12c0ccd` (green) and `1ecc0ef98fb05f611502027f475acf666d3978c3` (docs), landed by `120ea85cfc00fe01f1ef70887ecc903d2cb20a94`; its changelog `9dab7997b`
Tooling (#1728): a simulated recording run. scripts/scribe-mirror/simulate.ts builds a trace of a recording's inputs from the mirror's files (the recording device's navigation, each line's final, where each line really landed); ThreadLandingSimulation replays it through the app's own TranscriptThreads reducer in a Store with every dependency controlled (no network, Instant, live recording or audio) and reports each line's landing beside the real one, so a proposed rule names the lines it moves before it ships. Three whole recordings replayed: 7,786 of 7,789 lines land as they really did; the other 3 were said where the phone's navigation log dropped a change (#1896). ADR 0130; no app code changed.

## 2026-11-06 01:52:45 EST — instant-data-swift `2d1b2f8f1a2b958e250ab5237073cc01143034c9` (v1.9.76); scribe `ea75c0dfe9e13c4ad2ff2f58966026a175adb022` (pin), `b893e49bfa5abc250525cbc9215454287031720a` (cut 276) and `7ff13da3a` (its change log), landed by `8f89a6c1edb1626beeb25895f3d4ff64bad51dcf`
Release (#653): instant-data-swift v1.9.76 (tag on 2d1b2f8f, record docs/releases/v1.9.76.md): a write its own save claims is measured by the body the save encoded, not encoded again (#1517), with #1523, #1648 and #1513 tests. Scribe pins it in its ten pin files (the installer's tests: 141 pass) and build 276 carries it (Nothing to see; whats_new.py check --build 276 passes); its install, b276-install-653, is queued in main's lane behind 275's. Not yet measured on a phone.

## 2026-11-06 01:43:16 EST — instant-data-swift `b3b819b4` (red) and `26943d43` (green), tests `9b792550`, `9930850a`, `a5c21032`, `e153cf39`, `ae138f67` and `0d89c144`, landed by `20a076bd59473f853a60563cb215abd46f541001`
Perf (#653 #1517 #1523): a write its own save claims is measured by the body the save encoded instead of being encoded once more (a pending write with no server id or confirmation source is its own stored body, and the projection is used only when it kept every operation as written); with #1523's receipt-after-echo test, #1648's todo-seed hop pin and #1513's page-window test restated for 1.9.73. Mac mini job 653-h-land-check, release, same job, v1.9.75 against the lane head, the 150 s recording exercise (225 writes): a write's save with its claim 3,922.7 -> 3,042.1 us (-22.4%), the write side -18.8%, every metered library operation -4.8%; the whole debug bundle (1,737 tests) failed only two tests that fail on main without it (a listed actor-hop pin under load, and the frame decoder's speed ratio, 0.3346 against 0.33).

## 2026-11-06 01:39:02 EST — scribe `67e082995df5f420abbe5aa9c77112aca0bfe084`
Fix (#1381): a paused take that Record asks for at a launch (Start or Resume Recording) continues before the recordings list's first page, as a capturing take already did.

## 2026-11-05 22:05:33 EST — scribe `987a1ff2e`, `95a097541` and `e4c0dd9ac` (green), landed by `f952771ffe270f6f39dddd14252760b420c92fdb`; its changelog landed by `ae378a74b`
Feature (#1727): a post on his line goes into the thread it belongs to: the thread the agent names, the thread his line is in, the chat open in front when he said it, or the one the cheap model reads as the same subject, else a new one, saying why (ADR 0131); the app's answer cards lead with his lines since the thread's answer before it; five recordings replayed with the real model went from 209 threads to 106 (audits/2026-11-05-threads-weave-1727.md).

## 2026-11-05 22:04:06 EST — scribe `2a14aea63` landed by `75186433d`; `3fdc33c42` and `4bc2ea96d` landed by `07902ec5b`
Tooling (#1646): a check-in sender whose folder is gone still posts (senders run in the home folder; an exit 1 is a refusal only with the mirror's answer), after two waiting check-ins were wrongly filed as refusals when their agents removed throwaway worktrees (both resent and delivered); and agent-progress-check shows each agent's last check-in for Michael and flags 30 minutes without one on every harness (scribe-f3's go at 21:49): 16 running agents read at 22:02, no check-in gaps.

## 2026-11-05 21:54:53 EST — scribe `cfb4bfbc24ca1430d1c25e9f7c94c74ce4707406` and `701eb66aa651d1b42189355f279af8f25b72fbc0`, landed by `316a191f5edfb03f1c6e6267e9881bd87b2410fe`
Fix (#1808): a delivered compressed copy whose row this phone's store cannot decode is read from the server (bounded at 5 s), a row no source answers for is CompressedCopyState.unread and Stop's scan waits on it instead of sending the WAV, #632's continued copy reads its row the same way, and every stop-audio decision logs what it tested. Build 272 sent Recording 370's whole 2.42 GB WAV five seconds after its copy's row said finished on the server. Gate on the Mac mini: red fails 5 of 6 new tests, green 95 of 95 in 6 suites, three runs.

## 2026-11-05 21:45:26 EST — scribe `32ff3bb50a45290b7df398a2e44c1eadb9841714`, its changelog `b7420236ee24de15420c043ff772e7d0bde66b93`
Fix (#1890): the Mac side of "the Mac offline is a state, not an error": the health watch no longer tells Michael the Mac mini is down when the laptop itself reached no host (the mini, the Cloudflare API and Instant all silent; it did at 19:24 EST with the lid closed), and the mirror appends one line per gap of over a minute between landed heartbeat writes to ~/Scribe/logs/mac-offline.jsonl, with why (asleep, the lid, failed writes, a stall). Node tests 70/70; installed on the Mac at 21:39. The phone side lands after its tests.

## 2026-11-05 21:37:10 EST — scribe `7bab2142f8a1669ff0cd040ccccfaa994bfd9e43`
Perf (#1422): a bench for the recording screen's child-store fan-out (Tests/RecordingListFeatureTests/RecordingChildStoreFanOutBench.swift) and the recording-screen audit's section 8 numbers: 11.11 us a child store an action (Mac mini, debug); by the bench and a device trace, the five always-live child stores cost 0.03-0.33% of a core, so the views stay as they are and TCA 2 (#1626) is the lever. Changelog 1e0dc5a24.

## 2026-11-05 21:30:12 EST — scribe `ff3cf1d9c` (green) and `4ef37ed5f` (docs), landed by `7274207718982e4101bfdc7125dca2954cb11e40`; `8a8cb0877` landed by `55857b6f5`
Tooling (#1646): agents check in with Michael in the thread where he asked: scribe commit requires --checkin (one plain sentence, at most 25 words, no issue numbers, hashes, paths or code) and posts it after the commit lands; scribe checkin posts one without a commit; the thread comes from the issue's newest mention (his lines' thread), else the thread one agent message names only that issue in, else the issue's own thread; one post per thread and agent every 5 minutes, the rest merged into one list, never dropped; scribe-hooks reminds an agent-run run quiet for 30 minutes and holds its end once. Installed 21:23; 6 agents checked in within 2 minutes, 5 in the thread on his own lines.

## 2026-11-05 21:17:03 EST — scribe `79c2da6e3a561b86ad1d1cf13e202a9ee7a13c8c`
Fix (#1847): the Watch shows a live recording whatever the speech check says, and the Watch's check ends within 5 s with Try Again (a late answer still lands, the newest check wins, leaving the screen ends the wait); the Mac's ready no longer waits for the stand-in engine's check.

## 2026-11-05 21:12:59 EST — scribe `e3231c2f57dea80502de1fc561c5408755e30419` and `a15735e7e8e128c0b2171ecaba4b194e71bdb23c`, landed by `71a2f5fbec3d86532749f707aa0b62a0cb4bc0ed` and `fee64c0a7f4ae40af4f1cdc9886a0d5d567f7e84`
Test (#1809): two RecordingAudioStreamTests that raced the take's forwarding task now build the earlier launch's unfinished copy themselves (segmenter and writer, forwarding awaited): anUnfinishedCopyInTheSpoolIsWaitedFor read the spool before the copy's first record was stored (.none for .encoding), and aCopyBegunBeforeTheAppClosedFinishesAtTheSweep's sweep found no copy begun and timed out at 30 s. Found by #632's post-landing check; on the Mac mini 4 of 10 suite runs failed before, 0 of 50 runs after. No source change.

## 2026-11-05 21:01:06 EST — scribe `72e49b0e9b60dd03f4be83ba7f5cb7e873bbda13` and `bd7de0c960a29c81a330fc6beb1db9ee7a1e732b`
Tooling (#1684): agent-run --xcode-mcp gives a UI agent Xcode's own MCP tools (xcrun mcpbridge, RenderPreview among them) and no other connector, kept on --resume; install.py installs xcode-mcp.json; AGENTS.md says how a UI agent renders a #Preview on My Mac. Xcode trusts Claude Code since 20:50; a probe preview rendered in 34 s for the whole call. Landed by merge bd7de0c96.

## 2026-11-05 20:51:30 EST — scribe `e01c8a4104836b9df0e93a81e3bddce219b52ce0` and `b85102a1556ca82e3d7c1ed7867dc170fdc31903`
Feature (#1726): an answer to a yes-or-no or agree-or-disagree question is stored as that measurement: asks.measure (yes, no, agree, disagree; indexed) beside his answer on the question's fixed form, the view kind agreeDisagree, an option's point and measureOf; the app's write, the door and the round keep it. Production schema and rules pushed first (drift 0); landed by merge b85102a15; ADR 0118 amendment.

## 2026-11-05 15:56:59 EST — scribe `fe6fe7f2d091963ae7361259219f2cb6ac1db596` and `599c318fdf365305df54c6e988e753d57e2c6143`
Fix (#1129): pin instant-data-swift 1.9.75 (tag on 2eba5915) in Scribe's three packages and their Package.resolved, the installer's expected version and its tests (141 pass), and two docs; landed by merge 599c318fd. A prune batch now names and times the phase it holds Instant's gates for, and a batch held 1 s or more logs live-query-results.prune-batch-slow; the next cut (272) carries it.

## 2026-11-05 15:57:32 EST — scribe `555b81160e331e1b17038efd71f69d546eb113c3`
Audit (#1647): asks audit, third run: 340 asks in Recordings 359-370 and his typed messages since 11-03 checked for an issue, his priority and an agent; at 15:46, 51 open P0s and 19 with work left and no agent; five priorities raised to his words, #1821-#1825 closed as duplicates, 13 asks filed, an ordered start list on #1647 for the commander (audits/2026-11-05-asks-audit-1647b.md).

## 2026-11-05 15:54:06 EST — scribe `da68d2af79e388bf6f992b13e55465cbe969c6c1`
Fix (#1851): the mirror takes the agent id tools/agent-run gives every agent (claude-code/NAME@account) as it is, at every scribe command that names its agent (toolbox, flag, reminder, reply, status, link, notify, settings, listener): one rule in agents.ts (a plain name as before, or words joined by slashes with an optional @account, at most 120 characters) replaces eight copies of the 1-40 letters check, and the decision CLI, faq and preplan stop rewriting the name. Found by the #1845 audit: every toolbox command an agent-run agent sent was refused. Red 9fce5c25b, green cfa2393bf, changelog 5c4f84e32.

## 2026-11-05 15:53:10 EST — instant-data-swift `598067f9de84c203d1b6d5e1cb00e7a0fdda765d`
Merge (#1129): main (a #1848 ledger line) into v1.9.75's release commit after main's push lost a race, so the commit the tag names is on main.

## 2026-11-05 15:52:21 EST — instant-data-swift `2eba59159479cd3de67f03c8a92a1df8a5b93c7e`
Release (#1129): v1.9.75, tag on this commit: each prune batch names and times its phases in both gates' reports, a batch held 1 s or more logs live-query-results.prune-batch-slow, and the memory release after an unload is its own phase; build 270's iPhone prune held the operation gate 10,888 ms with no phase named.

## 2026-11-05 15:51:49 EST — scribe `2aa3c2595599ffb9392e06dd60e26e4fdc074550`
Fix (#1848): a take continued at a launch numbers its lines after the saved ones (its row carries the live transcription's counts), and a local read's two-second bound returns at two seconds even when the read waits in the library's operation gate.

## 2026-11-05 15:49:02 EST — instant-data-swift `fe1e8fddc402ea80e628a02d3f255c434900dbf6`
Fix (#1129): a prune batch's memory release after an unload (#1500) is its own phase, release memory, so a slow batch's notice names it apart from the SQLite apply.

## 2026-11-05 15:49:02 EST — instant-data-swift `8b6898adb92be34793d4f2169f1fbb433764b7cb`
Test (#1129): the prune-phase tests restated to #1500's unload in place (24 results unloaded, none removed) and expecting a release-memory phase.

## 2026-11-05 15:49:01 EST — instant-data-swift `5a8da3a8dcf788b9ca34929e9d35a92ee70ec0a5`
Diagnostics (#1129): each prune batch names its phase in the server-apply and operation gates' reports and times it; a batch held 1 s or more logs live-query-results.prune-batch-slow with each phase's ms and its counts, to name what grew in a Mac's 4.5-13.1 s holds.

## 2026-11-05 15:49:01 EST — instant-data-swift `d7f704c1375c1248846dbc916fa1a4b547ab5625`
Test (#1129): a prune batch holds its gates without naming or timing its phases (4 of 5 fail on their own sources).

## 2026-11-05 15:43:47 EST — scribe `c63d5a1e3d46f237c226fe56c7175c896e7b9ef9`
Fix (#1827): a recognized song's now-playing card moves with the song until 15 s after its last match, then stands where the song was last heard until it leaves 40 s after (NowPlayingProgress.holdsAt); an item of Your Mac's catalogs, which predict no place, is placed from its newest match at the hearing's end, and past 16 hearings from the hearing before the last, so a film no longer runs at twice its speed (Recording 370's card read 1:36:21 for a film last heard at 1:34:02). Display only. Red 68c6c72cb, green 09a47a113 (mini: NowPlayingCardTests and RecordingNowPlayingTests pass), changelog 89d61b224; What's New build 272 (next) 9df3b1f11.

## 2026-11-05 15:42:41 EST — scribe `e0f5cec24024d6e9fa6b32e622a49b6d56a99d2d`
Fix (#645, #331, #583): one clock. The recording clock that stamps screenshots, photos, frames and events waits for the microphone's first buffer after Record, Resume, each capture restart and a continuation, then reads audio.wav's length there and runs from the first sample, so pictures sit beside the words timed on the audio; recording.clock.audio-began logs each start's correction. Changelog e4fc73519.

## 2026-11-05 15:30:04 EST — scribe `aa770bc67a084dd8a8ae39866d90d41a9dfaea47`
Fix (#632): a recording's compressed copy delivered to its end and then continued (Continue Recording) goes on where its stored stream row ends, through instant-data-swift 1.9.74's continuing: (pinned here), only on a device that holds the recording's audio; before, the copy started over at 0 s and the whole recording was encoded and stored again, each re-sent row refused by the rules. Red 6c18b1423, green 37782fff6, guard adb3ffe78/73779a5dc; gate 632-app-redgreen (red fails 2, red2 fails 1, green 20/20 RecordingAudioStreamTests); landed before the queued land check 632-pin-check, at Michael's "rip it up". FEATURES.md 24 and 1 kept. CHANGELOG 00b809472.

## 2026-11-05 15:30:28 EST — scribe `bee056c24fbfc30447b1d25cdb065e06077259d6`
Perf (#1006, #1381): a recording's lines this device holds and the pages that answered show at once under the playback's loading row until the whole transcript arrives; on iOS the launch line's scene activation is UIKit's.

## 2026-11-05 14:28:45 EST — instant-data-swift `a7223eadeac0fc92a20e0aa16997d8c2de767f81`
Release (#632): v1.9.74, tag on this commit (the landing of agent/claude/perf-audio-1223: red af95eb36, green 418ff841, comments b52f2870, test reads 1a2ed1b9, release record 82cd08ad; its CHANGELOG entries in eb6d4266): InstantProgressiveMediaWriter takes the stream's stored row (continuing:), so a progressive media stream delivered to its end and then continued stores only its new segments instead of starting over at index 0 (whole stream encoded and stored again, every re-sent row refused by the app's rules). Gate: Mac mini 632-lib-redgreen (3 new tests fail at red; 31 + 5 progressive media tests pass at green); the app's side in 632-app-redgreen against this branch in edit mode (red fails 3, green 20/20). One source-compatible API addition, no storage change; carries 1.9.73.

## 2026-11-05 15:01:59 EST — scribe `5ae0405d4df59d07794238615fbb50e84ca91e31`
Audit (#1845): every remote control driven on his iPhone (build 270, Recording 370): 22 of 22 screens open by scribe toolbox app.open, handled by the phone a median 1.42 s after the send (n=30); only Recognize Songs can be set remotely (#551); stuck coming back from a sheet (#1850), on the agent name (#1851) and on the rate limit (#1852); audits/2026-11-05-remote-controls-1845.md.

## 2026-11-05 14:28:39 EST — scribe `f9102d64820fba1fbd7f99ac3db92f23aee7da75`
Perf (#507, #1422): the microphone's level reaches the root store once a capture (its first level, which #363's live playback waits for), and the 1 s clock tick reads the newest level from AudioCaptureClient.currentAudioLevel for the Live Activity and widgets. Build 253's ledger had the level running the root store 29.3 times a minute at 4.24 ms each for that one reader; the 2 s gate goes. Red f2c0dcd4b / green 4ea7b4243, tested on the mini by build.sh 507-1422-redgreen (red fails the two new tests, green passes nine suites). Also the recording-screen audit's sections 6-7 (the comb's rest replayed over Recording 366's audio: 96.1% / 93.3% of quiet time). Changelog 9568c6715.

## 2026-11-05 12:42:24 EST — scribe `1ee34a07357f` and `98ee7dce38ad`
Fix (#1837): listener-rotate reads Claude Code's own limit turns in the listener's transcript; two within 15 minutes start a move to the account with room (never one in ~/Scribe/listener/never-move-to, seeded with pp) or end the dead session so its Monitors stop, recorded on #1598, with one notice sent only when no recording is live; at 5% weekly (not 0%) the listener is asked once to hand itself off. Also the scribe-agents skill, ADR 0129 part 2 and READMEs.

## 2026-11-05 12:42:24 EST — scribe `aa0370d13e44`
Feature (#1835): scribe-hooks, a Claude Code mod installed for every login, acting only in Scribe's repos: a raw git commit or push is denied with the way through (scribe commit / scribe push, tools/scribe-commit: the pickup record first, then git with Issue, Session and Turn trailers); failed builds and tests, kills, out-of-memory and a saturated Mac become findings; a turn that committed without a next step is held once (2 extra requests, measured); PreCompact and SessionStart carry the pickup record across a new context.

## 2026-11-05 12:42:24 EST — scribe `39c3545962ed`
Feature (#1835, #1836): ADR 0129, the pickup record in issues wip --step written by tools/pickup-record, tools/pickup-list ranking unfinished work cheapest to finish first, the commit-msg gate with a tracker outbox and the --commit cross-link (instant-data-swift and foldkit run it as git config hooks from ~/Scribe/tools/git-hooks), agent-run --session-id / --pause / --resume from the record, and agent-progress-check's pickup, transcript and account checks.

## 2026-11-05 11:28:42 EST — scribe `f531a6944e0ba3250ad93e7ec018e41e8bded943`
Fix (#1276): a take continued after a relaunch rejoins its live room instead of writing a second key the server's set-once rule refuses: the launch's list shows the projection's row (no liveRoomKey) and the take continues before the first page (#1381), so its first beat minted one (build 269, Recording 370, refused at 07:39:08). openRecordingToContinue takes the store row's key, else the key the device session's live capture now keeps. Never derived from the recording id; permission-gated joins wait for the Instant fork (#1805, #1834).

## 2026-11-05 11:22:59 EST — scribe `da554c8d85a48824c25a9887fa8c5cb13c51c725`
Diagnostics (#1826): the Mac mirror counts its requests to Instant's API by endpoint with the 429 refusals apart (status.json instantHTTP) and logs each minute in which Instant refused any (instant.http.refused), to aim the post-restart rate-limit fix at its cause.

## 2026-11-05 11:22:59 EST — scribe `85efc65b25187c97b0681a1ba23ab1de85430d3e`
Fix (#1826): running is not receiving: the mirror's heartbeat carries its socket's newest message from Instant and open queries; scribe state says NOT RECEIVING past 30 s with queries open, and the listener's watch prints "mirror not receiving from Instant ... audio still arrives" and "mirror receiving again".

## 2026-11-05 11:09:25 EST — scribe `041904fa6cd7aee2f247da448ff35f9236aa8d25`
Fix (#1833): the listener and the 5-minute sweep read his screenshots and copies: the sweep puts non-frame images (with the phone's description once analysed) and clipboard copies between his open lines by time, the listener watch prints each copy, screen-broadcast frames stay out unless he points at the screen, and the scribe-listener skill lists every input each reads. Installed into the Mac mirror (two CLI files, no restart).

## 2026-11-05 11:06:33 EST — scribe `543c9aec1c48713379b23564c39975c3b9248623`
Fix (#1826): the Mac mirror's replaced Instant socket opens a new client: @instantdb/core's init() caches clients under a key its shutdown() never deletes when neither URI is named, so on 2026-11-05 1,253 replacements got back the shut client, opened no socket and replayed cached results while no line arrived for 2 h; now both URIs are named, a shut client handed back gives the process up, any socket message counts as alive, failures back off with full jitter, and 6 failures or 120 s unproven while Instant answers HTTP exits 75 for launchd.

## 2026-11-05 10:24:32 EST — scribe `2b48f8cee451826973f3c263dc88f8a2cf5c42ec`
Fix (#1771, #1779): the device's voice learner hears new recordings' summaries after the app's root view is built again: the engine's summaries go through RequestMailbox (#1751), a stream per learner run, instead of one AsyncStream that ended with the first run; the runs open at once share one set of label readers, stopped by the last to end (a run's own readers outlived it). Red on main and green with both fixes in one job (1771-redgreen2: the second-run test 5-s timeout on main, 0.018 s now); changelog ea8bf803a. Found in code; not measured on a device.

## 2026-11-05 09:47:47 EST — scribe `258073f5e0ea9c253167cb7da14432d9845202c6`
Test (#1662): the welcome's and the drawer's layout-harness pictures on iPhone and iPad (17 references), recorded from main as landed; run 2 passed against them, and the harness build compiled every welcome file for the iPhone simulator.

## 2026-11-05 08:33:12 EST — scribe `9b407749d9ac41e052896ef96765d5d30eac7865`
Feature (#1662): a stranger's first minutes with Vakyume: the welcome before Recording Setup (the speech model's download at once with its progress, made by one person, the Mac tool, a spoken-feedback demo, five quests and a free month with no price), the drawer's Getting Started, Send Feedback and Share Vakyume with Friends, and the feedback door (feedback.pisspoursoftware.xyz behind Access, the intake that files each piece as untrusted data, the vakyume-feedback skill); green on the mini, every welcome file compiled for the iPhone simulator.

## 2026-11-05 07:15:45 EST — scribe `75ff7eb10846298abee8dfbb2a7a232f18096c4e`
Fix (#1226, #1424): the energy ledger's GPU time is nil until the kernel's counter moves (1,507 of 1,507 rows read 0 on 2026-11-04 while MetricKit bills 1,598-3,669 GPU-seconds a day), and one minute's row is made at a time, so two calls at a scene change cannot write a 2^64 ns row; mini job 1226-ledger-redgreen: the old sources fail the three new tests, 70 tests pass; changelog 07eec9800.

## 2026-11-05 07:12:14 EST — scribe `07f1223a650cc66cd37b5719fab7b02a4b8d729a`
Cut (#1679): Scribe 0.1 (269) from main: select text in Notes and Expand Selection to Here (0b3e35ca4); CURRENT_PROJECT_VERSION 268 to 269 and build 269's plain block.

## 2026-11-05 07:08:38 EST — scribe `0b3e35ca4acfb56486fac5537f886216bb2a1ee3`
Feature (#1679): select text in Notes with Lines' selection (its paragraph stays one attributed string, each line found by its UTF-16 range), and Expand Selection to Here, first in every line's and paragraph's menu while words are selected, grows the selection up or down to the pressed word; one decision for both reducers, logged; a selection belongs to its view.

## 2026-11-05 07:04:20 EST — instant-data-swift `49e090c79c87c3504f160359370ba2bf7eebaff1`
Release (#1109, #1513, #1116): v1.9.73, tag on this commit: a server refresh compares only the entities it changed with a stored result's rows, its save takes the translation's limit; the second set (schema index, cascade sources, socket UTF-8, plan dependencies, frozen and filtered pages).

## 2026-11-05 07:04:10 EST — instant-data-swift `9d76a581f8c15105bf29f8b6291306b5327ccff2`
Landing (#1109, #1513, #1116): the receive lane on main (with v1.9.72's record). Gate: Mac mini 1797-recv-merge-check and 1109-recv-testfix (22 tests in 3 suites passed, debug, 07:03); E03 64-line refresh 5.89 -> 5.22 ms, the echo 3.95 -> 3.64 ms CPU a write.

## 2026-11-05 07:04:10 EST — instant-data-swift `417f0442f34385c8c49d83986fdf2f55667f49af`
Merge (#1109, #1513, #1116): the receive lane onto main after the memory lane's landing: the nested-limit pass reads a schema indexed once, the cascading links kept with it, a socket frame's UTF-8 in one pass, observers keep their plan dependencies, frozen pages skip lines past their cursors, unlimited ordered pages read their filter's rows, a refresh compares only the entities it changed with a stored result's rows, and its save takes what its translation limited.

## 2026-11-05 06:14:41 EST — scribe `e944cd4d40bfbde20ae7c60f793cbd97152a748c`
Fix and perf (#1809, #1812): a compressed copy whose encoder fails at Stop (AVAssetWriter -11819, Recording 366) is finished as it stands or from the WAV by a fresh encoder, so the phone no longer uploads the whole WAV on top of it (4.43 GB once); the launch sweep finishes a copy begun before the app closed; the iPhone streams to Your Mac as AAC-ELD at 48 kHz 48 kbps (Opus cost 2.33% of a core; AAC-ELD about 60% less encode CPU at the WAV's gold-set WER), Opus or linear16 for an older Mac. Gates 1809-redgreen and 1809-green2 on the mini: red fails, green 17/17 and 29/29.

## 2026-11-05 05:44:14 EST — scribe `7d2fc7319b414bcb8e17df3fcd8b1acc6b413355`
Performance (#1423, ADR 0128 amendment 1): the recordings list's page holds no row being recorded; the rows stamped active come from a small query of their own (at most 24) and join the window inside its range. Before (build 253): an idle recording minute restated the page once, 149.4 KB, on every device holding the list. Proved on the throwaway app: a duration write restated the old page 115.9 KB, the new page never, the live rows 4.3 KB. Gate liverows1423-green3 on the mini, 211 tests in 22 suites.

## 2026-11-05 05:21:27 EST — scribe `913d11e8b0978d3eecc21cb27ba2d605f3bd7d5c`
Performance (#1423): the home screen's At work tile reads the agents' rows without their work (InstantAgentStatus.tileQuery: owners, order and limit of the board with ownerUserID, agentKey, name, state, heartbeatAtMs, stoppedAtMs), and the sheet reads each agent's work only while it shows. Before (build 251, home screen in front 30 min): agentStatuses/60 restated 152 times, 148.9 KB each, 45 MB an hour; 89% of the rows' values were workJSON. Gate atwork1423-green on the mini, 41 tests in 4 suites.

## 2026-11-05 05:20:05 EST — instant-data-swift `e5a96d824577c2a885ba63949e30f2d32485613f`
Release (#1500, #1145, #1165, #1107, #1149, #541, #1104, #1105): v1.9.72 tagged on e5a96d82, from the landing d7dcf707: memory in proportion to what is on screen; docs/releases/v1.9.72.md. It carries 1.9.71 (#1796) and 1.9.70.

## 2026-11-05 05:19:34 EST — instant-data-swift `d7dcf707a501bd6edac050033037df37728d961d`
Landing (#1500, #1165, #1145, #541, #1104, #1105, #1107, #1149): the memory lane's tree merged with main (with v1.9.71, #1796). Gate: the two-hour replay +15,102 -> +1,380 resident facts and +9.2 -> +2.7 MB of heap an hour (Mac mini, release, same job); Job `1797-1500-fixtests` (Mac mini, 2026-11-05 05:01-05:14, the whole bundle at `6779994f`): 1,700 tests, 3 failing, 2 new: `InstantLiveQueryCompactOwnershipTests`' pinned digest, re-pinned from that run in `d7dcf707` (an unloaded page keeps its ownership rows: 22,178 -> 22,778 answers), and `InstantLiveFrameDecodeTests`' timing ratio, 0.366 against a 0.33 ceiling (0.374 at `518b7418`, 0.323 at `f504ed51`, 0.325 on the sync lane's tree): it times a pure frame-decode loop no commit here touches, read as load (inference) until an alone-run A/B after the landing says otherwise. The merge of main with v1.9.71 (`6ed41621`) conflicted in two history headers only and lands without another whole-bundle run; main's new suites run on the landed tree next.

## 2026-11-05 05:19:33 EST — instant-data-swift `6779994f96819085ac943768eceda55035d058d7`
Fix (#1500): the store's own prune marks closed results as the runtime's does; a collection after an unload counts, and moves the store revision for, the facts it deletes from disk.

## 2026-11-05 05:19:33 EST — instant-data-swift `74e65b5697f6b46b589447b559eb5c3fa7e8fcc7`
Fix (#1500, #303): a bounded prune batch unloads closed results within its triple budget, so a write waits for one batch's release from memory, not every closed result's.

## 2026-11-05 05:19:33 EST — instant-data-swift `518b741820e93af604b41515f9ef71016d94d7d6`
Perf (#1149): a launch finds the entities it loads in the loaded results' ownership rows, in the facts' read, instead of reading each result whole and binding every entity id. E07 (Mac mini, release) with #1107: 54,720 -> 9,728 resident facts, 24.9 -> 9.0 MB retained, 234 -> 59 ms.

## 2026-11-05 05:19:32 EST — instant-data-swift `83446b22895178fb48240d5774afb9cf4cc0c97d`
Perf (#1107, #1149): a launch keeps the newest ten stored results loaded (upstream's preloadEntryCount) and unloads the rest where they are; each reloads from disk when its query subscribes.

## 2026-11-05 05:19:32 EST — instant-data-swift `f504ed511371e9e392264c1dce0cd1496022dcfd`
Merge (#1104, #1105): eviction reads only the file records it names, the storage snapshot counts copies in SQL, and a file record is read from its columns and json_extract instead of JSONDecoder.

## 2026-11-05 05:19:31 EST — instant-data-swift `cfd74320e5cac5e195a1482dffcc33b4948b3257`
Merge (#1165, #1145, #541, #1500): a write reads what memory lacks from SQLite first (#1165), a residency sweep releases from memory the rows no result owns, no write waits on and no observer shows (#1145), a closed live query's acknowledgement entries go (#541), and a closed query's result is unloaded where it is instead of copied whole into another table (#1500).

## 2026-11-05 04:52:42 EST — scribe `93a3aea0699741886ffd5986012003ff7c877f2a`
Test (#1716, #1674): snapshot references for batch 1-3's pictures, drawn on the laptop: the now-playing card per device, the picture sizes with Small, and playback's pinned name.

## 2026-11-05 04:52:22 EST — instant-data-swift `7bac40a2433c935b8831733374c18e136231dc07`
Release (#1796): v1.9.71 tagged on 7bac40a2 (ledger 50f2b61e), landed on main as da110d5d with the lane's a5b5174d (merged with main as 5f848b89, ledger e56d179e): a waiting refresh-ok loses the results a newer one restates, a one-shot read waits while the connection works (up to 30 s) and survives a socket's death, live.receive-summary measures the follower's lag, a registration names its query in the gate's phase. Mac mini 1796-check2: reds fail on their own sources, green 99 tests, bundle 1,691 tests and 0 failing; the writer-and-follower test's worst lag 40,313 -> 13,469 ms, newest line 29,502 -> 1,500 ms.

## 2026-11-05 04:52:22 EST — instant-data-swift `da110d5d72d774469c67a91fb64f943fd058f8ba`
Fix (#1796): landing da110d5d of agent/claude/perf-sync-1796: a tablet following a live recording showed it about six minutes late and failed its reads as "Network or live transport failed"; its applier took every frame in arrival order, superseded list refreshes included, and its one-shot reads failed at a fixed 5 s behind it.

## 2026-11-05 04:26:08 EST — scribe `7061c0e936b14e4a3c9929d5290a2e7050e84113`
Plan (#632): 2026-11-04-perf-audio-1223 amendment 2: a delivered compressed copy that is continued goes on from its stored stream row (instant-data-swift's writer takes the row, release 1.9.71; the app passes it when its spool has none); plan-only landing before the app's red/green (agent/claude/perf-audio-632).

## 2026-11-05 04:24:44 EST — scribe `68700800966db84caafbbf91b238fa8cdc616710`
Perf (#1309, #1381, #1470, #1474, #1006): one launch.timeline line per launch; a capturing take continues before the list's first page; an unread session waits for its read; the store opens again at the unlock; every page of a recording's lines is asked for at once.

## 2026-11-05 03:11:22 EST — scribe `70f1d35d5bcd57fdc15ed23f6fb26b2b33d01e4d`
Tool (#1781): scripts/perf/metrics.py --trend charts each query shape's receive CPU per build (refresh-cost.py's estimate by bytes; the recordings list 6.3-28.9 CPU-s an hour on builds 246-253) and reads net.instant.firstAnswers, the time to each query's first answer with its triples, once the phone's ledger carries it; derived on the Mac, nothing new per refresh on the phone; changelog 85bb8846e.

## 2026-11-05 03:02:03 EST — instant-data-swift `90eba2ee456b7c0d01c4ea94ea56742d755c75b5`
Plan (#1781): 2026-11-05-perf-metrics-1781, the URLSession socket times each add-query to the add-query-ok or add-query-exists that echoes its client-event-id, by shape, with the answer's triples, once per subscription; claims and channel (red ec0f3c52, green c8ba0995 on agent/claude/perf-metrics-1781, proof queued on the mini).

## 2026-11-05 02:39:45 EST — scribe `3dff2d02bfa6a828c68ecf88c1cff3e43f4311e9`
Feature (#1777): the voice-print backfill hears a recording whose storage keeps only its compressed copy from the copy (Apple's decoder, the segments a span needs; red/green on the mini, 9/9), not deployed until storage keeps only the copy (#1798); the audit's measured result: the Mac's WAVs 71.93 GB to 0.12 GB (about 68 GB net), every kept WAV with its reason; findings #1800, #1808, #1813; changelog 6f4868fd5.

## 2026-11-05 02:34:45 EST — scribe `9e4aa3f827d203c7ff5dc3e2f1396ab66dea6fd7`
Fix and diagnostics (#1796): landing 9e4aa3f82 of agent/claude/perf-sync-1796-app: Playback forgets a live-elsewhere compressed copy that failed to load, so the next row looks it up again instead of keeping "Network or live transport failed" on screen (red 23a1c18fa, green 091e9eb1d); the diagnostics bridge forwards the library's live.receive-summary, one line a minute per device, the follower lag measurement (red 404b5bbe2, green fabc9915e); ledger bc8939057. Checked on the mini, job 1796-app-check (02:13-02:30): reds fail on their assertions, green passes.

## 2026-11-05 02:02:28 EST — scribe `f238975c540b8eb4f2d7d5062511b7d9f19f40b9`
Perf (#1083): the quick actions and recent recordings read only an older row's creation time before keeping it, and the body-cache test gives each of its two stores its own journal (follow-up to dc733eb20; tested alone in perf-root-1083-green2).

## 2026-11-05 01:24:40 EST — scribe `8afa49fd679d4e6348d737231f56ec2f9c4e60ef`
Feature (#1777): the phone's keeper counts a finished 48 kbps copy in storage that reaches the WAV's end (storage is to keep only the copy); the media scan leaves an audio row left to its copy alone, the detail projection shows its audio uploaded, and an Unnamed Voices clip plays from the stored copy when the row has no file; red/green on the mini (5 new tests, 64 pass); FEATURES item 24's keeper clause.

## 2026-11-05 01:13:51 EST — scribe `74f4f29da955b82e25fee2fa21acc79bcf447898`
Fix (#1652): agent-run --steer refuses a claude run whose claude process reads no inbox (started before the hook, 2026-11-04 12:53, or between attempts), so a message from the phone never waits unread while its box says sent; installed into ~/Scribe/tools.

## 2026-11-05 00:15:11 EST — instant-data-swift `7b3ee47d359be606fc535ab4321158c806a032ff`
Release (#1523): v1.9.70 tagged on 7b3ee47d (ledger 34458bef), from main 37790b67 (the lane's 6ff60ee9): the server apply's body pages and staging and the acknowledgement find a write's kept receipt by its stored bytes again; 1.9.69 looked them up by inputs it no longer kept. Mac mini job 1797-e, release, same job vs v1.9.67: acknowledgement 451.0 -> 457.9 us a call (1.9.69: 628.7), save + claim -17.0%.

## 2026-11-05 00:14:11 EST — instant-data-swift `37790b67ff25c70b7c8761147e475bbd712668aa`
Fix (#1523): the server apply's body pages pass their row's stored bytes, the staging keys the receipt by the bytes it stages, the supersession tail's check uses its row's bytes, and a supersession's lifecycle record takes its save's fingerprint; replayed writes are no longer fingerprinted again, nor a changed body at its acknowledgement.

## 2026-11-05 00:02:35 EST — scribe `a2be17609817b62d43ca392bf25915581f6fdd95`
Cut (#1083): Scribe 0.1 (262) from main after #1083's landing: CURRENT_PROJECT_VERSION 261 to 262, build 262's plain block and two stories (bb0e41534, landed as a2be17609).

## 2026-11-05 00:02:35 EST — scribe `dc733eb205523f53d55ee4a7d23d713556cff06a`
Perf (#1083, #1220): a root action does less: AppFeature, RecordingList and Recording keep the body their store's first action built (the running app only), the transcript reads the timeline window's stamp instead of comparing every settled row, an interim writes no copy of the rendered timeline, the voice gate is derived once, the quick actions, recent recordings and reply surface read rows in place; the stall watchdog reads the main run loop's passes instead of pinging the main queue twice a second.

## 2026-11-05 00:01:12 EST — scribe `41837b10bf7fe4730a2b49e95716bac5f7656821`
Build tooling (#1806): the installer stops a build when it stops printing, never for how long it has run. Its fixed 1,800 s per-build timeout killed 254's and 257's iOS builds and 257's Mac build on 2026-11-04 while they compiled at a 5-min load of 240-420 on a 10-core Mac, so the iPhone got nothing three times. xcodebuild and the Mac install script now stream through run_bounded_by_silence and stop only after 1,800 s with no output, naming the last line; --timeout is an optional total cap; a variant that does not build names the devices that get nothing at once. Build 259's longest quiet stretch at load 326 was 245 s. Changelog 7e95c2931.

## 2026-11-04 23:29:03 EST — scribe `a91a2dd449de59ec95219e26230713f42155aa1b`
Fix (#1730): the voice-memo import (scripts/media-transcription/recording_ingest.py, deployed to the mini with a backup) sends the whole WAV on its own thread while 8 threads (was 4) send the compressed copy's files, each once, one failure stopping the rest, and logs every step after the words with its seconds: batch 1 spent 39% of its runs on the WAV alone and 44% in a stretch its step log had no event in. What a recording holds is unchanged; tests 40/40.

## 2026-11-04 23:19:47 EST — scribe `b4925e799fae650bd6d184e5181f93660d0a792a`
Fix (#1585): with the account's owners known, the Mac mirror's per-recording query rides the WebSocket too and reads speakers by owner (production parity on five recordings), so its once-a-minute restatement no longer carries the 854 KB attribute catalog.

## 2026-11-04 23:14:16 EST — instant-data-swift `10f89d53ecc0f4bedd0f8d432451e880c3c74ac3`
Release (#653, #1517, #1523, #1142, #1648): v1.9.69 tagged on 10f89d53 (ledger 0840aa82), from main merge d3ed3c50 of the lane's job-C-verified 7773cfa5 with v1.9.68: a live write is claimed by its own save (no claim turn; its window goes out only on its session), one projected encode and wire fingerprint less per claim, receipts found by stored bytes, one deadline wake, same-millisecond writes keep their order. Mac mini, release, same job vs v1.9.67: save + claim 5,523.4 -> 4,208.3 us a write (-23.8%), write side -18.8%; the acknowledgement +43% from #1523's key, fixed on the lane branch (6ff60ee9) for the next release.

## 2026-11-04 23:11:18 EST — instant-data-swift `d3ed3c500b0e44a6a02cbcc66853da7e2fd7d24d`
Landing (#653, #1517, #1523, #1142, #1648): perf-send-1797's lane merged onto main: #1648 (reds 4b6117a5 5535f452, green 3ae5585b, fixes 74fea3ae 94a77045), #1517 (red db5e4365, green d5f4a7d7), #1523 (red d6b239f4, greens 1ef4aa2f 037012ec, fix bca8111b), #653 claim at save (red 096246e4, green 9691ee4d, fixes cdca7eb3 45f92924 2a3c78b1; session red c208d640 green 416ac3b1; attributes red 3e937899 green 7773cfa5), #1142 (red 21c16cfb, green 0adffc2e); the todo seed's pins cd8be798. Job 1797-c: whole debug bundle 1,673 tests, only the two seed pins failed (updated).

## 2026-11-04 21:42:51 EST — scribe `f45f81835a9fb957c316db48e0e8b6aa84e3b86c`
Fix (#1803, #1423): watchOS -Osize goes through OTHER_SWIFT_FLAGS ($(SCRIBE_SWIFT_PLATFORM_FLAGS_$(PLATFORM_NAME)), set for watchos only): xcodebuild read the conditioned SWIFT_OPTIMIZATION_LEVEL[sdk=watchos*]=-Osize from d763b77be as an unconditioned SWIFT_OPTIMIZATION_LEVEL for every target, so builds 255 and 256 failed every Swift compile and were stopped before any install; landed 701067213, changelog c524cbfb5. Correction to the d763b77be entry: its Watch app was not measured under the line then; the first build with the fix is 259.

## 2026-11-04 22:57:56 EST — scribe `9ee8cce493e42f74420213fdfd13e8371ab4de4d`
Tool (#1799, #1808): scripts/perf/metrics.py notes a recording whose stored audio is the WAV itself (a recording over twelve hours long kept its 4.43 GB WAV in Instant instead of its 263 MB compressed copy), with both sizes.

## 2026-11-04 22:42:16 EST — scribe `62345216cb4a737fec8f2f25b2979cefdda2b416`
Tool (#1799): a before/after scene splits speech by how much was said (quiet, light speech under 40 words a minute, talking): 251's speech minutes carried 132 words a minute and 253's 10, so the earlier like-for-like -22% was withdrawn; 248 -> 249 improved 20-36% in three matched scenes, 249 -> 250 did not move.

## 2026-11-04 22:30:02 EST — scribe `7a1600f1dc6daa9772f9262b17db6ee5ddc28a69`
Tool (#1799): metrics.py --compare and the build watcher lead with recording minutes matched by scene (in front or behind, the screen, speech) before any total, and fit Instant's refresh per final line (quoted only at r2 0.5 or more).

## 2026-11-04 23:00:13 EST — scribe `9306304bb32655f246486e91e5a79043ac613c17`
Fix (#1585): the Mac mirror reads a recording's attachments once and follows them through a window of the newest written and an ids-only query on the WebSocket, instead of restating all of them at every change (idle Recording 364: 3.09 GB in 31 minutes from the iPad's image uploads).

## 2026-11-04 22:37:49 EST — scribe `fb02550bbca1a2181574dbc28962356cf8168501`
Docs (#1422): the recording screen's audit (audits/2026-11-04-recording-screen-draws-1422.md, section 5) names what is left once the comb rests: the 1 s tick's 9.6 ms is the root's per-action cost (#1083's lane); the microphone level for the Live Activity is a root action every 2 s that the Live Activity's own throttle ignores (named next slice); the scoped child stores' fan-out is 2.1% of the main thread; behind Twitter at 14:01 SwiftUI ran 1.2 s of 32 s with no Scribe frame, the shape of the breathe effect 3c34c4b88 replaced. It records build 253's before numbers and why 254 and 257 never reached the iPhone (the installer's 1,800 s timeout at load 300, #1806). Changelog 2f84d72a7.

## 2026-11-04 22:37:19 EST — scribe `178ad0b239f9cd3801ba1fb6a3004135e33e9aea`
Fix (#1585, #1527): the Mac mirror's lines in progress and lines window ride an admin-token WebSocket, so a refresh no longer carries the 854 KB attribute catalog the admin stream sent with each (182 MB in 29 minutes with Recording 366 live); a probe every 10 s is their keepalive, and an unanswered one replaces the socket. Parity on production: identical rows.

## 2026-11-04 22:09:50 EST — scribe `73460479af02a0e8e8900cf3098289a76a96b92b`
Cut (#1652): Scribe 0.1 (258) from main after landing B of #1652; the build number 257 to 258, build 258's plain block and four stories.

## 2026-11-04 22:06:36 EST — scribe `03ed6805878ca87dcf03404ae55bb3c60a84a35d`
Feature (#1652): an agent's chat has a message box (agentCommands message-agent, carried out by the mirror through tools/agent-run --steer); a long-press holds or resumes a session's issue (Backlog, with the recording and moment noted on the issue); Agent chats sorts by most recent, cost or needing you and can show only agents needing you; an open brief shows his linked lines.

## 2026-11-04 22:06:53 EST — instant-data-swift `995043755a97f26d268100262c9ef91630579dbd`
Release (#1513, #1480, #1109): v1.9.68 tagged on 99504375 (ledger bd929885), from main merge 0df9d697: #1513 a final's publication splices the rows it reaches (red a0dee714, greens f8b7c453 428411d9; a final's publication p50 17.6-18.2 -> 15.6-16.0 ms on the Mac mini, materialized snapshots -43%), #1480 a restated result compared with its stored rows once (red 322c3993, green ca9dd8d2; 192 -> 96 rows read for a 32-line page), #1109 no identity set when the nested limit kept every fact (4fff7e5c). No API or storage change. Debug bundle: 1,669 tests, only the three failing on main since 1.9.64-1.9.67.

## 2026-11-04 22:05:06 EST — scribe `a4f2cd2860d765651d79ed491b1388cdc32c2801`
Tooling (#1776): build.sh's pass-over of an old waiter that leaves a free slot unused now counts only time it was watched (a look over 120 s after the last restarts the clock; live, a 5-min-old look passed over an old P0 waiter), and an old-code waiter's resubmit keeps its place from its own journal line (red e9ed47495).

## 2026-11-04 21:20:41 EST — scribe `896de971e768950b223ac290f9dc496c3252ec4c`
Cut (#1423): Scribe 0.1 (256) from main after the list's sealed summary (ADR 0128, #1423, #1195, #1506); CURRENT_PROJECT_VERSION to 256 and build 256's plain block and stories.

## 2026-11-04 21:18:33 EST — scribe `5c293a67a4551cc0fc67d368838ae9acd5b2a474`
Performance (#1423, #1195, #1506): the recordings list follows no line being recorded. A final links no preview slot and the list's page includes no transcriptions and no newest image (ADR 0128); Stop seals the two slots and the new recordings.wordCount (schema pushed, 550 rows backfilled with backup); a live take's row reads its newest two lines and count from the take or from two small queries per recording another device records, while the list shows in front; the map reads its pins' pictures while it shows, and an image's write leaves updatedAtMs to the heartbeat; a recording's chapters follow a live window of the newest 8 plus one read, with the drawn fields. Before (build 248): the page restated 144.8 KB 1,552 times in 88 minutes (0.98 per final), chapters 869 KB a frame.

## 2026-11-04 19:51:28 EST — scribe `d763b77be632f66cff4c1e419ae09ad433eabc9a`
Fix (#1803): the Watch app fits App Store Connect again (ITMS-90389 refused 249 and 250 at 76.1 MB, arm64_32): the Watch app and its widget link without their 3.66 MB of export tables, watchOS compiles at -Osize under -O device builds (other platforms keep -O), each production cut measures its kept Watch app and fails over 70 MB after every install, and each TestFlight upload measures its IPA and stops only at a size Apple refused; red b650b38c9, landed dfbdbceec, changelog 5a8d16af2.

## 2026-11-04 19:53:54 EST — scribe `3c34c4b88b2f1b4b78869e5689490cdd90ef693c`
Performance (#1422, #1502): the recording screen draws when something changed. The floating bar's comb visualizer rests in quiet: its TimelineView pauses while every frame a draw reads is too quiet to lift a tick past its 1-point floor (with VoiceOver on, too quiet to leave Silent), and the meter's new loudFrame wait wakes it off the main thread, keeping capture analyzing; on build 249 those identical frames were a third of the recording screen's main thread (SwiftUI's display link 16.0%, RenderBox's Metal render 16.4%). The Live Activity's excerpt walks back from the timeline's end instead of copying it every tick (162 ms a minute). The bar's record symbol breathes through Styleguide.BreathingSymbol (Core Animation) instead of SwiftUI's per-frame effect (the list in front turned the main run loop 161 times a second against the recording screen's 91 on build 248). Same pixels, same breath, same words; changelog 8ea93259e.

## 2026-11-04 19:44:13 EST — scribe `be00c65e31e95709c60f2fd7f35639a69b712210`
Feature (#1790): scribe decision amend says an open question's own lines again in what he can open (a WAITING line's file and line becomes whose note it was), adds drafts and links, keeps his words byte for byte and sends no notice.

## 2026-11-04 19:26:58 EST — scribe `29e42144ea489ae00b51387918ac04d910938010`
Fix (#1751): in-app requests outlive the app store's listener. Start or Resume Recording (the Action button), the Home Screen quick actions, the Live Activity's and Control Center's recording controls, the timers' Live Activity presses (#612) and Pause Playback each went to the store through one process-wide AsyncStream; the store listens in an effect of the app view's .task, and an AsyncStream finishes for good when its one consumer is cancelled, so after the view went away once every later press only brought the app to the front. A new RequestMailbox target gives each listener its own stream (the newest takes each request, the newest N wait while none listens, it never finishes), the four listeners run per window without cancelInFlight, and each link and control logs system-surface.request.sent (delivered or waiting). Red 1b7b4e81b and d2b992fec, test stub 8699bdd82, changelog 94ea7e627, landed as b8523e940; measured on the mini (1751-redgreen, 1751-stub).

## 2026-11-04 19:09:58 EST — scribe `5d7d280231a8ba7361e2c49712bbe47ef5c5fe4e`
Tooling (#1776): build.sh orders queued builds by their issue's P level (P0 before P1 before P2 and lower; the agent's flag only breaks ties; low last), read through build_jobs.py class (a 5-s tracker timeout, a cache every waiter shares, the last level or the flag when it cannot answer, P2 with no issue), aged one class per 3 h from the real queue time; waiters queued before the install keep the old code and are held back by a blocker and a gate; BUILD_QUEUED_AT only for a resubmit; reaps from one listing; holders yield to a higher class (green 5d7d28023, fix 349eab915, merge 67561d79d).

## 2026-11-04 19:05:28 EST — scribe `0995399f1af21ef05e7cca795a79f216760461cd`
Cut (#1674): Scribe 0.1 (252) from main after 003ca2598 (#1393 batches 2 and 3: the now-playing card that seeks Scribe Playback, Photos' own live, his UI asks); CURRENT_PROJECT_VERSION 251 to 252 and build 252's plain block and stories.

## 2026-11-04 19:02:41 EST — scribe `003ca259829bd367f79bf059a12caafcdb579008`
Feature (#1393, #1674, #1716): his UI asks from Recordings 349-365, batches 2 and 3: what plays now as a Lock Screen-like card whose bar seeks Scribe Playback on this phone through the App Group, Photos' own live, the New Message pill out of the way, the home card's last four sentences, frames without a gray flash, hold a thread's bar to mute, everything copied in one place, and a catch-up deck of unread answers; What's New build 252.

## 2026-11-04 18:41:26 EST — scribe `73987de4649214ee7190c750f1392f9b2ccf7e89`
Feature (#1790): a decision question carries the draft it names (scribe decision ask --draft) and a link to the place it names (--link, https or the app's own scribe-shared link), and refuses one that shows a file he cannot open; the WAITING gatherer names whose note a line was; the door's evidence link takes scribe-shared://.

## 2026-11-04 18:19:14 EST — scribe `e82bf7c56648ce3ea3465cb9aeabe6bb3d0219f9`
Tooling (#1799): scripts/perf/metrics.py prints his five metrics (size of the recording, size per minute, usage per minute, CPU per minute by state, heat) per build and per recording, each number with its source (energy ledger, a sysdiagnose powerlog read over unplugged minutes only, iOS hang reports, the recording's Instant rows), --compare A B with a scenario check, and --trend --write one row per build in ~/Sync/audit/perf-metrics/trend.jsonl; it keeps the collector's ledger lines by day (the 64 MB journal prunes). Nothing new runs on the phone (#1285). Red eb2d95791, green 808312e2a, changelog 538abc916; 39 tests.

## 2026-11-04 17:34:54 EST — scribe `a64e397d13287bd481ee16714c3b717824ce6a67`
Tooling (#1793): agent-run ranks the eligible Claude Max logins by the week most at risk of going unused (weekly % left per hour until that login's weekly reset, highest first; ties to more 5-hour left; no reset read after, by weekly % left), not the fixed accountOrder; the interactive login and --spare stay last; --quota says each login's place and why. Red 85aa7eef0, green c65c4d950, installed into ~/Scribe/tools 17:30; changelog c46543758. Live 17:31: pp (100% left, 11h28m: 8.7%/h) then halfjew22.

## 2026-11-04 17:10:48 EST — scribe `aa5b33a2e1e11700d6d5f29558393945dfe735ef`
Feature (#1592): "Scribe, stop recording" in the owner's own voice (a named speaker or a voice print without a question mark) stops the recording at once, in front and in the background: a fixed grammar reads the sentence, never the model (0 model calls a try, was 1 at 1.5 s median); an unknown voice is asked in front and refused aloud in the background; another person, system audio and Scribe's own voice never stop it; every try logs #1592. The grammar over 90,758 mirrored lines reads 4 as a stop, all real asks.

## 2026-11-04 16:33:42 EST — scribe `208757feafefb095b5cc838e03966b6f14e68980`
Feature (#1777): the Mac and the mini keep only each recording's compressed copy (phase 1): one range reader of it (Apple's decoder, only the segments a stretch needs, one encoder run at a time); the mirror writes no live.wav from the copy and keeps its index; the cutter, book_readings, transcribe-gap, the scrubber and the ShazamKit catalog read the copy; a window read from it is within one step of a 16-bit sample of the Mac's old decode (Recording 340); changelog 78089ecd3.

## 2026-11-04 15:33:30 EST — scribe `63b4869f2795682f37cbfc970a593aeab53ebe3e`
Cut (#1748): Scribe 0.1 (248) from main after the 1.9.66 pin: the full-rebase server apply no longer walks every fact for each pending write it replays; CURRENT_PROJECT_VERSION 247 to 248 and build 248's plain block.

## 2026-11-04 15:32:52 EST — scribe `0f0a41abd46903bab8a541a89e6bed30564b8b92`
Fix (#1748): pin instant-data-swift 1.9.66 (tag on df3ef358): the store's newest transaction time is kept in time-ordered counts, not walked (the replay scaling test 68.920 s -> 0.368 s).

## 2026-11-04 13:05:18 EST — scribe `090dcc070cd74903f17d30a12ea30514521c1d49`
Fix (#1616): behind another app, a microphone restart that iOS refuses right after a call's end, an interruption's end or an audio device change tries again 1, 3 and 5 s after the refusal, on the audio session the failed start keeps, instead of waiting until the app comes to the front (measured waits before: 28 s, 40 s, 71 s and 68 min); red and green on the build machine (nothing fails only in green, six fail only in red), the iOS app core compiled; changelog 1bbc83870.

## 2026-11-04 12:54:46 EST — scribe `b3d26898ef0ad770cb0994ea9bf09945734c1bf6`
Cut (#1652): Scribe 0.1 (246) from main after landing A of #1652; the build number 245 to 246, build 246's plain block and two stories.

## 2026-11-04 12:53:32 EST — scribe `a04d25dc032b1c9b0bd911c1aebde37198fa2070`
Fix (#1652): every page Settings > Playground pushes, and each agent's chat, give the floating recording bar its room; a chat reads its rows by its session alone (duo-panels-1578's chat timed out after 30 s on production with the account beside the session; 67 ms alone); claude runs take a message after each tool call through agent-run's inbox hook.

## 2026-11-04 12:16:04 EST — scribe `b3e4dfba6a985f25041c4faa58547f7406615718`
Feature (#1678): Claude work per day (llmUsageDays) from the session logs since 2026-07-14, each reply once by message id at list price (514,156 replies on 47 days, $70,696.07); the quota command folds only new log bytes every five minutes (1.5 s at load 348).

## 2026-11-04 11:51:24 EST — scribe `23371c912d995c90d8bce336aeeca56bb381b669`
Feature (#1678): the quota history: llmQuotaDays (one row per account per local day of 5-minute reads and a summary) and llmUsageDays pushed to production 11:50-11:51 (drift 0); the quota command keeps each read by day, and its printed log since 2026-10-29 14:20 was backfilled (10,034 reads, 49 rows).

## 2026-11-03 10:14:00 EST — scribe `4acdc7d06aeec9e37aa481d0ea3171624bbf15d3`
Feature (#1652): Agent chats in the Playground: every agent session (running first, with its issue, model, account, status, counts, tokens and API-equivalent cost) and its chat as one timeline in file order, thinking and tool calls folded until tapped, read live from the agent activity rows only while shown; days named once, a run bar with every count.

## 2026-11-03 09:09:51 EST — scribe `fc45bd34975e8500d85934a038677d972d25c3ed`
Feature (#1207): in Scribe Playback the spoken word stays on one line and the words move up a row at a time: following scrolls to the playing line with the anchor that puts the spoken row on the reading line (simulators: 341-346 points on an iPhone 17 Pro and 458-466 on an iPad Pro 12.9 for 20 of 20 seconds, main 453-583 and 428-511); landed in fc45bd349 (green b8830dcfe, e30b513f9), changelog 4a95a1134.

## 2026-11-03 09:08:06 EST — scribe `f295386d95aef30c19c5d9016b4b9d371d4bf392`
Fix (#1671): the Mac mirror decodes the phone's compressed copy one encoder run at a time, so a recording's Mac audio goes on after the app relaunches mid-recording (Recording 353: live.wav 138 s -> 348 s).

## 2026-11-03 08:32:27 EST — scribe `da9f6b8ea946dd72ae587ffbef9a2675e54972d3`
Cut (#1482, #1528): Scribe 0.1 (242) from main after the #1591 landing (a speaker whose lines are clearly not his voice gets no name of his, live and in both learners); the build number 241 to 242, and Build 242's plain note says words, not lines.

## 2026-11-03 07:57:05 EST — scribe `b1cc6003c750082871a839ae8f8d015e79218ec7`
Fix (#1591): a recording number the diarizer mixed keeps no name of the account holder: the stream checks a matched speaker's lines one at a time against his print (half or more of the line time under 0.25 is not him), and the evidence rides on the voice summary so both learners take the name off; measured on 19 numbers in 7 recordings (mixed 0.87, his own 0.00-0.31).

## 2026-11-03 07:30:14 EST — scribe `efd0e8eb9a3dc6af587a3100e0548931cc2c85c1`
Cut (#1482, #1528): Scribe 0.1 (241) from main after the #1661 and #1591 landings (a late answer sits at its thread's line in playback; a voice that starts as another stops is its own speaker); the build number 240 to 241, and Build 241's plain note reworded so each Try works for a tester with no recordings.

## 2026-11-03 07:27:24 EST — scribe `177f124c0d29e3a842e54aaf1d6f272e9e4a6a51`
Fix (#1591): a final's first phrase keeps the last speaker only while the diarizer still hears that speaker, so a show that starts as Michael stops is its own (Recording 343: Ms. Rachel on the backseat iPad under his number), and each word's speaker confidence is its own again, so another voice's words stop feeding a voice's print audio.

## 2026-11-03 06:06:37 EST — scribe `e97fe1ff36075fb46455dfb353b5eefaec81eaba`
Fix (#1661): in playback, an agent's answer given after the recording ended sits at the line its thread hangs on, not at the end.

## 2026-11-03 05:46:39 EST — scribe `c97e550f0d4ecc79b3872f5f4931db7581cfd1bd`
Docs (#1057): the CPU-load gate held on three consecutive installs on his iPad (236-238 skipped the CPU load and compiled for the Neural Engine in 89.2-89.5 s); build 233's 47.6-minute iPhone compile ran about 11.6 minutes with the app awake (36 minutes suspended); the change's tests confirmed on the Mac mini on what shipped as 236 (SpeechClientLiveTests 212 of 212, the hand-over's recording tests).

## 2026-11-03 05:31:57 EST — scribe `88ee5d2373761b167b9180f5a847f3fb5a359b94`
Feature (#1627): Start or Resume Recording, an App Shortcut beside Brainstorm for Siri, Shortcuts and the Action button: it hands the app scribe-shared://recording/live inside its process (the quick actions' buffered stream, renamed linkRequests), and the list resumes a paused recording, keeps one that records, or starts one as Record does, then shows the newest line (Back to Live); the link's web form opens nothing. Landed on main as 5c94ae809.

## 2026-11-03 04:56:31 EST — scribe `5031e01d24693814d4d15cba40b026f32998cec1`
Fix (#1606): the listener watch's stderr note names the command its background listing waits on; installed and checked on his Mac (six lines printed 61-913 ms after a separate writer appended them while a listing ran past 5 s), and a second ps stall seen live (04:51:40-04:54:30, load up to 917) where the bounded runner returned at 2,006 ms.

## 2026-11-03 04:49:01 EST — scribe `f7e420cff59808bed5119011ff451e7ec3713538`
Fix (#1606): no ps, lsof or cmux call holds the listener's line watch or a scribe command: on 2026-11-01 the mirror wrote Recording 344 #263-#290 on time, but the watch re-read the process table on its loop and scribe decision add named its agent from ps, and both sat 3 minutes in a ps that stopped answering; every listing now has a 2 s limit that holds (a shell between: 2,005 ms against 2,000, 6,070 on main) and the watch lists in the background, printing each line at once (within 1 s against 3,054 ms with a 4 s hang).

## 2026-11-03 04:34:28 EST — scribe `412aa262a4b4386dbf4921c543dadfcdf7719c10`
Feature (#1518): what the phone that records plays shows once on its live recording, from the source its audio route gives (PlayedSoundCapture, keyed on the output route and on what plays): over the phone's speaker the microphone is the one source (Scribe Playback's lines from this phone are not streamed in from Instant, the broadcast's system-audio lines are not shown); in his headphones Scribe Playback's own lines stream in and the broadcast's copy is not shown; AirPlay, CarPlay, other Bluetooth, another device's play and a moment before the route was read keep every source with the shown-once rule. Measured: out loud the microphone repeated the played book in every stretch (228 finals in 19), in AirPods Pro 2 finals in 20. Display only.

## 2026-11-03 04:16:54 EST — scribe `a3f6f0b617eef28e24389876545bdd6157e34709`
Cut (#1482, #1528): Scribe 0.1 (238) from main after the #1393 landing (the views of a recording, playback's views and 25 UI asks); the build number 237 to 238, and Build 238's plain note reworded so each Try works for a tester with no recordings.

## 2026-11-03 03:51:12 EST — scribe `8995bf8290729c6a56a38f04aeb5583d4bc69ae5`
Merge (#1393, #1457): the views of a recording no longer double the screen's layouts (navigation stack 8.08 to 4.49 a second), playback has the same Lines, Notes, Photos and Chat through RecordingViewsFeature, and 25 of his UI asks from Recordings 321-349 (#1634 answers led by his lines, #1645 times in the speaker's color, #1628, #1629, #1630, #1563, #1564, #1520, #1519, #1603, #1589, #1611-#1615, #1639, #1459, #1633); What's New Build 238.

## 2026-11-03 03:19:53 EST — scribe `6034940dd43840852f258d3aea427df6274d3f26`
Docs (#1057): build 236's gate confirmed on his iPad (it skipped the CPU load on Your Mac and compiled for the Neural Engine in 89.3 s); his iPhone, unplugged and not recording, went 35% to 1% overnight while installs 233, 234 and 235 each started a compile and only 233's finished (47.6 min including suspension); proposal (e) for Michael: whether the CPU should stand in for Your Mac's offline fallback during the compile.

## 2026-11-03 02:22:06 EST — scribe `4fbfb707ceeaf1e599024c55a82417ec580b224e`
Fix (#1057): only a device whose provider is On This iPhone loads the models on the CPU after an update (his iPhone, on Your Mac, spent 23.6 s of CPU at thermal serious on it in build 235 for nothing); the audit gains build 235's device numbers (ready on the CPU 8.6 s iPad, 23.6 s iPhone).

## 2026-11-03 01:48:42 EST — scribe `3d725204b65a22fec32f15adf16947830e29b73e`
Fix (#966, #846): the Your Mac fallback's Apple stand-in hands over to On This iPhone (Parakeet with speaker labels) as soon as its models are ready (after an install's compile or a download) instead of keeping Apple until the Mac answers, at Apple's next final with no word lost or repeated, and a session no engine could transcribe starts On This iPhone; Settings > Recording names the engine writing the words, with why it stands in for Your Mac; a poor signal is proven to fall back to On This iPhone. Change log ac117902c.

## 2026-11-03 01:18:47 EST — scribe `76bd9069a7b7e4ef5fff3cc9907215f375e629b4`
Fix (#1057): On This iPhone writes the words on the CPU while the Neural Engine compiles after an update (iOS discards the compiled programs at every install; Apple DTS, forum thread 853157): a CPU-only model host (readyOnCPU), the session reports computeUnit cpu, and the recording hands it to the Neural Engine when ready; on the Mac the CPU loaded in 14.0 s against 152.8 s and wrote 516 of 520 words the same; for build 235.

## 2026-11-03 01:07:20 EST — scribe `10471bc4ec2a1895101ce8d6683963c0f3bb9807`
Fix (#1621): spotter 0.2.1 and 0.2.2: the speech helper keeps one name across releases (an update that brings the same helper compiles nothing; measured 1.2 s against 119.5 s after a new signature), and models remove takes spotter's own helper and compiled copies, keeping models Scribe for Mac shares.

## 2026-11-03 01:07:17 EST — scribe `2746bda9de07a227526b8f630abdb3af307c41f6`
Docs (#1482, #1528): build 234's TestFlight note works for a tester who installed the app today: its plain block is one Nothing to see line and a Try any new tester can do, instead of a Try that sent testers to a recording only an agent can make; stories unchanged.

## 2026-11-03 00:46:31 EST — scribe `f6c5831bb05757774fcb43d0435e1cc6e2db34d1`
Feature (#1619): scribe-catalog signs a growing recording from its last unfinished part (sign --from) and measures its newest minutes (measure --from); on real audio a grown piece signed in 2.3 s and 249 MB where the whole took 5.8 s and 577 MB; the catalog worker's steps run within deadlines; ADR 0083 amendment B, FEATURES item 30, the audit. MediaCatalogTests 19/19 on the mini. Change log e67bf9592.

## 2026-11-03 00:44:21 EST — scribe `9b0dfd785d2e20d16d0fd5174e49f34441c3bd43`
Docs (#1482, #1528): build 233's TestFlight note works for a tester who installed the app today: its plain block is one Nothing to see line and a Try any new tester can do, instead of a Try that sent testers to one person's recording; stories unchanged.

## 2026-11-03 00:33:27 EST — scribe `a4a129a4ae76e9685bd1a0534896aa3706a409f7`
Feature (#1621): spotter, the CLI in Homebrew, downloads Scribe's speech models in its setup (832 MB, shared with Scribe for Mac's copy) and transcribes a file on the Mac through spotter-speech, a helper built from TranscriptionEngine; the publisher ships it as its own archive. A clean home on the Mac mini reached its first transcript in 159.9 s.

## 2026-11-02 23:58:21 EST — scribe `6c77f6124c05f87f80601eebc7214f4b6260beda`
Feature (#1050): the card an agent's answer carries is drawn under it with its idea's moments, read live; cut Scribe 0.1 (233).

## 2026-11-02 23:47:54 EST — scribe `fc30632617e382e5f84f10243e64b7ba150bed86`
Feature (#1204): Scribe Playback fills the iPad's screen (a full-screen cover where a sheet would be a form sheet, the iPhone's sheet unchanged), its lines in one centered reading column of about 100 characters; landed in 5ec7e4016.

## 2026-11-02 22:58:25 EST — scribe `6d08acd7b7888a83e6ebdb47d556890ec43b34db`
Fix (#1619): the recording catalog worker queues a just-finished copy's last stretch at once (Recording 349's waited 86.6 s for the listing), checks every 15 s, downloads four at a time, logs every value a memory hold tested, and its installer waits for launchd to let the old job go (error 5 left it unloaded). Change log 40d20da40.

## 2026-11-02 22:52:14 EST — scribe `4dcde02577206bda64ef0b9b0c31538edd91f30d`
Fix (#1643): route evidence counts a session as having received the spoken words only when the session log marks them typed by a person (origin human, outside a claude -p run); a headless run's prompt, a scheduled prompt, another session's message and a compaction summary no longer count. On one evening's recording, lines naming a session went from 1,114 of 1,281 (1,089 of them the 5-minute sweep's own runs) to 4 of 1,291, all real; the sweep's open lines carrying the false evidence from 1,031 of 1,129 to 1. Installed in the mirror's app folder (discover.ts).

## 2026-11-02 22:15:00 EST — scribe `cc4e8a69423d76458c535cbad1286b267eb86259`
Feature (#1619): the recording catalog on the mini runs from a durable job queue (one SQLite file, one job per recording, a recording being recorded first, retries at 1, 5, 30 min, 2 h, daily, resumed after a stop) with a kept-alive worker that queues recordings being recorded every 30 s and signs them again a minute of audio and 90 s on; the copy is decoded a window at a time; the mini's 2 GB memory rule. Before: passes grew from 15 s to 448 s over 71 minutes of live Recording 349. Change log 97da816be.

## 2026-11-02 22:12:06 EST — scribe `a3791376b9ccbf9881f42b2bf948362c39c877fd`
Feature (#1299): FEATURES item 24 and ADR 0091 amendment C for the words page's live copy; the #1299 privacy test runs the words site's own tests; the copy's rules matrix shows a recording's reader gets none of the copy (30 of 30). Landed a3791376b.

## 2026-11-02 22:12:06 EST — foldkit `d95194b926f19f137e3798d520fff9b1ecf3ca50`
Feature (Scribe #1299): the words page plays a recording while it is still recording, from the phone's compressed copy (Scribe ADR 0091) through Media Source Extensions (ManagedMediaSource in WebKit), only to the recording's owners; it joins 12 s behind the copy's end, measured 24 to 33 s behind the recording's clock in Chrome and WebKit. Commits 7acf2925c to d95194b92, deployed at 22:09.

## 2026-11-02 21:46:39 EST — scribe `c4964b6b3e0fa52d504a6cd40c8a95396227c0b5`
Audit (#1618): the last sections: NOW.md's device line (fixed in 2ef2d3594) and the installed working sync's hourly sweep on 1.18.0 (1,637 issues in 27 s, 4 real changes). Landed 25f8b36c2.

## 2026-11-02 21:38:31 EST — scribe `7d30492cd8ad14f97267d77b9478c4a5a98fecbf`
Fix (#1619): the recording catalog's cache sweep keeps a live recording's compressed copy (it judged caches by chunks.json, which the copy's cache never writes), so each 5-minute pass on the mini stops downloading all of the copy again (Recording 349: 436 of 712 segments re-fetched three minutes into a pass that took 318 s). Change log a9eb80548; landed 920a51b54.

## 2026-11-02 21:29:38 EST — scribe `2ef2d35947a021cf20c502af95c9da7fe7fe36c6`
Fix (#1618): NOW.md's device line also reads the session-health lane, so a device that has no recording open still shows its build (it said iPad 223 and Mac 213 while both ran 232); installed as ~/Scribe/tools/handoff-now. Change log ea4e4e116; landed bade6c3bf.

## 2026-11-02 21:25:28 EST — scribe `d1512ff15ce8503eb327bcea8e8a606e0b08bdbd`
Audit (#1618): claims whose agent is gone and silent for a week are released by the working sync (foldkit c1f2fef26, issues CLI 1.18.0); claims 761 to 28, of agents not running 753 to 13, and no open P0 shows a stale claim. Change log d776ba12f; landed 7545cca5c.

## 2026-11-02 21:25:28 EST — foldkit `c1f2fef263db6fd458813ef9e4049cc9337e6f8a`
Fix (Scribe #1618): the issues CLI's working sync releases a claim whose agent nothing shows running and that wrote nothing on the issue for 7 days, with a line naming its last entry (439 such claims on the live catalog); status and work in progress stay. Installed as issues CLI 1.18.0.

## 2026-11-02 21:08:48 EST — scribe `7ffd3859ddd63bca62ab8cc5328a73b2dc8d108c`
Audit (#1618): the 36 open P0s with no running agent checked read only against build 232, production rows, telemetry and his words: 16 Verified with proof, #969 closed as superseded, 13 PartiallyDone with what is missing, #645 Open, 5 in one Decisions question; open P0s 42 to 25. Change log b813347b4; landed d441cf4a9.

## 2026-11-02 21:08:48 EST — foldkit `63e7290be0d9d8e969b6b921318f2e613c56c83d`
Fix (Scribe #1618): the issues CLI's working sync stops saying agents run when none do: the hourly sweep reads every issue (22 kept "running" for ended runs), a finished issue's claim is released once its agent no longer runs, and a fresh claim is no longer flipped to VerificationNeeded by the last run's landing record (5 times); installed as issues CLI 1.17.0.

## 2026-11-02 20:57:37 EST — scribe `eed350ef57bed681b5a3d7f9c464f4aa6cb41589`
Feature (#1050): a post that names an older recording follows it first, so an answer lands at the line he asked about; the listener's recipe for linking every recording an idea came up in.

## 2026-11-02 20:45:45 EST — scribe `c256b6751064276b95c472ce8e55575ecf41f8d8`
Audit (#1484): TCA 2 and Point-Free's newest episodes read against Scribe and instant-data-swift; spawning bounded at 0.04-0.16% of a core from the phone's ledger; #1622-#1626 filed for Opus 5.5 Max, none claimed.

## 2026-11-02 20:43:50 EST — scribe `fa2534739c9040ee634393cb795b7546d8a3d43e`
Fix (#1573): the clip check's record keeps the mute from before the extra hearings (audio.mutedSeconds.beforeRehearings) and its log lines say how many ran and how much they muted; before, what they added to a broadcast could only be bounded (at least 19.25 s of Recording 343's 215 s). Installed on the mini (scrubber and private stream service), rollback install.sh --rollback 20261102-204047.

## 2026-11-02 20:39:11 EST — scribe `6f59c24cb4c73a53e2eb248385bff748eec73b02`
Feature (#1050): scribe sources add links an idea's moments in any recording, one moment per stretch; older recordings are read from their transcript files.

## 2026-11-02 20:33:49 EST — scribe `9399fc419fc0c69b88c2347d3c6fa2d6c3103bb3`
Test (#1573): the clip that goes out is silent where the muted clip still said a word, padded as every mute is, and a last hearing still not clean uploads nothing (red on the pre-fix code and three throwaway changes); the audio check in real use since its install: 7 of 7 passed, the two broadcasts since went up by themselves, digital zero inside every mute range.

## 2026-11-02 15:38:36 EST — scribe `abb92d41b945a77d28298c993bc508e83a5c3d63`
Fix (#1460): the real cause of the Your Mac drops: build 222's ping timer slept with try?, so the pong's cancel() woke it into "unanswered"; now it returns when cancelled (a copy of the shipped code: 110 of 2,000 answered pings reported unanswered, fixed 0).

## 2026-11-02 14:54:19 EST — scribe `334d1d216d6c4c838ec0245c1e8acb878f388c98`
Fix (#1460): the iPhone reads its Your Mac socket apart from the transcript, from URLSession's own queue (bounded at 1,024 messages), so build 222's 5 s ping check no longer ends a stream whose Mac answered: URLSessionWebSocketTask hands a pong over only when receive() reaches it, and on 2026-11-02 the phone ended 56 of 58 streams while the Mac answered in 0.3 ms.

## 2026-11-02 05:47:13 EST — scribe `f12a111391f647cdf65537800f9bb31529c8a4b6`
Docs (#1530): the flip's audit section and progress: links agents and the issues CLI hand out are og's, installed from main and proved on a real agent reply; the tap on his phone stays open. Change log e337ee726; landed 81e37774e.

## 2026-11-02 05:31:46 EST — scribe `f8dd7619abc1ef6ce42b2d053954fb9663e29f08`
Fix (#1530): the search and videos installers copy links.ts, which the flip's model.ts imports (a hand-written file list lacked it; a scratch copy failed to load without it); both services reinstalled from main and print og links. Plan amendment E 528164576; change log f790e2fdd.

## 2026-11-02 05:26:28 EST — scribe `3d74ab2879ff0161d71c3220f8d2308f9baff418`
Wallet (#1604): one wallet for every device on his iCloud account (14fc7a9b6 reverted; one keychain group for the iPhone and iPad, Mac and Vision Pro apps; the key made first is the wallet, any other an extra account), and one sentence two devices hear signs once, claimed in Instant by two unique keys. ADR 0113 amendment G; walletSendRequests.spokenKeyEven and spokenKeyOdd pushed to production 05:26 EST.

## 2026-11-02 05:19:02 EST — scribe `5a2f3d4442f70c8b1e3836f24d12a198580d4118`
Feature (#1530): the script builders and scribe reply hand out og links, now that his iPhone opens them (build 229): the mirror's commands, scribe search, the videos site, triage import and provenance build every link with links.ts on og.pisspoursoftware.xyz, and a words or issues link an agent typed goes out as its og link. Change log 7929a1882.

## 2026-11-02 05:20:28 EST — scribe `a2542468f20a505d7c13732e3602ade74d139162`
Feature (#1543): his purpose in his own words on the drawer's Purpose page, and a gold star on each line where he says it, live and in playback (ADR 0115).

## 2026-11-02 02:47:08 EST — scribe `5f8da30084ddb31ee4bb037bc61ccb8cceb04e66`
Feature (#1457): Lines, Notes, Photos and Chat at the top of a live recording (design A, round 3); the picture viewer's strip drag selects by its offset; a scroll frame monitor that outlived its screen stops (a 60 Hz display link, older than this work); Scribe 0.1 (229). The build note fix is 93a26179a.

## 2026-11-02 01:53:14 EST — scribe `7cd155188e52e66c8b04bb7d3976c5a210ad7076`
Wallet (#1533): what its first run on a simulator showed: the screen says where the key is, a quote reads a node's refusal to estimate for a wallet that cannot pay as its answer, a slow first activity read is read once more before a banner, and "an Ethereum".

## 2026-11-02 01:16:47 EST — scribe `2c1300ae372b72594246f6fcca80d37164b4165c`
Fix (#1599): build 227's plain note fits the 30 words a line.

## 2026-11-02 01:15:50 EST — scribe `64feaeda8eb2c09a2d5d63a5fa6024824b73ecfc`
Cut (#1599): Scribe 0.1 (227): a link opens the Playground on one session, design, variant or attempt.

## 2026-11-02 01:15:19 EST — scribe `88e2e9b0ee62bb4b85e256063f62183c86cadcc8`
Feature (#1599): a link opens Scribe on a Playground session, design, variant or attempt, over any screen, through the reads its screens already make.

## 2026-11-01 23:04:04 EST — scribe `f9e335c750140efb37cb785e5eb4dac638bb39ee`
Fix (#1576): spotter no longer runs code from the folder it starts in: Bun's autoloads off, a release stops if they come back, and the installer runs an old copy from the root.

## 2026-11-01 22:29:31 EST — scribe `42bdd3d8bf3d5909d1ec2b7215e36cd87c7485b1`
Feature (#1599): the Playground's link on og and in the site files, scribe design prints it, and spotter's formula names its version.

## 2026-11-01 22:08:58 EST — scribe `a7681612d7eebb832516bfeb37183682cc91139e`
Fix (#1576): spotter's onboarding: help on every command, commands that run as printed, the Home Screen hint, the download on free static files with GitHub second, and /install pinned to its release.

## 2026-11-02 00:48:49 EST — scribe `2d99c2faf5c28283495a6183155aa27170b14fc2`
Fix (#1604): a device restores only a wallet key its own kind of device backed up, so his iPad keeps its own wallet (or none) and one spoken send heard by both devices can never pay twice from one wallet; a new iPhone still takes the old iPhone's. Red 2e84c33f9, green 14fc7a9b6 (147 package tests); cut as build 226 (8219f50b2). The simslim proof (17792e4b4) held 19 of 19 claims on a simulator's real Keychain.

## 2026-11-02 00:15:40 EST — scribe `3ac36c38a0fa50de784f0c44baf330f43e891ce7`
Docs (#1601): the RE-USE audit timed Apple's Voice Isolation on the same Mac mini (0.0102-0.0106x real time), so RE-USE at 16 kHz is about 60 times as long, not the 40 times a laptop-vs-mini comparison gave; the card and the 5 GB of working copies removed are recorded. Landed in 446f9bee1.

## 2026-11-02 00:12:34 EST — scribe `24b3b2afc3a62daf7b424997842bd485d181439c`
Audit (#1601): NVIDIA NemotronLabs RE-USE (9.6M, OpenMDW-1.1, bidirectional) measured as a speech cleanup option on his audio, with a checked Apple-silicon port (PyTorch + Metal kernels, 4.1e-7 vs NVIDIA's code) and the prototype stage in scripts/speech-cleanup; PESQ 1.28 to 2.55 with no thinner tone, but his own words do not improve, it deletes TV lines and merges speakers, and it costs 0.61x real time on the mini. Proposal: never before the transcriber. Landed in 1f53332ad.

## 2026-11-02 00:00:56 EST — scribe `80ccdf2277508a7a0db826bbcce13ae234b71df6`
Test (#1550): Decisions' reference pictures from the simulator, recorded and repeated on the landed code; an option's cost reads at 7.07:1, from 2.40:1.

## 2026-11-01 23:37:09 EST — scribe `6e44a303efc06cd032ced3403b90d02e02f4c215`
Docs (#1596): the after numbers of the listener's one watch, measured the same way as the before (lines 0.2-0.5 s from the mirror, no empty wakes from the watch, busy ~20M tokens an hour against 65-188M), and the listener's other loops wait as background commands between recordings too.

## 2026-11-01 23:37:09 EST — scribe `95912688971f6c502754aade94f1ed01f9944cb1`
Fix (#1596): in the listener watch a mirror that is only slow wakes no one (it went to stderr); a mirror that is down, and its return, still print. The guide's coverage test is green again.

## 2026-11-01 23:36:10 EST — scribe `c092ab3596df8ede60cf46089e438f0953f48f05`
Feature (#1604): the voice wallet's keys are backed up in iCloud Keychain, end to end encrypted: one synchronizable item per key, named by its address, never updated or deleted; build 223's this-device-only item kept for good; a new phone takes the backed-up key with the same addresses and never makes a second; backed up at every launch and logged per chain. Red 1427e2fd0, green 64e0544df (146 package tests); ADR 0113 amendment E. Cut as build 225 (5a4b69e30).

## 2026-11-01 23:08:28 EST — scribe `bf5ff442e4cc56ad0653d6f70a37228f2a14120e`
Tooling (#1605): agent-run and agent-progress-check, with their tests, now live in scripts/agent-run (imported exactly as installed, a1d1804c4) and reach ~/Scribe/tools only through install.py, which installs a commit on origin/main, records it in agent-run.installed.json, and refuses, naming the file, to write over a copy edited in place. Installed this commit at 22:56: each installed file's sha256 equals the commit's, and both suites pass from the repo and from ~/Scribe/tools.

## 2026-11-01 22:50:28 EST — scribe `5871fe2233704c9f6b727b8277f4c920fe7455b6`
Feature (#1530): plain links say what they are and when, with no words ("Scribe · Claude’s answer · Nov 1, 9:52 pm", "Scribe · Recording 344 · Nov 1 · 48 min", "Scribe · Issue 1530") and an 800x420 picture of the same words, from one facts record per recording of his that the card service keeps within 300 KV writes a day.

## 2026-11-01 22:44:42 EST — scribe `97709ad9c81ac7e0f55624fb4521916cf7bb69cc`
Fix (#1545): the eviction probe rides a public feed; an outbound socket held an object 15 minutes, then it vanished with no close event.

## 2026-11-01 22:22:29 EST — scribe `b7d966e70b4862e77037a846ee45514a72c400a8`
Fix (#478): a held osascript waits out a napping Safari instead of killing it at 30 s, because a kill started macOS's check over and added work for a starved Safari.

## 2026-11-01 22:20:32 EST — scribe `60a685ab1e56b7b3881fa1e11e92f41cc3e8c252`
Measure (#1596): tail_cost.py reads a rotating listener's chain of session files as one (the listener now clears itself into a new session at about 120K tokens), so the before and after of the listener's watch are measured the same way.

## 2026-11-01 22:20:32 EST — scribe `12aaf935a0460f6e18296588d029919a61e63f5f`
Fix (#1596): the daemon's status row says a listener stopped reading, not that its process ended, while that process still runs; on 2026-11-01 at 18:59 it had said process 10675 ended while it ran. Live at the mirror's next start.

## 2026-11-01 22:13:53 EST — scribe `4764dc9455d2ee2535aeeb65cf91bc11f59dc91e`
Feature (#1596): the listener's one watch, `scribe capture watch --mode listener`: every line as it lands (p50 0.09 s after the mirror vs 7.67 s, side by side on 39 lines), his typed messages and photos from every recording in the same stream, its own cursors, evidence through a cache instead of a per-batch scan of every session log, and a wait between recordings that wakes only for something new; push from the file system, not a 500 ms poll; the mirror untouched.

## 2026-11-01 22:08:31 EST — scribe `6c780b7cc8fa76e3e6781073e3303668cc3b3806`
Fix (#478): the YouTube companion's Safari scans share one held osascript, and a failure line says Safari's priority and the load. App Nap keeps a Safari not in front at priority 4, and build load starves that band; the grant was fine since 10-04.

## 2026-11-01 21:52:29 EST — scribe `e51dba1e046af7d3f67374aad5d5f74b1e3b2ab1`
Feature (#1598): the listener clears and rereads at 120K tokens instead of growing to 966K, with a lease so there is never a second listener.

## 2026-11-01 21:52:12 EST — scribe `e17b711b261231a99b9fb7939bc15fb6bd64fba5`
Feature (#1530): every link the app hands out is on og.pisspoursoftware.xyz, a share's link waits on the privacy check and its preview, and an og link opens the app at its moment, proved on an iOS simulator.

## 2026-11-01 21:49:21 EST — scribe `b77eaf271fab5be875026530f8055d12ea43102a`
Link previews (#1530): words and issues links preview through og: one Cloudflare redirect rule, which runs before Access, sends only link-preview fetchers with no Access cookie to the same page on og, so Messages reads "Scribe" or a share's scrubbed quote instead of the Access sign-in.

## 2026-11-01 21:44:34 EST — scribe `72662f2fa96099a9da7877190fdcf56e98c6bdc2`
Fix (#1576): the release tool reads the publisher's own sign-in by name, which neither uses nor changes the active account, so the next release needs no new sign-in; the Homebrew formula drops a redundant version line and passes brew audit; the audit records what went public and what is not yet proven.

## 2026-11-01 21:26:47 EST — scribe `897e20b0dee0cc2610bfd16db47ebc2db7ad0e44`
Fix (#1576): a public release runs on Macs older than the build machine and one commit builds identical bytes: the Apple Silicon program comes from the runtime vendor's own build, checked against the registry, instead of the local Homebrew copy (minimum macOS 13.0, not 26.0), a release stops above that floor, and the archive holds no time.

## 2026-11-01 21:40:52 EST — scribe `7cb8df400b51ebd8d1b6dbe2c04034879eb2956f`
Fix (#1597): the mirror stamps the agent rows it carries over or closes a millisecond before the beat, so a new recording's live agents rank first in At work's 60 freshest rows (a heartbeat tie, broken by entity id, had kept 2 of 16 in).

## 2026-11-01 21:37:40 EST — scribe `317af746e7028e7d1324387fb9073b50831d024c`
Fix (#1597): the mirror's agent rows retry a write with no answer at the next beat instead of in 10 minutes, 20 rows a transaction, live first, keeping what landed; a new recording's one 154-row transaction had passed the 5 s bound 27 times since 2026-10-17, 263 minutes of a stale At work.

## 2026-11-01 21:38:26 EST — scribe `173be4ee4820c1d67ce7741664a5c42189a8618b`
Wallet (#1533): send money by voice, a wallet in the drawer and the terminal, addresses and emoji on named speakers; the wallet reads the line the recording kept, so one spoken sentence pays once.

## 2026-11-01 20:39:39 EST — scribe `578b8b5ed8b2e06e80cd12f2651b3e09a3620487`
Feature (#1550): Decisions in the drawer: everything waiting on his answer, drawn by native SwiftUI from typed rows, answered in one tap; the app's write goes through the Instant client in one transaction, and a live test proves it through the real rules.

## 2026-11-01 19:15:08 EST — scribe `1f97f77570301a0ea08969520c09924de756bbc1`
Feature (#1235): the iPhone's live stream to Your Mac travels as Opus, AudioToolbox's on both ends, at 48 kHz and 50 kbps (about 20 MB an hour instead of 345.6; gold WER +0.20, AMI -0.11, voice prints within 0.008), fed as Float32 so nothing waits past a capture buffer; the server takes encoding=opus and keeps linear16; each KeepAlive pings the Mac and no pong in 5 s ends the stream. Server 34bb4754f deployed on the mini.

## 2026-11-01 19:08:37 EST — scribe `ba33e02af003fd4fef0ff2f75b005284725a4da5`
Fix (#1535): InstantBuildNotes lists the 8 attributes #1538 added to builds, so the schema-match test passes again (landed in e9761a6aa).

## 2026-11-01 18:51:07 EST — scribe `f67df399fd5e2b3229a21881bab5907110ffd8ec`
Fix (#1588): a short clip's library item, made before its words and with no show, is written with its show before its link to the show; Instant checks a link from a row that exists against both rows as they were before the transaction, so the words of three short videos from new channels had never landed (landed in 31824f780).

## 2026-11-01 18:46:24 EST — scribe `e83af706a24c253928fcf8e5b7ddd64014f29852`
Docs (#1588): ADR 0123 amendment A and one sentence on FEATURES item 36: an uploaded broadcast plays inside Scribe Playback, still unlisted (landed in 57e15c6aa).

## 2026-11-01 18:32:59 EST — scribe `c5c4395bee3a82327025a0e191064e1289d93b06`
Fix (#1588): uploaded broadcasts are embeddable, through one status part for the upload and the takedown, so they play in Scribe Playback's YouTube player; privacy stays unlisted (landed in 57e15c6aa).

## 2026-11-01 18:38:05 EST — scribe `53432385b1820ba2692813b9f4f20ecf7b03a592`
Feature (#1576): spotter's publisher can push to GitHub, but only as the PissPour account, from its own gh folder or a token he made; never this Mac's usual login, through which every agent pushes Scribe. Tag, release files, then main, then the tap; it refuses a public history that names anyone else (landed in 44ed59d84).

## 2026-11-01 18:30:12 EST — scribe `08d499efca083f15a89695212454e1a54dd0be24`
Feature (#1576): spotter's page and install redirect as a Worker with no binding and no fetch, deployed so the public bypass is created only after the name points at the Worker, and a before/after of every setting and name a stranger can reach (landed in d2822f37d).

## 2026-11-01 18:24:47 EST — scribe `fab90b90ba4b58b5cd22db5442936f93e252404f`
Rename (#1576): the watcher prototype is spotter, his name for it; every name in one file, and answers' ids under a namespace that never follows a later rename (landed in d2822f37d).

## 2026-11-01 18:32:17 EST — scribe `8f77f3c6ed65d8a9c3fc1065fefcadba4db29ed7`
Fix (#1538): an agent's files start the agents graph sync alone (com.scribe.graph-sync-agents, about 2 s of CPU a run) and origin/main starts the full one; a run that finds the other's lock waits up to 2 minutes instead of skipping its change. One job watching everything had run back to back at 6 s of CPU a run (landed in 6b43b0ae8).

## 2026-11-01 18:20:43 EST — scribe `5257187d5659d878e6a75957bd218b24441d81c5`
Docs (#1538): the issues site audit and ADR 0121 section 9 record what the adversarial review proved and what was fixed: Issue writes name the read they were based on, and no Instant rule is a lock (landed in ba4c6390c).

## 2026-11-01 18:20:43 EST — scribe `c85e5e641045ac022e520f2737dad4331123eb4e`
Feature (#1538): graph rows start when a file their syncs read changes (launchd WatchPaths), not only every 5 minutes; findings in work logs and the product catalog still wait for the 5-minute run (landed in ba4c6390c).

## 2026-11-01 18:20:36 EST — scribe `5d4c6f61d841df6c08ff162f3339c3ff71571d06`
Fix (#1586): a name nothing serves on pisspoursoftware.xyz or knophy.com answers a small PissPour Software page, "This name is not set up yet", still 404, instead of "unknown knophy host" (the Mac mini router's catch-all, router commit 720cebd; the sweep's fixture carries it; landed in 520c8e22f).

## 2026-11-01 17:54:53 EST — scribe `fdb62c378e97c9216f813850173497e75b10bd0c`
The watcher (#1576): a tool anyone can install to follow and answer their own recording with their own sign-in, on main as a prototype; a snapshot publisher that keeps this repository's history out of the public one; nothing published.

## 2026-11-01 17:43:10 EST — scribe `1d751a0974f9e845cc4da04434c7c1edb7dc3723`
Docs (#1578): the iPhone Duo layouts audit, each of his friend's build 217 screenshots read against the code, and 28 ASCII designs for every pose posted to the Playground for his pick; no app code changed.

## 2026-11-01 17:34:31 EST — scribe `91d64379c13b6a99164fc451605be1f5288db1e4`
Release (#1482, #1528, #1536): Scribe 0.1 (221) cut; testers' first recordings stop showing Not Synced (a fencepost waits up to a minute for its recording's row) and a new person's Vocabulary starts empty.

## 2026-11-01 17:34:31 EST — scribe `573ece144ae0cfda378257d199a4603daecd0034`
Fix (#1482, #1538): landings lists its ids in bounded pages, so the upload's own landings run finishes at high load (it timed out on 219 and 220).

## 2026-11-01 17:28:30 EST — scribe `84316ed9bfaa82762553da09747dc8184bcc250e`
Feature (#1577): recording_frames.py puts a screen recording's frames into one of his recordings as screen frames at their times; TJ's call video is 720 frames of Watch Voice Memo 441, aligned by TJ's on-screen clock since the video has no sound (landed in 194ae1c89).

## 2026-11-01 17:09:48 EST — scribe `c3806fe02e831bb8891ff2cb8ec7e9e287f24efd`
Fix (#1535): What's New reads Instant's list on the Mac too: the Mac's own composition root never set the reader, so build 219's Mac app showed its bundled file and said nothing (landed in 616919d01).

## 2026-11-01 17:09:48 EST — scribe `7cd843bbfefcedd5280abd284fd1f5f42bff1cf1`
Fix (#1535): an upload failure that wrote nothing says how it ended: build 219's first export was killed in the queue and journaled an empty reason (landed in 616919d01).

## 2026-11-01 16:17:24 EST — scribe `249dc8508059b4ac6235fd57e3cb7d8716d5f402`
Fix (#1536): a fencepost waits up to a minute, since a first recording's row waits on the permission prompts.

## 2026-11-01 15:09:22 EST — scribe `dd1fe9d680fd989091d3fbbd74f25eb6b2c16c32`
Fix (#1536): a fencepost waits for its recording's row, so a tester's recording stops reading "Not Synced".

## 2026-11-01 15:09:22 EST — scribe `a46dbb0339426f87029668db17cc0557b65a3337`
Fix (#1536): a person with no list starts with no words, so nobody's family or developer words are anyone's default.

## 2026-11-01 15:09:22 EST — scribe `e1728726b7609e9994d83b3808b46102cb0d43db`
Fix (#1536): transcriptions and transcriptionWords take the recording-child rule, so nobody but a recording's owners and shared writers writes them.

## 2026-11-01 15:00:48 EST — scribe `e2112b43a743770eb5efb35602ef7ca197303f1c`
Release (#1482, #1528): Scribe 0.1 (220), the first TestFlight upload started by the install itself (from the iPad, the iPhone away); VALID, Internal and Friends, note guarded; 219's clearer notes bundled.

## 2026-11-01 14:26:13 EST — scribe `7d907c39620e31f63cba6f6ffd7b8cd403691c65`
Feature (#1559, #1573): when a broadcast ends, the Mac uploads its scrubbed frames and sound to his YouTube channel unlisted, with every line deep linked, captions and the link back in Scribe; only the one picture plan's scrub counts; the audio check mutes what it heard and hears again. Proved on his newest broadcast.

## 2026-11-01 13:18:38 EST — scribe `b065ff541`
Feature (#1565): one picture path for shares and the private stream; a screen shows only what a rule let through, the output is read again, and scribe stream private shows his broadcast on the Mac mini to him alone.

## 2026-11-01 13:12:20 EST — scribe `a495cf9b12b09f270e37abce6b1e8aee2132f728`
Fix (#1482, #1528): with the iPhone away from a whole run, the iPad's install starts the TestFlight upload and What's New, so a phone off home Wi-Fi never holds testers.

## 2026-11-01 12:54:52 EST — scribe `824dfda4918a5662dac9cda5b92033b05b66a1d1`
Fix (#1528): the TestFlight export runs in the release lane, so it no longer waits in the shared queue.

## 2026-11-01 12:54:03 EST — scribe `e5519a536bea3416a88dabdfda12299a97f63274`
Docs (#1566): the publishing skill follows his decisions on public routes and shares.

## 2026-11-01 12:49:17 EST — scribe `ad5358af91e98fdd59dc8dd6e83b1d051557e348`
Feature (#1566): scribe-publish, a skill that turns his lines into a post, a thread and audio with gaps proved silent, public only on his go for that exact draft and only under PissPour Software accounts.

## 2026-11-01 12:50:39 EST — scribe `64a8e05f5b5fc4533b8d2400c4774cf0dacc2ce9`
Docs (#1535): build 219's TestFlight note reworded after three cold reads, the audit's correction that 219 carries the scrub, and Instant's whole list of 129 sections (landed in 63b6803d3).

## 2026-11-01 12:38:07 EST — scribe `bdaa25573039e08b907ab1cb4b8f40ac89b7522c`
Fix (#1545): the chain listener hears Solana through Vibe Station, a canary catches a deaf socket, a 10-minute read backs up the push, and backfill stops at its cursor without until.

## 2026-11-01 12:26:21 EST — scribe `afd28dc3ca295ceddd27d6b9844a854be17475d7`
Docs (#1546): pass 4 on what the fixes broke: 42 findings applied, no fake authority, onboarding paths hold for agents, companies and minors (landed in 0e977b6c5).

## 2026-11-01 12:06:31 EST — scribe `0b743fde8fc2794bee4e6285fa5c287f43a9f067`
Fix (#1536): an account may write and read the fenceposts of a recording it owns, so a tester's recording stops reading "Not synced".

## 2026-11-01 12:06:31 EST — scribe `745946612c78015b2196602dd8413d3cb73cd21d`
Fix (#1536): only his identities append to Brandon dot's open log.

## 2026-11-01 12:06:31 EST — scribe `3c8fcc74bc85cd795d993f72c3edefe0b8a41a47`
Fix (#1536): a refused microphone stops with the Settings notice instead of retrying forever.

## 2026-11-01 12:06:31 EST — scribe `f968600706dcf156be054533789cb9a249b117fd`
Fix (#1536): the follow-along keeps a room feed's row only when it names the followed recording.

## 2026-11-01 12:06:31 EST — scribe `1862112ff209724033c51ac7bd1e461f311e0ed3`
Fix (#1536): a device with no account keeps asking for one until it has it, so a first launch with no network recovers.

## 2026-11-01 12:00:23 EST — scribe `7dc6196d6ac5938b229d00173afa59012e947267`
Docs (#1546): adversarial pass 3 on the final text: 176 findings applied, no fake authority, 340 authorities cited, 36 questions with age and consent before anything is kept (landed in d27f2b264).

## 2026-11-01 12:00:23 EST — scribe `e0eae438501cacaa4dc026bc742215d274cba09e`
Docs (#1546): a final read against the brief: 18 authorities added or newly cited (landed in d27f2b264).

## 2026-11-01 11:57:08 EST — scribe `4082fa869d9813fffeb4ae2d1942d73a4e64ed1c`
Fix (#1535): WHATS-NEW.md ships in every copy of the app, so no story names a private person, and the cut reads every line for an address or a name from the private mapping, refusing by line without saying the word (landed in b452c5ce6, with build 219 and 205 plain-note wording).

## 2026-11-01 11:20:21 EST — scribe `d815a790eaa5`
Fix (#1482, #1528): production builds with the released Xcode whatever the caller set; the upload refuses a beta's app before it leaves the Mac, so no number is used.

## 2026-11-01 11:20:21 EST — scribe `8e57ba98276c`
Cut (#1482, #1528): Scribe 0.1 (219), the first build from the install lane with the released Xcode.

## 2026-11-01 11:20:09 EST — scribe `d7a53eedd32bd7cd9185ea322c0ae23f9e50eb68`
Docs (#1535): the plain build notes reworded after a stranger's reading (1 clear of 15 before, 5 after, all 15 say what to look for), the rules and the cut's refusal say what it taught, and the audit says why build 218 never reached TestFlight.

## 2026-11-01 10:58:01 EST — scribe `137035fa1349292152bee363135edec22467167b`
Docs (#1546): adversarial pass 2 applied: one lawful-as-possible forfeit design, 70 authority fixes, 167 sentence fixes, #1549's market read against the memo (landed in 46cad73ec).

## 2026-11-01 10:58:01 EST — scribe `4b7b808ca88cdf4edd1ef39441c40e7e5c486792`
Docs (#1546): first reviewer fixes; every onboarding question says why, what a no does, and how it is recorded (landed in 46cad73ec).

## 2026-11-01 10:58:01 EST — scribe `416048a3dea4062da134b0ff7fc977fbf77ebf9c`
Docs (#1546): ELI5 names the law behind each worry; a stake is a pledge, never a "bond" (landed in 46cad73ec).

## 2026-11-01 10:58:01 EST — scribe `582af9a7d7d09a3993ab28f5188065672cee2805`
Docs (#1546): legal memo, onboarding, rules draft and ELI5, with 296 verified authorities (checkpoint before adversarial pass 2) (landed in 46cad73ec).

## 2026-11-01 10:58:01 EST — scribe `3cce1ee10b27699b02e8b3719d7babad72888252`
Feature (#1546): legal. site: an authority cited for several points shows each pinpoint, quote and use (green) (landed in 46cad73ec).

## 2026-11-01 10:58:01 EST — scribe `e36679e0f8094b9dc84de4c83eff835ec46129a0`
Test (#1546): legal. site: an authority cited for several points shows each pinpoint, quote and use (red) (landed in 46cad73ec).

## 2026-11-01 10:58:01 EST — scribe `cc6bbbed8a97cd1850348ae85b5aac156dedaee4`
Feature (#1546): legal. site: a citation placeholder left in a page stops the build (green) (landed in 46cad73ec).

## 2026-11-01 10:58:01 EST — scribe `8e0f11c1e5e45106843602ac831f94f7a5d766d0`
Test (#1546): legal. site: a citation placeholder left in a page stops the build (red); docs/legal README (landed in 46cad73ec).

## 2026-11-01 10:58:01 EST — scribe `76003966ae9606723757fa111a6765eae3a5c984`
Feature (#1546): legal. site: links to a missing section or page stop the build (green) (landed in 46cad73ec).

## 2026-11-01 10:58:01 EST — scribe `09e78b889fba5547f5fe3aba0ad8761a02bf9a64`
Test (#1546): legal. site: a link to a missing section or page stops the build (red); deploy script and README (landed in 46cad73ec).

## 2026-11-01 10:58:01 EST — scribe `64661219c3850ddf4d1b3ffe41acb43e8e1c0ffd`
Feature (#1546): legal. site builder and loopback server (green) (landed in 46cad73ec).

## 2026-11-01 10:58:01 EST — scribe `58cef87a79f28c41d64da9a648c399af65f6186b`
Test (#1546): legal. site: the source header, the draft notice on every page, references, privacy stops and the loopback server (red) (landed in 46cad73ec).

## 2026-11-01 10:53:23 EST — scribe `875dbd7bdbb4663b6f9c1b253c1f7e93ad049a96`
Fix (#1536): a companion request names a recording its writer owns, so no stranger can put one into his follow-along's feed.

## 2026-11-01 10:52:43 EST — scribe `ca8ba1d6745f0031a5ab24d47bc4b4bec98edf16`
Merge (#1530): scribe share shares lines in one action (the app's own row, a named state for every wait, the card the moment it passes, the og link; no link for a share that cannot pass), proved on 10 of his real lines (family names, the client's name, addresses, a phone number, spoken emails all scrubbed); a guard on protected links in scripts; the audit.

## 2026-11-01 10:47:31 EST — scribe `6d4a095503889540d112f1d73cb91bc4dc7d2783`
Docs (#1544): scribe-agent-faq's open questions quote his 08:53 word sending securities and betting to the law agent (#1546); the classification still waits for its memo and his ruling.

## 2026-11-01 10:43:15 EST — scribe `5e345d87888d41f6a839771ad4a1cda1eedc5df5`
Fix (#1542): the emoji sale's Solana memo is 24 hex characters, because the old memo cost 36,695 compute units where the reference x402 client gives a whole payment 20,000; proved end to end on a local validator (agent and person, one transfer of exactly 14280000 per sale) and redeployed.

## 2026-11-01 10:41:24 EST — scribe `0e84e9f67dd771fbae0cbd993dd08ce925989ac3`
Fix (#1535): the cut's What's New check refuses the cut cleanly when it hangs instead of raising a traceback, and its 30 s bound carries its measured reason (0.25 to 2.1 s at load 230-270 under utility QoS and nice 10) (landed in 30e0c16fc).

## 2026-11-01 10:40:03 EST — scribe `985fd2a35d0235959ff7378dd8f8d31bf01dfb64`
Decisions (#1550, ADR 0118): no agent changes what he decided. A doubt is a question for him with his words, argued against by an independent model first; one list of what waits on his answer (the asks entity, live in production), one notice carrying its question id, his answer applied in his words, and a forged tap changes nothing.

## 2026-11-01 10:30:11 EST — scribe `01c49b76033f246765c33fcc03a4ef966b09757d`
Fix (#1536): a recording's lines, lines in progress and attachments are written only by its owner set and shared writers; any signed-in account could write them under another person's recording id.

## 2026-11-01 10:34:02 EST — scribe `91560bc823652e1dc5898ebd8ac23e36371d6b8a`
Merge (#1530): og.pisspoursoftware.xyz carries every protected words, tracker and books path with a wordless card; his passed shares are public scrubbed pages (indexed, sitemap, IndexNow, 410 when unshared) kept in step by the card service (a 2 s look, a 10-minute sweep, a second leak check); a sealed line left the page 0.7 s after the seal on the throwaway proof.

## 2026-11-01 10:32:25 EST — scribe `08f9b40becc7243b40adf53567105b5513b291d4`
Merge (#1551): the Vakyume install page drafted behind Cloudflare Access at vakyume.pisspoursoftware.xyz (a KeepAlive page server on the mini, his login only; the #1547 header sweep passes; nothing public); implementation 385ef98c0.

## 2026-11-01 10:29:20 EST — scribe `d731041f717bf2963f90d9b0ea481811aefc5d2e`
Merge (#1551): why a stranger installs Vakyume ("did you say that?", from the Halloween party's own words), the first run walked from the TestFlight link (3 to 6 minutes, estimated), a draft install page with the #1547 header, and Health's heart-rate sheet skipped on an iPhone with no Apple Watch paired (red then green on the mini; What's New 219); implementation def69348c, 29f1d0ad4, baa91b482, 0759940c7.

## 2026-11-01 10:24:38 EST — scribe `a703524c47a710627bac8472c05f6024880d3829`
Feature (#1542): sell an emoji for exactly $14.28 over x402 from a Cloudflare Worker (devnet and Base Sepolia; mainnet shut), the emoji schema in production, and a reconciler that writes each sale to Instant only after its own chain read; 512e43550 lands its lazy schema import.

## 2026-11-01 10:19:40 EST — scribe `3c1225ac824a07edde2e90549afc46e4caf24392`
Merge (#1549): proof of now landed on main: Scribe's recursive frames as a protocol a stranger can check (ADR 0117, docs/proof-of-now/, scripts/proof-of-now/, 48 tests); no app code, schema or FEATURES.md change.

## 2026-11-01 10:18:19 EST — scribe `19976dae220c8ffe815ef3768c75edf8ebcc3591`
Docs (#1549): ADR 0117 and the pon/0 format: spec, threat model as eight user stories, challenges ranked, a live game end to end, the market (design only), and the audit of every measurement (landed in 3c1225ac8).

## 2026-11-01 10:12:10 EST — scribe `cc88a59c1dc3d3dd3b663455d4f33bca1d440c64`
Fix (#1549): rung 4 only from a checked App Attest attestation and an assertion over every link; the first checker read the bundle's own attested flag (landed in 3c1225ac8).

## 2026-11-01 10:08:56 EST — scribe `c8176e13866c4499a6a328060458e4b720d4f4b3`
Feature (#1549): witnesses cite each other's real links both ways, and a market's window policy fails a late commit by name (landed in 3c1225ac8).

## 2026-11-01 10:05:17 EST — scribe `79aef277a922617e2e9dd5d23a2cb6fa7aa494be`
Feature (#1549): a public run, frames drawn with Solana mainnet blocks (read only) and batches logged in Sigstore's staging Rekor, passes a stranger's checker at rung 3 (landed in 3c1225ac8).

## 2026-11-01 10:00:55 EST — scribe `bc0cbee0a57fa8fdd440922f90e237905f6634fe`
Feature (#1549): a transparency log as the public commit (Rekor entries checked offline against the pinned key) and moments on two clocks (landed in 3c1225ac8).

## 2026-11-01 09:56:01 EST — scribe `dea0d3c2a0c833843dd51a280cebb1b2c216db44`
Feature (#1549): a recording's audio clock through its capture gaps, and two witnesses of one room measured (audio r 0.964, words 93.2%, against low controls) (landed in 3c1225ac8).

## 2026-11-01 09:35:04 EST — scribe `9ed80484bd7744d97d823d9fc84ad18c23823b92`
Feature (#1549): App Attest checked offline with Node crypto only; Apple's sample attestation verifies at its own time against the pinned root (landed in 3c1225ac8).

## 2026-11-01 09:31:30 EST — scribe `cf7073a74acfadd4340d78638ab436316b47ceba`
Feature (#1549): verify a whole moment, the stranger's CLI, and a live interlock run (landed in 3c1225ac8).

## 2026-11-01 09:27:56 EST — scribe `02a79287818ac2a4d628154aa9b9bcd1de1b71a8`
Feature (#1549): Solana as the public clock: the newest block as the beacon, a hand-built memo as the commit, mainnet writes refused (landed in 3c1225ac8).

## 2026-11-01 09:26:08 EST — scribe `0922ff3eed7a4082de261c66732c6acc125cfaa2`
Feature (#1549): the coded border measured on Recording 337's 144 real frames: a 2 px ring reads back with 0 errors (landed in 3c1225ac8).

## 2026-11-01 09:16:22 EST — scribe `9715ca5eb150119c69f655f0e6c4d456bb43f30b`
Feature (#1549): the coded border, a 256-bit challenge as a ring of colored cells (landed in 3c1225ac8).

## 2026-11-01 09:14:59 EST — scribe `2c3ff5a53bf30b66e79f9705e5675d970bfc89c9`
Feature (#1549): Recording 337's real frames chained and attacked seven ways, each caught (landed in 3c1225ac8).

## 2026-11-01 09:12:46 EST — scribe `12d09152db932425cd8fad0158869f09bd2b8a9d`
Feature (#1549): the proof-of-now core: links, chain, RFC 9162 Merkle, commit-reveal, color challenge, interlock, confidence ladder (landed in 3c1225ac8).

## 2026-11-01 10:12:43 EST — scribe `3a138d9cb066626c7cfd4bdf1886bbaa270fc12a`
Docs (#1544): scribe-agent-faq's filing step says to give every --segment line its recording (a bare line is read in the live recording, #1553) and that unlabeled or "speaker N" lines need --voice-reading.

## 2026-11-01 10:09:43 EST — scribe `44b7197a91906a8c7591fb3b5d7d380931936e9b`
Fix (#1544): scribe faq finds an entry by its key: agents copy keys from the list and the pre-plan pointer, and the BM25 scorer read a hyphenated key as one word no entry holds.

## 2026-11-01 09:18:31 EST — scribe `c40c14475468badd8ece3a234618b03fbe085bd8`
Fix (#1544): scribe faq names its reader the way the mirror's socket accepts (1 to 40 letters, digits, spaces, dots, dashes).

## 2026-11-01 09:17:41 EST — scribe `e9058629ad185e2d0ee8fdf9f96c04568b8ef3f3`
Docs (#1544): the scribe-agent-faq skill, the core guide's "Look here first" pointer, ADR 0116 (the FAQ derived from the decision log and the feedback store, readings in the row's note, no schema push), his words in the feedback history.

## 2026-11-01 09:13:03 EST — scribe `459d3dd0c07d0ae4a7ba2bf6f650032d3a7c830f`
Feature (#1544): scribe faq, the agent FAQ: what agents flag to Michael and how he answered, read from the decision log and the feedback store (ask, list, show, add, check, export); the 5-minute round writes ~/Scribe/faq/index.md; pre-plan verdicts end with the consult line.

## 2026-11-01 10:13:10 EST — scribe `4bf299df7242644389840ae6abba94812ae1ef11`
Fix (#1545): the Durable Object chain listener keeps one reconnect pending per network (heartbeats and failures had multiplied retry chains against providers refusing Cloudflare egress) and no longer hears a socket it dropped (landed in 719596202).

## 2026-11-01 10:11:15 EST — scribe `2b865af3418857770baafd06430b025126000bac`
Docs (#1535): build 218's TestFlight Try works for a tester with no recordings yet ("Open a recording, or record for a minute and stop"), and the build skill's rule says a Try must (landed in e4ceba0ec).

## 2026-11-01 10:11:15 EST — scribe `837fbdf3081cffc07f3f6172cb4fe067e914b6a6`
Docs (#1535): the plain-block rules in scribe-builds and scribe-install, the audit of why the TestFlight page showed build 3's note on 217.1 (a stale page; App Store Connect held 217.1's own), and ADR 0064 section 3's generated file withdrawn by ADR 0114 (landed in c8bedfede).

## 2026-11-01 10:11:15 EST — scribe `01311d61abce03bc52a24be4770ffc562ed51043`
Feature (#1535): every build's plain block in WHATS-NEW.md (what a tester sees, or that nothing looks different, and what to try), required at the cut before compiling from build 218; TestFlight's What to Test from it as "Vakyume build N" after a guard against names, emails, addresses, links and issue numbers; Instant's copy on builds.whatsNewJSON, shown by What's New over the bundled file (landed in c8bedfede).

## 2026-11-01 10:11:15 EST — scribe `0a15afc96211597407acc20f5e81c63a77ccd4fe`
Test (#1535): red: a build's plain note in WhatsNewCore, its copy in Instant, and What's New's list of both (landed in c8bedfede).

## 2026-11-01 09:58:53 EST — foldkit `1e8c5473558e1e8c93a4b1dd7cb7cf8416a8f65b`
Feature (#1547): siteSourceHeader() on technoplato/foldkit main: books and casino name where their code lives in their first line, and their READMEs link back; casino's live pages carry the line.

## 2026-11-01 09:58:53 EST — scribe `b3c8b90228f31637612309dc7c1dc83e831da8b0`
Fix (#1547): the daily site-headers sweep runs under launchd (tunnels from plists, children at application policy, a slow gh read retried once and never read as a missing README); 4 sites pass, issues. pending #1538 (landed in 93248126a and fae2a5ae4).

## 2026-11-01 09:55:55 EST — scribe `5d2e851075959fb57bbf938cdffa6654715e8a53`
Fix (#1545): the Durable Object chain listener backs off properly from providers that refuse Cloudflare egress: one backfill retry per address, and the reconnect backoff starts over only after a socket holds its subscriptions 60 s (it had opened 209 sockets in 20 minutes) (landed in d12bcce76).

## 2026-11-01 09:51:15 EST — scribe `11c4583b209c66dbd052b9128a1a3eb41cc111e9`
Fix (#1545): the chain listener makes a Solana subscription again when publicnode ends it ("Subscription timed out") and backfills that address from its cursor; Ethereum reconnects. The code the 24-hour run measures (landed in 4ec1d95d1).

## 2026-11-01 09:31:33 EST — scribe `2236752e7d0870a452776f31894698d1ee580770`
Test (#1545): a Durable Object as the always-on chain listener, first pass: its own Worker (scribe-chain-do) and the same listener on the mini; an always-on object is billed 60 s a minute (11,059 GB-s of 13,000 a day), deploys reach it after 300 s, the Solana Foundation RPC answers Workers 403 and publicnode rate-limits them; ten live defects fixed; 24-hour run under way.

## 2026-11-01 09:19:00 EST — scribe `7c5306015199118793e0d9dafb0a8c5e7dd77aac`
Schema (#1543): purposes, what he wants his life and work to be, his words or a reading he confirms, owner-only and never deleted; sourceMoments gains the subject purpose and the role wanted, one gold-star moment per line. Pushed to production under his standing approval, drift 0; ADR 0115 (landed in c12fd4b01).

## 2026-11-01 08:50:42 EST — scribe `cada3ce515d42fab56fb90d094b269d073e2b2bd`
Docs (#1537): the audit of reviewing Point-Free's Designing for Isolation episodes (ep380-384) against the pointfree-isolation skill: 16 candidate rules, 16 Swift 6.4 probes, an independent adversarial review; 4 kept, 12 rejected with reasons (landed in 25c6d3ff3).

## 2026-11-01 08:47:57 EST — pointfree-research `dc2dae1f171ff8d71715c4f16d9b0a76bb6478de`
Skill (#1537): pointfree-isolation v2: a Task {} made in a nonisolated(nonsending) function does not inherit the caller's actor (capture isolation: isolated (any Actor)? = #isolation); start a Task.immediate after the state change it shares; store the actor, never an UnownedSerialExecutor; a test of an isolation mechanism needs work that really suspends. pfpipe points preview-only episodes at the full transcripts.

## 2026-11-01 08:42:46 EST — scribe `882efc58c027943ba3d03950e5ccd70fdbf53550`
Fix (#1536): the follow-along's live window asks only for allowlisted owners, so TestFlight testers' recordings cannot push his live one out of its newest eight.

## 2026-11-01 08:41:09 EST — scribe `60d364949dff22feb81398aa39707858c0a8551b`
Feature (#1530): public link previews at og.pisspoursoftware.xyz, a Worker with no secret and no outbound call; cards only from shares the scrubber passed, a generic card otherwise; every other path a bare 404.

## 2026-11-01 08:08:17 EST — scribe `140f665d502d8eba34aeb794c9c610c5be17d001`
Fix (#1536): the media-plays projector catalogs only his owner set's YouTube plays; a TestFlight tester's play no longer downloads into his library.

## 2026-11-01 07:48:31 EST — scribe `47067e96ede7634d6dc141f0d6055aa1dd24f58c`
TestFlight (#1528): the upload works end to end: own App Store profiles with manual signing, a stripped upload copy that fits Apple's 75 MB Watch limit, and N.1 after a refused number.

## 2026-11-01 00:46:24 EDT — scribe `a354854e028b03060578bbea73b01d59e734d6b4`
Feature (#1528): each production iPhone install also uploads that build to TestFlight in the background; blocked until a distribution certificate exists.

## 2026-11-01 00:03:52 EDT — scribe `7d9931b6f812b0330aa2f68cc0ee37d0e7235cff`
Merge #1515, #1526: a build's details and a recording's copies leave the rows lists read; Playback plays real word times

## 2026-11-01 00:03:49 EDT — scribe `ee055c94cff692933fc81432ef09493cea1b1c29`
test(#1515, #1506): the scan lists the line labels' narrow query, which fails on main (landed in 7d9931b6f)

## 2026-11-01 00:03:46 EDT — scribe `afb997beecd383d778665bdbb5f410ab79ff1cf9`
fix(#1515): every reader reports an older build's recording; a damaged copy costs only that copy (landed in 7d9931b6f)

## 2026-11-01 00:03:42 EDT — scribe `087f5468288b6746867c67b6f414d443d63397c9`
fix(#1515): the board keeps the owner its where names, and names itself a known narrow query; WHATS-NEW for the next build (landed in 7d9931b6f)

## 2026-11-01 00:03:39 EDT — scribe `9b478e04505c75a1e942e1a7541781b78c78a832`
fix(#1515): the architecture scan reads the list's and the board's selections: named paths and one literal list (landed in 7d9931b6f)

## 2026-11-01 00:03:36 EDT — scribe `dfdfd52241049527898ea17738d3d856cc55fe33`
fix(#1515): a window's entry keeps its own id; only the comparison with a row's folds case (landed in 7d9931b6f)

## 2026-11-01 00:03:34 EDT — scribe `bf0f68757961c29430effe80b6011cdf9e066c18`
audit(#1515): every attribute measured from production, what lists and live queries send, the fixes and what is left (landed in 7d9931b6f)

## 2026-11-01 00:03:30 EDT — scribe `6fc802e49315b7057004f39541f35ee77dc6fa56`
fix(#1526): green: a finished recording plays from its lines' own word times (landed in 7d9931b6f)

## 2026-11-01 00:03:27 EDT — scribe `73fa2abff9d02948419eb71fff98b2dd904123f3`
feat(#1515): green: a copy writes a row of its own, the list reads no copy, and Playback and follow-along read the rows and the window (landed in 7d9931b6f)

## 2026-11-01 00:03:24 EDT — scribe `c1e177162d10413eaad85f42bb7acb2be855c91d`
mirror(#1515): green: the mirror reads a recording's clipboard rows beside its window, and shows each copy once (landed in 7d9931b6f)

## 2026-11-01 00:03:22 EDT — scribe `d54939aaaefc748cd6ed38981323ba359d12f68e`
schema(#1515): green: recordingClipboardEntries, a copy a row, and its backfill from the recording row's window (landed in 7d9931b6f)

## 2026-11-01 00:03:19 EDT — scribe `6eeb9ed22834df53a7a3f101113d7fd5626dde8d`
fix(#1515): green: the home board selects what its rows decode, and Playback's and Recently Deleted's transcription rows too (landed in 7d9931b6f)

## 2026-11-01 00:03:16 EDT — scribe `14bfa3b509bd9c205950cf05964f4846e9359000`
feat(#1515): green: a recording's create is the one write that names its build; lines, the list and the recording's own queries carry none (landed in 7d9931b6f)

## 2026-10-31 22:57:37 EDT — scribe `96a09bf420ba7c0e62653e8134eef20366e576d5`
Release (#1482): Scribe 0.1 (217): instant-data-swift pinned exactly at 1.9.64 (plan 067c58e95, #1510 bridge 526dfad7d, pin 95e2ab528, cut 5f2cb7814, change log 8ee334f52), carrying #1510/#1463's compressed outbox body and #1510's write recorder; #1507 (b, c) and #1506 line labels ride along from main.

## 2026-10-31 22:57:37 EDT — instant-data-swift `477797eeeeba61750257d4b94e09256503b5a85f`
Release (#1482): v1.9.64 tagged on 5067e0fe (release document faae749d, change log 5067e0fe), from main b2156d7d: #1510/#1463 compressed outbox body (cb95ef5d) and #1510's write recorder with its cost fixed (9922c9bd). Forward-only storage; no API change. Focused suites: 139 tests in 10 suites passed (mini).

## 2026-10-31 22:46:10 EDT — scribe `d5a41fff48a6b3b73930e03732788282368df84e`
Perf (#1507, #1506): landing 2 of perf-waste-fixes. Every energy-ledger minute row carries the process's memory (footprint, lifetime peak, Neural Engine footprint) from the proc_pid_rusage read it already makes; the interface bytes come from the kernel's 64-bit counters with each interface's index, so a VPN tunnel made again counts from zero (55,128 of the VPN's 58,119 MB on the 10-31 pull were 18 such restarts read as 32-bit wraps) (red f7aa36d60, green ef4ac5b34, test fix 5398cf32b). A recording's line labels select what a chip reads, 186 of 423 bytes a row (red 3d2e6aeda, green 1fe01dd57). The wasted-work audit's addendum (7db8fc4c0). 168 + 16 tests pass on the merged branch.

## 2026-10-31 22:04:26 EDT — instant-data-swift `9922c9bded0c9811866e47bc855c1fc96d9cb61d`
Perf (#1510, #1285): the write recorder explains a statement shape once a process for each schema signature, not once a store (red 7495e6aa, green f63de075; switches 527b6b8d). perf-gate-1491's bisect had put the recorder at +0.26 ms on the cross-SDK runtime benchmark's write (a new store each iteration); switches found all of it in the statement counting's per-store EXPLAINs. Mini, release, three rounds, on against off: a store's first write 0.645 -> 0.459 ms (0.384 off), relaunch 1.41 -> 1.26 (1.14), reconnect drain 0.90 -> 0.81 (0.76). Ready for a build with the compressed outbox body (cb95ef5d).

## 2026-10-31 21:58:17 EDT — scribe `ddf8cc6f7dee449fa27238aa5d5e61293fba4514`
Release (#1482): Scribe 0.1 (216): instant-data-swift pinned exactly at 1.9.63 (plan c3cea8acb, pin 3bb2d2eb1, cut d7e938345, change log fff6a628a), carrying #1491 amendment 3; nothing else on Scribe main since 215.

## 2026-10-31 21:58:17 EDT — instant-data-swift `b92da3bdd82601d9862ac174b9ac090bddc97739`
Release (#1482): v1.9.63 tagged on ae52f3d7 (perf dcbdc3b3, release document 4cc67655, change log ae52f3d7), a release branch off v1.9.62 with the source and test diff of main's 15629f06 (#1491 amendment 3: the outbox tail is one entry of a creation-order index, not a sort of every row; transact hold p50 2.70 -> 2.60 ms, plan hold 1.35 -> 1.04 ms) applied, merged here (main's code kept over cb95ef5d). Leaves out the #1510 write recorder (d3b08d41) and compressed body (cb95ef5d). No API or conversion change; the store adds one index on open.

## 2026-10-31 21:19:30 EDT — instant-data-swift `cb95ef5dceafd0cc6aba71ddc350a324880243cd`
Perf (#1510, #1463): a live write's outbox body is stored compressed in its leaf (a format byte, its JSON's length, raw deflate) and its lifecycle derived from it, so on the phone's 10-31 store 6 of 8 live cells fit the 1,002-byte leaf where each took two to four overflow pages (red ef3862c9, green a6debcdf, fixes 4bb6ddc0 9b2b25ce 6efccd91; change log 5778f111). StorageIOExercises.aLiveWritesStepsByBTree (48 overlapping Scribe writes, one job): a save 16.3 -> 13.2 log frames (65.5 -> 53.1 KB), an echo 18.9 -> 17.5 (76.1 -> 70.6 KB). Budgets count JSON bytes; text bodies still read. Whole bundle on the merge with main: 1,641 tests, only load-timing failures, each passing alone on the mini; 154 tests in 10 suites at the final merge. Cost A/B (mini): transact hold within noise. An older build cannot read a compressed body.

## 2026-10-31 21:05:06 EDT — scribe `dae81af750452d32ac5942b1e7cf89121a3457d9`
Release (#1482): Scribe 0.1 (215): instant-data-swift pinned exactly at 1.9.62 (plan 7387dbacf, pin d6e5f9a0a, cut 052c2b7c2, change log 6c79ab166), carrying #1494; #1515 and #1525 on main ride along.

## 2026-10-31 21:05:06 EDT — instant-data-swift `1432f5cc5495eeeb7325109f4ec93813754856b2`
Release (#1482): v1.9.62 tagged on c85a9531 (perf e2fb5be2, release document ff86efd1, change log c85a9531), a release branch off v1.9.61 with the source and test diff of main's c17bf998 (#1494: a server frame plans in fewer persistence turns, 12 -> 6 for a 50-row refresh; a retried apply names its stale stages) applied, merged here. Leaves out the #1510 write recorder (d3b08d41). No API, storage or conversion change.

## 2026-10-31 21:03:54 EDT — instant-data-swift `15629f06d86a0a95fc630203fd656b3a7b43c881`
Perf (#1491 amendment 3): the outbox tail, which every local write reads inside the operation gate and every server apply's plan reads twice, is the last entry of a creation-order index instead of a scan and sort of every outbox row (red e10668ae, green e712d3e3); the plan guard (no statement a live write runs reads more of the outbox) and #1115's frame budget 24 -> 25 for the index's page on the save and the echo (7a67778d); ab-commits.sh resolves its trees one at a time (d8185dde). One job on the Mac mini (release): beside load the transact hold 2.70 -> 2.60 ms and the plan's 1.35 -> 1.04 ms; the plan's CPU a call alone 852 -> 807 us. After merging main: 236 tests in 23 suites passed (laptop, debug, 17 known issues).

## 2026-10-31 20:54:23 EDT — scribe `43d47ca00a0022b32e66181e01c6cc06aab443ec`
Release (#1482): Scribe 0.1 (214): instant-data-swift pinned exactly at 1.9.61 (plan 199c87bd9, pin 78f05acb2, cut 335d40599, change log e460ce467), carrying #1504, #1497 and #1496; #1515 on main rides along.

## 2026-10-31 20:54:23 EDT — instant-data-swift `73a28f2b4ab34f09733c6513481f92313ff54e9f`
Release (#1482): v1.9.61 tagged on fb930584 (release document ee13ba65, change log fb930584), a release branch off v1.9.60 with the source and test diffs of main's 3374ba97 (#1504: temporary structures in memory) and b60a2c09 (#1497/#1496: the kept receipt fingerprint, one task per frame) applied, merged here. Leaves out the #1510 write recorder (d3b08d41). No API, storage or conversion change; 32 tests in 6 suites pass on the release tree.

## 2026-10-31 20:24:31 EDT — instant-data-swift `c17bf9980adf56b3c076fb0719c4bc0f1a27f025`
Perf (#1494): a server frame plans in two persistence turns after its seed (the planning reads with the reduction's context in one turn, the plan's begin with its first reverse body page, no empty trailing pages, the plan's end with the status read) and a retried apply names where each earlier attempt went stale (part 1 red b27bca3f, green 4f2e76e9; stale stages red 47f0573b, green 3f04436d; turns red 670758fa, green 5922e9af; docs 278806cc, 26ad0b2c; change log 73738de5): a 50-row refresh's persistence turns 12 -> 6, over a pending write 13 -> 8; Mac mini, release, interleaved: library CPU and write latency unchanged, attempts per frame 1.116 -> 1.159, whose sources are #1524.

## 2026-10-31 19:31:14 EDT — instant-data-swift `b60a2c093ac47ef23378dfa75444f1769bb8e764`
Perf (#1497, #1496): the delivery claim and the acknowledgement reuse the receipt fingerprint the save computed, keyed by a hash of its six inputs (red 13699326, green a55a0912, inputs key ca5c830e), and a send starts one task where it started three, with one deadline watcher per socket and no timer per send (red af675e6b, bench 7d024be3, writer 0a7a9595, 4bd0f806, 66d372e8, 40e83b28; change log 848d72e9). Mac mini, release: acknowledgement CPU per call 834 -> 506 us alone and 613 -> 419 us loaded, outboxClaim 2,278 -> 2,051 us loaded, localSave 1,733 -> 1,914 us loaded (the key's hash; #1523 carries the rest), save, claim and acknowledgement together -5% loaded (recording exercise against main 62c16ebf, interleaved in one job); CPU per send 24.58 -> 20.69 us, tasks 63,000 -> 21,001 for 21,000 sends, the 5.5 s timer tail 0.60 -> 0.35 ms (measureTheSendPath against 7d024be3).

## 2026-10-31 19:08:57 EDT — scribe `e14305ded95347015e7136a6d1cd8a240092e790`
Schema (#1515): buildDetails, one immutable row per owner and content hash, linked from recordings, transcriptions and sharedRecordings (ADR 0109).

## 2026-10-31 19:03:07 EDT — scribe `2cb05b71e53b4c732aa6361cc9c85088215ece38`
Release (#1482): Scribe 0.1 (213) cut from main 97fb01384 (plan dfb5695b0, cut 83dc64994, change log 3869847b5), carrying #1503, #1506 (landing 1), #1508 and #1507/#1510's Scribe side; instant-data-swift stays pinned exactly at 1.9.60 (no library fix after it has a READY FOR BUILD line).

## 2026-10-31 19:02:52 EDT — instant-data-swift `3374ba97eaf69ab94061a5656f7ad44fdfd7ebde`
Perf (#1504): every store connection keeps SQLite's temporary structures in memory: the writer from the end of its bootstrap (after the one-time migrations, before the server apply's staging tables) and when it reopens, every read connection at open (red 6ec56cba, green a92b8ca4; change log c843402c). A device's ledger counted 34,124-36,677 temporary-file writes an hour of recording (19-49 MB/h) and 470,007 across eight launches; expected 0. 40 tests in 8 suites pass on the branch merged with main. Plan amendment 3: #1500 waits for #1165 (a local write to an entity on disk but not in memory erases its other facts; red test confirmed).

## 2026-10-31 16:08:46 EDT — scribe `655e5f00eb2fe4eff2ab8a0a9bb4059b43520ce2`
Fix (#1508): the recording Live Activity drops its 60 s keep-alive and its 90 s stale date (Michael chose option 1); new words still go every 5 s behind and 30 s in front and state at once, the clock counts on the device by itself, and about 60 of the 107 updates an hour go away.

## 2026-10-31 18:34:51 EDT — scribe `85839caa580e8b53eaa0b6b08984543dfbd42391`
Telemetry (#1507 a) and recovery (#1510, #1463): a diagnostics spool's compaction counts the bytes it rewrites under diagnostics.spool in the energy ledger (red 1b9914513, green 2b5961326; on build 208 the collector lane's compactions wrote 1.29 MB a minute that no writer named), and scripts/recovery/recover-recording-from-outbox.mjs inflates a body instant-data-swift stores compressed, text bodies still read (red c070c27b4, green 6ade1b1c9). Change log e335051c6.

## 2026-10-31 17:58:36 EDT — scribe `334c150a2256dff65a8d82e71d3d1d9a4350c4ef`
Perf (#1503, #1506): landing 1 of perf-waste-fixes. Each audio chunk sent and each server message on the live transcription socket is counted in the energy ledger (speech.stream-send, speech.stream-receive) instead of a device-log line: 82% and 8.4% of the phone's 10-31 log, 63-70 MB an hour of recording (red 682941c7d, green 10fa5b026). The chapters query filters retiredAtMs null on the server, 225 KB -> 25 KB a restated frame for the recording chaptered live, and a held audio-keeper pass reads no audio rows (red c21743187, green b5e8b37bd). #1507 (e) documented (dcb21c180).

## 2026-10-31 17:48:43 EDT — scribe `046ce3d54fc28b6875c485e70f2bf81131241649`
Release (#1482): Scribe 0.1 (212): instant-data-swift pinned exactly at 1.9.60 (pin 8a137eb52, cut 1489bdecd, change log 4c18f316a), carrying #1491; What's New 210 gets #1495's interleaved A/B.

## 2026-10-31 17:48:43 EDT — instant-data-swift `26c43bccc99b246b4a015f2d1b37be9b0f64b186`
Release (#1482): v1.9.60 tagged on a00c1618 (release document cbda8b88, change log a00c1618), a release branch off v1.9.59 with #1491's four commits cherry-picked from main (99a46951), merged here: a local write does less hashing, tight-loop transact p50 0.476 -> 0.389 ms. Leaves out the #1510 write recorder (d3b08d41). No API, storage or conversion change.

## 2026-10-31 17:39:13 EDT — instant-data-swift `99a46951afc3d9e270e679190f6a6358a5cdf889`
Perf (#1491): a save's two SHA-256 digests write their hex into one string (red cd3faf28, green d564a099), and a new write's row write no longer computes a forward wire-intent fingerprint it never reads (red aa18c4af, green 4ff5e5c4); ab-commits.sh builds its trees side by side and runs a test filter at each commit; docs/audits/2026-10-31-transact-hold-1491.md. One job on the Mac mini (release): tight-loop transact 0.476 -> 0.389 ms (-18%); after merging main, 638 tests in 31 suites passed (laptop, debug, 20 known issues).

## 2026-10-31 16:18:36 EDT — scribe `bf0364538cb2998fb275d337b48b62bb10477475`
Release (#1482): Scribe 0.1 (211): instant-data-swift pinned exactly at 1.9.59 (pin db21c0a90, cut d8f028b3f, change log d40dc5a42), carrying #1493; with #1501 since 210.

## 2026-10-31 16:16:26 EDT — instant-data-swift `62c16ebf20eb70958de2263cd23ae4da63a178cd`
Release (#1482): v1.9.59 tagged on 1d9ba2ba (release document 0d24c626, change log 1d9ba2ba), cut from main at 81c07e43 and merged here: #1493, a query observation is one stream. Leaves out the #1510 write recorder (d3b08d41). No API, storage or conversion change.

## 2026-10-31 16:12:31 EDT — instant-data-swift `d3b08d41fe307215643f74463b1a3b857d01c213`
Feat (#1510): the write recorder, InstantSQLiteWriteRecorder: every page the store's log takes and every checkpoint copy, by table or index, by write statement (runs, rows, pages, the b-trees it writes) and by store call, over time, learned from the pages SQLite already reads and writes (red 6434d6e2, green cb989369, fixes 07156001 be771453). Mac mini: its tests 8/8, one checked frame by frame against the log file and dbstat; the audit docs/audits/2026-10-31-writes-1510.md (a save 24.4 pages across 17 b-trees). Its own cost is queued; READY FOR BUILD waits for it.

## 2026-10-31 15:56:21 EDT — instant-data-swift `dffd9a0629b07bf718c467f175203083fde4606e`
Perf (#1493): a query observation is one stream, written by the store and the live query's server error under one lock and read in its consumer's own pull (red 02ef83f5, green 6256949a, exercise c5f7c882, doc b00e2d04; change log b6a3274e): library tasks per open live FetchAll 7 -> 1, the process's alive tasks with 48 live observers 290 -> 50 (xctrace), publication -> wrapper value p50 2,631 -> 681 us (Mac mini, release).

## 2026-10-31 15:22:44 EDT — scribe `e565fa39a8a0edd0adf89dbc70428a604ede5edb`
Perf (#1501): the recordings list's page carries no build provenance: the list selects no buildInfo on recordings or on its transcriptions include, and a line's final writes its transcription's counts without buildInfo, which the create sets once (red 8e71fdad3, green d1d1d0a43); stored list pages on the 10-30 iPhone store copy 617/594/471/108 KB, buildInfo 74/80/72/96% of each.

## 2026-10-31 15:14:30 EDT — scribe `cef2d9a7d9269aede44ca8f4c22d3b144d835906`
Release (#1482): Scribe 0.1 (210): instant-data-swift pinned exactly at 1.9.58 (pin 000210f5f, cut 83dec0324, change log 6813cf9e7), carrying #1495; with #1510's app half and #1499's heads-up wording since 209.

## 2026-10-31 15:12:35 EDT — instant-data-swift `97241036e8284525b9ac05957cd9af12f72c2622`
Release (#1482): v1.9.58 tagged on this merge (release document 02566ad4, change log 3431e78b): #1495, an observer keeps the ids its result shows, collected once per result. No API, storage or conversion change.

## 2026-10-31 15:06:17 EDT — scribe `b87c51f61a34bf590b9a185e78b5076dfe6585fd`
Feat (#1510): each minute row of the energy ledger names the store's SQLite pages by table or index (at most 16, each with its three largest store calls) and by write statement (at most 12: shape, runs, rows, pages), counted between two reads of instant-data-swift's write recorder (red 8d0bf7a4, green 2fdd4522; change log 27448522f). Empty until the library tag that carries the recorder is pinned.

## 2026-10-31 14:54:08 EDT — instant-data-swift `e6e719134d2a754bf08489781ed5052d46642fc9`
Perf (#1495): an observer keeps the set of ids its result shows, collected once per result and kept while it holds that result, so a publication no longer rebuilds it for every change it judges and again for the splice (red 3cce5ca1, green 9051d75e; a phone-shaped publication fan-out exercise ff8fb803; change log 8ccd5d57). Measured before on the Mac mini (release): a final's publication p50 18.4 ms, of which re-materialization 92%, the id sets about 1%, wasLastHanded's equality about 0.1% (so no fingerprint was added).

## 2026-10-31 13:51:10 EDT — instant-data-swift `4ba76de7f91ae84b30b7a2ccd72bd27b3701d12c`
Perf (#1492): the live session keeps one attribute resolver per server schema instead of indexing all 2,283 attributes for every mutation it sends (red 8b5a4584, green 14ee7622); mutationEncode CPU per send 2,650.1 -> 14.5 us on the Mac mini (release, recording exercise, 90 sends).

## 2026-10-31 13:45:14 EDT — instant-data-swift `c9dc143dd60615479083b7a24522c0c5844ba86d`
Perf (#1498): a one-shot read writes its answer to the query cache only when it changed, and never encodes it on the persistence actor: the row keeps its answer's digest and, in columns, the last read's time, revisions and sequence, which readers lay over its JSON (red 38c426f6, green 2c1c003d; change log f07f53fc). A fresh store's first answer takes one more persistence turn (relaunch pins 14 to 15). Before on the Mac mini (release, the recording exercise sampled 60 s at 1 ms): queryOnce 802 ms of CPU, saveQueryCache 553 of it.

## 2026-10-31 13:32:48 EDT — scribe `20b7467ed46e247ffbca5f918e9b4856f08d42d2`
Audit (#1509): the whole system, not one cause: the phone's cost mapped by state and subsystem from the 10-30 powerlog, MetricKit and the 10-30 and 10-31 energy ledgers; the floating bar's breathing symbol behind the lock with the screen on (#1502, +8.5 points of a core for 85 of 122 background minutes); 1.9.56's write fixes verified on the phone per event (claim -67%, ack -47%, apply -56%) while the save stays at 103 KB; #1491's 4.6x was the mini's clock state; filed #1511 #1512, queued six fixes. Landed as merge e5fe2a29051aec4ee41098ba14ef43f6337f36f3.

## 2026-10-31 13:01:39 EDT — instant-data-swift `1e1ba548d0b25b1c5ae439a894ba9a94dbc07474`
Perf (#1491): a new local write encodes its body once, its 8 MiB bound read from the bytes the save writes (red efc0656f, green 02b7cf8a); scripts/contention-exercises/ab-commits.sh compares commits in one job on one machine, alone and beside a CPU load (the 10-24 baseline run alone on the Mac mini holds 5.02 ms, so the #1482 audit's 4.6x is mostly machine state).

## 2026-10-31 12:46:23 EDT — scribe `e00f51ba8d5738403a09e59a7ac714ba8e0ca8d9`
Audit (#1481): wasted work in instant-data-swift and Scribe after the night's fixes, nine findings filed and queued (#1500-#1508): closed results kept as 207 MB of duplicate, dead value copies; list pages carrying each row's build provenance; the floating bar's per-frame breathe on every screen; the device log at 22 lines a second; a never-analyzed store; the Codable wrapper on stored values; whole-library screen windows; the ledger's unattributed writes and missing footprint; the Live Activity keep-alive as a proposal.

## 2026-10-31 12:43:05 EDT — scribe `5bf97955c537`
Audit (#1482): what this pass did not measure, and the one-job recipe for the task and actor counts (change log fbeca0780).

## 2026-10-31 12:40:54 EDT — scribe `cfe947808dabe72e837ccca7250d57709de1caaa`
Audit (#1482): Swift concurrency, scheduling and isolation in instant-data-swift first, Scribe second, measured (landed bd29efea2 with its change log 65b24b771; issues #1491-#1498).

## 2026-10-31 12:39:25 EDT — instant-data-swift `524bf6e1b2a0d2a9ea021bdd6cb7144d698a9e2e`
Tools (#1482): the recording exercise profiled under sample and xctrace, and an A/B of the writer's SQLite mutex (merge of aa325f311; no difference between FULLMUTEX and NOMUTEX, 0.456 against 0.458 ms per transact).

## 2026-10-31 12:25:02 EDT — scribe `b41e6f2a80fea5a22fd01b0735397ed730c8b762`
Fix (#1489): a library list keeps an episode with no file of its own when its page can be resolved, and an empty list says so.

## 2026-10-31 11:04:21 EDT — scribe `516f163fcd51bd5b0f47720562607b4a6eb38cfd`
Cut (#1393, #1452): Scribe 0.1 (208): a long press on a picture offers Comment again.

## 2026-10-31 11:03:42 EDT — scribe `c71540072b85c93c126583ed70a5e37319d01e39`
Feature (#1457): the image viewer follows the newest picture, offers the newest again, and groups its grid by chapter.

## 2026-10-31 11:03:41 EDT — scribe `a7d01c6bbbfe26e54e70dae38b90387fd28f4cc7`
Test (#1393): 34 layout snapshot references re-recorded after review; 61 repeat with no difference.

## 2026-10-31 11:03:41 EDT — scribe `a8a58df1bdfbdbd07c0b3075b44e63c520c5b94a`
Fix (#1452, #1466): the Comment item returns to a picture long press, and the surface test accepts the drag before the menu.

## 2026-10-31 11:03:41 EDT — scribe `67bde57f2b61a028c69d216752fef866344c9b44`
Fix (#1393): a narrow link card stacks its words under its code.

- 2026-10-31 10:13:50 EDT · realtime-voice · `0b3fac6fd7f2` · #1487: any speech to text runs the full pipeline; Point-Free gets chapters

## 2026-10-31 12:02:29 EDT — scribe `062307a97378ff95013e197a02c33bd27469d331`
Feature (#1490): each device writes its notification settings (authorization, alerts, lock screen, Notification Center, sound, time sensitive, scheduled summary, previews) to its push row at launch and on a change seen in front; scribe notify says Apple accepted a notice, never that a device received it, and --state lists each device. Schema `e093919726c18ae193dee5bff2de3af4bbaf177d` (one optional attribute, pushed to production, drift 0); landed in merge `a4f05db2ee6c7a5045b1ed1e314e2ff63f82bdff`.

## 2026-10-31 10:30:48 EDT — scribe `d44a055efb6e9c2b5a7cbb0c9043bc85e8633b43`
Merge (#1457): the Photos-style design playground, rounds 2 and 3, and the audit with its winners; the playground compiles at the package's iOS 18 floor.

## 2026-10-31 10:30:08 EDT — scribe `8daf8c4bf29cc848b75c23d62cee662106197d35`
Docs (#1457): audit of four blind-critic design rounds: winners, every score, specs with round 3's corrections, 22 pictures.

## 2026-10-31 10:30:00 EDT — scribe `374ebe4ede50ec623225bd9f1ee3bc229e1a9b88`
Fix (#1457): playground round 3: list rows keep their own colors; the paused phase symbol holds 4.4:1 in light.

## 2026-10-31 10:30:00 EDT — scribe `2ec2d200dfb5ba27c0efda41762f8353651f7cc2`
Feat (#1457): playground round 3, every round 2 blocker and high answered; the harness compiles at the iOS 18 floor.

## 2026-10-31 10:30:00 EDT — scribe `18a3dcb400f18a480a61a9ff477fb70e86a07e76`
Feat (#1457): playground round 2, the round 1 leaders revised; no Show All labels, every tap has its VoiceOver action.

## 2026-10-31 10:13:56 EDT — scribe `74679e9a9f4e7a500c80fef04fc151aa569b41d0`
Merge (#1465): the chapters zoom level proven on the simulator, live and in playback, 8 of 8 UI tests; no app code changed.

## 2026-10-31 10:12:53 EDT — scribe `3daf96f0c8504fcbda68485fc6b45c911afdbb62`
Test (#1465): ChaptersZoomUITests pinch playback on its words, read the store's state on failure, and see the share sheet list the recording's own lines.

## 2026-10-31 09:51:16 EDT — scribe `cf3193a0fcf344582d7d844dc15b655cc18d5897`
Merge (#1486): land-1486's presence: ~/Scribe/tools/land installed, 13 hand landing copies forward to it, claims released.

## 2026-10-31 09:51:02 EDT — scribe `35680e99d607689407a483b9cb52c165a06977c5`
Docs (#1486): the landing audit's install section, its index row and the PROGRESS entry.

## 2026-10-31 09:47:58 EDT — scribe `062f7a347d654a2ba1693d82b5ffb0e5ad2242fb`
Merge (#1486): land --prepend, one ledger entry on main from one read of it; landed by the tool itself.

## 2026-10-31 09:47:44 EDT — scribe `0fdbd13b5bb8d4a147282aaa70789eed122d3ad5`
Docs (#1486): land --prepend in AGENTS.md and the audit; about 35 hand scripts read origin/main up to three times.

## 2026-10-31 09:47:01 EDT — scribe `61839ec45ee56c8636d486995d3ce6f7dbb4d01b`
Fix (#1486): land --prepend on the same loop as a branch's landing: one read of main, a fast-forward push, a retry.

## 2026-10-31 09:45:13 EDT — scribe `8b47b088ddb3e477b12bc76d7f68a37de27f4659`
Test (#1486): red: an entry above the newest, a landing between its read and its commit survives, two entries racing.

## 2026-10-31 09:40:21 EDT — scribe `cf3bec32c14661883a401e195a51573996fe3209`
Merge (#1486): a landing never silently undoes another: one read of main, a fast-forward push, a retry; landed by the tool itself.

## 2026-10-31 09:39:41 EDT — scribe `5c06ffeba8b839dae1c28ba4fbfa9244785761dc`
Docs (#1486): the landing race's audit (one drop in 656 commits, already restored), its index row, and AGENTS.md's rule.

## 2026-10-31 09:38:08 EDT — scribe `77607f8ae6162c4a7ef55d6bb475c71bb6d2759d`
Fix (#1486): scripts/land/land.py: the merge tree and its first parent from one read of main; never forced; diff3-base unions.

## 2026-10-31 09:26:42 EDT — scribe `ee16b2584cc2baa4a02562cfc7e97c7f847762f3`
Test (#1486): red: two landings racing on a fake remote lose a file with today's land.sh (7 of 10 fail).

## 2026-10-31 09:31:46 EDT — scribe `3cee0837c549b8c78ec3c4113dbce168011b9629`
Cut (#1393, #1465, #1457, #1449, #1469): Scribe 0.1 (207): the Mac View menu moves between lines and chapters, the image viewer title fits, a map applies its first frame at once.

## 2026-10-31 08:57:11 EDT — scribe `02880730351739bbc13e9e12a89987a2a5f91ed9`
Test (#1453, #1437): the row checks press a line on screen, and the first-line check starts with the layout harness notice closed.

## 2026-10-31 08:23:40 EDT — scribe `fe49cd6ea74b05467180ab637881d8c37732deca`
Merge (#1469): each broadcast frame's JPEG is written once on the phone; the spool takes the extension's file by rename and the recording's copy is a synced hard link.

## 2026-10-31 07:47:40 EDT — scribe `81a5fc58dec386b538d7f5119cd421a828e01458`
Docs (#1469): the audit's section 7 and ADR 0108 amendment A.

## 2026-10-31 07:47:40 EDT — scribe `db5e5e9da6e80bf98d785599b79d25cbf2a9536f`
Fix (#1469): the frame spool renames the extension's file in and the drain's sink links the recording's copy, forced to flash once.

## 2026-10-31 07:47:40 EDT — scribe `18d5f4a7c7e14b11e6b3b6979d009e6a42b47a2c`
Test (#1469): red: a frame's JPEG written once; FileWrites gains move and link; a vanished frame file is skipped by name.

## 2026-10-31 08:05:24 EDT — scribe `ef70f3c978e5cb4b54fa6f97d80bca3ec8e6b4cf`
Feature (#1465): the Mac View menu moves a recording between its lines and its chapters, with one value shared by both menus.

## 2026-10-31 08:05:23 EDT — scribe `c7d50eedf3b11d23ff4457174c6c5791177d9c30`
Test (#1393): the layout harness scrolls to the first line itself, and each UI check starts where it claims to.

## 2026-10-31 08:05:23 EDT — scribe `203eb2b1dd86809474da39bde53976f28b553afc`
Fix (#1457, #1449): the image viewer title fits beside its buttons, and a map applies its first frame without an animation.

## 2026-10-31 06:25:06 EDT — scribe `9dfdf4580f85bd26da9981414b5cb18359998210`
Merge (#1393, #1209): one clock, one chapter type and the seek track shared between the two apps.

## 2026-10-31 07:48:20 EDT — scribe `18ba5013b28c1bf836725ea18727c09d56dd6bb3`
Cut (#1426): Scribe 0.1 (206): instant-data-swift 1.9.56, a stored live result is its rows and nothing waits to be written.

## 2026-10-31 07:27:14 EDT — scribe `e1c5f62f133a1debae4ae02443fe381af3f74398`
Fix (#1426): pin instant-data-swift 1.9.56 in the app, both local packages, the installer and two docs.

## 2026-10-31 05:54:56 EDT — scribe `bcf560de15f8c12048af9e6b6dfa647423b799b8`
Fix (#1426): green: query-plans sizes a stored result by its ownership rows in the rows layout.

## 2026-10-31 01:42:25 EDT — scribe `d19215c91f71c84773b131dd7fe3e37363a1e458`
Test (#1426): red: query-plans sizes a stored result by its rows when the library keeps it as its rows.

## 2026-10-31 07:47:28 EDT — instant-data-swift `1e2153a99449887936ac1e682b1f0c6659a4684f`
Docs (#1426): v1.9.56's checks after the tag: the whole core bundle, 1,613 tests, 2 unlisted timing failures under load that pass alone.

## 2026-10-31 07:42:26 EDT — scribe `b1e262b4dcd420a5fbea2fa8b8463101819a6934`
Merge (#1459): the Playground's harness references, default and AX5, after the restack.

## 2026-10-31 07:42:26 EDT — scribe `4fc707fdffd92e4d9f0388df8a63774d203fbc92`
Test (#1459): the Playground's harness references on the iPhone 17 Pro simulator, default and AX5.

## 2026-10-31 07:29:29 EDT — scribe `9b7514db679ec272c645313c1a782efe4dcfe7c6`
Presence (#1468): landed; progress entry; claims released.

## 2026-10-31 07:29:29 EDT — scribe `49a3cb311a3edb78301a22b851ba64aa5e00f6fd`
Docs (#1468): What's New 205, the camera feed opens and closes without freezing.

## 2026-10-31 07:29:29 EDT — scribe `c264803acf438158ce288dd4d4204069d295912b`
Fix (#1468): the camera panel's preview joins and leaves the capture session on the session's queue, never the main thread.

## 2026-10-31 07:29:29 EDT — scribe `8aa78abc6d41d05f314eba7a3801f9a1d08c451a`
Test (#1468): red, the preview links the capture session on the main thread.

## 2026-10-31 07:20:53 EDT — scribe `dbd6f05a5d41d51736e17a56b215cb75fff94da0`
Server (#1460): re-applies the read fix a concurrent landing dropped (#1486).

## 2026-10-31 07:18:45 EDT — scribe `a2bd09ec1515b0e595dce6164144ef83cd585649`
Server (#1460): lands the WebSocket read fix, its tests and docs.

## 2026-10-31 05:52:37 EDT — scribe `20bdf30cbf133e3771dd29c5ae0352979566c5ef`
Server (#1460): past 120 s of audio not yet decoded the read paces the client instead of refusing it.

## 2026-10-31 05:51:53 EDT — scribe `470625127bc6a2e21afba5f4cc5f373e358d9a6a`
Server (#1460): the WebSocket listen route reads its socket in a task of its own, so its 5 s ping never waits for the decode.

## 2026-10-31 05:51:53 EDT — scribe `362f02b44a68b704b914fa730965fd064d20c3d9`
Test (#1460): a listen stream slower than its audio keeps its socket (live server, URLSession WebSocket).

## 2026-10-31 02:29:46 EDT — scribe `62c6382abf6af2ef2e93e70dc3c6b1face29b57b`
Server (#1460): the transcription server's LaunchAgent leaves launchd's utility clamp (ProcessType Interactive).

## 2026-10-31 07:19:26 EDT — scribe `f401bc9bfe507b2f6b43ed080391d8566aa9020d`
Merge (#1459): scribe design post reads its attempt beside the render and uploads beside the chat's write.

## 2026-10-31 07:19:26 EDT — scribe `5824ddcf74673e18c3785db78268991c3919deee`
Fix (#1459): green: a post reads its attempt while the drawing renders and uploads the picture while the chat's row is written; a chat from client work is refused before the upload.

## 2026-10-31 07:19:26 EDT — scribe `b757bf04f045b120fd7bc3e6841df98161912904`
Test (#1459): red: a post's attempt read runs beside the render and its upload beside the chat's write.

## 2026-10-31 04:02:48 EDT — scribe `bd7b9057264cc21de7385dc84cce94ef2eaff580`
Fix (#1467): the launch reads isProtectedDataAvailable in App.init itself, before the dependencies closure.

## 2026-10-31 01:54:26 EDT — scribe `59396227471f579e5a93fa7923ba69e143c3f182`
Fix (#1467): Scribe Videos' ledger holds its saves after a refused read and joins the file once it reads.

## 2026-10-31 01:53:35 EDT — scribe `c436164d058dda11f53c5135b3562b8305a66d1a`
Test (#1467): red: Scribe Videos' ledger file refused at launch is not written over.

## 2026-10-31 01:51:49 EDT — scribe `78f09f96a4db1347ddf32b0492c22df454c19c29`
Fix (#1467): the launch's app-storage choices wait for the first unlock instead of taking their defaults.

## 2026-10-31 01:50:09 EDT — scribe `77a41d7f7bad257180200bd5164b24729d7bf6c9`
Test (#1467): red: the launch's app-storage choices are not written over before the first unlock.

## 2026-10-31 01:37:32 EDT — scribe `c3959f78cc1987c9b8c0006da8b49d10af471966`
Feature (#1467): a stretch the file key could not use its file reaches the app's lanes when it ends.

## 2026-10-31 01:36:51 EDT — scribe `87a28d041bdf1200fd99cd771ba5b6a91e15978d`
Test (#1467): red: that stretch is reported once when it ends.

## 2026-10-31 03:35:53 EDT — scribe `ae2adcded8131866095d92c25d689f8ffad65ba1`
Fix (#1467): the locked-file test counts ten minutes as .seconds(600).

## 2026-10-31 01:32:13 EDT — scribe `0f36cfada3d52ced4129d2feabc5721fb8186f42`
Fix (#1467): ScribeSharedApplication imports UIKit for the launch's isProtectedDataAvailable.

## 2026-10-31 01:15:38 EDT — scribe `9b2da1c6c26011f4e8b84a24cf0a7d3941fa0e3f`
Fix (#1467): the first unlock reads a locked file at once, a refused read logs why, the watch starts again.

## 2026-10-31 01:15:29 EDT — scribe `6553c8603d55e903d3acf3b62e7b25ab42a15c54`
Test (#1467): red: the first unlock reads a locked file at once, and a refused read names its error.

## 2026-10-31 01:05:54 EDT — scribe `5902ba9185c81fdf0176382c6ff9eaf5eb1cc2f1`
Fix (#1467): a locked file's rereads wait on the injected clock; a key that subscribes late restarts them.

## 2026-10-31 01:02:24 EDT — scribe `8bdaa1e4f6510090fa6136e7f81008a8e8f18cd3`
Test (#1467): red: a file iOS keeps locked for ten minutes is never written over, and its values win.

## 2026-10-31 07:12:47 EDT — scribe `5adac1946a58beea9ce575ca54d44f16c95c638b`
Merge (#1459): the Playground restacks at AX5, its reads select every required field, and its arrival line counts only new posts.

## 2026-10-31 07:12:47 EDT — scribe `3babf10afd97f572496e7449297e8294767f7d34`
Fix (#1459): the Playground's rows restack at accessibility text sizes and titles wrap by words; AX5 broke words letter by letter beside a score or thumbnail.

## 2026-10-31 07:12:47 EDT — scribe `a2bdfcfc0aefe47a1ead110807f15de6ada8c10b`
Fix (#1459, #1466): every Playground list selects the attempt's required fields (FieldLimitedInstantQueryTests); an attempt's picture drags out with its link.

## 2026-10-31 07:12:47 EDT — scribe `3f5766fc888a7dba79fa9ad73f7c3142fd205872`
Fix (#1459): the Playground's arrival line counts only attempts posted since the screen began following.

## 2026-10-31 06:53:51 EDT — scribe `fdc519631edfa91cd84891b1b74a44da0126d217`
Docs (#1478): audit: an APFS clone of warm derived data at a new worktree path recompiles every target (probe, Xcode 27A5194q); builds 199-203 took 19.5-27 min to the iPhone.

## 2026-10-31 06:53:51 EDT — scribe `83104b562067cdf4bdae3788199cbb827e4afcd3`
Fix (#1478): a warm tree left without a branch still checks out the next cut; the installer's dated history header.

## 2026-10-31 06:52:25 EDT — scribe `1682fb0e767f15600de985df37b079b81f988d5b`
Fix (#1478): every cut builds in one warm git worktree per Xcode build at a fixed path, so Xcode recompiles only what changed; busy or refused builds cold in the cut; a failed warm build retries cold once.

## 2026-10-31 06:50:24 EDT — scribe `d58f57013fb95f281dfde3e3d2ad28e349930673`
Test (#1478): red: the warm tree's path, commit, branch, unchanged mtimes, busy lock and new-Xcode cleanup; main's warm build and cold retry.

## 2026-10-31 05:44:32 EDT — scribe `85e69c6c4673f5888e999b2a0e7ee122b7313f83`
Fix (#1478): a locked device refusing the launch after a verified install is a warning in the summary, not exit 1; a failed install still fails.

## 2026-10-31 05:44:32 EDT — scribe `9f745a1ccc0d21495c863185011352b41011aed1`
Test (#1478): red: a locked device refusing the launch after an install is a warning, not exit 1.

## 2026-10-31 06:51:09 EDT — scribe `e99a8eb59d48e3029609ff676fec553d8c5330c2`
Fix (#1465, #1459): the voice-command coverage test's reasons for the chapter controls and the drawer's Playground; no behavior change.

## 2026-10-31 06:43:40 EDT — scribe `4c58567e2c950b8dbed8bcefe8ed751852ffd273`
Fix (#1465): the chapters service asks the model only about recordings the owner's sign-in may write, and keeps a refused write with its reason instead of asking again every scan.

## 2026-10-31 06:42:46 EDT — scribe `fb5583d50666c1c380c7b8ab00fd022f85d4f211`
Test (#1465): red: the chapters service skips recordings outside the rules' owner set before any question, and remembers a refused write.

## 2026-10-31 06:32:41 EDT — scribe `60906ef873c02c1f4022628899dd17d7e69c2e6f`
Fix (#1466): every drag sits inside its row's menu, so a press that moves lifts it; a drag applied after the menu never lifted on iOS.

## 2026-10-31 05:27:40 EDT — instant-data-swift `da073db4dc6ef975ac4248fa5b4fe071a4941dcf`
Fix (#1426, #1440): a stored live-query result is its ownership rows, its facts and a narrow header; every refresh writes exactly its diff, no result's JSON waits, and the header's update reads no JSON. Ships as 1.9.56.

## 2026-10-31 00:17:19 EDT — instant-data-swift `d331eb02bf592547620d593179829fa27514e1ec`
Test (#1426): red: a stored result is what the store holds in a running process and after a kill; its header holds no JSON.

## 2026-10-31 05:25:34 EDT — scribe `764026d3b6d257925244c2da7f6f8a95e1220ffa`
Docs (#1477): ADR 0079 section 12.1: the second path to the model, the loud stop, and the backfill: 99.89% of the missed lines labeled.

## 2026-10-31 05:25:34 EDT — scribe `e8d5c21b6b139ab2e0c7c5f0b682fd2b7129b43a`
Fix (#1477): an id prefix of digits only finds its recording when no recording has that number.

## 2026-10-31 05:25:33 EDT — scribe `b9efdb4d8af100a161b2d54ad05339326db4e023`
Test (#1477): red: a digits-only id prefix was read as a recording number.

## 2026-10-31 03:48:52 EDT — scribe `a7cb7937df4d33eec1a8779837e70404cb800c61`
Feature (#1477): the agents' Now page warns when the topic tagger has stopped (10 minutes of failed looks, or 5 with none).

## 2026-10-31 03:48:52 EDT — scribe `848e490c3cf3ad3b67423e9418b1e6cdd3c921cd`
Fix (#1477): the Mac health check shows the topic tagger's line from its status; never a notice.

## 2026-10-31 03:48:52 EDT — scribe `64254f00d369488f4ca12ba8506bf616ce14baa6`
Test (#1477): red: the Mac health check has no topic tagger line.

## 2026-10-31 03:48:52 EDT — scribe `4a1a25a68f45ecda73b39b86567de768e525de55`
Fix (#1477): the tagger's follow says a repeated failure once, and leaves a status for its watchers.

## 2026-10-31 03:48:52 EDT — scribe `9d8025c866976828ebccad4d9d953e5ac8685d76`
Test (#1477): red: a failure repeated every 15 s is said once; a status is left.

## 2026-10-31 03:34:02 EDT — scribe `d666a567dc6a7f7f82dd42789d167a6f45ce8c50`
Fix (#1477): the tagger's LaunchAgent runs Interactive: as Standard its claude child ran at priority 20 (50 s a call against 3 s).

## 2026-10-31 03:27:15 EDT — scribe `785c3bfb702952e4d275edb7a8bad0618dc2f1b8`
Fix (#1477): the topic tagger reaches the model through the Max logins when every prepaid credit lane is out; same model, schema and rows.

## 2026-10-31 03:27:15 EDT — scribe `52d409d0de6caee842908e89032ed123e3b36dd7`
Test (#1477): red: with every credit lane out of credit the tagger still answers, and says the switch once.

## 2026-10-31 05:21:45 EDT — scribe `20e8ffbb0e47e33122f0ce4386c5f8a627390f01`
Cut (#1393): build 204: the image viewer, thumbs on answers, a marked-up image in its original's place, comments on pictures.

## 2026-10-31 05:21:45 EDT — scribe `4713db659848fd67a450bc8cb2efa43e5e70632c`
Merge (#1393): the image viewer, thumbs on answers, a marked-up image in its original's place, comments on pictures, and layout fixes.

## 2026-10-31 05:06:05 EDT — scribe `77bc308f4cc49fbb45e36e572fa728b956d6bc24`
Merge (#1456): small per-event files are written, never forced to flash; a broadcast minute goes from 654 syncs to 0 with the same writes.

## 2026-10-31 03:41:16 EDT — scribe `dbbe7c8acb0637e88916bb3e0ef6584a559de890`
Docs (#1456): the file-sync decision is ADR 0108.

## 2026-10-31 03:39:24 EDT — scribe `525d3deed411834a35edb9d2f1e3dcad36c4ca61`
Docs (#1456): the sync audit, the file-sync ADR and the budget's file-sync line.

## 2026-10-31 03:39:12 EDT — scribe `6a94040f57eee3cd02de03e77d69382a02a4b184`
Test (#1456): a broadcast minute makes about 287 audio chunks.

## 2026-10-31 03:39:12 EDT — scribe `b5b95d91302b40cf890c4b2cb8af93d373c3cb85`
Fix (#1456): the broadcast extension's chunk, frame and heartbeat files, the frame spool and the recording clock file are written without fsync; renames only where a reader may read at any time.

## 2026-10-31 03:39:12 EDT — scribe `286f2d772e488aa7c4c3c0d9f87cc27aaf6ea7be`
Test (#1456): red: a FileWrites dependency routes six per-event writes, still synced, and three tests count each event's syncs.

## 2026-10-31 03:39:12 EDT — scribe `06fc4d6afc57e9a6773e7bf3eede9857a1c7122d`
Test (#1456): a broadcast minute through the twin, the harness that measures each file path's syncs.

## 2026-10-31 04:26:19 EDT — scribe `3f93488deab9d6170e248d88161c13914d54d0fe`
Audit (#1427): the suites at the change and at its base fail the same tests; the change adds none.

## 2026-10-31 04:16:38 EDT — scribe `d97fb51087f29dce6c2b80701f86174210f90535`
Test (#1465): the live pass of a recording's chapters, running: a new final line asks at once, nothing asks without one.

## 2026-10-31 03:47:13 EDT — scribe `4ae5cc569f9ac373cd994b1bf5ac8e755b312439`
Fix (#1465): the chapters' delegate and helper no longer read as a share entry to the audience guard.

## 2026-10-31 03:33:14 EDT — scribe `7d7dd6f4ba479e92dd2552b1cb749f9e18116b55`
Cut (#1465): Scribe 0.1 (202).

## 2026-10-31 03:18:03 EDT — scribe `af4f04a8525a78326e274eb89cae7c9794da3548`
Feature (#1465): a recording's chapters as the next zoom level out from its lines, on the live screen and in playback, and one share of them.

## 2026-10-31 00:54:58 EDT — scribe `b7a3c85d03368ae6c2cf37213cd727bd6900ad9c`
Feature (#1465): a service keeps a recording's chapters live as it grows and makes them whole when it ends.

## 2026-10-31 00:42:12 EDT — scribe `bad744e6899147731894300d7ee22a035288405b`
Feature (#1465): recordingChapters in the one schema.

## 2026-10-31 03:08:24 EDT — scribe `40ec3dd0fb0863054ca108d3d4d8a773e14ce1f9`
Docs (#1427): the measured before and after: recognizer to another device p50 454 to 62 ms, p95 1,060 to 154 ms.

## 2026-10-31 01:35:23 EDT — scribe `805fa48770eedf08457a4dda0b554d7985a721a9`
Docs (#1427): ADR 0094 amendment B and its audit: the line in progress goes to the room in the recognizer's own pass.

## 2026-10-31 01:27:16 EDT — scribe `dc6adfa8b96d7b259d79da2c88afb02e194d6278`
Feature (#1427): each in-progress line reaches the live room the moment it is heard; saves unchanged; stamps keep order.

## 2026-10-31 01:17:32 EDT — scribe `4b962ee3ba1c9cea2258ad0b5af3e89c61f3ad95`
Test (#1427): red: the line reaches the room with no clock advance and in order; a stale or ended copy never wins.

## 2026-10-31 01:57:46 EDT — scribe `b5a55ab31a7442666fd9116b1c93a231c913c6b1`
Fix (#1473): scribe settings list no longer crashes on the side bars.

## 2026-10-31 02:51:39 EDT — scribe `f2020f41faccbff8024bce7044d3508d2127144f`
Audit (#1455): last week's 9 rejected plans: 5 caught at the time, 5 of 5 the second time; 2 of 128 held-out briefs refused.

## 2026-10-31 01:51:11 EDT — scribe `c8b7473f61caf347bb2d82782e5027114701822f`
Docs (#1455): ADR 0105 and the guide: what he rejects goes in the store; the check before any agent starts.

## 2026-10-31 02:22:45 EDT — scribe `5fbabcbd79a6217fa1d3283751f6b45b1316ec6c`
Fix (#1455): the pre-plan check refuses only what he would recognize at once; an argument is at most a rewrite.

## 2026-10-31 01:48:48 EDT — scribe `5b9175d2b8d8c5fe433304c74625480fe6d59170`
Feature (#1455): the pre-plan check as a red team (Haiku) and a judge (Opus 5.5).

## 2026-10-31 00:44:09 EDT — scribe `9d6dff39071531963d1c496bd512a346c01ddb93`
Feature (#1455): scribe preplan check: read a plan against what he rejected and decided, before any agent starts.

## 2026-10-31 01:05:53 EDT — scribe `fbb9e902f83355095ee0c379da5db6bebc5b2397`
Feature (#1455): the extractor and the scan: each thumbs-down or negative remark becomes one plain rule.

## 2026-10-31 00:44:09 EDT — scribe `86a3832b806c101e3c9f52e498ad59fe2a5fb5fe`
Feature (#1455): scribe feedback: his rejections beside the decision log.

## 2026-10-31 00:22:45 EDT — scribe `b3c17e6436f1d9bff9ca1e1f979a0a0ebd5a7891`
Feature (#1455): scribe decision takes a comment he typed in a Scribe thread.

## 2026-10-31 00:16:04 EDT — scribe `83820239d3e08a30699c6f8be4686ee953985faa`
Schema (#1455): the feedback entity, on production; a Scribe thread is a source of typed words.

## 2026-10-31 02:49:30 EDT — scribe `d59867e2dcf466b9e231f9037842526c89c9d093`
Docs (#1419): the pictures' final counts.

## 2026-10-31 02:48:03 EDT — scribe `44241b6f6dc547301ca69b991e46cd20d2a44586`
Fix (#1419): wrongly attributed change-log entries removed.

## 2026-10-31 02:47:09 EDT — scribe `a5a8fc1ca15e4decdbb7cba2bf8eaaaf8d8ba030`
Docs (#1419): the ADR's final numbers.

## 2026-10-31 02:45:02 EDT — scribe `f1d33d619c78a5d4c1345b54351c5b7922e1f842`
Feat (#1419): green: a stricter evaluation, and more of the app's own frames left out.

## 2026-10-31 01:56:02 EDT — scribe `4c211a16f3ce8661b4320c09bdabb7f117524def`
Fix (#1419): the picture reader's errors never echo their input.

## 2026-10-31 01:44:52 EDT — scribe `c99c5d7f6a9325db3f51432dee39b45f454cea22`
Docs (#1419): the lag measured with the live recording always read.

## 2026-10-31 01:34:05 EDT — scribe `0533b8eb8a8d91530489aa38aa2dd96c1aeff1f6`
Fix (#1419): a hit's picture is its whole path.

## 2026-10-31 01:32:48 EDT — scribe `44ae6f236326df7822117b9a5cee5badb0bc8a72`
Docs (#1419): ADR 0106: local search in one SQLite file.

## 2026-10-31 01:32:10 EDT — scribe `550f414344107615a3368bfb27d4d152054dcc5a`
Refactor (#1419): pseudo-relevance feedback and a trigram index removed: measured no gain.

## 2026-10-31 01:29:06 EDT — scribe `c4721d072475fe09284a4f3e51330ca6e23475f1`
Feat (#1419): green: results named for the question fold into one.

## 2026-10-31 01:17:21 EDT — scribe `f972b8aff4f26f7ede73c50d209063d602fa6e19`
Chore (#1419): plain type names, and two empty tests removed.

## 2026-10-31 00:51:25 EDT — scribe `435a62a5849027bc63fa96d2c08dfaf597c641dd`
Fix (#1419): a picture whose file is gone never reaches the reader.

## 2026-10-31 00:40:16 EDT — scribe `817a58bb5a45eee6271a32c4ae51697468d7f9ab`
Feat (#1419): green: the model and picture reader run on a second machine, with fallback.

## 2026-10-31 00:38:08 EDT — scribe `eb2837074490fb49f97e1ed40dd8f8e2ebd4fa28`
Perf (#1419): green: an idle pass scans no documents, through a partial index.

## 2026-10-31 00:34:05 EDT — scribe `1d80c61d7b368dc9e2e8d8198b7c92359bb796dc`
Feat (#1419): green: the live recording is read on every pass.

## 2026-10-31 00:30:49 EDT — scribe `9a337b90bc1b08ab3db2ae4c3530b060a7798593`
Feat (#1419): green: frames of the app's own screen stay out of the index.

## 2026-10-31 00:28:39 EDT — scribe `5aeb1e8fd7a0b4ef2bf6f379648e803c318d5e2a`
Fix (#1419): the service runs at nice 20: background QoS did not start under load.

## 2026-10-31 00:26:06 EDT — scribe `12af35ef90ac5efc6cf1cc515076b191b7fe22cf`
Chore (#1419): a test script, and the installer uses the node that runs the service.

## 2026-10-31 00:25:16 EDT — scribe `9dab2993d20786dfe4d505a3f07d1015f0602c7f`
Feat (#1419): green: a stuck helper is stopped, and the real service process survives SIGKILL.

## 2026-10-31 00:25:16 EDT — scribe `4c0e42a9953ea3cc77d1702f3113d6659b845667`
Feat (#1419): green: CPU per line measured, no writes when idle, a backfill on a second machine.

## 2026-10-31 00:25:15 EDT — scribe `feb554cbcb6bf8f4f343d4f4ab439bf856a1cb98`
Feat (#1419): green: a local embedding model, a picture reader, per-kind lists and labeled queries.

## 2026-10-31 00:25:15 EDT — scribe `d98b07e9ce9552d4db3ab03580ea171dfaf7742f`
Feat (#1419): green: a search index, its service loop and its ranking, on a fixture.

## 2026-10-31 00:25:15 EDT — scribe `b3ddeec2f8291fbd4cb6482cc1ec284cd979db55`
Test (#1419): red: a search over a fixture recording.

## 2026-10-31 01:43:20 EDT — scribe `d2820ba1adf6e9152df2cb9fd2fb8fbb5bd23971`
Feature (#1466): a line or a picture dragged out of a recording and let go on it again adds nothing; another recording's moment becomes a link.

## 2026-10-31 01:43:20 EDT — scribe `bab27dbdec987cc42a5a06dadc27da59f532d130`
Feature (#1466): lines, selections, pictures and recordings drag out of Scribe with their words or picture and the deep link; a thread takes dropped pictures and words.

## 2026-10-31 00:25:31 EDT — instant-data-swift `47afdc9b8c802699df8989f7985d8a38b5417bfc`
Test (#1436): every outbox index a live write writes is read by its own cycle (SQLite's plans of its 66 statements), and its effect rows are written once; the levers left are #1463 and #1464.

## 2026-10-31 00:23:31 EDT — scribe `f3c7872c505467c733a9238f356d86a6226d5f3f`
Docs (#1442): a corrected cause for a counter that read zero.

## 2026-10-31 00:22:26 EDT — scribe `ffe9a13290483349780e0df1dc6df5dc3202158b`
Docs (#1442): the plan's steps name their issues.

## 2026-10-31 00:20:48 EDT — scribe `b24a46a48fbc2b2688742f04c40cd0d1d2aab611`
Docs (#1442): what a stream append and a stream reader cost, measured through the library.

## 2026-10-31 00:04:53 EDT — scribe `a44ce7ca3ae6691c308628d69cd08d807530b81e`
Docs (#1442): the first recording on the live room path.

## 2026-10-31 00:15:35 EDT — scribe `77b905e7a38c44b465f3ac80476e1db8f8c3879a`
Landing (#1432): two tests now fail on the old shared file key, and the install result of the build that carries the fix.

## 2026-10-30 22:02:21 EDT — scribe `dea8e177e35549bc77f44faf90a9e21f9789f13b`
Docs (#1432): progress entry for the build that carries the fix, on every device.

## 2026-10-30 22:01:46 EDT — scribe `145d568d9c60f711a3fa3eb6e46663c33ca65c67`
Tests (#1432): an empty read writes nothing at once, and a failed read after a write keeps the value; both fail on the old key.

## 2026-10-31 00:14:03 EDT — scribe `dc0a6e157b328d1ffd11312b75fdd3d4592b002e`
Docs (#1427): the interims audit, its ADR and its plan record the second landing as parked, a proposal only, and the first as adding no delay.

## 2026-10-31 00:02:36 EDT — scribe `3831c514f657dab10ccfb92b118566c532604354`
Fix (#1451): an agent post in a person thread names its recording.

## 2026-10-31 00:02:36 EDT — scribe `550d83f319aa1f16f4ca6c549cac31b405d8c622`
Fix (#1451): the rules let the owner set move a person thread status, and only that.

## 2026-10-30 23:49:35 EDT — scribe `e75259261720e4e727612120363fccf74e5d08a1`
Cut (#1404): Scribe 0.1 (197).

## 2026-10-30 23:49:35 EDT — scribe `32cc67c2d280610944cba5febb7bf4e4d9494ec1`
Fix (#1404): other platforms keep their list rows as they were.

## 2026-10-30 23:49:35 EDT — scribe `2c5e64f019f4666a59de4c3f13eb0ef43ced59c9`
Fix (#1404): a list row's insets reach the list on Vision Pro.

## 2026-10-30 23:37:30 EDT — scribe `3bc5bed1b4ad7b8ef12d2cee21f440444f89278f`
Chore (#1435): change-log for the export's red and green.

## 2026-10-30 23:14:14 EDT — instant-data-swift `da140b69ab85dcb77a912575096c2cc6eb9e5258`
Fix (#1435): an outbox write's body lives in instant_outbox_bodies and the row is narrow (WITHOUT ROWID), so a claim and an acknowledgement write the row alone: 4.17 and 6.17 -> 2.00 and 4.00 log frames a write; a store converts once at open.

## 2026-10-30 22:19:47 EDT — instant-data-swift `5ae13a7f0c95957c1c20428bd3f3b2e63e4c8573`
Plan (#1435): amendments 2 and 3, FOOTGUNS F59 and #1436's per-index reads test.

## 2026-10-30 22:19:23 EDT — scribe `1dc25af2317a030b34249b3a1daab5599e15964e`
Fix (#1435): Reset Local Cache's export of unsent writes, the recovery script and query-plans read the library's outbox in either layout.

## 2026-10-30 22:19:22 EDT — scribe `108c9d595b541a6b6db2fca4eca1804c07a0e78a`
Test (#1435): red: the export and the recovery script read a store whose bodies have their own table.

## 2026-10-30 22:18:58 EDT — scribe `936fdd6a08a485dc9300402477841ddee9189180`
Chore (#1435): plan and claims for the narrow outbox's readers, the instant-data-swift 1.9.55 pin and the cut.

## 2026-10-30 21:36:56 EDT — instant-data-swift `ba2c901b89067a6ee42b99b318dab7357aa5584d`
Plan (#1435): amendment 1, the retained-mutation quarantine test's raw outbox SQL.

## 2026-10-30 21:22:21 EDT — instant-data-swift `7730fb220c23ffbfc2bd351db192fc02debec781`
Test (#1435): red: a claim and an acknowledgement rewrite the write's body, and the outbox has no narrow layout to convert to.

## 2026-10-30 21:11:52 EDT — instant-data-swift `47891a5fb0c8261199e15bf7d967e57d6e8a03ff`
Plan (#1435): 2026-10-30-outbox-1435 and its claims.

## 2026-10-30 23:33:14 EDT — scribe `29063405ed03e4d758d04bfd42ed6a6f20289779`
Docs (#1442): the streams report, corrected against the source.

## 2026-10-30 23:22:49 EDT — scribe `ddadd09fefa077cff003aa4c9af059ee177ce9f2`
Docs (#1442): a report comparing streams with the live room path on latency, wire bytes and storage writes.

## 2026-10-30 22:41:55 EDT — scribe `0f09365a24948d26c68a9ff34452252a97bb0d97`
Cut (#1393, #954, #1437, #1438): Scribe 0.1 (196): Today holds what it counts, one speaker name sideways, the notice's timer.

## 2026-10-30 22:41:19 EDT — scribe `5fdd553ef3bc148700a2cb40ed39e0b29fda2202`
Landing (#954, #1437, #1438, #1395): Today's list and count ask one question, one speaker name in the split, a notice on a timer, kept stamp pictures.

## 2026-10-30 22:39:53 EDT — scribe `299890798a2e5df3842b18095ea13c5834d4b2eb`
Land (#1428): a recording's frames save together in the app's durability lane, and a media pass links its uploads in one transaction.

## 2026-10-30 22:39:53 EDT — scribe `29f07ebfc588d87e0c0faa5fa1704fd1296c7d3b`
Change log (#1428): entries for the test, fix and docs commits.

## 2026-10-30 22:39:53 EDT — scribe `d7d2f48347fc4b6a5ee435e5b9659ec68fd0094b`
Docs (#1428): an app ADR amendment on media uploads, an audit of per-frame writes, and the release notes.

## 2026-10-30 22:39:53 EDT — scribe `2ede142c235b66b90cca6b266060a0add348bf68`
Fix (#1428): an app writes a recording's images as one transaction per few seconds, and links each pass's stored files at once.

## 2026-10-30 22:39:53 EDT — scribe `6bac038f465f4164722f9a7154075d155ba27652`
Test (#1428): red tests for batching image metadata and file links.

## 2026-10-30 21:44:30 EDT — scribe `4d4c134c42965d7b619e85904befdc01a0cb6908`
Cut (#1426): Scribe 0.1 (195): instant-data-swift 1.9.54, a server refresh writes what changed; carries #1427's landing A and #1197's mirror fixes.

## 2026-10-30 21:43:44 EDT — scribe `afbef8e7c35057350102e4c50397c02cd1fc43b0`
Fix (#1426): pin instant-data-swift 1.9.54 in Scribe, Scribe Playback and the quota package; the installer's expected version follows.

## 2026-10-30 21:42:56 EDT — scribe `ed9021197bf4eacadc35aeeefcba229f10222581`
Chore (#1426): plan and claims for the 1.9.54 pin and the build 195 cut.

## 2026-10-30 21:40:39 EDT — instant-data-swift `dad50753b24bef25d0ab118f3e27b970256319d2`
Ledger (#1426): v1.9.54's release document, PROGRESS, the changelog and the audit ledger; tagged v1.9.54.

## 2026-10-30 21:39:42 EDT — instant-data-swift `86f89b02105152727be975b5ff3999b001bbf246`
Fix (#1426): a changed live-query result's JSON waits for the app's flush instead of being rewritten whole every five minutes, and a relaunch's unchanged answer writes its row only.

## 2026-10-30 21:39:41 EDT — instant-data-swift `a3d254803edf6385e188fb0b89a2adffee79a157`
Test (#1426): red: what a server refresh writes by b-tree; a changed result's JSON every five minutes and a relaunch's unchanged answers follow the result, not the change.

## 2026-10-30 20:24:38 EDT — instant-data-swift `3d5bdada429e157e4c8e3ded215452a548c74917`
Plan (#1426): 2026-10-30-sqlite-writes-1426 and its claims.

## 2026-10-30 21:22:20 EDT — scribe `6af4f1e6e972d0920875ff88cb96dfad6822e720`
Docs (#1427): landing A's What's New story and PROGRESS entry.

## 2026-10-30 21:22:20 EDT — scribe `ce50fb31a66b705e5160dc3eec0034f4e1185831`
Docs (#1427): the interims audit.

## 2026-10-30 21:22:20 EDT — scribe `f9cbef433429bb4639158eb65449b2aa6f641206`
Docs (#1427): ADR 0094 amendment A, the line in progress rides the room; landing B as the dispatcher decided.

## 2026-10-30 21:22:20 EDT — scribe `a67b10f131410aaacf9bb573811a31ac43b4e86f`
Green (#1427 landing A): the recording device publishes each open line in the take's room beside its beat, keyed by segment id; playback on every device reads it beside the rows.

## 2026-10-30 21:22:20 EDT — scribe `d34bfe05930ac1b51ac7d85660717f36633bee1a`
Mirror (#1427, #1197): the db reads the live rooms as admin; each 5 s presence poll folds the owners' lines in progress in as open lines.

## 2026-10-30 21:22:20 EDT — scribe `388ba28026dd47f98ff5abec90d1fe3b0832d48d`
Red (#1427, #1197): the mirror reads the room's line in progress, and its db reads rooms.

## 2026-10-30 21:22:20 EDT — scribe `e8e7310ec7a8c67d141eeb79b1d95c9ebb0ab723`
Red (#1427): the line in progress rides the recording's live room; declarations only, 8 tests fail on their assertions.

## 2026-10-30 21:04:14 EDT — scribe `94366681cadd78ca00f134c5b35fa4e05264fecd`
Cut (#1432): Scribe 0.1 (194): a shared file key never writes over a file it could not read, and the setup screen waits for it.

## 2026-10-30 21:03:06 EDT — scribe `c3d205fd2972ef803815b2d8a25a1bae1890a742`
Landing (#1432): a shared file key never writes over a file it could not read, and the setup screen waits for preferences it could not read.

## 2026-10-30 21:02:07 EDT — scribe `41a1c88d01cad54008479ed2d95ab6207f82c4a1`
Docs (#1432): amendment A to the capture-isolation decision: nothing is written over a file until a read has shown what it holds.

## 2026-10-30 20:27:08 EDT — scribe `b8decd3865d39e037bc5bc38e4c27c81966ba7ef`
Fix (#1432): a failed read, an empty file and undecodable bytes are read again instead of taken for no file; changes wait; the watcher never creates an empty file.

## 2026-10-30 20:27:07 EDT — scribe `db508929c2392bc3d9766a97af48072387194933`
Tests (#1432): a file the shared key could not read is never written over, and the setup screen waits for it.

## 2026-10-30 20:23:46 EDT — scribe `1b9fcd34c24d972295aea149db159eb832a45e49`
Cut (#1393, #1365): Scribe 0.1 (193): the home screen's dashboard and days, two corners sideways, three map proposals.

## 2026-10-30 20:22:57 EDT — scribe `9bb5fd57745daf09057bba36f45e55407faf72b0`
Landing (#1393, #1365): the home screen reads every recording live on any device, the agents' rows and what is due, and the iPhone held sideways keeps its controls in two corners.

## 2026-10-30 17:52:07 EDT — scribe `4ffd02f6aaedec17220601c23ba7dcdfb6b64274`
Cut (#1393): Scribe 0.1 (190): a screenshot's two times, the floating bar's comb, Answers by thread.

## 2026-10-30 17:09:14 EDT — scribe `25ac280d63335a6f653611b50aa07d26b91d0e21`
Landing (#1393): a screenshot's two times, the floating bar's comb, Answers by thread.

## 2026-10-30 16:53:52 EDT — scribe `f85201d7b54fab29986fea4d524b7f80fa1084f9`
Cut (#1393): Scribe 0.1 (189): the frames band's fold, the broadcast menu stays open, playback's live row.

## 2026-10-30 16:52:56 EDT — scribe `a1914452dd4aaad5995f67164361541f0ff18411`
Landing (#1393): the broadcast menu stays open, playback's live row, the band's close button, scroll tracking.

## 2026-10-30 15:38:21 EDT — scribe `6e6b8b77628dd1f5b9cb578a0f1ba4b5e8f7253b`
Landing (#1393): the frames band's long press chooses when it folds, synced to every device.

## 2026-10-30 19:43:41 EDT — scribe `d78cb20150dba640f9dd07ac8a02c1588e146ea9`
Docs (#1431): the builds skill keeps every installed build's symbols, with their sizes and retention.

## 2026-10-30 19:43:41 EDT — scribe `3304ef57fb41fa6fe48d3e29bd6f4d15f3bbe80b`
Feature (#1431): a script names an iOS report's main thread from the kept build whose UUID it names.

## 2026-10-30 19:43:41 EDT — scribe `31c695383975250c665f4ed5b31708818b204e87`
Fix (#1431): the installer keeps each verified build's app, dSYMs and image UUIDs before the build output is cleaned.

## 2026-10-30 19:43:41 EDT — scribe `f05be3dbc468915cc0242463b1b6129a0d2f1a25`
Test (#1431): red tests for the installer's keep step.

## 2026-10-30 18:46:38 EDT — scribe `c33e377ec94554ee5fe0438febaf3bb3255dbb66`
Cut (#1258): Scribe 0.1 (192): launch never waits on the system's upload daemon.

## 2026-10-30 18:46:38 EDT — scribe `1eceff6ee6676120f4433a06f7896ae426676486`
land(#1258): the background upload session made off the launch path, and the ledger's task count.

## 2026-10-30 18:46:38 EDT — scribe `a463b14842dd04cb6ff769ad6aa8855849d1d3e4`
Docs (#1258, #1428): the diagnostics inventory's row for the background session's task count.

## 2026-10-30 18:46:38 EDT — scribe `75d911f1a816eddfc0d67940562c82d3dd66693c`
Docs (#1258, #1428): an amendment on making the background upload session off the launch path.

## 2026-10-30 18:46:38 EDT — scribe `c946d86db3c4da13e7b1cb2082eb4fcb372f0a84`
Feature (#1258, #1428): each energy-ledger minute counts the background upload session's tasks.

## 2026-10-30 18:46:38 EDT — scribe `7411cf9eee70e68c1f304bea5cc5a731daf3c948`
Test (#1258, #1428): red tests for the background session's task count.

## 2026-10-30 18:46:38 EDT — scribe `569fbc8429206b8fd878d8ebac5198c34689272a`
Fix (#1258): the background upload session is made on its own queue; launch never waits for it.

## 2026-10-30 18:46:38 EDT — scribe `8c7c919b4520ca5818578ea4d9b3a99e03abfcb9`
Test (#1258): red tests: launch returns while the system still makes the background upload session.

## 2026-10-30 18:43:15 EDT — scribe `d223db45153c9a00128d17c2019f821a0a9a84fb`
Cut (#1404): Scribe 0.1 (191).

## 2026-10-30 18:43:15 EDT — scribe `93ebbda5b58d4876347f1ebc2c2c7e437a881481`
Fix (#1404): a live recording's length and full screen clock run on its beats.

## 2026-10-30 18:43:15 EDT — scribe `e695c0eab6f456e0437c8ed2a9817d04a461c28e`
Fix (#1404): one highlight shape, taller lines, closer rows and an opaque drawer on Vision Pro.

## 2026-10-30 18:43:15 EDT — scribe `b82d12c748e9fdfe71f4668717ff33b6c96f6c35`
Fix (#1404): Vision Pro takes the move to a speech provider with speaker labels.

## 2026-10-30 18:43:15 EDT — scribe `3889dcf3409255d737ef72c327c828ccf4fbe920`
Fix (#1404): a recording's own window reads the live room and reaches the list.

## 2026-10-30 17:01:17 EDT — scribe `e77e17445f99cf8eb0e16ee890ca36eaa6b78d3c`
Fix (#1395): restores the audits index a plumbing commit emptied.

## 2026-10-30 17:01:17 EDT — scribe `59410da727fe9df55b20ce8c04819fa72b8e5aee`
Docs (#1395): an after-the-fact performance and energy audit of one long recording.

## 2026-10-30 16:22:57 EDT — scribe `443b848d28329c75095cad40d23a12c79d467584`
Fix (#1404): the Vision Pro icon has a real top layer, and an install no longer launches on the headset.

## 2026-10-30 14:54:10 EDT — scribe `b689465ba635452c9c0df7d9a88f46c848275f32`
Cut (#396): Scribe 0.1 (187): Settings and sign-in on Vision Pro.

## 2026-10-30 14:54:10 EDT — scribe `c0ff3be7ec2328978cca7cca8c9fddaa20876d00`
Fix (#396): the floating bar inside the Settings sheet, and a sidebar wide enough for its toolbar on Vision Pro.

## 2026-10-30 14:54:10 EDT — scribe `dbfa5faa2504ecbe5b5cf254bf3a6ac1c198e16e`
Fix (#396): the Settings gear stays on the Vision Pro list, out of a More overflow.

## 2026-10-30 14:54:10 EDT — scribe `15e7dbff4a8570aa3f729e9bfbfe33aa81c23e27`
Docs (#1404): scribe-vision-pro, one skill for building and auditing the Vision Pro app.

## 2026-10-30 14:54:10 EDT — scribe `af7d8a6ca25220be836e0a9372beefaf1483cdfe`
Feature (#396): ui-check, an XCUITest run that drives the app on a visionOS simulator.

## 2026-10-30 14:54:10 EDT — scribe `ba99ae1c861870a1ef0e0eaea384372b1210ac40`
Fix (#396): Settings and sign-in on Vision Pro, the 1.9.53 pin, and the installer's Vision Pro role.

## 2026-10-30 14:04:40 EDT — scribe `293112a0f8b5772e5e0b2f69863e15d3bdab678c`
land(#1393): the two ADRs.

## 2026-10-30 13:58:10 EDT — scribe `567f800f896abba0e501bdb5a7701e59b1d2d40d`
Tooling (#1412): the old heavy.sh name forwards to build.sh and says so.

## 2026-10-30 13:58:10 EDT — scribe `1016cb8617c14e7e9d7b445a3039979d1a676627`
Docs (#1412): the agents skill describes build jobs; a historical guide line restored.

## 2026-10-30 13:58:10 EDT — scribe `f82a0f1db356e80fff47b56bffd6cfb15494f678`
Tooling (#1412): stable build info for mini test jobs (reverted: ineffective).

## 2026-10-30 13:58:10 EDT — scribe `59b1ec67df844808ca039df42f852361991d4ba7`
Docs (#1412): ADR 0104 measurements.

## 2026-10-30 13:58:10 EDT — scribe `e1f28a2f92bc8fff526467a91736736672108854`
Perf (#1412): the build machine's bare repo keeps each slot's last commit as a ref, so pushes send only new objects (12 s to 0.4 s).

## 2026-10-30 13:58:10 EDT — scribe `f5b9801411c805b2d44b6e328230031818c505fa`
Revert (#1412): the stable build info variable never reaches the package plugin.

## 2026-10-30 13:15:59 EDT — scribe `6852adc40de1db5a2d98fdaf3d727efbec72f83c`
land(#1393): Scribe 0.1 (186).

## 2026-10-30 13:07:11 EDT — scribe `8b1713a02887ed22c56d9fff47678d1ba5532b06`
Fix (#1395): a speech utterance's partial waits for voice since the last partial.

## 2026-10-30 13:07:11 EDT — scribe `01cebb86efd4e75c26e337f634b1f8993e1402d0`
Fix (#1395, #1219): a repeated partial stops in the reducer; a tick keeps the stamp's render-server schedule; a slow turn says what its CPU covers.

## 2026-10-30 13:07:11 EDT — scribe `8c116f7130f1574ea8b9d9b1a5572dbdac133a41`
Fix (#800, #1395): the level reaches the store every two seconds.

## 2026-10-30 13:07:11 EDT — scribe `5ddeb9b8b006c445855e275a5cb3cf2049cdfdc3`
Fix (#1395): a saved interim no longer updates the list rows under the recording screen.

## 2026-10-30 13:07:11 EDT — scribe `518e06a0caea59e38f2f33552139368a09b72374`
Cut (#1395): build 185.

## 2026-10-30 13:03:32 EDT — scribe `4d7c50b2e287a43cfc7438870797c68001eb2776`
Tooling (#1412): mini build jobs reach two warm slots by git over SSH (a dirty tree becomes a throwaway commit on no branch) and run in tmux; scratch removed after each job.

## 2026-10-30 13:03:32 EDT — scribe `a5fe0f69c1dea575b37df375f64fc58ee5d79a11`
Fix (#1412): build.sh's default mini root matches the worker's.

## 2026-10-30 13:03:32 EDT — scribe `0961160e079ab7f4ead99c1a1047aae10a33055d`
Schema (#1412): buildJobs, one row per build job, owner-only, a state machine in its update rules.

## 2026-10-30 13:03:32 EDT — scribe `4182c19cd94d4d960a7a0763895e33d9ff949db4`
Tooling (#1412): every build job a buildJobs row through an offline outbox; a worker per machine; mini jobs run with a fixed environment so warm builds stay incremental.

## 2026-10-30 13:03:32 EDT — scribe `8be14eef91b324d0b60c2fd6cfa8d33821e9833e`
Tooling (#1412): the mini takes jobs first; snapshot and macOS-26-behavior tests stay on the laptop; a job that cannot fit is refused before it starts.

## 2026-10-30 13:03:32 EDT — scribe `3075aa38789a9ddabb71f95cfb0cdbfed0b74fd8`
Tooling (#1412): the status page lists the build jobs in progress.

## 2026-10-30 13:03:32 EDT — scribe `811e995684052f2d642b1899441b42148f2a7cbc`
Docs (#1412): ADR 0104, the build machine and buildJobs.

## 2026-10-30 13:03:32 EDT — scribe `d62db404c52b3585cb6f17a205aba62844e4cf96`
Fix (#1412): buildJobs' terminal-state rule check carries its own parentheses (a bare || split the whole update rule).

## 2026-10-30 13:03:32 EDT — scribe `601db2328d040efbff9752b52a7e6c3824ce10fe`
Tooling (#1412): the build workers run under launchd on both machines.

## 2026-10-30 13:03:32 EDT — scribe `a4b8755e2f33fc844c29ef32ca273673ef6f8bb0`
Fix (#1412): the outbox flush counts only writes still waiting.

## 2026-10-30 13:03:32 EDT — scribe `a2b32bd8e1a53d116e5d7e6fbe3c8e7ea6d91cdf`
Tooling (#1412): the build machine's free-space floor is an operator's file.

## 2026-10-30 13:03:32 EDT — scribe `c2a4d74cfbb58cb6f0113f96a02111b122d365f4`
Fix (#1412): the laptop's build worker no longer creates the build machine's folders.

## 2026-10-30 12:50:01 EDT — scribe `97df897bb71bb5471f619a57c28aa05034647488`
land(#1393): Scribe 0.1 (184).

## 2026-10-30 12:48:53 EDT — scribe `bd6db6b955436efb60068bb3b8158b02d671da85`
land(#1393): the playground's other half: main builds again.

## 2026-10-30 12:48:32 EDT — scribe `2c4c56464ce3cc523dc9ea4add9ee6730a27052b`
land(#1393): the playground after his review, event colors, two fingers from rest, playback's words under the bar, answers paging.

## 2026-10-30 11:34:06 EDT — scribe `8101192de99b4a4be5e77aeee1331e01c716eb5e`
land(#1393): Scribe 0.1 (183).

## 2026-10-30 11:32:49 EDT — scribe `ed5c24a3cb3357c7b8667775b9105aa92aaa1ed6`
Tooling (#1412): heavy.sh renamed build.sh and versioned in the Scribe repo (scripts/build-jobs); HEAVY_* variables are BUILD_*; a transition forwarder keeps waiters queued before the rename on the old code.

## 2026-10-30 11:31:22 EDT — scribe `abcaaccbc1bb8035c6c5af3d450aa291a57270e6`
Landing (#1393, #1398, #1389, #1365, #1388): the frames band stays and pages, a thread opens in its own sheet, the broadcast long press starts it, Select moves to the long press, Search Settings, the Playback player's X, and the playground's proposals after the review.

## 2026-10-30 11:08:09 EDT — instant-data-swift `1c5fc76d9aa1329f90612ee158aa7c36d7950bfb`
Fix (#396): the package declares visionOS 2, so it cross-compiles for Vision Pro.

## 2026-10-30 10:41:06 EDT — scribe `7052cf37e586863f74709c9836afe79bd46441d5`
Scribe 0.1 (182): a line's time is the link, a card on long press, the X on everything.

## 2026-10-30 10:40:50 EDT — scribe `0d4a39bcdc8ba06879e0ee047d736ffd205c0845`
Landing (#1393, #1392, #1391, #1390, #1389): the time is the link, a card on long press, the X everywhere, side bars he writes, the map's pictures, the proposals.

## 2026-10-30 09:52:15 EDT — scribe `435e33af28acb3bab032c0c336ab13c54f31e587`
Fix (#290): a recording shows the newest heart rate at once, and readings keep coming behind another app.

## 2026-10-30 09:20:39 EDT — scribe `fe90eb83728647764c1428428f0be7139548e99b`
Guide (#1393, #1394): one agent for all UI work as a trial, and every claim of a decision cites the decision log.

## 2026-10-30 09:20:39 EDT — scribe `9851db98e3fec215db094bdf89d719f3106d143f`
Fix (#1394): only a message whose origin is human counts as typed words; pasted text is taken out.

## 2026-10-30 09:14:56 EDT — scribe `b6ee9429175b8b13818ae37c8aa03eae14491cdc`
Feature (#1394): scribe decision: an entry stands only on spoken or typed words the machine copied.

## 2026-10-30 09:14:56 EDT — scribe `433218b1576adbc48ea701dd8c896fba0c200ce1`
Schema (#1394): decisions, on sourceMoments, never deleted (ADR 0103).

## 2026-10-30 04:52:13 EDT — scribe `5929f47f1eb23fc934f5e55767ac27842a7454b1`
Fix (#1343): the app holds the window's appearance through the system's app-switcher snapshots, cutting main-thread work at a move to the background.

## 2026-10-30 04:05:50 EDT — scribe `623cfdaf16e7dcb9263ee7700554b5f574ed0980`
Green (#1376): the live transcript draws one row per line and pins the speaker's name itself, because SwiftUI's lazy stack walks every Section on each placement.

## 2026-10-30 04:05:50 EDT — scribe `747c8d409c3e613a01e69ec3783b98cabf4db5c9`
Fix (#1376): a jump to a line settles with a second scroll on macOS 26.

## 2026-10-30 03:39:29 EDT — scribe `6ccf7ebb546181805871393f7640110a4c97508f`
Fix (#1386): a post's name never waits on ps, and a post over 5 s says which step took the time.

## 2026-10-30 03:26:52 EDT — scribe `224726a91fc5b075e9b043e89083014cdff28f2e`
Cut (#1236): build 178.

## 2026-10-30 03:26:52 EDT — scribe `5d4fa1919e60316e17ee22c47adf037a248a92be`
Green (#1236): the keeper waits for the signed-in connection, uses the device's rows when the server is slow, and looks again a minute later.

## 2026-10-30 03:26:52 EDT — scribe `5f60a275f8c9f78ed9a81641a383772d79c6d80b`
Red (#1236): a launch that finds audio not in storage looks once more a minute later.

## 2026-10-30 02:26:04 EDT — scribe `e8b3d331fc06858acde001e60313446d89102d43`
Fix (#1343): the slow-turn stack reader stops the thread for its walk and reads through async frames, so a running main thread's stack reaches its root.

## 2026-10-30 00:45:51 EDT — scribe `274a1878d0ab4102265e760973a5287b2ac7acf5`
Ledger (#1236): the change-log entry for the keeper's storage read.

## 2026-10-30 00:45:51 EDT — scribe `6a948f5a00078f3204618cbb981381df6e800e5c`
Cut (#1236): build 177.

## 2026-10-30 00:45:51 EDT — scribe `7a3a6f79542b7fa0a6cb19c94f6fa2608e1addda`
Green (#1236): the kept-copy keeper reads storage from the device's audio rows and the server's, under the five-second bound.

## 2026-10-30 00:45:51 EDT — scribe `f25b4adab51114863f89334d64d98e4aca54392f`
Red (#1236): the keeper's storage read merges the device's rows and the server's.

## 2026-10-30 00:45:51 EDT — scribe `218f6d3f4e86110a3b4f559a7cb568a6a194a175`
Cut (#1236, #424): build 173.

## 2026-10-30 00:24:53 EDT — scribe `5799c5f2370eef885f4e71ac816b3a741eac0684`
Cut (#1367): Scribe 0.1 (176), whose story is one speaker per phrase.

## 2026-10-30 00:24:53 EDT — scribe `ee033ef990828c2784844f42a8a16a89aab71fbc`
Test (#1367): the phrase tests compare with expectNoDifference.

## 2026-10-30 00:24:53 EDT — scribe `ba3736d5acd945d28e05b9554ab7cfe9947164fc`
Docs (#1367): audit of speaker over-splitting and ADR 0096 amendment E: the speaker changes only at a pause.

## 2026-10-30 00:24:53 EDT — scribe `dd695678ee7bb975751c272ae8ae4c9c41abb637`
Green (#1367): one speaker per phrase; a final's words are grouped at 0.25 s pauses and each phrase takes the slot most active over all its frames.

## 2026-10-30 00:24:53 EDT — scribe `6c579b1a0bb22e8e6dd86cfcfcb916c9aa0cf6bb`
Red (#1367): a sentence without a pause keeps one speaker; an opt-in replay suite counts speaker switches without a pause.

## 2026-10-30 00:19:39 EDT — scribe `785d7952840c0d60a47b44fcaf20ed8dbce3f7f1`
Green (#1343): the slow-turn sampler keeps 256 frames a sample, counts cut-short samples, and names the samples off its heaviest path.

## 2026-10-30 00:19:39 EDT — scribe `642eccddace177ee2709ba270c693c1395386a3f`
Test (#1343): the main-thread tests run one at a time; the deep test asks for the whole path.

## 2026-10-30 00:19:39 EDT — scribe `f43673e83e6bde936e11871f484ed2986ac0a2dc`
Red (#1343): a deep main thread is sampled to its root; cut-short samples are counted.

## 2026-10-30 00:19:39 EDT — scribe `e0475e34426be177d1f764fb8ce20034eb9cfa1a`
Red (#1343): a slow turn names the samples off its heaviest path.

## 2026-10-30 00:08:52 EDT — scribe `577005270d7d6d33f34c38770e5f176078a07aad`
Docs (#1339): What's New for the next build: hear a speaker before naming them.

## 2026-10-30 00:08:52 EDT — scribe `927ec80c0ea1d6f899cf396fcb63a756b695c0db`
Green (#1339): the naming sheet plays a few of the speaker's lines, each alone; Play on a suggestion; Play This Line in the line menu.

## 2026-10-30 00:08:52 EDT — scribe `4ddecc5f06cf2f958eded43b4b7dbfe220356854`
Red (#1339): tests for the naming sheet's voice lines and both Play paths.

## 2026-10-30 00:06:08 EDT — scribe `731abe4aceebc8474a62379e677f7bd2aa7ad0e6`
Ledger (#1236): What's New and change-log entries for the compressed copy as the audio that travels.

## 2026-10-30 00:06:08 EDT — scribe `775f8b1e3db1903684350f3b4586853b338dcda7`
Docs (#1236): the exact path's word error rate and voice prints; the decision record's step for the kept copy.

## 2026-10-30 00:06:08 EDT — scribe `16ce77dc5a464323680c908df5648f6a471c31f4`
Green (#1236): a finished recording keeps its AAC copy once storage holds its WAV; continuing it restores the WAV from the copy.

## 2026-10-30 00:06:08 EDT — scribe `228d2cdeed168315b6417c720c35824612e2cb57`
Red (#1236): the kept copy's decision table, its encode and retire, and the restore on continue.

## 2026-10-30 00:06:08 EDT — scribe `8f2a3185f77163857d1894650f51085b4e14f12d`
Docs (#1236): the feature contract and decision record: the copy at 48 kbps is the audio that travels.

## 2026-10-30 00:06:08 EDT — scribe `3fa57fcbfc914f2840ccfa85f762cac61be04a0c`
Green (#1236): the copy at 48 kbps; a stream keeps its starting format; Stop sends no whole file when the copy reaches the end; no live chunks while the copy carries the audio.

## 2026-10-30 00:06:08 EDT — scribe `35ae26ab32c460113d79f2b83f6fe53d8690a749`
Red (#1236): the copy's format, its finished state and wake, the Stop decision, and the chunker's switch.

## 2026-10-30 00:06:08 EDT — scribe `5417d4f7fbebf198369dcd1214f92b776c0b6811`
Ledger (#1236): change-log entries for the schema value, the desktop decode, the catalog and the installer.

## 2026-10-30 00:06:08 EDT — scribe `35527e4ff29f5631f2caf8d925b682b2fd88d99b`
Fix (#1236): the share scrubber's installer ships the copy reader.

## 2026-10-30 00:06:08 EDT — scribe `143239c7aeb135d7da2ffb83015f93e88242ce98`
Fix (#1236): the catalog takes the copy only when no chunk exists, and never overwrites the chunk cache.

## 2026-10-30 00:06:08 EDT — scribe `57c7d5012bd5188b0c8ff49753f6e3ff5972a49b`
Feature (#1236): the catalog signs a live recording from its compressed copy.

## 2026-10-30 00:06:08 EDT — scribe `b5fbedc7b7bab24b81a371dbf37221c8b7ce9d65`
Feature (#1236): the desktop mirror decodes the compressed copy into its WAV and attaches it at Stop; the scrubber reads a live share from the copy.

## 2026-10-30 00:06:08 EDT — scribe `03118f9c4ccd330ffcf36aca2b0d16ebcb0705e3`
Schema (#1236): the audio row's upload kind gains compressedStream.

## 2026-10-30 00:06:08 EDT — scribe `fa7dc161eac2e206b8459bb5422adf65e74c4444`
Plan (#1236): the compressed copy as the audio that travels; claims.

## 2026-10-29 23:43:45 EDT — scribe `38c6225bc4fc1af6d38b50ccc73ec5a3e8ea4390`
#1377: the audit gains the like-for-like test diffs and the build 172 install; the claims are released.

## 2026-10-29 23:43:45 EDT — scribe `db15f7c866703c91baee4c9d1bc718965b8c37da`
Cut (#1377): build 172: a recording that cannot start its microphone behind another app says so at once and resumes in front.

## 2026-10-29 23:31:26 EDT — scribe `93eddaf55b2acad2596f1a226d2e34d99887b641`
#424/#921: What's New for build 173: pasted links and book pages as cards.

## 2026-10-29 23:31:26 EDT — scribe `bab7617299cfb7b93d6ea923e7d09be591953b9b`
#424/#921: merge: a link in a thread or on the timeline is its card (a YouTube video that plays in Scribe Playback, a book and each page read, any page's Open Graph), fetched once per link and cached.

## 2026-10-29 23:31:26 EDT — scribe `3629118e957f1a7a77da38e3bab0ab2180c85481`
#424/#921: green: link cards in thread answers, messages, statuses, the live answer card and the timeline; Scribe Playback queues a card's video.

## 2026-10-29 23:31:26 EDT — scribe `aa2e9d5958a8ec5585a4275376b9f4fe302031fb`
#921: green: a book page's status carries the page's books link, so the app draws each page as a card.

## 2026-10-29 23:28:48 EDT — scribe `f69f746304afb3c08f3817d6889256c77c1b9ab8`
#1378/#1383: the audit and progress for builds 171 and 172 on the iPhone: the 7,602-write backlog drains after the relaunches, no deferral expiry; the line lag after the drain is not measured yet.

## 2026-10-29 23:27:35 EDT — instant-data-swift `2be4e25dc7c97942d038c7737130864dd2d7c420`
#1383: v1.9.52's release note gets the whole-bundle result (1,599 tests, one unlisted decode timing ratio) and the device drain.

## 2026-10-29 22:41:44 EDT — scribe `b90ac545d42a4989ae4969286b7084da20c746bf`
#1377: merge: a recording armed while the app is not in front waits for the app in front, says so at once, and resumes there.

## 2026-10-29 22:41:44 EDT — scribe `b4488355b54edb691609db209287dd0bbf1b6608`
#1377: the audit, ADR 0011's amendment, What's New and progress for that change.

## 2026-10-29 22:41:44 EDT — scribe `128317446f749dcb18c6739ad130c7873d874d7a`
#1377: green: the recording asks whether the app is in front when its audio-session listener arms; a refused start behind another app waits for the app and alerts at once.

## 2026-10-29 22:41:44 EDT — scribe `d1ee8f35bd862dd8ed47c7a8ec79fb3e2f5e6369`
#1377: red: tests for a recording armed behind another app, the failure read again, '!int' with and without an interruption, and the alert at once.

## 2026-10-29 21:48:10 EDT — v1.9.52 (sync-jam-1378, #1383): a slow server frame that keeps working keeps its acknowledgement claims

- **Release:** `docs/releases/v1.9.52.md`, cut at `00b245bc` (plan `8c6de2be`, red `17149a7e`, guard `cda06974`,
  green `00b245bc`), carrying 1.9.51; also `6388bd37` (1.9.51's release note gets its whole-bundle result).
- **Why:** frames past the 120 s deferral replaced the session and dropped the rebase, so a relaunch with a large queue
  never drained (#1383). **Next:** Scribe build 171.

## 2026-10-29 21:19:26 EDT — v1.9.51 (sync-jam-1378, #1378): a server fact on a slot no pending write sets, and the store leaves empty, is kept without the rebase

- **Release:** `docs/releases/v1.9.51.md`, cut at `c133c598` (plan `676f56a5`, red `19c0b3ca`, green `c133c598`),
  carrying 1.9.50. No migration, no public API change.
- **Why:** every frame restating a new list-preview entity declined the reduction on an unset field restated as null,
  so one device's queue grew 29 -> 4,000+ in an hour (F65's spiral, second trigger).
- **Checks:** see the release document. **Known:** #1383. **Next:** the Scribe pin and build 170.

## 2026-10-29 21:19:26 EDT — scribe `71a6175044962f7448728d67037be419fa3fe583`
#1378: What's New opens Build 170 (next) for the instant-data-swift 1.9.51 pin.

## 2026-10-29 20:44:45 EDT — scribe `8457c5ed441b7a77bd61517bdd026402ecc224bc`
Cut (#1371): build 169: turning the phone keeps the live transcript.

## 2026-10-29 20:44:45 EDT — scribe `44ceff319009d0f1fd339a06b70caccbbba0fc87`
Green (#1371): the recording screen keeps one layout container across a turn, so the transcript keeps its identity instead of being rebuilt.

## 2026-10-29 20:44:45 EDT — scribe `959f2612f29469c434ccfc7ac8b9a20e0c0dc52d`
Red (#1371): a layout-harness test that the transcript's scroll view survives a turn.

## 2026-10-29 20:44:45 EDT — scribe `917bb6efc7eec4191f3aa631dfdedfa62ec98453`
Green (#1371): each recording keeps one log-only, synced row a minute of the app's own CPU, heat and turn.

## 2026-10-29 20:44:45 EDT — scribe `fb1ad16599d34b609ff7907a76ead955e7a7b140`
Red (#1371): the per-minute CPU and heat row's meter, sync and log-only tests.

## 2026-10-29 20:44:45 EDT — scribe `c3055ea160b432ee9948b74acff6f9bbf588ef2d`
Green (#1371): the Mac mirror writes the per-minute CPU and heat rows.

## 2026-10-29 20:44:45 EDT — scribe `eab00f777b92371b271f0df322c2ec44506fa5fd`
Perms (#1371): production accepts the deviceMinute runtime-event kind.

## 2026-10-29 20:43:09 EDT — scribe `2f8c9a2447b7651d69fa999691a574e6aacf54e3`
Ledger (#1372): the change-log entry for mapping the recognizer's unknown token to text.

## 2026-10-29 20:43:09 EDT — scribe `2aade7eb1a7c7e3e22f3ca85d3c7d18902a01a5a`
Green (#1372): the transcription server maps the recognizer's unknown token to text before any line is written (an ampersand between capitals or between two names; otherwise dropped).

## 2026-10-29 20:43:09 EDT — scribe `2c3491d213a67028723ae4d4e373a0fbcaecc993`
Red (#1372): recognizer output with unknown tokens, as fixtures, reaches lines unchanged.

## 2026-10-29 20:43:09 EDT — scribe `952da6727f347ecc2f8a0ad28d5b525c667001db`
Plan (#1372): the plan and claims for mapping the unknown token.

## 2026-10-29 20:19:09 EDT — scribe `039cf33d6370c6014eba5584ccbe7f679821c401`
References (#1373): a screenshot row on a phone upright and on its side, upright and sideways, every size.

## 2026-10-29 20:19:09 EDT — scribe `cfb60a43e9c236f7e68d492f95929d9f01b6327f`
Docs (#1373): ADR 0055 records that a picture's slot takes the picture's own shape.

## 2026-10-29 20:19:09 EDT — scribe `3b38d6f75771ac013719522ed86e9440afe22264`
Green (#1373): a picture under its timeline row takes its own shape from its file's header, so a sideways screenshot leaves no empty block below it.

## 2026-10-29 20:19:09 EDT — scribe `85d9bd8b0d6fbafb68fb9ea36bed7edec59eb0b8`
Red (#1373): a sideways screenshot's slot took an upright shape and left 190 points empty under it in landscape.

## 2026-10-29 20:14:30 EDT — scribe `5c139e59f5e0a9be679029685eb31b16044e05e8`
Green (#1336): the Mac writes its idle stretch and the app in front once per change; a recording lapsing as live and coming back no longer repeats them.

## 2026-10-29 20:14:30 EDT — scribe `8d0f1efe2bb0eabeeeb4dbdf3021dde486932df2`
Red (#1336): restarted Mac context sources repeat the idle stretch and app in front on the same recording.

## 2026-10-29 20:12:46 EDT — scribe `37d4139c8e257c8b3d71f17e4542abda508b334a`
#1366, #1368: cut build 167.

## 2026-10-29 20:12:46 EDT — scribe `9ab4ff16cea7e2d988f3a297ae83557024c738d6`
#1366: change-log entries.

## 2026-10-29 20:12:46 EDT — scribe `2888a2b65cda8563f50d177647abb6d5bab2bb93`
#1366: What's New and progress entries.

## 2026-10-29 20:12:46 EDT — scribe `811c515fb75d648f33b8178ef413e81c45677f9e`
#1366: audit, ADR note and the script that turned the stored upside-down frames upright.

## 2026-10-29 20:12:46 EDT — scribe `d7f3bb84b3576e40a4384f70250d43440e666083`
#1366: green: ReplayKit's sideways screen-frame orientations turn the opposite way from EXIF's.

## 2026-10-29 20:12:46 EDT — scribe `571841a06428b1128f2d29f4baa201474247b9bc`
#1366: red: orientation cases expect ReplayKit's turns.

## 2026-10-29 20:07:16 EDT — scribe `42b042d5319062aa20bde305e02be37324678b2e`
#1331: change-log and progress entries for long-pressing the live screen's frames.

## 2026-10-29 18:51:41 EDT — scribe `82a227fa1a129a1b3f5d70396548ba36d9215e60`
#1331: ADR 0055 amendment: the live screen's frames take the size chosen for Screen Frames.

## 2026-10-29 18:51:41 EDT — scribe `6258ee386ce503277baef926b2017663c525140e`
#1331: green: a long-press on the live screen's frames offers Show Screen Frames As; frames draw at the chosen size.

## 2026-10-29 18:51:41 EDT — scribe `deadceadb913157e46f419741e89af75c206dfcc`
#1331: red: live screen frames are the Screen Frames kind and take a slot per size.

## 2026-10-29 19:10:11 EDT — scribe `eeb38f9750a581541e4caba331dfb572b7c737f9`
Feature (#1332, #1333): the thread a person speaks into shows the line being said as it forms, and its composer listens by default with a keyboard button; the row that covered the newest message is gone.

## 2026-10-29 19:10:11 EDT — scribe `5f8c60bf8ff5cbd050fe5c8b30f6f41673d8faac`
Feature (#1332): the thread composer listens by default (waveform, Listening, keyboard button).

## 2026-10-29 18:55:28 EDT — scribe `4836e767a7bb1902938396cc7544bb1872038081`
Land (#1321): a line only the sound floor opened is re-decoded every second for partials, so speech a speech detector does not hear shows within about a second instead of at its line's end.

## 2026-10-29 18:55:28 EDT — scribe `5a5483b0104098f36b8da8b7e725d0fbc2b426a5`
Docs (#1321): audit section 12 and ADR 0074 amendment H: the sweep of caps and partial cadences, recall, shown latency and decode cost per recording.

## 2026-10-29 18:55:28 EDT — scribe `5a077af1fe74366ab68ea22e5b314a5b598266a0`
Green (#1321): the segmenter honors a slower partial cadence (1 s) for a line only the sound floor opened; every final is unchanged.

## 2026-10-29 18:55:28 EDT — scribe `807880294f2c8514afc9e9cd111b92fccd38bf23`
Red (#1321): a sound-only line gets no partials; the replay measures how soon each word is first shown and fails above 3% of words more than 2 s late.

## 2026-10-29 18:54:34 EDT — scribe `30dd314c11df9aad741c1bb9f14ee8c75a5f6451`
#1344, #1331: merge: the broadcast's screen frames show in a band pinned at the top of the live screen, above the speaker name, never as rows among the words; the band carries #1331's Show Screen Frames As.

## 2026-10-29 18:54:34 EDT — scribe `32b4f851e319b51a2fd575fdd40e6de913f66149`
#1344: the frames' bookkeeping reads each row's case once, never compares the rows (cost test bound).

## 2026-10-29 18:54:34 EDT — scribe `f5ebbf7508c995b4b8eb3c1981f81674512bc4d7`
#1344: green: frames leave the live lines; RecordingFrameBandView pinned above Now Playing and the speaker name.

## 2026-10-29 18:54:34 EDT — scribe `2ce3f5c2b796c2e7d706e3a0807adbefde068adb`
#1344: red: frames are not lines of the live transcript; the band's state follows frames and the clock.

## 2026-10-29 18:26:16 EDT — scribe `6dc3d6bd349bc6202b5628797ab5f956e3b209a3`
#1345: scribe-issues tells agents to include the pictures of the moment (screenshots and screen frames that issues file and mention --said now attach), always for design issues.

## 2026-10-29 18:15:49 EDT — scribe `d613f8f2180c19b9d510e829d56a8f5592b6a6d9`
#1338: green: other devices read the live room beats (the list selects liveRoomKey), and the player reports a wait for audio this device does not hold.

## 2026-10-29 18:15:49 EDT — scribe `4a42107f0182b6457ac7f81d69e55ff5a9cf17dc`
#1338: red: the list selects liveRoomKey, a waiting player says how far the audio reaches, a quiet device's stored copy plays.

## 2026-10-29 17:51:53 EDT — scribe `622ede8052bf60f9b75df7fc26db060d479406d9`
#1342: land: a continued take gives out no line index before this device's store answers.

## 2026-10-29 17:51:53 EDT — scribe `bc40b95c63d559fd520210d0373762550e8e4aa6`
#1342: green: after a relaunch mid-recording, the take holds its new lines until this device's store says where they continue; the wait reports itself every three seconds.

## 2026-10-29 17:51:53 EDT — scribe `cc0b0328b889df7f5c081d3afa5e45b55b24fe7e`
#1342: red: a failed store read is asked again (test compile fix).

## 2026-10-29 17:51:53 EDT — scribe `13c26eebf915c20cf96ee9384db0061ba21b757e`
#1342: ADR 0049 amendment B: a line index comes from the store before the first write, never from the row's count.

## 2026-10-29 17:51:53 EDT — scribe `3e0368757bfad704481e764d0ba015121fe49596`
#1342: red: a continued take from a row without counts waits past three seconds for the store; withheld voice lines wait too.

## 2026-10-29 16:59:10 EDT — scribe `19fb078ac7ec1481af511681451fba998cb50988`
#1347: green: a Photos screenshot or photo sits on the timeline at its capture time, not its pickup time.

## 2026-10-29 16:59:10 EDT — scribe `ab9a838c0a8d3d3e8dc5e410b5d800bb433a3856`
#1347: red: a screenshot sits at its capture time, not its pickup time.

## 2026-10-29 16:55:25 EDT — scribe `458abe373a731a498dd8c1ea4f31677b9d3790b6`
#1367: ADR 0096 amendment D: adoptions reach the lines; the diarizer's short-line mixes, measured.

## 2026-10-29 16:55:25 EDT — scribe `6681b31ab0ca4c7aab8b9006b5a959965d483c90`
#1367: green: the mirror writes a moved line again under the speaker it moved to.

## 2026-10-29 16:55:25 EDT — scribe `c17990eb24d2c4e7d1939989c738b65fb2c24634`
#1367: red: the mirror writes a line again when it moves to another speaker.

## 2026-10-29 16:55:25 EDT — scribe `b7db1a2eec2e6e1f0ea3b3e7f34f214438e2ded5`
#1367: a restarted broadcast voice's adoption moves its lines, as the microphone's do.

## 2026-10-29 16:55:25 EDT — scribe `2ef01163de3e0790797c9109d3005a1a8032ef6d`
#1367: red: a restarted broadcast voice's adoption reaches the recording and moves its lines.

## 2026-10-29 16:55:25 EDT — scribe `73d3c682740cd4f37e64d7fd8a3c6dec8a61b14b`
#1367: a line shifted to the recording's clock keeps the stream's speaker adoption and voice print.

## 2026-10-29 16:55:25 EDT — scribe `cb4dc0787bdd368550599a9ab4abbad2d4e16440`
#1367: red: a line shifted to the recording's clock keeps the stream's speaker adoption, identity and seal.

## 2026-10-29 16:51:49 EDT — scribe `94a01ecf2d3e1306f80f8c8205d7fb9b70e45752`
Merge (#1321): the audit's shipped section onto main.

## 2026-10-29 16:51:49 EDT — scribe `e42a0b9e1eb0a4346454eab00970d01f93d0fe22`
Docs (#1321): shipped: build 162 on the device with the sound floor running, the server at da3dc0ca4.

## 2026-10-29 16:51:49 EDT — scribe `da3dc0ca4490506856748910094eb0da8a2dd3a4`
Cut (#1321): Scribe 0.1 (162): WHATS-NEW story and build number 161 to 162.

## 2026-10-29 15:46:56 EDT — scribe `59bea156327f55930cb5563008a847bcdb2169b3`
changelog(#1348): the ledger for one-run iPhone-first installs

## 2026-10-29 15:46:56 EDT — scribe `85dcefd87d01c3dd76dc4766d1ff5b74c3320737`
docs(#1348): scribe-builds, scribe-install: nothing turns an install into a wait for his go

## 2026-10-29 15:46:56 EDT — scribe `6ed52c9262793cbd254d38906576a8c7533abb3a`
fix(#1348): one installer run puts a build on every device, the iPhone first, behind one drift check

## 2026-10-29 15:46:56 EDT — scribe `5148b323f491dc49b4473cae67fd54ea411a3110`
test(#1348): red: one installer run, iPhone first, one drift check, npm ci in a fresh worktree

## 2026-10-29 14:59:12 EDT — scribe `079ed3f8725be7cc0db0c92f72ff1a4518544db9`
Presence (#1321): vad-fix-1321b's claims released.

## 2026-10-29 14:59:12 EDT — scribe `923988f1826f4685a2446299cc59cf6446634eda`
What's New (#1321): Build 162 (next) story and the progress entry.

## 2026-10-29 14:59:12 EDT — scribe `30a06f653d6ba8ba6a086ff6a15815f391910aa8`
Changelog (#1321): ledger entries for the sound floor, the edge context and a line's own words.

## 2026-10-29 14:59:12 EDT — scribe `02be04cb1f5407c99377390d933b30931036f648`
Docs (#1321): the audit of the sound floor beside the speech detector, measured by replaying a recording through the device stream against references, and the on-device engine ADR's amendment G.

## 2026-10-29 14:59:12 EDT — scribe `e25196c8962e04fa8154c15f86e3b2fdf8b61685`
Test (#1321): audio the voice filter withholds (zeros) never opens on sound; agreed_reference.py keeps the reference words that window-shifted passes of the same recognizer also hear.

## 2026-10-29 14:59:12 EDT — scribe `5c0b6be5f60679ade74b2413b7258c8ef74e5f9b`
Green (#1321): a line at an edge keeps what its decode heard after the previous final's last word; otherwise the edge decides.

## 2026-10-29 14:59:12 EDT — scribe `34c76e9b9fa4618de85e9b968623afacf3502a8d`
Red (#1321): two edge-context tests: a word the previous final dropped at its end, a word timed across a cut.

## 2026-10-29 14:59:12 EDT — scribe `c21fe217d406987cd929fd357ea0a2d5465fdcc1`
Green (#1321): on the microphone a line that starts where the previous final ended is decoded with up to 2 s of the audio before it (no extra decode) and keeps its own words.

## 2026-10-29 14:59:12 EDT — scribe `291293f0d994eed1a9070212d1fe3b80fe0b4330`
Red (#1321): edge-context tests: a line decoded from a decode that began before it keeps only its own words.

## 2026-10-29 14:59:12 EDT — scribe `453efd1ff13332c5cb06d5a148d15533f2fe4dd0`
Green (#1321): on the microphone a 256 ms step at -50 dBFS or louder opens an utterance the speech detector heard no speech in, decoded once at its final; quiet for the endpointing ends it; the detector still starts and ends the lines it hears; the logs name the floor.

## 2026-10-29 14:59:12 EDT — scribe `618e62ca2fdc5cb2cdc45f52a5a9dc5ba0d78fc9`
Red (#1321): sound-floor segmenter tests, the microphone-only wire option, a word-recall scorer, and an opt-in replay of a recording through the device stream scored against a reference.

## 2026-10-29 14:25:57 EDT — scribe `4b25d489b2849deaa256831632f9afa43a14dd05`
Cut (#1335): Scribe 0.1 (161): WHATS-NEW story and build number 160 to 161.

## 2026-10-29 14:25:57 EDT — scribe `13cd20014b4172fc05411cee00e31aa82c8bbb7a`
Presence (#1335): answers-thread-1335's claims released.

## 2026-10-29 14:25:57 EDT — scribe `7fec0744ee738ccc48b03a09a910ade9587365fe`
Changelog (#1335): ledger entries for the Answers thread fix.

## 2026-10-29 14:25:57 EDT — scribe `f9ad7bdb599f7522834525f3033b586d14eb6b97`
Fix (#1335): Answers lists every thread with no answer, on a line or not, newest activity first.

## 2026-10-29 14:25:57 EDT — scribe `3f952576fabc19b841b77683af97372b270918a8`
Test (#1335): a thread on a line spoken into before its answer shows in Answers, newest activity first.

## 2026-10-29 14:08:30 EDT — scribe `eff0f1353456e1c3c0502d7eddd2b5b3686b92a5`
Docs (#1343): the audits index says stall-1343 is in build 160.

## 2026-10-29 14:08:10 EDT — scribe `7e681826c4548b56f4ed89e2145be5816685282e`
Progress (#1343): PROGRESS entry; audit section 7: 159 did not install (the reader did not compile for watchOS), 160 carries #1343 and launched on his iPhone 13:55:18.

## 2026-10-29 12:40:24 EDT — scribe `38c2eed1414cdf4bebac53d75cb77c4564d9311e`
Docs (#1343): WHATS-NEW Build 159 wording: the 2.7 s freeze came on a return to Scribe.

## 2026-10-29 12:40:06 EDT — scribe `fbe754210269f21c161682734bea216d725695c4`
Presence (#1343): stall-1343's claims released.

## 2026-10-29 12:38:37 EDT — scribe `df8aeb56850d795b170f7b0833124bdd7c57b742`
Test (#1343): a watchdog started on the main thread reports a 1.8 s block of it once, with the main thread's stack.

## 2026-10-29 12:36:20 EDT — scribe `bfcc606d4e6c994fa191958c997998a03921f34f`
Docs (#1343): audit section 4: the reader's fault-safe reads.

## 2026-10-29 13:54:59 EDT — scribe `953974da7d77ffe468fe14d961073ab5103d8122`
Changelog (#1357): the ledger entry for the share check's blocked causes.

## 2026-10-29 13:54:59 EDT — scribe `074b58c1a01258fa2be5f272c7e57b670db80281`
Docs (#1357): the mini got the invalid name mapping from the 10-29 02:33 install.

## 2026-10-29 13:54:59 EDT — scribe `69f0da5a17f420c5089db5de40d7a138b39e1253`
Fix (#1357): a share the privacy check could not run on says which file stops it and its fix, and is checked again once fixed; heartbeat checksBlocked.

## 2026-10-29 13:54:59 EDT — scribe `d337e6320230aad948cc1a169a76def1f78ff7a4`
Test (#1357): red tests for blocked share checks, their reasons and the retry.

## 2026-10-29 13:11:50 EDT — scribe `cae1e1686912302c83baefb0de0b415e644b5738`
Merge (#1348): the Mac's Answers window, its notification click, a Mac left alone posts answers quietly; on main.

## 2026-10-29 13:11:50 EDT — scribe `f758c2467e60a47b995a8f050b8b22be479f4621`
Fix (#1348): Answers loads older answers as the last row comes into view, never from a Show More control (#299).

## 2026-10-29 13:11:50 EDT — scribe `525e2eb6c6513aa0f3b8f536d33713eb54c3c8da`
Fix (#1348): the green compiles (bare-executable client, the post a let, CasePathable delegate); 139 + 12 tests pass.

## 2026-10-29 13:11:50 EDT — scribe `3cf05421e90616b12217ab817dfefedb9e9b916d`
Docs (#1348): ADR 0029 section 9: one place on the Mac, a click opens it there, which device rings, 35 of 35 answers on both within 5 s.

## 2026-10-29 13:11:50 EDT — scribe `831142b7ef67dfe7e5187566f182c0122cec3810`
Green (#1348): the Mac's Answers window lists every agent answer across recordings; its notification click opens it there.

## 2026-10-29 13:11:50 EDT — scribe `e0e57ea8499a57c14d3c890b203cd040522e63b9`
Red (#1348): Answers lists every agent answer and the work under way across recordings, newest first.
## 2026-10-29 12:35:05 EDT — scribe `2e323192f11c22094b5e59392e0634a9fcb9b11e`
Change log (#1343): red 3ea3993a8, green 032e3727e.

## 2026-10-29 12:34:40 EDT — scribe `032e3727ef83d900e8758eb5a6f244061c6274a6`
Green (#1343): the stack reader reads each frame record with vm_read_overwrite, so a stray frame pointer ends the walk instead of faulting (#1285); 100,000 reads at 3,545 ns, flat.

## 2026-10-29 12:32:06 EDT — scribe `3ea3993a8c53c594d1b764acd0997c74b9b05b5a`
Red (#1343): a frame record with no memory behind it must be no record and no crash.

## 2026-10-29 12:29:52 EDT — scribe `75437a0a4ab50a5aaf499eea72c4c6f2b41f44f5`
Cut (#1343): Scribe 0.1 (159): WHATS-NEW Build 159, project.yml 158 -> 159.

## 2026-10-29 12:28:25 EDT — scribe `2a217364ab7b8557b752059d3abab130870fe7b6`
Docs (#1343): audit 2026-10-29-stall-1343: builds 156-157's scene-change stalls are not a 156 regression (155 did the same main-thread work per move; the stalls came at thermal serious); the phone holds no stack for them.

## 2026-10-29 12:28:25 EDT — scribe `db3c7e1cac4662fafec6ff063816d3aeedd0eb33`
Change log (#1343): red 86f0e3cb7, green 9b5cfc9aa.

## 2026-10-29 12:27:29 EDT — scribe `9b5cfc9aa3456ad19f5b964e773be74d7fd4d0c2`
Green (#1343): the photo sheet's camera keeps its preview through a scene change and runs again after it (no AVCaptureVideoPreviewLayer.setSession on the main thread at a move to the background); the stall watchdog samples the main thread's stack in every turn of a second or more and logs watchdog.main-thread.slow-turn.

## 2026-10-29 12:27:28 EDT — scribe `86f0e3cb751bd6e5be068ac07f646dc9f12aa9cf`
Red (#1343): after an interruption ends the photo sheet's camera stays paused; the watchdog has no reader of the main thread's stack.

## 2026-10-29 12:05:53 EDT — scribe `af13d93333928c7fad0b863fd5fa37655da406ba`
Plan (#1343): 2026-10-29-stall-1343; claims.

## 2026-10-29 12:06:07 EDT — scribe `0092bf1ce97c0bf8cc5542be6b40ad24ae8fd143`
Docs (#1349): scribe-listener skill: scribe speaker NAME; never grep transcript.md for [Name].

## 2026-10-29 12:06:07 EDT — scribe `9c6a73ae554196104122f64f135dd1ab41680953`
Green (#1349): scribe speaker NAME, one person's lines across recordings, confirmed names and (Name?) guesses apart.

## 2026-10-29 12:06:07 EDT — scribe `1d956ea2d9147c76d9d9eb8b2c443e39e510e510`
Red (#1349): scribe speaker NAME finds one person's lines across recordings.

## 2026-10-29 11:31:08 EDT — scribe `6067ba4b793aa808fdbfdc526b69e8a573eb2d7e`
Merge (#1337): a recording delete goes to Recently Deleted at once, with no confirmation dialog.

## 2026-10-29 11:31:08 EDT — scribe `068b40b69176a8541b42641860f4d28dd70bb71b`
Green (#1337): the recording delete dialog is gone; Undo and Recover bring a deleted recording back; FEATURES.md item 31.

## 2026-10-29 11:31:08 EDT — scribe `99f84e7b3190116ed48e53d6c5e26b11dd5785f8`
Red (#1337): a recording delete moves to Recently Deleted at once, with no dialog.

## 2026-10-29 10:41:34 EDT — scribe `13e3d9c088108b6ecc4fd8d63c0b79d912ef56f2`
Cut (#1331): Scribe 0.1 (157), long-press a picture in a recording to choose its kind's size.

## 2026-10-29 10:41:34 EDT — scribe `1a13494eab4e298cc1d5078c6b9520304f7860d5`
Changelog (#1331): red, schema and green entries.

## 2026-10-29 10:41:34 EDT — scribe `6bb90b66723a588c27b489c7e67a14d5d3e1d3d3`
Green (#1331): a long-press on a timeline picture shows its kind collapsed, as a thumbnail, medium or large, on the live screen and in playback; one size per kind for the account, synced through settingsAccounts.timelineEmbedSizes.

## 2026-10-29 10:41:34 EDT — scribe `e9340dffdea5e315259d536539939c01f7585246`
Schema (#1331): settingsAccounts.timelineEmbedSizes, an optional string of at most 1 KiB; pushed to production, drift 0.

## 2026-10-29 10:41:34 EDT — scribe `6b9f6669ee4bfa504d6f08b2aacecf2bb4b5562f`
Red (#1331): tests for per-kind picture sizes in the timeline and their account sync.

## 2026-10-29 10:23:44 EDT — scribe `dff44d769e0124688aec17fdc1919972a1fd9dda`
changelog(#1334): red a16a2ad05, green cf12ad7f4; plan 33bf77b5e

## 2026-10-29 10:22:46 EDT — scribe `cf12ad7f4a7c34f4d68495035091470b4d856167`
fix(#1334): green: the thread's + opens a photo sheet with a live camera tile and his newest photos

## 2026-10-29 10:22:46 EDT — scribe `a16a2ad05f8391d33ff6e1d7fec9d03b2ecbfaf1`
test(#1334): red: the thread's + opens a photo sheet with a live camera tile and his newest photos

## 2026-10-29 10:22:38 EDT — scribe `33bf77b5eb2010929e7e4e4f273bf022204b0433`
plan(#1334): 2026-10-29-photo-picker-1334, the thread's + opens a photo sheet with a live camera tile and his newest photos; claims

## 2026-10-29 02:51:07 EDT — scribe `347d4f1f5dd7669372ef2954ec3b7d8f510c5b78`
Changelog (#1325, #1327, #1328): build 155 cut 0318c75c7.

## 2026-10-29 02:50:23 EDT — scribe `0318c75c753c864728878963e6ee2314f7aca7de`
Cut (#1325, #1327, #1328): Scribe 0.1 (155) and Scribe Playback 155; four files; installed on iPhone, iPad, Watch and Mac 03:02-03:16.

## 2026-10-29 02:10:14 EDT — scribe `ea7fc219e388ee615b61af98cb4ef844882910fc`
Changelog (#1325, #1327): red/green pairs, the Swift guard and the ADR 0064 amendment.

## 2026-10-29 02:27:55 EDT — scribe `f1826c70f9d7699b9a9ed6cc20764ca3eae22693`
Docs (#1328): Scribe Playback's Build 155 story names what #1328 measured.

## 2026-10-29 02:27:45 EDT — scribe `942eb264ffaf6840c0d449104392cdde94c46b30`
Docs (#1328): Scribe Playback's What's New: Build 155 (next); #1328's pin rule reaches Scribe Playback, so 155 rebuilds it.

## 2026-10-29 02:11:28 EDT — scribe `9b50740ed205d6ebf080040c9f67b2952ca27c26`
Docs (#1325, #1327): What's New: Build 155 (next) opens with SharePlay's and the share sheet's stories.

## 2026-10-29 03:03:11 EDT — scribe `3a2173a6c0fcce46a0d1e0806a35a466095a231f`
Merge (#1324): red 9fd245d84, green 76b4c33ec and changelog 2e64f3612 onto main.

## 2026-10-29 03:02:56 EDT — scribe `2e64f3612d0e1d45ed1cfd23b87d9ff3739f6c35`
Changelog (#1324): red 9fd245d84 and green 76b4c33ec in CHANGELOG.md.

## 2026-10-29 02:54:05 EDT — scribe `76b4c33ec6951d3b40dc017cf0dc2adc98f0de2e`
Green (#1324): the stream agent (watch, interact, ask), the follow-along tail and the voices backfill skip retired transcript lines: the agent's reads select the retirement and the seal and move their cursor past a retired row as a words-free frame; the tail never prints a retired line, says segment.retired once for a line it may have shown, and reads a full one-version page again larger so a bulk retirement never stops it; the backfill never hears a retired line.

## 2026-10-29 02:54:05 EDT — scribe `9fd245d84b57a788ac713c60aa632f4f49f0ae63`
Red (#1324): 19 tests (7 agent rows and cursors, 2 query plans, 7 tail, 3 backfill) fail for their reasons; synthetic rows.

## 2026-10-29 02:53:03 EDT — scribe `78fe236cdcccdf3400209db0a26eb4fc65a5ce1d`
Claim (#1324): TranscriptLineReadersTests.swift, its six #1324 known exceptions.

## 2026-10-29 01:35:57 EDT — scribe `416af3522e2ea519f7e8d8c32362e2954143c9ec`
Plan (#1324): 2026-10-29-stream-1324, the stream agent, the follow-along tail and the voices backfill skip retired lines; claims.

## 2026-10-29 02:50:55 EDT — scribe `322bb5f552b89509bc6437542ff1d7d1d7107163`
Changelog (#1329): docs 74ea164c1 in CHANGELOG.md.

## 2026-10-29 02:50:46 EDT — scribe `74ea164c15ed11ddc09b4f5331189a1364150a61`
Docs (#1329): ADR 0014 section 14.3, a share's scrubbed copy follows its sources: the rule at every copy write, the follower's look and sweep on every kind of share, sealed clips, shareScrubbedLines.wordsSeal, and what was measured.

## 2026-10-29 02:46:51 EDT — scribe `b6c6d2aa9926a7bb0c09e59da54a41651cc0f5b6`
Changelog (#1329): red 53695d7ef and green 8d01d8c66 in CHANGELOG.md.

## 2026-10-29 02:45:42 EDT — scribe `8d01d8c66fde245fac91498eb81b6031d5c29fa9`
Green (#1329): the share scrubber's follower asks Instant one query per idle look (every followed recording in one or of windows; rows already held against the copies are not asked about again) and a few per sweep (copies, section lines, whole recordings five to a query, strays); the first sweep comes 15 s after start and a failed one is tried again after 30 s, doubling to 10 min. Its first sweep on production had met the rate limit.

## 2026-10-29 02:36:48 EDT — scribe `53695d7ef84aad93f01d12af3e05410617b20e35`
Red (#1329): an idle look over four shares asked 4 queries (want 1), a sweep of four asked 9 (want at most 5), and a failed sweep waited 10 min (want 30 s, doubling); stubs answer as before.

## 2026-10-29 02:32:09 EDT — scribe `65b7caeee259aae301fdfb8abec52799a9b0ee13`
Changelog (#1329): red 1763777bc and green 1adfa0627 in CHANGELOG.md.

## 2026-10-29 02:30:46 EDT — scribe `1360603a0b5ae189fe5ecf5c4d9e03b857803dd0`
Test (#1329): the share rules matrix's sealed copies (a link holder reads a place and a seal, never words; the rules refuse words beside a seal), 49/49 on the throwaway app, and the follower's proof there (scripts/scribe-scrubber/follow-proof.ts): one look takes a retired line out of a sections, a whole-recording and a legacy share and copies a sealed one sealed; the sweep catches a retirement with its old stamp.

## 2026-10-29 02:30:46 EDT — scribe `1adfa062743fe46621570a30f61512012e5aa12a`
Green (#1329): a share's scrubbed copy follows its source line's retirement and seal, on every kind of share: the scrubber reads every line with the rule's fields, re-reads its retirement and seal inside the share's lock at every write of a copy, follows every readable share every 2 s and sweeps every copy every 10 minutes, mutes sealed lines in clips; shareScrubbedLines.wordsSeal and its rule pushed to production 02:30 EDT (drift 0).

## 2026-10-29 01:47:36 EDT — scribe `1763777bc3e505a7f6a24c45311077e98fbda7ff`
Red (#1329): 24 tests: the rule at copy time, the follower on every kind of share, sealed clips, live shares, the scrubber's guard (every read selects lineFields) and the schema's wordsSeal.

## 2026-10-29 01:38:11 EDT — scribe `298b156de14165991563e7efef9c5093619ae5d4`
Plan (#1329): 2026-10-29-scrub-1329, a share's scrubbed copy follows its source line's retirement and seal; claims.

## 2026-10-29 02:25:14 EDT — scribe `7d8e954587eb72d964d6be5a9c63cbf1ac3f87b7`
Changelog (#1328): red ecd982811 and green 3a48e5140 in CHANGELOG.md.

## 2026-10-29 02:24:02 EDT — scribe `cd7b41a6d1d3950c3c8aa0bebf8f7b5f26a56b5e`
Docs (#1328): What's New Build 155 (next): the playback opens with its first speaker named once at the top.

## 2026-10-29 02:23:02 EDT — scribe `3a48e51408a03a69c3a32e53cab231ef83e4b663`
Green (#1328): a recording whose first line starts a speaker's block opens its playback with that speaker named once (build 154's Mac pinned the name over the first row's own at offset 0); the pinned name takes over once that name scrolls away, and #992's hand-over is unchanged. Scribe Playback's media timeline shares the rule.

## 2026-10-29 01:51:17 EDT — scribe `ecd982811fa65008fc5490593501940c2e492e86`
Red (#1328): at the Mac's, iPhone/iPad's and AX5 metrics, and in the Mac's real playback window, a first row at the top of the words pins nobody; stubs answer as before.

## 2026-10-29 01:07:33 EDT — scribe `8bcb3bc03b47033256729f475f2090bc51edf827`
Plan (#1328): 2026-10-29-pin-1328 and its claims.

## 2026-10-29 02:05:53 EDT — scribe `bc63f2b84275add43ee4e1ffe259970fea4099f8`
Docs (#1325, #1327): ADR 0064 amendment: the readers #1317 left, one rule per language, and the guard.

## 2026-10-29 02:05:45 EDT — scribe `1f9a43e7335a697c0cf864ce0d4f4f3a2531b34c`
Test (#1325): the Swift guard TranscriptLineReadersTests: every reader of lines names the line rule or says why not; proven on a scratch branch.

## 2026-10-29 02:05:45 EDT — scribe `d637c6194612f5be680a74d5d88718000cf0ecf6`
Green (#1327): the range picker selects retiredAtMs and wordsSeal and lists no retired line; sealed lines drawn sealed; a share is named by its first kept line.

## 2026-10-29 02:05:45 EDT — scribe `6457f5706b56b06b3743a61604721896d09337e7`
Red (#1327): the share sheet lists no retired line and draws a sealed one sealed; the Shares list never names a share by a retired line.

## 2026-10-29 01:17:50 EDT — scribe `2734b37bb61298bf937870471a30bde881bdbea9`
Green (#1325): SharePlay reads through the timeline line rule; a retired row is a skipped cursor DurableCursorDrain moves past without sending; a sealed line goes sealed without words or envelope (RecognizedSection.withoutSealedWords).

## 2026-10-29 01:17:50 EDT — scribe `d10d5e4e3627a219f7ed365469b28cad7055a73d`
Red (#1325): SharePlay sends no retired or sealed line, and a run of retired lines never stops the drain (10 new cases fail for their reason).

## 2026-10-29 02:03:37 EDT — scribe `da61ec71319fb5851a460e028d9f42fd95d79e6f`
Changelog (#1323): the red, green and docs commits of the CLI, Mac scripts and mirror retired-line fix.

## 2026-10-29 02:02:39 EDT — scribe `4c1414e3e64194fee1250e4862ba96293fe95b62`
Docs (#1323): ADR 0064 amendment: one rule per language with a guard each, a # naming its kept line, the mirror's transcript files written again when a written line is retired, and a 5-minute look for retirements in folders the mirror does not follow.

## 2026-10-29 01:52:31 EDT — foldkit `b60b9df628b0c58f4f052a58833afd4a6052591b`
Green (Scribe #1323): issues --said never quotes a retired or a sealed Scribe line; installed as the issues CLI 1.6.1.

## 2026-10-29 01:52:28 EDT — foldkit `c7691347e806d70f3c142fa6e1e32ac7c5a3d084`
Red (Scribe #1323): issues --said quotes a retired copy written after its kept line, and a sealed line.

## 2026-10-29 01:45:59 EDT — scribe `5594e56e20aa38a9a481ef84fe77d8055fcdb46e`
Green (#1323): scripts/media-transcription/transcript_lines.py, the one Python rule for his lines; every Python reader goes through it.

## 2026-10-29 01:45:57 EDT — scribe `b551e4342c3274f9c3d397ce896e91dae6840864`
Red (#1323): the Python guard (9 problems in 4 readers on the old code) and the rule's tests.

## 2026-10-29 01:40:30 EDT — scribe `dcdd5a0eb8417907ed57bfd006861d759d6e7428`
Green (#1323): the Mac scripts (topics-tagger, youtube-companion, qa-backfill, triage-import, debug tools) read his lines through model.ts's rule; installers carry it.

## 2026-10-29 01:40:30 EDT — scribe `9d0b111d3aa7c15b254d7b39805f592d50c5fd20`
Red (#1323): the TS guard (20 problems in 18 readers on the old code) and the scripts' tests.

## 2026-10-29 01:29:32 EDT — scribe `3234f4a4be6d7067b40aec452a4844cc567073d7`
Green (#1323): one TS rule for his lines in model.ts; the mirror writes its transcript files again when a written line is retired; --segment and --quote take the kept line.

## 2026-10-29 01:29:32 EDT — scribe `373c66c3a94ce867b8efe16d891c527ef927ed8e`
Red (#1323): 16 mirror cases (the rule, the rewrite on retirement, capture, --segment/--quote, the day's read, the transcript.jsonl readers).

## 2026-10-28 23:44:28 EDT — scribe `eccb33a129d7bc2bb266c452f9337fc832a12819`
Changelog (#1317): build 154's cut.

## 2026-10-28 23:44:28 EDT — scribe `4f0fc8afee4ffe96442aca1d638c702e407df76e`
Cut (#1317): Scribe 0.1 (154): a recording's transcript shows no retired line (the Voice Memos' old 30 s lines), and scroll-back still reaches the first line; instant-data-swift 1.9.50 as in 153.

## 2026-10-28 23:09:37 EDT — scribe `e506797be32e087522a8704876135faa6040392a`
Changelog (#1317): red, green and docs of the retired-lines fix.

## 2026-10-28 23:09:37 EDT — scribe `6112ce08daa297fecf60fc2b2f743aa96db1e41e`
Docs (#1317): ADR 0064 amendment (the app's readers skip a retired line; why not a where-clause; the once-per-open read of which lines are retired) and WHATS-NEW Build 154 (next) opened with #1317's story.

## 2026-10-28 23:09:37 EDT — scribe `6b82d7d37b5b8117c13662e1b2572451a071dc39`
Green (#1317): every transcript query selects retiredAtMs (one shared selection, with #1183's seal fields it never sent); a retired row is read first and never wins a shared #; the recording screen publishes no retired section while the row keeps its # for paging; a once-per-open read of which lines are retired covers a store holding lines from before their retirement; Copy Transcript, the playback and list projection, and a person's lines skip them.

## 2026-10-28 23:09:37 EDT — scribe `c5ad9bcea1235d3dac5494e35cc2405767196bbf`
Red (#1317): no reader shows a retired line, and scroll-back over retired lines (a whole page of them too) reaches the first line; the real library's store filters retiredAtMs is null and is not null.

## 2026-10-28 22:58:32 EDT — scribe `8ba10e6095be868fe28aae34a27f4f89fbef3cae`
Changelog (#1319): build 153's cut.

## 2026-10-28 22:58:32 EDT — scribe `1e502d83ab2575cec5ce19ff997cb409a9d90636`
Cut (#1319): Scribe 0.1 (153), instant-data-swift 1.9.50; What's New Build 153 (#1319, #1321); Scribe Playback stays 148.

## 2026-10-28 22:58:32 EDT — scribe `4b9b3728e2cfba725dcd8651c2c8d4a856b39c7b`
Changelog (#1319): red 30500859c, green 6f4ed4fe7.

## 2026-10-28 22:58:32 EDT — scribe `6f4ed4fe72ce97511b7ba4669b788e4e13382014`
Green (#1319): pin instant-data-swift 1.9.50; the StallWatchdog hands each resume to InstantProcessSuspensions; session.health gateStallSuspendedMs; the installer's expected version; audit audits/2026-10-28-gate-1319.md.

## 2026-10-28 22:58:32 EDT — scribe `30500859c6d3ebbf638d1d3b66a1e2aeb7d0f59d`
Red (#1319): session.health had no suspended time beside a stall; the watchdog's resumes never reached Instant.

## 2026-10-28 22:38:19 EDT — scribe `5b4702ed8a692fbf32afa9764748602a0599e945`
Docs (#1321): the audit of a recording's speech the engine never decoded (the speech detector never opened on it), its proposals, and the on-device engine ADR's amendment F (the unopened-audio counters).

## 2026-10-28 22:34:17 EDT — scribe `3deb2af5ab953bfbb8d0b61ea3cf6ff9f871e581`
Green (#1321): every transcription stream counts the audio its speech detector never opened (never decoded), its loud part (a 256 ms step at -40 dBFS or louder) and the longest loud stretch, in the device's per-minute and closing lines and the server's closing log; diagnostics only, the replayed recording's results and words identical before and after.

## 2026-10-28 22:29:13 EDT — scribe `2df7a681281ee29dbf685f651efadcb14ba81788`
Red (#1321): UnopenedAudioTests against a stub (5 of 6 fail): opened audio not counted, quiet and loud apart, the longest loud stretch, the loud level, a step's RMS dBFS, a million steps in constant memory.

## 2026-10-28 22:25:43 EDT — scribe `c305288d7ad022bc841839e49cf4b645ddbc315f`
Plan (#1321): dropped-speech-1321 plan and claims.

## 2026-10-28 22:38:18 EDT — instant-data-swift `1a7a18990e4c59308e9203476ae5d392327aae24`
Green (#1319): a prune batch whose activity expires while it takes the server-apply and operation gates gives both back unworked.

## 2026-10-28 22:38:18 EDT — instant-data-swift `05a0edc9022e197ab665666a44fc827655fe1246`
Red (#1319): a batch whose activity expired once it held both gates still pruned.

## 2026-10-28 22:38:18 EDT — instant-data-swift `0edc7f14ab0cc9c6befd38e03c723c475e850f16`
Green (#1319): a prune batch reads the hot store's residency (only entities it can drop are materialized), re-checks a kept entity only where it releases more of it, runs inside an expiring maintenance activity; every gate counts running time (CLOCK_UPTIME_RAW minus recorded suspensions) with the suspended time beside it. Store copy: holds 300-660 ms -> 5-55 ms.

## 2026-10-28 22:38:18 EDT — instant-data-swift `39de8c92ec02d3fce6249f4c5b1c2622d9c723c1`
Red (#1319): a hub entity's 5,000 unowned facts were materialized every batch (70,824 facts to release 10,850); the gate counted a 30-minute suspension as a 1,801,000 ms wait; a prune told to stop ran all 12 batches.

## 2026-10-28 22:38:18 EDT — instant-data-swift `236915aaa901b3adf33c4b2461565fb78f0702ab`
Plan (#1319): gate-1319 plan and claims.

## 2026-10-28 20:59:36 EDT — scribe `493be905598562026ec984ecad9676ef10f4169b`
Green (#1032): a recording an ingest job is still working on (queued, held, running) is left to the ingest.

## 2026-10-28 20:59:36 EDT — scribe `bf4226b1449ba95508d0a91100006fdf897a3d14`
Red (#1032): the catalog pass signed memo 433 from its WAV minutes before its own ingest did (3 GB fetched twice).

## 2026-10-28 20:59:36 EDT — scribe `7c67b04b635ae0cff78fd9d94c796d20bb7b8372`
Docs (#1032): ADR 0083 amendment A, the catalog worker signs during an open stream with memory to spare.

## 2026-10-28 20:27:34 EDT — scribe `569638767cc4de07781f65d12156481946ac5f1d`
Green (#1032): a catalog pass counts empty WAVs apart, and as waiting only what it did not reach.

## 2026-10-28 20:27:34 EDT — scribe `579c5d5dd81f4588ea3279d6d352edb4d860e040`
Red (#1032): a catalog pass counted the WAVs it found empty as waiting.

## 2026-10-28 20:27:34 EDT — scribe `e458e51f8ba870e004d9a764b93cba8bc0cfb329`
Green (#1032): a recording is signed while a live stream is open when the Mac mini has memory to spare (normal pressure, 3 GB left after the signer's peak; signing an hour takes about 2 s of CPU and 230 MB).

## 2026-10-28 20:27:34 EDT — scribe `bfce178e6183de87d71ee3681ec7c1ebf5a48fb6`
Red (#1032): a recording streamed to the Mac waited for its stream to close before it was signed into scribe-recordings.

## 2026-10-28 20:21:07 EDT — scribe `01202f082412597e493d20126761d19fc5202bce`
Docs (#1032): ADR 0083 amendment A, what the backfill found (297 of 302 recordings with a WAV signed, 164.4 h) and how the worker meets it.

## 2026-10-28 20:21:07 EDT — scribe `b823066be1e9dffbb814013d0f76583e59cc3ed8`
Green (#1032): a WAV with no samples is counted as no audio in its file.

## 2026-10-28 20:21:07 EDT — scribe `2da4e131c60e258d307daa6c365c299183ab32a4`
Red (#1032): a header-only WAV was counted as a failure in the pass counts.

## 2026-10-28 20:21:07 EDT — scribe `510caa9e99540a26e3f965ee43d5002add685020`
Green (#1032): SIGTERM ends a pass through its cleanup: the download's folder removed, the state saved.

## 2026-10-28 20:21:07 EDT — scribe `334e0826b0372e899bc6512b88619eaa972b07a8`
Red (#1032): SIGTERM (launchd's bootout, kill) ended a pass at once and left its download in the temporary folder.

## 2026-10-28 20:21:07 EDT — scribe `dc815a30719aed5601cc56fd771a470d1459e8a0`
Green (#1032): a failure records the program's version (its own hash), and a new version tries it again at once.

## 2026-10-28 20:21:07 EDT — scribe `07b1ccebdd20a9e3e46c2cce72f93308737d4974`
Red (#1032): a failure recorded by an older version of recording_catalog.py waited a day though the new version may fix it.

## 2026-10-28 20:21:07 EDT — scribe `eb7a41dac25e2beba7b7bb41da652916114b9088`
Green (#1032): a WAV recorded at 16 kHz is signed at its own rate.

## 2026-10-28 20:21:07 EDT — scribe `189baf80fce81f6410ef97fb1b753391644fb71c`
Red (#1032): a WAV recorded at 16 kHz was refused as not the phone's 48 kHz (backfill 2, recording e17d7d30).

## 2026-10-28 20:04:09 EDT — scribe `16c985746bb24c8ea563b9f518c052cee02ebc30`
Green (#1032): a recording still going on keeps its chunks fetched so far in a cache on the Mac mini, so each 10-minute re-sign into scribe-recordings fetches only the new chunks (Recording 314's 26 chunks through the cache equal its whole WAV's samples).

## 2026-10-28 20:04:09 EDT — scribe `52d7abbca386da3d17d30cad9cc848a51fde3958`
Red (#1032): a live recording's chunks were fetched again from its first at every re-sign (Recording 316's 6.8 hours would have been about 50 GB).

## 2026-10-28 20:04:09 EDT — scribe `fcccc35e0c681e9b800de2975f7534a922e09ee8`
Docs (#1032): FEATURES item 30 (draft), every recording in our ShazamKit catalog, matched on demand; no line removed.

## 2026-10-28 20:00:24 EDT — scribe `d2621d87df2e7e078a2247c9921665b72bd6f9fd`
docs(#1315, #1316): audit: build 152 on his Watch: the event stream opens; a new iPhone recording on an active Watch not yet shown

## 2026-10-28 20:00:24 EDT — scribe `53c79b5a0c793ecd4eabcdf37532a52cb2012996`
fix(#1315): the installer's expected instant-data-swift moves to 1.9.49 with the pin

## 2026-10-28 20:00:24 EDT — scribe `67e2f7a0ee426c83160c4b9033c4083461eb7d18`
cut(#1315): Scribe 0.1 (152): the Watch's list gets iPhone recordings: its Instant session runs over HTTP (instant-data-swift 1.9.49)

## 2026-10-28 19:57:15 EDT — scribe `152aed3bbc06b3937ba683e192d9d8a6eae16cd8`
Merge (#1032, #922): every Scribe recording signed on demand into scribe-recordings within minutes of its audio (recording_catalog.py on the Mac mini, a pass every 5 minutes, newest first; its whole WAV or live chunks; mediaItems and mediaCatalogEntries rows naming the recording and its start), the existing ones backfilled; a book reading's catalog row carries its recording's audio shift (audioShiftSeconds), so a match leads to the right word.

## 2026-10-28 19:27:38 EDT — scribe `3f68daf6de6d0e9c95cede5a1d8c7a8c7baed2a1`
Merge (#1313): Voice Memos go the full ingest path through one endpoint: POST /v1/process?ingest=recording on the Mac mini keeps a recording's audio as a phone recording's (WAV and compressed copy), hears words and named speakers an hour at a time, retires the old lines, signs the recording on demand into scribe-recordings and writes the rows; `ingest last voice memos` is its thin client.

## 2026-10-28 19:25:23 EDT — scribe `591a0fbff48d60863c85a365f88f6d20adaeab6b`
fix(#1315, #1316): the Watch's Instant session runs over HTTP: instant-data-swift 1.9.49.

## 2026-10-28 19:24:21 EDT — instant-data-swift `ab81ff40613a829ee5f43deed4745d662a30ebf1`
feat(#1315): the live session over Server-Sent Events, and watchOS uses it: watchOS blocks the WebSocket outside audio (TN3135).

## 2026-10-28 18:18:31 EDT — scribe `c0f69514b5072cfa05c754fe968d374a7f0e2c46`
docs(#1305, #1314): the audit's macOS 26 bisect: uneven row heights lose the lazy stack's place on a width change.

## 2026-10-28 18:18:31 EDT — scribe `065caa7235443f13bdc9c24f47de5784f2550c8c`
docs(#1305): the audit of the Mac playback window's live resize: two causes fixed, the third filed as #1314.

## 2026-10-28 18:18:31 EDT — scribe `b374fbb94689ec29e30679b67685cad25ebb28fe`
docs(#1305): What's New for build 150: a window resize no longer rebuilds the whole window at each step.

## 2026-10-28 17:51:44 EDT — scribe `e6336f2778fb0c6e71536335a6ebc3f2422cedc7`
Docs (#1308): build 151 on his Watch streams to his Mac (17:43, his tap): the audit's on-Watch section, its row, PROGRESS.

## 2026-10-28 17:51:44 EDT — scribe `e92a013ae5f88346473a77f434c84c614561948a`
Changelog (#1308): the on-Watch docs.

## 2026-10-28 17:51:44 EDT — scribe `115f8f33e52850f7d3674adb5eb92d8d6365c3a5`
Merge (#1308): the on-Watch docs land on main.

## 2026-10-28 17:15:27 EDT — scribe `93c8c507088c512372f1f12cf2d508fd3570e8d1`
Cut (#1308, #1306): Scribe 0.1 (151): the Watch transcribes on his Mac with Deepgram standing in; the Mac list starts at the top on a first launch.

## 2026-10-28 17:15:27 EDT — scribe `85926e1dda0fbf321aefd578c74528ea10c80ab5`
Changelog (#1308): build 151 cut 93c8c5070.

## 2026-10-28 17:14:12 EDT — scribe `f21dd49f3628cdfeee50799ce1e7b4b38022f033`
Red (#1308): the Watch transcribes on his Mac with Deepgram standing in, and the iPhone hands it the Mac's code (seams keep today's Deepgram-only Watch).

## 2026-10-28 17:14:12 EDT — scribe `763ba95e35bc595aef1515350a121240a9a6b319`
Green (#1308, ADR 0100): the Watch's provider is Your Mac through ADR 0066's failover with Deepgram as the stand-in; the iPhone hands the Watch its Mac code in the WatchConnectivity context; the Watch is ready when either engine is.

## 2026-10-28 17:14:12 EDT — scribe `9d0f584bae810b3cd99bab8f6f90ff57357ebb5e`
Red (#1308): a stream's first and last lines carry no power, battery or heat.

## 2026-10-28 17:14:12 EDT — scribe `4c8d112c55c8f6b8c2a205a2ba874f90e496f1c0`
Green (#1308): a stream's first and last lines say the device's power, battery and heat, the Watch's included.

## 2026-10-28 17:14:12 EDT — scribe `d515c26f2636271581a5d4371b0c6c0af8d340c1`
Docs (#1308): ADR 0100, amendments to ADR 0053, 0066 and 0067, the Watch doc, audits/2026-10-28-watch-mac-1308.md.

## 2026-10-28 17:14:12 EDT — scribe `343ef6b8837f229fa74c0e9c395021df3f95da92`
Merge (#1308): the Watch on his Mac lands on main.

## 2026-10-28 17:11:39 EDT — scribe `bd0319c5879534b342a038625a0bfc12f77de180`
test(#1306): red: the Mac sidebar is a new list once its first page has loaded.

## 2026-10-28 17:11:39 EDT — scribe `d37c6055b2ef67a9b1c918179c3e860c119739fc`
fix(#1306): the Mac sidebar is a new list once its first page has loaded, so a first launch shows it from its top.

## 2026-10-28 17:11:39 EDT — scribe `ed312172686be099b0df006150b205c8b54de408`
merge(#1306): F2 on main.

## 2026-10-28 16:37:26 EDT — scribe `0060c565dac00927a1e1e41b9525aaa1fa656c8f`
cut(#1306, #1305): Scribe 0.1 (150): the Mac list's keyboard and selection, nothing under the playback's controls, help tags, menu commands; a live resize no longer redraws rows or rebuilds the window.

## 2026-10-28 16:31:01 EDT — scribe `43d181e5231cc5de877e80f279c45b277cb35e31`
changelog(#1305) for 29911ccfb.

## 2026-10-28 16:31:01 EDT — scribe `29911ccfbcc457444f407ca9399994a83bcbc657`
fix(#1305): the Mac window keeps the band its width falls in (compact chrome, toolbar density), so a live resize step runs the window's root body only when the chrome changes, not at every step.

## 2026-10-28 16:31:01 EDT — scribe `6793feab23774be4d5d4d2b8795a945ac9d56cf3`
test(#1305): red: a resize step inside one width band runs the Mac window's root body no time (it ran at every step).

## 2026-10-28 16:31:01 EDT — scribe `7e808dd5a634dc5f804bae5d3ee488a3e630607e`
plan(#1305): amendment A: the window's root re-renders at every resize step; keep the width's band, not the width.

## 2026-10-28 16:12:37 EDT — scribe `658ac0a2f7ed0e311fed405fb8e324db5c280def`
merge(#1306): lands the Mac sidebar's selection and arrow keys, nothing under the playback's transport strip, help tags on long titles, and the menu commands on main.

## 2026-10-28 16:12:37 EDT — scribe `b2378e81d5942dc6907b8abb1489b3414ddc7715`
test(#1306): the Mac window suites take the quiet Instant client through the dependencies trait (a once-per-process prepare covered only the first test).

## 2026-10-28 16:12:37 EDT — scribe `dafee1f9d5b57ba1fde93ea68f446c1507610f64`
changelog(#1306) for 402a2efe3.

## 2026-10-28 16:12:37 EDT — scribe `bad08a3acee5ccd228c11df6339939d89ddaabcb`
docs(#1306): the audit of the Mac's list and transcript against the macOS HIG: six findings, the test harness, the fixes, the sidebar offset at first launch open.

## 2026-10-28 16:12:37 EDT — scribe `402a2efe36d189a082e22939988c7f33e4953d83`
fix(#1306): the Mac sidebar selects the recording the detail shows so the arrow keys open recordings; the playback's transport strip sits above the screen instead of in an inset the threads panel did not pass on; long row titles carry a help tag; every toolbar item is a menu command.

## 2026-10-28 16:12:37 EDT — scribe `93f0774b19f77f9ec699b4dbbf64f37182d3912f`
test(#1306): red tests: the sidebar's arrow keys, nothing under the transport strip at 1,100/700/360/240 pt, a long title's help tag (read through the Accessibility API).

## 2026-10-28 14:56:51 EDT — scribe `7af3fb3e7e41f9716b6a58f6c507594f500afc8f`
changelog(#1305) for 16888260c.

## 2026-10-28 14:56:51 EDT — scribe `16888260c2d6cece968c2a371c0327feae690f06`
fix(#1305): a live resize of the Mac playback window redraws no transcript row (the width is a box the rows hold by identity), and the pinned name's lookup reads the drawn document by index instead of walking every line.

## 2026-10-28 14:56:51 EDT — scribe `b31c9f00719a176601ad63cdf582e5126c0f0ec4`
plan(#1305): claim the row snapshot test (one argument).

## 2026-10-28 14:56:51 EDT — scribe `95c09bfdb2afb8be329776129dbfe206a953848c`
test(#1305): red tests: a live-resize step redraws no line already drawn; the pinned speaker lookup takes no walk.

## 2026-10-28 14:56:51 EDT — scribe `d36238a6d835191922f3e6eee772235adbee71a1`
plan(#1305): plan and claims for the Mac playback window live-resize fix.

## 2026-10-28 14:26:09 EDT — scribe `e88bd025f1d00fa97489b0414896a11fd1840872`
changelog(#1307) for 7d0c88b89.

## 2026-10-28 14:26:09 EDT — scribe `7d0c88b89a7280f9fa4d5464af193799821506c0`
docs(#1307): the rubric's settings-window gate quotes two more clauses; the open timing reports its resolution.

## 2026-10-28 14:24:50 EDT — scribe `614dd749888b37ea1fba74a95d6b1bf0040406dc`
docs(#1307): PROGRESS entry for the macOS HIG skill and its rubric.

## 2026-10-28 14:24:50 EDT — scribe `f1d367d9e59cb9da7f54ec63ab4aff95a70c3f53`
changelog(#1307) for 2021f3083, 2c489e955 and 2564ab06a.

## 2026-10-28 14:24:50 EDT — scribe `2564ab06aa4df44a39da90dac67d8bd130f335c1`
docs(#1307): the mac-hig skill and its rubric: Apple's macOS pages for each Mac surface, 55 pass/fail usability and performance gates with reviewer instructions and a scoring sheet; scribe-hig links it; the agent guide installs it.

## 2026-10-28 14:24:50 EDT — scribe `2c489e9554924d5b2f5085585512d4df7cf5807b`
feat(#1307): resize_sweep.py times window resizes, scroll steps and opens through the Accessibility API without moving the pointer.

## 2026-10-28 14:24:50 EDT — scribe `645d774a620d8db7e254dff44b1eab8f94516fa2`
test(#1307): red tests for resize_sweep.py's plans, statistics, idle reading and pid refusal.

## 2026-10-28 14:24:50 EDT — scribe `2021f30830f294906837a8d9b2a4aad2e98b18a5`
feat(#1307): 128 Apple macOS pages kept offline with source and fetch time; checks that every quote is word for word and no rubric verdict lacks evidence.

## 2026-10-28 14:24:50 EDT — scribe `d8527a996e8d1adc19acd1bf24d1381f65b9a92f`
test(#1307): red tests for the quote, scoring-sheet and Apple-copy checks.

## 2026-10-28 14:24:50 EDT — scribe `abde909c7d6da263ac0570ce0b3512448ccb051a`
plan(#1307): plan and claims for the macOS HIG skill and rubric.

## 2026-10-28 13:12:49 EDT — scribe `ce59bf3b2bb9ba4ea1d016328961216605d81cee`
changelog(#1303) for 64dbc4b19.

## 2026-10-28 13:12:49 EDT — scribe `8dae468b5bbe67caefd7a3b3ec124e2bb2205394`
docs(#1303): the audit's interleaved before/after frame times: no regression while scrolling 2,000 lines.

## 2026-10-28 13:12:49 EDT — scribe `64dbc4b195e21ce062158a3480b6a9c5f1d958df`
fix(#1303): a cancelled handle drag ends the drag (no edge scrolling after the finger); an unanswered double tap is dropped.

## 2026-10-28 13:12:49 EDT — scribe `5d6b09789b20d8d2dff0ab07fa9051c52b7e9a3f`
changelog(#1303) for b1e1705dc, ce829109d and ea44b3a5f.

## 2026-10-28 12:57:21 EDT — scribe `5d6b09789b20d8d2dff0ab07fa9051c52b7e9a3f`
changelog(#1303) for b1e1705dc, ce829109d and ea44b3a5f.

## 2026-10-28 12:57:21 EDT — scribe `ea44b3a5f467b8723e606533e7f3aeec1e319915`
merge(#1303): select text across the timeline's lines: one selection layer over the rows from SwiftUI's own glyphs (live screen and playback), the harness's UI check, ADR 0099, FEATURES item 28 (draft), the audit.

## 2026-10-28 12:57:21 EDT — scribe `ce829109de7356e38087e95835219b27ff6729f8`
fix(#1303): a finished recording keeps its selection across lines; Copy copies them as the rows show them.

## 2026-10-28 12:57:21 EDT — scribe `b1e1705dcf27a01b8a62ce0fe031a9b84962343d`
fix(#1303): the selection across lines, its geometry and Copy in the recording's reducer.

## 2026-10-28 12:09:40 EDT — scribe `a12939bb06fff8995978ea2aa7e2b836ad982789`
guide(#844): the listener dispatches all work to subagents; lookups and triage on Haiku, the rest on Opus.

## 2026-10-28 12:09:40 EDT — scribe `3e19f2f643c4d32a9fddf30512975f0969cae30e`
changelog(#844) for a12939bb0.

## 2026-10-28 11:53:24 EDT — scribe `fb77fef4e84f7292ed0f6e1a2ab251211afaf702`
docs(#1282): scribe-guide feedback history: the diagrams skill keeps drawings off the Desktop (in ~/Sync/audit/diagrams).

## 2026-10-28 11:53:24 EDT — scribe `12a9923c6653cbd4e316aa7a20734c6092262cc8`
changelog(#1282) for fb77fef4e.

## 2026-10-28 11:13:36 EDT — scribe `0adcd996319ec8988a53ffb4e2789d4bc8fb4fe1`
docs(#1300, #958): PROGRESS: Scribe 0.1 (148) and Scribe Playback 148 on every device; #958's after; cleanup.

## 2026-10-28 11:13:36 EDT — scribe `981f41b0c908e45f6e9b8d4e7d5dbfea03e08a06`
changelog(#1300, #958) for 0adcd9963.

## 2026-10-28 11:10:32 EDT — scribe `5cd6242c3f45bb30ce7d5d62aa6571c28a5727ae`
docs(#958): the audit's after-measurement on build 148 (the follow is gone at launch) and a correction: the unbounded owner shape is not the lookup.

## 2026-10-28 11:10:32 EDT — scribe `f0cc7968473cd90e299ec69e04b3a0020bc27935`
docs(#958): the audit's launch rows named with their own sizes.

## 2026-10-28 11:10:32 EDT — scribe `0b08963fd476bddca331c4511637123b40581731`
test(#958): the layout harness's home screen, drawer and jump-back references show the recordings without audio in the list (11 re-recorded).

## 2026-10-28 11:10:32 EDT — scribe `ff4ca3d7cac2ecab6dbaabbc63309b7f1fb025be`
changelog(#958) for the three commits above.

## 2026-10-28 10:08:43 EDT — scribe `368ff621145b02837c22ed4a712da1a019fa247a`
cut(#1300, #958): Scribe 0.1 (148) and Scribe Playback 148 from main d68bee33a: the Without Audio filter removed (#958), #1260/#1266, #1288, #1295, #1285/#1291, #1293 and instant-data-swift 1.9.48; 146 and 147 hotfix notes carried to main.

## 2026-10-28 10:08:43 EDT — scribe `537fd386784ce074b5e65039973e90e3875f3a68`
changelog(#1300): build 148 cut 368ff6211.

## 2026-10-28 10:06:00 EDT — scribe `fb816d20962d1d3d8da6e0ee2cdb6be05894f9a6`
test(#958): red: the recordings list has no Without Audio filter and its task starts no lookup for one. Michael, Recording 315 #76-78: "Also remove the without audio." "filter and query."

## 2026-10-28 10:06:00 EDT — scribe `500585cd3609c812e13d2102ab0c0cef9abbbfee`
fix(#958): green: RecordingsWithoutAudioClient (lookup + live follow recordings[deletedAtMs,id]), RecordingWithoutAudioRule, the editing state, actions, effect, menu choice, banner and their tests removed; every recording stays in the list; decodableRowSelection moved.

## 2026-10-28 10:06:00 EDT — scribe `a37d397976b4df64d7142eecf5fc174d7bc31e3c`
docs(#958): the audit (the follow's cost on build 147) and PROGRESS.

## 2026-10-28 10:06:00 EDT — scribe `d68bee33a`
changelog(#958) for the three commits above.

## 2026-10-28 04:53:21 EDT — scribe `3a42c143bc5ecb7874a09cb7394f3cceffe7e10a`
Changelog (#1293, #1292): Scribe main's entries for the red guard, the test-support rule, the three tests the crash hid, the comments, the guide and PROGRESS.

## 2026-10-28 04:53:21 EDT — scribe `e3a0e31ca978c1dee47ba53508553d17007b9004`
PROGRESS (#1293, #1292): every test bundle runs to its end under Swift 6.4; the guards fire; main compiles for iOS and watchOS.

## 2026-10-28 04:53:21 EDT — scribe `3a67f144d295982d11e1934c6f3d5ee730906602`
Guide (#1293) on Scribe main: a guard runs only in a bundle that reaches its end; a test bundle that exits with signal 11 is fixed at its cause, never skipped.

## 2026-10-28 04:53:21 EDT — scribe `7aa6735d3568c6c2442b4acafae967f88c1238ad`
Docs (#1293) on Scribe main: three test comments no longer say their bundle lacks IssueReportingTestSupport.

## 2026-10-28 04:53:21 EDT — scribe `26d5becedc43c5d5f4978292389043e1e4377b2b`
Fix (#1293) on Scribe main: the sync-boundary scan of product sources reads code, not comments.

## 2026-10-28 04:53:21 EDT — scribe `0564842884e319e68b7bbc651b0b9a4baf739509`
Fix (#1293) on Scribe main: the trapping-uniqueness check lists the energy library counters' file-kind dictionary, keyed by a String enum.

## 2026-10-28 04:53:21 EDT — scribe `1beccd10edd168cb6eb378e422639a1c25fe4bce`
Fix (#1293) on Scribe main: the order-index scan reads both fields of a conditional order and checks each is indexed and typed.

## 2026-10-28 04:53:21 EDT — scribe `dc59e2be8a2c94f9878713886ee9d418598b2d8c`
Green (#1293, #1292) on Scribe main: every test target links DependenciesTestSupport (and so IssueReportingTestSupport), so a reported issue under Swift 6.4 is a failure, not a SIGSEGV in Test.id; whole-bundle runs reach their end.

## 2026-10-28 04:53:21 EDT — scribe `9481c074f703ccec5a8c665e25c1f036c0db99e6`
Red (#1293, #1292) on Scribe main: a test pins that every test target links the issue-reporting test support and that a failing comparison is recorded, not a crash.

## 2026-10-28 04:52:12 EDT — scribe `8bb47b2845e1f09a69b843a6e62c3f004b3ae027`
Changelog (#1295): Scribe main's entries for the red, the green, the audit and PROGRESS.

## 2026-10-28 04:52:12 EDT — scribe `21cec234b85af76e5b410e705ba2f085cadd606d`
PROGRESS (#1295): the sampling loop reads nothing on the main actor at a scene change, red and green.

## 2026-10-28 04:52:12 EDT — scribe `2b695ed90b76c42c612ff7e17228bdf19491d38a`
Audit (#1295) on Scribe main: the diagnostics audit's section 9, before and after.

## 2026-10-28 04:52:12 EDT — scribe `2763dc70a184c17863f696241cdd1cd901dc12f1`
Green (#1295) on Scribe main: the sampling loop's pass at a scene change carries the latest readings (at most 120 s old) and reads nothing on the main actor; later passes read as before; the memory fenceposts follow the setting, not the scene.

## 2026-10-28 04:52:12 EDT — scribe `e5aeb38011101f1da56b2654e4ba3bc07cba916e`
Red (#1295) on Scribe main: the sampling loop, moved into its own type with its readers injected, read 8 times on the main actor at the two restarts of a move to the background.

## 2026-10-28 04:06:56 EDT — scribe `e9feeaf61c3e24ba0ede61a01e31f25715bad249`
Changelog (#1288): Scribe main's entries for the red tests, the green, the guard, the test comments, the ADR and audit, and PROGRESS.

## 2026-10-28 04:06:56 EDT — scribe `ee5214c871a837891b529903148d99f4c176a566`
PROGRESS (#1288): the session-health scene beat off the main thread, red and green.

## 2026-10-28 04:06:56 EDT — scribe `86dbda00e7d596d85861e25600c83073a6a8de1e`
Docs (#1288) on Scribe main: ADR 0019 amendment 1 and the diagnostics audit's section 8: the scene beat off the main thread, measured before and after.

## 2026-10-28 04:06:56 EDT — scribe `c19b972ceddf39937f81f6d4ec40f64559daed38`
Docs (#1288) on Scribe main: three new test comments no longer say their bundle lacks the issue-reporting test support (#1293 landed).

## 2026-10-28 04:06:56 EDT — scribe `cf17986966f9a5a33321e8e2abcb882d1197a880`
Guard (#1288) on Scribe main: the shared region walk's million-call stress test (171 and 216 ns a call, stack constant).

## 2026-10-28 04:06:56 EDT — scribe `56aef17e1e2dfe528ff6184a7eb67dd656bba00c`
Green (#1288) on Scribe main: a scene change samples, walks and waits for nothing on the main thread (the lane's own task sends the beat with the latest sample and its age; the samplers are @concurrent async); the shared region walk is claimed under its lock, walked outside it and published under it; trigger walks capped at 12 an hour.

## 2026-10-28 04:06:56 EDT — scribe `f45fb6d9e461dd2c50fac1ae378eaac267cf9419`
Red (#1288) on Scribe main: a scene change samples on the main thread (34.6 ms and 32.0 ms with the live samplers in a test), the region walk holds its lock while walking, trigger walks are uncapped.

## 2026-10-28 01:53:25 EDT — scribe `736061245150aa66cf9ca7055820c399a9d2ad8e`
Changelog (#1285): Scribe main's entries for the diagnostics guards, the harness parser's bound, the guide, the lock check's extension, the audit and PROGRESS.

## 2026-10-28 01:53:25 EDT — scribe `1ff66622c52efd0c4c6076a42a13674d0937f642`
PROGRESS (#1285): the diagnostics rule, the inventory and the guards, red and green.

## 2026-10-28 01:53:25 EDT — scribe `063aba57c98cbbae2ff473262a8ff72eef6bf32b`
Audit (#1285) on Scribe main: the inventory of 112 in-app diagnostics against the platform's own tools, the guards red and green; README row.

## 2026-10-28 01:53:25 EDT — scribe `befd40a0dcea1150e72a91752744ea746be00fee`
Green (#1285) on Scribe main: the lock check also reads UncheckedSendable, ManagedAtomicLazyReference and every generic type the shipped code declares; 0 sites.

## 2026-10-28 01:53:25 EDT — scribe `ee73c2758fe384a0d51891e27665896612483236`
Red (#1285) on Scribe main: the lock check's self-test finds functions held in UncheckedSendable and in the repository's own generic wrappers.

## 2026-10-28 01:53:25 EDT — scribe `2b12d809e7c2e788aee2aa0bde7c19bb558d4551`
Guide (#1285) on Scribe main: an AGENTS.md section on diagnostics that never crash, hang or slow the app, and its feedback-history entry.

## 2026-10-28 01:53:25 EDT — scribe `cd7310d5b5bf428d0845c7ab55ef2cfaa7a92ae2`
Green (#1285, #1291) on Scribe main: the stream agent's harness parser reads no line nested past 64 levels, so no tool input is written back sorted past what a cooperative thread holds.

## 2026-10-28 01:53:25 EDT — scribe `2a5bcb97e5d482b2356eae5bbf44e34e3f0998d4`
Red (#1285) on Scribe main: MetricKit payloads only through the bounded reader, 10,000-level payloads through every payload processor, and a million calls per meter; the old network meter and ledger died with SIGBUS.

## 2026-10-28 01:35:36 EDT — scribe `2d6baba60fb955d7d60c93fdff1bc1033c2148ce`
Changelog (#1284): Scribe main's entries for red 2b2499fb5, green ab0ab4042 and build 147's cut feeb50df6.

## 2026-10-28 01:35:36 EDT — scribe `ab0ab40428f7abc0c53414dea195b5a9929eb2b3`
Green (#1284) on Scribe main: no lock holds a function; the network meter keeps the path as a value set by the path monitor, and eight other locks keep their function in a final class or a struct; the guard finds 0 sites in 1,409 files.

## 2026-10-28 01:35:36 EDT — scribe `2b2499fb57e4c87bd150137778c0498090750266`
Red (#1284) on Scribe main: the path reader and the ledger's library reader go 2 frames deeper every read (49, 51, 53 ... 115 at read 34); no lock may hold a function (9 sites).

## 2026-10-28 01:35:36 EDT — scribe `feeb50df6f5610a4d85fe23c7c7e275cd8e9f80a`
Cut (#1284): Scribe 0.1 (147) on release/147-hotfix, build 146 (34159c49e) plus only #1284, CURRENT_PROJECT_VERSION 147 and one What's New story; instant-data-swift exactly 1.9.48.

## 2026-10-28 01:35:36 EDT — scribe `7e8a0ae4d622e5951906d333d4a956d59a5da6d3`
Schema declaration (#1277, cherry-pick -x of Scribe main's ee490cf58) on release/147-hotfix: voiceMemos, voiceMemoOverlaps and modelCalls, which production had since ~22:20, so the Instant drift gate passes build 147; TypeScript only.

## 2026-10-28 01:35:36 EDT — scribe `d1e45a34e9d7aeca26772c73fcfa7aa36a3569a0`
Green (#1284) on release/147-hotfix: the same fix as main's ab0ab4042, on build 146's code.

## 2026-10-28 01:35:36 EDT — scribe `e46b89d2c8658d2deabf032b3ae1043c2e53f32d`
Red (#1284) on release/147-hotfix: the same tests as main's 2b2499fb5, on build 146's code.

## 2026-10-27 20:45:05 EDT — scribe `91dd904c43f24d9f1e37354c87f28b8f44bb8220`
changelog(#1270): the 1.9.48 pin (2b4c19013) and the sync jam audit (67094e3c6); the pin's SHA after the rebase in PROGRESS and the audit

## 2026-10-27 20:45:05 EDT — scribe `67094e3c61f66bd60d00b7e6bd8e0bc1593189e7`
docs(#1270): audit: the sync jam of 2026-10-27, every server frame replayed the whole outbox; README row; PROGRESS

## 2026-10-27 20:45:05 EDT — scribe `2b4c190133041d12b9bca4e6e7bd2b5fdf4dfe58`
Pin instant-data-swift exactly 1.9.48 instead of 1.9.46 in Scribe and Scribe Playback: a server frame no longer replays the whole outbox (#1270)

## 2026-10-27 20:45:05 EDT — instant-data-swift `9f898cc56496c0f9bfc789d08fb4f80842dc2061`
changelog(#1270): v1.9.48's intent entries: red fdd08d36, green 792c5411, 68fa970c, 5209e44b, 6c077e01 (the tag stays at 81af3d33)

## 2026-10-27 20:42:30 EDT — scribe `6d709f1d5bcd86df6c4b8c6e125529036189e530`
Changelog (#1274): the build 146 hotfix cut recorded in CHANGELOG.md.

## 2026-10-27 20:42:30 EDT — scribe `34159c49e2c3d81a4f11098625cccedbcd56d5d3`
Cut (#1274): Scribe 0.1 (146), a hotfix on branch release/146-hotfix: build 145 (1a21903e4) plus only instant-data-swift exactly 1.9.48 (#1270).

## 2026-10-27 20:38:28 EDT — instant-data-swift `6c077e01ea8cbcde9a63fd3d14c8bb9b6ca59b3d`
docs(#1270): the v1.9.48 release document, and FOOTGUNS F65: a queue that slows its own drain never recovers

## 2026-10-27 20:38:28 EDT — instant-data-swift `5209e44ba32719e4e2458d3def1300eba6f8e4ee`
test(#1270, #1275): the attachment differential over many seeds, and a trace that follows any slot of the recording

## 2026-10-27 20:38:28 EDT — instant-data-swift `68fa970c4bcc5f39f70ae5df45ce1e0b6a92b6e3`
feat(#1270): the gate-held line names the attribute that declined a server apply's reduction

## 2026-10-27 20:38:28 EDT — instant-data-swift `792c5411279f259d6e9857066cf3229450d7e553`
fix(#1270): green: a server apply finds a link's pending writers under every name a write gives it

## 2026-10-27 20:38:28 EDT — instant-data-swift `fdd08d363c9c376f1fdbd223c7635e3e2ceac32f`
test(#1270): red: a frame restating the recording peels and replays the whole queue when a link is written by name

## 2026-10-27 20:38:28 EDT — instant-data-swift `8e2e0cef857636ce12fb0228cbacf5ba3b963050`
plan(#1270): sync-jam-1270: a server apply finds a link's pending writers under the link's written name; claims

## 2026-10-27 20:38:28 EDT — scribe `5616b83a51ae3b6ff55781bbfb6b2b2599cf5f7e`
plan(#1270): sync-jam-1270: pin the library's fix for the sync jam, and the audit; claims

## 2026-10-27 17:54:28 EDT — scribe `95c38922aeccea8b142d02b67ffda8e99d8ae99b`
changelog(#1266): the clipboard green (4895d1297) and the audit's update (cb3126f4a)

## 2026-10-27 17:54:28 EDT — scribe `cb3126f4a686379a2cecedb9b250dcd8bac99f0a`
docs(#1266): audit: the clipboard green (4895d1297) and two claims tightened to what the samples show; README row; PROGRESS

## 2026-10-27 17:54:28 EDT — scribe `4895d129780d3318d3a73e5db1f42a0e9db73d67`
fix(#1260, #1266): green: the iOS clipboard monitors read UIPasteboard off the main actor

## 2026-10-27 17:54:28 EDT — scribe `81e3866e7a277a11c6b5afc305a8c85a81bbca72`
changelog(#1266): the red clipboard test (45f7f059c) and the watchdog audit (5df2fe000)

## 2026-10-27 17:54:28 EDT — scribe `5df2fe0007efa63c2bc140f629ca0e55077326de`
docs(#1266): audit: the scene-update watchdog kills of 2026-10-27, a starved and a saturated main thread; README row; PROGRESS

## 2026-10-27 17:54:28 EDT — scribe `45f7f059c9ec65916600e9b93c12305aae810aa2`
test(#1260, #1266): red: no clipboard monitor may read UIPasteboard on the main actor

## 2026-10-27 16:48:40 EDT — scribe `1a21903e4241d2aee76c8b031f5c445d7f4cc3fd`
Cut Scribe 0.1 (145) + Scribe Playback 145 from main 15055b6f5 (instant-data-swift 1.9.46): MetricKit crash fix, held chunks refuse cellular, per-subsystem energy, named SQLite writers.

## 2026-10-27 16:48:40 EDT — scribe `97623d61876c0764626399803e04d28b780a7f7d`
Changelog entry for the build 145 cut.

## 2026-10-27 16:42:16 EDT — scribe `f46ff669d2d3031570581743020470fac43d7fb9`
changelog(#1257): the red exit tests (af0f8ab97), the MetricKit reader and large stack (3b14ddaec), the audit (53027854c)

## 2026-10-27 16:42:16 EDT — scribe `53027854c7f725570ff4dbecec0a3a345b207d30`
docs(#1257): audit: Recording 309's crash loop, the 12 hangs replayed before and after, the relaunches' cost; README row; PROGRESS

## 2026-10-27 16:42:16 EDT — scribe `3b14ddaec6517d0b9d25abd6640432e7cde26ee1`
fix(#1257): green: MetricKit payloads are read by an iterative reader and written on an 8 MB stack, raw first, so a hang diagnostic never crashes Scribe or is lost

## 2026-10-27 16:42:16 EDT — scribe `af0f8ab9752a149ff903fc493db2e7408718e2f3`
test(#1257): red: Recording 309's hang payloads kill the MetricKit trimmer and processor (SIGBUS) or are lost

## 2026-10-27 13:40:09 EDT — instant-data-swift `3822618a301da38a2087cdb7b1a285804751a834`
docs(#1253): the v1.9.47 release document: a progressive media stream's later writes carry only what changes

## 2026-10-27 13:40:09 EDT — instant-data-swift `6fb8b6541ffaf5f9be47835f083ea71d43a21cde`
feat(#1253): green: a progressive media stream's later writes carry only its state, segment count, duration and update time

## 2026-10-27 13:40:09 EDT — instant-data-swift `464d057f5465963cde5e0182bd3db51dd3f94c5f`
test(#1253): red: a progressive media stream's later writes carry only what changes (3 of 12 fail on the seam)

## 2026-10-27 13:40:09 EDT — scribe `b288d821ed94f3a22feb30057a94c39821fac721`
changelog(#1245): the ledger's SQLite file writers (50439e356, b37e82ff6), the 1.9.46 pin (0ee978e2c), the meter's mapping (b036938a0, ca98a8b4a), the audit (504071355)

## 2026-10-27 13:40:09 EDT — scribe `50407135520cd41b4726182daa69ede645b3eb7a`
docs(#1245): audit: SQLite's own tools on the iPhone's Instant store, and where its writes go; README row

## 2026-10-27 13:40:09 EDT — scribe `ca98a8b4a645cb65b817a74885561e43476b2328`
feat(#1245): green: each energy-ledger minute reads the library's SQLite file meter, so the disk writers name checkpoints and temporary files

## 2026-10-27 13:40:09 EDT — scribe `b036938a045d813aab893838e9e99d5657768978`
test(#1245): red: the energy ledger keys the library's SQLite file meter by kind (1 of 4 fails on the seam)

## 2026-10-27 13:40:09 EDT — scribe `0ee978e2c307571813fa613fdfa8b904e5008460`
Pin instant-data-swift exactly 1.9.46 instead of 1.9.45 in Scribe and Scribe Playback: SQLite's own counters per store call and per kind of file (#1245)

## 2026-10-27 13:40:09 EDT — scribe `b37e82ff6979cd833ae9bca31eb1fb6fd239d60f`
feat(#1245): green: the ledger's disk writers name SQLite's checkpoints, temporary files and the log's own bytes

## 2026-10-27 13:40:09 EDT — scribe `50439e35688707c59fe0e8cb1507b6d7f3c5b122`
test(#1245): red: the ledger's disk writers name the SQLite files no store call counts (2 of 121 fail on the seams)

## 2026-10-27 12:53:31 EDT — scribe `79a307ec4e8cf2b5d1375e58c99ff3d766847a0d`
Merge (#1246): the energy model's display has the panel's base; fitted on three sessions.

## 2026-10-27 12:53:25 EDT — scribe `eae83c24164d09f480b22140e2991294d0d70853`
Changelog (#1246): the panel's base and the three-session fit.

## 2026-10-27 12:53:23 EDT — scribe `640d1a622f7f99ce12b776d8da725120b2cace90`
Docs (#1246): held out on two windows never fitted; the display's base; the Neural Engine by build.

## 2026-10-27 12:47:01 EDT — scribe `075184c5cd66fe67e4438bc12a0eb91da19d3ea7`
Green (#1246): the display's estimate is a base while in front plus luminance times appearance; total within +3.1%, -8.6%, +0.9% on three sessions.

## 2026-10-27 12:47:01 EDT — scribe `a225d52ff4e0a8ebf897b68ff03bf29ff029492a`
Red (#1246): a dark screen in front still costs the panel's base: the first model said 121 mW where the powerlog billed 202.

## 2026-10-27 12:41:50 EDT — scribe `4339c454fb63c783821251c90908617f1ead6943`
Plan (#1246 #1245): channel note: the energy model landed; its lines in the ledger row.
