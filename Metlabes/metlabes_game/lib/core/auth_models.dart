import 'package:equatable/equatable.dart';

/// Authentication Models

class AppUser extends Equatable {
  final String id;
  final String email;
  final String name;
  final bool isAdmin;

  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    this.isAdmin = false,
  });

  AppUser copyWith({
    String? id,
    String? email,
    String? name,
    bool? isAdmin,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'isAdmin': isAdmin,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      isAdmin: json['isAdmin'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id, email, name, isAdmin];
}
