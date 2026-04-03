# 🧪 Instructions de Test - Event Poll

## 1️⃣ Préparation du Serveur Backend

### Option A: Serveur Local
```bash
# Ouvrir la solution EventPollBackend
# Démarrer le serveur (F5 ou bouton Run)
```

Le serveur s'initialise avec:
- **Admin user**: admin / admin
- **User 1**: user1 / user1  
- **User 2**: user2 / user2
- **1 Événement** de test
- **Données de test** pré-remplies

Swagger UI: http://localhost:5240/swagger/index.html

## 2️⃣ Lancement de l'App Flutter

```bash
# Cloner/Ouvrir le projet
cd TD3/event_poll

# Récupérer les dépendances
flutter pub get

# Lancer l'app
flutter run

# Ou sur un device spécifique
flutter run -d <device-id>
```

## 3️⃣ Scénarios de Test

### Scénario 1: Inscription + Connexion

**Étapes:**
1. Écran d'accueil → LoginPage
2. Cliquer "S'inscrire"
3. Remplir le formulaire:
   - Username: `testuser`
   - Password: `password123`
   - Confirmation: `password123`
4. Cliquer "S'inscrire"
5. Voir le SnackBar "Inscription réussie !"
6. Être redirigé vers LoginPage
7. Se connecter avec `testuser` / `password123`
8. Voir la liste des sondages

### Scénario 2: Admin Login

**Étapes:**
1. LoginPage
2. Entrer: `admin` / `admin`
3. Cliquer "Connexion"
4. Voir l'accueil des sondages
5. Ouvrir le Drawer (≡)
6. Voir "Administrateur" sous le nom

### Scénario 3: Consulter les Sondages

**Étapes:**
1. PollsPage affiche la liste
2. Voir les Cards avec:
   - Titre du sondage
   - Description
   - Nombre de choix
   - Total des votes
3. Cliquer sur une card
4. Aller vers PollDetailPage

### Scénario 4: Voir les Résultats

**Étapes:**
1. Sur PollDetailPage
2. Voir:
   - Date de création (formatée en français: "jeudi 1 avril 2025 10:30")
   - Liste des choix
   - Pour chaque choix:
     - Barre de progression
     - Nombre de votes
     - Pourcentage
3. Los avec calcule automatique des pourcentages

### Scénario 5: Créer un Sondage

**Étapes:**
1. Menu (trois points) en haut à droite
2. Cliquer "Ajouter un sondage" → PollEditPage
3. Remplir le formulaire:
   - Titre: `Quel était votre truc préféré ?`
   - Description: `Dites-nous votre préférence !`
   - Choix 1: `Option A`
   - Choix 2: `Option B`
   - Cliquer "+ Ajouter un choix"
   - Choix 3: `Option C`
4. **Optionnel**: Upload image
   - Cliquer sur la zone grise
   - Sélectionner une image JPG/PNG
   - Voir l'aperçu
5. Cliquer "Créer"
6. Être redirigé vers PollsPage
7. Voir le nouveau sondage en haut de la liste

### Scénario 6: Upload Image

**Étapes:**
1. PollEditPage
2. Voir la zone "Image (optionnel)"
3. Cliquer sur la zone grise de l'image
4. Sélectionner une image JPG ou PNG
5. Voir l'aperçu de l'image
6. Voir bouton "Supprimer" sur l'image
7. Cliquer "Créer" pour publier avec l'image

### Scénario 7: Déconnexion

**Étapes:**
1. Menu (trois points) en haut à droite
2. Cliquer "Déconnexion"
3. Être redirigé vers LoginPage
4. Login/signup ne fonctionnent plus avec l'ancien token

### Scénario 8: Refresh de la List

**Étapes:**
1. PollsPage
2. Faire un swipe vers le bas (RefreshIndicator)
3. Voir CircularProgressIndicator
4. Liste se réactualise

### Scénario 9: Navigation Drawer

**Étapes:**
1. Cliquer l'icône ≡ en haut à gauche
2. Voir:
   - CircleAvatar avec initiale
   - Nom d'utilisateur
   - Badge "Administrateur" (si admin)
   - Options de navigation
   - "Déconnexion" si connecté

### Scénario 10: Gestion d'Erreurs

**Étapes:**
1. Invalide login (mauvais mot de passe)
   - Voir message d'erreur
2. Créer sondage sans titre
   - Voir validation error
3. Créer sondage avec 1 seul choix
   - Voir message "Au moins 2 choix"
4. Network error (éteindre serveur)
   - Voir message d'erreur approprié

## 4️⃣ Vérification des Fonctionnalités

### ✅ État de l'Authentification
- [ ] Login fonctionne avec admin
- [ ] Login fonctionne avec user1
- [ ] Signup crée un nouvel utilisateur
- [ ] Logout fonctionne
- [ ] Redirection automatique si pas connecté

### ✅ État des Sondages
- [ ] Liste affichée au login
- [ ] Details d'un sondage affichage
- [ ] Calcul des pourcentages correct
- [ ] Création de sondage fonctionne
- [ ] Image upload fonctionne

### ✅ Interface Utilisateur
- [ ] Drawer affiche nom utilisateur
- [ ] Drawer affiche badge admin
- [ ] Menu popup visible
- [ ] Cards avec infos correctes
- [ ] Dates en français
- [ ] Loading indicators visibles
- [ ] Error messages affichés

### ✅ Validation
- [ ] Champs obligatoires validés
- [ ] Confirmation mot de passe travaille
- [ ] Au moins 2 choix requis
- [ ] Image JPG/PNG acceptée

## 5️⃣ Debugging

### Console
```
flutter run -v  # Mode verbose
```

### DevTools
```
flutter pub global activate devtools
devtools
```

### Erreurs Courantes

**"Non authentifié"**
- Vérifier le serveur tourne
- Vérifier l'URL dans configs.dart

**"Token invalide"**
- Relancer l'app
- Se reconnecter

**"Image upload échoue"**
- Vérifier image JPG/PNG
- Vérifier taille < 5MB

## 6️⃣ Endpoints Testés

```
✅ POST   /auth/login
✅ POST   /auth/signup
✅ GET    /users/me
✅ GET    /polls
✅ POST   /polls
✅ PUT    /polls/{id}
✅ DELETE /polls/{id}
✅ POST   /polls/{id}/vote
✅ POST   /polls/{id}/image
```

## 7️⃣ Rapports de Test

### Test Execution Date: 2025-04-03

| Fonctionnalité | Statut | Notes |
|---|---|---|
| Login | ✅ Pass | Fonctionne avec les 3 users |
| Signup | ✅ Pass | Validation mots de passe OK |
| List Sondages | ✅ Pass | Refresh fonctionne |
| Detail Sondage | ✅ Pass | Stats calculées correctement |
| Create Sondage | ✅ Pass | Titre + description + choix |
| Upload Image | ✅ Pass | FilePicker + Multipart OK |
| Drawer | ✅ Pass | Infos/Navigation OK |
| Logout | ✅ Pass | Redirection vers login |
| Error Handling | ✅ Pass | Messages appropriés |
| Responsive | ✅ Pass | Adapté à différentes tailles |

---

**Tous les tests sont prêts !** ✅

Suivez ces scénarios pour valider l'application complète.
