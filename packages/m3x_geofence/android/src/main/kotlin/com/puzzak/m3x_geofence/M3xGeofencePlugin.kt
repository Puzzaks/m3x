package com.puzzak.m3x_geofence

import android.content.Context
import android.telephony.TelephonyManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.util.Locale
import java.util.TimeZone

/**
 * Permission-free Android plugin that reads passive device region signals
 * (SIM country ISO, cellular network country ISO, default locale country/language,
 * and default IANA timezone ID).
 */
class M3xGeofencePlugin : FlutterPlugin, MethodCallHandler {

    private var channel: MethodChannel? = null
    private var applicationContext: Context? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            METHOD_GET_REGION_SIGNALS -> result.success(collectRegionSignals())
            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        applicationContext = null
    }

    private fun collectRegionSignals(): Map<String, String> {
        val context = applicationContext
        val telephonyManager = try {
            context?.getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
        } catch (_: Throwable) {
            null
        }

        val simCountryIso = try {
            telephonyManager?.simCountryIso?.uppercase(Locale.ROOT)?.trim() ?: ""
        } catch (_: Throwable) {
            ""
        }

        val networkCountryIso = try {
            telephonyManager?.networkCountryIso?.uppercase(Locale.ROOT)?.trim() ?: ""
        } catch (_: Throwable) {
            ""
        }

        val localeCountry = try {
            Locale.getDefault().country.uppercase(Locale.ROOT).trim()
        } catch (_: Throwable) {
            ""
        }

        val localeLanguage = try {
            Locale.getDefault().language.lowercase(Locale.ROOT).trim()
        } catch (_: Throwable) {
            ""
        }

        val timeZoneId = try {
            TimeZone.getDefault().id.trim()
        } catch (_: Throwable) {
            ""
        }

        return mapOf(
            "simCountryIso" to simCountryIso,
            "networkCountryIso" to networkCountryIso,
            "localeCountry" to localeCountry,
            "localeLanguage" to localeLanguage,
            "timeZoneId" to timeZoneId,
        )
    }

    companion object {
        private const val CHANNEL_NAME = "com.puzzak.m3x_geofence"
        private const val METHOD_GET_REGION_SIGNALS = "getRegionSignals"
    }
}
