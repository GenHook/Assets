--[[
	GenHook theme: Christmas
	Red and green accents, a string of twinkling lights along the top of the menu and soft
	falling snow. Loaded by the library when someone picks "Christmas" in Themes.

	A theme file returns:
	  Colors  = { Accent = Color3, ... }  -- any of: Accent, Accent2, Background, Sidebar, Card,
	                                         Field, Text, SubText, Online, Warning, Danger
	  Effects = function(fx) ... end      -- optional decorations; fx gives you:
	      fx.Main, fx.Width, fx.Height, fx.Sidebar, fx.Header, fx.Mobile, fx.Theme
	      fx.Create(class, props, children)  -- like Instance.new; removed with the theme
	      fx.Track(thing)                    -- a connection, tween, instance or function,
	                                            cleaned up when the theme changes or the menu closes
]]

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local rgb = Color3.fromRGB

local LIGHT_COLORS = {
	rgb(240, 70, 82), rgb(64, 200, 122), rgb(255, 200, 90), rgb(80, 160, 255), rgb(255, 238, 215),
}

local function round(fx, r)
	return fx.Create("UICorner", { CornerRadius = r or UDim.new(1, 0) })
end

local function lights(fx)
	local layer = fx.Create("Frame", {
		Name = "Lights",
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		ZIndex = 9,
		Parent = fx.Main,
	})
	-- the wire hangs in loops; each loop is LOOP wide and sags SAG in the middle
	local LOOP, SAG, TOP = 110, 9, 1
	local function wireY(x)
		local t = (x % LOOP) / LOOP
		return TOP + SAG * 4 * t * (1 - t)
	end
	local step = 10
	for x = 0, fx.Width - step, step do
		local y1, y2 = wireY(x), wireY(x + step)
		local dx, dy = step, y2 - y1
		fx.Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x + dx / 2, (y1 + y2) / 2),
			Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + 1, 1.5),
			Rotation = math.deg(math.atan2(dy, dx)),
			BackgroundColor3 = rgb(70, 74, 70),
			BorderSizePixel = 0,
			ZIndex = 9,
			Parent = layer,
		})
	end
	-- bulbs sit in the dips of the wire
	local i = 0
	for x = 14, fx.Width - 10, 26 do
		local t = (x % LOOP) / LOOP
		if t > 0.08 and t < 0.92 then
			i = i + 1
			local color = LIGHT_COLORS[(i - 1) % #LIGHT_COLORS + 1]
			local y = wireY(x)
			local glow = fx.Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(x, y + 7),
				Size = UDim2.fromOffset(16, 16),
				BackgroundColor3 = color,
				BackgroundTransparency = 0.72,
				BorderSizePixel = 0,
				ZIndex = 9,
				Parent = layer,
			}, { round(fx) })
			fx.Create("Frame", { -- the bulb
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromOffset(x, y + 2),
				Size = UDim2.fromOffset(6, 9),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = 10,
				Parent = layer,
			}, { round(fx, UDim.new(0, 3)) })
			fx.Create("Frame", { -- the little cap
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromOffset(x, y + 3),
				Size = UDim2.fromOffset(4, 3),
				BackgroundColor3 = rgb(60, 62, 60),
				BorderSizePixel = 0,
				ZIndex = 10,
				Parent = layer,
			})
			-- twinkle: Roblox runs these tweens itself, so they cost almost nothing
			local tw = TweenService:Create(glow, TweenInfo.new(
				0.9 + math.random() * 1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, math.random() * 1.5
			), { BackgroundTransparency = 0.95 })
			tw:Play()
			fx.Track(tw)
		end
	end
end

local function snow(fx)
	local main, W, H = fx.Main, fx.Width, fx.Height
	local layer = fx.Create("Frame", {
		Name = "Snow",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 8,
		Parent = main,
	})
	local flakes = {}
	for n = 1, fx.Mobile and 14 or 30 do
		local size = math.random(2, 4)
		local f = fx.Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.25 + math.random() * 0.4,
			BorderSizePixel = 0,
			ZIndex = 8,
			Parent = layer,
		}, { round(fx) })
		flakes[n] = {
			F = f,
			X = math.random() * W,
			Y = math.random() * H,
			Speed = 14 + size * 7 + math.random() * 8, -- bigger flakes fall a bit faster
			Sway = 6 + math.random() * 10,
			Phase = math.random() * 6.28,
		}
	end
	local clock = 0
	fx.Track(RunService.RenderStepped:Connect(function(dt)
		if not main.Visible then return end -- paused while the menu is hidden
		clock = clock + dt
		for _, k in ipairs(flakes) do
			k.Y = k.Y + k.Speed * dt
			if k.Y > H + 6 then
				k.Y, k.X = -6, math.random() * W
			end
			k.F.Position = UDim2.fromOffset(k.X + math.sin(clock * 0.8 + k.Phase) * k.Sway, k.Y)
		end
	end))
end

local theme = {
	Name = "Christmas",
	Colors = {
		Accent = rgb(232, 64, 82),     -- red
		Accent2 = rgb(64, 200, 122),   -- green
		Background = rgb(19, 17, 24),  -- a touch warmer than default
		Sidebar = rgb(25, 21, 30),
		Card = rgb(31, 26, 36),
	},
	Effects = function(fx)
		lights(fx)
		snow(fx)
	end,
}

-- register it too, for loaders (like FlowAuth) that don't pass the return value back
local env = (getgenv and getgenv()) or _G
env.GenHookThemes = env.GenHookThemes or {}
env.GenHookThemes[theme.Name] = theme

return theme