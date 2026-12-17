/*  deck.pl -- The sandbox your Prolog code runs in.

    Your clauses and the target system's facts live in a separate module
    called `deck`. It only sees SWI-Prolog's built-ins, not the game's
    own predicates, so you can't accidentally (or deliberately!) query
    the story database for spoilers.

    Every query and test runs under an INFERENCE LIMIT: if your code
    loops forever, the deck pulls the plug instead of freezing the game.
*/

:- multifile world/2.
:- use_module(library(time)).

inference_limit(1000000).

% ---- building the deck ------------------------------------------------

%   Every time the deck is rebuilt we create a brand-new module
%   (deck_1, deck_2, ...). That way library predicates that were pulled in
%   earlier (say, reverse/2) never stop you from writing your own.
:- dynamic deck_module/1.

deck_module_name(M) :-
    ( deck_module(M0) -> M = M0 ; M = deck ).

new_deck_module(M) :-
    (   retract(deck_module(Old))
    ->  wipe_module(Old)
    ;   true
    ),
    gensym(deck_, M),
    set_module(M:base(system)),
    assertz(deck_module(M)).

wipe_module(M) :-
    forall(( current_predicate(M:N/A),
             functor(H, N, A),
             \+ predicate_property(M:H, imported_from(_)) ),
           abolish(M:N/A)).

deck_call(G) :- deck_module_name(M), call(M:G).
deck_assertz(C) :- deck_module_name(M), assertz(M:C).

%!  deck_load(+Puzzle, +ClauseTexts)
%   Fresh deck = the puzzle's world + the player's clauses.
deck_load(P, Texts) :-
    new_deck_module(_),
    ( world(P, Cs) -> true ; Cs = [] ),
    forall(member(C, Cs), world_add(C)),
    forall(member(T, Texts),
           (   text_clause(T, Cl)
           ->  catch(deck_assertz(Cl), _, true)
           ;   true
           )).

world_add(dynamic(PI)) :- !, deck_module_name(M), dynamic(M:PI).
world_add(src(Text)) :- !, term_string(C, Text), world_add(C).
world_add(C0) :- program_clause(C0, C), deck_assertz(C).

text_clause(Text, Clause) :-
    catch(term_string(C0, Text), _, fail),
    program_clause(C0, Clause).

%!  program_clause(+Source, -Clause)
%   Grammar rules (Head --> Body) are translated into ordinary clauses,
%   exactly like SWI-Prolog does when it loads a file.
program_clause(T, C) :-
    (   nonvar(T), T = (_ --> _)
    ->  dcg_translate_rule(T, C)
    ;   C = T
    ).

%!  world_term(+WorldItem, -Term)
%   World items may be written as src("clause text") to keep their
%   variable names and layout.
world_term(src(Text), T) :- !, term_string(T, Text).
world_term(T, T).

%!  clause_text(+Clause, +VarNames, -Text)
%   Pretty-print a clause, keeping the variable names you typed.
clause_text(T, Vs, Text) :-
    copy_term(T-Vs, T2-Vs2),
    maplist(bind_var_name, Vs2),
    term_variables(T2, Rest),
    maplist(=('$VAR'('_')), Rest),
    with_output_to(string(Text), portray_clause(T2)).

bind_var_name(N=V) :- ( var(V) -> V = '$VAR'(N) ; true ).

% ---- safety -----------------------------------------------------------

denied(halt/0).  denied(halt/1).  denied(shell/0). denied(shell/1).
denied(shell/2). denied(process_create/3). denied(delete_file/1).
denied(delete_directory/1). denied(rename_file/2). denied(open/3).
denied(open/4). denied(consult/1). denied(load_files/2).
denied(ensure_loaded/1). denied(use_module/1). denied(use_module/2).
denied(set_prolog_flag/2). denied(tell/1). denied(see/1).
denied(append/1). denied((:)/2). denied(make/0). denied(abort/0).

unsafe(G, Bad) :-
    sub_term(S, G),
    callable(S),
    functor(S, N, A),
    denied(N/A), !,
    Bad = N/A.

% ---- running goals ------------------------------------------------------

