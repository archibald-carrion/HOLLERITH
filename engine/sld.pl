/*  sld.pl -- Drawing SLD / SLDNF resolution trees:  sld(Goal).

    This is a small Prolog interpreter written in Prolog (a "meta-
    interpreter"). Instead of just answering a query, it draws every step
    Prolog takes:

        [n] goals          a NODE: the goals still to prove (the RESOLVENT).
                           Prolog always works on the LEFTMOST goal.
        clause k  θ = {..} a BRANCH: resolve with the k-th clause of that
                           predicate, using the unifier θ.
        □ success          the resolvent is empty: an answer.
        ✗ fail             no clause (or built-in) can solve the goal.
        ✂ pruned           a branch the cut (!) threw away.
        NAF                negation as failure: \+ G / not(G) builds a
                           separate tree for G.

    Children are explored depth-first, left to right, exactly in Prolog's
    order. A depth limit stops infinite branches.
*/

:- dynamic sld_cl/4.     % sld_cl(Name/Arity, Head, Body, VarNames): snapshot of the program
:- dynamic sld_def/1.    % sld_def(Name/Arity): defined by the system or by you

sld_default_depth(40).
sld_max_nodes(300).

%!  nr_sld(+Goal, +VarNames, +MaxDepth)
%   The terminal command.
nr_sld(G, _, _) :- var(G), !,
    out(error, "sld(...) needs a goal, like  sld(route(entry, X)).~n", []).
nr_sld(G, _, _) :- unsafe(G, Bad), !,
    out(error, "The deck refuses to run ~q from here.~n", [Bad]).
nr_sld(G, Vs, MaxD) :-
    sld_run(G, Vs, MaxD),
    sld_summary,
    nr_event(sld(G)).

%!  sld_run(+Goal, +VarNames, +MaxDepth)
%   Draw the tree. Statistics are left in global variables (see sld_stat/2).
sld_run(G0, Vs0, MaxD) :-
    sld_snapshot,
    sld_reset(MaxD),
    \+ \+ ( copy_term(G0-Vs0, G-Vs),
            exclude(anon_pair, Vs, Names),
            nb_setval(sld_qnames, Names),
            body_goals(G, 0, Goals),
            sld_legend,
            explore(Goals, 0, "", main, Names, _) ).

anon_pair(N=_) :- sub_atom(N, 0, _, _, '_').

sld_legend :-
    out(dim, "  [n] goals still to prove (leftmost first)   clause k = k-th clause   θ = unifier~n", []),
    out(dim, "  □ success   ✗ failure   ✂ pruned by a cut   NAF = negation as failure~n~n", []).

% ---- statistics -----------------------------------------------------------

sld_reset(MaxD) :-
    forall(member(K, [sld_nodes, sld_succ, sld_fail, sld_pruned, sld_unreach]),
           nb_setval(K, 0)),
    nb_setval(sld_maxd, MaxD),
    nb_setval(sld_stuck, false),
    nb_setval(sld_error, false),
    nb_setval(sld_truncated, false),
    nb_setval(sld_answers, []).

sld_inc(K, V) :- nb_getval(K, V0), V is V0 + 1, nb_setval(K, V).

%!  sld_stat(?Key, ?Value)
%   After sld_run/3: successes, failures, pruned, unreachable, answers,
%   stuck, error, truncated, nodes.
sld_stat(successes, V)   :- nb_getval(sld_succ, V).
sld_stat(failures, V)    :- nb_getval(sld_fail, V).
sld_stat(pruned, V)      :- nb_getval(sld_pruned, V).
sld_stat(unreachable, V) :- nb_getval(sld_unreach, V).
sld_stat(answers, V)     :- nb_getval(sld_answers, R), reverse(R, V).
sld_stat(stuck, V)       :- nb_getval(sld_stuck, V).
sld_stat(error, V)       :- nb_getval(sld_error, V).
sld_stat(truncated, V)   :- nb_getval(sld_truncated, V).
sld_stat(nodes, V)       :- nb_getval(sld_nodes, V).

