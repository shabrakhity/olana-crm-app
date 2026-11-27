import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zeba_academy_dashboard/zeba_academy_dashboard.dart';
import '../providers/auth_provider.dart';
import '../l10n/app_localizations.dart'; // <--- ضيف ده

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  int totalLeads = 0;
  int todayFollowups = 0;
  int closedDeals = 0;
  int lostLeads = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    try {
      final userData = ref.read(currentUserProvider).value;
      if (userData == null) return;

      final tenantId = userData['tenant_id'];

      final response = await _supabase
          .from('leads')
          .select('status')
          .eq('tenant_id', tenantId);

      final List<dynamic> leads = response;

      int closed = 0;
      int lost = 0;

      for (var lead in leads) {
        final status = lead['status'] ?? 'new';
        if (status == 'closed') {
          closed++;
        } else if (status == 'lost' || status == 'followup') {
          lost++;
        }
      }

      setState(() {
        totalLeads = leads.length;
        todayFollowups = 0;
        closedDeals = closed;
        lostLeads = lost;
        _loading = false;
      });
    } catch (e) {
      print('Error fetching stats: $e');
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboardTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchStats,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.overview, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            DashboardGrid(
              children: [
                DashboardCard(
                  title: l10n.totalLeads,
                  value: totalLeads.toString(),
                  icon: Icons.people,
                  color: Colors.blue,
                ),
                DashboardCard(
                  title: l10n.todayFollowupsStat,
                  value: todayFollowups.toString(),
                  icon: Icons.today,
                  color: Colors.orange,
                ),
                DashboardCard(
                  title: l10n.closedDeals,
                  value: closedDeals.toString(),
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
                DashboardCard(
                  title: l10n.lostLeadsStat,
                  value: lostLeads.toString(),
                  icon: Icons.warning,
                  color: Colors.red,
                ),
              ],
            ),

            const SizedBox(height: 32),
            Text(l10n.teamPerformanceSoon, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.05),
                    spreadRadius: 1,
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const AnimatedBarChart(
                data: [
                  ChartData(label: 'السبت', value: 20),
                  ChartData(label: 'الأحد', value: 40),
                  ChartData(label: 'الاثنين', value: 70),
                  ChartData(label: 'الثلاثاء', value: 30),
                  ChartData(label: 'الأربعاء', value: 90),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}