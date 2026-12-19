--==================================================
-- Matrix Theme
--==================================================

local RunService = game:GetService("RunService")
local rgb = Color3.fromRGB

-- no < > & in here: the columns are rich text and those would need escaping
local CHARS = "0123456789ABCDEF{}[]=+*#$%;:"
local RAIN = "#46FF8C" -- the falling code
local HEAD = "#AAFFC8" -- the bright character at the bottom of each column
local LINE = 14        -- pixels per character

local function randomChar()
	local i = math.random(1, #CHARS)
	return string.sub(CHARS, i, i)
end

-- green glow rising from the bottom of the page
local function glow(fx)
	fx.Create("Frame", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 160),
		BackgroundColor3 = rgb(20, 200, 90),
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

-- each column is one rich-text label: characters fade in towards a bright head at the bottom
local function render(col)
	local parts = {}
	local n = #col.Chars
	for i = 1, n do
		if i == n then
			parts[i] = '<font color="' .. HEAD .. '" transparency="0.25">' .. col.Chars[i] .. "</font>"
		else
			local f = i / n
			local t = 1 - 0.62 * f ^ 1.6
			parts[i] = '<font color="' .. RAIN .. '" transparency="' .. string.format("%.2f", t) .. '">' .. col.Chars[i] .. "</font>"
		end
	end
	col.Label.Text = table.concat(parts, "\n")
end

local function rain(fx)
	-- behind the page content and clipped to the page, so it never reaches the sidebar
	local layer = fx.Create("Frame", {
		Name = "Rain",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 0,
		Parent = fx.Panel,
	})
	local count = fx.Mobile and 16 or 30
	local cols = {}
	local function reset(col, anywhere)
		local len = math.random(8, 18)
		col.Chars = {}
		for i = 1, len do
			col.Chars[i] = randomChar()
		end
		col.Label.Size = UDim2.fromOffset(LINE, len * LINE)
		col.Speed = 0.08 + math.random() * 0.09 -- page heights per second
		col.Y = anywhere and math.random() * 1.4 or -math.random() * 0.3
		render(col)
	end
	for n = 1, count do
		local label = fx.Create("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1), -- Position is the head (bottom) of the column
			BackgroundTransparency = 1,
			Font = Enum.Font.Code,
			TextSize = 13,
			LineHeight = LINE / 13,
			RichText = true,
			TextColor3 = rgb(70, 255, 140),
			TextYAlignment = Enum.TextYAlignment.Bottom,
			ZIndex = 0,
			Parent = layer,
		})
		-- spread the columns across the page, with a little jitter
		local col = { Label = label, X = (n - 0.5) / count + (math.random() - 0.5) * 0.4 / count }
		cols[n] = col
		reset(col, true)
	end
	local flick = 0
	fx.Track(RunService.RenderStepped:Connect(function(dt)
		if not fx.Main.Visible then return end -- paused while the menu is hidden
		flick = flick + dt
		local doFlicker = flick > 0.09
		if doFlicker then flick = 0 end
		for _, col in ipairs(cols) do
			col.Y = col.Y + col.Speed * dt
			if col.Y > 1.5 then -- the whole column has fallen out of the page
				reset(col, false)
			end
			col.Label.Position = UDim2.fromScale(col.X, col.Y)
			if doFlicker then
				-- the head picks a new character, plus one random character changes
				local chars = col.Chars
				chars[#chars] = randomChar()
				chars[math.random(1, #chars)] = randomChar()
				render(col)
			end
		end
	end))
end

local theme = {
	Name = "Matrix",
	Colors = {
		Accent = rgb(60, 255, 130),
		Accent2 = rgb(0, 190, 110),
		Background = rgb(14, 20, 15),
		Sidebar = rgb(17, 24, 19),
		Card = rgb(22, 30, 24),
		Field = rgb(28, 39, 30),
	},
	Effects = function(fx)
		glow(fx)
		rain(fx)
	end,
}

-- register it too, for loaders
local env = (getgenv and getgenv()) or _G
env.GenHookThemes = env.GenHookThemes or {}
env.GenHookThemes[theme.Name] = theme

return theme