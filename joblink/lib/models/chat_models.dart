import 'user.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.content,
    required this.isRead,
    required this.sentAt,
  });

  final int id;
  final UserModel sender;
  final String content;
  final bool isRead;
  final DateTime sentAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as int,
      sender: UserModel.fromJson(json['sender'] as Map<String, dynamic>),
      content: json['content'] as String? ?? '',
      isRead: json['is_read'] as bool? ?? false,
      sentAt: DateTime.parse(json['sent_at'] as String),
    );
  }
}

class ConversationModel {
  const ConversationModel({
    required this.id,
    required this.participants,
    this.lastMessage,
    required this.createdAt,
  });

  final int id;
  final List<UserModel> participants;
  final ChatMessage? lastMessage;
  final DateTime createdAt;

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final participants = (json['participants'] as List)
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
    ChatMessage? lastMessage;
    final last = json['last_message'];
    if (last is Map<String, dynamic>) {
      lastMessage = ChatMessage.fromJson(last);
    }
    return ConversationModel(
      id: json['id'] as int,
      participants: participants,
      lastMessage: lastMessage,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  UserModel? otherParticipant(int currentUserId) {
    for (final user in participants) {
      if (user.id != currentUserId) return user;
    }
    return participants.isNotEmpty ? participants.first : null;
  }
}
