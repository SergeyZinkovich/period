import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/date_service.dart';

class CurrentDateNotifier extends StateNotifier<DateTime> with WidgetsBindingObserver {
  Timer? _midnightTimer;
  final bool enableTimer;

  CurrentDateNotifier({this.enableTimer = true}) : super(DateService.today()) {
    if (enableTimer) {
      WidgetsBinding.instance.addObserver(this);
      _scheduleMidnightTimer();
    }
  }

  void checkAndUpdateDate() {
    final nowToday = DateService.today();
    if (state != nowToday) {
      state = nowToday;
    }
    if (enableTimer) {
      _scheduleMidnightTimer();
    }
  }

  void _scheduleMidnightTimer() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1, 0, 0, 5);
    final duration = nextMidnight.difference(now);

    _midnightTimer = Timer(duration, () {
      checkAndUpdateDate();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && enableTimer) {
      checkAndUpdateDate();
    }
  }

  @override
  void dispose() {
    if (enableTimer) {
      WidgetsBinding.instance.removeObserver(this);
    }
    _midnightTimer?.cancel();
    _midnightTimer = null;
    super.dispose();
  }
}

final currentDateProvider = StateNotifierProvider<CurrentDateNotifier, DateTime>((ref) {
  return CurrentDateNotifier();
});
