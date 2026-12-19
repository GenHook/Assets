--==================================================
-- Sakura Theme
--==================================================

local RunService = game:GetService("RunService")
local rgb = Color3.fromRGB

local PETAL_COLORS = { rgb(255, 185, 210), rgb(255, 205, 222), rgb(255, 165, 195) }

-- a pink glow rising from the bottom of the page
local function glow(fx)
	fx.Create("Frame", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 160),
		BackgroundColor3 = rgb(255, 140, 185),
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = fx.Panel,
	}, {
		fx.Create("UICorner", { CornerRadius = UDim.new(0, 16) }),
		fx.Create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new(1, 0.78),
		}),
	})
end

-- the branch in the top-right corner with a faint pink haze behind it.
-- Returns a function the frame loop calls to sway it.
local function branch(fx, layer)
	local haze = fx.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -40, 0, 30),
		Size = UDim2.fromOffset(460, 460),
		BackgroundTransparency = 1,
		ImageColor3 = rgb(255, 170, 205),
		ImageTransparency = 0.84,
		ZIndex = 0,
		Parent = layer,
	})
	fx.Image(haze, "haze")
	local img = fx.Create("ImageLabel", {
		Name = "Branch",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 16, 0, 9),
		Size = UDim2.fromOffset(200, 82),
		BackgroundTransparency = 1,
		ZIndex = 0,
		Parent = layer,
	})
	fx.Image(img, "branch")
	return function(clock)
		img.Rotation = math.sin(clock * 0.7) * 1.2 + math.sin(clock * 1.9) * 0.3
	end
end

-- Positions are fractions of the page, so it works at any window size (and on mobile).
local function petals(fx, layer)
	local list = {}
	for n = 1, fx.Mobile and 7 or 14 do
		local img = fx.Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ImageColor3 = PETAL_COLORS[math.random(1, #PETAL_COLORS)],
			ImageTransparency = 0.15 + math.random() * 0.25,
			ZIndex = 0,
			Parent = layer,
		})
		fx.Image(img, "petal")
		list[n] = {
			Img = img,
			X = math.random(),
			Y = math.random(),
			Size = math.random(9, 14),
			Speed = 0.03 + math.random() * 0.03, -- page heights per second
			Sway = 10 + math.random() * 16,
			Spin = (math.random() - 0.5) * 120,
			Tumble = 1.2 + math.random() * 1.6,
			Rot = math.random(0, 359),
			Phase = math.random() * 6.28,
		}
	end
	return function(clock, dt)
		for _, p in ipairs(list) do
			p.Y = p.Y + p.Speed * dt
			if p.Y > 1.05 then
				p.Y, p.X = -0.05, math.random()
			end
			p.Rot = p.Rot + p.Spin * dt
			local squash = 0.35 + 0.65 * math.abs(math.cos(clock * p.Tumble + p.Phase))
			p.Img.Size = UDim2.fromOffset(p.Size, p.Size * squash)
			p.Img.Position = UDim2.new(p.X, math.sin(clock * 0.8 + p.Phase) * p.Sway, p.Y, 0)
			p.Img.Rotation = p.Rot
		end
	end
end

local function sakura(fx)
	-- behind the page content and clipped to the page
	local layer = fx.Create("Frame", {
		Name = "Sakura",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 0,
		Parent = fx.Panel,
	})
	local sway = branch(fx, layer)
	local fall = petals(fx, layer)
	local clock = 0
	fx.Track(RunService.RenderStepped:Connect(function(dt)
		if not fx.Main.Visible then return end -- paused while the menu is hidden
		clock = clock + dt
		sway(clock)
		fall(clock, dt)
	end))
end

local theme = {
	Name = "Sakura",
	Colors = {
		Accent = rgb(255, 150, 190),  -- soft pink
		Accent2 = rgb(255, 225, 235), -- blush white
		Background = rgb(27, 20, 24), -- soft dark plum
		Sidebar = rgb(33, 25, 29),
		Card = rgb(40, 31, 36),
		Field = rgb(52, 40, 46),
	},
	Effects = function(fx)
		glow(fx)
		sakura(fx)
	end,
}

-- register it too, for loaders
local env = (getgenv and getgenv()) or _G
env.GenHookThemes = env.GenHookThemes or {}
env.GenHookThemes[theme.Name] = theme

return theme