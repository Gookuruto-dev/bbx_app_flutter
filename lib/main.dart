import 'package:flutter/material.dart';
import 'widgets/admin_panel.dart';
import 'widgets/part_magazine.dart';

import 'package:sqflite_common_ffi/sqflite_ffi.dart'; // Add this import
import 'db/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit(); // Initialize FFI
  databaseFactory = databaseFactoryFfi; // Set the database factory for desktop
  await DatabaseHelper.instance.seedPartsIfNeeded(); // <-- Add this line

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BBX App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomeWithDrawer(),
    );
  }
}

class HomeWithDrawer extends StatefulWidget {
  const HomeWithDrawer({super.key});

  @override
  State<HomeWithDrawer> createState() => _HomeWithDrawerState();
}

class _HomeWithDrawerState extends State<HomeWithDrawer> {
  int _selectedTab = 0;

  final List<String> _tabTitles = [
    'Deck Creator',
    'Part Magazine',
    'Beyblade Statistics',
    'Tournament Statistics',
    'Admin Panel',
  ];

  Widget _getTabContent(int index) {
    switch (index) {
      case 0:
        return const Center(child: Text('Deck Creator Page'));
      case 1:
        return const PartMagazine();
      case 2:
        return const Center(child: Text('Beyblade Statistics Page'));
      case 3:
        return const Center(child: Text('Tournament Statistics Page'));
      case 4:
        return const AdminPanel();
      default:
        return const Center(child: Text('Unknown Page'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(_tabTitles[_selectedTab]),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.deepPurple,
              ),
              child: Text(
                'BBX Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.build),
              title: const Text('Deck Creator'),
              selected: _selectedTab == 0,
              onTap: () {
                setState(() => _selectedTab = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.storage),
              title: const Text('Part Magazine'),
              selected: _selectedTab == 1,
              onTap: () {
                setState(() => _selectedTab = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart),
              title: const Text('Beyblade Statistics'),
              selected: _selectedTab == 2,
              onTap: () {
                setState(() => _selectedTab = 2);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.emoji_events),
              title: const Text('Tournament Statistics'),
              selected: _selectedTab == 3,
              onTap: () {
                setState(() => _selectedTab = 3);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.emoji_events),
              title: const Text('Admin Panel'),
              selected: _selectedTab == 4,
              onTap: () {
                setState(() => _selectedTab = 4);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: _getTabContent(_selectedTab),
    );
  }
}
