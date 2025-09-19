package com.example.secure_sms

import android.content.BroadcastReceiver
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.database.Cursor
import android.net.Uri
import android.os.Bundle
import android.provider.ContactsContract
import android.telephony.SmsMessage
import io.flutter.plugin.common.EventChannel

class SmsReceiver : BroadcastReceiver() {

    companion object {
        var smsEvents: EventChannel.EventSink? = null
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action.equals("android.provider.Telephony.SMS_RECEIVED")) {
            handleIncomingSms(context, intent)
        }
        // Luôn gửi SMS đã gửi đi (sent) mới nhất
//        val sentList = getSentSms(context)
//        for (sms in sentList) {
//            smsEvents?.success(sms)
//        }
        // Chỉ lấy SMS gửi mới nhất, không query hết
        Thread {
            val sent = getSentSms(context)
            sent?.let { smsEvents?.success(it) }
        }.start()
    }

    private fun handleIncomingSms(context: Context, intent: Intent) {
        val bundle: Bundle? = intent.extras
        try {
            if (bundle != null) {
                val pdus = bundle.get("pdus") as Array<*>
                for (pdu in pdus) {
                    val format = bundle.getString("format")
                    val sms = SmsMessage.createFromPdu(pdu as ByteArray, format)
                    val senderNumber = sms.displayOriginatingAddress
                    val body = sms.messageBody
                    val time = sms.timestampMillis
//                    val id = sms.indexOnIcc  // hoặc dùng khác để track unique
//
//                    if (id <= lastReceivedSmsId) continue // tránh duplicate
//                    lastReceivedSmsId = id.toLong()

                    val contactName = getContactName(context, senderNumber)

                    val data = mapOf(
                        "sender" to (contactName ?: senderNumber),
                        "number" to senderNumber,
                        "body" to body,
                        "time" to time,
                        "type" to "in"  // incoming
                    )
                    smsEvents?.success(data)
                }
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    // Lấy tất cả SMS đã gửi đi mới nhất
    private fun getSentSms(context: Context): List<Map<String, Any>> {
        try {
            // Kiểm tra quyền READ_SMS
            if (context.checkSelfPermission(android.Manifest.permission.READ_SMS) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
                return emptyList() // Không có quyền, trả về danh sách rỗng
            }
            val sentSms = mutableListOf<Map<String, Any>>()
            val resolver: ContentResolver = context.contentResolver
            val uri = Uri.parse("content://sms/sent")

            val cursor: Cursor? = resolver.query(
                uri,
                arrayOf("_id", "address", "body", "date", "type"),
                null, null, "date ASC"
            )

            cursor?.use {
                while (it.moveToFirst()) {
//                val id = it.getLong(it.getColumnIndexOrThrow("_id"))
//                if (id <= lastSentSmsId) continue // tránh duplicate
//                lastSentSmsId = id

                    val number = it.getString(it.getColumnIndexOrThrow("address"))
                    val body = it.getString(it.getColumnIndexOrThrow("body"))
                    val time = it.getLong(it.getColumnIndexOrThrow("date"))

                    val contactName = getContactName(context, number)

                    sentSms.add(
                        mapOf(
                            "sender" to (contactName ?: number),
                            "number" to number,
                            "body" to body,
                            "time" to time,
                            "type" to "out"  // outgoing
                        )
                    )
                }
            }
            return sentSms

        } catch (e: Exception) {
            e.printStackTrace()
            return emptyList() // Lỗi khi kiểm tra quyền, trả về danh sách rỗng
        }


    }

    private fun getContactName(context: Context, phoneNumber: String?): String? {
        if (phoneNumber == null) return null

        val resolver: ContentResolver = context.contentResolver
        val uri: Uri = Uri.withAppendedPath(
            ContactsContract.PhoneLookup.CONTENT_FILTER_URI,
            Uri.encode(phoneNumber)
        )

        var contactName: String? = null
        val cursor: Cursor? = resolver.query(
            uri,
            arrayOf(ContactsContract.PhoneLookup.DISPLAY_NAME),
            null, null, null
        )

        cursor?.use {
            if (it.moveToFirst()) {
                contactName =
                    it.getString(it.getColumnIndexOrThrow(ContactsContract.PhoneLookup.DISPLAY_NAME))
            }
        }
        return contactName
    }
}
