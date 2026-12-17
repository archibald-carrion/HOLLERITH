/*  run_tests.pl -- Automated checks for the game.

    Run:   swipl tests/run_tests.pl

    These are written with plunit, SWI-Prolog's unit-testing library.
    Worth reading once you're comfortable with rules: tests are just
    Prolog goals that must succeed.
*/

:- ensure_loaded('../load').
:- use_module(library(plunit)).

:- initialization(run, main).

run :-
    set_setting(scripted, true),
    ( run_tests -> halt(0) ; halt(1) ).

% Feed a list of input strings to the terminal, as if typed.
play_inputs(P, Inputs) :-
    nr_start(P, true),
    forall(member(S, Inputs), feed(S)).

feed(S) :-
    open_string(S, In),
    read_term(In, T, [variable_names(Vs), singletons(Ss)]),
    close(In),
    nr_handle(T, Vs, Ss, _).

solves(P) :-
    walkthrough(P, Inputs),
    with_output_to(string(_), play_inputs(P, Inputs)),
    nr_get(done, true).

:- begin_tests(netruns).

test(every_puzzle_has_a_walkthrough, [forall(puzzle(P, _, _))]) :-
    walkthrough(P, _).

test(walkthrough_solves_puzzle, [forall(walkthrough(P, _))]) :-
    solves(P).

test(every_step_has_hints, [forall(step(P, N, _, _))]) :-
    hints(P, N, Hs), Hs \== [].

test(steps_are_numbered_1_to_n, [forall(puzzle(P, _, _))]) :-
    findall(N, step(P, N, _, _), Ns),
    length(Ns, K), numlist(1, K, Ns).

test(codex_entries_exist, [forall((puzzle_codex(_, Cs), member(C, Cs)))]) :-
    codex(C, _, _).

% Wrong code must NOT pass: a left-recursive route loops, and is caught.
test(left_recursion_is_caught) :-
    with_output_to(string(_),
        play_inputs(p1_8, ["link(relay1, X).", "code.",
                           "route(A, B) :- route(A, C), link(C, B).",
                           "route(A, B) :- link(A, B)."])),
    nr_get(done, false),
    nr_get(step, 2).

% A query typed in query mode doesn't add a fact.
test(query_mode_does_not_add_facts) :-
    with_output_to(string(_),
        play_inputs(p1_5, ["clearance(ghost, level3)."])),
    nr_get(step, 1),
    \+ nr_code(_).

% Player code can't reach the game's own predicates.
test(sandbox_hides_game_state) :-
    with_output_to(string(_), play_inputs(p1_1, [])),
    deck_module_name(M),
    catch(M:scene(_, _, _), error(existence_error(_, _), _), true).


% ---- typical beginner mistakes must NOT pass -------------------------------

% stuck_at(P, Inputs, Step): after Inputs, the puzzle is still at Step.
stuck_at(P, Inputs, Step) :-
    with_output_to(string(_), play_inputs(P, Inputs)),
    nr_get(step, Step),
    nr_get(done, false).

test(last_without_base_case_rejected) :-
    stuck_at(p3_1, ["code.", "last_of([_|T], X) :- last_of(T, X)."], 1).

test(builtin_redefinition_reported_not_added) :-
    with_output_to(string(_), play_inputs(p1_5, ["code.", "atom(x)."])),
    \+ nr_code(_).

test(scrub_without_neq_rejected) :-
    stuck_at(p3_2, ["code.", "scrub(_, [], []).", "scrub(X, [X|T], R) :- scrub(X, T, R).",
                    "scrub(X, [H|T], [H|R]) :- scrub(X, T, R)."], 1).

test(cut_trap_rejected) :-
    stuck_at(p3_5, ["code.",
                    "threat(S, critical) :- S >= 80, !.", "threat(S, high) :- S >= 50, !.",
                    "threat(S, low) :- S >= 20, !.", "threat(_, none)."], 2).

test(full_tree_search_rejected) :-
    stuck_at(p4_2, ["code.", "lookup(X, node(X, _, _)).",
                    "lookup(X, node(_, L, _)) :- lookup(X, L).",
                    "lookup(X, node(_, _, R)) :- lookup(X, R)."], 1).

