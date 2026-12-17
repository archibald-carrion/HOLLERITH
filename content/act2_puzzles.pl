/*  act2_puzzles.pl -- ACT 2 netruns: structures, arithmetic, lists.

    p2_1  compound terms, nested patterns, = (unification)
    p2_2  arithmetic: is, comparison
    p2_3  recursion on numbers
    p2_4  lists: [H|T]
    p2_5  recursion on lists (count, total)
    p2_6  membership
    p2_7  append (splice)
    p2_8  reverse, naive and with an accumulator
*/

:- discontiguous puzzle/3, world/2, hidden/1, schema/2, step/4,
                 step_done/3, hints/3, puzzle_codex/2, puzzle_outro/2,
                 walkthrough/2.

% =====================================================================
%  p2_1 -- COMPOUND TERMS
% =====================================================================

puzzle(p2_1, "LATTICE SHARD // MEMORY RECORDS", [
  say(mama, "The shard doesn't store memories like we do. It stores RECORDS. And records in LOGOS aren't flat facts -- they're STRUCTURES. Terms inside terms."),
  "  memory(m3, event(raid, date(2059, 10, 31), place(lighthouse))).",
  say(mama, "event(...) is a COMPOUND TERM: a name with arguments, just like a fact, but used as DATA inside another fact. date(2059, 10, 31) is another one, inside that. Boxes inside boxes."),
  say(mama, "You can match against the inside of a box with a pattern. Go on. Read her.")
]).

world(p2_1, [
  memory(m1, event(birth,      date(2033, 6, 12),  place(the_stacks))),
  memory(m2, event(first_run,  date(2049, 3, 3),   place(test_pattern))),
  memory(m3, event(raid,       date(2059, 10, 31), place(lighthouse))),
  memory(m4, event(capture,    date(2059, 10, 31), place(sublevel_9))),
  memory(m5, event(recording,  date(2059, 11, 2),  place(sublevel_9))),
  memory(m6, event(transfer,   date(2078, 1, 15),  place(relay_9))),
  dynamic(happened/2)
]).

puzzle_codex(p2_1, [c_terms]).

step(p2_1, 1, [
  "Which memories took place at sublevel_9? Write a pattern that matches the whole record but fixes the place, e.g.",
  "  memory(M, event(_, _, place(sublevel_9)))."
], answers([m4, m5], uses(memory/2))).
hints(p2_1, 1, [
  "The record is memory(Id, event(What, When, Where)). Put variables or _ where you don't care, and place(sublevel_9) where you do.",
  "Type:  memory(M, event(_, _, place(sublevel_9)))."
]).

step(p2_1, 2, [
  "In what YEAR was the raid? Dig the year out of the date with a pattern, then report it:  answer(Year)."
], answer_num(2059)).
hints(p2_1, 2, [
  "Pattern for a date: date(Y, _, _). Put it in the second slot of the event, and raid in the first.",
  "Ask  memory(_, event(raid, date(Y, _, _), _)).  then type  answer(2059)."
]).

step(p2_1, 3, [
  "The = sign in Prolog doesn't calculate and doesn't assign. It UNIFIES: it makes two terms identical by filling in variables on BOTH sides. Try:",
  "  date(Y, 10, D) = date(2059, M, 31)."
], asked(date(_, 10, _) = date(2059, _, 31))).
step_done(p2_1, 3, [
  say(mama, "Y, M and D all got filled in, from both sides at once. Same name, same number of arguments, and every argument matches -- that's unification.")
]).
hints(p2_1, 3, ["Type it exactly:  date(Y, 10, D) = date(2059, M, 31)."]).

step(p2_1, 4, [
  "Now try two dates that can't be made equal:",
  "  date(2059, 10, 31) = date(2059, 11, 2)."
], asked(date(2059, 10, 31) = date(2059, 11, 2))).
step_done(p2_1, 4, [
  say(mama, "false. 10 isn't 11, and no variable can fix that.")
]).
hints(p2_1, 4, ["Type:  date(2059, 10, 31) = date(2059, 11, 2)."]).

