local addonName, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Look: "Moonwell watch". Deep teal night, moon silver and mint, a rail
-- of raids on the left like the Watchers' prison registers. Title font:
-- Marcellus (SIL Open Font License, see Media\Fonts).
----------------------------------------------------------------------

local MEDIA = "Interface\\AddOns\\" .. addonName .. "\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local TITLE_FONT = MEDIA .. "Fonts\\Marcellus-Regular.ttf"
local BODY_FONT = STANDARD_TEXT_FONT

local C = {
    bg = { 0.031, 0.067, 0.078, 0.97 },
    rail = { 0.016, 0.043, 0.051, 1.0 },
    card = { 0.067, 0.133, 0.145, 0.72 },
    cardBorder = { 0.20, 0.36, 0.38, 0.65 },
    border = { 0.45, 0.92, 0.80, 0.55 },
    silver = { 0.86, 0.93, 0.95, 1.0 },
    text = { 0.80, 0.88, 0.89, 1.0 },
    muted = { 0.52, 0.64, 0.66, 1.0 },
    mint = { 0.45, 0.92, 0.80, 1.0 },
    moon = { 0.70, 0.64, 0.98, 1.0 },
    ok = { 0.45, 0.90, 0.55, 1.0 },
    warn = { 1.0, 0.74, 0.36, 1.0 },
    bad = { 0.95, 0.45, 0.45, 1.0 },
    selected = { 0.45, 0.92, 0.80, 0.14 },
    hover = { 1, 1, 1, 0.05 },
}
ns.COLORS = C

local WIDTH, HEIGHT = 820, 590
local RAIL_W = 176
local CONTENT_W = WIDTH - RAIL_W - 44

local ICON_OK = "Interface\\RaidFrame\\ReadyCheck-Ready"
local ICON_NO = "Interface\\RaidFrame\\ReadyCheck-NotReady"
local ICON_WAIT = "Interface\\RaidFrame\\ReadyCheck-Waiting"

local frame, rail, scroll, child, thumb, textLayer
local railButtons = {}
local page = "barrow"

