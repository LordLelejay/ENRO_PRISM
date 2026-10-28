import '../models/procurement_record.dart';
import 'procurement_repository.dart';

class MockProcurementRepository implements ProcurementRepository {
  static final _now = DateTime.now();

  final List<ProcurementRecord> _records = [
    ProcurementRecord(
      id: 'PR-2026-0142', type: RecordType.purchaseRequest,
      title: 'Field monitoring supplies', department: 'ENRO', handler: 'M. Reyes',
      status: ProcurementStatus.inProgress, updatedAt: _now,
      history: [
        AuditEntry(activity: 'Market scoping', office: 'ENRO', responsiblePerson: 'All section in-charges', details: 'Market scoping completed for field monitoring supplies.', createdAt: _now.subtract(const Duration(days: 4)), completedAt: _now.subtract(const Duration(days: 3))),
        AuditEntry(activity: 'Encode to PPMP app', office: 'ENRO', responsiblePerson: 'All section in-charges', details: 'Requirements encoded in the PPMP application.', createdAt: _now.subtract(const Duration(days: 3)), completedAt: _now.subtract(const Duration(hours: 2))),
        AuditEntry(activity: 'Budget review', office: 'Budget Office', responsiblePerson: 'M. Reyes', details: 'Submitted for budget availability review.', createdAt: _now.subtract(const Duration(hours: 2))),
      ],
    ),
    ProcurementRecord(id: 'PPMP-2026-008', type: RecordType.ppmp, title: '2027 office equipment plan', department: 'Administrative', handler: 'A. Santos', status: ProcurementStatus.inProgress, updatedAt: _now.subtract(const Duration(hours: 2)), history: [AuditEntry(activity: 'Budget review', office: 'Budget Office', responsiblePerson: 'A. Santos', details: 'Submitted for budget check.', createdAt: _now.subtract(const Duration(hours: 2)))]),
    ProcurementRecord(id: 'PR-2026-0138', type: RecordType.purchaseRequest, title: 'Vehicle maintenance materials', department: 'Field Operations', handler: 'R. Navarro', status: ProcurementStatus.onHold, updatedAt: _now.subtract(const Duration(days: 1)), history: [AuditEntry(activity: 'Document correction', office: 'ENRO', responsiblePerson: 'R. Navarro', details: 'Processing is paused while supporting documents are corrected.', createdAt: _now.subtract(const Duration(days: 1)))]),
    ProcurementRecord(id: 'PR-2026-0131', type: RecordType.purchaseRequest, title: 'GIS workstation accessories', department: 'Planning', handler: 'L. Garcia', status: ProcurementStatus.resolved, updatedAt: _now.subtract(const Duration(days: 4)), history: [AuditEntry(activity: 'Delivery received', office: 'ENRO', responsiblePerson: 'L. Garcia', details: 'Items received and record marked completed.', createdAt: _now.subtract(const Duration(days: 5)), completedAt: _now.subtract(const Duration(days: 4)))]),
    ProcurementRecord(id: 'PPMP-2026-006', type: RecordType.ppmp, title: 'Watershed restoration materials', department: 'ENRO', handler: 'C. Lim', status: ProcurementStatus.draft, updatedAt: _now.subtract(const Duration(days: 5)), history: [AuditEntry(activity: 'Record created', office: 'ENRO', responsiblePerson: 'C. Lim', details: 'Record is ready for processing.', createdAt: _now.subtract(const Duration(days: 5)))]),
  ];

  @override
  Future<List<ProcurementRecord>> getRecords() async => List.unmodifiable(_records);

  @override
  Future<void> createRecord(ProcurementRecord record) async => _records.insert(0, record);

  @override
  Future<void> updateRecord(ProcurementRecord record, {required ProcurementStatus status, required String handler, required String activity, required String office, required String note}) async {
    final now = DateTime.now();
    if (record.history.isNotEmpty && record.history.last.completedAt == null) {
      record.history.last.completedAt = now;
    }
    record.status = status;
    record.handler = handler;
    record.updatedAt = now;
    record.history.add(AuditEntry(
      activity: activity.isEmpty ? 'Status update' : activity,
      office: office.isEmpty ? record.department : office,
      responsiblePerson: handler,
      details: note.isEmpty ? 'Status changed to ${status.label}.' : note,
      createdAt: now,
      completedAt: status == ProcurementStatus.resolved ? now : null,
    ));
  }
}
