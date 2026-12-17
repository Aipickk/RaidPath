local addonName, ns = ...
local L = ns.L

ns.VERSION = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(addonName, "Version"))
    or (GetAddOnMetadata and GetAddOnMetadata(addonName, "Version")) or "?"

function ns.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff73ebcc" .. L["TITLE"] .. "|r : " .. tostring(msg))
end

local function IsSecret(v)
    return issecretvalue and issecretvalue(v) or false
end
ns.IsSecret = IsSecret

----------------------------------------------------------------------
-- Names in the player's language: zones, items, quests, faction.
----------------------------------------------------------------------

function ns.AreaName(area, en, fr)
    local name = C_Map and C_Map.GetAreaInfo and C_Map.GetAreaInfo(area)
    if name and name ~= "" then
        return name
    end
    return (ns.LANG == "fr" and fr) or en
end

function ns.ZoneName(key)
    local z = ns.ZONES[key]
    if not z then
        return "?"
    end
    return ns.AreaName(z.area, z.en, z.fr)
end

function ns.RaidName(raid)
    return ns.AreaName(raid.area, raid.en, raid.fr)
end

-- Items whose names are not known by the client yet. They are asked from
-- the server, the two "data loaded" events are listened to, and the
-- request is repeated every second for a while, so a name never stays
-- stuck on "Loading...".
local pending = {}
local retryTicker
local refreshQueued

local function QueueRefresh()
    if refreshQueued then
        return
    end
    refreshQueued = true
    C_Timer.After(0.2, function()
        refreshQueued = false
        if ns.RefreshUI then
            ns.RefreshUI()
        end
    end)
end
ns.QueueRefresh = QueueRefresh

local function StartRetry()
    if retryTicker then
        return
    end
    local tries = 0
    retryTicker = C_Timer.NewTicker(1, function()
        tries = tries + 1
        local left = false
        for id in pairs(pending) do
            if C_Item.GetItemNameByID(id) then
                pending[id] = nil
            else
                left = true
                C_Item.RequestLoadItemDataByID(id)
            end
        end
        if not left or tries >= 60 then
            retryTicker:Cancel()
            retryTicker = nil
        end
        QueueRefresh()
    end)
end

function ns.ItemName(id)
    local name = C_Item.GetItemNameByID(id)
    if name then
        return name
    end
    if not pending[id] then
        pending[id] = true
        C_Item.RequestLoadItemDataByID(id)
        StartRetry()
    end
    return L["LOADING"]
end

function ns.ItemIcon(id)
    return C_Item.GetItemIconByID(id) or 134400
end

function ns.ItemQualityColor(id)
    local q = C_Item.GetItemQualityByID and C_Item.GetItemQualityByID(id)
    if q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q] then
        local c = ITEM_QUALITY_COLORS[q]
        return c.r, c.g, c.b
    end
    return 0.9, 0.9, 0.9
end

function ns.ItemLink(id)
    local _, link = C_Item.GetItemInfo(id)
    return link
end

-- Bags only, or bags + bank.
function ns.Count(id, withBank)
    return C_Item.GetItemCount(id, withBank and true or false) or 0
end

function ns.Owned(id)
    if ns.Count(id, true) > 0 then
        return true
    end
    return C_Item.IsEquippedItem and C_Item.IsEquippedItem(id) or false
end

local questPending = {}
function ns.QuestTitle(step)
    local title = C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(step.quest)
    if title and title ~= "" then
        if step.en:find("%(%d/%d%)$") then
            title = title .. " " .. step.en:match("(%(%d/%d%))$")
        end
        return title
    end
    if not questPending[step.quest] and C_QuestLog.RequestLoadQuestByID then
        questPending[step.quest] = true
        C_QuestLog.RequestLoadQuestByID(step.quest)
    end
    return step.en
end

function ns.QuestDone(quest)
    return C_QuestLog.IsQuestFlaggedCompleted(quest) and true or false
end

-- The Watchers: name, standing id (4 Neutral ... 8 Exalted), value in the
-- current standing, size of the current standing, total from Neutral.
function ns.WatchersInfo()
    local id = ns.WATCHERS_FACTION
    if C_Reputation and C_Reputation.GetFactionDataByID then
        local d = C_Reputation.GetFactionDataByID(id)
        if d and d.name and d.name ~= "" then
            local cur = (d.currentStanding or 0) - (d.currentReactionThreshold or 0)
            local size = (d.nextReactionThreshold or 0) - (d.currentReactionThreshold or 0)
            return d.name, d.reaction or 4, cur, size, d.currentStanding or 0
        end
    end
    if GetFactionInfoByID then
        local name, _, standing, barMin, barMax, value = GetFactionInfoByID(id)
        if name then
            return name, standing or 4, (value or 0) - (barMin or 0), (barMax or 0) - (barMin or 0), value or 0
        end
    end
    return nil, 4, 0, 3000, 0
