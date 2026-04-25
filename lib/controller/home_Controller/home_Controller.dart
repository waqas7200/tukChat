import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Services/chat_service/chat_Service.dart';
import '../../Services/profile_service/profile_service.dart';
import '../../Services/supabse_service/supabase_service.dart';
import '../../model/converrsation_model/conversation_model.dart';
import '../../model/user_Model/user_Model.dart';


class HomeController extends GetxController {
  final ChatService _chatService = ChatService();
  final ProfileService _profileService = ProfileService();

  final conversations = <ConversationModel>[].obs;
  final allUsers = <UserModel>[].obs;
  final isLoading = false.obs;
  final currentUser = Rxn<UserModel>();
  RealtimeChannel? _convChannel;

  @override
  void onInit() {
    super.onInit();
    loadData();
    _subscribeToConversations();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    try {
      final myId = SupabaseService.currentUserId!;
      currentUser.value = await _profileService.getProfile(myId);
      await loadConversations();
      allUsers.value = await _profileService.getAllUsers();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadConversations() async {
    final convs = await _chatService.getConversations();
    final myId = SupabaseService.currentUserId!;

    for (var conv in convs) {
      final otherId = conv.participantOne == myId
          ? conv.participantTwo
          : conv.participantOne;
      conv.otherUser = await _profileService.getProfile(otherId);
    }
    conversations.value = convs;
  }

  Future<void> openChat(UserModel user) async {
    final conv = await _chatService.getOrCreateConversation(user.id);
    conv.otherUser = user;
    Get.toNamed('/chat', arguments: conv);
  }

  void _subscribeToConversations() {
    final myId = SupabaseService.currentUserId;
    if (myId == null) return;
    _convChannel = _chatService.subscribeToConversations(myId, () {
      loadConversations();
    });
  }

  @override
  void onClose() {
    _convChannel?.unsubscribe();
    super.onClose();
  }
}