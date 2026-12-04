--!nonstrict
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local Components = require(script.Parent.Components)
local Theme = require(script.Parent.Parent.Core.Theme)
local FeatureRegistry = require(game:GetService("ReplicatedStorage"):WaitForChild("LucidHubShared"):WaitForChild("FeatureRegistry"))
local GameRegistry = require(script.Parent.Parent.Modules.GameRegistry)

local App = {}
App.__index = App

local NAV_ITEMS = {
	{ Id = "Home", Label = "Home", Glyph = "⌂" },
	{ Id = "Visuals", Label = "Visuals", Glyph = "◈" },
	{ Id = "Session", Label = "Session", Glyph = "◷" },
	{ Id = "Explorer", Label = "Instance Explorer", Glyph = "▦" },
	{ Id = "Remote", Label = "Remote Monitor", Glyph = "⌁" },
	{ Id = "Purchase", Label = "Purchase Lab", Glyph = "◇" },
	{ Id = "Catalog", Label = "Catalog", Glyph = "▤" },
	{ Id = "Games", Label = "Experience Registry", Glyph = "▣" },
	{ Id = "Music", Label = "Music", Glyph = "♫" },
	{ Id = "Features", Label = "Feature Status", Glyph = "☷" },
	{ Id = "Settings", Label = "Settings", Glyph = "⚙" },
}

local function formatValue(value)
	if value == nil then return "Unavailable" end
	return tostring(value)
end

function App.new(services)
	local self = setmetatable({}, App)
	self.Services = services
	self.Config = services.Config
	self.Janitor = services.Janitor.new()
	self.CurrentPage = "Home"
	self.SelectedInstance = Workspace
	self._navButtons = {}
	self._dragging = false
	self._minimized = false
	self._crosshairEnabled = false
	self._cameraFov = Workspace.CurrentCamera and Workspace.CurrentCamera.FieldOfView or 70
	self:_build()
	self:_renderPage("Home")
	self:_connect()
	self:_showIntro()
	return self
end

function App:_accent()
	return Theme.GetAccent(self.Config:Get("Theme"))
end

function App:_notify(title, message, kind)
	self.Services.Notifications:Push(title, message, kind or "Info")
end

function App:_label(parent, text, size, color, font)
	return Components.Label(parent, text, size, color, font)
end

function App:_button(parent, text, callback, accent)
	local button = Components.Button(parent, text, accent or self:_accent(), callback)
	return button
end

function App:_panel(parent, title)
	return Components.Panel(parent, title, self:_accent())
end

function App:_vertical(parent, padding)
	local layout = Components.Create("UIListLayout", {
		Padding = UDim.new(0, padding or 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, parent)
	return layout
end

function App:_build()
	local config = self.Config
	local scale = config:Get("Scale")
	local player = Players.LocalPlayer

	self.Gui = Components.Create("ScreenGui", {
		Name = "LucidHubUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 40,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, player:WaitForChild("PlayerGui"))
	self.Janitor:Add(self.Gui)

	self.Window = Components.Create("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(860, 590),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, self.Gui)
	Components.Corner(self.Window, 16)
	Components.Stroke(self.Window, self:_accent(), 0.28)
	self.WindowScale = Components.Create("UIScale", { Scale = scale }, self.Window)
	Components.Create("UISizeConstraint", {
		MinSize = Vector2.new(600, 420),
		MaxSize = Vector2.new(1100, 780),
	}, self.Window)

	self.Topbar = Components.Create("Frame", {
		Name = "Topbar",
		BackgroundColor3 = Theme.Surface,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 54),
	}, self.Window)
	Components.Create("Frame", {
		BackgroundColor3 = Theme.Border,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
	}, self.Topbar)

	local brandMark = Components.Create("Frame", {
		BackgroundColor3 = self:_accent(),
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(17, 15),
		Size = UDim2.fromOffset(23, 23),
	}, self.Topbar)
	Components.Corner(brandMark, 7)
	self:_label(brandMark, "L", 15, Theme.Background, Enum.Font.GothamBlack).Size = UDim2.fromScale(1, 1)

	local wordmark = self:_label(self.Topbar, "lucid", 17, Theme.Text, Enum.Font.GothamBold)
	wordmark.Position = UDim2.fromOffset(49, 9)
	wordmark.Size = UDim2.fromOffset(44, 30)
	local version = self:_label(self.Topbar, "HUB  /  1.0", 9, Theme.Muted, Enum.Font.GothamMedium)
	version.Position = UDim2.fromOffset(95, 15)
	version.Size = UDim2.fromOffset(70, 20)
	local scope = self:_label(self.Topbar, "STUDIO TOOLKIT", 9, Theme.Muted, Enum.Font.GothamMedium)
	scope.Position = UDim2.fromOffset(173, 17)
	scope.Size = UDim2.fromOffset(110, 18)

	self.Search = Components.Input(self.Topbar, "Search pages…")
	self.Search.Position = UDim2.new(1, -250, 0, 13)
	self.Search.Size = UDim2.fromOffset(150, 28)

	self.MinimizeButton = self:_button(self.Topbar, "—", function()
		self._minimized = not self._minimized
		self.Body.Visible = not self._minimized
		self.MinimizeButton.Text = self._minimized and "+" or "—"
		self.Window.Size = self._minimized and UDim2.fromOffset(860, 54) or UDim2.fromOffset(860, 590)
	end)
	self.MinimizeButton.Position = UDim2.new(1, -82, 0, 13)
	self.MinimizeButton.Size = UDim2.fromOffset(30, 28)
	self.CloseButton = self:_button(self.Topbar, "×", function()
		self.Window.Visible = false
	end)
	self.CloseButton.Position = UDim2.new(1, -14, 0, 13)
	self.CloseButton.AnchorPoint = Vector2.new(1, 0)
	self.CloseButton.Size = UDim2.fromOffset(30, 28)

	self.Body = Components.Create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 55),
		Size = UDim2.new(1, 0, 1, -55),
	}, self.Window)

	self.Sidebar = Components.Create("Frame", {
		Name = "Sidebar",
		BackgroundColor3 = Theme.Surface,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 184, 1, 0),
	}, self.Body)
	Components.Padding(self.Sidebar, 10, 10, 13, 10)
	self.SidebarLayout = self:_vertical(self.Sidebar, 5)

	self.NavHeader = self:_label(self.Sidebar, "WORKSPACE", 9, Theme.Muted, Enum.Font.GothamBold)
	self.NavHeader.Size = UDim2.new(1, 0, 0, 20)
	self.NavHeader.LayoutOrder = 0

	for index, item in ipairs(NAV_ITEMS) do
		local pageId = item.Id
		local button = self:_button(self.Sidebar, item.Glyph .. "    " .. item.Label, function()
			self:_renderPage(pageId)
		end)
		button.Name = "Nav_" .. item.Id
		button.TextXAlignment = Enum.TextXAlignment.Left
		button.Size = UDim2.new(1, 0, 0, 35)
		button.LayoutOrder = index
		Components.Padding(button, 10, 8, 0, 0)
		self._navButtons[item.Id] = button
	end

	local footer = self:_label(self.Sidebar, "LOCAL SESSION  •  SAFE MODE", 8, Theme.Muted, Enum.Font.GothamMedium)
	footer.Size = UDim2.new(1, 0, 0, 24)
	footer.LayoutOrder = 99

	self.Content = Components.Create("ScrollingFrame", {
		Name = "Content",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 184, 0, 0),
		Size = UDim2.new(1, -184, 1, 0),
		ScrollBarImageColor3 = self:_accent(),
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, self.Body)
	Components.Padding(self.Content, 21, 21, 20, 24)
	self.ContentLayout = self:_vertical(self.Content, 13)

	self.ToastLayer = Components.Create("Frame", {
		Name = "ToastLayer",
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -330, 0, 66),
		Size = UDim2.fromOffset(310, 300),
	}, self.Gui)
	self:_vertical(self.ToastLayer, 8)

	self.Crosshair = Components.Create("Frame", {
		Name = "LucidCrosshair",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1,
		Visible = false,
	}, self.Gui)
	Components.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(2, 12),
		BackgroundColor3 = self:_accent(),
		BorderSizePixel = 0,
	}, self.Crosshair)
	Components.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(12, 2),
		BackgroundColor3 = self:_accent(),
		BorderSizePixel = 0,
	}, self.Crosshair)
