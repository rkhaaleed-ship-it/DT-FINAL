import 'dart:async';

import '../models/chat_message.dart';

/// Chat integration layer — in-memory until Firestore/API wired by backend team.
class ChatRepository {
  ChatRepository();

  final Map<String, List<ChatMessage>> _store = {};
  final Map<String, StreamController<List<ChatMessage>>> _controllers = {};

  String consultationIdForPatient(String patientId) => 'consult_$patientId';

  Stream<List<ChatMessage>> watchMessages(String consultationId) {
    final ctrl = _controllers.putIfAbsent(
      consultationId,
      () => StreamController<List<ChatMessage>>.broadcast(),
    );
    ctrl.add(List.unmodifiable(_store[consultationId] ?? const []));
    return ctrl.stream;
  }

  Future<void> sendMessage(ChatMessage message) async {
    final list = _store.putIfAbsent(message.consultationId, () => []);
    list.add(message);
    final ctrl = _controllers[message.consultationId];
    if (ctrl != null && !ctrl.isClosed) {
      ctrl.add(List.unmodifiable(list));
    }
    // TODO(Backend): POST /api/consultations/{id}/messages or Firestore write
  }

  List<ChatMessage> seedForPatient({
    required String consultationId,
    required String patientName,
    required String doctorName,
  }) {
    if (_store.containsKey(consultationId)) {
      return List.unmodifiable(_store[consultationId]!);
    }
    final now = DateTime.now();
    final seed = [
      ChatMessage(
        id: 'seed-1',
        consultationId: consultationId,
        senderRole: 'doctor',
        senderName: doctorName,
        text: 'Good morning $patientName — how are you feeling today?',
        sentAt: now.subtract(const Duration(hours: 2)),
      ),
      ChatMessage(
        id: 'seed-2',
        consultationId: consultationId,
        senderRole: 'patient',
        senderName: patientName,
        text: 'Glucose was 142 this morning. No dizziness.',
        sentAt: now.subtract(const Duration(hours: 1, minutes: 20)),
      ),
    ];
    _store[consultationId] = seed;
    return seed;
  }
}
