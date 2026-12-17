/*  codex_advanced.pl -- Codex pages for Acts 2, 3 and 4.  */

:- discontiguous codex/3.

% ---- Act 2 ------------------------------------------------------------

codex(c_terms, "Compound terms and unification (=)", [
"A COMPOUND TERM is a name followed by arguments in brackets -- exactly like a fact, but used as a piece of DATA:",
"  date(2059, 10, 31)",
"  event(raid, date(2059, 10, 31), place(lighthouse))",
"Terms can be nested as deep as you like. They are Prolog's records, or structs.",
"",
"PATTERNS. In a query or a rule you can match INSIDE a term:",
"  ?- memory(M, event(raid, date(Y, _, _), _)).",
"",
"UNIFICATION (=). X = Y tries to make X and Y identical by binding variables -- on BOTH sides:",
"  ?- date(Y, 10, D) = date(2059, M, 31).",
"  Y = 2059, D = 31, M = 10.",
"Two compound terms unify if they have the same name, the same number of arguments, and every pair of arguments unifies.",
"  ?- f(a, X) = f(Y, b).        X = b, Y = a.",
"  ?- f(a) = g(a).              false (different names)",
"  ?- f(a, b) = f(a).           false (different arity)",
"",
"= never calculates and never 'assigns'. It just matches."
]).

codex(c_arith, "Arithmetic: is, =:=, <, >", [
"Prolog does NOT evaluate arithmetic on its own. 2 + 3 is just the term +(2, 3).",
"  ?- X = 2 + 3.          X = 2+3.",
"  ?- X is 2 + 3.         X = 5.",
"",
"X is Expr: evaluate Expr (the right side must be fully known) and unify the result with X.",
"  ?- X is 10 - 4 * 2.     X = 2.",
"  ?- X is 7 / 2.          X = 3.5",
"  ?- X is 7 // 2.         X = 3    (integer division)",
"  ?- X is 7 mod 2.        X = 1",
"  ?- X is min(4, 9).      X = 4    (also max, abs)",
"",
"COMPARISONS evaluate BOTH sides:",
"  <   >   =<   >=     (note: =< not <=)",
"  =:=   arithmetic equal         =\\=   arithmetic not equal",
"  ?- 1 + 1 =:= 2.     true.      ?- 1 + 1 = 2.     false!",
"",
"The classic error: using a variable that has no value yet:",
"  ?- X is Y + 1.      ERROR: Arguments are not sufficiently instantiated",
"",
"You can't 'increase' a variable. Once X is 5, it's 5 for the rest of the clause. Make a new one: X1 is X + 1."
]).

codex(c_numrec, "Recursion on numbers", [
"Recursion works on numbers the same way it works on links: a BASE CASE that stops, and a RECURSIVE CASE that gets closer to it.",
"  sum_to(0, 0).",
"  sum_to(N, S) :-",
"      N > 0,",
"      N1 is N - 1,",
"      sum_to(N1, S1),",
"      S is S1 + N.",
"",
"Read the recursive clause from top to bottom like a recipe: check N > 0, compute N-1, solve the smaller problem, then build the answer from it.",
"",
"WHY N > 0? Without it, once the base case has answered, backtracking also tries the second clause for 0, then -1, -2, ... forever. A guard keeps the clauses from overlapping.",
"",
"Notice how S is computed AFTER the recursive call: the answer is built 'on the way back up'."
]).

codex(c_lists, "Lists", [
"A list is written in square brackets:",
"  [static, wick, moth]      []  (the empty list)      [[a, b], [c]]  (a list of lists)",
"",
"Every non-empty list is a HEAD (the first item) and a TAIL (a LIST of the rest). The pattern [H|T] splits it:",
"  ?- [H|T] = [static, wick, moth].",
"  H = static, T = [wick, moth].",
"  ?- [H|T] = [wick].",
"  H = wick, T = [].",
"  ?- [H|T] = [].",
"  false.",
"",
"More items before the bar:",
"  ?- [A, B|Rest] = [1, 2, 3, 4].      A = 1, B = 2, Rest = [3, 4].",
"",
"Patterns can live directly in a fact's head:",
"  first_of([X|_], X).",
"",
"(Under the hood [a, b] is the term '[|]'(a, '[|]'(b, [])). You never need to write that, but it explains why lists are recursive.)"
]).

