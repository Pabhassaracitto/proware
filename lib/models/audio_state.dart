// lib/models/audio_state.dart
import 'loop_section.dart';

class AudioState {
  final bool isPlaying;
  final double currentTime;
  final double duration;
  final double speed;
  final int pitch;
  final double? loopA;
  final double? loopB;
  final bool isLooping;
  final String fileName;
  final List<LoopSection> sections;
  final String? activeSectionId;
  final int currentRepeatCount;
  final SectionDifficulty? flashEffect;

  AudioState({
    required this.isPlaying,
    required this.currentTime,
    required this.duration,
    required this.speed,
    required this.pitch,
    this.loopA,
    this.loopB,
    required this.isLooping,
    required this.fileName,
    required this.sections,
    this.activeSectionId,
    required this.currentRepeatCount,
    this.flashEffect,
  });

  factory AudioState.initial() => AudioState(
    isPlaying: false,
    currentTime: 0,
    duration: 0,
    speed: 1.0,
    pitch: 0,
    isLooping: false,
    fileName: '',
    sections: [],
    currentRepeatCount: 0,
  );

  AudioState copyWith({
    bool? isPlaying,
    double? currentTime,
    double? duration,
    double? speed,
    int? pitch,
    double? loopA,
    double? loopB,
    bool? isLooping,
    String? fileName,
    List<LoopSection>? sections,
    String? activeSectionId,
    int? currentRepeatCount,
    SectionDifficulty? flashEffect,
    bool clearLoopA = false,
    bool clearLoopB = false,
    bool clearFlashEffect = false,
  }) {
    return AudioState(
      isPlaying: isPlaying ?? this.isPlaying,
      currentTime: currentTime ?? this.currentTime,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
      pitch: pitch ?? this.pitch,
      loopA: clearLoopA ? null : (loopA ?? this.loopA),
      loopB: clearLoopB ? null : (loopB ?? this.loopB),
      isLooping: isLooping ?? this.isLooping,
      fileName: fileName ?? this.fileName,
      sections: sections ?? this.sections,
      activeSectionId: activeSectionId ?? this.activeSectionId,
      currentRepeatCount: currentRepeatCount ?? this.currentRepeatCount,
      flashEffect: clearFlashEffect ? null : (flashEffect ?? this.flashEffect),
    );
  }
}