step(p2_1, 5, [
  "Write a rule  happened(What, Year) : event What happened in Year. It should dig into the memory records, so  happened(raid, Y)  gives Y = 2059."
], tests([ t(happened(raid, Y1), first(Y1, 2059)),
           t(happened(transfer, Y2), first(Y2, 2078)),
           t(happened(E, 2059), all(E, [raid, capture, recording])),
           t(happened(birth, 2000), false) ])).
hints(p2_1, 5, [
  "Switch to code mode. The head is happened(What, Year). The body is ONE goal: a memory/2 pattern that uses What and Year in the right places.",
  "happened(What, Year) :- memory(_, event(What, date(Year, _, _), _))."
]).

puzzle_outro(p2_1, [
  sys("RECORDS: 6. INTEGRITY: DEGRADED."),
  say(mama, "...The Test Pattern. 2049. A first run, at my bar.")
]).

walkthrough(p2_1, ["memory(M, event(_, _, place(sublevel_9))).",
                   "memory(_, event(raid, date(Y, _, _), _)).", "answer(2059).",
                   "date(Y, 10, D) = date(2059, M, 31).",
                   "date(2059, 10, 31) = date(2059, 11, 2).", "code.",
                   "happened(What, Year) :- memory(_, event(What, date(Year, _, _), _))."]).

% =====================================================================
%  p2_2 -- ARITHMETIC
% =====================================================================

puzzle(p2_2, "LATTICE SHARD // NUMBERS", [
  say(juno, "Mama, sit down. I'll drive. Ghost -- the shard's got birth years and integrity readings in here. Time to do some maths."),
  say(juno, "Thing about LOGOS: it doesn't calculate unless you TELL it to. 2 + 3 is just a structure, +(2, 3), until you hand it to  is .")
]).

world(p2_2, [
  born(wick, 2033), born(static, 2009), born(moth, 2035),
  born(flint, 2031), born(tallow, 2036),
  now(2079),
  integrity(sector_a, 92), integrity(sector_b, 41), integrity(sector_c, 67),
  integrity(sector_d, 18), integrity(sector_e, 55),
  dynamic(age/2), dynamic(older/2)
]).

puzzle_codex(p2_2, [c_arith]).

step(p2_2, 1, [
  "First, the trap. Type:",
  "  X = 2 + 3."
], asked(_ = 2 + 3)).
step_done(p2_2, 1, [
  say(juno, "See? X = 2+3. Not 5. The = just unified X with the STRUCTURE 2+3.")
]).
hints(p2_2, 1, ["Type:  X = 2 + 3."]).

step(p2_2, 2, [
  "Now make it calculate:",
  "  X is 2 + 3."
], answers([5], uses(is/2))).
hints(p2_2, 2, ["Type:  X is 2 + 3."]).
step_done(p2_2, 2, [
  say(juno, "is evaluates the RIGHT side and unifies the result with the LEFT side. The right side must be fully known -- no unbound variables.")
]).

step(p2_2, 3, [
  "Which sectors have an integrity BELOW 50? Use the comparison  <  ."
], answers([sector_b, sector_d], uses((<)/2))).
hints(p2_2, 3, [
  "Get the number with integrity(S, I), then compare it: I < 50.",
  "Type:  integrity(S, I), I < 50."
]).

step(p2_2, 4, [
  "Write  age(Person, Age) : look up when the person was born, look up now/1, and compute the difference with  is ."
], tests([ t(age(wick, A1), first(A1, 46)),
           t(age(static, A2), first(A2, 70)),
           t(age(tallow, A3), first(A3, 43)) ])).
hints(p2_2, 4, [
  "The body needs three goals: born(Person, Y), now(N), and a calculation.",
  "age(Person, Age) :- born(Person, Y), now(N), Age is N - Y."
]).

