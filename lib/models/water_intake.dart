class WaterIntake {
  final String id;
  final String userId;
  final int amount; // in ml
  final DateTime timestamp;
  final int goal; // daily goal in ml

  WaterIntake({
    required this.id,
    required this.userId,
    required this.amount,
    required this.timestamp,
    this.goal = 2000,
  });

  factory WaterIntake.fromJson(Map<String, dynamic> json) {
    return WaterIntake(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      amount: json['amount']?.toInt() ?? 0,
      timestamp: json['timestamp'] != null 
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      goal: json['goal']?.toInt() ?? 2000,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'goal': goal,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

class WaterIntakeSummary {
  final int total;
  final int goal;
  final int percentage;
  final List<Map<String, dynamic>> history;

  WaterIntakeSummary({
    required this.total,
    required this.goal,
    required this.percentage,
    required this.history,
  });

  factory WaterIntakeSummary.fromJson(Map<String, dynamic> json) {
    return WaterIntakeSummary(
      total: json['total']?.toInt() ?? 0,
      goal: json['goal']?.toInt() ?? 2000,
      percentage: json['percentage']?.toInt() ?? 0,
      history: List<Map<String, dynamic>>.from(json['history'] ?? []),
    );
  }
}
