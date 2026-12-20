-- VoidGear ForeverPlan -- the Plan tab on WoW Forever: a gear planner (the user, 2026-12-17: "wowhead has a gear
-- planner, how do we get our voidgear to be just as good", then "yes build it").
--
-- One character sheet per plan: a slot list where each slot holds the piece you plan to wear there.
--   * Click a slot: every piece VoidGear knows for it (dungeon drops, open raids' boss drops, quest rewards, set pieces,
--     vendor gear, your bags, what you wear), scored with your class's weights, best first. Click one to plan it.
--   * Drop an item on a slot (from your bags or character window). Right-click a slot: empty it.
--   * Fill best: the best piece you can get at your level in every slot (the BiS tab's search). From worn: start from
--     what you wear. Several plans per character (dungeons, raid, PvP...).
--   * Totals: the plan's stats and set bonuses next to what you wear, from the same reads the scorer uses.
-- Saved per character: VoidGearCharDB.plans = { cur = n, list = { { name, items = { [slot] = { link, where, qid } } } } }.
if (select(4, GetBuildInfo()) or 0) >= 100000 then return end   -- WoW Forever only

local VG = VoidGear
local F = VG.ForeverUI
if not F then return end
local P = {}
VG.ForeverPlan = P

local GetItemInfo = C_Item.GetItemInfo
local GetItemInfoInstant = C_Item.GetItemInfoInstant
local GREY, GREEN, GOLD, ORANGE, RED = "|cff9a9aa6", "|cff66ff66", "|cffffd200", "|cffff8800", "|cffff5555"
local FONT = "Fonts\\FRIZQT__.TTF"

----------------------------------------------------------------------
-- Saved plans
----------------------------------------------------------------------
local function DB()
    VoidGearCharDB = VoidGearCharDB or {}
    local d = VoidGearCharDB
    if type(d.plans) ~= "table" then d.plans = { cur = 1, list = {} } end
    if #d.plans.list == 0 then d.plans.list[1] = { name = "Plan 1", items = {} } end
    if not d.plans.list[d.plans.cur] then d.plans.cur = 1 end
    return d.plans
end
local function Cur()
    local d = DB()
    local p = d.list[d.cur]
    p.items = p.items or {}
    return p
end

----------------------------------------------------------------------
-- Slot rules
----------------------------------------------------------------------
local PAIR = { [11] = 12, [12] = 11, [13] = 14, [14] = 13 }
local function Loc(link) return link and select(4, GetItemInfoInstant(link)) end
local function IdOf(link) return link and (GetItemInfoInstant(link)) end

-- Can this piece go in this slot, for you? (your class can wear it; a second one-hander only with dual wield)
local function Fits(link, slot)
    local id = IdOf(link)
    if not (id and F.CanWear and F.CanWear(id)) then return false end
    local loc = Loc(link)
    local dw = F.CanDualWield and F.CanDualWield()
    if loc == "INVTYPE_WEAPONOFFHAND" then return slot == 17 and dw end
    if loc == "INVTYPE_WEAPON" and slot == 17 then return dw end
    for _, s in ipairs((F.SLOTS and F.SLOTS[loc]) or {}) do if s == slot then return true end end
    return false
end
-- the slot a piece dropped on `slot` really goes in: that slot if it fits, else the first one it fits
local function SlotFor(link, slot)
    if slot and Fits(link, slot) then return slot end
    for _, s in ipairs(F.GEAR_SLOTS or {}) do if Fits(link, s) then return s end end
end

-- "Unique" / "Unique-Equipped" on its tooltip: one per character (two of them can't fill both ring / trinket slots)
local function IsUnique(link)
    local tt = link and C_TooltipInfo and C_TooltipInfo.GetHyperlink and C_TooltipInfo.GetHyperlink(link)
    for _, l in ipairs((tt and tt.lines) or {}) do
        local t = l.leftText
        if type(t) == "string" and not (issecretvalue and issecretvalue(t)) and t:find("^Unique") then return true end
    end
    return false
end
-- the item version a link stands for: its id and random suffix ("of the Monkey"), without the enchant
local function Variant(link)
    local s = link and (link:match("|H(item:[^|]+)|h") or link:match("(item:[%-%d:]+)")) or nil
    return s and s:gsub("^(item:%d+):%d*", "%1:") or link
end

-- put a piece in the plan; a two-hander empties the off hand, an off-hand piece takes a two-hander out.
-- false if a Unique ring / trinket is already in the other slot (Codex Sol 12-17: an impossible plan)
local function Put(slot, link, where, qid)
    local items = Cur().items
    local other = PAIR[slot] and items[PAIR[slot]]
    if other and other.link and IdOf(other.link) == IdOf(link) and IsUnique(link) then
        VG:Print("That one is Unique: your plan already has it in the other slot.")
        return false
    end
    items[slot] = { link = link, where = where, qid = qid }
    if slot == 16 and Loc(link) == "INVTYPE_2HWEAPON" then items[17] = nil end
    if slot == 17 and items[16] and Loc(items[16].link) == "INVTYPE_2HWEAPON" then items[16] = nil end
    return true
end

local function Owned(link)
    local id = IdOf(link)
    if not id then return false end
    if IsEquippedItem and IsEquippedItem(id) then return true end
    local n = (C_Item.GetItemCount and C_Item.GetItemCount(id, true)) or 0
    return (n or 0) > 0
end

----------------------------------------------------------------------
-- Stats: the raw numbers the scorer reads (its item stats plus the Classic "Equip: +X" lines it adds), so the plan's
-- totals and its score always agree
----------------------------------------------------------------------
local SKIP = { DPS = true, WandDPS = true, WeaponDPS = true, Effects = true }   -- per weapon, not a total
local function RawStats(link, out)
    local Sc = VG.Scorer
    if not (Sc and Sc.ScoreLink and link) then return end
    local w, primary = F.Context()
    local ok, _, _, stats, ed = pcall(Sc.ScoreLink, Sc, link, w, primary)
    if not (ok and stats) then return end
    local map, have = Sc.STAT_KEY_MAP or {}, {}
    for k, v in pairs(stats) do
        local n = map[k]
        if n and type(v) == "number" then have[n] = (have[n] or 0) + v end
    end
    for n, v in pairs(have) do if not SKIP[n] then out[n] = (out[n] or 0) + v end end
    -- an "Equip: +24 Attack Power" line GetItemStats already lists is counted once (as ScoreLink does)
    for key, amt in pairs((ed and ed.classicStat) or {}) do
        local add = amt - math.min(have[key] or 0, amt)
        if add ~= 0 and not SKIP[key] then out[key] = (out[key] or 0) + add end
    end
end

-- a set of slot -> link: its score (pieces + the set bonuses they turn on), stat totals, set counts
local function Sum(links)
    local total, stats, counts = 0, {}, {}
    for _, link in pairs(links) do
        total = total + (F.Score(link) or 0)
        RawStats(link, stats)
        local sid = F.SetOf(IdOf(link))
        if sid then counts[sid] = (counts[sid] or 0) + 1 end
    end
    local w, primary = F.Context()
    for sid, n in pairs(counts) do
        local set = VG.FOREVER_SETS and VG.FOREVER_SETS[sid]
        for _, b in ipairs((set and set[3]) or {}) do
            if n >= b[1] then total = total + ((F.BonusValue(b[2], w, primary)) or 0) end
        end
    end
    return total, stats, counts
end

local function WornLinks()
    local out = {}
    for _, s in ipairs(F.GEAR_SLOTS or {}) do
        local l = GetInventoryItemLink("player", s)
        if l then out[s] = l end
    end
    return out
end
local function PlanLinks()
    local out = {}
    for s, e in pairs(Cur().items) do if e.link then out[s] = e.link end end
    return out
end

----------------------------------------------------------------------
-- Candidates: everything VoidGear's BiS search knows (F.all: better than what you wear or not), plus your bags
----------------------------------------------------------------------
local function Search(all)
    local S = VG.ForeverSetsUI
    if not (S and S.Best) then return {} end
    local cls = UnitClass("player") or ""
    local fac = UnitFactionGroup("player")
    local side = fac == "Horde" and "H" or fac == "Alliance" and "A" or ""
    F.all = all and true or nil
    local ok, cand = pcall(S.Best, UnitLevel("player") or 1, cls, side)
    F.all = nil
    return ok and cand or {}
end

local function BagLinks()
    local out = {}
    if not (C_Container and C_Container.GetContainerNumSlots) then return out end
    for bag = 0, 4 do
        for i = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local l = C_Container.GetContainerItemLink(bag, i)
            if l and Loc(l) and Loc(l) ~= "" then out[#out + 1] = l end
        end
    end
    return out
end

-- every piece for one slot, best first: { link, score, where, qid }
local function Pool(slot)
    local seen, out = {}, {}
    local function add(link, where, qid)
        -- one row per item version: a green's random suffixes are different items (Codex Sol 12-17)
        local key = Variant(link)
        if not key or seen[key] or not Fits(link, slot) then return end
        seen[key] = true
        out[#out + 1] = { link = link, score = F.Score(link) or 0, where = where, qid = qid }
    end
    local worn = GetInventoryItemLink("player", slot)
    if worn then add(worn, "what you wear") end
    local pair = PAIR[slot] and GetInventoryItemLink("player", PAIR[slot])
    if pair then add(pair, "what you wear") end
    for _, l in ipairs(BagLinks()) do add(l, "in your bags") end
    for _, list in pairs(Search(true)) do
        for _, c in ipairs(list) do
            local link = c.link or select(2, GetItemInfo(c.id))
            if link then add(link, c.where, c.qid) end
        end
    end
    table.sort(out, function(a, b) return a.score > b.score end)
    return out
end

-- Fill best: per slot the best piece the BiS search finds at your level, else what you wear there
local function FillBest()
    local cand = Search(false)
    local items = Cur().items
    wipe(items)
    -- the first usable entry; `first` (rings / trinkets) = the piece already picked for the other slot: that entry is
    -- skipped, and another copy of the same item only counts if it isn't Unique and you have two (Codex Sol 12-17: two
    -- worn copies of a plain ring left one slot empty)
    local function top(list, first)
        for _, c in ipairs(list or {}) do
            local link = c.link or select(2, GetItemInfo(c.id))
            local ok = link and c ~= (first and first.entry)
            if ok and first and IdOf(link) == IdOf(first.link) then
                local n = (C_Item.GetItemCount and C_Item.GetItemCount(IdOf(link), true)) or 0
                ok = not IsUnique(link) and n >= 2
            end
            if ok then return { link = link, where = c.where, qid = c.qid, entry = c } end
        end
    end
    for _, s in ipairs(F.GEAR_SLOTS or {}) do
        if not PAIR[s] or s < PAIR[s] then
            if PAIR[s] then
                -- rings / trinkets: the two best of the candidates for either slot and the two you wear, by score
                local list = {}
                for _, q in ipairs({ s, PAIR[s] }) do
                    for _, c in ipairs(cand[q] or {}) do list[#list + 1] = c end
                    local l = GetInventoryItemLink("player", q)
                    if l then list[#list + 1] = { link = l, where = "what you wear" } end
                end
                for _, c in ipairs(list) do c.sc = F.Score(c.link or select(2, GetItemInfo(c.id))) or 0 end
                table.sort(list, function(a, b) return a.sc > b.sc end)
                local a = top(list)
                local b = a and top(list, a)
                if a then a.entry = nil; items[s] = a end
                if b then b.entry = nil; items[PAIR[s]] = b end
            else
                local e = top(cand[s])
                if e then e.entry = nil end
                if not e then
                    local l = GetInventoryItemLink("player", s)
                    e = l and { link = l, where = "what you wear" } or nil
                end
                if e and not (s == 17 and items[16] and Loc(items[16].link) == "INVTYPE_2HWEAPON") then
                    items[s] = e
                end
            end
        end
    end
end

----------------------------------------------------------------------
-- The rows
----------------------------------------------------------------------
local STAT_NAME = { Stamina = "Stamina", Strength = "Strength", Agility = "Agility", Intellect = "Intellect",
    Spirit = "Spirit", Armor = "Armor", AttackPower = "Attack power", RangedAttackPower = "Ranged AP",
    CritPct = "Crit %", HitPct = "Hit %", SpellPower = "Spell power", Healing = "Healing", SchoolPower = "School spell dmg",
    SpellCritPct = "Spell crit %", SpellHitPct = "Spell hit %", MP5 = "Mana per 5", HP5 = "Health per 5",
    Defense = "Defense", DodgePct = "Dodge %", ParryPct = "Parry %", BlockPct = "Block %", BlockValue = "Block value",
    WeaponSkill = "Weapon skill" }
local STAT_ORDER = { "Stamina", "Strength", "Agility", "Intellect", "Spirit", "Armor", "AttackPower", "RangedAttackPower",
    "CritPct", "HitPct", "SpellPower", "Healing", "SchoolPower", "SpellCritPct", "SpellHitPct", "MP5", "HP5", "Defense",
    "DodgePct", "ParryPct", "BlockPct", "BlockValue", "WeaponSkill" }

local function Num(v)
    if math.abs(v - math.floor(v + 0.5)) < 0.05 then return ("%d"):format(math.floor(v + 0.5)) end
    return ("%.1f"):format(v)
end
local function Diff(v)
    if math.abs(v) < 0.05 then return "" end
    return (v > 0 and GREEN .. " +" or RED .. " ") .. Num(v) .. "|r"
end

P.picking = nil   -- the slot whose picker is open, or nil

local function Refresh() F:Refresh() end

local function PickerLines(slot)
    local name = (F.SLOT_NAME and F.SLOT_NAME[slot]) or "?"
    local lines = {
        { text = GOLD .. "<< Back to the plan|r", onClick = function() P.picking = nil; Refresh() end },
        { text = GREY .. "Empty this slot|r", onClick = function() Cur().items[slot] = nil; P.picking = nil; Refresh() end },
    }
    local worn = GetInventoryItemLink("player", slot)
    local wornScore = worn and F.Score(worn) or 0
    local list = Pool(slot)
    for i = 1, math.min(40, #list) do
        local c = list[i]
        local d = c.score - wornScore
        local pct = wornScore > 0 and math.floor(d / wornScore * 100 + 0.5) or nil
        local vs = pct and ((pct >= 0 and GREEN .. "+" or RED) .. (pct > 500 and "500+" or pct) .. "%|r") or GREEN .. "new|r"
        lines[#lines + 1] = { link = c.link,
            hint = "Click: put it in your plan's " .. name .. " slot",
            onClick = function() if Put(slot, c.link, c.where, c.qid) then P.picking = nil end; Refresh() end,
            text = ("%s%6s|r %5s  %s  %s%s|r"):format(GOLD, Num(c.score), vs, c.link, GREY, c.where or "") }
    end
    if #list == 0 then
        lines[#lines + 1] = { text = GREY .. ((F.IsLoading and F.IsLoading()) and "Loading item data..." or
            "Nothing VoidGear knows of fits this slot for you. Drop an item on the slot in your plan.") .. "|r" }
    end
    local note = ("%s: every piece VoidGear knows for it at your level, best first (your class's weights; %% = vs what you wear). Click one."):format(name)
    return lines, note
end

local function PlanLines()
    local plan = Cur()
    local lines = {}
    for _, slot in ipairs(F.GEAR_SLOTS or {}) do
        local e = plan.items[slot]
        local name = (F.SLOT_NAME and F.SLOT_NAME[slot]) or ""
        local worn = GetInventoryItemLink("player", slot)
        local row = { hint = "Click: pick from every piece VoidGear knows for this slot. Right-click: empty it. Drop an item here to put it in." }
        row.onClick = function(button)
            if button == "RightButton" then plan.items[slot] = nil else P.picking = slot end
            Refresh()
        end
        row.onDrop = function(_, link)
            if not link then return end
            local s = SlotFor(link, slot)
            if s then
                Put(s, link, Owned(link) and "you have it" or nil)
            else
                VG:Print("That can't go in your plan: your class can't wear it (or it isn't gear).")
            end
            Refresh()
        end
        if e and e.link then
            row.link = e.link
            local sc = F.Score(e.link) or 0
            local wsc = worn and F.Score(worn) or 0
            local mark = (worn and IdOf(worn) == IdOf(e.link)) and (GREY .. "worn|r")
                or (Owned(e.link) and (GREEN .. "have|r") or (ORANGE .. "need|r"))
            row.qid = e.qid
            row.text = ("%s%-9s|r %s %s  %s%s|r%s  %s%s|r"):format(GREY, name, mark, e.link, GOLD, Num(sc), Diff(sc - wsc),
                GREY, e.where or "")
        elseif slot == 17 and plan.items[16] and Loc(plan.items[16].link) == "INVTYPE_2HWEAPON" then
            row.text = ("%s%-9s|r %s(two-hander in the main hand)|r"):format(GREY, name, GREY)
        else
            row.text = ("%s%-9s|r %s(empty: click to pick, or drop an item here)|r"):format(GREY, name, GREY)
        end
        lines[#lines + 1] = row
    end

    -- totals: the plan against what you wear
    local pScore, pStats, pSets = Sum(PlanLinks())
    local wScore, wStats, wSets = Sum(WornLinks())
    local pct = wScore > 0 and math.floor((pScore - wScore) / wScore * 100 + 0.5) or nil
    -- the score on top: below the 17 slots it was cut off by the window's edge (seen 2026-12-20)
    table.insert(lines, 1, { text = ("%sScore|r %s%s|r  %s(what you wear: %s)|r%s"):format(GOLD, GOLD, Num(pScore), GREY, Num(wScore),
        pct and ((pct >= 0 and GREEN .. "  +" or RED .. "  ") .. pct .. "%|r") or "") })
    lines[#lines + 1] = { text = " " }
    local shown, keys = {}, {}
    for _, k in ipairs(STAT_ORDER) do keys[#keys + 1] = k; shown[k] = true end
    local extra = {}
    for k in pairs(pStats) do if not shown[k] then extra[#extra + 1] = k end end
    for k in pairs(wStats) do if not shown[k] and not pStats[k] then extra[#extra + 1] = k end end
    table.sort(extra)
    for _, k in ipairs(extra) do keys[#keys + 1] = k end
    local cells = {}
    for _, k in ipairs(keys) do
        local pv, wv = pStats[k] or 0, wStats[k] or 0
        if pv ~= 0 or wv ~= 0 then
            cells[#cells + 1] = ("%s%s|r %s%s"):format(GREY, STAT_NAME[k] or k, Num(pv), Diff(pv - wv))
        end
    end
    for i = 1, #cells, 4 do
        lines[#lines + 1] = { text = "   " .. table.concat({ cells[i], cells[i + 1], cells[i + 2], cells[i + 3] }, "     ") }
    end
    -- set bonuses the plan has pieces of: which are on (green), and what you wear has of that set
    local sids = {}
    for sid in pairs(pSets) do sids[#sids + 1] = sid end
    table.sort(sids, function(a, b) return (pSets[a] or 0) > (pSets[b] or 0) end)
    for _, sid in ipairs(sids) do
        local set = VG.FOREVER_SETS and VG.FOREVER_SETS[sid]
        if set then
            local n, parts = pSets[sid], {}
            for _, b in ipairs(set[3] or {}) do
                local on = n >= b[1]
                parts[#parts + 1] = (on and GREEN or GREY) .. b[1] .. ": " .. (b[2] or ""):gsub("%.$", "") .. "|r"
            end
            lines[#lines + 1] = { text = ("   %s%s|r %d/%d %s(you wear %d)|r  %s"):format(GOLD, set[1] or "?", n, #(set[2] or {}),
                GREY, wSets[sid] or 0, table.concat(parts, "  ")) }
        end
    end
    local note = "Click a slot to pick a piece, or drop an item on it. Right-click empties it."
    return lines, note
end

function P.Lines()
    if P.picking then return PickerLines(P.picking) end
    return PlanLines()
end
P._FillBestForTest = FillBest   -- tools/cmd/vgear-plan-test

----------------------------------------------------------------------
-- The button bar (where the Gear sets tab has its tabs)
----------------------------------------------------------------------
local bar
local function Btn(parent, label, w, x, tipText, fn)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w, 20)
    b:SetPoint("TOPLEFT", x, 0)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints()
    b.bg:SetColorTexture(0.1, 0.1, 0.12, 1)
    b.text = b:CreateFontString(nil, "OVERLAY")
    b.text:SetFont(FONT, 10, "OUTLINE")
    b.text:SetPoint("CENTER")
    b.text:SetText(label)
    b:SetScript("OnEnter", function(self)
        self.bg:SetColorTexture(0, 0.3, 0.45, 1)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(label, 1, 1, 1)
        GameTooltip:AddLine(tipText, 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function(self) self.bg:SetColorTexture(0.1, 0.1, 0.12, 1); GameTooltip:Hide() end)
    b:SetScript("OnClick", function() fn(); Refresh() end)
    return b
end

StaticPopupDialogs["VOIDGEAR_PLAN_NAME"] = {
    text = "Name this plan:", button1 = ACCEPT or "Accept", button2 = CANCEL or "Cancel", hasEditBox = true,
    timeout = 0, whileDead = true, hideOnEscape = true,
    -- data = the plan it was opened for (switching plans meanwhile can't rename another; Codex Sol 12-17)
    OnShow = function(self, data)
        local eb = self.editBox or self.EditBox
        if eb then eb:SetText((data and data.name) or ""); eb:HighlightText() end
    end,
    OnAccept = function(self, data)
        local eb = self.editBox or self.EditBox
        local t = eb and eb:GetText() or ""
        t = t:gsub("^%s+", ""):gsub("%s+$", "")
        if t ~= "" and data then data.name = t:sub(1, 30) end
        Refresh()
    end,
    EditBoxOnEnterPressed = function(self)
        local p = self:GetParent()
        StaticPopupDialogs["VOIDGEAR_PLAN_NAME"].OnAccept(p, p.data)
        p:Hide()
    end,
}
StaticPopupDialogs["VOIDGEAR_PLAN_DELETE"] = {
    text = "Delete the plan \"%s\"?", button1 = YES or "Yes", button2 = NO or "No",
    timeout = 0, whileDead = true, hideOnEscape = true,
    OnAccept = function(_, data)
        local d = DB()
        for i, p in ipairs(d.list) do
            if p == data then
                table.remove(d.list, i)
                if d.cur > i or d.cur > #d.list then d.cur = math.max(1, d.cur - 1) end
                break
            end
        end
        DB()
        Refresh()
    end,
}

local function Build(panel)
    bar = CreateFrame("Frame", nil, panel)
    bar:SetPoint("TOPLEFT", 14, -62)
    bar:SetSize(650, 20)
    local function step(d)
        local db = DB()
        db.cur = ((db.cur - 1 + d) % #db.list) + 1
        P.picking = nil
    end
    Btn(bar, "<", 20, 0, "The previous plan.", function() step(-1) end)
    bar.name = bar:CreateFontString(nil, "OVERLAY")
    bar.name:SetFont(FONT, 11, "OUTLINE")
    bar.name:SetPoint("LEFT", 24, 0)
    bar.name:SetWidth(132)
    bar.name:SetJustifyH("CENTER")
    bar.name:SetWordWrap(false)
    Btn(bar, ">", 20, 160, "The next plan.", function() step(1) end)
    local x = 188
    for _, b in ipairs({
        { "New", 44, "A new, empty plan (keep one for dungeons, one for raids, one for PvP...).", function()
            local db = DB()
            db.list[#db.list + 1] = { name = "Plan " .. (#db.list + 1), items = {} }
            db.cur = #db.list
            P.picking = nil
        end },
        { "Rename", 58, "Give this plan a name.", function() StaticPopup_Show("VOIDGEAR_PLAN_NAME", nil, nil, Cur()) end },
        { "Delete", 52, "Delete this plan.", function()
            if #DB().list <= 1 then wipe(Cur().items) return end   -- the last one: just empty it
            StaticPopup_Show("VOIDGEAR_PLAN_DELETE", Cur().name or "", nil, Cur())
        end },
        { "From worn", 76, "Start this plan from what you wear now.", function()
            local items = Cur().items
            wipe(items)
            for s, l in pairs(WornLinks()) do items[s] = { link = l, where = "what you wear" } end
            P.picking = nil
        end },
        { "Fill best", 70, "Every slot: the best piece you can get at your level (dungeon drops, open raids, quests, sets, vendors), or what you wear where nothing beats it.", function()
            FillBest()
            P.picking = nil
        end },
        { "Clear", 50, "Empty every slot of this plan.", function() wipe(Cur().items); P.picking = nil end },
    }) do
        Btn(bar, b[1], b[2], x, b[3], b[4])
        x = x + b[2] + 4
    end
end

function P.ShowBar(panel, shown)
    if not shown then
        if bar then bar:Hide() end
        return
    end
    if not bar then Build(panel) end
    local db = DB()
    bar.name:SetText(("%s |cff9a9aa6(%d/%d)|r"):format(Cur().name or "Plan", db.cur, #db.list))
    bar:Show()
end
