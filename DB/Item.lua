local _, addonTable = ...

-- Upvalues
local pairs = pairs
local ipairs = ipairs
local max = math.max
local min = math.min
local CONSTANTS = addonTable.constants

-- Methods that can be listed after the primary one in an item's methods
local SUPPORTED_ALTERNATIVE_METHODS = {
	[CONSTANTS.DETECTION_METHODS.NPC] = true,
	[CONSTANTS.DETECTION_METHODS.ZONE] = true,
	[CONSTANTS.DETECTION_METHODS.FISHING] = true,
	[CONSTANTS.DETECTION_METHODS.USE] = true,
	[CONSTANTS.DETECTION_METHODS.ENCOUNTER] = true,
}

local Item = {
	expectedFields = {
		isToy = false,
		-- Required ItemDB fields
		name = true,
		cat = false, -- This should be true, but the property doesn't exist for custom items?
		type = true,
		method = true,
		chance = true,
		itemId = true,
		--	arbitraryRequiredTestField = true,

		-- todo if requiresCovenant then requiredCovenantID must be set also

		-- Optional ItemDB fields
		requiredCovenantID = false,
		requiresCovenant = false,
		questId = false,
		groupSize = false,
		equalOdds = false,
		coords = false,
		sourceText = false,
		tooltipNpcs = false,
		tooltipModifier = false,
		statisticId = false,
		lockoutDetails = false,
		instanceDifficulties = false,
		unique = false,
		worldQuestId = false,
		pickpocket = false,
		requiresCompletedQuestId = false,
		-- Populated fields (SavedVariables)
		attempts = false,
		lastAttempts = false,
		realAttempts = false,
		enabled = false,
		dates = false,
		holidayEvents = false,
		known = false,
		finds = false,
		found = false,
		totalFinds = false,
		time = false,
		lastTime = false,
		items = false,
		excludedMaps = false,
		npcs = false,
		christmasOnly = false,
		requiresPool = false,
		creatureId = false,
		zones = false,
		repeatable = false,
		spellId = false,
		lockDungeonId = false,
		lockBossName = false,
		defeatSteps = false,
		bonusSatchel = false,
		wasGuaranteed = false,
		requiresAlliance = false,
		requiresHorde = false,
		worldBossFactionless = false,
		blackMarket = false,
		obtain = false,
		raceId = false,
		defeatAllQuests = false,
		enableCoin = false,
		collectedItemId = false,
		doNotUpdateToHighestStat = false,
		disableForClass = false,
		holidayReminder = false,
		achievementId = false,
		showTooltipCondition = false,
		-- These are only set sometimes, via the Options UI. Super inconsistent?
		import = false,
		export = false,
		obtainedQuestId = false,
		enableAnnouncements = false, -- This is actually wrong, but since the import is bugged it'll exist in all imports (I think)... Doesn't do anything though :/
		announce = false, -- This should be used instead
		encounters = false,
		requiredDungeons = false,
		requiredAreaPOIs = false,
		-- Items that can be obtained in more than one way
		methods = false,
		altAttempts = false, -- SavedVariables: attempts made with alternative methods, by detection method
		lastAltAttempts = false, -- SavedVariables: the above, as of the last drop
	},
}

function Item:HasAllRequiredFields(entry)
	-- The most basic check: Make sure all required fields are set
	for key, isRequiredField in pairs(self.expectedFields) do
		if isRequiredField and not entry[key] then
			Rarity:Print(format("%s is a required field and must be set", key))
			return false
		end
	end

	return true
end

function Item:IsPersonalLoot(entry)
	-- equalOdds and groupSize usually go together since everything is Personal Loot nowadays
	if entry.groupSize and not entry.equalOdds then
		Rarity:Print("Found setting for groupSize but equalOdds is not set")
		return false
	end

	if entry.equalOdds and not entry.groupSize then
		Rarity:Print("Found setting for equalOdds but groupSize is not set")
		return false
	end

	-- Solo-able items don't need either setting
	return true
end

