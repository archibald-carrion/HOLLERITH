/*  act4_puzzles.pl -- ACT 4 netruns: trees and search.

    p4_1  binary trees: size, in-order traversal
    p4_2  binary SEARCH trees: lookup, maximum
    p4_3  building trees: insert, build from a list
    p4_4  paths in a graph WITH CYCLES: the visited list
    p4_5  state-space search: states, moves, plans
*/

:- discontiguous puzzle/3, world/2, hidden/1, schema/2, step/4,
                 step_done/3, hints/3, puzzle_codex/2, puzzle_outro/2,
                 walkthrough/2.

% The archive index, shared by p4_1 and p4_2:
%
%                 113
%               /     \
%             52       207
%            /  \     /   \
%           9    77 160    441
%
archive_tree(node(113,
                  node(52,  node(9, empty, empty),   node(77, empty, empty)),
                  node(207, node(160, empty, empty), node(441, empty, empty)))).

archive_minds([ mind(9, ortega), mind(52, moth), mind(77, liang), mind(113, wick),
                mind(160, flint), mind(207, teo), mind(441, tallow) ]).

% =====================================================================
%  p4_1 -- BINARY TREES
% =====================================================================

puzzle(p4_1, "THE ARCHIVE // INDEX TREE", [
  say(wick, "The archive index isn't a list. It's a TREE. Every node holds an id, a left branch and a right branch:"),
  "  node(Id, Left, Right)          and an empty branch is just   empty",
  say(wick, "Eighteen minds are stored down here. The index tree for the ones you came for is loaded into your deck as index_tree/1. A tree is recursive the same way a list is: a node contains two smaller trees.")
]).

world(p4_1, World) :-
    archive_tree(T),
    archive_minds(Ms),
    append([index_tree(T)|Ms], [dynamic(size/2), dynamic(in_order/2)], World).

puzzle_codex(p4_1, [c_trees]).

step(p4_1, 1, [
  "Take the tree apart with a pattern. What id sits at the ROOT?",
  "  index_tree(node(Root, Left, Right))."
], answers([113], uses(node/3))).
hints(p4_1, 1, ["Type:  index_tree(node(Root, Left, Right))."]).

step(p4_1, 2, [
  "Write  size(Tree, N) : how many nodes the tree has.",
  "  - an empty tree has 0 nodes.",
  "  - a node has 1 + the size of its left branch + the size of its right branch."
], tests([ t(size(empty, N1), first(N1, 0)),
           t(size(node(1, empty, empty), N2), first(N2, 1)),
           t((index_tree(T), size(T, N3)), first(N3, 7)) ])).
hints(p4_1, 2, [
  "size(empty, 0).",
  "size(node(_, L, R), N) :- size(L, NL), size(R, NR), N is NL + NR + 1."
]).

step(p4_1, 3, [
  "Write  in_order(Tree, List) : the ids in IN-ORDER -- everything in the left branch, then the node's own id, then everything in the right branch. (You'll need append/3, built in, or your old splice.)"
], tests([ t(in_order(empty, L1), first(L1, [])),
           t(in_order(node(2, node(1, empty, empty), node(3, empty, empty)), L2), first(L2, [1, 2, 3])),
           t((index_tree(T), in_order(T, L3)), first(L3, [9, 52, 77, 113, 160, 207, 441])) ])).
hints(p4_1, 3, [
  "in_order(empty, []).",
  "in_order(node(V, L, R), List) :- in_order(L, LL), in_order(R, RL), append(LL, [V|RL], List)."
]).
step_done(p4_1, 3, [
  say(wick, "Sorted. In-order traversal of this tree always comes out sorted. That's not luck -- that's how the tree was built. You'll see why next.")
]).

step(p4_1, 4, [
  "Whose mind has the SMALLEST id in the index? (mind(Id, Name) facts are loaded.) answer(...)"
], answer(ortega)).
hints(p4_1, 4, ["?- index_tree(T), in_order(T, [First|_]), mind(First, Name)."]).

puzzle_outro(p4_1, [
  sys("INDEX: 7 OF 18 ENTRIES MAPPED.")
]).

