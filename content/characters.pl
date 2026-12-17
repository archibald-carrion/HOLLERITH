/*  characters.pl -- Who talks, and what you can be.  */

% speaker(Id, DisplayName)
speaker(you,     "{name}").
speaker(mama,    "MAMA STATIC").
speaker(dex,     "DEX MOREAU").
speaker(juno,    "JUNO").
speaker(kestrel, "KESTREL").
speaker(shard,   "???").
speaker(wick,    "WICK").
speaker(voss,    "DIRECTOR VOSS").
speaker(sable,   "MR. SABLE").

% role_info(Role, MenuLabel, Description, Stats)
role_info(wirejack,
  "Wirejack -- you live on the Exchange; your body is just where you park",
  "You've been jacking into the Exchange since you were twelve, through decks built from salvaged tubes and stolen relays. Fast hands on a keyboard. Slow in a fight.",
  [int=8, ref=5, tech=6, cool=5, body=5]).
role_info(enforcer,
  "Enforcer -- muscle, reflexes, and a very short fuse",
  "Door work, bodyguard work, and a few jobs you don't talk about. The Exchange is new to you -- but you learn fast when someone's shooting.",
  [int=4, ref=8, tech=4, cool=6, body=7]).
role_info(broker,
  "Broker -- you know a guy, and the guy knows a guy",
  "You make deals. You know who sells what and who owes whom. Now you want to stop paying wirejacks and start being one.",
  [int=6, ref=5, tech=4, cool=8, body=6]).
role_info(tinker,
  "Tinker -- if it has a valve, you can rebuild it",
  "You fix things, build things, and occasionally make things explode on purpose. Hardware you understand down to the solder. Now it's time to learn what it says.",
  [int=6, ref=5, tech=8, cool=5, body=5]).
