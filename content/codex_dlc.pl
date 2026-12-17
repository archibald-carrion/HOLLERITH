/*  codex_dlc.pl -- Codex pages unlocked by the side jobs (DLC).  */

:- encoding(utf8).
:- discontiguous codex/3.

% ---- DLC 1: The Census Hall -------------------------------------------------

codex(c_types, "Type checks: number, integer, atom, is_list", [
"Prolog has no declared types: any argument can hold anything. When a predicate needs a number, it has to CHECK. These built-ins succeed or fail, they never bind anything:",
"  number(X)     X is a number: 42, -7, 3.5",
"  integer(X)    X is a whole number: 42, -7 (not 3.5)",
"  float(X)      X is a decimal number: 3.5",
"  atom(X)       X is an atom: cuarenta, 'Hello', '17'",
"  is_list(X)    X is a proper list: [], [1, 2]",
"  var(X)        X is still an unbound variable",
"  nonvar(X)     X has a value",
"",
"WATCH OUT: '17' in quotes is an ATOM, not a number.",
"  ?- number('17').      false.",
"  ?- atom_number('17', N).      N = 17.     % converts it",
"",
"ORDER MATTERS. Comparisons like >= and arithmetic like is need numbers, and raise a TYPE ERROR otherwise -- the whole query stops:",
"  ?- cuarenta >= 0.      Type error: expected an evaluable, got cuarenta",
"So check the type FIRST:",
"  valid(V) :- integer(V), V >= 0.     % safe: if V isn't an integer, it just fails"
]).

codex(c_output, "Printing: write, nl, format", [
"Output is a SIDE EFFECT: it happens when Prolog runs the goal, and backtracking does NOT un-print it.",
"  write(X)      print X                 ?- write(hola).",
"  nl            print a newline",
"  writeln(X)    write(X), then nl",
"  print(X)      like write, but quotes atoms when needed",
"",
"format/2 prints a TEMPLATE. ~w is replaced by the next argument, ~n is a newline:",
"  ?- format(\"Card ~w is not a number~n\", [cuarenta]).",
"  Card cuarenta is not a number",
"Other directives: ~a (atom), ~d (integer), ~q (quoted), ~2f (float, 2 decimals).",
"With no arguments, give an empty list or leave it out:  format(\"done~n\").",
"",
"In real SWI-Prolog the same predicates work at the ?- prompt and inside your programs."
]).

codex(c_errorfail, "Print an error, then fail", [
"Exam favourite: 'if the input is invalid, the predicate prints an error message and FAILS'.",
"",
"Pattern 1 -- an error clause with a guard:",
"  check(V) :- number(V).",
"  check(V) :- \\+ number(V), format(\"ERROR: ~w is not a number~n\", [V]), fail.",
"The \\+ number(V) guard matters: without it, if anything LATER fails and Prolog backtracks into check/1 with a good number, it tries the second clause and prints an error that isn't true.",
"",
"Pattern 2 -- cut-fail: commit to the error, then fail:",
"  check(V) :- \\+ number(V), !, format(\"ERROR: ~w is not a number~n\", [V]), fail.",
"  check(_).",
"",
"Pattern 3 -- if-then-else (see 'If-then-else'):",
"  check(V) :- ( number(V) -> true ; format(\"ERROR: ~w~n\", [V]), fail ).",
"",
"fail always fails. Putting it LAST makes the clause print and then fail."
]).

codex(c_ifthenelse, "If-then-else: ( C -> T ; E )", [
"  ( Condition -> Then ; Else )",
"Prolog tries Condition ONCE. If it succeeds, it runs Then; if it fails, it runs Else. It never comes back to try Else after choosing Then.",
"",
"  signo(X, S) :- ( X >= 0 -> S = positivo ; S = negativo ).",
"",
"You can chain them:",
"  ( C1 -> A",
"  ; C2 -> B",
"  ; C3",
"  )",
"",
"Without an else, ( C -> T ) simply fails when C fails.",
"It behaves like a hidden cut: Condition's other solutions are thrown away. That's what makes it so handy for validation."
]).

codex(c_power, "Powers and other arithmetic", [
"Inside  is  you can use:",
"  X is 3 ^ 4.       X = 81       (^ : power; integers stay integers)",
"  X is 2 ** 3.      X = 8        (** : power; 2 ** -1 gives 0.5)",
"  X is 2.5 ^ 2.     X = 6.25",
"  X is 7 // 2.      X = 3        (integer division)",
"  X is 7 mod 2.     X = 1",
"  X is abs(-4).     X = 4",
"  X is max(3, 9).   X = 9",
"  X is sqrt(16).    X = 4.0",
"",
"Careful with ^ on integers: 2 ^ -1 is an ERROR (the result isn't an integer). Use ** or 2.0 ^ -1 instead.",
"Anything to the power of 0 is 1:  X is 5 ^ 0.  gives 1."
]).

