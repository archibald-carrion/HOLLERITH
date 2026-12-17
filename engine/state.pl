/*  state.pl -- The game state, kept as DYNAMIC FACTS.

    In Prolog, a running program can add facts with assertz/1 and remove
    them with retract/1 or retractall/1. That is how this game remembers
    who you are, what you chose, and what you solved.

    The save file is just these facts written out as Prolog source --
    open saves/save.pl in an editor and you can read it.
*/

:- dynamic player/2.         % player(Key, Value): handle, role
:- dynamic stat/2.           % stat(Name, Value): int, ref, tech, cool, body
:- dynamic game_flag/1.      % story choices: game_flag(took_job)
:- dynamic money/1.          % money(Chits)
:- dynamic current_scene/1.  % where the story is
:- dynamic solved/1.         % solved(PuzzleId)
:- dynamic codex_unlocked/1. % codex_unlocked(EntryId)
:- dynamic saved_code/2.     % saved_code(PuzzleId, ListOfClauseTexts)

state_pred(player/2).
state_pred(stat/2).
state_pred(game_flag/1).
state_pred(money/1).
state_pred(current_scene/1).
state_pred(solved/1).
state_pred(codex_unlocked/1).
state_pred(saved_code/2).

reset_state :-
    forall(state_pred(N/A),
           ( functor(H, N, A), retractall(H) )).

% ---- small helpers used everywhere ----------------------------------

set_flag(F)   :- ( game_flag(F) -> true ; assertz(game_flag(F)) ).
clear_flag(F) :- retractall(game_flag(F)).

add_money(D) :-
    ( retract(money(M0)) -> true ; M0 = 0 ),
    M is max(0, M0 + D),
    assertz(money(M)).

set_scene(S) :-
    retractall(current_scene(_)),
    assertz(current_scene(S)).

mark_solved(P) :- ( solved(P) -> true ; assertz(solved(P)) ).

% ---- saving & loading -----------------------------------------------

save_path(F) :-
    game_dir(D),
    atomic_list_concat([D, '/saves'], Dir),
    make_directory_path(Dir),
    atomic_list_concat([Dir, '/save.pl'], F).

save_game :-
    (   setting(scripted, true)
    ->  true
    ;   save_path(F),
        setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                           write_state(S),
                           close(S))
    ).

write_state(S) :-
    format(S, "% HOLLERITH -- save file.~n", []),
    format(S, "% It is plain Prolog: every line is a fact.~n~n", []),
    forall(( state_pred(N/A), functor(H, N, A), call(H) ),
           portray_clause(S, H)).

save_exists :-
    save_path(F),
    exists_file(F).

load_game :-
    save_path(F),
    exists_file(F),
    reset_state,
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]),
                       read_state(S),
                       close(S)).

%!  safe_load_game
%   Load the save, but never lose it: if the file can't be read, copy it
%   aside to saves/save.broken-<time>.pl before anything can overwrite it,
%   and start from a clean state.
safe_load_game :-
    (   save_exists
    ->  catch(load_game, E, true),
        (   var(E)
        ->  true
        ;   reset_state,
            save_path(F),
            get_time(T), Stamp is round(T),
            file_directory_name(F, Dir),
            format(atom(Broken), "~w/save.broken-~w.pl", [Dir, Stamp]),
            copy_file(F, Broken),
            out(error, "~n  Could not read your save file:~n    ~q~n", [E]),
            out(error, "  A copy was kept at ~w~n", [Broken])
        )
    ;   true
    ).

% ---- progress -------------------------------------------------------

%!  progress(-Percent, -Solved, -Total, -Act)
%   An approximation of how far the player is: netruns solved out of all
%   netruns in the game. Act is 1..4, or `done` once the last act ends.
%   Side-job (DLC) netruns don't count: see engine/dlc.pl.
progress(Pct, Solved, Total, Act) :-
    aggregate_all(count, ( puzzle(P, _, _), \+ dlc_puzzle(P) ), Total),
    aggregate_all(count, ( puzzle(P, _, _), \+ dlc_puzzle(P), solved(P) ), Solved),
    aggregate_all(count, game_flag(act_done(_)), Done),
    (   game_flag(act_done(4))
    ->  Act = done, Pct = 100
    ;   Act is min(4, Done + 1),
        (   Total > 0
        ->  Pct is min(99, round(100 * Solved / Total))
        ;   Pct = 0
        )
    ).

progress_label(Label) :-
    progress(Pct, _, _, Act),
    (   Act == done
    ->  format(string(Label), "complete -- 100%", [])
    ;   format(string(Label), "Act ~w -- ~w%", [Act, Pct])
    ).

read_state(S) :-
    repeat,
        read_term(S, T, []),
        (   T == end_of_file
        ->  !
        ;   functor(T, N, A), state_pred(N/A)    % only accept known facts
        ->  assertz(T), fail
        ;   fail
        ).
