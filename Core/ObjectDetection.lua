local ObjectDetection = {
	processedObjects = {},
}

local R = Rarity

local GetNumLootItems = _G.GetNumLootItems
local GetLootSourceInfo = _G.GetLootSourceInfo

local function IsSecret(value)
	return _G.issecretvalue and _G.issecretvalue(value)
end

function ObjectDetection:GetObjectID(guid)
	if type(guid) ~= "string" or IsSecret(guid) then
		return
	end

	local unitType, _, _, _, _, objectID = strsplit("-", guid)
	if unitType ~= "GameObject" then
		return
	end
	return tonumber(objectID)
end

function ObjectDetection:GetLootObjectSources()
	local sources = {}
	local numItems = GetNumLootItems and GetNumLootItems() or 0

	if not GetLootSourceInfo then
		return sources
	end

	for slot = 1, numItems do
		local sourceInfo = { GetLootSourceInfo(slot) }
		for _, guid in pairs(sourceInfo) do
			local objectID = self:GetObjectID(guid)
			if objectID and not sources[guid] then
				sources[guid] = objectID
			end
		end
	end

	return sources
end

function ObjectDetection:GetObjectName()
	local tooltipLine = _G.GameTooltipTextLeft1
	local name = tooltipLine and tooltipLine:GetText()
	if type(name) ~= "string" or IsSecret(name) then
		return
	end
	name = strtrim(name)
	if name == "" then
		return
	end
	return strlower(name)
end

function ObjectDetection:AddAttempt(item, sourceGUID, objectID)
	if item.enabled == false then
		R:Debug("Object %d matched %s, but the item is disabled", objectID, item.name)
		return
	end
	if not R:IsAttemptAllowed(item) then
		R:Debug("Object %d matched %s, but attempts are not currently allowed", objectID, item.name)
		return
	end
	if item.unique == true and (Rarity.bagitems[item.itemId] or 0) > 0 then
		R:Debug("Object %d matched %s, but the unique item is already in the inventory", objectID, item.name)
		return
	end
	if item.statisticId and type(item.statisticId) == "table" and #item.statisticId > 0 then
		R:Debug("Object %d matched %s, but statistics are responsible for counting attempts", objectID, item.name)
		return
	end

	item.attempts = (item.attempts or 0) + 1
	R:Debug("Object %d opened (%s), adding an attempt for %s", objectID, sourceGUID, item.name)
	R:OutputAttempts(item)
end

function ObjectDetection:ProcessSource(sourceGUID, objectID, objectName)
	if self.processedObjects[sourceGUID] then
		R:Debug("Ignoring duplicate GameObject source %s", sourceGUID)
		return
	end
	self.processedObjects[sourceGUID] = true

	local matchedItems = {}
	local idMatches = Rarity.objects_to_items[objectID]
	if idMatches then
		for _, item in pairs(idMatches) do
			matchedItems[item] = true
		end
	end

	local nameMatches = objectName and Rarity.object_names_to_items[objectName]
	if nameMatches then
		for _, item in pairs(nameMatches) do
			matchedItems[item] = true
		end
	end

	local matchCount = 0
	for _ in pairs(matchedItems) do
		matchCount = matchCount + 1
	end
	R:Debug("Detected GameObject %d (%s); registered matches: %d", objectID, sourceGUID, matchCount)

	for item in pairs(matchedItems) do
		self:AddAttempt(item, sourceGUID, objectID)
	end
end

function ObjectDetection:OnLootReady()
	local objectName = self:GetObjectName()
	local sources = self:GetLootObjectSources()
	local sourceCount = 0
	for sourceGUID, objectID in pairs(sources) do
		sourceCount = sourceCount + 1
		self:ProcessSource(sourceGUID, objectID, objectName)
	end
	if sourceCount == 0 then
		R:Debug("LOOT_READY did not expose a readable GameObject loot source")
	end
end

function ObjectDetection:Reset()
	table.wipe(self.processedObjects)
end

Rarity.ObjectDetection = ObjectDetection
return ObjectDetection
