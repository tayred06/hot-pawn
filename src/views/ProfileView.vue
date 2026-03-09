<template>
  <div class="profile-view">
    <div v-if="loading" class="loading-state">
      <div class="spinner"></div>
    </div>

    <div v-else-if="!profile" class="card">
      <p>Profil introuvable.</p>
    </div>

    <template v-else>
      <!-- En-tête profil -->
      <div class="profile-header card">
        <div class="avatar">{{ profile.username[0].toUpperCase() }}</div>
        <div class="profile-info">
          <h2>{{ profile.username }}</h2>
          <span class="elo">ELO {{ profile.elo }}</span>
          <small class="joined">Membre depuis {{ formatDate(profile.created_at) }}</small>
        </div>
      </div>

      <!-- Stats générales -->
      <div class="stats-grid">
        <div class="stat-card card">
          <span class="stat-value">{{ profile.games_played }}</span>
          <span class="stat-label">Parties jouées</span>
        </div>
        <div class="stat-card card">
          <span class="stat-value">{{ profile.moves_played }}</span>
          <span class="stat-label">Coups joués</span>
        </div>
        <div class="stat-card card">
          <span class="stat-value">{{ winRate }}%</span>
          <span class="stat-label">Taux de victoire</span>
        </div>
        <div class="stat-card card">
          <span class="stat-value">{{ profile.draws }}</span>
          <span class="stat-label">Nulles</span>
        </div>
      </div>

      <!-- Stats par camp -->
      <div class="camp-stats card">
        <h3>Stats par camp</h3>
        <div class="camp-grid">
          <div class="camp">
            <h4>♙ Blancs</h4>
            <div class="camp-bar">
              <div class="bar-win" :style="{ width: whiteWinPct + '%' }" title="Victoires"></div>
              <div class="bar-loss" :style="{ width: whiteLossPct + '%' }" title="Défaites"></div>
            </div>
            <div class="camp-numbers">
              <span class="win">{{ profile.wins_as_white }} V</span>
              <span class="loss">{{ profile.losses_as_white }} D</span>
            </div>
          </div>
          <div class="camp">
            <h4>♟ Noirs</h4>
            <div class="camp-bar">
              <div class="bar-win" :style="{ width: blackWinPct + '%' }" title="Victoires"></div>
              <div class="bar-loss" :style="{ width: blackLossPct + '%' }" title="Défaites"></div>
            </div>
            <div class="camp-numbers">
              <span class="win">{{ profile.wins_as_black }} V</span>
              <span class="loss">{{ profile.losses_as_black }} D</span>
            </div>
          </div>
        </div>
      </div>

      <!-- Historique des parties -->
      <div class="games-history card">
        <h3>Dernières parties</h3>
        <div v-if="!recentGames.length" style="color:#aaa">Aucune partie jouée.</div>
        <div v-else class="games-list">
          <div
            v-for="g in recentGames"
            :key="g.game_id"
            class="game-row"
            :class="getGameResult(g)"
          >
            <span class="game-result-badge">{{ getResultLabel(g) }}</span>
            <span class="game-color">{{ g.color === 'white' ? '♙ Blancs' : '♟ Noirs' }}</span>
            <span class="game-elo-change">
              <template v-if="g.elo_after">
                {{ g.elo_after > g.elo_before ? '+' : '' }}{{ g.elo_after - g.elo_before }} ELO
              </template>
              <template v-else>Casual</template>
            </span>
            <router-link :to="`/game/${g.game_id}/replay`" class="game-link">Replay</router-link>
          </div>
        </div>
      </div>
    </template>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { supabase } from '@/lib/supabase'

const route = useRoute()
const profile = ref(null)
const recentGames = ref([])
const loading = ref(true)

const winRate = computed(() => {
  if (!profile.value?.games_played) return 0
  const wins = profile.value.wins_as_white + profile.value.wins_as_black
  return Math.round((wins / profile.value.games_played) * 100)
})

