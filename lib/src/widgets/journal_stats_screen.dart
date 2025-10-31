import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'journal_constants.dart';
import 'stat_card.dart';

class JournalStatsScreen extends StatefulWidget {
  final int journalIndex; // 0,1,2
  final String title;

  const JournalStatsScreen({
    required this.journalIndex,
    required this.title,
    Key? key,
  }) : super(key: key);

  @override
  State<JournalStatsScreen> createState() => _JournalStatsScreenState();
}

class _JournalStatsScreenState extends State<JournalStatsScreen> {
  Map<String, dynamic> _journalsStore = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStore();
  }

  Future<void> _loadStore() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('journals') ?? '{}';
    try {
      _journalsStore = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      _journalsStore = {};
    }
    setState(() => _loading = false);
  }

  Map<String, Map<String, dynamic>> _computeNumericStats(
      List<String> keys, String journalField) {
    final stats = <String, Map<String, dynamic>>{};
    for (var k in keys) {
      stats[k] = {
        'count': 0,
        'sum': 0.0,
        'avg': null,
        'lastValue': null,
        'lastDate': null
      };
    }

    final dates = _journalsStore.keys.toList()..sort();
    for (var date in dates) {
      final entry = _journalsStore[date] as Map<String, dynamic>?;
      if (entry == null) continue;
      final j = entry[journalField] as Map<String, dynamic>?;
      if (j == null) continue;
      for (var k in keys) {
        final v = j[k];
        if (v == null) continue;
        final n = (v is num) ? v.toDouble() : double.tryParse(v.toString());
        if (n == null) continue;
        stats[k]!['count'] = stats[k]!['count'] + 1;
        stats[k]!['sum'] = stats[k]!['sum'] + n;
        stats[k]!['lastValue'] = n;
        stats[k]!['lastDate'] = date;
      }
    }

    for (var k in keys) {
      final s = stats[k]!;
      final c = s['count'] as int;
      s['avg'] = c > 0 ? (s['sum'] as double) / c : null;
    }

    return stats;
  }

  Map<String, Map<String, dynamic>> _computeTextStats(
      List<String> keys, String journalField) {
    final stats = <String, Map<String, dynamic>>{};
    for (var k in keys) {
      stats[k] = {'count': 0, 'lastText': null, 'lastDate': null};
    }

    final dates = _journalsStore.keys.toList()..sort();
    for (var date in dates) {
      final entry = _journalsStore[date] as Map<String, dynamic>?;
      if (entry == null) continue;
      final j = entry[journalField] as Map<String, dynamic>?;
      if (j == null) continue;
      for (var k in keys) {
        final v = j[k];
        if (v == null) continue;
        final s = v.toString();
        if (s.trim().isEmpty) continue;
        stats[k]!['count'] = stats[k]!['count'] + 1;
        stats[k]!['lastText'] = s;
        stats[k]!['lastDate'] = date;
      }
    }

    return stats;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.indigo)),
      );
    }

    // choose keys/gradients/field by journalIndex
    final int idx = widget.journalIndex;
    final List<String> keys = (idx == 0)
        ? journal1Keys
        : (idx == 1)
            ? journal2Keys
            : journal3Keys;
    final colors = journalGradients[idx];
    final field = (idx == 0)
        ? 'journal1'
        : (idx == 1)
            ? 'journal2'
            : 'journal3';

    final numeric = (idx == 2) ? false : true;
    final stats = numeric
        ? _computeNumericStats(keys, field)
        : _computeTextStats(keys, field);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style:
              TextStyle(color: Color(0xFF1C1C2A), fontWeight: FontWeight.bold),
        ),
        // use the journal's gradient primary color for the AppBar
        backgroundColor: colors.first,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.title} statistics',
                style: const TextStyle(
                    color: Color(0xFF1C1C2A),
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width > 700 ? 3 : 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                children: [
                  for (var k in keys)
                    StatCard(
                      keyName: k,
                      stat: stats[k] ?? {},
                      colors: colors,
                      isText: !numeric,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
