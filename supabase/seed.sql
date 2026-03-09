-- =============================================
-- Chess Relay - Seed de test
-- =============================================
-- Exécuter APRÈS schema.sql dans le SQL Editor Supabase
-- Ces parties n'ont pas de vrai joueur (player_id = NULL)
-- =============================================

-- -----------------------------------------------
-- GAME 1 : Casual, position de départ, prêt à jouer
-- -----------------------------------------------
INSERT INTO public.games (id, fen, status, ranked, current_turn, move_count)
VALUES (
  '11111111-0000-0000-0000-000000000001',
  'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
  'waiting', false, 'white', 0
);

-- -----------------------------------------------
-- GAME 2 : Casual, après 4 coups (1.e4 e5 2.Nf3 Nc6)
-- -----------------------------------------------
WITH g AS (
  INSERT INTO public.games (id, fen, status, ranked, current_turn, move_count)
  VALUES (
    '22222222-0000-0000-0000-000000000002',
    'r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3',
    'waiting', false, 'white', 4
  )
  RETURNING id
)
INSERT INTO public.moves (game_id, player_name, move_number, color, san, from_sq, to_sq, fen_after)
SELECT g.id, player_name, move_number, color, san, from_sq, to_sq, fen_after
FROM g, (VALUES
  ('Anonyme', 1, 'white', 'e4',  'e2', 'e4', 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1'),
  ('Anonyme', 2, 'black', 'e5',  'e7', 'e5', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2'),
  ('Anonyme', 3, 'white', 'Nf3', 'g1', 'f3', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2'),
  ('Anonyme', 4, 'black', 'Nc6', 'b8', 'c6', 'r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3')
) AS v(player_name, move_number, color, san, from_sq, to_sq, fen_after);

-- -----------------------------------------------
-- GAME 3 : Casual, après 8 coups (Ruy Lopez)
-- 1.e4 e5 2.Nf3 Nc6 3.Bb5 a6 4.Ba4 Nf6
-- -----------------------------------------------
WITH g AS (
  INSERT INTO public.games (id, fen, status, ranked, current_turn, move_count)
  VALUES (
    '33333333-0000-0000-0000-000000000003',
    'r1bqkb1r/1ppp1ppp/p1n2n2/4p3/B3P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 2 5',
    'waiting', false, 'white', 8
  )
  RETURNING id
)
INSERT INTO public.moves (game_id, player_name, move_number, color, san, from_sq, to_sq, fen_after)
SELECT g.id, player_name, move_number, color, san, from_sq, to_sq, fen_after
FROM g, (VALUES
  ('Magnus',  1, 'white', 'e4',  'e2', 'e4', 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1'),
  ('Hikaru',  2, 'black', 'e5',  'e7', 'e5', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2'),
  ('Magnus',  3, 'white', 'Nf3', 'g1', 'f3', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2'),
  ('Hikaru',  4, 'black', 'Nc6', 'b8', 'c6', 'r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3'),
  ('Fabi',    5, 'white', 'Bb5', 'f1', 'b5', 'r1bqkbnr/pppp1ppp/2n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 3 3'),
  ('Alireza', 6, 'black', 'a6',  'a7', 'a6', 'r1bqkbnr/1ppp1ppp/p1n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 4'),
  ('Fabi',    7, 'white', 'Ba4', 'b5', 'a4', 'r1bqkbnr/1ppp1ppp/p1n5/4p3/B3P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 1 4'),
  ('Alireza', 8, 'black', 'Nf6', 'g8', 'f6', 'r1bqkb1r/1ppp1ppp/p1n2n2/4p3/B3P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 2 5')
) AS v(player_name, move_number, color, san, from_sq, to_sq, fen_after);

-- -----------------------------------------------
-- GAME 4 : Classé, position de départ, prêt à jouer
-- -----------------------------------------------
INSERT INTO public.games (id, fen, status, ranked, current_turn, move_count)
VALUES (
  '44444444-0000-0000-0000-000000000004',
  'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
  'waiting', true, 'white', 0
);

-- -----------------------------------------------
-- GAME 5 : Classé, après 6 coups (Ruy Lopez)
-- 1.e4 e5 2.Nf3 Nc6 3.Bb5 a6
-- -----------------------------------------------
WITH g AS (
  INSERT INTO public.games (id, fen, status, ranked, current_turn, move_count)
  VALUES (
    '55555555-0000-0000-0000-000000000005',
    'r1bqkbnr/1ppp1ppp/p1n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 4',
    'waiting', true, 'white', 6
  )
  RETURNING id
)
INSERT INTO public.moves (game_id, player_name, move_number, color, san, from_sq, to_sq, fen_after)
SELECT g.id, player_name, move_number, color, san, from_sq, to_sq, fen_after
FROM g, (VALUES
  ('Alice', 1, 'white', 'e4',  'e2', 'e4', 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1'),
  ('Bob',   2, 'black', 'e5',  'e7', 'e5', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2'),
  ('Carol', 3, 'white', 'Nf3', 'g1', 'f3', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2'),
  ('Dave',  4, 'black', 'Nc6', 'b8', 'c6', 'r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3'),
  ('Eve',   5, 'white', 'Bb5', 'f1', 'b5', 'r1bqkbnr/pppp1ppp/2n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 3 3'),
  ('Frank', 6, 'black', 'a6',  'a7', 'a6', 'r1bqkbnr/1ppp1ppp/p1n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 4')
) AS v(player_name, move_number, color, san, from_sq, to_sq, fen_after);

-- -----------------------------------------------
-- GAME 6 : Casual, TERMINÉE - Mat du berger (7 coups)
-- 1.e4 e5 2.Qh5 Nc6 3.Bc4 Nf6 4.Qxf7#
-- -----------------------------------------------
WITH g AS (
  INSERT INTO public.games (id, fen, status, ranked, current_turn, move_count, winner, result_reason, finished_at)
  VALUES (
    '66666666-0000-0000-0000-000000000006',
    'r1bqkb1r/pppp1Qpp/2n2n2/4p3/2B1P3/8/PPPP1PPP/RNB1K1NR b KQkq - 0 4',
    'finished', false, 'black', 7, 'white', 'checkmate', NOW() - INTERVAL '1 hour'
  )
  RETURNING id
)
INSERT INTO public.moves (game_id, player_name, move_number, color, san, from_sq, to_sq, fen_after)
SELECT g.id, player_name, move_number, color, san, from_sq, to_sq, fen_after
FROM g, (VALUES
  ('Jean',   1, 'white', 'e4',   'e2', 'e4', 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1'),
  ('Pierre', 2, 'black', 'e5',   'e7', 'e5', 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2'),
  ('Marie',  3, 'white', 'Qh5',  'd1', 'h5', 'rnbqkbnr/pppp1ppp/8/4p2Q/4P3/8/PPPP1PPP/RNB1KBNR b KQkq - 1 2'),
  ('Paul',   4, 'black', 'Nc6',  'b8', 'c6', 'r1bqkbnr/pppp1ppp/2n5/4p2Q/4P3/8/PPPP1PPP/RNB1KBNR w KQkq - 2 3'),
  ('Sophie', 5, 'white', 'Bc4',  'f1', 'c4', 'r1bqkbnr/pppp1ppp/2n5/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR b KQkq - 3 3'),
  ('Luc',    6, 'black', 'Nf6',  'g8', 'f6', 'r1bqkb1r/pppp1ppp/2n2n2/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4'),
  ('Jean',   7, 'white', 'Qxf7#','h5', 'f7', 'r1bqkb1r/pppp1Qpp/2n2n2/4p3/2B1P3/8/PPPP1PPP/RNB1K1NR b KQkq - 0 4')
) AS v(player_name, move_number, color, san, from_sq, to_sq, fen_after);

-- -----------------------------------------------
-- GAME 7 : Casual, TERMINÉE - Partie plus longue (16 coups)
-- Sicilienne Najdorf simplifiée
-- -----------------------------------------------
WITH g AS (
  INSERT INTO public.games (id, fen, status, ranked, current_turn, move_count, winner, result_reason, finished_at)
  VALUES (
    '77777777-0000-0000-0000-000000000007',
    '2kr3r/pp3ppp/2p1b3/4P3/3Q4/8/PPP2PPP/R4RK1 b - - 0 9',
    'finished', false, 'black', 16, 'white', 'checkmate', NOW() - INTERVAL '3 hours'
  )
  RETURNING id
)
INSERT INTO public.moves (game_id, player_name, move_number, color, san, from_sq, to_sq, fen_after)
SELECT g.id, player_name, move_number, color, san, from_sq, to_sq, fen_after
FROM g, (VALUES
  ('Ana',    1,  'white', 'e4',    'e2', 'e4', 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1'),
  ('Leo',    2,  'black', 'c5',    'c7', 'c5', 'rnbqkbnr/pp1ppppp/8/2p5/4P3/8/PPPP1PPP/RNBQKBNR w KQkq c6 0 2'),
  ('Ines',   3,  'white', 'Nf3',   'g1', 'f3', 'rnbqkbnr/pp1ppppp/8/2p5/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2'),
  ('Omar',   4,  'black', 'd6',    'd7', 'd6', 'rnbqkbnr/pp2pppp/3p4/2p5/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 0 3'),
  ('Ana',    5,  'white', 'd4',    'd2', 'd4', 'rnbqkbnr/pp2pppp/3p4/2p5/3PP3/5N2/PPP2PPP/RNBQKB1R b KQkq d3 0 3'),
  ('Leo',    6,  'black', 'cxd4',  'c5', 'd4', 'rnbqkbnr/pp2pppp/3p4/8/3pP3/5N2/PPP2PPP/RNBQKB1R w KQkq - 0 4'),
  ('Ines',   7,  'white', 'Nxd4',  'f3', 'd4', 'rnbqkbnr/pp2pppp/3p4/8/3NP3/8/PPP2PPP/RNBQKB1R b KQkq - 0 4'),
  ('Omar',   8,  'black', 'Nf6',   'g8', 'f6', 'rnbqkb1r/pp2pppp/3p1n2/8/3NP3/8/PPP2PPP/RNBQKB1R w KQkq - 1 5'),
  ('Nora',   9,  'white', 'Nc3',   'b1', 'c3', 'rnbqkb1r/pp2pppp/3p1n2/8/3NP3/2N5/PPP2PPP/R1BQKB1R b KQkq - 2 5'),
  ('Zara',   10, 'black', 'a6',    'a7', 'a6', 'rnbqkb1r/1p2pppp/p2p1n2/8/3NP3/2N5/PPP2PPP/R1BQKB1R w KQkq - 0 6'),
  ('Nora',   11, 'white', 'Be3',   'c1', 'e3', 'rnbqkb1r/1p2pppp/p2p1n2/8/3NP3/2N1B3/PPP2PPP/R2QKB1R b KQkq - 1 6'),
  ('Zara',   12, 'black', 'e6',    'e7', 'e6', 'rnbqkb1r/1p3ppp/p2ppn2/8/3NP3/2N1B3/PPP2PPP/R2QKB1R w KQkq - 0 7'),
  ('Rami',   13, 'white', 'Qd2',   'd1', 'd2', 'rnbqkb1r/1p3ppp/p2ppn2/8/3NP3/2N1B3/PPPQ1PPP/R3KB1R b KQkq - 1 7'),
  ('Zara',   14, 'black', 'Be7',   'f8', 'e7', 'rnbqk2r/1p2bppp/p2ppn2/8/3NP3/2N1B3/PPPQ1PPP/R3KB1R w KQkq - 2 8'),
  ('Rami',   15, 'white', 'O-O-O', 'e1', 'c1', 'rnbqk2r/1p2bppp/p2ppn2/8/3NP3/2N1B3/PPPQ1PPP/2KR1B1R b kq - 3 8'),
  ('Nora',   16, 'black', 'O-O',   'e8', 'g8', 'rnbq1rk1/1p2bppp/p2ppn2/8/3NP3/2N1B3/PPPQ1PPP/2KR1B1R w - - 4 9')
) AS v(player_name, move_number, color, san, from_sq, to_sq, fen_after);
