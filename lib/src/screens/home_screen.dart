import 'package:flutter/material.dart';
import '../widgets/journals_widget.dart';
import '../widgets/journals_overview_widget.dart';
import '../widgets/jobs_widget.dart';
import '../widgets/scholarships_widget.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final tabs = <Widget>[]; // will be initialized in initState

  @override
  void initState() {
    super.initState();
    tabs.addAll([
      JournalsOverviewWidget(), // first tab: overview
      JournalsWidget(), // second tab: journal day editor
      JobsWidget(), // third tab: jobs
      ScholarshipsWidget(), // fourth tab: scholarships
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(
            'My hub',
            style: TextStyle(
                color: const Color.fromARGB(255, 246, 255, 254),
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.italic),
          ),
          backgroundColor: const Color.fromARGB(255, 5, 6, 14)),
      body: tabs[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: [
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: 'Overview'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Journals'),
          BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Jobs'),
          BottomNavigationBarItem(
              icon: Icon(Icons.school), label: 'Scholarships'),
        ],
      ),
    );
  }
}
