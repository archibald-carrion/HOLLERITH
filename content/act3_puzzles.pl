/*  act3_puzzles.pl -- ACT 3 netruns: working with lists, negation, cut.

    p3_1  last element, n-th element
    p3_2  removing every occurrence
    p3_3  negation as failure  \+
    p3_4  sets: intersection, union
    p3_5  the cut  !
    p3_6  findall/3, sort/2, length/2
*/

:- discontiguous puzzle/3, world/2, hidden/1, schema/2, step/4,
                 step_done/3, hints/3, puzzle_codex/2, puzzle_outro/2,
                 walkthrough/2.

% =====================================================================
%  p3_1 -- LAST & NTH
% =====================================================================

puzzle(p3_1, "OBSIDIAN TAPES // PATROL LOGS", [
  say(kestrel, "Obsidian patrol logs. Every guard in the Lighthouse, every stop they make, in order. Each log is a list."),
  say(kestrel, "You'll want to know where a patrol ENDS, and where it is at step N. Write the tools.")
]).

world(p3_1, [
  patrol(harlan,  [lobby, b1, b2, vault_stairs, b2, lobby]),
  patrol(okafor,  [roof, f40, f39, pneumatic_hub]),
  patrol(vasquez, [garage]),
  dynamic(last_of/2), dynamic(nth_of/3)
]).

puzzle_codex(p3_1, [c_last_nth]).

step(p3_1, 1, [
  "Write  last_of(List, X) : X is the last item of List.",
  "  - The last item of a one-item list [X] is X.",
  "  - Otherwise, the last item of [_|T] is the last item of T."
], tests([ t(last_of([a, b, c], X1), first(X1, c)),
           t(last_of([x], X2), first(X2, x)),
           t(last_of([], _), false),
           t(last_of([a, b], X3), all(X3, [b])) ])).
hints(p3_1, 1, [
  "last_of([X], X).",
  "last_of([_|T], X) :- last_of(T, X)."
]).

step(p3_1, 2, [
  "Write  nth_of(N, List, X) : X is item number N of List, counting from 1.",
  "  - Item 1 of [X|_] is X.",
  "  - For N > 1, item N of [_|T] is item N-1 of T."
], tests([ t(nth_of(1, [a, b, c], X1), first(X1, a)),
           t(nth_of(3, [a, b, c], X2), first(X2, c)),
           t(nth_of(4, [a, b, c], _), false),
           t(nth_of(2, [a, b, c], X3), all(X3, [b])) ])).
hints(p3_1, 2, [
  "nth_of(1, [X|_], X).",
  "nth_of(N, [_|T], X) :- N > 1, N1 is N - 1, nth_of(N1, T, X)."
]).

step(p3_1, 3, [
  "Where does okafor's patrol END? Report it with answer(...)."
], answer(pneumatic_hub)).
hints(p3_1, 3, ["?- patrol(okafor, P), last_of(P, X)."]).

step(p3_1, 4, [
  "What is harlan's 4th stop?"
], answer(vault_stairs)).
hints(p3_1, 4, ["?- patrol(harlan, P), nth_of(4, P, X)."]).

puzzle_outro(p3_1, [
  say(kestrel, "Okafor ends every round at the pneumatic hub on forty. Then she takes a cigarette break on the roof. Eleven minutes. Every night.")
]).

walkthrough(p3_1, ["code.", "last_of([X], X).", "last_of([_|T], X) :- last_of(T, X).",
                   "nth_of(1, [X|_], X).", "nth_of(N, [_|T], X) :- N > 1, N1 is N - 1, nth_of(N1, T, X).",
                   "?- patrol(okafor, P), last_of(P, X).", "answer(pneumatic_hub).",
                   "?- patrol(harlan, P), nth_of(4, P, X).", "answer(vault_stairs)."]).

% =====================================================================
%  p3_2 -- REMOVE ALL OCCURRENCES
% =====================================================================

puzzle(p3_2, "OBSIDIAN TAPES // ACCESS LOG", [
  say(juno, "Obsidian's access log. Ghost shows up three times -- the relay, the Test Pattern, the Spool Yards. I'm in there too. If they cross-check the log when we walk into the Lighthouse, we're done."),
  say(juno, "Write something that scrubs every copy of a name out of a list.")
]).

world(p3_2, [
  access_log([ghost, harlan, ghost, okafor, juno, ghost, harlan]),
  dynamic(scrub/3)
]).

