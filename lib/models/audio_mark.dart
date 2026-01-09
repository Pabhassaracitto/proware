/// Model for audio bookmarks/markers
class AudioMark {
  final String id;
  final double time; // Position in seconds
  final String label;
  final DateTime createdAt;
  final String? color; // Optional color hex

  AudioMark({
    required this.id,
    required this.time,
    required this.label,
    required this.createdAt,
    this.color,
  });

  factory AudioMark.create({
    required double time,
    String? label,
  }) {
    return AudioMark(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      time: time,
      label: label ?? 'Mark ${time.toStringAsFixed(1)}s',
      createdAt: DateTime.now(),
    );
  }

  AudioMark copyWith({
    String? id,
    double? time,
    String? label,
    DateTime? createdAt,
    String? color,
  }) {
    return AudioMark(
      id: id ?? this.id,
      time: time ?? this.time,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
      color: color ?? this.color,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'time': time,
      'label': label,
      'createdAt': createdAt.toIso8601String(),
      'color': color,
    };
  }

  factory AudioMark.fromJson(Map<String, dynamic> json) {
    return AudioMark(
      id: json['id'],
      time: json['time'],
      label: json['label'],
      createdAt: DateTime.parse(json['createdAt']),
      color: json['color'],
    );
  }
}