/*  menu.pl -- Title screen, main menu, codex browser, training archive.  */

:- multifile codex/3.

% ---- codex ------------------------------------------------------------------

unlock_codex(Id) :-
    (   codex_unlocked(Id)
    ->  true
    ;   assertz(codex_unlocked(Id)),
        (   codex(Id, Title, _), setting(scripted, false)
        ->  out(hint, "  [CODEX UNLOCKED: ~w]~n", [Title])
        ;   true
        )
    ).

%   Unlocked entries, in the order they are written in content/codex.pl
unlocked_entries(Ids) :-
    findall(Id, ( codex(Id, _, _), codex_unlocked(Id) ), Ids).

show_codex_entry(Id) :-
    codex(Id, Title, Lines),
    banner(Title),
    forall(member(L, Lines), ( para(narration, L) )),
    nl.

codex_menu :-
    unlocked_entries(Ids),
    (   Ids == []
    ->  out(dim, "  The codex is empty. Pages unlock as you learn.~n", [])
    ;   findall(T, ( member(Id, Ids), codex(Id, T, _) ), Titles),
        append(Titles, ["<- Back"], Labels),
        length(Labels, Back),
        choose(Labels, false, C),
        (   C == Back
        ->  true
        ;   nth1(C, Ids, Id),
            show_codex_entry(Id),
            pause,
            codex_menu
        )
    ).

codex_list_inline :-
    unlocked_entries(Ids),
    out(title, "CODEX~n", []),
    forall(nth1(I, Ids, Id),
           ( codex(Id, T, _), out(code, "  ~w. ", [I]), format("~w~n", [T]) )),
    out(dim, "Read one with  codex(Number).   e.g.  codex(1).~n", []).

codex_show_number(N) :-
    unlocked_entries(Ids),
    (   integer(N), nth1(N, Ids, Id)
    ->  show_codex_entry(Id)
    ;   out(error, "No codex page ~w. Type  codex.  for the list.~n", [N])
    ).

% ---- title screen -----------------------------------------------------------

title_art([
"   _   _  ___  _     _     _____ ____  ___ _____ _   _ ",
"  | | | |/ _ \\| |   | |   | ____|  _ \\|_ _|_   _| | | |",
"  | |_| | | | | |   | |   |  _| | |_) || |  | | | |_| |",
"  |  _  | |_| | |___| |___| |___|  _ < | |  | | |  _  |",
"  |_| |_|\\___/|_____|_____|_____|_| \\_\\___| |_| |_| |_|",
"",
"     ::  a valve-punk RPG you play by writing Prolog  ::",
"        tape  .  vacuum tubes  .  punch cards  .  LOGOS"
]).

title_screen :-
    nl,
    title_art(Lines),
    forall(member(L, Lines), out(title, "~w~n", [L])),
    nl.

% ---- main menu ----------------------------------------------------------------

main_menu :-
    safe_load_game,
    repeat,
        title_screen,
        menu_entries(Entries),
        pairs_keys(Entries, Labels),
        choose(Labels, false, C),
        nth1(C, Entries, _-Action),
        menu_action(Action),
        Action == quit,
    !,
    out(dim, "~n  Line disconnected. See you on the Exchange.~n~n", []).

menu_entries(Es) :-
    (   current_scene(_)
    ->  progress_label(P),
        format(string(Cont), "Continue  (~w)", [P]),
        Es0 = [Cont-continue, "New game"-new]
    ;   Es0 = ["New game"-new]
    ),
    dlc_totals(DK, DN),
    format(string(Side), "Side jobs (DLC) -- types, resolution trees, grammars  [~w/~w]", [DK, DN]),
    append(Es0, [ Side-dlc,
                  "Codex -- your Prolog notes"-codex,
                  "Training archive -- replay solved netruns"-archive,
                  "Settings"-settings,
                  "Quit"-quit ], Es).

menu_action(quit).
menu_action(continue) :- run_game.
menu_action(new) :-
    (   current_scene(_)
    ->  out(error, "  This erases your current save. Sure? (y/n) ", []),
        ask_line("", A),
        ( A == "y" -> start_new_game ; true )
    ;   start_new_game
    ).
menu_action(dlc) :- dlc_menu.
menu_action(codex) :- codex_menu.
menu_action(archive) :- training_archive.
menu_action(settings) :- settings_menu.

%   A new main game keeps your side-job (DLC) progress.
start_new_game :-
    findall(F, dlc_state_fact(F), Keep),
    reset_state,
    forall(member(F, Keep), assertz(F)),
    set_scene(s_boot),
    run_game.

training_archive :-
    findall(P-T, ( puzzle(P, T, _), solved(P) ), PTs),
    (   PTs == []
    ->  out(dim, "  Nothing here yet. Solve a netrun first.~n", [])
    ;   pairs_values(PTs, Titles),
        append(Titles, ["<- Back"], Labels),
        length(Labels, Back),
        choose(Labels, false, C),
        (   C == Back
        ->  true
        ;   nth1(C, PTs, P-_),
            netrun(P, true, _),
            training_archive
        )
    ).

settings_menu :-
    setting(delay, D),
    out(narration, "  Text speed (current delay per line: ~w s)~n", [D]),
    choose(["Instant", "Fast", "Cinematic"], false, C),
    nth1(C, [0, 0.012, 0.05], V),
    set_setting(delay, V).