puzzle_codex(p3_2, [c_remove]).

step(p3_2, 1, [
  "Write  scrub(X, List, Clean) : Clean is List with EVERY X removed. Three cases:",
  "  - scrubbing anything from [] gives [].",
  "  - if the head IS X, drop it and scrub the tail.",
  "  - if the head is NOT X (use \\=), keep it and scrub the tail."
], tests([ t(scrub(a, [a, b, a, c], R1), first(R1, [b, c])),
           t(scrub(z, [a, b], R2), first(R2, [a, b])),
           t(scrub(a, [], R3), first(R3, [])),
           t(scrub(a, [a, b, a], R4), all(R4, [[b]])) ])).
hints(p3_2, 1, [
  "scrub(_, [], []).",
  "scrub(X, [X|T], R) :- scrub(X, T, R).",
  "scrub(X, [H|T], [H|R]) :- H \\= X, scrub(X, T, R).",
  "If the last test shows extra answers like [a, b], your third clause is missing  H \\= X : on backtracking, Prolog tries it even when the head was X."
]).

step(p3_2, 2, [
  "Scrub BOTH ghost and juno from the access log, and report the clean log with answer([...])."
], answer([harlan, okafor, harlan])).
hints(p3_2, 2, [
  "Scrub twice: the output of the first scrub is the input of the second.",
  "?- access_log(L), scrub(ghost, L, L1), scrub(juno, L1, L2)."
]).

puzzle_outro(p3_2, [
  sys("ACCESS LOG REWRITTEN. 4 ENTRIES REMOVED."),
  say(juno, "Officially, we've never been anywhere. I love that for us.")
]).

walkthrough(p3_2, ["code.", "scrub(_, [], []).", "scrub(X, [X|T], R) :- scrub(X, T, R).",
                   "scrub(X, [H|T], [H|R]) :- H \\= X, scrub(X, T, R).",
                   "?- access_log(L), scrub(ghost, L, L1), scrub(juno, L1, L2).",
                   "answer([harlan, okafor, harlan])."]).

% =====================================================================
%  p3_3 -- NEGATION
% =====================================================================

puzzle(p3_3, "LIGHTHOUSE // DOOR ROSTER", [
  say(kestrel, "Door roster. The facts say which doors are guarded on which shift. We want the doors that AREN'T."),
  say(kestrel, "\\+ Goal means 'Goal cannot be proven'. It succeeds when Goal fails. That's negation in LOGOS -- 'not provable', not 'proven false'. Closed world, remember.")
]).

world(p3_3, [
  door(lobby_main), door(loading_bay), door(pneumatic_hub),
  door(roof_hatch), door(service_lift),
  shift(day), shift(night),
  guarded(lobby_main, day), guarded(lobby_main, night),
  guarded(loading_bay, day),
  guarded(roof_hatch, night),
  guarded(service_lift, day), guarded(service_lift, night),
  dynamic(unguarded/2), dynamic(always_guarded/1)
]).

puzzle_codex(p3_3, [c_negation]).

step(p3_3, 1, [
  "Which doors are NOT guarded at night? Pick a door first, THEN check that it can't be proven guarded."
], answers([loading_bay, pneumatic_hub], uses((\+)/1))).
hints(p3_3, 1, [
  "door(D), \\+ guarded(D, night).",
  "Order matters: if you write \\+ guarded(D, night) first, D is still unbound -- 'is there NO guarded door at night?' -- which is false."
]).

step(p3_3, 2, [
  "Write  unguarded(Door, Shift) : Door is a door, Shift is a shift, and the door is not guarded on that shift."
], tests([ t(unguarded(pneumatic_hub, day), true),
           t(unguarded(lobby_main, night), false),
           t(unguarded(D1, night), all(D1, [loading_bay, pneumatic_hub])),
           t(unguarded(loading_bay, S1), all(S1, [night])) ])).
hints(p3_3, 2, [
  "Generate first, then test: door(D), shift(S), then the negation.",
  "unguarded(D, S) :- door(D), shift(S), \\+ guarded(D, S)."
]).

step(p3_3, 3, [
  "Write  always_guarded(Door) : a door that is unguarded on NO shift. (Negate your own predicate.)"
], tests([ t(always_guarded(D), all(D, [lobby_main, service_lift])),
           t(always_guarded(pneumatic_hub), false) ])).
