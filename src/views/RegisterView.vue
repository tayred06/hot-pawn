<template>
  <div class="auth-page">
    <div class="card auth-card">
      <h2>Créer un compte</h2>

      <form @submit.prevent="handleRegister">
        <div class="field">
          <label>Pseudo</label>
          <input v-model="username" type="text" required placeholder="MonPseudo" minlength="3" maxlength="20" />
        </div>
        <div class="field">
          <label>Email</label>
          <input v-model="email" type="email" required placeholder="vous@exemple.com" />
        </div>
        <div class="field">
          <label>Mot de passe</label>
          <input v-model="password" type="password" required placeholder="••••••••" minlength="6" />
        </div>
        <p v-if="error" class="error">{{ error }}</p>
        <p v-if="success" class="success">{{ success }}</p>
        <button type="submit" class="btn-primary" :disabled="loading">
          {{ loading ? 'Inscription...' : "S'inscrire" }}
        </button>
      </form>

      <div class="divider">ou</div>

      <div class="oauth-buttons">
        <button class="btn-secondary" @click="loginWith('google')">Google</button>
        <button class="btn-secondary" @click="loginWith('github')">GitHub</button>
      </div>

      <p class="switch-link">
        Déjà un compte ? <router-link to="/login">Se connecter</router-link>
      </p>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()

const username = ref('')
const email = ref('')
const password = ref('')
const error = ref('')
const success = ref('')
const loading = ref(false)

async function handleRegister() {
  error.value = ''
  success.value = ''
  loading.value = true
  try {
    await auth.signUp(email.value, password.value, username.value)
    success.value = 'Compte créé ! Vérifie ton email pour confirmer.'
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
</style>
