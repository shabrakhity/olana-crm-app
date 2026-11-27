import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/lead_model.dart';
import '../services/notes_service.dart';
import '../services/leads_service.dart';
import '../providers/auth_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';

class LeadDetailsScreen extends ConsumerStatefulWidget {
  final Lead lead;

  const LeadDetailsScreen({super.key, required this.lead});

  @override
  ConsumerState<LeadDetailsScreen> createState() => _LeadDetailsScreenState();
}

class _LeadDetailsScreenState extends ConsumerState<LeadDetailsScreen> {
  late Lead _lead;
  late String _currentStatus;
  final NotesService _notesService = NotesService();
  final LeadsService _leadsService = LeadsService();
  late Future<List<Map<String, dynamic>>> _notesFuture;
  bool _hasChanges = false;

  String? _selectedSalesId;
  List<Map<String, dynamic>> _salesTeam = [];
  bool _isAdmin = false;
  bool _loadingSales = true;

  @override
  void initState() {
    super.initState();
    _lead = widget.lead;
    const validStatuses = ['new', 'contacted', 'qualified', 'visit', 'closed', 'lost', 'followup'];
    _currentStatus = validStatuses.contains(_lead.status) ? _lead.status : 'new';
    _notesFuture = _notesService.getNotes(_lead.id);
    _loadUserDataAndSales();
  }

  Future<void> _loadUserDataAndSales() async {
    final userData = ref.read(currentUserProvider).value;
    if (userData == null) return;

    final isAdmin = userData['role'] == 'admin';
    setState(() {
      _isAdmin = isAdmin;
    });

    if (isAdmin) {
      final team = await _leadsService.getSalesTeam(userData['tenant_id']);
      setState(() {
        _salesTeam = team;
        _loadingSales = false;
      });
    } else {
      setState(() {
        _loadingSales = false;
      });
    }
  }

