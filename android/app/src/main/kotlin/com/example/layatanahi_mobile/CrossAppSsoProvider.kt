package com.layatanahi.store

import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.MatrixCursor
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import org.json.JSONArray
import org.json.JSONObject
import java.io.BufferedReader
import java.io.InputStreamReader
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL
import java.nio.charset.StandardCharsets
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

internal object CrossAppSsoVault {
    private const val PREFS_NAME = "layatanahi_cross_app_sso_vault"
    private const val KEY_APP_KIND = "app_kind"
    private const val KEY_BASE_URL = "base_url"
    private const val KEY_ACTIVE_ID = "active_account_id"
    private const val KEY_ACCOUNTS_ENC = "accounts_payload_enc"
    private const val KEY_ACCOUNTS_LEGACY_PLAIN = "accounts_payload_plain"
    private const val KEYSTORE_ALIAS = "layatanahi_sso_vault_aes_key"
    private const val GCM_TAG_BITS = 128

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    @Synchronized
    fun saveAccounts(
        context: Context,
        appKind: String,
        baseUrl: String,
        activeAccountId: String?,
        accounts: List<Map<String, Any?>>,
    ) {
        val jsonArray = JSONArray()
        for (acc in accounts) {
            val token = (acc["token"] as? String)?.trim().orEmpty()
            if (token.isEmpty()) continue
            val obj = JSONObject()
            obj.put("account_id", acc["account_id"]?.toString().orEmpty())
            val userId = (acc["user_id"] as? Number)?.toLong()
            if (userId != null && userId > 0L) {
                obj.put("user_id", userId)
            }
            obj.put("email", acc["email"]?.toString().orEmpty())
            obj.put("user_name", acc["user_name"]?.toString().orEmpty())
            obj.put("first_name", acc["first_name"]?.toString().orEmpty())
            obj.put("last_name", acc["last_name"]?.toString().orEmpty())
            val avatar = acc["avatar_url"]?.toString()
            if (!avatar.isNullOrBlank()) {
                obj.put("avatar_url", avatar)
            }
            obj.put("token", token)
            obj.put("is_active", acc["is_active"] == true)
            jsonArray.put(obj)
        }

        val rawJson = jsonArray.toString()
        val editor = prefs(context).edit()
            .putString(KEY_APP_KIND, appKind)
            .putString(KEY_BASE_URL, baseUrl.trim().trimEnd('/'))
            .putString(KEY_ACTIVE_ID, activeAccountId)

        val encrypted = encryptIfSupported(rawJson)
        if (encrypted != null) {
            editor.putString(KEY_ACCOUNTS_ENC, encrypted)
        } else {
            editor.remove(KEY_ACCOUNTS_ENC)
        }
        editor.remove(KEY_ACCOUNTS_LEGACY_PLAIN)
        editor.apply()
    }

    fun getAppKind(context: Context): String =
        prefs(context).getString(KEY_APP_KIND, "customer") ?: "customer"

    fun getBaseUrl(context: Context): String =
        prefs(context).getString(KEY_BASE_URL, "")?.trim().orEmpty()

    @Synchronized
    fun readPublicSummariesJson(context: Context): String {
        val p = prefs(context)
        val appKind = p.getString(KEY_APP_KIND, "customer") ?: "customer"
        val activeId = p.getString(KEY_ACTIVE_ID, null)
        val fullAccounts = readRawAccountsArray(context)
        val summaries = JSONArray()
        for (i in 0 until fullAccounts.length()) {
            val src = fullAccounts.optJSONObject(i) ?: continue
            val summary = JSONObject()
            val accountId = src.optString("account_id", "")
            summary.put("account_id", accountId)
            if (src.has("user_id") && !src.isNull("user_id")) {
                summary.put("user_id", src.optLong("user_id"))
            }
            summary.put("email", src.optString("email", ""))
            summary.put("user_name", src.optString("user_name", ""))
            summary.put("first_name", src.optString("first_name", ""))
            summary.put("last_name", src.optString("last_name", ""))
            if (src.has("avatar_url") && !src.isNull("avatar_url")) {
                summary.put("avatar_url", src.optString("avatar_url"))
            }
            summary.put("source_app", appKind)
            summary.put(
                "is_active",
                src.optBoolean("is_active", false) || (!activeId.isNullOrBlank() && accountId == activeId),
            )
            summaries.put(summary)
        }
        return summaries.toString()
    }

