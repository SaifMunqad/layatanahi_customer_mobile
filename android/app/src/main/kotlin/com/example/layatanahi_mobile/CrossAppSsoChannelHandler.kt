package com.layatanahi.store

import android.content.Context
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import java.util.concurrent.Executors

internal class CrossAppSsoChannelHandler(
    private val context: Context,
) : MethodChannel.MethodCallHandler {

    private val executor = Executors.newCachedThreadPool()
    private val mainHandler = Handler(Looper.getMainLooper())

    companion object {
        const val CHANNEL_NAME = "com.layatanahi.sso/bridge"
        private const val CUSTOMER_AUTHORITY = "com.layatanahi.store.sso"
        private const val BUSINESS_AUTHORITY = "store.layatanahi.layatanahi_business.sso"

        fun register(context: Context, flutterEngine: FlutterEngine) {
            MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                CHANNEL_NAME,
            ).setMethodCallHandler(CrossAppSsoChannelHandler(context.applicationContext))
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "syncAccounts" -> handleSyncAccounts(call, result)
            "querySiblingAccounts" -> handleQuerySiblingAccounts(call, result)
            "requestSsoCode" -> handleRequestSsoCode(call, result)
            else -> result.notImplemented()
        }
    }

    private fun handleSyncAccounts(call: MethodCall, result: MethodChannel.Result) {
        val appKind = call.argument<String>("app_kind") ?: "customer"
        val baseUrl = call.argument<String>("base_url").orEmpty()
        val activeAccountId = call.argument<String>("active_account_id")
        val rawAccounts = call.argument<List<Map<String, Any?>>>("accounts") ?: emptyList()

        executor.execute {
            try {
                CrossAppSsoVault.saveAccounts(
                    context = context,
                    appKind = appKind,
                    baseUrl = baseUrl,
                    activeAccountId = activeAccountId,
                    accounts = rawAccounts,
                )
                mainHandler.post { result.success(null) }
            } catch (e: Exception) {
                mainHandler.post { result.error("SYNC_ERROR", e.localizedMessage, null) }
            }
        }
    }

    private fun handleQuerySiblingAccounts(call: MethodCall, result: MethodChannel.Result) {
        val siblingKind = call.argument<String>("sibling_app_kind") ?: "business"
        val authority = authorityFor(siblingKind)
        val uri = Uri.parse("content://$authority/accounts")

        executor.execute {
            val list = mutableListOf<Map<String, Any?>>()
            try {
                var accountsJson: String? = null
                try {
                    val bundle = context.contentResolver.call(uri, "list_accounts", null, null)
                    accountsJson = bundle?.getString("accounts_json")
                } catch (_: SecurityException) {
                    accountsJson = null
                } catch (_: Exception) {
                    accountsJson = null
                }

                if (accountsJson.isNullOrBlank()) {
                    context.contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                        if (cursor.moveToFirst()) {
                            val idx = cursor.getColumnIndex("accounts_json")
                            if (idx >= 0) {
                                accountsJson = cursor.getString(idx)
                            }
                        }
                    }
                }

                if (!accountsJson.isNullOrBlank()) {
                    val arr = JSONArray(accountsJson)
                    for (i in 0 until arr.length()) {
                        val obj = arr.optJSONObject(i) ?: continue
                        val map = mutableMapOf<String, Any?>(
                            "account_id" to obj.optString("account_id", ""),
                            "email" to obj.optString("email", ""),
                            "user_name" to obj.optString("user_name", ""),
                            "first_name" to obj.optString("first_name", ""),
                            "last_name" to obj.optString("last_name", ""),
                            "source_app" to obj.optString("source_app", siblingKind),
                            "is_active" to obj.optBoolean("is_active", false),
                        )
                        if (obj.has("user_id") && !obj.isNull("user_id")) {
                            map["user_id"] = obj.optLong("user_id")
                        }
                        if (obj.has("avatar_url") && !obj.isNull("avatar_url")) {
                            map["avatar_url"] = obj.optString("avatar_url")
                        }
                        list.add(map)
                    }
                }
            } catch (_: Exception) {
                // Sibling app not installed or signature mismatch; return empty cleanly
            }
            mainHandler.post { result.success(list) }
        }
    }

    private fun handleRequestSsoCode(call: MethodCall, result: MethodChannel.Result) {
        val siblingKind = call.argument<String>("sibling_app_kind") ?: "business"
        val targetPortal = call.argument<String>("target_portal") ?: "customer"
        val userId = call.argument<Number>("user_id")?.toLong()
        val email = call.argument<String>("email")
        val accountId = call.argument<String>("account_id")

        val authority = authorityFor(siblingKind)
        val uri = Uri.parse("content://$authority/sso")

        executor.execute {
            try {
                val extras = Bundle().apply {
                    putString("target_portal", targetPortal)
                    if (userId != null && userId > 0L) {
                        putLong("user_id", userId)
                    }
                    if (!email.isNullOrBlank()) {
                        putString("email", email)
                    }
                    if (!accountId.isNullOrBlank()) {
                        putString("account_id", accountId)
                    }
                }
                val response = context.contentResolver.call(uri, "issue_sso_code", null, extras)
                if (response == null) {
                    mainHandler.post { result.success(null) }
                    return@execute
                }
                val map = mutableMapOf<String, Any?>(
                    "sso_code" to response.getString("sso_code", ""),
                    "email" to response.getString("email", ""),
                    "base_url" to response.getString("base_url", ""),
                )
                if (response.containsKey("user_id")) {
                    map["user_id"] = response.getLong("user_id")
                }
                val error = response.getString("error")
                if (!error.isNullOrBlank()) {
                    map["error"] = error
                }
                mainHandler.post { result.success(map) }
            } catch (e: Exception) {
                mainHandler.post {
                    result.success(
                        mapOf("sso_code" to "", "error" to (e.localizedMessage ?: "SSO call failed")),
                    )
                }
            }
        }
    }

    private fun authorityFor(appKind: String): String =
        if (appKind == "business") BUSINESS_AUTHORITY else CUSTOMER_AUTHORITY
}
