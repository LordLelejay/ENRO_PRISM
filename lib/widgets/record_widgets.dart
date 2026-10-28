import 'package:flutter/material.dart';
import '../models/procurement_record.dart';
import '../repositories/procurement_repository.dart';

class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.label, required this.value, required this.color});
  final String label, value;
  final Color color;
  @override
  Widget build(BuildContext context) => SizedBox(width: 210, child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 34, height: 4, color: color), const SizedBox(height: 17), Text(value, style: Theme.of(context).textTheme.headlineMedium), Text(label)]))));
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final ProcurementStatus status;
  @override
  Widget build(BuildContext context) => Chip(
        label: Text(status.label),
        visualDensity: VisualDensity.compact,
        backgroundColor: switch (status) {
          ProcurementStatus.draft => const Color(0xffe9eef1),
          ProcurementStatus.inProgress => const Color(0xffe5f1f1),
          ProcurementStatus.onHold => const Color(0xffffebe7),
          ProcurementStatus.resolved => const Color(0xffe4f3e8),
        },
      );
}

class RecordTile extends StatelessWidget {
  const RecordTile({super.key, required this.record, required this.repository, required this.editable, this.onChanged});
  final ProcurementRecord record;
  final ProcurementRepository repository;
  final bool editable;
  final VoidCallback? onChanged;
  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          title: Text(record.id, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${record.title}\n${record.department}  •  ${record.handler}'),
          isThreeLine: true,
          trailing: StatusChip(record.status),
          onTap: () async { await showRecordDetail(context, record, repository, editable); onChanged?.call(); },
        ),
      );
}

Future<void> showRecordDetail(
  BuildContext context,
  ProcurementRecord record,
  ProcurementRepository repository,
  bool editable,
){
  final isDesktop = MediaQuery.sizeOf(context).width >= 720;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: BoxConstraints(maxWidth: isDesktop ? 1320 : double.infinity),
    builder: (context) => SizedBox(
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.viewInsetsOf(context).bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text(record.id, style: Theme.of(context).textTheme.headlineSmall),
            Text(record.title),
            const SizedBox(height: 16),
            StatusChip(record.status),
            const SizedBox(height: 14),
            Text('Department: ${record.department}'),
            Text('Current handler: ${record.handler}'),
            const Divider(height: 32),
            Text('Workflow updates', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            WorkflowUpdateTable(entries: record.history),
            if (editable)
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await showUpdateRecordDialog(context, record, repository);
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Add update'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class WorkflowUpdateTable extends StatelessWidget {
  const WorkflowUpdateTable({super.key, required this.entries});
  final List<AuditEntry> entries;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final isDesktop = constraints.maxWidth >= 720;
      final tableWidth = isDesktop ? constraints.maxWidth : 880.0;
      final table = SizedBox(
        width: tableWidth,
        child: DataTable(
          headingRowColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.surfaceContainerHighest),
          horizontalMargin: 16,
          columnSpacing: 16,
          columns: const [
            DataColumn(label: Text('PROCESS /\nACTIVITY', maxLines: 2)),
            DataColumn(label: Text('OFFICE')),
            DataColumn(label: Text('RESPONSIBLE\nSECTION / PERSON', maxLines: 2)),
            DataColumn(label: Text('DETAILS')),
            DataColumn(label: Text('DATE\nSTARTED', maxLines: 2)),
            DataColumn(label: Text('DATE\nCOMPLETED', maxLines: 2)),
          ],
          rows: entries.map((entry) => DataRow(cells: [
            DataCell(SizedBox(width: tableWidth * .13, child: Text(entry.activity))),
            DataCell(SizedBox(width: tableWidth * .09, child: Text(entry.office))),
            DataCell(SizedBox(width: tableWidth * .17, child: Text(entry.responsiblePerson))),
            DataCell(SizedBox(width: tableWidth * .24, child: Text(entry.details))),
            DataCell(SizedBox(width: tableWidth * .14, child: Text(_formatDateTime(entry.createdAt)))),
            DataCell(SizedBox(width: tableWidth * .14, child: Text(entry.completedAt == null ? 'Ongoing' : _formatDateTime(entry.completedAt!)))),
          ])).toList(),
        ),
      );
      return isDesktop ? table : SingleChildScrollView(scrollDirection: Axis.horizontal, child: table);
    },
  );
}

