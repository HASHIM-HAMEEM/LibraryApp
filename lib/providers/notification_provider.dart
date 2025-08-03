import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class NotificationProvider with ChangeNotifier {
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  
  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  
  NotificationProvider() {
    _loadNotifications();
  }
  
  Future<void> _loadNotifications() async {
    try {
      final box = Hive.box('userBox');
      final notificationsData = box.get('notifications');
      
      if (notificationsData != null && notificationsData is List) {
        _notifications = notificationsData
            .map((data) =>
                AppNotification.fromJson(Map<String, dynamic>.from(data)))
            .toList()
            .reversed
            .toList();
      } else {
        // No notifications data available
        _notifications = [];
      }
      
      _unreadCount =
          _notifications.where((notification) => !notification.isRead).length;
      notifyListeners();
    } catch (e) {
      // Handle error
      print('Error loading notifications: $e');
    }
  }
  
  Future<void> fetchNotifications() async {
    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      
      // In a real app, this would fetch from an API
      // For now, we'll just keep the existing notifications
      // or initialize with an empty list if none exist
      
      // Save to Hive (in case we want to clear notifications)
      final box = Hive.box('userBox');
      await box.put(
          'notifications', _notifications.map((n) => n.toJson()).toList());
      
      _unreadCount =
          _notifications.where((notification) => !notification.isRead).length;
      notifyListeners();
    } catch (e) {
      // Handle error
      print('Error fetching notifications: $e');
    }
  }
  
  Future<void> markAsRead(String notificationId) async {
    final index =
        _notifications.indexWhere((notif) => notif.id == notificationId);
    if (index != -1) {
      _notifications[index] =
          _notifications[index].copyWith(isRead: true);
      
      // Save to Hive
      final box = Hive.box('userBox');
      await box.put(
          'notifications', _notifications.map((n) => n.toJson()).toList());
      
      _unreadCount =
          _notifications.where((notification) => !notification.isRead).length;
      notifyListeners();
    }
  }
  
  Future<void> markAllAsRead() async {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    
    // Save to Hive
    final box = Hive.box('userBox');
    await box.put(
        'notifications', _notifications.map((n) => n.toJson()).toList());
    
    _unreadCount = 0;
    notifyListeners();
  }
  
  Future<void> addNotification(AppNotification notification) async {
    _notifications.insert(0, notification);
    
    if (!notification.isRead) {
      _unreadCount++;
    }
    
    // Save to Hive
    final box = Hive.box('userBox');
    await box.put(
        'notifications', _notifications.map((n) => n.toJson()).toList());
    
    notifyListeners();
  }
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  
  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    required this.isRead,
  });
  
  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: NotificationType.values
          .firstWhere((e) => e.toString() == json['type'],
              orElse: () => NotificationType.general),
      timestamp: DateTime.parse(json['timestamp']),
      isRead: json['is_read'] ?? false,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type.toString(),
      'timestamp': timestamp.toIso8601String(),
      'is_read': isRead,
    };
  }
  
  AppNotification copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}

enum NotificationType { general, subscription, entry, announcement }