end

function App:_connect()
	self.Janitor:Add(self.Search:GetPropertyChangedSignal("Text"):Connect(function()
		self:_filterNavigation(self.Search.Text)
	end))

	self.Janitor:Add(self.Services.Notifications.Changed:Connect(function(_, item)
		if self.Config:Get("Notifications") and item then self:_toast(item) end
	end))

	self.Janitor:Add(self.Config.Changed:Connect(function(key)
		if key == "Scale" then
			if not self._minimized then
				self.WindowScale.Scale = self.Config:Get("Scale")
			end
		elseif key == "ShowSidebar" then
			self.Sidebar.Visible = self.Config:Get("ShowSidebar")
			self.Content.Position = self.Sidebar.Visible and UDim2.new(0, 184, 0, 0) or UDim2.new(0, 0, 0, 0)
			self.Content.Size = self.Sidebar.Visible and UDim2.new(1, -184, 1, 0) or UDim2.new(1, 0, 1, 0)
		elseif key == "Notifications" then
			self.ToastLayer.Visible = self.Config:Get("Notifications")
		elseif key == "Theme" then
			self:_renderPage(self.CurrentPage)
		end
	end))

	local dragging = false
	local dragStart
	local startPosition
	self.Janitor:Add(self.Topbar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPosition = self.Window.Position
		end
	end))
	self.Janitor:Add(UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			self.Window.Position = UDim2.new(
				startPosition.X.Scale, startPosition.X.Offset + delta.X,
				startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
			)
		end
	end))
	self.Janitor:Add(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	self.Janitor:Add(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.KeyCode.Name == self.Config:Get("ToggleKey") then
			self.Window.Visible = not self.Window.Visible
		elseif input.KeyCode == Enum.KeyCode.B and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
			self.Config:Set("ShowSidebar", not self.Config:Get("ShowSidebar"))
		elseif input.KeyCode == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
			self.Window.Visible = true
			self.Search:CaptureFocus()
		elseif input.KeyCode == Enum.KeyCode.Escape then
			if self.Intro then
				self.Intro:Destroy()
				self.Intro = nil
			elseif self.Search:IsFocused() then
				self.Search:ReleaseFocus()
			end
		end
	end))

	self.Sidebar.Visible = self.Config:Get("ShowSidebar")
	if not self.Config:Get("Notifications") then self.ToastLayer.Visible = false end
end

