/*  codex.pl -- The in-game Prolog textbook.

    codex(Id, Title, Lines).
    A line starting with two spaces is shown as code.
*/

:- discontiguous codex/3.

codex(c_terminal, "The LOGOS terminal vs. real SWI-Prolog", [
"The terminal in this game behaves like the SWI-Prolog toplevel -- the ?- prompt you get when you run  swipl  in a shell. Some differences:",
"",
"QUERIES. In both, you type a question and end it with a period:",
"  ?- online(gate_alpha).",
"  true.",
"",
"MORE ANSWERS. Real SWI-Prolog shows one answer at a time; you press ; (semicolon) to see the next one, or Enter to stop. The game shows all of them at once.",
"",
"WRITING CODE. In real Prolog you don't type facts at the ?- prompt. You write them in a file (e.g. city.pl) and load it:",
"  $ swipl city.pl",
"  ?- [city].          % or consult(city). -- reloads the file",
"In this game you can type  code.  to add clauses directly, OR write them in decks/<puzzle>.pl and type  load.  -- that's exactly the real workflow.",
"",
"EXPORTS. Every netrun you crack is saved as solutions/<puzzle>.pl. Run  swipl solutions/p1_1.pl  and try the same queries in real Prolog."
]).

codex(c_facts, "Facts and atoms", [
"A Prolog program is a collection of FACTS (and later, RULES). A fact states something that is true:",
"  online(gate_alpha).",
"  works_for(rhea, halcyon).",
"",
"Anatomy of a fact:",
"  works_for(rhea, halcyon).",
"  ^^^^^^^^^ ^^^^  ^^^^^^^ ^",
"  predicate  arg   arg    period",
"",
"- The PREDICATE name says what relation this is. You choose what it means: works_for(rhea, halcyon) means 'rhea works for halcyon' only because we decided so. Be consistent with the order of arguments!",
"- The ARGUMENTS are ATOMS here: constant names starting with a lowercase letter. Use _ to join words: gate_alpha, server_room.",
"- Atoms can also be written in single quotes to allow anything: 'Gate Alpha', 'Rhea'.",
"- Numbers are fine as arguments too: floor(rhea, 3).",
"- EVERY clause ends with a period.",
"",
"A predicate is identified by its NAME and its number of arguments (its ARITY). We write it name/arity: online/1, works_for/2. online/1 and online/2 would be two completely different predicates."
]).

codex(c_queries, "Queries: asking the database", [
"A QUERY asks Prolog whether something can be proven from the facts it knows.",
"  ?- online(gate_alpha).",
"  true.",
"  ?- online(gate_gamma).",
"  false.",
"",
"IMPORTANT: false does NOT mean 'it is offline'. It means 'I cannot prove it'. Prolog only knows what is in its database -- anything not stated is considered false. This is called the CLOSED WORLD ASSUMPTION.",
"",
"If you ask about a predicate that doesn't exist at all, SWI-Prolog raises an ERROR instead of answering false:",
"  ?- firewall(gate_alpha).",
"  ERROR: Unknown procedure: firewall/1",
"That usually means a typo or the wrong number of arguments."
]).

codex(c_errors, "Reading error messages", [
"SYNTAX ERRORS mean Prolog couldn't even read what you typed. The usual suspects:",
"- Forgetting the final period. (The prompt just waits -- type . and Enter.)",
"- Uppercase where you meant lowercase:  Online(gate_alpha).  is invalid, because names of predicates must start lowercase.",
"- A space before the bracket:  online (gate_alpha).  -- write  online(gate_alpha).",
"- Unbalanced brackets or a missing comma between arguments.",
"",
"UNKNOWN PROCEDURE errors mean the predicate name/arity doesn't exist. Check spelling AND the number of arguments: role(ines) is role/1, which is not the same as role/2.",
"",
"Don't fear errors. Professional Prolog programmers see them all day."
]).

codex(c_variables, "Variables: let Prolog fill in the blanks", [
"A VARIABLE starts with an Uppercase letter (or _). It stands for 'something -- you tell me what'.",
"  ?- role(X, guard).",
"  X = rhea ;",
"  X = tomas.",
"",
"Prolog searches the database for every fact that MATCHES the query, and reports what X has to be for each match. Matching is called UNIFICATION: two terms unify if they can be made identical by giving values to variables.",
"",
"  role(X, guard)  vs  role(rhea, guard)    -> unify, X = rhea",
"  role(X, guard)  vs  role(ines, executive) -> no: guard is not executive",
"",
"Variables can go in any argument position. Prolog doesn't care which arguments are 'input' and which are 'output':",
"  ?- role(ines, Job).        % what is ines's job?",
"  ?- role(Who, Job).         % list every pair",
"",
"Names matter only within one query: X in one query has nothing to do with X in the next.",
"",
"In real SWI-Prolog, after the first answer press ; for the next, or Enter to stop."
]).

codex(c_conjunction, "AND: combining goals with a comma", [
"A comma in a query means AND. Every goal must be true at the same time:",
"  ?- shift(X, night), armed(X).",
"",
"Read it as: find an X such that X works nights AND X is armed. Because the same variable X appears in both goals, they talk about the SAME person. That shared variable is the 'glue' that joins facts together -- like a JOIN in SQL.",
"",
"How Prolog solves it: it finds the first fact matching shift(X, night) -- say X = tomas -- then checks armed(tomas). If that fails, it BACKTRACKS: it goes back, tries the next match for shift(X, night), and checks again.",
"",
"THE ANONYMOUS VARIABLE _ matches anything and you don't get told what it matched:",
"  ?- post(_, roof).      % is anyone on the roof? (don't care who)",
"Each _ is a different, independent variable, even in the same query."
]).

