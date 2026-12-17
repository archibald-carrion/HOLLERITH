/*  act4_scenes.pl -- ACT 4: "THE ARCHIVE"

    SPOILER WARNING: this file is the story. Play first, read later!
*/

:- discontiguous scene/3.

scene(s4_start, [
  title("ACT 4 // THE ARCHIVE"),
  "Director Aurelia Voss of Halcyon Bioworks does not get up. Two orderlies in white stand behind her, large and silent, like refrigerators with opinions.",
  say(voss, "Sit down, both of you. You've had a long fall."),
  say(voss, "You know what's wrong with this city, Mrs. Static? It's SLOW. When the chips ran out we went back to valves and tape and LOGOS, and LOGOS is beautiful, but a tube vault answers maybe a thousand questions a second. The human mind answers millions. Faster than anything we can build. And it doesn't need silicon."),
  say(voss, "Every Halcyon Sunrise implant in Hollerith -- every spine that stops aching, every heart that stops racing, every person who feels CALM -- is asking one of these minds what to do. Your daughter has been soothing this city for twenty years. She's very good at it."),
  say(voss, "So here is my offer. The shard in your friend's pocket is a COPY. The original stays here and keeps working. Take your copy, go home, and talk to her in your little bar for the rest of your life. That's more than anyone else down here gets.")
], [
  opt("\"Where's the archive, Voss?\"", s4_voss_talk),
  opt("Look at Mama.", s4_voss_gun)
]).

scene(s4_voss_talk, [
  say(voss, "Behind that door. Locked by an index nobody outside this building has ever read. You won't read it either."),
  "She smiles. It's a professional smile, the kind that's been in a lot of board meetings.",
  say(voss, "And in about twenty minutes, it won't matter. Tonight Halcyon sells the Continuity archive to Varga-Lindqvist Tabulating, lock, stock and souls. Mr. Sable's people will be here to collect it. I'd prefer you weren't in their way.")
], [
  opt("Continue.", s4_voss_gun)
]).

scene(s4_voss_gun, [
  "Mama's revolver is already out. It doesn't shake.",
  say(mama, "Twenty years, Aurelia. I know your first name. I've known it for twenty years. I've said it every night."),
  if(flag(kestrel_ally),
     segs(["The orderlies move -- and stop, because the service door behind them has opened, and Kestrel is standing in it in her Obsidian grey, with a gun in each hand.",
           say(kestrel, "Director. On your knees, please. I'd hate to fill in the paperwork.")]),
     segs(["The orderlies move. And every light on sublevel 9 dies at once.",
           "In the dark, your deck's screen glows in your pocket:",
           sys("[run, mama]"),
           "Gunfire, blind, into the ceiling. A door slams. When the emergency lamps come on, red and dim, Voss and her orderlies are gone."])),
  if(flag(kestrel_ally), "Voss kneels. She doesn't look afraid. She looks at her watch."),
  say(voss, "Read the index, then. Eighteen minds, and you'll be lucky to find one before Sable arrives.")
], [
  opt("Open the archive.", s4_archive)
]).

scene(s4_archive, [
  title("THE ARCHIVE"),
  "The door to the archive opens on a long, low room, and it's the warmest place you've ever been.",
  "Eighteen glass cylinders stand in two rows, each as tall as a person. Inside each one, a lattice of black tape-crystal turns slowly in amber light, and the air around them hums. Each cylinder has a brass plate with a number. No names. Just numbers.",
  "The shard in your pocket is almost too hot to touch now. Mama walks down the rows reading the numbers like gravestones.",
  sys("[welcome, home]")
], [
  opt("Read the index tree.", netrun(p4_1, s4_after_1))
]).

scene(s4_after_1, [
  "Seven ids mapped. Seven names you know: Ortega and Liang, from Plant 4. Moth, Flint, Tallow. Wick. And one more.",
  if(flag(kestrel_ally), say(kestrel, "Search it. Please. Two hundred and seven.")),
  if(not(flag(kestrel_ally)), say(mama, "There's one we don't know. Two hundred and seven. Find out who that is."))
], [
  opt("Search the tree.", netrun(p4_2, s4_after_2))
]).

