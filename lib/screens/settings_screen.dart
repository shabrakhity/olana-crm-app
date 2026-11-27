import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../services/export_service.dart';
import '../l10n/app_localizations.dart'; // <--- ضيف ده

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _companyNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  final SupabaseClient _supabase = Supabase.instance.client;
  final ExportService _exportService = ExportService();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userData = ref.read(currentUserProvider).value;
    if (userData == null) return;

    setState(() {
      _emailController.text = _supabase.auth.currentUser?.email ?? '';
    });

    final tenantData = await _supabase
        .from('tenants')
        .select('name')
        .eq('id', userData['tenant_id'])
        .maybeSingle();

    if (tenantData != null) {
      setState(() {
        _companyNameController.text = tenantData['name'] ?? '';
      });
    }
  }

  Future<void> _saveCompanyName() async {
    if (_companyNameController.text.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;
    setState(() => _loading = true);
    try {
      final userData = ref.read(currentUserProvider).value;
      if (userData == null) return;

      await _supabase
          .from('tenants')
          .update({'name': _companyNameController.text})
          .eq('id', userData['tenant_id']);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.companyNameUpdated), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.saveError(e.toString())), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _changePassword() async {
    if (_passwordController.text.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;
    setState(() => _loading = true);
    try {
      await _supabase.auth.updateUser(
        UserAttributes(password: _passwordController.text),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.passwordChanged), backgroundColor: Colors.green),
        );
        _passwordController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.saveError(e.toString())), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _exportData() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _loading = true);
    try {
      final userData = ref.read(currentUserProvider).value;
      if (userData == null) return;

      await _exportService.exportLeadsToCsv(userData['tenant_id']);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.exportSuccess), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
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
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        actions: [
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language),
            tooltip: l10n.changeLanguageTooltip,
            onSelected: (locale) {
              ref.read(localeProvider.notifier).setLocale(locale);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: const Locale('ar', ''),
                child: Text(l10n.arabic),
              ),
              PopupMenuItem(
                value: const Locale('en', ''),
                child: Text(l10n.english),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // قسم بيانات الشركة
                Text(l10n.companyData, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextField(
                  controller: _companyNameController,
                  decoration: InputDecoration(
                    labelText: l10n.companyName,
                    prefixIcon: const Icon(Icons.business),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _saveCompanyName,
                    child: _loading ? const CircularProgressIndicator() : Text(l10n.saveCompanyName),
                  ),
                ),

                const Divider(height: 48),

                // قسم اللغة (في الإعدادات)
                Text(l10n.language, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                DropdownButtonFormField<Locale>(
                  value: currentLocale,
                  decoration: InputDecoration(
                    labelText: l10n.chooseLanguage,
                    prefixIcon: const Icon(Icons.language),
                  ),
                  items: [
                    DropdownMenuItem(value: const Locale('ar', ''), child: Text(l10n.arabic)),
                    DropdownMenuItem(value: const Locale('en', ''), child: Text(l10n.english)),
                  ],
                  onChanged: (locale) {
                    if (locale != null) {
                      ref.read(localeProvider.notifier).setLocale(locale);
                    }
                  },
                ),

                const Divider(height: 48),

                // قسم بيانات المستخدم
                Text(l10n.personalData, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: l10n.email,
                    prefixIcon: const Icon(Icons.email),
                  ),
                  enabled: false,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: l10n.newPassword,
                    prefixIcon: const Icon(Icons.lock),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _changePassword,
                    child: Text(l10n.changePassword),
                  ),
                ),

                const Divider(height: 48),

                // قسم تصدير البيانات
                Text(l10n.exportData, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Text(l10n.exportDescription, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _exportData,
                    icon: const Icon(Icons.download),
                    label: Text(l10n.exportToCsv),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}