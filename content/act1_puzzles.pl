/*  act1_puzzles.pl -- ACT 1 netruns: from zero to recursion.

    p1_1  facts & yes/no queries
    p1_2  variables
    p1_3  AND (comma), shared variables, _
    p1_4  OR (;) and \=
    p1_5  writing facts
    p1_6  rules
    p1_7  several clauses
    p1_8  recursion
*/

:- discontiguous puzzle/3, world/2, hidden/1, schema/2, step/4,
                 step_done/3, hints/3, puzzle_codex/2, puzzle_outro/2,
                 walkthrough/2.

% =====================================================================
%  p1_1 -- FACTS & QUERIES
% =====================================================================

puzzle(p1_1, "CONSTRUCT 01 // FACTS & QUESTIONS", [
  say(mama, "Welcome to my construct. That black box is a LOGOS terminal -- what the old-timers call a Prolog prompt."),
  say(mama, "A LOGOS system is a DATABASE OF FACTS. Each fact is a tiny sentence the machine believes is true. This construct knows facts like this one:"),
  "  online(gate_alpha).",
  say(mama, "Read it as: 'gate_alpha is online'. The word in front, online, is the PREDICATE -- the relation. gate_alpha is an ATOM -- a plain name. Atoms start with a lowercase letter. And every fact ends with a PERIOD. Never forget the period."),
  say(mama, "You won't write programs yet. You'll ask QUESTIONS. Type a fact at the ?- prompt, end it with a period, press Enter -- and the machine tells you if it can prove it.")
]).

world(p1_1, [
  online(gate_alpha),
  online(gate_beta),
  online(gate_delta),
  offline(gate_gamma)
]).

puzzle_codex(p1_1, [c_terminal, c_facts, c_queries, c_errors]).

step(p1_1, 1, [
  "Ask the system whether gate_alpha is online. Type exactly this, including the period, and press Enter:",
  "  online(gate_alpha)."
], asked(online(gate_alpha))).
step_done(p1_1, 1, [
  say(mama, "true. The machine found that fact in its database, so it says yes. That's a QUERY: a question to the database.")
]).
hints(p1_1, 1, [
  "Type the text  online(gate_alpha).  exactly -- lowercase, no spaces, with the period at the end -- then press Enter.",
  "If nothing happens after Enter, you forgot the period. Just type  .  and press Enter again."
]).

step(p1_1, 2, [
  "Now ask whether gate_gamma is online."
], asked(online(gate_gamma))).
step_done(p1_1, 2, [
  say(mama, "false. Careful how you read that. It doesn't mean 'gamma is offline'. It means 'I can't PROVE that gamma is online'. The machine only knows what's in its database. Anything not written down is false to it. Old-timers call that the CLOSED WORLD.")
]).
hints(p1_1, 2, [
  "Same shape as before, just a different atom.",
  "Type:  online(gate_gamma)."
]).

step(p1_1, 3, [
  "Type  facts.  to see the whole database of this construct."
], command(facts)).
step_done(p1_1, 3, [
  say(mama, "Most real systems won't let you list their facts like that. Enjoy it while it lasts.")
]).
hints(p1_1, 3, ["Type the word facts followed by a period:  facts."]).

step(p1_1, 4, [
  "Now ask about something the database has no word for. Ask whether gate_alpha has a firewall:",
  "  firewall(gate_alpha)."
], asked(firewall(gate_alpha))).
step_done(p1_1, 4, [
  say(mama, "An ERROR, not false. There are no firewall facts at all, so the machine doesn't even know the word firewall. When you see 'Unknown predicate', check your spelling and the number of arguments.")
]).
hints(p1_1, 4, ["Type:  firewall(gate_alpha)."]).

step(p1_1, 5, [
  "Last one. One gate is OFFLINE. Find out which, then report it by typing  answer(the_gate_name).  -- for example  answer(gate_beta)."
], answer(gate_gamma)).
hints(p1_1, 5, [
  "There's a predicate called offline. Look at the facts. again.",
  "offline(gate_gamma) is in the database. Type:  answer(gate_gamma)."
]).

