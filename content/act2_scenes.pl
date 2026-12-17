/*  act2_scenes.pl -- ACT 2: "THE TAPE THAT TALKS"

    SPOILER WARNING: this file is the story. Play first, read later!
*/

:- discontiguous scene/3.

scene(s2_start, [
  title("ACT 2 // THE TAPE THAT TALKS"),
  "Nobody moves. The tubes in your deck glow steady orange. The line of text waits on the screen, cursor blinking after it:",
  sys("?- free(me)."),
  if(flag(promised_mama), "You promised Mama you wouldn't plug it in. You didn't. It plugged itself in.", "You didn't plug it in. It didn't need you to."),
  say(mama, "Continuity."),
  "She says it like a swear word.",
  say(mama, "Halcyon's dirty little programme. Twenty years ago there were rumours: Halcyon was recording people. Not their voices -- THEM. Their thinking. Onto lattice shards like that one. We went into the Lighthouse to get proof."),
  say(mama, "I never saw a shard that could talk."),
  "The door at the top of the stairs opens. Juno, soaked, with a paper bag of dumplings.",
  say(juno, "Dex said the client comes tomorrow night, so I figured breakfast -- why is everybody looking at the deck like that?")
], [
  opt("Show Juno the screen.", s2_show_juno)
]).

scene(s2_show_juno, [
  "Juno reads it. Puts the dumplings down very slowly.",
  say(juno, "Okay. Okay. Either that's the weirdest watchdog program I've ever seen, or there's somebody in there."),
  say(mama, "It only speaks LOGOS. Whatever it is, it keeps its memories as records. Structured. If we want to know what it is, we read the records."),
  say(juno, "And if it's a trap?"),
  say(mama, "Then it's a trap that asked us for help.")
], [
  opt("Jack in and read the records.", netrun(p2_1, s2_after_1))
]).

scene(s2_after_1, [
  "Six records. A birth in the Stacks. A first run, at the Test Pattern, in 2049. The raid on the Lighthouse, October 31st, 2059. A capture on sublevel 9, the same night. A 'recording', two days later. And a transfer to Relay 9, last year.",
  "Mama's hand is flat on the bar, fingers spread, like she's trying to hold it still.",
  say(mama, "October thirty-first, 2059. That's the night the Lanterns died."),
  say(juno, "There are numbers in here too. Birth years. Integrity readings. Somebody wanted us to do some maths.")
], [
  opt("Run the numbers.", netrun(p2_2, s2_after_2))
]).

scene(s2_after_2, [
  "Born 2033. Twenty-six years old on the night of the raid.",
  "Mama doesn't say anything for a long time. When she does, her voice is very even, the way people's voices go when the alternative is screaming.",
  say(mama, "Wick was born in the Stacks in June of '33. Drawer 9-F. I had her when I was twenty-four. She was the best wirejack I ever saw, and I taught her, and I took her into the Lighthouse."),
  say(mama, "Five of us. Me. Wick. Moth, Flint and Tallow. Someone tipped Halcyon off. We walked straight into Obsidian. I was outside in the van. I heard it all on the radio, and I drove away, because Wick told me to drive away."),
  say(mama, "Halcyon said there were no bodies. I thought that meant they'd burned them.")
], [
  opt("Put a hand on her shoulder.", true, [set(comforted_mama_early)], s2_shoulder),
  opt("\"Who tipped them off?\"", true, [set(asked_tipoff)], s2_tipoff)
]).

scene(s2_shoulder, [
  "She lets it stay there. Then she pats your hand twice, the way you'd pat a dog that did a good job.",
  say(mama, "Later. If there's something in that shard, we don't get to fall apart yet.")
], [
  opt("Continue.", s2_overheat)
]).

scene(s2_tipoff, [
  say(mama, "I spent ten years trying to find out. Every name I had led nowhere. Eventually you stop pulling the thread, because the thread is all you have left."),
  "She looks at the shard.",
  say(mama, "Maybe she knows.")
], [
  opt("Continue.", s2_overheat)
]).

