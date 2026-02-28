package com.example.phone_adiction_application

import android.annotation.SuppressLint
import android.content.Context
import android.content.SharedPreferences
import android.graphics.PixelFormat
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.*
import android.widget.Button
import android.widget.EditText
import android.widget.TextView
import android.widget.Toast

@SuppressLint("InflateParams")
class AppLockWindow(private val context: Context) {
    
    private val mView: View
    var pinCode: String = ""
    var txtError: TextView? = null
    private var mParams: WindowManager.LayoutParams? = null
    private val mWindowManager: WindowManager
    private val layoutInflater: LayoutInflater
    
    private var pinEditText: EditText? = null
    private var submitButton: Button? = null

    init {
        mParams = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or 
            WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
            PixelFormat.TRANSLUCENT
        )
        
        layoutInflater = context.getSystemService(Context.LAYOUT_INFLATER_SERVICE) as LayoutInflater
        mView = layoutInflater.inflate(R.layout.lock_screen_layout, null)

        mParams!!.gravity = Gravity.CENTER
        
        mWindowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager

        pinEditText = mView.findViewById(R.id.pin_edit_text)
        submitButton = mView.findViewById(R.id.submit_button)
        txtError = mView.findViewById(R.id.error_text) as TextView

        submitButton?.setOnClickListener {
            pinCode = pinEditText?.text.toString()
            checkPin()
        }
    }

    fun open() {
        try {
            if (mView.windowToken == null) {
                if (mView.parent == null) {
                    mWindowManager.addView(mView, mParams)
                }
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    fun isOpen(): Boolean {
        return (mView.windowToken != null && mView.parent != null)
    }

    fun close() {
        try {
            Handler(Looper.getMainLooper()).postDelayed({
                if (mView.parent != null) {
                    (context.getSystemService(Context.WINDOW_SERVICE) as WindowManager).removeView(mView)
                    mView.invalidate()
                }
            }, 300)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun checkPin() {
        try {
            pinEditText?.setText("")
            val saveAppData: SharedPreferences = context.getSharedPreferences("app_lock_data", Context.MODE_PRIVATE)
            val savedPin: String = saveAppData.getString("pin_code", "") ?: ""
            
            if (pinCode == savedPin && savedPin.isNotEmpty()) {
                println("$pinCode---------------pincode correct")
                txtError?.visibility = View.INVISIBLE
                close()
            } else {
                txtError?.visibility = View.VISIBLE
                txtError?.text = "Incorrect PIN"
            }
        } catch (e: Exception) {
            println("$e---------------checkPin error")
        }
    }
}