puzzle_outro(p1_1, [
  say(mama, "Facts. Questions. Yes, no, and 'what are you talking about'. That's the whole foundation, kid. Everything else is built on top of it.")
]).

walkthrough(p1_1, ["online(gate_alpha).", "online(gate_gamma).", "facts.",
                   "firewall(gate_alpha).", "answer(gate_gamma)."]).

% =====================================================================
%  p1_2 -- VARIABLES
% =====================================================================

puzzle(p1_2, "CONSTRUCT 02 // VARIABLES", [
  say(mama, "Yes-or-no questions are slow. You'd have to guess every name in the building. Better: leave a HOLE in the question and let the machine fill it."),
  say(mama, "A hole is a VARIABLE. Variables start with an UPPERCASE letter: X, Who, Job. Lowercase = a specific thing. Uppercase = 'something, you tell me'."),
  say(mama, "This construct is a copy of a corp staff database -- and it's ENCRYPTED. You can't list it. You can only ask it questions. Good practice.")
]).

world(p1_2, [
  employee(rhea), employee(marcus), employee(tomas),
  employee(ines), employee(kai),
  role(rhea, guard), role(marcus, technician), role(tomas, guard),
  role(ines, executive), role(kai, technician)
]).
hidden(p1_2).
schema(p1_2, ["employee(Name)          -- Name works here",
              "role(Name, Job)         -- Name's job is Job"]).

puzzle_codex(p1_2, [c_variables]).

step(p1_2, 1, [
  "Find out who works here. Ask with a variable instead of a name:",
  "  employee(X)."
], asked(employee(_))).
step_done(p1_2, 1, [
  say(mama, "One question, five answers. The machine tried every fact that MATCHES employee(X) and told you what X had to be each time. That matching is called UNIFICATION."),
  sys("(In real SWI-Prolog you get one answer at a time: press ; for the next, Enter to stop.)")
]).
hints(p1_2, 1, ["Type:  employee(X).   -- X is uppercase, so it's a variable."]).

step(p1_2, 2, [
  "The schema says there's role(Name, Job). Who are the TECHNICIANS? Write a query with a variable in the first slot and the atom technician in the second."
], answers([kai, marcus], uses(role/2))).
hints(p1_2, 2, [
  "Put the variable where the unknown is, and the atom where you know the value.",
  "Type:  role(Who, technician)."
]).

step(p1_2, 3, [
  "What is ines's job? Ask the database, then report it with  answer(...)."
], answer(executive)).
hints(p1_2, 3, [
  "This time the name is known and the job is not. Variables can go in ANY argument.",
  "Ask  role(ines, Job).  -- then type  answer(executive)."
]).

step(p1_2, 4, [
  "Report every GUARD as a list, like this:  answer([name1, name2]).  (Lists are written with square brackets; we'll study them properly later.)"
], answer_set([rhea, tomas])).
hints(p1_2, 4, [
  "First ask:  role(X, guard).",
  "The guards are rhea and tomas. Type:  answer([rhea, tomas])."
]).

puzzle_outro(p1_2, [
  say(mama, "Variables. Holes the machine fills for you. You'll use them in every single line you ever write.")
]).

walkthrough(p1_2, ["employee(X).", "role(Who, technician).", "role(ines, J).",
                   "answer(executive).", "answer([tomas, rhea])."]).

% =====================================================================
%  p1_3 -- AND, shared variables, _
% =====================================================================

puzzle(p1_3, "CONSTRUCT 03 // AND", [
  say(mama, "One fact at a time won't get you far. Real questions COMBINE facts: who works nights AND carries a gun?"),
  say(mama, "In LOGOS, a comma means AND. And when the same variable appears in two places, it has to be the same thing in both. That's how you join facts together."),
  "  shift(X, night), armed(X).",
  say(mama, "'Find an X who works the night shift AND is armed.' Encrypted database again. Ask, don't look.")
]).

world(p1_3, [
  guard(rhea), guard(tomas), guard(bruno), guard(lena),
  shift(rhea, day), shift(tomas, night), shift(bruno, night), shift(lena, day),
  armed(tomas), armed(lena),
  post(rhea, lobby), post(tomas, server_room), post(bruno, vault), post(lena, roof)
]).
hidden(p1_3).
schema(p1_3, ["guard(Name)             -- Name is a guard",
              "shift(Name, When)       -- When is day or night",
              "armed(Name)             -- Name carries a weapon",
              "post(Name, Place)       -- where Name stands guard"]).

