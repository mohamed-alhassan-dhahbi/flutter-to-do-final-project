# Todo App 2026 — Flutter + Firebase

Application de gestion de tâches avec authentification Firebase, tâches et catégories stockées dans Firestore.

## Lancer le projet
1. Installer Flutter (Dart ≥ 3.13.5) ; sous Windows, activer le *Mode développeur*.
2. `flutter pub get`
3. `flutter run` (ou `flutter run -d chrome`)

## Configuration Firebase
1. Un projet Firebase partagé ; activer **Authentication → Email/Password** et créer **Firestore**.
2. Exécuter `flutterfire configure` une seule fois (génère `lib/firebase_options.dart`).
3. Firestore → Rules → publier :
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```
Chemins : `users/{uid}/tasks/{taskId}` et `users/{uid}/categories/{categoryId}`.

## Architecture
Clean Architecture par fonctionnalité (`domain` / `data` / `presentation`), BLoC, `get_it`, `go_router`, `dartz` (`Either`).

## Répartition du travail
| Étudiant | CRUD | Dossier |
|---|---|---|
| A | Profil (lire, modifier nom/e-mail/mot de passe, supprimer le compte) | `features/auth` |
| B | Tâches (ajouter, lister/consulter, modifier, supprimer, terminer) | `features/tasks` |
| C | Catégories (ajouter, lister, renommer/recolorer, supprimer) | `features/categories` |

Intégration : sélecteur de catégorie dans les formulaires de tâche, étiquette dans la liste et le détail ; supprimer une catégorie remet `categoryId` à `null` sur ses tâches ; supprimer le compte efface tâches et catégories.