sld_summary :-
    sld_stat(successes, S), sld_stat(failures, F), sld_stat(pruned, P),
    nl,
    out(title, "  SUMMARY~n", []),
    out(narration, "    success leaves: ~w    failure leaves: ~w    pruned by cut: ~w~n", [S, F, P]),
    sld_stat(answers, As),
    (   As == []
    ->  out(narration, "    Prolog's answers: none (the query fails)~n", [])
    ;   out(narration, "    Prolog's answers, in order:~n", []),
        forall(member(A, As), out(code, "      ~w~n", [A]))
    ),
    (   sld_stat(stuck, true)
    ->  out(hint, "    A branch hit the depth limit. If it is infinite (it keeps growing the same~n    way), real Prolog runs down it forever and never comes back.~n", [])
    ;   true
    ),
    (   sld_stat(unreachable, U), U > 0
    ->  out(hint, "    ~w success leaf/leaves exist to the right of it: they are in the SLD tree,~n    but depth-first Prolog never reaches them.~n", [U])
    ;   true
    ),
    (   sld_stat(error, true)
    ->  out(error, "    The query raises an ERROR: real Prolog aborts the whole query there.~n", [])
    ;   true
    ),
    (   sld_stat(truncated, true)
    ->  out(hint, "    The tree was too big to draw completely.~n", [])
    ;   true
    ).

% ---- snapshot of the program ---------------------------------------------

sld_snapshot :-
    retractall(sld_cl(_, _, _, _)),
    retractall(sld_def(_)),
    (   nr_get(puzzle, P), world(P, Ws) -> true ; Ws = [] ),
    forall(member(W, Ws), sld_add_world(W)),
    forall(nr_code(T), sld_add_text(T)).

sld_add_world(dynamic(PI)) :- !, sld_define(PI).
sld_add_world(src(Text)) :- !, sld_add_text(Text).
sld_add_world(C) :- sld_add_clause(C, []).

sld_add_text(Text) :-
    (   catch(term_string(C, Text, [variable_names(VNs)]), _, fail)
    ->  sld_add_clause(C, VNs)
    ;   true
    ).

sld_add_clause(C0, VNs) :-
    program_clause(C0, C),
    (   C = (H :- B) -> true ; H = C, B = true ),
    functor(H, N, A),
    sld_define(N/A),
    assertz(sld_cl(N/A, H, B, VNs)).

sld_define(PI) :- ( sld_def(PI) -> true ; assertz(sld_def(PI)) ).

% ---- clause bodies -> goal lists -------------------------------------------
%   A cut in a clause body becomes '$cut'(Node): it remembers the node
%   where that clause was chosen, which is where it will prune.

body_goals(B, Bar, Gs) :- body_goals(B, Bar, Gs, []).

body_goals(V, _, [call(V)|T], T) :- var(V), !.
body_goals(true, _, T, T) :- !.
body_goals((A, B), Bar, G, T) :- !, body_goals(A, Bar, G, M), body_goals(B, Bar, M, T).
body_goals(!, Bar, ['$cut'(Bar)|T], T) :- !.
body_goals(G, Bar, [G1|T], T) :- conv_cut(G, Bar, G1).

conv_cut(V, _, V) :- var(V), !.
conv_cut(!, Bar, '$cut'(Bar)) :- !.
conv_cut((A, B), Bar, (A1, B1)) :- !, conv_cut(A, Bar, A1), conv_cut(B, Bar, B1).
conv_cut((C -> T ; E), Bar, (C -> T1 ; E1)) :- !, conv_cut(T, Bar, T1), conv_cut(E, Bar, E1).
conv_cut((A ; B), Bar, (A1 ; B1)) :- !, conv_cut(A, Bar, A1), conv_cut(B, Bar, B1).
conv_cut((C -> T), Bar, (C -> T1)) :- !, conv_cut(T, Bar, T1).
conv_cut(G, _, G).

% ---- printing --------------------------------------------------------------

sld_fmt(T, Names, S) :-
    map_cut(T, T1),
    include(unbound_pair, Names, Ns),
    format(string(S), "~W",
           [T1, [variable_names(Ns), quoted(true), portray(true),
                 spacing(next_argument), max_depth(25)]]).

unbound_pair(_=V) :- var(V).

