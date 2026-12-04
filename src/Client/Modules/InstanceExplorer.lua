--!strict
local InstanceExplorer = {}

local MAX_CHILDREN = 200
local MAX_ATTRIBUTES = 40

function InstanceExplorer:GetChildren(parent, query)
	if typeof(parent) ~= "Instance" then return {}, "Select a valid instance." end
	local ok, children = pcall(function() return parent:GetChildren() end)
	if not ok then return {}, "This instance could not be inspected." end

	local filtered = {}
	local needle = string.lower(tostring(query or ""))
	for _, child in ipairs(children) do
		if #filtered >= MAX_CHILDREN then break end
		local label = child.Name .. " " .. child.ClassName
		if needle == "" or string.find(string.lower(label), needle, 1, true) then
			table.insert(filtered, child)
		end
	end
	return filtered
end

function InstanceExplorer:GetSummary(instance)
	if typeof(instance) ~= "Instance" then return nil, "Invalid instance." end

	local summary = {
		Name = instance.Name,
		ClassName = instance.ClassName,
		FullName = "",
		Attributes = {},
		ChildCount = 0,
	}

	pcall(function() summary.FullName = instance:GetFullName() end)
	pcall(function() summary.ChildCount = #instance:GetChildren() end)
	local ok, attributes = pcall(function() return instance:GetAttributes() end)
	if ok then
		local count = 0
		for name, value in pairs(attributes) do
			count += 1
			if count > MAX_ATTRIBUTES then break end
			table.insert(summary.Attributes, {
				Name = tostring(name),
				Type = typeof(value),
				Value = tostring(value),
			})
		end
	end
	return summary
end

function InstanceExplorer:GetRoots()
	return {
		game:GetService("Workspace"),
		game:GetService("ReplicatedStorage"),
		game:GetService("Lighting"),
		game:GetService("SoundService"),
		game:GetService("StarterGui"),
		game:GetService("Players"),
	}
end

return InstanceExplorer