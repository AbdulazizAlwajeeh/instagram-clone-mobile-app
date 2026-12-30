import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/message.dart';
import '../repositories/chat_repository.dart';

/// Business use case responsible for observing real-time incoming messages in a conversation.
///
/// Coordinates directly with the [ChatRepository] domain contract layer to stream
/// individual incoming [Message] events associated with a target chat channel.
class WatchIncomingMessages implements UseCase<Stream<List<Message>>, String> {
  final ChatRepository _chatRepository;

  /// Creates a single immutable instance of [WatchIncomingMessages].
  const WatchIncomingMessages(this._chatRepository);

  @override
  Future<Either<Failure, Stream<List<Message>>>> call(String chatId) async {
    return await _chatRepository.watchIncomingMessages(chatId);
  }
}
