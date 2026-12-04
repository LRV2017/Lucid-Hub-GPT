--!strict
local HttpService = game:GetService("HttpService")

local Config = {}
Config.__index = Config

local THEMES = {
	Violet = true, Cyan = true, Rose = true, Amber = true,
	Emerald = true, Ice = true, Mono = true,
}

local DEFAULTS = {
	Theme = "Violet",
	Scale = 1,
	Animations = true,
	LowEffects = false,
	ShowSidebar = true,
	Notifications = true,
	ToggleKey = Enum.KeyCode.RightShift.Name,
	Favorites = {},
	Profiles = {},
}

local function deepCopy(source)
	local result = {}
	for key, value in pairs(source) do
		result[key] = type(value) == "table" and deepCopy(value) or value
	end
	return result
end

local function validValue(key, value)
	if key == "Theme" then return type(value) == "string" and THEMES[value] == true end
	if key == "Scale" then return type(value) == "number" and value >= 0.8 and value <= 1.15 end
	if key == "Animations" or key == "LowEffects" or key == "ShowSidebar" or key == "Notifications" then
		return type(value) == "boolean"
	end
	if key == "ToggleKey" then return type(value) == "string" and Enum.KeyCode[value] ~= nil end
	if key == "Favorites" or key == "Profiles" then return type(value) == "table" end
	return false
end

function Config.new()
	local self = setmetatable({}, Config)
	self._values = deepCopy(DEFAULTS)
	self._changed = Instance.new("BindableEvent")
	self.Changed = self._changed.Event
	return self
end

function Config:Get(key)
	return self._values[key]
end

function Config:Set(key, value)
	assert(validValue(key, value), ("Invalid configuration value for %s"):format(tostring(key)))
	self._values[key] = value
	self._changed:Fire(key, value)
end

function Config:Snapshot()
	return deepCopy(self._values)
end

function Config:Export()
	local ok, encoded = pcall(function()
		return HttpService:JSONEncode(self:Snapshot())
	end)
	if not ok then return nil, tostring(encoded) end
	return encoded
end

function Config:Import(serialized)
	if type(serialized) ~= "string" then return false, "Configuration must be JSON text." end
	local ok, decoded = pcall(function() return HttpService:JSONDecode(serialized) end)
	if not ok or type(decoded) ~= "table" then return false, "Invalid configuration JSON." end

	for key, value in pairs(decoded) do
		if DEFAULTS[key] ~= nil then
			if not validValue(key, value) then
				return false, ("Invalid value for %s."):format(tostring(key))
			end
		end
	end

	for key, value in pairs(decoded) do
		if DEFAULTS[key] ~= nil then self:Set(key, value) end
	end
	return true
end

function Config:Destroy()
	self._changed:Destroy()
end

return Config