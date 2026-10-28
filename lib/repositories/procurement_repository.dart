import '../models/procurement_record.dart';

abstract class ProcurementRepository {
  Future<List<ProcurementRecord>> getRecords();
  Future<void> createRecord(ProcurementRecord record);
  Future<void> updateRecord(
    ProcurementRecord record, {
    required ProcurementStatus status,
    required String handler,
    required String activity,
    required String office,
    required String note,
  });
}