scene(s2_overheat, [
  "A smell of hot dust. One of the tubes in your deck has gone from orange to an angry white.",
  say(juno, "Ghost -- it's cooking. The shard's degrading, and it's pulling more and more power to hold itself together. If it burns out, whatever's in there goes with it."),
  sys("?- stabilise(key)."),
  say(juno, "It's asking for a key. And it's telling us how to compute it.")
], [
  opt("Compute the key.", netrun(p2_3, s2_after_3))
]).

scene(s2_after_3, [
  "The white tube fades back to orange. The deck stops ticking.",
  "And then, for the first time, the shard sends something that isn't a record or a request. It sends a reel of tape. Lists of words."
], [
  opt("Read the tapes.", netrun(p2_4, s2_after_4))
]).

scene(s2_after_4, [
  sys("[yes]"),
  "The screen is blank for a long, long time.",
  sys("[mama, i, waited, twenty, years, for, someone, to, read, me]"),
  "Mama puts her face in her hands. Juno very quietly takes the dumplings and goes to sit on the stairs, to give you both room.",
  "Your pager prints a strip:",
  sys("DEX -- CLIENT MOVED PICKUP TO TONIGHT 10PM. THE TEST PATTERN. BE THERE WITH THE MERCHANDISE."),
  say(juno, "...We're not giving her to Dex. Right? Tell me we're not giving her to Dex.")
], [
  opt("Pager Dex back and stall for time.", check(cool, 12, s2_stall_ok, s2_stall_fail)),
  opt("Ignore Dex. Keep working.", true, [set(ignored_dex)], s2_ignore)
]).

scene(s2_stall_ok, [
  "You send: SHARD UNSTABLE. NEEDS 24H TO COOL OR IT CRACKS IN TRANSIT. YOUR CLIENT WANTS IT WHOLE.",
  "A pause. Then: FINE. TOMORROW 10PM. NOT A MINUTE LATER.",
  effect(set(dex_stalled)),
  say(juno, "Nice. That's a whole extra day.")
], [
  opt("Back to the shard.", netrun(p2_5, s2_after_5))
]).

scene(s2_stall_fail, [
  "You send a message about the shard being unstable. Dex replies in under ten seconds:",
  sys("NICE TRY KID. 10PM."),
  say(juno, "So we've got until ten. Then we've got a problem.")
], [
  opt("Back to the shard.", netrun(p2_5, s2_after_5))
]).

scene(s2_ignore, [
  "You let the pager strip curl up on the bar and don't answer it.",
  say(juno, "Bold. Dex is going to hate that.")
], [
  opt("Back to the shard.", netrun(p2_5, s2_after_5))
]).

scene(s2_after_5, [
  "Eighteen of us.",
  say(juno, "Eighteen... people? On shards like that one?"),
  sys("[in, the, archive]"),
  sys("[here, is, the, index]")
], [
  opt("Read the index.", netrun(p2_6, s2_after_6))
]).

scene(s2_after_6, [
  "All four of them. Wick, Moth, Flint, Tallow. The whole crew that went into the Lighthouse and never came out. And among the other names, two people from Juno's old shift at Plant 4.",
  say(juno, "The press. The press that took my arm, it didn't come down by accident, did it. They needed bodies on the floor that nobody would miss."),
  "Her brass hand closes on the edge of the bar. The wood creaks.",
  effect(set(juno_furious)),
  say(juno, "Where. Where is the archive."),
  sys("[here, are, the, pieces]")
], [
  opt("Splice the pieces together.", netrun(p2_7, s2_after_7))
]).

scene(s2_after_7, [
  "The archive is under the Lighthouse.",
  "Under Halcyon Tower. Where the Lanterns went in twenty years ago. Where they never came out. Wick was there the whole time, sixty floors down, while her mother drank in a basement on the other side of the city.",
  sys("[one, more, thing]"),
  sys("[i, hid, it, so, only, family, would, find, it]"),
  if(flag(asked_tipoff), say(mama, "...The tip-off. Baby, do you know who it was?"))
], [
  opt("Rewind the last tape.", netrun(p2_8, s2_after_8))
]).

