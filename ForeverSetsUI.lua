-- VoidGear ForeverSetsUI -- the "Gear sets" tab on WoW Forever (the user, 2026-12-06: "these are sets from different
-- things, quests, dungeons, pvp, reputation, so sticking them to categories so people understand better is what im
-- looking for ... say i hit 60 and i want the .5 set, i need to set the gear and quests for that gear separate from
-- quests that belong to the pvp gear set"; then "tabs at top ... categorized by 0, 0.5, 1 and 2").
--
-- Your class's sets, by where they come from: Tier sets (T0 dungeon drops, T0.5 quest chain, the raid tiers), PvP,
-- Crafted, Other. Each set: the pieces you have (a tick) and where each one comes from, your faction's vendors only;
-- the set bonuses; for T0.5 the four quests in order with where you are.
-- Data: VoidQuest.ForeverGearSets (tools/cmd/vgear-setsources: the sets the game has, VoidDev's set probe; sources
-- from VoidDB, VoidHonor's vendors, VoidQuest's raid quests, VoidProf's recipes). Needs VoidQuest.
if (select(4, GetBuildInfo()) or 0) >= 100000 then return end   -- WoW Forever only

local VG = VoidGear
local F = VG.ForeverUI
if not F then return end
local S = {}
VG.ForeverSetsUI = S

local GetItemInfo = C_Item.GetItemInfo   -- (the old global is gone in 12.1.5-era clients)
local GREY, GREEN, GOLD, BLUE, ORANGE = "|cff9a9aa6", "|cff66ff66", "|cffffd200", "|cff00c7ff", "|cffff8800"
local SLOT = { INVTYPE_HEAD = "Head", INVTYPE_NECK = "Neck", INVTYPE_SHOULDER = "Shoulder", INVTYPE_CLOAK = "Back",
    INVTYPE_CHEST = "Chest", INVTYPE_ROBE = "Chest", INVTYPE_WRIST = "Wrist", INVTYPE_HAND = "Hands", INVTYPE_WAIST = "Waist",
    INVTYPE_LEGS = "Legs", INVTYPE_FEET = "Feet", INVTYPE_FINGER = "Ring", INVTYPE_TRINKET = "Trinket",
    INVTYPE_WEAPON = "One-hand", INVTYPE_2HWEAPON = "Two-hand", INVTYPE_WEAPONMAINHAND = "Main hand",
    INVTYPE_WEAPONOFFHAND = "Off hand", INVTYPE_HOLDABLE = "Off hand", INVTYPE_SHIELD = "Shield",
    INVTYPE_RANGED = "Ranged", INVTYPE_RANGEDRIGHT = "Ranged", INVTYPE_THROWN = "Thrown", INVTYPE_RELIC = "Relic" }
local SLOT_ORDER = { INVTYPE_HEAD = 1, INVTYPE_NECK = 2, INVTYPE_SHOULDER = 3, INVTYPE_CLOAK = 4, INVTYPE_CHEST = 5,
    INVTYPE_ROBE = 5, INVTYPE_WRIST = 6, INVTYPE_HAND = 7, INVTYPE_WAIST = 8, INVTYPE_LEGS = 9, INVTYPE_FEET = 10,
    INVTYPE_FINGER = 11, INVTYPE_TRINKET = 12, INVTYPE_WEAPON = 13, INVTYPE_2HWEAPON = 13, INVTYPE_WEAPONMAINHAND = 13,
    INVTYPE_WEAPONOFFHAND = 14, INVTYPE_HOLDABLE = 14, INVTYPE_SHIELD = 14, INVTYPE_RANGED = 15, INVTYPE_RANGEDRIGHT = 15,
    INVTYPE_THROWN = 15, INVTYPE_RELIC = 15 }
-- the raid tiers: Forever has no raid open yet (2026-12-06); see VoidGear ForeverUI RAIDS
local TIER_ORDER = { "T0", "T0.5", "T1", "T2", "T2.5", "T3" }
local TIER_NAME = { T0 = "Tier 0 - Dungeon Set 1 (dungeon drops)", ["T0.5"] = "Tier 0.5 - Dungeon Set 2 (quest chain)",
    T1 = "Tier 1 - Molten Core", T2 = "Tier 2 - Blackwing Lair", ["T2.5"] = "Tier 2.5 - Ahn'Qiraj", T3 = "Tier 3 - Naxxramas" }
local RAID_TIER = { T1 = true, T2 = true, ["T2.5"] = true, T3 = true }
-- the T0.5 chain's four reward quests, in order, and the pieces each gives (the rest are steps in between)
local T05_STEPS = { { "An Earnest Proposition", "wrist" }, { "Just Compensation", "hands + waist" },
    { "Anthion's Parting Words", "feet + legs + shoulders" }, { "Saving the Best for Last", "head + chest" } }

local function Me()
    local cls = UnitClass("player")
    local fac = UnitFactionGroup("player")
    return cls or "", fac == "Horde" and "H" or fac == "Alliance" and "A" or ""
end

local function Split(s)
    local out = {}
    for part in (s .. "|"):gmatch("([^|]*)|") do out[#out + 1] = part end
    return out
end

local function Owned(id)
    if IsEquippedItem and IsEquippedItem(id) then return true end
    local n = C_Item and C_Item.GetItemCount and C_Item.GetItemCount(id, true) or (GetItemCount and GetItemCount(id, true)) or 0
    return (n or 0) > 0
end

local function QuestTitle(qid)
    local VQ = _G.VoidQuest
    local r = VQ and VQ.ForeverQuests and VQ.ForeverQuests[qid]
    return r and r[1] or ("quest " .. qid)
end

local function QuestStatus(qid)
    local FQ = _G.VoidQuest and VoidQuest.Forever
    return FQ and FQ.Status and FQ:Status(qid) or "open"
end

local function Eligible(qid)
    local VQ = _G.VoidQuest
    local r = VQ and VQ.ForeverQuests and VQ.ForeverQuests[qid]
    if not (r and VQ.Forever and VQ.Forever.Eligible) then return r ~= nil end
    return VQ.Forever:Eligible(r)
end

-- which quest gives a reward box (Forever's T0.5 boxes): the quests whose reward list has it, for you
local boxQuest
local function BoxQuest(box)
    if not boxQuest then
        boxQuest = {}
        for qid, r in pairs((_G.VoidQuest and VoidQuest.ForeverQuests) or {}) do
            for tok in (r[11] or ""):gmatch("%d+") do
                local b = tonumber(tok)
                boxQuest[b] = boxQuest[b] or {}
                table.insert(boxQuest[b], qid)
            end
        end
    end
    for _, qid in ipairs(boxQuest[box] or {}) do
        if Eligible(qid) then return qid end
    end
end

-- One source as words, or nil (the other faction's vendor). Also: the quest to go to, when there is one.
local function Source(src, side)
    local f = Split(src)
    local k = f[1]
    if k == "q" or k == "r" then
        local qid = tonumber(f[2])
        if not (qid and Eligible(qid)) then return nil end
        local st = QuestStatus(qid)
        local mark = st == "done" and (GREEN .. "done|r ") or st == "log" and (GREEN .. "in your log|r ") or ""
        if k == "r" then return GREY .. "raid quest: " .. QuestTitle(qid) .. "|r", nil end
        return mark .. "quest: " .. QuestTitle(qid), qid
    elseif k == "d" then
        local pct = tonumber(f[4]) or 0
        local chance = pct > 0 and (" %s%%"):format(pct >= 1 and math.floor(pct + 0.5) or ("%.1f"):format(pct)) or ""
        local where = f[3] ~= "" and (", " .. f[3]) or ""
        return ("%s%s%s"):format(f[2], where, chance)
    elseif k == "v" then
        if f[5] and f[5] ~= "" and side ~= "" and not f[5]:find(side, 1, true) then return nil end
        return "sold by " .. f[2] .. ((f[4] and f[4] ~= "") and (" (" .. f[4] .. ")") or "")
    elseif k == "p" then
        if f[4] and f[4] ~= "" and side ~= "" and not f[4]:find(side, 1, true) then return nil end
        return "PvP: " .. f[2] .. ((f[3] and f[3] ~= "") and (" (" .. f[3] .. ")") or "")
    elseif k == "t" then
        if f[3] and f[3] ~= "" and side ~= "" and not f[3]:find(side, 1, true) then return nil end
        return f[2] .. " (T0.5 quests)"
    elseif k == "c" then
        return "crafted: " .. (f[2] ~= "" and f[2] or "?")
    elseif k == "b" then
        local qid = BoxQuest(tonumber(f[2]) or 0)
        return "in " .. f[3] .. (qid and (" (" .. QuestTitle(qid) .. ")") or ""), qid
    end
end

-- A class-free armor set that isn't for you: lighter than your armor type (cloth on a rogue), or, for a class with
-- no mana (rogue, warrior), Intellect with no Strength or Agility (Classic Lizardhide; on Forever it has Agility + AP
-- too, measured in game 12-07, so it stays). The user, 12-07: the PvP
-- tab says "for your class" and showed a rogue the cloth and Lizardhide sets. Stats not loaded yet: shown.
local NO_MANA = { ROGUE = true, WARRIOR = true }
local function OffType(itemID)
    local _, _, _, _, _, classID, subID = C_Item.GetItemInfoInstant(itemID)
    if classID ~= 4 or not subID or subID < 1 or subID > 4 then return false end
    if F.MainArmor and subID < F.MainArmor() then return true end
    if NO_MANA[select(2, UnitClass("player")) or ""] then
        local link = F.Need and F.Need(itemID) and select(2, GetItemInfo(itemID))
        local st = link and C_Item.GetItemStats and C_Item.GetItemStats(link)
        if st and (st.ITEM_MOD_INTELLECT_SHORT or 0) > 0 and (st.ITEM_MOD_AGILITY_SHORT or 0) == 0
            and (st.ITEM_MOD_STRENGTH_SHORT or 0) == 0 then return true end
    end
    return false
end

-- Is this set for you? Your class (or no class limit, you can wear its pieces, and it's your armor type), and not
-- only the other faction's.
local function ForMe(set, cls, side, ownType)
    if set[6] ~= "" then
        if not set[6]:find(cls, 1, true) then return false end
    else
        local first = set[7][1]
        if not (first and F.CanWear and F.CanWear(first[1])) then return false end
        -- PvP tab only: BiS still weighs every piece you can wear (players take off-stat upgrades), and Crafted /
        -- Other say "sets you can wear"
        if ownType and OffType(first[1]) then return false end
    end
    local anyOk, anyVendor = false, false
    for _, p in ipairs(set[7]) do
        for i = 5, #p do
            local k = p[i]:sub(1, 1)
            if k == "v" or k == "p" or k == "t" then
                anyVendor = true
                if Source(p[i], side) then anyOk = true end
            else
                anyOk = true
            end
        end
    end
    return anyOk or not anyVendor
end

local function Bonuses(setID)
    local s = VG.FOREVER_SETS and VG.FOREVER_SETS[setID]
    local out = {}
    for _, b in ipairs((s and s[3]) or {}) do out[#out + 1] = ("%d: %s"):format(b[1], (b[2] or ""):gsub("%.$", "")) end
    return table.concat(out, "  ·  ")
end

local function ItemText(p)
    local _, link = GetItemInfo(p[1])
    if link then return link, link end
    local c = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[p[4] or 1]
    return ("%s[%s]|r"):format(c and c.hex or "|cffffffff", p[3] ~= "" and p[3] or ("item " .. p[1])), "item:" .. p[1]
end

-- the T0.5 chain for you: its four reward quests in order (Forever's own version first), with where you are
local function T05Line()
    local VQ = _G.VoidQuest
    if not (VQ and VQ.ForeverQuests) then return nil end
    local byTitle = {}
    for qid, r in pairs(VQ.ForeverQuests) do
        for _, st in ipairs(T05_STEPS) do
            if r[1] == st[1] and Eligible(qid) and (not byTitle[st[1]] or qid > byTitle[st[1]]) then byTitle[st[1]] = qid end
        end
    end
    local parts, nextQ = {}, nil
    for _, st in ipairs(T05_STEPS) do
        local qid = byTitle[st[1]]
        local s = qid and QuestStatus(qid) or "open"
        local mark = s == "done" and (GREEN .. "done|r ") or s == "log" and (GREEN .. "in log|r ") or ""
        if not nextQ and s ~= "done" and qid then nextQ = qid end
        parts[#parts + 1] = mark .. st[1] .. GREY .. " (" .. st[2] .. ")|r"
    end
    -- the next one may need earlier quests first (the chain in between: Mux, Anthion, Bodley, Lord Valthalak)
    local go, why = nextQ, nil
    if nextQ and F.ChainStart then
        local first, steps = F.ChainStart(VQ, nextQ)
        if first then go, why = first, ("%d quest%s before %s; start: %s"):format(steps, steps == 1 and "" or "s",
            QuestTitle(nextQ), QuestTitle(first)) end
    end
    return { text = "   " .. GOLD .. "Quests:|r " .. table.concat(parts, GREY .. "  >  |r"), qid = go,
        hint = (why and (why .. ". ") or "") .. "Click: the way to " .. (go and QuestTitle(go) or "the next quest") .. " (VoidQuest)" }
end

local function SetLines(out, set, cls, side, opts)
    local have = 0
    for _, p in ipairs(set[7]) do if Owned(p[1]) then have = have + 1 end end
    local label = set[2] .. ((set[3] ~= "") and (GREY .. " - " .. set[3] .. " version|r") or "")
    out[#out + 1] = { text = ("%s%s|r  %s%d / %d|r"):format(BLUE, label, have == #set[7] and GREEN or GREY, have, #set[7]),
        hint = Bonuses(set[1]) ~= "" and ("Set bonuses: " .. Bonuses(set[1])) or nil }
    if opts and opts.raid then
        out[#out + 1] = { text = "   " .. GREY .. "Raid not open on WoW Forever yet.|r" }
        return
    end
    if opts and opts.t05 then
        local l = T05Line()
        if l then out[#out + 1] = l end
    end
    local pieces = {}
    for _, p in ipairs(set[7]) do pieces[#pieces + 1] = p end
    table.sort(pieces, function(a, b)
        local oa, ob = SLOT_ORDER[a[2]] or 99, SLOT_ORDER[b[2]] or 99
        if oa ~= ob then return oa < ob end
        return a[1] < b[1]
    end)
    for _, p in ipairs(pieces) do
        local shown, link = ItemText(p)
        local srcs, go = {}, nil
        local t05 = false
        for i = 5, #p do if p[i]:sub(1, 2) == "t|" then t05 = true end end
        for i = 5, #p do
            local txt, qid = Source(p[i], side)
            -- a T0.5 reward box whose quest isn't known: the Quests line above already says which step gives it
            if p[i]:sub(1, 2) == "b|" and t05 and not qid then txt = nil end
            if txt then srcs[#srcs + 1] = txt; go = go or qid end
        end
        if #srcs > 3 then srcs = { srcs[1], srcs[2], srcs[3], GREY .. "+" .. (#srcs - 3) .. " more|r" } end
        local tick = Owned(p[1]) and (GREEN .. "+|r") or (GREY .. "-|r")
        out[#out + 1] = { link = link, qid = go,
            hint = go and ("Click: the way to " .. QuestTitle(go) .. " (VoidQuest)") or nil,
            text = ("   %s %s%-9s|r %s  %s%s|r"):format(tick, GREY, SLOT[p[2]] or "", shown, GREY,
                #srcs > 0 and table.concat(srcs, " · ") or "where it comes from isn't known yet") }
    end
    local b = Bonuses(set[1])
    if b ~= "" then out[#out + 1] = { text = "   " .. GREY .. "Set: " .. b .. "|r", hint = "Set bonuses: " .. b } end
end

----------------------------------------------------------------------
-- Vendor gear (reputation and PvP vendors): VoidQuest.ForeverVendorGear
--   { itemID, "name", "Faction" ("" = each vendor's own), standing (5 Friendly .. 8 Exalted; 0 = not measured),
--     "vendor|side[|faction]", ... }
----------------------------------------------------------------------
local STANDING = { [5] = "Friendly", [6] = "Honored", [7] = "Revered", [8] = "Exalted" }

-- your standing with each faction, by name (the reputation window's list)
local function MyStandings()
    local out = {}
    local n = (C_Reputation and C_Reputation.GetNumFactions and C_Reputation.GetNumFactions()) or (GetNumFactions and GetNumFactions()) or 0
    for i = 1, n do
        local name, standing, header
        if C_Reputation and C_Reputation.GetFactionDataByIndex then
            local d = C_Reputation.GetFactionDataByIndex(i)
            if d then name, standing, header = d.name, d.reaction, d.isHeader and not d.isHeaderWithRep end
        elseif GetFactionInfo then
            local nm, _, st, _, _, _, _, _, isHeader = GetFactionInfo(i)
            name, standing, header = nm, st, isHeader
        end
        if name and standing and not header then out[name] = standing end
    end
    return out
end

-- one vendor item for you: the faction, standing and vendors of your side, or nil (only the other side sells it)
local function VendorFor(g, side)
    local fac, vendors = g[3], {}
    for i = 5, #g do
        local f = Split(g[i])
        if f[2] == "" or side == "" or f[2]:find(side, 1, true) then
            vendors[#vendors + 1] = f[1]
            if g[3] == "" then fac = f[3] or "PvP" end
        end
    end
    if #vendors == 0 then return nil end
    return fac, vendors
end

local function Wearable(id)
    local _, _, _, loc = C_Item.GetItemInfoInstant(id)
    return loc and loc ~= "" and F.CanWear and F.CanWear(id), loc
end

local function RepLines(out, side, onlyPvP)
    local gear = _G.VoidQuest and VoidQuest.ForeverVendorGear or {}
    local mine = MyStandings()
    local byFac, order = {}, {}
    local seen = {}   -- [fac][itemID] = entry: the PvP-vendor list and the reputation list can both have an item
    for _, g in ipairs(gear) do
        local fac, vendors = VendorFor(g, side)
        local ok, loc = Wearable(g[1])
        if fac and ok and (onlyPvP == (fac == "PvP")) then
            if not byFac[fac] then byFac[fac] = {}; seen[fac] = {}; order[#order + 1] = fac end
            local had = seen[fac][g[1]]
            if not had then
                local e = { g = g, vendors = vendors, loc = loc }
                seen[fac][g[1]] = e
                table.insert(byFac[fac], e)
            elseif g[4] > had.g[4] then
                had.g = g   -- the copy with the measured standing
            end
        end
    end
    -- One name, several versions (Darkspear Raiders: the same pendant at required level 28, 38, 48 and 58; the user,
    -- 12-07: four rows that look the same). Keep the one for your level: the highest you can use, else the lowest.
    -- A version whose level isn't loaded yet keeps the whole group, each row with its level.
    local myLvl = UnitLevel("player") or 1
    for _, fac in ipairs(order) do
        local groups, keep = {}, {}
        for _, e in ipairs(byFac[fac]) do
            local k = e.g[2] .. "|" .. (e.loc or "")
            groups[k] = groups[k] or {}
            table.insert(groups[k], e)
        end
        for _, l in pairs(groups) do
            if #l > 1 then   -- only these need the required level (wait for it: its answer redraws the list)
                for _, e in ipairs(l) do e.req = F.Need and F.Need(e.g[1]) and select(5, GetItemInfo(e.g[1])) or nil end
            end
            local known, best, low = true, nil, nil
            for _, e in ipairs(l) do
                if not e.req then known = false end
                if e.req and e.req <= myLvl and (not best or e.req > best.req) then best = e end
                if e.req and (not low or e.req < low.req) then low = e end
            end
            if #l > 1 then for _, e in ipairs(l) do e.multi = true end end
            if #l == 1 or not known then
                for _, e in ipairs(l) do keep[e] = true end
            else
                keep[best or low] = true
            end
        end
        local list = {}
        for _, e in ipairs(byFac[fac]) do if keep[e] then list[#list + 1] = e end end
        byFac[fac] = list
    end
    table.sort(order)
    for _, fac in ipairs(order) do
        local my = mine[fac]
        out[#out + 1] = { text = GOLD .. fac .. "|r" .. (my and (GREY .. "  you: " .. (STANDING[my] or _G["FACTION_STANDING_LABEL" .. my] or my) .. "|r") or "") }
        local list = byFac[fac]
        table.sort(list, function(a, b)
            if a.g[4] ~= b.g[4] then return a.g[4] < b.g[4] end
            local oa, ob = SLOT_ORDER[a.loc] or 99, SLOT_ORDER[b.loc] or 99
            if oa ~= ob then return oa < ob end
            return a.g[1] < b.g[1]
        end)
        for _, e in ipairs(list) do
            local g = e.g
            local need = g[4] > 0 and STANDING[g[4]] or nil
            local can = need and my and my >= g[4]
            -- your standing unread (its header is collapsed in the reputation window, or you've never met them): grey,
            -- not orange; "not high enough" would be a guess (Sol 12-07)
            local req = need and ((can and GREEN or my and ORANGE or GREY) .. need .. "|r") or (GREY .. (fac == "PvP" and "PvP vendor" or "standing not measured yet") .. "|r")
            local shown, link = ItemText({ g[1], e.loc, g[2], 0 })
            if e.multi then shown = shown .. GREY .. " (level " .. (e.req or "?") .. ")|r" end
            local tick = Owned(g[1]) and (GREEN .. "+|r") or (GREY .. "-|r")
            out[#out + 1] = { link = link, text = ("   %s %s%-9s|r %s  %s  %s%s|r"):format(tick, GREY, SLOT[e.loc] or "", shown, req,
                GREY, table.concat(e.vendors, " / ")) }
        end
    end
end

----------------------------------------------------------------------
-- BiS: per slot, the best piece you can get anywhere (set pieces, vendor gear, dungeon drops, quest rewards; raid boss
-- drops only from the raids WoW Forever has open, 12-17), measured against what you wear with VoidGear's own scorer
-- and weights (ForeverUI: F:Gain / F:Upgrades)
----------------------------------------------------------------------
local function Best(lvl, cls, side)
    local cand = {}   -- [slot] = { { gain, pct, id, link, where, qid }, ... }
    local function add(slot, c)
        if not slot then return end
        cand[slot] = cand[slot] or {}
        table.insert(cand[slot], c)
    end
    -- dungeon drops and quest rewards near your level (the same lists as the upgrade tabs)
    for _, kind in ipairs({ "dungeons", "quests" }) do
        for _, c in ipairs((F:Upgrades(kind, lvl)) or {}) do
            local where = c.where or ""
            if c.chance and c.chance > 0 then where = where .. (" %s%%"):format(c.chance >= 1 and math.floor(c.chance + 0.5) or ("%.1f"):format(c.chance)) end
            if c.steps then where = where .. (" (after %d quests, start: %s)"):format(c.steps, c.startTitle or "?") end
            add(c.slot, { gain = c.gain, pct = c.pct, id = c.id, link = c.link, where = where, qid = c.startQid or c.qid })
        end
    end
    -- set pieces (not raid) and vendor gear
    for _, set in ipairs((_G.VoidQuest and VoidQuest.ForeverGearSets) or {}) do
        local raid = set[4] == "raid" or RAID_TIER[set[5]]
        if not raid and ForMe(set, cls, side) then
            for _, p in ipairs(set[7]) do
                local g = F:Gain(p[1], lvl)
                if g then
                    local src, qid
                    for i = 5, #p do
                        local t, q = Source(p[i], side)
                        if t and p[i]:sub(1, 2) ~= "b|" then src, qid = src or t, qid or q end
                    end
                    add(g.slot, { gain = g.gain, pct = g.pct, id = p[1], where = set[2] .. (src and (" - " .. src) or ""), qid = qid })
                end
            end
        end
    end
    for _, gv in ipairs((_G.VoidQuest and VoidQuest.ForeverVendorGear) or {}) do
        local fac, vendors = VendorFor(gv, side)
        if fac then
            local g = F:Gain(gv[1], lvl)
            if g then
                local need = gv[4] > 0 and (" " .. STANDING[gv[4]]) or ""
                add(g.slot, { gain = g.gain, pct = g.pct, id = gv[1], where = vendors[1] .. " (" .. fac .. need .. ")" })
            end
        end
    end
    for _, list in pairs(cand) do table.sort(list, function(a, b) return a.gain > b.gain end) end
    return cand
end
S.Best = Best   -- the Plan tab (ForeverPlan.lua): Fill best and the slot picker

local function BisLines(out, side, cls)
    local lvl = UnitLevel("player") or 60
    local cand = Best(lvl, cls, side)
    local loading = F.IsLoading and F.IsLoading()
    local pairOf = { [11] = 12, [13] = 14 }   -- ring / trinket: both slots in one line pair
    local done = {}
    for _, slot in ipairs(F.GEAR_SLOTS or {}) do
        if not done[slot] then
            local slots = pairOf[slot] and { slot, pairOf[slot] } or { slot }
            local list = {}
            for _, s in ipairs(slots) do done[s] = true; for _, c in ipairs(cand[s] or {}) do list[#list + 1] = c end end
            -- rings / trinkets: a candidate's gain is over the WEAKER of your two, so your stronger one competes too
            -- (Sol 12-07: worn 100 + 10, candidates 60 and 50 listed both, though the 100 beats them)
            if #slots == 2 then
                local worn, weak = {}, nil
                for _, s in ipairs(slots) do
                    local sc, l = F:Wearing(s)
                    if l then worn[#worn + 1] = { s = s, sc = sc or 0, l = l } end
                    weak = math.min(weak or math.huge, l and (sc or 0) or 0)
                end
                for _, w in ipairs(worn) do
                    list[#list + 1] = { gain = w.sc - (weak or 0), key = "worn" .. w.s, id = GetInventoryItemID("player", w.s),
                        link = w.l, worn = true, where = "what you wear" }
                end
            end
            table.sort(list, function(a, b) return a.gain > b.gain end)
            -- one item once (a ring that beats both of yours shows once)
            local seen, shownN = {}, 0
            local name = (F.SLOT_NAME and F.SLOT_NAME[slot]) or ""
            for _, c in ipairs(list) do
                local key = c.key or c.id
                if key and not seen[key] and shownN < #slots then
                    seen[key] = true
                    shownN = shownN + 1
                    local link = c.link or select(2, GetItemInfo(c.id)) or ("item:" .. c.id)
                    local up = c.worn and "" or c.pct and (c.pct > 500 and "+500%+" or ("+%d%%"):format(c.pct)) or "new"
                    out[#out + 1] = { link = link, qid = c.qid,
                        hint = c.qid and ("Click: the way to " .. QuestTitle(c.qid) .. " (VoidQuest)") or nil,
                        text = ("%s%-9s|r %s%5s|r %s  %s%s|r"):format(GREY, name, GREEN, up, link, GREY, c.where or "") }
                end
            end
            if shownN == 0 then   -- nothing beats it: what you wear (a single slot; both rings / trinkets come in above)
                for _, s in ipairs(slots) do
                    local _, worn = F:Wearing(s)
                    out[#out + 1] = { link = worn, text = ("%s%-9s|r %s%5s|r %s  %s|r"):format(GREY, name, GREEN, "", worn or (GREY .. "(empty)|r"),
                        GREY .. "what you wear is the best VoidGear knows of") }
                end
            end
        end
    end
    if loading then table.insert(out, 1, { text = GREY .. "Loading item data... the list fills in as it arrives.|r" }) end
end

S.TABS = { { "bis", "BiS" }, { "tier", "Tier sets" }, { "pvp", "PvP" }, { "rep", "Reputation" }, { "crafted", "Crafted" }, { "other", "Other" } }
S.NOTE = {
    -- one line each: a second line ran into the list (12-06)
    bis = "Per slot, the best piece you can get (open raids too), scored like your upgrades.  Click a quest for the way.",
    tier = "T0 drops in dungeons, T0.5 is a quest chain, the rest are raids.  + = you have it.  Click a quest for the way.",
    pvp = "PvP sets for your class, armor type and faction, then the PvP vendors' other gear.  + = you have it.",
    rep = "Reputation vendor gear you can wear, by faction. Green = your standing is high enough.  + = you have it.",
    crafted = "Crafted sets you can wear, and the profession that makes them.  + = you have it.",
    other = "Other sets you can wear: dungeon, quest and world drops; Zul'Gurub and Ahn'Qiraj (raids).",
}

-- The rows for one sub-tab: { text, link, hint, qid }
function S.Lines(sub)
    local all = _G.VoidQuest and VoidQuest.ForeverGearSets
    if not all then
        return { { text = GREY .. "Install VoidQuest: it has the gear set data (where each piece comes from).|r" } }
    end
    local cls, side = Me()
    local out = {}
    if sub == "bis" then
        BisLines(out, side, cls)
        return out
    elseif sub == "rep" then
        RepLines(out, side, false)
        if #out == 0 then out[1] = { text = GREY .. "No reputation gear you can wear.|r" } end
        return out
    end
    if sub == "tier" then
        for _, tier in ipairs(TIER_ORDER) do
            local first = true
            for _, set in ipairs(all) do
                if set[4] == "tier" and set[5] == tier and ForMe(set, cls, side) then
                    if first then
                        out[#out + 1] = { text = GOLD .. TIER_NAME[tier] .. "|r" .. (RAID_TIER[tier] and (GREY .. "  (raid)|r") or "") }
                        first = false
                    end
                    SetLines(out, set, cls, side, { raid = RAID_TIER[tier], t05 = tier == "T0.5" })
                end
            end
        end
    else
        local cats = sub == "other" and { dungeon = true, quest = true, world = true, vendor = true, raid = true } or { [sub] = true }
        for _, set in ipairs(all) do
            if cats[set[4]] and ForMe(set, cls, side, sub == "pvp") then SetLines(out, set, cls, side, { raid = set[4] == "raid" }) end
        end
        if sub == "pvp" then RepLines(out, side, true) end   -- the PvP vendors' single pieces, under the sets
    end
    if #out == 0 then out[1] = { text = GREY .. "No sets here for your class.|r" } end
    return out
end
