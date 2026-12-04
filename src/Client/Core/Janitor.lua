--!strict
-- Small lifecycle manager for connections, instances, threads, and cleanup functions.
local Janitor = {}
Janitor.__index = Janitor

local function cleanupEntry(entry)
	local value = entry.value
	local method = entry.method

	if method then
		local ok, err = pcall(method, value)
		if not ok then warn("[Lucid Hub] Cleanup failed:", err) end
		return
	end

	local kind = typeof(value)
	if kind == "RBXScriptConnection" then
		value:Disconnect()
	elseif kind == "Instance" then
		value:Destroy()
	elseif kind == "thread" then
		task.cancel(value)
	elseif type(value) == "function" then
		value()
	elseif type(value) == "table" then
		if type(value.Destroy) == "function" then
			value:Destroy()
		elseif type(value.Cleanup) == "function" then
			value:Cleanup()
		elseif type(value.Disconnect) == "function" then
			value:Disconnect()
		end
	end
end

function Janitor.new()
	return setmetatable({
		_entries = {},
		_destroyed = false,
	}, Janitor)
end

function Janitor:Add(value, method)
	assert(not self._destroyed, "Cannot add to a destroyed Janitor")
	table.insert(self._entries, { value = value, method = method })
	return value
end

function Janitor:Cleanup()
	for index = #self._entries, 1, -1 do
		cleanupEntry(self._entries[index])
		self._entries[index] = nil
	end
end

function Janitor:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	self:Cleanup()
end

return Janitor