package com.example.ksrcoconuts

import android.Manifest
import android.app.Activity
import android.app.KeyguardManager
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.CancellationSignal
import android.telecom.TelecomManager
import android.telephony.SmsManager
import android.telephony.SubscriptionManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val DIALER_CHANNEL = "com.ksrcoconuts.app/dialer"
        private const val SMS_CHANNEL = "com.ksrcoconuts.app/sms"
        private const val PERMISSIONS_CHANNEL = "com.ksrcoconuts.app/permissions"
        private const val BIOMETRIC_CHANNEL = "com.ksrcoconuts.app/biometric"
        private const val SHORTCUTS_CHANNEL = "com.ksrcoconuts.app/shortcuts"
        private const val REQ_CALL_PHONE = 4101
        private const val REQ_SEND_SMS = 4102
        private const val REQ_ALL_PERMISSIONS = 4103
        private const val REQ_DEVICE_CREDENTIAL = 4104
    }

    private var pendingCallPhone: String? = null
    private var pendingCallResult: MethodChannel.Result? = null

    private var pendingSmsPhone: String? = null
    private var pendingSmsMessage: String? = null
    private var pendingSmsResult: MethodChannel.Result? = null

    private var pendingAllPermsResult: MethodChannel.Result? = null
    private var pendingBiometricResult: MethodChannel.Result? = null
    private var shortcutsChannel: MethodChannel? = null
    private var initialShortcutAction: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        WindowCompat.setDecorFitsSystemWindows(window, false)
        super.onCreate(savedInstanceState)
        initialShortcutAction = intent?.action
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val action = intent.action
        if (!action.isNullOrEmpty() && action.startsWith("com.ksrcoconuts.app.SHORTCUT_")) {
            shortcutsChannel?.invokeMethod("onShortcut", action)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        shortcutsChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SHORTCUTS_CHANNEL)
        shortcutsChannel?.setMethodCallHandler { call, result ->
            if (call.method == "getInitialShortcut") {
                result.success(initialShortcutAction)
                initialShortcutAction = null
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DIALER_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "callDirect") {
                    val phone = call.argument<String>("phone")?.trim().orEmpty()
                    if (phone.isEmpty()) {
                        result.error("INVALID_ARGS", "Phone number is required", null)
                        return@setMethodCallHandler
                    }
                    handleDirectCall(phone, result)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SMS_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "sendSms") {
                    val phone = call.argument<String>("phone")?.trim().orEmpty()
                    val message = call.argument<String>("message")?.trim().orEmpty()
                    if (phone.isEmpty() || message.isEmpty()) {
                        result.error("INVALID_ARGS", "Phone and message are required", null)
                        return@setMethodCallHandler
                    }
                    handleDirectSms(phone, message, result)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PERMISSIONS_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "requestAllPermissions") {
                    handleRequestAllPermissions(result)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BIOMETRIC_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canAuthenticate" -> result.success(canAuthenticateDevice())
                    "authenticate" -> {
                        val title = call.argument<String>("title") ?: "Unlock KSR Coconuts"
                        val subtitle = call.argument<String>("subtitle")
                            ?: "Use fingerprint or screen lock to continue"
                        authenticateDevice(title, subtitle, result)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun handleDirectCall(phone: String, result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CALL_PHONE)
            == PackageManager.PERMISSION_GRANTED
        ) {
            placeNativeCall(phone, result)
        } else {
            pendingCallPhone = phone
            pendingCallResult = result
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.CALL_PHONE),
                REQ_CALL_PHONE
            )
        }
    }

    private fun placeNativeCall(phone: String, result: MethodChannel.Result) {
        try {
            val uri = Uri.parse("tel:$phone")
            val telecom = getSystemService(TELECOM_SERVICE) as? TelecomManager
            if (telecom != null &&
                ContextCompat.checkSelfPermission(this, Manifest.permission.CALL_PHONE)
                == PackageManager.PERMISSION_GRANTED
            ) {
                telecom.placeCall(uri, null)
                result.success(true)
                return
            }
            val intent = Intent(Intent.ACTION_CALL, uri)
            startActivity(intent)
            result.success(true)
        } catch (e: Exception) {
            result.error("CALL_FAILED", e.message, null)
        }
    }

    private fun handleDirectSms(phone: String, message: String, result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.SEND_SMS)
            == PackageManager.PERMISSION_GRANTED
        ) {
            sendNativeSms(phone, message, result)
        } else {
            pendingSmsPhone = phone
            pendingSmsMessage = message
            pendingSmsResult = result
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.SEND_SMS),
                REQ_SEND_SMS
            )
        }
    }

    private fun sendNativeSms(phone: String, message: String, result: MethodChannel.Result) {
        try {
            val smsManager: SmsManager = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val base = getSystemService(SmsManager::class.java)
                val subId = SubscriptionManager.getDefaultSmsSubscriptionId()
                if (subId != SubscriptionManager.INVALID_SUBSCRIPTION_ID) {
                    base.createForSubscriptionId(subId)
                } else {
                    base
                }
            } else {
                @Suppress("DEPRECATION")
                SmsManager.getDefault()
            }
            val parts = smsManager.divideMessage(message)
            if (parts.size > 1) {
                smsManager.sendMultipartTextMessage(phone, null, parts, null, null)
            } else {
                smsManager.sendTextMessage(phone, null, message, null, null)
            }
            result.success(true)
        } catch (e: Exception) {
            result.error("SMS_FAILED", e.message, null)
        }
    }

    private fun handleRequestAllPermissions(result: MethodChannel.Result) {
        val needed = mutableListOf(
            Manifest.permission.SEND_SMS,
            Manifest.permission.CALL_PHONE
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            needed.add(Manifest.permission.POST_NOTIFICATIONS)
        }
        val missing = needed.filter {
            ContextCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED
        }
        if (missing.isEmpty()) {
            result.success(true)
            return
        }
        pendingAllPermsResult = result
        ActivityCompat.requestPermissions(this, missing.toTypedArray(), REQ_ALL_PERMISSIONS)
    }

    private fun canAuthenticateDevice(): Boolean {
        val keyguard = getSystemService(KEYGUARD_SERVICE) as? KeyguardManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val bm = getSystemService(BiometricManager::class.java)
            if (bm != null) {
                val res = bm.canAuthenticate(
                    BiometricManager.Authenticators.BIOMETRIC_WEAK or
                        BiometricManager.Authenticators.DEVICE_CREDENTIAL
                )
                if (res == BiometricManager.BIOMETRIC_SUCCESS) return true
            }
        }
        return keyguard?.isDeviceSecure == true
    }

    private fun authenticateDevice(
        title: String,
        subtitle: String,
        result: MethodChannel.Result
    ) {
        if (!canAuthenticateDevice()) {
            result.success(false)
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                val prompt = BiometricPrompt.Builder(this)
                    .setTitle(title)
                    .setSubtitle(subtitle)
                    .setAllowedAuthenticators(
                        BiometricManager.Authenticators.BIOMETRIC_WEAK or
                            BiometricManager.Authenticators.DEVICE_CREDENTIAL
                    )
                    .build()
                prompt.authenticate(
                    CancellationSignal(),
                    mainExecutor,
                    object : BiometricPrompt.AuthenticationCallback() {
                        override fun onAuthenticationSucceeded(res: BiometricPrompt.AuthenticationResult?) {
                            result.success(true)
                        }

                        override fun onAuthenticationError(errorCode: Int, errString: CharSequence?) {
                            result.success(false)
                        }

                        override fun onAuthenticationFailed() {
                            // User can retry until prompt dismisses or errors
                        }
                    }
                )
                return
            } catch (_: Exception) {
                // Fall back to KeyguardManager below
            }
        } else if (Build.VERSION.SDK_INT == Build.VERSION_CODES.Q) {
            try {
                @Suppress("DEPRECATION")
                val prompt = BiometricPrompt.Builder(this)
                    .setTitle(title)
                    .setSubtitle(subtitle)
                    .setDeviceCredentialAllowed(true)
                    .build()
                prompt.authenticate(
                    CancellationSignal(),
                    mainExecutor,
                    object : BiometricPrompt.AuthenticationCallback() {
                        override fun onAuthenticationSucceeded(res: BiometricPrompt.AuthenticationResult?) {
                            result.success(true)
                        }

                        override fun onAuthenticationError(errorCode: Int, errString: CharSequence?) {
                            result.success(false)
                        }
                    }
                )
                return
            } catch (_: Exception) {
                // Fall back to KeyguardManager below
            }
        }

        val keyguard = getSystemService(KEYGUARD_SERVICE) as? KeyguardManager
        @Suppress("DEPRECATION")
        val intent = keyguard?.createConfirmDeviceCredentialIntent(title, subtitle)
        if (intent != null) {
            pendingBiometricResult = result
            @Suppress("DEPRECATION")
            startActivityForResult(intent, REQ_DEVICE_CREDENTIAL)
        } else {
            result.success(false)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_DEVICE_CREDENTIAL) {
            val res = pendingBiometricResult
            pendingBiometricResult = null
            res?.success(resultCode == Activity.RESULT_OK)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED

        if (requestCode == REQ_CALL_PHONE) {
            val phone = pendingCallPhone
            val res = pendingCallResult
            pendingCallPhone = null
            pendingCallResult = null
            if (res != null && phone != null) {
                if (granted) {
                    placeNativeCall(phone, res)
                } else {
                    res.success(false)
                }
            }
        } else if (requestCode == REQ_SEND_SMS) {
            val phone = pendingSmsPhone
            val msg = pendingSmsMessage
            val res = pendingSmsResult
            pendingSmsPhone = null
            pendingSmsMessage = null
            pendingSmsResult = null
            if (res != null && phone != null && msg != null) {
                if (granted) {
                    sendNativeSms(phone, msg, res)
                } else {
                    res.success(false)
                }
            }
        } else if (requestCode == REQ_ALL_PERMISSIONS) {
            val res = pendingAllPermsResult
            pendingAllPermsResult = null
            val allGranted = grantResults.isNotEmpty() &&
                grantResults.all { it == PackageManager.PERMISSION_GRANTED }
            res?.success(allGranted)
        }
    }
}
