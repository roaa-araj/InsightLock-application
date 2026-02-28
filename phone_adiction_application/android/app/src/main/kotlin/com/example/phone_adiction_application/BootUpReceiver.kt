package com.example.phone_adiction_application

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences

class BootUpReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val saveAppData: SharedPreferences = context.getSharedPreferences("app_lock_data", Context.MODE_PRIVATE)
        if (saveAppData.getString("is_service_enabled", "0") == "1") {
            context.startService(Intent(context, AppLockForegroundService::class.java))
        }
    }
}
