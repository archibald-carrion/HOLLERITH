/*  dlc1_census.pl -- SIDE JOB 1: THE CENSUS HALL
    Type checks, printing, "print an error and fail", powers.

    d1_1  number/1, integer/1, atom/1 -- and why to check BEFORE comparing
    d1_2  format/2, and the print-an-error-then-fail pattern
    d1_3  polynomials: ^, a degree check, a validated sum
    d1_4  binary trees of numbers: a validated sum
*/

:- encoding(utf8).
:- discontiguous puzzle/3, world/2, hidden/1, schema/2, step/4,
                 step_done/3, hints/3, puzzle_codex/2, puzzle_outro/2,
                 walkthrough/2.

speaker(odile, "ODILE FERRANT").
speaker(tab,   "THE TABULATOR").

dlc(census, "THE CENSUS HALL",
    "Bad punch cards, a silent tabulator. Learn type checks and error messages.",
    [d1_1, d1_2, d1_3, d1_4]).

dlc_intro(census, [
  "The Census Hall is older than the Exchange. Brass doors, a marble floor worn into paths, and at the far end, under a dusty skylight, the Tabulator: forty cabinets of relays that counted this city before anyone thought of calling it a computer.",
  "A woman in fingerless gloves is feeding it cards one at a time, frowning at every click.",
  say(odile, "You're the runner Mama Static mentioned? Good. I'm Odile Ferrant, night clerk. I keep the count."),
  say(odile, "Somebody's been feeding the Tabulator bad cards. Words where numbers should be. Quotes around digits. And the machine doesn't complain -- it just quietly says 'no' and moves on. Whole households are vanishing from the totals."),
  say(odile, "A machine that fails in silence is worse than one that screams. I need validators: code that checks what KIND of thing it's holding, and says so out loud when it's wrong."),
  say(odile, "Half my old forms are in Spanish, by the way -- the Hall served both banks of the river. You'll see arbol, suma, polinomio. Don't let it scare you.")
]).

dlc_outro(census, [
  say(odile, "Listen to it. Every bad card now gets a proper complaint on the printer, and the good ones add up."),
  "The Tabulator's printer chatters. A long strip of paper curls onto the floor: ERROR, ERROR, ERROR -- and then, at the bottom, a total that finally matches the street ledgers.",
  say(odile, "Household seventeen is back on the count. They never left, you know. The machine just stopped being able to see them."),
  say(odile, "Check your types, runner. Complain loudly. Fail honestly. That's the whole job.")
]).

% =====================================================================
%  d1_1 -- TYPE CHECKS
% =====================================================================

puzzle(d1_1, "CENSUS HALL // WHAT KIND OF THING", [
  say(odile, "These are the cards from last night's batch. tarjeta(Id, Value). The Value column was supposed to hold a head count."),
  say(odile, "Prolog doesn't have types like other languages. A variable can hold a number, an atom, a list -- anything. So before you DO arithmetic on something, you ask what it is."),
  say(odile, "number(X) succeeds if X is a number. integer(X) if it's a whole number. atom(X) if it's an atom. They never bind anything -- they only check.")
]).

world(d1_1, [
  tarjeta(1, 42),
  tarjeta(2, cuarenta),
  tarjeta(3, 3.5),
  tarjeta(4, -7),
  tarjeta(5, '17'),
  tarjeta(6, [1, 2]),
  tarjeta(7, 12)
]).

puzzle_codex(d1_1, [c_types]).

step(d1_1, 1, [
  "Which cards hold a NUMBER of any kind? Ask for every Id whose value passes number/1."
], answers([1, 3, 4, 7], uses(number/1))).
hints(d1_1, 1, [
  "Get the card, then check its value:  tarjeta(Id, V), number(V).",
  "Type:  tarjeta(Id, V), number(V)."
]).

step(d1_1, 2, [
  "A head count can't be 3.5. Which cards hold an INTEGER?"
], answers([1, 4, 7], uses(integer/1))).
hints(d1_1, 2, ["Type:  tarjeta(Id, V), integer(V)."]).

