import 'package:flutter/material.dart';
import '../models/login_response.dart';
import '../models/attendance_record.dart';
import '../services/attendance_service.dart';

class HistoryScreen extends StatefulWidget {
  final LoginResponse user;

  const HistoryScreen({super.key, required this.user});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _attendanceService = AttendanceService();

  late DateTime _selectedMonth;
  bool _isLoading = true;
  String? _error;
  List<AttendanceRecord> _records = [];

  static const _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final records = await _attendanceService.getHistory(
        compId: widget.user.compId,
        employeeId: widget.user.id,
        month: _selectedMonth.month,
        year: _selectedMonth.year,
      );
      records.sort((a, b) => b.date.compareTo(a.date));
      setState(() => _records = records);
    } catch (e) {
      setState(() => _error = 'Unable to load attendance history');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    });
    _loadHistory();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Present':
        return Colors.green;
      case 'Absent':
        return Colors.red;
      case 'Leave':
        return Colors.orange;
      case 'Half Day':
        return Colors.blueGrey;
      default:
        return Colors.grey;
    }
  }

  int _countByStatus(String status) =>
      _records.where((r) => r.status == status).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance History')),
      body: Column(
        children: [
          _buildMonthSelector(),
          if (!_isLoading && _error == null) _buildSummaryRow(),
          const Divider(height: 1),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeMonth(-1),
          ),
          Text(
            '${_monthNames[_selectedMonth.month - 1]} ${_selectedMonth.year}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _changeMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _summaryChip('Present', _countByStatus('Present'), Colors.green),
          const SizedBox(width: 8),
          _summaryChip('Absent', _countByStatus('Absent'), Colors.red),
          const SizedBox(width: 8),
          _summaryChip('Leave', _countByStatus('Leave'), Colors.orange),
        ],
      ),
    );
  }

  Widget _summaryChip(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16),
            ),
            Text(label, style: TextStyle(fontSize: 12, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            TextButton(onPressed: _loadHistory, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_records.isEmpty) {
      return const Center(child: Text('No attendance records for this month'));
    }

    return RefreshIndicator(
      onRefresh: _loadHistory,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _records.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final record = _records[index];
          return Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _statusColor(record.status).withOpacity(0.15),
                child: Text(
                  '${record.date.day}',
                  style: TextStyle(color: _statusColor(record.status), fontWeight: FontWeight.bold),
                ),
              ),
              title: Text('${record.date.day}/${record.date.month}/${record.date.year}'),
              subtitle: Text(
                record.checkIn != null
                    ? 'In: ${record.checkIn}   Out: ${record.checkOut ?? '--'}'
                    : 'No check-in recorded',
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor(record.status).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  record.status,
                  style: TextStyle(
                    color: _statusColor(record.status),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
