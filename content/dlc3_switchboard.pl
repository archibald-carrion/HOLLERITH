/*  dlc3_switchboard.pl -- SIDE JOB 3: THE SWITCHBOARD
    Definite clause grammars (DCGs).

    d3_1  grammar rules, phrase/2, generating sentences
    d3_2  what --> really does: difference lists
    d3_3  characters: codes, 0'a, { } guards, words
    d3_4  beyond a..z: ñ and accents, sentences of words
*/

:- encoding(utf8).
:- discontiguous puzzle/3, world/2, hidden/1, schema/2, step/4,
                 step_done/3, hints/3, puzzle_codex/2, puzzle_outro/2,
                 walkthrough/2.

speaker(luz, "LUZ OCAMPO").
speaker(line, "LA CENTRALITA").

dlc(switchboard, "THE SWITCHBOARD",
    "The night operators' voice line only understands grammar. Learn DCGs.",
    [d3_1, d3_2, d3_3, d3_4]).

dlc_intro(switchboard, [
  "The night switchboard is a long room of brass jacks and patch cords, lit by a hundred little amber lamps. Twelve operators, headsets on, speaking two languages at once.",
  say(luz, "Luz Ocampo. Chief operator. Sit, sit -- mind the cords."),
  say(luz, "We're putting in a voice line. La Centralita. Callers speak, a card-punch turns the words into a list, and a LOGOS engine decides whether the request makes sense before it connects anyone."),
  say(luz, "The engine needs a GRAMMAR: rules that say which lists of words are valid. LOGOS has a notation for that, with an arrow:  -->  . The engineers call them definite clause grammars."),
  say(luz, "Most of my callers speak Spanish, so the grammar does too. Let's teach it to listen.")
]).

dlc_outro(switchboard, [
  sys("LA CENTRALITA: \"el niño llama a la señora\" -- VALID. CONNECTING."),
  say(luz, "Listen to that. Ñ and all. The last engineer told me it was 'outside the alphabet'. Outside HIS alphabet, maybe."),
  "Around the room, the amber lamps blink in a slow wave as calls start routing themselves.",
  say(luz, "A grammar is just a program that says yes or no to a list. And because it's Prolog, it can also make up sentences of its own. Never forget that part.")
]).

% =====================================================================
%  d3_1 -- GRAMMAR RULES
% =====================================================================

puzzle(d3_1, "SWITCHBOARD // GRAMMAR RULES", [
  say(luz, "Here's the greeting grammar the last engineer left. Type  facts.  to read it."),
  say(luz, "saludo --> [hola].  means: a saludo can be the single word hola. Words in square brackets are the actual words in the list. Several rules for the same name mean OR."),
  say(luz, "To ask whether a list fits a grammar rule, use  phrase(Rule, List).")
]).

world(d3_1, [
  src("saludo --> [hola]."),
  src("saludo --> [buenas], [noches]."),
  dynamic(orden/2), dynamic(verbo/2), dynamic(objeto/2)
]).

puzzle_codex(d3_1, [c_dcg]).

step(d3_1, 1, [
  "Is [buenas, noches] a valid saludo? Ask with phrase/2."
], solved_query(phrase/2)).
hints(d3_1, 1, ["Type:  phrase(saludo, [buenas, noches])."]).

step(d3_1, 2, [
  "Grammars work backwards too. Ask phrase/2 for EVERY possible saludo, with a variable instead of the list."
], answers([[hola], [buenas, noches]], uses(phrase/2))).
hints(d3_1, 2, ["Type:  phrase(saludo, X)."]).
step_done(d3_1, 2, [
  say(luz, "It recognises AND it generates. Same rules, used in both directions. That's very Prolog.")
]).