end

function ns.StandingLabel(id)
    return _G["FACTION_STANDING_LABEL" .. id] or tostring(id)
end

function ns.PlayerClass()
    local _, classFile = UnitClass("player")
    return classFile
end

function ns.PlayerFaction()
    local f = UnitFactionGroup("player")
    if f == "Alliance" or f == "Horde" then
        return f
    end
    return "Alliance"
end

function ns.CharKey()
    return (UnitName("player") or "?") .. "-" .. (GetRealmName() or "?")
end

----------------------------------------------------------------------
-- Brooch and Onyxia progress of the current character.
----------------------------------------------------------------------

function ns.BroochState()
    local s = { shards = 0 }
    for _, shard in ipairs(ns.SHARDS) do
        if ns.Count(shard.item, true) > 0 then
            s.shards = s.shards + 1
        end
    end
    s.brooch = ns.Owned(ns.ITEMS.BROOCH)
    s.gemstone = ns.Count(ns.ITEMS.GEMSTONE, true) > 0
    s.quest = ns.QuestDone(ns.QUEST_SECRET)
    s.filigree = ns.Count(ns.ITEMS.FILIGREE, true) > 0
    s.forge = ns.QuestDone(ns.QUEST_FORGE)
    local _, standing = ns.WatchersInfo()
    s.standing = standing
    s.honored = standing >= ns.WATCHERS_HONORED
    return s
end

-- Taldramir progress: each step is done when its own sign is seen or a
-- later step is done (quest items are consumed along the way).
function ns.TaldramirState()
    local t = ns.TALDRAMIR
    local vessels = 0
    for _, v in ipairs(t.vessels) do
        if ns.Owned(v.item) then
            vessels = vessels + 1
        end
    end
    local done, later = {}, false
    for i = #t.steps, 1, -1 do
        local step = t.steps[i]
        local own = false
        if step.quest then
            own = ns.QuestDone(step.quest)
        elseif step.item then
            own = ns.Owned(step.item)
        elseif step.vessels then
            own = vessels >= #t.vessels
        end
        later = later or own
        done[i] = later
    end
    local nextIndex
    for i = 1, #t.steps do
        if not done[i] then
            nextIndex = i
            break
        end
    end
    return { done = done, nextIndex = nextIndex, vessels = vessels,
        eligible = t.classes[ns.PlayerClass()] and true or false }
end

function ns.OnyxiaState()
    local chain = ns.ONYXIA_CHAIN[ns.PlayerFaction()]
    local done, nextIndex = 0, nil
    for i, step in ipairs(chain) do
        if ns.QuestDone(step.quest) then
            done = done + 1
        elseif not nextIndex then
            nextIndex = i
        end
    end
    local amuletBags = ns.Count(ns.ITEMS.DRAKEFIRE, false) > 0
        or (C_Item.IsEquippedItem and C_Item.IsEquippedItem(ns.ITEMS.DRAKEFIRE))
    local amuletAny = amuletBags or ns.Count(ns.ITEMS.DRAKEFIRE, true) > 0
    return {
        done = done, total = #chain, nextIndex = nextIndex,
        amulet = amuletAny and true or false, amuletInBags = amuletBags and true or false,
    }
end

----------------------------------------------------------------------
-- Raid lockouts (all raids are Forever raids), saved per character.
----------------------------------------------------------------------

