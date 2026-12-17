/*  act1_scenes.pl -- ACT 1: "GHOST IN THE STACKS"

    SPOILER WARNING: this file is the story. Play first, read later!
*/

:- discontiguous scene/3.

% ---------------------------------------------------------------------
%  Prologue
% ---------------------------------------------------------------------

scene(s_boot, [
  title("HOLLERITH // 2079"),
  "Forty years ago the silicon ran out. The embargo closed the chip foundries, the clean rooms went dark, and the rest of the world moved on without us.",
  "Hollerith didn't. Hollerith dug its grandfathers' mainframes out of storage, re-tubed them, re-wired them, and kept going. Today the city runs on vacuum-tube logic vaults, magnetic tape, punch cards and pneumatic mail. Every screen glows amber. Every street hums at sixty hertz.",
  "And under all of it, older than any of it, the Exchange: the great wired switchboard that connects every machine in the city to every other one."
], [
  opt("Plug in.", create_character(s_coffin))
]).

scene(s_coffin, [
  title("ACT 1 // GHOST IN THE STACKS"),
  "You live in the Stacks: a forty-storey warehouse that used to hold the census cards of the entire nation. Now it holds people, filed in steel drawers two metres long and one metre wide.",
  "Yours is drawer 31-C. Mattress, shelf, a single amber screen, and a brass vent that whistles when the trolleys pass.",
  if(role(wirejack), "Your deck sits on the shelf: three dead consoles cannibalised into one, eleven vacuum tubes glowing in a row like little orange teeth. The only thing you own worth stealing."),
  if(role(enforcer), "Your revolver sits on the shelf next to a deck you bought last month and barely understand. Guns are getting cheaper. Wirejacks are getting richer. You can do arithmetic."),
  if(role(broker), "Your pager has chewed out seventeen paper strips overnight, all from people who owe you money or want you to owe them. On the shelf, a deck you took as payment for a debt. You've been teaching yourself. Slowly."),
  if(role(tinker), "Your workbench takes up half the drawer. On it, a deck you rebuilt from the chassis up: hand-wound coils, re-gassed tubes, a keyboard from a 1970s teletype. You understand every circuit in it. You understand nothing of what it says."),
  "The rent slot clatters and spits out a punched card. You hold it up to the light and read the holes:",
  sys("STACKS AUTHORITY: RENT OVERDUE. 400 CHITS. DRAWER WILL BE RE-FILED IN 7 DAYS."),
  "You have {chits} chits. The arithmetic is not on your side.",
  "Then your pager buzzes and prints a thin paper strip:",
  sys("MAMA STATIC -- HEARD YOU BEEN POKING THE EXCHANGE WITH A TOY DECK. TEST PATTERN. TONIGHT. DONT MAKE ME CLIMB 40 FLOORS."),
  "Mama Static. Everyone in the Stacks knows the name. She taught half the wirejacks in the city -- the half that are still alive."
], [
  opt("Check your gear first.", not(flag(checked_gear)), [set(checked_gear)], s_gear),
  opt("Head to the Test Pattern.", s_pixel)
]).

scene(s_gear, [
  "Coat. Pager. Deck. Spare tubes wrapped in a sock. A roll of mint lozenges of uncertain age.",
  if(role(enforcer), "And the revolver, of course. You check the cylinder twice. Habit."),
  if(role(tinker), "You add a soldering pencil, a coil of copper wire, and three different screwdrivers, because you have never once regretted bringing a screwdriver."),
  if(role(broker), "You also bring a little notebook of who at the Test Pattern owes you favours. It's a thick notebook. It's a good notebook."),
  if(role(wirejack), "You run a self-test on the deck. Four tubes flicker, two relays stick, and the tape motor makes a noise like a cat being politely strangled."),
  "Good enough. It always is, until it isn't."
], [
  opt("Head to the Test Pattern.", s_pixel)
]).

