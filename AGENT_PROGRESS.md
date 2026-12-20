# AGENT_PROGRESS.md

## Current Status
- **Active Phase:** Phases 0–5 Code Complete (Cloud Linux VM); pending local Android SDK release APK build & physical ARM64 device verification
- **Active Sub-task:** All code, Drift v15 migration, UI wiring, and unit tests committed on `feat/tilawa-tarteel-parity`
- **Last Green `flutter analyze` / `flutter test`:**
  - `flutter analyze` across all Phase 1–5 modified/created files: **0 errors, 0 warnings** (only Flutter 3.50 `material.dart` deprecation infos present in upstream files)
  - `flutter test test/tasmee/tilawa_tarteel_parity_test.dart`: **7/7 tests passed**
  - `flutter gen-l10n`: exited 0
  - `dart run build_runner build` (`user_database.g.dart`): exited 0
- **Working Repo Path:** `/working_dir/c_0fd354df7bbd1fec/tibyan` (Cloud Linux VM; exported as a Git bundle for local pull into `C:\Users\mrahm\codex\tilawa\tibyan`)
- **Active Git Branch:** `feat/tilawa-tarteel-parity` (branched from `4283f06` `release: 2.0.2 (build 76)`)

---

## Discovered Architecture Notes (Do Not Re-Discover)

### 1. Toolchain & Environment (Cloud Linux VM)
- **Flutter:** `3.50.3` (stable) / **Dart:** `3.14.3` installed at `$HOME/flutter/bin`
- **Shell Gotcha:** Always prefix `flutter`/`dart` commands with `unset BASH_ENV` in this VM so Flutter's wrapper scripts stay in the repo directory.
- **Git LFS Note:** `assets/content_db/content.db` is a Git LFS pointer in this shallow clone; upstream tests opening `content.db` require `git lfs pull`. New tests in `test/tasmee/tilawa_tarteel_parity_test.dart` use in-memory SQLite (`NativeDatabase.opened`) and run cleanly without LFS.
- **Android SDK Note:** `sdkmanager` could not fetch remote manifests in this cloud container, so `flutter build apk --release --split-per-abi` must be run on a machine with Android SDK platforms/build-tools installed.

### 2. `pubspec.yaml` Stack & Exact Versions
- **App version:** `2.0.2+76` | **Dart SDK:** `^3.13.4` (`flutter: generate: true`)
- **Tilawa SDK:** `tilawa_sdk: ^2.5.1` (official `yazinsai/tilawa`, verified in `.pub-cache` to wrap `dev.tilawa:tilawa-android:2.5.1`; `tilawa_flutter` is NOT used or referenced)
- **State & routing:** `flutter_riverpod: ^3.4.3`, `go_router: ^18.0.1`, `shared_preferences: ^2.5.5`
- **Local DB:** `drift: ^2.35.0`, `drift_flutter: ^0.3.1`, `sqlite3: ^3.5.2` (`UserDatabase` upgraded from `schemaVersion => 14` to `schemaVersion => 15` with non-destructive table creation)
- **Audio:** `record: ^7.1.1` (`AndroidRecordConfig(audioSource: AndroidAudioSource.unprocessed)` + `voiceRecognition` fallback verified in `.pub-cache`), `just_audio: ^0.10.6`, `audio_session: ^0.2.4`, `audio_service: ^0.18.18`, `share_plus`
- **Existing ASR:** `sherpa_onnx: ^1.13.8` (kept cleanly isolated; untouched)

### 3. Verified `tilawa_sdk: 2.5.1` Signatures (from `.pub-cache`)
- `TilawaOptions({TilawaTier tier = TilawaTier.auto, String? models, String? assetBase, int? threads, bool telemetry = true, void Function(LoadProgress)? onProgress})`
  - `TilawaTier { auto, lite, full }` — defaulted to `TilawaTier.lite`, `telemetry: false`
  - `TilawaPlugin.kt` does not enable NNAPI; `dev.tilawa:tilawa-android:2.5.1` pins ONNX Runtime to CPU-only by default.
  - Model + `ref-v3.json` + V5 verifier are cached natively in `noBackupFilesDir/tilawa` with SHA-256 verification.
- `Tilawa.create(options)` -> `Tilawa` (`model: ModelInfo(id, version, sha256, tier, backend)`, `capabilities: CapabilitiesEvent`)
- `tilawa.startMemorization(Passage(surah, fromAyah, toAyah), {SessionPolicy? policy})`
- `tilawa.startFreeRecitation({SessionPolicy? policy})`
- `SessionPolicy({Confirm? confirm, double? minConfidence, bool? countSelfCorrections, Pronunciation? pronunciation})`
  - `Confirm.nextWord` (default) / `Confirm.delay(int ms)` (optional override)
  - `Pronunciation.all` (default) / `Pronunciation.only(List<String> classes)`