function Item:HasOnlyValidFields(entry)
	for key, value in pairs(entry) do
		if self.expectedFields[key] == nil then
			Rarity:Print(format("%s is an invalid field and should'nt be set", key))
			return false
		end

		-- TODO: Type checking, validation etc. here (if ever implemented)
	end

	return true
end

function Item:IsHolidayItem(entry)
	return entry.cat == CONSTANTS.ITEM_CATEGORIES.HOLIDAY
end

function Item:IsValidHolidayItem(entry)
	-- All holiday items should have holidayEvents set to represent which holiday it belongs to.
	if not entry.holidayEvents then
		Rarity:Print("Found holiday item without a holidayEvents property")
		return false
	end

	return true
end

function Item:IsUsingHolidayProperties(entry)
	return entry.holidayEvents ~= nil or entry.christmasOnly ~= nil
end

function Item:IsPet(entry)
	return entry.type == CONSTANTS.ITEM_TYPES.PET
end

function Item:IsMount(entry)
	return entry.type == CONSTANTS.ITEM_TYPES.MOUNT
end

function Item:IsCollectionItem(entry)
	return entry.method == CONSTANTS.DETECTION_METHODS.COLLECTION
end

function Item:IsValidCollectionItem(entry)
	return entry.collectedItemId ~= nil
end

function Item:IsArchaeologyItem(entry)
	return entry.method == CONSTANTS.DETECTION_METHODS.ARCH
end

function Item:IsValidArchaeologyItem(entry)
	if not entry.raceId then
		Rarity:Print("Found archaeology item without raceID property")
		return false
	end

	for _, raceID in pairs(CONSTANTS.ARCHAEOLOGY_RACES) do
		if raceID == entry.raceId then
			return true
		end
	end
	Rarity:Print("Found archaeology item with invalid raceID")
	return false
end

function Item:HasUseMethod(entry)
	return entry.method == CONSTANTS.DETECTION_METHODS.USE
end

function Item:IsValidUseMethodItem(entry)
	return entry.items ~= nil
end

function Item:IsCovenantSpecificItem(entry)
	return entry.requiresCovenant == true
end

function Item:IsValidCovenantItem(entry)
	if not entry.requiredCovenantID then
		Rarity:Print("Found covenant item without a covenantID property")
		return false
	end

	for _, covenantID in pairs(CONSTANTS.COVENANT_IDS) do
		if covenantID == entry.requiredCovenantID then
			return true
		end
	end
	Rarity:Print("Found covenant item with invalid covenantID")
	return false
end

function Item:IsZoneItem(entry)
	return entry.method == CONSTANTS.DETECTION_METHODS.ZONE
end

function Item:IsValidZoneItem(entry)
	return entry.zones ~= nil
end

function Item:IsFishingItem(entry)
	return entry.method == CONSTANTS.DETECTION_METHODS.FISHING
end

function Item:IsValidFishingItem(entry)
	if not Item:IsValidZoneItem(entry) then
		return false
	end

	return entry.requiresPool ~= nil
end

function Item:HasNPCMethod(entry)
	return entry.method == CONSTANTS.DETECTION_METHODS.NPC
end

function Item:HasBossMethod(entry)
	return entry.method == CONSTANTS.DETECTION_METHODS.BOSS
end

function Item:IsValidNPCItem(entry)
	return entry.npcs ~= nil
end

function Item:HasWaypointData(entry)
	return entry.coords ~= nil
end

function Item:HasValidWaypoints(entry)
	for _, waypoint in pairs(entry.coords) do
		if not Rarity:IsValidWaypoint(waypoint) then
			return false
		end
	end
	return true
end

-- The item's top-level fields describe its primary method, so the item itself stands in for methods[1]
function Item:GetMethods(entry)
	local sources = { entry }
	for i = 2, #(entry.methods or {}) do
		sources[i] = entry.methods[i]
	end
	return sources
end

function Item:FindMethod(entry, detectionMethod)
	if entry.method == detectionMethod then
		return entry
	end

	if entry.methods then
		for i = 2, #entry.methods do
			if entry.methods[i].method == detectionMethod then
				return entry.methods[i]
			end
		end
	end
end

