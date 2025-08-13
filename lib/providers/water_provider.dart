// ignore_for_file: unnecessary_import

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/water_intake.dart';
import '../services/water_service.dart';
import 'package:flutter/material.dart'; // For ChangeNotifier

class WaterProvider extends ChangeNotifier {
  List<WaterIntake> _entries = [];
  int _dailyGoal = 2000; // Default goal in ml
  bool _isLoading = false;
  String? _error;
  
  // Private helper method to set loading state
  void _setLoading(bool isLoading) {
    _isLoading = isLoading;
    notifyListeners();
  }

  // Getters
  List<WaterIntake> get entries => List.unmodifiable(_entries);
  int get dailyGoal => _dailyGoal;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  int get currentIntake => _entries
      .where((entry) => _isSameDay(entry.timestamp, DateTime.now()))
      .fold(0, (sum, entry) => sum + entry.amount);
  
  double get progressPercentage => 
      (currentIntake / _dailyGoal * 100).clamp(0.0, 100.0);
  
  int get remainingAmount => (_dailyGoal - currentIntake).clamp(0, _dailyGoal);
  bool get goalReached => currentIntake >= _dailyGoal;

  // Initialize and load data
  Future<void> initialize() async {
    await loadTodaysData();
  }

  // Load today's water intake data
  Future<void> loadTodaysData() async {
    _setLoading(true);
    _error = null;
    
    try {
      final summary = await WaterService.getTodaysSummary();
      
      // Update with the latest summary data
      _dailyGoal = summary.goal;
      
      // The backend returns history as a list of maps with _id (hour) and amount
      // We'll create a list of WaterIntake objects for the current day
      final now = DateTime.now();
      _entries = summary.history.map((entry) {
        // Create a DateTime for the current day at the specified hour
        final hour = entry['_id'] as int? ?? 0;
        final entryTime = DateTime(now.year, now.month, now.day, hour);
        
        return WaterIntake(
          id: '${now.day}-$hour-${entry['amount']}', // More unique ID
          userId: '',
          amount: (entry['amount'] as num?)?.toInt() ?? 0,
          timestamp: entryTime,
          goal: _dailyGoal,
        );
      }).toList();
      
      _error = null;
    } catch (e) {
      _error = 'Failed to load water data. ${e.toString().replaceAll('Exception: ', '')}';
      if (kDebugMode) {
        print('Error loading water data: $e');
      }
    } finally {
      _setLoading(false);
    }
  }

  // Add water intake
  Future<void> addWaterIntake(int amount) async {
    _setLoading(true);
    _error = null;
    
    try {
      // Client-side validation
      if (amount <= 0) {
        throw Exception('Amount must be greater than 0ml');
      }
      if (amount > 1000) {
        throw Exception('Maximum single entry is 1000ml');
      }
      
      await WaterService.addWaterIntake(amount);
      // Optimistically update the UI
      final now = DateTime.now();
      final newEntry = WaterIntake(
        id: '${now.millisecondsSinceEpoch}',
        userId: '', // Will be set by backend
        amount: amount,
        timestamp: now,
        goal: _dailyGoal,
      );
      
      _entries = [..._entries, newEntry];
      notifyListeners();
      
      // Then sync with server
      await loadTodaysData();
      
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Update daily water goal
  Future<void> updateDailyGoal(int goal) async {
    _setLoading(true);
    _error = null;
    
    try {
      // Client-side validation
      if (goal < 500) {
        throw Exception('Goal must be at least 500ml');
      }
      if (goal > 10000) {
        throw Exception('Maximum daily goal is 10,000ml (10L)');
      }
      
      // Optimistically update the UI
      _dailyGoal = goal;
      notifyListeners();
      
      // Then sync with server
      await WaterService.updateDailyGoal(goal);
      
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Load historical data
  Future<List<Map<String, dynamic>>> getHistory({String period = 'week'}) async {
    _setLoading(true);
    try {
      final history = await WaterService.getHistory(period: period);
      _error = null;
      return history;
    } catch (e) {
      _error = 'Failed to load history: $e';
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Helper methods
  String getMotivationalMessage() {
    if (_isLoading) return 'Loading...';
    if (_error != null) return 'Error: $_error';
    
    final percentage = progressPercentage;
    if (percentage >= 100) return "Excellent! You've reached your goal! 🎉";
    if (percentage >= 75) return "Great job! Almost there! 💪";
    if (percentage >= 50) return "You're doing well! Keep it up! 👍";
    if (percentage >= 25) return "Good start! Let's keep going! 💧";
    return "Time to hydrate! Your body needs water! 🌊";
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
}