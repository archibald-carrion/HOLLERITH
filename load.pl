/*  load.pl -- Loads every part of the game (but doesn't start it).
    main.pl uses this to play; tests/run_tests.pl uses it to test.
*/

:- dynamic game_dir/1.
:- prolog_load_context(directory, D), retractall(game_dir(_)), assertz(game_dir(D)).

% engine
:- ensure_loaded(engine/ui).
:- ensure_loaded(engine/state).
:- ensure_loaded(engine/dice).
:- ensure_loaded(engine/story).
:- ensure_loaded(engine/deck).
:- ensure_loaded(engine/netrun).
:- ensure_loaded(engine/sld).
:- ensure_loaded(engine/dlc).
:- ensure_loaded(engine/menu).

% content
:- ensure_loaded(content/characters).
:- ensure_loaded(content/codex).
:- ensure_loaded(content/codex_advanced).
:- ensure_loaded(content/act1_puzzles).
:- ensure_loaded(content/act1_scenes).
:- ensure_loaded(content/act2_puzzles).
:- ensure_loaded(content/act2_scenes).
:- ensure_loaded(content/act3_puzzles).
:- ensure_loaded(content/act3_scenes).
:- ensure_loaded(content/act4_puzzles).
:- ensure_loaded(content/act4_scenes).

% side jobs (DLC) -- reached from the main menu, separate from the story
:- ensure_loaded(content/codex_dlc).
:- ensure_loaded(content/dlc1_census).
:- ensure_loaded(content/dlc2_abacus).
:- ensure_loaded(content/dlc3_switchboard).
