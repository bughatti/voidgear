# Changelog

## [2.0.0] — 2026-12-21

- **VoidGear is now part of VoidBars.** Gear sets and the gear planner live in VoidBars 2.0 (its **Gear** tab; `/vgear` still opens it), with one window, one save and one update for all five Void combat addons. This version only hands each character's VoidGear settings to VoidBars the first time it logs in; once every character that used VoidGear has logged in once, you can remove it. With the CurseForge app, VoidBars installs itself with this update.

## 1.4.0 — 2026-12-20

- **WoW Forever: a gear planner (Plan tab, or `/vgear plan`).** Plan the gear you want, slot by slot, and see it next to what you wear.
  - **Click a slot** for every piece VoidGear knows for it at your level, best first: dungeon drops, open raids' boss drops, quest rewards, set pieces, vendor gear, your bags and what you wear. Click one to put it in. Or drop an item from your bags on a slot; right-click a slot to empty it.
  - **Fill best** puts the best piece you can get in every slot (what you wear where nothing beats it). **From worn** starts from your gear.
  - **Totals**: the plan's score, its stats (attack power, crit %, hit %, armor...) and its set bonuses, each next to what you wear.
  - **Several plans** per character (dungeons, raid, PvP...), with names. Each piece says whether you have it.
- **WoW Forever: drops from raids that aren't open are gone from Dungeon upgrades and BiS.** At level 60 they listed Molten Core, Blackwing Lair and Zul'Gurub loot, which you can't get yet. Onyxia's Lair drops now count (marked "raid"), in BiS too.

## [1.3.16] — 2026-12-14

- **WoW Forever: a set piece no longer scores higher just for being in a set.** VoidGear added a flat bonus to every set piece, even when you owned no other piece of that set, so Darkmantle Bracers showed as a clear upgrade over Premier Legionnaire's Shadowhide Armsplints mostly because of that bonus. Real set bonuses still count: a piece that completes a bonus scores for it, and taking one off counts what you'd lose.
- **WoW Forever: "+1 Weapon Damage" now counts** (Darkmantle Bracers). It adds 1 damage to every physical hit, both hands and your strikes, so it's valued like the attack power that does the same for your main-hand weapon's speed: about 8 attack power with a 1.8-speed dagger. It counted as nothing before.

## [1.3.15] — 2026-12-09

- **WoW Forever: raids are open, so Onyxia's Lair quest rewards come back to Quest upgrades** (needs VoidQuest 0.3.62): the Head of Onyxia turn-ins (Horde and Alliance) and the Quel'Serrar quest. Quests that still need a raid that isn't open on WoW Forever (Molten Core, Blackwing Lair, Zul'Gurub, Ahn'Qiraj, Naxxramas) stay hidden, also when only part of the quest's chain needs one: A Proper String needs an Onyxia drop and a Molten Core one, so it waits for Molten Core.

## [1.3.14] — 2026-12-07