codex(c_listrec, "Recursion on lists", [
"Almost every list predicate has the same shape:",
"  something([], BaseAnswer).",
"  something([H|T], Answer) :-",
"      something(T, TailAnswer),",
"      ...combine H and TailAnswer into Answer...",
"",
"  count([], 0).",
"  count([_|T], N) :- count(T, N0), N is N0 + 1.",
"",
"  total([], 0).",
"  total([H|T], S) :- total(T, S0), S is S0 + H.",
"",
"BUILT-IN versions you may use once you've written your own: length/2, sum_list/2."
]).

codex(c_member, "Membership", [
"  member_of(X, [X|_]).",
"  member_of(X, [_|T]) :- member_of(X, T).",
"",
"'X is in the list if it's the head, or if it's in the tail.' No clause for [] -- nothing is in an empty list, so the call simply fails.",
"",
"With X unbound it ENUMERATES the items one by one:",
"  ?- member_of(X, [a, b, c]).    X = a ; X = b ; X = c.",
"",
"That makes it a generator: member_of(X, L1), member_of(X, L2) finds items in BOTH lists.",
"",
"BUILT-IN: member/2 does exactly this. memberchk/2 is a faster version that stops at the first match."
]).

codex(c_append, "Append (splice)", [
"  splice([], B, B).",
"  splice([H|T], B, [H|R]) :- splice(T, B, R).",
"",
"'The result starts with H, and continues with T spliced onto B.' Notice that the head of the RESULT is written in the clause head: [H|R]. R is filled in by the recursive call.",
"",
"Because it's a relation, not a function, it runs in every direction:",
"  ?- splice([a], [b, c], X).        X = [a, b, c].",
"  ?- splice(X, [c], [a, b, c]).     X = [a, b].",
"  ?- splice(X, Y, [a, b]).          X = [], Y = [a, b] ; X = [a], Y = [b] ; X = [a, b], Y = [].",
"",
"BUILT-IN: append/3."
]).

codex(c_accumulators, "Accumulators", [
"An ACCUMULATOR is an extra argument that carries a partial answer forward through the recursion.",
"",
"Naive reverse -- correct but slow (it walks the list again at every step):",
"  rewind([], []).",
"  rewind([H|T], R) :- rewind(T, RT), splice(RT, [H], R).",
"",
"Reverse with an accumulator -- one pass:",
"  fast_rewind(L, R) :- rewind_acc(L, [], R).",
"  rewind_acc([], Acc, Acc).",
"  rewind_acc([H|T], Acc, R) :- rewind_acc(T, [H|Acc], R).",
"",
"Trace it:  rewind_acc([a,b,c], [], R)  ->  ([b,c], [a], R)  ->  ([c], [b,a], R)  ->  ([], [c,b,a], R)  ->  R = [c,b,a].",
"",
"Pattern: a wrapper predicate starts the accumulator (often [] or 0). The base case hands the accumulator out as the answer.",
"",
"BUILT-IN: reverse/2."
]).

% ---- Act 3 ------------------------------------------------------------

codex(c_last_nth, "Last item, n-th item", [
"  last_of([X], X).",
"  last_of([_|T], X) :- last_of(T, X).",
"",
"A one-item list like [c] matches BOTH clauses. That's harmless here -- the second clause then asks for the last of [], which fails -- but it leaves a 'choice point': in real SWI-Prolog you'll see  X = c ;  and have to press ; to get  false.  A version whose clauses don't overlap avoids that:",
"  last_of([_, Y|T], X) :- last_of([Y|T], X).",
"",
"  nth_of(1, [X|_], X).",
"  nth_of(N, [_|T], X) :- N > 1, N1 is N - 1, nth_of(N1, T, X).",
"",
"Here the guard N > 1 stops the overlap.",
"",
"BUILT-IN: last/2, nth1/3 (counts from 1), nth0/3 (counts from 0)."
]).