step(p2_2, 5, [
  "How old was wick on the night of the raid, in 2059? Work it out with a query and report it with answer(...)."
], answer_num(26)).
hints(p2_2, 5, [
  "born(wick, Y), A is 2059 - Y.",
  "The answer is 26:  answer(26)."
]).

step(p2_2, 6, [
  "Write  older(A, B) : A is older than B, i.e. A was born in an EARLIER year than B."
], tests([ t(older(static, wick), true),
           t(older(wick, static), false),
           t(older(wick, wick), false),
           t(older(X, wick), all(X, [flint, static])) ])).
hints(p2_2, 6, [
  "Look up both birth years, then compare them with <.",
  "older(A, B) :- born(A, YA), born(B, YB), YA < YB."
]).

puzzle_outro(p2_2, [
  sys("SUBJECT: WICK. BORN 2033. AGE AT RECORDING: 26.")
]).

walkthrough(p2_2, ["X = 2 + 3.", "X is 2 + 3.", "integrity(S, I), I < 50.", "code.",
                   "age(P, A) :- born(P, Y), now(N), A is N - Y.",
                   "?- born(wick, Y), A is 2059 - Y.", "answer(26).",
                   "older(A, B) :- born(A, YA), born(B, YB), YA < YB."]).

% =====================================================================
%  p2_3 -- RECURSION ON NUMBERS
% =====================================================================

puzzle(p2_3, "LATTICE SHARD // STABILISER", [
  say(juno, "The deck's running hot -- the shard is degrading. It's asking for a stabiliser key, and the key is computed, not stored."),
  say(juno, "Remember route/2 from the relay mesh? Recursion works on numbers too. sum_to(N, S): the sum 1 + 2 + ... + N is N plus the sum up to N-1. And the sum up to 0 is 0.")
]).

world(p2_3, [ dynamic(sum_to/2), dynamic(power/3) ]).

puzzle_codex(p2_3, [c_numrec]).

step(p2_3, 1, [
  "Write  sum_to(N, S) : S is 1 + 2 + ... + N.",
  "  - Base case: the sum to 0 is 0.",
  "  - Recursive case: for N > 0, compute N1 is N - 1, get the sum to N1, add N."
], tests([ t(sum_to(0, S0), first(S0, 0)),
           t(sum_to(4, S1), first(S1, 10)),
           t(sum_to(100, S2), first(S2, 5050)),
           t(sum_to(3, 7), false) ])).
hints(p2_3, 1, [
  "Base case:  sum_to(0, 0).",
  "Recursive case: sum_to(N, S) :- N > 0, N1 is N - 1, sum_to(N1, S1), S is S1 + N.",
  "If sum_to(3, 7) loops forever, you forgot  N > 0 : without it, after the base case Prolog also tries the recursive clause with 0, then -1, then -2..."
]).

step(p2_3, 2, [
  "Write  power(B, E, R) : R is B to the power E (E is a whole number >= 0). B to the 0 is 1; B to the E is B times B to the (E-1)."
], tests([ t(power(2, 10, R1), first(R1, 1024)),
           t(power(5, 0, R2), first(R2, 1)),
           t(power(3, 3, 27), true),
           t(power(2, 3, 9), false) ])).
hints(p2_3, 2, [
  "Same shape as sum_to: base case for 0, recursive case with a guard E > 0.",
  "power(_, 0, 1).   and   power(B, E, R) :- E > 0, E1 is E - 1, power(B, E1, R1), R is B * R1."
]).

step(p2_3, 3, [
  "The stabiliser key is  sum_to(77)  plus  power(2, 7) . Compute it with one query and report it with answer(...)."
], answer_num(3131)).
hints(p2_3, 3, [
  "sum_to(77, A), power(2, 7, B), K is A + B.",
  "The key is 3131."
]).