puzzle_codex(p1_3, [c_conjunction]).

step(p1_3, 1, [
  "Warm-up: who works the NIGHT shift?"
], answers([bruno, tomas], uses(shift/2))).
hints(p1_3, 1, ["Type:  shift(X, night)."]).

step(p1_3, 2, [
  "Who works the night shift AND is armed? Use a comma between two goals."
], answers([tomas], uses((',')/2))).
hints(p1_3, 2, [
  "Two goals: one about the shift, one about being armed. Both must talk about the same X.",
  "Type:  shift(X, night), armed(X)."
]).

step(p1_3, 3, [
  "Which PLACES are guarded at night? You need the guard to connect a shift fact with a post fact -- but the answer you want is the place."
], answers([server_room, vault], uses((',')/2))).
hints(p1_3, 3, [
  "Use one variable for the guard, G, in both goals. Use another, Place, for the place.",
  "Type:  shift(G, night), post(G, Place)."
]).
step_done(p1_3, 3, [
  say(mama, "See how G glued the two facts together? Prolog picked a G from shift, then looked for a post fact with THAT SAME G. When it failed, it BACKTRACKED and tried the next G. That's the engine's heartbeat: try, fail, back up, try again.")
]).

step(p1_3, 4, [
  "Is ANYONE posted on the roof? You don't care who. Use the anonymous variable  _  (an underscore) for 'anything, don't tell me'."
], asked(post(_, roof))).
hints(p1_3, 4, ["Type:  post(_, roof)."]).
step_done(p1_3, 4, [
  say(mama, "Just true. _ matches anything and doesn't report what it matched.")
]).

puzzle_outro(p1_3, [
  say(mama, "Comma means AND. Shared variables join facts. _ means 'whatever'. You now know more than half the junior sysadmins in this city.")
]).

walkthrough(p1_3, ["shift(X, night).", "shift(X, night), armed(X).",
                   "shift(G, night), post(G, P).", "post(_, roof)."]).

% =====================================================================
%  p1_4 -- OR and \=
% =====================================================================

puzzle(p1_4, "CONSTRUCT 04 // OR & NOT-EQUAL", [
  say(mama, "Two more tools. A semicolon ; means OR. And  X \\= Y  means 'X and Y are different'."),
  "  badge(X, red) ; badge(X, gold).",
  say(mama, "This one's unencrypted -- go ahead and look at the facts.")
]).

world(p1_4, [
  badge(rhea, red), badge(tomas, blue), badge(bruno, blue),
  badge(lena, gold), badge(marcus, red), badge(ines, gold), badge(otto, green)
]).

puzzle_codex(p1_4, [c_disjunction]).

step(p1_4, 1, [
  "Who has a RED or a GOLD badge? Use ; for OR."
], answers([ines, lena, marcus, rhea], uses((;)/2))).
hints(p1_4, 1, [
  "Two goals separated by a semicolon, both using the same variable.",
  "Type:  badge(X, red) ; badge(X, gold)."
]).

step(p1_4, 2, [
  "Who has the same badge colour as bruno -- but is NOT bruno himself? You'll need a variable for the colour, and \\= at the end."
], answers([tomas], uses((\=)/2))).
hints(p1_4, 2, [
  "Step 1: find bruno's colour C. Step 2: find any X with colour C. Step 3: X must be different from bruno.",
  "Type:  badge(bruno, C), badge(X, C), X \\= bruno."
]).
step_done(p1_4, 2, [
  say(mama, "Note where you put \\= -- at the END, after X already has a value. Put it first and it fails: an empty variable CAN become bruno, so they aren't 'definitely different' yet. Order matters in LOGOS.")
]).

step(p1_4, 3, [
  "Which people share their badge colour with SOMEBODY ELSE? (Only one person has a colour nobody else has.)"
], answers([bruno, ines, lena, marcus, rhea, tomas], uses((\=)/2))).
hints(p1_4, 3, [
  "You need two people X and Y with the same colour C, who are different from each other.",
  "Type:  badge(X, C), badge(Y, C), X \\= Y.   (You'll see some names twice -- that's fine.)"
]).

