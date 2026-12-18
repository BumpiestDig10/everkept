package com.healthjournal.app

import android.app.ActivityManager
import android.app.KeyguardManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.storage.StorageManager
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.security.keystore.UserNotAuthenticatedException
import android.util.Log
import android.view.WindowManager
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import kotlin.concurrent.thread

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Secure by default, from the very first frame and on the lock screen.
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE,
        )
        super.onCreate(savedInstanceState)
        // Tapjacking protection: ignore touches while another window covers the app.
        window.decorView.filterTouchesWhenObscured = true
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SECURE_WINDOW_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "enable" -> {
                    window.setFlags(
                        WindowManager.LayoutParams.FLAG_SECURE,
                        WindowManager.LayoutParams.FLAG_SECURE,
                    )
                    result.success(null)
                }
                "disable" -> {
                    window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        // The Android version (owner, Q-89; 07_PERMISSIONS.md section 5 rule 5).
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            DEVICE_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "sdkInt" -> result.success(Build.VERSION.SDK_INT)
                else -> result.notImplemented()
            }
        }

        // Erase fallback (owner, Q-24): the same as Android Settings -> Storage ->
        // Clear storage. Needs no key; Android closes the app afterwards.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            APP_DATA_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "clearAll" -> {
                    val manager = getSystemService(ActivityManager::class.java)
                    result.success(manager?.clearApplicationUserData() ?: false)
                }
                else -> result.notImplemented()
            }
        }

        // Silent fingerprint check (owner, Q-26; 04_ARCHITECTURE.md section 10).
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            BIO_PROBE_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "check" -> {
                    val main = Handler(Looper.getMainLooper())
                    thread {
                        val answer = try {
                            bioProbe()
                        } catch (t: Throwable) {
                            "unknown"
                        }
                        main.post { result.success(answer) }
                    }
                }
                else -> result.notImplemented()
            }
        }

        // Free space for backups (owner, Q-66; 04_ARCHITECTURE.md section 10).
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            STORAGE_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "allocatableBytes" -> {
                    val path = call.argument<String>("path")
                    val main = Handler(Looper.getMainLooper())
                    // The system may take a while, so not on the main thread.
                    thread {
                        try {
                            val bytes = allocatableBytes(File(path!!))
                            main.post { result.success(bytes) }
                        } catch (t: Throwable) {
                            main.post {
                                result.error("unknown", t.javaClass.simpleName, null)
                            }
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }

        // Opens one temp PDF in the phone's own viewer (owner, Q-63;
        // 04_ARCHITECTURE.md section 10, 06_SECURITY.md section 7).
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            OPEN_PDF_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "open" -> {
                    try {
                        val path = call.argument<String>("path")!!
                        result.success(openPdf(File(path)))
                    } catch (t: Throwable) {
                        result.error("unknown", t.javaClass.simpleName, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    /**
     * Starts a PDF viewer for [file] with a read-only grant for that one file,
     * through a FileProvider content URI that covers only the folder hj_tmp
     * (hj_file_paths.xml). Returns "opened", or "noApp" when no app can open
     * PDFs.
     */
    private fun openPdf(file: File): String {
        val uri = FileProvider.getUriForFile(this, "$packageName.hj_files", file)
        val intent = Intent(Intent.ACTION_VIEW)
            .setDataAndType(uri, "application/pdf")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        return try {
            startActivity(intent)
            "opened"
        } catch (e: ActivityNotFoundException) {
            "noApp"
        }
    }

    /** The bytes the app may still use on the storage that holds [folder]. */
    private fun allocatableBytes(folder: File): Long =
        try {
            val manager = getSystemService(StorageManager::class.java)!!
            manager.getAllocatableBytes(manager.getUuidForPath(folder))
        } catch (e: IOException) {
            folder.usableSpace
        }

    /**
     * Makes a throwaway key like the one flutter_secure_storage 11.2.0 makes for
     * its biometric store, tries to prepare it (no prompt, no data) and deletes
     * it. Returns "ok", "refused" or "unknown".
     */
    private fun bioProbe(): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return "unknown"
        val keyguard = getSystemService(KeyguardManager::class.java)
        if (keyguard == null || !keyguard.isDeviceSecure) return "unknown"
        var keyStore: KeyStore? = null
        return try {
            val store = KeyStore.getInstance("AndroidKeyStore")
            store.load(null)
            keyStore = store
            deleteProbeKey(store)
            val key = createProbeKey()
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.ENCRYPT_MODE, key)
            "ok"
        } catch (e: UserNotAuthenticatedException) {
            "refused"
        } catch (e: Throwable) {
            Log.w("BioProbe", e.javaClass.simpleName)
            "unknown"
        } finally {
            keyStore?.let { deleteProbeKey(it) }
        }
    }

    private fun createProbeKey(): java.security.Key {
        val strongBox = packageManager.hasSystemFeature(
            PackageManager.FEATURE_STRONGBOX_KEYSTORE,
        )
        fun generate(withStrongBox: Boolean): java.security.Key {
            val builder = KeyGenParameterSpec.Builder(
                PROBE_ALIAS,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .setUserAuthenticationRequired(true)
                .setUserAuthenticationParameters(
                    0,
                    KeyProperties.AUTH_BIOMETRIC_STRONG,
                )
                .setInvalidatedByBiometricEnrollment(true)
                .setUnlockedDeviceRequired(true)
            if (withStrongBox) builder.setIsStrongBoxBacked(true)
            val generator = KeyGenerator.getInstance(
                KeyProperties.KEY_ALGORITHM_AES,
                "AndroidKeyStore",
            )
            generator.init(builder.build())
            return generator.generateKey()
        }
        if (!strongBox) return generate(false)
        return try {
            generate(true)
        } catch (e: Exception) {
            // The plugin also tries once more without StrongBox.
            generate(false)
        }
    }

    private fun deleteProbeKey(store: KeyStore) {
        try {
            if (store.containsAlias(PROBE_ALIAS)) store.deleteEntry(PROBE_ALIAS)
        } catch (e: Throwable) {
            // Ignored on purpose: the next check deletes it again.
        }
    }

    private companion object {
        const val SECURE_WINDOW_CHANNEL = "com.healthjournal.app/secure_window"
        const val APP_DATA_CHANNEL = "com.healthjournal.app/app_data"
        const val BIO_PROBE_CHANNEL = "com.healthjournal.app/bio_probe"
        const val STORAGE_CHANNEL = "com.healthjournal.app/storage"
        const val DEVICE_CHANNEL = "com.healthjournal.app/device"
        const val OPEN_PDF_CHANNEL = "com.healthjournal.app/open_pdf"
        const val PROBE_ALIAS = "hj_bio_probe"
    }
}