codex(c_remove, "Removing items", [
"  scrub(_, [], []).",
"  scrub(X, [X|T], R) :- scrub(X, T, R).",
"  scrub(X, [H|T], [H|R]) :- H \\= X, scrub(X, T, R).",
"",
"Three cases: empty list; head is the item (drop it); head is something else (keep it).",
"",
"The H \\= X in the third clause matters. Without it, on backtracking Prolog would also try 'keep it' for heads that ARE X, giving wrong extra answers.",
"",
"BUILT-IN: delete/3 removes all occurrences; select/3 removes ONE and is great for generating choices (you used it in search puzzles)."
]).

codex(c_negation, "Negation as failure: \\+", [
"\\+ Goal succeeds if Goal CANNOT be proven, and fails if it can.",
"  ?- door(D), \\+ guarded(D, night).",
"",
"It is not logical 'not'. It means 'not provable from what I know' -- the closed world assumption again.",
"",
"RULE: only negate goals whose variables already have values. \\+ never binds variables.",
"  ?- door(D), \\+ guarded(D, night).    % good: D is known when we negate",
"  ?- \\+ guarded(D, night), door(D).    % asks 'is NO door guarded at night?' -- false",
"",
"Older code writes  not(Goal) . It's the same thing; \\+ is the standard spelling."
]).

codex(c_sets, "Lists as sets", [
"A list with no duplicates can be treated as a set.",
"",
"Intersection:",
"  common([], _, []).",
"  common([H|T], B, [H|C]) :- member(H, B), common(T, B, C).",
"  common([H|T], B, C) :- \\+ member(H, B), common(T, B, C).",
"",
"Union:",
"  combine([], B, B).",
"  combine([H|T], B, C) :- member(H, B), combine(T, B, C).",
"  combine([H|T], B, [H|C]) :- \\+ member(H, B), combine(T, B, C).",
"",
"Comparing sets: order doesn't matter, so sort both first. msort/2 sorts and keeps duplicates; sort/2 sorts and removes them.",
"",
"BUILT-IN: intersection/3, union/3, subtract/3, list_to_set/2."
]).

codex(c_cut, "The cut: !", [
"The cut ! always succeeds -- and commits. Once Prolog passes a cut, it will not try other clauses of this predicate, and it won't retry the goals to the left of the cut in this clause.",
"",
"  threat(S, L) :- S >= 80, !, L = critical.",
"  threat(S, L) :- S >= 50, !, L = high.",
"  threat(S, L) :- S >= 20, !, L = low.",
"  threat(_, none).",
"",
"THE TRAP. This looks the same, but isn't:",
"  threat(S, critical) :- S >= 80, !.",
"  ...",
"  threat(_, none).",
"Ask ?- threat(85, none). The first clause's head doesn't match (critical isn't none), so its cut is never reached, and the last clause says yes. Rule: put output unifications AFTER the cut.",
"",
"Use cuts to stop wrong extra answers, or to save work once you know which clause is right. Don't scatter them everywhere 'just in case'."
]).

codex(c_findall, "findall/3, sort/2, length/2", [
"findall(Template, Goal, List): find EVERY solution of Goal, and collect a copy of Template for each one into List.",
"  ?- findall(X, on_floor(X, f40), L).        L = [okafor, ito, chen].",
"  ?- findall(X-F, on_floor(X, F), Pairs).    % templates can be any term",
"If there are no solutions, List is [] (findall never fails).",
"",
"Variables that appear in Goal but not in Template stay UNBOUND after findall. So with F unbound, findall(X, on_floor(X, F), L) collects people from ALL floors.",
"",
"sort(L, S)   -- sorts and REMOVES duplicates.",
"msort(L, S)  -- sorts and KEEPS duplicates.",
"length(L, N) -- the number of items.",
"",
"Together they answer 'how many different...':",
"  ?- findall(F, on_floor(_, F), Fs), sort(Fs, Floors), length(Floors, N).",
"",
"(Related: bagof/3 and setof/3, which group by the free variables. Not needed yet.)"
]).

% ---- Act 4 ------------------------------------------------------------

