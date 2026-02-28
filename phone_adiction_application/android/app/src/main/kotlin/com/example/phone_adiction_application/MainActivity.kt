package com.example.phone_adiction_application

import android.annotation.SuppressLint
import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.os.Bundle
import android.provider.Settings
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.annotation.NonNull

class MainActivity: FlutterActivity() {
    
    private val CHANNEL = "com.example.phone_adiction_application/app_lock"
    private var saveAppData: SharedPreferences? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        saveAppData = applicationContext.getSharedPreferences("app_lock_data", Context.MODE_PRIVATE)
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "blockApps" -> {
                    val args = call.arguments as? HashMap<*, *>
                    if (args != null) {
                        val success = blockApps(args)
                        result.success(success)
                    } else {
                        result.error("INVALID_ARGS", "Arguments are null", null)
                    }
                }
                "unblockApps" -> {
                    val success = unblockApps()
                    result.success(success)
                }
                "setPin" -> {
                    val pin = call.arguments as? String
                    if (pin != null) {
                        setPin(pin)
                        result.success(true)
                    } else {
                        result.error("INVALID_PIN", "PIN is null", null)
                    }
                }
                "checkOverlayPermission" -> {
                    result.success(Settings.canDrawOverlays(this))
                }
                "requestOverlayPermission" -> {
                    val hasPermission = requestOverlayPermission()
                    result.success(hasPermission)
                }
                "checkUsageStatsPermission" -> {
                    result.success(isAccessGranted())
                }
                "requestUsageStatsPermission" -> {
                    if (!isAccessGranted()) {
                        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                        startActivity(intent)
                    }
                    result.success(true)
                }
                "stopLockingService" -> {
                    stopLockingService()
                    result.success(true)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    @SuppressLint("CommitPrefEdits")
    private fun blockApps(args: HashMap<*, *>): Boolean {
        try {
            val appList = args["app_list"] as? ArrayList<String> ?: return false
            val pin = args["pin"] as? String ?: ""

            // Save blocked apps list
            val packageData = appList.joinToString(",")
            val editor: SharedPreferences.Editor = saveAppData!!.edit()
            editor.putString("blocked_apps", packageData)
            editor.putString("pin_code", pin)
            editor.apply()

            // Start foreground service
            startLockingService()
            
            return true
        } catch (e: Exception) {
            e.printStackTrace()
            return false
        }
    }

    private fun unblockApps(): Boolean {
        try {
            val editor: SharedPreferences.Editor = saveAppData!!.edit()
            editor.remove("blocked_apps")
            editor.apply()
            
            return true
        } catch (e: Exception) {
            e.printStackTrace()
            return false
        }
    }

    private fun setPin(pin: String) {
        val editor: SharedPreferences.Editor = saveAppData!!.edit()
        editor.putString("pin_code", pin)
        editor.apply()
    }

    private fun setServiceEnabled(enabled: Boolean) {
        val editor: SharedPreferences.Editor = saveAppData!!.edit()
        editor.putString("is_service_enabled", if (enabled) "1" else "0")
        editor.apply()
    }

    private fun startLockingService() {
        if (Settings.canDrawOverlays(this)) {
            setServiceEnabled(true)
            ContextCompat.startForegroundService(this, Intent(this, AppLockForegroundService::class.java))
        }
    }

    private fun stopLockingService() {
        setServiceEnabled(false)
        stopService(Intent(this, AppLockForegroundService::class.java))
    }

    private fun requestOverlayPermission(): Boolean {
        if (!Settings.canDrawOverlays(this)) {
            val intent = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION)
            startActivity(intent)
        }
        return Settings.canDrawOverlays(this)
    }

    private fun isAccessGranted(): Boolean {
        return try {
            val packageManager = packageManager
            val applicationInfo = packageManager.getApplicationInfo(packageName, 0)
            val appOpsManager: AppOpsManager = getSystemService(APP_OPS_SERVICE) as AppOpsManager
            val mode = appOpsManager.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                applicationInfo.uid,
                applicationInfo.packageName
            )
            mode == AppOpsManager.MODE_ALLOWED
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }
    }
}
