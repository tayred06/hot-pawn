<template>
  <div class="replay-view">
    <div v-if="loading" class="loading-state">
      <div class="spinner"></div>
      <p>Chargement de la partie...</p>
    </div>

    <div v-else-if="!game" class="error-state card">
      <p>Partie introuvable.</p>
      <router-link to="/">Retour à l'accueil</router-link>
    </div>

    <template v-else>
      <div class="replay-header card">
        <div>
          <h2>Replay</h2>
          <span class="badge" :class="game.ranked ? 'badge-ranked' : 'badge-casual'">
            {{ game.ranked ? 'Classé' : 'Casual' }}
          </span>
        </div>
        <div class="result-tag" v-if="game.winner">
          <span v-if="game.winner === 'draw'">Nulle</span>
          <span v-else>{{ game.winner === 'white' ? 'Blancs' : 'Noirs' }} gagnent</span>
          <small>({{ game.result_reason }})</small>
        </div>
      </div>

      <div class="replay-main">
        <!-- Plateau -->
        <div class="board-section">
          <TheChessboard
            :board-config="boardConfig"
            :key="currentFen"
          />
        </div>

        <!-- Contrôles -->
        <div class="controls-section">
          <!-- Progress bar -->
          <div class="progress-bar" @click="seek">
            <div class="progress-fill" :style="{ width: progressPercent + '%' }"></div>
          </div>
          <div class="progress-labels">
            <span>Coup {{ currentIndex }}</span>
            <span>{{ moves.length }} coups</span>
          </div>

          <!-- Boutons -->
          <div class="control-buttons">
            <button class="btn-secondary ctrl-btn" @click="goFirst" :disabled="currentIndex === 0">⏮</button>
            <button class="btn-secondary ctrl-btn" @click="goPrev" :disabled="currentIndex === 0">◀</button>
            <button class="btn-primary ctrl-btn" @click="togglePlay">
              {{ isPlaying ? '⏸' : '▶' }}
            </button>
            <button class="btn-secondary ctrl-btn" @click="goNext" :disabled="currentIndex >= moves.length">▶</button>
            <button class="btn-secondary ctrl-btn" @click="goLast" :disabled="currentIndex >= moves.length">⏭</button>
          </div>

          <!-- Vitesse -->
          <div class="speed-control">
            <label>Vitesse</label>
            <div class="speed-buttons">
              <button
                v-for="s in speeds"
                :key="s.value"
                :class="['btn-secondary', 'speed-btn', { active: speed === s.value }]"
                @click="speed = s.value"
              >{{ s.label }}</button>
            </div>
          </div>

          <!-- Liste des coups -->
          <div class="moves-list card">
            <div
              v-for="(m, i) in moves"
              :key="i"
              class="move-entry"
              :class="[m.color, { active: i + 1 === currentIndex }]"
              @click="goTo(i + 1)"
            >
              <span class="move-num">{{ m.move_number }}.</span>
              <span class="move-san">{{ m.san }}</span>
              <span class="move-player">{{ m.player_name }}</span>
            </div>
          </div>
        </div>
      </div>
    </template>
  </div>
</template>

