import 'package:flutter/foundation.dart';

/// User role in the igotuu app
enum UserRole {
  customer,
  worker,
}

/// Represents an authenticated user (mocked without remote database)
@immutable
class AuthUser {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final String trade; // For worker: Plumber, Electrician, Carpenter, Mechanic
  final String phone;
  final bool isOnline;

  const AuthUser({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.trade = 'Plumber',
    this.phone = '+91 98421 55432',
    this.isOnline = true,
  });

  bool get isWorker => role == UserRole.worker;
  bool get isCustomer => role == UserRole.customer;

  AuthUser copyWith({
    String? id,
    String? email,
    String? name,
    UserRole? role,
    String? trade,
    String? phone,
    bool? isOnline,
  }) {
    return AuthUser(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      trade: trade ?? this.trade,
      phone: phone ?? this.phone,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role.name,
      'trade': trade,
      'phone': phone,
      'isOnline': isOnline,
    };
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String? ?? 'user-1',
      email: json['email'] as String? ?? 'user@gmail.com',
      name: json['name'] as String? ?? 'User',
      role: json['role'] == 'worker' ? UserRole.worker : UserRole.customer,
      trade: json['trade'] as String? ?? 'Plumber',
      phone: json['phone'] as String? ?? '+91 98421 55432',
      isOnline: json['isOnline'] as bool? ?? true,
    );
  }
}
