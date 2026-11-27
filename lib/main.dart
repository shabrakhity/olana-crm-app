import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'l10n/app_localizations.dart';
import 'providers/locale_provider.dart';

// استيراد الشاشات
import 'screens/leads_list_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/reactivation_screen.dart';
import 'screens/followups_screen.dart';
import 'screens/signup_screen.dart';
import 'core/supabase_config.dart';
import 'core/app_theme.dart';
import 'auth/login_screen.dart';
import 'screens/dashboard.dart';
import 'screens/add_lead_screen.dart';
import 'screens/lead_details_screen.dart';
import 'models/lead_model.dart';
import 'screens/main_layout.dart';
import 'screens/settings_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/pricing_screen.dart';
import 'screens/team_management_screen.dart';
import 'screens/super_admin_screen.dart'; // <--- ضيف ده

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );
  runApp(const ProviderScope(child: OlanaApp()));
}

// المسارات اللي محتاجة دور أدمن
final List<String> _adminRoutes = [
  '/admin-dashboard',
  '/reports',
  '/reactivation',
  '/team',
  '/settings',
  '/pricing',
  '/super-admin', // <--- ضيف ده
];

final _router = GoRouter(
  initialLocation: '/login',
  redirect: (context, state) async {
    final session = Supabase.instance.client.auth.currentSession;
    final isLoggedIn = session != null;
    final location = state.matchedLocation;
    final isAuthRoute = location == '/login' || location == '/signup';

    if (!isLoggedIn && !isAuthRoute) {
      return '/login';
    }
    if (isLoggedIn && isAuthRoute) {
      return '/dashboard';
    }
    if (isLoggedIn && _adminRoutes.contains(location)) {
      final profile = await Supabase.instance.client
          .from('profiles')
          .select('role')
          .eq('id', session.user.id)
          .maybeSingle();
      if (profile == null || profile['role'] != 'admin') {
        return '/dashboard';
      }
    }
    return null;
  },
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text(
        'الصفحة مش موجودة: ${state.matchedLocation}',
        style: const TextStyle(fontSize: 18),
      ),
    ),
  ),
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (_, __) => const SignupScreen()),
    ShellRoute(
      builder: (context, state, child) => MainLayout(child: child),
      routes: [
        GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
        GoRoute(path: '/leads-list', builder: (_, __) => const LeadsListScreen()),
        GoRoute(path: '/tasks', builder: (_, __) => const TasksScreen()),
        GoRoute(path: '/followups', builder: (_, __) => const FollowupsScreen()),
        GoRoute(
          path: '/lead-details',
          builder: (context, state) => LeadDetailsScreen(lead: state.extra as Lead),
        ),
        GoRoute(path: '/admin-dashboard', builder: (_, __) => const AdminDashboardScreen()),
        GoRoute(path: '/reports', builder: (_, __) => const ReportsScreen()),
        GoRoute(path: '/reactivation', builder: (_, __) => const ReactivationScreen()),
        GoRoute(path: '/team', builder: (_, __) => const TeamManagementScreen()),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
        GoRoute(path: '/pricing', builder: (_, __) => const PricingScreen()),
        GoRoute(path: '/super-admin', builder: (_, __) => const SuperAdminScreen()), // <--- ضيف ده
      ],
    ),
    GoRoute(path: '/add-lead', builder: (_, __) => const AddLeadScreen()),
  ],
);

// غيرنا لـ ConsumerWidget عشان نقرأ اللغة من الـ Provider
class OlanaApp extends ConsumerWidget {
  const OlanaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'Olana CRM',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', ''),
        Locale('en', ''),
      ],
      locale: locale,
    );
  }
}