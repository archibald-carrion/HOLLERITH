/*  story.pl -- The narrative engine.

    The story is DATA: a set of scene/3 facts in the content/ folder.

        scene(Id, Segments, Options).

    Segments are things to show:
        "plain narration"
        say(Speaker, "dialogue")
        sys("terminal / machine text")
        title("BIG HEADER")
        if(Condition, Segment)            if(Condition, Then, Else)
        effect(Effect)                    pause

    Options are what the player can pick:
        opt(Label, Next)
        opt(Label, Condition, Effects, Next)

    Next is one of:
        SceneId                          go there
        check(Stat, DV, OnSuccess, OnFail)   roll dice
        netrun(PuzzleId, OnSuccess)      open the Prolog terminal
        create_character(Next)           character creation
        end_act(N, NextScene)            end-of-act screen
        menu                             back to the main menu

    The engine just interprets these facts. Adding story never needs new
    engine code -- a very Prolog way of building things.
*/

:- multifile scene/3, speaker/2, role_info/4.
:- discontiguous scene/3.

% ---- rendering ------------------------------------------------------

render([]).
render([S|Ss]) :- seg(S), render(Ss).

seg(S) :- string(S), !, para(narration, S), nl.
seg(say(Who, T)) :- !,
    ( speaker(Who, Name) -> true ; Name = Who ),
    interpolate(Name, N),
    out(speaker, "  ~w~n", [N]),
    para(narration, T, "    "), nl.
seg(sys(T)) :- !, para(system, T, "    "), nl.
seg(title(T)) :- !, banner(T).
seg(if(C, A)) :- !, ( cond(C) -> seg(A) ; true ).
seg(if(C, A, B)) :- !, ( cond(C) -> seg(A) ; seg(B) ).
seg(effect(E)) :- !, apply_effect(E).
seg(pause) :- !, pause.
seg(segs(L)) :- !, render(L).
seg(X) :- out(error, "[engine: unknown segment ~q]~n", [X]).

% ---- conditions -----------------------------------------------------

cond(true).
cond(flag(F))     :- game_flag(F).
cond(not(C))      :- \+ cond(C).
cond(role(R))     :- player(role, R).
cond(money(N))    :- money(M), M >= N.
cond(solved(P))   :- solved(P).
cond(all(Cs))     :- forall(member(C, Cs), cond(C)).
cond(any(Cs))     :- member(C, Cs), cond(C), !.

% ---- effects --------------------------------------------------------

apply_effects(Es) :- forall(member(E, Es), apply_effect(E)).

apply_effect(set(F))      :- set_flag(F).
apply_effect(unset(F))    :- clear_flag(F).
apply_effect(money(D))    :-
    add_money(D),
    money(M),
    (   D >= 0
    ->  out(success, "  [+~w chits -- you now have ~w]~n", [D, M])
    ;   Abs is -D,
        out(error, "  [-~w chits -- you now have ~w]~n", [Abs, M])
    ).
apply_effect(stat(S, D))  :-
    ( retract(stat(S, V0)) -> true ; V0 = 5 ),
    V is V0 + D, assertz(stat(S, V)),
    stat_label(S, L),
    out(success, "  [~w is now ~w]~n", [L, V]).
apply_effect(if(C, E))    :- ( cond(C) -> apply_effect(E) ; true ).
apply_effect(if(C, E1, E2)) :- ( cond(C) -> apply_effect(E1) ; apply_effect(E2) ).

% ---- options --------------------------------------------------------

normalize_opt(opt(L, N), opt(L, true, [], N)) :- !.
normalize_opt(O, O).

opt_available(opt(_, C, _, _)) :- cond(C).

opt_label(opt(L, _, _, check(St, DV, _, _)), Label) :- !,
    stat_label(St, SL),
    format(string(Label), "~w  [~w ~w]", [L, SL, DV]).
opt_label(opt(L, _, _, netrun(_, _)), Label) :- !,
    format(string(Label), "~w  [NETRUN]", [L]).
opt_label(opt(L, _, _, _), L).

% ---- main story loop ------------------------------------------------

%!  run_game
%   Play scenes until the player goes back to the main menu.
run_game :-
    repeat,
        current_scene(S),
        play_scene(S, Next),
        (   Next == to_menu
        ->  !
        ;   set_scene(Next),
            fail
        ).

play_scene(Id, Next) :-
    save_game,
    (   scene(Id, Segs, Opts0)
    ->  true
    ;   throw(error(missing_scene(Id), _))
    ),
    nl,
    render(Segs),
    maplist(normalize_opt, Opts0, Opts),
    include(opt_available, Opts, Avail),
    maplist(opt_label, Avail, Labels),
    pick_option(Id, Avail, Labels, Next).

