/*  dice.pl -- Skill checks with a ten-sided die.

    Total = STAT + 1d10.
      * Roll a 10: critical success, roll another d10 and ADD it.
      * Roll a 1:  fumble, roll another d10 and SUBTRACT it.
    Success if Total >= the target number.
*/

d10(R) :- random_between(1, 10, R).

stat_label(int,  "INT").
stat_label(ref,  "REF").
stat_label(tech, "TECH").
stat_label(cool, "COOL").
stat_label(body, "BODY").

%!  skill_check(+Stat, +DV, -Success)
skill_check(Stat, DV, Success) :-
    ( stat(Stat, V) -> true ; V = 5 ),
    d10(R),
    roll_total(V, R, Total, Note),
    stat_label(Stat, Label),
    (   Total >= DV
    ->  Success = true,  ResultStyle = success, Word = "SUCCESS"
    ;   Success = false, ResultStyle = error,   Word = "FAILURE"
    ),
    nl,
    out(dim, "  [~w ~w + d10 (~w)~w = ~w  vs  target ~w]  ", [Label, V, R, Note, Total, DV]),
    out(ResultStyle, "~w~n", [Word]).

roll_total(V, 10, Total, Note) :- !,
    d10(E), Total is V + 10 + E,
    format(string(Note), " CRIT +~w", [E]).
roll_total(V, 1, Total, Note) :- !,
    d10(E), Total is V + 1 - E,
    format(string(Note), " FUMBLE -~w", [E]).
roll_total(V, R, Total, "") :-
    Total is V + R.
