class Lead {
  final String id;
  final String name;
  final String phone;
  final String? address;
  final String? source;
  final String? sourceDetails;
  final String status;
  final String? interestLevel;
  final String? furnitureType;
  final String? requestType; // جديد: نوع الطلب (known/unknown)
  final Map<String, dynamic>? customData; // جديد: الحقول الديناميكية
  String? nextFollowupAt;
  List<Map<String, dynamic>> followupHistory;
  final String? assignedToName;
  final DateTime createdAt;

  Lead({
    required this.id,
    required this.name,
    required this.phone,
    this.address,
    this.source,
    this.sourceDetails,
    required this.status,
    this.interestLevel,
    this.furnitureType,
    this.requestType, // إضافة
    this.customData, // إضافة
    this.nextFollowupAt,
    this.followupHistory = const [],
    this.assignedToName,
    required this.createdAt,
  });

  factory Lead.fromMap(Map<String, dynamic> map) {
    return Lead(
      id: map['id'] ?? '',
      name: map['name'] ?? 'بدون اسم',
      phone: map['phone'] ?? 'بدون رقم',
      address: map['address'],
      source: map['source'],
      sourceDetails: map['source_details'],
      status: map['status'] ?? 'new',
      interestLevel: map['interest_level'],
      furnitureType: map['furniture_type'],
      requestType: map['request_type'], // قراءة من الداتابيز
      customData: map['custom_data'] != null
          ? Map<String, dynamic>.from(map['custom_data'])
          : null, // قراءة من الداتابيز
      nextFollowupAt: map['next_followup_at'],
      followupHistory: map['followup_history'] != null
          ? List<Map<String, dynamic>>.from(map['followup_history'])
          : [],
      assignedToName: map['profiles']?['full_name'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'address': address,
      'source': source,
      'source_details': sourceDetails,
      'status': status,
      'interest_level': interestLevel,
      'furniture_type': furnitureType,
      'request_type': requestType, // إرسال للداتابيز
      'custom_data': customData, // إرسال للداتابيز
      'next_followup_at': nextFollowupAt,
      'followup_history': followupHistory,
    };
  }

  Lead copyWith({
    String? name,
    String? phone,
    String? address,
    String? source,
    String? sourceDetails,
    String? status,
    String? interestLevel,
    String? furnitureType,
    String? requestType,
    Map<String, dynamic>? customData,
    String? nextFollowupAt,
    List<Map<String, dynamic>>? followupHistory,
    String? assignedToName,
  }) {
    return Lead(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      source: source ?? this.source,
      sourceDetails: sourceDetails ?? this.sourceDetails,
      status: status ?? this.status,
      interestLevel: interestLevel ?? this.interestLevel,
      furnitureType: furnitureType ?? this.furnitureType,
      requestType: requestType ?? this.requestType,
      customData: customData ?? this.customData,
      nextFollowupAt: nextFollowupAt ?? this.nextFollowupAt,
      followupHistory: followupHistory ?? this.followupHistory,
      assignedToName: assignedToName ?? this.assignedToName,
      createdAt: createdAt,
    );
  }
}