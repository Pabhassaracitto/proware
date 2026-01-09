// lib/models/loop_section.dart

/// Difficulty levels for Anki-style spaced repetition
enum SectionDifficulty {
  hard,   // Red - Need more practice
  medium, // Yellow - Getting there
  easy,   // Green - Mastered
  none    // Not rated yet
}

/// Loop section for practice
class LoopSection {
  final String id;
  final double start;
  final double end;
  final String label;
  final int targetRepeats;
  final SectionDifficulty difficulty;
  final DateTime createdAt;
  final String? notes;

  LoopSection({
    required this.id,
    required this.start,
    required this.end,
    required this.label,
    required this.targetRepeats,
    required this.difficulty,
    required this.createdAt,
    this.notes,
  });

  /// Create new section with default values
  factory LoopSection.create({
    required double start,
    required double end,
    String? label,
    int targetRepeats = 5,
  }) {
    return LoopSection(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      start: start,
      end: end,
      label: label ?? 'Section ${start.toStringAsFixed(1)}s',
      targetRepeats: targetRepeats,
      difficulty: SectionDifficulty.none,
      createdAt: DateTime.now(),
    );
  }

  double get duration => end - start;

  bool contains(double time) => time >= start && time <= end;

  LoopSection copyWith({
    String? id,
    double? start,
    double? end,
    String? label,
    int? targetRepeats,
    SectionDifficulty? difficulty,
    DateTime? createdAt,
    String? notes,
  }) {
    return LoopSection(
      id: id ?? this.id,
      start: start ?? this.start,
      end: end ?? this.end,
      label: label ?? this.label,
      targetRepeats: targetRepeats ?? this.targetRepeats,
      difficulty: difficulty ?? this.difficulty,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'start': start,
      'end': end,
      'label': label,
      'targetRepeats': targetRepeats,
      'difficulty': difficulty.toString(),
      'createdAt': createdAt.toIso8601String(),
      'notes': notes,
    };
  }

  factory LoopSection.fromJson(Map<String, dynamic> json) {
    return LoopSection(
      id: json['id'],
      start: json['start'],
      end: json['end'],
      label: json['label'],
      targetRepeats: json['targetRepeats'],
      difficulty: SectionDifficulty.values.firstWhere(
            (e) => e.toString() == json['difficulty'],
        orElse: () => SectionDifficulty.none,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      notes: json['notes'],
    );
  }
}