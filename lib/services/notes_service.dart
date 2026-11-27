import 'package:supabase_flutter/supabase_flutter.dart';

class NotesService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // دالة عشان تجيب كل ملاحظات عميل معين
  Future<List<Map<String, dynamic>>> getNotes(String leadId) async {
    try {
      final response = await _supabase
          .from('notes')
          .select()
          .eq('lead_id', leadId)
          .order('created_at', ascending: false); // الأحدث الأول
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching notes: $e');
      return [];
    }
  }

  // دالة عشان نضيف ملاحظة جديدة
  Future<void> addNote(String leadId, String userId, String content) async {
    await _supabase.from('notes').insert({
      'lead_id': leadId,
      'user_id': userId,
      'content': content,
      'type': 'text', // مؤقتاً نص
    });
  }
}