hints(p3_3, 3, [
  "A door D such that  unguarded(D, _)  can't be proven.",
  "always_guarded(D) :- door(D), \\+ unguarded(D, _)."
]).

puzzle_outro(p3_3, [
  say(kestrel, "Pneumatic hub. Never guarded, day or night. Nobody thinks a mail room is a door.")
]).

walkthrough(p3_3, ["door(D), \\+ guarded(D, night).", "code.",
                   "unguarded(D, S) :- door(D), shift(S), \\+ guarded(D, S).",
                   "always_guarded(D) :- door(D), \\+ unguarded(D, _)."]).

% =====================================================================
%  p3_4 -- SETS
% =====================================================================

puzzle(p3_4, "LIGHTHOUSE // KEYCARDS", [
  say(juno, "Three punch-card keys. Kestrel's real one, my forgery, and -- this is the creepy part -- an old Lantern card Mama kept in a cigar box for twenty years. Each card is a list of rooms it opens."),
  say(juno, "Treat the lists as SETS: what rooms do two cards share? What can all of them open together, with no repeats?"),
  sys("From now on you may use the library predicate  member/2  -- it's exactly your member_of/2.")
]).

world(p3_4, [
  card(kestrel,      [lobby_main, b1, b2, garage]),
  card(forgery,      [garage, b2, pneumatic_hub, loading_bay]),
  card(old_lantern,  [b2, vault_stairs, b1]),
  dynamic(common/3), dynamic(combine/3)
]).

puzzle_codex(p3_4, [c_sets]).

step(p3_4, 1, [
  "Write  common(A, B, C) : C holds the items of A that are ALSO in B (the intersection).",
  "  - common of [] and anything is [].",
  "  - if H is a member of B: keep H.",
  "  - if H is NOT a member of B: skip it."
], tests([ t((common([a, b, c, d], [d, b, x], C1), msort(C1, S1)), first(S1, [b, d])),
           t(common([a], [b], C2), first(C2, [])),
           t(common([], [a], C3), first(C3, [])),
           t((common([a, b], [b, a], C4), msort(C4, S4)), all(S4, [[a, b]])) ])).
hints(p3_4, 1, [
  "common([], _, []).",
  "common([H|T], B, [H|C]) :- member(H, B), common(T, B, C).",
  "common([H|T], B, C) :- \\+ member(H, B), common(T, B, C)."
]).

step(p3_4, 2, [
  "Write  combine(A, B, C) : the UNION of A and B, with no duplicates (assume A and B have none themselves).",
  "  - combine of [] and B is B.",
  "  - if H is already in B, skip it (B will provide it).",
  "  - otherwise keep H."
], tests([ t((combine([a, b], [b, c], C1), msort(C1, S1)), first(S1, [a, b, c])),
           t(combine([], [x], C2), first(C2, [x])),
           t((combine([a, b], [c], C3), msort(C3, S3)), all(S3, [[a, b, c]])) ])).
hints(p3_4, 2, [
  "combine([], B, B).",
  "combine([H|T], B, C) :- member(H, B), combine(T, B, C).",
  "combine([H|T], B, [H|C]) :- \\+ member(H, B), combine(T, B, C)."
]).

step(p3_4, 3, [
  "Which rooms can BOTH Kestrel's card and the forgery open? answer([...]) -- any order."
], answer_set([garage, b2])).
hints(p3_4, 3, ["?- card(kestrel, A), card(forgery, B), common(A, B, C)."]).

step(p3_4, 4, [
  "With ALL THREE cards together, how many DIFFERENT rooms can the crew open? Report the number."
], answer_num(7)).
hints(p3_4, 4, [
  "Combine the first two, then combine the result with the third. Then count -- length/2 is built in.",
  "?- card(kestrel, A), card(forgery, B), card(old_lantern, C), combine(A, B, AB), combine(AB, C, All), length(All, N)."
]).

puzzle_outro(p3_4, [
  say(juno, "Seven rooms, including vault_stairs. That old Lantern card still opens the stairs to sublevel nine. They never changed the lock."),
  say(mama, "Halcyon never changes anything that works.")
]).

