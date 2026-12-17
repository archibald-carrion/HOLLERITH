/*  dlc2_abacus.pl -- SIDE JOB 2: THE ABACUS
    How Prolog actually runs: SLD trees, order, the cut, SLDNF, theory.

    d2_1  reading an SLD tree: resolvents, unifiers, success and failure
    d2_2  clause/goal order, infinite branches, why Prolog isn't complete
    d2_3  the cut in the tree (a program like the exam's s/2)
    d2_4  negation as failure: SLDNF trees and floundering
    d2_5  theory: sound, complete, definite clauses, sorts, occurs check
*/

:- encoding(utf8).
:- discontiguous puzzle/3, world/2, hidden/1, schema/2, step/4,
                 step_done/3, hints/3, puzzle_codex/2, puzzle_outro/2,
                 walkthrough/2.

speaker(hesketh, "OLD HESKETH").
speaker(abacus,  "THE ABACUS").

dlc(abacus, "THE ABACUS",
    "A LOGOS engine stuck in a loop. Learn to draw SLD and SLDNF trees.",
    [d2_1, d2_2, d2_3, d2_4, d2_5]).

dlc_intro(abacus, [
  "Under the Exchange's oldest switching hall there's a room nobody rents. Inside: one LOGOS engine, the first ever built, nicknamed the Abacus. And one old man, asleep in a chair next to it with a soldering iron still warm in his hand.",
  say(hesketh, "Hm? Oh. A visitor. Hesketh. I built half of this thing, back when your Mama Static was still in school."),
  say(hesketh, "Everybody in this city talks to LOGOS engines. Nobody knows what goes on inside them. They think the engine is clever. It isn't. It SEARCHES. Very fast, very stupidly, always in the same order."),
  say(hesketh, "Two things live inside it, and people mix them up. First, a RULE: SLD resolution. Take the leftmost goal, unify it with a clause head, swap it for that clause's body. Apply that rule with every clause that fits and you get a tree of possibilities -- the SLD tree. The rule BUILDS the tree; it doesn't care how you walk it."),
  say(hesketh, "Second, a STRATEGY: how the engine walks that tree. Depth-first, left to right, back up when stuck. That part isn't logic -- it's a choice somebody made to save valves. And that choice is where all the trouble comes from."),
  say(hesketh, "The Abacus has started hanging on certain questions. I can fix it, but my eyes aren't what they were. I need someone who can draw what it's doing -- the whole tree, branch by branch."),
  say(hesketh, "I wired a drawing command into your terminal. Type  sld(Goal).  and the Abacus will show you every step it takes. Let's start simple.")
]).

dlc_outro(abacus, [
  say(hesketh, "There. It's not hanging anymore. The questions it chokes on, we know WHY it chokes now."),
  "The Abacus's relays settle into a steady rhythm. On the panel, a lamp you've never seen lit before glows green: IDLE.",
  say(hesketh, "Remember what you saw. The engine picks the leftmost goal, tries the clauses top to bottom, goes deep before it goes wide. Every surprise Prolog will ever give you comes from those three rules."),
  say(hesketh, "And when someone tells you LOGOS is 'logic', ask them about the branch on the left that never ends.")
]).

% =====================================================================
%  d2_1 -- READING AN SLD TREE
% =====================================================================

puzzle(d2_1, "THE ABACUS // ONE STEP AT A TIME", [
  say(hesketh, "A small family database. abuelo(X, Z) -- X is the grandfather of Z -- if X is the father of some Y, and Y is the father of Z."),
  say(hesketh, "When you ask a question, the engine keeps a list of goals still to prove. We call it the RESOLVENT. Every step, it takes the LEFTMOST goal, finds a clause whose head unifies with it, and replaces the goal by that clause's body."),
  say(hesketh, "That step is SLD resolution. Each clause that fits the selected goal gives one branch, so the steps grow a tree."),
  say(hesketh, "When the resolvent is empty: success, an answer. When the leftmost goal matches no clause: failure. Backtracking -- going back up to try the next branch -- is the engine's search strategy, not part of the rule.")
]).

