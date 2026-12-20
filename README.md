# VoidGear - Gear Planner, BiS & Upgrades

**Works on:** WoW Midnight · WoW Forever (its own gear panel and upgrade scoring)

**Know what to wear, what to fix and where your crests go: a gear planner built from what the top Mythic+ players of your spec actually use.**

VoidGear compares your gear with the top Mythic+ players of your spec, then tells you which enchants, gems and consumables you're missing and how to buy them. It finds your upgrades from this season's raid, dungeons, world bosses and Great Vault, and shows which item your crests should go into next. Everything is scored for your spec, from Blizzard's own data.

---

## Features

### Top players
- **Top tab** shows what the top Mythic+ players of your spec wear, slot by slot: items, enchants and gems, next to what you have on
- **Any spec**: the dropdown switches to "Top Subtlety Rogue", "Top Guardian Druid" and so on, so you can plan an off-spec or an alt
- Built from Blizzard's own character data and updated with each release

### Prep: what to fix and buy
- **Enchants and gems** you're missing or could improve, slot by slot, taken from what the top players of your spec use
- **Consumables**: flask, combat potion, healing potion, food, weapon oil and augment rune. It shows what's already in your bags, so you only buy what you're out of
- **Best or Budget**: one switch for the whole list, plus a per-item override. Budget is the same enchant or gem at the lower crafted quality, made for a short-term item. Gear on a low upgrade track (Explorer, Adventurer, Veteran) goes Budget by itself
- **Shopping list** with a **Search AH** button on every row
- **With VoidAH installed**, the Auction House shopping list gets a "VoidGear suggestions" section. Buy it, put it on, and it drops off the list by itself. VoidAH works fine without VoidGear, and VoidGear without VoidAH

### Upgrades
- **Raid, M+ and World tabs** list this season's drops that beat what you wear, scored for your spec, with where each one drops
- **Vault tab** shows the best picks for your Great Vault at the item level the vault gives you
- **Stat priority** for every spec, with a dropdown to pick another, and "Show all items" when you want the full list
- Reads the loot straight from the Adventure Guide (**Scan Loot**, once per season and spec), so it's always this season's loot for your class

### Spares: keep, sell or disenchant
- **Every spare piece of gear** in your characters' bags, their banks and the warband bank (with VoidBags), judged against **all your characters**, not just the one you're on
- **Keep** what's an upgrade, or close to one, for any of them ("+4.2% for Vede (Unholy)"), and pieces whose look you haven't collected
- **Sell** unbound BoE gear that's worth more on the AH than disenchanted (prices from VoidAH)
- **Disenchant** the rest, with which of your enchanters does it and what it gives; **vendor** older-expansion gear
- **No hunting through your bags:** on your enchanter, **Disenchant next** disenchants the next piece on the list with each click, and **Take from bank** pulls the pile out of your bank and the warband bank. On your other characters, **Put in warband bank** deposits what your enchanter should disenchant
- **Careful by design:** a piece is only listed to disenchant when it loses on both its stats and its item level for everyone who could wear it. Profession and fishing gear, items you protected in VoidBags, items in an equipment set, and anything you **right-click** in the list ("always keep") are never touched. Trinkets below what you wear go to **Check: you decide**. The button names each piece before you click
- Soulbound gear only counts for its owner; warbound gear and the warband bank's count for everyone

### Crests
- **Where your crests should go next**: a small badge on each upgradeable item on the Character window ranks your next upgrade per crest type by stat gain per crest spent
- It knows when to stop at 4/6 and start another item. Visit the upgrade NPC once and it reads the exact costs, discounts included
- `/vgear catalyst` lists what in your bags the Catalyst will take

