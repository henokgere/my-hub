import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:my_hub/src/widgets/gymbro_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScholarshipsWidget extends StatefulWidget {
  @override
  State<ScholarshipsWidget> createState() => _ScholarshipsWidgetState();
}

class _ScholarshipsWidgetState extends State<ScholarshipsWidget> {
  List<Map<String, dynamic>> scholarships = [];
  late SharedPreferences prefs;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    prefs = await SharedPreferences.getInstance();
    String? scholJson = prefs.getString('scholarships');
    if (scholJson != null) {
      scholarships = List<Map<String, dynamic>>.from(jsonDecode(scholJson));
    }
    setState(() => _loading = false);
  }

  Future<void> _saveScholarships() async {
    await prefs.setString('scholarships', jsonEncode(scholarships));
    setState(() {});
  }

  void _addOrEditScholarship({Map<String, dynamic>? existing, int? index}) {
    final titleC = TextEditingController(text: existing?['title'] ?? '');
    final providerC = TextEditingController(text: existing?['provider'] ?? '');
    String status = existing?['status'] ?? 'Applied';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          index == null ? 'Add Scholarship' : 'Edit Scholarship',
          style: const TextStyle(color: Colors.tealAccent),
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: titleC,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
                style: const TextStyle(color: Colors.white),
              ),
              TextField(
                controller: providerC,
                decoration: const InputDecoration(
                  labelText: 'Provider',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
                style: const TextStyle(color: Colors.white),
              ),
              DropdownButtonFormField<String>(
                value: status,
                items: ['Applied', 'Interview', 'Awarded', 'Rejected']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => status = v ?? status,
                decoration: const InputDecoration(labelText: 'Status'),
                dropdownColor: const Color(0xFF2A2A2A),
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.tealAccent.shade700,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              if (titleC.text.trim().isEmpty) return;
              final entry = {
                'title': titleC.text.trim(),
                'provider': providerC.text.trim(),
                'status': status
              };
              setState(() {
                if (index == null) {
                  scholarships.add(entry);
                } else {
                  scholarships[index] = entry;
                }
              });
              _saveScholarships();
              Navigator.pop(context);
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body:
            Center(child: CircularProgressIndicator(color: Colors.tealAccent)),
      );
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF101010),
              Color(0xFF0B1A18),
              Color(0xFF062B24),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              GymbroHeader(state: 1, height: 140, width: 140),
              const SizedBox(height: 8),
              Text(
                'Scholarships',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.tealAccent,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),

              // Scrollable Area
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Color.alphaBlend(
                        const Color(
                            0x0DFFFFFF), // low-alpha white for glass look
                        const Color(0xFF141414),
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Color.alphaBlend(
                          const Color(0x33FFFFFF),
                          const Color(0xFF00BFA5),
                        ),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x2200BFA5),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Your Scholarships',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Add'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.tealAccent,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () => _addOrEditScholarship(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (scholarships.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                'No scholarships yet — start tracking!',
                                style: TextStyle(color: Colors.white54),
                              ),
                            )
                          else
                            ...scholarships.asMap().entries.map((e) {
                              final i = e.key;
                              final s = e.value;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(60, 20, 20, 20),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  title: Text(
                                    s['title'] ?? '',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: Text(
                                    '${s['provider'] ?? ''} • ${s['status'] ?? ''}',
                                    style:
                                        const TextStyle(color: Colors.white54),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit,
                                            color: Colors.tealAccent),
                                        onPressed: () => _addOrEditScholarship(
                                            existing: s, index: i),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.redAccent),
                                        onPressed: () {
                                          setState(() {
                                            scholarships.removeAt(i);
                                          });
                                          _saveScholarships();
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
