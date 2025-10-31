import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:my_hub/src/widgets/gymbro_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JobsWidget extends StatefulWidget {
  @override
  State<JobsWidget> createState() => _JobsWidgetState();
}

class _JobsWidgetState extends State<JobsWidget> {
  List<Map<String, dynamic>> jobs = [];
  late SharedPreferences prefs;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    prefs = await SharedPreferences.getInstance();
    String? jobsJson = prefs.getString('jobs');
    if (jobsJson != null) {
      jobs = List<Map<String, dynamic>>.from(jsonDecode(jobsJson));
    }
    setState(() => _loading = false);
  }

  Future<void> _saveJobs() async {
    await prefs.setString('jobs', jsonEncode(jobs));
    setState(() {});
  }

  void _addOrEditJob({Map<String, dynamic>? existing, int? index}) {
    final titleC = TextEditingController(text: existing?['title'] ?? '');
    final companyC = TextEditingController(text: existing?['company'] ?? '');
    String status = existing?['status'] ?? 'Applied';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          index == null ? 'Add Job' : 'Edit Job',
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
                controller: companyC,
                decoration: const InputDecoration(
                  labelText: 'Company',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
                style: const TextStyle(color: Colors.white),
              ),
              DropdownButtonFormField<String>(
                value: status,
                items: ['Applied', 'Interview', 'Offer', 'Rejected']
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
                'company': companyC.text.trim(),
                'status': status
              };
              setState(() {
                if (index == null) {
                  jobs.add(entry);
                } else {
                  jobs[index] = entry;
                }
              });
              _saveJobs();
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
              Color(0xFF121212),
              Color(0xFF0D1B1E),
              Color(0xFF081C15),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              GymbroHeader(state: 6, height: 140, width: 140),
              const SizedBox(height: 8),
              Text(
                'Job Tracker',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.tealAccent,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),

              // Scrollable Card Area
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(12, 255, 255, 255),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: const Color.fromARGB(19, 100, 255, 219)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromARGB(33, 100, 255, 219),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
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
                                'Your Jobs',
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
                                  backgroundColor: Colors.tealAccent.shade700,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () => _addOrEditJob(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (jobs.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                'No jobs yet — start tracking!',
                                style: TextStyle(color: Colors.white54),
                              ),
                            )
                          else
                            ...jobs.asMap().entries.map((e) {
                              final i = e.key;
                              final job = e.value;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  title: Text(
                                    job['title'] ?? '',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: Text(
                                    '${job['company'] ?? ''} • ${job['status'] ?? ''}',
                                    style:
                                        const TextStyle(color: Colors.white54),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit,
                                            color: Colors.tealAccent),
                                        onPressed: () => _addOrEditJob(
                                            existing: job, index: i),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.redAccent),
                                        onPressed: () {
                                          setState(() {
                                            jobs.removeAt(i);
                                          });
                                          _saveJobs();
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
