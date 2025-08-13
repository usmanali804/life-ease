import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/water_intake.dart';

class WaterService {
  static const String _waterEntriesKey = 'water_entries';
  static const String _waterGoalKey = 'water_goal';
  static const int _defaultDailyGoal = 2000; // Default goal in ml
  
  // Get today's water intake summary
  static Future<WaterIntakeSummary> getTodaysSummary() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      
      // Get saved entries
      final entriesJson = prefs.getStringList(_waterEntriesKey) ?? [];
      final entries = entriesJson
          .map((e) => json.decode(e) as Map<String, dynamic>)
          .map((map) => WaterIntake.fromJson(map))
          .toList();
          
      // Filter entries for today
      final todayEntries = entries.where((entry) => 
        entry.timestamp.year == now.year &&
        entry.timestamp.month == now.month &&
        entry.timestamp.day == now.day
      ).toList();
      
      // Group by hour
      final hourlyTotals = <int, int>{};
      for (var entry in todayEntries) {
        final hour = entry.timestamp.hour;
        hourlyTotals[hour] = (hourlyTotals[hour] ?? 0) + entry.amount;
      }
      
      // Convert to list of maps
      final history = hourlyTotals.entries.map((e) => {
        '_id': e.key,
        'amount': e.value,
      }).toList();
      
      // Get or set default goal
      final goal = prefs.getInt(_waterGoalKey) ?? _defaultDailyGoal;
      
      final total = todayEntries.fold(0, (sum, entry) => sum + entry.amount);
      return WaterIntakeSummary(
        total: total,
        goal: goal,
        percentage: (total / goal * 100).round(),
        history: history,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error in getTodaysSummary: $e');
      }
      rethrow;
    }
  }

  // Add water intake
  static Future<Map<String, dynamic>> addWaterIntake(int amount) async {
    try {
      // Client-side validation
      if (amount <= 0) {
        throw Exception('Amount must be greater than 0ml');
      }
      if (amount > 1000) {
        throw Exception('Maximum single entry is 1000ml');
      }
      
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      
      // Create new entry
      final newEntry = WaterIntake(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'local_user',
        amount: amount,
        timestamp: now,
        goal: prefs.getInt(_waterGoalKey) ?? _defaultDailyGoal,
      );
      
      // Save to local storage
      final entries = prefs.getStringList(_waterEntriesKey) ?? [];
      entries.add(json.encode(newEntry.toJson()));
      await prefs.setStringList(_waterEntriesKey, entries);
      
      return newEntry.toJson();
    } catch (e) {
      if (kDebugMode) {
        print('Error in addWaterIntake: $e');
      }
      rethrow;
    }
  }

  // Update daily water goal
  static Future<void> updateDailyGoal(int goal) async {
    try {
      // Client-side validation
      if (goal < 500) {
        throw Exception('Goal must be at least 500ml');
      }
      if (goal > 10000) {
        throw Exception('Maximum daily goal is 10,000ml (10L)');
      }
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_waterGoalKey, goal);
    } catch (e) {
      if (kDebugMode) {
        print('Error in updateDailyGoal: $e');
      }
      rethrow;
    }
  }

  // Get water intake history
  static Future<List<Map<String, dynamic>>> getHistory({String period = 'week'}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      
      // Get saved entries
      final entriesJson = prefs.getStringList(_waterEntriesKey) ?? [];
      final entries = entriesJson
          .map((e) => json.decode(e) as Map<String, dynamic>)
          .map((map) => WaterIntake.fromJson(map))
          .toList();
      
      // Filter by period
      final cutoffDate = period == 'week' 
          ? now.subtract(const Duration(days: 7))
          : now.subtract(const Duration(days: 30));
          
      final filteredEntries = entries.where((entry) => 
        entry.timestamp.isAfter(cutoffDate)
      ).toList();
      
      // Group by date
      final dailyTotals = <DateTime, int>{};
      for (var entry in filteredEntries) {
        final date = DateTime(
          entry.timestamp.year, 
          entry.timestamp.month, 
          entry.timestamp.day
        );
        dailyTotals[date] = (dailyTotals[date] ?? 0) + entry.amount;
      }
      
      // Convert to list of maps
      return dailyTotals.entries.map((e) => {
        'date': e.key.toIso8601String(),
        'amount': e.value,
      }).toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error in getHistory: $e');
      }
      rethrow;
    }
  }
}
