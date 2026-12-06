// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../guidebook/data/guidebook_api.dart';
import '../../../guidebook/presentation/screens/guidebook_screen.dart';
import '../../data/verification_api.dart';
import 'verification_home_screen.dart';

class VerifierHomeScreen extends StatefulWidget {
  const VerifierHomeScreen({
    required this.verificationRepository,
    required this.guidebookRepository,
    required this.userName,
    required this.userRole,
    required this.onLogout,
    super.key,
  });

  final VerificationRepository verificationRepository;
  final GuidebookRepository guidebookRepository;
  final String userName;
  final String userRole;
  final Future<void> Function() onLogout;

  @override
  State<VerifierHomeScreen> createState() => _VerifierHomeScreenState();
}

class _VerifierHomeScreenState extends State<VerifierHomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          VerificationHomeScreen(
            repository: widget.verificationRepository,
            guidebookRepository: widget.guidebookRepository,
            userName: widget.userName,
            userRole: widget.userRole,
            onLogout: widget.onLogout,
          ),
          GuidebookScreen(
            repository: widget.guidebookRepository,
            userName: widget.userName,
            userRole: widget.userRole,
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
