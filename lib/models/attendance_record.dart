class AttendanceRecord {
  final DateTime date;
  final String status; // Present, Absent, Leave, Half Day, Not Marked
  final String? checkIn;
  final String? checkOut;
  final String? workedHours;

  AttendanceRecord({
    required this.date,
    required this.status,
    this.checkIn,
    this.checkOut,
    this.workedHours,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      status: json['status'] ?? 'Not Marked',
      checkIn: json['checkIn'],
      checkOut: json['checkOut'],
      workedHours: json['workedHours'],
    );
  }
}
