# 🔧 Configuration API - Event Poll

## Configuration Actuelle

```dart
// lib/configs.dart
class Configs {
  static const baseUrl = 'http://localhost:5240';
}
```

## 📍 Serveurs Disponibles

### Local Development (Défaut)
```
URL: http://localhost:5240
Port: 5240
Type: HTTP (Local)
Swagger: http://localhost:5240/swagger/index.html
```

### Azure Cloud (Exemple)
```
URL: https://event-poll-api.azurewebsites.net
Port: 443
Type: HTTPS
Swagger: https://event-poll-api.azurewebsites.net/swagger/index.html
```

## 🔐 Authentification

### JWT Token Flow
```
1. POST /auth/login → Récoit JWT token
2. Token stocké dans AuthState._token
3. Token envoyé dans header Authorization: "Bearer <token>"
4. Token valide pendant session
5. Logout → Token supprimé
```

### Headers Utilisés
```dart
// Authentification
'Authorization': 'Bearer $token'

// Content-Type
'Content-Type': 'application/json'

// Pour Multipart (images)
'Content-Type': 'multipart/form-data'
```

## 📡 Endpoints de l'API

### Authentication
```
POST /auth/login
  Body: { "username": "...", "password": "..." }
  Response: { "token": "..." }

POST /auth/signup
  Body: { "username": "...", "password": "..." }
  Response: 200 OK

GET /users/me
  Headers: Authorization: Bearer <token>
  Response: { "id": 1, "username": "...", "role": "..." }
```

### Polls Management
```
GET /polls
  Headers: Authorization: Bearer <token>
  Response: [{ Poll }, ...]

POST /polls
  Headers: Authorization: Bearer <token>
  Body: { "title": "...", "description": "...", "choices": ["..."] }
  Response: { Poll }

PUT /polls/{id}
  Headers: Authorization: Bearer <token>
  Body: { "title": "...", "description": "..." }
  Response: { Poll }

DELETE /polls/{id}
  Headers: Authorization: Bearer <token>
  Response: 200 OK
```

### Voting & Images
```
POST /polls/{id}/vote
  Headers: Authorization: Bearer <token>
  Body: { "choiceId": 123 }
  Response: 200 OK

POST /polls/{id}/image
  Headers: Authorization: Bearer <token>
  Content-Type: multipart/form-data
  Body: <binary image>
  Response: { Poll with imageName }

GET /polls/{id}/image/<imageName>
  Response: <image binary>
```

## 🔄 Data Models

### User
```json
{
  "id": 1,
  "username": "admin",
  "role": "admin"
}
```

### Poll
```json
{
  "id": 1,
  "title": "Quelle couleur préférez-vous ?",
  "description": "Sondage sur les couleurs",
  "imageName": "poll_001.jpg",
  "createdAt": "2025-04-01T10:30:00Z",
  "choices": [
    { "id": 1, "label": "Rouge", "voteCount": 5 },
    { "id": 2, "label": "Bleu", "voteCount": 3 }
  ]
}
```

### Login Response
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

## 🌍 Changer la Configuration

### Local Development → Azure
```dart
// lib/configs.dart
class Configs {
  static const baseUrl = 'https://event-poll-api.azurewebsites.net';
}
```

### Azure → Local
```dart
// lib/configs.dart
class Configs {
  static const baseUrl = 'http://localhost:5240';
}
```

### Configuration Dynamique (Optional)
```dart
// lib/configs.dart
class Configs {
  static const isProduction = false;
  static const String baseUrl = isProduction 
    ? 'https://event-poll-api.azurewebsites.net'
    : 'http://localhost:5240';
}
```

## 🧪 Tester l'API Directement

### Avec cURL
```bash
# Login
curl -X POST http://localhost:5240/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin"}'

# Récupérer les sondages
curl -X GET http://localhost:5240/polls \
  -H "Authorization: Bearer <token>"

# Créer un sondage
curl -X POST http://localhost:5240/polls \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Mon sondage",
    "description": "Description",
    "choices": ["Choix 1", "Choix 2"]
  }'
```

### Avec Postman
1. Créer une collection "Event Poll"
2. Ajouter les endpoints
3. Utiliser Variables pour le token
4. Tester chaque endpoint

### Avec Swagger UI
1. Aller à http://localhost:5240/swagger/index.html
2. Cliquer "Authorize"
3. Entrer le token JWT
4. Tester les endpoints directement

## 🚀 Déploiement Azure

### Prerequisites
- Compte Azure
- Visual Studio ou Azure CLI

### Steps
1. Publier la solution .NET Core
2. Créer une App Service
3. Configurer connection string
4. Déployer le code
5. Configurer les CORS
6. Mettre à jour `configs.dart` avec l'URL Azure

### CORS Configuration
```
Autoriser Origin: http://localhost:3000
                  https://<app-name>.azurewebsites.net
```

## 🔍 Debugging

### Vérifier la Connexion
```dart
try {
  final response = await http.get(
    Uri.parse('${Configs.baseUrl}/pollstest'),
  );
  print('Status: ${response.statusCode}');
  print('Body: ${response.body}');
} catch (e) {
  print('Error: $e');
}
```

### Logs des Requests
```dart
// Dans states/polls_state.dart
print('Request: GET ${Configs.baseUrl}/polls');
print('Headers: $headers');
print('Response: ${response.statusCode}');
print('Body: ${response.body}');
```

### Network Inspector
```bash
# Flutter DevTools
devtools

# Onglet Network
# Voir tous les requêtes HTTP
```

## ⚙️ Paramètres Optionnels

### Pagination (À implémenter)
```
GET /polls?page=1&pageSize=10
```

### Filtrage (À implémenter)
```
GET /polls?title=sondage
GET /polls?createdAfter=2025-04-01
```

### Tri (À implémenter)
```
GET /polls?orderBy=createdAt&order=desc
```

## 🔒 Sécurité

### Token Security
- ✅ Stocké en mémoire (AuthState)
- ✅ Envoyé en Authorization header
- ✅ Expiré après session
- ⚠️ À implémenter: Sauvegarde sécurisée avec SharedPreferences/Secure Storage

### HTTPS
- ✅ Utilisé pour Azure
- ⚠️ À implémenter: Certificate pinning

### CORS
- ✅ Configuré sur le serveur
- ✅ Accepte requêtes du client mobile

## 📊 Monitoring

### Server Logs
```
Aller à Azure Portal → Logs (Azure App Service)
ou
Localhost: Console de Visual Studio
```

### Client Logs
```dart
Future<void> _logRequest(String method, String endpoint) {
  print('[${DateTime.now()}] $method $endpoint');
}
```

## ❓ FAQ

**Q: Quel port par défaut ?**
A: Port 5240 (configurable dans le serveur)

**Q: Comment obtenir un nouveau token ?**
A: Se reconnecter (login)

**Q: Token expiré que faire ?**
A: Relancer l'app ou se reconnecter

**Q: Image upload limite de taille ?**
A: Vérifier configuration serveur (généralement 10MB)

**Q: Localisation du token ?**
A: En mémoire dans AuthState._token

---

Pour plus de détails: Voir `GUIDE.md` et `TEST_GUIDE.md`