step(d1_1, 3, [
  "Card 5 says '17'. Looks like a number. Is it? Check it with number/1 and atom/1,",
  "then tell Odile what it really is:  answer(number).  or  answer(atom)."
], answer(atom)).
hints(d1_1, 3, [
  "Try:  tarjeta(5, V), number(V).   and   tarjeta(5, V), atom(V).",
  "Anything in single quotes is an ATOM. '17' is the atom whose name happens to be the characters 1 and 7.",
  "Type:  answer(atom)."
]).
step_done(d1_1, 3, [
  say(odile, "An atom. Somebody typed the digits in quotes. To the Tabulator, '17' and 'seventeen' are the same kind of thing: names. atom_number('17', N) would convert it, if you ever need to.")
]).

step(d1_1, 4, [
  "Write  cuenta_valida(Id) : card Id holds a valid head count -- an integer that is >= 0.",
  "It must simply FAIL for every bad card, never crash. Try your rule on card 2 to see why that matters."
], tests([ t(cuenta_valida(1), true),
           t(cuenta_valida(7), true),
           t(cuenta_valida(4), false),
           t(cuenta_valida(2), false),
           t(cuenta_valida(5), false),
           t(cuenta_valida(6), false),
           t(cuenta_valida(I), all(I, [1, 7])) ])).
hints(d1_1, 4, [
  "The body needs three goals: get the card's value, check it's an integer, check it's >= 0.",
  "ORDER MATTERS. If you write V >= 0 first, card 2 gives cuarenta >= 0 -- a TYPE ERROR that crashes the whole query. Check the type first: then a bad card just fails.",
  "cuenta_valida(Id) :- tarjeta(Id, V), integer(V), V >= 0."
]).

puzzle_outro(d1_1, [
  say(odile, "Two good cards out of seven. And now we know exactly WHY the others are bad, instead of the machine just shrugging."),
  say(odile, "Next problem: it still doesn't TELL anyone.")
]).

walkthrough(d1_1, ["tarjeta(Id, V), number(V).", "tarjeta(Id, V), integer(V).",
                   "answer(atom).", "code.",
                   "cuenta_valida(Id) :- tarjeta(Id, V), integer(V), V >= 0."]).

% =====================================================================
%  d1_2 -- PRINTING, AND "PRINT AN ERROR AND FAIL"
% =====================================================================

puzzle(d1_2, "CENSUS HALL // SPEAKING UP", [
  say(odile, "The Tabulator has a printer. It's never used it. Let's fix that."),
  say(odile, "format(Template, Arguments) prints a line. In the template, ~w gets replaced by the next argument and ~n is a newline."),
  say(odile, "And here's the rule I want: a bad card makes the check print an ERROR, and then FAIL. Not one or the other. Both.")
]).

world(d1_2, [
  dynamic(revisa/1), dynamic(total/2)
]).

puzzle_codex(d1_2, [c_output, c_errorfail, c_ifthenelse]).

step(d1_2, 1, [
  "Test the printer. Run a format/2 query that prints something with ~w in it, e.g.",
  "  format(\"Card ~w is not a number~n\", [cuarenta])."
], solved_query(format/2)).
hints(d1_2, 1, ["Type:  format(\"Card ~w is not a number~n\", [cuarenta])."]).
step_done(d1_2, 1, [
  say(odile, "It prints, and then the query says true. Printing is a side effect: it happens while Prolog runs the goal, and backtracking can't take it back.")
]).

step(d1_2, 2, [
  "Write  revisa(V) : if V is a number, succeed quietly.",
  "If it isn't, PRINT an error message (any text) and FAIL.",
  "Careful: a good number must never print anything -- not even when Prolog backtracks into revisa later."
], tests([ t(revisa(5), true),
           t(revisa(2.5), true),
           t(revisa(cinco), prints_and_fails),
           t(revisa('5'), prints_and_fails),
           t((revisa(5), fail), fails_quietly) ])).
