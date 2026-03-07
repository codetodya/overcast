import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

const kOverWindowSeconds = 75;

final countdownProvider =
    StateNotifierProvider.autoDispose<CountdownNotifier, int>(
  (ref) => CountdownNotifier(),
);

class CountdownNotifier extends StateNotifier<int> {
  Timer? _timer;

  CountdownNotifier() : super(kOverWindowSeconds) {
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state > 0) {
        state = state - 1;
      } else {
        _timer?.cancel();
      }
    });
  }

  void reset() {
    _timer?.cancel();
    state = kOverWindowSeconds;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
