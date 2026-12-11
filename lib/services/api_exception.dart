/// Une seule sorte d'erreur pour l'interface.
/// canRetry = false : inutile de réessayer (clé invalide, quota atteint).
class ApiException implements Exception {
  ApiException(this.message, {this.canRetry = true});

  final String message;
  final bool canRetry;

  @override
  String toString() => message;
}