hints(d1_2, 2, [
  "Two clauses: one for numbers, one for everything else. The second one prints with format/2 and ends with  fail .",
  "The last test runs  revisa(5), fail : after revisa(5) succeeds, fail makes Prolog BACKTRACK into revisa -- and try your second clause with V = 5. If that clause doesn't check that V is NOT a number, it prints a false error.",
  "revisa(V) :- number(V).",
  "revisa(V) :- \\+ number(V), format(\"ERROR: ~w is not a number~n\", [V]), fail."
]).
step_done(d1_2, 2, [
  say(odile, "That guard on the second clause is the part everybody forgets. Without it, a perfectly good card gets an error printed against it the moment anything later goes wrong."),
  say(odile, "There's also a one-clause way:  revisa(V) :- ( number(V) -> true ; format(...), fail ).  If-then-else picks ONE branch and never comes back for the other. Look it up in the codex.")
]).

step(d1_2, 3, [
  "Now a whole batch. Write  total(List, Sum) : Sum is the sum of the numbers in List.",
  "If an item is not a number, total must print an error and fail. (Reuse revisa/1!)"
], tests([ t(total([1, 2, 3], S1), first(S1, 6)),
           t(total([], S2), first(S2, 0)),
           t(total([2.5, 1], S3), first(S3, 3.5)),
           t(total([1, dos, 3], _), prints_and_fails),
           t((total([1, 2], _), fail), fails_quietly) ])).
hints(d1_2, 3, [
  "Same shape as the sums you wrote in Act 2: a clause for [], and a clause for [H|T].",
  "In the [H|T] clause, check H with revisa(H) BEFORE using it in  is .",
  "total([], 0).",
  "total([H|T], S) :- revisa(H), total(T, ST), S is H + ST."
]).

puzzle_outro(d1_2, [
  sys("TABULATOR PRINTER: ERROR: dos is not a number"),
  say(odile, "It spoke! First time in sixty years.")
]).

walkthrough(d1_2, ["format(\"Card ~w is not a number~n\", [cuarenta]).", "code.",
                   "revisa(V) :- number(V).",
                   "revisa(V) :- \\+ number(V), format(\"ERROR: ~w is not a number~n\", [V]), fail.",
                   "total([], 0).",
                   "total([H|T], S) :- revisa(H), total(T, ST), S is H + ST."]).

% =====================================================================
%  d1_3 -- POLYNOMIALS
% =====================================================================

puzzle(d1_3, "CENSUS HALL // THE POLYNOMIAL", [
  say(odile, "Every census reel ends with a checksum card. The old Bureau stored it as a POLYNOMIAL: a list of [Coefficient, Exponent] pairs, highest exponent first."),
  say(odile, "a2·x² + a1·x + a0  is stored as  [[a2, 2], [a1, 1], [a0, 0]]."),
  say(odile, "The checksum is each coefficient raised to its OWN exponent, all added up:  a2^2 + a1^1 + a0^0.  Don't ask me why. The Bureau liked it."),
  say(odile, "And the forms are in Spanish: we call the predicate sumacoeficientes. Bad polynomials must be reported and rejected.")
]).

world(d1_3, [
  dynamic(grado/2), dynamic(suma_terminos/2), dynamic(sumacoeficientes/2)
]).

puzzle_codex(d1_3, [c_power]).

step(d1_3, 1, [
  "Powers first. In Prolog arithmetic, ^ (and **) means 'to the power of'.",
  "Ask Prolog for 3 to the power 4."
], answers([81], uses((^)/2))).
hints(d1_3, 1, ["Type:  X is 3 ^ 4."]).

step(d1_3, 2, [
  "A list is a polynomial OF DEGREE N if its exponents are exactly N, N-1, ..., 1, 0 -- integers, in that order, nothing missing.",
  "Write  grado(P, N) : P is a polynomial of degree N.",
  "  - [[A, 0]] is a polynomial of degree 0.",
  "  - [[A, N] | T] is one of degree N if N is an integer > 0 and T has degree N-1."
], tests([ t(grado([[3, 2], [1, 1], [5, 0]], N1), first(N1, 2)),
           t(grado([[7, 0]], N2), first(N2, 0)),
           t(grado([[3, 2], [5, 0]], _), false),
           t(grado([[3, 2], [1, 1]], _), false),
           t(grado([[1, x], [2, 0]], _), false),
           t(grado([], _), false),
           t(grado([[1, 1], [2, 0], [3, 0]], _), false) ])).