% ---------------------------------------------------------------------
%  The Test Pattern -- training with Mama Static
% ---------------------------------------------------------------------

scene(s_pixel, [
  "The Test Pattern is a bar in a basement under a dumpling shop. One whole wall is televisions -- forty old cathode-ray sets stacked like bricks -- and every one of them shows the same thing: the old broadcast test card, the circle and the colour bars and the Indian-head logo, frozen there since the last station went off the air. It smells of soy, hot dust, and ozone.",
  "Mama Static sits at the end of the bar like she grew there. Seventy, maybe. Eyes replaced with two little camera lenses in brass housings that whirr when she focuses. Coloured telephone wire braided through her grey hair like ribbons. She looks at you the way a repairman looks at a radio.",
  say(mama, "So you're {name}. Smaller than I pictured."),
  say(mama, "I'll be straight with you. That Exchange you've been playing on -- the menus, the little animated mascots, the corp jingles? That's paint. Underneath it, every machine in this city still runs on something older.")
], [
  opt("\"Something older?\"", s_logos),
  opt("\"Why me?\"", not(flag(asked_why)), [set(asked_why)], s_whyme)
]).

scene(s_whyme, [
  say(mama, "Because last month you broke into the Transit Authority's announcement tapes and made every trolley stop on Line 4 announce itself in a duck voice. For six hours."),
  "She almost smiles.",
  say(mama, "Sloppy. Funny. But sloppy. You left fingerprints all over it. Talent with no technique gets you killed in this city, and I'm tired of going to funerals.")
], [
  opt("\"So what's underneath the paint?\"", s_logos)
]).

scene(s_logos, [
  say(mama, "When the chips ran out, the people who saved this city had one problem: the old machines were slow and stupid, and there were no new ones coming. So they stopped writing programs that tell machines HOW to do things. They wrote down what was TRUE, and let the machines work out the rest."),
  say(mama, "The language was called Prolog. The protocol they built on it, they called LOGOS. Facts. Rules. Questions. That's all it is."),
  say(mama, "The corps painted their menus over it, but they never replaced the foundation. They couldn't. So every lock, every camera, every security watchdog in Hollerith -- somewhere deep in a tube vault it's asking a LOGOS engine: 'Is this allowed?'"),
  say(mama, "Learn to talk to that engine, and the city talks back."),
  "She slides a cable across the bar. The plug is brass, worn smooth by a thousand hands.",
  say(mama, "My training construct. Jack in.")
], [
  opt("Jack in.", netrun(p1_1, s_after_p1))
]).

scene(s_after_p1, [
  "You surface. The bar swims back into focus. Somebody has put a glass of something brown next to your hand.",
  say(mama, "Facts and questions. That's the whole trick -- everything else is details."),
  say(mama, "But yes-or-no gets slow. Sometimes you don't know what to ask about. Sometimes you want the machine to tell YOU.")
], [
  opt("\"Show me.\"", netrun(p1_2, s_after_p2))
]).

scene(s_after_p2, [
  "The bar is filling up. Three trolley mechanics in oil-black overalls argue about a ball game on the radio. A kid with a homemade hearing-aid antenna sells something under the counter.",
  say(mama, "Variables. Holes the machine fills for you. Back when I ran with the Lanterns, we could empty a corp's payroll tapes with three variables and a bad attitude.")
], [
  opt("\"Who were the Lanterns?\"", not(flag(asked_lanterns)), [set(asked_lanterns)], s_lanterns),
  opt("\"Next lesson.\"", netrun(p1_3, s_after_p3))
]).

scene(s_lanterns, [
  "Something closes in her face, like a shutter coming down.",
  say(mama, "A crew. Five runners. Best on the Exchange, for about a year and a half."),
  say(mama, "Now there's one."),
  "She taps your glass.",
  say(mama, "Drink. Then work.")
], [
  opt("\"Next lesson.\"", netrun(p1_3, s_after_p3))
]).

