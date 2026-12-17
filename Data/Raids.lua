local _, ns = ...

----------------------------------------------------------------------
-- The three WoW Forever raids opened on 9 December 2026.
--
-- Sources (Wowhead WoW: Forever, checked 11 December 2026):
--   Barrow Deeps Rewards Guide, Hyjal Summit Rewards Guide,
--   Onyxia's Lair Overview, Onyxia's Lair Attunement Guide,
--   The Watchers Reputation Guide; quest 96266 and the Taldramir
--   walkthrough checked 12 December 2026.
--
-- Item names are never written here: the game gives them from the item
-- numbers, in the player's language. Raid and zone names come from
-- C_Map.GetAreaInfo (area numbers), with the English name as fallback.
-- Boss names are in English: the game has no API for them outside a
-- raid lockout.
----------------------------------------------------------------------

ns.WATCHERS_FACTION = 2819     -- The Watchers
ns.WATCHERS_HONORED = 6        -- standing id: 6 = Honored

ns.ITEMS = {
    BROOCH = 277136,           -- Brooch of the Wardens
    GEMSTONE = 277154,         -- Corrupted Gemstone (the five shards combined)
    FILIGREE = 277153,         -- Intricate Filigree (Nelanna Keeneye, Honored)
    OWL = 275985,              -- Unsullied Owl Statuette (Watchers reputation)
    DRAKEFIRE = 16309,         -- Drakefire Amulet
    SEAL = 12344,              -- Seal of Ascension (Upper Blackrock Spire door)
}

ns.QUEST_SECRET = 96265        -- Secret of the Barrow Deeps (1/2): hand in the gemstone
ns.QUEST_FORGE = 96266         -- Secret of the Barrow Deeps (2/2): reagents to forge the key

-- Reagents Thera Duskwhisper asks for in quest 96266.
ns.BROOCH_REAGENTS = {
    { item = 12360, n = 2 },   -- Arcanite Bar
    { item = 16203, n = 1 },   -- Greater Eternal Essence
    { item = 277153, n = 1 },  -- Intricate Filigree
}

ns.OWL_REP = 1500              -- quest 97267: Watchers reputation per statuette

-- The Wild King Must Die (Hyjal Summit, kill the Wild King). Blizzard added
-- its reward in the hotfixes of 15 December 2026; players who finished it
-- before get the reward from Rix Xizzix (Lost and Found) in Booty Bay.
ns.QUEST_WILDKING = 99602
ns.ITEM_BAUBLE_BAG = 294110     -- its reward: Big Bauble Bag, 22 slots (Wowhead, 16 December 2026)

-- Zones, as area numbers (C_Map.GetAreaInfo), with fallbacks.
ns.ZONES = {
    hyjal = { area = 616, en = "Mount Hyjal", fr = "Mont Hyjal" },
    winterspring = { area = 618, en = "Winterspring", fr = "Berceau-de-l'Hiver" },
    dustwallow = { area = 15, en = "Dustwallow Marsh", fr = "Marécage d'Âprefange" },
    burning = { area = 46, en = "Burning Steppes", fr = "Steppes ardentes" },
    badlands = { area = 3, en = "Badlands", fr = "Terres ingrates" },
    bootybay = { area = 35, en = "Booty Bay", fr = "Baie-du-Butin" },
}

----------------------------------------------------------------------
-- Brooch of the Wardens, in order. `shard` = item from that boss.
----------------------------------------------------------------------

ns.SHARDS = {
    { item = 277172, boss = "Chillhowl" },
    { item = 277174, boss = "Khalith the Dreadspinner" },
    { item = 277179, boss = "Amethrax" },
    { item = 277175, boss = "Elder Tangleclaw" },
    { item = 277178, boss = "Well of Sorrow" },
}

----------------------------------------------------------------------
-- Onyxia attunement chains (quest numbers in order). Titles come from
-- the game in the player's language; `en` is only a fallback.
----------------------------------------------------------------------