puzzle_outro(p1_4, [
  say(mama, "Facts. Questions. Variables. AND, OR, not-equal. That's enough to READ any system in this city.")
]).

walkthrough(p1_4, ["badge(X, red) ; badge(X, gold).",
                   "badge(bruno, C), badge(X, C), X \\= bruno.",
                   "badge(X, C), badge(Y, C), X \\= Y."]).

% =====================================================================
%  p1_5 -- WRITING FACTS
% =====================================================================

puzzle(p1_5, "HALCYON RELAY // ACCESS NODE", [
  say(juno, "Okay, ghost. This is the real thing. Halcyon's access node checks one thing before the first door opens: does the database say you have clearance level3?"),
  say(juno, "Right now it's never heard of you. So we're going to stop ASKING the database things and start TELLING it things. You're writing yourself in."),
  sys("Your alias in this system is the atom  ghost.")
]).

world(p1_5, [
  employee(rhea), employee(marcus), employee(ines),
  clearance(rhea, level2), clearance(marcus, level3), clearance(ines, level5),
  badge(rhea, red), badge(marcus, red), badge(ines, gold)
]).

puzzle_codex(p1_5, [c_programs]).

step(p1_5, 1, [
  "Everything you've typed so far was a QUESTION. To ADD facts, switch the terminal to code mode. Type:",
  "  code."
], command(code)).
hints(p1_5, 1, ["Type:  code."]).

step(p1_5, 2, [
  "Now add a fact saying that ghost has clearance level3. Look at how the other clearance facts are written (you can still type  facts.)."
], tests([t(clearance(ghost, level3), true)])).
hints(p1_5, 2, [
  "Same shape as  clearance(marcus, level3).  but about ghost.",
  "Type:  clearance(ghost, level3)."
]).

step(p1_5, 3, [
  "The node cross-checks staff records. Add two more facts: ghost is an employee, and ghost has a red badge."
], tests([t(employee(ghost), true), t(badge(ghost, red), true)])).
hints(p1_5, 3, [
  "Two separate facts, each ending with a period. One uses employee/1, the other badge/2.",
  "Type  employee(ghost).  then  badge(ghost, red)."
]).

step(p1_5, 4, [
  "Type  list.  to see your program -- the facts YOU wrote."
], command(list)).
hints(p1_5, 4, ["Type:  list."]).

step(p1_5, 5, [
  "Verify it worked: ask who has clearance level3. In code mode, start a question with ?- like this:  ?- clearance(X, level3).  (or type  done.  to go back to query mode)."
], answers([ghost, marcus], uses(clearance/2))).
hints(p1_5, 5, ["Type:  ?- clearance(X, level3)."]).

puzzle_outro(p1_5, [
  sys("ACCESS NODE: clearance(ghost, level3) -- VERIFIED. WELCOME, GHOST."),
  say(juno, "Ha! You exist now. Congratulations, you're a corporate employee. My condolences.")
]).

walkthrough(p1_5, ["code.", "clearance(ghost, level3).", "employee(ghost).",
                   "badge(ghost, red).", "list.", "?- clearance(X, level3)."]).

% =====================================================================
%  p1_6 -- RULES
% =====================================================================

puzzle(p1_6, "HALCYON RELAY // LAB DOOR", [
  say(juno, "Lab door. Somebody botched a firmware update and wiped its RULE. Now the door asks the database 'may_enter_lab(ghost)?' and nobody answers, so it says no to everyone."),
  say(juno, "Facts say what IS true. RULES say what's true IF other things are true. You write a rule with :- which you read as 'if':"),
  "  happy(P) :- paid(P).",
  say(juno, "'P is happy IF P got paid.' The left side is the HEAD, the right side is the BODY. P is a variable, so it works for anyone.")
]).

world(p1_6, [
  clearance(rhea, level2), clearance(marcus, level3), clearance(ines, level5),
  clearance(vik, level5), clearance(ghost, level3),
  badge(rhea, red), badge(marcus, red), badge(ines, gold),
  badge(vik, red), badge(ghost, red)
]).

