local addonName, addonTable = ...

if
	WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
	or WOW_PROJECT_ID == WOW_PROJECT_CLASSIC
	or WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC
	or WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC
then
	return {}
end

local L = LibStub("AceLocale-3.0"):GetLocale("Rarity")
local CONSTANTS = addonTable.constants

local foreverPets = {
	["Cat Carrier (Black Tabby)"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.CLASSIC,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Cat Carrier (Black Tabby)"],
		spellId = 10675,
		itemId = 8491,
		npcs = { 2271, 2358, 2272 },
		chance = 10000,
		creatureId = 7383,
		blackMarket = true,
		coords = { { m = 1416, x = 20.6, y = 82.8 } },
	},
	["Dark Whelpling"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.CLASSIC,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Dark Whelpling"],
		spellId = 10695,
		itemId = 10822,
		npcs = { 2725, 4324 },
		chance = 1000,
		creatureId = 7543,
		blackMarket = true,
		coords = {
			{ m = 1418, x = 29.6, y = 44.2 },
			{ m = 1418, x = 71.8, y = 47.6 },
			{ m = 1418, x = 11.2, y = 41.0 },
			{ m = 1445, x = 47.6, y = 69.8 },
		},
	},
	["Disgusting Oozeling"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.CLASSIC,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.USE,
		name = L["Disgusting Oozeling"],
		spellId = 25162,
		itemId = 20769,
		items = { 20768 },
		chance = 85,
		creatureId = 15429,
		blackMarket = true,
		tooltipNpcs = {
			-- Felwood
			7092, -- Tainted Ooze
			7093, -- Vile Ooze
			-- EP
			8607, -- Rotting Sludge
			8606, -- Living Decay
			-- Ungoro
			6557, -- Primal Ooze
			9477, -- Cloned Ooze
			6559, -- Glutinous Ooze
			-- WP
			12387, -- Large Vile Slime
			1808, -- Devouring Ooze
			1806, -- Vile Slime
			-- Hyjal
			243509, -- Noxious Slime
		},
		coords = {
			{ m = 1448 }, -- Felwood
			{ m = 1449 }, -- Ungoro
			{ m = 1422 }, -- WP
			{ m = 1423 }, -- EP
		},
	},
	["Parrot Cage (Green Wing Macaw)"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.CLASSIC,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Parrot Cage (Green Wing Macaw)"],
		spellId = 10683,
		itemId = 8492,
		npcs = { 657 },
		chance = 33,
		creatureId = 7387,
		blackMarket = true,
		coords = { { m = 291, x = 55, y = 39.6, i = true } }, -- No UIMAPID in dungeons. Need to change to Instance ID.
	},
	["Parrot Cage (Hyacinth Macaw)"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.CLASSIC,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Parrot Cage (Hyacinth Macaw)"],
		spellId = 10682,
		itemId = 8494,
		npcs = { 1565, 4506, 1564, 4505, 1563, 1653 },
		chance = 10000,
		creatureId = 7391,
		blackMarket = true,
		coords = { { m = 1434, x = 29.6, y = 81.6 } },
	},
	["Tiny Crimson Whelpling"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.CLASSIC,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Tiny Crimson Whelpling"],
		spellId = 10697,
		itemId = 8499,
		npcs = { 1042, 1069, 1044 },
		chance = 10000,
		creatureId = 7544,
		blackMarket = true,
		coords = { { m = CONSTANTS.UIMAPIDS.FOREVER_WETLANDS, x = 62.6, y = 41.6 } },
	},
	["Emerald Whelpling"] = { -- NOTE: ADJUSTED
		cat = CONSTANTS.ITEM_CATEGORIES.CLASSIC,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Emerald Whelpling"],
		spellId = 10698,
		itemId = 8498,
		npcs = { 740 },
		chance = 1000,
		creatureId = 7545,
		blackMarket = true,
		coords = { { m = CONSTANTS.UIMAPIDS.FOREVER_SWAMP_OF_SORROWS, x = 14.6, y = 62.6 } },
	},
	["Cat Carrier (Siamese)"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.CLASSIC,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.ENCOUNTER,
		encounters = {
			165, -- Cookie
		},
		name = L["Cat Carrier (Siamese)"],
		chance = 5,
		creatureId = 7380,
		itemId = 8490,
		npcs = { 645 },
		spellId = 10677,
		coords = { { m = CONSTANTS.UIMAPIDS.DEADMINES } }, -- No UIMAPID in dungeons. Need to change to Instance ID.
	},
	-- WoW Forever exclusives start here
	["Tallstrider Hatchling"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.FOREVER,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Tallstrider Hatchling"],
		spellId = 1315267,
		itemId = 284176,
		npcs = { 2172 },
		chance = 20,
		creatureId = 274334,
		blackMarket = true,
		sourceText = L["This pet drops from the Tallstrider Matriarch in Darkshore."],
		coords = { { m = CONSTANTS.UIMAPIDS.FOREVER_DARKSHORE, x = 37.6, y = 90.6 } },
	},
	["Baby Crocolisk"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.FOREVER,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Baby Crocolisk"],
		spellId = 1312880,
		itemId = 282047,
		npcs = { 3581 },
		chance = 20,
		creatureId = 273391,
		blackMarket = true,
		sourceText = L["This pet drops from the Sewer Beast in Stormwind."],
		coords = { { m = CONSTANTS.UIMAPIDS.FOREVER_STORMWIND_CITY, x = 48.6, y = 61.6 } },
	},
	["Musical Gustjumper"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.FOREVER,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Musical Gustjumper"],
		spellId = 1281641,
		itemId = 268109,
		npcs = { 99999 },
		chance = 1,
		creatureId = 259842,
		sourceText = L["This pet requires you to /sing to a circle of frogs."],
		coords = { { m = CONSTANTS.UIMAPIDS.ZEPHRAS_ISLE, x = 51.6, y = 72.6 } },
	},
	["Tiny Azure Whelpling"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.FOREVER,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Tiny Azure Whelpling"],
		spellId = 10696,
		itemId = 268503,
		npcs = { 10660, 10661, 10659 },
		chance = 100,
		creatureId = 7547,
		coords = { { m = CONSTANTS.UIMAPIDS.FOREVER_WINTERSPRING, x = 59.4, y = 61.5 } },
	},
	["Cat Carrier (Corrupted Kitten)"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.FOREVER,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Cat Carrier (Corrupted Kitten)"],
		spellId = 15648,
		itemId = 11903,
		npcs = { 260422 },
		chance = 100,
		creatureId = 11903,
		coords = { { m = CONSTANTS.UIMAPIDS.FOREVER_HYJAL, x = 47.8, y = 70.0 } },
	},
	["Shaking Egg"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.FOREVER,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Shaking Egg"],
		spellId = 1314120,
		itemId = 282637,
		npcs = { 14268 },
		chance = 20,
		creatureId = 273956,
		coords = { { m = CONSTANTS.UIMAPIDS.FOREVER_LOCH_MODAN, x = 67.8, y = 67.7 } },
	},
	["Spawn of Grubthor"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.FOREVER,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.NPC,
		name = L["Spawn of Grubthor"],
		spellId = 1320758,
		itemId = 286604,
		npcs = { 14477 },
		chance = 20,
		creatureId = 276331,
		coords = { { m = CONSTANTS.UIMAPIDS.FOREVER_SILITHUS, x = 40.2, y = 74.7 } },
	},
	["Flowery Lashling Bud"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.FOREVER,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.USE,
		name = L["Flowery Lashling Bud"],
		spellId = 1250015,
		season = CONSTANTS.SEASONS.SPRING,
		itemId = 249897,
		items = { 249900 },
		chance = 20,
		creatureId = 249701,
		coords = { { m = CONSTANTS.UIMAPIDS.BLACKMAW_HOLD } },
	},
	["Viridian Lashling Bud"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.FOREVER,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.USE,
		name = L["Viridian Lashling Bud"],
		spellId = 1250014,
		season = CONSTANTS.SEASONS.SUMMER,
		itemId = 249896,
		items = { 249900 },
		chance = 20,
		creatureId = 249700,
		coords = { { m = CONSTANTS.UIMAPIDS.BLACKMAW_HOLD } },
	},
	["Wilted Lashling Bud"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.FOREVER,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.USE,
		name = L["Wilted Lashling Bud"],
		spellId = 1250016,
		season = CONSTANTS.SEASONS.FALL,
		itemId = 249898,
		items = { 249900 },
		chance = 20,
		creatureId = 249702,
		coords = { { m = CONSTANTS.UIMAPIDS.BLACKMAW_HOLD } }, -- Will need to use instance ID here, there is no MAPID.
	},
	["Frosty Lashling Bud"] = {
		cat = CONSTANTS.ITEM_CATEGORIES.FOREVER,
		type = CONSTANTS.ITEM_TYPES.PET,
		method = CONSTANTS.DETECTION_METHODS.USE,
		name = L["Frosty Lashling Bud"],
		spellId = 1250013,
		season = CONSTANTS.SEASONS.WINTER,
		itemId = 249895,
		items = { 249900 },
		chance = 20,
		creatureId = 249699,
		coords = { { m = CONSTANTS.UIMAPIDS.BLACKMAW_HOLD } },
	},
}

Rarity.ItemDB.MergeItems(Rarity.ItemDB.pets, foreverPets)
return foreverPets
