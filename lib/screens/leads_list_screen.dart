import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/lead_model.dart';
import '../services/leads_service.dart';
import '../providers/auth_provider.dart';
import '../l10n/app_localizations.dart'; // <--- ضيف ده

class LeadsListScreen extends ConsumerStatefulWidget {
  const LeadsListScreen({super.key});

  @override
  ConsumerState<LeadsListScreen> createState() => _LeadsListScreenState();
}

class _LeadsListScreenState extends ConsumerState<LeadsListScreen> {
  final LeadsService _leadsService = LeadsService();
  Future<List<Lead>>? _leadsFuture;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLeads();
    });
  }

  void _loadLeads() {
    final userData = ref.read(currentUserProvider).value;
    if (userData == null) return;

    final isAdmin = userData['role'] == 'admin';
    setState(() {
      _leadsFuture = _leadsService.getLeads(
        userData['tenant_id'],
        userId: userData['id'],
        isAdmin: isAdmin,
      );
    });
  }

  void _refresh() {
    _loadLeads();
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // <--- الترجمة

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.leads),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
          IconButton(
            icon: const Icon(Icons.add, color: Colors.blue),
            onPressed: () async {
              final result = await context.push('/add-lead');
              if (result == true) _refresh();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchHint,                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),

          // فلاتر الحالة
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip(l10n.all, 'all'),
                _buildFilterChip(l10n.statusNew, 'new'),
                _buildFilterChip(l10n.statusContacted, 'contacted'),
                _buildFilterChip(l10n.statusQualified, 'qualified'),
                _buildFilterChip(l10n.statusVisit, 'visit'),
                _buildFilterChip(l10n.statusClosed, 'closed'),
                _buildFilterChip(l10n.statusLost, 'lost'),
                _buildFilterChip(l10n.statusFollowup, 'followup'),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // قايمة الليدز
          Expanded(
            child: _leadsFuture == null
                ? const Center(child: CircularProgressIndicator())
                : FutureBuilder<List<Lead>>(
              future: _leadsFuture,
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
                        Text(
                          'فشل في جلب البيانات',
                          style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  );
                }

                var leads = snapshot.data ?? [];

                if (_searchQuery.isNotEmpty) {
                  leads = leads.where((l) =>
                  l.name.contains(_searchQuery) || l.phone.contains(_searchQuery)).toList();
                }
                if (_filterStatus != 'all') {
                  leads = leads.where((l) => l.status == _filterStatus).toList();
                }

                if (leads.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async => _refresh(),
                    child: ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('مفيش نتائج مطابقة.')),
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
                      final color = _getStatusColor(lead.status);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
                          ],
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
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.person_outline, color: color),
                          ),
                          title: Text(
                            lead.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(lead.phone, style: TextStyle(color: Colors.grey.shade600)),
                                if (lead.address != null && lead.address!.isNotEmpty)
                                  Text(lead.address!, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                                if (lead.assignedToName != null)
                                  Text(
                                    '${l10n.responsible} ${lead.assignedToName}',                                    style: TextStyle(fontSize: 12, color: Colors.blue.shade400),
                                  ),
                              ],
                            ),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _getStatusName(lead.status, l10n),
                              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterStatus == value;
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _filterStatus = selected ? value : 'all');
        },
        selectedColor: Colors.blue.withOpacity(0.2),
        labelStyle: TextStyle(
          color: isSelected ? Colors.blue : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}