world(d2_1, [
  src("padre(juan, ana)."),
  src("padre(juan, luis)."),
  src("padre(luis, eva)."),
  src("abuelo(X, Z) :- padre(X, Y), padre(Y, Z).")
]).

puzzle_codex(d2_1, [c_sld]).

step(d2_1, 1, [
  "Draw the tree for the question 'who is juan the grandfather of?':",
  "  sld(abuelo(juan, Z)).",
  "Read it slowly: each [n] line is a resolvent, each branch says which clause was used and the unifier θ."
], drew_tree(abuelo(juan, _))).
hints(d2_1, 1, ["Type:  sld(abuelo(juan, Z))."]).
step_done(d2_1, 1, [
  say(hesketh, "See the renaming? The clause's variables became X_1, Y_1, Z_1 -- fresh copies, so they can't clash with yours. Real Prolog does the same thing behind your back.")
]).

step(d2_1, 2, [
  "How many FAILURE leaves (✗) does that tree have?  answer(N)."
], answer_num(1)).
hints(d2_1, 2, [
  "Look for the lines with ✗. One branch tries Y = ana -- does ana have any children in the database?",
  "Type:  answer(1)."
]).
step_done(d2_1, 2, [
  say(hesketh, "padre(ana, Z): ana isn't anyone's father here, so no clause matches. Dead end. The engine backs up to the last choice -- which father-clause to use for padre(juan, Y) -- and tries the next one.")
]).

step(d2_1, 3, [
  "Now a question with several answers. Draw  sld(padre(juan, H)).  and count the SUCCESS leaves (□).",
  "answer(N)."
], answer_num(2)).
hints(d2_1, 3, [
  "Type  sld(padre(juan, H)).  -- every □ is one answer.",
  "Type:  answer(2)."
]).
step_done(d2_1, 3, [
  say(hesketh, "Two clauses match padre(juan, H), so the root has two children. Left first: H = ana. Then, on backtracking, H = luis. The third clause, padre(luis, eva), doesn't match at all, so it isn't even a branch.")
]).

puzzle_outro(d2_1, [
  say(hesketh, "That's all the engine ever does. Select, unify, replace. Back up when stuck. Now let's see it get stuck for real.")
]).

walkthrough(d2_1, ["sld(abuelo(juan, Z)).", "answer(1).", "sld(padre(juan, H)).", "answer(2)."]).

% =====================================================================
%  d2_2 -- ORDER AND INFINITE BRANCHES
% =====================================================================

puzzle(d2_2, "THE ABACUS // ORDER MATTERS", [
  say(hesketh, "Here's the question that hangs the Abacus. Three nodes in a line: a, b, c. Two ways of writing 'there's a path'."),
  say(hesketh, "camino/2 is the way you learned. camino2/2 is how some tired engineer wrote it at three in the morning. Logically they say the SAME thing.")
]).

world(d2_2, [
  src("conn(a, b)."),
  src("conn(b, c)."),
  src("camino(X, Y) :- conn(X, Y)."),
  src("camino(X, Y) :- conn(X, Z), camino(Z, Y)."),
  src("camino2(X, Y) :- camino2(X, Z), conn(Z, Y)."),
  src("camino2(X, Y) :- conn(X, Y)."),
  dynamic(camino3/2)
]).

puzzle_codex(d2_2, [c_order]).

step(d2_2, 1, [
  "Draw the good one first:  sld(camino(a, c)).",
  "How many success leaves?  answer(N)."
], answer_num(1)).
hints(d2_2, 1, [
  "Type  sld(camino(a, c)).  and count the □ lines.",
  "Type:  answer(1)."
]).

