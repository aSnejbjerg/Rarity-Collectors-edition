local InteractionDebug = {
	enabled = false,
}

local DebugCache = Rarity.Utils.DebugCache

local C_Spell = _G.C_Spell
local GetBestMapForUnit = _G.C_Map.GetBestMapForUnit
local GetMapInfo = _G.C_Map.GetMapInfo
local GetPlayerMapPosition = _G.C_Map.GetPlayerMapPosition
local GetNumLootItems = _G.GetNumLootItems
local GetLootSlotInfo = _G.GetLootSlotInfo
local GetLootSlotLink = _G.GetLootSlotLink
local GetLootSourceInfo = _G.GetLootSourceInfo
local UnitExists = _G.UnitExists
local UnitGUID = _G.UnitGUID
local UnitName = _G.UnitName

local function IsSecret(value)
	return _G.issecretvalue and _G.issecretvalue(value)
end

local function Describe(value)
	if value == nil then
		return "nil"
	end
	if IsSecret(value) then
		return "<secret>"
	end

	local valueType = type(value)
	if valueType == "string" then
		return value
	end
	if valueType == "number" or valueType == "boolean" then
		return tostring(value)
	end
	return "<" .. valueType .. ">"
end

local function CallSafely(callback, ...)
	if not callback then
		return
	end

	local success, first, second, third, fourth, fifth, sixth, seventh, eighth, ninth, tenth = pcall(callback, ...)
	if not success then
		return
	end
	return first, second, third, fourth, fifth, sixth, seventh, eighth, ninth, tenth
end

local function DescribeGUID(guid)
	guid = Describe(guid)
	if guid == "nil" or guid == "<secret>" then
		return guid, "nil"
	end

	local guidType, _, _, _, _, objectID = strsplit("-", guid)
	return guid, guidType .. ":" .. (objectID or "unknown")
end

function InteractionDebug:Log(message)
	if not self.enabled then
		return
	end

	local line = "[INT-D] " .. message
	DebugCache:AddMessage(line, "InteractionDebug")
end

function InteractionDebug:LogValues(label, ...)
	local values = {}
	for index = 1, select("#", ...) do
		values[index] = Describe(select(index, ...))
	end
	self:Log(label .. " args=[" .. table.concat(values, ", ") .. "]")
end

function InteractionDebug:Toggle()
	if not self.enabled then
		self.enabled = true
		DebugCache:Clear(true)
		Rarity.ScrollingDebugMessageFrame:Clear()
		self:Log("SESSION_STARTED; interact with a world object, then run /rarity int-d again and /rarity dump")
	else
		self:Log("SESSION_STOPPED")
		self.enabled = false
	end
	return self.enabled
end

function InteractionDebug:LogUnit(token)
	if not self.enabled then
		return
	end

	local exists = CallSafely(UnitExists, token)
	local guid, parsedGUID = DescribeGUID(CallSafely(UnitGUID, token))
	local name = Describe(CallSafely(UnitName, token))
	self:Log(
		"UNIT token="
			.. Describe(token)
			.. " exists="
			.. Describe(exists)
			.. " name="
			.. name
			.. " guid="
			.. guid
			.. " parsed="
			.. parsedGUID
	)
end

