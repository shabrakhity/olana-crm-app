import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../models/lead_model.dart';
import '../services/leads_service.dart';
import '../providers/auth_provider.dart';
import '../l10n/app_localizations.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final LeadsService _leadsService = LeadsService();
  List<Lead> _leads = [];
  bool _loading = true;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final userData = ref.read(currentUserProvider).value;
    if (userData == null) return;

    try {
      final isAdmin = userData['role'] == 'admin';
      final leads = await _leadsService.getLeads(
        userData['tenant_id'],
        userId: userData['id'],
        isAdmin: isAdmin,
      );
      final stats = await _leadsService.getTeamStats(userData['tenant_id']);
      setState(() {
        _leads = leads;
        _stats = stats;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  int get _totalLeads => _leads.length;
  int get _closedDeals => _leads.where((l) => l.status == 'closed').length;
  int get _newLeads => _leads.where((l) => l.status == 'new').length;

  List<PieChartSectionData> _getStatusPieChartSections(AppLocalizations l10n) {
    final newCount = _leads.where((l) => l.status == 'new').length;
    final contactedCount = _leads.where((l) => l.status == 'contacted').length;
    final qualifiedCount = _leads.where((l) => l.status == 'qualified').length;
    final visitCount = _leads.where((l) => l.status == 'visit').length;
    final closedCount = _leads.where((l) => l.status == 'closed').length;
    final total = newCount + contactedCount + qualifiedCount + visitCount + closedCount;

    if (total == 0) return [];

    double percent(int count) => (count / total * 100);

    return [
      PieChartSectionData(color: Colors.blue, value: newCount.toDouble(), title: '${percent(newCount).toStringAsFixed(0)}%\n($newCount)', radius: 55, titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
      PieChartSectionData(color: Colors.orange, value: contactedCount.toDouble(), title: '${percent(contactedCount).toStringAsFixed(0)}%\n($contactedCount)', radius: 55, titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
      PieChartSectionData(color: Colors.green, value: qualifiedCount.toDouble(), title: '${percent(qualifiedCount).toStringAsFixed(0)}%\n($qualifiedCount)', radius: 55, titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
      PieChartSectionData(color: Colors.purple, value: visitCount.toDouble(), title: '${percent(visitCount).toStringAsFixed(0)}%\n($visitCount)', radius: 55, titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
      PieChartSectionData(color: Colors.teal, value: closedCount.toDouble(), title: '${percent(closedCount).toStringAsFixed(0)}%\n($closedCount)', radius: 55, titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
    ];
  }

  String _getSourceName(String source, AppLocalizations l10n) {
    switch (source) {
      case 'whatsapp': return l10n.whatsapp;
      case 'call': return l10n.call;
      case 'facebook': return l10n.facebook;
      case 'instagram': return l10n.instagram;
      case 'tiktok': return l10n.tiktok;
      case 'google': return l10n.google;
      case 'showroom': return l10n.showroom;
      case 'referral': return l10n.referral;
      case 'other': return l10n.other;
      default: return source;
    }
  }

  String _getOutcomeName(String outcome, AppLocalizations l10n) {
    switch (outcome) {
      case 'contacted': return l10n.contactedOutcome;
      case 'no_answer': return l10n.noAnswerOutcome;
      case 'requested_quote': return l10n.requestedQuoteOutcome;
      case 'postponed': return l10n.postponedOutcome;
      case 'interested': return l10n.interestedOutcome;
      case 'not_interested': return l10n.notInterestedOutcome;
      default: return outcome;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final sourceStats = _stats['source_stats'] as Map<String, dynamic>? ?? {};
    final outcomeStats = _stats['outcome_stats'] as Map<String, dynamic>? ?? {};
    final statusSections = _getStatusPieChartSections(l10n);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboardTitle),
        actions: [
          IconButton(icon: const Icon(Icons.people, color: Colors.blue), onPressed: () => context.push('/leads-list')),
          IconButton(icon: const Icon(Icons.settings, color: Colors.grey), onPressed: () => context.push('/settings')),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.overview, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStatCard(l10n.totalLeads, _totalLeads.toString(), Colors.blue),
                const SizedBox(width: 16),
                _buildStatCard(l10n.closedDeals, _closedDeals.toString(), Colors.green),
                const SizedBox(width: 16),
                _buildStatCard(l10n.newLeads, _newLeads.toString(), Colors.orange),
              ],
            ),

            const SizedBox(height: 32),
            Text(l10n.statusDistribution, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              height: 260,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: statusSections.isEmpty
                  ? Center(child: Text(l10n.noData, style: const TextStyle(color: Colors.grey)))
                  : Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: PieChart(
                      PieChartData(
                        sections: statusSections,
                        centerSpaceRadius: 30,
                        sectionsSpace: 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLegend(Colors.blue, l10n.newStatus),
                        _buildLegend(Colors.orange, l10n.contactedStatus),
                        _buildLegend(Colors.green, l10n.qualifiedStatus),
                        _buildLegend(Colors.purple, l10n.visitStatus),
                        _buildLegend(Colors.teal, l10n.closedStatus),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
            Text(l10n.channelPerformance, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            sourceStats.isEmpty
                ? Center(child: Text(l10n.noData, style: const TextStyle(color: Colors.grey)))
                : GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.4,
              children: sourceStats.entries.map((entry) {
                final source = entry.key;
                final count = entry.value as int;
                final percent = _totalLeads > 0 ? (count / _totalLeads * 100).toStringAsFixed(0) : '0';
                return _buildChannelCard(source, count, percent, l10n);
              }).toList(),
            ),

            const SizedBox(height: 32),
            Text(l10n.leadSources, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              height: 340,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: sourceStats.isEmpty
                  ? Center(child: Text(l10n.noData, style: const TextStyle(color: Colors.grey)))
                  : BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (sourceStats.values.fold<int>(0, (m, v) => (v as int) > m ? v : m) + 1).toDouble(),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          rod.toY.toStringAsFixed(0),
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final keys = sourceStats.keys.toList();
                          if (value.toInt() < keys.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                _getSourceName(keys[value.toInt()], l10n),
                                style: const TextStyle(fontSize: 10),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: true, drawVerticalLine: false),
                  barGroups: sourceStats.entries.toList().asMap().entries.map((entry) {
                    final index = entry.key;
                    final value = (entry.value.value as int).toDouble();
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: value,
                          color: Colors.blue,
                          width: 22,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 32),
            Text(l10n.contactResults, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              height: 340,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: outcomeStats.isEmpty
                  ? Center(child: Text(l10n.noData, style: const TextStyle(color: Colors.grey)))
                  : BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (outcomeStats.values.fold<int>(0, (m, v) => (v as int) > m ? v : m) + 1).toDouble(),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          rod.toY.toStringAsFixed(0),
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final keys = outcomeStats.keys.toList();
                          if (value.toInt() < keys.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                _getOutcomeName(keys[value.toInt()], l10n),
                                style: const TextStyle(fontSize: 9),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: true, drawVerticalLine: false),
                  barGroups: outcomeStats.entries.toList().asMap().entries.map((entry) {
                    final index = entry.key;
                    final value = (entry.value.value as int).toDouble();
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: value,
                          color: Colors.orange,
                          width: 22,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChannelCard(String source, int count, String percent, AppLocalizations l10n) {
    Color color;
    IconData icon;
    switch (source) {
      case 'whatsapp': color = Colors.green; icon = Icons.chat; break;
      case 'call': color = Colors.blue; icon = Icons.phone; break;
      case 'instagram': color = Colors.pink; icon = Icons.camera_alt; break;
      case 'facebook': color = Colors.indigo; icon = Icons.facebook; break;
      case 'tiktok': color = Colors.black87; icon = Icons.music_note; break;
      case 'google': color = Colors.red; icon = Icons.search; break;
      case 'showroom': color = Colors.orange; icon = Icons.store; break;
      case 'referral': color = Colors.purple; icon = Icons.people; break;
      default: color = Colors.grey; icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(_getSourceName(source, l10n), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(l10n.leadCount(count), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text('($percent%)', style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(width: 12, height: 12, color: color),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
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
            Text(value, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}