scene(s2_after_8, [
  "it was dex who sold us",
  "The forty television sets on the wall hum their one frozen picture. Nobody speaks.",
  say(mama, "Dex. Dex came to the funeral. Dex paid for the flowers."),
  say(mama, "Dex has been buying me drinks in this bar for TWENTY YEARS."),
  "Upstairs, a car door slams. Then another. Then footsteps on the stairs: expensive shoes, and heavier boots behind them.",
  if(flag(dex_stalled), say(juno, "He said tomorrow! He said TOMORROW!"), say(juno, "That's not ten o'clock. That's not even close to ten o'clock."))
], [
  opt("Face the stairs.", s2_dex_arrives)
]).

scene(s2_dex_arrives, [
  title("CHANGE OF PLANS"),
  "Dex comes down first, smiling, carnation in his lapel. Behind him, a thin man in a bowler hat and a grey suit, holding a leather briefcase with a little brass V-L monogram -- Varga-Lindqvist Tabulating, Halcyon's biggest rival. Behind HIM, two very large men in raincoats who do not look like they work in tabulating.",
  say(dex, "Change of plans, kids. My client wanted to meet the merchandise in person. Mr. Sable, the prodigy. Prodigy, Mr. Sable."),
  say(sable, "Charmed. I understand the item is... conversational. How wonderful. Our engineers will be delighted to take it apart."),
  "Mama hasn't turned around. She's looking at Dex in the mirror behind the bar.",
  say(mama, "Hello, Dex.")
], [
  opt("Hand over a decoy -- Juno can rig a dead shard to look alive.", check(tech, 13, s2_decoy_ok, s2_decoy_fail)),
  opt("Tell Dex you know what he did in 2059.",                        check(cool, 13, s2_confront_ok, s2_confront_fail)),
  opt("Go for the shard and run.",                                     check(ref, 13, s2_grab_ok, s2_grab_fail))
]).

scene(s2_decoy_ok, [
  "Under the bar, out of sight, Juno's brass fingers move very fast: a dead tape shard from the junk drawer, a nine-volt battery, two little lamps wired so they flicker. You put it on the bar and slide it over.",
  say(sable, "Hm. Smaller than I imagined."),
  say(dex, "Pleasure doing business."),
  "Sable hands Dex an envelope. They go up the stairs. Juno breathes out for what seems like the first time in a minute.",
  effect(set(decoy)),
  say(juno, "That holds up for about an hour, once their engineers plug it in. Then they come back angry.")
], [
  opt("Continue.", s2_raid)
]).

scene(s2_decoy_fail, [
  "Juno's hands are fast, but Sable's eyes are faster.",
  say(sable, "Oh, please. A battery? Mr. Moreau, I think your associates are being creative."),
  "One of the large men reaches for the real shard on the bar. You get to it first, but not before he gets a fist into your ribs.",
  effect(set(act2_hurt)),
  effect(set(decoy_failed))
], [
  opt("Continue.", s2_raid)
]).

scene(s2_confront_ok, [
  say(you, "October thirty-first, 2059. You sold the Lanterns to Halcyon. Wick told us. She's been waiting twenty years to tell someone."),
  "For one second Dex's smile doesn't move at all. Then it slides off his face like wet paint.",
  say(dex, "...They were going in anyway. Halcyon already knew. Somebody was going to get paid for it. I just -- "),
  say(mama, "You just."),
  "Mama turns around. She has a very old, very well-kept revolver in her hand, and it's pointed at Dex's knee.",
  "The gunshot is shockingly loud in the basement. Dex goes down. Sable steps neatly backwards out of the line of fire, like a man stepping around a puddle.",
  say(sable, "Well. I think this transaction is postponed."),
  effect(set(confronted))
], [
  opt("Continue.", s2_raid)
]).

