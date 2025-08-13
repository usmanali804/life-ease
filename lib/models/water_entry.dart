import 'package:uuid/uuid.dart';

class WaterEntry {
  final String id;
  final int amount;
  final DateTime timestamp;

  WaterEntry({
    String? id,
    required this.amount,
    DateTime? timestamp,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory WaterEntry.fromJson(Map<String, dynamic> json) {
    return WaterEntry(
      id: json['id'],
      amount: json['amount'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}