function App:_showIntro()
	local overlay = Components.Create("Frame", {
		Name = "IntroOverlay",
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 50,
	}, self.Window)
	self.Intro = overlay
	local title = self:_label(overlay, "lucid", 28, Theme.Text, Enum.Font.GothamBlack)
	title.AnchorPoint = Vector2.new(0.5, 0.5)
	title.Position = UDim2.fromScale(0.5, 0.47)
	title.Size = UDim2.fromOffset(240, 42)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.ZIndex = 51
	local subtitle = self:_label(overlay, "HUB 1.0  ·  DEVELOPMENT TOOLKIT", 9, self:_accent(), Enum.Font.GothamBold)
	subtitle.AnchorPoint = Vector2.new(0.5, 0.5)
	subtitle.Position = UDim2.fromScale(0.5, 0.55)
	subtitle.Size = UDim2.fromOffset(260, 20)
	subtitle.TextXAlignment = Enum.TextXAlignment.Center
	subtitle.ZIndex = 51
	if self.Config:Get("LowEffects") or not self.Config:Get("Animations") then
		task.delay(0.25, function()
			if overlay.Parent then overlay:Destroy(); self.Intro = nil end
		end)
	else
		task.delay(0.55, function()
			if not overlay.Parent then return end
			local fade = TweenService:Create(overlay, TweenInfo.new(0.35), { BackgroundTransparency = 1 })
			TweenService:Create(title, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			TweenService:Create(subtitle, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			fade:Play()
			fade.Completed:Connect(function()
				if overlay.Parent then overlay:Destroy() end
				self.Intro = nil
			end)
		end)
	end
end

function App:_filterNavigation(query)
	local needle = string.lower(tostring(query or ""))
	for _, item in ipairs(NAV_ITEMS) do
		local button = self._navButtons[item.Id]
		button.Visible = needle == "" or string.find(string.lower(item.Label), needle, 1, true) ~= nil
	end
end

function App:_toast(item)
	if not self.ToastLayer then return end
	local color = Theme.Muted
	if item.Kind == "Success" then color = Theme.Success end
	if item.Kind == "Warning" then color = Theme.Warning end
	if item.Kind == "Error" then color = Theme.Danger end

	local toast = Components.Create("Frame", {
		BackgroundColor3 = Theme.SurfaceRaised,
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 68),
	}, self.ToastLayer)
	Components.Corner(toast, 10)
	Components.Stroke(toast, color, 0.12)
	Components.Padding(toast, 12, 12, 7, 7)
	local title = self:_label(toast, item.Title, 12, color, Enum.Font.GothamBold)
	title.Size = UDim2.new(1, 0, 0, 20)
	local message = self:_label(toast, item.Message, 10, Theme.Text)
	message.Position = UDim2.fromOffset(0, 22)
	message.Size = UDim2.new(1, 0, 0, 32)
	message.TextYAlignment = Enum.TextYAlignment.Top
	if self.Config:Get("LowEffects") or not self.Config:Get("Animations") then
		toast.BackgroundTransparency = 0.04
	else
		toast.BackgroundTransparency = 1
		TweenService:Create(toast, TweenInfo.new(0.18), { BackgroundTransparency = 0.04 }):Play()
	end
	Debris:AddItem(toast, 4.2)
end

function App:_clearContent()
	for _, child in ipairs(self.Content:GetChildren()) do
		if not child:IsA("UIPadding") and not child:IsA("UIListLayout") then
			child:Destroy()
		end
	end
end

function App:_heading(parent, title, subtitle)
	local heading = Components.Create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 58),
	}, parent)
	local titleLabel = self:_label(heading, title, 22, Theme.Text, Enum.Font.GothamBold)
	titleLabel.Size = UDim2.new(1, 0, 0, 30)
	local sub = self:_label(heading, subtitle, 11, Theme.Muted)
	sub.Position = UDim2.fromOffset(0, 31)
	sub.Size = UDim2.new(1, 0, 0, 22)
end

function App:_renderPage(pageName)
	if not self.Content then return end
	self.CurrentPage = pageName
	self:_clearContent()
	for id, button in pairs(self._navButtons) do
		button.BackgroundColor3 = id == pageName and self:_accent():Lerp(Theme.SurfaceRaised, 0.72) or Theme.SurfaceRaised
		button.TextColor3 = id == pageName and self:_accent() or Theme.Text
	end
	self.Search.Text = ""

	local builders = {
		Home = self._pageHome,
		Visuals = self._pageVisuals,
		Session = self._pageSession,
		Explorer = self._pageExplorer,
		Remote = self._pageRemote,
		Purchase = self._pagePurchase,
		Catalog = self._pageCatalog,
		Games = self._pageGames,
		Music = self._pageMusic,
		Features = self._pageFeatures,
		Settings = self._pageSettings,
	}
	local builder = builders[pageName] or self._pageHome
	builder(self, self.Content)
end

function App:_pageHome(parent)
	self:_heading(parent, "Welcome to Lucid Hub", "A calm, modular developer workspace for experiences you own.")
	local hero = self:_panel(parent)
	hero.Size = UDim2.new(1, 0, 0, 138)
	local accent = Components.Create("Frame", {
		BackgroundColor3 = self:_accent(),
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(3, 92),
		Position = UDim2.fromOffset(0, 10),
	}, hero)
	Components.Corner(accent, 2)
	local headline = self:_label(hero, "Build. Inspect. Validate.", 20, Theme.Text, Enum.Font.GothamBold)
	headline.Position = UDim2.fromOffset(14, 7)
	headline.Size = UDim2.new(1, -25, 0, 30)
	local copy = self:_label(hero, "Lucid keeps development tools in one place without injecting into other experiences or faking Roblox transactions.", 12, Theme.Muted)
	copy.Position = UDim2.fromOffset(14, 41)
	copy.Size = UDim2.new(1, -25, 0, 42)
	copy.TextYAlignment = Enum.TextYAlignment.Top
	local status = Components.Pill(hero, "STUDIO / OWNED EXPERIENCE SCOPE", self:_accent():Lerp(Theme.Surface, 0.72))
	status.Position = UDim2.fromOffset(14, 93)

	local statsPanel = self:_panel(parent, "QUICK ACCESS")
	statsPanel.Size = UDim2.new(1, 0, 0, 126)
	local row = Components.Create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 29),
		Size = UDim2.new(1, 0, 0, 78),
	}, statsPanel)
	local actions = {
		{ Text = "Session snapshot", Page = "Session", Caption = "Place and client stats" },
		{ Text = "Instance explorer", Page = "Explorer", Caption = "Read-only hierarchy" },
		{ Text = "Purchase test lab", Page = "Purchase", Caption = "Local callback simulation" },
	}
	for index, action in ipairs(actions) do
		local targetPage = action.Page
		local actionText = action.Text
		local actionCaption = action.Caption
		local card = Components.Create("Frame", {
			BackgroundColor3 = Theme.SurfaceRaised,
			BorderSizePixel = 0,
			Position = UDim2.new((index - 1) / 3, 0, 0, 0),
			Size = UDim2.new(1 / 3, -7, 1, 0),
		}, row)
		Components.Corner(card, 9)
		local button = self:_button(card, actionText, function() self:_renderPage(targetPage) end)
		button.Position = UDim2.fromOffset(7, 7)
		button.Size = UDim2.new(1, -14, 0, 30)
		local caption = self:_label(card, actionCaption, 9, Theme.Muted)
		caption.Position = UDim2.fromOffset(8, 43)
		caption.Size = UDim2.new(1, -16, 0, 22)
	end

	local note = self:_panel(parent, "PROJECT STATUS")
	note.Size = UDim2.new(1, 0, 0, 112)
	local noteText = self:_label(note, "Core interface and safe developer tools are being assembled. Remote capture is opt-in instrumentation in code you control. Purchase Lab emits local SIMULATED events only. Modules without verified behavior remain clearly marked.", 11, Theme.Muted)
	noteText.Position = UDim2.fromOffset(0, 30)
	noteText.Size = UDim2.new(1, 0, 0, 65)
	noteText.TextYAlignment = Enum.TextYAlignment.Top
