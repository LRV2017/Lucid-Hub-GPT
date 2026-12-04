--!strict
local Theme = require(script.Parent.Parent.Core.Theme)

local Components = {}

function Components.Create(className, properties, parent)
	local object = Instance.new(className)
	for key, value in pairs(properties or {}) do
		(object :: any)[key] = value
	end
	object.Parent = parent
	return object
end

function Components.Corner(parent, radius)
	return Components.Create("UICorner", {
		CornerRadius = UDim.new(0, radius or 10),
	}, parent)
end

function Components.Stroke(parent, color, transparency)
	return Components.Create("UIStroke", {
		Color = color or Theme.Border,
		Transparency = transparency or 0,
		Thickness = 1,
	}, parent)
end

function Components.Padding(parent, left, right, top, bottom)
	return Components.Create("UIPadding", {
		PaddingLeft = UDim.new(0, left or 0),
		PaddingRight = UDim.new(0, right or 0),
		PaddingTop = UDim.new(0, top or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
	}, parent)
end

function Components.Label(parent, text, size, color, font)
	return Components.Create("TextLabel", {
		BackgroundTransparency = 1,
		Font = font or Enum.Font.Gotham,
		Text = tostring(text or ""),
		TextColor3 = color or Theme.Text,
		TextSize = size or 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = true,
	}, parent)
end

function Components.Button(parent, text, accent, callback)
	local button = Components.Create("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.SurfaceRaised,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamMedium,
		Text = tostring(text or "Button"),
		TextColor3 = Theme.Text,
		TextSize = 13,
	}, parent)
	Components.Corner(button, 9)
	Components.Stroke(button, Theme.Border, 0.35)
	button.MouseEnter:Connect(function()
		button.BackgroundColor3 = accent and accent:Lerp(Theme.SurfaceRaised, 0.78) or Theme.SurfaceHover
	end)
	button.MouseLeave:Connect(function()
		button.BackgroundColor3 = Theme.SurfaceRaised
	end)
	if callback then button.Activated:Connect(callback) end
	return button
end

function Components.Panel(parent, title, accent)
	local panel = Components.Create("Frame", {
		BackgroundColor3 = Theme.Surface,
		BorderSizePixel = 0,
	}, parent)
	Components.Corner(panel, 12)
	Components.Stroke(panel, Theme.Border, 0.35)
	Components.Padding(panel, 14, 14, 12, 14)
	if title then
		local heading = Components.Label(panel, title, 14, accent or Theme.Text, Enum.Font.GothamSemibold)
		heading.Size = UDim2.new(1, 0, 0, 22)
	end
	return panel
end

function Components.Input(parent, placeholder)
	local input = Components.Create("TextBox", {
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = Enum.Font.Gotham,
		PlaceholderColor3 = Theme.Muted,
		PlaceholderText = placeholder or "Search…",
		Text = "",
		TextColor3 = Theme.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
	Components.Corner(input, 8)
	Components.Stroke(input, Theme.Border, 0.35)
	Components.Padding(input, 10, 10, 0, 0)
	return input
end

function Components.Pill(parent, text, color)
	local pill = Components.Create("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = color or Theme.SurfaceRaised,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamMedium,
		Text = "  " .. tostring(text) .. "  ",
		TextColor3 = Theme.Text,
		TextSize = 10,
		Size = UDim2.fromOffset(0, 22),
	}, parent)
	Components.Corner(pill, 7)
	return pill
end

return Components