local function Hex(c)
    return string.format("|cff%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255)
end
ns.Hex = Hex

-- SetFont returns false (or errors) when a font file can't be loaded:
-- the game's font is used then.
local themed = setmetatable({}, { __mode = "k" })
local function SetFont(fs, size, title)
    local ok, done = pcall(fs.SetFont, fs, title and TITLE_FONT or BODY_FONT, size, "")
    if not ok or done == false then
        fs:SetFont(BODY_FONT, size, "")
    elseif title then
        themed[fs] = true
    end
end

-- The game loads an addon font file in the background the first time it
-- is used: a text written before the file is ready can stay empty until
-- /reload. The font is loaded at once in a hidden text, and every title
-- text is switched to the game's font and back a moment after the window
-- opens: this switch makes the game draw it (same fix as the other
-- Aipickk addons, tested in game on 11 December 2026).
do
    local holder = CreateFrame("Frame", nil, UIParent)
    holder:SetSize(1, 1)
    holder:SetPoint("BOTTOMRIGHT", UIParent, "TOPLEFT", -200, 200)
    local fs = holder:CreateFontString(nil, "ARTWORK")
    local ok, done = pcall(fs.SetFont, fs, TITLE_FONT, 12, "")
    if ok and done ~= false then
        fs:SetText("Aa Éé 0123")
    end
end

local function Redraw()
    for fs in pairs(themed) do
        local font, size, flags = fs:GetFont()
        if font and size then
            pcall(fs.SetFont, fs, STANDARD_TEXT_FONT, size, "")
            pcall(fs.SetFont, fs, font, size, flags or "")
        end
    end
end

local function RedrawBurst()
    C_Timer.After(0.5, Redraw)
    C_Timer.After(2, Redraw)
    C_Timer.After(5, Redraw)
end

local function Backdrop(f, bg, border)
    if not f.SetBackdrop then
        Mixin(f, BackdropTemplateMixin)
    end
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    f:SetBackdropColor(unpack(bg))
    f:SetBackdropBorderColor(unpack(border or bg))
end

local function NewText(parent, size, color, title, layer)
    local fs = parent:CreateFontString(nil, layer or "OVERLAY")
    SetFont(fs, size, title)
    fs:SetTextColor(unpack(color or C.text))
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    fs:SetWordWrap(true)
    return fs
end

----------------------------------------------------------------------
-- Pools of widgets on the scroll child. Every refresh releases them all
-- and lays the page out again from the top.
----------------------------------------------------------------------

local pools = {}
local function Pool(kind, create)
    pools[kind] = pools[kind] or { free = {}, used = {}, create = create }
    return pools[kind]
end

local function Acquire(kind, create)
    local p = Pool(kind, create)
    local w = table.remove(p.free) or p.create()
    p.used[#p.used + 1] = w
    w:ClearAllPoints()
    w:Show()
    return w
end

local function ReleaseAll()
    for _, p in pairs(pools) do
        for _, w in ipairs(p.used) do
            w:Hide()
            p.free[#p.free + 1] = w
        end
        wipe(p.used)
    end
end

-- Page texts live on a layer above the cards, so the card backgrounds
-- don't dim them.
local function NewLine()
    return NewText(textLayer, 12, C.text)
end

local function NewCard()
    local f = CreateFrame("Frame", nil, child, "BackdropTemplate")
    Backdrop(f, C.card, C.cardBorder)
    f:SetFrameLevel(child:GetFrameLevel() + 1)
    local bar = f:CreateTexture(nil, "ARTWORK")
    bar:SetColorTexture(unpack(C.mint))
    bar:SetPoint("TOPLEFT", 0, 0)
    bar:SetPoint("BOTTOMLEFT", 0, 0)
    bar:SetWidth(2)
    f.bar = bar
    return f
end

local function NewCheck()
    local f = CreateFrame("Frame", nil, child)
    f:SetFrameLevel(child:GetFrameLevel() + 3)
    f.icon = f:CreateTexture(nil, "OVERLAY")
    f.icon:SetSize(16, 16)
    f.icon:SetPoint("TOPLEFT", 0, 1)
    f.text = NewText(f, 12, C.text)
    f.text:SetPoint("TOPLEFT", 22, 0)
    return f
end

local function ItemTooltip(self)
    if not self.itemID then
        return
    end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetItemByID(self.itemID)
    if self.extra then
        GameTooltip:AddLine(" ")
        for _, line in ipairs(self.extra) do
            GameTooltip:AddLine(line, C.mint[1], C.mint[2], C.mint[3], true)
        end
    end
    GameTooltip:AddLine(L["SHIFT_LINK"], C.muted[1], C.muted[2], C.muted[3])
    GameTooltip:Show()
end

local function ItemClick(self)
    if self.itemID and IsModifiedClick("CHATLINK") then
        local link = ns.ItemLink(self.itemID)
        if link then
            if ChatEdit_InsertLink then
                ChatEdit_InsertLink(link)
            elseif ChatFrameUtil and ChatFrameUtil.InsertLink then
                ChatFrameUtil.InsertLink(link)
            end
        end
    end
end

local function NewItem()
    local b = CreateFrame("Button", nil, child)
    b:SetFrameLevel(child:GetFrameLevel() + 3)
    b:SetHeight(22)
    b.hl = b:CreateTexture(nil, "BACKGROUND")
    b.hl:SetAllPoints()
    b.hl:SetColorTexture(unpack(C.hover))
    b.hl:Hide()
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(18, 18)
    b.icon:SetPoint("LEFT", 2, 0)
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.check = b:CreateTexture(nil, "OVERLAY")
    b.check:SetSize(12, 12)
    b.check:SetPoint("BOTTOMRIGHT", b.icon, "BOTTOMRIGHT", 4, -3)
    b.check:SetTexture(ICON_OK)
    b.name = NewText(b, 12, C.text)
    b.name:SetPoint("LEFT", b.icon, "RIGHT", 6, 0)
    b.name:SetWordWrap(false)
    b.name:SetJustifyV("MIDDLE")
    b.sub = NewText(b, 10, C.muted)
    b.sub:SetPoint("RIGHT", -4, 0)
    b.sub:SetJustifyH("RIGHT")
    b.sub:SetJustifyV("MIDDLE")
    b.sub:SetWordWrap(false)
    b.name:SetPoint("RIGHT", b.sub, "LEFT", -6, 0)
    b:SetScript("OnEnter", function(self)
        self.hl:Show()
        ItemTooltip(self)
    end)
    b:SetScript("OnLeave", function(self)
        self.hl:Hide()
        GameTooltip:Hide()
    end)
    b:SetScript("OnClick", ItemClick)
    return b
end

local function NewPill()
    local b = CreateFrame("Button", nil, child, "BackdropTemplate")
    b:SetFrameLevel(child:GetFrameLevel() + 4)
    b:SetHeight(22)
    b.label = NewText(b, 11, C.text)
    b.label:SetPoint("CENTER")
    b.label:SetJustifyH("CENTER")
    b.label:SetJustifyV("MIDDLE")
    b.label:SetWordWrap(false)
    b:SetScript("OnEnter", function(self)
        if not self.on then
            self:SetBackdropColor(1, 1, 1, 0.08)
        end
        if self.tip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(self.tip, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function(self)
        if not self.on then
            self:SetBackdropColor(0, 0, 0, 0.25)
        end
        GameTooltip:Hide()
    end)
    return b
end

----------------------------------------------------------------------
-- Layout helpers
----------------------------------------------------------------------

local Y, cardStart, cardFrame
local PAD = 14

local function Gap(h)
    Y = Y + (h or 8)
end

local function BeginCard(accent)
    cardFrame = Acquire("card", NewCard)
    cardFrame:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -Y)
    cardFrame:SetWidth(CONTENT_W)
    cardFrame.bar:SetColorTexture(unpack(accent or C.mint))
    cardStart = Y
    Y = Y + PAD - 2
end

local function EndCard()
    Y = Y + PAD - 4
    cardFrame:SetHeight(Y - cardStart)
    cardFrame = nil
    Y = Y + 10
end

local function Line(text, size, color, opts)
    opts = opts or {}
    local fs = Acquire("line", NewLine)
    SetFont(fs, size or 12, opts.title)
    fs:SetTextColor(unpack(color or C.text))
    fs:SetJustifyH(opts.justify or "LEFT")
    local x = (opts.x or 0) + (cardFrame and PAD or 0)
    fs:SetPoint("TOPLEFT", child, "TOPLEFT", x, -Y)
    fs:SetWidth(opts.width or (CONTENT_W - x - (cardFrame and PAD or 0)))
    fs:SetText(text)
    local h = fs:GetStringHeight()
    if not opts.noAdvance then
        Y = Y + h + (opts.gap or 4)
    end
    return fs, h
end

local function Check(state, text, opts)
    opts = opts or {}
    local f = Acquire("check", NewCheck)
    local x = (opts.x or 0) + PAD
    f:SetPoint("TOPLEFT", child, "TOPLEFT", x, -Y)
    local w = CONTENT_W - x - PAD
    f:SetWidth(w)
    f.text:SetWidth(w - 22)
    f.icon:SetTexture(state == true and ICON_OK or state == "wait" and ICON_WAIT or ICON_NO)
    f.icon:SetDesaturated(state == nil)
    f.icon:SetAlpha(state == nil and 0.45 or 1)
    f.text:SetTextColor(unpack(opts.color or (state == true and C.muted or C.text)))
    f.text:SetText(text)
    local h = math.max(16, f.text:GetStringHeight())
    f:SetHeight(h)
    Y = Y + h + (opts.gap or 6)
    return f
end

local function Pill(text, x, w, on, onClick, tip)
    local b = Acquire("pill", NewPill)
    b:SetPoint("TOPLEFT", child, "TOPLEFT", x, -Y)
    if w ~= "auto" then
        b:SetWidth(w)
    end
    b.on = on
    b.tip = tip
    Backdrop(b, on and { C.mint[1], C.mint[2], C.mint[3], 0.22 } or { 0, 0, 0, 0.25 },
        on and C.border or C.cardBorder)
    b.label:SetText(text)
    b.label:SetTextColor(unpack(on and C.silver or C.text))
    if w == "auto" then
        b:SetWidth(math.ceil(b.label:GetStringWidth()) + 24)
    end
    b:SetScript("OnClick", onClick)
    return b
end

local function ItemRow(id, x, w, sub, extra)
    local b = Acquire("item", NewItem)
    b:SetPoint("TOPLEFT", child, "TOPLEFT", x, -Y)
    b:SetWidth(w)
    b.itemID = id
    b.extra = extra
    b.icon:SetTexture(ns.ItemIcon(id))
    b.icon:SetDesaturated(false)
    b.name:SetText(ns.ItemName(id))
    b.name:SetTextColor(ns.ItemQualityColor(id))
    b.sub:SetText(sub or "")
    b.check:SetShown(ns.Owned(id))
    return b
end

----------------------------------------------------------------------
-- Loot filter: can the player's class wear or wield it?
----------------------------------------------------------------------

local ARMOR = { [1] = "CLOTH", [2] = "LEATHER", [3] = "MAIL", [4] = "PLATE" }
local ARMOR_OK = {
    CLOTH = true,
    LEATHER = { WARRIOR = 1, PALADIN = 1, HUNTER = 1, ROGUE = 1, SHAMAN = 1, DRUID = 1 },
    MAIL = { WARRIOR = 1, PALADIN = 1, HUNTER = 1, SHAMAN = 1 },
    PLATE = { WARRIOR = 1, PALADIN = 1 },
}
-- Weapon subclasses (Enum.ItemWeaponSubclass) each class can use.
local WEAPONS = {
    WARRIOR = { [0]=1, [1]=1, [4]=1, [5]=1, [6]=1, [7]=1, [8]=1, [10]=1, [13]=1, [15]=1, [2]=1, [3]=1, [18]=1, [16]=1 },
    PALADIN = { [0]=1, [1]=1, [4]=1, [5]=1, [6]=1, [7]=1, [8]=1 },
    HUNTER = { [0]=1, [1]=1, [6]=1, [7]=1, [8]=1, [10]=1, [13]=1, [15]=1, [2]=1, [3]=1, [18]=1, [16]=1 },
    ROGUE = { [4]=1, [7]=1, [13]=1, [15]=1, [2]=1, [3]=1, [18]=1, [16]=1 },
    PRIEST = { [4]=1, [10]=1, [15]=1, [19]=1 },
    SHAMAN = { [0]=1, [1]=1, [4]=1, [5]=1, [10]=1, [13]=1, [15]=1 },
    MAGE = { [7]=1, [10]=1, [15]=1, [19]=1 },
    WARLOCK = { [7]=1, [10]=1, [15]=1, [19]=1 },
    DRUID = { [4]=1, [5]=1, [10]=1, [13]=1, [15]=1 },
}
local SHIELD_OK = { WARRIOR = 1, PALADIN = 1, SHAMAN = 1 }
-- Relics (Enum.ItemArmorSubclass): 7 Libram, 8 Idol, 9 Totem.
local RELIC_CLASS = { [7] = "PALADIN", [8] = "DRUID", [9] = "SHAMAN" }

local function Usable(id)
    local _, _, _, equipLoc, _, classID, subclassID = C_Item.GetItemInfoInstant(id)
    if not classID then
        return true
    end
    local class = ns.PlayerClass()
    if classID == 2 then
        local w = WEAPONS[class]
        return w == nil or w[subclassID] ~= nil
    elseif classID == 4 then
        if subclassID == 6 then
            return SHIELD_OK[class] ~= nil
        end
        if RELIC_CLASS[subclassID] then
            return RELIC_CLASS[subclassID] == class
        end
        local kind = ARMOR[subclassID]
        if not kind or equipLoc == "INVTYPE_CLOAK" then
            return true
        end
        local ok = ARMOR_OK[kind]
        return ok == true or (type(ok) == "table" and ok[class] ~= nil)
    end
    return true
end

local function SlotText(id)
    local _, _, subType, equipLoc, _, classID = C_Item.GetItemInfoInstant(id)
    local slot = equipLoc and equipLoc ~= "" and _G[equipLoc] or nil
    if classID == 4 and subType and equipLoc ~= "INVTYPE_CLOAK" and equipLoc ~= "INVTYPE_FINGER"
        and equipLoc ~= "INVTYPE_NECK" and equipLoc ~= "INVTYPE_TRINKET" and equipLoc ~= "INVTYPE_HOLDABLE" then
        return slot and (subType .. ", " .. slot) or subType
    end
    if classID == 2 and subType then
        return subType
    end
    return slot or subType or ""
end

----------------------------------------------------------------------
-- Pages
----------------------------------------------------------------------

local function EntranceText(e)
    if e.zone then
        local text = string.format("%s %.1f, %.1f", ns.ZoneName(e.zone), e.x, e.y)
        if e.noteKey then
            text = text .. " " .. Hex(C.muted) .. L[e.noteKey] .. "|r"
        end
        return text
    end
    return L[e.noteKey]
end

local function LockoutLine(raid)
    local c = ns.db.chars[ns.CharKey()]
    local lock = c and ns.LockoutFor(raid, c.lockouts)
    if lock then
        return string.format(L["LOCKED_LINE"], lock.done, lock.total, ns.FormatTimeLeft(lock.expires - time())), lock
    end
    return L["NOT_LOCKED"]
end

local function BroochCard()
    local b = ns.BroochState()
    local name, standing, cur, size = ns.WatchersInfo()
    BeginCard(C.moon)
    Line(L["ACCESS_BROOCH_TITLE"], 15, C.silver, { title = true, gap = 2 })
    Line(L["ACCESS_BROOCH_INTRO"], 11, C.muted, { gap = 10 })

    local shardsDone = b.shards >= #ns.SHARDS or b.gemstone or b.quest or b.brooch
    Check(shardsDone, string.format(L["STEP_SHARDS"], math.min(b.shards, #ns.SHARDS), #ns.SHARDS), { gap = 4 })
    if not (b.gemstone or b.quest or b.brooch) then
        for _, shard in ipairs(ns.SHARDS) do
            local have = ns.Count(shard.item, true) > 0
            local row = ItemRow(shard.item, PAD + 22, CONTENT_W - PAD * 2 - 22, shard.boss)
            row.check:SetShown(have)
            row.icon:SetDesaturated(not have)
            Y = Y + 22
        end
        Gap(6)
    end
    Check(b.gemstone or b.quest or b.brooch, string.format(L["STEP_COMBINE"], ns.ItemName(ns.ITEMS.GEMSTONE)))
    Check(b.quest or b.brooch, string.format(L["STEP_QUEST"], ns.ZoneName("winterspring")))
    local repText
    if name then
        repText = string.format(L["STEP_REP"], ns.StandingLabel(ns.WATCHERS_HONORED), name,
            ns.StandingLabel(standing), cur, size)
    else
        repText = string.format(L["STEP_REP_UNKNOWN"], ns.ZoneName("winterspring"))
    end
    Check(b.honored or b.brooch, repText)
    Check(b.filigree or b.forge or b.brooch, string.format(L["STEP_FILIGREE"], ns.ItemName(ns.ITEMS.FILIGREE)))
    Check(b.forge or b.brooch, string.format(L["STEP_FORGE"], ns.ZoneName("winterspring")), { gap = 4 })
    if not (b.forge or b.brooch) then
        for _, r in ipairs(ns.BROOCH_REAGENTS) do
            local have = ns.Count(r.item, true)
            local row = ItemRow(r.item, PAD + 22, CONTENT_W - PAD * 2 - 22, string.format("%d / %d", math.min(have, r.n), r.n))
            row.check:SetShown(have >= r.n)
            row.icon:SetDesaturated(have < r.n)
            Y = Y + 22
        end
        Gap(6)
    end
    Check(b.brooch, string.format(L["STEP_BROOCH"], ns.ItemName(ns.ITEMS.BROOCH)), { gap = 8 })
    Line(L["BROOCH_NOTE"], 10, C.muted, { gap = 2 })
    local owls = ns.Count(ns.ITEMS.OWL, true)
    if owls > 0 then
        Line(string.format(L["OWL_HAVE"], owls, ns.ItemName(ns.ITEMS.OWL), owls * ns.OWL_REP), 11, C.mint, { gap = 2 })
    end
    EndCard()
end

local function OnyxiaCard()
    local o = ns.OnyxiaState()
    local chain = ns.ONYXIA_CHAIN[ns.PlayerFaction()]
    BeginCard(C.warn)
    Line(L["ACCESS_ONY_TITLE"], 15, C.silver, { title = true, gap = 2 })
    if o.amulet then
        Check(true, string.format(L["ONY_DONE"], ns.ItemName(ns.ITEMS.DRAKEFIRE)), { color = C.ok })
        if not o.amuletInBags then
            Line(L["ONY_IN_BANK"], 12, C.warn)
        end
        EndCard()
        return
    end
    local start = ns.PlayerFaction() == "Horde" and ns.ZoneName("badlands") or ns.ZoneName("burning")
    Line(string.format(L["ONY_INTRO"], o.done, o.total, start), 11, C.muted, { gap = 10 })
    for i, step in ipairs(chain) do
        local done = ns.QuestDone(step.quest)
        local text = ns.QuestTitle(step)
        if step.dungeon then
            text = text .. "  " .. Hex(C.moon) .. L["DUNGEON_" .. step.dungeon] .. "|r"
        end
        if i == o.nextIndex then
            text = Hex(C.mint) .. L["NEXT"] .. "|r " .. text
        end
        Check(done and true or (i == o.nextIndex and "wait" or nil), text, { gap = 3 })
    end
    Gap(5)
    if not ns.Owned(ns.ITEMS.SEAL) then
        Line(string.format(L["ONY_SEAL"], ns.ItemName(ns.ITEMS.SEAL)), 11, C.muted, { gap = 2 })
    end
    EndCard()
end

local function TaldramirCard()
    local t = ns.TALDRAMIR
    local st = ns.TaldramirState()
    BeginCard(C.moon)
    Line(string.format(L["TALD_TITLE"], ns.ItemName(t.staff)), 15, C.silver, { title = true, gap = 2 })
    if ns.Owned(t.staff) then
        Check(true, L["TALD_DONE"], { color = C.ok })
        EndCard()
        return
    end
    Line(L["TALD_INTRO"], 11, C.muted, { gap = 8 })
    if not st.eligible then
        Line(L["TALD_NOT_FOR_YOU"], 12, C.text, { gap = 8 })
    end
    local names = {
        TWISTED = ns.ItemName(t.twisted), SEED = ns.ItemName(t.seed), NOTES = ns.ItemName(t.notes),
        BOUGH = ns.ItemName(t.bough), HOPE = ns.ItemName(t.hope), STAFF = ns.ItemName(t.staff),
    }
    for i, step in ipairs(t.steps) do
        local text = L[step.key]
        if step.key == "TALD_TWISTED" then
            text = string.format(text, names.TWISTED)
        elseif step.key == "TALD_SEED" then
            text = string.format(text, ns.ZoneName("hyjal"), names.SEED)
        elseif step.key == "TALD_DEAL" then
            text = string.format(text, names.NOTES)
        elseif step.key == "TALD_BOUGH" then
            text = string.format(text, names.BOUGH)
        elseif step.key == "TALD_VESSELS" then
            text = string.format(text, st.vessels, #t.vessels)
        elseif step.key == "TALD_RITUAL" then
            text = string.format(text, names.HOPE)
        elseif step.key == "TALD_WILDKING" then
            text = string.format(text, names.HOPE, names.STAFF)
        end
        if step.unconfirmed then
            text = text .. "  " .. Hex(C.muted) .. L["UNCONFIRMED"] .. "|r"
        end
        local isNext = st.eligible and i == st.nextIndex
        if isNext then
            text = Hex(C.mint) .. L["NEXT"] .. "|r " .. text
        end
        Check(st.done[i] and true or (isNext and "wait" or nil), text, { gap = step.vessels and 4 or 5 })
        if step.vessels and not st.done[i] then
            for _, v in ipairs(t.vessels) do
                local place = L["PLACE_" .. v.place]
                local sub = L["PROF_" .. v.prof] .. " - " .. place
                local tip = { string.format(L["TALD_RARE"], ns.ItemName(v.reagent), place) }
                local row = ItemRow(v.item, PAD + 22, CONTENT_W - PAD * 2 - 22, sub, tip)
                row.icon:SetDesaturated(not ns.Owned(v.item))
                Y = Y + 22
            end
            Gap(6)
        end
    end
    Gap(2)
    Line(L["TALD_NOTE"], 10, C.muted, { gap = 2 })
    EndCard()
end

local function PrepCard(raid)
    BeginCard(C.mint)
    Line(L["PREP_TITLE"], 15, C.silver, { title = true, gap = 4 })
    for _, kind in ipairs(raid.prep or {}) do
        if kind == "FIRE_RESIST" then
            local fire
            local ok, _, total = pcall(UnitResistance, "player", 2)
            if ok and total and not ns.IsSecret(total) then
                fire = total
            end
            Line(fire and string.format(L["PREP_FIRE"], fire) or L["PREP_FIRE_NOVALUE"], 12, C.text)
        elseif kind == "NATURE_FLASKS" then
            Line(string.format(L["PREP_NATURE"], ns.ZoneName("hyjal"), ns.RaidName(ns.RAIDS[2]), ns.RaidName(ns.RAIDS[1])),
                12, C.text, { gap = 6 })
            local w = (CONTENT_W - PAD * 2 - 10) / 2
            for i, id in ipairs(ns.NATURE_FLASKS) do
                local col = (i - 1) % 2
                ItemRow(id, PAD + col * (w + 10), w, string.format("x%d", ns.Count(id, true)))
                if col == 1 then
                    Y = Y + 22
                end
            end
            Gap(4)
            Line(L["PREP_NATURE_RECIPES"], 11, C.muted, { gap = 4 })
            for i, id in ipairs(ns.NATURE_RECIPES) do
                local col = (i - 1) % 2
                ItemRow(id, PAD + col * (w + 10), w, L["NATURE_RECIPE_SUB"])
                if col == 1 then
                    Y = Y + 22
                end
            end
            Gap(4)
        end
    end
    local missing, lines = ns.MissingCount(ns.CurrentRole(), raid.key)
    local text = lines > 0 and string.format(L["PREP_MISSING"], L["ROLE_" .. ns.CurrentRole()], lines, missing)
        or string.format(L["PREP_READY"], L["ROLE_" .. ns.CurrentRole()])
    Line(text, 12, lines > 0 and C.warn or C.ok, { gap = 6 })
    Pill(L["OPEN_LIST"], PAD, "auto", false, function()
        ns.charDB.prepRaid = raid.key
        ns.ShowPage("prep")
    end)
    Y = Y + 24
    EndCard()
end

local function LootSection(raid)
    BeginCard(C.cardBorder)
    Line(L["LOOT_TITLE"], 15, C.silver, { title = true, gap = 4 })
    Line(L["LOOT_INTRO"], 11, C.muted, { gap = 6 })
    Pill(ns.db.usableOnly and L["FILTER_MINE"] or L["FILTER_ALL"], PAD, 230, ns.db.usableOnly, function()
        ns.db.usableOnly = not ns.db.usableOnly
        ns.RefreshUI()
    end, L["FILTER_TIP"])
    Y = Y + 32
    local w = (CONTENT_W - PAD * 2 - 10) / 2
    for _, enc in ipairs(raid.encounters) do
        local head = enc.boss
        if enc.locked then
            head = head .. "  " .. Hex(C.moon) .. L["BEHIND_DOOR"] .. "|r"
        end
        Line(head, 13, C.mint, { title = true, gap = 4 })
        local shown = 0
        for _, id in ipairs(enc.loot) do
            if not ns.db.usableOnly or Usable(id) then
                local col = shown % 2
                ItemRow(id, PAD + col * (w + 10), w, SlotText(id))
                shown = shown + 1
                if col == 1 then
                    Y = Y + 22
                end
            end
        end
        if shown % 2 == 1 then
            Y = Y + 22
        end
        if #enc.loot == 0 then
            Line(L["LOOT_UNKNOWN"], 11, C.muted, { x = 4 })
        elseif shown == 0 then
            Line(L["LOOT_NONE_FOR_YOU"], 11, C.muted, { x = 4 })
        end
        Gap(8)
    end
    EndCard()
end

local function RaidPage(raid)
    local lockText, lock = LockoutLine(raid)
    BeginCard(C.mint)
    Line(ns.RaidName(raid), 22, C.silver, { title = true, gap = 4 })
    Line(string.format(L["RAID_FACTS"], raid.size, raid.bosses), 12, C.muted, { gap = 8 })
    for _, e in ipairs(raid.entrances) do
        Line(Hex(C.mint) .. L["ENTRANCE"] .. "|r " .. EntranceText(e), 12, C.text, { gap = 3 })
    end
    Gap(5)
    Line(lockText, 12, lock and C.warn or C.ok, { gap = 2 })
    if lock and #lock.killed > 0 then
        Line(Hex(C.muted) .. L["KILLED"] .. "|r " .. table.concat(lock.killed, ", "), 11, C.text, { gap = 2 })
    end
    EndCard()

    if raid.access == "brooch" then
        BroochCard()
    elseif raid.access == "drakefire" then
        OnyxiaCard()
    else
        BeginCard(C.ok)
        Line(L["ACCESS_NONE_TITLE"], 15, C.silver, { title = true, gap = 4 })
        Check(true, L["ACCESS_NONE"], { color = C.text })
        Line(string.format(L["HYJAL_TIP"], ns.ZoneName("hyjal")), 11, C.muted, { gap = 2 })
        if raid.key == "hyjal" then
            Gap(4)
            local done = ns.QuestDone(ns.QUEST_WILDKING)
            Check(done, L["WILDKING_QUEST"], { color = C.text })
            Line(string.format(L["WILDKING_BAG"], ns.ItemName(ns.ITEM_BAUBLE_BAG)), 11, C.text, { gap = 2 })
            Line(string.format(L["WILDKING_REWARD"], ns.ZoneName("bootybay")), 11, C.muted, { gap = 2 })
        end
        EndCard()
    end
    if raid.legendary == "taldramir" then
        TaldramirCard()
    end
    PrepCard(raid)
    LootSection(raid)
end

local SOURCE_ADDON = { ALCHEMY = "AlchemyAssistant", COOKING = "CookingAssistant", ENCHANTING = "EnchantingAssistant" }

local function SourceTip(id)
    local src = ns.ITEM_SOURCE[id]
    if not src then
        return nil, nil
    end
    local extra
    local addon = SOURCE_ADDON[src]
    if addon and C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded(addon) then
        extra = { L["SOURCE_ADDON_" .. src] }
    end
    return L["SOURCE_" .. src], extra
end

local function PrepPage()
    local role = ns.CurrentRole()
    local raidKey = ns.charDB.prepRaid or "all"
    BeginCard(C.mint)
    Line(L["PREP_PAGE_TITLE"], 20, C.silver, { title = true, gap = 4 })
    Line(L["PREP_PAGE_INTRO"], 11, C.muted, { gap = 10 })
    Line(L["ROLE_LABEL"], 11, C.muted, { gap = 4 })
    local x = PAD
    for _, r in ipairs(ns.ROLES) do
        local label = L["ROLE_" .. r]
        local b = Pill(label, x, "auto", r == role, function()
            ns.charDB.role = r
            ns.RefreshUI()
        end)
        b:SetWidth(math.max(90, b:GetWidth()))
        x = x + b:GetWidth() + 6
    end
    Y = Y + 30
    Line(L["RAID_LABEL"], 11, C.muted, { gap = 4 })
    x = PAD
    local keys = { "all" }
    for _, raid in ipairs(ns.RAIDS) do
        keys[#keys + 1] = raid.key
    end
    for _, key in ipairs(keys) do
        local label = L["ALL_RAIDS"]
        for _, raid in ipairs(ns.RAIDS) do
            if raid.key == key then
                label = ns.RaidName(raid)
            end
        end
        local b = Pill(label, x, "auto", key == raidKey, function()
            ns.charDB.prepRaid = key
            ns.RefreshUI()
        end)
        if key == "all" then
            b:SetWidth(math.max(70, b:GetWidth()))
        end
        x = x + b:GetWidth() + 6
    end
    Y = Y + 32
    EndCard()

    BeginCard(C.moon)
    local list = ns.ShoppingList(role, raidKey)
    local missingTotal = 0
    Line(L["LIST_TITLE"], 15, C.silver, { title = true, gap = 8 })
    for _, e in ipairs(list) do
        local have = ns.Count(e.item, true)
        local need = math.max(0, e.target - have)
        missingTotal = missingTotal + need
        local src, extra = SourceTip(e.item)
        local color = need == 0 and Hex(C.ok) or Hex(C.warn)
        local sub = (src and (Hex(C.muted) .. src .. "|r   ") or "") .. color .. have .. " / " .. e.target .. "|r"
        local row = ItemRow(e.item, PAD, CONTENT_W - PAD * 2 - 60, sub, extra)
        row.check:SetShown(need == 0)
        local minus = Pill("-", CONTENT_W - PAD - 52, 24, false, function()
            ns.charDB.targets[e.item] = math.max(0, e.target - 1)
            ns.RefreshUI()
        end)
        minus:SetHeight(20)
        local plus = Pill("+", CONTENT_W - PAD - 24, 24, false, function()
            ns.charDB.targets[e.item] = e.target + 1
            ns.RefreshUI()
        end)
        plus:SetHeight(20)
        Y = Y + 24
    end
    Gap(6)
    Line(missingTotal > 0 and string.format(L["LIST_MISSING"], missingTotal) or L["LIST_COMPLETE"], 12,
        missingTotal > 0 and C.warn or C.ok, { gap = 8 })
    local printBtn = Pill(L["LIST_PRINT"], PAD, "auto", false, function()
        ns.PrintShoppingList(role, raidKey)
    end)
    Pill(L["LIST_RESET"], PAD + printBtn:GetWidth() + 8, "auto", false, function()
        wipe(ns.charDB.targets)
        ns.RefreshUI()
    end)
    Y = Y + 26
    EndCard()

    BeginCard(C.cardBorder)
    Line(L["STACK_TITLE"], 13, C.silver, { title = true, gap = 4 })
    Line(L["STACK_TEXT"], 11, C.text, { gap = 2 })
    EndCard()
end

local CLASS_COLORS = RAID_CLASS_COLORS or {}

local function CharsPage()
    BeginCard(C.mint)
    Line(L["CHARS_TITLE"], 20, C.silver, { title = true, gap = 4 })
    Line(L["CHARS_INTRO"], 11, C.muted, { gap = 4 })
    EndCard()

    local keys = {}
    for key in pairs(ns.db.chars) do
        keys[#keys + 1] = key
    end
    table.sort(keys, function(a, b)
        local ca, cb = ns.db.chars[a], ns.db.chars[b]
        if (ca.level or 0) ~= (cb.level or 0) then
            return (ca.level or 0) > (cb.level or 0)
        end
        return a < b
    end)
    local me = ns.CharKey()
    for _, key in ipairs(keys) do
        local c = ns.db.chars[key]
        BeginCard(key == me and C.mint or C.cardBorder)
        local cc = CLASS_COLORS[c.class or ""]
        local color = cc and { cc.r, cc.g, cc.b } or C.silver
        local head = (c.name or key) .. "  " .. Hex(C.muted) .. string.format(L["LEVEL"], c.level or 0) .. "|r"
        Line(head, 14, color, { title = true, gap = 6 })
        if key ~= me then
            local del = Pill("x", CONTENT_W - PAD - 22, 22, false, function()
                ns.db.chars[key] = nil
                ns.RefreshUI()
            end, L["CHAR_DELETE"])
            del:SetPoint("TOPLEFT", child, "TOPLEFT", CONTENT_W - PAD - 22, -(Y - 26))
        end
        local ony = c.amulet and (Hex(C.ok) .. L["DONE"] .. "|r")
            or string.format("%d / %d", c.onyDone or 0, c.onyTotal or 0)
        local brooch = c.brooch and (Hex(C.ok) .. L["DONE"] .. "|r")
            or string.format(L["CHAR_SHARDS"], c.shards or 0, #ns.SHARDS, ns.StandingLabel(c.standing or 4))
        Line(Hex(C.muted) .. L["CHAR_ONY"] .. "|r " .. ony .. "     " .. Hex(C.muted) .. L["CHAR_BROOCH"] .. "|r " .. brooch, 12, C.text, { gap = 4 })
        local parts = {}
        for _, raid in ipairs(ns.RAIDS) do
            local lock = ns.LockoutFor(raid, c.lockouts)
            local state = lock and (Hex(C.warn) .. string.format("%d/%d", lock.done, lock.total) .. "|r "
                .. Hex(C.muted) .. ns.FormatTimeLeft(lock.expires - time()) .. "|r") or (Hex(C.ok) .. L["FREE"] .. "|r")
            parts[#parts + 1] = ns.RaidName(raid) .. " : " .. state
        end
        Line(table.concat(parts, "     "), 11, C.text, { gap = 2 })
        EndCard()
    end
end

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------

local function UpdateScroll()
    local max = math.max(0, child:GetHeight() - scroll:GetHeight())
    local cur = math.min(scroll:GetVerticalScroll(), max)
    scroll:SetVerticalScroll(cur)
    if max <= 0 then
        thumb:Hide()
        return
    end
    thumb:Show()
    local trackH = scroll:GetHeight()
    local h = math.max(30, trackH * scroll:GetHeight() / child:GetHeight())
    thumb:SetHeight(h)
    thumb:ClearAllPoints()
    thumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 12, -((trackH - h) * cur / max))
end

local function RailStatus(key)
    if key == "barrow" then
        local b = ns.BroochState()
        if b.brooch then
            return L["RAIL_OPEN"], C.ok
        end
        return string.format("%d/%d", math.min(b.shards, #ns.SHARDS), #ns.SHARDS), C.moon
    elseif key == "onyxia" then
        local o = ns.OnyxiaState()
        if o.amulet then
            return L["RAIL_OPEN"], C.ok
        end
        return string.format("%d/%d", o.done, o.total), C.warn
    elseif key == "hyjal" then
        return L["RAIL_OPEN"], C.ok
    elseif key == "prep" then
        local _, lines = ns.MissingCount(ns.CurrentRole(), ns.charDB.prepRaid or "all")
        if lines == 0 then
            return L["RAIL_READY"], C.ok
        end
        return tostring(lines), C.warn
    end
    return "", C.muted
end

local function UpdateRail()
    for _, b in ipairs(railButtons) do
        local on = b.key == page
        b.sel:SetShown(on)
        b.bar:SetShown(on)
        b.label:SetTextColor(unpack(on and C.silver or C.text))
        local text, color = RailStatus(b.key)
        b.status:SetText(text)
        b.status:SetTextColor(unpack(color))
        if b.raid then
            b.label:SetText(ns.RaidName(b.raid))
        end
    end
end

function ns.RefreshUI()
    if not frame or not frame:IsShown() then
        return
    end
    ReleaseAll()
    Y = 0
    if page == "prep" then
        PrepPage()
    elseif page == "chars" then
        CharsPage()
    else
        for _, raid in ipairs(ns.RAIDS) do
            if raid.key == page then
                RaidPage(raid)
            end
        end
    end
    child:SetHeight(math.max(Y, 10))
    UpdateRail()
    UpdateScroll()
end

function ns.ShowPage(key)
    page = key
    ns.charDB.page = key
    scroll:SetVerticalScroll(0)
    ns.RefreshUI()
end

local function SavePosition()
    ns.db.position = { frame:GetLeft(), frame:GetTop() }
end

local function RestorePosition()
    frame:ClearAllPoints()
    local p = ns.db.position
    if p and p[1] and p[2] then
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", p[1], p[2])
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 30)
    end
end

function ns.ResetPosition()
    ns.db.position = nil
    if frame then
        RestorePosition()
    end
end

local function RailButton(key, labelText, subText, raid, index)
    local b = CreateFrame("Button", nil, rail)
    b:SetSize(RAIL_W - 16, 44)
    b:SetPoint("TOPLEFT", rail, "TOPLEFT", 8, -14 - (index - 1) * 48 - (raid and 0 or 16))
    b.key, b.raid = key, raid
    b.sel = b:CreateTexture(nil, "BACKGROUND")
    b.sel:SetAllPoints()
    b.sel:SetColorTexture(unpack(C.selected))
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    b.hl:SetColorTexture(unpack(C.hover))
    b.bar = b:CreateTexture(nil, "ARTWORK")
    b.bar:SetColorTexture(unpack(C.mint))
    b.bar:SetPoint("TOPLEFT")
    b.bar:SetPoint("BOTTOMLEFT")
    b.bar:SetWidth(3)
    b.label = NewText(b, 13, C.text, true)
    b.label:SetPoint("TOPLEFT", 12, -7)
    b.label:SetWidth(RAIL_W - 16 - 12 - 38)
    b.label:SetWordWrap(false)
    b.label:SetText(labelText)
    b.sub = NewText(b, 10, C.muted)
    b.sub:SetPoint("TOPLEFT", b.label, "BOTTOMLEFT", 0, -3)
    b.sub:SetText(subText)
    b.status = NewText(b, 11, C.muted)
    b.status:SetPoint("RIGHT", -6, 0)
    b.status:SetJustifyH("RIGHT")
    b.status:SetJustifyV("MIDDLE")
    b:SetScript("OnClick", function()
        ns.ShowPage(key)
    end)
    railButtons[#railButtons + 1] = b
    return b
end

function ns.CreateUI()
    if frame then
        return
    end
    frame = CreateFrame("Frame", "RaidPathFrame", UIParent, "BackdropTemplate")
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePosition()
    end)
    Backdrop(frame, C.bg, C.border)
    frame:Hide()
    tinsert(UISpecialFrames, "RaidPathFrame")

    -- Moonlight from the top right, fading into the night.
    local glow = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
    glow:SetTexture(MEDIA .. "Moon")
    glow:SetSize(420, 420)
    glow:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 60, 70)
    glow:SetAlpha(0.22)

    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", -1, -1)
    header:SetHeight(58)
    local line = header:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(unpack(C.border))
    line:SetPoint("BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT")
    line:SetHeight(1)

    local logo = header:CreateTexture(nil, "ARTWORK")
    logo:SetTexture(MEDIA .. "Logo")
    logo:SetSize(42, 42)
    logo:SetPoint("LEFT", 12, 0)
    local title = NewText(header, 22, C.silver, true)
    title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -2)
    title:SetText(L["TITLE"])
    local sub = NewText(header, 11, C.muted)
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    sub:SetText(L["SUBTITLE"])

    local close = CreateFrame("Button", nil, header)
    close:SetSize(26, 26)
    close:SetPoint("TOPRIGHT", -10, -10)
    local x = NewText(close, 18, C.muted, true)
    x:SetPoint("CENTER", 0, 1)
    x:SetText("×")
    close:SetScript("OnEnter", function() x:SetTextColor(unpack(C.mint)) end)
    close:SetScript("OnLeave", function() x:SetTextColor(unpack(C.muted)) end)
    close:SetScript("OnClick", function() frame:Hide() end)

    rail = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    rail:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
    rail:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 1, 1)
    rail:SetWidth(RAIL_W)
    Backdrop(rail, C.rail)
    local railLine = rail:CreateTexture(nil, "ARTWORK")
    railLine:SetColorTexture(unpack(C.cardBorder))
    railLine:SetPoint("TOPRIGHT")
    railLine:SetPoint("BOTTOMRIGHT")
    railLine:SetWidth(1)

    for i, raid in ipairs(ns.RAIDS) do
        RailButton(raid.key, ns.RaidName(raid), string.format(L["RAIL_SUB"], raid.size, raid.bosses), raid, i)
    end
    local sep = rail:CreateTexture(nil, "ARTWORK")
    sep:SetColorTexture(unpack(C.cardBorder))
    sep:SetPoint("TOPLEFT", rail, "TOPLEFT", 16, -14 - #ns.RAIDS * 48 - 4)
    sep:SetSize(RAIL_W - 32, 1)
    RailButton("prep", L["PREP_RAIL"], L["PREP_RAIL_SUB"], nil, #ns.RAIDS + 1)
    RailButton("chars", L["CHARS_RAIL"], L["CHARS_RAIL_SUB"], nil, #ns.RAIDS + 2)

    local credit = NewText(rail, 9, C.muted)
    credit:SetPoint("BOTTOMLEFT", 12, 10)
    credit:SetWidth(RAIL_W - 20)
    credit:SetText(L["CREDIT"] .. "\nv" .. ns.VERSION)

    scroll = CreateFrame("ScrollFrame", nil, frame)
    scroll:SetPoint("TOPLEFT", rail, "TOPRIGHT", 16, -14)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -26, 14)
    scroll:EnableMouseWheel(true)
    child = CreateFrame("Frame", nil, scroll)
    child:SetSize(CONTENT_W, 10)
    scroll:SetScrollChild(child)
    textLayer = CreateFrame("Frame", nil, child)
    textLayer:SetAllPoints(child)
    textLayer:SetFrameLevel(child:GetFrameLevel() + 5)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local max = math.max(0, child:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(max, self:GetVerticalScroll() - delta * 50)))
        UpdateScroll()
    end)
    scroll:SetScript("OnSizeChanged", UpdateScroll)
    thumb = frame:CreateTexture(nil, "OVERLAY")
    thumb:SetColorTexture(C.mint[1], C.mint[2], C.mint[3], 0.45)
    thumb:SetWidth(3)

    frame:SetScript("OnShow", function()
        RestorePosition()
        RequestRaidInfo()
        ns.SaveSnapshot()
        ns.RefreshUI()
        RedrawBurst()
    end)
    C_Timer.After(2, Redraw)

    page = ns.charDB.page or "barrow"
    local valid = page == "prep" or page == "chars"
    for _, raid in ipairs(ns.RAIDS) do
        valid = valid or raid.key == page
    end
    if not valid then
        page = "barrow"
    end
end

function ns.ToggleWindow()
    if not frame then
        ns.CreateUI()
    end
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
    end
end

function ns.ShowWindow()
    if not frame then
        ns.CreateUI()
    end
    frame:Show()
end
