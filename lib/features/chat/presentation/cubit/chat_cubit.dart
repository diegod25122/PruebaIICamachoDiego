import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatState {
  const ChatState({
    this.messages = const [],
    this.loading = true,
    this.error,
    this.sending = false,
  });

  final List<ChatMessage> messages;
  final bool loading;
  final String? error;
  final bool sending;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? loading,
    String? error,
    bool clearError = false,
    bool? sending,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      sending: sending ?? this.sending,
    );
  }
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._repository, this.sender) : super(const ChatState());

  final ChatRepository _repository;
  final MessageSender sender;
  StreamSubscription<List<ChatMessage>>? _sub;

  void start() {
    _sub = _repository.watchMessages().listen(
      (messages) => _safeEmit(
          state.copyWith(messages: messages, loading: false, clearError: true)),
      onError: (Object e) {
        debugPrint('[CHAT] $e');
        _safeEmit(state.copyWith(
            loading: false, error: 'No se pudo conectar con el chat.'));
      },
    );
  }

  Future<bool> send(String text) async {
    final content = text.trim();
    if (content.isEmpty) return false;
    _safeEmit(state.copyWith(sending: true));
    try {
      await _repository.send(sender, content);
      _safeEmit(state.copyWith(sending: false, clearError: true));
      return true;
    } catch (e) {
      debugPrint('[CHAT] $e');
      _safeEmit(state.copyWith(
          sending: false, error: 'No se pudo enviar el mensaje.'));
      return false;
    }
  }

  void _safeEmit(ChatState s) {
    if (!isClosed) emit(s);
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
