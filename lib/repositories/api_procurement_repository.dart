import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/procurement_record.dart';
import 'procurement_repository.dart';

/// REST implementation ready for the Laravel `/api/records` endpoints.
class ApiProcurementRepository implements ProcurementRepository {
  ApiProcurementRepository(this.baseUrl, this.token);
  final String baseUrl;
  final String token;
  Map<String, String> get _headers => {'Accept': 'application/json', 'Authorization': 'Bearer $token'};

  @override
  Future<List<ProcurementRecord>> getRecords() async {
    final response = await http.get(Uri.parse('$baseUrl/api/records'), headers: _headers);
    if (response.statusCode != 200) throw Exception('Could not load records');
    final data = jsonDecode(response.body)['data'] as List;
    return data.map((json) => _fromJson(json)).toList();
  }

  @override
  Future<void> createRecord(ProcurementRecord record) async {
    await http.post(Uri.parse('$baseUrl/api/records'), headers: {..._headers, 'Content-Type': 'application/json'}, body: jsonEncode({'type': record.type.shortCode, 'title': record.title, 'department': record.department, 'handler': record.handler}));
  }

  @override
  Future<void> updateRecord(ProcurementRecord record, {required ProcurementStatus status, required String handler, required String activity, required String office, required String note}) async {
    await http.patch(Uri.parse('$baseUrl/api/records/${record.id}'), headers: {..._headers, 'Content-Type': 'application/json'}, body: jsonEncode({'status': status.label, 'handler': handler, 'activity': activity, 'office': office, 'note': note}));
  }

  ProcurementRecord _fromJson(Map<String, dynamic> json) => ProcurementRecord(id: json['record_number'], type: json['type'] == 'PPMP' ? RecordType.ppmp : RecordType.purchaseRequest, title: json['title'], department: json['department']['name'], handler: json['handler']?['name'] ?? 'Unassigned', status: ProcurementStatus.values.firstWhere((status) => status.label == json['status']), updatedAt: DateTime.parse(json['updated_at']), history: []);
}