step(d3_1, 3, [
  "Now write the command grammar, in code mode. An orden is a verbo followed by an objeto:",
  "  - verbo: abre, or cierra",
  "  - objeto: la puerta, or la linea",
  "So [abre, la, puerta] and [cierra, la, linea] are valid; [la, puerta] is not."
], tests([ t(phrase(orden, [abre, la, puerta]), true),
           t(phrase(orden, [cierra, la, linea]), true),
           t(phrase(orden, [la, puerta]), false),
           t(phrase(orden, [abre, la, puerta, ya]), false),
           t(phrase(orden, X), all(X, [[abre, la, puerta], [abre, la, linea],
                                       [cierra, la, puerta], [cierra, la, linea]])) ])).
hints(d3_1, 3, [
  "Five rules. One for orden (a comma means 'followed by'), two for verbo, two for objeto.",
  "orden --> verbo, objeto.",
  "verbo --> [abre].    verbo --> [cierra].",
  "objeto --> [la], [puerta].    objeto --> [la], [linea].    ([la, puerta] in one bracket works too.)"
]).

puzzle_outro(d3_1, [
  sys("LA CENTRALITA: \"abre la linea\" -- VALID."),
  say(luz, "Four commands from five little rules. Imagine what fifty do.")
]).

walkthrough(d3_1, ["phrase(saludo, [buenas, noches]).", "phrase(saludo, X).", "code.",
                   "orden --> verbo, objeto.",
                   "verbo --> [abre].", "verbo --> [cierra].",
                   "objeto --> [la], [puerta].", "objeto --> [la], [linea]."]).

% =====================================================================
%  d3_2 -- DIFFERENCE LISTS
% =====================================================================

puzzle(d3_2, "SWITCHBOARD // UNDER THE ARROW", [
  say(luz, "The engineers insist there's no magic in the arrow. LOGOS rewrites every grammar rule into an ordinary clause, with two extra arguments."),
  say(luz, "orden --> verbo, objeto.  becomes  orden(S0, S) :- verbo(S0, S1), objeto(S1, S).  S0 is the list going in. S is what's LEFT OVER after the orden has been read."),
  say(luz, "Here's the command grammar again. Let's poke at it.")
]).

world(d3_2, [
  src("orden --> verbo, objeto."),
  src("verbo --> [abre]."),
  src("verbo --> [cierra]."),
  src("objeto --> [la], [puerta]."),
  src("objeto --> [la], [linea]."),
  dynamic(orden2/2), dynamic(verbo2/2)
]).

puzzle_codex(d3_2, [c_dcg_lists]).

step(d3_2, 1, [
  "Call orden with its two hidden arguments directly, on a list that has an extra word at the end:",
  "  orden([abre, la, puerta, ya], Rest).",
  "What is left over?"
], answers([[ya]], uses(orden/2))).
hints(d3_2, 1, ["Type:  orden([abre, la, puerta, ya], Rest)."]).
step_done(d3_2, 1, [
  say(luz, "The orden used up 'abre la puerta' and handed back [ya]. phrase(orden, L) is nothing more than orden(L, []): read an orden, and nothing may be left over.")
]).

step(d3_2, 2, [
  "Write the TERMINAL rules by hand, without the arrow:  verbo2(S0, S)  reads abre or cierra from the front of S0.",
  "A terminal  verbo --> [abre].  becomes a fact whose first list starts with abre and whose second list is the rest."
], tests([ t(verbo2([abre, la, puerta], R1), first(R1, [la, puerta])),
           t(verbo2([cierra], R2), first(R2, [])),
           t(verbo2([la, puerta], _), false) ])).
hints(d3_2, 2, [
  "The list going in is [abre|S]; what's left is S.",
  "verbo2([abre|S], S).",
  "verbo2([cierra|S], S)."
]).

step(d3_2, 3, [
  "Now  orden2(S0, S)  by hand: a verbo2, then an objeto (use the grammar's objeto//0, which is objeto/2 underneath).",
  "Thread the list through: what verbo2 leaves over is what objeto reads."
], tests([ t(orden2([abre, la, puerta], []), true),
           t(orden2([cierra, la, linea, ya], R1), first(R1, [ya])),
           t(orden2([la, puerta], _), false) ])).
