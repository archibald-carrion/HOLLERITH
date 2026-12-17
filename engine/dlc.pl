/*  dlc.pl -- Side jobs ("DLC"): extra netrun chains reached from the main menu.

    A DLC is described by facts in content/dlc*.pl:

        dlc(Id, Title, Blurb, Puzzles).    Puzzles: netrun ids, in order
        dlc_intro(Id, Segments).           shown the first time you open it
        dlc_outro(Id, Segments).           shown when its last netrun is cracked

    DLC progress lives in the same save file, using the same facts as the
    main game (solved/1, saved_code/2, game_flag/1), so old saves keep
    working. It never touches the story: current_scene, acts and the
    main game's progress percentage ignore DLC netruns.
*/

:- multifile dlc/4, dlc_intro/2, dlc_outro/2.
:- dynamic   dlc/4, dlc_intro/2, dlc_outro/2.

dlc_puzzle(P) :- dlc(_, _, _, Ps), memberchk(P, Ps).

%   Codex pages that only DLC netruns unlock.
dlc_codex(C) :-
    dlc_puzzle(P), puzzle_codex(P, Cs), memberchk(C, Cs),
    \+ ( puzzle_codex(P2, Cs2), \+ dlc_puzzle(P2), memberchk(C, Cs2) ).

dlc_progress(D, Done, Total) :-
    dlc(D, _, _, Ps),
    length(Ps, Total),
    aggregate_all(count, ( member(P, Ps), solved(P) ), Done).

dlc_totals(Done, Total) :-
    aggregate_all(sum(T), dlc_progress(_, _, T), Total),
    aggregate_all(sum(K), dlc_progress(_, K, _), Done).

%   Facts that belong to the DLCs: kept when you start a new main game.
dlc_state_fact(solved(P))          :- solved(P), dlc_puzzle(P).
dlc_state_fact(saved_code(P, C))   :- saved_code(P, C), dlc_puzzle(P).
dlc_state_fact(game_flag(dlc_started(D))) :- game_flag(dlc_started(D)).
dlc_state_fact(game_flag(dlc_done(D)))    :- game_flag(dlc_done(D)).
dlc_state_fact(codex_unlocked(C))  :- codex_unlocked(C), dlc_codex(C).

% ---- menus ----------------------------------------------------------------

dlc_menu :-
    findall(D, dlc(D, _, _, _), Ds),
    findall(L, ( member(D, Ds), dlc_label(D, L) ), Labels0),
    append(Labels0, ["<- Back"], Labels),
    length(Labels, Back),
    nl, out(title, "  // SIDE JOBS //~n", []),
    out(dim, "  Extra netrun chains, separate from the main story. Your story save is not touched.~n", []),
    choose(Labels, false, C),
    (   C == Back
    ->  true
    ;   nth1(C, Ds, D),
        dlc_open(D),
        dlc_menu
    ).

dlc_label(D, L) :-
    dlc(D, Title, Blurb, _),
    dlc_progress(D, K, N),
    (   K == N -> Mark = "done" ; format(string(Mark), "~w/~w", [K, N]) ),
    format(string(L), "~w  [~w]~n       ~w", [Title, Mark, Blurb]).

dlc_open(D) :-
    (   game_flag(dlc_started(D))
    ->  true
    ;   dlc_briefing(D),
        set_flag(dlc_started(D)),
        save_game
    ),
    dlc_hub(D).

dlc_briefing(D) :-
    dlc(D, Title, _, _),
    banner(Title),
    (   dlc_intro(D, Segs) -> render(Segs) ; true ),
    pause.

dlc_hub(D) :-
    dlc(D, Title, _, Ps),
    dlc_progress(D, K, N),
    nl, out(title, "  // ~w //   ~w/~w netruns~n", [Title, K, N]),
    findall(E, dlc_hub_entry(D, Ps, E), Es),
    pairs_keys(Es, Labels),
    choose(Labels, false, C),
    nth1(C, Es, _-Action),
    (   Action == back
    ->  true
    ;   dlc_action(Action, D),
        dlc_hub(D)
    ).

%   (once/1, not !: a cut here would also prune the menu entries below.)
dlc_hub_entry(_, Ps, L-play(P)) :-
    once(( member(P, Ps), \+ solved(P) )),
    puzzle(P, T, _),
    format(string(L), "Next job: ~w", [T]).
dlc_hub_entry(_, Ps, "Replay a finished netrun (practice)"-replay) :-
    once(( member(P, Ps), solved(P) )).
dlc_hub_entry(_, _, "Read the briefing again"-briefing).
dlc_hub_entry(_, _, "<- Back"-back).

dlc_action(play(P), D) :-
    netrun(P, false, Result),
    (   Result == solved
    ->  dlc_check_done(D)
    ;   true
    ).
dlc_action(replay, D) :-
    dlc(D, _, _, Ps),
    findall(P-T, ( member(P, Ps), solved(P), puzzle(P, T, _) ), PTs),
    pairs_values(PTs, Titles),
    append(Titles, ["<- Back"], Labels),
    length(Labels, Back),
    choose(Labels, false, C),
    (   C == Back
    ->  true
    ;   nth1(C, PTs, P-_),
        netrun(P, true, _)
    ).
dlc_action(briefing, D) :- dlc_briefing(D).

dlc_check_done(D) :-
    dlc_progress(D, K, N),
    (   K == N, \+ game_flag(dlc_done(D))
    ->  dlc(D, Title, _, _),
        format(string(T), "~w -- COMPLETE", [Title]),
        banner(T),
        (   dlc_outro(D, Segs) -> render(Segs) ; true ),
        set_flag(dlc_done(D)),
        save_game,
        pause
    ;   true
    ).
