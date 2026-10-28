import 'package:flutter/material.dart';
import '../models/procurement_record.dart';
import '../repositories/procurement_repository.dart';
import 'dashboard_screen.dart';
import 'records_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.user, required this.repository, required this.onLogout});
  final AppUser user;
  final ProcurementRepository repository;
  final VoidCallback onLogout;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [DashboardScreen(user: widget.user, repository: widget.repository), RecordsScreen(user: widget.user, repository: widget.repository)];
    final destinations = const [NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: Text('Dashboard')), NavigationRailDestination(icon: Icon(Icons.folder_open_outlined), selectedIcon: Icon(Icons.folder), label: Text('Records'))];
    final compact = MediaQuery.sizeOf(context).width < 720;
    return Scaffold(
      body: Row(children: [
        if (!compact) NavigationRail(selectedIndex: index, onDestinationSelected: (value) => setState(() => index = value), labelType: NavigationRailLabelType.all, leading: const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Text('ENRO\nPRISM', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff006b68)))), destinations: destinations, trailing: Expanded(child: Align(alignment: Alignment.bottomCenter, child: IconButton(onPressed: widget.onLogout, icon: const Icon(Icons.logout), tooltip: 'Sign out')))),
        Expanded(child: pages[index]),
      ]),
      bottomNavigationBar: compact ? NavigationBar(selectedIndex: index, onDestinationSelected: (value) => setState(() => index = value), destinations: const [NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'), NavigationDestination(icon: Icon(Icons.folder_open_outlined), selectedIcon: Icon(Icons.folder), label: 'Records')]) : null,
    );
  }
}
