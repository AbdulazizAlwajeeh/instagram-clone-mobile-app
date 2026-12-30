import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/chat.dart';
import '../repositories/chat_repository.dart';

/// Business use case responsible for observing real-time updates to individual conversation channels.
///
/// Connects directly to the [ChatRepository] layer to stream individual [Chat] updates
/// (such as a new last message or unread count change) for the authenticated user session.
class WatchChatUpdates implements UseCase<Stream<List<Chat>>, NoParams> {
  final ChatRepository _chatRepository;

  /// Creates a single immutable instance of [WatchChatUpdates].
  const WatchChatUpdates(this._chatRepository);

  @override
  Future<Either<Failure, Stream<List<Chat>>>> call(NoParams params) async {
    return await _chatRepository.watchChatUpdates();
  }
}