% ---- DLC 2: The Abacus -------------------------------------------------------

codex(c_sld, "SLD resolution: how Prolog proves things", [
"SLD resolution is the proof method Prolog runs on. Linear resolution with a Selection rule for Definite clauses.",
"",
"Keep two things apart:",
"  - SLD resolution is the INFERENCE RULE. It BUILDS the SLD tree: it says which children each node has.",
"  - The SEARCH STRATEGY says how the tree is WALKED. Prolog's is depth-first, left to right, with backtracking. That's Prolog's choice, not part of SLD.",
"SLD defines the possibilities; Prolog's strategy picks the order it visits them (and can get lost in an infinite branch).",
"",
"The RESOLVENT is the list of goals still to prove. One STEP:",
"  1. SELECT a goal. Prolog always picks the LEFTMOST one.",
"  2. Take a clause whose head unifies with it. RENAME the clause's variables first (fresh copies: N becomes N_1, then N_2...).",
"  3. Replace the goal by the clause's body, and apply the unifier θ (the bindings) to the whole resolvent.",
"Repeat until the resolvent is EMPTY (success: a proof, written □) or the selected goal matches no clause (failure).",
"",
"THE SLD TREE draws every choice. Each NODE is a resolvent. Each BRANCH is one clause that matches the selected goal, labelled with its unifier. Leaves are successes (□) or failures (✗). Every success leaf is one answer.",
"",
"Prolog's search strategy walks the tree DEPTH-FIRST, LEFT TO RIGHT: it follows the first branch as deep as it can, and only backtracks to the next branch when a leaf is reached.",
"",
"In this game, draw a tree with",
"  sld(Goal).            e.g.  sld(abuelo(juan, Z)).",
"  sld(Goal, Depth).     with your own depth limit",
"",
"Drawing it by hand on an exam: write the query at the root; for each clause that matches the leftmost goal, draw a child with θ on the branch; mark □ and ✗ leaves; mark pruned branches when there's a cut."
]).

codex(c_order, "Clause order, goal order, infinite branches", [
"The SLD tree's SHAPE depends on the program; the ORDER Prolog visits it in depends on how you wrote it:",
"- CLAUSE order decides the order of the branches (left to right).",
"- GOAL order (inside a body) decides which goal is selected first, and can change the tree completely.",
"",
"Left recursion makes an infinite branch on the left:",
"  camino(X, Y) :- camino(X, Z), conn(Z, Y).     % calls itself FIRST",
"The leftmost branch never ends, so depth-first Prolog never comes back to the branches on its right -- even when those contain answers.",
"",
"Fix: take a real step before recursing, and put the base case first:",
"  camino(X, Y) :- conn(X, Y).",
"  camino(X, Y) :- conn(X, Z), camino(Z, Y).",
"",
"Use sld(Goal) to SEE the difference: the bad version shows a branch that hits the depth limit."
]).

codex(c_cut_tree, "The cut in the SLD tree", [
"When Prolog executes !, it COMMITS: it throws away",
"  - the other clauses of the predicate whose clause contains the cut, and",
"  - the other choices for the goals to the LEFT of the cut in that clause.",
"In the tree: every untried branch between the cut and the node where that clause was chosen is PRUNED (✂). Draw those branches crossed out.",
"",
"  s(0, 1) :- !.",
"  s(N, F) :- N1 is N - 1, s(N1, F1), F is 2*F1 + 1.",
"For s(0, F), clause 1 matches, its cut runs, and clause 2 is pruned. Without the cut, clause 2 would also try s(0, F): N1 = -1, then -2... an infinite branch.",
"",
"GREEN cut: removes only branches that would fail or repeat answers (same answers, less work).",
"RED cut: changes the answers. Remove it and the program means something else."
]).

codex(c_sldnf, "SLDNF: negation as failure in the tree", [
"SLDNF = SLD + Negation as Failure. When the selected goal is  \\+ G  (or the older  not(G) ), Prolog builds a SEPARATE tree for G:",
"  - if that tree has a success leaf, G is provable, so \\+ G FAILS (✗);",
"  - if every branch of it fails (FINITE failure), \\+ G SUCCEEDS, binding nothing;",
"  - if it has an infinite branch, Prolog never finishes.",
"",
"FLOUNDERING. SLDNF is only correct when the negated goal is GROUND (no free variables) when it is selected. Example:",
"  p(X) :- not(q(X)).   p(j).   p(s).   q(a).",
"  ?- p(X).",
"The first clause selects not(q(X)) with X free. q(X) succeeds (X = a), so not(q(X)) fails -- even though p(b) 'should' be true, since q(b) can't be proven. Prolog doesn't complain; it just runs it anyway. That is floundering.",
"",
"Rule: generate values first, then negate:  ok(X) :- persona(X), \\+ q(X)."
]).