hints(d3_2, 3, [
  "Three list variables: S0 going in, S1 between the two parts, S at the end.",
  "orden2(S0, S) :- verbo2(S0, S1), objeto(S1, S)."
]).

puzzle_outro(d3_2, [
  say(luz, "So the arrow is just a shorthand for threading lists. Every grammar is a program. Every program is a grammar, if you squint.")
]).

walkthrough(d3_2, ["orden([abre, la, puerta, ya], Rest).", "code.",
                   "verbo2([abre|S], S).", "verbo2([cierra|S], S).",
                   "orden2(S0, S) :- verbo2(S0, S1), objeto(S1, S)."]).

% =====================================================================
%  d3_3 -- LETTERS AND WORDS
% =====================================================================

puzzle(d3_3, "SWITCHBOARD // LETTERS", [
  say(luz, "Callers don't spell their words for us. The card-punch gives us each word as a list of CHARACTER CODES: one number per letter."),
  say(luz, "I need a grammar that recognises a WORD: a sequence of letters from a to z. casa, tanque, llama -- all fine. Numbers, capitals, spaces: not a word."),
  say(luz, "Inside a rule you can run ordinary Prolog between curly braces:  { Goal } . That's how you check a code is in a range.")
]).

world(d3_3, [
  dynamic(letra/2), dynamic(palabra/2)
]).

puzzle_codex(d3_3, [c_codes]).

step(d3_3, 1, [
  "See what the card-punch produces. Ask for the codes of the atom casa with atom_codes/2."
], solved_query(atom_codes/2)).
hints(d3_3, 1, ["Type:  atom_codes(casa, L)."]).
step_done(d3_3, 1, [
  say(luz, "99, 97, 115, 97. Letters are numbered in alphabetical order, so a range check works. And you don't need to memorise numbers: 0'a is the code of a, 0'z the code of z.")
]).

step(d3_3, 2, [
  "Write a rule  letra  that reads ONE code C, and checks it is between 0'a and 0'z."
], tests([ t((atom_codes(c, L1), phrase(letra, L1)), true),
           t((atom_codes(z, L2), phrase(letra, L2)), true),
           t((atom_codes('C', L3), phrase(letra, L3)), false),
           t((atom_codes('7', L4), phrase(letra, L4)), false),
           t((atom_codes(ab, L5), phrase(letra, L5)), false) ])).
hints(d3_3, 2, [
  "Read one item with [C], then check it with { ... }.",
  "letra --> [C], { C >= 0'a, C =< 0'z }."
]).

step(d3_3, 3, [
  "Write  palabra : one letra, or a letra followed by a palabra.",
  "casa, tanque and llama must pass; Casa, casa1, 'ca sa' and the empty word must not."
], tests([ t((atom_codes(casa, L1), phrase(palabra, L1)), true),
           t((atom_codes(tanque, L2), phrase(palabra, L2)), true),
           t((atom_codes(llama, L3), phrase(palabra, L3)), true),
           t((atom_codes('Casa', L4), phrase(palabra, L4)), false),
           t((atom_codes(casa1, L5), phrase(palabra, L5)), false),
           t((atom_codes('ca sa', L6), phrase(palabra, L6)), false),
           t(phrase(palabra, []), false) ])).
hints(d3_3, 3, [
  "Recursion, grammar style: a base case and a case that calls itself.",
  "palabra --> letra.",
  "palabra --> letra, palabra."
]).
step_done(d3_3, 3, [
  say(luz, "Notice there's no rule for the empty word, so an empty list is not a palabra. That's a choice you make. Write it down.")
]).

puzzle_outro(d3_3, [
  sys("LA CENTRALITA: \"tanque\" -- WORD."),
  say(luz, "Good. Now say 'español' to it.")
]).

