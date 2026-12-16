import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/app_config.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';

class SupabaseChatRepository implements ChatRepository {
  SupabaseChatRepository(this._client);

  final SupabaseClient _client;
  static const _table = 'chat_messages';

  @override
  Stream<List<ChatMessage>> watchMessages() {
    // .stream() trae el historial y luego cada cambio por Realtime.
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('vehicle_id', AppConfig.vehicleId)
        .order('created_at', ascending: true)
        .map((rows) => rows.map(_fromRow).toList());
  }

  @override
  Future<void> send(MessageSender sender, String content) async {
    await _client.from(_table).insert({
      'vehicle_id': AppConfig.vehicleId,
      'sender': sender.dbValue,
      'content': content,
    });
  }

  ChatMessage _fromRow(Map<String, dynamic> row) => ChatMessage(
        id: row['id'].toString(),
        sender: MessageSender.fromDb(row['sender'] as String?),
        content: row['content'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
      );
}
