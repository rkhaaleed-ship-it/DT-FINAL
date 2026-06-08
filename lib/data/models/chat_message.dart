/// Realtime chat message contract (Firestore/RTDB/API).
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.consultationId,
    required this.senderRole,
    required this.senderName,
    required this.text,
    required this.sentAt,
    this.attachmentUrl,
    this.read = false,
  });

  final String id;
  final String consultationId;
  final String senderRole;
  final String senderName;
  final String text;
  final DateTime sentAt;
  final String? attachmentUrl;
  final bool read;

  ChatMessage copyWith({
    String? id,
    String? consultationId,
    String? senderRole,
    String? senderName,
    String? text,
    DateTime? sentAt,
    String? attachmentUrl,
    bool? read,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      consultationId: consultationId ?? this.consultationId,
      senderRole: senderRole ?? this.senderRole,
      senderName: senderName ?? this.senderName,
      text: text ?? this.text,
      sentAt: sentAt ?? this.sentAt,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      read: read ?? this.read,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'consultation_id': consultationId,
        'sender_role': senderRole,
        'sender_name': senderName,
        'text': text,
        'sent_at': sentAt.toUtc().toIso8601String(),
        if (attachmentUrl != null) 'attachment_url': attachmentUrl,
        'read': read,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id']?.toString() ?? '',
      consultationId: json['consultation_id']?.toString() ??
          json['consultationId']?.toString() ??
          '',
      senderRole: json['sender_role']?.toString() ??
          json['senderRole']?.toString() ??
          'unknown',
      senderName: json['sender_name']?.toString() ??
          json['senderName']?.toString() ??
          'User',
      text: json['text']?.toString() ?? '',
      sentAt: DateTime.tryParse(json['sent_at']?.toString() ?? '') ??
          DateTime.tryParse(json['sentAt']?.toString() ?? '') ??
          DateTime.now(),
      attachmentUrl: json['attachment_url']?.toString() ??
          json['attachmentUrl']?.toString(),
      read: json['read'] == true,
    );
  }
}

class ConsultationThread {
  const ConsultationThread({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorName,
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  final String id;
  final String patientId;
  final String patientName;
  final String doctorName;
  final DateTime? lastMessageAt;
  final int unreadCount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        'patient_name': patientName,
        'doctor_name': doctorName,
        if (lastMessageAt != null)
          'last_message_at': lastMessageAt!.toUtc().toIso8601String(),
        'unread_count': unreadCount,
      };

  factory ConsultationThread.fromJson(Map<String, dynamic> json) {
    return ConsultationThread(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      patientName: json['patient_name']?.toString() ?? '',
      doctorName: json['doctor_name']?.toString() ?? '',
      lastMessageAt: DateTime.tryParse(
        json['last_message_at']?.toString() ?? '',
      ),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
    );
  }
}
