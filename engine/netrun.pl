/*  netrun.pl -- The LOGOS terminal: where you hack by writing Prolog.

    A puzzle ("netrun") is described by facts in the content/ folder:

        puzzle(Id, Title, IntroSegments).
        world(Id, Clauses).          the target system's database
        hidden(Id).                  database can't be listed with facts.
        schema(Id, Lines).           what predicates exist (for hidden worlds)
        step(Id, N, Segments, Check).
        step_done(Id, N, Segments).  optional text after a step
        hints(Id, N, ListOfHints).
        puzzle_codex(Id, Entries).   codex pages unlocked by this puzzle
        puzzle_outro(Id, Segments).

    Checks (what completes an objective):
        asked(Q)            you ran a query that is a variant of Q
        answers(L)          you ran a query whose variable takes exactly
                            the values in L (any order)
        answers(L, uses(N/A)) ...and the query uses predicate/operator N/A
        answer(V)           you typed  answer(V).
        answer_num(V)       you typed  answer(N)  with N =:= V
        solved_query(N/A)   you ran a query using N/A that succeeded
        answer_set(L)       you typed  answer(List) with the same elements
        command(C)          you typed the terminal command C
        drew_tree(Q)        you drew the SLD tree of a variant of Q with sld(Q)
        tests(Ts)           your program passes every test in Ts
        ack                 you typed  next.
*/

:- multifile puzzle/3, world/2, hidden/1, schema/2, step/4, step_done/3,
             hints/3, puzzle_codex/2, puzzle_outro/2, walkthrough/2.
:- dynamic   hidden/1, schema/2, step_done/3, puzzle_outro/2.

:- dynamic nr/2.        % nr(Key, Value) -- terminal session state
:- dynamic nr_code/1.   % nr_code(Text)  -- your clauses, in order
:- dynamic nr_log/1.    % nr_log(Text)   -- queries that cracked objectives

nr_get(K, V) :- nr(K, V0), !, V = V0.
nr_set(K, V) :- retractall(nr(K, _)), assertz(nr(K, V)).

% ---- entering and leaving -------------------------------------------------

netrun(P, Result) :- netrun(P, false, Result).

%!  netrun(+Puzzle, +Practice, -Result)
%   Result is `solved` or `quit`.
netrun(P, Practice, Result) :-
    nr_start(P, Practice),
    nr_intro(P),
    nr_show_step,
    nr_loop(Result),
    nr_finish(P).

nr_start(P, Practice) :-
    retractall(nr(_, _)), retractall(nr_code(_)), retractall(nr_log(_)),
    nr_set(puzzle, P), nr_set(step, 1), nr_set(mode, query),
    nr_set(hints, 0), nr_set(practice, Practice), nr_set(done, false),
    (   Practice == false, saved_code(P, Texts)
    ->  forall(member(T, Texts), assertz(nr_code(T)))
    ;   true
    ),
    deck_rebuild,
    ensure_deck_file(P),
    (   puzzle_codex(P, Cs)
    ->  forall(member(C, Cs), unlock_codex(C))
    ;   true
    ).

nr_intro(P) :-
    puzzle(P, Title, Segs),
    banner(Title),
    render(Segs),
    out(dim, "  Commands: help.  task.  facts.  hint.  codex.  quit.~n", []).

nr_finish(P) :-
    (   nr_get(practice, false)
    ->  findall(T, nr_code(T), Ts),
        retractall(saved_code(P, _)),
        assertz(saved_code(P, Ts)),
        save_game
    ;   true
    ).

deck_rebuild :-
    nr_get(puzzle, P),
    findall(T, nr_code(T), Ts),
    deck_load(P, Ts).

% ---- the read / handle loop ----------------------------------------------

nr_loop(Result) :-
    repeat,
        nr_turn(Out),
        (   Out == quit
        ->  Result = quit
        ;   nr_get(done, true)
        ->  Result = solved
        ;   fail
        ),
    !.

