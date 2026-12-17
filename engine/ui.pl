/*  ui.pl -- Terminal output and input helpers.

    Everything that prints to the screen goes through here: colours,
    word wrapping, banners, numbered menus and line input.

    Prolog things to notice while reading this file:
      * Facts used as configuration          (colour/2, setting/2)
      * Recursion over lists                 (wrap_words/3, fill/5)
      * forall/2 for "do this for every..."  (para/3)
      * repeat/0 + cut for input loops       (choose/3)
*/

:- dynamic setting/2.

setting(width, 76).        % max characters per line
setting(delay, 0.012).     % pause between narration lines (seconds)
setting(scripted, false).  % true while automated tests drive the game

% colour(Style, AnsiAttributes)
colour(narration, []).
colour(speaker,   [bold, fg(yellow)]).
colour(system,    [fg(green)]).
colour(title,     [bold, fg(magenta)]).
colour(prompt,    [bold, fg(cyan)]).
colour(error,     [bold, fg(red)]).
colour(success,   [bold, fg(green)]).
colour(hint,      [fg(yellow)]).
colour(dim,       [faint]).
colour(code,      [fg(cyan)]).
colour(choice,    [bold, fg(cyan)]).

set_setting(Key, Value) :-
    retractall(setting(Key, _)),
    assertz(setting(Key, Value)).

%!  out(+Style, +Format, +Args)
%   Like format/2, but coloured according to Style.
out(Style, Fmt, Args) :-
    colour(Style, Attrs),
    (   Attrs == []
    ->  format(Fmt, Args)
    ;   ansi_format(Attrs, Fmt, Args)
    ).

%!  para(+Style, +Text)
%!  para(+Style, +Text, +Indent)
%   Print Text word-wrapped. "\n" starts a new line. A line starting with
%   two spaces is printed verbatim (used for code examples).
para(Style, Text) :- para(Style, Text, "").

para(Style, Text0, Indent) :-
    interpolate(Text0, Text),
    split_string(Text, "\n", "", Lines),
    setting(width, W0),
    string_length(Indent, IL),
    W is W0 - IL,
    forall(member(L, Lines), print_wrapped(L, W, Indent, Style)).

print_wrapped(Line, _, Indent, _) :-
    sub_string(Line, 0, 2, _, "  "), !,          % code: no wrapping
    write(Indent), out(code, "~w~n", [Line]),
    line_delay.
print_wrapped(Line, W, Indent, Style) :-
    split_string(Line, " ", "", Ws0),
    exclude(==(""), Ws0, Ws),
    (   Ws == []
    ->  nl
    ;   wrap_words(Ws, W, Rows),
        forall(member(R, Rows),
               ( write(Indent), out(Style, "~w~n", [R]), line_delay ))
    ).

%!  wrap_words(+Words, +Max, -Rows)
%   Greedily pack words into rows of at most Max characters.
wrap_words([], _, []).
wrap_words([W|Ws], Max, [Row|Rows]) :-
    string_length(W, L),
    fill(Ws, Max, L, Taken, Rest),
    atomic_list_concat([W|Taken], ' ', A),
    atom_string(A, Row),
    wrap_words(Rest, Max, Rows).

fill([W|Ws], Max, Len, [W|Taken], Rest) :-
    string_length(W, L),
    Len1 is Len + 1 + L,
    Len1 =< Max, !,
    fill(Ws, Max, Len1, Taken, Rest).
fill(Rest, _, _, [], Rest).

line_delay :-
    setting(delay, D),
    (   D > 0, setting(scripted, false)
    ->  flush_output, sleep(D)
    ;   true
    ).

%!  interpolate(+Text0, -Text)
%   Replace {name} with the player's handle and {chits} with their money.
interpolate(T0, T) :-
    ( player(handle, H) -> true ; H = "runner" ),
    ( money(M) -> true ; M = 0 ),
    replace_all(T0, '{name}', H, T1),
    replace_all(T1, '{chits}', M, T2),
    atom_string(T2, T).

replace_all(Text, Pattern, With, Out) :-
    atomic_list_concat(Parts, Pattern, Text),
    atomic_list_concat(Parts, With, Out).

banner(Title) :-
    interpolate(Title, T),
    string_length(T, L),
    N is L + 4,
    length(Cs, N), maplist(=(0'=), Cs), string_codes(Bar, Cs),
    nl,
    out(title, "  ~w~n", [Bar]),
    out(title, "    ~w~n", [T]),
    out(title, "  ~w~n~n", [Bar]).

hr :- out(dim, "  ----------------------------------------------------------------~n", []).

%!  ask_line(+Prompt, -Line)
%   Read one line, trimmed. End of input ends the game cleanly.
ask_line(Prompt, Line) :-
    out(prompt, "~w", [Prompt]),
    flush_output,
    read_line_to_string(user_input, L0),
    (   L0 == end_of_file
    ->  throw(game_eof)
    ;   normalize_space(string(Line), L0)
    ).

pause :-
    (   setting(scripted, true)
    ->  true
    ;   out(dim, "  [press Enter]", []),
        ask_line("", _)
    ).

%!  choose(+Labels, +AllowMenu, -Choice)
%   Show a numbered list, return the picked index (1..N), or `menu`
%   if AllowMenu is true and the player typed m.
choose(Labels, AllowMenu, Choice) :-
    nl,
    forall(nth1(I, Labels, L),
           ( interpolate(L, L1),
             out(choice, "  ~w) ", [I]),
             format("~w~n", [L1]) )),
    (   AllowMenu == true
    ->  out(dim, "  (m = menu)~n", [])
    ;   true
    ),
    length(Labels, N),
    repeat,
        ask_line("> ", Line),
        (   AllowMenu == true, Line == "m"
        ->  Choice = menu
        ;   number_string(C, Line), integer(C), between(1, N, C)
        ->  Choice = C
        ;   out(error, "  Type a number from 1 to ~w.~n", [N]),
            fail
        ),
    !.
