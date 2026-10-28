import 'package:flutter/material.dart';
import '../models/procurement_record.dart';
import '../repositories/procurement_repository.dart';
import '../widgets/record_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.user, required this.repository});
  final AppUser user;
  final ProcurementRepository repository;
  @override
  Widget build(BuildContext context) => FutureBuilder<List<ProcurementRecord>>(
        future: repository.getRecords(),
        builder: (context, snapshot) {
          final records = snapshot.data ?? [];
          final draft = records.where((r) => r.status == ProcurementStatus.draft).length;
          final inProgress = records.where((r) => r.status == ProcurementStatus.inProgress).length;
          final onHold = records.where((r) => r.status == ProcurementStatus.onHold).length;
          final resolved = records.where((r) => r.status == ProcurementStatus.resolved).length;
          return ListView(padding: const EdgeInsets.all(24), children: [
            Text('Good morning, ${user.username}', style: Theme.of(context).textTheme.headlineMedium),
            const Text('A focused view of PPMP and Purchase Request monitoring.'),
            const SizedBox(height: 24),
            Wrap(spacing: 16, runSpacing: 16, children: [
              MetricCard(label: 'Draft', value: '$draft', color: const Color(0xff71808a)),
              MetricCard(label: 'In Progress', value: '$inProgress', color: const Color(0xff3087ad)),
              MetricCard(label: 'On Hold', value: '$onHold', color: const Color(0xffd8942f)),
              MetricCard(label: 'Completed', value: '$resolved', color: const Color(0xff46946d)),
            ]),
          ]);
        },
      );
}
