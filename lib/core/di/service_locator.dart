import 'package:cloud_firestore/cloud_firestore.dart';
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
// ===== Imports : feature Tasks (étudiant B) =====
import 'package:todo_app_2026/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:todo_app_2026/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:todo_app_2026/features/tasks/domain/repositories/task_repository.dart';
import 'package:todo_app_2026/features/tasks/domain/usecases/add_task.dart';
import 'package:todo_app_2026/features/tasks/domain/usecases/delete_task.dart';
import 'package:todo_app_2026/features/tasks/domain/usecases/get_task.dart';
import 'package:todo_app_2026/features/tasks/domain/usecases/get_tasks.dart';
import 'package:todo_app_2026/features/tasks/domain/usecases/update_task.dart';
import 'package:todo_app_2026/features/tasks/presentation/blocs/tasks/tasks_bloc.dart';
// ===== Fin imports Tasks =====
import 'package:todo_app_2026/features/tasks/presentation/blocs/bloc/switchtheme_bloc.dart';
import 'package:todo_app_2026/features/categories/data/datasources/category_data_source.dart';
import 'package:todo_app_2026/features/categories/data/repositories/category_repository_impl.dart';
import 'package:todo_app_2026/features/categories/domain/repositories/category_repository.dart';
import 'package:todo_app_2026/features/categories/domain/usecases/add_category.dart';
import 'package:todo_app_2026/features/categories/domain/usecases/delete_category.dart';
import 'package:todo_app_2026/features/categories/domain/usecases/get_categories.dart';
import 'package:todo_app_2026/features/categories/domain/usecases/update_category.dart';
import 'package:todo_app_2026/features/categories/presentation/blocs/categories/categories_bloc.dart';
import 'package:todo_app_2026/firebase_options.dart';
// ===== Imports : feature Profil (étudiant A) =====
import 'package:todo_app_2026/features/auth/domain/usecases/change_email.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/change_password.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/deactivate_account.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/delete_account.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/get_current_user.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/update_user.dart';
import 'package:todo_app_2026/features/auth/presentation/blocs/profile/profile_bloc.dart';
// ===== Fin imports Profil =====

final sl = GetIt.instance;

Future<void> init() async {
  // Initialize Firebase first
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Register Auth service
  sl.registerLazySingleton<AuthService>(
    () => AuthService(FirebaseAuth.instance),
  );

  // Core
  sl.registerLazySingleton<NetwortkInfo>(() => NetwortkInfoImpl(sl()));

  // Firestore (utilisé par Profil et Tasks)
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  sl.registerLazySingleton(() => InternetConnectionChecker.createInstance());

  // find and instanciate AppRouter
  sl.registerLazySingleton(() => AppRouter(authBloc: sl()));

  // find and instanciate SwitchthemeBloc
  sl.registerLazySingleton(() => SwitchthemeBloc());

  //Feature Auth
  //data: datasource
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
  sl.registerLazySingleton(() => RegisterBloc(registerUserUseCase: sl()));

  // ============================================================
  // ===== Feature Tasks (étudiant B) =====
  // ============================================================
  // Data : source de données + dépôt
  sl.registerLazySingleton<TaskRemoteDataSource>(
    () => TaskRemoteDataSourceImpl(firestore: sl(), authService: sl()),
  );
  sl.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );

  // Cas d'utilisation
  sl.registerLazySingleton(() => GetTasks(sl()));
  sl.registerLazySingleton(() => GetTaskById(sl()));
  sl.registerLazySingleton(() => AddTask(sl()));
  sl.registerLazySingleton(() => UpdateTask(sl()));
  sl.registerLazySingleton(() => DeleteTask(sl()));

  // Tasks Bloc
  sl.registerLazySingleton(
    () => TasksBloc(
      getTasksUseCase: sl(),
      getTaskByIdUseCase: sl(),
      addTaskUseCase: sl(),
      updateTaskUseCase: sl(),
      deleteTaskUseCase: sl(),
    ),
  );
  // ===== Fin Feature Tasks =====

  // ============================================================
  // ===== Feature Profil (étudiant A) =====
  // ============================================================
  // Cas d'utilisation
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => UpdateUserUseCase(sl()));
  sl.registerLazySingleton(() => ChangeEmailUseCase(sl()));
  sl.registerLazySingleton(() => ChangePasswordUseCase(sl()));
  sl.registerLazySingleton(() => DeleteAccountUseCase(sl()));
  sl.registerLazySingleton(() => DeactivateAccountUseCase(sl()));

  // Profile Bloc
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

  // ===== Feature Catégories (étudiante C) =====
  // Firestore peut déjà être enregistré par un coéquipier : on évite le doublon.
  if (!sl.isRegistered<FirebaseFirestore>()) {
    sl.registerLazySingleton<FirebaseFirestore>(
      () => FirebaseFirestore.instance,
    );
  }
  //data: datasource
  sl.registerLazySingleton<CategoryDataSource>(
    () => CategoryDataSourceImpl(firestore: sl(), authService: sl()),
  );
  //repository
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(dataSource: sl(), networkInfo: sl()),
  );
  //use cases
  sl.registerLazySingleton(() => GetCategories(sl()));
  sl.registerLazySingleton(() => AddCategory(sl()));
  sl.registerLazySingleton(() => UpdateCategory(sl()));
  sl.registerLazySingleton(() => DeleteCategory(sl()));
  //Categories Bloc
  sl.registerLazySingleton(
    () => CategoriesBloc(
      getCategories: sl(),
      addCategory: sl(),
      updateCategory: sl(),
      deleteCategory: sl(),
    ),
  );
}
