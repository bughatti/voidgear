----------------------------------------------------------------------
-- VoidGear ForeverUI -- the gear panel on WoW Forever.
--
-- The user, 2026-11-09: "voidgear is completely botched for forever". The main panel is
-- Midnight's raid / M+ planner (top players, vault, seasons) and showed "no data for this
-- spec" there. On Forever the minimap button, the Void hub and /vgear open this instead:
--   Gear       what you wear, scored with your class's weights (the spec API is a placeholder
--              on Forever: a Rogue reports Intellect), the stats that count most per piece
--   Dungeons   drops from dungeons near your level that beat what you wear (VoidDungeon's
--              loot tables with drop chances; optional)
--   Quests     quest rewards you can still get that beat what you wear (VoidQuest's Forever
--              quest list; optional). Click: the way to the quest giver
-- Scores come from VoidGear's scorer: item stats plus Classic "Equip:" lines (crit %, hit %,
-- attack power, spell damage ...) and weapon / wand DPS, weighted per class.
----------------------------------------------------------------------
local _, ns = ...   -- ns.Move (VoidMove.lua)
if (select(4, GetBuildInfo()) or 0) >= 100000 then return end   -- WoW Forever only

local VG = VoidGear
local F = {}
VG.ForeverUI = F

local A = { 0, 0.78, 1 }
local FONT = "Fonts\\FRIZQT__.TTF"
local GetItemInfo = C_Item.GetItemInfo
local GetItemInfoInstant = C_Item.GetItemInfoInstant

local function VoidPX()
    local s = UIParent and UIParent:GetEffectiveScale()
    if s and s > 0 and PixelUtil and PixelUtil.GetPixelToUIUnitFactor then return PixelUtil.GetPixelToUIUnitFactor() / s end
    return 1
end

----------------------------------------------------------------------
-- What your class can wear / wield (Classic rules). Item class 4 armor subclasses, class 2
-- weapon subclasses; a number = the level you learn it at (mail / plate at 40).
----------------------------------------------------------------------
local ARMOR = {
    WARRIOR = { [1] = 1, [2] = 1, [3] = 1, [4] = 40, [6] = 1 },
    PALADIN = { [1] = 1, [2] = 1, [3] = 1, [4] = 40, [6] = 1 },
    HUNTER  = { [1] = 1, [2] = 1, [3] = 40 },
    SHAMAN  = { [1] = 1, [2] = 1, [3] = 40, [6] = 1 },
    ROGUE   = { [1] = 1, [2] = 1 },
    DRUID   = { [1] = 1, [2] = 1 },
    MAGE    = { [1] = 1 }, PRIEST = { [1] = 1 }, WARLOCK = { [1] = 1 },
}
local function set(...) local t = {} for _, v in ipairs({ ... }) do t[v] = true end return t end
local WEAPON = {   -- 0/1 axe 1H/2H, 2 bow, 3 gun, 4/5 mace, 6 polearm, 7/8 sword, 10 staff,
                   -- 13 fist, 15 dagger, 16 thrown, 18 crossbow, 19 wand
    WARRIOR = set(0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 13, 15, 16, 18),
    PALADIN = set(0, 1, 4, 5, 6, 7, 8),
    HUNTER  = set(0, 1, 2, 3, 6, 7, 8, 10, 13, 15, 16, 18),
    ROGUE   = set(2, 3, 4, 7, 13, 15, 16, 18),
    SHAMAN  = set(0, 1, 4, 5, 10, 13, 15),
    DRUID   = set(4, 5, 10, 13, 15),
    MAGE    = set(7, 10, 15, 19), PRIEST = set(4, 10, 15, 19), WARLOCK = set(7, 10, 15, 19),
}
local DUAL = set("WARRIOR", "ROGUE", "HUNTER")

-- equip location -> the slots it can go in
local SLOTS = {
    INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 },
    INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 },
    INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 },
    INVTYPE_CLOAK = { 15 }, INVTYPE_2HWEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 },
    INVTYPE_WEAPON = { 16 }, INVTYPE_SHIELD = { 17 }, INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_HOLDABLE = { 17 },
    INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}
local SLOT_NAME = { [1] = "Head", [2] = "Neck", [3] = "Shoulder", [5] = "Chest", [6] = "Waist", [7] = "Legs",
    [8] = "Feet", [9] = "Wrist", [10] = "Hands", [11] = "Ring", [12] = "Ring", [13] = "Trinket", [14] = "Trinket",
    [15] = "Back", [16] = "Main hand", [17] = "Off hand", [18] = "Ranged" }
local GEAR_SLOTS = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }

local function MyClass() return select(2, UnitClass("player")) or "WARRIOR" end

-- Can this character wear / wield it (by its type), and from what level? true/false, learnAt
local function CanWear(itemID)
    local _, _, _, equipLoc, _, classID, subID = GetItemInfoInstant(itemID)
    if not (equipLoc and SLOTS[equipLoc]) then return false end
    local cls = MyClass()
    if classID == 4 then
        if subID == 0 then return true, 1 end            -- neck / ring / trinket / held in off hand
        local lv = ARMOR[cls] and ARMOR[cls][subID]
        return lv ~= nil, lv
    elseif classID == 2 then
        if not (WEAPON[cls] and WEAPON[cls][subID]) then return false end
        if equipLoc == "INVTYPE_WEAPON" or equipLoc == "INVTYPE_WEAPONOFFHAND" then return true, 1 end
        return true, 1
    end
    return false
end

----------------------------------------------------------------------
-- Scoring
----------------------------------------------------------------------
local function Context()
    local Sc = VG.Scorer
    if not (Sc and Sc.GetActiveContext) then return nil end
    local ok, w, primary = pcall(Sc.GetActiveContext, Sc)
    if ok then return w, primary end
end