step(d2_2, 2, [
  "Now the tired engineer's version. Give the drawing a small depth limit (the second argument), or it gets very wide:",
  "  sld(camino2(a, c), 6).",
  "The leftmost branch keeps calling camino2 before doing any work. The drawing stops it at the depth limit -- the real engine would go on forever.",
  "Look to the RIGHT of that branch. Does the SLD tree contain a success leaf at all?  answer(yes).  or  answer(no)."
], answer(yes)).
hints(d2_2, 2, [
  "Type  sld(camino2(a, c), 6).  and look for a □ line further down, to the right of the infinite branch.",
  "Look at the summary under the tree: it counts success leaves that exist but that Prolog never reaches.",
  "Type:  answer(yes)."
]).
step_done(d2_2, 2, [
  say(hesketh, "Yes. The answer IS in the tree. SLD resolution, as mathematics, finds it: the tree has a success branch."),
  say(hesketh, "But the engine searches depth-first. It dives into the leftmost branch, which never ends, and never comes back to look right. Try it yourself: ask  camino2(a, c).  as a normal query.")
]).

step(d2_2, 3, [
  "Ask the real engine:  camino2(a, c).",
  "Does Prolog answer it?  answer(yes).  or  answer(no)."
], answer(no)).
hints(d2_2, 3, [
  "Run  camino2(a, c).  -- the deck kills it after a moment.",
  "Type:  answer(no)."
]).
step_done(d2_2, 3, [
  say(hesketh, "That's the difference between the METHOD and the MACHINE. SLD resolution is complete: every answer is on some branch. Prolog, which walks the tree depth-first, is NOT complete: an infinite branch on the left hides everything to its right.")
]).

step(d2_2, 4, [
  "Fix it. Write  camino3(X, Y)  so that it answers BOTH  camino3(a, c)  (true) and  camino3(c, a)  (false) without looping.",
  "Use only conn/2 and camino3/2 -- and think about which goal goes first."
], tests([ t(camino3(a, c), true),
           t(camino3(a, b), true),
           t(camino3(c, a), false),
           t(camino3(a, W), all(W, [b, c])) ])).
hints(d2_2, 4, [
  "Base case first: a direct connection. Then a recursive clause that takes ONE conn step BEFORE calling camino3.",
  "Just swapping camino2's clauses isn't enough: it finds camino3(a, c), but camino3(c, a) -- which must FAIL -- loops forever. Draw it with sld to see.",
  "camino3(X, Y) :- conn(X, Y).",
  "camino3(X, Y) :- conn(X, Z), camino3(Z, Y)."
]).

puzzle_outro(d2_2, [
  say(hesketh, "Same logic, different order, and one version runs while the other hangs forever. The engine isn't doing logic. It's doing a SEARCH that you lay out for it.")
]).

walkthrough(d2_2, ["sld(camino(a, c)).", "answer(1).", "sld(camino2(a, c), 6).", "answer(yes).",
                   "camino2(a, c).", "answer(no).", "code.",
                   "camino3(X, Y) :- conn(X, Y).",
                   "camino3(X, Y) :- conn(X, Z), camino3(Z, Y)."]).

% =====================================================================
%  d2_3 -- THE CUT IN THE TREE
% =====================================================================

puzzle(d2_3, "THE ABACUS // THE CUT", [
  say(hesketh, "This one's from a university exam. Engineers used to sit it to get their LOGOS licence. I still have the paper."),
  say(hesketh, "s(N, F) computes something from N, counting down to 0. Note the cut in the first clause. Your job: draw the tree, and see exactly what that ! throws away."),
  say(hesketh, "s_sin_corte/2 is the same program WITHOUT the cut. Keep it in mind.")
]).

world(d2_3, [
  src("maxnumber(10)."),
  src("s(0, 1) :- !."),
  src("s(N, F) :- maxnumber(Limit), N =< Limit, N1 is N - 1, s(N1, F1), F is 2*F1 + 1."),
  src("s_sin_corte(0, 1)."),
  src("s_sin_corte(N, F) :- maxnumber(Limit), N =< Limit, N1 is N - 1, s_sin_corte(N1, F1), F is 2*F1 + 1.")
]).

