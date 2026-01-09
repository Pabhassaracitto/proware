// lib/screens/studio_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../services/audio_engine.dart';
import '../widgets/scrolling_waveform.dart';
import '../widgets/player_controls.dart';
import '../widgets/loop_manager.dart';
import '../widgets/mini_player.dart';

class StudioScreen extends StatefulWidget {
  const StudioScreen({Key? key}) : super(key: key);

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen> {
  bool _isExpanded = true;
  bool _showLoopManager = false;

  @override
  Widget build(BuildContext context) {
    final audioEngine = context.watch<AudioEngine>();
    final state = audioEngine.state;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF020617), Color(0xFF1E293B)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              if (_isExpanded) _buildExpandedView(audioEngine, state),
              if (!_isExpanded)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: MiniPlayer(
                    state: state,
                    onPlay: audioEngine.play,
                    onPause: audioEngine.pause,
                    onExpand: () => setState(() => _isExpanded = true),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedView(AudioEngine audioEngine, state) {
    return Column(
      children: [
        _buildHeader(audioEngine),
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _showLoopManager
                ? LoopManager(
              sections: state.sections,
              activeSectionId: state.activeSectionId,
              onSelectSection: audioEngine.selectSection,
              onDeleteSection: (id) {},
              onUpdateLabel: (id, label) {},
              onUpdateRepeats: (id, repeats) {},
            )
                : ScrollingWaveform(
              currentTime: state.currentTime,
              duration: state.duration,
              loopA: state.loopA,
              loopB: state.loopB,
              sections: state.sections,
              onSeek: audioEngine.seek,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: PlayerControls(
            state: state,
            onPlay: audioEngine.play,
            onPause: audioEngine.pause,
            onStop: () {
              audioEngine.pause();
              audioEngine.seek(0);
            },
            onSpeedChange: audioEngine.setSpeed,
            onPitchChange: audioEngine.setPitch,
            onSetA: audioEngine.setLoopA,
            onSetB: audioEngine.setLoopB,
            onToggleLoop: audioEngine.toggleLoop,
            onAddSection: () {
              audioEngine.addLoopSection();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Loop section saved!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            onSetDifficulty: audioEngine.setDifficulty,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(AudioEngine audioEngine) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.6),
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.music_note, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PROTONE STUDIO',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  audioEngine.state.fileName.isEmpty
                      ? 'No file loaded'
                      : audioEngine.state.fileName,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                    letterSpacing: 1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _showLoopManager = !_showLoopManager),
            icon: Icon(_showLoopManager ? Icons.waves : Icons.layers),
            color: _showLoopManager ? const Color(0xFF3B82F6) : Colors.white70,
            tooltip: _showLoopManager ? 'Show Waveform' : 'Show Loop Manager',
          ),
          IconButton(
            onPressed: () async {
              final result = await FilePicker.platform.pickFiles(type: FileType.audio);
              if (result != null && result.files.single.path != null) {
                await audioEngine.loadFile(result.files.single.path!);
              }
            },
            icon: const Icon(Icons.folder_open),
            color: Colors.white70,
            tooltip: 'Open Audio File',
          ),
          IconButton(
            onPressed: () => setState(() => _isExpanded = false),
            icon: const Icon(Icons.keyboard_arrow_down),
            color: Colors.white70,
            tooltip: 'Minimize',
          ),
        ],
      ),
    );
  }
}