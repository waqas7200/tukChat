import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../Services/chat_service/chat_Service.dart';
import '../../Services/storage_service/storage_service.dart';
import '../../Services/supabse_service/supabase_service.dart';
import '../../model/converrsation_model/conversation_model.dart';
import '../../model/message_model/message_Model.dart';


class ChatController extends GetxController {
  final ChatService _chatService = ChatService();
  final StorageService _storageService = StorageService();
  final ImagePicker _picker = ImagePicker();

  final messageController = TextEditingController();
  final scrollController = ScrollController();

  final messages = <MessageModel>[].obs;
  final isLoading = false.obs;
  final isSending = false.obs;

  ConversationModel? conversation;
  RealtimeChannel? _channel;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments == null || Get.arguments is! ConversationModel) {
      Get.back();
      return;
    }
    conversation = Get.arguments as ConversationModel;
    loadMessages();
    _subscribeRealtime();
  }

  Future<void> loadMessages() async {
    if (conversation == null) return;
    isLoading.value = true;
    try {
      final msgs = await _chatService.getMessages(conversation!.id);
      messages.value = msgs;
      await _chatService.markMessagesRead(
          conversation!.id, SupabaseService.currentUserId!);
      _scrollToBottom();
    } finally {
      isLoading.value = false;
    }
  }

  void _subscribeRealtime() {
    if (conversation == null) return;
    _channel = _chatService.subscribeToMessages(conversation!.id, (msg) {
      if (!messages.any((m) => m.id == msg.id)) {
        messages.insert(0, msg);
        // No need to scroll if we are already at the bottom (offset 0)
      }
        if (msg.receiverId == SupabaseService.currentUserId) {
          _chatService.markMessagesRead(
              conversation!.id, SupabaseService.currentUserId!);
        }
    });
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    messageController.clear();
    isSending.value = true;

    if (conversation == null) return;
    try {
      final msg = MessageModel(
        id: const Uuid().v4(),
        conversationId: conversation!.id,
        senderId: SupabaseService.currentUserId!,
        receiverId: conversation!.otherUser!.id,
        content: text,
        createdAt: DateTime.now(),
      );
      
      // Optimistic update
      messages.insert(0, msg);
      
      await _chatService.sendMessage(msg);
    } finally {
      isSending.value = false;
    }
  }

  Future<void> sendImage() async {
    final xFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (xFile == null) return;

    isSending.value = true;
    if (conversation == null) return;
    try {
      final imageUrl = await _storageService.uploadChatImage(
          conversation!.id, File(xFile.path));
      final msg = MessageModel(
        id: const Uuid().v4(),
        conversationId: conversation!.id,
        senderId: SupabaseService.currentUserId!,
        receiverId: conversation!.otherUser!.id,
        imageUrl: imageUrl,
        createdAt: DateTime.now(),
      );

      // Optimistic update
      messages.insert(0, msg);

      await _chatService.sendMessage(msg);
    } finally {
      isSending.value = false;
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  bool isMine(String senderId) => senderId == SupabaseService.currentUserId;

  @override
  void onClose() {
    _channel?.unsubscribe();
    messageController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}