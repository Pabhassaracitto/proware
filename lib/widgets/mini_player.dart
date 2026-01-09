// lib/widgets/mini_player.dart
import 'package:flutter/material.dart';
import '../models/audio_state.dart';

class MiniPlayer extends StatelessWidget {
  final AudioState state;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onExpand;

  const MiniPlayer({
    Key? key,
    required this.state,
    required this.onPlay,
    required this.onPause,
    required this.onExpand,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (state.fileName.isEmpty) return const SizedBox.shrink();

    final progress = state.duration > 0
        ? state.currentTime / state.duration
        : 0.0;

    return GestureDetector(
      onTap: onExpand,
      child: Container(
        height: 72,
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Progress bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.white.withOpacity(0.05),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF3B82F6)),
                  minHeight: 3,
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Album art placeholder
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      state.isPlaying ? Icons.graphic_eq : Icons.music_note,
                      color: const Color(0xFF3B82F6),
                      size: 24,
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Track info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          state.fileName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              'Speed: ${state.speed.toStringAsFixed(2)}x',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Pitch: ${state.pitch > 0 ? '+' : ''}${state.pitch}',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ✅ SỬA LỖI: Bỏ tham số (e)
                  GestureDetector(
                    onTap: () {
                      // Ngăn sự kiện lan ra ngoài
                      state.isPlaying ? onPause() : onPlay();
                    },
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
                        ),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        state.isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  const Icon(
                    Icons.keyboard_arrow_up,
                    color: Color(0xFF64748B),
                    size: 20,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

