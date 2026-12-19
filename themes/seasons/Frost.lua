--==================================================
-- Frost Theme
--==================================================

local RunService = game:GetService("RunService")
local rgb = Color3.fromRGB

local ICE = rgb(235, 246, 255)

-- a cold glow rising from the bottom of the page
local function glow(fx)
	fx.Create("Frame", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 160),
		BackgroundColor3 = rgb(120, 185, 255),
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

-- frosted haze sitting in three corners of the page
local function haze(fx)
	local spots = {
		{ Anchor = Vector2.new(0.5, 0.5), Pos = UDim2.fromScale(1, 1), Size = 380, Fade = 0.62 }, -- bottom right
		{ Anchor = Vector2.new(0.5, 0.5), Pos = UDim2.fromScale(0, 1), Size = 190, Fade = 0.75 }, -- bottom left
		{ Anchor = Vector2.new(0.5, 0.5), Pos = UDim2.fromScale(1, 0), Size = 160, Fade = 0.78 }, -- top right
	}
	-- the page's corners are rounded; clip the haze to the page so it doesn't spill out
	local layer = fx.Create("Frame", {
		Name = "Haze",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 0,
		Parent = fx.Panel,
	})
	for _, s in ipairs(spots) do
		local img = fx.Create("ImageLabel", {
			AnchorPoint = s.Anchor,
			Position = s.Pos,
			Size = UDim2.fromOffset(s.Size, s.Size),
			BackgroundTransparency = 1,
			ImageColor3 = rgb(200, 228, 255),
			ImageTransparency = s.Fade,
			ZIndex = 0,
			Parent = layer,
		})
		fx.Image(img, "haze")
	end
end

-- Positions are fractions of the page, so it works at any window size (and on mobile).
local function snow(fx)
	local panel = fx.Panel
	local layer = fx.Create("Frame", {
		Name = "Snow",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 0,
		Parent = panel,
	})
	local list = {}
	local flakes = fx.Mobile and 7 or 14
	local specks = fx.Mobile and 10 or 22
	for n = 1, flakes + specks do
		local isFlake = n <= flakes
		local size = isFlake and math.random(7, 13) or math.random(2, 3)
		local obj
		if isFlake then
			obj = fx.Create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(size, size),
				BackgroundTransparency = 1,
				ImageColor3 = ICE,
				ImageTransparency = 0.4 + math.random() * 0.3,
				Rotation = math.random(0, 59),
				ZIndex = 0,
				Parent = layer,
			})
			fx.Image(obj, "flake")
		else
			obj = fx.Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(size, size),
				BackgroundColor3 = ICE,
				BackgroundTransparency = 0.45 + math.random() * 0.3,
				BorderSizePixel = 0,
				ZIndex = 0,
				Parent = layer,
			}, { fx.Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		end
		list[n] = {
			Obj = obj,
			Flake = isFlake,
			X = math.random(),
			Y = math.random(),
			Speed = (isFlake and 0.022 or 0.03) + math.random() * 0.02, -- page heights per second
			Sway = 4 + math.random() * 8,
			Spin = isFlake and (math.random() - 0.5) * 30 or 0,
			Phase = math.random() * 6.28,
		}
	end
	local clock = 0
	fx.Track(RunService.RenderStepped:Connect(function(dt)
		if not fx.Main.Visible then return end -- paused while the menu is hidden
		clock = clock + dt
		for _, k in ipairs(list) do
			k.Y = k.Y + k.Speed * dt
			if k.Y > 1.04 then
				k.Y, k.X = -0.04, math.random()
			end
			k.Obj.Position = UDim2.new(k.X, math.sin(clock * 0.6 + k.Phase) * k.Sway, k.Y, 0)
			if k.Flake then
				k.Obj.Rotation = k.Obj.Rotation + k.Spin * dt
			end
		end
	end))
end

local theme = {
	Name = "Frost",
	Colors = {
		Accent = rgb(140, 215, 255),   -- icy blue
		Accent2 = rgb(236, 248, 255),  -- frost white
		Background = rgb(22, 26, 32),  -- cold grey-blue
		Sidebar = rgb(27, 32, 39),
		Card = rgb(33, 39, 47),
		Field = rgb(40, 47, 57),
	},
	Effects = function(fx)
		glow(fx)
		haze(fx)
		snow(fx)
	end,
}

-- register it too, for loaders
local env = (getgenv and getgenv()) or _G
env.GenHookThemes = env.GenHookThemes or {}
env.GenHookThemes[theme.Name] = theme

return theme