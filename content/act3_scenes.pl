/*  act3_scenes.pl -- ACT 3: "LANTERNS"

    SPOILER WARNING: this file is the story. Play first, read later!
*/

:- discontiguous scene/3.

scene(s3_start, [
  title("ACT 3 // LANTERNS"),
  "Nobody answers Kestrel's question, because nobody knows.",
  "On the workbench, the deck's screen flickers:",
  sys("?- name(kestrel, Brother)."),
  sys("[teo, is, here, with, us]"),
  "Kestrel reads it twice. Her face doesn't change at all, which is how you know it's the worst thing that has happened to her in six years.",
  say(mama, "She's Obsidian. She was at the relay. She was in my bar an hour ago with tear gas."),
  say(kestrel, "Yes. And I'm the only person in this room who knows the Lighthouse's patrol rota, door roster and sensor grid. I brought them."),
  "She puts a stack of Obsidian tape cassettes on the workbench."
], [
  opt("\"You're in. We need you.\"", true, [set(kestrel_ally)], s3_trust),
  opt("\"Leave the tapes. Then leave.\"", s3_distrust)
]).

scene(s3_trust, [
  say(kestrel, "Thank you."),
  say(mama, "If you sell us out, I'll know before you finish the sentence."),
  say(kestrel, "Somebody already sold you out once, Mrs. Static. I know how that ends. I've seen the archive index -- what's left of the people who were sold.")
], [
  opt("Get to work.", s3_plan)
]).

scene(s3_distrust, [
  "Kestrel nods, as if she expected nothing else.",
  say(kestrel, "Fair. The tapes are yours either way. If you need me, leave a strip at pneumatic station 40-East. I'll be on shift the night you go in. I'll find you."),
  "She leaves. Mama watches the door for a full minute after it closes.",
  say(mama, "Thank you. I couldn't have trusted her. Not yet.")
], [
  opt("Get to work.", s3_plan)
]).

scene(s3_plan, [
  title("THE PLAN"),
  "Juno clears the workbench and unrolls a blueprint of Halcyon Tower: sixty floors of concrete and glass, the great revolving lamp on the roof, and below the lobby, nine levels of basement that aren't on the city plans.",
  say(wick, "The archive is on sublevel 9. There's one way down that Obsidian doesn't watch: the PNEUMATIC MAIL. Every floor of the Lighthouse sends its paperwork down a tube to the sorting room on sublevel 9. The main hub is on floor 40. The capsules are big enough for a person, if the person doesn't mind."),
  say(juno, "...I mind. I mind a LOT. That's brilliant."),
  say(mama, "So we need to get to floor 40 without being seen, get into the hub, and ride the mail down sixty-nine floors. First: who's walking the halls, and when.")
], [
  opt("Read the patrol logs.", netrun(p3_1, s3_after_1))
]).

scene(s3_after_1, [
  "Okafor's patrol ends at the pneumatic hub. Then an eleven-minute cigarette break on the roof. That's the window.",
  say(juno, "Problem. If we walk into that tower with my forged card, Obsidian's access log will flag us -- ghost from the relay, me from the Test Pattern. Get us OUT of that log first.")
], [
  opt("Scrub the access log.", netrun(p3_2, s3_after_2))
]).

scene(s3_after_2, [
  say(mama, "Next: how do we get into the building at all? The lobby has eleven guards and a metal detector the size of a tram."),
  if(flag(kestrel_ally),
     say(kestrel, "Forget the lobby. The tower has a dozen doors, and the roster says which ones are manned on which shift. Find the ones that aren't."),
     sys("[the, roster, says, which, doors, are, watched]"))
], [
  opt("Check the door roster.", netrun(p3_3, s3_after_3))
]).

scene(s3_after_3, [
  "The pneumatic hub: never guarded, day or night. And the loading bay: unguarded at night. A way in, and a way down.",
  say(juno, "Doors are only half of it. Most of them want a punch-card key. Let's see what we've got.")
], [
  opt("Compare the keycards.", netrun(p3_4, s3_after_4))
]).

scene(s3_after_4, [
  title("INTERLUDE // THE ROOF"),
  "Night. You find Mama on the garage roof, sitting on an air vent, looking across the Spool Yards at the Lighthouse. Its great lamp turns slowly over the city: a white beam sweeping the rain, every eleven seconds.",
  say(mama, "I let him in, you know. Dex. He was a broker, a good one, he got us jobs. I trusted him with my daughter's life because he made me laugh."),
  say(mama, "I'm seventy years old, {name}. I keep thinking I should be wiser by now.")
], [
  opt("\"It's not your fault. He lied to everyone.\"", true, [set(comforted_mama)], s3_roof_comfort),
  opt("\"You're getting her back. That's what matters now.\"", true, [set(focused_mama)], s3_roof_focus),
  opt("Sit next to her and say nothing.", true, [set(quiet_mama)], s3_roof_quiet)
]).

scene(s3_roof_comfort, [
  say(mama, "...Maybe. Wick would say the same thing. She was always kinder than me."),
  "She bumps your shoulder with hers."
], [
  opt("Continue.", s3_pager)
]).

