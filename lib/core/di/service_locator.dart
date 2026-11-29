import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:todo_app_2026/core/firebase/auth_service.dart';
import 'package:todo_app_2026/core/network/network_info.dart';
import 'package:todo_app_2026/core/router/app_router.dart';
import 'package:todo_app_2026/features/auth/data/datasources/user_data_source.dart';
import 'package:todo_app_2026/features/auth/data/repositories/user_repository_impl.dart';
import 'package:todo_app_2026/features/auth/domain/repositories/user_repository.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/register_user.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/sign_in_user.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/sign_out_user.dart';
import 'package:todo_app_2026/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:todo_app_2026/features/auth/presentation/blocs/register/register_bloc.dart';
import 'package:todo_app_2026/features/tasks/presentation/blocs/bloc/switchtheme_bloc.dart';
import 'package:todo_app_2026/firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/change_email.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/change_password.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/deactivate_account.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/delete_account.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/get_current_user.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/update_user.dart';
import 'package:todo_app_2026/features/auth/presentation/blocs/profile/profile_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Initialize Firebase first
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Register Auth service
  sl.registerLazySingleton<AuthService>(
    () => AuthService(FirebaseAuth.instance),
  );

  // Core
  sl.registerLazySingleton<NetwortkInfo>(
    () => NetwortkInfoImpl(sl()),
  );

  sl.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  sl.registerLazySingleton(
    () => InternetConnectionChecker.createInstance(),
  );

  // find and instanciate AppRouter
  sl.registerLazySingleton(() => AppRouter(authBloc: sl()));

  // find and instanciate SwitchthemeBloc
  sl.registerLazySingleton(() => SwitchthemeBloc());

  //Feature Auth
  //data: datasource
  // Datasources
  sl.registerLazySingleton<UserDataSource>(
    () => UserDataSourceImpl(authService: sl(), firestore: sl()),
  );
  //repository
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(
      userDataSource: sl(),
      networkInfo: sl(),
      authService: sl(),
    ),
  );
  //use cases
  sl.registerLazySingleton(() => RegisterUserUseCase(sl()));
  sl.registerLazySingleton(() => SignInUserUseCase(sl()));
  sl.registerLazySingleton(() => SignOutUserUseCase(sl()));

  //Auth Bloc
  sl.registerLazySingleton(
    () => AuthBloc(
      signInUserUseCase: sl(),
      signOutUserUseCase: sl(),
      authService: sl(),
    ),
  );
  //Register Bloc
  sl.registerLazySingleton(
    () => RegisterBloc(registerUserUseCase: sl()),
  );
    // ---- Profile ----
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => UpdateUserUseCase(sl()));
  sl.registerLazySingleton(() => ChangeEmailUseCase(sl()));
  sl.registerLazySingleton(() => ChangePasswordUseCase(sl()));
  sl.registerLazySingleton(() => DeleteAccountUseCase(sl()));
  sl.registerLazySingleton(() => DeactivateAccountUseCase(sl()));
  sl.registerLazySingleton(
    () => ProfileBloc(
      getCurrentUserUseCase: sl(),
      updateUserUseCase: sl(),
      changeEmailUseCase: sl(),
      changePasswordUseCase: sl(),
      deleteAccountUseCase: sl(),
      deactivateAccountUseCase: sl(),
    ),
  );
}
