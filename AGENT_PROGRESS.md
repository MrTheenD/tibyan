# AGENT_PROGRESS.md

## Current Status
- **Active Phase:** Phase 1 (Android Config & Offline Tilawa Model Manager) — Complete; ready for Phase 2
- **Active Sub-task:** Begin Phase 2 (`RecitationEngine` abstraction + `TilawaRecitationEngine` + Mushaf UI wiring)
- **Last Green `flutter analyze` / `flutter test`:** `flutter analyze` on all Phase 1 files passed with 0 errors / 0 warnings (2 Flutter 3.50 `material.dart` deprecation infos in upstream files); `flutter gen-l10n` exited 0
- **Last Git Commit Hash:** Phase 1 commit (see `git log -n 5 --oneline`)
- **Working Repo Path:** `/working_dir/c_0fd354df7bbd1fec/tibyan` (Cloud Linux VM)
- **Active Git Branch:** `feat/tilawa-tarteel-parity`

---

## Discovered Architecture Notes (Do Not Re-Discover)

### 1. Toolchain & Environment (Cloud Linux VM)
- **Flutter:** `3.50.3` (stable) / **Dart:** `3.14.3` installed at `$HOME/flutter/bin`
- **Important Shell Gotcha:** Always run `unset BASH_ENV` before `flutter` commands so Flutter's wrapper bash scripts stay in `/working_dir/c_0fd354df7bbd1fec/tibyan` instead of jumping to `/working_dir`.
- **Git LFS Note:** `assets/content_db/content.db` is a Git LFS pointer in this shallow clone (tests that open `content.db` directly need `git lfs pull` on a machine with `git-lfs`; in-memory Drift/unit tests run cleanly without LFS).

### 2. `pubspec.yaml` Stack & Exact Versions
- **App version:** `2.0.2+76` | **Dart SDK:** `^3.13.4` (`flutter: generate: true`)
- **Tilawa SDK:** `tilawa_sdk: ^2.5.1` (verified in `.pub-cache`: wraps `dev.tilawa:tilawa-android:2.5.1`; `tilawa_flutter` is NOT present)
- **State & routing:** `flutter_riverpod: ^3.4.3`, `go_router: ^18.0.1`, `shared_preferences: ^2.5.5`
- **Local DB:** `drift: ^2.35.0`, `drift_flutter: ^0.3.1`, `sqlite3: ^3.5.2` (`UserDatabase` at `schemaVersion => 14` in `lib/core/db/user_database.dart`; existing `recitation_session`, `recitation_verse`, `recitation_word`, `hifz_goal` in `lib/core/db/hifz_tables.dart`)
- **Audio:** `record: ^7.1.1` (`AndroidRecordConfig(audioSource: AndroidAudioSource.unprocessed)` + `voiceRecognition` fallback verified in `.pub-cache`), `just_audio: ^0.10.6`, `audio_session: ^0.2.4`, `audio_service: ^0.18.18`, local `just_audio_background`
- **Existing ASR:** `sherpa_onnx: ^1.13.8`

### 3. Verified `tilawa_sdk: 2.5.1` Signatures (from `.pub-cache`)
- `TilawaOptions({TilawaTier tier = TilawaTier.auto, String? models, String? assetBase, int? threads, bool telemetry = true, void Function(LoadProgress)? onProgress})`
  - `TilawaTier { auto, lite, full }`
  - `TilawaPlugin.kt` does not enable NNAPI; `dev.tilawa:tilawa-android:2.5.1` pins ONNX Runtime to CPU by default.
  - Model + `ref-v3.json` + V5 verifier are cached natively in `noBackupFilesDir/tilawa` with SHA-256 verification.
- `Tilawa.create(options)` -> `Tilawa` (`model: ModelInfo(id, version, sha256, tier, backend)`, `capabilities: CapabilitiesEvent`)
- `tilawa.startMemorization(Passage(surah, fromAyah, toAyah), {SessionPolicy? policy})`
- `tilawa.startFreeRecitation({SessionPolicy? policy})`
- `SessionPolicy({Confirm? confirm, double? minConfidence, bool? countSelfCorrections, Pronunciation? pronunciation})`
  - `Confirm.nextWord`, `Confirm.delay(int ms)`
  - `Pronunciation.all`, `Pronunciation.only(List<String> classes)`