walkthrough(p4_1, ["index_tree(node(Root, Left, Right)).", "code.",
                   "size(empty, 0).",
                   "size(node(_, L, R), N) :- size(L, NL), size(R, NR), N is NL + NR + 1.",
                   "in_order(empty, []).",
                   "in_order(node(V, L, R), List) :- in_order(L, LL), in_order(R, RL), append(LL, [V|RL], List).",
                   "answer(ortega)."]).

% =====================================================================
%  p4_2 -- BINARY SEARCH TREES
% =====================================================================

puzzle(p4_2, "THE ARCHIVE // SEARCH", [
  say(wick, "The index is a SEARCH tree: everything in a node's left branch is SMALLER than the node, everything in the right branch is BIGGER."),
  say(wick, "So you never need to look everywhere. Compare with the node, then go left or right. Halcyon's real index has a million entries -- search it the slow way and the watchdogs find you first.")
]).

world(p4_2, World) :-
    archive_tree(T),
    archive_minds(Ms),
    append([index_tree(T)|Ms], [dynamic(lookup/2), dynamic(tree_max/2)], World).

puzzle_codex(p4_2, [c_bst]).

step(p4_2, 1, [
  "Write  lookup(X, Tree) : X is in the search tree. Three cases for a node(V, L, R):",
  "  - X is V: found.",
  "  - X < V: look in L only.",
  "  - X > V: look in R only.",
  "(Nothing is in an empty tree -- no clause needed.)"
], tests([ t((index_tree(T), lookup(77, T)), true),
           t((index_tree(T), lookup(78, T)), false),
           t(lookup(5, empty), false),
           t(lookup(5, node(10, empty, node(5, empty, empty))), false) ])).
hints(p4_2, 1, [
  "lookup(X, node(X, _, _)).",
  "lookup(X, node(V, L, _)) :- X < V, lookup(X, L).",
  "lookup(X, node(V, _, R)) :- X > V, lookup(X, R).",
  "The last test is a BROKEN tree with 5 on the wrong side. A real search tree lookup goes LEFT for 5 < 10 and never finds it. If your lookup finds it, you're searching everywhere."
]).

step(p4_2, 2, [
  "Write  tree_max(Tree, Max) : the biggest id. In a search tree it's the rightmost node -- keep going right until the right branch is empty."
], tests([ t((index_tree(T), tree_max(T, M1)), all(M1, [441])),
           t(tree_max(node(3, empty, empty), M2), first(M2, 3)),
           t(tree_max(empty, _), false) ])).
hints(p4_2, 2, [
  "tree_max(node(V, _, empty), V).",
  "tree_max(node(_, _, R), M) :- R \\= empty, tree_max(R, M)."
]).

step(p4_2, 3, [
  "Id 207 is the one Kestrel asked about. Is it in the index, and whose mind is it? Report the name."
], answer(teo)).
hints(p4_2, 3, ["?- index_tree(T), lookup(207, T), mind(207, Name)."]).

puzzle_outro(p4_2, [
  sys("ENTRY 207: TEODOR, KESTREL. RECORDED 2073. STATUS: ACTIVE.")
]).

walkthrough(p4_2, ["code.", "lookup(X, node(X, _, _)).",
                   "lookup(X, node(V, L, _)) :- X < V, lookup(X, L).",
                   "lookup(X, node(V, _, R)) :- X > V, lookup(X, R).",
                   "tree_max(node(V, _, empty), V).",
                   "tree_max(node(_, _, R), M) :- R \\= empty, tree_max(R, M).",
                   "answer(teo)."]).

% =====================================================================
%  p4_3 -- INSERT INTO A SEARCH TREE
% =====================================================================

puzzle(p4_3, "THE ARCHIVE // RELEASE TREE", [
  say(wick, "To release a mind, the archive needs a RELEASE TREE: a second search tree holding the ids to let go. Nobody has ever written one. You'll have to build it."),
  say(wick, "In LOGOS you never change a tree. You build a NEW tree that is the old one plus the new id. in_order/2 is loaded, so you can check your work.")
]).

