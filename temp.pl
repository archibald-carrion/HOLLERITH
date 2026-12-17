scrub(X, [], []).

scruber(X, FirstHalf, [], FirstHalf).

scruber(X, FirstHalf, [X|T], CleanedList) :-
    scruber(X, FirstHalf, T, CleanedList).

scruber(X, FirstHalf, [H|T], CleanedList) :-
    X\=H,
    append(FirstHalf, [H], NewFirstHalf),
    scruber(X, NewFirstHalf, T, CleanedList).

scrub(X, List, CleanedList) :-
    scruber(X, [], List, CleanedList).



access_log(List), scrub(ghost, List, Cleaned), scrub(juno, Cleaned, Hellyeah).

 answer([harlan, okafor, harlan]).


 always_guarded(Door) :- door(Door), \+unguarded(Door, _).



common(A, [], []).

common([], B, []).

common([H|T], B, [H|R]) :- member(H, B), common(T, B, R).

common([H|T], B, R) :- \+ member(H, B),  common(T, B, R).



combine([], B, B).
combine(A, [], A).
combine([H|T], B, C) :- member(H, B), combine(T, B, C).
combine([H|T], B, [H|R]) :- \+member(H, B), combine(T, B, R).


card(kestrel, Kcard), card(forgery, Fcard), card(old_lantern, Ocard), combine(Kcard, Fcard, All), combine(All, Ocard, Allall).


what is arbol de resolucion SLDNF ? how hard would it be to add a "dlc" to Hollerith without affecting my current save ? i havent finished it and i dont want to loose my save haha

total([], 0).

total([H|List], Sum) :- total(List, SumNext),(number(H) ->  Sum is SumNext+H;Sum is SumNext, format("Card ~w is not a number~n", H), fail).




grado([[_, 0]], 0).
grado([[H, T]|R], N) :- grado(R, NextN), (integer(T),T>=0->  N is T; format("Degree ~w is not valid number~n", T), fail), (NextN =:= N-1-> true ; format("The Exponent ~w dont follow the order~n", NextN), fail).

suma_terminos([], 0).
suma_terminos([[Coef, 0]], S) :- S is 1.
suma_terminos([[Coef, Expo]|P], S) :- (number(Coef)->suma_terminos(P, NewSum), Current is Coef**Expo, S is Current+NewSum ; format("Coeficient ~w is not a number~n", Coef), fail) .

sumacoeficientes(P, S) :-(   grado(P, _)->  suma_terminos(P, S);   format("ERROR: ~w is not a polynomial of degree n~n", [P]),fail).





suma(nulo, 0).
suma(Tree, Sum) :- Tree = arbol(OwnValue, LeftTree, RightTree),suma(LeftTree, LeftTreeSum),suma(RightTree, RightTreeSum), (number(OwnValue) -> Sum is LeftTreeSum + RightTreeSum + OwnValue ; format("The value ~w is non numerical~n", OwnValue), fail ).

  - the sum of nulo is 0.

  - the sum of arbol(V, I, D) is V plus the sums of I and D.