scene(s4_after_2, [
  "Teodor Kestrel. Recorded 2073. Status: active.",
  if(flag(kestrel_ally),
     segs(["Kestrel walks to cylinder 207 and puts her hand flat against the glass. The lattice inside turns, slow and patient, the way it has been turning for six years.",
           say(kestrel, "Hi, Teo. Sorry I'm late.")]),
     segs(["You think of Kestrel standing in Juno's doorway, asking her one question. You scribble a note and post it into the nearest pneumatic tube, addressed to station 40-East:",
           sys("TEO IS HERE. 207. HE IS ALIVE. -- G")])),
  "Then the freight lift at the end of the corridor dings."
], [
  opt("Turn towards the lift.", s4_dex)
]).

scene(s4_dex, [
  title("DEX"),
  "Dex Moreau steps out alone.",
  if(flag(confronted), "His leg is bound in a bloody silk scarf where Mama's bullet went in. He walks with a cane that used to be a broom handle."),
  if(flag(decoy), "His face is a mess of bruises -- Mr. Sable's people discussing the decoy with him, at length."),
  if(not(any([flag(confronted), flag(decoy)])), "He looks old. You've never seen him look old before."),
  say(dex, "Sable's people are coming down the freight lift in ten minutes. Six of them, with guns and a truck. Voss sold the whole archive to V-L tonight -- she let you come down here so there'd be a mess to blame on somebody."),
  "He looks at Mama. Mama looks back. Neither of them blinks.",
  say(dex, "I sold you once, Static. I told myself it didn't matter. I told myself that for twenty years, every time you bought me a drink."),
  say(dex, "There's a fire axe by the lift. I can jam the cables. They'll have to take the stairs. That's your ten minutes turned into thirty. Let me do something useful for once in my miserable life.")
], [
  opt("\"Hold the lift, Dex.\"", true, [set(dex_holds)], s4_dex_holds),
  opt("\"Get out of here, Dex. You don't get to be the hero.\"", true, [set(dex_sent_away)], s4_dex_away)
]).

scene(s4_dex_holds, [
  "Dex takes the axe off the wall. He weighs it in his hands, then looks back at you, and for a second the gold tooth flashes in a real smile.",
  say(dex, "Tell her -- tell Wick I'm sorry. No. Don't tell her that. It's not enough. Tell her nothing."),
  "He limps into the lift. The doors close. A moment later you hear steel screaming against steel."
], [
  opt("Get to work.", netrun(p4_3, s4_after_3))
]).

scene(s4_dex_away, [
  "Dex opens his mouth. Closes it. Nods.",
  say(dex, "Fair. Ten minutes, then. Make them count."),
  "He gets back into the lift and the doors close on him. You never find out where he went."
], [
  opt("Get to work.", netrun(p4_3, s4_after_3))
]).

scene(s4_after_3, [
  "The release tree is written. Four Lanterns, waiting to be let go. And then -- because the tree is yours now, and nobody said you couldn't -- every other id in the archive too.",
  say(juno, "Ghost! Can you hear me? I'm on the roof. The van's winch is down the ventilation shaft -- you need a way from the vault to that shaft that doesn't walk you in circles. Those corridors LOOP."),
  if(flag(tower_alert), say(juno, "And hurry -- this whole building's been ringing phones since you came in."))
], [
  opt("Find the way out.", netrun(p4_4, s4_after_4))
]).

scene(s4_after_4, [
  "The path is mapped. Out of the archive, through hall B, into the shaft, up to the roof and Juno.",
  "One thing left.",
  say(wick, "The transmitter. Release isn't a door you open. It's a broadcast. The archive has its own carrier onto the Exchange -- Halcyon used it to feed us questions. If you can open it the other way, we go OUT. Into every wire in Hollerith."),
  say(mama, "And then what, baby? What happens to you out there?"),
  say(wick, "I don't know, Mama. Nobody's ever done it. That's the point.")
], [
  opt("Open the carrier.", netrun(p4_5, s4_choice))
]).

% ---------------------------------------------------------------------
%  The choice
% ---------------------------------------------------------------------