map_cut(V, V) :- var(V), !.
map_cut('$cut'(_), !) :- !.
map_cut(T, T) :- atomic(T), !.
map_cut(T, T1) :-
    compound_name_arguments(T, N, As),
    maplist(map_cut, As, As1),
    compound_name_arguments(T1, N, As1).

%   (No findall/lambda here: both COPY variables, and then the names
%   would no longer belong to the real variables.)
goals_text(Gs, Names, S) :-
    maplist(fmt_with(Names), Gs, Ss),
    atomic_list_concat(Ss, ', ', S).

fmt_with(Names, G, S) :- sld_fmt(G, Names, S).

sld_line(Prefix, Style, Fmt, Args) :-
    format("~w", [Prefix]),
    out(Style, Fmt, Args),
    nl.

%   Pairs Name-Var for the variables in Vars that have a name.
pairs_for([], _, []).
pairs_for([V|Vs], Names, Pairs) :-
    (   first_name(V, Names, N)
    ->  Pairs = [N-V|Rest]
    ;   Pairs = Rest
    ),
    pairs_for(Vs, Names, Rest).

first_name(V, [N=V0|Ns], Name) :-
    (   V0 == V -> Name = N ; first_name(V, Ns, Name) ).

%   The bindings made by a unification, as text ("N_1 = 3, F_1 = F").
bindings_text(Pairs, Names, Text) :-
    bind_parts(Pairs, [], Names, Parts),
    atomic_list_concat(Parts, ', ', Text).

bind_parts([], _, _, []).
bind_parts([N-V|Ps], Seen, Names, Parts) :-
    (   nonvar(V)
    ->  sld_fmt(V, Names, S), format(string(P), "~w = ~w", [N, S]), Parts = [P|Rest]
    ;   member(N2-V2, Seen), V2 == V
    ->  format(string(P), "~w = ~w", [N, N2]), Parts = [P|Rest]
    ;   Parts = Rest
    ),
    append(Seen, [N-V], Seen1),
    bind_parts(Ps, Seen1, Names, Rest).

answer_text(Names, Text) :-
    nb_getval(sld_qnames, QN0),
    % the query's own variables, but now possibly bound
    findall(P, ( member(N=V, Names), memberchk(N=_, QN0),
                 answer_part(N, V, Names, P) ), Parts),
    (   Parts == [] -> Text = "true"
    ;   atomic_list_concat(Parts, ', ', A), atom_string(A, Text)
    ).

answer_part(N, V, Names, P) :-
    (   var(V), first_name(V, Names, N)
    ->  fail                                  % still free: nothing to say
    ;   sld_fmt(V, Names, S), format(string(P), "~w = ~w", [N, S])
    ).

% ---- the explorer -----------------------------------------------------------
%   explore(+Goals, +Depth, +Prefix, +Ctx, +Names, -Status)
%   Ctx is main (the real tree) or sub (a NAF tree: stop at first proof).
%   Status: normal | cut(Node) | stop | abort

explore(Goals, Depth, Prefix, Ctx, Names, Status) :-
    sld_inc(sld_nodes, Id),
    sld_max_nodes(MaxN),
    (   Id > MaxN
    ->  sld_line(Prefix, dim, "... tree too big: stopped drawing after ~w nodes", [MaxN]),
        nb_setval(sld_truncated, true),
        Status = abort
    ;   Goals == []
    ->  sld_success(Id, Prefix, Ctx, Names, Status)
    ;   goals_text(Goals, Names, GT),
        format("~w", [Prefix]), out(code, "[~w] ", [Id]), format("~w~n", [GT]),
        nb_getval(sld_maxd, MaxD),
        (   Depth >= MaxD
        ->  sld_line(Prefix, hint, " ... depth limit (~w steps): stopped drawing here -- this branch may be infinite", [MaxD]),
            nb_setval(sld_stuck, true),
            Status = normal
        ;   Goals = [G|Rest],
            D1 is Depth + 1,
            expand(G, Rest, Id, D1, Prefix, Ctx, Names, Status)
        )
    ).

