import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yemengram/core/network/dio_client.dart';
import 'package:yemengram/core/posts/domain/usecases/add_comment.dart';
import 'package:yemengram/core/posts/domain/usecases/get_post_comments.dart';
import 'package:yemengram/core/storage/oci_storage.dart';
import 'package:yemengram/core/storage/session_storage.dart';
import 'package:yemengram/core/storage/token_storage.dart';
import 'package:yemengram/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:yemengram/features/auth/data/datasources/auth_remote_data_source_impl.dart';
import 'package:yemengram/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:yemengram/features/auth/domain/repositories/auth_repository.dart';
import 'package:yemengram/features/auth/domain/usecases/get_current_user.dart';
import 'package:yemengram/features/auth/domain/usecases/user_sign_in.dart';
import 'package:yemengram/features/auth/domain/usecases/user_sign_up.dart';
import 'package:yemengram/features/auth/domain/usecases/user_sign_out.dart';
import 'package:yemengram/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:yemengram/features/profile/domain/usecases/follow_user.dart';
import 'package:yemengram/features/profile/domain/usecases/unfollow_user.dart';
import 'core/app_user/presentation/cubit/current_user_cubit.dart';
import 'core/localization/data/datasources/locale_local_data_source_impl.dart';
import 'core/localization/data/datasources/locale_local_datasource.dart';
import 'core/localization/data/repositories/locale_repository_impl.dart';
import 'core/localization/domain/repositories/locale_repository.dart';
import 'core/localization/presentation/cubits/locale_cubit.dart';
import 'core/notifications/data/datasources/notification_local_data_source.dart';
import 'core/notifications/data/datasources/notification_local_data_source_impl.dart';
import 'core/notifications/data/datasources/notification_remote_data_source.dart';
import 'core/notifications/data/datasources/notification_remote_data_source_impl.dart';
import 'core/notifications/data/repositories/notification_repository_impl.dart';
import 'core/notifications/domain/repositories/notification_repository.dart';
import 'core/notifications/domain/usecases/register_device_token.dart';
import 'core/notifications/domain/usecases/unregister_device_token.dart';
import 'core/posts/data/datasoucres/post_detail_remote_data_source.dart';
import 'core/posts/data/datasoucres/post_detail_remote_data_source_impl.dart';
import 'core/posts/data/repositories/post_detail_repository_impl.dart';
import 'core/posts/domain/repositories/post_detail_repository.dart';
import 'core/posts/domain/usecases/get_post_by_id.dart';
import 'core/posts/domain/usecases/report_post.dart';
import 'core/posts/domain/usecases/toggle_lilke_post.dart';
import 'core/posts/presentation/bloc/post_details_bloc.dart';
import 'core/router/app_router.dart';
import 'core/theme/data/datasources/theme_local_data_source.dart';
import 'core/theme/data/datasources/theme_local_data_source_impl.dart';
import 'core/theme/data/repositories/theme_repository_impl.dart';
import 'core/theme/domain/repositories/theme_repository.dart';
import 'core/theme/presentation/bloc/theme_bloc.dart';
import 'features/chat/data/datasources/chat_remote_data_source.dart';
import 'features/chat/data/datasources/chat_remote_data_source_impl.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/domain/repositories/chat_repository.dart';
import 'features/chat/domain/usecases/get_or_create_chat.dart';
import 'features/chat/domain/usecases/mark_message_as_read.dart';
import 'features/chat/domain/usecases/send_message.dart';
import 'features/chat/domain/usecases/watch_all_chats.dart';
import 'features/chat/domain/usecases/watch_messages.dart';
import 'features/chat/presentation/bloc/chat_bloc.dart';
import 'features/create_post/data/datasources/create_post_remote_data_source.dart';
import 'features/create_post/data/datasources/create_post_remote_data_source_impl.dart';
import 'features/create_post/data/repositories/create_post_repository_impl.dart';
import 'features/create_post/domain/repositories/create_post_repository.dart';
import 'features/create_post/domain/usecases/create_post_usecase.dart';
import 'features/create_post/presentation/bloc/create_post_bloc.dart';
import 'features/explore/data/datasources/explore_remote_data_source.dart';
import 'features/explore/data/datasources/explore_remote_data_source_impl.dart';
import 'features/explore/data/repositories/explore_repository_impl.dart';
import 'features/explore/domain/repositories/explore_repository.dart';
import 'features/explore/domain/usecases/get_all_posts.dart';
import 'features/explore/presentation/bloc/explore_bloc.dart';
import 'features/feed/data/datasources/feed_remote_data_source.dart';
import 'features/feed/data/datasources/feed_remote_data_source_impl.dart';
import 'features/feed/data/repositories/feed_repository_impl.dart';
import 'features/feed/domain/repositories/feed_repository.dart';
import 'features/feed/domain/usecases/get_followed_users_posts.dart';
import 'features/feed/presentation/bloc/feed_bloc.dart';
import 'features/profile/data/datasources/profile_remote_data_source.dart';
import 'features/profile/data/datasources/profile_remote_data_source_impl.dart';
import 'features/profile/data/repositories/profile_repository_impl.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
import 'features/profile/domain/usecases/check_username_availability.dart';
import 'features/profile/domain/usecases/edit_profile.dart';
import 'features/profile/domain/usecases/fetch_user_posts.dart';
import 'features/profile/domain/usecases/fetch_user_profile.dart';
import 'features/profile/presentation/bloc/edit_profile_bloc.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';

