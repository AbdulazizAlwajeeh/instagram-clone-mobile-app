import '../models/chat_model.dart';
import '../models/message_model.dart';

/// Data source interface responsible for direct remote communication.
///
/// Handles network, database, or WebSocket connections for the Chat feature.
/// All implementations must throw a [ServerException] when remote mutations fail.
abstract class ChatRemoteDataSource {
  /// Subscribes to real-time updates for individual [ChatModel] conversations.
  ///
  /// Emits single [ChatModel] payloads whenever a conversation's last message
  /// or unread count changes on the server.
  Stream<List<ChatModel>> watchChatUpdates();

  /// Establishes or returns a single conversation row with a targeted user.
  ///
  /// Evaluates existing alphanumeric channel pairs. If no prior conversation
  /// matching the specific profiles exists, it writes a new entry initialization payload.
  ///
  /// Throws a [ServerException] if network transactions fail or data formatting breaks.
  Future<ChatModel> getOrCreateChat(String targetUserId);

  /// Subscribes to real-time incoming [MessageModel] events for a specific conversation.
  ///
  /// Automatically manages joining and leaving the target [chatId] socket room
  /// as listeners subscribe and cancel.
  Stream<List<MessageModel>> watchIncomingMessages(String chatId);

  /// Commits a new textual message transaction payload to the database storage.
  ///
  /// Inserts a fresh message data model row matching the target payload attributes.
  ///
  /// Throws a [ServerException] if submission validation checks fail or connectivity drops.
  Future<void> sendMessage({required String chatId, required String content});

  /// Mutates message status attributes to mark incoming elements as viewed.
  ///
  /// Target matches rows under the given [chatId] where the active authenticated session
  /// acts exclusively as the recipient entity, setting unread counter columns back to neutral.
  ///
  /// Throws a [ServerException] if the write mutation operation fails.
  Future<void> markMessagesAsRead(String chatId);
}
