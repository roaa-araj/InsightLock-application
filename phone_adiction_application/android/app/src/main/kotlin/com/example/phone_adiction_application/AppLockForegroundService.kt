package com.example.phone_adiction_application

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.*
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.View
import androidx.core.app.NotificationCompat
import java.util.*

class AppLockForegroundService : Service() {
    
    override fun onBind(intent: Intent): IBinder? {
        throw UnsupportedOperationException("")
    }

    var timer: Timer = Timer()
    var isTimerStarted = false
    var timerReload: Long = 500 // Check every 500ms
    var currentAppActivityList = arrayListOf<String>()
    private var mHomeWatcher = HomeWatcher(this)
    private lateinit var window: AppLockWindow

    override fun onCreate() {
        super.onCreate()
        val channelId = "AppLock-Monitor"
        val channel = NotificationChannel(
            channelId,
            "App Lock Monitoring",
            NotificationManager.IMPORTANCE_LOW
        )
        (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).createNotificationChannel(
            channel
        )

        val notification = NotificationCompat.Builder(this, channelId)
            .setContentTitle("App Lock Active")
            .setContentText("Monitoring blocked apps")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .build()
        
        startForeground(1, notification)
        startMonitoring()
    }

    override fun onStartCommand(intent: Intent, flags: Int, startId: Int): Int {
        return super.onStartCommand(intent, flags, startId)
    }

    private fun startMonitoring() {
        window = AppLockWindow(this)
        
        mHomeWatcher.setOnHomePressedListener(object : HomeWatcher.OnHomePressedListener {
            override fun onHomePressed() {
                println("onHomePressed")
                currentAppActivityList.clear()
                if (window.isOpen()) {
                    window.close()
                }
            }

            override fun onHomeLongPressed() {
                println("onHomeLongPressed")
                currentAppActivityList.clear()
                if (window.isOpen()) {
                    window.close()
                }
            }
        })
        mHomeWatcher.startWatch()
        timerRun(window)
    }

    override fun onDestroy() {
        timer.cancel()
        mHomeWatcher.stopWatch()
        super.onDestroy()
    }

    private fun timerRun(window: AppLockWindow) {
        timer.scheduleAtFixedRate(object : TimerTask() {
            override fun run() {
                isTimerStarted = true
                checkForegroundApp(window)
            }
        }, 0, timerReload)
    }

    fun checkForegroundApp(window: AppLockWindow) {
        val saveAppData: SharedPreferences = applicationContext.getSharedPreferences("app_lock_data", Context.MODE_PRIVATE)
        val lockedAppList: List<*> = saveAppData.getString("blocked_apps", "")!!
            .replace("[", "")
            .replace("]", "")
            .split(",")
            .map { it.trim() }

        val mUsageStatsManager = getSystemService(USAGE_STATS_SERVICE) as UsageStatsManager
        val time = System.currentTimeMillis()

        val usageEvents = mUsageStatsManager.queryEvents(time - timerReload, time)
        val event = UsageEvents.Event()

        run breaking@{
            while (usageEvents.hasNextEvent()) {
                usageEvents.getNextEvent(event)
                for (element in lockedAppList) {
                    if (event.packageName.toString().trim() == element.toString().trim()) {
                        println("${event.className} $element ${event.eventType}-----------Event Type")
                        
                        if (event.eventType == UsageEvents.Event.ACTIVITY_RESUMED && currentAppActivityList.isEmpty()) {
                            currentAppActivityList.add(event.className)
                            println("$currentAppActivityList-----List--added")
                            window.txtError!!.visibility = View.INVISIBLE
                            Handler(Looper.getMainLooper()).post {
                                window.open()
                            }
                            return@breaking
                        } else if (event.eventType == UsageEvents.Event.ACTIVITY_RESUMED) {
                            if (!currentAppActivityList.contains(event.className)) {
                                currentAppActivityList.add(event.className)
                                println("$currentAppActivityList-----List--added")
                            }
                        } else if (event.eventType == UsageEvents.Event.ACTIVITY_STOPPED) {
                            if (currentAppActivityList.contains(event.className)) {
                                currentAppActivityList.remove(event.className)
                                println("$currentAppActivityList-----List--remained")
                            }
                        }
                    }
                }
            }
        }
    }
}