ns.ONYXIA_CHAIN = {
    Alliance = {
        { quest = 4182, en = "Dragonkin Menace" },
        { quest = 4183, en = "The True Masters (1/6)" },
        { quest = 4184, en = "The True Masters (2/6)" },
        { quest = 4185, en = "The True Masters (3/6)" },
        { quest = 4186, en = "The True Masters (4/6)" },
        { quest = 4223, en = "The True Masters (5/6)" },
        { quest = 4224, en = "The True Masters (6/6)" },
        { quest = 4241, en = "Marshal Windsor", dungeon = "BRD" },
        { quest = 4242, en = "Abandoned Hope" },
        { quest = 4264, en = "A Crumpled Up Note", dungeon = "BRD" },
        { quest = 4282, en = "A Shred of Hope", dungeon = "BRD" },
        { quest = 4322, en = "Jail Break!", dungeon = "BRD" },
        { quest = 6402, en = "Stormwind Rendezvous" },
        { quest = 6403, en = "The Great Masquerade" },
        { quest = 6501, en = "The Dragon's Eye" },
        { quest = 6502, en = "Drakefire Amulet", dungeon = "UBRS" },
    },
    Horde = {
        { quest = 4903, en = "Warlord's Command", dungeon = "LBRS" },
        { quest = 4941, en = "Eitrigg's Wisdom" },
        { quest = 4974, en = "For The Horde!", dungeon = "UBRS" },
        { quest = 6566, en = "What the Wind Carries" },
        { quest = 6567, en = "The Champion of the Horde" },
        { quest = 6568, en = "The Testament of Rexxar" },
        { quest = 6569, en = "Oculus Illusions", dungeon = "UBRS" },
        { quest = 6570, en = "Emberstrife" },
        { quest = 6584, en = "The Test of Skulls, Chronalis" },
        { quest = 6582, en = "The Test of Skulls, Scryer" },
        { quest = 6583, en = "The Test of Skulls, Somnus" },
        { quest = 6585, en = "The Test of Skulls, Axtroz" },
        { quest = 6601, en = "Ascension..." },
        { quest = 6602, en = "Blood of the Black Dragon Champion", dungeon = "UBRS" },
    },
}

----------------------------------------------------------------------
-- Raids. Loot: item numbers per boss, in the order of the Wowhead
-- tables. `locked` = behind the Vord'anaar Prison door.
----------------------------------------------------------------------

ns.RAIDS = {
    {
        key = "barrow",
        area = 16871, en = "The Barrow Deeps",
        size = 10, bosses = 8,
        zone = "hyjal",
        entrances = {
            { zone = "hyjal", x = 70.0, y = 62.0 },
            { zone = "winterspring", x = 52.8, y = 40.4, noteKey = "ENTRANCE_WATCHERS" },
            { noteKey = "ENTRANCE_BLACKMAW" },
        },
        access = "brooch",
        encounters = {
            { boss = "Chillhowl", loot = { 278555, 278666, 18204, 278615, 278607, 278616, 278611, 278656, 278657, 279493 } },
            { boss = "Khalith the Dreadspinner", loot = { 278664, 278939, 278659, 278934, 278660, 278935, 278942, 278938, 279496 } },
            { boss = "Amethrax", loot = { 278614, 278658, 278921, 278662, 278918, 278919 } },
            { boss = "Elder Tangleclaw", loot = { 278669, 278668, 278963, 278962, 278947, 278958, 279497, 278960, 278961 } },
            { boss = "Well of Sorrow", loot = { 278661, 278933, 278931 } },
            { boss = "Ravus and Darlissa", locked = true, loot = {} },
            { boss = "Del'lynar Songwood", locked = true, loot = {} },
            { boss = "Sonya Darkhallow", locked = true, loot = {} },
        },
        prep = { "NATURE_FLASKS" },
    },
    {
        key = "hyjal",
        area = 16597, en = "Hyjal Summit", fr = "Sommet d'Hyjal",
        size = 20, bosses = 13,
        zone = "hyjal",
        entrances = {
            { zone = "hyjal", x = 89.0, y = 32.0 },
        },
        access = "none",
        encounters = {
            { boss = "Bandalar", loot = { 278202, 278209, 18202, 278208, 278519, 278215, 278210, 278203, 278212, 278509, 278204, 278211, 278206, 278213, 278205, 278496, 278207, 278513, 278214 } },
            { boss = "Time-Lost Battalion", loot = { 278218, 278260, 278269, 278259, 278520, 278254, 278264, 278257, 278256, 279489, 278266, 278526, 278267 } },
            { boss = "Old Gloomlurker", loot = { 278227, 278226, 278419, 278426, 278514, 278420, 278508, 278413, 278421, 278414, 278503, 278417, 278422, 278510, 278416, 278425, 278418, 278424 } },
            { boss = "Kathris the Haunted", loot = { 278229, 278453, 278449, 278450, 278445, 279030, 279029, 279028 } },
            { boss = "Elder Minderel", loot = { 278317, 278318, 278312, 278541, 278313, 278542, 278319, 278480, 278320 } },
            { boss = "Council of Thorns", loot = { 278456, 278443 } },
            { boss = "Ancient of Decay", loot = { 278217, 278271, 278270, 278247, 279484, 278236, 278237, 278250, 279485, 278248, 278251, 278511, 278238, 279486, 278239, 278240, 272403, 278253 } },
            { boss = "Sylvestris Dusksong", loot = { 18203, 278220, 278219, 278278, 278546, 278280, 278272, 278273, 278294, 278275 } },
            { boss = "Gharalis the Abyssal", loot = { 278228, 280206, 278504, 278434, 278428, 279491, 278442, 278435, 278431, 278436, 279492, 278432, 278545, 278439 } },
            { boss = "Anara Chillwind", loot = { 278221, 278305, 278304, 278311, 278299, 278306, 278307, 278300, 278302, 278524, 278309, 278301, 278310, 278303 } },
            { boss = "Tracker Stillwind", loot = { 278412, 278389, 278390, 279042, 279041, 279040, 16665 } },
            { boss = "Nythus the Dreambound", loot = { 278405, 278475, 278429, 278464, 278473, 278394 } },
            { boss = "The Wild King", loot = { 278477, 280213, 279026, 279025, 279024 } },
        },
        prep = { "NATURE_FLASKS" },
        legendary = "taldramir",
    },
    {
        key = "onyxia",
        area = 2159, en = "Onyxia's Lair", fr = "Repaire d'Onyxia",
        size = 40, bosses = 1,
        zone = "dustwallow",
        entrances = {
            { zone = "dustwallow", x = 56.0, y = 71.0 },
        },
        access = "drakefire",
        encounters = {
            { boss = "Onyxia", loot = { 228166, 17075, 17068, 278551, 228162, 228165, 17067, 17064, 18813, 18205, 17078, 278550, 279047, 278548, 278552, 278549 } },
        },
        prep = { "FIRE_RESIST" },
    },
}

