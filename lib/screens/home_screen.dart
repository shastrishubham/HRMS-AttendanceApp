import 'package:flutter/material.dart';
import '../models/login_response.dart';
import '../models/attendance_record.dart';
import '../services/attendance_service.dart';

class HomeScreen extends StatefulWidget {
  final LoginResponse user;
  final VoidCallback onMarkAttendance;

  const HomeScreen({
    super.key,
    required this.user,
    required this.onMarkAttendance,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _attendanceService = AttendanceService();

  bool _isLoading = true;
  String? _error;
  AttendanceRecord? _today;

  static const _weekdayNames = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];
  static const _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  void initState() {
    super.initState();
    _loadToday();
  }

  Future<void> _loadToday() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final record = await _attendanceService.getToday(
        compId: widget.user.compId,
        employeeId: widget.user.id,
      );
      setState(() => _today = record);
    } catch (e) {
      setState(() => _error = "Unable to load today's attendance");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Present':
        return Colors.green;
      case 'Absent':
        return Colors.red;
      case 'Leave':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String get _todayLabel {
    final now = DateTime.now();
    return '${_weekdayNames[now.weekday - 1]}, ${now.day} ${_monthNames[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = kToolbarHeight + MediaQuery.of(context).padding.top + 16;

    return RefreshIndicator(
      onRefresh: _loadToday,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, topPadding, 20, 20),
        children: [
          Text(
            'Welcome, ${widget.user.branchName}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(_todayLabel, style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 24),
          _buildStatusCard(),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: widget.onMarkAttendance,
              icon: const Icon(Icons.verified_user_outlined),
              label: const Text('Mark Attendance'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    if (_isLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_error != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(onPressed: _loadToday, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final record = _today;
    final status = record?.status ?? 'Not Marked';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  "Today's Status",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: _statusColor(status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _infoTile(Icons.login, 'Check-in', record?.checkIn ?? '--'),
                ),
                Expanded(
                  child: _infoTile(Icons.logout, 'Check-out', record?.checkOut ?? '--'),
                ),
              ],
            ),
            if (record?.workedHours != null) ...[
              const SizedBox(height: 12),
              _infoTile(Icons.timer_outlined, 'Worked Hours', record!.workedHours!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }
}
