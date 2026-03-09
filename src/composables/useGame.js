import { ref, computed, onUnmounted } from 'vue'
import { Chess } from 'chess.js'
import { supabase } from '@/lib/supabase'
import { useAuthStore } from '@/stores/auth'

const LOCK_DURATION_MINUTES = 5

export function useGame() {
  const auth = useAuthStore()

  const game = ref(null)
  const chess = ref(null)
  const moves = ref([])
  const loading = ref(false)
  const error = ref('')
  const timeLeft = ref(0)
  const submitted = ref(false)
  const lastPlayedGameId = ref(null)

  let timerInterval = null

  // fen vient directement de chess.js → mise à jour synchrone, zéro lag
  const fen = computed(() => chess.value?.fen() ?? '')
  const turn = computed(() => chess.value?.turn() === 'w' ? 'white' : 'black')
  const isFinished = computed(() => game.value?.status === 'finished')

  function startTimer(lockedUntil) {
    clearInterval(timerInterval)
    timerInterval = setInterval(() => {
      const remaining = Math.max(0, new Date(lockedUntil) - Date.now())
      timeLeft.value = Math.floor(remaining / 1000)
      if (remaining <= 0) {
        clearInterval(timerInterval)
        error.value = 'Temps écoulé ! La partie a été libérée.'
        game.value = null
      }
    }, 1000)
  }

  async function findOrCreateGame(ranked = false) {
    loading.value = true
    error.value = ''
    submitted.value = false

    try {
      if (ranked && !auth.isLoggedIn) {
        throw new Error('Tu dois être connecté pour jouer en classé.')
      }

      const playerId = auth.user?.id ?? `anon_${crypto.randomUUID()}`
      const lockedUntil = new Date(Date.now() + LOCK_DURATION_MINUTES * 60 * 1000).toISOString()

      // Chercher une partie dispo en excluant la dernière jouée
      let query = supabase
        .from('games')
        .select('*')
        .eq('status', 'waiting')
        .eq('ranked', ranked)
      if (lastPlayedGameId.value) {
        query = query.neq('id', lastPlayedGameId.value)
      }
      const { data: available } = await query.limit(1).maybeSingle()

      let foundGame = null

      if (available) {
        const { data: locked, error: lockErr } = await supabase
          .from('games')
          .update({ status: 'locked', locked_by: playerId, locked_until: lockedUntil })
          .eq('id', available.id)
          .eq('status', 'waiting')
          .select()
          .maybeSingle()

        if (!lockErr && locked) foundGame = locked
      }

      if (!foundGame) {
        const { data: created, error: createErr } = await supabase
          .from('games')
          .insert({ ranked, status: 'locked', locked_by: playerId, locked_until: lockedUntil })
          .select()
          .single()
        if (createErr) throw createErr
        foundGame = created
      }

      game.value = foundGame
      chess.value = new Chess(foundGame.fen)

      // Charger les coups et enregistrer le participant en parallèle
      const [movesResult] = await Promise.all([
        supabase
          .from('moves')
          .select('*')
          .eq('game_id', foundGame.id)
          .order('move_number', { ascending: true }),
        ranked && auth.isLoggedIn
          ? supabase.from('game_participants').upsert({
              game_id: foundGame.id,
              player_id: auth.user.id,
              color: chess.value.turn() === 'w' ? 'white' : 'black',
              elo_before: auth.profile?.elo ?? 1200,
            }, { onConflict: 'game_id,player_id', ignoreDuplicates: true })
          : Promise.resolve(),
      ])
      moves.value = movesResult.data ?? []

      startTimer(foundGame.locked_until)
      return foundGame

    } catch (e) {
      error.value = e.message
      return null
    } finally {
      loading.value = false
    }
  }

  async function submitMove(moveObj) {
    if (!game.value || submitted.value) return false
    error.value = ''

    // Validation locale synchrone
    const result = chess.value.move(moveObj)
    if (!result) {
      error.value = 'Coup invalide.'
      return false
    }

    const gameId = game.value.id
    const isRanked = game.value.ranked
    const moveNumber = moves.value.length + 1
    const playerId = auth.user?.id ?? null
    const playerName = auth.profile?.username ?? 'Anonyme'
    const newFen = chess.value.fen()  // chess.js a déjà avancé
    const color = result.color === 'w' ? 'white' : 'black'

    const gameOver = chess.value.isGameOver()
    let status = 'waiting'
    let winner = null
    let resultReason = null

    if (gameOver) {
      status = 'finished'
      if (chess.value.isCheckmate()) {
        winner = color; resultReason = 'checkmate'
      } else if (chess.value.isStalemate()) {
        winner = 'draw'; resultReason = 'stalemate'
      } else if (chess.value.isInsufficientMaterial()) {
        winner = 'draw'; resultReason = 'draw_insufficient'
      } else if (chess.value.isThreefoldRepetition()) {
        winner = 'draw'; resultReason = 'draw_repetition'
      } else if (chess.value.isDraw()) {
        winner = 'draw'; resultReason = 'draw_50'
      }
    }

    // ── OPTIMISTIC UPDATE ──────────────────────────────────────────
    // UI se met à jour immédiatement, sans attendre le réseau
    lastPlayedGameId.value = gameId
    submitted.value = true
    clearInterval(timerInterval)
    moves.value.push({ move_number: moveNumber, color, san: result.san, player_name: playerName, fen_after: newFen })
    game.value = { ...game.value, status, winner, result_reason: resultReason }
    // ──────────────────────────────────────────────────────────────

    // Sync DB en arrière-plan : insert move + update game en parallèle
    Promise.all([
      supabase.from('moves').insert({
        game_id: gameId,
        player_id: playerId,
        player_name: playerName,
        move_number: moveNumber,
        color,
        san: result.san,
        from_sq: result.from,
        to_sq: result.to,
        fen_after: newFen,
      }),
      supabase.from('games').update({
        fen: newFen,
        status,
        winner,
        result_reason: resultReason,
        locked_by: null,
        locked_until: null,
        current_turn: chess.value.turn() === 'w' ? 'white' : 'black',
        move_count: moveNumber,
        finished_at: gameOver ? new Date().toISOString() : null,
      }).eq('id', gameId),
    ]).then(([moveRes, gameRes]) => {
      if (moveRes.error || gameRes.error) {
        console.error('Erreur sync DB :', moveRes.error ?? gameRes.error)
      }
    })

    // Mises à jour non-bloquantes (stats + ELO)
    if (auth.isLoggedIn) {
      supabase.from('profiles')
        .update({ moves_played: (auth.profile?.moves_played ?? 0) + 1 })
        .eq('id', auth.user.id)
    }
    if (gameOver && isRanked && winner !== 'draw') {
      calculateAndUpdateElo(gameId, winner)
    }

    return true
  }

  async function calculateAndUpdateElo(gameId, winner) {
    const { data: participants } = await supabase
      .from('game_participants')
      .select('*, profiles(elo, games_played, wins_as_white, wins_as_black, losses_as_white, losses_as_black)')
      .eq('game_id', gameId)

    if (!participants || participants.length < 2) return

    const whites = participants.filter(p => p.color === 'white')
    const blacks = participants.filter(p => p.color === 'black')
    if (!whites.length || !blacks.length) return

    const avgWhiteElo = Math.round(whites.reduce((s, p) => s + p.elo_before, 0) / whites.length)
    const avgBlackElo = Math.round(blacks.reduce((s, p) => s + p.elo_before, 0) / blacks.length)

    const K = 32
    const expectedWhite = 1 / (1 + Math.pow(10, (avgBlackElo - avgWhiteElo) / 400))
    const expectedBlack = 1 - expectedWhite

    // Toutes les mises à jour ELO en parallèle
    await Promise.all(participants.map(p => {
      const isWhite = p.color === 'white'
      const score = (isWhite && winner === 'white') || (!isWhite && winner === 'black') ? 1 : 0
      const expected = isWhite ? expectedWhite : expectedBlack
      const newElo = Math.round(p.elo_before + K * (score - expected))
      const won = score === 1

      return Promise.all([
        supabase.from('game_participants').update({ elo_after: newElo }).eq('id', p.id),
        supabase.from('profiles').update({
          elo: newElo,
          games_played: (p.profiles?.games_played ?? 0) + 1,
          [isWhite ? (won ? 'wins_as_white' : 'losses_as_white') : (won ? 'wins_as_black' : 'losses_as_black')]:
            (p.profiles?.[isWhite ? (won ? 'wins_as_white' : 'losses_as_white') : (won ? 'wins_as_black' : 'losses_as_black')] ?? 0) + 1,
        }).eq('id', p.player_id),
      ])
    }))
  }

  function releaseGame() {
    if (game.value && !submitted.value) {
      supabase.from('games').update({
        status: 'waiting',
        locked_by: null,
        locked_until: null,
      }).eq('id', game.value.id)
    }
  }

  onUnmounted(() => {
    clearInterval(timerInterval)
    releaseGame()
  })

  return {
    game, chess, moves, loading, error, timeLeft, submitted, fen,
    turn, isFinished,
    findOrCreateGame, submitMove, releaseGame,
  }
}
