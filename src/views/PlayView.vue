<template>
  <div class="play-view">
    <!-- Sélection du mode -->
    <div v-if="!game && !loading" class="mode-select card">
      <h2>Trouver une partie</h2>
      <p style="color:#aaa;margin-bottom:1.5rem">On t'assigne une partie en cours. Joue un coup, puis passe la main.</p>
      <div class="mode-buttons">
        <button class="btn-secondary mode-btn" @click="start(false)">
          <span class="mode-icon">♟</span>
          <strong>Casual</strong>
          <small>Anonyme, pas d'ELO</small>
        </button>
        <button
          class="btn-primary mode-btn"
          @click="start(true)"
          :disabled="!auth.isLoggedIn"
          :title="!auth.isLoggedIn ? 'Connexion requise' : ''"
        >
          <span class="mode-icon">🏆</span>
          <strong>Classé</strong>
          <small>{{ auth.isLoggedIn ? `ELO: ${auth.profile?.elo ?? 1200}` : 'Connexion requise' }}</small>
        </button>
      </div>
      <p v-if="error" class="error" style="margin-top:1rem">{{ error }}</p>
    </div>

    <!-- Chargement -->
    <div v-if="loading" class="loading-state">
      <div class="spinner"></div>
      <p>Recherche d'une partie...</p>
    </div>

    <!-- Plateau de jeu -->
    <div v-if="game && !loading" class="game-area">
      <div class="game-header card">
        <div class="game-info">
          <span class="badge" :class="game.ranked ? 'badge-ranked' : 'badge-casual'">
            {{ game.ranked ? 'Classé' : 'Casual' }}
          </span>
          <span>Tour {{ game.move_count + 1 }} · {{ turn === 'white' ? 'Blancs' : 'Noirs' }}</span>
        </div>
        <div v-if="!submitted && !isFinished" class="timer" :class="{ 'timer-urgent': timeLeft < 60 }">
          ⏱ {{ formatTime(timeLeft) }}
        </div>
      </div>

      <div class="board-wrapper">
        <TheChessboard
          :board-config="boardConfig"
          @move="onMove"
          :key="game.id"
        />
      </div>

      <!-- Résultat -->
      <div v-if="isFinished" class="result-banner card">
        <h3>Partie terminée !</h3>
        <p v-if="game.winner === 'draw'">Nulle ({{ game.result_reason }})</p>
        <p v-else>{{ game.winner === 'white' ? 'Les Blancs' : 'Les Noirs' }} gagnent par {{ game.result_reason }} !</p>
        <div class="result-actions">
          <router-link :to="`/game/${game.id}/replay`" class="btn-secondary" style="padding:0.6rem 1.2rem;border-radius:6px">
            Voir la replay
          </router-link>
          <button class="btn-primary" @click="resetAndPlay">Rejouer</button>
        </div>
      </div>

      <!-- Coup soumis -->
      <div v-else-if="submitted" class="submitted-banner card">
        <h3>Coup joué !</h3>
        <p>La partie est passée au prochain joueur.</p>
        <button class="btn-primary" @click="resetAndPlay">Jouer une autre partie</button>
      </div>

      <!-- Historique des coups -->
      <div class="moves-history card" v-if="moves.length">
        <h4>Historique</h4>
        <div class="moves-list">
          <div
            v-for="(m, i) in moves"
            :key="i"
            class="move-entry"
            :class="m.color"
          >
            <span class="move-num">{{ m.move_number }}.</span>
            <span class="move-san">{{ m.san }}</span>
            <span class="move-player">{{ m.player_name }}</span>
          </div>
        </div>
      </div>
    </div>

    <p v-if="error && game" class="error" style="margin-top:1rem">{{ error }}</p>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { TheChessboard } from 'vue3-chessboard'
import 'vue3-chessboard/style.css'
import { useGame } from '@/composables/useGame'
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()
const { game, moves, loading, error, timeLeft, submitted, fen, turn, isFinished, findOrCreateGame, submitMove } = useGame()

const currentRanked = ref(false)

const boardConfig = computed(() => ({
  fen: fen.value,   // vient de chess.js → synchrone, pas d'attente réseau
  orientation: turn.value,
  movable: {
    free: false,
    color: submitted.value || isFinished.value ? 'none' : turn.value,
  },
  draggable: { enabled: !submitted.value && !isFinished.value },
}))

async function start(ranked) {
  currentRanked.value = ranked
  await findOrCreateGame(ranked)
}

async function onMove(moveInfo) {
  await submitMove({ from: moveInfo.from, to: moveInfo.to, promotion: 'q' })
}

function resetAndPlay() {
  game.value = null
  error.value = ''
}

function formatTime(seconds) {
  const m = Math.floor(seconds / 60).toString().padStart(2, '0')
  const s = (seconds % 60).toString().padStart(2, '0')
  return `${m}:${s}`
}
</script>

<style scoped>
.play-view { max-width: 700px; margin: 0 auto; }
.mode-select h2 { margin-bottom: 0.5rem; }
.mode-buttons { display: flex; gap: 1rem; }
.mode-btn {
  flex: 1; display: flex; flex-direction: column; align-items: center;
  gap: 0.3rem; padding: 1.2rem; border-radius: 10px; cursor: pointer;
}
.mode-btn:disabled { opacity: 0.5; cursor: not-allowed; }
.mode-icon { font-size: 2rem; }
.mode-btn small { color: #aaa; font-size: 0.8rem; }

.loading-state { text-align: center; padding: 3rem; }
.spinner {
  width: 40px; height: 40px; margin: 0 auto 1rem;
  border: 3px solid #0f3460; border-top-color: #e94560;
  border-radius: 50%; animation: spin 0.8s linear infinite;
}
@keyframes spin { to { transform: rotate(360deg); } }

.game-area { display: flex; flex-direction: column; gap: 1rem; }
.game-header { display: flex; justify-content: space-between; align-items: center; }
.game-info { display: flex; align-items: center; gap: 1rem; }
.badge { padding: 0.2rem 0.6rem; border-radius: 20px; font-size: 0.8rem; font-weight: bold; }
.badge-ranked { background: #e94560; color: white; }
.badge-casual { background: #0f3460; color: #eee; }
.timer { font-size: 1.1rem; font-weight: bold; color: #4caf50; }
.timer-urgent { color: #e94560; animation: pulse 1s infinite; }
@keyframes pulse { 0%, 100% { opacity: 1; } 50% { opacity: 0.5; } }

.board-wrapper { width: 100%; }

.result-banner, .submitted-banner { text-align: center; }
.result-banner h3, .submitted-banner h3 { color: #e94560; margin-bottom: 0.5rem; }
.result-actions { display: flex; gap: 1rem; justify-content: center; margin-top: 1rem; }

.moves-history h4 { margin-bottom: 0.8rem; }
.moves-list { display: flex; flex-direction: column; gap: 0.3rem; max-height: 200px; overflow-y: auto; }
.move-entry {
  display: flex; gap: 0.5rem; align-items: center;
  padding: 0.3rem 0.5rem; border-radius: 4px; font-size: 0.9rem;
}
.move-entry.white { background: rgba(255,255,255,0.05); }
.move-entry.black { background: rgba(0,0,0,0.2); }
.move-num { color: #666; min-width: 2rem; }
.move-san { font-weight: bold; min-width: 4rem; }
.move-player { color: #aaa; font-size: 0.8rem; }
</style>
