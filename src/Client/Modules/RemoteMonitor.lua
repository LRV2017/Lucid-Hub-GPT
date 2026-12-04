--!strict
-- This monitor records only when project-owned code explicitly calls Record().
-- It does not hook, intercept, invoke, decompile, or enumerate hidden remote traffic.
local RemoteMonitor = {}
RemoteMonitor.__index = RemoteMonitor

local MAX_ENTRIES = 250
local MAX_ARGUMENTS = 30
local MAX_TEXT = 180

local function describe(value)
	local kind = typeof(value)
	if kind == "Instance" then
		local fullName = "<unavailable>"
		pcall(function() fullName = value:GetFullName() end)
		return { Type = kind, Value = fullName }
	end
	local rendered = tostring(value)
	if #rendered > MAX_TEXT then rendered = string.sub(rendered, 1, MAX_TEXT) .. "…" end
	return { Type = kind, Value = rendered }
end

function RemoteMonitor.new()
	local self = setmetatable({
		_entries = {},
		_nextId = 0,
		_changed = Instance.new("BindableEvent"),
	}, RemoteMonitor)
	self.Changed = self._changed.Event
	return self
end

function RemoteMonitor:Record(remote, direction, ...)
	if typeof(remote) ~= "Instance" then return false, "Remote must be an Instance." end
	if not remote:IsA("RemoteEvent") and not remote:IsA("RemoteFunction") then
		return false, "Only RemoteEvent and RemoteFunction instances can be recorded."
	end

	self._nextId += 1
	local arguments = table.pack(...)
	local captured = {}
	for index = 1, math.min(arguments.n, MAX_ARGUMENTS) do
		table.insert(captured, describe(arguments[index]))
	end

	local fullName = "<unavailable>"
	pcall(function() fullName = remote:GetFullName() end)
	local entry = {
		Id = self._nextId,
		Time = os.date("!%Y-%m-%dT%H:%M:%SZ"),
		RemoteName = remote.Name,
		RemotePath = fullName,
		RemoteClass = remote.ClassName,
		Direction = direction == "Inbound" and "Inbound" or "Outbound",
		Arguments = captured,
		Truncated = arguments.n > MAX_ARGUMENTS,
	}
	table.insert(self._entries, 1, entry)
	while #self._entries > MAX_ENTRIES do table.remove(self._entries) end
	self._changed:Fire(self._entries, entry)
	return true, entry
end

function RemoteMonitor:GetEntries(query)
	local needle = string.lower(tostring(query or ""))
	local result = {}
	for _, entry in ipairs(self._entries) do
		local haystack = string.lower(entry.RemoteName .. " " .. entry.RemotePath .. " " .. entry.Direction)
		if needle == "" or string.find(haystack, needle, 1, true) then
			table.insert(result, entry)
		end
	end
	return result
end

function RemoteMonitor:Clear()
	table.clear(self._entries)
	self._changed:Fire(self._entries, nil)
end

function RemoteMonitor:Destroy()
	self._changed:Destroy()
	table.clear(self._entries)
end

return RemoteMonitor