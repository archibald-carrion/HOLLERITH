/*  HOLLERITH
    A valve-punk text RPG where hacking means writing Prolog.

    Play:   swipl main.pl
*/

:- ensure_loaded(load).
:- initialization(main, main).

main :-
    set_stream(user_output, encoding(utf8)),
    set_stream(user_input, encoding(utf8)),
    prompt(_, ''),
    catch(main_menu, game_eof,
          out(dim, "~n  Connection closed.~n", [])).
