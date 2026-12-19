--==================================================
-- Halloween Theme
--==================================================

local RunService = game:GetService("RunService")
local rgb = Color3.fromRGB

-- title and the search bar
local function bats(fx)
	local main = fx.Main
	local minX = fx.Sidebar + 180
	local maxX = fx.Width - 300
	if maxX - minX < 80 then return end
	local list = {
		{ Size = 30, Y = 30, Speed = 12, Flap = 7.0 },
		{ Size = 20, Y = 18, Speed = 17, Flap = 9.0 },
		{ Size = 24, Y = 42, Speed = 14, Flap = 8.0 },
		{ Size = 16, Y = 14, Speed = 20, Flap = 10.5 },
	}
	if fx.Mobile then list[4] = nil end
	local span = maxX - minX
	for i, b in ipairs(list) do
		b.X = minX + span * (i - 1) / #list + math.random() * 20
		b.Phase = math.random() * 6.28
		b.Bob = math.random() * 6.28
		b.Label = fx.Create("ImageLabel", {
			Name = "Bat",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(b.Size, b.Size * 0.375),
			BackgroundTransparency = 1,
			ImageColor3 = rgb(84, 62, 116),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 9,
			Parent = main,
		})
		fx.Image(b.Label, "bat")
	end
	local clock = 0
	fx.Track(RunService.RenderStepped:Connect(function(dt)
		if not main.Visible then return end -- paused while the menu is hidden
		clock = clock + dt
		for _, b in ipairs(list) do
			b.X = b.X + b.Speed * dt
			if b.X > maxX then b.X = minX end
			-- wings
			local flap = 0.55 + 0.45 * math.abs(math.sin(clock * b.Flap + b.Phase))
			b.Label.Size = UDim2.fromOffset(b.Size, b.Size * 0.375 * flap)
			b.Label.Position = UDim2.fromOffset(b.X, b.Y + math.sin(clock * 1.6 + b.Bob) * 3)
			-- fade in / out
			local edge = math.min(b.X - minX, maxX - b.X) / 40
			b.Label.ImageTransparency = 1 - math.clamp(edge, 0, 1) * 0.9
		end
	end))
end

-- the cobweb hangs
local function cobweb(fx)
	local web = fx.Create("ImageLabel", {
		Name = "Cobweb",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(150, 150),
		BackgroundTransparency = 1,
		ImageColor3 = rgb(215, 210, 232),
		ImageTransparency = 0.1,
		ZIndex = 0,
		Parent = fx.Panel,
	})
	fx.Image(web, "cobweb")
end

-- a purple glow
local function glow(fx)
	local g = fx.Create("Frame", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 150),
		BackgroundColor3 = rgb(120, 60, 200),
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = fx.Panel,
	}, {
		fx.Create("UICorner", { CornerRadius = UDim.new(0, 16) }),
		fx.Create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new(1, 0.72),
		}),
	})
	return g
end

local theme = {
	Name = "Halloween",
	Colors = {
		Accent = rgb(255, 140, 30),
		Accent2 = rgb(160, 85, 255),
		Background = rgb(19, 16, 24),
		Sidebar = rgb(25, 20, 31),
		Card = rgb(31, 25, 38),
	},
	Effects = function(fx)
		glow(fx)
		cobweb(fx)
		bats(fx)
	end,
}

-- register it too, for loaders
local env = (getgenv and getgenv()) or _G
env.GenHookThemes = env.GenHookThemes or {}
env.GenHookThemes[theme.Name] = theme

return theme