nr_turn(Out) :-
    nr_read(T, Vs, Ss),
    (   T == end_of_file
    ->  throw(game_eof)
    ;   T == '$syntax_error'
    ->  Out = continue
    ;   catch(nr_handle(T, Vs, Ss, Out), E, (explain_error(E), Out = continue))
    ->  true
    ;   Out = continue
    ).

mode_prompt(query, '\e[1;32m?- \e[0m').
mode_prompt(code,  '\e[1;35mcode|: \e[0m').

nr_read(T, Vs, Ss) :-
    nr_get(mode, M),
    mode_prompt(M, P),
    nl,
    (   stream_property(user_input, tty(true))
    ->  prompt1(P)
    ;   format("~w", [P])
    ),
    prompt(Old, '|    '),
    catch(read_term(user_input, T0, [variable_names(Vs0), singletons(Ss0)]),
          E, true),
    prompt(_, Old),
    (   var(E)
    ->  T = T0, Vs = Vs0, Ss = Ss0,
        ( T0 == end_of_file -> true ; skip_line_rest )
    ;   explain_syntax_error(E),
        T = '$syntax_error', Vs = [], Ss = [],
        skip_line_rest
    ).

skip_line_rest :-
    read_line_to_string(user_input, _).

%!  nr_handle(+Term, +VarNames, +Singletons, -Out)
nr_handle(T, _, _, continue) :- var(T), !,
    out(error, "That's just a variable on its own. Ask about something, like  online(X).~n", []).
nr_handle(?-(G), Vs, _, continue) :- !,
    nr_query(G, Vs).
nr_handle(:-(_), _, _, continue) :- !,
    out(hint, "Directives (:- ...) aren't needed in this terminal.~n", []).
nr_handle(sld(G), Vs, _, continue) :- !,
    sld_default_depth(D),
    nr_sld(G, Vs, D).
nr_handle(sld(G, D), Vs, _, continue) :- integer(D), D > 0, !,
    nr_sld(G, Vs, D).
nr_handle(T, _, _, Out) :- nr_command(T), !,
    nr_command(T, Out).
nr_handle(T, Vs, Ss, continue) :- nr_get(mode, code), !,
    nr_add_clause(T, Vs, Ss).
nr_handle((_ :- _), _, _, continue) :- !,
    out(error, "That's a RULE, but you're in QUERY mode.~n", []),
    out(hint, "  Type  code.  to switch to code mode, then enter it again.~n", []).
nr_handle((_ --> _), _, _, continue) :- !,
    out(error, "That's a GRAMMAR RULE (-->), but you're in QUERY mode.~n", []),
    out(hint, "  Type  code.  to switch to code mode, then enter it again.~n", []).
nr_handle(T, Vs, _, continue) :-
    nr_query(T, Vs).

% ---- queries -----------------------------------------------------------

nr_query(G, Vs) :-
    (   unsafe(G, Bad)
    ->  out(error, "The deck refuses to run ~q from here.~n", [Bad])
    ;   deck_solve(G, Vs, Sols),
        show_solutions(Sols, Vs),
        nr_query_tip(Sols),
        nr_event(query(G, Vs, Sols))
    ).

nr_query_tip([]) :-
    nr_get(mode, query),
    nr_current_check(tests(_)), !,
    out(hint, "  (You're in QUERY mode: that ASKED a question. To ADD it to your program,~n   type  code.  first.)~n", []).
nr_query_tip(_).

% ---- commands ------------------------------------------------------------

nr_command(help).   nr_command(task).  nr_command(facts). nr_command(list).
nr_command(undo).   nr_command(clear). nr_command(code).  nr_command(done).
nr_command(load).   nr_command(test).  nr_command(hint).  nr_command(codex).
nr_command(codex(_)). nr_command(next). nr_command(quit). nr_command(exit).
nr_command(halt).   nr_command(answer(_)).

nr_command(quit, quit) :- !,
    out(dim, "Jacking out. Your code is kept for when you come back.~n", []).
