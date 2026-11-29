/// Lancée par la source de données quand aucun utilisateur n'est connecté.
class TaskNotAuthenticatedException implements Exception {}

/// Lancée quand le document de la tâche n'existe pas dans Firestore.
class TaskNotFoundException implements Exception {}