codex(c_trees, "Binary trees", [
"A binary tree is either empty, or a node holding a value and two smaller trees:",
"  empty",
"  node(Value, Left, Right)",
"",
"  node(2, node(1, empty, empty), node(3, empty, empty))",
"",
"Recursion on trees has the same shape as recursion on lists, but with TWO recursive calls:",
"  size(empty, 0).",
"  size(node(_, L, R), N) :- size(L, NL), size(R, NR), N is NL + NR + 1.",
"",
"TRAVERSALS -- the order you visit nodes in:",
"  in-order:    left, node, right",
"  pre-order:   node, left, right",
"  post-order:  left, right, node",
"  in_order(empty, []).",
"  in_order(node(V, L, R), List) :-",
"      in_order(L, LL), in_order(R, RL), append(LL, [V|RL], List).",
"For pre-order, the value goes first: append([V|LL], RL, List)."
]).

codex(c_bst, "Binary search trees", [
"A binary SEARCH tree keeps an ordering rule at every node: everything in Left is smaller than the value, everything in Right is bigger.",
"",
"That means you can find a value without visiting every node:",
"  lookup(X, node(X, _, _)).",
"  lookup(X, node(V, L, _)) :- X < V, lookup(X, L).",
"  lookup(X, node(V, _, R)) :- X > V, lookup(X, R).",
"",
"Each step throws away half of the remaining tree (if the tree is balanced). A million entries take about 20 comparisons.",
"",
"In-order traversal of a search tree always gives a sorted list. The smallest value is the leftmost node; the biggest is the rightmost."
]).

codex(c_insert, "Building trees", [
"Prolog data never changes. To 'add' to a tree, you describe a NEW tree that is the old one plus the new value:",
"  insert(X, empty, node(X, empty, empty)).",
"  insert(X, node(X, L, R), node(X, L, R)).",
"  insert(X, node(V, L, R), node(V, L2, R)) :- X < V, insert(X, L, L2).",
"  insert(X, node(V, L, R), node(V, L, R2)) :- X > V, insert(X, R, R2).",
"",
"Only the nodes along the path to the new value are rebuilt; everything else is shared with the old tree.",
"",
"Building from a list with an accumulator (the tree built so far):",
"  build(List, Tree) :- build_acc(List, empty, Tree).",
"  build_acc([], T, T).",
"  build_acc([X|Xs], Acc, T) :- insert(X, Acc, Acc2), build_acc(Xs, Acc2, T)."
]).

codex(c_cycles, "Searching graphs with cycles", [
"Our first route/2 works on graphs WITHOUT cycles. If you can walk in a circle, it can walk that circle forever.",
"",
"The fix: carry a list of the places you've already visited, and refuse to go back to them:",
"  escape(A, B, Path) :- walk(A, B, [A], Path).",
"  walk(B, B, Visited, Path) :- reverse(Visited, Path).",
"  walk(A, B, Visited, Path) :-",
"      connected(A, C),",
"      \\+ member(C, Visited),",
"      walk(C, B, [C|Visited], Path).",
"",
"The visited list doubles as the path (in reverse, because we add to the front).",
"",
"This is DEPTH-FIRST search: it follows one corridor as far as it can before backing up. The first path it finds isn't always the shortest. Ask for all solutions (findall) and pick the shortest, or use breadth-first search (a queue of paths instead of recursion) -- a good exercise to try in real SWI-Prolog."
]).

codex(c_statespace, "State-space search", [
"Many puzzles are searches through STATES:",
"- a STATE describes the whole situation (state(A, B): charge in two banks).",
"- a MOVE turns one state into another: move(State, NewState, ActionName).",
"- a PLAN is a list of moves from the start state to a goal state.",
"",
"Once you have moves, the search itself is the same as walking a graph with a visited list:",
"  plan(Start, Goal, Actions) :- search(Start, Goal, [Start], Actions).",
"  search(S, Goal, _, []) :- S = Goal.",
"  search(S, Goal, Visited, [A|As]) :-",
"      move(S, S1, A),",
"      \\+ memberchk(S1, Visited),",
"      search(S1, Goal, [S1|Visited], As).",
"",
"The hard part is usually describing the moves correctly: their conditions (when a move is allowed) and their arithmetic. River crossings, water jugs, sliding tiles, and the 8 queens are all this same idea."
]).