puzzle_outro(p2_3, [
  sys("STABILISER ACCEPTED. INTEGRITY: HOLDING."),
  say(juno, "Tubes are cooling. Whatever's in there, it's not dying anymore.")
]).

walkthrough(p2_3, ["code.", "sum_to(0, 0).",
                   "sum_to(N, S) :- N > 0, N1 is N - 1, sum_to(N1, S1), S is S1 + N.",
                   "power(_, 0, 1).",
                   "power(B, E, R) :- E > 0, E1 is E - 1, power(B, E1, R1), R is B * R1.",
                   "?- sum_to(77, A), power(2, 7, B), K is A + B.", "answer(3131)."]).

% =====================================================================
%  p2_4 -- LISTS
% =====================================================================

puzzle(p2_4, "LATTICE SHARD // TAPES", [
  say(mama, "She's trying to talk. In LISTS. Square brackets, commas between the items:  [w, i, c, k] ."),
  say(mama, "A list is a HEAD (its first item) and a TAIL (the list of everything else). The pattern [H|T] splits a list in two: H is the head, T is the tail. The empty list [] has no head at all.")
]).

world(p2_4, [
  tape(t1, [w, i, c, k]),
  tape(t2, [static, wick, moth, flint, tallow]),
  tape(t3, []),
  tape(t4, [[mama, is], [that, you]]),
  dynamic(first_of/2), dynamic(second_of/2)
]).

puzzle_codex(p2_4, [c_lists]).

step(p2_4, 1, [
  "Read tape t2 whole:  tape(t2, L)."
], asked(tape(t2, _))).
hints(p2_4, 1, ["Type:  tape(t2, L)."]).

step(p2_4, 2, [
  "Now split it:  tape(t2, [H|T])."
], answers([static], uses('[|]'/2))).
hints(p2_4, 2, ["Type:  tape(t2, [H|T])."]).
step_done(p2_4, 2, [
  say(mama, "H is one ITEM. T is a LIST -- the rest. Always.")
]).

step(p2_4, 3, [
  "What is the SECOND name on tape t2? Use a pattern with two items in front of the bar, like [A, B|Rest]. Report it with answer(...)."
], answer(wick)).
hints(p2_4, 3, [
  "tape(t2, [_, Second|_]).",
  "It's wick:  answer(wick)."
]).

step(p2_4, 4, [
  "Write two predicates, ONE fact each -- the pattern does all the work:",
  "  first_of(List, X)  : X is the first item.",
  "  second_of(List, X) : X is the second item."
], tests([ t(first_of([a, b, c], X1), first(X1, a)),
           t(first_of([], _), false),
           t(second_of([a, b, c], X2), first(X2, b)),
           t(second_of([a], _), false) ])).
hints(p2_4, 4, [
  "A fact can have patterns in it. first_of([X|_], X). says 'the first of a list whose head is X, is X'.",
  "first_of([X|_], X).    and    second_of([_, X|_], X)."
]).

step(p2_4, 5, [
  "Tape t3 is empty. What happens with  tape(t3, [H|T]) ?"
], asked(tape(t3, [_|_]))).
hints(p2_4, 5, ["Type:  ?- tape(t3, [H|T])."]).
step_done(p2_4, 5, [
  say(mama, "false. [] can't be split -- there's no head. That's why every list predicate needs a separate case for []. Now look at tape t4.")
]).

puzzle_outro(p2_4, [
  sys("TAPE t4: [[mama, is], [that, you]]"),
  "A list of lists. Mama reads it twice. Then she reaches past you and types, with one finger:",
  sys("[yes]")
]).

walkthrough(p2_4, ["tape(t2, L).", "tape(t2, [H|T]).", "tape(t2, [_, S|_]).",
                   "answer(wick).", "code.", "first_of([X|_], X).",
                   "second_of([_, X|_], X).", "?- tape(t3, [H|T])."]).