<script setup>
import { ref, computed, onUnmounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import { TheChessboard } from 'vue3-chessboard'
import 'vue3-chessboard/style.css'
import { supabase } from '@/lib/supabase'

const route = useRoute()
const INITIAL_FEN = 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1'

const game = ref(null)
const moves = ref([])
const loading = ref(true)
const currentIndex = ref(0)
const isPlaying = ref(false)
const speed = ref(1000)
let playInterval = null

const speeds = [
  { label: '0.5x', value: 2000 },
  { label: '1x', value: 1000 },
  { label: '2x', value: 500 },
  { label: '4x', value: 250 },
]

const currentFen = computed(() => {
  if (currentIndex.value === 0) return INITIAL_FEN
  return moves.value[currentIndex.value - 1]?.fen_after ?? INITIAL_FEN
})

const progressPercent = computed(() =>
  moves.value.length ? (currentIndex.value / moves.value.length) * 100 : 0
)

const boardConfig = computed(() => ({
  fen: currentFen.value,
  movable: { free: false, color: 'none' },
  draggable: { enabled: false },
}))

async function loadGame() {
  loading.value = true
  const id = route.params.id

  const [{ data: g }, { data: m }] = await Promise.all([
    supabase.from('games').select('*').eq('id', id).single(),
    supabase.from('moves').select('*').eq('game_id', id).order('move_number', { ascending: true }),
  ])

  game.value = g
  moves.value = m ?? []
  loading.value = false
}

function goTo(index) {
  currentIndex.value = Math.max(0, Math.min(index, moves.value.length))
}
function goFirst() { goTo(0) }
function goLast() { goTo(moves.value.length) }
function goPrev() { goTo(currentIndex.value - 1) }
function goNext() { goTo(currentIndex.value + 1) }

function togglePlay() {
  if (isPlaying.value) {
    stopPlay()
  } else {
    if (currentIndex.value >= moves.value.length) goFirst()
    startPlay()
  }
}

function startPlay() {
  isPlaying.value = true
  playInterval = setInterval(() => {
    if (currentIndex.value >= moves.value.length) {
      stopPlay()
    } else {
      goNext()
    }
  }, speed.value)
}

function stopPlay() {
  isPlaying.value = false
  clearInterval(playInterval)
}

watch(speed, () => {
  if (isPlaying.value) {
    stopPlay()
    startPlay()
  }
})

function seek(event) {
  const rect = event.currentTarget.getBoundingClientRect()
  const ratio = (event.clientX - rect.left) / rect.width
  goTo(Math.round(ratio * moves.value.length))
}

onUnmounted(() => stopPlay())

loadGame()
</script>

<style scoped>
.replay-view { max-width: 900px; margin: 0 auto; }
.replay-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 1rem; }
.replay-header h2 { margin-bottom: 0.3rem; }
.badge { padding: 0.2rem 0.6rem; border-radius: 20px; font-size: 0.8rem; font-weight: bold; }
.badge-ranked { background: #e94560; color: white; }
.badge-casual { background: #0f3460; color: #eee; }
.result-tag { text-align: right; }
.result-tag span { font-weight: bold; display: block; }
.result-tag small { color: #aaa; }

.replay-main { display: flex; gap: 1.5rem; align-items: flex-start; }
.board-section { flex: 0 0 auto; }
.controls-section { flex: 1; display: flex; flex-direction: column; gap: 1rem; }

.progress-bar {
  height: 8px; background: #0f3460; border-radius: 4px; cursor: pointer; position: relative;
}
.progress-fill { height: 100%; background: #e94560; border-radius: 4px; transition: width 0.1s; }
.progress-labels { display: flex; justify-content: space-between; font-size: 0.8rem; color: #aaa; }

.control-buttons { display: flex; gap: 0.5rem; justify-content: center; }
.ctrl-btn { font-size: 1.2rem; padding: 0.5rem 0.8rem; min-width: 3rem; }

.speed-control label { font-size: 0.85rem; color: #aaa; margin-bottom: 0.4rem; display: block; }
.speed-buttons { display: flex; gap: 0.4rem; }
.speed-btn { padding: 0.3rem 0.7rem; font-size: 0.85rem; }
.speed-btn.active { background: #e94560; color: white; }

.moves-list { max-height: 300px; overflow-y: auto; display: flex; flex-direction: column; gap: 0.2rem; }
.move-entry {
  display: flex; gap: 0.5rem; align-items: center;
  padding: 0.3rem 0.5rem; border-radius: 4px; font-size: 0.85rem; cursor: pointer;
}
.move-entry:hover { background: rgba(233,69,96,0.1); }
.move-entry.active { background: rgba(233,69,96,0.25); border-left: 2px solid #e94560; }
.move-entry.white { background: rgba(255,255,255,0.04); }
.move-entry.black { background: rgba(0,0,0,0.15); }
.move-num { color: #666; min-width: 2rem; }
.move-san { font-weight: bold; min-width: 4rem; }
.move-player { color: #aaa; font-size: 0.8rem; }

.loading-state { text-align: center; padding: 3rem; }
.spinner {
  width: 40px; height: 40px; margin: 0 auto 1rem;
  border: 3px solid #0f3460; border-top-color: #e94560;
  border-radius: 50%; animation: spin 0.8s linear infinite;
}
@keyframes spin { to { transform: rotate(360deg); } }

@media (max-width: 600px) {
  .replay-main { flex-direction: column; }
}
</style>
