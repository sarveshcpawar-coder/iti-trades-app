import 'dart:convert';

import 'package:flutter/services.dart';

import 'register.dart';

final _cache = <String, List<SplitDay>>{};

/// The day-wise split-up of a trade (240 days for Plumber), for the diary.
/// Trades without one yet get an empty list.
Future<List<SplitDay>> loadSplitUp(String tradeId) async {
  if (_cache[tradeId] case final c?) return c;
  try {
    final raw = await rootBundle.loadString('assets/diary/$tradeId.json');
    final list = [
      for (final j in jsonDecode(raw) as List)
        SplitDay(
          week: j['w'] as int,
          practical: j['p'] as String,
          theory: j['t'] as String,
        ),
    ];
    return _cache[tradeId] = list;
  } catch (_) {
    return _cache[tradeId] = const [];
  }
}
