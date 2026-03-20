import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String userId;
  final String name;
  final String email;
  final String? photoUrl;
  final String subscriptionPlan;
  final DateTime createdAt;

  const UserEntity({
    required this.userId,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.subscriptionPlan,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        userId,
        name,
        email,
        photoUrl,
        subscriptionPlan,
        createdAt,
      ];
}