scene(s_after_p3, [
  say(mama, "You're quicker than you look. AND is a comma. Now you need OR -- and a way to say two things are different.")
], [
  opt("Jack back in.", netrun(p1_4, s_graduation))
]).

scene(s_graduation, [
  "When you surface this time, Mama is looking at you differently. Like a radio that finally caught a station.",
  say(mama, "Facts. Questions. Variables. And, or, not-equal. That's enough to READ any machine in this city. It's not enough to CHANGE one. For that you'll need to write your own facts. Your own rules."),
  "The door at the top of the stairs bangs open. A man comes down in a camel-hair coat that costs more than your building: silver hair, gold tooth, a carnation in his lapel, and the relaxed walk of someone who has never once been the one who got shot.",
  say(dex, "Mama. And this must be the prodigy."),
  say(mama, "Dex. If you're here, somebody's about to get rich or get dead.")
], [
  opt("Listen to Dex.", s_dex_offer)
]).

% ---------------------------------------------------------------------
%  The job
% ---------------------------------------------------------------------

scene(s_dex_offer, [
  "Dex Moreau slides onto the stool beside you and orders a gin with a cherry in it.",
  say(dex, "Halcyon Bioworks. You know them -- the implant people. 'A Halcyon Sunrise in every spine.' They've got a relay station out at Pier 9, in the Spool Yards. Old building. Old security. LOGOS all the way down."),
  say(dex, "In the core room there's a lattice shard. Black casing, about so big. My client wants it. Fifteen hundred chits for a night's work."),
  "Mama says nothing. She's watching Dex the way a cat watches a dog."
], [
  opt("\"I'm in.\"", s_dex_accept),
  opt("\"Fifteen hundred? Make it two thousand.\"", not(flag(negotiated)), [set(negotiated)],
      check(cool, 12, s_dex_neg_ok, s_dex_neg_fail)),
  opt("\"What's on the shard?\"", not(flag(asked_shard)), [set(asked_shard)], s_dex_shard)
]).

scene(s_dex_hub, [
  "Dex eats his cherry and waits."
], [
  opt("\"I'm in.\"", s_dex_accept),
  opt("\"Fifteen hundred? Make it two thousand.\"", not(flag(negotiated)), [set(negotiated)],
      check(cool, 12, s_dex_neg_ok, s_dex_neg_fail)),
  opt("\"What's on the shard?\"", not(flag(asked_shard)), [set(asked_shard)], s_dex_shard)
]).

scene(s_dex_shard, [
  say(dex, "Don't know, don't care, and if you're smart, neither do you. My client is paying for discretion. Discretion means not asking what's on the shard."),
  "Out of the corner of your eye, you see Mama's fingers tighten on her glass."
], [
  opt("Back to business.", s_dex_hub)
]).

scene(s_dex_neg_ok, [
  "You hold his gaze and don't blink. Dex laughs -- a real laugh, surprised out of him.",
  say(dex, "Two thousand. Mama, I like this one."),
  effect(set(pay_bonus))
], [
  opt("Continue.", s_dex_hub)
]).

scene(s_dex_neg_fail, [
  say(dex, "Kid, I was haggling before your mother learned to tie her shoes. Fifteen hundred. It's a good number. Learn to love it.")
], [
  opt("Continue.", s_dex_hub)
]).

scene(s_dex_accept, [
  say(dex, "Excellent. My driver will pick you up at midnight. Name's Juno. Don't touch her radio."),
  "He leaves a tip bigger than your rent and walks out into the rain.",
  "The moment the door closes, Mama's hand is on your wrist. Her grip is stronger than it has any right to be.",
  say(mama, "Listen to me. Whatever's on that shard -- you don't plug it into your head. You don't plug it into your deck. You hand it over and you walk away. Promise me.")
], [
  opt("\"I promise.\"", true, [set(promised_mama)], s_juno),
  opt("\"I don't make promises I might break.\"", s_juno)
]).

