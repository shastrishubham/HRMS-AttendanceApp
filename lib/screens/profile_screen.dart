import 'package:flutter/material.dart';
import '../models/login_response.dart';
import '../models/employee.dart';
import '../services/employee_service.dart';

class ProfileScreen extends StatefulWidget {
  final LoginResponse user;

  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _employeeService = EmployeeService();

  bool _isLoading = true;
  String? _error;
  Employee? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final profile = await _employeeService.getProfile(
        compId: widget.user.compId,
        employeeId: widget.user.id,
      );
      setState(() => _profile = profile);
    } catch (e) {
      setState(() => _error = 'Unable to load profile details');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = kToolbarHeight + MediaQuery.of(context).padding.top + 16;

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
            TextButton(onPressed: _loadProfile, child: const Text('Retry')),
          ],
        ),
      );
    }

    final profile = _profile;

    return RefreshIndicator(
      onRefresh: _loadProfile,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, topPadding, 20, 20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: Colors.indigo.shade100,
              backgroundImage: profile?.photoUrl != null
                  ? NetworkImage(profile!.photoUrl!)
                  : null,
              child: profile?.photoUrl == null
                  ? Text(
                      (profile?.name.isNotEmpty ?? false)
                          ? profile!.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(fontSize: 36),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              profile?.name ?? 'Employee #${widget.user.id}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          if (profile?.designation.isNotEmpty ?? false)
            Center(
              child: Text(profile!.designation, style: TextStyle(color: Colors.grey.shade600)),
            ),
          const SizedBox(height: 24),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Work Details', style: TextStyle(fontWeight: FontWeight.bold)),
                  const Divider(),
                  _detailRow(Icons.apartment, 'Company', widget.user.companyName),
                  _detailRow(
                    Icons.location_on_outlined,
                    'Branch',
                    '${widget.user.branchName} (${widget.user.branchCode})',
                  ),
                  if (profile?.department.isNotEmpty ?? false)
                    _detailRow(Icons.groups_outlined, 'Department', profile!.department),
                  if (profile?.joiningDate != null)
                    _detailRow(Icons.calendar_today_outlined, 'Joined', profile!.joiningDate!),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Contact', style: TextStyle(fontWeight: FontWeight.bold)),
                  const Divider(),
                  _detailRow(
                    Icons.email_outlined,
                    'Email',
                    (profile?.email.isNotEmpty ?? false) ? profile!.email : '--',
                  ),
                  _detailRow(
                    Icons.phone_outlined,
                    'Phone',
                    (profile?.phone.isNotEmpty ?? false) ? profile!.phone : '--',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          SizedBox(
            width: 90,
            child: Text(label, style: TextStyle(color: Colors.grey.shade600)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
