import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../l10n/app_localizations.dart';

class SuperAdminScreen extends ConsumerStatefulWidget {
  const SuperAdminScreen({super.key});

  @override
  ConsumerState<SuperAdminScreen> createState() => _SuperAdminScreenState();
}

class _SuperAdminScreenState extends ConsumerState<SuperAdminScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _tenants = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTenants();
  }

  Future<void> _loadTenants() async {
    try {
      final response = await _supabase
          .from('tenants')
          .select('*, subscriptions(*, plans(*))')
          .order('created_at', ascending: false);
      setState(() {
        _tenants = List<Map<String, dynamic>>.from(response);
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.superAdmin),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadTenants),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tenants.isEmpty
          ? const Center(child: Text('No tenants yet.'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tenants.length,
        itemBuilder: (context, index) {
          final tenant = _tenants[index];
          final subscriptions = tenant['subscriptions'] as List? ?? [];
          final sub = subscriptions.isNotEmpty ? subscriptions[0] : null;
          final plan = sub != null ? sub['plans'] : null;
          final status = sub != null ? sub['status'] : 'no_sub';
          final planName = plan != null ? plan['name'] : 'No Plan';

          Color statusColor;
          switch (status) {
            case 'active':
              statusColor = Colors.green;
              break;
            case 'past_due':
              statusColor = Colors.orange;
              break;
            case 'suspended':
              statusColor = Colors.red;
              break;
            default:
              statusColor = Colors.grey;
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue.shade100,
                child: Text(
                  (tenant['name'] ?? '?').substring(0, 1),
                  style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(tenant['name'] ?? 'No Name'),
              subtitle: Text('Plan: $planName | Status: $status'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}