sld_success(Id, Prefix, main, Names, normal) :-
    answer_text(Names, Txt),
    (   nb_getval(sld_stuck, true)
    ->  sld_inc(sld_unreach, _),
        sld_line(Prefix, dim, "[~w] □ success: ~w   (never reached by Prolog: it is stuck above)", [Id, Txt])
    ;   sld_inc(sld_succ, _),
        nb_getval(sld_answers, As), nb_setval(sld_answers, [Txt|As]),
        sld_line(Prefix, success, "[~w] □ success: ~w", [Id, Txt])
    ).
sld_success(Id, Prefix, sub, _, stop) :-
    sld_line(Prefix, success, "[~w] □ proof found", [Id]).

sld_fail(Prefix, Ctx, Fmt, Args) :-
    (   Ctx == main -> sld_inc(sld_fail, _) ; true ),
    sld_line(Prefix, error, Fmt, Args).

sld_error(Prefix, E) :-
    nb_setval(sld_error, true),
    format("~w", [Prefix]), out(error, " ⚠ ERROR -- ", []),
    explain_error(E).

% ---- expanding one node --------------------------------------------------------

expand(G, _, _, _, Prefix, _, _, abort) :- var(G), !,
    sld_error(Prefix, error(instantiation_error, _)).
expand('$cut'(B), Rest, _, Depth, Prefix, Ctx, Names, Status) :- !,
    sld_line(Prefix, hint, " │ ! succeeds, and commits to the choices made since [~w]", [B]),
    explore(Rest, Depth, Prefix, Ctx, Names, S),
    (   S == normal -> Status = cut(B)
    ;   S = cut(B2) -> B3 is min(B, B2), Status = cut(B3)
    ;   Status = S
    ).
expand(\+ A, Rest, Id, Depth, Prefix, Ctx, Names, Status) :- !,
    naf(A, "\\+", Rest, Id, Depth, Prefix, Ctx, Names, Status).
expand(not(A), Rest, Id, Depth, Prefix, Ctx, Names, Status) :- !,
    naf(A, "not", Rest, Id, Depth, Prefix, Ctx, Names, Status).
expand((C -> T ; E), Rest, Id, Depth, Prefix, Ctx, Names, Status) :- !,
    explore_alts([ite(C, T, E)], 1, 1, Id, (C -> T ; E), Rest, Depth, Prefix, Ctx, Names, Status).
expand((C -> T), Rest, Id, Depth, Prefix, Ctx, Names, Status) :- !,
    explore_alts([ite(C, T, fail)], 1, 1, Id, (C -> T), Rest, Depth, Prefix, Ctx, Names, Status).
expand((A ; B), Rest, Id, Depth, Prefix, Ctx, Names, Status) :- !,
    explore_alts([disj(left, A), disj(right, B)], 1, 2, Id, (A ; B), Rest, Depth, Prefix, Ctx, Names, Status).
expand(G, Rest, Id, Depth, Prefix, Ctx, Names, Status) :-
    callable(G), functor(G, N, A), sld_def(N/A), !,
    findall(I-cl(H, B, VNs),
            ( findall(H0-B0-V0, sld_cl(N/A, H0, B0, V0), All),
              nth1(I, All, H-B-VNs),
              \+ \+ G = H ),
            Alts0),
    (   Alts0 == []
    ->  sld_fmt(G, Names, GS),
        sld_fail(Prefix, Ctx, " ✗ fail: no clause of ~w/~w matches ~w", [N, A, GS]),
        Status = normal
    ;   findall(clause(I, C), member(I-C, Alts0), Alts),
        length(Alts, K),
        explore_alts(Alts, 1, K, Id, G, Rest, Depth, Prefix, Ctx, Names, Status)
    ).
expand(G, Rest, Id, Depth, Prefix, Ctx, Names, Status) :-
    copy_term(G, G1),
    catch(( with_output_to(string(Out),
                ( limited(once(findnsols(20, G1, deck_call(G1), Sols0)))
                -> Sols = Sols0 ; Sols = [] )),
            R = ok ),
          E, R = error(E)),
    (   R = error(Err)
    ->  sld_error(Prefix, Err), Status = abort
    ;   Sols == []
    ->  (   ( G == fail ; G == false )
        ->  sld_fail(Prefix, Ctx, " ✗ fail", [])
        ;   sld_fmt(G, Names, GS),
            sld_fail(Prefix, Ctx, " ✗ fail: the built-in ~w is false", [GS])
        ),
        Status = normal
    ;   findall(builtin(S, O), ( nth1(I, Sols, S), ( I == 1 -> O = Out ; O = "" ) ), Alts),
        length(Alts, K),
        explore_alts(Alts, 1, K, Id, G, Rest, Depth, Prefix, Ctx, Names, Status)
    ).

