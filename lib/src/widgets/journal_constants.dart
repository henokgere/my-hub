import 'package:flutter/material.dart';

const List<String> journal1Keys = [
  'anger',
  'pride',
  'judgement',
  'bombast',
  'insulting',
];

const List<String> journal2Keys = [
  'judge',
  'bombast',
  'anger',
  'jelousy',
  'self judge',
  'pride',
  'insult',
];

const List<String> journal3Keys = ['text', 'phone', 'in person'];

final Map<String, IconData> iconMap = {
  'anger': Icons.whatshot,
  'pride': Icons.star,
  'judgement': Icons.gavel,
  'bombast': Icons.volume_up,
  'insulting': Icons.sentiment_very_dissatisfied,
  'judge': Icons.gavel,
  'jelousy': Icons.emoji_flags,
  'self judge': Icons.self_improvement,
  'insult': Icons.mood_bad,
  'text': Icons.textsms,
  'phone': Icons.phone,
  'in person': Icons.people,
};

final List<List<Color>> journalGradients = [
  [Colors.red.shade600, Colors.deepOrange],
  [Colors.amber.shade700, Colors.orange],
  [Colors.blue.shade600, Colors.indigo],
];