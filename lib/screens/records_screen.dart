import 'package:flutter/material.dart';
import '../models/procurement_record.dart';
import '../repositories/procurement_repository.dart';
import '../widgets/record_widgets.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key, required this.user, required this.repository});
  final AppUser user;
  final ProcurementRepository repository;
  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  String query = '';
  ProcurementStatus? filter;
  DateTime? startDate;
  DateTime? endDate;

  Future<void> _selectDate({required bool isStart}) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: isStart ? (startDate ?? DateTime.now()) : (endDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: isStart ? 'SELECT START DATE' : 'SELECT END DATE',
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (isStart) {
        startDate = selected;
        if (endDate != null && endDate!.isBefore(selected)) endDate = selected;
      } else {
        endDate = selected;
        if (startDate != null && startDate!.isAfter(selected)) startDate = selected;
      }
    });
  }

  bool _matchesDate(ProcurementRecord record) {
    final updated = record.updatedAt;
    if (startDate != null && updated.isBefore(DateUtils.dateOnly(startDate!))) return false;
    if (endDate != null && !updated.isBefore(DateUtils.dateOnly(endDate!).add(const Duration(days: 1)))) return false;
    return true;
  }

  String _dateLabel(DateTime? date) {
    if (date == null) return 'All dates';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<ProcurementRecord>>(
        future: widget.repository.getRecords(),
        builder: (context, snapshot) {
          final records = (snapshot.data ?? []).where((record) =>
              (filter == null || record.status == filter) &&
              _matchesDate(record) &&
              '${record.id} ${record.title} ${record.department} ${record.handler}'.toLowerCase().contains(query.toLowerCase())).toList();
          return Scaffold(
            floatingActionButton: FloatingActionButton.extended(onPressed: () async { await showCreateRecordDialog(context, widget.repository); setState(() {}); }, icon: const Icon(Icons.add), label: const Text('New record')),
            body: ListView(padding: const EdgeInsets.all(24), children: [
              Text('Records', style: Theme.of(context).textTheme.headlineMedium),
              const Text('Search and monitor PPMP and Purchase Request records.'),
              const SizedBox(height: 22),
              TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search records, departments, or handlers'), onChanged: (value) => setState(() => query = value)),
              const SizedBox(height: 12),
              Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
                SizedBox(width: 250, child: DropdownButtonFormField<ProcurementStatus?>(value: filter, decoration: const InputDecoration(labelText: 'Status'), items: [const DropdownMenuItem(value: null, child: Text('All statuses')), ...ProcurementStatus.values.map((status) => DropdownMenuItem(value: status, child: Text(status.label)))], onChanged: (value) => setState(() => filter = value))),
                OutlinedButton.icon(onPressed: () => _selectDate(isStart: true), icon: const Icon(Icons.calendar_today_outlined), label: Text('From: ${_dateLabel(startDate)}')),
                OutlinedButton.icon(onPressed: () => _selectDate(isStart: false), icon: const Icon(Icons.calendar_today_outlined), label: Text('To: ${_dateLabel(endDate)}')),
                if (startDate != null || endDate != null) TextButton(onPressed: () => setState(() { startDate = null; endDate = null; }), child: const Text('Clear dates')),
              ]),
              const SizedBox(height: 16),
              if (records.isEmpty) const Padding(padding: EdgeInsets.all(36), child: Center(child: Text('No records match this filter.'))),
              ...records.map((record) => RecordTile(record: record, repository: widget.repository, editable: true, onChanged: () => setState(() {}))),
            ]),
          );
        },
      );
}
