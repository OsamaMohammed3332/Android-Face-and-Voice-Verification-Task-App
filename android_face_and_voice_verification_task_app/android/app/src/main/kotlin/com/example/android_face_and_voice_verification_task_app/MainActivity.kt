package com.example.android_face_and_voice_verification_task_app

import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.random.Random

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.app/random"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            if (call.method == "generateRandomNumbers") {
                val randomNum = Random.nextInt(10000, 99999).toString()
                result.success(randomNum)
            } else {
                result.notImplemented()
            }
        }
    }
}
