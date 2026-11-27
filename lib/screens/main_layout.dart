import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/auth_provider.dart';
import '../l10n/app_localizations.dart';

class MainLayout extends ConsumerStatefulWidget {
  final Widget child;

  const MainLayout({super.key, required this.child});

  @override
  ConsumerState<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends ConsumerState<MainLayout> {
  Future<bool> _checkSubscription(String tenantId) async {
    try {
      final response = await Supabase.instance.client
          .from('subscriptions')
          .select('status')
          .eq('tenant_id', tenantId)
          .maybeSingle();

      if (response == null) return false;
      return response['status'] == 'active';
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final l10n = AppLocalizations.of(context)!;

    return userAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, _) => Scaffold(body: Center(child: Text('خطأ: $err'))),
      data: (userData) {
        final userRole = userData?['role'] ?? 'sales';
        final isAdmin = userRole == 'admin';
        final isOwner = userData?['is_owner'] ?? false;
        final tenantId = userData?['tenant_id'];

        final enabledFeatures = (userData?['tenants']?['enabled_features'] as List?) ?? [];
        bool hasFeature(String feature) => enabledFeatures.contains(feature);

        // ✅ التحقق من الاشتراك (للمالك فقط، عشان ميتقفلش)
        if (!isOwner) {
          return FutureBuilder<bool>(
            future: _checkSubscription(tenantId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }
              final isActive = snapshot.data ?? false;
              if (!isActive) {
                // لو مش نشط: نعرض شاشة "الاشتراك متوقف"
                // لو المستخدم أدمن، يظهرله زرار تجديد، لو سيلز، يظهرله رسالة تواصل مع المدير
                return _buildSuspendedScreen(l10n, context, isAdmin);
              }
              return _buildMainLayout(context, l10n, isAdmin, isOwner, hasFeature);
            },
          );
        }

        return _buildMainLayout(context, l10n, isAdmin, isOwner, hasFeature);
      },
    );
  }

  Widget _buildSuspendedScreen(AppLocalizations l10n, BuildContext context, bool isAdmin) {
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings), // أو أي عنوان
        automaticallyImplyLeading: false, // إخفاء زرار الرجوع
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n.logout,
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded, size: 80, color: Colors.orange),
            const SizedBox(height: 24),
            Text(
              'اشتراكك متوقف',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'يرجى تجديد الاشتراك للاستمرار في استخدام التطبيق.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            if (isAdmin)
              ElevatedButton(
                onPressed: () => context.go('/pricing'), // <--- غيرنا لـ go
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
                child: const Text('تجديد الاشتراك', style: TextStyle(color: Colors.white)),
              )
            else
              const Text(
                'تواصل مع المدير لتجديد الاشتراك.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }
  Widget _buildMainLayout(
      BuildContext context,
      AppLocalizations l10n,
      bool isAdmin,
      bool isOwner,
      bool Function(String) hasFeature,
      ) {
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 250,
            color: const Color(0xFF1E293B),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Row(
                    children: [
                      Icon(Icons.business, color: Colors.blue, size: 30),
                      SizedBox(width: 12),
                      Text(
                        'Olana CRM',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white24),

                if (hasFeature('dashboard'))
                  _buildSidebarItem(icon: Icons.dashboard, title: l10n.dashboard, route: '/dashboard', context: context),
                if (hasFeature('leads'))
                  _buildSidebarItem(icon: Icons.people, title: l10n.leads, route: '/leads-list', context: context),
                if (hasFeature('tasks'))
                  _buildSidebarItem(icon: Icons.task, title: l10n.tasks, route: '/tasks', context: context),
                if (hasFeature('followups'))
                  _buildSidebarItem(icon: Icons.history, title: l10n.followups, route: '/followups', context: context),

                if (isAdmin) ...[
                  if (hasFeature('reports'))
                    _buildSidebarItem(icon: Icons.bar_chart, title: l10n.reports, route: '/reports', context: context),
                  if (hasFeature('reactivation'))
                    _buildSidebarItem(icon: Icons.upload_file, title: l10n.reactivation, route: '/reactivation', context: context),
                  if (hasFeature('pricing'))
                    _buildSidebarItem(icon: Icons.attach_money, title: l10n.pricing, route: '/pricing', context: context),
                  if (hasFeature('team'))
                    _buildSidebarItem(icon: Icons.group, title: l10n.team, route: '/team', context: context),
                  if (hasFeature('settings'))
                    _buildSidebarItem(icon: Icons.settings, title: l10n.settings, route: '/settings', context: context),
                ],

                if (isOwner)
                  _buildSidebarItem(icon: Icons.admin_panel_settings, title: l10n.superAdmin, route: '/super-admin', context: context),

                const Spacer(),
                _buildSidebarItem(icon: Icons.logout, title: l10n.logout, route: '/login', context: context, isLogout: true),
                const SizedBox(height: 16),
              ],
            ),
          ),
          Expanded(child: widget.child),
        ],
      ),
    );
  }

  Widget _buildSidebarItem({
    required IconData icon,
    required String title,
    required String route,
    required BuildContext context,
    bool isLogout = false,
  }) {
    final isActive = GoRouterState.of(context).uri.toString() == route;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Icon(icon, color: isActive ? Colors.white : Colors.white70),
        title: Text(
          title,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white70,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        selected: isActive,
        selectedTileColor: Colors.blue.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        onTap: () async {
          if (isLogout) {
            await Supabase.instance.client.auth.signOut();
            if (context.mounted) context.go('/login');
          } else {
            context.go(route);
          }
        },
      ),
    );
  }
}