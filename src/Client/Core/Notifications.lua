--!strict
local Notifications = {}
Notifications.__index = Notifications

function Notifications.new()
	local self = setmetatable({}, Notifications)
	self._event = Instance.new("BindableEvent")
	self.Changed = self._event.Event
	self._items = {}
	self._nextId = 0
	return self
end

function Notifications:Push(title, message, kind)
	self._nextId += 1
	local item = {
		Id = self._nextId,
		Title = tostring(title or "Lucid Hub"),
		Message = tostring(message or ""),
		Kind = kind or "Info",
		CreatedAt = os.clock(),
	}
	table.insert(self._items, item)
	while #self._items > 5 do table.remove(self._items, 1) end
	self._event:Fire(self._items, item)
	return item.Id
end

function Notifications:GetAll()
	return self._items
end

function Notifications:Destroy()
	self._event:Destroy()
	table.clear(self._items)
end

return Notifications