import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:my_hub/src/widgets/gymbro_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JournalsWidget extends StatefulWidget {
  const JournalsWidget({super.key});

  @override
  State<JournalsWidget> createState() => _JournalsWidgetState();
}

class _JournalsWidgetState extends State<JournalsWidget> {
  final List<String> journal1Keys = [
    'anger',
    'pride',
    'judgement',
    'bombast',
    'insulting'
  ];
  final List<String> journal2Keys = [
    'judge',
    'bombast',
    'anger',
    'jelousy',
    'self judge',
    'pride',
    'insult'
  ];
  final List<String> journal3Keys = ['text', 'phone', 'in person'];

  late SharedPreferences prefs;
  Map<String, dynamic> _journalsStore = {};
  DateTime _selectedDate = DateTime.now();
  final Map<String, TextEditingController> _controllers = {};
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _initControllers();
    _load();
  }

  void _initControllers() {
    for (var k in journal1Keys) _controllers['j1:$k'] = TextEditingController();
    for (var k in journal2Keys) _controllers['j2:$k'] = TextEditingController();
    for (var k in journal3Keys) _controllers['j3:$k'] = TextEditingController();
  }

  Future<void> _load() async {
    prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('journals') ?? '{}';
    try {
      _journalsStore = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      _journalsStore = {};
    }
    _loadForDate(_selectedDate);
    setState(() {});
  }

  String _dateKey(DateTime d) => d.toIso8601String().split('T').first;

  void _loadForDate(DateTime date) {
    final key = _dateKey(date);
    final entry = _journalsStore[key] as Map<String, dynamic>?;

    for (var c in _controllers.values) c.text = '';

    if (entry != null) {
      final j1 = entry['journal1'] as Map<String, dynamic>?;
      final j2 = entry['journal2'] as Map<String, dynamic>?;
      final j3 = entry['journal3'] as Map<String, dynamic>?;

      if (j1 != null)
        for (var k in journal1Keys) {
          _controllers['j1:$k']!.text = j1[k]?.toString() ?? '';
        }
      if (j2 != null)
        for (var k in journal2Keys) {
          _controllers['j2:$k']!.text = j2[k]?.toString() ?? '';
        }
      if (j3 != null)
        for (var k in journal3Keys) {
          _controllers['j3:$k']!.text = j3[k]?.toString() ?? '';
        }
    }
  }

  Future<void> _saveForDate() async {
    if (!_formKey.currentState!.validate()) return;

    final key = _dateKey(_selectedDate);
    final j1 = <String, dynamic>{};
    final j2 = <String, dynamic>{};
    final j3 = <String, dynamic>{};

    for (var k in journal1Keys) {
      final t = _controllers['j1:$k']!.text.trim();
      j1[k] = t.isEmpty ? null : double.tryParse(t) ?? t;
    }
    for (var k in journal2Keys) {
      final t = _controllers['j2:$k']!.text.trim();
      j2[k] = t.isEmpty ? null : double.tryParse(t) ?? t;
    }
    for (var k in journal3Keys) {
      final t = _controllers['j3:$k']!.text.trim();
      j3[k] = t.isEmpty ? null : t;
    }

    _journalsStore[key] = {'journal1': j1, 'journal2': j2, 'journal3': j3};
    await prefs.setString('journals', jsonEncode(_journalsStore));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Journals saved for $key'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _loadForDate(picked);
      });
    }
  }

  @override
  void dispose() {
    for (var c in _controllers.values) c.dispose();
    super.dispose();
  }

  Widget _buildNumericField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.9),
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return null;
        return double.tryParse(v.trim()) == null ? 'Enter a number' : null;
      },
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.9),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = _dateKey(_selectedDate);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 53, 53, 53),
            Color.fromARGB(255, 17, 17, 17),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomLeft,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Animated header section
            Center(
              child: Column(
                children: [
                  GymbroHeader(
                    state: 4,
                    takeNote: true,
                    height: 140,
                    width: 140,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Daily Reflection Journal',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color.fromARGB(255, 190, 230, 225),
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Scrollable form area
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  elevation: 4,
                  child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Date navigation
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.chevron_left),
                                    onPressed: () {
                                      setState(() {
                                        _selectedDate = _selectedDate
                                            .subtract(const Duration(days: 1));
                                        _loadForDate(_selectedDate);
                                      });
                                    },
                                  ),
                                  Expanded(
                                    child: Center(
                                      child: Text(
                                        'Journals — $dateStr',
                                        style: const TextStyle(
                                          color: Colors.white38,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.chevron_right),
                                    onPressed: () {
                                      setState(() {
                                        _selectedDate = _selectedDate
                                            .add(const Duration(days: 1));
                                        _loadForDate(_selectedDate);
                                      });
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.calendar_today),
                                    onPressed: _pickDate,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              _buildSection('Journal 1', journal1Keys,
                                  isNumeric: true),
                              _buildSection('Journal 2', journal2Keys,
                                  isNumeric: true),
                              _buildSection('Journal 3', journal3Keys,
                                  isNumeric: false),

                              const SizedBox(height: 16),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.teal.shade600,
                                    iconColor: Colors.white38,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 12),
                                  ),
                                  onPressed: _saveForDate,
                                  icon: const Icon(Icons.save_alt),
                                  label: const Text(
                                    'Save',
                                    style: TextStyle(
                                      color: Colors.white38,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<String> keys,
      {required bool isNumeric}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.teal.shade700,
          ),
        ),
        const SizedBox(height: 8),
        for (var k in keys) ...[
          isNumeric
              ? _buildNumericField(
                  k,
                  _controllers[
                      '${title == 'Journal 1' ? 'j1' : title == 'Journal 2' ? 'j2' : 'j3'}:$k']!)
              : _buildTextField(k, _controllers['j3:$k']!),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