### WoW Forever
- **Its own panel** (minimap button, Void hub or `/vgear`), scored with your class's weights (the spec doesn't matter there; at level 60 a rogue is scored for dungeons and raids, not leveling):
  - **Your gear:** every slot with its score and the stats that count most
  - **Dungeon upgrades:** drops from dungeons near your level that beat what you wear, with drop chances, plus the boss drops of the raids that are open (Onyxia's Lair) (needs **VoidDungeon**)
  - **Quest upgrades:** quest rewards you can still get that beat what you wear; click one for the way to the quest giver (needs **VoidQuest**). The end of a quest chain says how many quests come first and where it starts. Raid quest rewards show only once every raid the quest needs is open on WoW Forever (Onyxia's Lair from December 9; Molten Core and the later raids aren't open yet)
  - **Gear sets** (needs **VoidQuest**), in tabs:
    - **BiS:** per slot, the best piece you can get (the open raids included), scored like your upgrades
    - **Tier sets:** Tier 0 from dungeons and Tier 0.5 from its quest chain (the four reward quests in order and where you are; click for the way), and the raid tiers
    - **PvP:** the PvP sets for your class, armor type and faction, then the PvP vendors' other gear
    - **Reputation:** vendor gear you can wear, by faction, with the standing it needs next to yours. An item sold in versions for several levels shows the one for your level
    - **Crafted** and **Other:** crafted sets with the profession that makes them; dungeon, quest and world drop sets
    - Every set: the pieces you have, where each comes from (your faction's vendors only) and the set bonuses
  - **Plan** (`/vgear plan`): a gear planner. Plan your gear slot by slot and see it next to what you wear:
    - **Click a slot** for every piece VoidGear knows for it at your level, best first: dungeon and open-raid drops, quest rewards, set pieces, vendor gear, your bags and what you wear. Or drop an item from your bags on a slot
    - **Fill best** puts the best piece you can get in every slot; **From worn** starts from your gear
    - **Totals:** the plan's score, stats (attack power, crit %, hit %, armor...) and set bonuses, each next to what you wear
    - **Several plans** per character (dungeons, raid, PvP...), each piece marked "have" or "need"
  - Closest to your level first, only what your class can wear or wield
- **Classic stats count:** crit %, hit %, attack power, spell damage, healing, mp5, defense, dodge / parry / block, weapon skill and caster wands, for VoidBags' upgrade arrows and VoidQuest's reward advice too
- **"Use:" and "Chance on hit:" effects count:** a trinket's Use buff counts as its average over the cooldown (260 attack power for 20 sec every 2 min is about 43), a weapon proc's damage at about one proc a minute, an extra attack like crit. Effects that don't change a gear choice (stuns, speed, heals) count as nothing
- **Set bonuses count:** every upgrade weighs what it does to your sets, from WoW Forever's own data for all its sets: a piece that completes a bonus scores for it ("Defias Enforcer's Garb 2->3: +15 Stamina"), and taking a set piece off counts the bonus you'd lose. A bonus that can't be put in numbers (a cooldown, a weapon skill) counts as nothing and says so

### Easy to reach
- **Gear Plan tab** on the Character window (a round icon if you use Chonky Character Sheet), the minimap button, or `/vgear`

---

## Slash Commands

| Command | What it does |
|---|---|
| `/vgear` | Open or close VoidGear |
| `/vgear top` | Open on the Top tab |
| `/vgear prep` | Open on the Prep tab (enchants, gems, consumables) |
| `/vgear vault` | Open on the Vault tab |
| `/vgear scan` | Read this season's raid and M+ loot from the Adventure Guide again |
| `/vgear upgrades` | Where your crests should go next, in chat |
| `/vgear upgrades scan` | Read exact upgrade costs (with the upgrade NPC open) |
| `/vgear upgrades on` / `off` | Show or hide the crest badges on the Character window |
| `/vgear catalyst` | What in your bags the Catalyst will take |
| `/vgear weights` | Show the stat weights in use |
| `/vgear plan` | WoW Forever: open the gear planner |

---

## Getting Started

1. Install with the CurseForge app, or copy the `VoidGear` folder into `World of Warcraft/_retail_/Interface/AddOns/` (WoW Forever: `_forever_/Interface/AddOns/`).
2. Restart WoW or `/reload`.
3. Open VoidGear (`/vgear`, the minimap button or the Gear Plan tab) and press **Scan Loot** once. It reads this season's loot from the Adventure Guide for your spec.
4. Start with the **Prep** tab: it lists what to enchant, gem and buy right now.

---

## Good to Know

- **Settings are per character.** Each character keeps its own VoidGear settings, and a new character starts with the settings of the one you played last, so nothing resets when you update. Right-click the Void hub icon by your minimap and pick **Copy settings from...** to take another character's settings for one Void addon or all of them.
- **You still click to enchant and socket.** VoidGear tells you what to use and helps you buy it; the game requires you to apply it yourself.
- **Crest costs are exact after you open the upgrade NPC once.** Before that, VoidGear assumes the same cost for every step and says so in the tooltip.
- **Made for English game clients.** Consumables are recognized by their English tooltips.
- Scores are a guide, not a sim. Trinkets and items with procs are valued from what the top players of your spec choose.

---

## Compatibility

- **WoW Midnight** 12.1.5 (Season 2)
- **WoW Forever**: its own gear panel (your gear scored for your class, dungeon and quest upgrades) and the scoring behind VoidBags' upgrade arrows; the Mythic+ planner (enchants, gems, crests) is Midnight only
- Standalone: nothing else to install
- Works alongside VoidAH (shopping list), VoidBags and Chonky Character Sheet

---

*Part of the Void addon family by Vede · MIT licensed · [Source & bug reports](https://github.com/bughatti/voidgear) · [All Void addons](https://www.curseforge.com/members/bughatti/projects) · free M+ & raid player lookups at [voidscout.io](https://voidscout.io) · more at [tinkerline.io](https://tinkerline.io/addons/voidgear/) · [Discord](https://discord.gg/7ZHmx7zMDh)*
