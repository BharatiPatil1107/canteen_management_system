import 'enums.dart';

class UserModel {
  final String id;
  final String employeeCode;
  final String name;
  final String email;
  final String department;
  final String designation;
  final UserRole role;
  final bool isActive;
  final String dietaryPreference;
  final String phone;

  const UserModel({
    required this.id,
    required this.employeeCode,
    required this.name,
    required this.email,
    required this.department,
    required this.designation,
    required this.role,
    this.isActive = true,
    this.dietaryPreference = 'No Restrictions',
    this.phone = '',
  });

  UserModel copyWith({
    String? id,
    String? employeeCode,
    String? name,
    String? email,
    String? department,
    String? designation,
    UserRole? role,
    bool? isActive,
    String? dietaryPreference,
    String? phone,
  }) {
    return UserModel(
      id: id ?? this.id,
      employeeCode: employeeCode ?? this.employeeCode,
      name: name ?? this.name,
      email: email ?? this.email,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      dietaryPreference: dietaryPreference ?? this.dietaryPreference,
      phone: phone ?? this.phone,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'employeeCode': employeeCode,
        'name': name,
        'email': email,
        'department': department,
        'designation': designation,
        'role': role.name,
        'isActive': isActive,
        'dietaryPreference': dietaryPreference,
        'phone': phone,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        employeeCode: json['employeeCode'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        department: json['department'] as String,
        designation: json['designation'] as String? ?? 'Staff',
        role: UserRole.fromString(json['role'] as String),
        isActive: json['isActive'] as bool? ?? true,
        dietaryPreference:
            json['dietaryPreference'] as String? ?? 'No Restrictions',
        phone: json['phone'] as String? ?? '',
      );
}
