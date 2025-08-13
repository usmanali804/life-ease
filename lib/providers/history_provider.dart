import 'package:flutter/material.dart';
import '../models/history_item.dart';
import '../services/mongo_service.dart';

class HistoryProvider extends ChangeNotifier {
  final MongoService _mongoService = MongoService();
  List<HistoryItem> _historyItems = [];
  String _searchTerm = '';
  HistoryItemType? _filterType;
  bool _sortNewest = true;
  bool _isLoading = false;
  String? _error;
  
  List<HistoryItem> get historyItems => _filteredItems;
  String get searchTerm => _searchTerm;
  HistoryItemType? get filterType => _filterType;
  bool get sortNewest => _sortNewest;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  List<HistoryItem> get _filteredItems {
    try {
      var items = _historyItems.where((item) {
        final matchesSearch = _searchTerm.isEmpty ||
            item.content.toLowerCase().contains(_searchTerm.toLowerCase()) ||
            (item.filename?.toLowerCase().contains(_searchTerm.toLowerCase()) ?? false);
        
        final matchesFilter = _filterType == null || item.type == _filterType;
        
        return matchesSearch && matchesFilter;
      }).toList();
      
      items.sort((a, b) {
        return _sortNewest
            ? b.timestamp.compareTo(a.timestamp)
            : a.timestamp.compareTo(b.timestamp);
      });
      
      return items;
    } catch (e) {
      _error = 'Error filtering items: $e';
      notifyListeners();
      return [];
    }
  }
  
  Future<void> initialize() async {
    await _loadHistoryItems();
  }
  
  void setAuthToken(String token) {
    _mongoService.setAuthToken(token);
  }
  
  Future<void> _loadHistoryItems() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();
      
      _historyItems = await _mongoService.getHistoryItems();
    } catch (e) {
      _error = 'Failed to load history: $e';
      _historyItems = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> addHistoryItem(HistoryItem item) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();
      
      final newItem = await _mongoService.addHistoryItem(item);
      _historyItems.add(newItem);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to add history item: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> deleteHistoryItem(String id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();
      
      await _mongoService.deleteHistoryItem(id);
      _historyItems.removeWhere((item) => item.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete history item: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> clearAllHistory() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();
      
      // You might want to implement a bulk delete endpoint in your API
      for (var item in _historyItems) {
        await _mongoService.deleteHistoryItem(item.id);
      }
      
      _historyItems.clear();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear history: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void setSearchTerm(String term) {
    _searchTerm = term;
    notifyListeners();
  }
  
  void setFilterType(HistoryItemType? type) {
    _filterType = type;
    notifyListeners();
  }
  
  void setSortOrder(bool newest) {
    _sortNewest = newest;
    notifyListeners();
  }
  
  int get totalItems => _historyItems.length;
  int get ocrItems => _historyItems.where((item) => item.type == HistoryItemType.ocr).length;
  int get speechItems => _historyItems.where((item) => item.type == HistoryItemType.speech).length;
}