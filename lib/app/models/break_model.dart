class BreakRecord {
  final String? id;
  final String employeeId;
  final String date;
  final String breakStart;
  final String? breakEnd;
  final int? duration; // in minutes
  final String status; // 'active' or 'completed'

  BreakRecord({
    this.id,
    required this.employeeId,
    required this.date,
    required this.breakStart,
    this.breakEnd,
    this.duration,
    required this.status,
  });

  // Convert to JSON for API
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'employee_id': employeeId,
      'date': date,
      'break_start': breakStart,
      if (breakEnd != null) 'break_end': breakEnd,
      if (duration != null) 'duration': duration,
      'status': status,
    };
  }

  // Create from JSON
  factory BreakRecord.fromJson(Map<String, dynamic> json) {
    return BreakRecord(
      id: json['id']?.toString(),
      employeeId: json['employee_id']?.toString() ?? '',
      date: json['date'] ?? '',
      breakStart: json['break_start'] ?? '',
      breakEnd: json['break_end'],
      duration: json['duration'] != null ? int.tryParse(json['duration'].toString()) : null,
      status: json['status'] ?? 'active',
    );
  }

  // Check if break is active
  bool get isActive => status == 'active';

  // Get formatted duration
  String getFormattedDuration() {
    if (duration == null) return '0 min';
    if (duration! < 60) return '$duration min';
    final hours = duration! ~/ 60;
    final mins = duration! % 60;
    return '${hours}h ${mins}m';
  }
}