walkthrough(p3_4, ["code.", "common([], _, []).",
                   "common([H|T], B, [H|C]) :- member(H, B), common(T, B, C).",
                   "common([H|T], B, C) :- \\+ member(H, B), common(T, B, C).",
                   "combine([], B, B).",
                   "combine([H|T], B, C) :- member(H, B), combine(T, B, C).",
                   "combine([H|T], B, [H|C]) :- \\+ member(H, B), combine(T, B, C).",
                   "answer([b2, garage]).", "answer(7)."]).

% =====================================================================
%  p3_5 -- CUT
% =====================================================================

puzzle(p3_5, "LIGHTHOUSE // SENSOR GRID", [
  say(kestrel, "Motion sensors. Each one reports a score, and Obsidian sorts scores into threat levels: 80 and up is critical, 50 and up is high, 20 and up is low, anything else is none."),
  say(kestrel, "Each score has exactly ONE level. If your code says a score of 85 is critical AND high AND low, the alarm panel locks up. You need the CUT.")
]).

world(p3_5, [
  readings([85, 12, 50, 64, 20]),
  dynamic(threat/2), dynamic(max_of/2)
]).

puzzle_codex(p3_5, [c_cut]).

step(p3_5, 1, [
  "Write  threat(Score, Level)  with four clauses, from highest to lowest, and a cut  !  at the end of each of the first three so that only ONE level is ever given.",
  "  threat(S, critical) :- S >= 80, !."
], tests([ t(threat(85, L1), all(L1, [critical])),
           t(threat(50, L2), all(L2, [high])),
           t(threat(20, L3), all(L3, [low])),
           t(threat(12, L4), all(L4, [none])) ])).
hints(p3_5, 1, [
  "The cut says: 'if you got this far, commit to this clause -- don't try the others'.",
  "threat(S, critical) :- S >= 80, !.   threat(S, high) :- S >= 50, !.   threat(S, low) :- S >= 20, !.   threat(_, none)."
]).

step(p3_5, 2, [
  "Kestrel just asked your panel  threat(85, none)  -- and it said true. Try it yourself:  ?- threat(85, none).  (with the ?- , or you'd be ADDING it as a fact). Then fix it.",
  "The problem: when Level is already given, the first clause's HEAD doesn't match (critical isn't none), so the cut is never reached, and the last clause happily says yes.",
  "Fix: in the first three clauses, use a variable in the head and unify it AFTER the cut:",
  "  threat(S, L) :- S >= 80, !, L = critical.",
  "(undo. or clear. your old clauses first.)"
], tests([ t(threat(85, none), false),
           t(threat(85, high), false),
           t(threat(85, critical), true),
           t(threat(64, L1), all(L1, [high])),
           t(threat(3, L2), all(L2, [none])) ])).
hints(p3_5, 2, [
  "Type  clear.  then re-enter all four clauses in the new style.",
  "threat(S, L) :- S >= 80, !, L = critical.   threat(S, L) :- S >= 50, !, L = high.   threat(S, L) :- S >= 20, !, L = low.   threat(_, none)."
]).
step_done(p3_5, 2, [
  say(kestrel, "That's the rule with cuts: get to the cut FIRST, then commit to the answer. Otherwise the cut can be skipped -- and so can your logic.")
]).

step(p3_5, 3, [
  "Write  max_of(List, Max)  with an accumulator holding the biggest number seen so far:",
  "  max_of([H|T], M) :- max_acc(T, H, M).",
  "  - max_acc([], Best, Best).",
  "  - if H > Best: continue with H as the new best (and cut).",
  "  - otherwise: continue with the same best."
], tests([ t(max_of([3, 9, 2], M1), first(M1, 9)),
           t(max_of([5], M2), first(M2, 5)),
           t(max_of([], _), false),
           t(max_of([1, 7, 7, 3], M3), all(M3, [7])) ])).
hints(p3_5, 3, [
  "max_acc([], Best, Best).",
  "max_acc([H|T], Best, M) :- H > Best, !, max_acc(T, H, M).",
  "max_acc([_|T], Best, M) :- max_acc(T, Best, M)."
]).

step(p3_5, 4, [
  "What is the threat level of the HIGHEST reading in readings/1?"
], answer(critical)).
hints(p3_5, 4, ["?- readings(R), max_of(R, M), threat(M, L)."]).

puzzle_outro(p3_5, [
  sys("SENSOR PANEL: STABLE. 1 CRITICAL ZONE: LOBBY."),
  say(kestrel, "Lobby's hot. So we don't use the lobby.")
]).

