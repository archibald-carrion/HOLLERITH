/*  play_bot.pl -- Plays the whole story many times with random choices.

    Run:  swipl tests/play_bot.pl [N]

    Netruns are solved with each puzzle's walkthrough. Checks that every
    run reaches the end without engine errors, and reports which scenes
    and endings were seen.
*/

:- ensure_loaded('../load').
:- initialization(bot_main, main).

:- dynamic seen/1.

install_bot :-
    set_setting(scripted, true),
    abolish(choose/3),
    assertz((choose(Labels, _, C) :- length(Labels, N), random_between(1, N, C))),
    abolish(ask_line/2),
    assertz((ask_line(_, "Tester"))),
    abolish(set_scene/1),
    assertz((set_scene(S) :- retractall(current_scene(_)), assertz(current_scene(S)), assertz(seen(S)))),
    abolish(netrun/2),
    assertz((netrun(P, solved) :-
                walkthrough(P, Inputs),
                nr_start(P, false),
                forall(member(S, Inputs), feed(S)),
                ( nr_get(done, true) -> true ; throw(puzzle_not_solved(P)) ))).

feed(S) :-
    open_string(S, In),
    read_term(In, T, [variable_names(Vs), singletons(Ss)]),
    close(In),
    nr_handle(T, Vs, Ss, _).

play_once(Out) :-
    reset_state,
    set_scene(s_boot),
    with_output_to(string(Out), play_to_end).

play_to_end :-
    repeat,
        run_game,
        current_scene(S), assertz(seen(S)),
        S == s_game_complete, game_flag(act_done(4)),
    !.

bot_main :-
    current_prolog_flag(argv, Argv),
    ( Argv = [A|_], atom_number(A, N) -> true ; N = 40 ),
    install_bot,
    numlist(1, N, Is),
    foldl(one_run, Is, [], Endings),
    msort(Endings, Sorted), clumped(Sorted, Counts),
    format("~w playthroughs completed. Endings: ~w~n", [N, Counts]),
    findall(S, scene(S, _, _), All),
    findall(S, (member(S, All), \+ visited(S)), Missed),
    length(All, NA), length(Missed, NM),
    format("Scenes visited: ~w/~w. Never visited: ~w~n", [NA-NM, NA, Missed]).

visited(S) :- seen(S), !.

one_run(_, Acc, [E|Acc]) :-
    catch(play_once(Out), Err, (format("RUN FAILED: ~q~n", [Err]), halt(1))),
    (   sub_string(Out, _, _, _, "[engine:")
    ->  format("ENGINE WARNING in output~n"), halt(1)
    ;   true
    ),
    record_scenes,
    ( game_flag(ending_free) -> E = free
    ; game_flag(ending_rest) -> E = rest
    ; game_flag(ending_broadcast) -> E = broadcast
    ; E = none ).

record_scenes.

:- multifile user:message_hook/3.