scene(s_juno, [
  if(flag(promised_mama), "She lets go. She doesn't look reassured.", "She lets go. 'Smart,' she says, and it doesn't sound like a compliment."),
  title("MIDNIGHT"),
  "Juno's delivery van is older than both of you put together: round headlamps, a diesel engine that shakes your teeth, a dashboard full of toggle switches. Juno herself is maybe twenty-five, with a shaved head, a dozen piercings, and a left arm made of brass and black bakelite that ticks softly when she shifts gears.",
  "The radio plays something with a lot of shouting and a lot of saxophone. You don't touch it.",
  say(juno, "So you're the new runner. Here's the deal. Halcyon's system needs to believe you're staff. I got you a blank identity. Alias: ghost. Just ghost."),
  say(juno, "Problem is, the system's never heard of ghost. You'll have to write yourself in."),
  "Write yourself in. Not ask the database. TELL it."
], [
  opt("Ask about her arm.", true, [set(juno_trust)], s_juno_arm),
  opt("Ride in silence.", s_docks)
]).

scene(s_juno_arm, [
  "She glances at it like she'd forgotten it was there.",
  say(juno, "Factory floor. Halcyon Plant 4. A press came down when it shouldn't have. Machine took the arm. Halcyon took the medical bills out of my severance."),
  say(juno, "So yeah. Dex pays fine. But I'm not doing this for the money.")
], [
  opt("Continue.", s_docks)
]).

% ---------------------------------------------------------------------
%  Pier 9
% ---------------------------------------------------------------------

scene(s_docks, [
  title("PIER 9 // THE SPOOL YARDS"),
  "Rain. The Spool Yards are where the tape freighters dock: cranes lifting pallets of magnetic reels the size of tractor wheels, stacked in rows under tarpaulins. And in the middle of it, a squat concrete block with a painted sign: a smiling yellow sun, HALCYON BIOWORKS -- RELAY 9.",
  "One guard in a lit booth by the gate, listening to a ball game on a transistor radio. A chain-link fence. A side door with a rotary combination dial.",
  say(juno, "Your call, ghost. I'll be on the radio. Get inside, find an access node, and jack in.")
], [
  opt("Slip over the fence while the guard listens to his game.", check(ref, 12, s_in_clean, s_in_noisy)),
  opt("Walk up to the booth and bluff your way in.", check(cool, 12, s_in_clean, s_in_noisy)),
  opt("Crack the side door's combination dial.", check(tech, 12, s_in_clean, s_in_noisy))
]).

scene(s_in_clean, [
  "Smooth. No alarm bells, no shouts, no footsteps behind you. Just the hum of transformers and the drip of rain through a cracked skylight.",
  say(juno, "Nice. You're a natural. Maintenance corridor, second door on the right.")
], [
  opt("Find the access node.", s_access_node)
]).

scene(s_in_noisy, [
  "Not your smoothest moment. You get inside -- but somewhere in the building, a mechanical counter clicks over by one. You hear it: a single, polite tick.",
  say(juno, "Uh. Something clicked on the security loop. Clock's running, ghost. Move."),
  effect(set(alarm))
], [
  opt("Find the access node.", s_access_node)
]).

scene(s_access_node, [
  "The maintenance corridor smells of dust and machine oil. Halfway down, a grey steel panel with a brass jack socket and a little amber lamp. An access node, old enough to vote.",
  say(juno, "First door wants clearance. The database doesn't know you exist yet. Fix that.")
], [
  opt("Jack in.", netrun(p1_5, s_after_p5))
]).

scene(s_after_p5, [
  "The first door unlocks with a heavy clunk of solenoids. Beyond it, a tiled corridor that ends in a thicker door stencilled LAB.",
  "That one stays shut.",
  say(juno, "Weird. The lab door's not even checking your clearance -- its RULE is gone. Some tech botched a tape update. It's asking a question nobody can answer, so it says no to everyone. Write it a new rule.")
], [
  opt("Jack in.", netrun(p1_6, s_after_p6))
]).