pick_option(Id, Avail, Labels, Next) :-
    choose(Labels, true, C),
    (   C == menu
    ->  pause_menu(Action),
        (   Action == quit
        ->  Next = to_menu
        ;   pick_option(Id, Avail, Labels, Next)
        )
    ;   nth1(C, Avail, opt(_, _, Effects, N0)),
        apply_effects(Effects),
        resolve(Id, N0, Next)
    ).

resolve(_, menu, to_menu) :- !.
resolve(_, S, S) :- atom(S), !.
resolve(_, check(St, DV, Ok, Fail), Next) :- !,
    skill_check(St, DV, Success),
    ( Success == true -> Next = Ok ; Next = Fail ),
    pause.
resolve(Id, netrun(P, OnSuccess), Next) :- !,
    netrun(P, Result),
    ( Result == solved -> Next = OnSuccess ; Next = Id ).
resolve(_, create_character(Next), Next) :- !,
    create_character.
resolve(_, end_act(N, After), to_menu) :- !,
    end_act_screen(N),
    set_flag(act_done(N)),
    set_scene(After),
    save_game.

end_act_screen(N) :-
    format(string(T), "END OF ACT ~w", [N]),
    banner(T),
    findall(P, solved(P), Ps), length(Ps, K),
    ( money(M) -> true ; M = 0 ),
    out(narration, "  Netruns cracked: ~w     Chits: ~w~n", [K, M]),
    out(dim, "  Your progress is saved. Your code lives in solutions/.~n~n", []),
    pause.

% ---- character ------------------------------------------------------

create_character :-
    banner("IDENTITY"),
    para(narration, "Every runner in Hollerith goes by a handle. Your real name is something you keep on a punch card in a shoebox, with your birth certificate and your hopes."),
    nl,
    ask_handle(H),
    retractall(player(handle, _)),
    assertz(player(handle, H)),
    nl,
    para(narration, "And what are you, {name}? What do you do when it all goes sideways?"),
    findall(R-L, role_info(R, L, _, _), RLs),
    pairs_values(RLs, Labels),
    choose(Labels, false, I),
    nth1(I, RLs, Role-_),
    role_info(Role, _, Desc, Stats),
    retractall(player(role, _)), assertz(player(role, Role)),
    retractall(stat(_, _)),
    forall(member(S=V, Stats), assertz(stat(S, V))),
    retractall(money(_)), assertz(money(120)),
    nl, para(narration, Desc), nl,
    character_sheet,
    pause.

ask_handle(H) :-
    repeat,
        ask_line("  Your handle: ", H),
        string_length(H, L),
        (   L >= 1, L =< 20
        ->  true
        ;   out(error, "  1 to 20 characters, please.~n", []), fail
        ),
    !.

character_sheet :-
    \+ player(handle, _), !,
    out(dim, "  No identity on file yet. You'll get one when you plug in.~n", []).
character_sheet :-
    player(handle, H),
    ( player(role, R) -> true ; R = unassigned ),
    ( money(M) -> true ; M = 0 ),
    hr,
    out(title, "  ~w", [H]), out(dim, "   (~w)~n", [R]),
    forall(( member(S, [int, ref, tech, cool, body]), stat(S, V) ),
           ( stat_label(S, L), out(narration, "    ~w~t~18|~w~n", [L, V]) )),
    out(narration, "    CHITS~t~18|~w~n", [M]),
    findall(P, solved(P), Ps), length(Ps, K),
    out(narration, "    ICE BROKEN~t~18|~w~n", [K]),
    hr.

% ---- in-game pause menu --------------------------------------------

pause_menu(Action) :-
    nl, out(title, "  // MENU //~n", []),
    progress(Pct, Solved, Total, Act),
    (   Act == done
    ->  out(dim, "  Progress: 100%  .  ~w/~w netruns  .  game complete~n", [Solved, Total])
    ;   out(dim, "  Progress: ~w%  .  ~w/~w netruns  .  Act ~w~n", [Pct, Solved, Total, Act])
    ),
    choose(["Back to the story", "Character sheet", "Codex (Prolog notes)",
            "Save and quit to main menu"], false, C),
    (   C == 1 -> Action = resume
    ;   C == 2 -> menu_view(character_sheet), pause, pause_menu(Action)
    ;   C == 3 -> menu_view(codex_menu), pause_menu(Action)
    ;   save_game, Action = quit
    ).

%   Run a menu screen. If it fails, report that instead of failing back
%   into run_game, which would replay the whole scene.
menu_view(Goal) :-
    (   call(Goal)
    ->  true
    ;   out(error, "  [engine: ~w failed]~n", [Goal])
    ).