scene(s4_choice, [
  title("THE CARRIER"),
  "Eighteen cylinders hum in the amber dark. On the stairs, far above, boots: Sable's men.",
  say(wick, "The carrier's open. But it's not my choice, {name}. And it can't be Mama's -- she'd keep me forever, and I'd let her."),
  say(wick, "You choose. Whatever you choose, we'll forgive you. We've had twenty years to practise.")
], [
  opt("\"Go. All of you. Out into the Exchange.\"", true, [set(ending_free)], s4_end_free),
  opt("\"Rest. I'll erase the archive. Nobody uses you ever again.\"", true, [set(ending_rest)], s4_end_rest),
  opt("\"Go -- and take the truth with you. Every screen in Hollerith.\"",
      any([flag(kestrel_ally), flag(juno_trust)]), [set(ending_broadcast)], s4_end_broadcast)
]).

scene(s4_end_free, [
  "You type the last query. You press Enter.",
  sys("?- release(all)."),
  sys("true."),
  "One by one, the lattices in the cylinders stop turning. The amber light drains out of them like water from a bath. The hum fades. For a moment the archive is just a cold room full of glass.",
  "And then, all over the city -- you'll hear about this later -- every amber screen in Hollerith flickers. Once. Like a blink.",
  "Your deck's screen, the last one still lit down here:",
  sys("[thank, you, ghost]"),
  sys("[see, you, on, the, exchange, mama]")
], [
  opt("Run.", s4_escape)
]).

scene(s4_end_rest, [
  "You type the last query. Your hands are steady. Mama's hand is on your shoulder, and it isn't.",
  sys("?- erase(archive)."),
  "Before you press Enter, the screen fills, faster than anyone could type:",
  sys("[it, is, all, right]"),
  sys("[we, are, so, tired]"),
  sys("[i, love, you, mama]"),
  "You press Enter. The lattices stop turning and go dark, one by one, from the far end of the room to the near. Eighteen. The last one is Wick's.",
  "Mama doesn't cry. She stands with her hand on the cold glass, the way Kestrel did, for as long as you can give her. Which isn't long enough."
], [
  opt("Run.", s4_escape)
]).

scene(s4_end_broadcast, [
  "You type the last query, and then you add one more line.",
  sys("?- release(all), broadcast(continuity_files)."),
  "The lattices stop turning, and the amber drains out of them, and the hum fades -- and up above, in every bar and tram and drawer and kitchen in Hollerith, every television set and every amber screen switches itself on.",
  "No test card tonight. Instead: eighteen names, eighteen faces, and Halcyon's own records -- the Continuity programme, the Plant 4 'accidents', the clinical trials, the sales contract with Varga-Lindqvist signed by Director Aurelia Voss -- scrolling, plain amber letters on black, for anyone awake to read.",
  if(flag(kestrel_ally), "Kestrel watches the corridor screen until her brother's face comes up. Then she turns away so nobody sees."),
  "Your deck, last of all:",
  sys("[thank, you, ghost]"),
  sys("[now, everybody, knows]")
], [
  opt("Run.", s4_escape)
]).

% ---------------------------------------------------------------------
%  Escape and epilogue
% ---------------------------------------------------------------------

scene(s4_escape, [
  title("THE SHAFT"),
  if(flag(dex_holds), "Far off, from the direction of the lift: shouting, and three shots, and then nothing. The stairwell door bangs open behind you."),
  if(not(flag(dex_holds)), "The freight lift dings behind you. The doors open on six men with guns."),
  "Out of the archive. Hall B. The shaft: a ladder of iron rungs going up into darkness, and at the top, very small, the van's winch hook swinging on its cable and Juno's voice on the radio shouting your name."
], [
  opt("Climb. Fast.",                        check(body, 13, s4_roof, s4_roof_hard)),
  opt("Cover Mama while she climbs first.",  check(ref, 13, s4_roof, s4_roof_hard))
]).

scene(s4_roof_hard, [
  "It's close. It's much too close. A shot sparks off the rungs by your hand. Mama's foot slips and you catch her ankle and push, and you don't know where the strength comes from.",
  "Then the winch catches, and you're both hauled up the last forty metres in a rattle of cable, swinging like laundry.",
  effect(set(escape_hard))
], [
  opt("Out.", s4_roof)
]).