test(slow_reverse_rejected) :-
    stuck_at(p2_8, ["code.", "rewind([], []).",
                    "rewind([H|T], R) :- rewind(T, RT), splice(RT, [H], R).",
                    "fast_rewind(L, R) :- rewind(L, R)."], 2).

test(unguarded_sum_to_does_not_hang) :-
    stuck_at(p2_3, ["code.", "sum_to(0, 0).",
                    "sum_to(N, S) :- N1 is N - 1, sum_to(N1, S1), S is S1 + N."], 1).

test(visited_list_needed) :-
    stuck_at(p4_4, ["naive_route(vault, roof).", "code.",
                    "escape(A, B, [A,B]) :- connected(A, B).",
                    "escape(A, B, [A|P]) :- connected(A, C), escape(C, B, P)."], 2).

test(library_names_are_free) :-
    % a fresh deck lets you define predicates the library also has
    with_output_to(string(_), play_inputs(p2_8, ["?- reverse([a], X).", "code.",
                                                "reverse(_, mine)."])),
    deck_call(reverse(x, R)), R == mine.

% ---- side jobs (DLC) ----------------------------------------------------

test(type_check_after_comparison_rejected) :-
    stuck_at(d1_1, ["tarjeta(Id, V), number(V).", "tarjeta(Id, V), integer(V).",
                    "answer(atom).", "code.",
                    "cuenta_valida(Id) :- tarjeta(Id, V), V >= 0, integer(V)."], 4).

test(error_clause_without_guard_rejected) :-
    stuck_at(d1_2, ["format(\"x~w~n\", [y]).", "code.",
                    "revisa(V) :- number(V).",
                    "revisa(V) :- format(\"ERROR: ~w~n\", [V]), fail."], 2).

test(silent_failure_is_not_an_error_message) :-
    stuck_at(d1_2, ["format(\"x~w~n\", [y]).", "code.",
                    "revisa(V) :- number(V)."], 2).

test(swapped_left_recursion_rejected) :-
    stuck_at(d2_2, ["answer(1).", "answer(yes).", "answer(no).", "code.",
                    "camino3(X, Y) :- conn(X, Y).",
                    "camino3(X, Y) :- camino3(X, Z), conn(Z, Y)."], 4).

test(grammar_rules_are_translated) :-
    with_output_to(string(_),
        play_inputs(d3_1, ["code.", "verbo --> [abre]."])),
    deck_call(verbo([abre, x], R)), R == [x].

test(printing_tests_capture_output) :-
    with_output_to(string(Out),
        play_inputs(d1_2, ["format(\"x~w~n\", [y]).", "code.",
                           "revisa(V) :- number(V).",
                           "revisa(V) :- \\+ number(V), format(\"SECRET~n\"), fail.",
                           "test."])),
    \+ sub_string(Out, _, _, _, "\nSECRET\n").   % the printed line, not the echoed clause

% sld_answers(Puzzle, Query, Depth, Stats)
sld_stats(P, QS, D, Stats) :-
    nr_start(P, true),
    term_string(G, QS, [variable_names(Vs)]),
    with_output_to(string(_), sld_run(G, Vs, D)),
    findall(K=V, sld_stat(K, V), Stats).

test(sld_cut_tree) :-
    sld_stats(d2_3, "s(3, F)", 40, St),
    memberchk(answers=["F = 15"], St), memberchk(pruned=1, St), memberchk(stuck=false, St).

test(sld_cut_prunes_second_clause_for_free_x) :-
    sld_stats(d2_3, "s(X, F)", 40, St),
    memberchk(answers=["X = 0, F = 1"], St), memberchk(error=false, St).

test(sld_no_cut_loops) :-
    sld_stats(d2_3, "s_sin_corte(3, F)", 25, St),
    memberchk(answers=["F = 15"], St), memberchk(stuck=true, St).

test(sld_instantiation_error_shown) :-
    sld_stats(d2_3, "s_sin_corte(X, F)", 40, St),
    memberchk(error=true, St).

