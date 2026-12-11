local _, ns = ...

-- English strings, also the fallback for every other language.
local L = setmetatable({}, { __index = function(_, key) return key end })
ns.L = L
ns.LANG = "en"

L["TITLE"] = "Raid Path"
L["SUBTITLE"] = "Access, preparation and loot for the WoW: Forever raids"
L["LOADING"] = "Loading..."
L["CREDIT"] = "Data: Wowhead WoW: Forever raid guides (December 2026)"

-- Rail
L["RAIL_SUB"] = "%d players, %d bosses"
L["RAIL_OPEN"] = "open"
L["RAIL_READY"] = "ready"
L["PREP_RAIL"] = "Preparation"
L["PREP_RAIL_SUB"] = "Shopping list"
L["CHARS_RAIL"] = "Characters"
L["CHARS_RAIL_SUB"] = "Lockouts and keys"

-- Raid page
L["RAID_FACTS"] = "%d players, %d bosses, weekly reset"
L["ENTRANCE"] = "Entrance:"
L["ENTRANCE_WATCHERS"] = "(next to The Watchers' camp)"
L["ENTRANCE_BLACKMAW"] = "Portal inside the Blackmaw Hold dungeon"
L["LOCKED_LINE"] = "Locked this week: %d / %d bosses, reset in %s"
L["NOT_LOCKED"] = "Not locked this week: the raid is open to you."
L["KILLED"] = "Already killed:"
L["TIME_DH"] = "%d d %d h"
L["TIME_HM"] = "%d h %02d min"

-- Brooch of the Wardens
L["ACCESS_BROOCH_TITLE"] = "Key to the last three bosses"
L["ACCESS_BROOCH_INTRO"] = "The last three bosses are behind the door of Vord'anaar Prison. It opens with the Brooch of the Wardens."
L["STEP_SHARDS"] = "Loot the five shards, one from each of the first five bosses: %d / %d"
L["STEP_COMBINE"] = "Combine the five shards into %s"
L["STEP_QUEST"] = "Hand the gemstone to Thera Duskwhisper at The Watchers' camp (%s 52.8, 40.4)"
L["STEP_REP"] = "Reach %s with %s (now %s, %d / %d)"
L["STEP_REP_UNKNOWN"] = "Reach Honored with The Watchers: talk to Nelanna Keeneye at their camp (%s 52.8, 40.4) to start"
L["STEP_FILIGREE"] = "Buy %s from Nelanna Keeneye (200 gold, Honored)"
L["STEP_BROOCH"] = "%s: the door is open for you"
L["BROOCH_NOTE"] = "Wowhead still marks the gemstone, the quest and the filigree as \"believed\" (December 10, 2026). The addon will follow any change."
L["OWL_HAVE"] = "You have %d x %s: hand them in to The Watchers for reputation."

-- Onyxia
L["ACCESS_ONY_TITLE"] = "Onyxia attunement"
L["ONY_INTRO"] = "Every raider needs their own Drakefire Amulet. Quests done: %d / %d. The chain starts in %s."
L["ONY_DONE"] = "%s: you are attuned"
L["ONY_IN_BANK"] = "Your amulet is in the bank: it must be in your bags to enter."
L["ONY_SEAL"] = "The Upper Blackrock Spire door needs one member of the group with the %s."
L["NEXT"] = "Next:"
L["DUNGEON_BRD"] = "Blackrock Depths"
L["DUNGEON_LBRS"] = "Lower Blackrock Spire"
L["DUNGEON_UBRS"] = "Upper Blackrock Spire"

-- Hyjal Summit
L["ACCESS_NONE_TITLE"] = "Access"
L["ACCESS_NONE"] = "No attunement: any level 60 character can enter."
L["HYJAL_TIP"] = "Tip: learn both flight paths of %s before raid night, the summit is a long walk."

-- Preparation
L["PREP_TITLE"] = "Preparation"
L["PREP_FIRE"] = "Onyxia breathes fire: build fire resistance. Yours now: %d."
L["PREP_FIRE_NOVALUE"] = "Onyxia breathes fire: build fire resistance."
L["PREP_NATURE"] = "The four Natural Flasks only work in %s, %s and %s. Their recipes are expected to drop in the raids."
L["PREP_MISSING"] = "Shopping list (%s): %d items to get, %d in all."
L["PREP_READY"] = "Shopping list (%s): you have everything."
L["OPEN_LIST"] = "Open the shopping list"