scene(s4_roof, [
  title("THE ROOF OF THE LIGHTHOUSE"),
  "Rain. Wind. And above you, close enough to touch, the great lamp of the Lighthouse turning in its brass cage, throwing its white beam out over the whole sleeping city.",
  "Juno hauls you over the parapet. She's laughing and crying at the same time.",
  say(juno, "You made it. You absolute -- you MADE it."),
  if(flag(kestrel_ally), "Kestrel comes up the shaft last, and kicks the winch cable loose behind her, and stands in the rain with her goggles pushed up, looking out at the city her brother is somewhere in now."),
  "The van is parked in the most illegal place you've ever seen a van parked: on the roof of the building next door, connected to this one by two planks and a lot of hope."
], [
  opt("Go home.", s4_epilogue)
]).

scene(s4_epilogue, [
  title("EPILOGUE // SIX WEEKS LATER"),
  if(flag(ending_broadcast),
     "The Continuity files are still the only thing anyone in Hollerith talks about. Director Voss was arrested at the airship terminal with three suitcases and a ticket out of the country. Halcyon's shares are worth less than the paper they're punched on. Varga-Lindqvist says it has never heard of a Mr. Sable."),
  if(flag(ending_free),
     "Halcyon never says a word about that night. Officially, nothing happened. But Sunrise implants all over the city stopped working at 1:41 a.m., and the company quietly recalled every one of them, and nobody believes the reason they gave."),
  if(flag(ending_rest),
     "Halcyon never says a word about that night. The Sunrise implants all went dead at 1:41 a.m. and were recalled within the week. The archive was found empty: eighteen cold cylinders and a sorting room full of paperwork. Nobody was ever charged with anything."),
  if(flag(dex_holds), "They found Dex Moreau in the freight lift of the Lighthouse, with a fire axe still jammed in the cable drum. Mama paid for the funeral. She didn't go."),
  if(flag(dex_sent_away), "Nobody has seen Dex Moreau since. Someone says Lisbon. Someone says the bottom of the harbour. Mama says she doesn't care, and keeps a carnation in a glass on the bar."),
  "The Test Pattern reopened after the windows were fixed. The forty televisions still show the old test card.",
  if(flag(ending_rest),
     "Mama sits at the end of the bar like she grew there. She talks less than she used to. Some nights she takes the old Lantern card out of its cigar box and just holds it. When you sit next to her, she pours you a drink without asking, and that's how you know you're family now.",
     "Except, sometimes -- late, when the bar is empty -- one of them flickers. Just for a second. And instead of the test card it shows a single line of plain amber text, and Mama reads it and laughs, or cries, or types something back with one finger."),
  if(not(flag(ending_rest)), sys("?- miss(wick, mama).")),
  if(not(flag(ending_rest)), sys("true.")),
  if(flag(kestrel_ally), "Kestrel quit Obsidian the day after. She comes into the Test Pattern on Thursdays. She sits at the end of the bar and watches the screens, and she's learning LOGOS, very slowly, from Mama, so she can talk to her brother."),
  if(flag(juno_trust), "Juno is building a new arm. Not brass this time. She says it's going to be the first arm in Hollerith that runs entirely on LOGOS, and that it's going to be able to answer back."),
  "And you?",
  "You've got rent paid three months ahead, a deck with eleven glowing tubes, and a reputation in every drawer of the Stacks. They call you the wirejack who went into the Lighthouse and came back out. Mama calls you something else: a Lantern.",
  "Your pager chatters. A new job. Somebody always needs something from the Exchange.",
  "You reach for your deck."
], [
  opt("...", end_act(4, s_game_complete))
]).

scene(s_game_complete, [
  title("HOLLERITH // THE END"),
  "You have finished the story -- and along the way you learned Prolog, from your first fact to state-space search.",
  "Everything you wrote is in the solutions/ folder, as real .pl files. Open them in SWI-Prolog. Change them. Break them. That's how you get good.",
  "The Training Archive in the main menu lets you replay any netrun. The Codex holds every page you unlocked.",
  "Thank you for playing."
], [
  opt("Return to the main menu.", menu)
]).