codex(c_theory, "Logic theory: soundness, completeness, Horn clauses", [
"DEFINITE CLAUSE (Horn clause with exactly one positive literal): a fact  h.  or a rule  h :- b1, ..., bn.  Plain Prolog programs are sets of definite clauses: a restricted fragment of first-order predicate logic.",
"A GOAL CLAUSE (query) has no positive literal:  ?- b1, ..., bn.",
"",
"SOUND (correct): every answer the method gives is a logical consequence of the program.",
"COMPLETE: every logical consequence can be found by the method.",
"",
"SLD resolution is sound AND complete for definite programs: if an answer follows from the program, SOME branch of the SLD tree reaches it (whichever goal you select).",
"",
"PROLOG, the real system, is NOT complete: it searches the tree depth-first, so an infinite branch on the left hides the answers on its right. Its search strategy, not SLD resolution itself, is what loses completeness.",
"Strictly, Prolog isn't even fully sound: for speed it skips the OCCURS CHECK, so  X = f(X)  succeeds. unify_with_occurs_check(X, f(X)) fails, as logic says it should. With that caveat, courses usually summarise it as: Prolog is sound but not complete.",
"",
"NEGATION: Prolog uses negation as failure (\\+ and not/1 -- both exist), under the closed world assumption. 'Not provable' is not 'false in logic'.",
"",
"SORTS: many-sorted logic gives every variable a type (a sort). Prolog is UNTYPED: no sorts. You check types yourself with number/1, atom/1...",
"",
"If Prolog derives r from a program, r is a CONSEQUENCE of the program -- true in every model of it, not 'true' in some absolute sense."
]).

% ---- DLC 3: The Switchboard --------------------------------------------------

codex(c_dcg, "Grammars: definite clause grammars (-->)", [
"A DCG describes a language: which sequences (lists) are valid.",
"  saludo --> [hola].",
"  saludo --> [buenas], [noches].",
"  orden  --> verbo, objeto.",
"  verbo  --> [abre].",
"  objeto --> [la], [puerta].",
"",
"- Things in square brackets are TERMINALS: the actual items of the list.",
"- Names without brackets are NON-TERMINALS: other rules.",
"- A comma means 'followed by'. Several rules for one name mean OR.",
"- { Goal } runs ordinary Prolog in the middle of a rule (checks, arithmetic).",
"",
"Use it with phrase/2:",
"  ?- phrase(orden, [abre, la, puerta]).    true.",
"  ?- phrase(orden, X).                      X = [abre, la, puerta].",
"Grammars GENERATE as well as recognise.",
"",
"In a real .pl file you write DCG rules just like clauses. In the game's terminal, type them in code mode."
]).

codex(c_dcg_lists, "What --> really does: difference lists", [
"Prolog translates every grammar rule into an ordinary clause with TWO extra arguments: the list before, and what's left after.",
"  orden --> verbo, objeto.",
"becomes",
"  orden(S0, S) :- verbo(S0, S1), objeto(S1, S).",
"and a terminal rule",
"  verbo --> [abre].",
"becomes",
"  verbo([abre|S], S).",
"",
"So orden(L, Rest) means: 'a valid orden is at the START of L, and Rest is what comes after it'.",
"  ?- orden([abre, la, puerta, ya], Rest).     Rest = [ya].",
"phrase(orden, L) is just orden(L, []): the WHOLE list must be used up.",
"",
"The pair S0 / S is called a DIFFERENCE LIST: the phrase is the difference between them."
]).

codex(c_codes, "Characters: codes, chars, 0'a", [
"Words are usually parsed as lists of CHARACTER CODES (numbers):",
"  ?- atom_codes(casa, L).        L = [99, 97, 115, 97].",
"  ?- X = 0'a.                    X = 97.    % 0'c is the code of c",
"  ?- atom_chars(casa, L).        L = [c, a, s, a].    % one-letter atoms instead",
"",
"Ranges are easy with codes, because letters are numbered in order:",
"  letra --> [C], { C >= 0'a, C =< 0'z }.",
"",
"A word is one letter, or a letter followed by a word:",
"  palabra --> letra.",
"  palabra --> letra, palabra.",
"  ?- atom_codes(tanque, L), phrase(palabra, L).    true.",
"",
"Not every letter is in a..z. Spanish ñ is code 241 (0'ñ), and á é í ó ú have codes of their own. Add them explicitly:",
"  letra --> [C], { member(C, `ñáéíóúü`) }.",
"(`...` in back-quotes is a list of codes.)"
]).
