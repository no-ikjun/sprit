import 'dart:async';

import 'package:flutter/services.dart';
import 'package:sprit/common/util/platform.dart';

typedef TimerCheckpoint = ({Duration elapsed, bool paused});

/// Live Activities are optional. A missing extension or denied request must
/// never block recording, saving, or signing out.
abstract final class ReadingWidgets {
  static const _channel = MethodChannel('sprit/reading-widgets');
  static int _revision = 0;
  static String? _owner;
  static DateTime? _lastRefresh;

  static Future<Object?> _call(String method,
      [Map<String, Object>? args]) async {
    if (!usesUIKit) return null;
    try {
      return await _channel.invokeMethod<Object?>(method, args);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static void account(String? owner) {
    if (!usesUIKit || (owner != null && _owner == owner)) return;
    _owner = owner;
    _revision++;
    _lastRefresh = null;
    unawaited(_call('account', {if (owner != null) 'owner': owner}));
  }

  static Future<TimerCheckpoint?> restore(String id) async {
    final saved = await _call('restore', {'id': id});
    if (saved case {'elapsed': int seconds, 'paused': bool paused}
        when seconds >= 0) {
      return (elapsed: Duration(seconds: seconds), paused: paused);
    }
    return null;
  }

  static void sync({
    required String id,
    required String title,
    required int elapsed,
    required bool running,
    required bool timed,
    required int goal,
    required int firstPage,
  }) {
    if (id.isEmpty) return;
    unawaited(_call('sync', {
      'id': id,
      'title': title,
      'elapsed': elapsed,
      'running': running,
      if (goal > 0) (timed ? 'minutes' : 'pages'): goal,
      if (!timed) 'firstPage': firstPage,
    }));
  }

  static void end([String? id]) {
    unawaited(_call('end', {if (id != null) 'id': id}));
  }

  /// Sunday first, matching the analytics screen. Never replace a good snapshot
  /// with a failed fetch or a response that predates a newer save or logout.
  static Future<void> refresh(Future<List<int>> Function(int weekday) load,
      {DateTime? date, bool force = false}) async {
    if (!usesUIKit || _owner == null) return;
    final now = date ?? DateTime.now();
    final last = _lastRefresh;
    if (!force &&
        last != null &&
        last.day == now.day &&
        now.difference(last).abs() < const Duration(minutes: 1)) {
      return;
    }
    final revision = ++_revision;
    _lastRefresh = null;
    final today = now.weekday % 7;
    try {
      final seconds = await load(now.weekday);
      if (_revision != revision || seconds.length <= today) return;
      final days = <String, int>{};
      for (var i = 0; i <= today; i++) {
        final day = DateTime(now.year, now.month, now.day - today + i);
        days[day.toIso8601String().substring(0, 10)] = seconds[i];
      }
      await _call('summary', {'days': days});
      if (_revision == revision) _lastRefresh = now;
    } on Exception {
      // Retry on the next home refresh.
    }
  }
}