local function Score(link)
    local Sc = VG.Scorer
    local w, primary = Context()
    if not (link and w and Sc and Sc.ScoreLink) then return 0, {} end
    local ok, s, breakdown = pcall(Sc.ScoreLink, Sc, link, w, primary)
    if ok and type(s) == "number" then return s, breakdown or {} end
    return 0, {}
end

local function EquippedScore(slot)
    local link = GetInventoryItemLink("player", slot)
    if not link then return 0, nil end
    return (Score(link)), link
end

-- How much better than what you wear: gain (score points), pct, slot it would replace, or nil.
-- Two-slot kinds (rings, trinkets, a rogue's one-handers) are measured against the weaker.
-- Dual wield: a rogue at 10, warriors and hunters at 20 (Classic trainers); the spell if known.
local function CanDualWield()
    if not DUAL[MyClass()] then return false end
    if IsPlayerSpell and IsPlayerSpell(674) then return true end
    return (UnitLevel("player") or 0) >= (MyClass() == "ROGUE" and 10 or 20)
end

local function WearingTwoHander()
    local id = GetInventoryItemID("player", 16)
    return id and select(4, GetItemInfoInstant(id)) == "INVTYPE_2HWEAPON"
end

local HANDS = { INVTYPE_WEAPON = true, INVTYPE_WEAPONMAINHAND = true, INVTYPE_WEAPONOFFHAND = true,
    INVTYPE_SHIELD = true, INVTYPE_HOLDABLE = true }

----------------------------------------------------------------------
-- Set bonuses (the user, 2026-11-30: "does any gear stuff showing upgrades take into account set bonuses"; his
-- Premier Shadowhide set gives +40 attack power at 2 pieces). VoidGear.FOREVER_SETS (ForeverSets.lua, generated from
-- Blizzard's API) holds each set's pieces and bonuses with their piece counts. A swap's set value = the bonuses it turns
-- on minus the ones it turns off, valued with the same weights as stats. A bonus VoidGear can't read as a stat or an
-- effect (a cooldown, "Increased Swords +1") counts 0 and is named in the note, never guessed.
----------------------------------------------------------------------
local itemSet   -- [itemID] = setID, built on first use
local function SetOf(id)
    if not id then return nil end
    if not itemSet then
        itemSet = {}
        for sid, s in pairs(VG.FOREVER_SETS or {}) do
            for _, iid in ipairs(s[2] or {}) do itemSet[iid] = sid end
        end
    end
    return itemSet[id]
end

local BASE = { strength = "Strength", agility = "Agility", stamina = "Stamina", intellect = "Intellect",
    spirit = "Spirit", armor = "Armor" }
local bonusCache = {}   -- [text .. class] = value, readable
local function BonusValue(text, w, primary)
    local Sc, EV = VG.Scorer, VG.EffectValuer
    if not (Sc and Sc.Weight and w) then return 0, false end
    local key, amt
    if EV and EV.ClassicStat then key, amt = EV:ClassicStat(text) end   -- (an "a and f()" keeps only f's first value)
    if not key then   -- "+20 Stamina." / "+100 Armor."
        local n, stat = (text or ""):lower():match("^%+(%d+) (%a+)")
        if n and BASE[stat] then key, amt = BASE[stat], tonumber(n) end
    end
    if key then return amt * Sc:Weight(key, w, primary), true end
    local parts = EV and EV.ClassicEffect and EV:ClassicEffect("Equip", text)
    if parts then
        local v = 0
        for _, p in ipairs(parts) do if p[1] ~= "" then v = v + p[2] * Sc:Weight(p[1], w, primary) end end
        return v, true
    end
    return 0, false
end

local function SetCounts()
    local c = {}
    for slot = 1, 19 do
        local s = SetOf(GetInventoryItemID("player", slot))
        if s then c[s] = (c[s] or 0) + 1 end
    end
    return c
end

-- What putting newID on and taking the `removed` items off (one id, or a list: a two-hander takes both hands off) does
-- to your set bonuses: value (score points), and a note ("Champion's Vestments 1->2: +40 Attack Power" / "... 3->2:
-- loses +15 Stamina"; unread bonuses named "not counted").
local function SetDelta(newID, removed)
    if type(removed) ~= "table" then removed = { removed } end
    local change, n = {}, 0
    local sNew = SetOf(newID)
    if sNew then change[sNew] = 1; n = n + 1 end
    for _, id in pairs(removed) do
        local s = SetOf(id)
        if s then change[s] = (change[s] or 0) - 1; n = n + 1 end
    end
    if n == 0 then return 0, nil end
    local w, primary = Context()
    local counts = SetCounts()
    local total, notes = 0, {}
    for sid, d in pairs(change) do
        local set = VG.FOREVER_SETS[sid]
        if set and d ~= 0 then
            local before = counts[sid] or 0
            local after = before + d
            local parts = {}
            for _, b in ipairs(set[3] or {}) do
                local need, text = b[1], b[2]
                local on, off = after >= need and before < need, before >= need and after < need
                if on or off then
                    local v, read = BonusValue(text, w, primary)
                    total = total + (on and v or -v)
                    parts[#parts + 1] = (off and "loses " or "") .. text:gsub("%.$", "") .. (read and "" or " (not counted)")
                end
            end
            if #parts > 0 then notes[#notes + 1] = ("%s %d->%d: %s"):format(set[1], before, after, table.concat(parts, ", ")) end
        end
    end
    table.sort(notes)
    return total, (#notes > 0) and table.concat(notes, "; ") or nil
end
F.SetDelta = SetDelta

-- onlySlot (VoidAsk, "my off-hand is bad"): compare against that one slot only
local function Upgrade(itemID, link, onlySlot)
    local _, _, _, equipLoc = GetItemInfoInstant(itemID)
    local slots = SLOTS[equipLoc]
    if not slots then return nil end
    if equipLoc == "INVTYPE_WEAPON" and CanDualWield() then slots = { 16, 17 } end
    -- an off-hand weapon needs dual wield (Sol review)
    if equipLoc == "INVTYPE_WEAPONOFFHAND" and not CanDualWield() then return nil end
    -- a slot already holding this very item isn't one it would go in: a second copy can still
    -- beat the OTHER ring / trinket / hand (Sol review); none left = nothing to compare
    local free = {}
    for _, slot in ipairs(slots) do
        if GetInventoryItemID("player", slot) ~= itemID and (not onlySlot or slot == onlySlot) then free[#free + 1] = slot end
    end
    if #free == 0 then return nil end
    slots = free
    local s = Score(link)
    -- per slot it could go in: its score + what it does to your set bonuses - what it takes off; each slot must clear
    -- the 2% bar on its own, then the best gain wins (Sol 11-30: picking first, then the bar, could hide an upgrade)
    local best, bestSlot, bestCur, bestSet, bestNote
    for _, slot in ipairs(slots) do
        local cur = EquippedScore(slot)
        local off = { GetInventoryItemID("player", slot) }   -- what this swap takes off (its set pieces too)
        if equipLoc == "INVTYPE_2HWEAPON" then   -- a 2H replaces both hands
            cur = cur + EquippedScore(17)
            off[#off + 1] = GetInventoryItemID("player", 17)
        end
        -- with a two-hander on, a one-hander / shield / off-hand item replaces it (it's measured
        -- against the two-hander, not against an empty off hand; Sol review)
        if HANDS[equipLoc] and WearingTwoHander() then
            cur = EquippedScore(16)
            off = { GetInventoryItemID("player", 16) }
        end
        local setV, note = SetDelta(itemID, off)
        local gain = s + setV - cur
        -- a piece with no stats that matter can still be worth it for the set it completes (Sol): gain decides
        -- (F.all: the Plan tab's slot picker wants every piece you could wear there, better or not)
        if (s > 0 or setV > 0) and (F.all or gain > cur * 0.02) and (not best or gain > best) then
            best, bestSlot, bestCur, bestSet, bestNote = gain, slot, cur, setV, note
        end
    end
    if not best then return nil end
    local pct = (bestCur and bestCur > 0) and math.floor(best / bestCur * 100 + 0.5) or nil
    return best, pct, bestSlot, bestSet, bestNote
end

----------------------------------------------------------------------
-- Candidates
----------------------------------------------------------------------
local loading = false   -- some item data was still on its way: the list fills in as it arrives

-- What the lists wait for (the user, 2026-11-30: "the quest upgrades tab is refreshing every second and pausing the
-- game"). Every rebuild used to ask again for each reward that hadn't loaded, and redraw on ANY item or quest data
-- arriving (other addons', tooltips, the Auction House): a reward the game can't load answered "failed" every time,
-- which redrew the panel, which asked again... once a second, each time walking every Forever quest.
-- Now: an item is asked for once; only an answer for something THIS list is waiting on redraws it; a failed item is
-- never asked for again this session.
-- The wait lists are shared by every view (this panel, the VoidHub Gear page, VoidAsk) and never reset by a rebuild
-- (Sol 11-30: a reset by one view dropped another's waits): an id leaves when it has loaded or failed.
local asked, dead = {}, {}            -- [itemID] = true
local want, wantQ, deadQ = {}, {}, {} -- waiting on: [itemID] / [questID] = true; deadQ = quest loads that failed

-- One candidate item: its row, or nil if it isn't for you. fromLevel/toLevel: the level window.
local function Candidate(itemID, lvl, onlySlot)
    if dead[itemID] then return nil end
    local ok, learnAt = CanWear(itemID)
    if not ok then return nil end
    local name, link, quality, _, reqLevel = GetItemInfo(itemID)
    if not link then
        loading, want[itemID] = true, true
        if not asked[itemID] then asked[itemID] = true; C_Item.RequestLoadItemDataByID(itemID) end
        return nil
    end
    want[itemID] = nil   -- loaded
    if (quality or 0) < 2 then return nil end                     -- greens and better
    reqLevel = math.max(reqLevel or 0, learnAt or 0)
    if reqLevel > lvl + 3 then return nil end                     -- not yet
    local gain, pct, slot, setV, setNote = Upgrade(itemID, link, onlySlot)
    if not gain then return nil end
    return { id = itemID, link = link, name = name, gain = gain, pct = pct, slot = slot, req = reqLevel, setV = setV, setNote = setNote }
end

-- Raids in VoidMap's dungeon guide (12-17): Molten Core, Blackwing Lair and Zul'Gurub have their bosses' loot there, so
-- at level 60 Dungeon upgrades (and BiS) listed drops from raids WoW Forever hasn't opened. Only an open raid's
-- (OPEN_RAIDS, below) drops count now, marked "(raid)".
local GUIDE_RAIDS = { ["Molten Core"] = true, ["Blackwing Lair"] = true, ["Zul'Gurub"] = true, ["Onyxia's Lair"] = true,
    ["Ahn'Qiraj"] = true, ["Ruins of Ahn'Qiraj"] = true, ["Temple of Ahn'Qiraj"] = true, ["Naxxramas"] = true,
    ["Barrow Deeps"] = true, ["Hyjal Summit"] = true }
local OPEN_RAIDS   -- (defined with the quest rules below)
local function GuideRaid(name)
    local n = (name or ""):gsub("^The ", "")
    if not GUIDE_RAIDS[n] then return nil end
    return OPEN_RAIDS[n] and "open" or "closed"
end

local function DungeonRows(lvl, onlySlot)
    local J = _G.VoidDungeon
    if not (J and J.dungeons and J.Bosses and J.Loot) then return nil end
    local out, seen = {}, {}
    for _, d in ipairs(J.dungeons) do
        local lo, hi = (d.lv or ""):match("^(%d+)%-(%d+)")
        lo, hi = tonumber(lo) or d.min or 99, tonumber(hi) or (d.min or 99) + 5
        local raid = GuideRaid(d.name)
        if raid ~= "closed" and lo <= lvl + 4 and hi >= lvl - 2 then
            for _, b in ipairs(J:Bosses(d)) do
                for _, l in ipairs(J:Loot(b.npc)) do
                    local id, chance = l[1], l[2]
                    if not seen[id] then
                        local c = Candidate(id, lvl, onlySlot)
                        if c then
                            seen[id] = true
                            c.where = ("%s, %s (%s)"):format(b.name, d.name, raid and "raid" or d.lv or "?")
                            c.raid = raid and true or nil
                            c.near = math.abs((lo + hi) / 2 - lvl)   -- how far the dungeon is from your level
                            c.chance = chance
                            out[#out + 1] = c
                        end
                    end
                end
            end
        end
    end
    return out
end

-- developer leftovers in Forever's quest data ("Lee's Ultimate Test Quest... of Doom!", seen 2026-11-10)
local function IsTestQuest(title)
    local t = (title or ""):lower()
    return t:find("test quest", 1, true) or t:find("[dnt]", 1, true) or t:find("[ph]", 1, true) or t:find("deprecated", 1, true)
end

local BATTLEGROUNDS = { ["Alterac Valley"] = true, ["Arathi Basin"] = true, ["Warsong Gulch"] = true }

-- Raid quests: WoW Forever has no raids open yet (2026-12-06), so their rewards can't be had. The user's level-60 rogue
-- was shown Naxxramas / Ahn'Qiraj tier pieces, Thunderfury and a raid caster hat as quest upgrades. A quest is a raid
-- quest when Blizzard's API types it Raid ("R" in VoidQuest's data), it sits in a raid zone, or its reward is an epic
-- at item level 70+: that last one catches "Rise, Thunderfury!" (80) and "Treasure of the Timeless One" (76), which
-- have neither the type nor the zone. Measured in Forever's item data (12-06): the pre-raid Darkmantle pieces are item
-- level 55-66 (the legs 66, blue), so 66 would have hidden them; the raid quest rewards are 75-90.
-- Raid turn-ins outside the raid (Head of Onyxia in Orgrimmar, the Brood of Nozdormu signet in Tanaris) have none of
-- those: VoidQuest.ForeverRaidQuests (generated from VoidDB by tools/cmd/forever-raid-quests) lists them.
-- When Forever opens raids, show these again (for the raids that are open).
-- OPEN 2026-12-09 (Forever's first raids: Onyxia's Lair, plus the new Barrow Deeps and Hyjal Summit, which have no
-- quests in VoidDB yet): Onyxia's quests show again. ForeverRaidQuests' value names every raid a quest's chain needs
-- ("A+B" = both, "A/B" = either): shown only when all of them are open ("A Proper String" needs Onyxia AND Molten Core).
OPEN_RAIDS = { ["Onyxia's Lair"] = true, ["Barrow Deeps"] = true, ["Hyjal Summit"] = true }
local RAIDS = { ["Molten Core"] = true, ["Zul'Gurub"] = true, ["Blackwing Lair"] = true,
    ["Ahn'Qiraj"] = true, ["Ruins of Ahn'Qiraj"] = true, ["Naxxramas"] = true }
local function RaidsOpen(need)
    if type(need) ~= "string" or need == "" or need == "?" then return false end   -- (true = an older list: hidden)
    for grp in need:gmatch("[^+]+") do
        local any = false
        for r in grp:gmatch("[^/]+") do if OPEN_RAIDS[r] then any = true break end end
        if not any then return false end
    end
    return true
end
local RAID_ILVL = 70
local function RaidReward(id)
    local _, _, quality, ilvl = GetItemInfo(id)
    return (quality or 0) >= 4 and (ilvl or 0) >= RAID_ILVL
end

-- The end of a quest chain isn't offered until the quests before it are done (the user, 2026-12-06: "the chest level
-- 60 from quest saving the best for last is not available to me" -- the Darkmantle Tunic is the last of 29 T0.5
-- quests). Walks VoidQuest's known chain back to the first quest you haven't done: that quest and how many come before
-- this one, or nil when nothing before it is left (or the chain isn't known).
local function ChainStart(VQ, qid)
    local Ch = VQ and VQ.Chains
    if not (Ch and Ch.Earlier) then return nil end
    local cur, n, seen = qid, 0, { [qid] = true }
    while n < 60 do
        local ok, e = pcall(Ch.Earlier, Ch, cur)
        if not ok or not e or seen[e] then break end
        seen[e], cur, n = true, e, n + 1
    end
    if n == 0 then return nil end
    return cur, n
end

local function QuestRows(lvl, onlySlot)
    local VQ = _G.VoidQuest
    local FQ = VQ and VQ.Forever
    if not (VQ and VQ.ForeverQuests and FQ and FQ.Eligible and FQ.Status) then return nil end
    local names = VQ.ForeverNames or {}
    local raidQ = VQ.ForeverRaidQuests or {}   -- turn-ins outside the raid (Head of Onyxia), from VoidDB (VoidQuest 12-06)
    local out = {}
    for qid, r in pairs(VQ.ForeverQuests) do
        local ids = r[11]
        -- the quest's own level (the client has it; loads on first ask): Alterac Valley / Arathi
        -- Basin quests (51+) came up at 31 because their rewards carry no level (2026-11-10)
        local zone = names[r[2]] or ""
        -- the cheap checks first; the level (which loads, and fires an event) only for the rest (Sol)
        -- a raid quest shows only for an open raid: listed (its whole chain's raids open), or Blizzard's Raid type
        -- in an open raid's zone
        local rq = raidQ[qid]
        local raidOK = (rq and RaidsOpen(rq)) or (not rq and OPEN_RAIDS[zone])
        local ok = ids and ids ~= "" and not BATTLEGROUNDS[zone] and not RAIDS[zone] and not IsTestQuest(r[1])
            and (raidOK or (not (r[6] or ""):find("R", 1, true) and not rq))
            and FQ:Eligible(r) and FQ:Status(qid) ~= "done"
        local ql = ok and FQ.Level and FQ:Level(qid) or 0
        -- level not loaded yet (0): wait for it rather than list it. Without this, level-59 Silithus and
        -- Hyjal quests came up at 31 (VoidAsk test, 2026-11-10); FQ:Level asked the game for it, and
        -- QUEST_DATA_LOAD_RESULT refreshes the panel when it arrives
        if ok and ql == 0 and FQ.Level then
            ok = false                                   -- level unknown: never listed (Sol 11-30)
            if not deadQ[qid] then loading = true; wantQ[qid] = true end   -- still on its way: wait for it
        end
        if ql > 0 then wantQ[qid] = nil end   -- loaded
        if ok and ql <= lvl + 3 then
            local best
            for tok in ids:gmatch("%d+") do
                local id = tonumber(tok)
                -- any reward at raid item level makes it a raid quest: skip the whole quest (even its other choices)
                -- (not for a quest whose raids are known to be open: Quel'Serrar from Onyxia, 12-09)
                if not raidOK and RaidReward(id) then best = nil break end
                local c = Candidate(id, lvl, onlySlot)
                if c and (not best or c.gain > best.gain) then best = c end
            end
            if best then
                best.quest, best.qid = r[1], qid
                best.where = ("%s%s"):format(r[1], names[r[2]] and (" (" .. names[r[2]] .. ")") or "")
                best.inLog = FQ:Status(qid) == "log"
                if not best.inLog then
                    local first, steps = ChainStart(VQ, qid)
                    if first then
                        best.steps, best.startQid = steps, first
                        best.startTitle = VQ.ForeverQuests[first] and VQ.ForeverQuests[first][1] or ("quest " .. first)
                    end
                end
                -- the reward's required level stands in for the quest's (the data has no quest level)
                best.near = (ql > 0 and math.abs(ql - lvl)) or ((best.req or 0) > 0 and math.abs(best.req - lvl)) or 99
                best.ql = ql > 0 and ql or nil
                out[#out + 1] = best
            end
        end
    end
    return out
end

-- For VoidAsk (the question box): the same lists the panel shows.
--   F:Upgrades("quests" | "dungeons", level, onlySlot) -> list | nil (that addon missing), stillLoading
--   rows: { id, link, name, gain, pct, slot, req, where, near, chance?, qid?, inLog?, ql? }
function F:Upgrades(kind, lvl, onlySlot)
    loading = false
    local list
    if kind == "dungeons" then list = DungeonRows(lvl, onlySlot) else list = QuestRows(lvl, onlySlot) end
    return list, loading
end
function F:Wearing(slot) return EquippedScore(slot) end   -- score, link
F.SLOT_NAME = SLOT_NAME
F.CanWear = CanWear         -- for the Gear sets tab (ForeverSetsUI.lua)
-- The Gear sets tab reads an item's required level or stats: loaded -> true; else wait for it like the upgrade lists
-- do (asked once; its answer redraws; a failed one is dropped) -> false
F.Need = function(itemID)
    if select(2, GetItemInfo(itemID)) then want[itemID] = nil; return true end
    if dead[itemID] then return false end
    loading, want[itemID] = true, true
    if not asked[itemID] then asked[itemID] = true; C_Item.RequestLoadItemDataByID(itemID) end
    return false
end
-- Your heaviest armor type at your level (1 cloth, 2 leather, 3 mail, 4 plate): the Gear sets tab shows the
-- class-free PvP sets in that type only (the user, 12-07: cloth sets on a rogue).
F.MainArmor = function()
    local best, lvl = 1, UnitLevel("player") or 1
    for sub, at in pairs(ARMOR[MyClass()] or {}) do
        if sub <= 4 and at <= lvl and sub > best then best = sub end
    end
    return best
end
F.ChainStart = ChainStart
F.GEAR_SLOTS = GEAR_SLOTS
-- for the Plan tab (ForeverPlan.lua): the same scorer, slot rules and set data as everything else here
F.Score, F.Context, F.SetOf, F.BonusValue, F.SLOTS, F.MyClass = Score, Context, SetOf, BonusValue, SLOTS, MyClass
F.CanDualWield = CanDualWield
F.IsLoading = function() return loading end   -- (the BiS tab: item data still on its way)

-- One item against what you wear (VoidHonor's Honor shop, 2026-11-30: the user couldn't find a Revered dagger that
-- was an upgrade among dozens of vendor goods). -> { gain, pct, slot, slotName } if it beats what you wear (greens and
-- better, wearable, up to 3 levels ahead), else nil; nil also while its data is still loading (asked once).
function F:Gain(itemID, lvl)
    if type(itemID) ~= "number" then return nil end
    local c = Candidate(itemID, lvl or UnitLevel("player") or 1)
    if not (c and c.gain and (F.all or c.gain > 0)) then return nil end
    return { gain = c.gain, pct = c.pct, slot = c.slot, slotName = c.slot and SLOT_NAME[c.slot] or nil,
        setV = c.setV, setNote = c.setNote }   -- the set bonuses it turns on / off (SetDelta)
end

----------------------------------------------------------------------
-- Panel
----------------------------------------------------------------------
local panel, tabs, rows, child, scroll, head, note
local current = "gear"
local subTabs, setsSub = {}, "tier"   -- the Gear sets tab's own row of tabs (ForeverSetsUI.lua)
local MAX_ROWS = 40

local function Rows(n)
    for i = #rows + 1, n do
        local b = CreateFrame("Button", nil, child)
        b:SetHeight(18)
        b:SetPoint("TOPLEFT", 0, -(i - 1) * 19)
        b:SetPoint("RIGHT", child, "RIGHT", 0, 0)
        b.text = b:CreateFontString(nil, "OVERLAY")
        b.text:SetFont(FONT, 11, "")
        b.text:SetPoint("LEFT", 4, 0)
        b.text:SetPoint("RIGHT", -4, 0)
        b.text:SetJustifyH("LEFT")
        b.text:SetWordWrap(false)
        local hl = b:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(A[1], A[2], A[3], 0.12)
        b:SetScript("OnEnter", function(self)
            if not self.link then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(self.link)
            if self.hint then GameTooltip:AddLine(self.hint, 0, 0.78, 1, true) end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        -- the Plan tab: a row can take an item dropped on it (from your bags or character window)
        local function drop(self)
            if not self.onDrop then return false end
            local kind, id, link = GetCursorInfo()
            if kind ~= "item" then return false end
            ClearCursor()
            self.onDrop(id, link)
            return true
        end
        b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        b:SetScript("OnReceiveDrag", drop)
        b:SetScript("OnClick", function(self, button)
            if drop(self) then return end
            if IsModifiedClick("CHATLINK") and self.link then ChatEdit_InsertLink(self.link) return end
            if self.onClick then self.onClick(button) return end
            if self.qid and _G.VoidQuest and VoidQuest.Forever and VoidQuest.Forever.Go then VoidQuest.Forever:Go(self.qid) end
        end)
        rows[i] = b
    end
end

local function Fill(lines)
    Rows(#lines)
    for i, l in ipairs(lines) do
        local b = rows[i]
        b.text:SetText(l.text)
        b.link, b.hint, b.qid, b.onClick, b.onDrop = l.link, l.hint, l.qid, l.onClick, l.onDrop
        b:Show()
    end
    for i = #lines + 1, #rows do rows[i]:Hide() end
    child:SetHeight(math.max(1, #lines * 19))
end

local STAT_SHORT = { AttackPower = "AP", RangedAttackPower = "RAP", SpellPower = "Spell power", CritPct = "Crit %",
    HitPct = "Hit %", SpellCritPct = "Spell crit %", SpellHitPct = "Spell hit %", WeaponSkill = "Weapon skill",
    SchoolPower = "School spell dmg", WandDPS = "Wand DPS", DPS = "Weapon DPS", BlockValue = "Block value",
    DodgePct = "Dodge %", ParryPct = "Parry %", BlockPct = "Block %" }

local function GearLines()
    local lines = {}
    for _, slot in ipairs(GEAR_SLOTS) do
        local link = GetInventoryItemLink("player", slot)
        if link then
            local s, breakdown = Score(link)
            local parts = {}
            for k, v in pairs(breakdown or {}) do
                if type(v) == "number" and v > 0 and k ~= "Effects" then parts[#parts + 1] = { k, v } end
            end
            table.sort(parts, function(a, b) return a[2] > b[2] end)
            local top = {}
            for i = 1, math.min(3, #parts) do top[i] = STAT_SHORT[parts[i][1]] or parts[i][1] end
            -- "0 Armor" next to a white vest read as "this has no armor" (the user's son's PC,
            -- 2026-11-16): small scores keep a decimal and the stats say what the score is from
            local sc = (s or 0) < 10 and ("%.1f"):format(s or 0) or ("%d"):format(math.floor(s + 0.5))
            lines[#lines + 1] = { link = link, text = ("|cff9a9aa6%-9s|r %s  |cffffd200%s|r  |cff9a9aa6%s|r"):format(
                SLOT_NAME[slot] or "", link, sc, #top > 0 and ("from " .. table.concat(top, ", ")) or "") }
        else
            lines[#lines + 1] = { text = ("|cff9a9aa6%-9s|r |cff666666(empty)|r"):format(SLOT_NAME[slot] or "") }
        end
    end
    return lines
end

local function UpgradeLines(list, what)
    if not list then
        return { { text = "|cffaaaaaa" .. (what == "dungeons" and "Install VoidMap to list dungeon drops (its dungeon guide)."
            or "Install VoidQuest to list quest rewards.") .. "|r" } }
    end
    -- closest to your level first, the bigger upgrade first among those (the user, 2026-11-10:
    -- "can we sort them closest to my level")
    table.sort(list, function(a, b)
        -- what you can pick up now before what needs a quest chain first (12-06)
        local ca, cb = a.steps and 1 or 0, b.steps and 1 or 0
        if ca ~= cb then return ca < cb end
        local na, nb = a.near or 99, b.near or 99
        if na ~= nb then return na < nb end
        return a.gain > b.gain
    end)
    local lines = {}
    for i = 1, math.min(MAX_ROWS, #list) do
        local c = list[i]
        -- over +500% just means what you wear is almost nothing there (a headband with only armor)
        local up = c.pct and (c.pct > 500 and "+500%+" or ("+%d%%"):format(c.pct)) or "new"
        local later = c.req > (UnitLevel("player") or 0) and (" |cffff8800at %d|r"):format(c.req)
            or (c.qid and (c.ql or c.req) > 0 and (" |cff9a9aa6lvl %d|r"):format(c.ql or c.req)) or ""
        local extra = (c.chance and c.chance > 0) and ("  |cff9a9aa6%s%%|r"):format(c.chance >= 1 and math.floor(c.chance + 0.5) or ("%.1f"):format(c.chance)) or ""
        local log = c.inLog and " |cff66ff66(in your log)|r" or ""
        -- the end of a chain: say where it starts; the click goes to that first quest's giver
        if c.steps then
            log = (" |cffff8800after %d quest%s, start: %s|r"):format(c.steps, c.steps == 1 and "" or "s", c.startTitle or "?")
        end
        lines[#lines + 1] = { link = c.link, qid = c.startQid or c.qid,
            hint = c.startQid and ("Not offered yet: %d earlier quest%s first. Click: the way to the first one you haven't done (%s)"):format(
                c.steps, c.steps == 1 and "" or "s", c.startTitle or "?")
                or (c.qid and "Click: the way to its quest giver (VoidQuest)") or nil,
            text = ("|cff66ff66%5s|r %s |cff9a9aa6%s|r%s  %s%s%s"):format(up, c.link, SLOT_NAME[c.slot] or "", later,
                c.where or "", extra, log) }
    end
    if #lines == 0 then
        lines[1] = { text = "|cffaaaaaa" .. (loading and "Loading item data..." or
            (what == "dungeons" and "No dungeon drop near your level beats what you wear." or
             "No quest reward you can still get beats what you wear.")) .. "|r" }
    end
    return lines
end

function F:Refresh()
    if not (panel and panel:IsShown()) then return end
    loading = false
    local lvl = UnitLevel("player") or 1
    local w, primary = Context()
    local preset = VG.StatWeights and VG.StatWeights:GetCurrent()
    head:SetText(("Scored as |cffffffff%s|r: %s first, then %s"):format(preset and preset.label or MyClass(),
        primary or "?", F.TopWeights(w)))
    local lines
    -- the Gear sets tab: its own tabs where the "Scored as" line is, the note under them
    local sets = current == "sets" and VG.ForeverSetsUI
    for _, b in pairs(subTabs) do b:SetShown(sets and true or false) end
    -- the Plan tab (ForeverPlan.lua): its own button bar in the same place
    local plan = current == "plan" and VG.ForeverPlan
    if VG.ForeverPlan then VG.ForeverPlan.ShowBar(panel, plan and true or false) end
    note:ClearAllPoints()
    if sets or plan then
        head:SetText("")
        note:SetPoint("TOPLEFT", panel, "TOPLEFT", 14, -88)
    else
        note:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -4)
    end
    note:SetPoint("RIGHT", -14, 0)
    if sets then
        lines = sets.Lines(setsSub)
        note:SetText(sets.NOTE[setsSub] or "")
    elseif plan then
        local noteText
        lines, noteText = plan.Lines()
        note:SetText(noteText or "")
    elseif current == "gear" then
        lines = GearLines()
        note:SetText("Gold = its score with your class's weights, then what it comes from (on Forever the spec doesn't matter).")
    elseif current == "dungeons" then
        lines = UpgradeLines(DungeonRows(lvl), "dungeons")
        note:SetText("Drops from dungeons near your level that beat what you wear, best first; % = drop chance. Up to 3 levels ahead.")
    else
        lines = UpgradeLines(QuestRows(lvl), "quests")
        note:SetText("Quest rewards that beat what you wear: ones you can pick up now first, then ends of quest chains (where they start). Click one for the way there.")
    end
    Fill(lines)
end

-- The everyday stats only: weapon skill, HP5, crit / hit % ... are weighed per single point, so
-- next to these their weights read as a false priority ("Weapon DPS > Weapon skill > HP5" for a
-- Rogue, seen live 2026-11-10).
local EVERYDAY = { Strength = true, Agility = true, Intellect = true, Stamina = true, Spirit = true,
    AttackPower = true, RangedAttackPower = true, SpellPower = true, Healing = true, DPS = true, WandDPS = true }
function F.TopWeights(w)
    local list = {}
    for k, v in pairs(w or {}) do
        if type(v) == "number" and EVERYDAY[k] then list[#list + 1] = { k, v } end
    end
    table.sort(list, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    local out = {}
    for i = 1, math.min(3, #list) do out[i] = STAT_SHORT[list[i][1]] or list[i][1] end
    return #out > 0 and table.concat(out, " > ") or "?"
end

local function MakeTab(key, label, x)
    local t = CreateFrame("Button", nil, panel)
    t:SetSize(120, 22)
    t:SetPoint("TOPLEFT", x, -34)
    t.bg = t:CreateTexture(nil, "BACKGROUND")
    t.bg:SetAllPoints()
    t.text = t:CreateFontString(nil, "OVERLAY")
    t.text:SetFont(FONT, 11, "OUTLINE")
    t.text:SetPoint("CENTER")
    t.text:SetText(label)
    t:SetScript("OnClick", function()
        current = key
        for k, b in pairs(tabs) do b.bg:SetColorTexture(k == key and 0 or 0.12, k == key and 0.4 or 0.12, k == key and 0.6 or 0.14, 1) end
        F:Refresh()
    end)
    tabs[key] = t
    return t
end

local function Build()
    if panel then return end
    panel = CreateFrame("Frame", "VoidGearForeverPanel", UIParent, "BackdropTemplate")
    panel:SetSize(680, 470)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")   -- above the Auction House window (it opened behind it, 2026-11-10)
    panel:SetToplevel(true)
    panel:SetClampedToScreen(true)
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    ns.Move(panel, { db = function() return VoidGearDB end, key = "foreverPanel" })   -- drag + kept after a restart (VoidMove.lua)
    panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = VoidPX() })
    panel:SetBackdropColor(0.05, 0.05, 0.07, 0.95)
    panel:SetBackdropBorderColor(A[1], A[2], A[3], 0.7)
    tinsert(UISpecialFrames, "VoidGearForeverPanel")

    local title = panel:CreateFontString(nil, "OVERLAY")
    title:SetFont(FONT, 14, "OUTLINE")
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetTextColor(A[1], A[2], A[3])
    title:SetText("VoidGear - WoW Forever")
    local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 2, 2)

    tabs = {}
    MakeTab("gear", "Your gear", 12)
    MakeTab("dungeons", "Dungeon upgrades", 138)
    MakeTab("quests", "Quest upgrades", 264)
    if VG.ForeverPlan then MakeTab("plan", "Plan", 516) end
    if VG.ForeverSetsUI then
        MakeTab("sets", "Gear sets", 390)
        local x = 14
        for _, t in ipairs(VG.ForeverSetsUI.TABS) do
            local key = t[1]
            local b = CreateFrame("Button", nil, panel)
            b:SetSize(96, 20)
            b:SetPoint("TOPLEFT", x, -62)
            b.bg = b:CreateTexture(nil, "BACKGROUND")
            b.bg:SetAllPoints()
            b.text = b:CreateFontString(nil, "OVERLAY")
            b.text:SetFont(FONT, 10, "OUTLINE")
            b.text:SetPoint("CENTER")
            b.text:SetText(t[2])
            b:SetScript("OnClick", function()
                setsSub = key
                for k, o in pairs(subTabs) do o.bg:SetColorTexture(k == key and 0 or 0.1, k == key and 0.3 or 0.1, k == key and 0.45 or 0.12, 1) end
                F:Refresh()
            end)
            b:Hide()
            subTabs[key] = b
            x = x + 100
        end
        -- colors only: a click here would redraw before the list below exists (12-06: an empty panel, every tab)
        for k, o in pairs(subTabs) do o.bg:SetColorTexture(k == setsSub and 0 or 0.1, k == setsSub and 0.3 or 0.1, k == setsSub and 0.45 or 0.12, 1) end
    end

    head = panel:CreateFontString(nil, "OVERLAY")
    head:SetFont(FONT, 11, "")
    head:SetPoint("TOPLEFT", 14, -66)
    head:SetPoint("RIGHT", -14, 0)
    head:SetJustifyH("LEFT")
    note = panel:CreateFontString(nil, "OVERLAY")
    note:SetFont(FONT, 10, "")
    note:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -4)
    note:SetPoint("RIGHT", -14, 0)
    note:SetJustifyH("LEFT")
    note:SetTextColor(0.6, 0.6, 0.65)

    scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 10, -104)
    scroll:SetPoint("BOTTOMRIGHT", -30, 12)
    child = CreateFrame("Frame", nil, scroll)
    child:SetSize(620, 1)
    scroll:SetScrollChild(child)
    scroll:SetScript("OnSizeChanged", function(_, w) child:SetWidth(w) end)
    rows = {}
    panel:Hide()
    tabs.gear:Click()
end

function F:Toggle()
    if InCombatLockdown() then return end
    Build()
    if panel:IsShown() then panel:Hide() else panel:Show(); panel:Raise(); F:Refresh() end
end
-- open on one tab ("plan", "gear", ...): /vgear plan
function F:Open(key)
    if InCombatLockdown() then return end
    Build()
    panel:Show(); panel:Raise()
    if tabs[key] then tabs[key]:Click() else F:Refresh() end
end
function F:IsPlanShown() return panel and panel:IsShown() and current == "plan" end

-- Is this event something the lists wait for? Gear / level / a quest turned in: always. Item or quest data: only an
-- answer for an id the last rebuild was waiting on (want / wantQ); a failed item is never asked for again (dead).
-- Shared with the VoidHub Gear page (F.Hub.Wants), so both redraw for the same reasons.
local DATA = { GET_ITEM_INFO_RECEIVED = "item", ITEM_DATA_LOAD_RESULT = "item", QUEST_DATA_LOAD_RESULT = "quest" }
local function Wants(e, id, ok)
    local kind = DATA[e]
    if not kind then return true end
    if type(id) ~= "number" or (issecretvalue and issecretvalue(id)) then return false end
    if kind == "quest" then
        if not wantQ[id] then return false end
        if ok == false then deadQ[id], wantQ[id] = true, nil; return false end   -- failed: stop waiting on it (Sol)
        return true
    end
    if not want[id] then return false end
    if ok == false then dead[id], want[id] = true, nil; return false end
    return true
end
F.Wants = Wants

-- item / quest data arriving, gear or level changing: redraw (batched, at most once a second)
local queued
local ev = CreateFrame("Frame")
for _, e in ipairs({ "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP",
    "QUEST_TURNED_IN", "QUEST_DATA_LOAD_RESULT" }) do   -- quest levels load on first ask (Quest upgrades)
    pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, e, a1, a2)
    -- Wants first, always: it records a failed load even while a redraw is already queued (Sol 11-30)
    if not Wants(e, a1, a2) then return end
    if not (panel and panel:IsShown()) or queued then return end
    queued = true
    C_Timer.After(1, function() queued = false; F:Refresh() end)
end)

----------------------------------------------------------------------
-- Read-only hooks for the all-in-one VoidHub window (2026-11-24): the same lines, header and note this panel
-- shows for "gear" / "dungeons" / "quests" (rows: { text, link, hint, qid }). Nothing here changes the panel.
----------------------------------------------------------------------
F.Hub = {
    View = function(kind)
        loading = false
        local lvl = UnitLevel("player") or 1
        local w, primary = Context()
        local preset = VG.StatWeights and VG.StatWeights:GetCurrent()
        local headText = ("Scored as |cffffffff%s|r: %s first, then %s"):format(preset and preset.label or MyClass(),
            primary or "?", F.TopWeights(w))
        if kind == "gear" then
            return GearLines(), headText, "Gold = its score with your class's weights, then what it comes from (on Forever the spec doesn't matter)."
        elseif kind == "dungeons" then
            return UpgradeLines(DungeonRows(lvl), "dungeons"), headText, "Drops from dungeons near your level that beat what you wear, best first; % = drop chance. Up to 3 levels ahead."
        end
        return UpgradeLines(QuestRows(lvl), "quests"), headText, "Quest rewards that beat what you wear: ones you can pick up now first, then ends of quest chains (where they start). Click one for the way there."
    end,
    Loading = function() return loading end,
    Wants = Wants,   -- (event, id, ok) -> redraw for it? (2026-11-30)
}
