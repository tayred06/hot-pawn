<template>
  <div class="auth-page">
    <div class="card auth-card">
      <h2>Connexion</h2>

      <form @submit.prevent="handleLogin">
        <div class="field">
          <label>Email</label>
          <input v-model="email" type="email" required placeholder="vous@exemple.com" />
        </div>
        <div class="field">
          <label>Mot de passe</label>
          <input v-model="password" type="password" required placeholder="••••••••" />
        </div>
        <p v-if="error" class="error">{{ error }}</p>
        <button type="submit" class="btn-primary" :disabled="loading">
          {{ loading ? 'Connexion...' : 'Se connecter' }}
        </button>
      </form>

      <div class="divider">ou</div>

      <div class="oauth-buttons">
        <button class="btn-secondary" @click="loginWith('google')">Google</button>
        <button class="btn-secondary" @click="loginWith('github')">GitHub</button>
      </div>

      <p class="switch-link">
        Pas de compte ? <router-link to="/register">S'inscrire</router-link>
      </p>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()
const router = useRouter()
const route = useRoute()

const email = ref('')
const password = ref('')
const error = ref('')
const loading = ref(false)

async function handleLogin() {
  error.value = ''
  loading.value = true
  try {
    await auth.signInWithEmail(email.value, password.value)
    router.push(route.query.redirect || '/')
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

async function loginWith(provider) {
  try {
    await auth.signInWithProvider(provider)
  } catch (e) {
    error.value = e.message
  }
}
</script>

<style scoped>
.auth-page { display: flex; justify-content: center; padding-top: 2rem; }
.auth-card { width: 100%; max-width: 420px; }
h2 { margin-bottom: 1.5rem; }
.field { margin-bottom: 1rem; }
.field label { display: block; margin-bottom: 0.4rem; color: #aaa; font-size: 0.9rem; }
.btn-primary, .btn-secondary { width: 100%; margin-top: 0.5rem; padding: 0.7rem; }
.divider { text-align: center; margin: 1rem 0; color: #666; }
.oauth-buttons { display: flex; gap: 0.5rem; }
.oauth-buttons button { flex: 1; }
.switch-link { text-align: center; margin-top: 1rem; font-size: 0.9rem; color: #aaa; }
.error { margin-bottom: 0.5rem; }
</style>