test(sld_left_recursion_hides_answer) :-
    sld_stats(d2_2, "camino2(a, c)", 6, St),
    memberchk(successes=0, St), memberchk(unreachable=1, St), memberchk(stuck=true, St).

test(sldnf_floundering) :-
    sld_stats(d2_4, "p(X)", 40, St),
    memberchk(answers=["X = j", "X = s"], St), memberchk(failures=1, St).

test(sldnf_ground) :-
    sld_stats(d2_4, "p(j)", 40, St),
    memberchk(successes=2, St).

test(sld_does_not_bind_query) :-
    nr_start(d2_1, true),
    term_string(G, "abuelo(juan, Z)", [variable_names(Vs)]),
    with_output_to(string(_), sld_run(G, Vs, 40)),
    G = abuelo(_, Z), var(Z).

:- end_tests(netruns).

:- begin_tests(dlc).

test(dlc_puzzles_exist, [forall((dlc(_, _, _, Ps), member(P, Ps)))]) :-
    puzzle(P, _, _).

test(dlc_not_in_story, [forall((scene(_, _, Os), member(O, Os),
                                normalize_opt(O, opt(_, _, _, netrun(P, _)))))]) :-
    \+ dlc_puzzle(P).

% (plunit runs tests in their own module: game state lives in user.)
test(progress_ignores_dlc, [setup(reset_state), cleanup(reset_state)]) :-
    assertz(user:solved(p1_1)),
    progress(Pct0, S0, T0, _),
    S0 == 1,
    forall(dlc_puzzle(P), assertz(user:solved(P))),
    progress(Pct1, S1, T1, _),
    Pct0 == Pct1, S0 == S1, T0 == T1, T0 == 27.

test(new_game_keeps_dlc_facts, [setup(reset_state), cleanup(reset_state)]) :-
    assertz(user:solved(d1_1)), assertz(user:solved(p1_1)),
    assertz(user:game_flag(dlc_started(census))), assertz(user:game_flag(alarm)),
    findall(F, dlc_state_fact(F), Keep),
    memberchk(solved(d1_1), Keep), memberchk(game_flag(dlc_started(census)), Keep),
    \+ memberchk(solved(p1_1), Keep), \+ memberchk(game_flag(alarm), Keep).

test(hub_always_has_back_and_briefing, [setup(reset_state), cleanup(reset_state)]) :-
    once(dlc(D, _, _, Ps)),
    findall(A, dlc_hub_entry(D, Ps, _-A), As0),
    As0 = [play(_), briefing, back],
    assertz(user:solved(d1_1)),
    findall(A, dlc_hub_entry(census, [d1_1, d1_2], _-A), As1),
    As1 = [play(d1_2), replay, briefing, back].

:- end_tests(dlc).

:- begin_tests(story).

next_target(S, T) :-
    scene(S, _, Opts),
    member(O, Opts),
    normalize_opt(O, opt(_, _, _, N)),
    target(N, T).

target(S, S) :- atom(S), S \== menu.
target(check(_, _, A, B), T) :- member(T, [A, B]).
target(netrun(_, S), S).
target(create_character(S), S).
target(end_act(_, S), S).

test(all_targets_exist, [forall(next_target(S, T))]) :-
    (   scene(T, _, _)
    ->  true
    ;   format(user_error, "scene ~w points to missing ~w~n", [S, T]), fail
    ).

test(all_netruns_exist, [forall((scene(_, _, Os), member(O, Os),
                                 normalize_opt(O, opt(_, _, _, netrun(P, _)))))]) :-
    puzzle(P, _, _).

test(every_scene_reachable_from_boot) :-
    findall(S, scene(S, _, _), All),
    reachable([s_boot], [], Seen),
    subtract(All, Seen, Unreached),
    assertion(Unreached == []).

reachable([], Seen, Seen).
reachable([S|Ss], Seen, Out) :-
    (   memberchk(S, Seen)
    ->  reachable(Ss, Seen, Out)
    ;   findall(T, next_target(S, T), Ts),
        append(Ss, Ts, Queue),
        reachable(Queue, [S|Seen], Out)
    ).

:- end_tests(story).