end

function App:_pageVisuals(parent)
	self:_heading(parent, "Visual preferences", "Local camera and interface cosmetics. These settings do not affect other players.")
	local panel = self:_panel(parent, "CAMERA FIELD OF VIEW")
	panel.Size = UDim2.new(1, 0, 0, 116)
	local current = Workspace.CurrentCamera and math.floor(Workspace.CurrentCamera.FieldOfView) or 70
	local value = self:_label(panel, "Current FOV: " .. tostring(current) .. "°", 13, Theme.Text, Enum.Font.GothamSemibold)
	value.Position = UDim2.fromOffset(0, 31)
	value.Size = UDim2.new(1, 0, 0, 24)
	local minus = self:_button(panel, "− 5", function()
		local camera = Workspace.CurrentCamera
		if camera then camera.FieldOfView = math.clamp(camera.FieldOfView - 5, 50, 120); value.Text = "Current FOV: " .. math.floor(camera.FieldOfView) .. "°" end
	end)
	minus.Position = UDim2.fromOffset(0, 65)
	minus.Size = UDim2.fromOffset(75, 29)
	local plus = self:_button(panel, "+ 5", function()
		local camera = Workspace.CurrentCamera
		if camera then camera.FieldOfView = math.clamp(camera.FieldOfView + 5, 50, 120); value.Text = "Current FOV: " .. math.floor(camera.FieldOfView) .. "°" end
	end)
	plus.Position = UDim2.fromOffset(84, 65)
	plus.Size = UDim2.fromOffset(75, 29)
	local reset = self:_button(panel, "Reset", function()
		local camera = Workspace.CurrentCamera
		if camera then camera.FieldOfView = 70; value.Text = "Current FOV: 70°" end
	end)
	reset.Position = UDim2.fromOffset(168, 65)
	reset.Size = UDim2.fromOffset(75, 29)

	local crosshair = self:_panel(parent, "CENTER RETICLE")
	crosshair.Size = UDim2.new(1, 0, 0, 90)
	local copy = self:_label(crosshair, "A small local screen reticle for camera alignment and UI testing.", 11, Theme.Muted)
	copy.Position = UDim2.fromOffset(0, 28)
	copy.Size = UDim2.new(1, -110, 0, 42)
	local toggle
	toggle = self:_button(crosshair, self._crosshairEnabled and "Disable" or "Enable", function()
		self._crosshairEnabled = not self._crosshairEnabled
		self.Crosshair.Visible = self._crosshairEnabled
		toggle.Text = self._crosshairEnabled and "Disable" or "Enable"
	end)
	toggle.Position = UDim2.new(1, -92, 0, 36)
	toggle.Size = UDim2.fromOffset(82, 30)
end

function App:_pageSession(parent)
	self:_heading(parent, "Session diagnostics", "Read-only details from the current client session.")
	local snapshot = self.Services.Session:GetSnapshot()
	local panel = self:_panel(parent, "CURRENT EXPERIENCE")
	panel.Size = UDim2.new(1, 0, 0, 258)
	local values = {
		{ "Place ID", snapshot.PlaceId },
		{ "Universe ID", snapshot.UniverseId },
		{ "Players", tostring(snapshot.PlayerCount) .. " / " .. tostring(snapshot.MaxPlayers) },
		{ "Session uptime", self.Services.Session:FormatElapsed(snapshot.ElapsedSeconds) },
		{ "Studio session", snapshot.IsStudio and "Yes" or "No" },
		{ "Physics FPS", snapshot.PhysicsFps },
		{ "Client memory", snapshot.MemoryMb and (tostring(snapshot.MemoryMb) .. " MB") or nil },
		{ "Camera FOV", snapshot.FieldOfView and (tostring(snapshot.FieldOfView) .. "°") or nil },
	}
	for index, pair in ipairs(values) do
		local y = 30 + (index - 1) * 25
		local key = self:_label(panel, pair[1], 11, Theme.Muted)
		key.Position = UDim2.fromOffset(0, y)
		key.Size = UDim2.new(0.48, 0, 0, 22)
		local value = self:_label(panel, formatValue(pair[2]), 11, Theme.Text, Enum.Font.GothamMedium)
		value.Position = UDim2.new(0.5, 0, 0, y)
		value.Size = UDim2.new(0.5, 0, 0, 22)
	end
	local refresh = self:_button(panel, "Refresh snapshot", function()
		self:_renderPage("Session")
		self:_notify("Session refreshed", "Read-only diagnostics updated.", "Success")
	end)
	refresh.Position = UDim2.new(1, -132, 1, -34)
	refresh.Size = UDim2.fromOffset(120, 27)
end

