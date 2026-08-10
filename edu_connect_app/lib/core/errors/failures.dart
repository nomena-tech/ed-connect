/// Échecs applicatifs (modèle d'erreur).
///
/// Toutes les couches (data, domain) lèvent des [Failure] plutôt que des
/// exceptions brutes — la couche presentation les traduit en messages
/// localisés via [Failure.message].
sealed class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => '$runtimeType($message)';
}

/// Erreur réseau (timeout, perte de connexion, 5xx).
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Erreur réseau. Vérifiez votre connexion.']);
}

/// Authentification absente ou invalide (401, 403).
class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Session expirée. Veuillez vous reconnecter.']);
}

/// Données invalides côté serveur (4xx autre que 401/403/404).
class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure(super.message, {this.statusCode});
}

/// Ressource non trouvée (404).
class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Ressource introuvable.']);
}

/// Validation côté client (formulaires).
class ValidationFailure extends Failure {
  final Map<String, String>? fieldErrors;
  const ValidationFailure(super.message, {this.fieldErrors});
}

/// Erreur inconnue / inattendue.
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Une erreur inattendue est survenue.']);
}