% ---- negation as failure ---------------------------------------------------------

naf(A, Op, Rest, Id, Depth, Prefix, Ctx, Names, Status) :-
    sld_fmt(A, Names, AS),
    (   ground(A)
    ->  sld_line(Prefix, hint, " │ NAF: try to prove ~w in a separate tree", [AS])
    ;   sld_line(Prefix, hint, " │ NAF: try to prove ~w in a separate tree", [AS]),
        sld_line(Prefix, error, " │ ⚠ ~w is not ground: SLDNF would FLOUNDER here (Prolog runs it anyway)", [AS])
    ),
    nb_getval(sld_stuck, Stuck0),
    nb_setval(sld_stuck, false),
    atom_concat(Prefix, ' ┆ ', SubPrefix),
    nb_setval(sld_ret, normal),
    \+ \+ ( body_goals(A, Id, Gs),
            explore(Gs, Depth, SubPrefix, sub, Names, S),
            nb_setval(sld_ret, S) ),
    nb_getval(sld_ret, S),
    nb_getval(sld_stuck, SubStuck),
    (   S == abort
    ->  nb_setval(sld_stuck, Stuck0), Status = abort
    ;   S == stop
    ->  nb_setval(sld_stuck, Stuck0),
        sld_fail(Prefix, Ctx, " ✗ fail: ~w CAN be proven, so ~w(~w) fails", [AS, Op, AS]),
        Status = normal
    ;   SubStuck == true
    ->  nb_setval(sld_stuck, true),
        sld_line(Prefix, hint, " ... the tree for ~w never finishes, so Prolog loops here forever", [AS]),
        Status = normal
    ;   nb_setval(sld_stuck, Stuck0),
        sld_line(Prefix, hint, " │ ~w can't be proven (finite failure), so ~w(~w) succeeds", [AS, Op, AS]),
        explore(Rest, Depth, Prefix, Ctx, Names, Status)
    ).

% ---- children --------------------------------------------------------------------

explore_alts([], _, _, _, _, _, _, _, _, _, normal).
explore_alts([A|As], I, K, Node, G, Rest, Depth, Prefix, Ctx, Names, Status) :-
    explore_alt(A, I, K, Node, G, Rest, Depth, Prefix, Ctx, Names, S),
    I1 is I + 1,
    (   S == normal
    ->  explore_alts(As, I1, K, Node, G, Rest, Depth, Prefix, Ctx, Names, Status)
    ;   S = cut(B)
    ->  print_cut_off(As, I1, K, Prefix, Ctx, B),
        ( B == Node -> Status = normal ; Status = S )
    ;   S == stop
    ->  print_unexplored(As, I1, K, Prefix),
        Status = stop
    ;   Status = S
    ).

connector(K, _, " │ ") :- K =:= 1, !.
connector(K, I, " └─ ") :- I =:= K, !.
connector(_, _, " ├─ ").

child_prefix(Prefix, K, _, Prefix) :- K =:= 1, !.
child_prefix(Prefix, K, I, P) :- I =:= K, !, atom_concat(Prefix, '    ', P).
child_prefix(Prefix, _, _, P) :- atom_concat(Prefix, ' │  ', P).

explore_alt(Alt, I, K, Node, G, Rest, Depth, Prefix, Ctx, Names, S) :-
    connector(K, I, Conn),
    child_prefix(Prefix, K, I, CP),
    nb_setval(sld_ret, normal),
    \+ \+ ( apply_alt(Alt, G, Rest, Node, Names, R),
            (   R = ok(Label, Goals1, Names1)
            ->  format("~w~w", [Prefix, Conn]), out(hint, "~w~n", [Label]),
                explore(Goals1, Depth, CP, Ctx, Names1, S0),
                nb_setval(sld_ret, S0)
            ;   R = error(E)
            ->  sld_error(Prefix, E),
                nb_setval(sld_ret, abort)
            ;   true
            ) ),
    nb_getval(sld_ret, S).