final serviceLocator = GetIt.instance;

Future<void> initDependencies() async {
  serviceLocator.registerLazySingleton(() => FirebaseMessaging.instance);

  // Initialize local key-value storage engine synchronously
  final sharedPreferences = await SharedPreferences.getInstance();
  serviceLocator.registerSingleton<SharedPreferences>(sharedPreferences);

  // Load localized environment configuration variables
  await dotenv.load(fileName: ".env");

  // Initialize Supabase instance using loaded configuration
  final supabase = await Supabase.initialize(
    url: dotenv.get('SUPABASE_URL'),
    publishableKey: dotenv.get('SUPABASE_ANON_KEY'),
  );

  // Register global Supabase client singleton
  serviceLocator.registerLazySingleton(() => supabase.client);

  serviceLocator.registerLazySingleton<SessionStorage>(
    () => SessionStorage(serviceLocator<SharedPreferences>()),
  );

  // Register FlutterSecureStorage
  serviceLocator.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  final tokenStorage = TokenStorage(serviceLocator<FlutterSecureStorage>());
  await tokenStorage.init();
  serviceLocator.registerSingleton<TokenStorage>(tokenStorage);

  // Register DioClient
  serviceLocator.registerLazySingleton<DioClient>(
    () => DioClient(serviceLocator<TokenStorage>()),
  );

  serviceLocator.registerFactory<OciStorage>(
    () => OciStorage(serviceLocator<DioClient>()),
  );

  // Initialize Global Core User Session tracking state machine
  serviceLocator.registerLazySingleton(
    () => CurrentUserCubit(serviceLocator<SessionStorage>()),
  );

  // Initialize Core Theme engine dependencies
  _initTheme();

  // Initialize Core Notification dependencies first so AuthBloc can consume them
  _initNotifications();

  // Initialize Auth Feature dependencies
  _initAuth();

  _initProfile();

  _initFeed();

  _initCreatePost();

  _initPostDetail();

  _initExplore();

  _initChat();

  _initLocalization();

  // Register Global Core Router Singleton
  serviceLocator.registerSingleton<AppRouter>(
    AppRouter(authBloc: serviceLocator<AuthBloc>()),
  );
}

void _initTheme() {
  serviceLocator
    // Data Source
    ..registerFactory<ThemeLocalDataSource>(
      () => ThemeLocalDataSourceImpl(sharedPreferences: serviceLocator()),
    )
    // Repository
    ..registerFactory<ThemeRepository>(
      () => ThemeRepositoryImpl(localDataSource: serviceLocator()),
    )
    // Bloc (Registered as Singleton to protect the core visual stream state)
    ..registerSingleton<ThemeBloc>(
      ThemeBloc(themeRepository: serviceLocator()),
    );
}

void _initAuth() {
  serviceLocator
    // Data Source
    ..registerFactory<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(
        serviceLocator<DioClient>(),
        serviceLocator<SessionStorage>(),
        serviceLocator<TokenStorage>(),
      ),
    )
    // Repository
    ..registerFactory<AuthRepository>(
      () => AuthRepositoryImpl(serviceLocator()),
    )
    // Use Cases
    ..registerFactory(() => UserSignUp(serviceLocator()))
    ..registerFactory(() => UserSignIn(serviceLocator()))
    ..registerFactory(() => GetCurrentUser(serviceLocator()))
    ..registerFactory(() => UserSignOut(serviceLocator()))
    // Bloc
    ..registerLazySingleton(
      () => AuthBloc(
        userSignUp: serviceLocator(),
        userSignIn: serviceLocator(),
        getCurrentUser: serviceLocator(),
        userSignOut: serviceLocator(),
        currentUserCubit: serviceLocator(),
        registerDeviceToken: serviceLocator(),
        unregisterDeviceToken: serviceLocator(),
      ),
    );
}

