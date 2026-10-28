class AppUser {
  const AppUser({required this.username});
  final String username;
}

enum RecordType { ppmp, purchaseRequest }
enum ProcurementStatus { draft, inProgress, onHold, resolved }

extension RecordTypeLabel on RecordType {
  String get shortCode => this == RecordType.ppmp ? 'PPMP' : 'PR';
  String get label => this == RecordType.ppmp ? 'PPMP' : 'Purchase Request';
}

extension StatusLabel on ProcurementStatus {
  String get label => switch (this) {
        ProcurementStatus.draft => 'Draft',
        ProcurementStatus.inProgress => 'In Progress',
        ProcurementStatus.onHold => 'On Hold',
        ProcurementStatus.resolved => 'Completed',
      };
}

class AuditEntry {
  AuditEntry({
    required this.activity,
    required this.office,
    required this.responsiblePerson,
    required this.details,
    required this.createdAt,
    this.completedAt,
  });
  final String activity;
  final String office;
  final String responsiblePerson;
  final String details;
  final DateTime createdAt;
  DateTime? completedAt;
}

class ProcurementRecord {
  ProcurementRecord({
    required this.id,
    required this.type,
    required this.title,
    required this.department,
    required this.handler,
    required this.status,
    required this.updatedAt,
    required this.history,
  });
  final String id;
  final RecordType type;
  final String title;
  final String department;
  String handler;
  ProcurementStatus status;
  DateTime updatedAt;
  final List<AuditEntry> history;
}
