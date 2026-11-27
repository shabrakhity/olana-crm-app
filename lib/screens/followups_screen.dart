import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models/lead_model.dart';
import '../services/leads_service.dart';
import '../providers/auth_provider.dart';
import '../l10n/app_localizations.dart'; // <--- ضيف ده

class FollowupsScreen extends ConsumerStatefulWidget {
  const FollowupsScreen({super.key});

  @override
  ConsumerState<FollowupsScreen> createState() => _FollowupsScreenState();
}

class _FollowupsScreenState extends ConsumerState<FollowupsScreen> {
  final LeadsService _leadsService = LeadsService();
  Future<List<Lead>>? _followupsFuture;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFollowups();
    });
  }

  void _loadFollowups() {
    final userData = ref.read(currentUserProvider).value;
    if (userData == null) return;

    final isAdmin = userData['role'] == 'admin';
    setState(() {
      _followupsFuture = _leadsService.getTodayFollowups(
        userData['tenant_id'],
        userId: userData['id'],
        isAdmin: isAdmin,
      );
    });
  }

  void _refresh() {
    _loadFollowups();
  }

  String _getStatusName(String status, AppLocalizations l10n) {
    switch (status) {
      case 'new': return l10n.statusNew;
      case 'contacted': return l10n.statusContacted;
      case 'qualified': return l10n.statusQualified;
      case 'visit': return l10n.statusVisit;
      case 'closed': return l10n.statusClosed;
      case 'lost': return l10n.statusLost;
      case 'followup': return l10n.statusFollowup;
      default: return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'new': return Colors.blue;
      case 'contacted': return Colors.orange;
      case 'qualified': return Colors.green;
      case 'visit': return Colors.purple;
      case 'closed': return Colors.teal;
      case 'lost': return Colors.red;
      case 'followup': return Colors.brown;
      default: return Colors.grey;
    }
  }

  bool _isToday(String? dateStr) {
    if (dateStr == null) return false;
    try {
      final date = DateTime.parse(dateStr).toLocal();
      final now = DateTime.now();
      return date.year == now.year && date.month == now.month && date.day == now.day;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // <--- الترجمة

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.todayFollowups),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      body: _followupsFuture == null
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<Lead>>(
        future: _followupsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(l10n.followupsLoadError, style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          final leads = snapshot.data ?? [];

          if (leads.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async => _refresh(),
              child: ListView(
                children: [
                  const SizedBox(height: 100),
                  Center(
                    child: Text(l10n.noFollowupsToday, style: const TextStyle(fontSize: 18, color: Colors.grey)),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: leads.length,
              itemBuilder: (context, index) {
                final lead = leads[index];
                final isToday = _isToday(lead.nextFollowupAt);
                final statusColor = _getStatusColor(lead.status);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    onTap: () async {
                      await context.push('/lead-details', extra: lead);
                      _refresh();
                    },
                    leading: Container(
                      width: 50, height: 50,
                      decoration: BoxDecoration(
                        color: (isToday ? Colors.orange : Colors.red).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.person_outline, color: isToday ? Colors.orange : Colors.red),
                    ),
                    title: Text(lead.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(lead.phone, style: TextStyle(color: Colors.grey.shade600)),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(isToday ? Icons.today : Icons.warning, size: 14, color: isToday ? Colors.orange : Colors.red),
                              const SizedBox(width: 4),
                              Text(
                                isToday ? l10n.today : l10n.overdue,
                                style: TextStyle(fontSize: 12, color: isToday ? Colors.orange : Colors.red, fontWeight: FontWeight.bold),
                              ),
                              if (lead.nextFollowupAt != null) ...[
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('yyyy-MM-dd').format(DateTime.parse(lead.nextFollowupAt!)),
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                                ),
                              ],
                            ],
                          ),
                          if (lead.assignedToName != null)
                            Text(
                              '${l10n.responsible} ${lead.assignedToName}',
                              style: TextStyle(fontSize: 12, color: Colors.blue.shade400),
                            ),
                        ],
                      ),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getStatusName(lead.status, l10n),
                        style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}