local _, ns = ...

if GetLocale() ~= "frFR" then return end

-- Textes français. Tout texte absent ici retombe sur l'anglais.
local L = ns.L
ns.LANG = "fr"

L["TITLE"] = "Chemin du raid"
L["SUBTITLE"] = "Accès, préparation et butin des raids de WoW: Forever"
L["LOADING"] = "Chargement..."
L["CREDIT"] = "Données : guides de raid Wowhead pour WoW: Forever (décembre 2026)"

-- Barre de gauche
L["RAIL_SUB"] = "%d joueurs, %d boss"
L["RAIL_OPEN"] = "ouvert"
L["RAIL_READY"] = "prêt"
L["PREP_RAIL"] = "Préparation"
L["PREP_RAIL_SUB"] = "Liste de courses"
L["CHARS_RAIL"] = "Personnages"
L["CHARS_RAIL_SUB"] = "Verrouillages et clés"

-- Page d'un raid
L["RAID_FACTS"] = "%d joueurs, %d boss, réinitialisation chaque semaine"
L["ENTRANCE"] = "Entrée :"
L["ENTRANCE_WATCHERS"] = "(à côté du camp des Guetteurs)"
L["ENTRANCE_BLACKMAW"] = "Portail dans le donjon de Blackmaw Hold"
L["LOCKED_LINE"] = "Verrouillé cette semaine : %d / %d boss, réinitialisation dans %s"
L["NOT_LOCKED"] = "Pas verrouillé cette semaine : le raid t'est ouvert."
L["KILLED"] = "Déjà tués :"
L["TIME_DH"] = "%d j %d h"
L["TIME_HM"] = "%d h %02d min"

-- Broche des Gardiens
L["ACCESS_BROOCH_TITLE"] = "Clé des trois derniers boss"
L["ACCESS_BROOCH_INTRO"] = "Les trois derniers boss sont derrière la porte de la prison de Vord'anaar. Elle s'ouvre avec la Broche des Gardiens."
L["STEP_SHARDS"] = "Récupérer les cinq fragments, un sur chacun des cinq premiers boss : %d / %d"
L["STEP_COMBINE"] = "Combiner les cinq fragments pour obtenir : %s"
L["STEP_QUEST"] = "Rendre la gemme à Thera Duskwhisper, au camp des Guetteurs (%s 52.8, 40.4)"
L["STEP_REP"] = "Atteindre le niveau %s auprès de : %s (actuellement %s, %d / %d)"
L["STEP_REP_UNKNOWN"] = "Atteindre Honoré auprès des Guetteurs : parle à Nelanna Keeneye à leur camp (%s 52.8, 40.4) pour commencer"
L["STEP_FILIGREE"] = "Acheter %s à Nelanna Keeneye (200 po, Honoré)"
L["STEP_BROOCH"] = "%s : la porte t'est ouverte"
L["BROOCH_NOTE"] = "Wowhead indique encore la gemme, la quête et le filigrane comme « supposés » (10 décembre 2026). L'addon suivra tout changement."
L["OWL_HAVE"] = "Tu as %d x %s : rends-les aux Guetteurs pour de la réputation."

-- Onyxia
L["ACCESS_ONY_TITLE"] = "Harmonisation d'Onyxia"
L["ONY_INTRO"] = "Chaque joueur du raid doit avoir sa propre Amulette Feudragon. Quêtes faites : %d / %d. La chaîne commence dans : %s."
L["ONY_DONE"] = "%s : tu es harmonisé"
L["ONY_IN_BANK"] = "Ton amulette est à la banque : elle doit être dans tes sacs pour entrer."
L["ONY_SEAL"] = "La porte du Pic Rochenoire supérieur demande une personne du groupe avec : %s."
L["NEXT"] = "Prochaine :"
L["DUNGEON_BRD"] = "Profondeurs de Rochenoire"
L["DUNGEON_LBRS"] = "Pic Rochenoire inférieur"
L["DUNGEON_UBRS"] = "Pic Rochenoire supérieur"

-- Sommet d'Hyjal
L["ACCESS_NONE_TITLE"] = "Accès"
L["ACCESS_NONE"] = "Aucune harmonisation : tout personnage de niveau 60 peut entrer."
L["HYJAL_TIP"] = "Conseil : prends les deux points de vol de la zone %s avant le soir du raid, la montée au sommet est longue à pied."

-- Préparation
L["PREP_TITLE"] = "Préparation"
L["PREP_FIRE"] = "Onyxia crache du feu : monte ta résistance au feu. La tienne actuellement : %d."
L["PREP_FIRE_NOVALUE"] = "Onyxia crache du feu : monte ta résistance au feu."
L["PREP_NATURE"] = "Les quatre flacons naturels ne marchent qu'à ces endroits : %s, %s et %s. Leurs recettes devraient tomber dans les raids."
L["PREP_MISSING"] = "Liste de courses (%s) : %d objets à trouver, %d en tout."
L["PREP_READY"] = "Liste de courses (%s) : tu as tout."
L["OPEN_LIST"] = "Ouvrir la liste de courses"

