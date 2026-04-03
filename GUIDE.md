# Event Poll - Application Flutter

## Configuration

### 1. API Backend

L'application nécessite un serveur backend accessible. Par défaut, elle se connecte à:
```
http://localhost:5240
```

Si votre serveur est sur une URL différente, modifiez le fichier `lib/configs.dart`:
```dart
class Configs {
  static const baseUrl = 'http://votre-url:votre-port';
}
```

### 2. Utilisateurs de test

Le serveur s'initialise avec 3 utilisateurs:
- **admin** (mot de passe: admin) - Administrateur
- **user1** (mot de passe: user1) - Utilisateur normal
- **user2** (mot de passe: user2) - Utilisateur normal

## Architecture

### Dossiers

```
lib/
├── configs.dart          # Configuration générale
├── result.dart           # Pattern Result pour gestion d'erreurs
├── main.dart             # Point d'entrée + Provider setup
├── models/               # Modèles de données
│   ├── user.dart         # Modèle utilisateur
│   └── poll.dart         # Modèle sondage
├── states/               # Gestion d'état (notifiers)
│   ├── auth_state.dart   # Authentification
│   └── polls_state.dart  # Gestion des sondages
└── ui/                   # Composants UI
    ├── app_scaffold.dart     # Layout principal
    ├── login_page.dart       # Page de connexion
    ├── signup_page.dart      # Page d'inscription
    ├── polls_page.dart       # Liste des sondages
    ├── poll_detail_page.dart # Détail d'un sondage
    ├── poll_edit_page.dart   # Création/édition d'un sondage
    └── protected_route.dart  # Route protégée

```

### Patterns utilisés

#### 1. **Provider Pattern**
- `AuthState`: Gère l'authentification et le token JWT
- `PollsState`: Gère les sondages via ChangeNotifierProxyProvider

#### 2. **Result Pattern**
Toutes les opérations asynchrones retournent un `Result<Success, Failure>`:
```dart
Future<Result<User, String>> login(String username, String password)
Future<Result<Unit, String>> signup(String username, String password)
Future<Result<Poll, String>> createPoll(...)
```

#### 3. **Form Validation**
Les formulaires utilisent `Form` avec `TextFormField` pour la validation:
```dart
Form(
  key: _formKey,
  child: TextFormField(
    validator: _validateRequired,
  ),
)
```

## Fonctionnalités

### Authentification
- ✅ Page de connexion avec validation
- ✅ Page d'inscription avec confirmation de mot de passe
- ✅ Gestion des tokens JWT
- ✅ Redirection automatique si non authentifié

### Sondages
- ✅ Liste des sondages avec refresh
- ✅ Création de sondage
- ✅ Visualisation des résultats avec pourcentages
- ✅ Gestion des votes (via API)

### Interface
- ✅ Drawer avec informations utilisateur
- ✅ Menu popup pour créer/se déconnecter
- ✅ Affichage du rôle admin
- ✅ Responsive design

## Dépendances

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  provider: ^6.1.5+1
  http: ^1.6.0
  flutter_localizations:
    sdk: flutter
  intl: any
```

## Lancer l'application

```bash
# Récupérer les dépendances
flutter pub get

# Lancer en debug
flutter run

# Lancer sur un device spécifique
flutter run -d <device-id>
```

## Swagger API

La documentation de l'API est disponible à:
```
http://localhost:5240/swagger/index.html
```

## Prochaines étapes

Pour continuer le projet:
1. Implémenter l'upload d'images pour les sondages
2. Ajouter la pagination à la liste des sondages
3. Implémenter la modification et suppression de sondages
4. Ajouter les animations et transitions
5. Implémenter la persistance locale (SharedPreferences)
6. Ajouter les tests unitaires et d'intégration
