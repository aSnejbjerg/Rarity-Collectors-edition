-- Upvalues
local _, addonTable = ...
local date = date
local time = time

-- Locals
local Time = {}
local CONSTANTS = addonTable.constants

function Time.GetDate(delta)
	local dt = date("*t", time() - (delta or 0))
	return dt.year * 10000 + dt.month * 100 + dt.day
end

function Time.GetSeason(month)
	month = month or date("*t", time()).month
	if type(month) ~= "number" or month < 1 or month > 12 or month ~= math.floor(month) then
		return nil
	end

	for season, months in pairs(CONSTANTS.SEASON_MONTHS) do
		for _, seasonMonth in pairs(months) do
			if seasonMonth == month then
				return season
			end
		end
	end
end

function Time.IsSeasonActive(season, month)
	return season ~= nil and Time.GetSeason(month) == season
end

Rarity.Utils.Time = Time
return Time
