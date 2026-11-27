import 'package:supabase_flutter/supabase_flutter.dart';

class TasksService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // جلب مهام المستخدم
  Future<List<Map<String, dynamic>>> getTasks(String tenantId, String userId) async {
    final response = await _supabase
        .from('tasks')
        .select()
        .eq('tenant_id', tenantId)
        .eq('user_id', userId)
        .order('is_completed', ascending: true)
        .order('due_date', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  // إضافة مهمة جديدة
  Future<void> addTask(String tenantId, String userId, String title, DateTime? dueDate) async {
    await _supabase.from('tasks').insert({
      'tenant_id': tenantId,
      'user_id': userId,
      'title': title,
      'due_date': dueDate?.toIso8601String(),
    });
  }

  // تغيير حالة المهمة (مكتملة/غير مكتملة)
  Future<void> toggleTask(String taskId, bool isCompleted) async {
    await _supabase.from('tasks').update({'is_completed': isCompleted}).eq('id', taskId);
  }

  // حذف مهمة
  Future<void> deleteTask(String taskId) async {
    await _supabase.from('tasks').delete().eq('id', taskId);
  }
}