scene(s_after_p6, [
  "The lab is long and cold and lined with glass jars. In each one, an implant floats in yellow fluid: brass vertebrae, glass eyes with tiny tubes behind them, hands of steel and bakelite, things you don't have names for.",
  if(flag(juno_trust), say(juno, "...Plant 4 cast the housings for those. I used to clean the presses. Keep moving.")),
  "At the end of the lab, three camera turrets -- big boxy television cameras on motorised mounts -- swing slowly back and forth.",
  say(juno, "Camera loop. Same story -- its ignore-list rule got wiped. Right now they'll flag anyone who walks through. Fix it.")
], [
  opt("Jack in.", netrun(p1_7, s_after_p7))
]).

scene(s_after_p7, [
  "The cameras swing past you as if you were furniture. You walk straight under them.",
  "Beyond the lab: the core room door, and behind it, the relay mesh. Hundreds of telephone relays in glass-fronted cabinets, clicking in the dark, one-way paths of current.",
  if(flag(alarm), say(juno, "Ghost, that counter just ticked again. Somebody's going to come and look. Hurry.")),
  say(juno, "Core gate only opens for traffic with a valid route from the entry node. Find the route.")
], [
  opt("Jack in.", netrun(p1_8, s_core))
]).

% ---------------------------------------------------------------------
%  The shard
% ---------------------------------------------------------------------

scene(s_core, [
  title("THE CORE"),
  "The core room is cold enough to see your breath. Tape drives line the walls, their reels twitching back and forth. And in the middle, alone on a pedestal under a single bare bulb, a black lattice shard in a cradle of braided wire.",
  "It's smaller than you expected. When you reach for it, it's warm. Warm like skin.",
  "Your deck's little amber screen flickers. A line of text appears, in the plain block letters of a LOGOS terminal:",
  sys("?- who(are, you)."),
  "Nobody typed that. You're the only one jacked in.",
  if(flag(promised_mama), "Mama's voice in your head: You don't plug it in. You hand it over and walk away.")
], [
  opt("Pull the shard from its cradle. Now.", s_pull),
  opt("Answer it.", true, [set(answered_shard)], s_answer)
]).

scene(s_answer, [
  "Your fingers move before your brain catches up. You type:",
  sys("ghost."),
  "A pause. The tape drives stop twitching. Then:",
  sys("?- trust(ghost)."),
  "Then the text is gone, as if it had never been there."
], [
  opt("Pull the shard.", s_pull)
]).

scene(s_pull, [
  "You pull the shard. The cradle lets go with a soft click.",
  "Every light in the building dies at once. Emergency lamps flicker on, red, along the floor. Somewhere, an old-fashioned alarm bell starts to ring.",
  say(juno, "GHOST. You've got company. One heat signature, coming fast through the lab. Heavy augments. That's not a night watchman -- that's Obsidian.")
], [
  opt("Turn around.", s_kestrel)
]).

scene(s_kestrel, [
  "She steps out of the dark between the tape cabinets like she was part of it. Tall, in a long grey trench coat over plated armour, round dark goggles with brass rims. On her collar, the Obsidian Security pin: a black glass arrowhead.",
  if(flag(alarm), "Behind her, two security drones hover on whining propellers, their little searchlights crawling across your chest."),
  say(kestrel, "Put the shard on the floor, runner. Slowly. Nobody needs to get hurt tonight."),
  "A pause.",
  say(kestrel, "Well. Nobody needs to get hurt MUCH.")
], [
  opt("Fight.",                    not(flag(alarm)), [], check(ref, 13, s_fight_win, s_hurt)),
  opt("Fight -- drones and all.",  flag(alarm),      [], check(ref, 15, s_fight_win, s_hurt)),
  opt("Run for the loading bay.",  not(flag(alarm)), [], check(body, 12, s_run_win, s_hurt)),
  opt("Run -- dodge the drones.",  flag(alarm),      [], check(body, 14, s_run_win, s_hurt)),
  opt("Talk your way out.",        true,             [], check(cool, 13, s_talk_win, s_hurt))
]).