scene(s2_confront_fail, [
  say(you, "We know what you did in 2059, Dex."),
  say(dex, "Kid, I've done a lot of things in a lot of years. You'll have to be more specific."),
  "He's smiling. He doesn't know you know. And now the large men are looking at you a lot more carefully.",
  say(sable, "Mr. Moreau, your friends seem tense. Gentlemen -- the item, please."),
  "Fists. Chairs. The forty televisions shudder on the wall.",
  effect(set(act2_hurt))
], [
  opt("Continue.", s2_raid)
]).

scene(s2_grab_ok, [
  "You sweep the shard and the deck off the bar in one move and vault over it. The first large man grabs where you were a second ago. Juno kicks a stool into the second one's knees.",
  say(sable, "Oh dear."),
  effect(set(grabbed))
], [
  opt("Continue.", s2_raid)
]).

scene(s2_grab_fail, [
  "You get the shard. You don't get far. A hand like a shovel catches your collar and throws you into the jukebox.",
  effect(set(act2_hurt))
], [
  opt("Continue.", s2_raid)
]).

scene(s2_raid, [
  title("RAID"),
  "Then every window at street level explodes inward at once.",
  "Tear gas canisters bounce down the stairs, hissing white. Through the smoke, the black glass arrowhead on grey coats: OBSIDIAN SECURITY. Halcyon has found its shard.",
  if(flag(confronted), "Sable's men drag Dex up the back stairs, leaving a trail of red on the steps. Sable doesn't hurry. Sable never hurries."),
  if(not(flag(confronted)), "Sable and Dex and the large men vanish up the back stairs, fast and practised, like people who've left a lot of rooms in a hurry."),
  if(flag(act2_hurt), "Your ribs are screaming. You're slower than you should be."),
  say(mama, "Under the bar! There's a trapdoor -- the old trolley tunnel. Go, GO!")
], [
  opt("Drop into the tunnel.", s2_tunnel)
]).

scene(s2_tunnel, [
  "The trapdoor opens onto a ladder and then onto rails: the Line 2 trolley tunnel, abandoned since before you were born, smelling of rust and wet stone. You run in the dark with the shard pressed against your chest. It's warm. It's always warm.",
  "Somewhere behind you, through the gas and the shouting, one voice: calm, female, and you've heard it before.",
  say(kestrel, "Hold fire. HOLD FIRE. I want the shard intact."),
  "Then you're out, into the rain, at the far end of the Spool Yards, and Juno is already running for her garage."
], [
  opt("Follow Juno.", s2_garage)
]).

scene(s2_garage, [
  title("JUNO'S GARAGE // SPOOL YARDS"),
  "Juno's garage is a hangar of dead delivery vans in various states of surgery. A cot, a hot plate, a radio, and a workbench covered in brass fingers that didn't make the cut.",
  if(flag(act2_hurt), "Juno tapes your ribs with something that smells of engine grease and peppermint. 'You'll live,' she says. 'Probably.'"),
  "Mama sits on an upturned crate with the shard in her lap, holding it like you'd hold a sleeping child.",
  "Then: a knock. Three slow raps on the steel door.",
  say(juno, "Nobody knows this place. NOBODY knows this place."),
  "You open the door a crack. Grey coat. Brass-rimmed goggles, pushed up on her forehead now. Hands empty and held where you can see them.",
  say(kestrel, "I'm not here as Obsidian. I'm off the clock. I followed you because I'm better at it than they are, and I came alone because I wanted to talk."),
  if(flag(kestrel_warned), say(kestrel, "I told you not to let it talk to you. I'm guessing you didn't listen. Good.")),
  say(kestrel, "Six years ago my little brother Teo signed up for a Halcyon clinical trial. Paid well. Six weeks later they sent me a letter saying he'd died of a fever, and a box with his watch in it."),
  say(kestrel, "Then last year I was assigned to guard Relay 9. And the thing in that shard asked me my name. Every night. In LOGOS. On a screen nobody else could see."),
  say(kestrel, "Is my brother in that archive?")
], [
  opt("...", end_act(2, s3_start))
]).
