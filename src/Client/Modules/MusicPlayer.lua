--!strict
local SoundService = game:GetService("SoundService")

local MusicPlayer = {}
MusicPlayer.__index = MusicPlayer

function MusicPlayer.new()
	local sound = Instance.new("Sound")
	sound.Name = "LucidHubMusic"
	sound.Volume = 0.35
	sound.Looped = false
	sound.Parent = SoundService

	local self = setmetatable({
		_sound = sound,
		_queue = {},
		_index = 0,
		_destroyed = false,
	}, MusicPlayer)

	self._endedConnection = sound.Ended:Connect(function()
		self:Next()
	end)
	return self
end

function MusicPlayer:AddTrack(name, assetId)
	local id = tonumber(assetId)
	if not id or id < 1 or id % 1 ~= 0 then
		return false, "Audio ID must be a positive integer."
	end
	table.insert(self._queue, {
		Name = tostring(name or ("Track " .. tostring(id))),
		Id = id,
	})
	if self._index == 0 then self._index = 1 end
	return true
end

function MusicPlayer:Play(index)
	if self._destroyed then return false, "Player has been destroyed." end
	if #self._queue == 0 then return false, "Add an authorized audio asset first." end
	if index then
		self._index = math.clamp(math.floor(index), 1, #self._queue)
	elseif self._index < 1 then
		self._index = 1
	end
	local track = self._queue[self._index]
	self._sound.SoundId = "rbxassetid://" .. tostring(track.Id)
	self._sound:Play()
	return true, track
end

function MusicPlayer:Pause()
	self._sound:Pause()
end

function MusicPlayer:Resume()
	self._sound:Resume()
end

function MusicPlayer:Stop()
	self._sound:Stop()
end

function MusicPlayer:Next()
	if #self._queue == 0 then return false end
	self._index = (self._index % #self._queue) + 1
	return self:Play()
end

function MusicPlayer:Previous()
	if #self._queue == 0 then return false end
	self._index = ((self._index - 2) % #self._queue) + 1
	return self:Play()
end

function MusicPlayer:SetVolume(value)
	self._sound.Volume = math.clamp(tonumber(value) or 0.35, 0, 1)
end

function MusicPlayer:GetQueue()
	return self._queue, self._index
end

function MusicPlayer:GetState()
	local track = self._queue[self._index]
	return {
		Track = track,
		Playing = self._sound.IsPlaying,
		Volume = self._sound.Volume,
		Position = self._sound.TimePosition,
		Length = self._sound.TimeLength,
	}
end

function MusicPlayer:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	self._endedConnection:Disconnect()
	self._sound:Stop()
	self._sound:Destroy()
	table.clear(self._queue)
end

return MusicPlayer