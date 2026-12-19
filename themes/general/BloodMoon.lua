--==================================================
-- BloodMoon Theme
--==================================================

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local rgb = Color3.fromRGB

-- the hole in the middle of the logo: centred in the picture
local HOLE_RADIUS = 0.236
local MOON_FILL = 0.8 -- the moon is a bit smaller than the hole, so a dark ring shows round it

-- a deep red glow rising from the bottom of the page, behind the content
local function glow(fx)
	fx.Create("Frame", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 160),
		BackgroundColor3 = rgb(200, 20, 30),
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = fx.Panel,
	}, {
		fx.Create("UICorner", { CornerRadius = UDim.new(0, 16) }),
		fx.Create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new(1, 0.74),
		}),
	})
end

-- stays in the circle whatever the window size; falls back to the library's usual spot
local function logoCentre(fx)
	local mark = fx.Panel:FindFirstChild("Watermark")
	local pos, size, anchor = UDim2.new(1, 30, 1, 60), Vector2.new(330, 330), Vector2.new(1, 1)
	if mark then
		pos, anchor = mark.Position, mark.AnchorPoint
		size = Vector2.new(mark.Size.X.Offset, mark.Size.Y.Offset)
	end
	local cx = pos.X.Offset - anchor.X * size.X + size.X / 2
	local cy = pos.Y.Offset - anchor.Y * size.Y + size.Y / 2
	return UDim2.new(pos.X.Scale, cx, pos.Y.Scale, cy), math.min(size.X, size.Y)
end

local function moon(fx, layer)
	local centre, logoSize = logoCentre(fx)
	local d = logoSize * HOLE_RADIUS * 2 * MOON_FILL
	local halo = fx.Create("ImageLabel", {
		Name = "MoonGlow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = centre,
		Size = UDim2.fromOffset(d + 380, d + 380),
		BackgroundTransparency = 1,
		ImageColor3 = rgb(190, 20, 28),
		ImageTransparency = 0.72,
		ZIndex = 0,
		Parent = layer,
	})
	fx.Image(halo, "haze")
	local disc = fx.Create("ImageLabel", {
		Name = "Moon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = centre,
		Size = UDim2.fromOffset(d, d),
		BackgroundTransparency = 1,
		ImageTransparency = 0.05,
		ZIndex = 0,
		Parent = layer,
	})
	fx.Image(disc, "moon")
	-- the glow breathes slowly (Roblox runs the tween itself)
	local tw = TweenService:Create(halo, TweenInfo.new(3.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		ImageTransparency = 0.86,
	})
	tw:Play()
	fx.Track(tw)
end

-- red mist drifting left along the bottom
local function mist(fx, layer)
	local strips = {}
	for i = 1, 2 do
		local img = fx.Create("ImageLabel", {
			Name = "Mist",
			AnchorPoint = Vector2.new(0, 1),
			Size = UDim2.new(1, 2, 0, 170),
			BackgroundTransparency = 1,
			ImageColor3 = rgb(170, 20, 30),
			ImageTransparency = 0.72,
			ScaleType = Enum.ScaleType.Stretch,
			ZIndex = 0,
			Parent = layer,
		})
		fx.Image(img, "mist")
		strips[i] = img
	end
	local x = 0
	fx.Track(RunService.RenderStepped:Connect(function(dt)
		if not fx.Main.Visible then return end -- paused while the menu is hidden
		x = (x - dt * 0.012) % 1 -- a full loop takes about 80 seconds
		strips[1].Position = UDim2.new(x - 1, 0, 1, 0)
		strips[2].Position = UDim2.new(x, 0, 1, 0)
	end))
end

local function bloodMoon(fx)
	-- behind the page content and clipped to the page
	local layer = fx.Create("Frame", {
		Name = "BloodMoon",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 0,
		Parent = fx.Panel,
	})
	moon(fx, layer)
	mist(fx, layer)
end

local theme = {
	Name = "Blood Moon",
	Colors = {
		Accent = rgb(255, 60, 60),    -- bright red
		Accent2 = rgb(170, 20, 40),   -- deep crimson
		Background = rgb(22, 11, 11), -- near black, red tint
		Sidebar = rgb(27, 15, 15),
		Card = rgb(33, 19, 19),
		Field = rgb(42, 23, 23),
	},
	Effects = function(fx)
		glow(fx)
		bloodMoon(fx)
	end,
}

-- register it too, for loaders
local env = (getgenv and getgenv()) or _G
env.GenHookThemes = env.GenHookThemes or {}
env.GenHookThemes[theme.Name] = theme

return theme