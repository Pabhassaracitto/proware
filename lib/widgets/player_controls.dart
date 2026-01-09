// lib/widgets/player_controls.dart
import 'package:flutter/material.dart';
import '../models/audio_state.dart';
import '../models/loop_section.dart'; // Chỉ import từ đây
import 'jog_wheel.dart';

class PlayerControls extends StatelessWidget {
  final AudioState state;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onStop;
  final Function(double) onSpeedChange;
  final Function(int) onPitchChange;
  final VoidCallback onSetA;
  final VoidCallback onSetB;
  final VoidCallback onToggleLoop;
  final VoidCallback? onAddSection;
  final Function(SectionDifficulty)? onSetDifficulty;

  const PlayerControls({
    Key? key,
    required this.state,
    required this.onPlay,
    required this.onPause,
    required this.onStop,
    required this.onSpeedChange,
    required this.onPitchChange,
    required this.onSetA,
    required this.onSetB,
    required this.onToggleLoop,
    this.onAddSection,
    this.onSetDifficulty,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isAnkiMode = state.activeSectionId != null && state.isLooping;

    LoopSection? activeSection;
    if (state.activeSectionId != null) {
      try {
        activeSection = state.sections.firstWhere(
              (s) => s.id == state.activeSectionId,
        );
      } catch (_) {
        activeSection = null;
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.8),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: _getBorderColor(),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isAnkiMode && activeSection != null)
            _buildAnkiMode(activeSection)
          else
            _buildNormalMode(),
          const SizedBox(height: 20),
          _buildLoopControls(),
          const SizedBox(height: 20),
          _buildPlaybackControls(),
        ],
      ),
    );
  }

  Color _getBorderColor() {
    if (state.flashEffect == SectionDifficulty.hard) {
      return Colors.red.withOpacity(0.5);
    } else if (state.flashEffect == SectionDifficulty.medium) {
      return Colors.yellow.withOpacity(0.5);
    } else if (state.flashEffect == SectionDifficulty.easy) {
      return Colors.green.withOpacity(0.5);
    }
    return Colors.white.withOpacity(0.05);
  }

  Widget _buildAnkiMode(LoopSection section) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF020617).withOpacity(0.6),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Text(
            'PRACTICE MODE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: Colors.blue.shade400,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${state.currentRepeatCount}',
            style: const TextStyle(
              fontSize: 60,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          Text(
            '/ ${section.targetRepeats}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            section.label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3B82F6),
            ),
          ),
          const SizedBox(height: 16),
          _buildDifficultyButtons(),
        ],
      ),
    );
  }

  Widget _buildDifficultyButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildDifficultyButton(
            'HARD',
            SectionDifficulty.hard,
            Colors.red,
            Icons.close,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildDifficultyButton(
            'OK',
            SectionDifficulty.medium,
            Colors.yellow,
            Icons.check,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildDifficultyButton(
            'EASY',
            SectionDifficulty.easy,
            Colors.green,
            Icons.done_all,
          ),
        ),
      ],
    );
  }

  Widget _buildDifficultyButton(
      String label,
      SectionDifficulty difficulty,
      Color color,
      IconData icon,
      ) {
    return ElevatedButton(
      onPressed: () => onSetDifficulty?.call(difficulty),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.2),
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: color.withOpacity(0.3)),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNormalMode() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: JogWheel(
            label: 'Speed',
            value: state.speed,
            min: 0.5,
            max: 2.0,
            step: 0.05,
            onChanged: onSpeedChange,
            color: const Color(0xFF3B82F6),
            unit: 'x',
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: JogWheel(
            label: 'Pitch',
            value: state.pitch.toDouble(),
            min: -12,
            max: 12,
            step: 1,
            onChanged: (val) => onPitchChange(val.toInt()),
            color: const Color(0xFFA855F7),
            unit: ' ST',
          ),
        ),
      ],
    );
  }

  Widget _buildLoopControls() {
    final isBothSet = state.loopA != null && state.loopB != null;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF020617).withOpacity(0.6),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLoopButton('SET A', state.loopA != null, onSetA, Colors.red, state.loopA),
          const SizedBox(width: 8),
          if (onAddSection != null) _buildSaveButton(isBothSet),
          const SizedBox(width: 8),
          _buildLoopButton('SET B', state.loopB != null, onSetB, Colors.green, state.loopB),
          const SizedBox(width: 16),
          _buildToggleLoopButton(),
        ],
      ),
    );
  }

  Widget _buildLoopButton(String label, bool active, VoidCallback onPressed, Color color, double? time) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: active ? color.withOpacity(0.3) : const Color(0xFF334155),
        foregroundColor: active ? color : Colors.grey,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: active ? color.withOpacity(0.5) : Colors.transparent),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
          if (time != null)
            Text('${time.toStringAsFixed(1)}s', style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSaveButton(bool enabled) {
    return Container(
      decoration: BoxDecoration(
        gradient: enabled
            ? const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF2563EB)])
            : null,
        color: enabled ? null : const Color(0xFF334155),
        borderRadius: BorderRadius.circular(16),
      ),
      child: IconButton(
        onPressed: enabled ? onAddSection : null,
        icon: const Icon(Icons.save),
        color: enabled ? Colors.white : Colors.grey,
      ),
    );
  }

  Widget _buildToggleLoopButton() {
    return ElevatedButton(
      onPressed: onToggleLoop,
      style: ElevatedButton.styleFrom(
        backgroundColor: state.isLooping ? const Color(0xFF3B82F6) : const Color(0xFF334155),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Row(
        children: [
          Icon(state.isLooping ? Icons.repeat_one : Icons.repeat, size: 20),
          const SizedBox(width: 4),
          Text(
            state.isLooping ? 'ON' : 'OFF',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(onPressed: onStop, icon: const Icon(Icons.stop), iconSize: 24, color: Colors.white54),
        const SizedBox(width: 20),
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF2563EB)]),
            boxShadow: [
              BoxShadow(color: const Color(0xFF3B82F6).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 10)),
            ],
          ),
          child: IconButton(
            onPressed: state.isPlaying ? onPause : onPlay,
            icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
            iconSize: 40,
            color: Colors.white,
            padding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }
}