scene(s3_roof_focus, [
  say(mama, "Getting her back. Yes."),
  "She stands up, knees cracking, and for a moment she looks like the woman who led the Lanterns."
], [
  opt("Continue.", s3_pager)
]).

scene(s3_roof_quiet, [
  "You sit. The lamp sweeps the rain. After a while she leans her head against your shoulder, and neither of you mentions it later."
], [
  opt("Continue.", s3_pager)
]).

scene(s3_pager, [
  "Your pager chatters out a strip.",
  if(flag(decoy), sys("DEX -- YOU SOLD ME A BRICK. SABLE IS NOT A FORGIVING MAN. NEITHER AM I.")),
  if(flag(confronted), sys("DEX -- YOU DONT UNDERSTAND WHAT HALCYON IS. THEY WILL EAT YOU ALIVE. STAY OUT OF THE LIGHTHOUSE. PLEASE.")),
  if(not(any([flag(decoy), flag(confronted)])), sys("DEX -- SABLE STILL WANTS IT. HALCYON WANTS IT. EVERYBODY WANTS IT. GIVE IT TO ME AND I'LL MAKE THIS GO AWAY.")),
  say(mama, "Ignore him. We go in tomorrow night."),
  say(juno, "Then we need the sensors. Kestrel's tapes have the motion grid.")
], [
  opt("Read the sensor grid.", netrun(p3_5, s3_after_5))
]).

scene(s3_after_5, [
  say(juno, "Lobby's critical, so we come in through the loading bay. Last thing: the night roster. Who's actually in the building, floor by floor.")
], [
  opt("Read the roster.", netrun(p3_6, s3_after_6))
]).

scene(s3_after_6, [
  title("THE NIGHT OF THE HEIST"),
  "The rain is heavier than usual. Good. Rain keeps guards inside and cameras blind.",
  "Juno parks the van two streets from the Lighthouse, between a newspaper kiosk and a tram shelter. She hands out the gear: the forged card, the old Lantern card, a coil of rope, a pair of radios with brass dials.",
  if(flag(kestrel_ally), say(kestrel, "I'm on shift tonight on floor 40. I'll take Okafor's cigarette break with her and make it a long one. You'll have fifteen minutes, not eleven.")),
  if(not(flag(kestrel_ally)), "A strip arrives at pneumatic station 40-East, unsigned: OKAFOR TAKES HER BREAK AT 1:10. 11 MINUTES. GOOD LUCK."),
  say(juno, "I'll be on the roof of the Lighthouse with the van's winch by the time you come back up. Don't ask how. Mama -- are you sure about this?"),
  say(mama, "I've been sure for twenty years."),
  "The shard rides in your inside pocket, against your chest. It's warm. Tonight it's almost hot."
], [
  opt("Go in through the loading bay.", check(ref, 13, s3_in_clean, s3_in_rough)),
  opt("Walk in through the loading bay with the forged card, like you belong.", check(cool, 13, s3_in_clean, s3_in_rough)),
  opt("Climb the outside of the freight lift shaft.", check(body, 13, s3_in_clean, s3_in_rough))
]).

scene(s3_in_clean, [
  "In. The loading bay smells of cardboard and diesel. Nobody looks up. The service stairs, forty floors of them, and Mama climbs every one without stopping, although by floor thirty she's breathing like a steam engine.",
  "At 1:10 exactly, Okafor walks past the end of the corridor towards the roof stairs, lighting a cigarette."
], [
  opt("Into the pneumatic hub.", s3_hub)
]).

scene(s3_in_rough, [
  "In -- but not quietly. A guard calls out behind you; you're through a fire door before he finishes the sentence. Somewhere far below, a phone starts ringing, and keeps ringing.",
  effect(set(tower_alert)),
  "Forty floors of service stairs. Mama climbs every one without stopping. At 1:10, Okafor walks past the end of the corridor towards the roof, glancing back over her shoulder."
], [
  opt("Into the pneumatic hub.", s3_hub)
]).

scene(s3_hub, [
  title("FLOOR 40 // PNEUMATIC HUB"),
  "The hub is a round room lined with brass tubes, dozens of them, rising into the ceiling and plunging through the floor, each one labelled with a little enamel plate. The air hisses and thumps. Capsules the size of coffins rattle past in the big freight tubes.",
  "The plate on the largest tube says: SORTING -- SUBLEVEL 9.",
  say(mama, "After you, kid. Hold your breath and try not to think about it."),
  "You climb into a capsule. The lid seals with a sound like a kiss. Then the floor falls away and you drop sixty-nine floors in the dark at the speed of a letter.",
  "You arrive in a heap of paperwork in a dim concrete room. A moment later Mama's capsule thumps down beside yours.",
  "And then a light comes on.",
  "A woman is sitting at the sorting desk, very calmly, in a white coat over a perfect grey suit, with her hands folded. The Halcyon sun is pinned to her lapel in gold.",
  say(voss, "Mrs. Static. Twenty years. I wondered when you'd come for her.")
], [
  opt("...", end_act(3, s4_start))
]).
