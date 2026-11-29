part of 'profile_bloc.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object> get props => [];
}

class LoadProfileEvent extends ProfileEvent {}

class UpdateNameEvent extends ProfileEvent {
  final UserEntity user;

  const UpdateNameEvent({required this.user});

  @override
  List<Object> get props => [user];
}

class ChangeEmailEvent extends ProfileEvent {
  final String newEmail;
  final String currentPassword;

  const ChangeEmailEvent({
    required this.newEmail,
    required this.currentPassword,
  });

  @override
  List<Object> get props => [newEmail, currentPassword];
}

class ChangePasswordEvent extends ProfileEvent {
  final String newPassword;
  final String currentPassword;

  const ChangePasswordEvent({
    required this.newPassword,
    required this.currentPassword,
  });

  @override
  List<Object> get props => [newPassword, currentPassword];
}

class DeleteAccountEvent extends ProfileEvent {
  final String currentPassword;

  const DeleteAccountEvent({required this.currentPassword});

  @override
  List<Object> get props => [currentPassword];
}

class DeactivateAccountEvent extends ProfileEvent {
  final String currentPassword;

  const DeactivateAccountEvent({required this.currentPassword});

  @override
  List<Object> get props => [currentPassword];
}