world(p4_3, [
  in_order(empty, []),
  (in_order(node(V, L, R), List) :- in_order(L, LL), in_order(R, RL), append(LL, [V|RL], List)),
  lanterns_ids([113, 52, 160, 441]),
  dynamic(insert/3), dynamic(build/2)
]).

puzzle_codex(p4_3, [c_insert]).

step(p4_3, 1, [
  "Write  insert(X, Tree, NewTree) :",
  "  - inserting X into empty gives node(X, empty, empty).",
  "  - if X is already the node's id, the tree stays the same.",
  "  - if X < V: the new tree has the same V and R, and X inserted into L.",
  "  - if X > V: same, but into R."
], tests([ t(insert(5, empty, T1), first(T1, node(5, empty, empty))),
           t(insert(3, node(5, empty, empty), T2), first(T2, node(5, node(3, empty, empty), empty))),
           t(insert(8, node(5, empty, empty), T3), first(T3, node(5, empty, node(8, empty, empty)))),
           t(insert(5, node(5, empty, empty), T4), all(T4, [node(5, empty, empty)])) ])).
hints(p4_3, 1, [
  "insert(X, empty, node(X, empty, empty)).   and   insert(X, node(X, L, R), node(X, L, R)).",
  "insert(X, node(V, L, R), node(V, L2, R)) :- X < V, insert(X, L, L2).",
  "insert(X, node(V, L, R), node(V, L, R2)) :- X > V, insert(X, R, R2)."
]).

step(p4_3, 2, [
  "Write  build(List, Tree) : insert every id of List, one after another, starting from empty. Use an accumulator holding the tree built so far:",
  "  build(List, Tree) :- build_acc(List, empty, Tree)."
], tests([ t((build([113, 52, 207], T1), in_order(T1, L1)), first(L1, [52, 113, 207])),
           t(build([], T2), first(T2, empty)),
           t(build([2, 1], T3), first(T3, node(2, node(1, empty, empty), empty))) ])).
hints(p4_3, 2, [
  "build_acc([], T, T).",
  "build_acc([X|Xs], Acc, T) :- insert(X, Acc, Acc2), build_acc(Xs, Acc2, T)."
]).

step(p4_3, 3, [
  "Build the release tree from lanterns_ids/1 and report its in-order list."
], answer([52, 113, 160, 441])).
hints(p4_3, 3, ["?- lanterns_ids(Ids), build(Ids, T), in_order(T, L)."]).

puzzle_outro(p4_3, [
  sys("RELEASE TREE ACCEPTED. 4 ENTRIES PENDING.")
]).

walkthrough(p4_3, ["code.", "insert(X, empty, node(X, empty, empty)).",
                   "insert(X, node(X, L, R), node(X, L, R)).",
                   "insert(X, node(V, L, R), node(V, L2, R)) :- X < V, insert(X, L, L2).",
                   "insert(X, node(V, L, R), node(V, L, R2)) :- X > V, insert(X, R, R2).",
                   "build(L, T) :- build_acc(L, empty, T).",
                   "build_acc([], T, T).",
                   "build_acc([X|Xs], Acc, T) :- insert(X, Acc, Acc2), build_acc(Xs, Acc2, T).",
                   "answer([52, 113, 160, 441])."]).

% =====================================================================
%  p4_4 -- PATHS WITH CYCLES
% =====================================================================

puzzle(p4_4, "SUBLEVEL 9 // CORRIDORS", [
  say(juno, "Ghost, I've got the sublevel blueprints. You need a way out from the vault to the roof shaft. But these corridors aren't the relay mesh -- they go BOTH ways, and they loop."),
  say(juno, "connected/2 is loaded: two rooms are connected if there's a corridor between them in either direction. And so is the route rule you wrote back at Pier 9, renamed naive_route/2. Watch what happens.")
]).

world(p4_4, [
  corridor(vault, hall_a),
  corridor(hall_a, hall_b),
  corridor(hall_b, vault),
  corridor(hall_a, dead_end),
  corridor(hall_b, shaft),
  corridor(shaft, roof),
  (connected(X, Y) :- corridor(X, Y)),
  (connected(X, Y) :- corridor(Y, X)),
  (naive_route(A, B) :- connected(A, B)),
  (naive_route(A, B) :- connected(A, C), naive_route(C, B)),
  dynamic(escape/3), dynamic(walk/4)
]).