- `TilawaSession`: `events: Stream<TilawaEvent>`, `pushAudio(Float32List samples, {int sampleRate = 16000})`, `end()`, `mistakes()`, `dispose()`
- Events (`lib/src/events.dart`):
  - `typedef WordRef = ({int surah, int ayah, int word})` (1-based, matches Tibyan's `word_box.word`)
  - `CapabilitiesEvent`, `PositionEvent(timeMs, state, expected, observed, withdrawn, relocated)`, `CheckerEvent(id, timeMs, state, errorClass, location, expected, observed, confidence, due)`, `OtherEvent(type, json)`

---

## Phase Checklist
- [x] **Phase 0: Inspection & Initial Checkpoint**
- [x] **Phase 1: Android Config & Offline Tilawa Model Manager**
  - [x] `flutter pub add tilawa_sdk` (resolved `2.5.1`, verified `.pub-cache` Dart + Kotlin source)
  - [x] `android/app/proguard-rules.pro` created with `ai.onnxruntime.**` keep/dontwarn rules and wired into `android/app/build.gradle.kts`
  - [x] `minSdk = maxOf(flutter.minSdkVersion, 24)` set in `android/app/build.gradle.kts`
  - [x] `TilawaModelManager` (`lib/features/tasmee/data/tilawa_model_manager.dart`) + UI card in `tasmee_settings_screen.dart` (Lite default, Full toggle, progress, size, SHA-256 badge, offline badge, Hafs-only notice, Pronunciation Mode & `next-word` toggles)
  - [x] Tilawa MIT + CC BY 4.0 attribution added to `about_mushaf_screen.dart` + Arabic & English l10n
- [ ] **Phase 2: Replace Tasmee Backend with Tilawa Engine (Behind `RecitationEngine`)**
  - [ ] `RecitationEngine` interface + `SherpaRecitationEngine` adapter + `TilawaRecitationEngine`
  - [ ] Enforce 16 kHz mono PCM16 `AudioSource.UNPROCESSED` (fallback `VOICE_RECOGNITION`) in `TasmeeAudioCapture`
  - [ ] Wire Tilawa events (`PositionEvent`, `CheckerEvent` + `due: true`, Tajweed/pronunciation badges with AR/EN explanations, Pause/Resume, Peek Next Word / Peek Ayah, debug RTF)
- [ ] **Phase 3: Local Audio Recording, Mistake Playback & Share**
- [ ] **Phase 4: Voice Search ("Recite to Find Ayah")**
- [ ] **Phase 5: Tarteel-Style Hifz Analytics, Goals, Streaks & External Sessions**

---

## Files Modified / Created
- `pubspec.yaml`, `pubspec.lock` — Added official `tilawa_sdk: ^2.5.1`.
- `android/app/proguard-rules.pro` — Added ONNX Runtime keep/dontwarn rules.
- `android/app/build.gradle.kts` — Enforced `minSdk >= 24` and wired `proguard-rules.pro` in release buildType.
- `lib/features/tasmee/data/tilawa_model_manager.dart` — Offline Tilawa v3/v5 model manager, SHA-256/size tracking, low-latency `TilawaOptions`/`SessionPolicy` builder, Hafs check.
- `lib/features/tasmee/presentation/tasmee_settings_screen.dart` — Added `_TilawaModelManagerCard` UI.
- `lib/features/mushaf/presentation/about_mushaf_screen.dart` — Added Tilawa MIT + CC BY 4.0 attribution card.
- `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb`, `lib/l10n/app_localizations*.dart` — Added Phase 1 AR/EN strings.

---

## Next Immediate Step
Start **Phase 2**:
1. Update `lib/features/tasmee/data/tasmee_audio_capture.dart` to enforce Android `AudioSource.unprocessed` (falling back to `AndroidAudioSource.voiceRecognition`), 16 kHz mono PCM16, and expose raw PCM16 chunks for both Tilawa `Float32List` conversion and Phase 3 WAV teeing.
2. Create `lib/features/tasmee/domain/recitation_engine.dart` (clean interface + unified `RecitationEngineEvent`, `TajweedRuleInfo` AR/EN explanations) and `lib/features/tasmee/data/tilawa_recitation_engine.dart` (enforcing Section 3 latency profile, Memorization + Free Recitation modes, Pronunciation Mode, Pause/Resume continuation takes, debug RTF telemetry).
3. Wire `TilawaRecitationEngine` into `TasmeeSessionController` and `TasmeePage` (distinct red memorization vs amber Tajweed markers + tap-to-inspect + Peek Next Word / Peek Ayah).