puzzle_codex(d2_3, [c_cut_tree]).

step(d2_3, 1, [
  "Draw the tree:  sld(s(3, F)).",
  "Follow it down: s(3) needs s(2), which needs s(1), which needs s(0). Then read the answer at the success leaf.",
  "What is F?  answer(N)."
], answer_num(15)).
hints(d2_3, 1, [
  "Type  sld(s(3, F)).  -- the answer is on the □ line.",
  "s(0) = 1, then F = 2*F1 + 1 three times: 3, 7, 15.",
  "Type:  answer(15)."
]).

step(d2_3, 2, [
  "Find the ✂ lines in that tree. How many branches did the cut prune?  answer(N)."
], answer_num(1)).
hints(d2_3, 2, [
  "Look at the node where s(0, F1_...) was selected. Clause 1 matched and ran its cut. What happened to clause 2 there?",
  "For s(3), s(2) and s(1), clause 1 doesn't even match (3 isn't 0), so no cut runs there.",
  "Type:  answer(1)."
]).

step(d2_3, 3, [
  "Now without the cut:  sld(s_sin_corte(3, F), 25).",
  "The first answer is the same. But after it, Prolog backtracks into clause 2 for s_sin_corte(0, ...). What happens then?",
  "answer(stops).  or  answer(loops)."
], answer(loops)).
hints(d2_3, 3, [
  "Clause 2 with N = 0: 0 =< 10 is true, N1 = -1, then s_sin_corte(-1, ...), then -2... Does N =< 10 ever become false?",
  "Type:  answer(loops)."
]).
step_done(d2_3, 3, [
  say(hesketh, "Counting down from 0 forever: -1, -2, -3... every one of them is =< 10. The cut isn't decoration here. It's what makes the program terminate after its answer. A RED cut: remove it, and the program behaves differently.")
]).

step(d2_3, 4, [
  "Last trap from the exam. Draw  sld(s(X, F)).  -- with X unknown.",
  "How many answers does Prolog give?  answer(N)."
], answer_num(1)).
hints(d2_3, 4, [
  "Clause 1, s(0, 1), unifies with s(X, F): X = 0, F = 1. Then its cut runs. What does that do to clause 2?",
  "Type:  answer(1)."
]).
step_done(d2_3, 4, [
  say(hesketh, "One answer: X = 0, F = 1. The cut prunes clause 2, so Prolog never even tries s(X, F) with the second clause."),
  say(hesketh, "And a good thing too. Clause 2 with X unbound would reach  X =< Limit  with X still a variable -- an INSTANTIATION ERROR. Comparisons need values on both sides. Try  sld(s_sin_corte(X, F)).  if you want to watch it blow up.")
]).

puzzle_outro(d2_3, [
  say(hesketh, "Exam questions about cuts are always the same question: what does the tree look like with the cut, and what does it look like without. Now you can draw both.")
]).

walkthrough(d2_3, ["sld(s(3, F)).", "answer(15).", "answer(1).",
                   "sld(s_sin_corte(3, F), 25).", "answer(loops).",
                   "sld(s(X, F)).", "answer(1)."]).

% =====================================================================
%  d2_4 -- NEGATION AS FAILURE
% =====================================================================

puzzle(d2_4, "THE ABACUS // NEGATION AS FAILURE", [
  say(hesketh, "The Abacus can't prove that something is false. It can only fail to prove that it's true. That's what not/1 and \\+ do: 'not provable'."),
  say(hesketh, "In the tree, the engine handles not(G) by building a whole separate tree for G. Proof found? Then not(G) fails. Every branch fails? Then not(G) succeeds. SLD plus that rule is called SLDNF."),
  say(hesketh, "Here's another exam program. Small, but it has a nasty surprise in it.")
]).