L["PREP_PAGE_TITLE"] = "Raid night preparation"
L["PREP_PAGE_INTRO"] = "Consumables for your role, from the Wowhead WoW: Forever raid consumables guide. Bags and bank are counted. Change any amount with - and +."
L["ROLE_LABEL"] = "Role"
L["RAID_LABEL"] = "Raid"
L["ALL_RAIDS"] = "All"
L["ROLE_TANK"] = "Tank"
L["ROLE_MELEE"] = "Melee"
L["ROLE_HUNTER"] = "Hunter"
L["ROLE_CASTER"] = "Caster"
L["ROLE_HEALER"] = "Healer"
L["LIST_TITLE"] = "Shopping list"
L["LIST_MISSING"] = "Still to get: %d items."
L["LIST_COMPLETE"] = "Your shopping list is complete."
L["LIST_PRINT"] = "Show what's missing in chat"
L["LIST_RESET"] = "Back to the suggested amounts"
L["SOURCE_ALCHEMY"] = "Alchemy"
L["SOURCE_COOKING"] = "Cooking"
L["SOURCE_ENCHANTING"] = "Enchanting"
L["SOURCE_WORLD"] = "Drop / quest"
L["SOURCE_FAVOR"] = "Alchemy (Merchant's Favor recipe)"
L["SOURCE_ADDON_ALCHEMY"] = "See Alchemy Assistant for the recipe and where to find it."
L["SOURCE_ADDON_COOKING"] = "See Cooking Assistant for the recipe and where to find it."
L["SOURCE_ADDON_ENCHANTING"] = "See Enchanting Assistant for the recipe and where to find it."
L["STACK_TITLE"] = "How buffs stack in Forever"
L["STACK_TEXT"] = "One flask at a time. Elixirs stack if each gives a different stat, and only one +2% crit bonus counts. One Well Fed food, plus Dragonbreath Chili and one alcohol. Potions share a 2-minute cooldown. World buffs are removed when you enter a raid."

-- Loot
L["LOOT_TITLE"] = "Bosses and loot"
L["LOOT_INTRO"] = "Loot found so far (Wowhead, December 10, 2026). Hover an item for its tooltip; a tick means you already have it."
L["FILTER_MINE"] = "Only what my class can use"
L["FILTER_ALL"] = "All loot"
L["FILTER_TIP"] = "Hides armor and weapons your class can't wear or wield."
L["BEHIND_DOOR"] = "behind the door"
L["LOOT_UNKNOWN"] = "Loot not known yet."
L["LOOT_NONE_FOR_YOU"] = "Nothing your class can use is known yet."
L["SHIFT_LINK"] = "Shift-click: link in chat"

-- Characters
L["CHARS_TITLE"] = "Your characters"
L["CHARS_INTRO"] = "Each character is saved when you log in with it. Lockouts come from the game's raid info."
L["LEVEL"] = "level %d"
L["CHAR_ONY"] = "Onyxia:"
L["CHAR_BROOCH"] = "Brooch:"
L["CHAR_SHARDS"] = "%d / %d shards, %s"
L["CHAR_DELETE"] = "Remove this character from the list"
L["DONE"] = "done"
L["FREE"] = "free"

-- Chat
L["ALERT_SHARD"] = "New shard of the Brooch of the Wardens: %d / %d."
L["ALERT_BROOCH"] = "Brooch of the Wardens obtained: the Vord'anaar Prison door is open for you!"
L["REMINDER_MISSING"] = "Raid reminder: %d consumables of your list are missing (%d items). Type /raidpath list to see them."
L["RESET_DONE"] = "Window position reset."
L["HELP"] = "Commands: /raidpath or /cheminraid (show or hide), /raidpath list (what's missing, in chat), /raidpath reset (reset window position), /raidpath minimap (show or hide the minimap button)."

-- Settings and minimap button
L["MINIMAP_LEFT"] = "Left-click: open or close the window"
L["MINIMAP_RIGHT"] = "Right-click: settings"
L["MINIMAP_DRAG"] = "Drag: move the button around the minimap"
L["MINIMAP_SHOW"] = "Show the minimap button"
L["SETTINGS_OPEN"] = "Open the window"
L["COMBAT_LOCKED"] = "Not possible during combat."
L["OPT_USABLE"] = "Loot: only show what my class can use"
L["OPT_ALERTS"] = "Chat message for each new shard and for the Brooch"
L["OPT_REMINDER"] = "Reminder when entering a raid with consumables missing"