nr_command(exit, Out) :- !, nr_command(quit, Out).
nr_command(halt, Out) :- !, nr_command(quit, Out).
nr_command(answer(X), continue) :- !,
    (   var(X)
    ->  out(error, "answer(...) needs a value, like  answer(gate_beta).~n", [])
    ;   nr_event(answer(X))
    ).
nr_command(C, continue) :-
    nr_do(C),
    nr_event(command(C)).

nr_do(help) :- nr_help.
nr_do(task) :- nr_show_step.
nr_do(facts) :- nr_get(puzzle, P), show_facts(P).
nr_do(list) :- show_program.
nr_do(undo) :-
    (   findall(T, nr_code(T), Ts), last(Ts, L)
    ->  retract(nr_code(L)), !,
        out(dim, "Removed: ", []), out(code, "~w", [L]),
        deck_rebuild, nr_code_changed
    ;   out(dim, "Your program is already empty.~n", [])
    ).
nr_do(clear) :-
    retractall(nr_code(_)), deck_rebuild,
    out(dim, "Program cleared.~n", []), nr_code_changed.
nr_do(code) :-
    nr_set(mode, code),
    out(system, "CODE MODE. Every clause you type is ADDED to your program.~n", []),
    out(dim, "  Ask questions with  ?- goal.    Go back to query mode with  done.~n", []),
    out(dim, "  (In real SWI-Prolog you'd write clauses in a .pl file -- see the codex.)~n", []).
nr_do(done) :-
    nr_set(mode, query),
    out(system, "QUERY MODE. Everything you type is a question.~n", []).
nr_do(load) :- nr_load_file.
nr_do(test) :-
    (   nr_current_check(tests(Ts))
    ->  deck_run_tests(Ts, Rs), report_tests(Rs)
    ;   out(dim, "This objective has no tests to run.~n", [])
    ).
nr_do(hint) :- nr_hint.
nr_do(codex) :- codex_list_inline.
nr_do(codex(N)) :- codex_show_number(N).
nr_do(next) :-
    (   nr_current_check(ack) -> true
    ;   out(dim, "Finish the current objective first (type task. to see it).~n", [])
    ).

nr_help :-
    out(title, "LOGOS TERMINAL -- COMMANDS~n", []),
    forall(help_line(C, D), ( out(code, "  ~w", [C]), format("~t~22|~w~n", [D]) )),
    nl,
    out(dim, "  Everything else you type is a QUERY (query mode) or a CLAUSE (code mode).~n", []),
    out(dim, "  Every input ends with a period. If nothing happens after Enter, you~n", []),
    out(dim, "  forgot the period: type  .  and press Enter.~n", []).

help_line("task.",        "show the current objective").
help_line("facts.",       "show the system's database").
help_line("hint.",        "get a hint (ask again for more)").
help_line("code.",        "switch to CODE mode (add facts & rules)").
help_line("done.",        "back to QUERY mode").
help_line("list.",        "show your program").
help_line("undo.",        "remove your last clause").
help_line("clear.",       "remove all your clauses").
help_line("load.",        "load your program from decks/<puzzle>.pl").
help_line("test.",        "run the objective's tests on your code").
help_line("answer(X).",   "submit an answer").
help_line("sld(Goal).",   "draw the SLD resolution tree of Goal").
help_line("next.",        "continue (when asked to)").
help_line("codex.",       "list Prolog notes;  codex(N). reads one").
help_line("quit.",        "jack out (progress is kept)").

show_facts(P) :-
    (   hidden(P)
    ->  out(error, "DATABASE ENCRYPTED. You can't list it -- you can only ask it questions.~n", []),
        show_schema(P)
    ;   out(system, "% ---- system database ----~n", []),
        world(P, Cs),
        forall(( member(C, Cs), C \= dynamic(_) ),
               ( show_world_item(C, S),
                 out(code, "~w", [S]) ))
    ).

show_world_item(src(Text), S) :- !, format(string(S), "~w~n", [Text]).
show_world_item(C, S) :- with_output_to(string(S), portray_clause(C)).

