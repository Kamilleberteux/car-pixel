# 🎮 CarPixel — Gestionnaire de voiture en Pixel Art

Application mobile Ruby on Rails pour gérer l'entretien de vos véhicules.
Thème pixel art rétro, alertes visuelles, historique des interventions, PWA installable.

---

## Stack technique

- **Ruby** 3.2+
- **Rails** 7.1
- **PostgreSQL**
- **Devise** (authentification)
- **Hotwire** (Turbo + Stimulus)
- **PWA** (Service Worker, Push Notifications)
- **CSS** pixel art custom (Press Start 2P)

---

## Installation

### 1. Prérequis

```bash
ruby -v   # >= 3.2
rails -v  # >= 7.1
psql -V   # PostgreSQL installé
```

### 2. Cloner et installer les gems

```bash
git clone <repo>
cd carpixel
bundle install
```

### 3. Configurer la base de données

```bash
# config/database.yml — adapter selon votre setup PostgreSQL
rails db:create
rails db:migrate
```

### 4. Démarrer le serveur

```bash
bin/dev         # avec Foreman (recommandé)
# ou
rails server
```

L'app est accessible sur **http://localhost:3000**

---

## Structure du projet

```
carpixel/
├── app/
│   ├── controllers/
│   │   ├── application_controller.rb   # Auth Devise
│   │   ├── cars_controller.rb          # CRUD voitures + push
│   │   ├── interventions_controller.rb # Historique maintenance
│   │   └── pwa_controller.rb           # Service worker + manifest
│   │
│   ├── models/
│   │   ├── user.rb          # Devise, has_many :cars
│   │   ├── car.rb           # Alertes, score santé, calculs CT
│   │   └── intervention.rb  # Historique, catégories, coûts
│   │
│   ├── views/
│   │   ├── layouts/
│   │   │   └── application.html.erb   # Layout mobile + bottom nav
│   │   ├── cars/
│   │   │   ├── index.html.erb         # Garage (liste)
│   │   │   ├── show.html.erb          # Dashboard voiture
│   │   │   ├── new.html.erb
│   │   │   ├── edit.html.erb
│   │   │   ├── _form.html.erb         # Formulaire complet
│   │   │   └── _pixel_car.html.erb    # SVG pixel art réutilisable
│   │   ├── interventions/
│   │   │   ├── index.html.erb         # Timeline historique
│   │   │   ├── new.html.erb
│   │   │   ├── edit.html.erb
│   │   │   └── _form.html.erb
│   │   └── pwa/
│   │       ├── manifest.json.erb
│   │       └── service_worker.js.erb
│   │
│   ├── helpers/
│   │   └── application_helper.rb
│   │
│   └── javascript/
│       ├── controllers/
│       │   └── push_controller.js     # Stimulus — enregistrement PWA
│       └── stylesheets/
│           └── application.css        # CSS pixel art complet
│
├── db/migrate/
│   ├── 20240101000001_devise_create_users.rb
│   ├── 20240101000002_create_cars.rb
│   └── 20240101000003_create_interventions.rb
│
└── config/
    └── routes.rb
```

---

## Fonctionnalités

### Voitures (multi-véhicules par utilisateur)
- Nom, marque, modèle, couleur (8 couleurs avec pixel art adaptatif)
- Kilométrage, immatriculation
- Date d'achat, date de production

### Alertes automatiques
Le modèle `Car` calcule automatiquement :

| Alerte | Danger (<30j) | Warning (<90j) | OK |
|--------|---------------|----------------|----|
| Assurance | ✓ | ✓ | ✓ |
| Contrôle technique | ✓ | ✓ | ✓ |
| Pneus avant (5 ans max) | ✓ | ✓ | ✓ |
| Pneus arrière (5 ans max) | ✓ | ✓ | ✓ |
| Pneus neige hors saison | — | ✓ (mai-oct) | ✓ |

### Score de santé global (0-100%)
- 100% = tout OK
- -30 pts par alerte DANGER
- -15 pts par alerte WARNING

### Historique des interventions
- 8 catégories : CT, assurance, pneus av/ar, vidange, freins, batterie, autre
- Synchronisation automatique des dates du modèle `Car` lors d'une intervention
- Coût total cumulé
- Timeline annuelle

### PWA (Progressive Web App)
- Installable sur iOS et Android
- Fonctionne hors ligne (cache réseau)
- Push notifications (nécessite clé VAPID)

---

## Push Notifications — Configuration VAPID

```bash
# Générer les clés VAPID
bundle exec rails webpush:generate_keys

# Ajouter dans config/credentials.yml.enc
rails credentials:edit
# vapid:
#   public_key: "..."
#   private_key: "..."
```

Puis dans `push_controller.js`, remplacer la valeur de `vapidKeyValue`
par votre clé publique VAPID.

---

## Développement futur suggéré

- [ ] Export PDF du carnet d'entretien (gem `prawn`)
- [ ] Rappels e-mail automatiques (gem `sidekiq` + `whenever`)
- [ ] OCR carte grise (upload + API vision)
- [ ] Statistiques de coûts par catégorie (graphiques)
- [ ] Mode multi-garage (famille)