scene(s_fight_win, [
  "You move before she expects it: you kick over an emergency lamp and it shatters in a burst of red glass. In the half-second her goggles take to adjust, you're past her and running.",
  if(flag(alarm), "One drone clips a tape cabinet chasing you and goes down in a shower of sparks and unspooling tape."),
  "Behind you, she doesn't shout. She doesn't swear. Somehow that's worse."
], [
  opt("Get to the van.", s_van)
]).

scene(s_run_win, [
  "You run. Through the lab, past the floating implants, out through a loading bay shutter that Juno cranks open from outside just as you reach it.",
  "Rain hits your face. The van is already rolling. You dive in through the open side door and it slams shut behind you."
], [
  opt("Breathe.", s_van)
]).

scene(s_talk_win, [
  say(you, "Your client's paying you to bring it back. Mine's paying me to bring it out. Neither of them pays enough for us to die in a tape room."),
  "A long silence. The goggles tilt, like she's reading you.",
  say(kestrel, "...Go."),
  "You don't wait for her to change her mind. As you pass, she says, very quietly:",
  say(kestrel, "Don't let it talk to you."),
  effect(set(kestrel_warned))
], [
  opt("Get to the van.", s_van)
]).

scene(s_hurt, [
  "It goes wrong. It goes very wrong, very fast.",
  "You get out -- you're never quite sure how -- but not before something hot tears across your ribs. You fall into the van with your hand pressed to your side and the shard still clenched in your other fist.",
  say(juno, "Hold on. HOLD ON. I know a back-room surgeon. She's cheap. Mostly sober."),
  effect(set(hurt))
], [
  opt("Hold on.", s_van)
]).

scene(s_van, [
  title("ESCAPE"),
  "The Spool Yards blur past in streaks of sodium orange. Juno drives like the city owes her money.",
  if(flag(hurt), "The surgeon stitches you up on the counter of a closed laundromat, by the light of a gooseneck lamp. Three hundred chits, payable when you have them, and not a single question. Worth it."),
  say(juno, "That was Obsidian Security. Corp hunters. Halcyon doesn't send Obsidian after a data shard, ghost. They send Obsidian after things they really, REALLY want back."),
  "The shard sits in your lap. Still warm."
], [
  opt("Go back to the Test Pattern.", s_back_pixel)
]).

scene(s_back_pixel, [
  title("THE TEST PATTERN // 6 A.M."),
  "The bar is empty except for Mama, Dex, and forty frozen test cards glowing on the wall.",
  "Dex counts out the brass chits in neat stacks, with a showman's flourish.",
  if(flag(pay_bonus), effect(money(2000)), effect(money(1500))),
  say(dex, "My client will collect tomorrow night. Keep it safe until then -- and keep it OFF the Exchange."),
  "He leaves. Your pager prints a strip:",
  sys("STACKS AUTHORITY: PAYMENT RECEIVED. DRAWER 31-C IN GOOD STANDING."),
  effect(money(-400)),
  if(flag(hurt), "You send the surgeon her three hundred."),
  if(flag(hurt), effect(money(-300))),
  "Mama hasn't said a word. She's staring at the shard on the bar between you. She doesn't touch it. She looks at it the way you'd look at a grave.",
  say(mama, "Where did you say this was?"),
  say(you, "Pier 9. The Halcyon relay."),
  say(mama, "...That's not possible."),
  "Before you can ask what she means, your deck -- sitting on the bar, switched off, unplugged -- warms up on its own. The tubes glow, one by one, left to right.",
  "One line of text on the amber screen:",
  sys("?- free(me).")
], [
  opt("...", end_act(1, s2_start))
]).
