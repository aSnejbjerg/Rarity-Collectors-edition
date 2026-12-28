local GetNumLootItems = _G.GetNumLootItems
local GetLootSourceInfo = _G.GetLootSourceInfo
local IsAttemptAllowed = Rarity.IsAttemptAllowed
local OutputAttempts = Rarity.OutputAttempts
local Debug = Rarity.Debug
local BagItems = Rarity.bagitems

_G.GetNumLootItems = function()
	return 2
end
_G.GetLootSourceInfo = function(slot)
	if slot == 1 then
		return "GameObject-0-3782-2222-15863279-369336-BA23D2538C", 5
	end
	return "GameObject-0-3782-2222-15863279-369336-BA23D2538C", 8
end

local ObjectDetection = assert(loadfile("Core/ObjectDetection.lua"))()

local function restoreGlobals()
	_G.GetNumLootItems = GetNumLootItems
	_G.GetLootSourceInfo = GetLootSourceInfo
	Rarity.IsAttemptAllowed = IsAttemptAllowed
	Rarity.OutputAttempts = OutputAttempts
	Rarity.Debug = Debug
	Rarity.bagitems = BagItems
end

describe("ObjectDetection", function()
	after(restoreGlobals)

	describe("GetObjectID", function()
		it("should extract IDs from GameObject GUIDs", function()
			assertEquals(ObjectDetection:GetObjectID("GameObject-0-48240-2222-3950320-369329-8F8F435B30"), 369329)
		end)

		it("should extract IDs without depending on the GUID suffix format", function()
			assertEquals(ObjectDetection:GetObjectID("GameObject-0-1-2-3-369331-UNKNOWN"), 369331)
		end)

		it("should ignore non-GameObject sources and numeric loot metadata", function()
			assertEquals(ObjectDetection:GetObjectID("Creature-0-1-2-3-4-ABC"), nil)
			assertEquals(ObjectDetection:GetObjectID(5), nil)
		end)
	end)

	describe("GetLootObjectSources", function()
		it("should deduplicate an object's GUID across loot slots", function()
			local sources = ObjectDetection:GetLootObjectSources()
			assertEquals(table.count(sources), 1)
			assertEquals(sources["GameObject-0-3782-2222-15863279-369336-BA23D2538C"], 369336)
		end)
	end)

	describe("ProcessSource", function()
		before(function()
			ObjectDetection:Reset()
			Rarity.objects_to_items = {}
			Rarity.object_names_to_items = {}
			Rarity.bagitems = {}
		end)

		after(function()
			ObjectDetection:Reset()
			Rarity.objects_to_items = {}
			Rarity.object_names_to_items = {}
			Rarity.bagitems = {}
		end)

		it("should count a matching object once for each item", function()
			local item = { name = "Test Item", itemId = 123, attempts = 0 }
			local itemOutputs = 0
			Rarity.objects_to_items[369329] = { item }
			Rarity.object_names_to_items["invasive mawshroom"] = { item }
			Rarity.IsAttemptAllowed = function()
				return true
			end
			Rarity.OutputAttempts = function()
				itemOutputs = itemOutputs + 1
			end
			Rarity.Debug = function() end

			local guid = "GameObject-0-48240-2222-3950320-369329-8F8F435B30"
			ObjectDetection:ProcessSource(guid, 369329, "invasive mawshroom")
			ObjectDetection:ProcessSource(guid, 369329, "invasive mawshroom")

			assertEquals(item.attempts, 1)
			assertEquals(itemOutputs, 1)
		end)

		it("should support object-name fallback", function()
			local item = { name = "Name Fallback Item", itemId = 456, attempts = 0 }
			Rarity.object_names_to_items["unknown object"] = { item }
			Rarity.IsAttemptAllowed = function()
				return true
			end
			Rarity.OutputAttempts = function() end
			Rarity.Debug = function() end

			ObjectDetection:ProcessSource("GameObject-0-1-2-3-999999-ABC", 999999, "unknown object")

			assertEquals(item.attempts, 1)
		end)
	end)

	describe("Item validation", function()
		it("should accept numeric object IDs and names", function()
			assertTrue(Rarity.Item:IsValidObjectItem({ objects = { 369329, "369331" } }))
			assertTrue(Rarity.Item:IsValidObjectItem({ objectNames = { "Invasive Mawshroom" } }))
		end)

		it("should reject empty or invalid object sources", function()
			assertFalse(Rarity.Item:IsValidObjectItem({}))
			assertFalse(Rarity.Item:IsValidObjectItem({ objects = {} }))
			assertFalse(Rarity.Item:IsValidObjectItem({ objects = { 0 } }))
			assertFalse(Rarity.Item:IsValidObjectItem({ objectNames = { "" } }))
		end)
	end)
end)
