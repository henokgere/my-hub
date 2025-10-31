import 'package:flutter/material.dart';
import 'journal_constants.dart';

class StatCard extends StatelessWidget {
  final String keyName;
  final Map<String, dynamic> stat;
  final List<Color> colors;
  final bool isText;

  const StatCard({
    required this.keyName,
    required this.stat,
    required this.colors,
    required this.isText,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final icon = iconMap[keyName] ?? Icons.note;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: colors.last.withOpacity(0.25), blurRadius: 6, offset: Offset(0, 3))],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(radius: 18, backgroundColor: Colors.white.withOpacity(0.2), child: Icon(icon, color: Colors.white, size: 20)),
          const SizedBox(width: 8),
          Expanded(child: Text(keyName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 8),
        if (!isText) ...[
          Text('Count: ${stat['count']}', style: const TextStyle(color: Colors.white70)),
          if (stat['avg'] != null) Text('Avg: ${(stat['avg'] as double).toStringAsFixed(2)}', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text('Last: ${stat['lastValue']?.toString() ?? '-'}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          if (stat['lastDate'] != null) Text(stat['lastDate'], style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ] else ...[
          Text('Count: ${stat['count']}', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text('Last: ${stat['lastText'] ?? '-'}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
          if (stat['lastDate'] != null) Text(stat['lastDate'], style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ]
      ]),
    );
  }
}