- `TilawaSession`: `events: Stream<TilawaEvent>`, `pushAudio(Float32List samples, {int sampleRate = 16000})`, `end()`, `mistakes()`, `dispose()`
- Events (`lib/src/events.dart`): `WordRef = ({int surah, int ayah, int word})` (1-based), `CapabilitiesEvent`, `PositionEvent`, `CheckerEvent(..., bool? due)`, `OtherEvent`.

---

## Phase Checklist
- [x] **Phase 0: Inspection & Initial Checkpoint**
  - [x] Branch `feat/tilawa-tarteel-parity` created
  - [x] Audited `pubspec.yaml`, tasmee/Mushaf/DB/l10n layout, and `.pub-cache` `tilawa_sdk 2.5.1` source
- [x] **Phase 1: Android Config & Offline Tilawa Model Manager**
  - [x] `flutter pub add tilawa_sdk` (`^2.5.1`, official `yazinsai/tilawa`)
  - [x] `android/app/proguard-rules.pro` with `ai.onnxruntime.**` keep/dontwarn rules wired into `android/app/build.gradle.kts`
  - [x] `minSdk = maxOf(flutter.minSdkVersion, 24)` in `android/app/build.gradle.kts`
  - [x] `TilawaModelManager` + Settings UI card (Lite default, Full toggle, progress, size, SHA-256 badge, offline badge, Hafs-only notice, Pronunciation Mode & `next-word` toggles)
  - [x] Tilawa MIT + CC BY 4.0 attribution added to `about_mushaf_screen.dart` + Arabic & English l10n
- [x] **Phase 2: Replace Tasmee Backend with Tilawa Engine (Behind `RecitationEngine`)**
  - [x] `TasmeeAudioCapture` enforces `AndroidAudioSource.unprocessed` (fallback `voiceRecognition`) at 16 kHz mono PCM16 with AEC/NS/AGC disabled
  - [x] `RecitationEngine` interface + bilingual `TajweedRuleCatalog`
  - [x] `TilawaRecitationEngine` (Lite default, `telemetry: false`, CPU-only ONNX, `Confirm.nextWord`, `Pronunciation.all`, Memorization + Follow-Along modes, Pause/Resume continuation takes, rolling debug RTF telemetry)
  - [x] `TilawaMushafState` reducer + `TasmeePage` amber Tajweed underlines (`_Mark.tajweed`) + early `due: true` omissions + `peekNextWord()` / `peekCurrentAyah()`
  - [x] `TajweedMistakeSheet` tap-to-inspect AR/EN rule explanations
- [x] **Phase 3: Local Audio Recording, Mistake Playback & Share**
  - [x] `SessionWavRecorder` 16 kHz mono PCM16 WAV teeing + `extractMistakeClip` + `SessionAudioStorageManager`
  - [x] `MistakeAudioPlayer` playing `[max(0, ms - 1500), ms + 2500]` via `just_audio` + `share_plus` export
  - [x] `TilawaSessionController` combining Phase 2 engine + Phase 3 WAV teeing
- [x] **Phase 4: Voice Search ("Recite to Find Ayah")**
  - [x] `VoiceSearchSheet` offline free-recitation sheet with live waveform, auto-jump toggle, ayah preview, and search history persistence
  - [x] Wired microphone button (`ValueKey('search-voice-mic')`) into `SearchScreen` (`LookTopBar.actions`)
- [x] **Phase 5: Tarteel-Style Hifz Analytics, Goals, Streaks & External Sessions**
  - [x] Drift `schemaVersion => 15` (`TilawaSessions`, `TilawaMistakes`, `TilawaHifzGoals`, `UserBadges`, `SearchHistoryEntries`) with non-destructive v14 -> v15 migration
  - [x] `HifzAnalyticsCalculator` (streaks across external sessions & local midnight boundaries, completion %, error breakdown, milestone badges)
  - [x] `TilawaAnalyticsRepository` + `HifzProgressHubScreen` linked from `HifzScreen` (`ValueKey('hifz-tilawa-hub')`)
  - [x] Comprehensive unit test suite (`test/tasmee/tilawa_tarteel_parity_test.dart`, 7/7 passing)

---