puzzle_codex(p1_6, [c_rules]).

step(p1_6, 1, [
  "Switch to code mode and write the lab door's rule:",
  "a person P may enter the lab IF P has clearance level3.",
  "The predicate must be called  may_enter_lab  with one argument."
], tests([ t(may_enter_lab(marcus), true),
           t(may_enter_lab(ghost), true),
           t(may_enter_lab(rhea), false),
           t(may_enter_lab(ines), false) ])).
hints(p1_6, 1, [
  "Did you type  code.  first? The rule's HEAD is may_enter_lab(P). Its BODY checks the clearance.",
  "Shape:  head(P) :- something(P, value).",
  "Type:  may_enter_lab(P) :- clearance(P, level3)."
]).
step_done(p1_6, 1, [
  say(juno, "Door's thinking again. Prolog took may_enter_lab(ghost), matched it with your rule's head -- so P = ghost -- then proved the body: clearance(ghost, level3). Found it. Door says yes.")
]).

step(p1_6, 2, [
  "The vault behind the lab has the same problem. Write  may_enter_vault(P) : a person may enter the vault IF they have clearance level5 AND a gold badge. (Comma = AND, same as in queries.)"
], tests([ t(may_enter_vault(ines), true),
           t(may_enter_vault(vik), false),
           t(may_enter_vault(marcus), false),
           t(may_enter_vault(ghost), false) ])).
hints(p1_6, 2, [
  "The body has two goals, separated by a comma. Both use P.",
  "Type:  may_enter_vault(P) :- clearance(P, level5), badge(P, gold)."
]).

step(p1_6, 3, [
  "Now walk through the lab door. Ask it (as a query) whether ghost may enter the lab."
], asked(may_enter_lab(ghost))).
hints(p1_6, 3, ["In code mode:  ?- may_enter_lab(ghost)."]).

puzzle_outro(p1_6, [
  sys("LAB DOOR: may_enter_lab(ghost) -- true. OPENING."),
  say(juno, "You didn't hack the door. You taught it how to think, and then it agreed with you. That's the LOGOS way.")
]).

walkthrough(p1_6, ["code.", "may_enter_lab(P) :- clearance(P, level3).",
                   "may_enter_vault(P) :- clearance(P, level5), badge(P, gold).",
                   "?- may_enter_lab(ghost)."]).

% =====================================================================
%  p1_7 -- SEVERAL CLAUSES = OR
% =====================================================================

puzzle(p1_7, "HALCYON RELAY // CAMERA GRID", [
  say(juno, "Camera grid. The rule that tells the cameras who to IGNORE was stripped out too. They're supposed to ignore two kinds of people: maintenance staff -- nobody looks at the cleaners -- and anyone with a gold badge, because executives don't like being filmed."),
  say(juno, "Two different reasons to be ignored. You can write a predicate with MORE THAN ONE clause. Prolog tries them one by one; if any of them works, the answer is yes. Multiple clauses = OR.")
]).

world(p1_7, [
  staff(otto, maintenance), staff(rhea, security), staff(marcus, research),
  staff(ines, executive), staff(lena, executive),
  badge(otto, green), badge(rhea, red), badge(marcus, red),
  badge(ines, gold), badge(lena, gold),
  dynamic(staff/2), dynamic(badge/2)
]).

puzzle_codex(p1_7, [c_multiclause]).

step(p1_7, 1, [
  "Write  ignored_by_camera(P)  with TWO clauses:",
  "- P is ignored if P is maintenance staff.",
  "- P is ignored if P has a gold badge."
], tests([ t(ignored_by_camera(otto), true),
           t(ignored_by_camera(ines), true),
           t(ignored_by_camera(lena), true),
           t(ignored_by_camera(rhea), false),
           t(ignored_by_camera(marcus), false) ])).
hints(p1_7, 1, [
  "Write two separate rules, both with the head ignored_by_camera(P). One body uses staff/2, the other uses badge/2.",
  "Type them one after the other (in code mode):",
  "ignored_by_camera(P) :- staff(P, maintenance).   and then   ignored_by_camera(P) :- badge(P, gold)."
]).

