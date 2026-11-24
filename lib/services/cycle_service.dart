import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'notification_service.dart';

class CycleService {
  static const int defaultCycleLength = 28;
  static const int defaultPeriodLength = 5;

  static int getCycleDayForDate(DateTime targetDate, DateTime lastPeriodDate) {
    final target = DateTime(targetDate.year, targetDate.month, targetDate.day);
    final periodStart = DateTime(lastPeriodDate.year, lastPeriodDate.month, lastPeriodDate.day);
    
    final difference = target.difference(periodStart).inDays;
    if (difference < 0) {
      final rem = difference % defaultCycleLength;
      return rem == 0 ? 1 : defaultCycleLength + rem + 1;
    }
    return (difference % defaultCycleLength) + 1;
  }

  static int getCurrentCycleDay(DateTime lastPeriodDate) {
    return getCycleDayForDate(DateTime.now(), lastPeriodDate);
  }

  static String getPhaseForDay(int day) {
    if (day <= defaultPeriodLength) {
      return 'Menstruation';
    } else if (day <= 12) {
      return 'Follicular\nPhase';
    } else if (day <= 16) {
      return 'Ovulation\nPhase';
    } else {
      return 'Luteal\nPhase';
    }
  }

  static Color getPhaseColor(int day) {
    if (day <= defaultPeriodLength) {
      return const Color(0xFFE53935);
    } else if (day <= 12) {
      return const Color(0xFF4CAF50);
    } else if (day <= 16) {
      return const Color(0xFF2196F3);
    } else {
      return const Color(0xFFFFC107);
    }
  }

  static bool isPeriodDay(DateTime targetDate, DateTime lastPeriodDate) {
    final int cycleDay = getCycleDayForDate(targetDate, lastPeriodDate);
    return cycleDay >= 1 && cycleDay <= defaultPeriodLength;
  }

  static String getEnergyStatus(int day) {
    if (day <= defaultPeriodLength) return 'Rest & Restore';
    if (day <= 12) return 'High Energy';
    if (day <= 16) return 'Peak Energy';
    return 'Calming Energy';
  }

  static int getDaysUntilNextPeriod(DateTime lastPeriodDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final periodStart = DateTime(lastPeriodDate.year, lastPeriodDate.month, lastPeriodDate.day);

    final daysSinceStart = today.difference(periodStart).inDays;
    final daysInCurrentCycle = daysSinceStart % defaultCycleLength;
    final remaining = defaultCycleLength - daysInCurrentCycle;
    return remaining == 0 ? defaultCycleLength : remaining;
  }

  // LOG PERIOD START STRICTLY FOR CURRENT AUTH USER
  static Future<void> logPeriodStart(DateTime selectedDate) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    
    await docRef.set({
      'cycle': {
        'lastPeriodDate': Timestamp.fromDate(selectedDate),
        'cycleLength': defaultCycleLength,
        'periodLength': defaultPeriodLength,
        'updatedAt': FieldValue.serverTimestamp(),
      }
    }, SetOptions(merge: true));

    await docRef.collection('period_history').add({
      'startDate': Timestamp.fromDate(selectedDate),
      'createdAt': FieldValue.serverTimestamp(),
    });

    await NotificationService.showCurrentPhaseNotification(selectedDate);
    await NotificationService.scheduleCycleNotifications(selectedDate);
  }

  // FETCH PERIOD DATE STRICTLY FOR CURRENT AUTH USER
  static Future<DateTime?> fetchLastPeriodDate() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        if (data['cycle'] != null && data['cycle']['lastPeriodDate'] != null) {
          final Timestamp ts = data['cycle']['lastPeriodDate'];
          final DateTime lastDate = ts.toDate();

          await NotificationService.scheduleCycleNotifications(lastDate);

          return lastDate;
        }
      }
    } catch (e) {
      debugPrint("Error fetching cycle log: $e");
    }
    return null;
  }
}