%   Run G with BOTH an inference limit and a wall-clock limit (some
%   runaway programs slow down so much they'd never reach the first one).
limited(G) :-
    inference_limit(L),
    catch(call_with_time_limit(2, call_with_inference_limit(G, L, R)),
          time_limit_exceeded,
          throw(loop_limit)),
    (   R == inference_limit_exceeded
    ->  throw(loop_limit)
    ;   true
    ).

%!  deck_solve(+Goal, +VarNames, -Solutions)
%   Solutions is a list of VarNames copies (at most 31), or `error`.
deck_solve(G, Vs, Sols) :-
    catch(( limited(once(findnsols(31, Vs, deck_call(G), S0)))
          -> Sols = S0
          ;  Sols = []
          ),
          E,
          ( explain_error(E), Sols = error )).

visible_names(Vs, Names) :-
    findall(N, ( member(N=_, Vs), \+ sub_atom(N, 0, _, _, '_') ), Names).

%!  show_solutions(+Sols, +VarNames)
%   Print results the way the SWI-Prolog toplevel does.
show_solutions(error, _) :- !.
show_solutions([], _) :- !,
    out(error, "false.~n", []).
show_solutions(Sols, Vs) :-
    visible_names(Vs, Names),
    (   Names == []
    ->  out(success, "true.~n", [])
    ;   length(Sols, N),
        (   N > 30
        ->  length(Show, 30), append(Show, _, Sols), More = true
        ;   Show = Sols, More = false
        ),
        length(Show, K),
        forall(nth1(I, Show, S),
               ( show_bindings(S, Names),
                 (   I < K -> format(" ;~n")
                 ;   More == true -> format(" ;~n")
                 ;   format(".~n")
                 ) )),
        (   More == true
        ->  out(dim, "... (more solutions not shown)~n", [])
        ;   true
        )
    ).

show_bindings(S, Names) :-
    findall(Str,
            ( member(Nm, Names),
              memberchk(Nm=V, S),
              format(string(Str), "~w = ~W",
                     [Nm, V, [quoted(true), portray(true), max_depth(30), spacing(next_argument)]]) ),
            Strs),
    atomic_list_concat(Strs, ', ', Line),
    out(code, "~w", [Line]).

% ---- tests ----------------------------------------------------------------
%   t(Goal, true)              Goal must succeed
%   t(Goal, false)             Goal must fail
%   t(Goal, all(T, List))      collecting T over all solutions gives List (as a set)
%   t(Goal, first(T, V))       the FIRST solution gives T = V
%   t(Goal, prints_and_fails)  Goal must print something (an error message) and fail
%   t(Goal, fails_quietly)     Goal must fail without printing anything
%
%   Anything a test prints is captured, so it doesn't mess up the report.

deck_run_tests(Ts, Rs) :- maplist(run_test, Ts, Rs).

run_test(t(G, Exp), r(G, Exp, Status)) :-
    copy_term(G-Exp, G1-Exp1),            % don't bind the original
    catch(with_output_to(string(Out), test_status(G1, Exp1, S0)),
          E, ( S0 = error(E), Out = "" )),
    finish_status(Exp1, S0, Out, Status).

finish_status(prints_and_fails, failed, Out, S) :- !,
    ( Out == "" -> S = silent ; S = pass ).
finish_status(fails_quietly, failed, Out, S) :- !,
    ( Out == "" -> S = pass ; S = printed(Out) ).
finish_status(_, S, _, S).

test_status(G, prints_and_fails, S) :- !,
    ( limited(once(deck_call(G))) -> S = succeeded ; S = failed ).
test_status(G, fails_quietly, S) :- !,
    ( limited(once(deck_call(G))) -> S = succeeded ; S = failed ).

test_status(G, true, S) :-
    ( limited(once(deck_call(G))) -> S = pass ; S = fail ).
test_status(G, false, S) :-
    ( limited(once(deck_call(G))) -> S = fail ; S = pass ).
test_status(G, all(T, Want0), S) :-
    limited(findall(T, deck_call(G), Got0)),
    sort(Got0, Got), sort(Want0, Want),
    ( Got == Want -> S = pass ; S = got(Got) ).
test_status(G, first(T, V), S) :-
    (   limited(once(deck_call(G)))
    ->  ( same_value(T, V) -> S = pass ; S = got(T) )
    ;   S = fail
    ).

same_value(T, V) :- number(V), !, number(T), T =:= V.
same_value(T, V) :- ground(V), !, T == V.
same_value(T, V) :- subsumes_term(V, T).

test_passed(r(_, _, pass)).

report_tests(Rs) :-
    forall(member(R, Rs), report_test(R)),
    include(test_passed, Rs, Ps),
    length(Ps, P), length(Rs, N),
    (   P == N
    ->  out(success, "  All ~w tests pass.~n", [N])
    ;   out(error, "  ~w/~w tests pass.~n", [P, N])
    ).

report_test(r(G, Exp, Status)) :-
    (   Status == pass
    ->  out(success, "  [PASS] ", [])
    ;   out(error,   "  [FAIL] ", [])
    ),
    describe_goal(G, Exp),
    describe_status(Exp, Status).

describe_goal(G, true)  :- \+ \+ ( numbervars(G, 0, _), out(code, "?- ~W", [G, [quoted(true), numbervars(true), spacing(next_argument)]]) ), format("   should succeed").
describe_goal(G, false) :- \+ \+ ( numbervars(G, 0, _), out(code, "?- ~W", [G, [quoted(true), numbervars(true), spacing(next_argument)]]) ), format("   should fail").
describe_goal(G, first(T, V)) :-
    \+ \+ ( numbervars(G-T, 0, _),
            out(code, "?- ~W", [G, [quoted(true), numbervars(true), spacing(next_argument)]]),
            format("   should give ~W = ~W",
                   [T, [numbervars(true)], V, [quoted(true), numbervars(true), spacing(next_argument)]]) ).
describe_goal(G, all(T, L)) :-
    \+ \+ ( numbervars(G-T, 0, _),
            out(code, "?- ~W", [G, [quoted(true), numbervars(true), spacing(next_argument)]]),
            format("   should give ~W = each of ~q",
                   [T, [numbervars(true)], L]) ).

describe_goal(G, prints_and_fails) :-
    \+ \+ ( numbervars(G, 0, _), out(code, "?- ~W", [G, [quoted(true), numbervars(true), spacing(next_argument)]]) ),
    format("   should print an error message and fail").
describe_goal(G, fails_quietly) :-
    \+ \+ ( numbervars(G, 0, _), out(code, "?- ~W", [G, [quoted(true), numbervars(true), spacing(next_argument)]]) ),
    format("   should fail WITHOUT printing anything").

describe_status(_, pass) :- !, nl.
describe_status(_, succeeded) :- !, out(error, "~n         ...but it SUCCEEDED.~n", []).
describe_status(_, silent) :- !, out(error, "~n         ...it failed, but printed NOTHING. Where is the error message?~n", []).
describe_status(_, printed(Out)) :- !,
    split_string(Out, "\n", "", Ls), exclude(==(""), Ls, Ls1),
    atomic_list_concat(Ls1, ' / ', O),
    out(error, "~n         ...it failed, but printed: ~w~n", [O]).
describe_status(first(_, _), fail) :- !, out(error, "~n         ...but it FAILED.~n", []).
describe_status(true, fail) :- !, out(error, "~n         ...but it FAILED.~n", []).
describe_status(false, fail) :- !, out(error, "~n         ...but it SUCCEEDED.~n", []).
describe_status(_, got(L)) :- !, out(error, "~n         ...but got ~q~n", [L]).
describe_status(_, error(E)) :- !, nl, out(error, "         ...but it crashed: ", []), explain_error(E).
describe_status(_, S) :- out(error, "~n         ...~q~n", [S]).

% ---- friendly error messages --------------------------------------------

explain_error(error(existence_error(procedure, PI0), _)) :- !,
    strip_module_pi(PI0, N/A),
    out(error, "Unknown predicate ~q/~w.~n", [N, A]),
    out(hint, "  Nothing called ~q with ~w argument(s) exists here. Check the spelling,~n  the number of arguments, or (if it is yours) that you defined it.~n", [N, A]).
explain_error(loop_limit) :- !,
    out(error, "Your query ran too long and the deck killed it.~n", []),
    out(hint, "  That's usually infinite recursion: a rule that calls itself without ever~n  reaching a base case, or that calls itself FIRST, before doing any work.~n", []).
explain_error(error(resource_error(_), _)) :- !,
    out(error, "Out of memory: the stack overflowed.~n", []),
    out(hint, "  Almost always infinite recursion. Check the base case and the order of goals.~n", []).
explain_error(error(instantiation_error, _)) :- !,
    out(error, "Instantiation error: a variable was used where a value was needed.~n", []),
    out(hint, "  Something needed to KNOW a value, but got an unbound variable instead.~n", []).
explain_error(error(type_error(T, V), _)) :- !,
    out(error, "Type error: expected a ~w, but got ~q.~n", [T, V]).
explain_error(error(permission_error(modify, static_procedure, PI), _)) :- !,
    out(error, "~q is built into Prolog -- you can't add clauses to it.~n", [PI]),
    out(hint, "  Pick a different name for your predicate.~n", []).
explain_error(error(permission_error(_, _, PI), _)) :- !,
    out(error, "Permission error on ~q.~n", [PI]),
    out(hint, "  That name is already used by a library predicate. Pick another name.~n", []).
explain_error(E) :-
    message_to_codes_safe(E, Msg),
    out(error, "Error: ~w~n", [Msg]).

strip_module_pi(_:PI, PI) :- !.
strip_module_pi(PI, PI).

message_to_codes_safe(E, Msg) :-
    catch(( '$messages':translate_message(E, Lines, []),
            with_output_to(string(Msg),
                           print_message_lines(current_output, '', Lines)) ),
          _, fail), !.
message_to_codes_safe(E, Msg) :-
    format(string(Msg), "~q", [E]).

%!  explain_syntax_error(+Error)
explain_syntax_error(error(syntax_error(end_of_file), _)) :- !,
    out(error, "Syntax error: the file ends in the middle of a clause.~n", []),
    out(hint, "  Probably the LAST clause is missing its period.~n", []).
explain_syntax_error(error(syntax_error(What), Ctx)) :- !,
    out(error, "Syntax error: ~w", [What]),
    (   Ctx = stream(S, Line, _, _), integer(Line), Line > 0,
        S \== user_input, \+ stream_property(S, alias(user_input))
    ->  out(error, " (line ~w)", [Line])
    ;   true
    ),
    nl,
    out(hint, "  Common causes:~n", []),
    out(hint, "   - a name starting with an Uppercase letter where you meant an atom~n", []),
    out(hint, "     (Uppercase = variable; predicate names must be lowercase)~n", []),
    out(hint, "   - a missing or extra bracket ( ) or comma~n", []),
    out(hint, "   - a space between the name and its bracket:  online (x)  -> online(x)~n", []).
explain_syntax_error(E) :- explain_error(E).