void _initProfile() {
  serviceLocator
    // Data Source
    ..registerFactory<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSourceImpl(
        serviceLocator<DioClient>(),
        serviceLocator<OciStorage>(),
      ),
    )
    // Repository
    ..registerFactory<ProfileRepository>(
      () => ProfileRepositoryImpl(serviceLocator()),
    )
    // Use Cases
    ..registerFactory(() => FetchUserProfile(serviceLocator()))
    ..registerFactory(() => FetchUserPosts(serviceLocator()))
    ..registerFactory(() => FollowUser(serviceLocator()))
    ..registerFactory(() => UnfollowUser(serviceLocator()))
    ..registerFactory(() => CheckUsernameAvailability(serviceLocator()))
    ..registerFactory(() => EditProfile(serviceLocator()))
    // Bloc
    ..registerFactory(
      () => ProfileBloc(
        fetchUserProfile: serviceLocator(),
        fetchUserPosts: serviceLocator(),
        currentUserCubit: serviceLocator(),
        followUser: serviceLocator(),
        unfollowUser: serviceLocator(),
      ),
    )
    ..registerFactory(
      () => EditProfileBloc(
        editProfile: serviceLocator(),
        checkUsernameAvailability: serviceLocator(),
      ),
    );
}

void _initFeed() {
  serviceLocator
    // 1. Data Source: Injects the global DioClient
    ..registerFactory<FeedRemoteDataSource>(
      () => FeedRemoteDataSourceImpl(serviceLocator<DioClient>()),
    )
    // 2. Repository: Injects the FeedRemoteDataSource we just registered above
    ..registerFactory<FeedRepository>(
      () => FeedRepositoryImpl(serviceLocator<FeedRemoteDataSource>()),
    )
    // 3. Use Case: Injects the FeedRepository contract
    ..registerFactory(
      () => GetFollowedUsersPosts(serviceLocator<FeedRepository>()),
    )
    // 4. Bloc: Multi-instance factory binding the required use case and the global session cubit
    ..registerFactory(
      () => FeedBloc(
        getFollowedUsersPosts: serviceLocator(),
        currentUserCubit: serviceLocator(),
        toggleLikePost: serviceLocator(),
        getPostComments: serviceLocator(),
        addComment: serviceLocator(),
      ),
    );
}

void _initCreatePost() {
  serviceLocator
    // 1. Data Source: Injects the global DioClient instance
    ..registerFactory<CreatePostRemoteDataSource>(
      () => CreatePostRemoteDataSourceImpl(
        serviceLocator<DioClient>(),
        serviceLocator<OciStorage>(),
      ),
    )
    // 2. Repository: Injects the abstract Data Source interface registered above
    ..registerFactory<CreatePostRepository>(
      () => CreatePostRepositoryImpl(
        serviceLocator<CreatePostRemoteDataSource>(),
      ),
    )
    // 3. Use Case: Injects the abstract Repository interface contract
    ..registerFactory(() => CreatePost(serviceLocator<CreatePostRepository>()))
    // 4. Bloc: Injects the concrete execution Use Case along with the global session tracker
    ..registerFactory(
      () => CreatePostBloc(
        createPostUseCase: serviceLocator<CreatePost>(),
        currentUserCubit: serviceLocator<CurrentUserCubit>(),
      ),
    );
}

void _initPostDetail() {
  // 1. Remote Data Source Factory
  serviceLocator.registerFactory<PostDetailRemoteDataSource>(
    () => PostDetailRemoteDataSourceImpl(serviceLocator<DioClient>()),
  );

  // 2. Repository Implementation Factory
  serviceLocator.registerFactory<PostDetailRepository>(
    () =>
        PostDetailRepositoryImpl(serviceLocator<PostDetailRemoteDataSource>()),
  );

  // 3. Domain Use Case Factories
  serviceLocator.registerFactory(
    () => GetPostById(serviceLocator<PostDetailRepository>()),
  );
  serviceLocator.registerFactory(
    () => ToggleLikePost(serviceLocator<PostDetailRepository>()),
  );

  serviceLocator.registerFactory(
    () => GetPostComments(serviceLocator<PostDetailRepository>()),
  );
  serviceLocator.registerFactory(
    () => AddComment(serviceLocator<PostDetailRepository>()),
  );
  serviceLocator.registerFactory(
    () => ReportPost(serviceLocator<PostDetailRepository>()),
  );

  // 4. Presentation BLoC Factory
  // Registered as a factory so each time a user opens a post, a fresh BLoC/state instance is built
  serviceLocator.registerFactory(
    () => PostDetailBloc(
      getPostById: serviceLocator<GetPostById>(),
      toggleLikePost: serviceLocator<ToggleLikePost>(),
      getPostComments: serviceLocator<GetPostComments>(),
      addComment: serviceLocator<AddComment>(),
      reportPost: serviceLocator<ReportPost>(),
    ),
  );
}

