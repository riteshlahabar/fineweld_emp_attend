class Attendance {
  final String? status;
  final String? locationIn;
  final String? locationOut;
  final String? clockIn;
  final String? clockOut;
  final String? date;

  Attendance({
    this.status,
    this.locationIn,
    this.locationOut,
    this.clockIn,
    this.clockOut,
    this.date,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) => Attendance(
        status: json['status'] as String?,
        locationIn: json['location_in'] as String?,
        locationOut: json['location_out'] as String?,
        clockIn: json['clock_in'] as String?,
        clockOut: json['clock_out'] as String?,
        date: json['date'] as String?,
      );
}
