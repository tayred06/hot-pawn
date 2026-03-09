<template>
  <div>
    <nav class="navbar">
      <router-link to="/" class="logo">Hot Pawn</router-link>
      <div class="nav-links">
        <router-link to="/play">Jouer</router-link>
        <template v-if="auth.isLoggedIn">
          <router-link :to="`/profile/${auth.user.id}`">Profil</router-link>
          <button @click="auth.signOut()">Déconnexion</button>
        </template>
        <template v-else>
          <router-link to="/login">Connexion</router-link>
          <router-link to="/register">Inscription</router-link>
        </template>
      </div>
    </nav>
    <main>
      <router-view />
    </main>
  </div>
</template>

<script setup>
import { useAuthStore } from '@/stores/auth'
const auth = useAuthStore()
</script>

<style>
* { box-sizing: border-box; margin: 0; padding: 0; }
body { font-family: system-ui, sans-serif; background: #1a1a2e; color: #eee; }
.navbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 1rem 2rem;
  background: #16213e;
  border-bottom: 1px solid #0f3460;
}
.logo { font-size: 1.4rem; font-weight: bold; color: #e94560; text-decoration: none; }
.nav-links { display: flex; gap: 1.5rem; align-items: center; }
.nav-links a { color: #eee; text-decoration: none; }
.nav-links a:hover { color: #e94560; }
.nav-links button { background: none; border: 1px solid #e94560; color: #e94560; padding: 0.3rem 0.8rem; border-radius: 4px; cursor: pointer; }
main { max-width: 1100px; margin: 0 auto; padding: 2rem; }
</style>
