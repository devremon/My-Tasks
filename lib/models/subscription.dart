import 'package:hive_flutter/hive_flutter.dart';
part 'subscription.g.dart';

@HiveType(typeId: 2)
class Subscription {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String planType; 

  @HiveField(2)
  final DateTime startDate;

  @HiveField(3)
  final DateTime expiryDate;

  @HiveField(4)
  final double amount;

  @HiveField(5)
  final bool isActive;

  Subscription({
    required this.id,
    required this.planType,
    required this.startDate,
    required this.expiryDate,
    required this.amount,
    required this.isActive,
  });
  bool get isValid => isActive && expiryDate.isAfter(DateTime.now());
}