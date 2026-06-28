import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/employee.dart';
import 'api_config.dart';

// Endpoints below are not yet implemented on the Flask backend — this is the
// contract the UI expects. Coordinate with backend before merging this branch.
class EmployeeService {
  Future<List<Employee>> search({
    required String compId,
    required String query,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/employees/search').replace(
      queryParameters: {'compId': compId, 'query': query},
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Employee.fromJson(e)).toList();
    }
    throw Exception('Search failed (${response.statusCode})');
  }

  Future<Employee> getProfile({
    required String compId,
    required String employeeId,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/employees/profile').replace(
      queryParameters: {'compId': compId, 'employeeId': employeeId},
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return Employee.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to load profile (${response.statusCode})');
  }
}
