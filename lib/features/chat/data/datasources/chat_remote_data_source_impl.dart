import 'dart:async';
import 'package:yemengram/core/network/dio_client.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../models/chat_model.dart';
import '../models/message_model.dart';
import 'chat_remote_data_source.dart';

/// Concrete implementation of [ChatRemoteDataSource] using Supabase.
///
/// Communicates directly with Supabase Realtime streams and database tables.
class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final DioClient _dioClient;
  late final io.Socket _socket;

  final _chatsController = StreamController<List<ChatModel>>.broadcast();
  List<ChatModel> _cachedChats = [];

  final Map<String, StreamController<List<MessageModel>>> _messageControllers =
      {};
  final Map<String, List<MessageModel>> _cachedMessages = {};

  ChatRemoteDataSourceImpl(DioClient dio) : _dioClient = dio {
    final socketUrl = Uri.parse(_dioClient.instance.options.baseUrl).origin;

    _socket = io.io(
      socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': _dioClient.accessToken})
          .build(),
    );
    _initSocketListeners();
    _socket.connect();
  }

  void _initSocketListeners() {
    // 1. Listen for new messages inside an active chat room
    _socket.on('newMessage', (data) {
      final map = Map<String, dynamic>.from(data as Map);
      final newMessage = MessageModel.fromJson(map);
      final chatId = newMessage.chatId;

      if (_cachedMessages.containsKey(chatId)) {
        _cachedMessages[chatId] = [..._cachedMessages[chatId]!, newMessage];
        _messageControllers[chatId]?.add(_cachedMessages[chatId]!);
      }
    });

    // 2. Listen for chat list updates (e.g., lastMessage changed, unread count)
    _socket.on('chatUpdated', (data) {
      final map = Map<String, dynamic>.from(data as Map);
      final updatedChat = ChatModel.fromJson(map);

      final index = _cachedChats.indexWhere((c) => c.id == updatedChat.id);
      if (index != -1) {
        final existingChat = _cachedChats.removeAt(index);

        // Keep the already-cached otherUser profile when the socket payload omits it
        final mergedChat = ChatModel(
          id: updatedChat.id,
          lastMessage: updatedChat.lastMessage,
          lastMessageTime: updatedChat.lastMessageTime,
          isLastMessageFromMe: updatedChat.isLastMessageFromMe,
          otherUser: map['otherUser'] != null
              ? updatedChat.otherUser
              : existingChat.otherUser,
          unreadCount: updatedChat.unreadCount,
        );

        _cachedChats.insert(0, mergedChat);
      } else {
        // Brand-new conversation not in cache yet: trigger a REST fetch to get otherUser
        _fetchInitialChats();
        return;
      }

      _chatsController.add(List.unmodifiable(_cachedChats));
    });
  }

  Future<void> _fetchInitialChats() async {
    final response = await _dioClient.instance.get('/chats');
    final List data = response.data['chats'] as List;
    _cachedChats = data.map((json) => ChatModel.fromJson(json)).toList();
    _chatsController.add(List.unmodifiable(_cachedChats));
  }

  Future<void> _fetchInitialMessages(String chatId) async {
    try {
      final response = await _dioClient.instance.get(
        '/chats/messages',
        queryParameters: {'chatId': chatId},
      );
      final List data = response.data as List;
      _cachedMessages[chatId] = data
          .map((json) => MessageModel.fromJson(json))
          .toList();
      _messageControllers[chatId]?.add(
        List.unmodifiable(_cachedMessages[chatId]!),
      );
    } catch (e) {
      _messageControllers[chatId]?.addError(e);
    }
  }

  void dispose() {
    _socket.disconnect();
    _socket.dispose();
    _chatsController.close();
    for (final controller in _messageControllers.values) {
      controller.close();
    }
  }

  @override
  Stream<List<ChatModel>> watchChatUpdates() {
    // Fetch initial state via REST whenever a listener subscribes
    _fetchInitialChats();
    return _chatsController.stream;
  }

  @override
  Future<ChatModel> getOrCreateChat(String targetUserId) async {
    final response = await _dioClient.instance.get(
      '/chats',
      queryParameters: {'targetUserId': targetUserId},
    );
    final chat = ChatModel.fromJson(response.data);

    // Update local cache if it's a brand new chat
    if (!_cachedChats.any((c) => c.id == chat.id)) {
      _cachedChats.insert(0, chat);
      _chatsController.add(List.unmodifiable(_cachedChats));
    }
    return chat;
  }

  @override
  Stream<List<MessageModel>> watchIncomingMessages(String chatId) {
    // Create a dedicated StreamController for this chatId if not already active
    if (!_messageControllers.containsKey(chatId)) {
      late StreamController<List<MessageModel>> controller;
      controller = StreamController<List<MessageModel>>.broadcast(
        onListen: () {
          // Join the Socket.IO room when UI starts watching
          _socket.emit('joinChat', {'chatId': chatId});
          _fetchInitialMessages(chatId);
        },
        onCancel: () {
          // Leave the Socket.IO room when UI stops watching
          _socket.emit('leaveChat', {'chatId': chatId});
          _messageControllers.remove(chatId);
          _cachedMessages.remove(chatId);
          controller.close();
        },
      );
      _messageControllers[chatId] = controller;
    }

    return _messageControllers[chatId]!.stream;
  }

  @override
  Future<void> sendMessage({
    required String chatId,
    required String content,
  }) async {
    _socket.emit('sendMessage', {'chatId': chatId, 'content': content});
  }

  @override
  Future<void> markMessagesAsRead(String chatId) async {}
}
