--[[
	GenHook theme: Midnight
	Deep blue to violet accents, very dark navy backgrounds, a starfield that twinkles slowly
	behind your toggles, a few brighter sparkling stars, a shooting star every so often and a
	soft violet glow along the bottom. Loaded by the library when someone picks "Midnight".
	Its images (sparkle.png, haze.png) go in icons/themes/general/midnight/ in the Assets repo.

	A theme file returns:
	  Colors  = { Accent = Color3, ... }  -- any of: Accent, Accent2, Background, Sidebar, Card,
	                                         Field, Text, SubText, Online, Warning, Danger
	  Effects = function(fx) ... end      -- optional decorations; fx gives you:
	      fx.Main, fx.Panel, fx.Width, fx.Height, fx.Sidebar, fx.Header, fx.Mobile, fx.Theme
	      fx.Create(class, props, children)  -- like Instance.new; removed with the theme
	      fx.Track(thing)                    -- a connection, tween, instance or function,
	                                            cleaned up when the theme changes or the menu closes
	      fx.Image(imageLabel, "name")       -- loads name.png from icons/themes/<Folder>/<theme>/
]]

local TweenService = game:GetService("TweenService")
local rgb = Color3.fromRGB

local STAR_COLORS = { rgb(235, 240, 255), rgb(200, 215, 255), rgb(225, 210, 255) }

local function loop(fx, obj, time, goal, delay)
	-- Roblox runs these tweens itself, so a sky full of them costs almost nothing
	local tw = TweenService:Create(obj, TweenInfo.new(
		time, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, delay or 0
	), goal)
	tw:Play()
	fx.Track(tw)
	return tw
end

-- a soft violet glow rising from the bottom of the page, behind the content
local function glow(fx)
	fx.Create("Frame", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 160),
		BackgroundColor3 = rgb(110, 70, 230),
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

-- the sky: everything sits behind the page content and is clipped to the page
local function sky(fx)
	local layer = fx.Create("Frame", {
		Name = "Sky",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 0,
		Parent = fx.Panel,
	})

	-- a very faint glow in the top-right corner
	local haze = fx.Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -60, 0, 40),
		Size = UDim2.fromOffset(520, 520),
		BackgroundTransparency = 1,
		ImageColor3 = rgb(150, 140, 255),
		ImageTransparency = 0.85,
		ZIndex = 0,
		Parent = layer,
	})
	fx.Image(haze, "haze")

	-- tiny stars, each twinkling on its own slow timer
	for _ = 1, fx.Mobile and 40 or 80 do
		local size = math.random() < 0.25 and 3 or 2
		local base = 0.3 + math.random() * 0.4
		local star = fx.Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(math.random(), math.random()),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = STAR_COLORS[math.random(1, #STAR_COLORS)],
			BackgroundTransparency = base,
			BorderSizePixel = 0,
			ZIndex = 0,
			Parent = layer,
		}, { fx.Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		loop(fx, star, 1.5 + math.random() * 2.5, { BackgroundTransparency = math.min(base + 0.45, 0.95) }, math.random() * 3)
	end

	-- a few brighter stars with a cross sparkle that pulses
	for _ = 1, fx.Mobile and 3 or 5 do
		local size = math.random(9, 13)
		local s = fx.Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.04 + math.random() * 0.92, 0.05 + math.random() * 0.9),
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			ImageColor3 = rgb(225, 230, 255),
			ImageTransparency = 0.25,
			ZIndex = 0,
			Parent = layer,
		})
		fx.Image(s, "sparkle")
		loop(fx, s, 1.8 + math.random() * 1.6, {
			ImageTransparency = 0.8,
			Size = UDim2.fromOffset(size * 0.6, size * 0.6),
		}, math.random() * 2)
	end

	-- every so often a shooting star streaks down and to the left, then fades
	local alive = true
	fx.Track(function() alive = false end)
	task.spawn(function()
		task.wait(2 + math.random() * 3)
		while alive do
			if fx.Main.Visible and layer.Parent then
				local dx, dy = -(200 + math.random() * 120), 90 + math.random() * 60
				local length = 110
				local streak = fx.Create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5), -- the head is the right end
					Position = UDim2.fromScale(0.35 + math.random() * 0.6, 0.05 + math.random() * 0.45),
					Size = UDim2.fromOffset(length, 2),
					Rotation = math.deg(math.atan2(dy, dx)),
					BackgroundColor3 = rgb(225, 225, 255),
					BorderSizePixel = 0,
					ZIndex = 0,
					Parent = layer,
				}, {
					fx.Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
					fx.Create("UIGradient", { -- a fading tail behind a bright head
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.7, 0.55),
							NumberSequenceKeypoint.new(1, 0.05),
						}),
					}),
				})
				local from = streak.Position
				local move = TweenService:Create(streak, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = UDim2.new(from.X.Scale, dx, from.Y.Scale, dy),
					BackgroundTransparency = 1,
				})
				move:Play()
				fx.Track(move)
				move.Completed:Connect(function()
					streak:Destroy()
				end)
			end
			task.wait(6 + math.random() * 7)
		end
	end)
end

local theme = {
	Name = "Midnight",
	Colors = {
		Accent = rgb(90, 120, 255),   -- deep blue
		Accent2 = rgb(170, 110, 255), -- violet
		Background = rgb(11, 12, 23), -- very dark navy
		Sidebar = rgb(16, 16, 29),
		Card = rgb(19, 20, 35),
		Field = rgb(24, 25, 46),
	},
	Effects = function(fx)
		glow(fx)
		sky(fx)
	end,
}

-- register it too, for loaders (like FlowAuth) that don't pass the return value back
local env = (getgenv and getgenv()) or _G
env.GenHookThemes = env.GenHookThemes or {}
env.GenHookThemes[theme.Name] = theme

return theme