codex(c_disjunction, "OR, and 'not equal'", [
"A semicolon means OR:",
"  ?- badge(X, red) ; badge(X, gold).",
"Brackets help when you mix AND and OR (AND binds tighter):",
"  ?- guard(X), (badge(X, red) ; badge(X, gold)).",
"",
"X \\= Y succeeds when X and Y can NOT be unified -- for two atoms, when they are different:",
"  ?- badge(bruno, C), badge(X, C), X \\= bruno.",
"",
"ORDER MATTERS with \\=. Put it AFTER the goals that give the variables values. If X is still an unbound variable, X \\= bruno fails, because a variable CAN be unified with bruno.",
"",
"X = Y is the opposite: it unifies X and Y (it doesn't 'assign' -- more on that later)."
]).

codex(c_programs, "Writing your own facts", [
"Until now you only asked questions. Now you write the program itself.",
"",
"In this terminal: type  code.  -- the prompt changes to  code|:  and anything you type is ADDED as a clause. Type  ?- something.  to ask a question while in code mode, and  done.  to go back.",
"  code.",
"  clearance(ghost, level3).",
"  ?- clearance(ghost, X).",
"",
"Useful commands: list. (show your program), undo. (remove your last clause), clear. (remove everything).",
"",
"New clauses are added AFTER the existing ones for the same predicate. Order can matter -- Prolog always tries clauses top to bottom.",
"",
"IN REAL SWI-PROLOG you put clauses in a file and consult it:",
"  % file: halcyon.pl",
"  clearance(rhea, level2).",
"  clearance(ghost, level3).",
"",
"  $ swipl halcyon.pl",
"  ?- clearance(ghost, X).",
"  X = level3.",
"Typing a fact at the ?- prompt in real Prolog does NOT add it -- it's treated as a question. (You can use  ?- assertz(fact).  to add one at runtime -- we'll meet assertz later.)"
]).

codex(c_rules, "Rules: if this, then that", [
"A RULE says something is true IF some other things are true:",
"  may_enter_lab(P) :- clearance(P, level3).",
"",
"Read  :-  as IF.  The part on the left is the HEAD, the part on the right is the BODY.",
"  'P may enter the lab IF P has clearance level3.'",
"",
"The body can contain several goals joined by commas (AND):",
"  may_enter_vault(P) :- clearance(P, level5), badge(P, gold).",
"",
"How Prolog uses a rule: to prove may_enter_vault(ines), it unifies the head with the question (P = ines), then tries to prove the body: clearance(ines, level5), then badge(ines, gold). If every goal of the body succeeds, the head is true.",
"",
"A variable in a rule is local to that clause, and means 'for every' -- the rule above holds for EVERY P that satisfies the body.",
"",
"A fact is just a rule with an empty body. clearance(ghost, level3). is the same as  clearance(ghost, level3) :- true."
]).

codex(c_multiclause, "Several clauses = OR. Comments.", [
"You can give a predicate MORE THAN ONE clause. Prolog tries them in order; if any one of them succeeds, the predicate succeeds. So several clauses act as an OR:",
"  ignored_by_camera(P) :- staff(P, maintenance).",
"  ignored_by_camera(P) :- badge(P, gold).",
"",
"That is usually cleaner than using ; inside one rule:",
"  ignored_by_camera(P) :- staff(P, maintenance) ; badge(P, gold).",
"",
"The P in the first clause and the P in the second are DIFFERENT variables -- each clause has its own.",
"",
"COMMENTS. Everything after % up to the end of the line is ignored. Block comments go between /* and */.",
"  % cameras ignore the cleaners",
"  ignored_by_camera(P) :- staff(P, maintenance).",
"",
"Real Prolog code is full of comments explaining what each predicate MEANS -- for example:",
"  % ignored_by_camera(?Person): Person is not tracked by the cameras."
]).

codex(c_recursion, "Recursion: rules that use themselves", [
"Some questions can't be answered with a fixed number of steps. 'Can I get from entry to core?' could take 1 link or 50. The answer: a rule that refers to ITSELF.",
"",
"  route(A, B) :- link(A, B).                 % base case",
"  route(A, B) :- link(A, C), route(C, B).    % recursive case",
"",
"Read it as:",
"- You can route from A to B if there is a direct link from A to B.",
"- OR, you can route from A to B if A links to some C, and from C you can route to B.",
"",
"Every recursive definition needs:",
"1. A BASE CASE that stops the recursion without calling itself.",
"2. A RECURSIVE CASE that makes progress (here: one link closer) before calling itself.",
"",
"DANGER -- LEFT RECURSION. This version loops forever:",
"  route(A, B) :- route(A, C), link(C, B).    % BAD",
"Because the first thing it does is call route again with the same A, which calls route again, which... Make the recursive call come AFTER a goal that makes progress.",
"",
"TRACING. In real SWI-Prolog type  ?- trace.  and then your query to watch Prolog prove it step by step. Type  ?- notrace.  to stop. This is the single best way to understand recursion."
]).
