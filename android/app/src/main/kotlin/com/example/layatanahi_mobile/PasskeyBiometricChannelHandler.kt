package com.layatanahi.store

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.credentials.CreateCredentialResponse
import androidx.credentials.CreatePublicKeyCredentialRequest
import androidx.credentials.CreatePublicKeyCredentialResponse
import androidx.credentials.CredentialManager
import androidx.credentials.CredentialManagerCallback
import androidx.credentials.GetCredentialRequest
import androidx.credentials.GetCredentialResponse
import androidx.credentials.GetPublicKeyCredentialOption
import androidx.credentials.PublicKeyCredential
import androidx.credentials.exceptions.CreateCredentialCancellationException
import androidx.credentials.exceptions.CreateCredentialException
import androidx.credentials.exceptions.GetCredentialCancellationException
import androidx.credentials.exceptions.GetCredentialException
import androidx.fragment.app.FragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.math.BigInteger
import java.net.URI
import java.security.KeyPair
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.security.MessageDigest
import java.security.PrivateKey
import java.security.SecureRandom
import java.security.Signature
import java.security.interfaces.ECPublicKey
import java.security.spec.ECGenParameterSpec
import java.util.UUID
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

internal class PasskeyBiometricChannelHandler(
    private val activity: FragmentActivity,
) : MethodChannel.MethodCallHandler {

    private val executor = Executors.newCachedThreadPool()
    private val mainHandler = Handler(Looper.getMainLooper())
    private val inFlight = AtomicBoolean(false)

    companion object {
        const val CHANNEL_NAME = "com.layatanahi.passkey/bridge"
        private const val PREFS_NAME = "layatanahi_local_passkeys"
        private const val PREFS_RECORDS_KEY = "records_json"
        private const val ANDROID_KEYSTORE = "AndroidKeyStore"

        fun register(activity: FragmentActivity, flutterEngine: FlutterEngine) {
            MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                CHANNEL_NAME,
            ).setMethodCallHandler(PasskeyBiometricChannelHandler(activity))
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isFacebookConfigured" -> {
                result.success(isFacebookSdkConfigured())
            }
            "createPasskey" -> {
                val optionsJson = call.argument<String>("optionsJson").orEmpty()
                val name = call.argument<String>("name") ?: "Mobile Device Passkey"
                val serverOrigin = call.argument<String>("serverOrigin") ?: "https://layatanahi.store"
                handleCreatePasskey(optionsJson, name, serverOrigin, result)
            }
            "authenticatePasskey" -> {
                val optionsJson = call.argument<String>("optionsJson").orEmpty()
                val serverOrigin = call.argument<String>("serverOrigin") ?: "https://layatanahi.store"
                handleAuthenticatePasskey(optionsJson, serverOrigin, result)
            }
            "deleteLocalPasskey" -> {
                val credentialId = call.argument<String>("credentialId").orEmpty()
                executor.execute {
                    val deleted = deleteLocalKeystoreRecord(credentialId)
                    mainHandler.post { result.success(deleted) }
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun isFacebookSdkConfigured(): Boolean {
        return try {
            val appInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                activity.packageManager.getApplicationInfo(
                    activity.packageName,
                    PackageManager.ApplicationInfoFlags.of(PackageManager.GET_META_DATA.toLong()),
                )
            } else {
                @Suppress("DEPRECATION")
                activity.packageManager.getApplicationInfo(
                    activity.packageName,
                    PackageManager.GET_META_DATA,
                )
            }
            val metaData = appInfo.metaData
            val appId = readMetaString(metaData, "com.facebook.sdk.ApplicationId")
                .ifBlank { readStringResource("facebook_app_id") }
            val clientToken = readMetaString(metaData, "com.facebook.sdk.ClientToken")
                .ifBlank { readStringResource("facebook_client_token") }

            appId.isNotBlank() &&
                clientToken.isNotBlank() &&
                appId != "null" &&
                clientToken != "null" &&
                appId != "000000000000000"
        } catch (_: Exception) {
            false
        }
    }

    private fun readMetaString(bundle: android.os.Bundle?, key: String): String {
        if (bundle == null || !bundle.containsKey(key)) return ""
        return bundle.getString(key)?.trim()
            ?: @Suppress("DEPRECATION") bundle.get(key)?.toString()?.trim().orEmpty()
    }

    private fun readStringResource(name: String): String {
        val resId = activity.resources.getIdentifier(name, "string", activity.packageName)
        if (resId == 0) return ""
        return activity.getString(resId).trim()
    }

    private fun replyOnce(
        result: MethodChannel.Result,
        replied: AtomicBoolean,
        payload: Map<String, Any?>,
    ) {
        if (replied.compareAndSet(false, true)) {
            inFlight.set(false)
            mainHandler.post { result.success(payload) }
        }
    }

    private fun handleCreatePasskey(
        rawOptionsJson: String,
        name: String,
        serverOrigin: String,
        result: MethodChannel.Result,
    ) {
        if (!inFlight.compareAndSet(false, true)) {
            result.success(
                mapOf(
                    "status" to "error",
                    "code" to "in_progress",
                    "message" to "Another passkey verification is already in progress.",
                ),
            )
            return
        }

        val replied = AtomicBoolean(false)
        val normalized = normalizeCreateOptions(rawOptionsJson, serverOrigin)
        val rpId = normalized.rpId
        val challenge = normalized.challenge

        val canUseCredentialManager =
            serverOrigin.startsWith("https://", ignoreCase = true) && isValidDomainRpId(rpId)

        if (canUseCredentialManager) {
            try {
                val credentialManager = CredentialManager.create(activity)
                val request = CreatePublicKeyCredentialRequest(
                    requestJson = normalized.json.toString(),
                )
                credentialManager.createCredentialAsync(
                    context = activity,
                    request = request,
                    cancellationSignal = null,
                    executor = ContextCompat.getMainExecutor(activity),
                    callback = object :
                        CredentialManagerCallback<CreateCredentialResponse, CreateCredentialException> {
                        override fun onResult(response: CreateCredentialResponse) {
                            val pubKeyResp = response as? CreatePublicKeyCredentialResponse
                            val regJsonStr = pubKeyResp?.registrationResponseJson
                            if (regJsonStr.isNullOrBlank()) {
                                createWithBiometricKeystore(
                                    name = name,
                                    rpId = rpId,
                                    challenge = challenge,
                                    serverOrigin = serverOrigin,
                                    result = result,
                                    replied = replied,
                                )
                                return
                            }
                            try {
                                val credObj = JSONObject(regJsonStr)
                                val credId = credObj.optString("id", "")
                                replyOnce(
                                    result,
                                    replied,
                                    mapOf(
                                        "status" to "success",
                                        "mode" to "credential_manager",
                                        "credential_id" to credId,
                                        "credential" to jsonObjectToMap(credObj),
                                    ),
                                )
                            } catch (e: Exception) {
                                replyOnce(
                                    result,
                                    replied,
                                    mapOf(
                                        "status" to "error",
                                        "code" to "parse_error",
                                        "message" to (e.localizedMessage ?: "Failed to parse passkey response."),
                                    ),
                                )
                            }
                        }

                        override fun onError(e: CreateCredentialException) {
                            if (e is CreateCredentialCancellationException) {
                                replyOnce(
                                    result,
                                    replied,
                                    mapOf(
                                        "status" to "cancelled",
                                        "message" to "Passkey creation was cancelled.",
                                    ),
                                )
                                return
                            }
                            // Hybrid fallback: e.g. assetlinks.json not deployed yet or Play Services unavailable
                            createWithBiometricKeystore(
                                name = name,
                                rpId = rpId,
                                challenge = challenge,
                                serverOrigin = serverOrigin,
                                result = result,
                                replied = replied,
                            )
                        }
                    },
                )
                return
            } catch (_: Exception) {
                // Fall back to BiometricPrompt + Android Keystore
            }
        }

        createWithBiometricKeystore(
            name = name,
            rpId = rpId,
            challenge = challenge,
            serverOrigin = serverOrigin,
            result = result,
            replied = replied,
        )
    }

    private fun handleAuthenticatePasskey(
        rawOptionsJson: String,
        serverOrigin: String,
        result: MethodChannel.Result,
    ) {
        if (!inFlight.compareAndSet(false, true)) {
            result.success(
                mapOf(
                    "status" to "error",
                    "code" to "in_progress",
                    "message" to "Another passkey verification is already in progress.",
                ),
            )
            return
        }

        val replied = AtomicBoolean(false)
        val normalized = normalizeGetOptions(rawOptionsJson, serverOrigin)
        val rpId = normalized.rpId
        val challenge = normalized.challenge
        val allowIds = normalized.allowCredentialIds

        val canUseCredentialManager =
            serverOrigin.startsWith("https://", ignoreCase = true) && isValidDomainRpId(rpId)

        if (canUseCredentialManager) {
            try {
                val credentialManager = CredentialManager.create(activity)
                val option = GetPublicKeyCredentialOption(
                    requestJson = normalized.json.toString(),
                )
                val request = GetCredentialRequest(listOf(option))
                credentialManager.getCredentialAsync(
                    context = activity,
                    request = request,
                    cancellationSignal = null,
                    executor = ContextCompat.getMainExecutor(activity),
                    callback = object :
                        CredentialManagerCallback<GetCredentialResponse, GetCredentialException> {
                        override fun onResult(response: GetCredentialResponse) {
                            val pubKeyCred = response.credential as? PublicKeyCredential
                            val authJsonStr = pubKeyCred?.authenticationResponseJson
                            if (authJsonStr.isNullOrBlank()) {
                                authenticateWithBiometricKeystore(
                                    rpId = rpId,
                                    challenge = challenge,
                                    serverOrigin = serverOrigin,
                                    allowCredentialIds = allowIds,
                                    result = result,
                                    replied = replied,
                                )
                                return
                            }
                            try {
                                val credObj = JSONObject(authJsonStr)
                                val credId = credObj.optString("id", "")
                                replyOnce(
                                    result,
                                    replied,
                                    mapOf(
                                        "status" to "success",
                                        "mode" to "credential_manager",
                                        "credential_id" to credId,
                                        "credential" to jsonObjectToMap(credObj),
                                    ),
                                )
                            } catch (e: Exception) {
                                replyOnce(
                                    result,
                                    replied,
                                    mapOf(
                                        "status" to "error",
                                        "code" to "parse_error",
                                        "message" to (e.localizedMessage ?: "Failed to parse passkey assertion."),
                                    ),
                                )
                            }
                        }

                        override fun onError(e: GetCredentialException) {
                            if (e is GetCredentialCancellationException) {
                                replyOnce(
                                    result,
                                    replied,
                                    mapOf(
                                        "status" to "cancelled",
                                        "message" to "Passkey sign-in was cancelled.",
                                    ),
                                )
                                return
                            }
                            // Hybrid fallback when no Credential Manager passkey or assetlinks not verified
                            authenticateWithBiometricKeystore(
                                rpId = rpId,
                                challenge = challenge,
                                serverOrigin = serverOrigin,
                                allowCredentialIds = allowIds,
                                result = result,
                                replied = replied,
                            )
                        }
                    },
                )
                return
            } catch (_: Exception) {
                // Fall back to BiometricPrompt + Android Keystore
            }
        }

        authenticateWithBiometricKeystore(
            rpId = rpId,
            challenge = challenge,
            serverOrigin = serverOrigin,
            allowCredentialIds = allowIds,
            result = result,
            replied = replied,
        )
    }

    private fun createWithBiometricKeystore(
        name: String,
        rpId: String,
        challenge: String,
        serverOrigin: String,
        result: MethodChannel.Result,
        replied: AtomicBoolean,
    ) {
        mainHandler.post {
            if (!ensureBiometricAvailable(result, replied)) return@post

            val cleanName = name.trim().ifEmpty { "Mobile Device Passkey" }
            val promptInfo = BiometricPrompt.PromptInfo.Builder()
                .setTitle("Create Passkey")
                .setSubtitle("Verify your fingerprint, face, or screen lock for \"$cleanName\"")
                .setAllowedAuthenticators(allowedAuthenticators())
                .build()

            val prompt = BiometricPrompt(
                activity,
                ContextCompat.getMainExecutor(activity),
                object : BiometricPrompt.AuthenticationCallback() {
                    override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                        if (isCancelError(errorCode)) {
                            replyOnce(
                                result,
                                replied,
                                mapOf(
                                    "status" to "cancelled",
                                    "message" to "Biometric verification was cancelled.",
                                ),
                            )
                        } else {
                            replyOnce(
                                result,
                                replied,
                                mapOf(
                                    "status" to "error",
                                    "code" to "biometric_error",
                                    "message" to errString.toString(),
                                ),
                            )
                        }
                    }

                    override fun onAuthenticationFailed() {
                        // Do not finish result; system prompt remains open for retries until lockout/cancel.
                    }

                    override fun onAuthenticationSucceeded(authResult: BiometricPrompt.AuthenticationResult) {
                        executor.execute {
                            try {
                                val generated = generateAndStoreKeystorePasskey(
                                    name = cleanName,
                                    rpId = rpId,
                                    challenge = challenge,
                                    serverOrigin = serverOrigin,
                                )
                                replyOnce(result, replied, generated)
                            } catch (e: Exception) {
                                replyOnce(
                                    result,
                                    replied,
                                    mapOf(
                                        "status" to "error",
                                        "code" to "keystore_error",
                                        "message" to (e.localizedMessage ?: "Failed to create device passkey."),
                                    ),
                                )
                            }
                        }
                    }
                },
            )
            prompt.authenticate(promptInfo)
        }
    }

    private fun authenticateWithBiometricKeystore(
        rpId: String,
        challenge: String,
        serverOrigin: String,
        allowCredentialIds: List<String>,
        result: MethodChannel.Result,
        replied: AtomicBoolean,
    ) {
        val localRecord = findMatchingLocalPasskey(rpId, serverOrigin, allowCredentialIds)
        if (localRecord == null) {
            replyOnce(
                result,
                replied,
                mapOf(
                    "status" to "error",
                    "code" to "no_local_passkey",
                    "message" to "No passkey is registered on this device yet. Sign in first and add a passkey in Security Settings.",
                ),
            )
            return
        }

        mainHandler.post {
            if (!ensureBiometricAvailable(result, replied)) return@post

            val passkeyName = localRecord.name.ifBlank { "Device Passkey" }
            val promptInfo = BiometricPrompt.PromptInfo.Builder()
                .setTitle("Sign In with Passkey")
                .setSubtitle("Verify your fingerprint, face, or screen lock ($passkeyName)")
                .setAllowedAuthenticators(allowedAuthenticators())
                .build()

            val prompt = BiometricPrompt(
                activity,
                ContextCompat.getMainExecutor(activity),
                object : BiometricPrompt.AuthenticationCallback() {
                    override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                        if (isCancelError(errorCode)) {
                            replyOnce(
                                result,
                                replied,
                                mapOf(
                                    "status" to "cancelled",
                                    "message" to "Biometric verification was cancelled.",
                                ),
                            )
                        } else {
                            replyOnce(
                                result,
                                replied,
                                mapOf(
                                    "status" to "error",
                                    "code" to "biometric_error",
                                    "message" to errString.toString(),
                                ),
                            )
                        }
                    }

                    override fun onAuthenticationFailed() {
                        // System prompt keeps listening until user succeeds or cancels.
                    }

                    override fun onAuthenticationSucceeded(authResult: BiometricPrompt.AuthenticationResult) {
                        executor.execute {
                            try {
                                val assertion = signKeystoreAssertion(
                                    record = localRecord,
                                    rpId = rpId,
                                    challenge = challenge,
                                    serverOrigin = serverOrigin,
                                )
                                replyOnce(result, replied, assertion)
                            } catch (e: Exception) {
                                replyOnce(
                                    result,
                                    replied,
                                    mapOf(
                                        "status" to "error",
                                        "code" to "keystore_sign_error",
                                        "message" to (e.localizedMessage ?: "Failed to sign passkey challenge."),
                                    ),
                                )
                            }
                        }
                    }
                },
            )
            prompt.authenticate(promptInfo)
        }
    }

    private fun ensureBiometricAvailable(
        result: MethodChannel.Result,
        replied: AtomicBoolean,
    ): Boolean {
        val biometricManager = BiometricManager.from(activity)
        val status = biometricManager.canAuthenticate(allowedAuthenticators())
        if (status == BiometricManager.BIOMETRIC_SUCCESS) {
            return true
        }
        val msg = when (status) {
            BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED ->
                "No fingerprint, face unlock, or screen lock is enrolled on this device. Please configure device security first."
            BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE,
            BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE ->
                "Biometric or screen-lock authentication is currently unavailable on this device."
            else ->
                "Device authentication is required to use passkeys."
        }
        replyOnce(
            result,
            replied,
            mapOf(
                "status" to "error",
                "code" to "biometric_unavailable",
                "message" to msg,
            ),
        )
        return false
    }

    private fun allowedAuthenticators(): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            BiometricManager.Authenticators.BIOMETRIC_STRONG or
                BiometricManager.Authenticators.BIOMETRIC_WEAK or
                BiometricManager.Authenticators.DEVICE_CREDENTIAL
        } else {
            BiometricManager.Authenticators.BIOMETRIC_WEAK or
                BiometricManager.Authenticators.DEVICE_CREDENTIAL
        }
    }

    private fun isCancelError(errorCode: Int): Boolean {
        return errorCode == BiometricPrompt.ERROR_USER_CANCELED ||
            errorCode == BiometricPrompt.ERROR_NEGATIVE_BUTTON ||
            errorCode == BiometricPrompt.ERROR_CANCELED
    }

    private fun generateAndStoreKeystorePasskey(
        name: String,
        rpId: String,
        challenge: String,
        serverOrigin: String,
    ): Map<String, Any?> {
        val alias = "layatanahi_passkey_${UUID.randomUUID()}"
        val keyPairGenerator = KeyPairGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_EC,
            ANDROID_KEYSTORE,
        )
        val spec = KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_SIGN)
            .setAlgorithmParameterSpec(ECGenParameterSpec("secp256r1"))
            .setDigests(KeyProperties.DIGEST_SHA256)
            .build()
        keyPairGenerator.initialize(spec)
        val keyPair: KeyPair = keyPairGenerator.generateKeyPair()

        val credIdBytes = ByteArray(32)
        SecureRandom().nextBytes(credIdBytes)
        val credentialId = encodeBase64Url(credIdBytes)

        val clientDataJsonBytes = JSONObject().apply {
            put("type", "webauthn.create")
            put("challenge", challenge)
            put("origin", serverOrigin)
            put("crossOrigin", false)
        }.toString().toByteArray(Charsets.UTF_8)
        val clientDataJsonB64 = encodeBase64Url(clientDataJsonBytes)

        val attestationObjectBytes = buildNoneAttestationObject(
            rpId = rpId,
            credIdBytes = credIdBytes,
            ecPublicKey = keyPair.public as ECPublicKey,
        )
        val attestationB64 = encodeBase64Url(attestationObjectBytes)
        val publicKeySpkiB64 = encodeBase64Url(keyPair.public.encoded)

        saveLocalPasskeyRecord(
            LocalPasskeyRecord(
                credentialId = credentialId,
                alias = alias,
                name = name,
                rpId = rpId,
                serverOrigin = serverOrigin,
                createdAt = System.currentTimeMillis(),
            ),
        )

        val credentialMap = mapOf(
            "id" to credentialId,
            "rawId" to credentialId,
            "type" to "public-key",
            "authenticatorAttachment" to "platform",
            "response" to mapOf(
                "clientDataJSON" to clientDataJsonB64,
                "attestationObject" to attestationB64,
                "publicKey" to publicKeySpkiB64,
                "publicKeyAlgorithm" to -7,
                "transports" to listOf("internal"),
            ),
        )

        return mapOf(
            "status" to "success",
            "mode" to "biometric_keystore",
            "credential_id" to credentialId,
            "credential" to credentialMap,
        )
    }

    private fun signKeystoreAssertion(
        record: LocalPasskeyRecord,
        rpId: String,
        challenge: String,
        serverOrigin: String,
    ): Map<String, Any?> {
        val keyStore = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
        val privateKey = keyStore.getKey(record.alias, null) as? PrivateKey
            ?: throw IllegalStateException("Local passkey private key is missing from Android Keystore.")

        val clientDataJsonBytes = JSONObject().apply {
            put("type", "webauthn.get")
            put("challenge", challenge)
            put("origin", serverOrigin)
            put("crossOrigin", false)
        }.toString().toByteArray(Charsets.UTF_8)
        val clientDataJsonB64 = encodeBase64Url(clientDataJsonBytes)

        val rpIdHash = MessageDigest.getInstance("SHA-256").digest(rpId.toByteArray(Charsets.UTF_8))
        val authenticatorData = ByteArray(37)
        System.arraycopy(rpIdHash, 0, authenticatorData, 0, 32)
        authenticatorData[32] = 0x05 // UP (0x01) + UV (0x04)
        // signCount bytes 33..36 stay 0x00000001

        authenticatorData[36] = 0x01

        val clientDataHash = MessageDigest.getInstance("SHA-256").digest(clientDataJsonBytes)
        val signedPayload = ByteArray(authenticatorData.size + clientDataHash.size)
        System.arraycopy(authenticatorData, 0, signedPayload, 0, authenticatorData.size)
        System.arraycopy(clientDataHash, 0, signedPayload, authenticatorData.size, clientDataHash.size)

        val signatureBytes = Signature.getInstance("SHA256withECDSA").run {
            initSign(privateKey)
            update(signedPayload)
            sign()
        }

        val credentialMap = mapOf(
            "id" to record.credentialId,
            "rawId" to record.credentialId,
            "type" to "public-key",
            "authenticatorAttachment" to "platform",
            "response" to mapOf(
                "clientDataJSON" to clientDataJsonB64,
                "authenticatorData" to encodeBase64Url(authenticatorData),
                "signature" to encodeBase64Url(signatureBytes),
                "userHandle" to encodeBase64Url(record.alias.toByteArray(Charsets.UTF_8)),
            ),
        )

        return mapOf(
            "status" to "success",
            "mode" to "biometric_keystore",
            "credential_id" to record.credentialId,
            "credential" to credentialMap,
        )
    }

    private fun buildNoneAttestationObject(
        rpId: String,
        credIdBytes: ByteArray,
        ecPublicKey: ECPublicKey,
    ): ByteArray {
        val x = toFixed32Bytes(ecPublicKey.w.affineX)
        val y = toFixed32Bytes(ecPublicKey.w.affineY)

        // COSE_Key (EC2 P-256 ES256)
        val coseKey = ByteArrayOutputStream().apply {
            write(0xA5) // map of 5 pairs
            write(byteArrayOf(0x01, 0x02)) // 1 (kty): 2 (EC2)
            write(byteArrayOf(0x03, 0x26)) // 3 (alg): -7 (ES256)
            write(byteArrayOf(0x20, 0x01)) // -1 (crv): 1 (P-256)
            write(byteArrayOf(0x21, 0x58, 0x20)) // -2 (x): bstr(32)
            write(x)
            write(byteArrayOf(0x22, 0x58, 0x20)) // -3 (y): bstr(32)
            write(y)
        }.toByteArray()

        val rpIdHash = MessageDigest.getInstance("SHA-256").digest(rpId.toByteArray(Charsets.UTF_8))
        val authData = ByteArrayOutputStream().apply {
            write(rpIdHash) // 32 bytes
            write(0x45) // UP (0x01) + UV (0x04) + AT (0x40)
            write(byteArrayOf(0x00, 0x00, 0x00, 0x01)) // signCount = 1
            write(ByteArray(16)) // AAGUID = 0s
            write((credIdBytes.size ushr 8) and 0xFF)
            write(credIdBytes.size and 0xFF)
            write(credIdBytes)
            write(coseKey)
        }.toByteArray()

        return ByteArrayOutputStream().apply {
            write(0xA3) // map of 3 pairs
            // "fmt": "none"
            write(0x63)
            write("fmt".toByteArray(Charsets.UTF_8))
            write(0x64)
            write("none".toByteArray(Charsets.UTF_8))
            // "attStmt": {}
            write(0x67)
            write("attStmt".toByteArray(Charsets.UTF_8))
            write(0xA0)
            // "authData": bstr
            write(0x68)
            write("authData".toByteArray(Charsets.UTF_8))
            writeCborByteStringHeader(this, authData.size)
            write(authData)
        }.toByteArray()
    }

    private fun writeCborByteStringHeader(out: ByteArrayOutputStream, len: Int) {
        when {
            len <= 23 -> out.write(0x40 or len)
            len <= 0xFF -> {
                out.write(0x58)
                out.write(len)
            }
            else -> {
                out.write(0x59)
                out.write((len ushr 8) and 0xFF)
                out.write(len and 0xFF)
            }
        }
    }

    private fun toFixed32Bytes(value: BigInteger): ByteArray {
        val raw = value.toByteArray()
        val out = ByteArray(32)
        if (raw.size == 32) return raw
        if (raw.size > 32) {
            System.arraycopy(raw, raw.size - 32, out, 0, 32)
        } else {
            System.arraycopy(raw, 0, out, 32 - raw.size, raw.size)
        }
        return out
    }

    private data class LocalPasskeyRecord(
        val credentialId: String,
        val alias: String,
        val name: String,
        val rpId: String,
        val serverOrigin: String,
        val createdAt: Long,
    )

    private fun loadLocalPasskeyRecords(): MutableList<LocalPasskeyRecord> {
        val prefs = activity.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(PREFS_RECORDS_KEY, null) ?: return mutableListOf()
        val list = mutableListOf<LocalPasskeyRecord>()
        try {
            val arr = JSONArray(raw)
            for (i in 0 until arr.length()) {
                val obj = arr.optJSONObject(i) ?: continue
                val credId = obj.optString("credential_id", "")
                val alias = obj.optString("alias", "")
                if (credId.isNotBlank() && alias.isNotBlank()) {
                    list.add(
                        LocalPasskeyRecord(
                            credentialId = credId,
                            alias = alias,
                            name = obj.optString("name", "Device Passkey"),
                            rpId = obj.optString("rp_id", ""),
                            serverOrigin = obj.optString("server_origin", ""),
                            createdAt = obj.optLong("created_at", 0L),
                        ),
                    )
                }
            }
        } catch (_: Exception) {
            // Corrupt storage fallback
        }
        return list
    }

    private fun persistLocalPasskeyRecords(records: List<LocalPasskeyRecord>) {
        val arr = JSONArray()
        records.forEach { rec ->
            arr.put(
                JSONObject().apply {
                    put("credential_id", rec.credentialId)
                    put("alias", rec.alias)
                    put("name", rec.name)
                    put("rp_id", rec.rpId)
                    put("server_origin", rec.serverOrigin)
                    put("created_at", rec.createdAt)
                },
            )
        }
        activity.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(PREFS_RECORDS_KEY, arr.toString())
            .apply()
    }

    private fun saveLocalPasskeyRecord(record: LocalPasskeyRecord) {
        val current = loadLocalPasskeyRecords()
        current.removeAll { it.credentialId == record.credentialId }
        current.add(0, record)
        persistLocalPasskeyRecords(current)
    }

    private fun findMatchingLocalPasskey(
        rpId: String,
        serverOrigin: String,
        allowCredentialIds: List<String>,
    ): LocalPasskeyRecord? {
        val records = loadLocalPasskeyRecords()
        if (records.isEmpty()) return null

        val keyStore = try {
            KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
        } catch (_: Exception) {
            return null
        }

        val validRecords = records.filter {
            try {
                keyStore.containsAlias(it.alias)
            } catch (_: Exception) {
                false
            }
        }
        if (validRecords.isEmpty()) return null

        if (allowCredentialIds.isNotEmpty()) {
            val allowedSet = allowCredentialIds.toSet()
            validRecords.firstOrNull { it.credentialId in allowedSet }?.let { return it }
        }

        return validRecords.firstOrNull {
            it.serverOrigin.equals(serverOrigin, ignoreCase = true) ||
                it.rpId.equals(rpId, ignoreCase = true)
        }
    }

    private fun deleteLocalKeystoreRecord(credentialId: String): Boolean {
        if (credentialId.isBlank()) return false
        val records = loadLocalPasskeyRecords()
        val matching = records.filter { it.credentialId == credentialId }
        if (matching.isEmpty()) return false

        try {
            val keyStore = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
            matching.forEach {
                if (keyStore.containsAlias(it.alias)) {
                    keyStore.deleteEntry(it.alias)
                }
            }
        } catch (_: Exception) {
        }

        records.removeAll { it.credentialId == credentialId }
        persistLocalPasskeyRecords(records)
        return true
    }

    private data class NormalizedOptions(
        val json: JSONObject,
        val rpId: String,
        val challenge: String,
        val allowCredentialIds: List<String> = emptyList(),
    )

    private fun normalizeCreateOptions(rawJson: String, serverOrigin: String): NormalizedOptions {
        val obj = try {
            if (rawJson.isBlank()) JSONObject() else JSONObject(rawJson)
        } catch (_: Exception) {
            JSONObject()
        }

        val fallbackHost = extractHost(serverOrigin) ?: "layatanahi.store"
        val rpObj = obj.optJSONObject("rp") ?: JSONObject().also { obj.put("rp", it) }
        val rpId = rpObj.optString("id", "").trim().ifEmpty { fallbackHost }
        rpObj.put("id", rpId)
        if (rpObj.optString("name", "").isBlank()) {
            rpObj.put("name", "Layatanahi")
        }

        val challenge = toBase64UrlNoPadding(obj.optString("challenge", ""))
        obj.put("challenge", challenge)

        val userObj = obj.optJSONObject("user") ?: JSONObject().also { obj.put("user", it) }
        val rawUserId = userObj.optString("id", "").trim().ifEmpty { "layatanahi_user" }
        userObj.put("id", normalizeUserIdBase64Url(rawUserId))
        if (userObj.optString("name", "").isBlank()) {
            userObj.put("name", "Layatanahi User")
        }
        if (userObj.optString("displayName", "").isBlank()) {
            userObj.put("displayName", userObj.optString("name", "Layatanahi User"))
        }

        if (!obj.has("pubKeyCredParams") || obj.optJSONArray("pubKeyCredParams")?.length() == 0) {
            obj.put(
                "pubKeyCredParams",
                JSONArray().apply {
                    put(JSONObject().put("type", "public-key").put("alg", -7))
                    put(JSONObject().put("type", "public-key").put("alg", -257))
                },
            )
        }

        val authSel = obj.optJSONObject("authenticatorSelection")
            ?: JSONObject().also { obj.put("authenticatorSelection", it) }
        if (authSel.optString("userVerification", "").isBlank()) {
            authSel.put("userVerification", "required")
        }
        if (authSel.optString("residentKey", "").isBlank()) {
            authSel.put("residentKey", "required")
        }

        normalizeCredentialDescriptors(obj.optJSONArray("excludeCredentials"))
        return NormalizedOptions(json = obj, rpId = rpId, challenge = challenge)
    }

    private fun normalizeGetOptions(rawJson: String, serverOrigin: String): NormalizedOptions {
        val obj = try {
            if (rawJson.isBlank()) JSONObject() else JSONObject(rawJson)
        } catch (_: Exception) {
            JSONObject()
        }

        val fallbackHost = extractHost(serverOrigin) ?: "layatanahi.store"
        val rpId = obj.optString("rpId", "").trim().ifEmpty { fallbackHost }
        obj.put("rpId", rpId)

        val challenge = toBase64UrlNoPadding(obj.optString("challenge", ""))
        obj.put("challenge", challenge)
        obj.put("userVerification", "required")

        val allowIds = normalizeCredentialDescriptors(obj.optJSONArray("allowCredentials"))
        return NormalizedOptions(
            json = obj,
            rpId = rpId,
            challenge = challenge,
            allowCredentialIds = allowIds,
        )
    }

    private fun normalizeCredentialDescriptors(arr: JSONArray?): List<String> {
        if (arr == null) return emptyList()
        val ids = mutableListOf<String>()
        for (i in 0 until arr.length()) {
            val item = arr.optJSONObject(i) ?: continue
            val id = toBase64UrlNoPadding(item.optString("id", ""))
            if (id.isNotEmpty()) {
                item.put("id", id)
                ids.add(id)
            }
        }
        return ids
    }

    private fun normalizeUserIdBase64Url(raw: String): String {
        val trimmed = raw.trim()
        val base64Pattern = Regex("^[A-Za-z0-9+/_-]+={0,2}$")
        if (trimmed.length >= 2 && trimmed.length % 4 != 1 && base64Pattern.matches(trimmed)) {
            return toBase64UrlNoPadding(trimmed)
        }
        return encodeBase64Url(trimmed.toByteArray(Charsets.UTF_8))
    }

    private fun toBase64UrlNoPadding(raw: String): String {
        return raw.trim()
            .replace('+', '-')
            .replace('/', '_')
            .replace("=", "")
    }

    private fun encodeBase64Url(bytes: ByteArray): String {
        return Base64.encodeToString(bytes, Base64.URL_SAFE or Base64.NO_PADDING or Base64.NO_WRAP)
    }

    private fun extractHost(origin: String): String? {
        return try {
            URI(origin).host?.takeIf { it.isNotBlank() }
        } catch (_: Exception) {
            null
        }
    }

    private fun isValidDomainRpId(rpId: String): Boolean {
        val clean = rpId.trim().lowercase()
        if (clean.isEmpty() || clean == "localhost" || !clean.contains('.')) return false
        val ipv4 = Regex("^\\d{1,3}(\\.\\d{1,3}){3}$")
        if (ipv4.matches(clean) || clean.contains(':')) return false
        return clean.any { it in 'a'..'z' }
    }

    private fun jsonObjectToMap(obj: JSONObject): Map<String, Any?> {
        val map = linkedMapOf<String, Any?>()
        val keys = obj.keys()
        while (keys.hasNext()) {
            val key = keys.next()
            map[key] = jsonValueToKotlin(obj.opt(key))
        }
        return map
    }

    private fun jsonArrayToList(arr: JSONArray): List<Any?> {
        val list = mutableListOf<Any?>()
        for (i in 0 until arr.length()) {
            list.add(jsonValueToKotlin(arr.opt(i)))
        }
        return list
    }

    private fun jsonValueToKotlin(value: Any?): Any? {
        return when (value) {
            null, JSONObject.NULL -> null
            is JSONObject -> jsonObjectToMap(value)
            is JSONArray -> jsonArrayToList(value)
            else -> value
        }
    }
}
