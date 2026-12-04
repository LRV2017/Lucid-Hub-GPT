--!nonstrict
-- Run from the client in Roblox Studio:
-- local tests = require(game:GetService("Players").LocalPlayer.PlayerScripts.LucidHub.Tests.SmokeTests)
-- assert(tests())

local Core = script.Parent.Parent.Core
local Modules = script.Parent.Parent.Modules

return function()
	local Config = require(Core.Config)
	local config = Config.new()
	config:Set("Theme", "Cyan")
	config:Set("Scale", 0.95)
	assert(config:Get("Theme") == "Cyan", "Theme state did not update")
	assert(config:Get("Scale") == 0.95, "Scale state did not update")
	local encoded = assert(config:Export(), "Config export failed")
	local imported, importError = config:Import(encoded)
	assert(imported, tostring(importError))
	local invalidAccepted = pcall(function() config:Set("Scale", 9) end)
	assert(not invalidAccepted, "Invalid scale should be rejected")

	local Janitor = require(Core.Janitor)
	local cleaned = false
	local janitor = Janitor.new()
	janitor:Add(function() cleaned = true end)
	janitor:Destroy()
	assert(cleaned, "Janitor did not run cleanup")

	local PurchaseLab = require(Modules.PurchaseLab)
	local purchaseLab = PurchaseLab.new()
	local ok, simulated = purchaseLab:Simulate("12345", "GamePass", "Test VIP")
	assert(ok and simulated.Status == "SIMULATED", "Purchase test adapter failed")
	assert(simulated.ProductId == 12345, "Purchase test ID mismatch")
	local invalidPurchase = purchaseLab:Simulate("not-an-id", "GamePass")
	assert(not invalidPurchase, "Invalid purchase ID should be rejected")
	purchaseLab:Destroy()

	local RemoteMonitor = require(Modules.RemoteMonitor)
	local monitor = RemoteMonitor.new()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "LucidSmokeTestRemote"
	local recorded, record = monitor:Record(remote, "Outbound", 17, "sample")
	assert(recorded and record.RemoteName == remote.Name, "Explicit remote record failed")
	assert(#monitor:GetEntries() == 1, "Remote record was not stored")
	monitor:Clear()
	assert(#monitor:GetEntries() == 0, "Remote log did not clear")
	monitor:Destroy()
	remote:Destroy()

	local CatalogService = require(Modules.CatalogService)
	local catalog = CatalogService.new({
		{ Id = 777, Name = "Test Pass", Type = "GamePass", Price = 50 },
		{ Id = 778, Name = "Test Product", Type = "DeveloperProduct", Price = 25 },
	})
	assert(catalog:GetCount() == 2, "Catalog manifest count mismatch")
	assert(#catalog:Search("Test", "All", true) == 2, "Catalog search failed")
	assert(catalog:Search("777", "GamePass", false)[1].Id == 777, "Catalog ID filter failed")

	local Session = require(Modules.SessionDiagnostics).new()
	local snapshot = Session:GetSnapshot()
	assert(type(snapshot.PlaceId) == "number", "Session snapshot missing PlaceId")

	local MusicPlayer = require(Modules.MusicPlayer)
	local music = MusicPlayer.new()
	local added = music:AddTrack("Authorized test audio", 123456789)
	assert(added, "Music queue rejected a numeric asset ID")
	assert(#music:GetQueue() == 1, "Music track was not queued")
	music:Destroy()

	config:Destroy()
	return true
end