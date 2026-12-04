--!strict
-- Statuses are intentionally conservative: a listed item is not "supported" unless implemented.
return {
	{
		Id = "session.snapshot",
		Name = "Session Snapshot",
		Category = "Diagnostics",
		Status = "Complete",
		Description = "Read-only details about the current place and client session.",
	},
	{
		Id = "visuals.fov",
		Name = "Camera FOV",
		Category = "Visuals",
		Status = "Complete",
		Description = "A local camera preference; does not affect other clients.",
	},
	{
		Id = "explorer.readonly",
		Name = "Instance Explorer",
		Category = "Developer Tools",
		Status = "Complete",
		Description = "Read-only inspection of instances in the current experience.",
	},
	{
		Id = "remote.monitor",
		Name = "Remote Monitor",
		Category = "Developer Tools",
		Status = "Partial",
		Description = "Records calls explicitly passed through your own instrumentation wrapper; no hidden hooks.",
	},
	{
		Id = "purchase.lab",
		Name = "Purchase Test Lab",
		Category = "Developer Tools",
		Status = "Complete",
		Description = "Simulates app-level callbacks locally; never creates a Roblox purchase or entitlement.",
	},
	{
		Id = "catalog.manifest",
		Name = "Catalog Manifest",
		Category = "Developer Tools",
		Status = "Partial",
		Description = "Displays developer-supplied pass and product metadata; does not enumerate undocumented IDs.",
	},
	{
		Id = "experience.registry",
		Name = "Experience Registry",
		Category = "Games",
		Status = "Partial",
		Description = "Searches explicitly verified PlaceId metadata; no game is marked supported without a checked integration.",
	},
	{
		Id = "music.authorized",
		Name = "Authorized Audio Player",
		Category = "Media",
		Status = "Partial",
		Description = "Plays developer-provided Roblox audio asset IDs where the experience has permission.",
	},
	{
		Id = "combat.assist",
		Name = "Combat Assistance",
		Category = "Excluded",
		Status = "Unavailable",
		Description = "Live-game aim assistance, hitbox manipulation, and ESP cheats are not part of this developer toolkit.",
	},
	{
		Id = "movement.exploit",
		Name = "Movement Exploits",
		Category = "Excluded",
		Status = "Unavailable",
		Description = "Executor-style fly, noclip, speed exploits, and unauthorized teleportation are not included.",
	},
}