show_schema(P) :-
    (   schema(P, Lines)
    ->  out(hint, "Known predicates:~n", []),
        forall(member(L, Lines), out(code, "  ~w~n", [L]))
    ;   true
    ).

show_program :-
    (   nr_code(_)
    ->  out(system, "% ---- your program ----~n", []),
        forall(nr_code(T), out(code, "~w", [T]))
    ;   out(dim, "Your program is empty.~n", [])
    ).

% ---- adding clauses --------------------------------------------------------

nr_add_clause(T, Vs, Ss) :-
    (   add_clause_core(T, Vs, Ss, Text)
    ->  out(success, "added: ", []), out(code, "~w", [Text]),
        warn_singletons(T, Ss),
        nr_code_changed
    ;   true
    ).

add_clause_core(T, Vs, _, Text) :-
    clause_head(T, H),
    check_head(H),
    (   unsafe(T, Bad)
    ->  out(error, "The deck refuses code that uses ~q.~n", [Bad]), fail
    ;   true
    ),
    clause_text(T, Vs, Text),
    catch(check_assertable(T), E, (explain_error(E), fail)),
    assertz(nr_code(Text)),
    deck_rebuild.

%   Try the clause in a throw-away module first, so errors (like trying to
%   redefine a built-in) are reported before it joins your program.
check_assertable(T0) :-
    program_clause(T0, T),
    gensym(deck_check_, M),
    set_module(M:base(system)),
    setup_call_cleanup(true, assertz(M:T), wipe_module(M)).

clause_head((H :- _), H) :- !.
clause_head((H --> _), H) :- !.
clause_head(H, H).

%   The predicate a clause (or grammar rule) defines, as Name/Arity.
clause_pi(C0, N/A) :-
    program_clause(C0, C),
    ( C = (H :- _) -> true ; H = C ),
    functor(H, N, A).

check_head(H) :- var(H), !,
    out(error, "A clause can't start with a variable.~n", []), fail.
check_head(H) :- \+ callable(H), !,
    out(error, "~q can't be a fact. Facts look like  name(arg1, arg2).  with a lowercase name.~n", [H]),
    fail.
check_head(_).

warn_singletons(_, Ss) :-
    include(real_var_name, Ss, Named),
    Named == [], !.
warn_singletons((_ :- _), Ss) :- !,
    include(real_var_name, Ss, Named),
    findall(N, member(N=_, Named), Ns),
    out(hint, "  Warning: ~w appear(s) only once in this rule (a \"singleton\").~n", [Ns]),
    out(hint, "  Usually that's a typo. If you really don't care about the value, use _ instead.~n", []).
warn_singletons(_, Ss) :-
    include(real_var_name, Ss, Named),
    forall(member(N=_, Named),
           ( downcase_atom(N, L),
             out(hint, "  Note: ~w starts with an Uppercase letter, so it's a VARIABLE: this fact~n  says \"for ANY value\". Did you mean the atom ~w ?~n", [N, L]) )).

real_var_name(N=_) :- \+ sub_atom(N, 0, _, _, '_').

% Called after your program changes. Runs the tests quietly.
nr_code_changed :-
    (   nr_current_check(tests(Ts))
    ->  deck_run_tests(Ts, Rs),
        include(test_passed, Rs, Ps),
        length(Ps, P), length(Rs, N),
        (   P == N
        ->  report_tests(Rs),
            nr_advance
        ;   out(dim, "  [tests: ~w/~w passing -- type  test.  for details]~n", [P, N])
        )
    ;   true
    ).

% ---- loading code from a file (the "real Prolog" workflow) --------------

deck_file(P, F) :-
    game_dir(D),
    format(atom(F), "~w/decks/~w.pl", [D, P]).

ensure_deck_file(P) :-
    (   setting(scripted, true)
    ->  true
    ;   deck_file(P, F),
        (   exists_file(F)
        ->  true
        ;   puzzle(P, Title, _),
            file_directory_name(F, Dir), make_directory_path(Dir),
            setup_call_cleanup(
                open(F, write, S, [encoding(utf8)]),
                format(S, "% ~w~n%~n% Write your clauses here, save the file,~n% then type  load.  in the game's terminal.~n~n", [Title]),
                close(S))
        )
    ).

