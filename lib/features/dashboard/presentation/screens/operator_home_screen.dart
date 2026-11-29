// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../guidebook/data/guidebook_api.dart';
import '../../../guidebook/presentation/screens/guidebook_screen.dart';
import '../../data/unit_dashboard_api.dart';
import 'unit_dashboard_screen.dart';

class OperatorHomeScreen extends StatefulWidget {
  const OperatorHomeScreen({
    required this.dashboardRepository,
    required this.guidebookRepository,
    required this.userName,
    required this.onLogout,
    super.key,
  });

  final UnitDashboardRepository dashboardRepository;
  final GuidebookRepository guidebookRepository;
  final String userName;
  final Future<void> Function() onLogout;

  @override
  State<OperatorHomeScreen> createState() => _OperatorHomeScreenState();
}

class _OperatorHomeScreenState extends State<OperatorHomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          UnitDashboardScreen(
            repository: widget.dashboardRepository,
            guidebookRepository: widget.guidebookRepository,
            userName: widget.userName,
            onLogout: widget.onLogout,
          ),
          GuidebookScreen(
            repository: widget.guidebookRepository,
            userName: widget.userName,
            userRole: 'operator',
            onLogout: widget.onLogout,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check),
            label: 'Verifikasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Guide Book',
          ),
        ],
      ),
    );
  }
}