walkthrough(p3_5, ["code.",
                   "threat(S, critical) :- S >= 80, !.", "threat(S, high) :- S >= 50, !.",
                   "threat(S, low) :- S >= 20, !.", "threat(_, none).",
                   "clear.",
                   "threat(S, L) :- S >= 80, !, L = critical.", "threat(S, L) :- S >= 50, !, L = high.",
                   "threat(S, L) :- S >= 20, !, L = low.", "threat(_, none).",
                   "max_of([H|T], M) :- max_acc(T, H, M).", "max_acc([], B, B).",
                   "max_acc([H|T], B, M) :- H > B, !, max_acc(T, H, M).",
                   "max_acc([_|T], B, M) :- max_acc(T, B, M).",
                   "answer(critical)."]).

% =====================================================================
%  p3_6 -- FINDALL & SORT
% =====================================================================

puzzle(p3_6, "LIGHTHOUSE // STAFF ROSTER", [
  say(juno, "Night roster for the Lighthouse. Who's on which floor. We need the answers as LISTS -- every name on a floor, sorted, counted."),
  say(juno, "findall(Template, Goal, List) collects every solution of Goal into a list. It's the tool that turns 'many answers' into 'one list'.")
]).

world(p3_6, [
  on_floor(harlan, lobby), on_floor(okafor, f40), on_floor(ito, f40),
  on_floor(vasquez, b2), on_floor(reyes, lobby), on_floor(chen, f40),
  on_floor(adler, b2), on_floor(novak, lobby),
  dynamic(staff_on/2), dynamic(headcount/2)
]).

puzzle_codex(p3_6, [c_findall]).

step(p3_6, 1, [
  "Collect everyone on floor f40 into one list:",
  "  findall(X, on_floor(X, f40), L)."
], answers([[okafor, ito, chen]], uses(findall/3))).
hints(p3_6, 1, ["Type:  findall(X, on_floor(X, f40), L)."]).

step(p3_6, 2, [
  "Write  staff_on(Floor, Names) : Names is the SORTED list of people on Floor. Use findall/3, then sort/2."
], tests([ t(staff_on(f40, N1), first(N1, [chen, ito, okafor])),
           t(staff_on(lobby, N2), first(N2, [harlan, novak, reyes])),
           t(staff_on(roof, N3), first(N3, [])) ])).
hints(p3_6, 2, [
  "findall gives an unsorted list; sort(List, Sorted) sorts it (and removes duplicates).",
  "staff_on(F, Names) :- findall(X, on_floor(X, F), L), sort(L, Names)."
]).

step(p3_6, 3, [
  "Write  headcount(Floor, N) : how many people are on Floor. (length/2 is built in.)"
], tests([ t(headcount(lobby, N1), first(N1, 3)),
           t(headcount(b2, N2), first(N2, 2)),
           t(headcount(roof, N3), first(N3, 0)) ])).
hints(p3_6, 3, ["headcount(F, N) :- findall(X, on_floor(X, F), L), length(L, N)."]).

step(p3_6, 4, [
  "Which FLOORS have anybody on them? Collect every floor with findall, then remove the duplicates with sort."
], answers([[b2, f40, lobby]], uses(sort/2))).
hints(p3_6, 4, ["?- findall(F, on_floor(_, F), Fs), sort(Fs, Floors)."]).

step(p3_6, 5, [
  "Which floor has the FEWEST people? Report it with answer(...)."
], answer(b2)).
hints(p3_6, 5, [
  "Careful: ?- headcount(F, N). with F unbound counts EVERYONE -- inside findall, F stays a variable and matches every floor. Give F a value first.",
  "?- member(F, [b2, f40, lobby]), headcount(F, N)."
]).

puzzle_outro(p3_6, [
  say(juno, "Two people on b2, and the vault stairs are on b2. Kestrel can get one of them reassigned. That leaves one."),
  say(kestrel, "Adler. She's nineteen, and she sleeps on shift. I'll handle Adler.")
]).

walkthrough(p3_6, ["findall(X, on_floor(X, f40), L).", "code.",
                   "staff_on(F, Names) :- findall(X, on_floor(X, F), L), sort(L, Names).",
                   "headcount(F, N) :- findall(X, on_floor(X, F), L), length(L, N).",
                   "?- findall(F, on_floor(_, F), Fs), sort(Fs, Floors).",
                   "answer(b2)."]).