-- The method under which looting this NPC counts: an alternative NPC method listing it, else the item's own
function Item:FindNpcMethod(entry, npcID)
	for _, source in ipairs(self:GetMethods(entry)) do
		if source ~= entry and source.method == CONSTANTS.DETECTION_METHODS.NPC then
			for _, id in pairs(source.npcs) do
				if id == npcID then
					return source
				end
			end
		end
	end

	if entry.method == CONSTANTS.DETECTION_METHODS.NPC or entry.method == CONSTANTS.DETECTION_METHODS.ZONE then
		return entry
	end
end

-- Counts an attempt, remembering if an alternative method produced it (all others belong to the primary method)
function Item:AddAttempt(entry, source)
	entry.attempts = (entry.attempts or 0) + 1

	if source and source ~= entry then
		entry.altAttempts = entry.altAttempts or {}
		-- OutputAttempts applies the multiplier to the total, so it has to be applied here as well
		entry.altAttempts[source.method] = (entry.altAttempts[source.method] or 0) + Rarity:GetAttemptMultiplier()
	end
end

-- Splits an attempt count between the item's methods, either since the last drop or over its lifetime
function Item:SplitAttempts(entry, attempts, isLifetime)
	local sources = self:GetMethods(entry)
	local shares = {}
	local remaining = attempts

	for i = 2, #sources do
		local method = sources[i].method
		local count = entry.altAttempts and entry.altAttempts[method] or 0
		if not isLifetime then
			count = count - (entry.lastAltAttempts and entry.lastAltAttempts[method] or 0)
		end
		count = max(0, min(count, remaining))
		remaining = remaining - count
		shares[i] = { source = sources[i], attempts = count }
	end
	shares[1] = { source = entry, attempts = remaining }

	return shares
end

function Item:GetCoords(entry)
	if not entry.methods then
		return entry.coords
	end

	-- zoneOverride is deliberately dropped, as it would hide the zones of the other methods
	local coords = {}
	for _, source in ipairs(self:GetMethods(entry)) do
		for _, coord in ipairs(source.coords or {}) do
			coords[#coords + 1] = coord
		end
	end
	return coords
end

function Item:GetSourceTexts(entry)
	local texts = {}
	for _, source in ipairs(self:GetMethods(entry)) do
		if source.sourceText ~= nil and source.sourceText ~= "" then
			texts[#texts + 1] = source.sourceText
		end
	end
	return texts
end

function Item:IsValidMethodList(entry)
	local methods = entry.methods
	if type(methods) ~= "table" or #methods < 2 then
		return false
	end

	if methods[1].method ~= entry.method then
		return false
	end

	local used = {}
	for index, source in ipairs(self:GetMethods(entry)) do
		-- Attempts are stored by detection method, so each one may only appear once
		if used[source.method] or (index > 1 and not SUPPORTED_ALTERNATIVE_METHODS[source.method]) then
			return false
		end
		used[source.method] = true

		if
			not source.chance
			or (self:HasNPCMethod(source) and not self:IsValidNPCItem(source))
			or (self:IsZoneItem(source) and not self:IsValidZoneItem(source))
			or (self:IsFishingItem(source) and not self:IsValidFishingItem(source))
			or (self:HasUseMethod(source) and not self:IsValidUseMethodItem(source))
			or (source.method == CONSTANTS.DETECTION_METHODS.ENCOUNTER and not source.encounters)
		then
			return false
		end
	end

	-- Both are triggered by looting an NPC, so one kill would be counted twice
	return not (used[CONSTANTS.DETECTION_METHODS.NPC] and used[CONSTANTS.DETECTION_METHODS.ZONE])
end

function Rarity:IsValidWaypoint(waypointData)
	if type(waypointData) == "table" then
		if not waypointData.m then
			Rarity:Print("Waypoint data is missing a mapID")
			return false
		elseif (waypointData.y and not waypointData.x) or (waypointData.x and not waypointData.y) then
			Rarity:Print("Waypoint data has incomplete map coordinates")
			return false
		end
	end
	return true
end

Rarity.Item = Item
return Item