function InteractionDebug:LogInteractionSnapshot(event, ...)
	if not self.enabled then
		return
	end

	self:LogValues("EVENT " .. event, ...)
	local mapID = CallSafely(GetBestMapForUnit, "player")
	local mapInfo = CallSafely(GetMapInfo, mapID)
	local position = CallSafely(GetPlayerMapPosition, mapID, "player")
	local instanceName, instanceType, difficultyID, _, _, _, _, instanceID = CallSafely(_G.GetInstanceInfo)
	self:Log(
		"LOCATION mapID="
			.. Describe(mapID)
			.. " mapName="
			.. Describe(type(mapInfo) == "table" and mapInfo.name)
			.. " zone="
			.. Describe(CallSafely(_G.GetRealZoneText))
			.. " subzone="
			.. Describe(CallSafely(_G.GetSubZoneText))
			.. " x="
			.. Describe(position and position.x)
			.. " y="
			.. Describe(position and position.y)
			.. " instance="
			.. Describe(instanceName)
			.. " instanceType="
			.. Describe(instanceType)
			.. " difficultyID="
			.. Describe(difficultyID)
			.. " instanceID="
			.. Describe(instanceID)
	)
	self:LogUnit("target")
	self:LogUnit("mouseover")
	self:LogUnit("softinteract")

	for lineIndex = 1, 4 do
		local line = _G["GameTooltipTextLeft" .. lineIndex]
		local text = line and CallSafely(line.GetText, line)
		self:Log("TOOLTIP line=" .. lineIndex .. " text=" .. Describe(text))
	end
end

function InteractionDebug:LogSpellEvent(event, unit, castGUID, spellID, ...)
	if not self.enabled or unit ~= "player" then
		return
	end

	local spellInfo = C_Spell and CallSafely(C_Spell.GetSpellInfo, spellID)
	local spellName
	local spellIcon
	if type(spellInfo) == "table" then
		spellName = spellInfo.name
		spellIcon = spellInfo.iconID
	else
		local spellData = { CallSafely(_G.GetSpellInfo, spellID) }
		spellName = spellData[1]
		spellIcon = spellData[3]
	end

	self:Log(
		"SPELL event="
			.. event
			.. " unit="
			.. Describe(unit)
			.. " spellID="
			.. Describe(spellID)
			.. " spellName="
			.. Describe(spellName)
			.. " iconID="
			.. Describe(spellIcon)
			.. " castGUID="
			.. Describe(castGUID)
	)
	self:LogValues("SPELL event=" .. event .. " extra", ...)
	self:LogInteractionSnapshot(event)
end

function InteractionDebug:LogLootEvent(event, ...)
	if not self.enabled then
		return
	end

	self:LogValues("LOOT event=" .. event, ...)
	self:LogInteractionSnapshot(event)

	local numItems = CallSafely(GetNumLootItems)
	self:Log("LOOT numItems=" .. Describe(numItems))
	if type(numItems) ~= "number" then
		return
	end

	for slot = 1, numItems do
		local texture, name, quantity, currencyID, quality, locked, isQuestItem, questID, isActive =
			CallSafely(GetLootSlotInfo, slot)
		local link = CallSafely(GetLootSlotLink, slot)
		self:Log(
			"LOOT_SLOT slot="
				.. slot
				.. " texture="
				.. Describe(texture)
				.. " name="
				.. Describe(name)
				.. " quantity="
				.. Describe(quantity)
				.. " currencyID="
				.. Describe(currencyID)
				.. " quality="
				.. Describe(quality)
				.. " locked="
				.. Describe(locked)
				.. " isQuestItem="
				.. Describe(isQuestItem)
				.. " questID="
				.. Describe(questID)
				.. " isActive="
				.. Describe(isActive)
				.. " link="
				.. Describe(link)
		)

		if GetLootSourceInfo then
			local firstSource, secondSource, thirdSource, fourthSource, fifthSource, sixthSource =
				CallSafely(GetLootSourceInfo, slot)
			for sourceIndex, sourceGUID in ipairs({
				firstSource,
				secondSource,
				thirdSource,
				fourthSource,
				fifthSource,
				sixthSource,
			}) do
				if sourceGUID ~= nil then
					local guid, parsedGUID = DescribeGUID(sourceGUID)
					self:Log(
						"LOOT_SOURCE slot="
							.. slot
							.. " source="
							.. sourceIndex
							.. " guid="
							.. guid
							.. " parsed="
							.. parsedGUID
					)
				end
			end
		end
	end
end

function InteractionDebug:LogEvent(event, ...)
	self:LogInteractionSnapshot(event, ...)
end

Rarity.InteractionDebug = InteractionDebug
return InteractionDebug
