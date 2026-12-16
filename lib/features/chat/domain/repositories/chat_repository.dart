import '../entities/chat_message.dart';

abstract class ChatRepository {
  /// Historial completo en orden y actualizado en tiempo real.
  Stream<List<ChatMessage>> watchMessages();

  Future<void> send(MessageSender sender, String content);
}
