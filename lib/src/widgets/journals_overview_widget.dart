import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:my_hub/src/widgets/gymbro_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'journal_constants.dart';
import 'journal_card.dart';
import 'stat_card.dart';
import 'journal_stats_screen.dart';

class JournalsOverviewWidget extends StatefulWidget {
  @override
  State<JournalsOverviewWidget> createState() => _JournalsOverviewWidgetState();
}

class _JournalsOverviewWidgetState extends State<JournalsOverviewWidget> {
  Map<String, dynamic> _journalsStore = {};
  bool _loading = true;
  int? _expandedJournal;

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
    } catch (e) {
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

  int _daysWithJournal(String journalField) {
    var count = 0;
    for (var entry in _journalsStore.values) {
      try {
        final j = (entry as Map<String, dynamic>)[journalField]
            as Map<String, dynamic>?;
        if (j == null) continue;
        final hasAny = j.values.any((v) {
          if (v == null) return false;
          final s = v.toString();
          return s.trim().isNotEmpty;
        });
        if (hasAny) count++;
      } catch (_) {}
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: Colors.indigo));
    }

    final j1Stats = _computeNumericStats(journal1Keys, 'journal1');
    final j2Stats = _computeNumericStats(journal2Keys, 'journal2');
    final j3Stats = _computeTextStats(journal3Keys, 'journal3');

    final j1Days = _daysWithJournal('journal1');
    final j2Days = _daysWithJournal('journal2');
    final j3Days = _daysWithJournal('journal3');

    return Scaffold(
      backgroundColor:
          const Color.fromARGB(255, 49, 49, 49), // lighter gym vibe
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: ListView(
          children: [
            const GymbroHeader(state: 0), // Add animation on top
            const SizedBox(height: 16),

            const Text(
              'Journals',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            JournalCard(
              index: 0,
              title: 'Journal 1',
              subtitle: '$j1Days days recorded',
              icon: iconMap['anger'] ?? Icons.whatshot,
              colors: journalGradients[0],
              expanded: _expandedJournal == 0,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        JournalStatsScreen(journalIndex: 0, title: 'Journal 1'),
                  ),
                );
              },
            ),

            JournalCard(
              index: 1,
              title: 'Journal 2',
              subtitle: '$j2Days days recorded',
              icon: iconMap['pride'] ?? Icons.star,
              colors: journalGradients[1],
              expanded: _expandedJournal == 1,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        JournalStatsScreen(journalIndex: 1, title: 'Journal 2'),
                  ),
                );
              },
            ),

            JournalCard(
              index: 2,
              title: 'Journal 3',
              subtitle: '$j3Days days recorded',
              icon: iconMap['text'] ?? Icons.forum,
              colors: journalGradients[2],
              expanded: _expandedJournal == 2,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        JournalStatsScreen(journalIndex: 2, title: 'Journal 3'),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            if (_expandedJournal != null) ...[
              const Text('Statistics',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (_expandedJournal == 0)
                GridView.count(
                  crossAxisCount:
                      MediaQuery.of(context).size.width > 700 ? 3 : 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (var k in journal1Keys)
                      StatCard(
                          keyName: k,
                          stat: j1Stats[k] ?? {},
                          colors: journalGradients[0],
                          isText: false)
                  ],
                ),
              if (_expandedJournal == 1)
                GridView.count(
                  crossAxisCount:
                      MediaQuery.of(context).size.width > 700 ? 3 : 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (var k in journal2Keys)
                      StatCard(
                          keyName: k,
                          stat: j2Stats[k] ?? {},
                          colors: journalGradients[1],
                          isText: false)
                  ],
                ),
              if (_expandedJournal == 2)
                GridView.count(
                  crossAxisCount:
                      MediaQuery.of(context).size.width > 700 ? 3 : 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (var k in journal3Keys)
                      StatCard(
                          keyName: k,
                          stat: j3Stats[k] ?? {},
                          colors: journalGradients[2],
                          isText: true)
                  ],
                ),
              const SizedBox(height: 12),
            ],

            if (_journalsStore.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text('No journal entries found.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16)),
              ),
          ],
        ),
      ),
    );
  }
}