nr_load_file :-
    nr_get(puzzle, P),
    deck_file(P, F),
    (   exists_file(F)
    ->  read_clause_file(F, Items),
        retractall(nr_code(_)),
        deck_rebuild,
        forall(member(c(T, Vs, Ss), Items),
               (   add_clause_core(T, Vs, Ss, _)
               ->  warn_singletons(T, Ss)
               ;   true
               )),
        aggregate_all(count, nr_code(_), K),
        out(success, "Loaded ~w clause(s) from decks/~w.pl~n", [K, P]),
        show_program,
        nr_code_changed
    ;   out(error, "No file decks/~w.pl yet.~n", [P])
    ).

read_clause_file(F, Items) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]),
                       read_items(S, Items),
                       close(S)).

read_items(S, Items) :-
    catch(read_term(S, T, [variable_names(Vs), singletons(Ss)]), E, true),
    (   nonvar(E)
    ->  explain_syntax_error(E),
        read_items(S, Items)
    ;   T == end_of_file
    ->  Items = []
    ;   T = (:- _)
    ->  read_items(S, Items)
    ;   T = (?- _)
    ->  read_items(S, Items)
    ;   Items = [c(T, Vs, Ss)|Rest],
        read_items(S, Rest)
    ).

% ---- objectives --------------------------------------------------------------

nr_current_check(C) :-
    nr_get(done, false),
    nr_get(puzzle, P), nr_get(step, N),
    step(P, N, _, C).

nr_show_step :-
    nr_get(puzzle, P), nr_get(step, N),
    aggregate_all(count, step(P, _, _, _), Total),
    step(P, N, Segs, _), !,
    nl, out(title, "  >> OBJECTIVE ~w/~w~n", [N, Total]),
    render(Segs).

%!  nr_event(+Event)
%   Something happened in the terminal. Does it complete the objective?
nr_event(E) :-
    (   nr_current_check(C)
    ->  (   satisfies(C, E)
        ->  log_event(E),
            nr_advance
        ;   reject(C, E)
        )
    ;   true
    ).

satisfies(asked(Q), query(G, _, _)) :- G =@= Q.
satisfies(answers(L), query(G, Vs, Sols)) :- answers_ok(L, G, Vs, Sols).
satisfies(answers(L, uses(N/A)), query(G, Vs, Sols)) :-
    uses(G, N/A),
    answers_ok(L, G, Vs, Sols).
satisfies(answer(V), answer(X)) :- X == V.
satisfies(answer_set(L), answer(X)) :-
    is_list(X), msort(X, S), msort(L, S).
satisfies(answer_num(V), answer(X)) :- number(X), X =:= V.
satisfies(solved_query(N/A), query(G, _, Sols)) :-
    is_list(Sols), Sols \== [], uses(G, N/A).
satisfies(command(C), command(C)).
satisfies(tests(Ts), command(test)) :-
    deck_run_tests(Ts, Rs), forall(member(R, Rs), test_passed(R)).
satisfies(ack, command(next)).
satisfies(drew_tree(Q), sld(G)) :- G =@= Q.

uses(G, N/A) :-
    sub_term(S, G), compound(S), functor(S, N, A), !.

answers_ok(L, _, Vs, Sols) :-
    is_list(Sols), Sols \== [],
    sort(L, Want),
    visible_names(Vs, Names),
    member(Name, Names),
    findall(V, ( member(S, Sols), memberchk(Name=V, S) ), Vals),
    sort(Vals, Want), !.

reject(answer(_), answer(_)) :- !,
    out(error, "ACCESS DENIED. That's not it.~n", []).
reject(answer_num(_), answer(_)) :- !,
    out(error, "ACCESS DENIED. Wrong number.~n", []).
