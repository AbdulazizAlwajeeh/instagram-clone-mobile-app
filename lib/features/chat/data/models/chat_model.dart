import 'package:yemengram/features/auth/data/models/app_user_model.dart';
import '../../domain/entities/chat.dart';

/// Data representation model for a chat conversation row.
///
/// Extends the core [Chat] entity to map database fields from the data layer,
/// providing factory methods for serialization and conversion.
class ChatModel extends Chat {
  /// Creates a concrete instance of [ChatModel].
  const ChatModel({
    required super.id,
    super.lastMessage,
    required super.lastMessageTime,
    required super.isLastMessageFromMe,
    required super.otherUser,
    super.unreadCount = 0,
  });

  /// Factory constructor to convert raw rows and profile data into [ChatModel].
  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'] as String,
      lastMessage: json['lastMessage']['content'] as String?,
      lastMessageTime: json['lastMessage']['createdAt'] != null
          ? DateTime.parse(json['lastMessage']['createdAt'] as String).toLocal()
          : DateTime.now(),
      isLastMessageFromMe: json['lastMessage']['senderId'] == json['userId'],
      otherUser: AppUserModel.fromJson(
        json['otherUser'] as Map<String, dynamic>? ?? const {},
      ),
      unreadCount: json['unreadCount'],
    );
  }

  /// Converts the chat model variables back into a JSON map.
  ///
  /// Excludes relational runtime data like unread counts or sub-entities
  /// to keep the map restricted to properties matching the core chats table fields.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'last_message': lastMessage,
      'last_message_time': lastMessageTime.toUtc().toIso8601String(),
    };
  }
}