    @Synchronized
    fun findMatchingAccount(
        context: Context,
        accountId: String?,
        userId: Long?,
        email: String?,
    ): JSONObject? {
        val accounts = readRawAccountsArray(context)
        val cleanAccountId = accountId?.trim().orEmpty()
        val cleanEmail = email?.trim()?.lowercase().orEmpty()

        for (i in 0 until accounts.length()) {
            val acc = accounts.optJSONObject(i) ?: continue
            if (cleanAccountId.isNotEmpty() && acc.optString("account_id", "") == cleanAccountId) {
                return acc
            }
            if (userId != null && userId > 0L && acc.optLong("user_id", -1L) == userId) {
                return acc
            }
            if (cleanEmail.isNotEmpty() && acc.optString("email", "").trim().lowercase() == cleanEmail) {
                return acc
            }
        }
        return null
    }

    private fun readRawAccountsArray(context: Context): JSONArray {
        val p = prefs(context)
        if (p.contains(KEY_ACCOUNTS_LEGACY_PLAIN)) {
            p.edit().remove(KEY_ACCOUNTS_LEGACY_PLAIN).apply()
        }
        val enc = p.getString(KEY_ACCOUNTS_ENC, null)
        val rawJson = if (!enc.isNullOrBlank()) {
            decryptIfSupported(enc)
        } else {
            null
        }
        if (rawJson.isNullOrBlank()) return JSONArray()
        return try {
            JSONArray(rawJson)
        } catch (_: Exception) {
            JSONArray()
        }
    }

    private fun encryptIfSupported(plainText: String): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return null
        return try {
            val key = getOrCreateSecretKey() ?: return null
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.ENCRYPT_MODE, key)
            val iv = cipher.iv
            val ciphertext = cipher.doFinal(plainText.toByteArray(StandardCharsets.UTF_8))
            val ivB64 = Base64.encodeToString(iv, Base64.NO_WRAP)
            val dataB64 = Base64.encodeToString(ciphertext, Base64.NO_WRAP)
            "$ivB64:$dataB64"
        } catch (_: Exception) {
            null
        }
    }

    private fun decryptIfSupported(encoded: String): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return null
        return try {
            val parts = encoded.split(":", limit = 2)
            if (parts.size != 2) return null
            val iv = Base64.decode(parts[0], Base64.NO_WRAP)
            val ciphertext = Base64.decode(parts[1], Base64.NO_WRAP)
            val key = getOrCreateSecretKey() ?: return null
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(GCM_TAG_BITS, iv))
            val plain = cipher.doFinal(ciphertext)
            String(plain, StandardCharsets.UTF_8)
        } catch (_: Exception) {
            null
        }
    }

    private fun getOrCreateSecretKey(): SecretKey? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return null
        val keyStore = KeyStore.getInstance("AndroidKeyStore")
        keyStore.load(null)
        val existing = keyStore.getKey(KEYSTORE_ALIAS, null) as? SecretKey
        if (existing != null) return existing

        val generator = KeyGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_AES,
            "AndroidKeyStore",
        )
        val spec = KeyGenParameterSpec.Builder(
            KEYSTORE_ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .build()
        generator.init(spec)
        return generator.generateKey()
    }
}

class CrossAppSsoProvider : ContentProvider() {
    override fun onCreate(): Boolean = true

