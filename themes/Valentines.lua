--==================================================
-- Valentines Theme
--==================================================

local RunService = game:GetService("RunService")
local rgb = Color3.fromRGB

local HEART_COLORS = { rgb(255, 110, 170), rgb(255, 80, 110), rgb(255, 160, 200) }

-- a pink glow rising from the bottom of the page
local function glow(fx)
	fx.Create("Frame", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 160),
		BackgroundColor3 = rgb(255, 80, 140),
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

-- a pink haze in the page's bottom-right corner
local function haze(fx)
	local layer = fx.Create("Frame", {
		Name = "Haze",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 0,
		Parent = fx.Panel,
	})
	local img = fx.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(460, 460),
		BackgroundTransparency = 1,
		ImageColor3 = rgb(255, 120, 170),
		ImageTransparency = 0.72,
		ZIndex = 0,
		Parent = layer,
	})
	fx.Image(img, "haze")
end

-- Positions are fractions of the page, so it works at any window size (and on mobile).
local function hearts(fx)
	local layer = fx.Create("Frame", {
		Name = "Hearts",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 0,
		Parent = fx.Panel,
	})
	local list = {}
	for n = 1, fx.Mobile and 7 or 14 do
		local img = fx.Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ImageColor3 = HEART_COLORS[math.random(1, #HEART_COLORS)],
			ZIndex = 0,
			Parent = layer,
		})
		fx.Image(img, "heart")
		list[n] = {
			Img = img,
			X = math.random(),
			Y = math.random(),
			Size = math.random(10, 18),
			Speed = 0.025 + math.random() * 0.025, -- page heights per second
			Sway = 5 + math.random() * 8,
			Tilt = math.random(-15, 15),
			Phase = math.random() * 6.28,
		}
	end
	local clock = 0
	fx.Track(RunService.RenderStepped:Connect(function(dt)
		if not fx.Main.Visible then return end -- paused while the menu is hidden
		clock = clock + dt
		for _, h in ipairs(list) do
			h.Y = h.Y - h.Speed * dt
			if h.Y < -0.04 then
				h.Y, h.X = 1.04, math.random()
			end
			-- 1 at the bottom of the page, 0 at the top
			local low = math.clamp(h.Y, 0, 1)
			local size = h.Size * (0.55 + 0.45 * low)
			h.Img.Size = UDim2.fromOffset(size, size)
			h.Img.Position = UDim2.new(h.X, math.sin(clock * 0.9 + h.Phase) * h.Sway, h.Y, 0)
			h.Img.Rotation = h.Tilt + math.sin(clock * 1.3 + h.Phase) * 8
			h.Img.ImageTransparency = 0.88 - 0.55 * low
		end
	end))
end

local theme = {
	Name = "Valentines",
	Colors = {
		Accent = rgb(255, 110, 170),  -- pink
		Accent2 = rgb(255, 70, 95),   -- red
		Background = rgb(24, 17, 21), -- dark with a touch of rose
		Sidebar = rgb(31, 22, 27),
		Card = rgb(38, 27, 33),
		Field = rgb(48, 35, 42),
	},
	Effects = function(fx)
		glow(fx)
		haze(fx)
		hearts(fx)
	end,
}

-- register it too, for loaders
local env = (getgenv and getgenv()) or _G
env.GenHookThemes = env.GenHookThemes or {}
env.GenHookThemes[theme.Name] = theme

return theme