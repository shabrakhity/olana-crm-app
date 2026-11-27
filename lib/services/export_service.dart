import 'dart:convert';
import 'dart:html' as html;
import 'package:supabase_flutter/supabase_flutter.dart';

class ExportService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> exportLeadsToCsv(String tenantId) async {
    try {
      final response = await _supabase
          .from('leads')
          .select()
          .eq('tenant_id', tenantId);

      final List<dynamic> leads = response;

      if (leads.isEmpty) {
        throw Exception('مفيش بيانات للتصدير');
      }

      final List<String> headers = ['الاسم', 'الرقم', 'الحالة', 'تاريخ الإنشاء'];
      final List<List<String>> rows = [headers];

      for (var lead in leads) {
        rows.add([
          lead['name'] ?? '',
          lead['phone'] ?? '',
          lead['status'] ?? '',
          lead['created_at'] ?? '',
        ]);
      }

      final String csvData = rows.map((row) => row.join(',')).join('\n');

      final bytes = utf8.encode(csvData);
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'leads_export.csv')
        ..click();
      html.Url.revokeObjectUrl(url);

    } catch (e) {
      print('Error exporting data: $e');
      rethrow;
    }
  }
}