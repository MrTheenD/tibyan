package app.tibyan.tibyan

import android.Manifest
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.SoundPool
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.MediaStore
import android.provider.Settings
import android.view.KeyEvent
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

// AudioServiceActivity keeps one Flutter engine for the app and the
// background recitation service.
class MainActivity : AudioServiceActivity() {
    private var studyVoice: StudyVoice? = null
    private var pendingSave: Pair<List<String>, MethodChannel.Result>? = null
    private var tasbih: TasbihNative? = null
    private var prayer: PrayerNative? = null
    private var tasmeeSoundPool: SoundPool? = null
    private var tasmeeErrorSoundId: Int = 0
    private var tasmeeErrorSoundLoaded: Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        studyVoice = StudyVoice(this, flutterEngine.dartExecutor.binaryMessenger)
        tasbih = TasbihNative(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        // «مواقيت الصلاة»: one coarse position, the adhan and its alarms.
        prayer = PrayerNative(this, flutterEngine.dartExecutor.binaryMessenger)
        // «الساعة»: today's portion and the dhikr to the Wear OS app; its
        // counts are announced to the misbaha while the app runs.
        WatchBridge(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        WatchBridge.onPending = { tasbih?.channel?.invokeMethod("pendingAdded", null) }
        // Which store this build is for, and whether Google Play services
        // are on the device (Huawei phones have none; docs/HUAWEI.md).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.tibyan/store")
            .setMethodCallHandler { call, result ->
                if (call.method == "gmsAvailable") {
                    result.success(Gms.available(applicationContext))
                } else {
                    result.notImplemented()
                }
            }
        // «مشاركة كمقطع فيديو»: the reel's encoder.
        VideoEncoder(flutterEngine.dartExecutor.binaryMessenger)
        // «Save to Photos» for shared verse pictures: Pictures/Tibyan,
        // through MediaStore (no permission from Android 10 on).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.tibyan/photos")
            .setMethodCallHandler { call, result ->
                if (call.method != "saveImages") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val paths = call.argument<List<String>>("paths") ?: emptyList()
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
                    checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) !=
                    PackageManager.PERMISSION_GRANTED
                ) {
                    pendingSave = paths to result
                    requestPermissions(
                        arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                        SAVE_REQUEST,
                    )
                    return@setMethodCallHandler
                }
                saveAll(paths, result)
            }
        // Tasmee intense mistake / correction haptics + zero-latency SoundPool error SFX
        // (bypasses just_audio_background MediaItem requirement & never steals mic audio focus).
        tasmeeSoundPool?.release()
        tasmeeErrorSoundLoaded = false
        val sp = SoundPool.Builder()
            .setMaxStreams(2)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            .build()
        sp.setOnLoadCompleteListener { _, sampleId, status ->
            if (sampleId == tasmeeErrorSoundId && status == 0) {
                tasmeeErrorSoundLoaded = true
            }
        }
        tasmeeErrorSoundId = sp.load(applicationContext, R.raw.tasmee_error, 1)
        tasmeeSoundPool = sp

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.tibyan/tasmee_feedback")
            .setMethodCallHandler { call, result ->
                val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    (getSystemService(VIBRATOR_MANAGER_SERVICE) as? VibratorManager)?.defaultVibrator
                } else {
                    @Suppress("DEPRECATION")
                    getSystemService(VIBRATOR_SERVICE) as? Vibrator
                }
                fun vibrateWithAlarmUsage(effect: VibrationEffect) {
                    if (vibrator == null || !vibrator.hasVibrator()) return
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        val attrs = VibrationAttributes.Builder()
                            .setUsage(VibrationAttributes.USAGE_ALARM)
                            .build()
                        vibrator.vibrate(effect, attrs)
                    } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        @Suppress("DEPRECATION")
                        val attrs = AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_ALARM)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build()
                        @Suppress("DEPRECATION")
                        vibrator.vibrate(effect, attrs)
                    }
                }
                when (call.method) {
                    "vibrateMistake" -> {
                        if (vibrator != null && vibrator.hasVibrator()) {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                vibrateWithAlarmUsage(
                                    VibrationEffect.createWaveform(
                                        longArrayOf(0L, 140L, 85L, 140L),
                                        intArrayOf(0, 255, 0, 255),
                                        -1,
                                    ),
                                )
                            } else {
                                @Suppress("DEPRECATION")
                                vibrator.vibrate(longArrayOf(0L, 140L, 85L, 140L), -1)
                            }
                        }
                        result.success(null)
                    }
                    "playErrorSound" -> {
                        val pool = tasmeeSoundPool
                        val streamId = if (pool != null && tasmeeErrorSoundLoaded && tasmeeErrorSoundId != 0) {
                            pool.play(tasmeeErrorSoundId, 1.0f, 1.0f, 1, 0, 1.0f)
                        } else {
                            0
                        }
                        if (streamId == 0) {
                            // Fallback if SoundPool is still decoding or failed to allocate a stream.
                            try {
                                val mp = MediaPlayer.create(
                                    applicationContext,
                                    R.raw.tasmee_error,
                                    AudioAttributes.Builder()
                                        .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                                        .build(),
                                    AudioManager.AUDIO_SESSION_ID_GENERATE,
                                )
                                mp?.setOnCompletionListener { it.release() }
                                mp?.setOnErrorListener { player, _, _ ->
                                    player.release()
                                    true
                                }
                                mp?.start()
                            } catch (_: Throwable) {}
                        }
                        result.success(null)
                    }
                    "vibrateCorrection" -> {
                        if (vibrator != null && vibrator.hasVibrator()) {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                vibrateWithAlarmUsage(VibrationEffect.createOneShot(80L, 220))
                            } else {
                                @Suppress("DEPRECATION")
                                vibrator.vibrate(80L)
                            }
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        // The tasmee's «open device settings» when the microphone is off.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.tibyan/settings")
            .setMethodCallHandler { call, result ->
                // «إعدادات إمكانية الوصول في الجهاز» from the settings screen.
                val intent = when (call.method) {
                    // The guide sheets' OEM wording (Samsung, Xiaomi, Huawei…).
                    "manufacturer" -> {
                        result.success(Build.MANUFACTURER ?: "")
                        return@setMethodCallHandler
                    }
                    "moveTaskToBackground" -> {
                        result.success(moveTaskToBack(true))
                        return@setMethodCallHandler
                    }
                    "openAppSettings" -> {
                        result.success(SettingsLinks.open(this, SettingsLinks.Link.APP))
                        return@setMethodCallHandler
                    }
                    "openAccessibilitySettings" ->
                        Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                    else -> {
                        result.notImplemented()
                        return@setMethodCallHandler
                    }
                }
                try {
                    startActivity(intent)
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            }
    }

    // «المسبحة»: while it asks, the volume buttons count and the volume
    // stays as it is.
    // While the adhan (or the dua, the salawat) plays, a volume key toggles
    // mute, before anything else. The same key over the lock screen is
    // handled by the adhan's media session.
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val dir = AlarmVolume.keyDirection(event.keyCode)
        if (dir != 0 && AdhanService.playing) {
            if (event.action == KeyEvent.ACTION_DOWN && event.repeatCount == 0) {
                AdhanService.toggleMuteFromKey()
            }
            return true
        }
        if (!AdhanService.playing) volumeControlStream = AudioManager.USE_DEFAULT_STREAM_TYPE
        val t = tasbih
        if (t != null && t.volumeKeys &&
            (event.keyCode == KeyEvent.KEYCODE_VOLUME_UP ||
                event.keyCode == KeyEvent.KEYCODE_VOLUME_DOWN)
        ) {
            if (event.action == KeyEvent.ACTION_DOWN && event.repeatCount == 0) t.volumeKey()
            return true
        }
        return super.dispatchKeyEvent(event)
    }

    override fun onDestroy() {
        studyVoice?.dispose()
        studyVoice = null
        WatchBridge.onPending = null
        tasbih?.dispose()
        tasbih = null
        tasmeeSoundPool?.release()
        tasmeeSoundPool = null
        tasmeeErrorSoundLoaded = false
        super.onDestroy()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        if (studyVoice?.permissions(requestCode, granted) == true) return
        if (prayer?.onPermissionResult(requestCode, granted) == true) return
        if (requestCode != SAVE_REQUEST) return
        val (paths, result) = pendingSave ?: return
        pendingSave = null
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            saveAll(paths, result)
        } else {
            result.success(false)
        }
    }

    private fun saveAll(paths: List<String>, result: MethodChannel.Result) {
        Thread {
            val ok = try {
                paths.all { saveImage(File(it)) }
            } catch (e: Exception) {
                false
            }
            runOnUiThread { result.success(ok) }
        }.start()
    }

    private fun saveImage(file: File): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            @Suppress("DEPRECATION")
            val dir = File(
                Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES),
                "Tibyan",
            )
            if (!dir.exists() && !dir.mkdirs()) return false
            val out = File(dir, file.name)
            file.copyTo(out, overwrite = true)
            MediaScannerConnection.scanFile(this, arrayOf(out.path), arrayOf("image/png"), null)
            return true
        }
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, file.name)
            put(MediaStore.Images.Media.MIME_TYPE, "image/png")
            put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/Tibyan")
            put(MediaStore.Images.Media.IS_PENDING, 1)
        }
        val uri = contentResolver.insert(
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            values,
        ) ?: return false
        contentResolver.openOutputStream(uri)?.use { out ->
            file.inputStream().use { it.copyTo(out) }
        } ?: return false
        values.clear()
        values.put(MediaStore.Images.Media.IS_PENDING, 0)
        contentResolver.update(uri, values, null, null)
        return true
    }

    /** Opened over the lock screen by the full-screen adhan. */
    var overLockScreen = false
        private set

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        showOverLockScreen(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        showOverLockScreen(intent)
        super.onNewIntent(intent)
    }

    private fun showOverLockScreen(i: Intent?) {
        if (i?.getBooleanExtra(EXTRA_LOCK_SCREEN, false) != true) return
        overLockScreen = true
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        }
    }

    /** The adhan screen closed: back behind the lock screen. */
    /** [open]: the reader wants the app (asks to unlock); else back
     *  behind the lock screen. */
    fun leaveLockScreen(open: Boolean) {
        if (!overLockScreen) return
        overLockScreen = false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(false)
            setTurnScreenOn(false)
        }
        if (open && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val km = getSystemService(KEYGUARD_SERVICE) as android.app.KeyguardManager
            km.requestDismissKeyguard(this, null)
        } else if (!open) {
            moveTaskToBack(true)
        }
    }

    companion object {
        const val SAVE_REQUEST = 7301
        const val EXTRA_LOCK_SCREEN = "app.tibyan.ADHAN_LOCK_SCREEN"
    }
}