const whiteTotal = computed(() => (profile.value?.wins_as_white ?? 0) + (profile.value?.losses_as_white ?? 0))
const blackTotal = computed(() => (profile.value?.wins_as_black ?? 0) + (profile.value?.losses_as_black ?? 0))
const whiteWinPct = computed(() => whiteTotal.value ? Math.round((profile.value.wins_as_white / whiteTotal.value) * 100) : 0)
const whiteLossPct = computed(() => whiteTotal.value ? Math.round((profile.value.losses_as_white / whiteTotal.value) * 100) : 0)
const blackWinPct = computed(() => blackTotal.value ? Math.round((profile.value.wins_as_black / blackTotal.value) * 100) : 0)
const blackLossPct = computed(() => blackTotal.value ? Math.round((profile.value.losses_as_black / blackTotal.value) * 100) : 0)

function getGameResult(g) {
  const game = g.games
  if (!game?.winner) return 'ongoing'
  if (game.winner === 'draw') return 'draw'
  if (game.winner === g.color) return 'win'
  return 'loss'
}

function getResultLabel(g) {
  const r = getGameResult(g)
  return { win: 'V', loss: 'D', draw: 'N', ongoing: '…' }[r]
}

function formatDate(d) {
  return new Date(d).toLocaleDateString('fr-FR', { year: 'numeric', month: 'long' })
}

onMounted(async () => {
  const id = route.params.id
  const [{ data: p }, { data: gp }] = await Promise.all([
    supabase.from('profiles').select('*').eq('id', id).single(),
    supabase.from('game_participants')
      .select('*, games(winner, result_reason, ranked, finished_at)')
      .eq('player_id', id)
      .order('created_at', { ascending: false })
      .limit(20),
  ])
  profile.value = p
  recentGames.value = gp ?? []
  loading.value = false
})
</script>

<style scoped>
.profile-view { max-width: 700px; margin: 0 auto; display: flex; flex-direction: column; gap: 1.5rem; }

.profile-header { display: flex; align-items: center; gap: 1.5rem; }
.avatar {
  width: 64px; height: 64px; border-radius: 50%;
  background: #e94560; display: flex; align-items: center; justify-content: center;
  font-size: 1.8rem; font-weight: bold; flex-shrink: 0;
}
.profile-info h2 { margin-bottom: 0.3rem; }
.elo { background: #0f3460; padding: 0.2rem 0.7rem; border-radius: 20px; font-weight: bold; margin-right: 0.5rem; }
.joined { color: #aaa; font-size: 0.85rem; }

.stats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 1rem; }
.stat-card { text-align: center; }
.stat-value { display: block; font-size: 2rem; font-weight: bold; color: #e94560; }
.stat-label { font-size: 0.8rem; color: #aaa; }

.camp-stats h3 { margin-bottom: 1rem; }
.camp-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 1.5rem; }
.camp h4 { margin-bottom: 0.5rem; }
.camp-bar { height: 10px; background: #0f3460; border-radius: 5px; display: flex; overflow: hidden; margin-bottom: 0.4rem; }
.bar-win { background: #4caf50; height: 100%; }
.bar-loss { background: #e94560; height: 100%; }
.camp-numbers { display: flex; gap: 1rem; font-size: 0.85rem; }
.win { color: #4caf50; }
.loss { color: #e94560; }

.games-history h3 { margin-bottom: 1rem; }
.games-list { display: flex; flex-direction: column; gap: 0.4rem; }
.game-row {
  display: flex; align-items: center; gap: 1rem;
  padding: 0.5rem 0.8rem; border-radius: 6px; font-size: 0.9rem;
  border-left: 3px solid transparent;
}
.game-row.win { background: rgba(76,175,80,0.1); border-left-color: #4caf50; }
.game-row.loss { background: rgba(233,69,96,0.1); border-left-color: #e94560; }
.game-row.draw { background: rgba(255,165,0,0.1); border-left-color: orange; }
.game-result-badge { width: 1.5rem; text-align: center; font-weight: bold; }
.game-color { flex: 1; }
.game-elo-change { color: #aaa; }
.game-link { color: #e94560; }

.loading-state { text-align: center; padding: 3rem; }
.spinner {
  width: 40px; height: 40px; margin: 0 auto 1rem;
  border: 3px solid #0f3460; border-top-color: #e94560;
  border-radius: 50%; animation: spin 0.8s linear infinite;
}
@keyframes spin { to { transform: rotate(360deg); } }

@media (max-width: 500px) {
  .stats-grid { grid-template-columns: repeat(2, 1fr); }
}
</style>