step(p1_7, 2, [
  "Your rule works -- but ghost is still being tracked. ghost has no gold badge, and you're not about to forge one of those. Add ONE fact that makes ghost maintenance staff. Don't touch the rule."
], tests([ t(ignored_by_camera(ghost), true),
           t(ignored_by_camera(rhea), false) ])).
hints(p1_7, 2, [
  "Look at how otto is registered as maintenance in the facts.",
  "Type:  staff(ghost, maintenance)."
]).
step_done(p1_7, 2, [
  say(juno, "Ha. A rule doesn't care who it's about -- feed it the right facts and it works for you. Cameras are looking right through you, janitor.")
]).

puzzle_outro(p1_7, [
  sys("CAMERA GRID: tracking 3 personnel. ghost -- IGNORED.")
]).

walkthrough(p1_7, ["code.", "ignored_by_camera(P) :- staff(P, maintenance).",
                   "ignored_by_camera(P) :- badge(P, gold).",
                   "staff(ghost, maintenance)."]).

% =====================================================================
%  p1_8 -- RECURSION
% =====================================================================

puzzle(p1_8, "HALCYON RELAY // THE MESH", [
  say(juno, "Last wall. The core sits behind a relay MESH: nodes linked one-way to other nodes. The core gate only opens for traffic that has a valid ROUTE from the entry node."),
  say(juno, "There's a link/2 fact for every direct connection. But a route can be one link, or two, or ten. You can't write a rule for every length."),
  say(juno, "So you write a rule that uses ITSELF. That trick has a name: RECURSION.")
]).

world(p1_8, [
  link(entry, relay1),
  link(relay1, relay2),
  link(relay1, decoy),
  link(relay2, relay3),
  link(relay3, core),
  link(decoy, honeypot)
]).

puzzle_codex(p1_8, [c_recursion]).

step(p1_8, 1, [
  "Map the mesh first. Which nodes does relay1 link to DIRECTLY?"
], answers([decoy, relay2], uses(link/2))).
hints(p1_8, 1, ["Type:  link(relay1, X)."]).

step(p1_8, 2, [
  "Now define  route(A, B) : there is a route from A to B if...",
  "  1. there is a direct link from A to B,   OR",
  "  2. A links to some node C, and there is a route from C to B.",
  "That's two clauses. The second one calls route itself."
], tests([ t(route(entry, relay1), true),
           t(route(entry, core), true),
           t(route(relay2, core), true),
           t(route(core, entry), false),
           t(route(decoy, core), false),
           t(route(relay1, X), all(X, [core, decoy, honeypot, relay2, relay3])) ])).
hints(p1_8, 2, [
  "Clause 1 is the BASE CASE: it doesn't call route. It's just a direct link.  route(A, B) :- link(A, B).",
  "Clause 2 takes ONE step with link, then lets route do the rest. Its body: link(A, C), route(C, B).",
  "Order matters: do the link step FIRST, then the recursive call. route(A, B) :- route(A, C), link(C, B) loops forever!",
  "Type the two clauses:   route(A, B) :- link(A, B).    and    route(A, B) :- link(A, C), route(C, B)."
]).
step_done(p1_8, 2, [
  say(juno, "Look at that. To prove route(entry, core) it stepped entry -> relay1, then asked itself route(relay1, core), stepped again, asked itself again... until a single link reached core. Every recursive rule needs a BASE CASE to stop, and a step that gets CLOSER.")
]).

step(p1_8, 3, [
  "Open the gate: ask whether there is a route from entry to core."
], asked(route(entry, core))).
hints(p1_8, 3, ["Type:  ?- route(entry, core)."]).

puzzle_outro(p1_8, [
  sys("MESH: route(entry, core) -- PROVEN. CORE ACCESS GRANTED."),
  say(juno, "You're through, ghost. Core room's on your left. Grab the shard and let's go home.")
]).

walkthrough(p1_8, ["link(relay1, X).", "code.",
                   "route(A, B) :- link(A, B).",
                   "route(A, B) :- link(A, C), route(C, B).",
                   "?- route(entry, core)."]).
