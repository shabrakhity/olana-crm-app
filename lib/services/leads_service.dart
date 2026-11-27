import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/lead_model.dart';

class LeadsService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // 1. دالة تجيب كل الليدات (مع فلترة حسب المستخدم لو مش أدمن)
  Future<List<Lead>> getLeads(String tenantId, {String? userId, bool isAdmin = false}) async {
    try {
      var query = _supabase
          .from('leads')
          .select('*, profiles!leads_assigned_to_fkey(full_name)')
          .eq('tenant_id', tenantId);

      if (!isAdmin && userId != null) {
        query = query.eq('assigned_to', userId);
      }

      final response = await query.order('created_at', ascending: false);
      return (response as List).map((json) => Lead.fromMap(json)).toList();
    } catch (e) {
      throw Exception('فشل في جلب الليدز: $e');
    }
  }

  // 2. دالة تجيب ليد واحد بالـ ID
  Future<Lead> getLeadById(String leadId) async {
    try {
      final response = await _supabase
          .from('leads')
          .select('*, profiles!leads_assigned_to_fkey(full_name)')
          .eq('id', leadId)
          .single();
      return Lead.fromMap(response);
    } catch (e) {
      throw Exception('فشل في جلب الليد: $e');
    }
  }

  // 3. دالة تجيب متابعات النهاردة + اللي فاتت
  Future<List<Lead>> getTodayFollowups(String tenantId, {String? userId, bool isAdmin = false}) async {
    final now = DateTime.now();
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59).toIso8601String();

    try {
      var query = _supabase
          .from('leads')
          .select('*, profiles!leads_assigned_to_fkey(full_name)')
          .eq('tenant_id', tenantId)
          .lte('next_followup_at', endOfDay)
          .not('next_followup_at', 'is', null);

      if (!isAdmin && userId != null) {
        query = query.eq('assigned_to', userId);
      }

      final response = await query.order('next_followup_at', ascending: true);
      return (response as List).map((json) => Lead.fromMap(json)).toList();
    } catch (e) {
      throw Exception('فشل في جلب متابعات النهاردة: $e');
    }
  }

  // 4. دالة إضافة ليد جديد
  Future<Lead> addLead(Lead lead, String tenantId, String assignedTo) async {
    try {
      final response = await _supabase.from('leads').insert({
        ...lead.toMap(),
        'tenant_id': tenantId,
        'assigned_to': assignedTo,
      }).select().single();
      return Lead.fromMap(response);
    } catch (e) {
      throw Exception('فشل في إضافة الليد: $e');
    }
  }

  // 5. دالة تحديث حالة الليد
  Future<void> updateLeadStatus(String leadId, String newStatus) async {
    try {
      await _supabase
          .from('leads')
          .update({'status': newStatus})
          .eq('id', leadId);
    } catch (e) {
      throw Exception('فشل في تحديث الحالة: $e');
    }
  }

  // 6. دالة تحديث بيانات الليد (الاسم، الرقم، العنوان)
  Future<void> updateLead(String leadId, {String? name, String? phone, String? address}) async {
    try {
      await _supabase.from('leads').update({
        if (name != null) 'name': name,
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
      }).eq('id', leadId);
    } catch (e) {
      throw Exception('فشل في تحديث بيانات الليد: $e');
    }
  }

  // 7. دالة تحديث تاريخ المتابعة
  Future<void> updateFollowupDate(String leadId, DateTime? newDate) async {
    try {
      await _supabase
          .from('leads')
          .update({'next_followup_at': newDate?.toIso8601String()})
          .eq('id', leadId);
    } catch (e) {
      throw Exception('فشل في تحديث تاريخ المتابعة: $e');
    }
  }

  // 8. دالة إضافة متابعة جديدة (تاريخ + ملاحظة) للسجل
  Future<void> addFollowup(String leadId, DateTime newDate, String note) async {
    try {
      final lead = await _supabase
          .from('leads')
          .select('followup_history')
          .eq('id', leadId)
          .maybeSingle();

      if (lead == null) {
        throw Exception('الليد مش موجود');
      }

      final history = lead['followup_history'] as List? ?? [];

      history.add({
        'type': 'followup',
        'date': newDate.toIso8601String(),
        'note': note,
        'created_at': DateTime.now().toIso8601String(),
      });

      await _supabase.from('leads').update({
        'next_followup_at': newDate.toIso8601String(),
        'followup_history': history,
      }).eq('id', leadId);
    } catch (e) {
      throw Exception('فشل في إضافة المتابعة: $e');
    }
  }

  // 9. دالة حذف ليد
  Future<void> deleteLead(String leadId) async {
    try {
      await _supabase.from('leads').delete().eq('id', leadId);
    } catch (e) {
      throw Exception('فشل في حذف الليد: $e');
    }
  }

  // 10. دالة أرشفة ليد
  Future<void> archiveLead(String leadId) async {
    try {
      await _supabase
          .from('leads')
          .update({'status': 'archived'})
          .eq('id', leadId);
    } catch (e) {
      throw Exception('فشل في أرشفة الليد: $e');
    }
  }
  // دالة تحديث السيلز المسؤول عن الليد
  Future<void> updateLeadAssignment(String leadId, String newSalesId) async {
    try {
      await _supabase
          .from('leads')
          .update({'assigned_to': newSalesId})
          .eq('id', leadId);
    } catch (e) {
      throw Exception('فشل في تحديث المسؤول: $e');
    }
  }
  // 11. دالة التحقق من تكرار الرقم
  Future<bool> isPhoneDuplicate(String tenantId, String phone) async {
    try {
      final response = await _supabase
          .from('leads')
          .select('id')
          .eq('tenant_id', tenantId)
          .eq('phone', phone)
          .maybeSingle();
      return response != null;
    } catch (e) {
      throw Exception('فشل في التحقق من تكرار الرقم: $e');
    }
  }

  // 12. دالة إحصائيات الفريق (محدثة)
  Future<Map<String, dynamic>> getTeamStats(String tenantId, {DateTime? from, DateTime? to}) async {
    try {
      var query = _supabase
          .from('leads')
          .select('status, assigned_to, source, followup_history, profiles(full_name)')
          .eq('tenant_id', tenantId);

      if (from != null) {
        query = query.gte('created_at', from.toIso8601String());
      }
      if (to != null) {
        query = query.lte('created_at', to.toIso8601String());
      }

      final response = await query;
      final List<dynamic> leads = response;

      int total = leads.length;
      int closed = leads.where((l) => l['status'] == 'closed').length;
      int lost = leads.where((l) => l['status'] == 'lost').length;

      Map<String, Map<String, int>> salesStats = {};
      Map<String, int> sourceStats = {};
      Map<String, int> outcomeStats = {};

      for (var lead in leads) {
        final userName = lead['profiles']?['full_name'] ?? 'غير معروف';
        if (!salesStats.containsKey(userName)) {
          salesStats[userName] = {'total': 0, 'closed': 0};
        }
        salesStats[userName]!['total'] = (salesStats[userName]!['total'] ?? 0) + 1;
        if (lead['status'] == 'closed') {
          salesStats[userName]!['closed'] = (salesStats[userName]!['closed'] ?? 0) + 1;
        }

        final source = lead['source'] ?? 'unknown';
        sourceStats[source] = (sourceStats[source] ?? 0) + 1;

        final history = lead['followup_history'] as List? ?? [];
        for (var entry in history) {
          if (entry is Map && entry['type'] == 'contact' && entry['outcome'] != null) {
            final outcome = entry['outcome'].toString();
            outcomeStats[outcome] = (outcomeStats[outcome] ?? 0) + 1;
          }
        }
      }

      return {
        'total': total,
        'closed': closed,
        'lost': lost,
        'conversion_rate': total > 0 ? (closed / total * 100).toStringAsFixed(1) : '0',
        'sales_stats': salesStats,
        'source_stats': sourceStats,
        'outcome_stats': outcomeStats,
      };
    } catch (e) {
      throw Exception('فشل في جلب الإحصائيات: $e');
    }
  }

  // 13. دالة تجيب كل المستخدمين (للأدمن) - مع إمكانية الفلترة حسب الدور
  Future<List<Map<String, dynamic>>> getUsers(String tenantId, {String? role}) async {
    try {
      var query = _supabase
          .from('profiles')
          .select('id, full_name, role')
          .eq('tenant_id', tenantId);

      if (role != null) {
        query = query.eq('role', role);
      }

      final response = await query;
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('فشل في جلب المستخدمين: $e');
    }
  }

  // 14. دالة تجيب كل المستخدمين (للتوزيع)
  Future<List<Map<String, dynamic>>> getSalesTeam(String tenantId) async {
    return getUsers(tenantId);
  }

  // 15. دالة تسجيل تواصل (مكالمة/واتساب/زيارة) مع النتيجة
  Future<void> logContact(
      String leadId,
      String contactType,
      String outcome,
      String? note,
      DateTime? nextFollowupDate,
      ) async {
    try {
      final lead = await _supabase
          .from('leads')
          .select('followup_history')
          .eq('id', leadId)
          .maybeSingle();

      if (lead == null) {
        throw Exception('الليد مش موجود');
      }

      final history = lead['followup_history'] as List? ?? [];

      history.add({
        'type': 'contact',
        'contact_type': contactType,
        'outcome': outcome,
        'note': note ?? '',
        'date': DateTime.now().toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
      });

      final updateData = <String, dynamic>{
        'followup_history': history,
        'last_contact_at': DateTime.now().toIso8601String(),
      };

      if (nextFollowupDate != null) {
        updateData['next_followup_at'] = nextFollowupDate.toIso8601String();
      } else if (outcome == 'no_answer' || outcome == 'postponed') {
        updateData['next_followup_at'] = DateTime.now().add(const Duration(days: 3)).toIso8601String();
      }

      await _supabase.from('leads').update(updateData).eq('id', leadId);
    } catch (e) {
      throw Exception('فشل في تسجيل التواصل: $e');
    }
  }
}