- **WoW Forever: new Gear sets tab** (needs VoidQuest's update). Every set you can collect, sorted by where it comes from, in its own tabs:
  - **BiS:** per slot, the best piece you can get outside raids, scored the same way as your upgrades. For rings and trinkets, a piece you already wear stays listed when it beats what's on offer.
  - **Tier sets:** Tier 0 from dungeons, Tier 0.5 with its four reward quests in order and how far you are (click for the way to the next one), and the raid tiers (marked: no raids open yet).
  - **PvP:** the PvP sets for your class, armor type and faction (a rogue sees the leather sets, not cloth; on WoW Forever the Lizardhide sets carry Agility and attack power too, so they stay), then the PvP vendors' other gear.
  - **Reputation:** vendor gear you can wear, by faction, with the standing it needs in green when yours is high enough (grey when your standing can't be read, for example a faction under a collapsed header in your reputation window). Items sold in versions for several levels (the Darkspear Raiders pendant and ring at 28, 38, 48 and 58) show only the one for your level.
  - **Crafted** and **Other:** crafted sets and the profession that makes them; dungeon, quest and world drop sets.
  - Each set shows the pieces you have, where every piece comes from (your faction's vendors only) and its set bonuses.

## [1.3.13] — 2026-12-06

- **WoW Forever, Quest upgrades: no more raid rewards.** WoW Forever has no raids open yet, but the list showed Naxxramas and Ahn'Qiraj tier pieces, Thunderfury and raid quest rewards (a caster hat from "The Only Prescription") as upgrades you could get, and turn-ins like Head of Onyxia's (Onyxia Tooth Pendant) and the Bronze Dragonflight signet. Every quest that needs a raid is now left out: quests in a raid, quests that need a raid drop or raid-only reputation, the quests after them, and epic rewards at item level 70 and up (needs VoidQuest's update).
- **WoW Forever, Quest upgrades: quest chains.** A reward at the end of a quest chain (the Darkmantle Tunic from "Saving the Best for Last", the last of 29 quests for a Horde rogue) was listed as if you could pick it up now. It now says how many quests come first and which one to start with, and a click takes you to that first quest's giver. Rewards you can pick up now come first.
- **WoW Forever, level 60 rogues: scored for dungeons and raids.** At level 60 a rogue's gear is no longer judged with leveling weights: Stamina counts much less (it was there to stay alive solo), so Stamina and Intellect pieces stop showing as upgrades over damage gear. Below 60 nothing changes. The weights follow Classic rules (not measured on WoW Forever).

## [1.3.12] — 2026-12-05

- **VoidHub window, calendar pages (with VoidCalendar):** with "My time" on, events sit on their date in your time (a 12 AM raid showed a day late). The month view's "+N more" no longer hides under the third event. The Start page's next event shows its time, skips events that already started, and says "Running now" for holidays under way.

## [1.3.11] — 2026-12-03

- **WoW Forever, dungeon drops:** the hint for items that drop in dungeons now points to VoidMap (VoidDungeon moved into VoidMap 0.4.0).
- **VoidHub window:** VoidDungeon is listed as part of VoidMap now (it moved into VoidMap 0.4.0).

## [1.3.10] — 2026-12-02

- **Fixed: enchants, gems and consumables you can't use yet were suggested** (retail). The Prep tab's list (and VoidAH's "VoidGear suggestions") comes from what the top Mythic+ players of your spec use at max level, and it never looked at your level: a level 10 was told to buy a 1,422g chest enchant, level 81 flasks and level 90 food. Now only what you can use is suggested: the item's required level must be yours or lower, and an enchant is only suggested for gear at or above the item level it needs ("Cannot be applied to items lower than level 120"). At max level nothing changes.

## [1.3.9] — 2026-11-30

- **Fixed: "+X Attack Power against Humanoids" counted in full** (WoW Forever). It only works against Humanoids, so a necklace like Nama's Cherished Necklace (+12 attack power, +19 more against Humanoids) scored as if it always had 31, and the Frostwolf Legionnaire's Pendant (+15 Stamina, +18 attack power) never showed as an upgrade over it. Humanoid-only attack power now counts half, since players and many mobs are Humanoids. Other types ("when fighting Undead") still count a quarter.

## [1.3.8] — 2026-11-30

- **Upgrades count set bonuses now** (WoW Forever). Every upgrade VoidGear shows weighs what an item does to your sets: a second Premier Shadowhide piece turns on the +40 attack power bonus and scores for it; taking a set piece off for something else counts the bonus you'd lose (a two-hander taking both hands off counts both). The bonuses and how many pieces each needs come from WoW Forever's own game data for all its sets (538). A bonus that can't be put in numbers (a cooldown, "Increased Swords +1") counts as nothing and says so, never a guess. In VoidHonor's Honor shop, hover an upgrade to see what it does to your set.
- Restart the game once after updating (not just /reload): this version adds a new file.

## [1.3.7] — 2026-11-30

- **Fixed: some items scored far too high on WoW Forever.** An item whose attack power, ranged attack power or spell power is an "Equip:" line had it counted twice, so it could show as a big upgrade when it isn't (a Frostwolf Legionnaire's Cloak showed +62% over a Blackveil Cape; it's slightly worse). Every upgrade VoidGear shows (its tabs, the Honor shop in VoidHonor, the arrows in VoidBags, quest reward advice) is scored once now.

## [1.3.6] — 2026-11-30

- **With VoidHonor:** its Honor shop shows which PvP vendor items are upgrades for you, scored the same way as Quest upgrades.

## [1.3.5] — 2026-11-30

- **Fixed: Quest upgrades and Dungeon upgrades paused the game every second.** A reward the game couldn't load was asked for again on every redraw, and every failed answer redrew the tab. Now each item is asked for once, only the answers the tab is waiting for redraw it, and a quest whose level the game won't give is left out.
- Retail gear window: it waits for late item data a few times in a row at most, never endlessly.
- **VoidHub window (WoW Forever): no more redrawing over and over.** Its pages redraw only when something they're waiting for arrives. The Quest Book page used to redraw whenever any item loaded anywhere in the game (tooltips, the Auction House), and the gear upgrade pages could redraw every second with a short pause.

## [1.3.4] — 2026-11-29

- **VoidHub window, Start page:** the weather where you are, next to your zone, with an animated sky behind your name: rain, snow, a sandstorm, the sun by day, or the moon and stars on a clear night.
- **VoidHub window:** new pictures for VoidHonor (the battleground box with its capture timers) and VoidChat (the Trade board) on the pages of Void addons you don't have yet.

## [1.3.3] — 2026-11-25

- **VoidHub window (WoW Forever):** right-click the VoidHub minimap button (or type /vhub) for every Void addon in one window: quests, layers, gear, gold, professions, combat, dungeons and more, each drawn from its own addon, with a Start page for what to do right now. Addons you don't have show a screenshot and how to get them. Shift + right-click opens Copy settings from another character. It comes inside every Void addon: nothing extra to install.

## [1.3.2] — 2026-11-21

- **Fixed on WoW Forever: per-character settings.** The game stopped telling addons your realm's name, so your character's own settings were no longer loaded or saved. They are again, from where they were saved before.

## [1.3.1] — 2026-11-16

- **WoW Forever, "Your gear": clearer scores.** A white vest read "0 Armor", as if it had no armor. Small scores now keep a decimal and say what they come from: "0.2 from Armor".
- **Windows open in front** of the Void windows already open.

## [1.3.0] — 2026-11-15

- **WoW Forever: "Use:" and "Chance on hit:" effects now count.** A trinket's "Use: Increases your attack power by 260 for 20 sec (2 Min Cooldown)" counts as about 43 attack power (its average), a weapon proc's damage counts at about one proc a minute, damage-over-time procs count every tick, and "chance on hit to gain an extra attack" counts like crit. Effects that don't help a gear comparison (stuns, speed, heals) count as nothing. Before, these were a rough guess that VoidBags ignored.
- **Fixed: decimal percentages weren't read.** "Improves your chance to hit by 0.4%" (Pyrewood Signet Ring) counted as nothing; it now counts as 0.4% hit.
- Attack speed and casting speed buffs have a value for the classes that use them.

## [1.2.3] — 2026-11-12

- **Fixed: a side of a box could be missing**, e.g. the right line of the recipes box and its buttons when the game window is an odd number of pixels wide. Every Void box now always shows all four border lines.

## [1.2.2] — 2026-11-12

- **The gear window (and the WoW Forever gear window) can be dragged** and stays where you put it, even after a restart, also after you resize it.
- **Void hub button:** left-click opens one panel with all your Void addons by name, grouped, each with its own on/off switches (it replaces the ring of icons), with a background slider. The hub's info window now stays where you put it.

## [1.2.1] — 2026-11-10

### Fixed (WoW Forever)
- **Quest upgrades no longer lists far-off quests** while their level is still loading: level 59 Silithus and Mount Hyjal quests showed up for a level 31 character. A quest now waits until the game has sent its level, and the list fills in as levels arrive.
- Quest upgrades also only lists your own faction's quests now (with VoidQuest 0.3.19, which knows each quest's side).

## [1.2.0] — 2026-11-10

### Added (WoW Forever)
- **A gear panel for Forever** (minimap button, Void hub or `/vgear`): **Your gear** scored with your class's weights, **Dungeon upgrades** (drops from dungeons near your level, with drop chances, from VoidDungeon) and **Quest upgrades** (quest rewards you can still get; click for the way to the quest giver, from VoidQuest). Closest to your level first. Midnight's planner no longer opens there.

### Fixed (WoW Forever)
- **Classic "Equip:" stats count:** crit %, hit %, attack power, spell damage, healing, mp5, defense, dodge / parry / block, weapon skill. Caster wands count too. VoidBags' upgrade arrows and VoidQuest's reward advice use this.
- A saved retail preset no longer overrides your class weights on Forever; Spares and the season lookups are off there.

## [1.1.6] — 2026-11-09

- **Fixed: box borders missing a side.** Depending on where a window sat on screen, its left, right or bottom line could vanish. Borders are now exactly one screen pixel and can't round away.

## [1.1.5] — 2026-11-07

### Fixed
- **WoW Forever: attack power counted for nothing.** Gear with "+attack power" (or "+ranged attack power") scored as if that stat weren't there, so a piece like Chasm Walkers looked worse than it is. Attack power now counts for every physical class (about half as much as your main stat; hunters also value ranged attack power). Upgrade arrows in VoidBags and quest reward advice in VoidQuest use these scores too.

## [1.1.4] — 2026-11-03

### Fixed
- **A BoE piece on another character could be listed to disenchant** even though it might still sell: whether it's unbound is only known on the character holding it. Viewed from elsewhere it now shows under **Check** ("if it's still unbound, sell it"), and as **Sell** on its own character.

## [1.1.3] — 2026-11-03

### Fixed
- **Spares judged the same piece differently depending on the character you were on.** Leather, mail and plate pieces (and many trinkets) carry two or three main stats, and the game only reports the one for the class you're logged in as. VoidGear now reads every main stat from the item itself and scores each of your characters with its own, so the Keep / Disenchant list is the same from every character.

## [1.1.2] — 2026-11-03

### Fixed
- **Another character's trinkets could be listed to disenchant.** Seen from a character of another class, VoidGear wrongly decided a trinket with Agility, Intellect and Strength couldn't be used by its owner, so it skipped every keep check. It now reads all three stats, and when it can't tell whether a character can use a piece, or can't compare item levels (an off-hand for someone holding a two-hander), the piece goes to **Check: you decide**, never Disenchant.

## [1.1.1] — 2026-11-03

### Added
- **Spares tab buttons, so you don't have to find each piece in your bags.** On a character with Enchanting, **Disenchant next** disenchants the next piece on its list with each click (hover it to see which; the game needs one click per disenchant), and **Take from bank** moves its pile from its bank and the warband bank into its bags while the bank is open. On your other characters, **Put in warband bank for ...** deposits the pieces your enchanter should disenchant.

### Safer disenchanting
- **Never touched:** every profession item, primary or secondary (anything with a profession stat, a profession named in its tooltip such as Fishing or Cooking, or no combat stats at all), items you protected in VoidBags (middle-click in your bags), items in one of your equipment sets, and anything you **right-click** in the Spares tab ("always keep"; right-click again to undo).
- **Two tests before "disenchant":** a piece has to lose on its stats **and** be below the item level that every character who can wear it already has on. If either test says it's as good, it's kept.
- **The button names the next piece** ("Disenchant: Fiber of Living Agony (3)") and checks it again at the moment you click.

### Fixed
- **Spares gave different answers on different characters.** Trinkets are now judged by item level for every character (their effects can only be scored on the character itself), and one below what is worn goes to **Check: you decide**, never Disenchant. So a trinket no longer reads "keep" on its owner and "disenchant" on your other characters. And a character with Enchanting disenchants the pieces it holds itself: a piece in your enchanter's bags no longer says "send it to" whichever enchanter you're on.

## [1.1.0] — 2026-11-03

### Added
- **Spares tab: keep, sell, disenchant or vendor.** Every spare piece of gear in your characters' bags, their banks and the warband bank (with VoidBags), judged against all your characters, not just the one you're on. Keep: an upgrade or within 3% of what one of them wears ("+4.2% for Vede (Unholy)"), or a look you haven't collected. Sell: unbound BoE worth more on the AH than disenchanted (with VoidAH). Disenchant: which of your enchanters does it, and whether to send it there or take it from the warband bank, with what it gives. Vendor: older-expansion gear and soulbound pieces on a character without Enchanting. Catalyst: a piece in your bags the Catalyst would turn into a tier upgrade is kept ("Catalyst it: your tier gloves at 292, you wear 272"). Each character joins the check the first time you log in on it; until then anything that might suit it is listed under "Check after logging in", never Disenchant.

### Fixed
- **Gems for new gear in VoidAH:** right after you put on a new item, its gem could be missing from the VoidGear suggestions in VoidAH until you reopened the Auction House. VoidGear now tells VoidAH when your gear is still loading.

## [1.0.7] — 2026-11-02

### Changed
- **Settings are per character.** Each character keeps its own VoidGear settings, and a new character starts with the settings of the one you played last, so nothing resets when you update. Right-click the Void hub icon by your minimap and pick **Copy settings from...** to take another character's settings for one Void addon or all of them.

## [1.0.6] — 2026-11-02

### Changed
- **Void hub icon:** your Void addons now pop out in rings around the hub icon, fanning away from the minimap, instead of one long column. The pop-up also works while another addon moves or fades the minimap.

## [1.0.5] — 2026-11-01

### Changed
- **Void hub icon:** the list of Void addons is up to date (adds VoidGather and VoidSweep, refreshed descriptions).

## [1.0.4] — 2026-10-31

### Prep tab
- **Easier to read.** Columns are labelled (You have, Get, This item, In bags), and the rows are split into **Must fix**, **Optional upgrades** and **Consumables**. Optional upgrades say they aren't on the shopping list.
- **Shows what you have now:** the enchant on that slot ("Hex of Leeching"), "No diamond", "Empty socket", or for consumables "This one", the other one you carry with its count, or "None".
- Enchant names drop the "Enchant Helm -" part (the row already names the slot), and the shopping list reads "buy 1" / "have 1, buy 1".

## [1.0.3] — 2026-10-31

### Upgrades (Raid, M+, World, Vault)
- Weapons are compared as a whole setup: a two-hander against your main hand and off hand together ("Both Hands"), an off-hand item never against a two-hander, a one-hander against your weaker hand when you dual-wield, and Titan's Grip two-handers against the weaker hand.
- An empty slot shows as "empty slot" instead of hiding the drop or comparing it with your other ring or trinket.
- A unique-equipped ring or trinket is compared with the one it can't be worn beside.
- Drops are only scored at their real item level; one the game hasn't sent yet shows "..." until it does, and the loot list rescans by itself once it loads.
- After a spec change the loot list rescans by itself.
- Items with a passive "Equip:" effect get credit for it, and trinkets with one no longer set the baseline for what a trinket's stats should be worth.
- The trinket baseline is now worked out after login once your gear has loaded (it stayed on a rough default before).

### Great Vault
- Dungeon slots show this season's whole dungeon loot pool, whichever dungeons you ran.
- Raid slots show every boss up to your furthest kill at that slot's difficulty, kept for the season, per raid.
- Abandoned keys no longer set the key level loot is shown at.

### Crests
- Upgrade costs read at the upgrade NPC are only treated as exact while that item's crest discount hasn't changed.
- A socket's gem no longer counts as growing with the item's level.

### Prep
- "Highest secondary stat" consumables are valued at the stat you actually have the most of.

## [1.0.2] — 2026-10-31

### Fixes
- Changing spec while logged in left the Stat Priority dropdown showing the old spec's name.
- Prep: after a spec change the augment rune row could disappear, because its description was still the one for the old spec's main stat ("Increases Intellect" on a Guardian druid).

## [1.0.1] — 2026-10-31

### Fixes
- Prep: right after logging in, a consumable whose description hadn't loaded yet could be skipped, so the weapon oil or rune row was missing or the flask pick was wrong until a /reload. The tab now waits for that text and redraws.
- The login message and the window footer showed an old version number.

## [1.0.0] — 2026-10-30

First public release.

### Top players
- Top tab: what the top Mythic+ players of your spec wear (items, enchants, gems) next to your own gear, from Blizzard's character data. The dropdown switches to any spec.

### Prep
- Enchants and gems you're missing or could improve, from what the top players of your spec use.
- Consumables: flask, combat potion, healing potion, food, weapon oil and augment rune, counting what's already in your bags.
- Best or Budget for the whole list, with a per-item override. Gear on a low upgrade track defaults to Budget.
- Shopping list with a Search AH button. With VoidAH installed, it searches in VoidAH and the AH shopping list gets a "VoidGear suggestions" section that clears itself as you buy and apply.

### Upgrades
- Raid, M+, World and Vault tabs: this season's drops that beat your gear, scored for your spec, with where they drop. Vault picks are shown at the vault's item level.
- Loot is read from the Adventure Guide for this season and your spec (Scan Loot).

### Crests
- Badges on the Character window show which item your crests should go into next, ranked by stat gain per crest. Exact costs are read at the upgrade NPC.
- `/vgear catalyst` lists what in your bags the Catalyst will take.

### Access
- Gear Plan tab on the Character window (a round icon with Chonky Character Sheet), minimap button, `/vgear`.