function App:_pageExplorer(parent)
	self:_heading(parent, "Instance explorer", "Browse the current place hierarchy in read-only mode.")
	local current = self.SelectedInstance or Workspace
	local summary = self.Services.Explorer:GetSummary(current)
	local panel = self:_panel(parent, "SELECTED INSTANCE")
	panel.Size = UDim2.new(1, 0, 0, 104)
	local path = self:_label(panel, summary and summary.FullName or "Workspace", 11, Theme.Text, Enum.Font.GothamMedium)
	path.Position = UDim2.fromOffset(0, 29)
	path.Size = UDim2.new(1, 0, 0, 25)
	path.TextTruncate = Enum.TextTruncate.AtEnd
	local detail = self:_label(panel, summary and (summary.ClassName .. "  •  " .. tostring(summary.ChildCount) .. " children") or "", 10, Theme.Muted)
	detail.Position = UDim2.fromOffset(0, 56)
	detail.Size = UDim2.new(1, 0, 0, 20)
	local up = self:_button(panel, "Parent", function()
		if current.Parent then self.SelectedInstance = current.Parent end
		self:_renderPage("Explorer")
	end)
	up.Position = UDim2.new(1, -88, 0, 28)
	up.Size = UDim2.fromOffset(78, 27)

	local roots = Components.Create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 32),
	}, parent)
	local rootNames = { "Workspace", "ReplicatedStorage", "Lighting", "SoundService", "StarterGui" }
	for index, name in ipairs(rootNames) do
		local rootName = name
		local rootButton = self:_button(roots, rootName, function()
			self.SelectedInstance = game:GetService(rootName)
			self:_renderPage("Explorer")
		end)
		rootButton.Position = UDim2.new((index - 1) / #rootNames, 0, 0, 0)
		rootButton.Size = UDim2.new(1 / #rootNames, -4, 1, 0)
	end

	local listPanel = self:_panel(parent, "CHILD INSTANCES")
	listPanel.Size = UDim2.new(1, 0, 0, 270)
	local search = Components.Input(listPanel, "Filter children…")
	search.Position = UDim2.fromOffset(0, 28)
	search.Size = UDim2.new(1, 0, 0, 29)
	local list = Components.Create("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 65),
		Size = UDim2.new(1, 0, 1, -72),
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, listPanel)
	local layout = self:_vertical(list, 4)

	local function populate(query)
		for _, child in ipairs(list:GetChildren()) do
			if not child:IsA("UIListLayout") then child:Destroy() end
		end
		local children = self.Services.Explorer:GetChildren(current, query)
		for index, child in ipairs(children) do
			local selectedChild = child
			local childButton = self:_button(list, selectedChild.Name .. "   ·   " .. selectedChild.ClassName, function()
				self.SelectedInstance = selectedChild
				self:_renderPage("Explorer")
			end)
			childButton.Size = UDim2.new(1, -4, 0, 30)
			childButton.LayoutOrder = index
			childButton.TextXAlignment = Enum.TextXAlignment.Left
			Components.Padding(childButton, 9, 8, 0, 0)
		end
		if #children == 0 then
			local empty = self:_label(list, "No matching children.", 11, Theme.Muted)
			empty.Size = UDim2.new(1, 0, 0, 28)
		end
	end
	populate("")
	search:GetPropertyChangedSignal("Text"):Connect(function() populate(search.Text) end)
end

function App:_pageRemote(parent)
	self:_heading(parent, "Remote monitor", "An opt-in log for RemoteEvents and RemoteFunctions in code you control.")
	local panel = self:_panel(parent, "INSTRUMENTATION MODE")
	panel.Size = UDim2.new(1, 0, 0, 132)
	local text = self:_label(panel, "No hidden hooks or automatic interception are used. Add an explicit RemoteMonitor:Record(remote, direction, ...) call beside your own remote code to record arguments for debugging.", 11, Theme.Muted)
	text.Position = UDim2.fromOffset(0, 29)
	text.Size = UDim2.new(1, 0, 0, 55)
	text.TextYAlignment = Enum.TextYAlignment.Top
	local example = self:_label(panel, 'Example: monitor:Record(MyRemote, "Outbound", payload)', 10, self:_accent(), Enum.Font.Code)
	example.Position = UDim2.fromOffset(0, 88)
	example.Size = UDim2.new(1, 0, 0, 22)

	local logs = self.Services.RemoteMonitor:GetEntries()
	local logPanel = self:_panel(parent, "RECENT EVENTS  ·  " .. tostring(#logs))
	logPanel.Size = UDim2.new(1, 0, 0, 270)
	local clear = self:_button(logPanel, "Clear", function()
		self.Services.RemoteMonitor:Clear()
		self:_renderPage("Remote")
	end)
	clear.Position = UDim2.new(1, -72, 0, 25)
	clear.Size = UDim2.fromOffset(62, 25)
	local refresh = self:_button(logPanel, "Refresh", function() self:_renderPage("Remote") end)
	refresh.Position = UDim2.new(1, -148, 0, 25)
	refresh.Size = UDim2.fromOffset(68, 25)
	local list = Components.Create("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 61),
		Size = UDim2.new(1, 0, 1, -67),
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, logPanel)
	self:_vertical(list, 4)
	for index, entry in ipairs(logs) do
		local loggedEntry = entry
		local row = self:_button(list, loggedEntry.Direction .. "  ·  " .. loggedEntry.RemoteName .. "  ·  " .. tostring(#loggedEntry.Arguments) .. " args", function()
			local args = {}
			for argIndex, argument in ipairs(loggedEntry.Arguments) do
				table.insert(args, tostring(argIndex) .. ". " .. argument.Type .. " = " .. argument.Value)
			end
			self:_notify(loggedEntry.RemoteClass .. " / " .. loggedEntry.RemoteName, table.concat(args, "   |   "), "Info")
		end)
		row.Size = UDim2.new(1, -4, 0, 31)
		row.LayoutOrder = index
		row.TextXAlignment = Enum.TextXAlignment.Left
		Components.Padding(row, 9, 6, 0, 0)
	end
	if #logs == 0 then
		local empty = self:_label(list, "No events recorded. Add explicit instrumentation to your own remote calls.", 11, Theme.Muted)
		empty.Size = UDim2.new(1, 0, 0, 34)
	end
end

function App:_pagePurchase(parent)
	self:_heading(parent, "Purchase test lab", "Validate client-side UI reactions using a local simulated callback.")
	local panel = self:_panel(parent, "SIMULATED TEST EVENT")
	panel.Size = UDim2.new(1, 0, 0, 230)
	local warning = self:_label(panel, "SIMULATION ONLY  ·  No Marketplace prompt, purchase completion, currency, or entitlement is created.", 10, Theme.Warning, Enum.Font.GothamSemibold)
	warning.Position = UDim2.fromOffset(0, 28)
	warning.Size = UDim2.new(1, 0, 0, 32)
	local idInput = Components.Input(panel, "Numeric item ID")
	idInput.Position = UDim2.fromOffset(0, 69)
	idInput.Size = UDim2.new(1, 0, 0, 32)
	local nameInput = Components.Input(panel, "Display name (optional)")
	nameInput.Position = UDim2.fromOffset(0, 110)
	nameInput.Size = UDim2.new(1, 0, 0, 32)

	local types = { "GamePass", "DeveloperProduct", "Asset", "Bundle", "Subscription" }
	local selectedType = 1
	local typeButton
	typeButton = self:_button(panel, "Type: " .. types[selectedType] .. "  ▾", function()
		selectedType = selectedType % #types + 1
		typeButton.Text = "Type: " .. types[selectedType] .. "  ▾"
	end)
	typeButton.Position = UDim2.fromOffset(0, 154)
	typeButton.Size = UDim2.fromOffset(180, 30)
	local output = self:_label(panel, "Waiting for a test event.", 10, Theme.Muted)
	output.Position = UDim2.new(0, 192, 0, 155)
	output.Size = UDim2.new(1, -195, 0, 42)
	output.TextYAlignment = Enum.TextYAlignment.Top
	local simulate = self:_button(panel, "Simulate test callback", function()
		local ok, result = self.Services.PurchaseLab:Simulate(idInput.Text, types[selectedType], nameInput.Text)
		if ok then
			output.TextColor3 = Theme.Success
			output.Text = result.Status .. "  ·  " .. result.ProductType .. " #" .. tostring(result.ProductId)
			self:_notify("Test callback emitted", "Local simulation only; no Roblox transaction occurred.", "Success")
		else
			output.TextColor3 = Theme.Danger
			output.Text = result
		end
	end)
	simulate.Position = UDim2.fromOffset(0, 192)
	simulate.Size = UDim2.fromOffset(180, 29)

	local help = self:_panel(parent, "INTEGRATION")
	help.Size = UDim2.new(1, 0, 0, 80)
	local helpText = self:_label(help, "Subscribe to PurchaseLab.Simulated from your own test UI and assert that your confirmation screen, receipt preview, and analytics mock respond correctly. Never treat this local signal as proof of a real purchase.", 10, Theme.Muted)
	helpText.Position = UDim2.fromOffset(0, 28)
	helpText.Size = UDim2.new(1, 0, 0, 43)
	helpText.TextYAlignment = Enum.TextYAlignment.Top
end

function App:_pageCatalog(parent)
	self:_heading(parent, "Catalog manifest", "A searchable view of pass and product metadata supplied by the experience developer.")
	local count = self.Services.Catalog:GetCount()
	local panel = self:_panel(parent, "DEVELOPER CATALOG  ·  " .. tostring(count) .. " ITEMS")
	panel.Size = UDim2.new(1, 0, 0, 315)
	local copy = self:_label(panel, "This page does not scan Roblox internals or guess product IDs. Add entries to CatalogManifest.lua for products belonging to your own experience; unsupported metadata is left blank.", 11, Theme.Muted)
	copy.Position = UDim2.fromOffset(0, 29)
	copy.Size = UDim2.new(1, 0, 0, 55)
	copy.TextYAlignment = Enum.TextYAlignment.Top
	local search = Components.Input(panel, "Search name or ID…")
	search.Position = UDim2.fromOffset(0, 91)
	search.Size = UDim2.new(1, 0, 0, 30)
	local results = Components.Create("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 130),
		Size = UDim2.new(1, 0, 1, -137),
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, panel)
	self:_vertical(results, 4)
	local function update()
		for _, child in ipairs(results:GetChildren()) do
			if not child:IsA("UIListLayout") then child:Destroy() end
		end
		local items = self.Services.Catalog:Search(search.Text, "All", true)
		if #items == 0 then
			local empty = self:_label(results, "No matching manifest items. Add your own verified entries to CatalogManifest.lua.", 10, Theme.Muted)
			empty.Size = UDim2.new(1, 0, 0, 38)
			return
		end
		for index, item in ipairs(items) do
			local price = item.Price and ("R$ " .. tostring(item.Price)) or "Price unavailable"
			local offSale = item.OffSale and "  ·  Off sale" or ""
			local line = self:_label(results, item.Name .. "  ·  " .. item.Type .. "  ·  ID " .. tostring(item.Id) .. "  ·  " .. price .. offSale, 10, Theme.Text)
			line.Size = UDim2.new(1, -6, 0, 26)
			line.LayoutOrder = index
		end
	end
	search:GetPropertyChangedSignal("Text"):Connect(update)
	update()
end

function App:_pageGames(parent)
	self:_heading(parent, "Experience registry", "Verified experience metadata, without empty per-game exploit pages.")
	local snapshot = self.Services.Session:GetSnapshot()
	local currentEntry = nil
	for _, entry in ipairs(GameRegistry.GetAll()) do
		if entry.PlaceId == snapshot.PlaceId then
			currentEntry = entry
			break
		end
	end

	local current = self:_panel(parent, "CURRENT EXPERIENCE")
	current.Size = UDim2.new(1, 0, 0, 112)
	local currentName = currentEntry and currentEntry.Name or "Unregistered experience"
	local name = self:_label(current, currentName, 14, Theme.Text, Enum.Font.GothamSemibold)
	name.Position = UDim2.fromOffset(0, 29)
	name.Size = UDim2.new(1, 0, 0, 24)
	local meta = self:_label(current, "Place ID  " .. tostring(snapshot.PlaceId) .. "    ·    Players  " .. tostring(snapshot.PlayerCount) .. "/" .. tostring(snapshot.MaxPlayers), 10, Theme.Muted)
	meta.Position = UDim2.fromOffset(0, 57)
	meta.Size = UDim2.new(1, 0, 0, 22)
	local status = self:_label(current, currentEntry and currentEntry.Status or "No verified module or compatibility claim exists for this place.", 9, currentEntry and Theme.Success or Theme.Warning)
	status.Position = UDim2.fromOffset(0, 82)
	status.Size = UDim2.new(1, 0, 0, 18)

	local catalog = self:_panel(parent, "VERIFIED EXPERIENCE CATALOG")
	catalog.Size = UDim2.new(1, 0, 0, 310)
	local search = Components.Input(catalog, "Search game name or Place ID…")
	search.Position = UDim2.fromOffset(0, 29)
	search.Size = UDim2.new(1, 0, 0, 30)
	local list = Components.Create("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 68),
		Size = UDim2.new(1, 0, 1, -74),
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, catalog)
	self:_vertical(list, 5)

	local function populate(query)
		for _, child in ipairs(list:GetChildren()) do
			if not child:IsA("UIListLayout") then child:Destroy() end
		end
		local entries = GameRegistry.Search(query)
		if #entries == 0 then
			local empty = self:_label(list, "No verified experiences registered. Add only metadata you have checked in Modules/GameRegistry.lua.", 10, Theme.Muted)
			empty.Size = UDim2.new(1, 0, 0, 42)
			return
		end
		for index, entry in ipairs(entries) do
			local registeredEntry = entry
			local row = self:_button(list, registeredEntry.Name .. "  ·  Place " .. tostring(registeredEntry.PlaceId), function()
				self:_notify(registeredEntry.Name, registeredEntry.Status .. "  ·  Verified " .. tostring(registeredEntry.VerifiedOn), "Info")
			end)
			row.Size = UDim2.new(1, -4, 0, 32)
			row.LayoutOrder = index
			row.TextXAlignment = Enum.TextXAlignment.Left
			Components.Padding(row, 9, 8, 0, 0)
		end
	end
	populate("")
	search:GetPropertyChangedSignal("Text"):Connect(function()
		populate(search.Text)
	end)
end

function App:_pageMusic(parent)
	self:_heading(parent, "Music player", "Use Roblox audio assets the experience is authorized to play.")
	local panel = self:_panel(parent, "ADD TO QUEUE")
	panel.Size = UDim2.new(1, 0, 0, 124)
	local nameInput = Components.Input(panel, "Track name")
	nameInput.Position = UDim2.fromOffset(0, 29)
	nameInput.Size = UDim2.new(0.52, -5, 0, 31)
	local idInput = Components.Input(panel, "Audio asset ID")
	idInput.Position = UDim2.new(0.52, 5, 0, 29)
	idInput.Size = UDim2.new(0.48, -5, 0, 31)
	local add = self:_button(panel, "Add track", function()
		local ok, err = self.Services.Music:AddTrack(nameInput.Text, idInput.Text)
		if ok then
			self:_notify("Track added", "The audio asset was added to your local queue.", "Success")
			self:_renderPage("Music")
		else
			self:_notify("Could not add track", err, "Error")
		end
	end)
	add.Position = UDim2.fromOffset(0, 72)
	add.Size = UDim2.fromOffset(110, 29)
	local notice = self:_label(panel, "Playback depends on Roblox audio permissions and asset availability.", 9, Theme.Muted)
	notice.Position = UDim2.fromOffset(122, 74)
	notice.Size = UDim2.new(1, -125, 0, 24)

	local playback = self:_panel(parent, "PLAYER")
	playback.Size = UDim2.new(1, 0, 0, 148)
	local state = self.Services.Music:GetState()
	local trackText = self:_label(playback, state.Track and state.Track.Name or "Nothing queued", 13, Theme.Text, Enum.Font.GothamSemibold)
	trackText.Position = UDim2.fromOffset(0, 28)
	trackText.Size = UDim2.new(1, 0, 0, 22)
	local buttons = {
		{ "Previous", function() self.Services.Music:Previous(); self:_renderPage("Music") end },
		{ "Play", function()
			local ok, err = self.Services.Music:Play()
			if not ok then self:_notify("Playback unavailable", err, "Warning") end
			self:_renderPage("Music")
		end },
		{ "Pause", function() self.Services.Music:Pause(); self:_renderPage("Music") end },
		{ "Stop", function() self.Services.Music:Stop(); self:_renderPage("Music") end },
		{ "Next", function() self.Services.Music:Next(); self:_renderPage("Music") end },
	}
	for index, item in ipairs(buttons) do
		local button = self:_button(playback, item[1], item[2])
		button.Position = UDim2.new((index - 1) / #buttons, 0, 0, 62)
		button.Size = UDim2.new(1 / #buttons, -5, 0, 27)
	end
	local volumeText = self:_label(playback, "Volume: " .. tostring(math.floor(state.Volume * 100)) .. "%", 9, Theme.Muted)
	volumeText.Position = UDim2.fromOffset(0, 101)
	volumeText.Size = UDim2.new(1, -95, 0, 20)
	local quieter = self:_button(playback, "−", function()
		local volume = math.max(0, state.Volume - 0.1)
		self.Services.Music:SetVolume(volume)
		state.Volume = volume
		volumeText.Text = "Volume: " .. tostring(math.floor(volume * 100)) .. "%"
	end)
	quieter.Position = UDim2.new(1, -84, 0, 99)
	quieter.Size = UDim2.fromOffset(36, 25)
	local louder = self:_button(playback, "+", function()
		local volume = math.min(1, state.Volume + 0.1)
		self.Services.Music:SetVolume(volume)
		state.Volume = volume
		volumeText.Text = "Volume: " .. tostring(math.floor(volume * 100)) .. "%"
	end)
	louder.Position = UDim2.new(1, -42, 0, 99)
	louder.Size = UDim2.fromOffset(36, 25)

	local queuePanel = self:_panel(parent, "QUEUE")
	queuePanel.Size = UDim2.new(1, 0, 0, 166)
	local queue, currentIndex = self.Services.Music:GetQueue()
	local queueList = Components.Create("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 1, -34),
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, queuePanel)
	self:_vertical(queueList, 3)
	for index, item in ipairs(queue) do
		local trackIndex = index
		local track = item
		local row = self:_button(queueList, (trackIndex == currentIndex and "▶  " or "   ") .. track.Name .. "  ·  " .. tostring(track.Id), function()
			self.Services.Music:Play(trackIndex)
			self:_renderPage("Music")
		end)
		row.Size = UDim2.new(1, -4, 0, 25)
		row.LayoutOrder = trackIndex
		row.TextXAlignment = Enum.TextXAlignment.Left
		Components.Padding(row, 8, 5, 0, 0)
	end
	if #queue == 0 then
		local empty = self:_label(queueList, "Your queue is empty.", 10, Theme.Muted)
		empty.Size = UDim2.new(1, 0, 0, 22)
	end
end

function App:_pageFeatures(parent)
	self:_heading(parent, "Feature coverage", "Every module shows its actual implementation status.")
	for index, feature in ipairs(FeatureRegistry) do
		local panel = self:_panel(parent, feature.Name)
		panel.Size = UDim2.new(1, 0, 0, 75)
		local statusColor = feature.Status == "Complete" and Theme.Success or (feature.Status == "Partial" and Theme.Warning or Theme.Muted)
		local status = Components.Pill(panel, string.upper(feature.Status), statusColor)
		status.Position = UDim2.new(1, -110, 0, 3)
		local description = self:_label(panel, feature.Description, 10, Theme.Muted)
		description.Position = UDim2.fromOffset(0, 31)
		description.Size = UDim2.new(1, -5, 0, 34)
		panel.LayoutOrder = index
	end
end

function App:_pageSettings(parent)
	self:_heading(parent, "Settings", "Tune the Lucid workspace.")
	local themePanel = self:_panel(parent, "ACCENT THEME")
	themePanel.Size = UDim2.new(1, 0, 0, 117)
	local themes = { "Violet", "Cyan", "Rose", "Amber", "Emerald", "Ice", "Mono" }
	for index, name in ipairs(themes) do
		local themeName = name
		local button = self:_button(themePanel, themeName, function()
			self.Config:Set("Theme", themeName)
			self:_notify("Theme updated", themeName .. " accent is now active.", "Success")
		end, Theme.GetAccent(themeName))
		local columns = 4
		local col = (index - 1) % columns
		local row = math.floor((index - 1) / columns)
		button.Position = UDim2.fromOffset(col * 112, 34 + row * 34)
		button.Size = UDim2.fromOffset(104, 28)
	end

	local layoutPanel = self:_panel(parent, "LAYOUT")
	layoutPanel.Size = UDim2.new(1, 0, 0, 130)
	local scaleLabel = self:_label(layoutPanel, "UI scale: " .. tostring(math.floor(self.Config:Get("Scale") * 100)) .. "%", 11, Theme.Text)
	scaleLabel.Position = UDim2.fromOffset(0, 30)
	scaleLabel.Size = UDim2.new(1, 0, 0, 22)
	local smaller = self:_button(layoutPanel, "−", function()
		local value = math.max(0.8, math.floor((self.Config:Get("Scale") - 0.05) * 100 + 0.5) / 100)
		self.Config:Set("Scale", value)
		scaleLabel.Text = "UI scale: " .. tostring(math.floor(value * 100)) .. "%"
	end)
	smaller.Position = UDim2.fromOffset(0, 58)
	smaller.Size = UDim2.fromOffset(46, 28)
	local larger = self:_button(layoutPanel, "+", function()
		local value = math.min(1.15, math.floor((self.Config:Get("Scale") + 0.05) * 100 + 0.5) / 100)
		self.Config:Set("Scale", value)
		scaleLabel.Text = "UI scale: " .. tostring(math.floor(value * 100)) .. "%"
	end)
	larger.Position = UDim2.fromOffset(54, 58)
	larger.Size = UDim2.fromOffset(46, 28)

	local keyPanel = self:_panel(parent, "VISIBILITY KEYBIND")
	keyPanel.Size = UDim2.new(1, 0, 0, 76)
	local keyOptions = { "RightShift", "F6", "F7", "F8" }
	local currentKey = self.Config:Get("ToggleKey")
	local keyLabel = self:_label(keyPanel, "Toggle key: " .. currentKey, 11, Theme.Text)
	keyLabel.Position = UDim2.fromOffset(0, 29)
	keyLabel.Size = UDim2.new(1, -132, 0, 24)
	local cycleKey = self:_button(keyPanel, "Change", function()
		local index = table.find(keyOptions, self.Config:Get("ToggleKey")) or 1
		local nextKey = keyOptions[index % #keyOptions + 1]
		self.Config:Set("ToggleKey", nextKey)
		keyLabel.Text = "Toggle key: " .. nextKey
	end)
	cycleKey.Position = UDim2.new(1, -92, 0, 27)
	cycleKey.Size = UDim2.fromOffset(82, 28)

	local toggles = self:_panel(parent, "PREFERENCES")
	toggles.Size = UDim2.new(1, 0, 0, 143)
	local settings = {
		{ "Low effects", "LowEffects" },
		{ "Animations", "Animations" },
		{ "Show sidebar", "ShowSidebar" },
		{ "Notifications", "Notifications" },
	}
	for index, setting in ipairs(settings) do
		local key = setting[2]
		local button = self:_button(toggles, setting[1] .. ": " .. (self.Config:Get(key) and "On" or "Off"), function()
			self.Config:Set(key, not self.Config:Get(key))
			self:_renderPage("Settings")
		end)
		button.Position = UDim2.fromOffset(0, 29 + (index - 1) * 26)
		button.Size = UDim2.new(1, 0, 0, 23)
		button.TextXAlignment = Enum.TextXAlignment.Left
		Components.Padding(button, 9, 8, 0, 0)
	end

	local exportPanel = self:_panel(parent, "CONFIGURATION IMPORT / EXPORT")
	exportPanel.Size = UDim2.new(1, 0, 0, 190)
	local copy = self:_label(exportPanel, "Generate JSON, then copy it manually; paste JSON here to import. No filesystem access is used.", 10, Theme.Muted)
	copy.Position = UDim2.fromOffset(0, 28)
	copy.Size = UDim2.new(1, 0, 0, 22)
	local exportInput = Components.Input(exportPanel, "Configuration JSON…")
	exportInput.Position = UDim2.fromOffset(0, 54)
	exportInput.Size = UDim2.new(1, 0, 0, 76)
	exportInput.MultiLine = true
	exportInput.TextWrapped = true
	exportInput.TextYAlignment = Enum.TextYAlignment.Top
	exportInput.TextXAlignment = Enum.TextXAlignment.Left
	exportInput.TextSize = 9
	local export = self:_button(exportPanel, "Generate JSON", function()
		local encoded, err = self.Config:Export()
		if encoded then
			exportInput.Text = encoded
			self:_notify("Configuration generated", "The JSON is in the field and can be copied manually.", "Success")
		else
			self:_notify("Export failed", tostring(err), "Error")
		end
	end)
	export.Position = UDim2.fromOffset(0, 143)
	export.Size = UDim2.fromOffset(126, 28)
	local import = self:_button(exportPanel, "Import JSON", function()
		local ok, err = self.Config:Import(exportInput.Text)
		if ok then
			self:_notify("Configuration imported", "Validated preferences have been applied.", "Success")
		else
			self:_notify("Import failed", tostring(err), "Error")
		end
	end)
	import.Position = UDim2.fromOffset(136, 143)
	import.Size = UDim2.fromOffset(110, 28)
end

function App:Destroy()
	if self.Services.Music then self.Services.Music:Stop() end
	self.Janitor:Destroy()
end

return App