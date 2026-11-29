import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:validators/validators.dart';
import 'package:todo_app_2026/core/utils/snack_bar_message.dart';
import 'package:todo_app_2026/core/widgets/loading_widget.dart';
import 'package:todo_app_2026/features/auth/domain/entities/user_entity.dart';
import 'package:todo_app_2026/features/auth/presentation/blocs/profile/profile_bloc.dart';
import 'package:todo_app_2026/features/auth/presentation/widgets/profile_header.dart';
import 'package:todo_app_2026/features/auth/presentation/widgets/reauth_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // reload on every visit: the bloc is a singleton, another user may log in
    context.read<ProfileBloc>().add(LoadProfileEvent());
  }

  @override
  Widget build(BuildContext context) {
    // no Scaffold here: the ShellRoute already provides it
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileSuccessState) {
          SnackBarMessage().showSuccessSnackBar(
              message: state.message, context: context);
        }
        if (state is ProfileFailState) {
          SnackBarMessage()
              .showErrorSnackBar(message: state.message, context: context);
        }
      },
      buildWhen: (previous, current) =>
          current is! ProfileSuccessState && current is! ProfileFailState,
      builder: (context, state) {
        if (state is ProfileLoadedState) {
          return _buildProfile(state.user);
        }
        if (state is ProfileLoadErrorState) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.message),
                TextButton(
                  onPressed: () =>
                      context.read<ProfileBloc>().add(LoadProfileEvent()),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }
        return const LoadingWidget();
      },
    );
  }

  Widget _buildProfile(UserEntity user) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ProfileHeader(user: user),
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.edit),
          title: const Text('Modifier le nom'),
          onTap: () => _changeName(user),
        ),
        ListTile(
          leading: const Icon(Icons.email),
          title: const Text("Modifier l'email"),
          onTap: _changeEmail,
        ),
        ListTile(
          leading: const Icon(Icons.lock),
          title: const Text('Modifier le mot de passe'),
          onTap: _changePassword,
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.pause_circle, color: Colors.orange),
          title: const Text('Désactiver le compte'),
          onTap: _deactivateAccount,
        ),
        ListTile(
          leading: const Icon(Icons.delete_forever, color: Colors.redAccent),
          title: const Text(
            'Supprimer le compte',
            style: TextStyle(color: Colors.redAccent),
          ),
          onTap: _deleteAccount,
        ),
      ],
    );
  }

  Future<ProfileDialogResult?> _openDialog(ReauthDialog dialog) {
    return showDialog<ProfileDialogResult>(
      context: context,
      builder: (_) => dialog,
    );
  }

  Future<void> _changeName(UserEntity user) async {
    final result = await _openDialog(ReauthDialog(
      title: 'Modifier le nom',
      fieldLabel: 'Nouveau nom',
      initialValue: user.name,
      askPassword: false,
      validator: (value) => value == null || value.trim().isEmpty
          ? 'le nom est obligatoire'
          : null,
    ));
    if (result == null || !mounted) return;

    context.read<ProfileBloc>().add(
          UpdateNameEvent(
            user: UserEntity(
              uid: user.uid,
              name: result.value.trim(),
              email: user.email,
              profilURL: user.profilURL, // keep the current photo
              password: '',
            ),
          ),
        );
  }

  Future<void> _changeEmail() async {
    final result = await _openDialog(ReauthDialog(
      title: "Modifier l'email",
      fieldLabel: 'Nouvel email',
      validator: (value) =>
          value == null || !isEmail(value.trim()) ? 'email incorrect' : null,
    ));
    if (result == null || !mounted) return;

    context.read<ProfileBloc>().add(ChangeEmailEvent(
          newEmail: result.value.trim(),
          currentPassword: result.currentPassword,
        ));
  }

  Future<void> _changePassword() async {
    final result = await _openDialog(ReauthDialog(
      title: 'Modifier le mot de passe',
      fieldLabel: 'Nouveau mot de passe',
      obscureValue: true,
      validator: (value) {
        if (value == null || value.length < 8) {
          return '8 caractères minimum';
        }
        // the login form trims the password, so forbid outer spaces
        if (value != value.trim()) {
          return "pas d'espace au début ou à la fin";
        }
        return null;
      },
    ));
    if (result == null || !mounted) return;

    context.read<ProfileBloc>().add(ChangePasswordEvent(
          newPassword: result.value,
          currentPassword: result.currentPassword,
        ));
  }

  Future<void> _deactivateAccount() async {
    final result = await _openDialog(const ReauthDialog(
      title: 'Désactiver le compte',
      message: 'Vos données sont conservées. '
          'Reconnectez-vous pour réactiver le compte.',
    ));
    if (result == null || !mounted) return;

    context.read<ProfileBloc>().add(
          DeactivateAccountEvent(currentPassword: result.currentPassword),
        );
  }

  Future<void> _deleteAccount() async {
    final result = await _openDialog(const ReauthDialog(
      title: 'Supprimer le compte',
      message: 'Vos tâches et catégories seront supprimées définitivement.',
    ));
    if (result == null || !mounted) return;

    context.read<ProfileBloc>().add(
          DeleteAccountEvent(currentPassword: result.currentPassword),
        );
  }
}