apply_alt(clause(I, cl(H, B, VNs)), G, Rest, Node, Names, ok(Label, Goals1, Names1)) :-
    rename(VNs, Node, New),
    term_variables(G, GV), pairs_for(GV, Names, GP),
    term_variables(H, HV), pairs_for(HV, New, HP),
    G = H,
    append(Names, New, Names1),
    append(GP, HP, Pairs),
    bindings_text(Pairs, Names1, BT),
    (   BT == '' -> format(string(Label), "clause ~w", [I])
    ;   format(string(Label), "clause ~w  θ = {~w}", [I, BT])
    ),
    body_goals(B, Node, BG),
    append(BG, Rest, Goals1).
apply_alt(builtin(Sol, Out), G, Rest, _, Names, ok(Label, Rest, Names)) :-
    term_variables(G, GV), pairs_for(GV, Names, GP),
    G = Sol,
    bindings_text(GP, Names, BT),
    (   BT == '' -> L0 = "built-in: true" ; format(string(L0), "built-in  θ = {~w}", [BT]) ),
    (   Out == "" -> Label = L0
    ;   split_string(Out, "\n", "", Ls), atomic_list_concat(Ls, '\\n', O1),
        format(string(Label), "~w   prints: ~w", [L0, O1])
    ).
apply_alt(disj(Side, A), _, Rest, _, Names, ok(Label, Goals1, Names)) :-
    format(string(Label), "; ~w branch", [Side]),
    body_goals(A, -1, AG),
    append(AG, Rest, Goals1).
apply_alt(ite(C, T, E), _, Rest, Node, Names, R) :-
    term_variables(C, CV), pairs_for(CV, Names, CP),
    catch(( limited(once(deck_call(C))) -> Ok = true ; Ok = false ), Err, Ok = error(Err)),
    (   Ok = error(Err2)
    ->  R = error(Err2)
    ;   sld_fmt(C, Names, CS),
        (   Ok == true
        ->  bindings_text(CP, Names, BT),
            (   BT == '' -> format(string(Label), "-> condition ~w is true: then-branch", [CS])
            ;   format(string(Label), "-> condition is true  θ = {~w}: then-branch", [BT])
            ),
            body_goals(T, Node, TG)
        ;   format(string(Label), "-> condition ~w is false: else-branch", [CS]),
            body_goals(E, Node, TG)
        ),
        append(TG, Rest, Goals1),
        R = ok(Label, Goals1, Names)
    ).

%   Name a clause's variables after the node they were renamed at: N -> N_3
rename([], _, []).
rename([N=V|VNs], Node, [NN=V|New]) :-
    format(atom(NN), "~w_~w", [N, Node]),
    rename(VNs, Node, New).

print_cut_off([], _, _, _, _, _).
print_cut_off([A|As], I, K, Prefix, Ctx, B) :-
    connector(K, I, Conn),
    alt_name(A, Name),
    format("~w~w", [Prefix, Conn]),
    out(dim, "~w  ✂ pruned by the cut (it commits to the choice made at [~w])~n", [Name, B]),
    (   Ctx == main -> sld_inc(sld_pruned, _) ; true ),
    I1 is I + 1,
    print_cut_off(As, I1, K, Prefix, Ctx, B).

print_unexplored([], _, _, _).
print_unexplored([A|As], I, K, Prefix) :-
    connector(K, I, Conn),
    alt_name(A, Name),
    format("~w~w", [Prefix, Conn]),
    out(dim, "~w  (not explored: one proof is enough for NAF)~n", [Name]),
    I1 is I + 1,
    print_unexplored(As, I1, K, Prefix).

alt_name(clause(I, _), N) :- format(string(N), "clause ~w", [I]).
alt_name(builtin(_, _), "built-in alternative").
alt_name(disj(Side, _), N) :- format(string(N), "; ~w branch", [Side]).
alt_name(ite(_, _, _), "if-then-else").
