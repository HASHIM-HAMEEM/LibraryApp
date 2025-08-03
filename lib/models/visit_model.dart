class Visit {
  final String id;
  final DateTime entryTime;
  final DateTime? exitTime;
  final Duration duration;
  
  Visit({
    required this.id,
    required this.entryTime,
    this.exitTime,
    required this.duration,
  });
  
  factory Visit.fromJson(Map<String, dynamic> json) {
    return Visit(
      id: json['id'] ?? '',
      entryTime: DateTime.parse(json['entry_time']),
      exitTime: json['exit_time'] != null
          ? DateTime.parse(json['exit_time'])
          : null,
      duration: Duration(milliseconds: json['duration'] ?? 0),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'entry_time': entryTime.toIso8601String(),
      'exit_time': exitTime?.toIso8601String(),
      'duration': duration.inMilliseconds,
    };
  }
  
  Visit copyWith({
    String? id,
    DateTime? entryTime,
    DateTime? exitTime,
    Duration? duration,
  }) {
    return Visit(
      id: id ?? this.id,
      entryTime: entryTime ?? this.entryTime,
      exitTime: exitTime ?? this.exitTime,
      duration: duration ?? this.duration,
    );
  }
  
  bool get isActive => exitTime == null;
}
