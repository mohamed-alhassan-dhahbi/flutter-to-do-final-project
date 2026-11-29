import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:todo_app_2026/core/router/routes.dart';

/// En-tête avec bouton retour (les écrans sont affichés dans le ShellRoute,
/// qui a déjà son AppBar : on met donc notre titre dans le corps de l'écran).
class TaskScreenHeader extends StatelessWidget {
  final String title;

  const TaskScreenHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => goBackFromTaskScreen(context),
          ),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
    );
  }
}

/// Retourne à l'écran précédent, ou à la liste si on est arrivé directement
/// sur l'URL (ex : rafraîchissement du navigateur).
void goBackFromTaskScreen(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.home);
  }
}

/// Vrai si l'écran est celui affiché au-dessus de la pile. Évite que deux
/// écrans empilés affichent chacun le même SnackBar.
bool isTopRoute(BuildContext context) {
  return ModalRoute.of(context)?.isCurrent ?? false;
}
