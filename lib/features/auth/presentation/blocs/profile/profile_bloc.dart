import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:todo_app_2026/core/failures/failures.dart';
import 'package:todo_app_2026/core/failures/profile_failures.dart';
import 'package:todo_app_2026/core/strings/failures.dart';
import 'package:todo_app_2026/core/strings/messages.dart';
import 'package:todo_app_2026/features/auth/domain/entities/user_entity.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/change_email.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/change_password.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/deactivate_account.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/delete_account.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/get_current_user.dart';
import 'package:todo_app_2026/features/auth/domain/usecases/update_user.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final UpdateUserUseCase updateUserUseCase;
  final ChangeEmailUseCase changeEmailUseCase;
  final ChangePasswordUseCase changePasswordUseCase;
  final DeleteAccountUseCase deleteAccountUseCase;
  final DeactivateAccountUseCase deactivateAccountUseCase;

  ProfileBloc({
    required this.getCurrentUserUseCase,
    required this.updateUserUseCase,
    required this.changeEmailUseCase,
    required this.changePasswordUseCase,
    required this.deleteAccountUseCase,
    required this.deactivateAccountUseCase,
  }) : super(ProfileInitial()) {
    on<LoadProfileEvent>((event, emit) async {
      emit(ProfilePendingState());
      await _loadProfile(emit);
    });

    on<UpdateNameEvent>((event, emit) => _runAction(
          emit,
          () => updateUserUseCase(event.user),
          PROFILE_NAME_UPDATED_MESSAGE,
        ));

    on<ChangeEmailEvent>((event, emit) => _runAction(
          emit,
          () => changeEmailUseCase(event.newEmail, event.currentPassword),
          PROFILE_EMAIL_SENT_MESSAGE,
        ));

    on<ChangePasswordEvent>((event, emit) => _runAction(
          emit,
          () => changePasswordUseCase(event.newPassword, event.currentPassword),
          PROFILE_PWD_UPDATED_MESSAGE,
        ));

    on<DeactivateAccountEvent>((event, emit) async {
      emit(ProfilePendingState());
      final result = await deactivateAccountUseCase(event.currentPassword);

      await result.fold(
        (failure) async {
          emit(ProfileFailState(message: _mapFailureToMessage(failure)));
          await _loadProfile(emit);
        },
        // signed out: the router goes to /login
        (_) async => emit(ProfileInitial()),
      );
    });

    on<DeleteAccountEvent>((event, emit) async {
      emit(ProfilePendingState());
      final result = await deleteAccountUseCase(event.currentPassword);

      await result.fold(
        (failure) async {
          emit(ProfileFailState(message: _mapFailureToMessage(failure)));
          await _loadProfile(emit);
        },
        // AuthBloc sees the user disappear and the router goes to /login
        (_) async => emit(ProfileInitial()),
      );
    });
  }

  Future<void> _runAction(
    Emitter<ProfileState> emit,
    Future<Either<Failure, Unit>> Function() action,
    String successMessage,
  ) async {
    emit(ProfilePendingState());
    final result = await action();
    result.fold(
      (failure) =>
          emit(ProfileFailState(message: _mapFailureToMessage(failure))),
      (_) => emit(ProfileSuccessState(message: successMessage)),
    );
    await _loadProfile(emit);
  }

  Future<void> _loadProfile(Emitter<ProfileState> emit) async {
    final result = await getCurrentUserUseCase();
    result.fold(
      (failure) =>
          emit(ProfileLoadErrorState(message: _mapFailureToMessage(failure))),
      (user) => emit(ProfileLoadedState(user: user)),
    );
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure) {
      case OfflineFailure():
        return OFFLINE_FAILURE_MESSAGE;
      case ProfileWrongPasswordFailure():
        return PROFILE_WRONG_PWD;
      case ProfileEmailUsedFailure():
        return PROFILE_EMAIL_USED;
      case ProfileInvalidEmailFailure():
        return PROFILE_INVALID_EMAIL;
      case ProfileWeakPasswordFailure():
        return PROFILE_WEAK_PWD;
      default:
        return PROFILE_FAILURE_MESSAGE;
    }
  }
}