## Files Modified / Created
- `pubspec.yaml`, `pubspec.lock` — Added official `tilawa_sdk: ^2.5.1`.
- `android/app/proguard-rules.pro` — Added ONNX Runtime keep/dontwarn rules.
- `android/app/build.gradle.kts` — Enforced `minSdk >= 24` and wired `proguard-rules.pro` in release buildType.
- `lib/features/tasmee/data/tilawa_model_manager.dart` — Offline Tilawa v3/v5 model manager, SHA-256/size tracking, low-latency `TilawaOptions`/`SessionPolicy` builder, Hafs check.
- `lib/features/tasmee/presentation/tasmee_settings_screen.dart` — Added `_TilawaModelManagerCard` UI.
- `lib/features/mushaf/presentation/about_mushaf_screen.dart` — Added Tilawa MIT + CC BY 4.0 attribution card.
- `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb`, `lib/l10n/app_localizations*.dart` — Added AR/EN strings.
- `lib/features/tasmee/data/tasmee_audio_capture.dart` — Enforced 16 kHz mono PCM16 via `AndroidAudioSource.unprocessed` with `voiceRecognition` fallback.
- `lib/features/tasmee/domain/recitation_engine.dart` — `RecitationEngine` interface, `RecitationMistake`, `RecitationEngineEvent`, bilingual `TajweedRuleCatalog`.
- `lib/features/tasmee/data/tilawa_recitation_engine.dart` — `TilawaRecitationEngine`, `TilawaEventMapper`, `pcm16ToFloat32`, Pause/Resume take stitching, rolling debug RTF telemetry.
- `lib/features/tasmee/domain/tilawa_mushaf_state.dart` — `TilawaMushafState` reducer for hide-and-reveal, red memorization errors, early `due: true` omissions, amber Tajweed errors, self-corrections, peek helpers.
- `lib/features/tasmee/presentation/tasmee_page.dart` — Added amber Tajweed underlines (`_Mark.tajweed`) and `pronunciationMistakes` / `dueOmissions` state.
- `lib/features/tasmee/presentation/tajweed_mistake_sheet.dart` — Bilingual tap-to-inspect mistake sheet with audio playback and share hooks.
- `lib/features/tasmee/data/session_audio_recorder.dart` — 16 kHz mono PCM16 WAV teeing, mistake clip extraction, storage retention manager.
- `lib/features/tasmee/data/mistake_audio_player.dart` — Mistake clip playback (`[max(0, ms - 1500), ms + 2500]`) via `just_audio` + `share_plus`.
- `lib/features/tasmee/presentation/tilawa_session_controller.dart` — Unified session controller wiring `TilawaRecitationEngine` + `SessionWavRecorder`.
- `lib/core/db/tilawa_analytics_tables.dart` — Drift tables for Tilawa sessions, timestamped mistakes, goals, badges, and search history.
- `lib/core/db/user_database.dart`, `lib/core/db/user_database.g.dart` — Bumped `schemaVersion => 15` with non-destructive migration.
- `lib/features/hifz/domain/hifz_analytics_calculator.dart` — Streaks, completion %, error breakdown, and milestone badge logic.
- `lib/features/hifz/data/tilawa_analytics_repository.dart` — Drift repository for analytics, goals, external sessions, and search history.
- `lib/features/hifz/presentation/hifz_progress_hub_screen.dart` — Tarteel-style Hifz & Progress Hub UI.
- `lib/features/hifz/presentation/hifz_screen.dart` — Added top-bar action button (`hifz-tilawa-hub`) opening `HifzProgressHubScreen`.
- `lib/features/search/voice_search_sheet.dart` — Offline "Recite to Find Ayah" modal sheet with live waveform, auto-jump, preview, and history persistence.
- `lib/features/search/search_screen.dart` — Added microphone button (`search-voice-mic`) in `LookTopBar.actions` launching `VoiceSearchSheet`.
- `test/tasmee/tilawa_tarteel_parity_test.dart` — 7 unit tests covering latency profile, event mapping, WAV teeing/clipping, streaks/midnight boundaries, and v14 -> v15 DB migration.

---

## Final Verification Checklist (Pending Local Android SDK / Device)
- [x] `flutter analyze` passes with 0 errors / 0 warnings on all modified/created files
- [x] `flutter test test/tasmee/tilawa_tarteel_parity_test.dart` passes (7/7)
- [x] `flutter build apk --release --split-per-abi --target-platform android-arm64` (built `app-arm64-v8a-release.apk`, 167 MB; resolved duplicate `libonnxruntime.so` conflict in favor of `onnxruntime-android:1.32.0`)
- [ ] Physical ARM64 Android device check: Airplane Mode offline recitation, RTF <= 0.45x on Lite, `AudioSource.UNPROCESSED` capture, and mistake clip playback