puzzle_codex(p4_4, [c_cycles]).

step(p4_4, 1, [
  "Ask the old rule for a way out:",
  "  naive_route(vault, roof)."
], asked(naive_route(vault, roof))).
hints(p4_4, 1, ["Type:  naive_route(vault, roof)."]).
step_done(p4_4, 1, [
  say(juno, "It went vault -> hall_a -> hall_b -> vault -> hall_a -> ... round and round, forever, never trying the shaft. The relay mesh only went one way, so it never noticed. Here, it needs a MEMORY of where it's been.")
]).

step(p4_4, 2, [
  "Write  escape(From, To, Path) : Path is a list of rooms from From to To that never visits a room twice. Use a helper with a VISITED list:",
  "  escape(A, B, Path) :- walk(A, B, [A], Path).",
  "  - walk(B, B, Visited, Path): we're there. Visited holds the rooms in REVERSE order, so Path is Visited reversed (reverse/2 is built in).",
  "  - walk(A, B, Visited, Path): pick a room C connected to A that is NOT in Visited, and walk on from C with [C|Visited]."
], tests([ t(escape(vault, roof, _), true),
           t((escape(vault, roof, P1), P1 = [vault|_], last(P1, roof)), true),
           t((escape(vault, roof, P2), msort(P2, M2), sort(P2, S2), M2 == S2), true),
           t(escape(roof, nowhere, _), false),
           t((findall(P, escape(vault, roof, P), Ps), length(Ps, N)), first(N, 2)) ])).
hints(p4_4, 2, [
  "escape(A, B, Path) :- walk(A, B, [A], Path).",
  "walk(B, B, Visited, Path) :- reverse(Visited, Path).",
  "walk(A, B, Visited, Path) :- connected(A, C), \\+ member(C, Visited), walk(C, B, [C|Visited], Path)."
]).
step_done(p4_4, 2, [
  say(juno, "Same trick as the river-crossing puzzles: keep a list of where you've been, refuse to go back. Search that can't get lost.")
]).

step(p4_4, 3, [
  "Ask for every escape path from vault to roof. How many rooms are in the SHORTEST one (counting both ends)?"
], answer_num(4)).
hints(p4_4, 3, [
  "?- escape(vault, roof, P).  -- you'll see two paths.",
  "The short one is [vault, hall_b, shaft, roof]: 4 rooms."
]).

puzzle_outro(p4_4, [
  say(juno, "Vault, hall B, shaft, roof. I'll be on the roof with the van's winch. Don't be late.")
]).

walkthrough(p4_4, ["naive_route(vault, roof).", "code.",
                   "escape(A, B, Path) :- walk(A, B, [A], Path).",
                   "walk(B, B, Visited, Path) :- reverse(Visited, Path).",
                   "walk(A, B, Visited, Path) :- connected(A, C), \\+ member(C, Visited), walk(C, B, [C|Visited], Path).",
                   "?- escape(vault, roof, P).", "answer(4)."]).

% =====================================================================
%  p4_5 -- STATE-SPACE SEARCH
% =====================================================================

puzzle(p4_5, "SUBLEVEL 9 // THE TRANSMITTER", [
  say(wick, "The archive can broadcast us out onto the Exchange. But the transmitter is old, and it's fed by two capacitor banks: bank A holds 4 units of charge, bank B holds 3."),
  say(wick, "The carrier only opens at EXACTLY 2 units in bank A. Too much and it burns us. Too little and the signal dies. There's no gauge -- you can only fill a bank from the mains, drain a bank to ground, or pour one bank into the other until one is empty or the other is full."),
  say(wick, "That's a STATE SPACE. A state is state(A, B). A move takes one state to another. The deck already has a search, plan/3 -- the same visited-list search you just wrote. You only have to teach it the MOVES.")
]).

