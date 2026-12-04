--!strict
-- Populate this list only with metadata you have verified.
-- No entry is marked compatible merely because its name appears here.
local entries = {}

local Registry = {}

function Registry.GetAll()
	local copy = {}
	for _, entry in ipairs(entries) do
		table.insert(copy, table.clone(entry))
	end
	return copy
end

function Registry.Search(query)
	local needle = string.lower(tostring(query or ""))
	local matches = {}
	for _, entry in ipairs(entries) do
		local haystack = string.lower(tostring(entry.Name or "") .. " " .. tostring(entry.PlaceId or ""))
		if needle == "" or string.find(haystack, needle, 1, true) then
			table.insert(matches, table.clone(entry))
		end
	end
	return matches
end

function Registry.AddVerified(entry)
	if type(entry) ~= "table" then return false, "Entry must be a table." end
	local placeId = tonumber(entry.PlaceId)
	if not placeId or placeId < 1 or placeId % 1 ~= 0 then
		return false, "A verified numeric PlaceId is required."
	end
	if type(entry.Name) ~= "string" or entry.Name == "" then
		return false, "A game name is required."
	end
	for _, existing in ipairs(entries) do
		if existing.PlaceId == placeId then return false, "That PlaceId is already registered." end
	end
	table.insert(entries, {
		Name = entry.Name,
		PlaceId = placeId,
		Status = "Metadata verified; no gameplay module",
		VerifiedOn = entry.VerifiedOn or os.date("!%Y-%m-%d"),
	})
	return true
end

return Registry