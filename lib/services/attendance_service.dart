import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/attendance_record.dart';
import 'api_config.dart';

// Endpoints below are not yet implemented on the Flask backend — this is the
// contract the UI expects. Coordinate with backend before merging this branch.
class AttendanceService {
  Future<AttendanceRecord> getToday({
    required String compId,
    required String employeeId,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/attendance/today').replace(
      queryParameters: {'compId': compId, 'employeeId': employeeId},
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return AttendanceRecord.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to load today\'s attendance (${response.statusCode})');
  }

  Future<List<AttendanceRecord>> getHistory({
    required String compId,
    required String employeeId,
    required int month,
    required int year,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/attendance/history').replace(
      queryParameters: {
        'compId': compId,
        'employeeId': employeeId,
        'month': month.toString(),
        'year': year.toString(),
      },
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => AttendanceRecord.fromJson(e)).toList();
    }
    throw Exception('Failed to load attendance history (${response.statusCode})');
  }
}
