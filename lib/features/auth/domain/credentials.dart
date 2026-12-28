/// Longueur minimale d'un nouveau mot de passe (`docs/backend.md` §3).
const minPasswordLength = 8;

/// Contrôle volontairement simple (`x@y.z`) : seul Firebase peut dire si
/// l'adresse existe vraiment.
final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

bool isValidEmail(String email) => _emailPattern.hasMatch(email);

/// Pour l'inscription seulement : à la connexion, tout mot de passe non vide
/// est envoyé à Firebase.
bool isValidNewPassword(String password) =>
    password.length >= minPasswordLength;
