import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models/lead_model.dart';
import '../services/leads_service.dart';
import '../providers/auth_provider.dart';
import '../l10n/app_localizations.dart'; // <--- ضيف ده

class AddLeadScreen extends ConsumerStatefulWidget {
  const AddLeadScreen({super.key});

  @override
  ConsumerState<AddLeadScreen> createState() => _AddLeadScreenState();
}

class _AddLeadScreenState extends ConsumerState<AddLeadScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _sourceDetailsController = TextEditingController();
  final _customDataController = TextEditingController();

  String _selectedSource = 'whatsapp';
  String _selectedStatus = 'new';
  String _requestType = 'known';
  DateTime? _selectedDate;
  bool _loading = false;

  String? _selectedSalesId;
  List<Map<String, dynamic>> _salesTeam = [];
  bool _isAdmin = false;

  final LeadsService _leadsService = LeadsService();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userData = ref.read(currentUserProvider).value;
    if (userData == null) return;

    final isAdmin = userData['role'] == 'admin';
    setState(() {
      _isAdmin = isAdmin;
      _selectedSalesId = userData['id'];
    });

    if (isAdmin) {
      final team = await _leadsService.getSalesTeam(userData['tenant_id']);
      setState(() {
        _salesTeam = team;
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveLead() async {
    final l10n = AppLocalizations.of(context)!;
    if (_nameController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pleaseEnterNameAndPhone), backgroundColor: Colors.red),
      );
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.followupDateRequired),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final userData = ref.read(currentUserProvider).value;
      if (userData == null) return;

      final tenantId = userData['tenant_id'];
      final assignedTo = _selectedSalesId ?? userData['id'];

      Map<String, dynamic> customData = {};
      if (_requestType == 'known' && _customDataController.text.isNotEmpty) {
        customData['details'] = _customDataController.text.trim();
      }

      final newLead = Lead(
        id: '',
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        source: _selectedSource,
        sourceDetails: _sourceDetailsController.text.trim(),
        status: _selectedStatus,
        requestType: _requestType,
        customData: customData,
        createdAt: DateTime.now(),
        nextFollowupAt: _selectedDate!.toIso8601String(),
      );

      await _leadsService.addLead(newLead, tenantId, assignedTo);

      if (mounted) {
        context.pop(true);
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.saveError(e.toString())), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // <--- الترجمة

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addLeadTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.customerName,
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: l10n.phoneNumber,
                prefixIcon: const Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: l10n.address,
                prefixIcon: const Icon(Icons.location_on),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _requestType,
              decoration: InputDecoration(
                labelText: l10n.isCustomerAware,
                prefixIcon: const Icon(Icons.fact_check),
              ),
              items: [
                DropdownMenuItem(value: 'known', child: Text(l10n.yesKnown)),
                DropdownMenuItem(value: 'unknown', child: Text(l10n.noNeedConsultation)),
              ],
              onChanged: (value) {
                setState(() => _requestType = value!);
              },
            ),
            const SizedBox(height: 16),
            if (_requestType == 'known')
              TextField(
                controller: _customDataController,
                decoration: InputDecoration(
                  labelText: l10n.requestDetails,
                  prefixIcon: const Icon(Icons.design_services),
                  hintText: l10n.requestDetailsHint,
                ),
                maxLines: 2,
              ),
            if (_requestType == 'known') const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedSource,
              decoration: InputDecoration(
                labelText: l10n.customerSource,
                prefixIcon: const Icon(Icons.source),
              ),
              items: [
                DropdownMenuItem(value: 'whatsapp', child: Text(l10n.whatsapp)),
                DropdownMenuItem(value: 'call', child: Text(l10n.call)),
                DropdownMenuItem(value: 'facebook', child: Text(l10n.facebook)),
                DropdownMenuItem(value: 'instagram', child: Text(l10n.instagram)),
                DropdownMenuItem(value: 'tiktok', child: Text(l10n.tiktok)),
                DropdownMenuItem(value: 'google', child: Text(l10n.google)),
                DropdownMenuItem(value: 'showroom', child: Text(l10n.showroom)),
                DropdownMenuItem(value: 'referral', child: Text(l10n.referral)),
                DropdownMenuItem(value: 'other', child: Text(l10n.other)),
              ],
              onChanged: (value) {
                setState(() => _selectedSource = value!);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _sourceDetailsController,
              decoration: InputDecoration(
                labelText: l10n.sourceDetails,
                prefixIcon: const Icon(Icons.info_outline),
                hintText: l10n.sourceDetailsHint,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: InputDecoration(
                labelText: l10n.customerStatus,
                prefixIcon: const Icon(Icons.info_outline),
              ),
              items: [
                DropdownMenuItem(value: 'new', child: Text(l10n.statusNew)),
                DropdownMenuItem(value: 'contacted', child: Text(l10n.statusContacted)),
                DropdownMenuItem(value: 'qualified', child: Text(l10n.statusQualified)),
                DropdownMenuItem(value: 'visit', child: Text(l10n.statusVisit)),
              ],
              onChanged: (value) {
                setState(() => _selectedStatus = value!);
              },
            ),
            const SizedBox(height: 16),
            if (_isAdmin)
              DropdownButtonFormField<String>(
                value: _selectedSalesId,
                decoration: InputDecoration(
                  labelText: l10n.assignToSales,
                  prefixIcon: const Icon(Icons.person_add),
                ),
                items: _salesTeam.map<DropdownMenuItem<String>>((sales) {
                  return DropdownMenuItem<String>(
                    value: sales['id'] as String,
                    child: Text(sales['full_name'] ?? l10n.unknown),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedSalesId = value);
                },
              ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.nextFollowupDate,
                  prefixIcon: const Icon(Icons.calendar_today),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: _selectedDate == null ? Colors.red : Colors.grey,
                      width: _selectedDate == null ? 1.5 : 1,
                    ),
                  ),
                  errorText: _selectedDate == null ? l10n.required : null,
                ),
                child: Text(
                  _selectedDate == null
                      ? l10n.pickFollowupDate
                      : DateFormat('yyyy-MM-dd').format(_selectedDate!),
                  style: TextStyle(
                    color: _selectedDate == null ? Colors.red : Colors.black,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _loading ? null : _saveLead,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(l10n.saveCustomer, style: const TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}