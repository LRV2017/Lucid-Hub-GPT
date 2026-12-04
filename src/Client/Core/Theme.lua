--!strict
local Theme = {}

Theme.Background = Color3.fromRGB(15, 15, 21)
Theme.Surface = Color3.fromRGB(22, 22, 31)
Theme.SurfaceRaised = Color3.fromRGB(30, 29, 42)
Theme.SurfaceHover = Color3.fromRGB(39, 37, 54)
Theme.Text = Color3.fromRGB(241, 239, 248)
Theme.Muted = Color3.fromRGB(151, 148, 166)
Theme.Border = Color3.fromRGB(57, 53, 72)
Theme.Success = Color3.fromRGB(87, 202, 145)
Theme.Warning = Color3.fromRGB(235, 181, 91)
Theme.Danger = Color3.fromRGB(233, 104, 123)

Theme.Accents = {
	Violet = Color3.fromRGB(153, 116, 255),
	Cyan = Color3.fromRGB(73, 202, 230),
	Rose = Color3.fromRGB(244, 117, 162),
	Amber = Color3.fromRGB(240, 178, 84),
	Emerald = Color3.fromRGB(84, 199, 145),
	Ice = Color3.fromRGB(146, 202, 255),
	Mono = Color3.fromRGB(208, 207, 219),
}

function Theme.GetAccent(name)
	return Theme.Accents[name] or Theme.Accents.Violet
end

return Theme