package com.gub.cropdoctor.crop_disease_detector

import android.Manifest
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Two small permission helpers for the camera screen's "Allow camera" button,
 * so the app needs no extra package for them.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "crop_doctor/permissions")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // After one refusal Android still shows its dialog; after a
                    // second refusal or "Don't ask again" it no longer does.
                    "canAskCameraAgain" ->
                        result.success(shouldShowRequestPermissionRationale(Manifest.permission.CAMERA))
                    "openAppSettings" -> {
                        startActivity(
                            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                                .setData(Uri.fromParts("package", packageName, null)),
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
