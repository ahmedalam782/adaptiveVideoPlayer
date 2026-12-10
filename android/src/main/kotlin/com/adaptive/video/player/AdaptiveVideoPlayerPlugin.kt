package com.adaptive.video.player

import android.app.Activity
import android.app.PendingIntent
import android.app.PictureInPictureParams
import android.app.RemoteAction
import android.content.BroadcastReceiver
import android.content.ComponentCallbacks2
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.res.Configuration
import android.graphics.drawable.Icon
import android.os.Build
import android.util.Rational
import android.view.WindowManager
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.PluginRegistry

class AdaptiveVideoPlayerPlugin : FlutterPlugin, ActivityAware, MethodCallHandler {
    private var securityChannel: MethodChannel? = null
    private var pipChannel: MethodChannel? = null
    private var activity: Activity? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var context: Context? = null

    private val ACTION_PIP_CONTROL = "com.adaptive.video.player.PIP_ACTION"
    private var isPlaying = false
    private var autoPipEnabled = true
    private var userLeaveHintListener: PluginRegistry.UserLeaveHintListener? = null

    private val componentCallbacks = object : ComponentCallbacks2 {
        override fun onConfigurationChanged(newConfig: Configuration) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val inPip = activity?.isInPictureInPictureMode ?: false
                pipChannel?.invokeMethod("onPipModeChanged", inPip)
            }
        }
        override fun onLowMemory() {}
        override fun onTrimMemory(level: Int) {}
    }

    private val pipReceiver = object : BroadcastReceiver() {
        override fun onReceive(ctx: Context?, intent: Intent?) {
            if (intent?.action == ACTION_PIP_CONTROL) {
                val action = intent.getStringExtra("action") ?: "toggle_play"
                pipChannel?.invokeMethod("onPipAction", action)
            }
        }
    }

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        securityChannel = MethodChannel(flutterPluginBinding.binaryMessenger, "adaptive_video_player/security")
        securityChannel?.setMethodCallHandler(this)

        pipChannel = MethodChannel(flutterPluginBinding.binaryMessenger, "adaptive_video_player/pip")
        pipChannel?.setMethodCallHandler(this)

        val filter = IntentFilter(ACTION_PIP_CONTROL)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context?.registerReceiver(pipReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            context?.registerReceiver(pipReceiver, filter)
        }
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        securityChannel?.setMethodCallHandler(null)
        securityChannel = null
        pipChannel?.setMethodCallHandler(null)
        pipChannel = null

        try {
            context?.unregisterReceiver(pipReceiver)
        } catch (_: Exception) {}
        context = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        activity = binding.activity

        val listener = PluginRegistry.UserLeaveHintListener {
            if (autoPipEnabled && isPlaying && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val act = activity
                if (act != null && !act.isInPictureInPictureMode) {
                    act.runOnUiThread {
                        try {
                            val params = buildPipParams()
                            if (params != null) {
                                act.enterPictureInPictureMode(params)
                            }
                        } catch (_: Exception) {}
                    }
                }
            }
            true
        }
        userLeaveHintListener = listener
        binding.addOnUserLeaveHintListener(listener)

        try {
            binding.activity.registerComponentCallbacks(componentCallbacks)
        } catch (_: Exception) {}

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && isPlaying) {
            activity?.runOnUiThread {
                try {
                    val params = buildPipParams()
                    if (params != null) {
                        activity?.setPictureInPictureParams(params)
                    }
                } catch (_: Exception) {}
            }
        }
    }

    override fun onDetachedFromActivityForConfigChanges() {
        onDetachedFromActivity()
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivity() {
        userLeaveHintListener?.let {
            activityBinding?.removeOnUserLeaveHintListener(it)
        }
        userLeaveHintListener = null
        try {
            activity?.unregisterComponentCallbacks(componentCallbacks)
        } catch (_: Exception) {}
        activity = null
        activityBinding = null
    }

    private val secureViews = mutableListOf<android.view.SurfaceView>()

    /**
     * A secure SurfaceView with a (nearly transparent) buffer is shown as black
     * in screenshots and recordings, while the rest of the window stays normal.
     */
    private fun applySecureRegions(act: Activity, rects: List<List<Int>>) {
        val root = act.window?.decorView as? android.view.ViewGroup ?: return
        while (secureViews.size > rects.size) {
            root.removeView(secureViews.removeAt(secureViews.size - 1))
        }
        while (secureViews.size < rects.size) {
            val view = android.view.SurfaceView(act)
            view.setSecure(true)
            view.setZOrderOnTop(true)
            view.holder.setFormat(android.graphics.PixelFormat.TRANSPARENT)
            view.holder.addCallback(object : android.view.SurfaceHolder.Callback {
                override fun surfaceCreated(holder: android.view.SurfaceHolder) {
                    val canvas = holder.lockCanvas()
                    if (canvas != null) {
                        canvas.drawColor(0x01000000, android.graphics.PorterDuff.Mode.SRC)
                        holder.unlockCanvasAndPost(canvas)
                    }
                }
                override fun surfaceChanged(holder: android.view.SurfaceHolder, format: Int, w: Int, h: Int) {}
                override fun surfaceDestroyed(holder: android.view.SurfaceHolder) {}
            })
            // Touches go to the player underneath.
            view.setOnTouchListener { _, _ -> false }
            view.isClickable = false
            view.isFocusable = false
            root.addView(view, android.widget.FrameLayout.LayoutParams(1, 1))
            secureViews.add(view)
        }
        for (i in rects.indices) {
            val (l, t, w, h) = rects[i]
            val lp = android.widget.FrameLayout.LayoutParams(maxOf(w, 1), maxOf(h, 1))
            lp.leftMargin = l
            lp.topMargin = t
            secureViews[i].layoutParams = lp
        }
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            // Screen Protection / Anti-Capture Shield
            "setSecureMode" -> {
                val enabled = call.argument<Boolean>("enabled") ?: false
                val act = activity
                if (act != null) {
                    act.runOnUiThread {
                        if (enabled) {
                            act.window?.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            act.window?.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(true)
                    }
                } else {
                    result.success(false)
                }
            }
            // Only the given rectangles (device pixels) are blanked in captures.
            "setSecureRegions" -> {
                val act = activity
                @Suppress("UNCHECKED_CAST")
                val rects = (call.argument<List<List<Number>>>("rects") ?: emptyList())
                if (act != null) {
                    act.runOnUiThread {
                        applySecureRegions(act, rects.map { r -> r.map { it.toInt() } })
                        result.success(true)
                    }
                } else {
                    result.success(false)
                }
            }
            // Picture-in-Picture
            "enterPip" -> {
                val act = activity
                if (act != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    act.runOnUiThread {
                        try {
                            val params = buildPipParams()
                            if (params != null) {
                                act.setPictureInPictureParams(params)
                                val success = act.enterPictureInPictureMode(params)
                                result.success(success)
                            } else {
                                result.success(false)
                            }
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    }
                } else {
                    result.success(false)
                }
            }
            "isPipSupported" -> {
                result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            }
            "isInPip" -> {
                val act = activity
                if (act != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    result.success(act.isInPictureInPictureMode)
                } else {
                    result.success(false)
                }
            }
            "setPipEnabled" -> {
                autoPipEnabled = call.argument<Boolean>("autoPip")
                    ?: call.argument<Boolean>("enabled")
                    ?: true
                val act = activity
                if (act != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    act.runOnUiThread {
                        try {
                            val params = buildPipParams()
                            if (params != null) {
                                act.setPictureInPictureParams(params)
                            }
                        } catch (_: Exception) {}
                    }
                }
                result.success(true)
            }
            "updatePlaybackState" -> {
                isPlaying = call.argument<Boolean>("isPlaying") ?: true
                val act = activity
                if (act != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    act.runOnUiThread {
                        try {
                            val params = buildPipParams()
                            if (params != null) {
                                act.setPictureInPictureParams(params)
                            }
                        } catch (_: Exception) {}
                    }
                }
                result.success(true)
            }
            "closePip" -> {
                val act = activity
                if (act != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && act.isInPictureInPictureMode) {
                    act.moveTaskToBack(true)
                }
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    private fun buildPipParams(): PictureInPictureParams? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return null
        val ctx = context ?: activity ?: return null

        val playPauseIcon = if (isPlaying) {
            R.drawable.ic_pip_pause
        } else {
            R.drawable.ic_pip_play
        }
        val playPauseTitle = if (isPlaying) "Pause" else "Play"

        val toggleIntent = Intent(ACTION_PIP_CONTROL).putExtra("action", "toggle_play")
        val togglePendingIntent = PendingIntent.getBroadcast(
            ctx,
            1,
            toggleIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val playPauseAction = RemoteAction(
            Icon.createWithResource(ctx, playPauseIcon),
            playPauseTitle,
            playPauseTitle,
            togglePendingIntent
        )

        val rewIntent = Intent(ACTION_PIP_CONTROL).putExtra("action", "seek_backward")
        val rewPendingIntent = PendingIntent.getBroadcast(
            ctx,
            2,
            rewIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val rewAction = RemoteAction(
            Icon.createWithResource(ctx, R.drawable.ic_pip_back10),
            "Rewind 10s",
            "Rewind 10s",
            rewPendingIntent
        )

        val ffIntent = Intent(ACTION_PIP_CONTROL).putExtra("action", "seek_forward")
        val ffPendingIntent = PendingIntent.getBroadcast(
            ctx,
            3,
            ffIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val ffAction = RemoteAction(
            Icon.createWithResource(ctx, R.drawable.ic_pip_forward10),
            "Forward 10s",
            "Forward 10s",
            ffPendingIntent
        )

        val actions = listOf(rewAction, playPauseAction, ffAction)
        val aspectRatio = Rational(16, 9)

        val builder = PictureInPictureParams.Builder()
            .setAspectRatio(aspectRatio)
            .setActions(actions)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setAutoEnterEnabled(autoPipEnabled && isPlaying)
            builder.setSeamlessResizeEnabled(true)
        }

        return builder.build()
    }
}
