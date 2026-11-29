part of 'profile_bloc.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfilePendingState extends ProfileState {}

class ProfileLoadedState extends ProfileState {
  final UserEntity user;

  const ProfileLoadedState({required this.user});

  @override
  List<Object> get props => [user];
}

class ProfileLoadErrorState extends ProfileState {
  final String message;

  const ProfileLoadErrorState({required this.message});

  @override
  List<Object> get props => [message];
}

// one-time states: only used to show a snackbar
class ProfileSuccessState extends ProfileState {
  final String message;

  const ProfileSuccessState({required this.message});

  @override
  List<Object> get props => [message];
}

class ProfileFailState extends ProfileState {
  final String message;

  const ProfileFailState({required this.message});

  @override
  List<Object> get props => [message];
}