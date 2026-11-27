import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../services/leads_service.dart';
import '../l10n/app_localizations.dart'; // <--- ضيف ده

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  final LeadsService _leadsService = LeadsService();
  Map<String, dynamic> _stats = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final userData = ref.read(currentUserProvider).value;
    if (userData == null) return;

    final stats = await _leadsService.getTeamStats(userData['tenant_id']);
    setState(() {
      _stats = stats;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final total = _stats['total'] ?? 0;
    final closed = _stats['closed'] ?? 0;
    final conversionRate = _stats['conversion_rate'] ?? '0';
    final salesStats = _stats['sales_stats'] as Map<String, Map<String, int>>? ?? {};

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportsTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.performanceSummary, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // كروت الإحصائيات
            Row(
              children: [
                _buildStatCard(l10n.totalLeads, total.toString(), Colors.blue),
                const SizedBox(width: 16),
                _buildStatCard(l10n.closedDeals, closed.toString(), Colors.green),
                const SizedBox(width: 16),
                _buildStatCard(l10n.conversionRate, '$conversionRate%', Colors.orange),
              ],
            ),

            const SizedBox(height: 32),
            Text(l10n.teamPerformance, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // جدول أداء الفريق
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: salesStats.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final name = salesStats.keys.elementAt(index);
                  final stats = salesStats[name]!;
                  final totalLeads = stats['total'] ?? 0;
                  final closedDeals = stats['closed'] ?? 0;

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: Text(name.substring(0, 1), style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${l10n.totalLabel(totalLeads.toString())} | ${l10n.closedLabel(closedDeals.toString())}'),
                    trailing: Text(
                      '${totalLeads > 0 ? (closedDeals / totalLeads * 100).toStringAsFixed(0) : 0}%',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}