world(d2_4, [
  src("p(X) :- not(q(X))."),
  src("p(j)."),
  src("p(s)."),
  src("q(a)."),
  src("persona(a)."), src("persona(b)."), src("persona(j)."),
  dynamic(p_seguro/1)
]).

puzzle_codex(d2_4, [c_sldnf]).

step(d2_4, 1, [
  "Draw the tree for  sld(q(X)).  Which clauses of p take part in it?",
  "How many answers does ?- q(X) have?  answer(N)."
], answer_num(1)).
hints(d2_4, 1, [
  "The query is about q, not p. Only clauses for q can be used. How many are there?",
  "Type:  answer(1)."
]).
step_done(d2_4, 1, [
  say(hesketh, "One node, one branch, X = a. The p clauses don't matter at all: the engine only looks at clauses whose head can unify with the selected goal. Exams like to bury a simple question in a big program.")
]).

step(d2_4, 2, [
  "Now  sld(p(j)).  The first clause selects not(q(j)): look at the separate NAF tree drawn with ┆.",
  "How many times does ?- p(j) succeed (count the □ leaves)?  answer(N)."
], answer_num(2)).
hints(d2_4, 2, [
  "Clause 1: not(q(j)). The NAF tree for q(j) fails (q(j) isn't a fact), so not(q(j)) succeeds. That's one □. Then clause 2: p(j) is a fact.",
  "Type:  answer(2)."
]).

step(d2_4, 3, [
  "Now the nasty one:  sld(p(X)).",
  "Clause 1 selects not(q(X)) with X STILL FREE. Watch the NAF tree.",
  "Then ask the real engine  p(X).  and see which X it gives."
], answers([j, s], uses(p/1))).
hints(d2_4, 3, [
  "q(X) with X free succeeds (X = a), so not(q(X)) FAILS. The first clause gives nothing at all.",
  "Type:  p(X)."
]).
step_done(d2_4, 3, [
  say(hesketh, "Only j and s. But think about it logically: q(b) isn't provable, so 'p(b) :- not(q(b))' should make p(b) true. The engine never says so."),
  say(hesketh, "That's FLOUNDERING. SLDNF is only correct when the negated goal is GROUND -- no free variables -- at the moment it's selected. Prolog doesn't check. It just quietly gives you fewer answers.")
]).

step(d2_4, 4, [
  "Write  p_seguro(X) : X is a persona for whom q(X) can't be proven.",
  "Make sure the negation only ever sees a GROUND goal."
], tests([ t(p_seguro(X), all(X, [b, j])),
           t(p_seguro(a), false),
           t(p_seguro(b), true) ])).
hints(d2_4, 4, [
  "Generate first, then negate: give X a value with persona(X), THEN check \\+ q(X).",
  "p_seguro(X) :- persona(X), \\+ q(X)."
]).

puzzle_outro(d2_4, [
  say(hesketh, "Generate, then test. Negation goes LAST, when everything it looks at has a value. You knew that already from the door rosters -- now you know why, down to the tree.")
]).

walkthrough(d2_4, ["sld(q(X)).", "answer(1).", "sld(p(j)).", "answer(2).",
                   "sld(p(X)).", "p(X).", "code.",
                   "p_seguro(X) :- persona(X), \\+ q(X)."]).

% =====================================================================
%  d2_5 -- THEORY
% =====================================================================

puzzle(d2_5, "THE ABACUS // THE LICENCE EXAM", [
  say(hesketh, "Last thing. The licence exam had a theory section. Questions about the engine itself, not about programs. Most engineers failed it."),
  say(hesketh, "I'll read you statements. You tell me true or false: answer(true). or answer(false). Read the codex page 'Logic theory' first if you like -- I'll wait."),
  say(hesketh, "And you can run queries in between. Some of these you can TEST.")
]).

world(d2_5, []).

puzzle_codex(d2_5, [c_theory]).

