//package com.example.phone_adiction_application
//
//import android.app.usage.UsageEvents
//import android.app.usage.UsageStatsManager
//import android.content.Context
//import androidx.annotation.NonNull
//import io.flutter.embedding.engine.plugins.FlutterPlugin
//import io.flutter.plugin.common.MethodCall
//import io.flutter.plugin.common.MethodChannel
//import io.flutter.plugin.common.MethodChannel.MethodCallHandler
//import io.flutter.plugin.common.MethodChannel.Result
//
//
//class ForegroundDetectorPlugin: FlutterPlugin, MethodCallHandler {
//
//    private lateinit var channel: MethodChannel
//    private lateinit var context: Context
//
//    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
//        context = flutterPluginBinding.applicationContext
//        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "com.example.phone_adiction_application/foreground_detector")
//        channel.setMethodCallHandler(this)
//    }
//
//    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
//        if (call.method == "getForegroundApp") {
//            val pkg = getForegroundPackageName()
//            if (pkg != null) {
//                result.success(pkg)
//            } else {
//                result.error("UNAVAILABLE", "Cannot detect foreground app", null)
//            }
//        } else {
//            result.notImplemented()
//        }
//    }
//
//    private fun getForegroundPackageName(): String? {
//        val usageStatsManager = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
//        val endTime = System.currentTimeMillis()
//        val startTime = endTime - 1000 * 30 // last 30 seconds
//
//        val events = usageStatsManager.queryEvents(startTime, endTime)
//        val event = UsageEvents.Event()
//        var lastPackage: String? = null
//        var lastForegroundTime = 0L
//
//        while (events.hasNextEvent()) {
//            events.getNextEvent(event)
//            if (event.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND ||
//                event.eventType == UsageEvents.Event.ACTIVITY_RESUMED) {
//                if (event.timeStamp > lastForegroundTime) {
//                    lastForegroundTime = event.timeStamp
//                    lastPackage = event.packageName
//                }
//            }
//        }
//        return lastPackage
//    }
//
//    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
//        channel.setMethodCallHandler(null)
//    }
//}