hints(d1_3, 2, [
  "Base case: a one-item list whose exponent is 0.  grado([[_, 0]], 0).",
  "Recursive case: the head's exponent IS the degree. Check it's an integer, check it's > 0 (type check first!), then the tail must have degree N-1.",
  "grado([[_, N]|T], N) :- integer(N), N > 0, N1 is N - 1, grado(T, N1)."
]).

step(d1_3, 3, [
  "Write  suma_terminos(P, S) : S is the sum of A ^ N over every [A, N] in P.",
  "(No checks yet -- assume P is valid.)"
], tests([ t(suma_terminos([[2, 2], [3, 1], [4, 0]], S1), first(S1, 8)),
           t(suma_terminos([[1.5, 1], [2, 0]], S2), first(S2, 2.5)),
           t(suma_terminos([], S3), first(S3, 0)) ])).
hints(d1_3, 3, [
  "A list sum again. The head is [A, N]: you can take it apart right in the clause head:  suma_terminos([[A, N]|T], S).",
  "suma_terminos([], 0).",
  "suma_terminos([[A, N]|T], S) :- suma_terminos(T, S1), S is S1 + A ^ N."
]).

step(d1_3, 4, [
  "Now the real thing:  sumacoeficientes(P, S).",
  "  - If P is not a polynomial of degree n: print an error and fail.",
  "  - If any coefficient is not a number: print an error and fail.",
  "  - Otherwise S is the checksum (use suma_terminos)."
], tests([ t(sumacoeficientes([[2, 2], [3, 1], [4, 0]], S1), first(S1, 8)),
           t(sumacoeficientes([[1.5, 1], [2, 0]], S2), first(S2, 2.5)),
           t(sumacoeficientes([[2, 2], [4, 0]], _), prints_and_fails),
           t(sumacoeficientes([[2, 2], [tres, 1], [4, 0]], _), prints_and_fails),
           t(sumacoeficientes(hola, _), prints_and_fails),
           t((sumacoeficientes([[2, 1], [1, 0]], _), fail), fails_quietly) ])).
hints(d1_3, 4, [
  "You need one more helper: coefs_ok(P) checks that every coefficient is a number.  coefs_ok([]).   coefs_ok([[A, _]|T]) :- number(A), coefs_ok(T).",
  "Then three cases. Use if-then-else so only ONE of them ever runs:  ( \\+ grado(P, _) -> print, fail ; \\+ coefs_ok(P) -> print, fail ; suma_terminos(P, S) ).",
  "sumacoeficientes(P, S) :- ( \\+ grado(P, _) -> format(\"ERROR: ~w is not a polynomial of degree n~n\", [P]), fail ; \\+ coefs_ok(P) -> format(\"ERROR: a coefficient is not a number~n\"), fail ; suma_terminos(P, S) )."
]).
step_done(d1_3, 4, [
  say(odile, "Read it out loud: if it's not a polynomial, complain and fail. Else, if a coefficient is bad, complain and fail. Else, add it up. If-then-else reads like the spec."),
  say(odile, "You could also write it as three clauses with cuts:  sumacoeficientes(P, _) :- \\+ grado(P, _), !, format(...), fail.  Same thing, more cuts.")
]).

puzzle_outro(d1_3, [
  sys("CHECKSUM CARD 0x0E: VALID. REEL ACCEPTED."),
  say(odile, "Three reels we'd written off as corrupt. They were fine. It was the checker that was broken.")
]).

walkthrough(d1_3, ["X is 3 ^ 4.", "code.",
                   "grado([[_, 0]], 0).",
                   "grado([[_, N]|T], N) :- integer(N), N > 0, N1 is N - 1, grado(T, N1).",
                   "suma_terminos([], 0).",
                   "suma_terminos([[A, N]|T], S) :- suma_terminos(T, S1), S is S1 + A ^ N.",
                   "coefs_ok([]).",
                   "coefs_ok([[A, _]|T]) :- number(A), coefs_ok(T).",
                   "sumacoeficientes(P, S) :- ( \\+ grado(P, _) -> format(\"ERROR: ~w is not a polynomial of degree n~n\", [P]), fail ; \\+ coefs_ok(P) -> format(\"ERROR: a coefficient is not a number~n\"), fail ; suma_terminos(P, S) )."]).

