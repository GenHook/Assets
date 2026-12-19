--==================================================
-- Summer Theme
--==================================================

local RunService = game:GetService("RunService")
local rgb = Color3.fromRGB

local SUNLIGHT = rgb(255, 205, 120)
local GLINT = rgb(255, 235, 180)

-- a sunset glow rising from the bottom of the page
local function glow(fx)
	fx.Create("Frame", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 160),
		BackgroundColor3 = rgb(255, 95, 70),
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

-- Returns a function the frame loop calls to move the rays.
local function sun(fx, layer)
	local big = fx.Create("ImageLabel", {
		Name = "SunGlow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, 0, 1, 0),
		Size = UDim2.fromOffset(640, 640),
		BackgroundTransparency = 1,
		ImageColor3 = rgb(255, 190, 90),
		ImageTransparency = 0.7,
		ZIndex = 0,
		Parent = layer,
	})
	fx.Image(big, "haze")
	local core = fx.Create("ImageLabel", {
		Name = "SunCore",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, 0, 1, 0),
		Size = UDim2.fromOffset(170, 170),
		BackgroundTransparency = 1,
		ImageColor3 = rgb(255, 210, 120),
		ImageTransparency = 0.72,
		ZIndex = 0,
		Parent = layer,
	})
	fx.Image(core, "haze")
	-- the sun sits in the middle of rays.png, so rotating the picture swings the rays round it
	local rays = fx.Create("ImageLabel", {
		Name = "Rays",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, 15, 1, 15),
		Size = UDim2.fromOffset(720, 720),
		BackgroundTransparency = 1,
		ImageColor3 = SUNLIGHT,
		ImageTransparency = 0.1,
		ZIndex = 0,
		Parent = layer,
	})
	fx.Image(rays, "rays")
	return function(clock)
		rays.Rotation = math.sin(clock * 0.55) * 2.2
		rays.ImageTransparency = 0.12 - 0.12 * math.sin(clock * 0.9)
	end
end

-- and fades while turning a little, waits, and comes back somewhere else.
local function glints(fx, layer)
	local list = {}
	local function respot(g, now)
		g.X = 0.02 + math.random() * 0.96
		g.Y = 0.03 + math.random() * 0.94
		-- bigger and brighter nearer the sun (bottom right)
		local near = math.max(0, 1 - math.sqrt((1 - g.X) ^ 2 + (1 - g.Y) ^ 2) / 0.9)
		g.Size = 7 + math.random() * 3 + near * 4
		g.Bright = 0.55 + near * 0.35
		g.Turn = math.random() * 45
		g.Start = now + 0.8 + math.random() * 1.4 -- a short wait before it shows again
		g.Img.Position = UDim2.fromScale(g.X, g.Y)
	end
	for n = 1, fx.Mobile and 5 or 8 do
		local img = fx.Create("ImageLabel", {
			Name = "Glint",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			ImageColor3 = GLINT,
			ImageTransparency = 1,
			ZIndex = 0,
			Parent = layer,
		})
		fx.Image(img, "glint")
		list[n] = { Img = img }
		respot(list[n], 0)
		list[n].Start = math.random() * 2.5 -- stagger the first twinkles
	end
	return function(clock)
		for _, g in ipairs(list) do
			local u = clock - g.Start
			if u >= 1.4 then
				respot(g, clock)
				u = -1
			end
			if u < 0 then
				g.Img.ImageTransparency = 1
			else
				-- grow 0.5s, hold 0.3s, fade 0.6s, eased
				local t = u < 0.5 and u / 0.5 or (u < 0.8 and 1 or 1 - (u - 0.8) / 0.6)
				t = t * t * (3 - 2 * t)
				local size = g.Size * (0.35 + 0.65 * t)
				g.Img.Size = UDim2.fromOffset(size, size)
				g.Img.Rotation = g.Turn + u * 32
				g.Img.ImageTransparency = 1 - g.Bright * t
			end
		end
	end
end

local function summer(fx)
	-- everything sits behind the page content and is clipped to the page
	local layer = fx.Create("Frame", {
		Name = "Summer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 0,
		Parent = fx.Panel,
	})
	local moveSun = sun(fx, layer)
	local moveGlints = glints(fx, layer)
	local clock = 0
	fx.Track(RunService.RenderStepped:Connect(function(dt)
		if not fx.Main.Visible then return end -- paused while the menu is hidden
		clock = clock + dt
		moveSun(clock)
		moveGlints(clock)
	end))
end

local theme = {
	Name = "Summer",
	Colors = {
		Accent = rgb(255, 120, 50),   -- sunset orange
		Accent2 = rgb(255, 205, 70),  -- golden yellow
		Background = rgb(26, 21, 18), -- warm dark
		Sidebar = rgb(32, 27, 23),
		Card = rgb(39, 33, 28),
		Field = rgb(50, 42, 36),
	},
	Effects = function(fx)
		glow(fx)
		summer(fx)
	end,
}

-- register it too, for loaders
local env = (getgenv and getgenv()) or _G
env.GenHookThemes = env.GenHookThemes or {}
env.GenHookThemes[theme.Name] = theme

return theme