void _initExplore() {
  // 1. Remote Data Source Factory
  serviceLocator.registerFactory<ExploreRemoteDataSource>(
    () => ExploreRemoteDataSourceImpl(serviceLocator<DioClient>()),
  );

  // 2. Repository Implementation Factory
  serviceLocator.registerFactory<ExploreRepository>(
    () => ExploreRepositoryImpl(serviceLocator<ExploreRemoteDataSource>()),
  );

  // 3. Domain Use Case Factories
  serviceLocator.registerFactory(
    () => GetAllPosts(serviceLocator<ExploreRepository>()),
  );

  // 4. Presentation BLoC Factory
  // Registered as a factory so each time a user opens explore, a fresh BLoC/state instance is built
  serviceLocator.registerFactory(
    () => ExploreBloc(getAllPosts: serviceLocator<GetAllPosts>()),
  );
}

void _initChat() {
  // 1. Remote Data Source Factory
  serviceLocator.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(serviceLocator<DioClient>()),
  );

  // 2. Repository Implementation Factory
  serviceLocator.registerFactory<ChatRepository>(
    () => ChatRepositoryImpl(serviceLocator<ChatRemoteDataSource>()),
  );

  // 3. Domain Use Case Factories
  serviceLocator.registerFactory(
    () => WatchChatUpdates(serviceLocator<ChatRepository>()),
  );
  serviceLocator.registerFactory(
    () => GetOrCreateChat(serviceLocator<ChatRepository>()),
  );
  serviceLocator.registerFactory(
    () => WatchIncomingMessages(serviceLocator<ChatRepository>()),
  );
  serviceLocator.registerFactory(
    () => SendMessage(serviceLocator<ChatRepository>()),
  );
  serviceLocator.registerFactory(
    () => MarkMessagesAsRead(serviceLocator<ChatRepository>()),
  );

  // 4. Presentation BLoC Factory
  // Registered as a factory so that entering the chat feature allocates a fresh,
  // clean state machine with pristine real-time stream subscription variables.
  serviceLocator.registerFactory(
    () => ChatBloc(
      watchAllChats: serviceLocator<WatchChatUpdates>(),
      watchMessages: serviceLocator<WatchIncomingMessages>(),
      sendMessage: serviceLocator<SendMessage>(),
      markMessagesAsRead: serviceLocator<MarkMessagesAsRead>(),
      getOrCreateChat: serviceLocator<GetOrCreateChat>(),
    ),
  );
}

void _initNotifications() {
  serviceLocator
    // Data Sources
    ..registerLazySingleton<NotificationLocalDataSource>(
      () =>
          NotificationLocalDataSourceImpl(serviceLocator<FirebaseMessaging>()),
    )
    ..registerLazySingleton<NotificationRemoteDataSource>(
      () => NotificationRemoteDataSourceImpl(serviceLocator<SupabaseClient>()),
    )
    // Repository
    ..registerLazySingleton<NotificationRepository>(
      () => NotificationRepositoryImpl(
        localDataSource: serviceLocator(),
        remoteDataSource: serviceLocator(),
      ),
    )
    // Use Cases
    ..registerFactory(() => RegisterDeviceToken(serviceLocator()))
    ..registerFactory(() => UnregisterDeviceToken(serviceLocator()));
}

void _initLocalization() {
  serviceLocator
    // Data Sources
    ..registerLazySingleton<LocaleLocalDataSource>(
      () => LocaleLocalDataSourceImpl(serviceLocator<SharedPreferences>()),
    )
    // Repository
    ..registerLazySingleton<LocaleRepository>(
      () => LocaleRepositoryImpl(localDataSource: serviceLocator()),
    )
    // Cubit
    ..registerFactory(() => LocaleCubit(serviceLocator()));
}