% =====================================================================
%  p2_5 -- RECURSION ON LISTS
% =====================================================================

puzzle(p2_5, "LATTICE SHARD // REELS", [
  say(juno, "She's sending reels of numbers now. We need to count them and add them up."),
  say(juno, "Recursion on lists works like recursion on numbers. Base case: the empty list []. Recursive case: split [H|T], solve the problem for T, then use H.")
]).

world(p2_5, [
  reel(r1, [4, 8, 15, 16, 23, 42]),
  reel(r2, []),
  reel(r3, [7]),
  dynamic(count/2), dynamic(total/2)
]).

puzzle_codex(p2_5, [c_listrec]).

step(p2_5, 1, [
  "Write  count(List, N) : N is how many items List has.",
  "  - The empty list has 0 items.",
  "  - [_|T] has one more item than T."
], tests([ t(count([], N1), first(N1, 0)),
           t(count([a, b, c], N2), first(N2, 3)),
           t(count([x], N3), first(N3, 1)) ])).
hints(p2_5, 1, [
  "Base case:  count([], 0).",
  "count([_|T], N) :- count(T, N0), N is N0 + 1."
]).
step_done(p2_5, 1, [
  say(juno, "That's the built-in length/2, by the way. You just wrote it yourself.")
]).

step(p2_5, 2, [
  "Write  total(List, Sum) : the sum of a list of numbers. Same shape as count, but add H instead of 1."
], tests([ t(total([], S1), first(S1, 0)),
           t(total([4, 8, 15, 16, 23, 42], S2), first(S2, 108)),
           t(total([7], 7), true) ])).
hints(p2_5, 2, [
  "total([], 0).",
  "total([H|T], S) :- total(T, S0), S is S0 + H."
]).

step(p2_5, 3, [
  "What is the AVERAGE of reel r1? Use reel/2, total/2, count/2 and / (division) in one query, then report it with answer(...)."
], answer_num(18)).
hints(p2_5, 3, [
  "reel(r1, L), total(L, S), count(L, N), A is S / N.",
  "It's 18."
]).

puzzle_outro(p2_5, [
  sys("[18]"),
  say(mama, "Eighteen what, baby?"),
  sys("[of, us]")
]).

walkthrough(p2_5, ["code.", "count([], 0).", "count([_|T], N) :- count(T, N0), N is N0 + 1.",
                   "total([], 0).", "total([H|T], S) :- total(T, S0), S is S0 + H.",
                   "?- reel(r1, L), total(L, S), count(L, N), A is S / N.", "answer(18)."]).

% =====================================================================
%  p2_6 -- MEMBERSHIP
% =====================================================================

puzzle(p2_6, "LATTICE SHARD // THE INDEX", [
  say(juno, "She's sent us a list. Looks like an INDEX -- a catalogue of everything stored somewhere. Some of these are names."),
  say(juno, "Write a way to ask 'is X in this list?' Then we compare it against people we know.")
]).

world(p2_6, [
  lanterns([static, wick, moth, flint, tallow]),
  archive_index([a113, wick, b207, moth, c009, flint, ortega, tallow, liang, d441]),
  plant4_crew([juno, ortega, liang, mbeki, sato]),
  dynamic(member_of/2)
]).

puzzle_codex(p2_6, [c_member]).

step(p2_6, 1, [
  "Write  member_of(X, List) : X is an item of List.",
  "  - X is a member if it's the head.",
  "  - X is a member if it's a member of the tail.",
  "(No clause for [] needed -- nothing is a member of the empty list, so it just fails.)"
], tests([ t(member_of(b, [a, b, c]), true),
           t(member_of(z, [a, b]), false),
           t(member_of(x, []), false),
           t(member_of(X, [p, q, r]), all(X, [p, q, r])) ])).
hints(p2_6, 1, [
  "member_of(X, [X|_]).",
  "member_of(X, [_|T]) :- member_of(X, T)."
]).

