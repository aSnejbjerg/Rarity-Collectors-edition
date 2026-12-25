-- Externals
local L = LibStub("AceLocale-3.0"):GetLocale("Rarity")

-- WOW API
local GetBestMapForUnit = C_Map.GetBestMapForUnit
local GetInstanceInfo = GetInstanceInfo
local GetRealZoneText = GetRealZoneText

-- Rarity API
local Colorize = Rarity.Utils.String.Colorize
local Count = Rarity.Utils.Table.Count
local GetMapNameByID = Rarity.MapInfo.GetMapNameByID

local format = format
local type = type
local pairs = pairs

-- Constants
local green = Rarity.Enum.Colors.Green
local gray = Rarity.Enum.Colors.Gray
local yellow = Rarity.Enum.Colors.Yellow

local Waypoints = {}

function Waypoints:GetZoneInfoForItem(item)
	local inMyZone, zoneColor = self:GetCurrentWaypointForItem(item)
	local zoneInfo = {
		zoneText = self:GetZoneTextForItem(item),
		inMyZone = inMyZone,
		zoneColor = zoneColor,
		numZones = self:GetNumZonesForItem(item),
	}
	return zoneInfo
end

function Waypoints:GetWaypointZoneInfo(waypointData)
	local mapName = GetMapNameByID(waypointData.m)
	local instanceName = self:GetInstanceNameByID(waypointData.instanceID)
	local zoneInfo = {
		zoneText = self:FormatWaypointZoneName(mapName, instanceName),
		inMyZone = false,
		zoneColor = gray,
		inMatchingInstance = false,
	}

	local currentMapID = self:GetCurrentMapID()
	local instanceID, currentInstanceName = self:GetCurrentInstanceInfo()
	if waypointData.instanceID ~= nil and waypointData.instanceID == instanceID then
		zoneInfo.zoneText = currentInstanceName or instanceName or mapName or ""
		zoneInfo.inMyZone = true
		zoneInfo.zoneColor = green
		zoneInfo.inMatchingInstance = true
	elseif currentMapID ~= nil and currentMapID == waypointData.m then
		zoneInfo.inMyZone = true
		zoneInfo.zoneColor = waypointData.instanceID ~= nil and yellow or green
	end

	return zoneInfo
end

function Waypoints:GetInstanceNameByID(instanceID)
	if type(instanceID) ~= "number" or GetRealZoneText == nil then
		return
	end

	local instanceName = GetRealZoneText(instanceID)
	if self:IsSecretValue(instanceName) or type(instanceName) ~= "string" or instanceName == "" then
		return
	end
	return instanceName
end

function Waypoints:FormatWaypointZoneName(zoneName, instanceName)
	if zoneName and instanceName and zoneName ~= instanceName then
		return zoneName .. " - " .. instanceName
	end
	return instanceName or zoneName or ""
end

function Waypoints:GetCurrentWaypointForItem(item)
	if not self:HasItemWaypoints(item) then
		return false, gray
	end

	local currentZoneInfo
	for _, waypointData in pairs(item.coords) do
		if type(waypointData) == "table" and waypointData.m ~= nil then
			local zoneInfo = self:GetWaypointZoneInfo(waypointData)
			if zoneInfo.inMatchingInstance then
				return true, zoneInfo.zoneColor, zoneInfo
			end
			if zoneInfo.inMyZone then
				currentZoneInfo = zoneInfo
			end
		end
	end

	if currentZoneInfo then
		return true, currentZoneInfo.zoneColor, currentZoneInfo
	end
	return false, gray
end

function Waypoints:GetCurrentMapID()
	local mapID = GetBestMapForUnit("player")
	if self:IsSecretValue(mapID) or type(mapID) ~= "number" then
		return nil
	end
	return mapID
end

function Waypoints:GetCurrentInstanceInfo()
	local instanceName, _, _, _, _, _, _, instanceID = GetInstanceInfo()
	if self:IsSecretValue(instanceID) or type(instanceID) ~= "number" then
		instanceID = nil
	end
	if self:IsSecretValue(instanceName) or type(instanceName) ~= "string" or instanceName == "" then
		instanceName = nil
	end
	return instanceID, instanceName
end

function Waypoints:IsSecretValue(value)
	return issecretvalue ~= nil and issecretvalue(value)
end

function Waypoints:GetZoneTextForItem(item)
	if not self:HasItemWaypoints(item) then
		return ""
	end

	if item.coords.zoneOverride ~= nil then
		return item.coords.zoneOverride
	end

	local numZones = self:GetNumZonesForItem(item)
	if numZones == 1 then
		return self:GetWaypointZoneInfo(self:GetFirstWaypointForItem(item)).zoneText
	end

	local inMyZone, _, currentWaypoint = self:GetCurrentWaypointForItem(item)
	if not inMyZone then
		return format(L["%d |4zone:zones;"], numZones)
	end

	return currentWaypoint.zoneText .. " " .. Colorize(format("+%d", numZones - 1), gray)
end

function Waypoints:IsItemInCurrentZone(item)
	local inMyZone = self:GetCurrentWaypointForItem(item)
	return inMyZone
end

function Waypoints:GetNumZonesForItem(item)
	local mapIDs = self:GetMapsForItem(item) or {}
	return Count(mapIDs)
end

function Waypoints:HasItemWaypoints(item)
	-- Is valid waypoint entry
	-- TBD: Use DB schema validation logic for this? No need to reinvent the wheel
	local hasWaypointsEntry = (item.coords ~= nil and type(item.coords) == "table")
	if not hasWaypointsEntry then
		return false
	end

	-- Has at least one assigned map ID
	for waypointID, waypointData in pairs(item.coords) do
		if type(waypointData) == "table" and waypointData.m ~= nil then
			return true
		end
	end

	return false
end

function Waypoints:GetFirstMapForItem(item)
	local waypointData = self:GetFirstWaypointForItem(item)
	return waypointData and waypointData.m
end

function Waypoints:GetFirstWaypointForItem(item)
	if not self:HasItemWaypoints(item) then
		return
	end

	for _, waypointData in pairs(item.coords) do
		if type(waypointData) == "table" and waypointData.m then
			return waypointData
		end
	end
end

function Waypoints:GetMapsForItem(item)
	if not self:HasItemWaypoints(item) then
		return
	end

	local waypointMapIDs = {}
	for waypointID, waypointData in pairs(item.coords) do
		local mapID = waypointData.m
		if mapID then
			waypointMapIDs[mapID] = true
		end
	end

	return waypointMapIDs
end

Rarity.Waypoints = Waypoints
