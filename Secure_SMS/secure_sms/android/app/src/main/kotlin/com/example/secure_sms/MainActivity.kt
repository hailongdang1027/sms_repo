package com.example.secure_sms

import android.content.Intent
import android.os.Build
import android.provider.Telephony
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel
import android.telephony.SmsManager

class MainActivity : FlutterActivity() {
    private val CHANNEL = "sms_channel"
    private val CHANNEL0 = "sms_default_channel"
    private val CHANNEL1 = "sms_events"

    private var pendingResult: MethodChannel.Result? = null

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == 1001) {
            pendingResult?.success(resultCode == RESULT_OK)
            pendingResult = null
        }
    }


    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // MethodChannel cho Default SMS App
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL0
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isDefaultSmsApp" -> {
                    val defaultPkg = Telephony.Sms.getDefaultSmsPackage(this)
                    result.success(defaultPkg == packageName)
                }

                "setDefaultSmsApp" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.KITKAT) {
                        val intent = Intent(Telephony.Sms.Intents.ACTION_CHANGE_DEFAULT)
                        intent.putExtra(Telephony.Sms.Intents.EXTRA_PACKAGE_NAME, packageName)
                        startActivityForResult(intent, 1001)
                        pendingResult = result  // Lưu lại để trả lời sau
                    } else {
                        result.success(true)
                    }
                }

                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "sendSms" -> {
                        val number = call.argument<String>("number")!!
                        val message = call.argument<String>("message")!!
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                            // Android < 10 gửi ngầm
                            try {
                                SmsManager.getDefault()
                                    .sendTextMessage(number, null, message, null, null)
                                result.success(true)
                            } catch (e: Exception) {
                                result.error("SEND_FAILED", e.message, null)
                            }
                        } else {
                            // Android >= 10 mở app SMS
                            try {
                                val intent = Intent(Intent.ACTION_SENDTO).apply {
                                    data = android.net.Uri.parse("smsto:$number")
                                    putExtra("sms_body", message)
                                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                                }
                                startActivity(intent)
                                result.success(true)
                            } catch (e: Exception) {
                                result.error("SEND_FAILED", e.message, null)
                            }
                        }
                    }

                    else -> result.notImplemented()
                }
            }

        // EventChannel cho SMS realtime
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL1).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    SmsReceiver.smsEvents = events
                }

                override fun onCancel(arguments: Any?) {
                    SmsReceiver.smsEvents = null
                }
            }
        )
    }
}
