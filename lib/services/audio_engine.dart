// lib/services/audio_engine.dart
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'superpowered_bridge.dart';
import '../models/audio_state.dart';
import '../models/loop_section.dart';

class AudioEngine extends ChangeNotifier {
  static final AudioEngine _instance = AudioEngine._internal();
  factory AudioEngine() => _instance;
  AudioEngine._internal();

  final _bridge = SuperpoweredBridge();

  AudioState _state = AudioState.initial();
  AudioState get state => _state;

  StreamSubscription? _positionSubscription;
  Timer? _loopCheckTimer;

  Future<void> initialize() async {
    await _bridge.initialize();
    _positionSubscription = _bridge.positionStream.listen(_onPositionUpdate);
  }

  Future<void> loadFile(String filePath) async {
    await _bridge.loadFile(filePath);
    final duration = await _bridge.getDuration();
    _state = _state.copyWith(
      fileName: filePath.split('/').last,
      duration: duration / 1000.0,
      isPlaying: false,
    );
    notifyListeners();
  }

  Future<void> play() async {
    await _bridge.play();
    _state = _state.copyWith(isPlaying: true);
    _startLoopMonitoring();
    notifyListeners();
  }

  Future<void> pause() async {
    await _bridge.pause();
    _state = _state.copyWith(isPlaying: false);
    _stopLoopMonitoring();
    notifyListeners();
  }

  Future<void> seek(double seconds) async {
    await _bridge.seek(seconds * 1000);
    _state = _state.copyWith(currentTime: seconds);
    notifyListeners();
  }

  Future<void> setSpeed(double speed) async {
    await _bridge.setSpeed(speed);
    _state = _state.copyWith(speed: speed);
    notifyListeners();
  }

  Future<void> setPitch(int semitones) async {
    await _bridge.setPitch(semitones);
    _state = _state.copyWith(pitch: semitones);
    notifyListeners();
  }

  void setLoopA() {
    _state = _state.copyWith(loopA: _state.currentTime);
    notifyListeners();
  }

  void setLoopB() {
    _state = _state.copyWith(loopB: _state.currentTime);
    notifyListeners();
  }

  Future<void> toggleLoop() async {
    if (_state.loopA != null && _state.loopB != null && !_state.isLooping) {
      await _bridge.setLoop(
        _state.loopA! * 1000,
        _state.loopB! * 1000,
      );
      _state = _state.copyWith(isLooping: true);
      _startLoopMonitoring();
    } else {
      await _bridge.clearLoop();
      _state = _state.copyWith(isLooping: false);
      _stopLoopMonitoring();
    }
    notifyListeners();
  }

  void clearLoop() {
    _bridge.clearLoop();
    _state = _state.copyWith(
      clearLoopA: true,
      clearLoopB: true,
      isLooping: false,
    );
    _stopLoopMonitoring();
    notifyListeners();
  }

  // ✅ SỬA LỖI: Sử dụng factory method LoopSection.create()
  void addLoopSection({String? label}) {
    if (_state.loopA == null || _state.loopB == null) return;

    final section = LoopSection.create(
      start: _state.loopA!,
      end: _state.loopB!,
      label: label ?? 'Section ${_state.sections.length + 1}',
      targetRepeats: 5,
    );

    _state = _state.copyWith(
      sections: [..._state.sections, section],
    );
    notifyListeners();
  }

  void selectSection(String sectionId) {
    final section = _state.sections.firstWhere((s) => s.id == sectionId);

    _state = _state.copyWith(
      activeSectionId: sectionId,
      loopA: section.start,
      loopB: section.end,
      currentRepeatCount: 0,
    );

    _bridge.setLoop(section.start * 1000, section.end * 1000);
    _state = _state.copyWith(isLooping: true);
    _startLoopMonitoring();
    notifyListeners();
  }

  void setDifficulty(SectionDifficulty difficulty) {
    if (_state.activeSectionId == null) return;

    final sections = _state.sections.map((s) {
      if (s.id == _state.activeSectionId) {
        int newRepeats = s.targetRepeats;
        if (difficulty == SectionDifficulty.hard) {
          newRepeats += 5;
        }
        return s.copyWith(
          difficulty: difficulty,
          targetRepeats: newRepeats,
        );
      }
      return s;
    }).toList();

    _state = _state.copyWith(
      sections: sections,
      flashEffect: difficulty,
    );
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 300), () {
      _state = _state.copyWith(clearFlashEffect: true);
      notifyListeners();
    });
  }

  void _onPositionUpdate(double positionMs) {
    final seconds = positionMs / 1000.0;
    _state = _state.copyWith(currentTime: seconds);
    notifyListeners();
  }

  void _startLoopMonitoring() {
    _loopCheckTimer?.cancel();
    double lastPosition = 0;

    _loopCheckTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_state.isLooping && _state.loopA != null && _state.loopB != null) {
        if (_state.currentTime < lastPosition &&
            (_state.currentTime - _state.loopA!).abs() < 0.2) {
          _state = _state.copyWith(
            currentRepeatCount: _state.currentRepeatCount + 1,
          );
          notifyListeners();
        }
        lastPosition = _state.currentTime;
      }
    });
  }

  void _stopLoopMonitoring() {
    _loopCheckTimer?.cancel();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _loopCheckTimer?.cancel();
    _bridge.dispose();
    super.dispose();
  }
}