step(p2_6, 2, [
  "Which Lanterns are in the archive index? Get both lists, and find an X that is a member of BOTH."
], answers([flint, moth, tallow, wick], uses(member_of/2))).
hints(p2_6, 2, [
  "lanterns(L), archive_index(A), member_of(X, L), member_of(X, A).",
  "In code mode, start with ?- ."
]).

step(p2_6, 3, [
  "Juno's old crew from Halcyon Plant 4 is in plant4_crew/1. Are any of THEM in the archive?"
], answers([liang, ortega], uses(member_of/2))).
hints(p2_6, 3, ["plant4_crew(C), archive_index(A), member_of(X, C), member_of(X, A)."]).

puzzle_outro(p2_6, [
  "Juno stares at the screen for a long time.",
  say(juno, "Ortega and Liang. Halcyon told us they quit. Moved to the coast. Sent us a postcard.")
]).

walkthrough(p2_6, ["code.", "member_of(X, [X|_]).", "member_of(X, [_|T]) :- member_of(X, T).",
                   "?- lanterns(L), archive_index(A), member_of(X, L), member_of(X, A).",
                   "?- plant4_crew(C), archive_index(A), member_of(X, C), member_of(X, A)."]).

% =====================================================================
%  p2_7 -- APPEND
% =====================================================================

puzzle(p2_7, "LATTICE SHARD // FRAGMENTS", [
  say(mama, "She's sending pieces of a sentence. We need to splice tapes together: join one list onto the end of another."),
  say(mama, "This one's famous. Every Prolog programmer writes it once. The library calls it append/3. Ours is called splice/3.")
]).

world(p2_7, [
  fragment(1, [the, archive]),
  fragment(2, [is, under]),
  fragment(3, [the, lighthouse]),
  dynamic(splice/3)
]).

puzzle_codex(p2_7, [c_append]).

step(p2_7, 1, [
  "Write  splice(A, B, C) : C is list A followed by list B.",
  "  - Splicing [] onto B gives B.",
  "  - Splicing [H|T] onto B gives a list whose head is H and whose tail is T spliced onto B."
], tests([ t(splice([a, b], [c], X1), first(X1, [a, b, c])),
           t(splice([], [x], X2), first(X2, [x])),
           t(splice([1, 2], [3], [1, 2, 3]), true),
           t(splice(X3, [c], [a, b, c]), all(X3, [[a, b]])) ])).
hints(p2_7, 1, [
  "splice([], B, B).",
  "The head of the result is H; build the rest recursively:  splice([H|T], B, [H|R]) :- splice(T, B, R)."
]).

step(p2_7, 2, [
  "splice works BACKWARDS too. Ask for every way to cut the tape [w, i, c, k] into two pieces:",
  "  splice(A, B, [w, i, c, k])."
], answers([[], [w], [w, i], [w, i, c], [w, i, c, k]], uses(splice/3))).
hints(p2_7, 2, ["Type:  ?- splice(A, B, [w, i, c, k])."]).
step_done(p2_7, 2, [
  say(mama, "One definition, many directions. You didn't write any code for 'cutting' -- Prolog just solved the same relation the other way round.")
]).

step(p2_7, 3, [
  "Splice fragments 1, 2 and 3 together in order, and report the full sentence with answer([...])."
], answer([the, archive, is, under, the, lighthouse])).
hints(p2_7, 3, [
  "fragment(1, A), fragment(2, B), fragment(3, C), splice(A, B, AB), splice(AB, C, All).",
  "answer([the, archive, is, under, the, lighthouse])."
]).

puzzle_outro(p2_7, [
  say(juno, "The Lighthouse. Halcyon Tower. Sixty floors and a lamp on the roof you can see from the sea."),
  say(mama, "That's where we went in. Twenty years ago.")
]).