L["PREP_PAGE_TITLE"] = "Préparer le soir du raid"
L["PREP_PAGE_INTRO"] = "Les consommables de ton rôle, d'après le guide des consommables de raid de Wowhead pour WoW: Forever. Les sacs et la banque sont comptés. Change chaque quantité avec - et +."
L["ROLE_LABEL"] = "Rôle"
L["RAID_LABEL"] = "Raid"
L["ALL_RAIDS"] = "Tous"
L["ROLE_TANK"] = "Tank"
L["ROLE_MELEE"] = "Mêlée"
L["ROLE_HUNTER"] = "Chasseur"
L["ROLE_CASTER"] = "Lanceur de sorts"
L["ROLE_HEALER"] = "Soigneur"
L["LIST_TITLE"] = "Liste de courses"
L["LIST_MISSING"] = "Encore à trouver : %d objets."
L["LIST_COMPLETE"] = "Ta liste de courses est complète."
L["LIST_PRINT"] = "Afficher ce qui manque dans le chat"
L["LIST_RESET"] = "Revenir aux quantités conseillées"
L["SOURCE_ALCHEMY"] = "Alchimie"
L["SOURCE_COOKING"] = "Cuisine"
L["SOURCE_ENCHANTING"] = "Enchantement"
L["SOURCE_WORLD"] = "Butin / quête"
L["SOURCE_FAVOR"] = "Alchimie (recette Faveur marchande)"
L["SOURCE_ADDON_ALCHEMY"] = "Voir l'Assistant Alchimie pour la recette et où la trouver."
L["SOURCE_ADDON_COOKING"] = "Voir l'Assistant Cuisine pour la recette et où la trouver."
L["SOURCE_ADDON_ENCHANTING"] = "Voir l'Assistant Enchantement pour la recette et où la trouver."
L["STACK_TITLE"] = "Comment les effets se cumulent dans Forever"
L["STACK_TEXT"] = "Un seul flacon à la fois. Les élixirs se cumulent s'ils donnent chacun une caractéristique différente, et un seul bonus de +2 % de critique compte. Un seul plat « Bien nourri », plus le Chili au souffle de dragon et un alcool. Les potions partagent un temps de recharge de 2 minutes. Les buffs mondiaux disparaissent en entrant dans un raid."

-- Butin
L["LOOT_TITLE"] = "Boss et butin"
L["LOOT_INTRO"] = "Butin connu à ce jour (Wowhead, 10 décembre 2026). Survole un objet pour voir son infobulle ; une coche veut dire que tu l'as déjà."
L["FILTER_MINE"] = "Seulement ce que ma classe peut utiliser"
L["FILTER_ALL"] = "Tout le butin"
L["FILTER_TIP"] = "Cache les armures et les armes que ta classe ne peut pas porter."
L["BEHIND_DOOR"] = "derrière la porte"
L["LOOT_UNKNOWN"] = "Butin pas encore connu."
L["LOOT_NONE_FOR_YOU"] = "Rien d'utilisable par ta classe n'est encore connu."
L["SHIFT_LINK"] = "Maj-clic : lien dans le chat"

-- Personnages
L["CHARS_TITLE"] = "Tes personnages"
L["CHARS_INTRO"] = "Chaque personnage est enregistré quand tu te connectes avec lui. Les verrouillages viennent des infos de raid du jeu."
L["LEVEL"] = "niveau %d"
L["CHAR_ONY"] = "Onyxia :"
L["CHAR_BROOCH"] = "Broche :"
L["CHAR_SHARDS"] = "%d / %d fragments, %s"
L["CHAR_DELETE"] = "Retirer ce personnage de la liste"
L["DONE"] = "fait"
L["FREE"] = "libre"

-- Chat
L["ALERT_SHARD"] = "Nouveau fragment de la Broche des Gardiens : %d / %d."
L["ALERT_BROOCH"] = "Broche des Gardiens obtenue : la porte de la prison de Vord'anaar t'est ouverte !"
L["REMINDER_MISSING"] = "Rappel de raid : il manque %d consommables de ta liste (%d objets). Tape /cheminraid liste pour les voir."
L["RESET_DONE"] = "Position de la fenêtre réinitialisée."
L["HELP"] = "Commandes : /cheminraid ou /raidpath (afficher ou cacher), /cheminraid liste (ce qui manque, dans le chat), /cheminraid reset (replacer la fenêtre), /cheminraid minicarte (afficher ou cacher le bouton de la minicarte)."

-- Réglages et bouton de la minicarte
L["MINIMAP_LEFT"] = "Clic gauche : ouvrir ou fermer la fenêtre"
L["MINIMAP_RIGHT"] = "Clic droit : réglages"
L["MINIMAP_DRAG"] = "Glisser : déplacer le bouton autour de la minicarte"
L["MINIMAP_SHOW"] = "Afficher le bouton de la minicarte"
L["SETTINGS_OPEN"] = "Ouvrir la fenêtre"
L["COMBAT_LOCKED"] = "Impossible pendant un combat."
L["OPT_USABLE"] = "Butin : n'afficher que ce que ma classe peut utiliser"
L["OPT_ALERTS"] = "Message dans le chat pour chaque nouveau fragment et pour la Broche"
L["OPT_REMINDER"] = "Rappel en entrant dans un raid s'il manque des consommables"
