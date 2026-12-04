--!strict
-- Roblox does not expose a supported general-purpose in-experience API to enumerate
-- every pass/product ID. This service only displays entries supplied by the developer.
local CatalogService = {}
CatalogService.__index = CatalogService

local VALID_TYPES = {
	GamePass = true,
	DeveloperProduct = true,
	Asset = true,
	Bundle = true,
	Subscription = true,
}

function CatalogService.new(manifest)
	local self = setmetatable({ _items = {} }, CatalogService)
	self:Replace(manifest or {})
	return self
end

function CatalogService:Replace(manifest)
	if type(manifest) ~= "table" then return false, "Manifest must be a table." end
	local cleaned = {}
	for _, item in ipairs(manifest) do
		if type(item) == "table" then
			local id = tonumber(item.Id)
			if id and id > 0 and id % 1 == 0 and VALID_TYPES[item.Type] then
				table.insert(cleaned, {
					Id = id,
					Name = tostring(item.Name or ("Catalog item " .. tostring(id))),
					Type = item.Type,
					Price = tonumber(item.Price),
					Icon = type(item.Icon) == "string" and item.Icon or nil,
					OffSale = item.OffSale == true,
				})
			end
		end
	end
	self._items = cleaned
	return true
end

function CatalogService:Search(query, typeFilter, sortByPrice)
	local needle = string.lower(tostring(query or ""))
	local results = {}
	for _, item in ipairs(self._items) do
		local matchesText = needle == "" or string.find(string.lower(item.Name), needle, 1, true)
			or string.find(tostring(item.Id), needle, 1, true)
		local matchesType = not typeFilter or typeFilter == "All" or item.Type == typeFilter
		if matchesText and matchesType then table.insert(results, item) end
	end
	if sortByPrice then
		table.sort(results, function(a, b)
			return (a.Price or math.huge) < (b.Price or math.huge)
		end)
	end
	return results
end

function CatalogService:GetCount()
	return #self._items
end

return CatalogService