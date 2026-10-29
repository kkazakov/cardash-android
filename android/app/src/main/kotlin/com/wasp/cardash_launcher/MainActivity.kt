package com.wasp.cardash_launcher

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var launcherBridge: LauncherBridge? = null
    private var systemBridge: SystemBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        launcherBridge = LauncherBridge(this).also {
            it.attach(flutterEngine.dartExecutor.binaryMessenger)
        }
        systemBridge = SystemBridge(this).also {
            it.attach(flutterEngine.dartExecutor.binaryMessenger)
        }
    }

    override fun onDestroy() {
        launcherBridge?.dispose()
        systemBridge?.dispose()
        launcherBridge = null
        systemBridge = null
        super.onDestroy()
    }
}
