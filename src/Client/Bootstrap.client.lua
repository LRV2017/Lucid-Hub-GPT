--!nonstrict
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local existing = playerGui:FindFirstChild("LucidHubUI")
if existing then existing:Destroy() end

local Core = script.Parent.Core
local Modules = script.Parent.Modules
local Janitor = require(Core.Janitor)
local Config = require(Core.Config)
local Notifications = require(Core.Notifications)
local SessionDiagnostics = require(Modules.SessionDiagnostics)
local InstanceExplorer = require(Modules.InstanceExplorer)
local RemoteMonitor = require(Modules.RemoteMonitor)
local PurchaseLab = require(Modules.PurchaseLab)
local CatalogService = require(Modules.CatalogService)
local CatalogManifest = require(Modules.CatalogManifest)
local MusicPlayer = require(Modules.MusicPlayer)
local App = require(script.Parent.UI.App)

local rootJanitor = Janitor.new()
local services = {
	Janitor = Janitor,
	Config = Config.new(),
	Notifications = Notifications.new(),
	Session = SessionDiagnostics.new(),
	Explorer = InstanceExplorer,
	RemoteMonitor = RemoteMonitor.new(),
	PurchaseLab = PurchaseLab.new(),
	Catalog = CatalogService.new(CatalogManifest),
	Music = MusicPlayer.new(),
}

local ok, result = xpcall(function()
	return App.new(services)
end, debug.traceback)

if not ok then
	warn("[Lucid Hub] Initialization failed:\n" .. tostring(result))
	for _, service in pairs(services) do
		if type(service) == "table" and type(service.Destroy) == "function" then
			pcall(function() service:Destroy() end)
		end
	end
	return
end

local app = result
rootJanitor:Add(script.Destroying:Connect(function()
	app:Destroy()
	for _, service in pairs(services) do
		if type(service) == "table" and type(service.Destroy) == "function" then
			pcall(function() service:Destroy() end)
		end
	end
	rootJanitor:Destroy()
end))

rootJanitor:Add(player.AncestryChanged:Connect(function(_, parent)
	if parent == nil then
		app:Destroy()
		rootJanitor:Destroy()
	end
end))

services.Notifications:Push("Lucid Hub ready", "Studio / owned-experience tools initialized.", "Success")