String _formatDateTime(DateTime date) {
  final local = date.toLocal();
  final month = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][local.month - 1];
  final hour = local.hour == 0 ? 12 : (local.hour > 12 ? local.hour - 12 : local.hour);
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour >= 12 ? 'PM' : 'AM';
  return '$month ${local.day}, ${local.year}\n$hour:$minute $period';
}

Future<void> showUpdateRecordDialog(BuildContext context, ProcurementRecord record, ProcurementRepository repository) async {
  var status = record.status;
  final handler = TextEditingController(text: record.handler);
  final activity = TextEditingController();
  final office = TextEditingController(text: record.department);
  final note = TextEditingController();
  await showDialog<void>(context: context, builder: (context) => StatefulBuilder(builder: (context, setModalState) => AlertDialog(title: Text('Add update to ${record.id}'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [DropdownButtonFormField(value: status, items: ProcurementStatus.values.map((item) => DropdownMenuItem(value: item, child: Text(item.label))).toList(), onChanged: (value) => setModalState(() => status = value!)), const SizedBox(height: 12), TextField(controller: activity, decoration: const InputDecoration(labelText: 'Process / activity')), const SizedBox(height: 12), TextField(controller: office, decoration: const InputDecoration(labelText: 'Office')), const SizedBox(height: 12), TextField(controller: handler, decoration: const InputDecoration(labelText: 'Responsible section / person')), const SizedBox(height: 12), TextField(controller: note, maxLines: 2, decoration: const InputDecoration(labelText: 'Details'))])), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: () async { await repository.updateRecord(record, status: status, handler: handler.text, activity: activity.text, office: office.text, note: note.text); if (context.mounted) Navigator.pop(context); }, child: const Text('Save'))])));
}

Future<void> showCreateRecordDialog(BuildContext context, ProcurementRepository repository) async {
  var type = RecordType.purchaseRequest;
  final title = TextEditingController(); final department = TextEditingController(text: 'ENRO'); final handler = TextEditingController();
  await showDialog<void>(context: context, builder: (context) => StatefulBuilder(builder: (context, setModalState) => AlertDialog(title: const Text('New procurement record'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [DropdownButtonFormField(value: type, items: RecordType.values.map((item) => DropdownMenuItem(value: item, child: Text(item.label))).toList(), onChanged: (value) => setModalState(() => type = value!)), const SizedBox(height: 12), TextField(controller: title, decoration: const InputDecoration(labelText: 'Request title')), const SizedBox(height: 12), TextField(controller: department, decoration: const InputDecoration(labelText: 'Department')), const SizedBox(height: 12), TextField(controller: handler, decoration: const InputDecoration(labelText: 'Current handler'))])), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: () async { if (title.text.trim().isEmpty) return; final createdAt = DateTime.now(); final record = ProcurementRecord(id: '${type.shortCode}-${createdAt.year}-${createdAt.millisecondsSinceEpoch.toString().substring(8)}', type: type, title: title.text.trim(), department: department.text.trim(), handler: handler.text.trim().isEmpty ? 'Unassigned' : handler.text.trim(), status: ProcurementStatus.draft, updatedAt: createdAt, history: [AuditEntry(activity: 'Record created', office: department.text.trim(), responsiblePerson: handler.text.trim().isEmpty ? 'Unassigned' : handler.text.trim(), details: 'New ${type.label} record created.', createdAt: createdAt)]); await repository.createRecord(record); if (context.mounted) Navigator.pop(context); }, child: const Text('Create'))])));
}