  void _refreshNotes() {
    setState(() {
      _notesFuture = _notesService.getNotes(_lead.id);
    });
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

  String _getContactTypeName(String? type, AppLocalizations l10n) {
    switch (type) {
      case 'call': return l10n.call;
      case 'whatsapp': return l10n.whatsapp;
      case 'showroom': return l10n.showroom;
      case 'meeting': return l10n.meeting;
      default: return l10n.logContactTitle;
    }
  }

  String _getOutcomeName(String? outcome, AppLocalizations l10n) {
    switch (outcome) {
      case 'contacted': return l10n.contactedOutcome;
      case 'no_answer': return l10n.noAnswerOutcome;
      case 'requested_quote': return l10n.requestedQuoteOutcome;
      case 'postponed': return l10n.postponedOutcome;
      case 'interested': return l10n.interestedOutcome;
      case 'not_interested': return l10n.notInterestedOutcome;
      default: return outcome ?? '';
    }
  }

  String _getRequestTypeName(String? type, AppLocalizations l10n) {
    switch (type) {
      case 'known': return l10n.requestTypeKnown;
      case 'unknown': return l10n.requestTypeUnknown;
      default: return l10n.requestTypeUnspecified;
    }
  }

  Future<void> _updateAssignment(String? newSalesId) async {
    if (newSalesId == null) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      await _leadsService.updateLeadAssignment(_lead.id, newSalesId);
      setState(() {
        _selectedSalesId = newSalesId;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.assignmentSuccess), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.assignmentError(e.toString())), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _addNote() async {
    final l10n = AppLocalizations.of(context)!;
    final userData = ref.read(currentUserProvider).value;
    final userId = userData?['id'];
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.userDataError), backgroundColor: Colors.red),
      );
      return;
    }

    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.addNoteTitle),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: l10n.noteHint),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                try {
                  await _notesService.addNote(_lead.id, userId, controller.text);
                  if (context.mounted) Navigator.pop(context);
                  _refreshNotes();
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.saveError(e.toString())), backgroundColor: Colors.red),
                    );
                  }
                }
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Future<void> _editLead() async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: _lead.name);
    final phoneController = TextEditingController(text: _lead.phone);
    final addressController = TextEditingController(text: _lead.address);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.editLeadTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: InputDecoration(labelText: l10n.name)),
            const SizedBox(height: 16),
            TextField(controller: phoneController, decoration: InputDecoration(labelText: l10n.phone)),
            const SizedBox(height: 16),
            TextField(controller: addressController, decoration: InputDecoration(labelText: l10n.address)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          ElevatedButton(
            onPressed: () async {
              try {
                await _leadsService.updateLead(
                  _lead.id,
                  name: nameController.text.trim(),
                  phone: phoneController.text.trim(),
                  address: addressController.text.trim(),
                );
                if (context.mounted) Navigator.pop(context);
                setState(() {
                  _lead = _lead.copyWith(
                    name: nameController.text.trim(),
                    phone: phoneController.text.trim(),
                    address: addressController.text.trim(),
                  );
                });
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.saveError(e.toString())), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Future<void> _addFollowup() async {
    final l10n = AppLocalizations.of(context)!;
    final noteController = TextEditingController();
    DateTime? selectedDate;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.addFollowupTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: noteController,
                decoration: InputDecoration(labelText: l10n.followupNote),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setDialogState(() => selectedDate = picked);
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(labelText: l10n.nextFollowup),
                  child: Text(
                    selectedDate == null ? l10n.pickDate : DateFormat('yyyy-MM-dd').format(selectedDate!),
                    style: TextStyle(color: selectedDate == null ? Colors.grey : Colors.black),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            ElevatedButton(
              onPressed: () async {
                if (selectedDate != null && noteController.text.isNotEmpty) {
                  try {
                    await _leadsService.addFollowup(_lead.id, selectedDate!, noteController.text);
                    if (context.mounted) Navigator.pop(context);
                    setState(() {
                      _lead = _lead.copyWith(nextFollowupAt: selectedDate!.toIso8601String());
                    });
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.saveError(e.toString())), backgroundColor: Colors.red),
                      );
                    }
                  }
                }
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logContact() async {
    final l10n = AppLocalizations.of(context)!;
    String selectedType = 'call';
    String selectedOutcome = 'contacted';
    final noteController = TextEditingController();
    DateTime? nextDate;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.logContactTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: InputDecoration(labelText: l10n.contactTypeLabel),
                  items: [
                    DropdownMenuItem(value: 'call', child: Text(l10n.call)),
                    DropdownMenuItem(value: 'whatsapp', child: Text(l10n.whatsapp)),
                    DropdownMenuItem(value: 'showroom', child: Text(l10n.showroom)),
                    DropdownMenuItem(value: 'meeting', child: Text(l10n.meeting)),
                  ],
                  onChanged: (v) => setDialogState(() => selectedType = v!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedOutcome,
                  decoration: InputDecoration(labelText: l10n.outcomeLabel),
                  items: [
                    DropdownMenuItem(value: 'contacted', child: Text(l10n.contactedOutcome)),
                    DropdownMenuItem(value: 'no_answer', child: Text(l10n.noAnswerOutcome)),
                    DropdownMenuItem(value: 'requested_quote', child: Text(l10n.requestedQuoteOutcome)),
                    DropdownMenuItem(value: 'postponed', child: Text(l10n.postponedOutcome)),
                    DropdownMenuItem(value: 'interested', child: Text(l10n.interestedOutcome)),
                    DropdownMenuItem(value: 'not_interested', child: Text(l10n.notInterestedOutcome)),
                  ],
                  onChanged: (v) => setDialogState(() => selectedOutcome = v!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration: InputDecoration(labelText: l10n.noteOptional),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 1)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() => nextDate = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(labelText: l10n.nextFollowupOptional),
                    child: Text(
                      nextDate == null ? l10n.autoFollowup : DateFormat('yyyy-MM-dd').format(nextDate!),
                      style: TextStyle(color: nextDate == null ? Colors.grey : Colors.black),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _leadsService.logContact(
                    _lead.id,
                    selectedType,
                    selectedOutcome,
                    noteController.text.trim().isEmpty ? null : noteController.text.trim(),
                    nextDate,
                  );
                  if (context.mounted) Navigator.pop(context);
                  setState(() {
                    _lead = _lead.copyWith(
                      nextFollowupAt: nextDate?.toIso8601String() ??
                          ((selectedOutcome == 'no_answer' || selectedOutcome == 'postponed')
                              ? DateTime.now().add(const Duration(days: 3)).toIso8601String()
                              : _lead.nextFollowupAt),
                    );
                  });
                  _refreshNotes();
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.saveError(e.toString())), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _callLead() async {
    final l10n = AppLocalizations.of(context)!;
    final Uri launchUri = Uri(scheme: 'tel', path: _lead.phone);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cannotOpenDialer), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _whatsappLead() async {
    final l10n = AppLocalizations.of(context)!;
    final cleanPhone = _lead.phone.replaceAll(RegExp(r'[^\d]'), '');
    final Uri launchUri = Uri.parse('https://wa.me/$cleanPhone');
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cannotOpenWhatsapp), backgroundColor: Colors.red),
      );
    }
  }

  Future<bool> _onWillPop() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_hasChanges) return true;

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.unsavedChanges),
        content: Text(l10n.confirmExit),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, 'cancel'), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, 'discard'),
            child: Text(l10n.discard, style: const TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _leadsService.updateLeadStatus(_lead.id, _currentStatus);
                if (context.mounted) Navigator.pop(context, 'save');
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.saveError(e.toString())), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: Text(l10n.saveAndExit),
          ),
        ],
      ),
    );

    return result == 'save' || result == 'discard';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    String formattedDate = 'غير محدد';
    if (_lead.nextFollowupAt != null) {
      try {
        formattedDate = DateFormat('yyyy-MM-dd').format(DateTime.parse(_lead.nextFollowupAt!));
      } catch (e) {
        formattedDate = _lead.nextFollowupAt!;
      }
    }

    return WillPopScope(
      onWillPop: _onWillPop,
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(_lead.name),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                final canPop = await _onWillPop();
                if (canPop && mounted) Navigator.pop(context);
              },
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_comment, color: Colors.purple),
                onPressed: _logContact,
                tooltip: l10n.logContactTitle,
              ),
              IconButton(icon: const Icon(Icons.edit, color: Colors.orange), onPressed: _editLead),
              IconButton(icon: const Icon(Icons.phone, color: Colors.blue), onPressed: _callLead),
              IconButton(icon: const Icon(Icons.message, color: Colors.green), onPressed: _whatsappLead),
            ],
            bottom: TabBar(
              tabs: [
                Tab(text: l10n.overviewTab, icon: const Icon(Icons.info_outline)),
                Tab(text: l10n.notesTab, icon: const Icon(Icons.note)),
                Tab(text: l10n.historyTab, icon: const Icon(Icons.history)),
              ],
              indicatorColor: Colors.blue,
              labelColor: Colors.blue,
              unselectedLabelColor: Colors.grey,
            ),
          ),
          body: TabBarView(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Colors.blue.shade100,
                                  child: Text(
                                    _lead.name.isNotEmpty ? _lead.name.substring(0, 1) : '؟',
                                    style: const TextStyle(fontSize: 24, color: Colors.blue, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_lead.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(_lead.phone, style: TextStyle(color: Colors.grey.shade600)),
                                    if (_lead.address != null && _lead.address!.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(_lead.address!, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                            const Divider(height: 32),
                            if (_lead.source != null) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(l10n.sourceLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    _getSourceName(_lead.source!, l10n),
                                    style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            if (_lead.sourceDetails != null && _lead.sourceDetails!.isNotEmpty) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(l10n.sourceDetailsLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Flexible(
                                    child: Text(
                                      _lead.sourceDetails!,
                                      style: const TextStyle(color: Colors.grey),
                                      textAlign: TextAlign.left,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],
                            if (_lead.requestType != null) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(l10n.requestTypeLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    _getRequestTypeName(_lead.requestType, l10n),
                                    style: const TextStyle(color: Colors.purple, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            if (_lead.customData != null && _lead.customData!.containsKey('details')) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(l10n.requestDetailsLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Flexible(
                                    child: Text(
                                      _lead.customData!['details'] ?? '',
                                      style: const TextStyle(color: Colors.grey),
                                      textAlign: TextAlign.left,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],
                            if (_isAdmin && !_loadingSales) ...[
                              const Divider(height: 32),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(l10n.assignToSalesLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  DropdownButton<String>(
                                    value: _salesTeam.any((s) => s['id'] == _lead.assignedToName)
                                        ? _lead.assignedToName
                                        : null,
                                    hint: Text(l10n.selectSales),
                                    items: _salesTeam.map<DropdownMenuItem<String>>((sales) {
                                      return DropdownMenuItem<String>(
                                        value: sales['id'] as String,
                                        child: Text(sales['full_name'] ?? l10n.unknown),
                                      );
                                    }).toList(),
                                    onChanged: _updateAssignment,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(l10n.customerStatusLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                                DropdownButton<String>(
                                  value: _currentStatus,
                                  items: [
                                    DropdownMenuItem(value: 'new', child: Text(l10n.statusNew)),
                                    DropdownMenuItem(value: 'contacted', child: Text(l10n.statusContacted)),
                                    DropdownMenuItem(value: 'qualified', child: Text(l10n.statusQualified)),
                                    DropdownMenuItem(value: 'visit', child: Text(l10n.statusVisit)),
                                    DropdownMenuItem(value: 'closed', child: Text(l10n.statusClosed)),
                                    DropdownMenuItem(value: 'lost', child: Text(l10n.statusLost)),
                                    DropdownMenuItem(value: 'followup', child: Text(l10n.statusFollowup)),
                                  ],
                                  onChanged: (value) async {
                                    if (value != null && value != _currentStatus) {
                                      setState(() {
                                        _currentStatus = value;
                                        _hasChanges = true;
                                      });
                                      try {
                                        await _leadsService.updateLeadStatus(_lead.id, value);
                                      } catch (e) {
                                        if (mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(l10n.saveError(e.toString())), backgroundColor: Colors.red),
                                          );
                                        }
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(l10n.nextFollowupLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Row(
                                  children: [
                                    Text(
                                      formattedDate,
                                      style: TextStyle(
                                        color: _lead.nextFollowupAt != null ? Colors.blue : Colors.grey,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                                      onPressed: _addFollowup,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(l10n.createdAtLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(
                                  DateFormat('yyyy-MM-dd').format(_lead.createdAt),
                                  style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.notesAndFollowups, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        TextButton.icon(onPressed: _addNote, icon: const Icon(Icons.add, size: 18), label: Text(l10n.addNote)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _notesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
                        }
                        if (snapshot.hasError) {
                          return Center(child: Text(l10n.loadNotesError(snapshot.error.toString()), style: const TextStyle(color: Colors.red)));
                        }
                        final notes = snapshot.data ?? [];
                        if (notes.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Text(l10n.noNotes, style: const TextStyle(color: Colors.grey)),
                            ),
                          );
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: notes.length,
                          itemBuilder: (context, index) {
                            final note = notes[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: const Icon(Icons.note, color: Colors.blue),
                                title: Text(note['content'] ?? ''),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(l10n.historyTab, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    if (_lead.followupHistory.isEmpty)
                      Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(l10n.noFollowups, style: const TextStyle(color: Colors.grey))))
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _lead.followupHistory.length,
                        itemBuilder: (context, index) {
                          final followup = _lead.followupHistory[index];
                          final date = DateTime.parse(followup['date']);
                          final isContact = followup['type'] == 'contact';
                          final contactType = followup['contact_type'];
                          final outcome = followup['outcome'];

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Icon(
                                isContact ? Icons.phone_in_talk : Icons.history,
                                color: isContact ? Colors.green : Colors.purple,
                              ),
                              title: Text(
                                isContact
                                    ? '${_getContactTypeName(contactType, l10n)} - ${_getOutcomeName(outcome, l10n)}'
                                    : l10n.statusFollowup,
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(DateFormat('yyyy-MM-dd').format(date)),
                                  if (followup['note'] != null && followup['note'].isNotEmpty)
                                    Text(followup['note']),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}