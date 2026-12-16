/// Quién escribe un mensaje.
enum MessageSender {
  driver('conductor', 'Conductor'),
  supervisor('supervisor', 'Supervisor'),
  system('sistema', 'Sistema');

  const MessageSender(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static MessageSender fromDb(String? value) => MessageSender.values.firstWhere(
        (s) => s.dbValue == value,
        orElse: () => MessageSender.system,
      );
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final MessageSender sender;
  final String content;
  final DateTime createdAt;

  bool get isSystem => sender == MessageSender.system;
}
