package com.protone.flutter

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class `SuperpoweredBridge.kt`(private val context: Context) : MethodCallHandler {

    companion object {
        private const val CHANNEL = "com.protone.flutter/audio"

        // Load native library
        init {
            System.loadLibrary("nanowave_audio")
        }
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "initAudio" -> {
                val sampleRate = call.argument<Int>("sampleRate") ?: 48000
                val bufferSize = call.argument<Int>("bufferSize") ?: 512
                initAudio(sampleRate, bufferSize)
                result.success(null)
            }
            "loadFile" -> {
                val filePath = call.argument<String>("filePath")
                if (filePath != null) {
                    loadFile(filePath)
                    result.success(null)
                } else {
                    result.error("INVALID_PATH", "File path is null", null)
                }
            }
            "play" -> {
                play()
                result.success(null)
            }
            "pause" -> {
                pause()
                result.success(null)
            }
            "seek" -> {
                val positionMs = call.argument<Double>("positionMs") ?: 0.0
                seek(positionMs)
                result.success(null)
            }
            "getPositionMs" -> {
                result.success(getPositionMs())
            }
            "getDurationMs" -> {
                result.success(getDurationMs())
            }
            "setSpeed" -> {
                val speed = call.argument<Double>("speed")?.toFloat() ?: 1.0f
                setSpeed(speed)
                result.success(null)
            }
            "setPitch" -> {
                val semitones = call.argument<Int>("semitones") ?: 0
                setPitch(semitones)
                result.success(null)
            }
            "setLoop" -> {
                val startMs = call.argument<Double>("startMs") ?: 0.0
                val endMs = call.argument<Double>("endMs") ?: 0.0
                setLoop(startMs, endMs)
                result.success(null)
            }
            "clearLoop" -> {
                clearLoop()
                result.success(null)
            }
            "isPlaying" -> {
                result.success(isPlaying())
            }
            "cleanup" -> {
                cleanup()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    // Native method declarations
    private external fun initAudio(sampleRate: Int, bufferSize: Int)
    private external fun loadFile(filePath: String)
    private external fun play()
    private external fun pause()
    private external fun seek(positionMs: Double)
    private external fun getPositionMs(): Double
    private external fun getDurationMs(): Double
    private external fun setSpeed(speed: Float)
    private external fun setPitch(semitones: Int)
    private external fun setLoop(startMs: Double, endMs: Double)
    private external fun clearLoop()
    private external fun isPlaying(): Boolean
    private external fun cleanup()
}