-- =============================================
-- Chess Relay - Schema Supabase
-- =============================================

-- Profiles (extension de auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT UNIQUE NOT NULL,
  elo INTEGER NOT NULL DEFAULT 1200,
  games_played INTEGER NOT NULL DEFAULT 0,
  moves_played INTEGER NOT NULL DEFAULT 0,
  wins_as_white INTEGER NOT NULL DEFAULT 0,
  wins_as_black INTEGER NOT NULL DEFAULT 0,
  losses_as_white INTEGER NOT NULL DEFAULT 0,
  losses_as_black INTEGER NOT NULL DEFAULT 0,
  draws INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Games
CREATE TABLE IF NOT EXISTS public.games (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  fen TEXT NOT NULL DEFAULT 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
  status TEXT NOT NULL DEFAULT 'waiting' CHECK (status IN ('waiting', 'locked', 'finished')),
  ranked BOOLEAN NOT NULL DEFAULT FALSE,
  winner TEXT CHECK (winner IN ('white', 'black', 'draw', NULL)),
  result_reason TEXT, -- 'checkmate', 'stalemate', 'draw_50', 'draw_repetition', 'draw_insufficient'
  locked_by TEXT, -- player_id or 'anonymous'
  locked_until TIMESTAMPTZ,
  current_turn TEXT NOT NULL DEFAULT 'white' CHECK (current_turn IN ('white', 'black')),
  move_count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  finished_at TIMESTAMPTZ
);

-- Moves
CREATE TABLE IF NOT EXISTS public.moves (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  game_id UUID NOT NULL REFERENCES public.games(id) ON DELETE CASCADE,
  player_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  player_name TEXT NOT NULL DEFAULT 'Anonyme',
  move_number INTEGER NOT NULL,
  color TEXT NOT NULL CHECK (color IN ('white', 'black')),
  san TEXT NOT NULL,   -- ex: "Nf3", "e4", "O-O"
  from_sq TEXT NOT NULL, -- ex: "e2"
  to_sq TEXT NOT NULL,   -- ex: "e4"
  fen_after TEXT NOT NULL,
  played_at TIMESTAMPTZ DEFAULT NOW()
);

-- Game participants (pour le calcul ELO - parties classées)
CREATE TABLE IF NOT EXISTS public.game_participants (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  game_id UUID NOT NULL REFERENCES public.games(id) ON DELETE CASCADE,
  player_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  color TEXT NOT NULL CHECK (color IN ('white', 'black')),
  elo_before INTEGER NOT NULL,
  elo_after INTEGER,
  UNIQUE(game_id, player_id)
);

-- =============================================
-- Indexes
-- =============================================
CREATE INDEX IF NOT EXISTS idx_games_status ON public.games(status);
CREATE INDEX IF NOT EXISTS idx_games_ranked ON public.games(ranked);
CREATE INDEX IF NOT EXISTS idx_moves_game_id ON public.moves(game_id);
CREATE INDEX IF NOT EXISTS idx_moves_player_id ON public.moves(player_id);
CREATE INDEX IF NOT EXISTS idx_game_participants_game ON public.game_participants(game_id);
CREATE INDEX IF NOT EXISTS idx_game_participants_player ON public.game_participants(player_id);

-- =============================================
-- Row Level Security
-- =============================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.games ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.moves ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.game_participants ENABLE ROW LEVEL SECURITY;

-- Profiles: lecture publique, écriture uniquement par soi-même
CREATE POLICY "profiles_read" ON public.profiles FOR SELECT USING (true);
CREATE POLICY "profiles_insert" ON public.profiles FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY "profiles_update" ON public.profiles FOR UPDATE USING (auth.uid() = id);

-- Games: lecture publique, écriture via service role (edge functions)
CREATE POLICY "games_read" ON public.games FOR SELECT USING (true);
CREATE POLICY "games_insert" ON public.games FOR INSERT WITH CHECK (true);
CREATE POLICY "games_update" ON public.games FOR UPDATE USING (true);

-- Moves: lecture publique, insertion authentifiée ou anonyme
CREATE POLICY "moves_read" ON public.moves FOR SELECT USING (true);
CREATE POLICY "moves_insert" ON public.moves FOR INSERT WITH CHECK (true);

-- Game participants: lecture publique
CREATE POLICY "participants_read" ON public.game_participants FOR SELECT USING (true);
CREATE POLICY "participants_insert" ON public.game_participants FOR INSERT WITH CHECK (true);
CREATE POLICY "participants_update" ON public.game_participants FOR UPDATE USING (true);

-- =============================================
-- Fonction: libérer les parties expirées
-- =============================================
CREATE OR REPLACE FUNCTION public.release_expired_games()
RETURNS void AS $$
BEGIN
  UPDATE public.games
  SET status = 'waiting', locked_by = NULL, locked_until = NULL
  WHERE status = 'locked'
    AND locked_until < NOW();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =============================================
-- Fonction: calcul ELO (système K=32)
-- =============================================
CREATE OR REPLACE FUNCTION public.calculate_elo(
  rating_a INTEGER,
  rating_b INTEGER,
  score_a FLOAT  -- 1 = victoire A, 0 = victoire B, 0.5 = nulle
)
RETURNS INTEGER AS $$
DECLARE
  expected_a FLOAT;
  k INTEGER := 32;
BEGIN
  expected_a := 1.0 / (1.0 + POWER(10, (rating_b - rating_a) / 400.0));
  RETURN rating_a + k * (score_a - expected_a);
END;
$$ LANGUAGE plpgsql;
