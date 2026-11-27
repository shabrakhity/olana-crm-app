import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ده الـ Provider اللي بيجيب المستخدم الحالي + بيانات الشركة
final currentUserProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final supabase = Supabase.instance.client;
  final user = supabase.auth.currentUser;

  if (user == null) return null;

  // بنجيب بيانات المستخدم + بيانات الشركة (enabled_features)
  final response = await supabase
      .from('profiles')
      .select('*, tenants(*)')
      .eq('id', user.id)
      .maybeSingle();

  return response;
});