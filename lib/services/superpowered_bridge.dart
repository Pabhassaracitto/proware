import 'package:flutter/services.dart';
import 'dart:async';

/// Singleton bridge to Superpowered Native Audio Engine
class SuperpoweredBridge {
  static final SuperpoweredBridge _instance = SuperpoweredBridge._internal();
  factory SuperpoweredBridge() => _instance;
  SuperpoweredBridge._internal();

  static const platform = MethodChannel('com.protone.flutter/audio');

  // State streams
  final _positionController = StreamController<double>.broadcast();
  final _isPlayingController = StreamController<bool>.broadcast();

  Stream<double> get positionStream => _positionController.stream;
  Stream<bool> get isPlayingStream => _isPlayingController.stream;

  Timer? _positionTimer;
  bool _isInitialized = false;

  /// Initialize audio engine
  Future<void> initialize({int sampleRate = 48000, int bufferSize = 512}) async {
    if (_isInitialized) return;

    try {
      await platform.invokeMethod('initAudio', {
        'sampleRate': sampleRate,
        'bufferSize': bufferSize,
      });
      _isInitialized = true;
      _startPositionTracking();
      print('✅ Superpowered initialized: SR=$sampleRate, BS=$bufferSize');
    } catch (e) {
      print('❌ Init error: $e');
      rethrow;
    }
  }

  /// Load audio file
  Future<void> loadFile(String filePath) async {
    try {
      await platform.invokeMethod('loadFile', {'filePath': filePath});
      print('✅ File loaded: $filePath');
    } catch (e) {
      print('❌ Load error: $e');
      rethrow;
    }
  }

  /// Play audio
  Future<void> play() async {
    try {
      await platform.invokeMethod('play');
      _isPlayingController.add(true);
    } catch (e) {
      print('❌ Play error: $e');
    }
  }

  /// Pause audio
  Future<void> pause() async {
    try {
      await platform.invokeMethod('pause');
      _isPlayingController.add(false);
    } catch (e) {
      print('❌ Pause error: $e');
    }
  }

  /// Seek to position (milliseconds)
  Future<void> seek(double positionMs) async {
    try {
      await platform.invokeMethod('seek', {'positionMs': positionMs});
      _positionController.add(positionMs);
    } catch (e) {
      print('❌ Seek error: $e');
    }
  }

  /// Get current position (milliseconds)
  Future<double> getPosition() async {
    try {
      final position = await platform.invokeMethod('getPositionMs');
      return position ?? 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  /// Get duration (milliseconds)
  Future<double> getDuration() async {
    try {
      final duration = await platform.invokeMethod('getDurationMs');
      return duration ?? 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  /// Set playback speed (0.5x - 2.0x)
  Future<void> setSpeed(double speed) async {
    try {
      await platform.invokeMethod('setSpeed', {'speed': speed});
      print('✅ Speed: ${speed.toStringAsFixed(2)}x');
    } catch (e) {
      print('❌ Speed error: $e');
    }
  }

  /// Set pitch shift (-12 to +12 semitones)
  Future<void> setPitch(int semitones) async {
    try {
      await platform.invokeMethod('setPitch', {'semitones': semitones});
      print('✅ Pitch: $semitones semitones');
    } catch (e) {
      print('❌ Pitch error: $e');
    }
  }

  /// Set A-B loop points
  Future<void> setLoop(double startMs, double endMs) async {
    try {
      await platform.invokeMethod('setLoop', {
        'startMs': startMs,
        'endMs': endMs,
      });
      print('✅ Loop: ${startMs.toInt()}ms - ${endMs.toInt()}ms');
    } catch (e) {
      print('❌ Loop error: $e');
    }
  }

  /// Clear loop
  Future<void> clearLoop() async {
    try {
      await platform.invokeMethod('clearLoop');
      print('✅ Loop cleared');
    } catch (e) {
      print('❌ Clear loop error: $e');
    }
  }

  /// Check if playing
  Future<bool> isPlaying() async {
    try {
      final playing = await platform.invokeMethod('isPlaying');
      return playing ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Start tracking position updates
  void _startPositionTracking() {
    _positionTimer?.cancel();
    _positionTimer = Timer.periodic(const Duration(milliseconds: 100), (_) async {
      final position = await getPosition();
      _positionController.add(position);
    });
  }

  /// Cleanup
  Future<void> dispose() async {
    _positionTimer?.cancel();
    await platform.invokeMethod('cleanup');
    await _positionController.close();
    await _isPlayingController.close();
  }
}