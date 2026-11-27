import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:excel/excel.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/auth_provider.dart';
import '../l10n/app_localizations.dart'; // <--- ضيف ده

class ReactivationScreen extends ConsumerStatefulWidget {
  const ReactivationScreen({super.key});

  @override
  ConsumerState<ReactivationScreen> createState() => _ReactivationScreenState();
}

class _ReactivationScreenState extends ConsumerState<ReactivationScreen> {
  bool _loading = false;
  List<Map<String, dynamic>> _parsedLeads = [];
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> _pickAndParseFile() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final uploadInput = html.FileUploadInputElement();
      uploadInput.accept = '.xlsx,.xls';
      uploadInput.click();

      await uploadInput.onChange.first;

      if (uploadInput.files == null || uploadInput.files!.isEmpty) return;

      setState(() => _loading = true);

      final file = uploadInput.files!.first;
      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      await reader.onLoad.first;

      final bytes = reader.result as List<int>;

      var excel = Excel.decodeBytes(bytes);

      List<Map<String, dynamic>> leads = [];

      for (var table in excel.tables.keys) {
        for (var row in excel.tables[table]!.rows) {
          if (row.length >= 2 && row[0] != null && row[1] != null) {
            String name = row[0]!.value.toString();
            String phone = row[1]!.value.toString();

            if (name.isNotEmpty && phone.isNotEmpty && phone != 'null') {
              leads.add({'name': name, 'phone': phone});
            }
          }
        }
      }

      setState(() {
        _parsedLeads = leads;
        _loading = false;
      });

    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.fileReadError(e.toString())), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _saveToDatabase() async {
    if (_parsedLeads.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;
    setState(() => _loading = true);

    try {
      final userData = ref.read(currentUserProvider).value;
      if (userData == null) return;

      final tenantId = userData['tenant_id'];
      final userId = userData['id'];

      List<Map<String, dynamic>> dataToInsert = _parsedLeads.map((lead) {
        return {
          'tenant_id': tenantId,
          'assigned_to': userId,
          'name': lead['name'],
          'phone': lead['phone'],
          'status': 'new',
        };
      }).toList();

      await _supabase.from('leads').insert(dataToInsert);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.saveSuccess(dataToInsert.length)), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.fileReadError(e.toString())), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reactivationTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: _loading ? null : _pickAndParseFile,
              icon: const Icon(Icons.upload_file),
              label: Text(l10n.uploadExcel),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            const SizedBox(height: 24),

            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_parsedLeads.isEmpty)
              Expanded(
                child: Center(
                  child: Text(l10n.uploadPrompt, style: const TextStyle(color: Colors.grey)),
                ),
              )
            else ...[
                Text(l10n.foundCustomers(_parsedLeads.length), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: _parsedLeads.length,
                    itemBuilder: (context, index) {
                      final lead = _parsedLeads[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.person, color: Colors.blue),
                          title: Text(lead['name']),
                          subtitle: Text(lead['phone']),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _saveToDatabase,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Text(l10n.saveCustomers(_parsedLeads.length), style: const TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ]
          ],
        ),
      ),
    );
  }
}