local function ScanLockouts()
    local list = {}
    local n = GetNumSavedInstances and GetNumSavedInstances() or 0
    for i = 1, n do
        local name, _, reset, _, locked, extended, _, isRaid, maxPlayers, _, numEncounters, progress = GetSavedInstanceInfo(i)
        if name and isRaid and (locked or extended) and reset and reset > 0 then
            local killed = {}
            for j = 1, numEncounters or 0 do
                local bossName, _, isKilled = GetSavedInstanceEncounterInfo(i, j)
                if isKilled and bossName then
                    killed[#killed + 1] = bossName
                end
            end
            list[#list + 1] = {
                name = name, expires = time() + reset, size = maxPlayers,
                done = progress or #killed, total = numEncounters or 0, killed = killed,
            }
        end
    end
    return list
end

function ns.LockoutFor(raid, lockouts)
    local want = strlower(ns.RaidName(raid))
    local en = strlower(raid.en)
    for _, lock in ipairs(lockouts or {}) do
        local have = strlower(lock.name)
        if lock.expires > time() and (have == want or have == en or want:find(have, 1, true)
            or have:find(want, 1, true) or (lock.size == raid.size and lock.total == raid.bosses)) then
            return lock
        end
    end
end

function ns.FormatTimeLeft(seconds)
    seconds = math.max(0, seconds)
    local d = math.floor(seconds / 86400)
    local h = math.floor((seconds % 86400) / 3600)
    if d > 0 then
        return string.format(L["TIME_DH"], d, h)
    end
    local m = math.floor((seconds % 3600) / 60)
    return string.format(L["TIME_HM"], h, m)
end

-- Snapshot of the current character, read by the Characters page.
function ns.SaveSnapshot()
    if not ns.db then
        return
    end
    local b = ns.BroochState()
    local o = ns.OnyxiaState()
    local c = ns.db.chars[ns.CharKey()] or {}
    c.name = UnitName("player")
    c.class = ns.PlayerClass()
    c.level = UnitLevel("player")
    c.faction = ns.PlayerFaction()
    c.shards, c.brooch, c.standing = b.shards, b.brooch, b.standing
    c.onyDone, c.onyTotal, c.amulet = o.done, o.total, o.amulet
    c.updated = time()
    ns.db.chars[ns.CharKey()] = c
end

function ns.SaveLockouts()
    if not ns.db then
        return
    end
    local c = ns.db.chars[ns.CharKey()] or {}
    c.lockouts = ScanLockouts()
    ns.db.chars[ns.CharKey()] = c
end

----------------------------------------------------------------------
-- Shopping list: role, targets, what is missing.
----------------------------------------------------------------------

function ns.CurrentRole()
    local role = ns.charDB.role
    if not role or not ns.CONSUMABLES[role] then
        role = ns.ROLE_DEFAULT[ns.PlayerClass()] or "MELEE"
    end
    return role
end

-- Items of the list for a role and a raid ("all" = no raid extras).
function ns.ShoppingList(role, raidKey)
    local list, seen = {}, {}
    local function Add(entry)
        if not seen[entry.item] then
            seen[entry.item] = true
            local target = ns.charDB.targets[entry.item]
            if target == nil then
                target = entry.n
            end
            list[#list + 1] = { item = entry.item, target = target }
        end
    end
    for _, e in ipairs(ns.CONSUMABLES[role] or {}) do
        Add(e)
    end
    for _, e in ipairs(ns.RAID_EXTRAS[raidKey] or {}) do
        Add(e)
    end
    return list
end

function ns.MissingCount(role, raidKey)
    local missing, lines = 0, 0
    for _, e in ipairs(ns.ShoppingList(role, raidKey)) do
        local need = e.target - ns.Count(e.item, true)
        if need > 0 then
            missing = missing + need
            lines = lines + 1
        end
    end
    return missing, lines
end

function ns.PrintShoppingList(role, raidKey)
    local any = false
    for _, e in ipairs(ns.ShoppingList(role, raidKey)) do
        local need = e.target - ns.Count(e.item, true)
        if need > 0 then
            any = true
            ns.Print(string.format("%d x %s", need, ns.ItemLink(e.item) or ns.ItemName(e.item)))
        end
    end
    if not any then
        ns.Print(L["LIST_COMPLETE"])
    end
end

----------------------------------------------------------------------
-- Saved variables and events
----------------------------------------------------------------------

local function InitDB()
    RaidPathDB = RaidPathDB or {}
    RaidPathCharDB = RaidPathCharDB or {}
    ns.db = RaidPathDB
    ns.charDB = RaidPathCharDB
    ns.db.chars = ns.db.chars or {}
    if ns.db.usableOnly == nil then
        ns.db.usableOnly = true
    end
    if ns.db.lootAlerts == nil then
        ns.db.lootAlerts = true
    end
    if ns.db.raidReminder == nil then
        ns.db.raidReminder = true
    end
    ns.charDB.targets = ns.charDB.targets or {}
end

local lastShards, lastBrooch
local function CheckLootAlerts()
    local b = ns.BroochState()
    if lastShards ~= nil and ns.db.lootAlerts then
        if b.shards > lastShards and not b.brooch then
            ns.Print(string.format(L["ALERT_SHARD"], b.shards, #ns.SHARDS))
        end
        if b.brooch and not lastBrooch then
            ns.Print(L["ALERT_BROOCH"])
        end
    end
    lastShards, lastBrooch = b.shards, b.brooch
end

local function RaidReminder()
    if not ns.db.raidReminder then
        return
    end
    local inInstance, kind = IsInInstance()
    if not inInstance or kind ~= "raid" then
        return
    end
    local raidKey = "all"
    local zone = strlower(GetRealZoneText() or "")
    for _, raid in ipairs(ns.RAIDS) do
        if strlower(ns.RaidName(raid)) == zone then
            raidKey = raid.key
        end
    end
    local missing, lines = ns.MissingCount(ns.CurrentRole(), raidKey)
    if lines > 0 then
        ns.Print(string.format(L["REMINDER_MISSING"], lines, missing))
    end
end

local bagTimer
local eventFrame = CreateFrame("Frame")
-- pcall: an event missing from this client must not stop the addon.
for _, event in ipairs({
    "ADDON_LOADED",
    "PLAYER_LOGIN",
    "PLAYER_ENTERING_WORLD",
    "BAG_UPDATE_DELAYED",
    "PLAYERBANKSLOTS_CHANGED",
    "QUEST_TURNED_IN",
    "UPDATE_FACTION",
    "UPDATE_INSTANCE_INFO",
    "BOSS_KILL",
    "GET_ITEM_INFO_RECEIVED",
    "ITEM_DATA_LOAD_RESULT",
    "QUEST_DATA_LOAD_RESULT",
    "PLAYER_EQUIPMENT_CHANGED",
}) do
    pcall(eventFrame.RegisterEvent, eventFrame, event)
end

eventFrame:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "ADDON_LOADED" then
        if arg1 == addonName then
            InitDB()
        end
        return
    end
    if not ns.db then
        return
    end
    if event == "PLAYER_LOGIN" then
        ns.CreateUI()
        RequestRaidInfo()
        C_Timer.After(3, function()
            ns.SaveSnapshot()
            CheckLootAlerts()
        end)
    elseif event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(4, RaidReminder)
    elseif event == "GET_ITEM_INFO_RECEIVED" or event == "ITEM_DATA_LOAD_RESULT" then
        local id = tonumber(arg1)
        if id and pending[id] then
            if event == "GET_ITEM_INFO_RECEIVED" or arg2 then
                pending[id] = nil
            end
            QueueRefresh()
        end
    elseif event == "QUEST_DATA_LOAD_RESULT" then
        if arg1 and questPending[arg1] then
            questPending[arg1] = nil
            QueueRefresh()
        end
    elseif event == "UPDATE_INSTANCE_INFO" then
        ns.SaveLockouts()
        QueueRefresh()
    elseif event == "BOSS_KILL" then
        C_Timer.After(2, RequestRaidInfo)
    else
        -- Bags, bank, quests, reputation, equipment: one update per burst.
        if bagTimer then
            bagTimer:Cancel()
        end
        bagTimer = C_Timer.NewTimer(0.5, function()
            bagTimer = nil
            ns.SaveSnapshot()
            CheckLootAlerts()
            QueueRefresh()
        end)
    end
end)

----------------------------------------------------------------------
-- Slash commands and addon compartment
----------------------------------------------------------------------

SLASH_RAIDPATH1 = "/raidpath"
SLASH_RAIDPATH2 = "/rpath"
SLASH_RAIDPATH3 = "/cheminraid"
SlashCmdList["RAIDPATH"] = function(msg)
    msg = strlower(strtrim(msg or ""))
    if msg == "reset" then
        ns.ResetPosition()
        if ns.ResetNewsPosition then
            ns.ResetNewsPosition()
        end
        ns.Print(L["RESET_DONE"])
    elseif msg == "minimap" or msg == "minicarte" then
        local m = ns.db.minimap or {}
        ns.SetMinimapButtonShown(m.hide == true)
    elseif msg == "list" or msg == "liste" then
        ns.PrintShoppingList(ns.CurrentRole(), ns.charDB.prepRaid or "all")
    elseif msg == "news" or msg == "nouveautes" or msg == "nouveautés" then
        ns.ToggleNews()
    elseif msg == "help" or msg == "aide" or msg == "?" then
        ns.Print(L["HELP"])
    else
        ns.ToggleWindow()
    end
end

function RaidPath_OnAddonCompartmentClick()
    ns.ToggleWindow()
end

----------------------------------------------------------------------
-- Minimap button and settings page (Options.lua)
----------------------------------------------------------------------

ns.OPTIONS = {
    logo = "Interface\\AddOns\\" .. addonName .. "\\Media\\Logo",
    angle = 200,
    checks = {
        { "OPT_USABLE", function() return ns.db.usableOnly end,
            function(v) ns.db.usableOnly = v; ns.QueueRefresh() end },
        { "OPT_ALERTS", function() return ns.db.lootAlerts end,
            function(v) ns.db.lootAlerts = v end },
        { "OPT_REMINDER", function() return ns.db.raidReminder end,
            function(v) ns.db.raidReminder = v end },
    },
}
