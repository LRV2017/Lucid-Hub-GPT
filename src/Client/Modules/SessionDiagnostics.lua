--!strict
local Players = game:GetService("Players")
local Stats = game:GetService("Stats")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SessionDiagnostics = {}
SessionDiagnostics.__index = SessionDiagnostics

function SessionDiagnostics.new()
	return setmetatable({ _startedAt = os.clock() }, SessionDiagnostics)
end

function SessionDiagnostics:GetSnapshot()
	local snapshot = {
		PlaceId = game.PlaceId,
		UniverseId = game.GameId,
		PlayerCount = #Players:GetPlayers(),
		MaxPlayers = Players.MaxPlayers,
		ElapsedSeconds = math.max(0, math.floor(os.clock() - self._startedAt)),
		IsStudio = RunService:IsStudio(),
		PhysicsFps = nil,
		MemoryMb = nil,
		FieldOfView = nil,
	}

	local okFps, fps = pcall(function() return Workspace:GetRealPhysicsFPS() end)
	if okFps and type(fps) == "number" then snapshot.PhysicsFps = math.floor(fps + 0.5) end

	local okMemory, memory = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
	if okMemory and type(memory) == "number" then snapshot.MemoryMb = math.floor(memory * 10 + 0.5) / 10 end

	local camera = Workspace.CurrentCamera
	if camera then snapshot.FieldOfView = math.floor(camera.FieldOfView + 0.5) end

	return snapshot
end

function SessionDiagnostics:FormatElapsed(seconds)
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	local remaining = seconds % 60
	return ("%02d:%02d:%02d"):format(hours, minutes, remaining)
end

return SessionDiagnostics