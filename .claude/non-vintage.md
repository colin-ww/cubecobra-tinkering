# Non-vintage cards worth knowing (reference, Dec 13)

You only need the data to be complete for **vintage legal + restricted** cards (the README status table checks that).
Outside it: a handful of cards you like, and a top 100 for curiosity. Numbers: 2026-11-10 export, Scryfall 2026-12-12.
`% cubes` = share of the 219,540 non-empty public cubes that play the card; `% core` = share of the 20,714 core cubes.

**Sections:** [1 Your handful](#s1) · [2 Conspiracy / draft matters](#s2) · [3 Arena-only in MB2](#s3) · [4 Top 100 non-vintage](#s4)


## <a name="s1"></a>1. Your handful (Dec 13)

What you like: popular and funny or conspiracy cards that are mostly sane; sometimes just funny with an interesting play pattern (the Beebles).

| You wrote | Card (oid2) | Set | Vintage | % cubes |
|---|---|---|---|---:|
| half | Half-Kitten, Half- (18132), Half-Orc, Half- (18133), Half-Shark, Half- (18134), Half-Squirrel, Half- (18135) | UST | not legal | 0.45–0.49 each |
| worldknit | Worldknit (14621) | CNS | banned | 1.31 |
| advantageous proclamation | Advantageous Proclamation (14555) | CNS | banned | 1.33 |
| nearby planet | Nearby Planet (26827) | UNF | not legal | 0.93 |
| go to jail | GO TO JAIL (18113) | UST | not legal | 1.29 |
| echoing boon | Echoing Boon (16661) | CN2 | banned | 0.59 |
| cogwork librarian | Cogwork Librarian (14566) | CNS | **legal** | 7.69 |
| gifts ungiven | Gifts Ungiven (7224) | CHK | **legal** | 5.33 |
| little girl | Little Girl (7502) | UNH | not legal | 0.15 |
| booster tutor | Booster Tutor (6818) | PAL04 | not legal | 3.47 |
| beeble planeswalker | B.O.B. (Bevy of Beebles) (21058), Legendary Planeswalker, UND | | not legal | 0.63 |

- "half" is my guess: the four Unstable "Half-X, Half-Y" cards. Tell me if you meant something else.
- Little Girl is ½/½ for {HW}. There is **no 1½/1½** card in Scryfall. Unhinged's half-point statlines: Cardpecker 1.5/1, Fraction Jackson 1/1.5, Smart Ass 2.5/1, Vile Bile 2.5/2.5, Stone-Cold Basilisk 2.5/5, and the 3.5s (Assquatch, Bad Ass, Dumb Ass, Fat Ass, Cheap Ass).
- Other Beebles: Blurry Beeble (UST, 0.65), Bamboozling Beeble (UNF, **legal**, 0.30), Bursting Beebles (UNH, 0.17), Pick-a-Beeble (an Attraction, 0.12), Bouncing / Bubbling Beebles (legal).
- Cogwork Librarian and Gifts Ungiven are vintage legal, so they're already in the main data.


## <a name="s2"></a>2. Conspiracy / draft matters

Conspiracies are banned in Vintage (a card type, not a card); the "draft matters" creatures from Conspiracy are legal. Share of all cubes, first the ones that are legal:

- **Legal, draft matters:** Cogwork Librarian 7.69, Deal Broker 3.06, Lore Seeker 3.00, Paliano, the High City 2.25, Arcane Savant 2.24, Agent of Acquisitions 1.77, Regicide 1.63, Caller of the Untamed 1.44, Volatile Chimera 1.35, Canal Dredger 1.30 (the list is what mentions "draft" or "booster" in its text).
- **Conspiracies (banned):** Backup Plan 1.64, Power Play 1.56, Hymn of the Wilds 1.44, Unexpected Potential 1.39, Advantageous Proclamation 1.33, Worldknit 1.31, Emissary's Ploy 1.20, Sovereign's Realm 1.13, Double Stroke 1.13, Summoner's Bond 1.12, Brago's Favor 1.10, Immediate Action 1.03, Sentinel Dispatch 0.97, Muzzio's Preparations 0.77, Hold the Perimeter 0.75, Secrets of Paradise 0.72, Weight Advantage 0.70, Iterative Analysis 0.68, Hired Heist 0.63.
- **Other non-legal draft cards:** Booster Tutor 3.47, Summon the Pack (UST) 1.02.
- Query: `type_line like 'Conspiracy%'` or `oracle_text` mentioning draft or booster (in `cards`).


## <a name="s3"></a>3. Arena-only reprints in MB2

Scryfall doesn't say "Arena only". The candidates below are first printed in paper in MB2, not vintage legal, but legal in Historic and Timeless (so they came from Arena): Oracle of the Alpha (32412, 0.89), Forsaken Crossroads (32271, 0.61), Tenacious Pup (32557, 0.32), Toralf's Disciple (32586, 0.30), Rusko, Clockmaker (32476, 0.27), Sigardian Evangel (32505, 0.25), Sanguine Brushstroke (32483, 0.20). *Unverified:* which of them you saw.
In all, 122 cards first printed in MB2 aren't vintage legal.


## <a name="s4"></a>4. Top 100 non-vintage cards, by share of cubes

Regenerate: `Rscript .claude/scripts/non_vintage.R <processed dir> 100`.

|   #|  oid2|card                                |type                   |set   |vintage   |% cubes |% core |
|---:|-----:|:-----------------------------------|:----------------------|:-----|:---------|:-------|:------|
|   1|  6818|Booster Tutor                       |Instant                |pal04 |not_legal |3.47    |6.08   |
|   2|  7453|Blast from the Past                 |Instant                |unh   |not_legal |2.34    |3.98   |
|   3| 17784|Sword of Dungeons & Dragons         |Artifact               |h17   |not_legal |1.96    |2.65   |
|   4| 18078|Crow Storm                          |Sorcery                |ust   |not_legal |1.66    |2.26   |
|   5| 14558|Backup Plan                         |Conspiracy             |cns   |banned    |1.64    |2.10   |
|   6|  3190|Jack-in-the-Mox                     |Artifact               |ugl   |not_legal |1.60    |2.55   |
|   7| 14603|Power Play                          |Conspiracy             |cns   |banned    |1.56    |2.00   |
|   8| 16674|Hymn of the Wilds                   |Conspiracy             |cn2   |banned    |1.44    |1.76   |
|   9| 14618|Unexpected Potential                |Conspiracy             |cns   |banned    |1.39    |2.16   |
|  10| 18095|Earl of Squirrel                    |Creature               |ust   |not_legal |1.38    |1.81   |
|  11| 14555|Advantageous Proclamation           |Conspiracy             |cns   |banned    |1.33    |1.83   |
|  12| 14621|Worldknit                           |Conspiracy             |cns   |banned    |1.31    |1.69   |
|  13| 18113|GO TO JAIL                          |Enchantment            |ust   |not_legal |1.29    |1.72   |
|  14| 16662|Emissary's Ploy                     |Conspiracy             |cn2   |banned    |1.20    |1.57   |
|  15| 26578|"Name Sticker" Goblin               |Creature               |unf   |banned    |1.18    |1.78   |
|  16|    32|Chaos Orb                           |Artifact               |lea   |banned    |1.17    |1.95   |
|  17| 18275|Urza, Academy Headmaster            |Legendary Planeswalker |ust   |not_legal |1.14    |1.35   |
|  18|  7565|Who // What // When // Where // Why |Instant                |unh   |not_legal |1.14    |1.51   |
|  19| 16709|Sovereign's Realm                   |Conspiracy             |cn2   |banned    |1.13    |1.38   |
|  20| 14579|Double Stroke                       |Conspiracy             |cns   |banned    |1.13    |1.42   |
|  21|    51|Crusade                             |Enchantment            |lea   |banned    |1.13    |2.18   |
|  22| 16716|Summoner's Bond                     |Conspiracy             |cn2   |banned    |1.12    |1.48   |
|  23| 18071|Clocknapper                         |Creature               |ust   |not_legal |1.10    |1.33   |
|  24| 14560|Brago's Favor                       |Conspiracy             |cns   |banned    |1.10    |1.49   |
|  25| 11873|Gleemox                             |Artifact               |prm   |not_legal |1.07    |1.72   |
|  26| 14589|Immediate Action                    |Conspiracy             |cns   |banned    |1.03    |1.34   |
|  27| 18257|Summon the Pack                     |Sorcery                |ust   |not_legal |1.02    |1.30   |
|  28| 18200|Ordinary Pony                       |Host Creature          |ust   |not_legal |1.00    |1.19   |
|  29| 14614|Sentinel Dispatch                   |Conspiracy             |cns   |banned    |0.97    |1.26   |
|  30| 18130|Grusilda, Monster Masher            |Legendary Creature     |ust   |not_legal |0.96    |1.00   |
|  31| 18259|Super-Duper Death Ray               |Instant                |ust   |not_legal |0.94    |1.35   |
|  32|  7459|Carnivorous Death-Parrot            |Creature               |unh   |not_legal |0.93    |0.94   |
|  33| 26827|Nearby Planet                       |Land                   |unf   |not_legal |0.93    |1.37   |
|  34| 32412|Oracle of the Alpha                 |Creature               |mb2   |not_legal |0.89    |1.35   |
|  35| 18156|Infinity Elemental                  |Creature               |ust   |not_legal |0.88    |0.91   |
|  36| 18291|X                                   |Legendary Creature     |ust   |not_legal |0.84    |0.87   |
|  37| 18240|Split Screen                        |Artifact               |ust   |not_legal |0.80    |1.05   |
|  38| 26852|Park Map                            |Artifact               |unf   |not_legal |0.79    |1.77   |
|  39| 27989|Mox Poison                          |Artifact               |unk   |not_legal |0.79    |1.57   |
|  40| 18187|More or Less                        |Instant                |ust   |not_legal |0.79    |1.05   |
|  41| 18088|Do-It-Yourself Seraph               |Artifact Creature      |ust   |not_legal |0.78    |0.91   |
|  42| 14598|Muzzio's Preparations               |Conspiracy             |cns   |banned    |0.77    |1.04   |
|  43| 18242|Squirrel Dealer                     |Creature               |ust   |not_legal |0.77    |0.93   |
|  44|  7461|Cheatyface                          |Creature               |unh   |not_legal |0.76    |0.87   |
|  45| 18206|Phoebe, Head of S.N.E.A.K.          |Legendary Creature     |ust   |not_legal |0.76    |0.84   |
|  46| 18051|Baron Von Count                     |Legendary Creature     |ust   |not_legal |0.75    |0.76   |
|  47| 16673|Hold the Perimeter                  |Conspiracy             |cn2   |banned    |0.75    |0.70   |
|  48|  3225|Timmy, Power Gamer                  |Legendary Creature     |ugl   |not_legal |0.75    |0.78   |
|  49| 18174|Krark's Other Thumb                 |Legendary Artifact     |ust   |not_legal |0.75    |0.87   |
|  50| 18222|Selfie Preservation                 |Sorcery                |ust   |not_legal |0.74    |0.73   |
|  51| 18046|Animate Library                     |Enchantment            |ust   |not_legal |0.72    |0.72   |
|  52| 14610|Secrets of Paradise                 |Conspiracy             |cns   |banned    |0.72    |0.93   |
|  53| 18099|Entirely Normal Armchair            |Artifact               |ust   |not_legal |0.71    |0.83   |
|  54| 18268|Three-Headed Goblin                 |Creature               |ust   |not_legal |0.71    |0.82   |
|  55| 18196|Ol' Buzzbark                        |Legendary Creature     |ust   |not_legal |0.71    |0.84   |
|  56| 20739|Mirrored Lotus                      |Artifact               |cmb1  |not_legal |0.71    |0.87   |
|  57| 16722|Weight Advantage                    |Conspiracy             |cn2   |banned    |0.70    |0.71   |
|  58|    43|Contract from Below                 |Sorcery                |lea   |banned    |0.70    |0.97   |
|  59| 18140|Hangman                             |Creature               |ust   |not_legal |0.70    |0.88   |
|  60| 17045|Rules Lawyer                        |Artifact Creature      |j17   |not_legal |0.69    |0.74   |
|  61| 18201|Over My Dead Bodies                 |Enchantment            |ust   |not_legal |0.69    |0.77   |
|  62| 18147|Hydradoodle                         |Creature               |ust   |not_legal |0.68    |0.82   |
|  63| 14590|Iterative Analysis                  |Conspiracy             |cns   |banned    |0.68    |0.91   |
|  64|  7469|Duh                                 |Instant                |unh   |not_legal |0.67    |0.83   |
|  65|  7462|City of Ass                         |Land                   |unh   |not_legal |0.67    |1.07   |
|  66|  3220|Strategy, Schmategy                 |Sorcery                |ugl   |not_legal |0.67    |0.72   |
|  67| 20707|Frogkin Kidnapper                   |Creature               |cmb1  |not_legal |0.66    |1.40   |
|  68| 18106|Extremely Slow Zombie               |Creature               |ust   |not_legal |0.66    |0.74   |
|  69|  7443|AWOL                                |Instant                |unh   |not_legal |0.66    |0.80   |
|  70| 18158|Inhumaniac                          |Creature               |ust   |not_legal |0.66    |0.73   |
|  71| 18065|By Gnome Means                      |Enchantment            |ust   |not_legal |0.65    |0.81   |
|  72| 18057|Blurry Beeble                       |Artifact Creature      |ust   |not_legal |0.65    |0.84   |
|  73|  7495|Johnny, Combo Player                |Legendary Creature     |unh   |not_legal |0.64    |0.67   |
|  74| 18266|The Grand Calcutron                 |Legendary Artifact     |ust   |not_legal |0.63    |0.63   |
|  75| 16672|Hired Heist                         |Conspiracy             |cn2   |banned    |0.63    |0.73   |
|  76| 18129|Ground Pounder                      |Creature               |ust   |not_legal |0.63    |0.77   |
|  77| 21058|B.O.B. (Bevy of Beebles)            |Legendary Planeswalker |und   |not_legal |0.63    |0.79   |
|  78| 18182|Masterful Ninja                     |Creature               |ust   |not_legal |0.62    |0.69   |
|  79| 18169|Knight of the Kitchen Sink          |Artifact Creature      |ust   |not_legal |0.62    |0.90   |
|  80| 18270|Time Out                            |Instant                |ust   |not_legal |0.62    |0.71   |
|  81| 18049|As Luck Would Have It               |Enchantment            |ust   |not_legal |0.61    |0.69   |
|  82| 18041|Adorable Kitten                     |Host Creature          |ust   |not_legal |0.61    |0.71   |
|  83| 32271|Forsaken Crossroads                 |Land                   |mb2   |not_legal |0.61    |1.11   |
|  84| 18161|Jackknight                          |Artifact Creature      |ust   |not_legal |0.61    |0.92   |
|  85| 18235|Snickering Squirrel                 |Creature               |ust   |not_legal |0.61    |0.73   |
|  86| 16689|Natural Unity                       |Conspiracy             |cn2   |banned    |0.60    |0.71   |
|  87| 18284|Wall of Fortune                     |Artifact Creature      |ust   |not_legal |0.60    |0.71   |
|  88| 18068|Chivalrous Chevalier                |Artifact Creature      |ust   |not_legal |0.60    |0.63   |
|  89| 18195|Oddly Uneven                        |Sorcery                |ust   |not_legal |0.59    |0.72   |
|  90|  7546|Staying Power                       |Enchantment            |unh   |not_legal |0.59    |0.63   |
|  91| 18112|Five-Finger Discount                |Sorcery                |ust   |not_legal |0.59    |0.68   |
|  92| 18203|Painiac                             |Creature               |ust   |not_legal |0.59    |0.65   |
|  93| 18241|Spy Eye                             |Creature               |ust   |not_legal |0.59    |0.68   |
|  94| 18067|Chittering Doom                     |Enchantment            |ust   |not_legal |0.59    |0.68   |
|  95| 18164|Just Desserts                       |Instant                |ust   |not_legal |0.59    |0.72   |
|  96| 18128|Graveyard Busybody                  |Creature               |ust   |not_legal |0.59    |0.71   |
|  97| 18197|Old Guard                           |Artifact Creature      |ust   |not_legal |0.59    |0.67   |
|  98|  7534|Richard Garfield, Ph.D.             |Legendary Creature     |unh   |not_legal |0.59    |0.64   |
|  99| 16661|Echoing Boon                        |Conspiracy             |cn2   |banned    |0.59    |0.44   |
| 100| 18264|The Big Idea                        |Legendary Creature     |ust   |not_legal |0.58    |0.64   |
| 101| 18288|Willing Test Subject                |Creature               |ust   |not_legal |0.58    |0.70   |
