package com.thegreatkashif.helpmate

import android.app.ActivityManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "helpmate/device")
            .setMethodCallHandler { call, result ->
                if (call.method != "profile") {
                    result.notImplemented()
                } else {
                    val memory = ActivityManager.MemoryInfo()
                    (getSystemService(ACTIVITY_SERVICE) as ActivityManager).getMemoryInfo(memory)
                    result.success(mapOf("ram" to memory.totalMem, "free" to filesDir.usableSpace,
                        "abi" to Build.SUPPORTED_ABIS.first()))
                }
            }
    }
}