step(d2_5, 1, [
  "Statement: \"SLD resolution is SOUND: every answer it computes is a logical consequence of the program.\"",
  "answer(true).  or  answer(false)."
], answer(true)).
hints(d2_5, 1, [
  "Sound = it never gives a wrong answer. Each SLD step is a valid resolution step in logic.",
  "Type:  answer(true)."
]).

step(d2_5, 2, [
  "Statement: \"SLD resolution is COMPLETE for definite programs: every answer that follows from the program is on some branch of the SLD tree.\"",
  "Think back to camino2: was the answer in the tree?"
], answer(true)).
hints(d2_5, 2, [
  "The camino2 tree DID contain a success leaf. The method itself doesn't lose answers.",
  "Type:  answer(true)."
]).

step(d2_5, 3, [
  "Statement: \"Prolog is complete, because it searches the SLD tree depth-first.\""
], answer(false)).
hints(d2_5, 3, [
  "Depth-first search is exactly what LOSES completeness: an infinite branch on the left hides the answers on its right.",
  "Type:  answer(false)."
]).
step_done(d2_5, 3, [
  say(hesketh, "False. Depth-first is fast and needs little memory, which is why the engine uses it. It is also why the engine is incomplete. Breadth-first search would be complete, and hopelessly slow.")
]).

step(d2_5, 4, [
  "Now test something. Ask:  X = f(X).",
  "Logically, no finite term X equals f(X). Does Prolog's = say yes anyway?  answer(yes).  or  answer(no)."
], answer(yes)).
hints(d2_5, 4, [
  "Run  X = f(X).  -- then compare with  unify_with_occurs_check(X, f(X)).",
  "Type:  answer(yes)."
]).
step_done(d2_5, 4, [
  say(hesketh, "It succeeds, and builds a cyclic term. Real unification has an OCCURS CHECK: you can't bind X to a term containing X. Prolog skips it for speed. unify_with_occurs_check/2 does it properly and fails."),
  say(hesketh, "So, strictly, Prolog isn't even perfectly sound. Exams usually summarise it anyway as 'Prolog is sound but not complete' -- now you know the fine print.")
]).

step(d2_5, 5, [
  "Statement: \"Prolog uses a restricted form of first-order predicate logic called definite clauses (Horn clauses with exactly one positive literal).\""
], answer(true)).
hints(d2_5, 5, [
  "Every fact is  h.  and every rule is  h :- b1, ..., bn.  -- exactly one head each time.",
  "Type:  answer(true)."
]).

step(d2_5, 6, [
  "Statement: \"Prolog does not use negation as failure.\""
], answer(false)).
hints(d2_5, 6, [
  "What did \\+ and not/1 do in the last netrun?",
  "Type:  answer(false)."
]).

step(d2_5, 7, [
  "Statement: \"Prolog is a SORTED logic: every variable has a declared type.\"",
  "(Think about the Census Hall: who checked whether a value was a number?)"
], answer(false)).
hints(d2_5, 7, [
  "Prolog variables can hold anything; you check types yourself with number/1, atom/1...",
  "Type:  answer(false)."
]).

step(d2_5, 8, [
  "Statement: \"If a Prolog program derives r, then r is a logical consequence of the program.\"",
  "(Not 'r is true in the real world' -- a consequence of the program's clauses.)"
], answer(true)).
hints(d2_5, 8, [
  "That's soundness again, applied to one derived fact (with the occurs-check fine print).",
  "Type:  answer(true)."
]).
step_done(d2_5, 8, [
  say(hesketh, "True: r holds in every model of the program. Careful with wording, though. 'r is true' in some absolute sense? Only if your program describes the world correctly. The engine proves things FROM the program, nothing more.")
]).

puzzle_outro(d2_5, [
  sys("LICENCE EXAMINATION: PASSED"),
  say(hesketh, "Ha! You'd have got your licence. Most of my year didn't.")
]).

walkthrough(d2_5, ["answer(true).", "answer(true).", "answer(false).",
                   "X = f(X).", "answer(yes).",
                   "answer(true).", "answer(false).", "answer(false).", "answer(true)."]).