reject(answer_set(_), answer(_)) :- !,
    out(error, "ACCESS DENIED. That's not the right list.~n", []).
reject(answers(_, uses(N/A)), query(G, Vs, Sols)) :-
    \+ uses(G, N/A),
    answers_ok_any(Vs, Sols), !,
    out(hint, "  (Close -- but this objective wants a query that uses  ~w/~w .)~n", [N, A]).
reject(_, _).

answers_ok_any(_, Sols) :- is_list(Sols), Sols \== [].

log_event(query(G, Vs, _)) :- !,
    format(string(S), "~W", [G, [variable_names(Vs), quoted(true), portray(true), spacing(next_argument)]]),
    assertz(nr_log(S)).
log_event(answer(X)) :- !,
    format(string(S), "answer(~q)", [X]),
    assertz(nr_log(S)).
log_event(_).

nr_advance :-
    nr_get(puzzle, P), nr_get(step, N),
    nl, out(success, "  ** OBJECTIVE COMPLETE **~n", []),
    (   step_done(P, N, Segs)
    ->  nl, render(Segs)
    ;   true
    ),
    N1 is N + 1,
    nr_set(hints, 0),
    (   step(P, N1, _, _)
    ->  nr_set(step, N1),
        nr_show_step
    ;   nr_set(done, true),
        nr_complete(P)
    ).

nr_complete(P) :-
    banner("ICE BROKEN"),
    (   puzzle_outro(P, Segs) -> render(Segs) ; true ),
    (   nr_get(practice, false) -> mark_solved(P) ; true ),
    (   setting(scripted, true)
    ->  true
    ;   write_solution_file(P),
        out(dim, "  Your solution was exported to solutions/~w.pl~n", [P]),
        out(dim, "  Try it in real SWI-Prolog:  swipl solutions/~w.pl~n", [P])
    ),
    pause.

% ---- hints -------------------------------------------------------------------

nr_hint :-
    nr_get(puzzle, P), nr_get(step, N),
    (   hints(P, N, Hs), Hs \== []
    ->  nr_get(hints, K0),
        length(Hs, Max),
        K is min(K0 + 1, Max),
        nr_set(hints, K),
        nth1(K, Hs, H),
        out(hint, "HINT ~w/~w: ", [K, Max]),
        para(hint, H),
        ( K < Max -> out(dim, "  (type hint. again for a bigger hint)~n", []) ; true )
    ;   out(dim, "No hints for this one.~n", [])
    ).

% ---- exporting your solution as a real .pl file --------------------------

write_solution_file(P) :-
    game_dir(D),
    format(atom(Dir), "~w/solutions", [D]),
    make_directory_path(Dir),
    format(atom(F), "~w/~w.pl", [Dir, P]),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       write_solution(S, P),
                       close(S)).

write_solution(S, P) :-
    puzzle(P, Title, _),
    format(S, "% ~w~n", [Title]),
    format(S, "%~n% Open this in SWI-Prolog:   swipl solutions/~w.pl~n", [P]),
    format(S, "% then type the queries at the bottom at the ?- prompt.~n~n", []),
    world(P, Cs),
    findall(PI, ( member(C0, Cs), C0 \= dynamic(_), world_term(C0, C), clause_pi(C, PI) ), PIs0),
    findall(PI, member(dynamic(PI), Cs), PIs1),
    append(PIs0, PIs1, PIs2), sort(PIs2, PIs),
    forall(member(PI, PIs), format(S, ":- dynamic ~q.~n:- discontiguous ~q.~n", [PI, PI])),
    format(S, "~n% ---- the system's database ----~n", []),
    forall(( member(C, Cs), C \= dynamic(_) ),
           ( C = src(Text) -> format(S, "~w~n", [Text]) ; portray_clause(S, C) )),
    format(S, "~n% ---- your code ----~n", []),
    forall(nr_code(T), write(S, T)),
    format(S, "~n% ---- queries that cracked the objectives ----~n", []),
    forall(nr_log(Q), format(S, "% ?- ~w.~n", [Q])).