walkthrough(d3_3, ["atom_codes(casa, L).", "code.",
                   "letra --> [C], { C >= 0'a, C =< 0'z }.",
                   "palabra --> letra.", "palabra --> letra, palabra."]).

% =====================================================================
%  d3_4 -- BEYOND A..Z
% =====================================================================

puzzle(d3_4, "SWITCHBOARD // EL ESPAÑOL", [
  say(luz, "The old spec says 'a word is letters from a to z'. Then it gives 'español' as an example of a word. The spec contradicts itself, and the engine believes the first half."),
  say(luz, "ñ isn't between a and z. Neither are á, é, í, ó, ú or ü. They're letters all the same. When a spec is ambiguous like this, you decide, and you SAY what you decided."),
  say(luz, "Your letra and palabra from before are already loaded here.")
]).

world(d3_4, [
  src("letra --> [C], { C >= 0'a, C =< 0'z }."),
  src("palabra --> letra."),
  src("palabra --> letra, palabra."),
  dynamic(frase/2)
]).

step(d3_4, 1, [
  "What is the code of ñ? Ask Prolog, e.g.  X = 0'ñ.  (or atom_codes('ñ', L) )."
], answers([241])).
hints(d3_4, 1, [
  "If your keyboard has no ñ, try  atom_codes('espa\\xF1\\ol', L).  -- inside quotes, \\xF1\\ is ñ written as a hex code.",
  "Type:  X = 0'ñ."
]).
step_done(d3_4, 1, [
  say(luz, "241. Way past z, which is 122. So the range check rejects it.")
]).

step(d3_4, 2, [
  "Add ONE more letra rule so that ñ and the accented vowels á é í ó ú ü also count as letters.",
  "español, canción and pingüino must become words; casa! must still not be one."
], tests([ t((atom_codes('español', L1), phrase(palabra, L1)), true),
           t((atom_codes('canción', L2), phrase(palabra, L2)), true),
           t((atom_codes('pingüino', L3), phrase(palabra, L3)), true),
           t((atom_codes(casa, L4), phrase(palabra, L4)), true),
           t((atom_codes('casa!', L5), phrase(palabra, L5)), false) ])).
hints(d3_4, 2, [
  "A second letra rule: read a code, and check it is one of a list of extra letters with member/2.",
  "A string in back-quotes is a list of codes:  `ñáéíóúü`  is [241, 225, 233, 237, 243, 250, 252].",
  "letra --> [C], { member(C, `ñáéíóúü`) }.",
  "No accents on your keyboard? Same thing with numbers:  letra --> [C], { member(C, [241, 225, 233, 237, 243, 250, 252]) }."
]).

step(d3_4, 3, [
  "Last: a frase is one palabra, or a palabra, ONE space, and a frase.",
  "The code of a space is 32 (0'\\s or ` `).",
  "Write  frase  so that 'el niño llama' passes, but '  el niño' and 'el  niño' (double space) don't."
], tests([ t((atom_codes('el niño llama a la señora', L1), phrase(frase, L1)), true),
           t((atom_codes(hola, L2), phrase(frase, L2)), true),
           t((atom_codes(' el niño', L3), phrase(frase, L3)), false),
           t((atom_codes('el  niño', L4), phrase(frase, L4)), false),
           t((atom_codes('el niño ', L5), phrase(frase, L5)), false) ])).
hints(d3_4, 3, [
  "Same shape as palabra, one level up: a base case, and a recursive case with a space in the middle.",
  "A space as a terminal:  [32] .",
  "frase --> palabra.",
  "frase --> palabra, [32], frase."
]).

puzzle_outro(d3_4, [
  say(luz, "Letters, words, sentences. Each one a grammar built on the one below. That's how the big ones are made too -- Spanish, LOGOS itself. Rules all the way down.")
]).

walkthrough(d3_4, ["X = 0'ñ.", "code.",
                   "letra --> [C], { member(C, `ñáéíóúü`) }.",
                   "frase --> palabra.", "frase --> palabra, [32], frase."]).
