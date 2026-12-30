import '../../domain/entities/comment.dart';

/// Data model representing a user comment within the data layer.
///
/// Extends the core [Comment] domain entity to provide serialization capabilities
/// (JSON parsing and formatting) required for NestJS API operations.
class CommentModel extends Comment {
  /// Creates an immutable instance of [CommentModel].
  const CommentModel({
    required super.id,
    required super.postId,
    required super.userId,
    required super.username,
    required super.avatarUrl,
    required super.text,
    required super.createdAt,
  });

  /// Factory constructor to cleanly convert NestJS API JSON maps into a structural
  /// [CommentModel] instance.
  factory CommentModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] as Map<String, dynamic>? ?? {};

    return CommentModel(
      id: json['id'] as String,
      postId: json['post_id'] as String? ?? '',
      userId: userMap['id'] as String,
      username: userMap['username'] as String,
      avatarUrl: userMap['avatarUrl'] as String? ?? '',
      // Fallback for safety
      text: json['message'] as String,
      createdAt: json['createdAt'] as String,
    );
  }

  /// Serialization method to format the [CommentModel] parameters back into
  /// relational JSON fields suitable for NestJS API requests.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'post_id': postId,
      'user_id': userId,
      'username': username,
      'avatar_url': avatarUrl,
      'message': text,
      'created_at': createdAt,
    };
  }
}
