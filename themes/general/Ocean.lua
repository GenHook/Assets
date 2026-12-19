--==================================================
-- Ocean Theme
--==================================================

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local rgb = Color3.fromRGB

-- a blue glow rising from the bottom of the page
local function glow(fx)
	fx.Create("Frame", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 160),
		BackgroundColor3 = rgb(20, 150, 200),
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = fx.Panel,
	}, {
		fx.Create("UICorner", { CornerRadius = UDim.new(0, 16) }),
		fx.Create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new(1, 0.76),
		}),
	})
end

-- light rays coming down from the surface, slowly brightening and dimming
local function rays(fx, layer)
	local img = fx.Create("ImageLabel", {
		Name = "Rays",
		Size = UDim2.new(1, 0, 0, 280),
		BackgroundTransparency = 1,
		ImageColor3 = rgb(140, 230, 255),
		ImageTransparency = 0.82,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 0,
		Parent = layer,
	})
	fx.Image(img, "rays")
	local tw = TweenService:Create(img, TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		ImageTransparency = 0.92,
	})
	tw:Play()
	fx.Track(tw)
end

-- Returns a function the frame loop calls with the time.
local function wave(fx, layer, name, height, color, fade, speed)
	local strips = {}
	for i = 1, 2 do
		local img = fx.Create("ImageLabel", {
			Name = "Wave",
			AnchorPoint = Vector2.new(0, 1),
			Size = UDim2.new(1, 2, 0, height),
			BackgroundTransparency = 1,
			ImageColor3 = color,
			ImageTransparency = fade,
			ScaleType = Enum.ScaleType.Stretch,
			ZIndex = 0,
			Parent = layer,
		})
		fx.Image(img, name)
		strips[i] = img
	end
	return function(clock)
		local x = (clock * speed) % 1
		strips[1].Position = UDim2.new(x - 1, 0, 1, 0)
		strips[2].Position = UDim2.new(x, 0, 1, 0)
	end
end

-- Positions are fractions of the page, so it works at any window size (and on mobile).
local function bubbles(fx, layer)
	local list = {}
	for n = 1, fx.Mobile and 8 or 15 do
		local size = math.random(5, 14)
		local img = fx.Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			ImageColor3 = rgb(170, 235, 255),
			ImageTransparency = 0.25 + math.random() * 0.3,
			ZIndex = 0,
			Parent = layer,
		})
		fx.Image(img, "bubble")
		list[n] = {
			Img = img,
			X = math.random(),
			Y = math.random(),
			Speed = 0.04 + size * 0.004 + math.random() * 0.02, -- bigger bubbles rise a bit faster
			Wobble = 3 + math.random() * 6,
			Phase = math.random() * 6.28,
		}
	end
	return function(clock, dt)
		for _, b in ipairs(list) do
			b.Y = b.Y - b.Speed * dt
			if b.Y < -0.05 then
				b.Y, b.X = 1.05, math.random()
			end
			b.Img.Position = UDim2.new(b.X, math.sin(clock * 2.2 + b.Phase) * b.Wobble, b.Y, 0)
		end
	end
end

local function ocean(fx)
	-- behind the page content and clipped to the page
	local layer = fx.Create("Frame", {
		Name = "Ocean",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 0,
		Parent = fx.Panel,
	})
	rays(fx, layer)
	local rise = bubbles(fx, layer)
	-- the back wave rolls one way, the front wave the other, at different speeds
	local back = wave(fx, layer, "wave1", 64, rgb(40, 200, 220), 0.7, -0.012)
	local front = wave(fx, layer, "wave2", 52, rgb(30, 150, 230), 0.66, 0.018)
	local clock = 0
	fx.Track(RunService.RenderStepped:Connect(function(dt)
		if not fx.Main.Visible then return end -- paused while the menu is hidden
		clock = clock + dt
		rise(clock, dt)
		back(clock)
		front(clock)
	end))
end

local theme = {
	Name = "Ocean",
	Colors = {
		Accent = rgb(40, 225, 210),
		Accent2 = rgb(40, 120, 255),
		Background = rgb(14, 22, 26),
		Sidebar = rgb(18, 28, 32),
		Card = rgb(22, 34, 39),
		Field = rgb(28, 43, 50),
	},
	Effects = function(fx)
		glow(fx)
		ocean(fx)
	end,
}

-- register it too, for loaders
local env = (getgenv and getgenv()) or _G
env.GenHookThemes = env.GenHookThemes or {}
env.GenHookThemes[theme.Name] = theme

return theme