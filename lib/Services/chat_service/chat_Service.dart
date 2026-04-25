import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/converrsation_model/conversation_model.dart';
import '../../model/message_model/message_Model.dart';
import '../../view/utils/constants/app_exceptions/app_exceptions.dart';
import '../supabse_service/supabase_service.dart';


class ChatService {
  final _client = SupabaseService.client;

  Future<ConversationModel> getOrCreateConversation(String otherUserId) async {
    try {
      final myId = SupabaseService.currentUserId!;

      // Check existing
      final existing = await _client
          .from('conversations')
          .select()
          .or('and(participant_one.eq.$myId,participant_two.eq.$otherUserId),and(participant_one.eq.$otherUserId,participant_two.eq.$myId)')
          .maybeSingle();

      if (existing != null) return ConversationModel.fromJson(existing);

      // Create new
      final created = await _client
          .from('conversations')
          .insert({
        'participant_one': myId,
        'participant_two': otherUserId,
      })
          .select()
          .single();

      return ConversationModel.fromJson(created);
    } catch (e) {
      throw const ConversationCreateException(); // ✅ ADD THIS
    }
  }

  // Future<ConversationModel> getOrCreateConversation(String otherUserId) async {
  //   final myId = SupabaseService.currentUserId!;
  //
  //   // Check existing
  //   final existing = await _client
  //       .from('conversations')
  //       .select()
  //       .or('and(participant_one.eq.$myId,participant_two.eq.$otherUserId),and(participant_one.eq.$otherUserId,participant_two.eq.$myId)')
  //       .maybeSingle();
  //
  //   if (existing != null) return ConversationModel.fromJson(existing);
  //
  //   // Create new
  //   final created = await _client
  //       .from('conversations')
  //       .insert({
  //     'participant_one': myId,
  //     'participant_two': otherUserId,
  //   })
  //       .select()
  //       .single();
  //
  //   return ConversationModel.fromJson(created);
  // }

  Future<List<ConversationModel>> getConversations() async {
    try {
      final myId = SupabaseService.currentUserId!;
      final response = await _client
          .from('conversations')
          .select()
          .or('participant_one.eq.$myId,participant_two.eq.$myId')
          .order('last_message_time', ascending: false);

      return (response as List).map((e) => ConversationModel.fromJson(e)).toList();

    } catch (e) {
      throw const ConversationLoadException(); // ✅ ADD THIS
    }
  }

  // Future<List<ConversationModel>> getConversations() async {
  //   final myId = SupabaseService.currentUserId!;
  //   final response = await _client
  //       .from('conversations')
  //       .select()
  //       .or('participant_one.eq.$myId,participant_two.eq.$myId')
  //       .order('last_message_time', ascending: false);
  //
  //   return (response as List).map((e) => ConversationModel.fromJson(e)).toList();
  // }



  Future<List<MessageModel>> getMessages(String conversationId) async {
    try {
      final response = await _client
          .from('messages')
          .select()
          .eq('conversation_id', conversationId)
          .order('created_at', ascending: false);
      return (response as List).map((e) => MessageModel.fromJson(e)).toList();
    } catch (e) {
      throw const MessageLoadException(); // ✅ ADD THIS
    }
  }

  // Future<List<MessageModel>> getMessages(String conversationId) async {
  //   final response = await _client
  //       .from('messages')
  //       .select()
  //       .eq('conversation_id', conversationId)
  //       .order('created_at', ascending: true);
  //   return (response as List).map((e) => MessageModel.fromJson(e)).toList();
  // }

  Future<void> sendMessage(MessageModel message) async {
    try {
      if ((message.content?.isEmpty ?? true) && message.imageUrl == null) {
        throw const EmptyMessageException(); // ✅
      }
      await _client.from('messages').insert(message.toJson());
      await _client.from('conversations').update({
            'last_message': message.isImage ? '📷 Image' : message.content,
            'last_message_time': DateTime.now().toIso8601String(),
          }).eq('id', message.conversationId);
    } on AppException {
      rethrow;
    } catch (e) {
      throw const MessageSendException(); // ✅ ADD THIS
    }
  }

  // Future<void> sendMessage(MessageModel message) async {
  //   await _client.from('messages').insert(message.toJson());
  //   await _client.from('conversations').update({
  //     'last_message': message.isImage ? '📷 Image' : message.content,
  //     'last_message_time': DateTime.now().toIso8601String(),
  //   }).eq('id', message.conversationId);
  // }

  Future<void> markMessagesRead(String conversationId, String receiverId) async {
    await _client
        .from('messages')
        .update({'is_read': true})
        .eq('conversation_id', conversationId)
        .eq('receiver_id', receiverId)
        .eq('is_read', false);
  }

  RealtimeChannel subscribeToMessages(
      String conversationId, Function(MessageModel) onMessage) {
    return _client
        .channel('messages:$conversationId')
        .onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'messages',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'conversation_id',
        value: conversationId,
      ),
      callback: (payload) {
        final message = MessageModel.fromJson(payload.newRecord);
        onMessage(message);
      },
    )
        .subscribe();
  }

  RealtimeChannel subscribeToConversations(String userId, Function() onUpdate) {
    return _client
        .channel('conversations-updates')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'conversations',
          callback: (payload) {
            onUpdate();
          },
        )
        .subscribe();
  }
}