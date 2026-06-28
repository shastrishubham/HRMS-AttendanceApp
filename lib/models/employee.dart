class Employee {
  final String id;
  final String name;
  final String designation;
  final String department;
  final String email;
  final String phone;
  final String? photoUrl;
  final String? joiningDate;

  Employee({
    required this.id,
    required this.name,
    required this.designation,
    required this.department,
    this.email = '',
    this.phone = '',
    this.photoUrl,
    this.joiningDate,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? 'Unknown',
      designation: json['designation'] ?? '',
      department: json['department'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      photoUrl: json['photoUrl'],
      joiningDate: json['joiningDate'],
    );
  }
}
