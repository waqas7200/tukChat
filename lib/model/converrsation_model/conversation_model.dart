import '../user_Model/user_Model.dart';


class ConversationModel {
  final String id;
  final String participantOne;
  final String participantTwo;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final DateTime createdAt;
  UserModel? otherUser;
  int unreadCount;

  ConversationModel({
    required this.id,
    required this.participantOne,
    required this.participantTwo,
    this.lastMessage,
    this.lastMessageTime,
    required this.createdAt,
    this.otherUser,
    this.unreadCount = 0,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'] ?? '',
      participantOne: json['participant_one'] ?? '',
      participantTwo: json['participant_two'] ?? '',
      lastMessage: json['last_message'],
      lastMessageTime: json['last_message_time'] != null
          ? DateTime.parse(json['last_message_time'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}