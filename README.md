# Hot Pawn ♟️

Un jeu d'échecs en ligne où chaque joueur ne joue qu'**un seul coup** par partie avant de passer la main. Chaotique, fun, et addictif.

## Concept

1. Tu cliques sur **Jouer**
2. On t'assigne une partie en cours
3. Tu joues **un seul coup**
4. La partie passe au prochain joueur
5. Et ainsi de suite jusqu'au mat

## Stack

- **Frontend** : Vue 3 + Vite (Composition API)
- **Backend/DB** : Supabase (PostgreSQL, Auth, Realtime)
- **Échecs** : chess.js (validation) + vue3-chessboard (plateau)
- **State** : Pinia + Vue Router

## Installation

```bash
npm install
```

Copier `.env.example` en `.env` et renseigner les clés Supabase :

```env
VITE_SUPABASE_URL=https://xxxxxxxxxxxxxxxxxxxx.supabase.co
VITE_SUPABASE_ANON_KEY=your_anon_key_here
```

Exécuter `supabase/schema.sql` dans le SQL Editor de Supabase, puis optionnellement `supabase/seed.sql` pour les données de test.

```bash
npm run dev
```

## Modes de jeu

- **Casual** : accessible à tous, anonymes inclus, pas d'ELO
- **Classé** : compte requis, système ELO par équipe (Blancs vs Noirs, K=32)

## Règles

- 5 minutes pour jouer son coup, sinon la partie retourne dans la pool
- Tous les coups légaux sont autorisés (le chaos est une feature)
- ELO de départ : 1200

---

## Prompt — Agent Design

> Ce prompt est destiné à un agent IA spécialisé dans le design front-end.
> Il peut être utilisé pour générer ou affiner l'identité visuelle du projet.

```
Tu es un designer front-end expert. Tu vas redesigner Hot Pawn,
un jeu d'échecs en ligne où chaque joueur ne joue qu'un seul coup
par partie avant de passer la main.

## Stack
Vue 3 + Vite. Pas de framework CSS (pas de Tailwind, pas de Bootstrap).
CSS vanilla dans des <style scoped> et un fichier style.css global.

## Direction artistique
- Sombre et sophistiqué : fonds très sombres (#0a0a0f, #111118),
  pas de blanc pur, contrastes maîtrisés
- Couleur signature : vert (nuance à choisir parmi émeraude #10b981,
  néon soft #4ade80, ou similaire — cohérent et élégant)
- Typographie : utilise une Google Font avec de la personnalité
  (ex: "Playfair Display" pour les titres, "Inter" ou "DM Sans"
  pour le corps)
- Épuré : beaucoup d'espace, peu d'éléments par écran,
  hiérarchie visuelle forte
- PAS de style SaaS générique : pas de bleu corporate, pas de
  dashboard surchargé, pas de cards grises partout
- Hover effects : transitions douces sur boutons, liens, cartes
  (transform, opacity, box-shadow)
- Mobile-first : tous les layouts fonctionnent parfaitement
  en 375px de large

## Fichiers à modifier
1. src/style.css — variables CSS globales (:root), reset, classes
   utilitaires (.btn-primary, .btn-secondary, .card, inputs)
2. src/App.vue — navbar (logo Hot Pawn stylisé, liens, déconnexion)
3. src/views/HomeView.vue — hero mémorable avec tagline,
   section "comment ça marche" visuelle
4. src/views/PlayView.vue — sélection de mode, plateau de jeu,
   timer, historique des coups, banners résultat
5. src/views/LoginView.vue — formulaire élégant
6. src/views/RegisterView.vue — formulaire élégant
7. src/views/ProfileView.vue — stats, barres de progression,
   historique des parties
8. src/views/ReplayView.vue — contrôles de replay (progress bar,
   boutons, liste des coups)

## Contraintes
- Ne pas modifier la logique métier (composables, stores, router)
- Ne pas changer les noms de classes fonctionnelles existantes
  (.btn-primary, .btn-secondary, .card, .error, .success)
  mais tu peux changer leur apparence
- Les imports vue3-chessboard/style.css restent inchangés
- Garder la structure HTML existante des templates,
  tu peux ajouter des wrappers ou classes CSS si nécessaire

## Ce que tu dois produire
Pour chaque fichier : le contenu complet modifié avec
le nouveau design appliqué. Commence par style.css
(qui définit les variables utilisées partout),
puis les autres fichiers dans l'ordre listé.
```