-- Watchers rewards (Nelanna Keeneye), by standing id (5 Friendly ... 8 Exalted).
ns.WATCHERS_REWARDS = {
    [5] = { 275968, 275969, 275970, 275971 },
    [6] = { 275972, 275973, 275974, 275975, 277153, 277519 },
    [7] = { 275976, 275977, 275979, 275980 },
    [8] = { 275981, 275982, 275983, 275984, 280579 },
}

ns.WATCHERS_TOTAL = { [4] = 0, [5] = 3000, [6] = 9000, [7] = 21000, [8] = 42000 }

----------------------------------------------------------------------
-- Taldramir, the Whispering Wood (healer legendary, Hyjal Summit).
-- Source: Wowhead "Taldramir, the Whispering Wood: Healer Legendary
-- Walkthrough" (updated 11 December 2026). Steps marked `unconfirmed`
-- come from datamining and have not been done in game yet.
----------------------------------------------------------------------

ns.TALDRAMIR = {
    classes = { PRIEST = true, SHAMAN = true, DRUID = true },
    staff = 266153,            -- Taldramir, the Whispering Wood
    twisted = 266151,          -- Twisted Bough of the World Tree (Nythus the Dreambound)
    bough = 266152,            -- Bough of the World Tree
    hope = 271789,             -- Nordrassil's Hope
    seed = 266217,             -- Seed of the World Tree
    notes = 267309,            -- Elaren's Ritual Notes
    steps = {
        { key = "TALD_TWISTED", item = 266151 },
        { key = "TALD_SEED", quest = 94859 },
        { key = "TALD_COMMUNE", quest = 94874 },
        { key = "TALD_BOOK", quest = 95013 },
        { key = "TALD_DEAL", quest = 95249 },
        { key = "TALD_BOUGH", item = 266152 },
        { key = "TALD_VESSELS", vessels = true },
        { key = "TALD_LEAVES", quest = 94915 },
        { key = "TALD_ARCHIMONDE", unconfirmed = true },
        { key = "TALD_RITUAL", item = 271789, unconfirmed = true },
        { key = "TALD_WILDKING", item = 266153, unconfirmed = true },
    },
    -- The six vessels for Elaren Stargrove: one per crafting profession
    -- (skill 300), each with a rare reagent from a dungeon.
    vessels = {
        { item = 266144, prof = "ALCHEMY", reagent = 266138, place = "BLACKMAW" },        -- Blessed Moonwell Water
        { item = 266145, prof = "BLACKSMITHING", reagent = 266139, place = "BRD" },       -- Dark Iron Brazier
        { item = 266146, prof = "ENCHANTING", reagent = 266140, place = "SCHOLO" },       -- Wisplight Lantern
        { item = 266147, prof = "ENGINEERING", reagent = 266141, place = "SHAPER" },      -- Moongazer's Lens
        { item = 266149, prof = "LEATHERWORKING", reagent = 266142, place = "UBRS" },     -- Drums of Glory
        { item = 266150, prof = "TAILORING", reagent = 266143, place = "ST" },            -- Shroud of Stars
    },
}