% =====================================================================
%  d1_4 -- TREES OF NUMBERS
% =====================================================================

puzzle(d1_4, "CENSUS HALL // THE FAMILY TREE", [
  say(odile, "Last one. Households are filed as a binary tree. Each node is  arbol(Count, Left, Right) , and an empty branch is  nulo ."),
  say(odile, "Same idea as the archive trees from your big job -- node(V, L, R) and empty -- just with the Bureau's Spanish names."),
  say(odile, "I need the total of every count in the tree. And if a node holds something that isn't a number, I want to hear about it.")
]).

world(d1_4, [
  censo(arbol(10,
              arbol(9, arbol(5, nulo, nulo), arbol(3, nulo, nulo)),
              arbol(17, arbol(12, nulo, nulo), nulo))),
  censo_roto(arbol(10,
                   arbol(9, arbol(cinco, nulo, nulo), arbol(3, nulo, nulo)),
                   arbol(17, nulo, nulo))),
  dynamic(suma/2)
]).

step(d1_4, 1, [
  "Look at the tree. What is the count at its ROOT? Ask with a pattern, e.g.",
  "  censo(T), T = arbol(Root, _, _)."
], answers([10])).
hints(d1_4, 1, ["Type:  censo(T), T = arbol(Root, _, _)."]).

step(d1_4, 2, [
  "Write  suma(Arbol, S) : S is the sum of every number in the tree.",
  "  - the sum of nulo is 0.",
  "  - the sum of arbol(V, I, D) is V plus the sums of I and D."
], tests([ t(suma(nulo, S1), first(S1, 0)),
           t(suma(arbol(4, nulo, nulo), S2), first(S2, 4)),
           t((censo(T), suma(T, S3)), first(S3, 56)) ])).
hints(d1_4, 2, [
  "Two recursive calls this time: one for each branch.",
  "suma(nulo, 0).",
  "suma(arbol(V, I, D), S) :- suma(I, SI), suma(D, SD), S is V + SI + SD."
]).

step(d1_4, 3, [
  "Now make it check: if a node's value is not a number, suma must print an error and fail.",
  "Try  censo_roto(T), suma(T, S).  first, and look at what happens now. (Use  list.  and  undo.  or  clear.  to change your clauses.)"
], tests([ t((censo(T), suma(T, S1)), first(S1, 56)),
           t((censo_roto(T2), suma(T2, _)), prints_and_fails),
           t(suma(arbol(x, nulo, nulo), _), prints_and_fails),
           t((suma(arbol(1, nulo, nulo), _), fail), fails_quietly) ])).
hints(d1_4, 3, [
  "Right now  S is V + ...  with V = cinco is a TYPE ERROR: a crash, not a clean failure with a message.",
  "Add number(V) at the START of the arbol clause, and a third clause for nodes whose value is NOT a number: print, then fail.",
  "suma(nulo, 0).",
  "suma(arbol(V, I, D), S) :- number(V), suma(I, SI), suma(D, SD), S is V + SI + SD.",
  "suma(arbol(V, _, _), _) :- \\+ number(V), format(\"ERROR: ~w is not a number~n\", [V]), fail."
]).

puzzle_outro(d1_4, [
  sys("TABULATOR: ERROR: cinco is not a number"),
  sys("TABULATOR: HOUSEHOLD TOTAL 56"),
  say(odile, "Fifty-six. Exactly what the street ledgers say. You have no idea how long I've waited to see those two numbers agree.")
]).

walkthrough(d1_4, ["censo(T), T = arbol(Root, _, _).", "code.",
                   "suma(nulo, 0).",
                   "suma(arbol(V, I, D), S) :- suma(I, SI), suma(D, SD), S is V + SI + SD.",
                   "clear.",
                   "suma(nulo, 0).",
                   "suma(arbol(V, I, D), S) :- number(V), suma(I, SI), suma(D, SD), S is V + SI + SD.",
                   "suma(arbol(V, _, _), _) :- \\+ number(V), format(\"ERROR: ~w is not a number~n\", [V]), fail."]).
