local _, ns = ...

----------------------------------------------------------------------
-- Raid consumables by role, from the Wowhead WoW: Forever "Consumables
-- for Raiding" guide (9 December 2026). `n` is a starting amount for one
-- raid night; the player can change every amount in the window.
--
-- src: "ALCHEMY", "COOKING", "ENCHANTING", "WORLD" (drop or quest),
-- "FAVOR" (recipe bought with Merchant's Favor, per Wowhead), or nil when
-- the source is not confirmed yet.
----------------------------------------------------------------------

ns.ITEM_SOURCE = {
    [13510] = "ALCHEMY",  -- Flask of the Titans
    [13512] = "ALCHEMY",  -- Flask of Supreme Power
    [13511] = "ALCHEMY",  -- Flask of Distilled Wisdom
    [13513] = "ALCHEMY",  -- Flask of Chromatic Resistance
    [13452] = "ALCHEMY",  -- Elixir of the Mongoose
    [9206] = "ALCHEMY",   -- Elixir of Greater Strength
    [9187] = "ALCHEMY",   -- Elixir of Greater Agility
    [9179] = "ALCHEMY",   -- Elixir of Greater Intellect
    [13445] = "ALCHEMY",  -- Elixir of Greater Defense
    [13454] = "ALCHEMY",  -- Greater Arcane Elixir
    [20007] = "ALCHEMY",  -- Mageblood Elixir
    [13446] = "ALCHEMY",  -- Major Healing Potion
    [13444] = "ALCHEMY",  -- Major Mana Potion
    [13455] = "ALCHEMY",  -- Greater Stoneshield Potion
    [5634] = "ALCHEMY",   -- Free Action Potion
    [13457] = "ALCHEMY",  -- Greater Fire Protection Potion
    [13458] = "ALCHEMY",  -- Greater Nature Protection Potion
    [13459] = "ALCHEMY",  -- Greater Shadow Protection Potion
    [250341] = "FAVOR",   -- Greater Mageblood Elixir
    [250337] = "FAVOR",   -- Elixir of the Owl
    [250937] = "FAVOR",   -- Major Spellblasting Potion
    [12451] = "WORLD",    -- Juju Power
    [12460] = "WORLD",    -- Juju Might
    [12820] = "WORLD",    -- Winterfall Firewater
    [12217] = "COOKING",  -- Dragonbreath Chili
    [20452] = "COOKING",  -- Smoked Desert Dumplings
    [13933] = "COOKING",  -- Lobster Stew
    [20750] = "ENCHANTING", -- Wizard Oil
}

ns.ROLES = { "TANK", "MELEE", "HUNTER", "CASTER", "HEALER" }

ns.ROLE_DEFAULT = {
    WARRIOR = "MELEE", ROGUE = "MELEE", HUNTER = "HUNTER",
    MAGE = "CASTER", WARLOCK = "CASTER",
    PRIEST = "HEALER", DRUID = "HEALER", SHAMAN = "HEALER", PALADIN = "HEALER",
}

ns.CONSUMABLES = {
    TANK = {
        { item = 13510, n = 1 },   -- Flask of the Titans
        { item = 250329, n = 2 },  -- Elixir of the Phalanx
        { item = 13452, n = 2 },   -- Elixir of the Mongoose
        { item = 12451, n = 2 },   -- Juju Power
        { item = 20452, n = 4 },   -- Smoked Desert Dumplings
        { item = 12217, n = 4 },   -- Dragonbreath Chili
        { item = 13455, n = 3 },   -- Greater Stoneshield Potion
        { item = 13446, n = 5 },   -- Major Healing Potion
        { item = 5634, n = 2 },    -- Free Action Potion
    },
    MELEE = {
        { item = 13452, n = 2 },   -- Elixir of the Mongoose
        { item = 12451, n = 2 },   -- Juju Power
        { item = 12460, n = 2 },   -- Juju Might
        { item = 20452, n = 4 },   -- Smoked Desert Dumplings
        { item = 250943, n = 3 },  -- Major Frenzy Potion
        { item = 13446, n = 5 },   -- Major Healing Potion
        { item = 5634, n = 1 },    -- Free Action Potion
    },
    HUNTER = {
        { item = 13452, n = 2 },   -- Elixir of the Mongoose
        { item = 12460, n = 2 },   -- Juju Might
        { item = 12820, n = 2 },   -- Winterfall Firewater
        { item = 250943, n = 3 },  -- Major Frenzy Potion
        { item = 13444, n = 3 },   -- Major Mana Potion
        { item = 13446, n = 3 },   -- Major Healing Potion
    },
    CASTER = {
        { item = 13512, n = 1 },   -- Flask of Supreme Power
        { item = 13454, n = 2 },   -- Greater Arcane Elixir
        { item = 9179, n = 2 },    -- Elixir of Greater Intellect
        { item = 250341, n = 2 },  -- Greater Mageblood Elixir
        { item = 13933, n = 4 },   -- Lobster Stew
        { item = 20750, n = 2 },   -- Wizard Oil
        { item = 250937, n = 3 },  -- Major Spellblasting Potion
        { item = 13444, n = 5 },   -- Major Mana Potion
    },
    HEALER = {
        { item = 13511, n = 1 },   -- Flask of Distilled Wisdom
        { item = 250333, n = 2 },  -- Greater Cleric's Elixir
        { item = 250341, n = 2 },  -- Greater Mageblood Elixir
        { item = 9179, n = 2 },    -- Elixir of Greater Intellect
        { item = 249870, n = 4 },  -- Sage's Tea
        { item = 13444, n = 6 },   -- Major Mana Potion
        { item = 13446, n = 2 },   -- Major Healing Potion
    },
}

-- Extra items for one raid (added to the list when the raid is chosen).
ns.RAID_EXTRAS = {
    onyxia = {
        { item = 13457, n = 3 },   -- Greater Fire Protection Potion
    },
}

-- The four Natural Flasks: they only work in Mount Hyjal, Hyjal Summit
-- and the Barrow Deeps. Their recipes (Alchemy 300) come from the quest
-- A Useful Concoction (96404), Aisarra Nightmeadow, Friendly with the
-- Guardians of Hyjal: one recipe to choose (Wowhead, 16 December 2026).
ns.NATURE_FLASKS = { 274273, 274274, 274275, 274276 }
ns.NATURE_RECIPES = { 274277, 274278, 274279, 274280 }