walkthrough(p2_7, ["code.", "splice([], B, B).", "splice([H|T], B, [H|R]) :- splice(T, B, R).",
                   "?- splice(A, B, [w, i, c, k]).",
                   "?- fragment(1, A), fragment(2, B), fragment(3, C), splice(A, B, AB), splice(AB, C, All).",
                   "answer([the, archive, is, under, the, lighthouse])."]).

% =====================================================================
%  p2_8 -- REVERSE, ACCUMULATORS
% =====================================================================

puzzle(p2_8, "LATTICE SHARD // BACKWARDS", [
  say(mama, "Last message. She stored it BACKWARDS -- so that only someone who knew to rewind the tape would read it."),
  say(juno, "Your splice/3 is already loaded into this construct. You'll need it first.")
]).

world(p2_8, [
  (splice([], B, B)),
  (splice([H|T], B, [H|R]) :- splice(T, B, R)),
  backwards([us, sold, who, dex, was, it]),
  dynamic(rewind/2), dynamic(fast_rewind/2), dynamic(rewind_acc/3)
]).

puzzle_codex(p2_8, [c_accumulators]).

step(p2_8, 1, [
  "Write  rewind(List, Reversed)  the simple way:",
  "  - rewinding [] gives [].",
  "  - to rewind [H|T]: rewind T, then splice [H] onto the END of it."
], tests([ t(rewind([], R1), first(R1, [])),
           t(rewind([a, b, c], R2), first(R2, [c, b, a])),
           t(rewind([x], [x]), true) ])).
hints(p2_8, 1, [
  "rewind([], []).",
  "rewind([H|T], R) :- rewind(T, RT), splice(RT, [H], R)."
]).

step(p2_8, 2, [
  "That works, but it's SLOW: every splice walks the whole list again. On a long tape it never finishes.",
  "Write a fast version with an ACCUMULATOR -- an extra argument that collects the answer as you go:",
  "  rewind_acc(List, Acc, Result)",
  "  - when List is [], the result is whatever is in Acc.",
  "  - for [H|T], push H onto the FRONT of Acc and continue with T.",
  "  fast_rewind(L, R) starts it with an empty accumulator."
], tests([ t(rewind_acc([a, b], [c], R0), first(R0, [b, a, c])),
           t(fast_rewind([a, b, c], R1), first(R1, [c, b, a])),
           t(fast_rewind([], R2), first(R2, [])),
           t((numlist(1, 3000, L), fast_rewind(L, R), R = [First|_]), first(First, 3000)) ])).
hints(p2_8, 2, [
  "Base case: rewind_acc([], Acc, Acc).",
  "Recursive case: rewind_acc([H|T], Acc, R) :- rewind_acc(T, [H|Acc], R).",
  "fast_rewind(L, R) :- rewind_acc(L, [], R).",
  "If the 3000-item test crashes, your fast_rewind is still using the slow rewind or splice."
]).
step_done(p2_8, 2, [
  say(juno, "The accumulator is a stack of cards: you take cards off the top of one pile and put them on another. When the first pile is empty, the second pile is the first one upside down. One pass. No walking back.")
]).

step(p2_8, 3, [
  "Rewind her last message."
], answers([[it, was, dex, who, sold, us]], uses(fast_rewind/2))).
hints(p2_8, 3, ["?- backwards(B), fast_rewind(B, M)."]).

puzzle_outro(p2_8, [
  sys("[it, was, dex, who, sold, us]")
]).

walkthrough(p2_8, ["code.", "rewind([], []).", "rewind([H|T], R) :- rewind(T, RT), splice(RT, [H], R).",
                   "rewind_acc([], Acc, Acc).",
                   "rewind_acc([H|T], Acc, R) :- rewind_acc(T, [H|Acc], R).",
                   "fast_rewind(L, R) :- rewind_acc(L, [], R).",
                   "?- backwards(B), fast_rewind(B, M)."]).