    override fun query(
        uri: Uri,
        projection: Array<out String>?,
        selection: String?,
        selectionArgs: Array<out String>?,
        sortOrder: String?,
    ): Cursor? {
        val ctx = context ?: return null
        val cursor = MatrixCursor(arrayOf("accounts_json"))
        cursor.addRow(arrayOf(CrossAppSsoVault.readPublicSummariesJson(ctx)))
        return cursor
    }

    override fun call(method: String, arg: String?, extras: Bundle?): Bundle? {
        val ctx = context ?: return null
        return when (method) {
            "list_accounts" -> Bundle().apply {
                putString("accounts_json", CrossAppSsoVault.readPublicSummariesJson(ctx))
            }
            "issue_sso_code" -> handleIssueSsoCode(ctx, extras)
            else -> null
        }
    }

    private fun handleIssueSsoCode(ctx: Context, extras: Bundle?): Bundle {
        val result = Bundle()
        val accountId = extras?.getString("account_id")
        val userId = if (extras?.containsKey("user_id") == true) {
            extras.getLong("user_id", -1L).takeIf { it > 0L }
        } else {
            null
        }
        val email = extras?.getString("email")
        val targetPortal = extras?.getString("target_portal")?.takeIf { it.isNotBlank() } ?: "business"

        val account = CrossAppSsoVault.findMatchingAccount(ctx, accountId, userId, email)
        if (account == null) {
            result.putString("error", "Matching signed-in account not found in sibling app.")
            return result
        }

        val token = account.optString("token", "").trim()
        val baseUrl = CrossAppSsoVault.getBaseUrl(ctx).trim().trimEnd('/')
        if (token.isEmpty() || baseUrl.isEmpty()) {
            result.putString("error", "Sibling app session token or base URL is missing.")
            return result
        }

        val appKind = CrossAppSsoVault.getAppKind(ctx)
        val path = if (appKind == "business") {
            if (baseUrl.endsWith("/api")) "/v1/business/auth/sso-code" else "/api/v1/business/auth/sso-code"
        } else {
            if (baseUrl.endsWith("/api")) "/v1/auth/sso-code" else "/api/v1/auth/sso-code"
        }
        val endpointUrl = "$baseUrl$path"

        return try {
            val conn = (URL(endpointUrl).openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 5000
                readTimeout = 6000
                doOutput = true
                setRequestProperty("Accept", "application/json")
                setRequestProperty("Content-Type", "application/json")
                setRequestProperty("Authorization", "Bearer $token")
            }
            val bodyJson = JSONObject().put("target_portal", targetPortal).toString()
            OutputStreamWriter(conn.outputStream, StandardCharsets.UTF_8).use { writer ->
                writer.write(bodyJson)
                writer.flush()
            }

            val statusCode = conn.responseCode
            val stream = if (statusCode in 200..299) conn.inputStream else conn.errorStream
            val responseText = if (stream != null) {
                BufferedReader(InputStreamReader(stream, StandardCharsets.UTF_8)).use { it.readText() }
            } else {
                ""
            }
            conn.disconnect()

            val parsed = if (responseText.isNotBlank()) JSONObject(responseText) else JSONObject()
            val data = parsed.optJSONObject("data") ?: parsed
            val ssoCode = data.optString("sso_code", "").trim()

            if (statusCode in 200..299 && ssoCode.isNotEmpty()) {
                result.putString("sso_code", ssoCode)
                if (account.has("user_id") && !account.isNull("user_id")) {
                    result.putLong("user_id", account.optLong("user_id"))
                }
                result.putString("email", account.optString("email", ""))
                result.putString("base_url", baseUrl)
            } else {
                val msg = parsed.optString("message", "").ifBlank {
                    "HTTP $statusCode while issuing SSO code."
                }
                result.putString("error", msg)
            }
            result
        } catch (e: Exception) {
            result.putString("error", e.localizedMessage ?: "Failed to issue cross-app SSO code.")
            result
        }
    }

    override fun getType(uri: Uri): String? = null
    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?): Int = 0
    override fun update(uri: Uri, values: ContentValues?, selection: String?, selectionArgs: Array<out String>?): Int = 0
}