world(p4_5, [
  (plan(Start, Goal, Actions) :- search(Start, Goal, [Start], Actions)),
  (search(S, Goal, _, []) :- S = Goal),
  (search(S, Goal, Visited, [A|As]) :-
       move(S, S1, A), \+ memberchk(S1, Visited),
       search(S1, Goal, [S1|Visited], As)),
  dynamic(move/3)
]).

puzzle_codex(p4_5, [c_statespace]).

step(p4_5, 1, [
  "Write four moves as move(State, NewState, ActionName) rules:",
  "  fill_a  : A becomes 4 (only if A < 4)        fill_b  : B becomes 3 (only if B < 3)",
  "  empty_a : A becomes 0 (only if A > 0)        empty_b : B becomes 0 (only if B > 0)",
  "  move(state(A, B), state(4, B), fill_a) :- A < 4."
], tests([ t(move(state(0, 0), S1, fill_a), first(S1, state(4, 0))),
           t(move(state(1, 2), S2, fill_b), first(S2, state(1, 3))),
           t(move(state(3, 2), S3, empty_a), first(S3, state(0, 2))),
           t(move(state(3, 2), S4, empty_b), first(S4, state(3, 0))),
           t(move(state(4, 1), _, fill_a), false),
           t(move(state(0, 0), _, empty_a), false) ])).
hints(p4_5, 1, [
  "move(state(A, B), state(4, B), fill_a) :- A < 4.",
  "move(state(A, B), state(A, 3), fill_b) :- B < 3.",
  "move(state(A, B), state(0, B), empty_a) :- A > 0.",
  "move(state(A, B), state(A, 0), empty_b) :- B > 0."
]).

step(p4_5, 2, [
  "Now the pours. Pouring A into B moves T units, where T is the SMALLER of 'what A has' and 'the room left in B':",
  "  T is min(A, 3 - B)",
  "  pour_ab : only if A > 0 and B < 3.  New state: A - T, B + T.",
  "  pour_ba : the mirror image (room left in A is 4 - A)."
], tests([ t(move(state(4, 0), S1, pour_ab), first(S1, state(1, 3))),
           t(move(state(2, 0), S2, pour_ab), first(S2, state(0, 2))),
           t(move(state(1, 3), S3, pour_ba), first(S3, state(4, 0))),
           t(move(state(3, 3), S4, pour_ba), first(S4, state(4, 2))),
           t(move(state(0, 3), _, pour_ab), false) ])).
hints(p4_5, 2, [
  "move(state(A, B), state(A2, B2), pour_ab) :- A > 0, B < 3, T is min(A, 3 - B), A2 is A - T, B2 is B + T.",
  "move(state(A, B), state(A2, B2), pour_ba) :- B > 0, A < 4, T is min(B, 4 - A), A2 is A + T, B2 is B - T."
]).

step(p4_5, 3, [
  "Ask the deck for a plan from empty banks to exactly 2 units in bank A (bank B can be anything):",
  "  plan(state(0, 0), state(2, _), Actions)."
], solved_query(plan/3)).
hints(p4_5, 3, ["?- plan(state(0, 0), state(2, _), Actions)."]).

puzzle_outro(p4_5, [
  sys("BANK A: 2.0 UNITS. CARRIER OPEN."),
  say(wick, "...That's it. That's the door. Whenever you're ready.")
]).

walkthrough(p4_5, ["code.",
                   "move(state(A, B), state(4, B), fill_a) :- A < 4.",
                   "move(state(A, B), state(A, 3), fill_b) :- B < 3.",
                   "move(state(A, B), state(0, B), empty_a) :- A > 0.",
                   "move(state(A, B), state(A, 0), empty_b) :- B > 0.",
                   "move(state(A, B), state(A2, B2), pour_ab) :- A > 0, B < 3, T is min(A, 3 - B), A2 is A - T, B2 is B + T.",
                   "move(state(A, B), state(A2, B2), pour_ba) :- B > 0, A < 4, T is min(B, 4 - A), A2 is A + T, B2 is B - T.",
                   "?- plan(state(0, 0), state(2, _), Actions)."]).
