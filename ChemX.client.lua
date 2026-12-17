--[[
	CHEM-X  |  v1.0.0  |  Developer: TOXC3N
	A radioactive-lab movement + customization interface.

	RUNTIME : Roblox client (LocalScript). Documented Roblox APIs only.
	INSTALL : Put this single file in StarterPlayer > StarterPlayerScripts as a LocalScript.
	          It builds its whole interface from code - nothing to place by hand.
	ACCESS  : Runs in Roblox Studio, or for UserIds listed in CONFIG.AuthorizedUserIds.
	NOTE    : Clients cannot use DataStores, so "Save preferences" lasts for the current
	          session only (stored as a player attribute).
]]

--====================================================================================
-- CONFIG  (everything you may want to edit lives here)
--====================================================================================
local CONFIG = {
	Name = "CHEM-X",
	Developer = "TOXC3N",
	Version = "1.0.0",

	-- Studio is always allowed. Add your own UserId (and testers) to use it in a live test server.
	AuthorizedUserIds = {},

	-- All colors as hex. Edit freely; the whole UI follows.
	Colors = {
		Background = "#080D09",
		Secondary  = "#101A12",
		Panel      = "#142019",
		DarkGreen  = "#102E19",
		Accent     = "#39FF14",
		Accent2    = "#8CFF3D",
		Lime       = "#B7FF00",
		Muted      = "#376B3F",
		Text       = "#F0FFE9",
		TextDim    = "#A3B7A0",
		Disabled   = "#465448",
		Warning    = "#E8D94B",
		Error      = "#FF5151",
		Info       = "#5CC8FF",
		Border     = "#376B3F",
		Glow       = "#39FF14",
	},

	-- Colors the Customization page can edit
	EditableColors = {
		{ Key = "Background", Label = "Primary background" },
		{ Key = "Secondary",  Label = "Secondary background" },
		{ Key = "Accent",     Label = "Primary accent" },
		{ Key = "Accent2",    Label = "Secondary accent" },
		{ Key = "Text",       Label = "Text color" },
		{ Key = "Border",     Label = "Border color" },
		{ Key = "Glow",       Label = "Glow color" },
	},

	ColorPresets = {
		{ Name = "RADIOACTIVE", Colors = { Background = "#080D09", Secondary = "#101A12", Accent = "#39FF14", Accent2 = "#8CFF3D", Text = "#F0FFE9", Border = "#376B3F", Glow = "#39FF14" } },
		{ Name = "SWAMP",       Colors = { Background = "#0A0F08", Secondary = "#141B0F", Accent = "#7BB33A", Accent2 = "#A8D45A", Text = "#EEF5E2", Border = "#4A6330", Glow = "#7BB33A" } },
		{ Name = "ACID",        Colors = { Background = "#0C0D05", Secondary = "#171A08", Accent = "#D4FF00", Accent2 = "#F0FF70", Text = "#FBFFE0", Border = "#6B7A14", Glow = "#D4FF00" } },
		{ Name = "TEAL HAZARD", Colors = { Background = "#05100F", Secondary = "#0A1B19", Accent = "#19FFC8", Accent2 = "#7DFFE3", Text = "#E6FFFA", Border = "#1F6B5E", Glow = "#19FFC8" } },
	},

	Movement = {
		DefaultWalkSpeed = 16,
		MaxWalkSpeed = 200,
		WalkStep = 4,
		DefaultFlightSpeed = 50,
		MinFlightSpeed = 5,
		MaxFlightSpeed = 300,
		FlightStep = 10,
	},

	Presets = {
		{ Name = "DEFAULT",  Speed = 16,  Desc = "Standard Roblox walking speed. Turns the speed override off." },
		{ Name = "LIGHT",    Speed = 24,  Desc = "A gentle boost for exploring. Easy to control." },
		{ Name = "FAST",     Speed = 50,  Desc = "Quick traversal for large maps." },
		{ Name = "EXTREME",  Speed = 120, Desc = "Very fast. Great for stress-testing your anti-cheat and map bounds." },
	},

	UI = {
		Scale = 1,                 -- 0.6 - 1.4
		WindowTransparency = 0.03, -- 0 - 0.6
		PanelTransparency = 0.25,  -- 0 - 0.8
		CornerRadius = 10,         -- px
		BorderIntensity = 0.7,     -- 0 - 1
		GlowIntensity = 0.6,       -- 0 - 1
		SidebarWidth = 176,        -- 120 - 240
		AnimationSpeed = 1,        -- 0.25 - 3
		ParticleQuantity = 1,      -- 0.1 - 2
	},

	Effects = {
		Master = true,
		bubbles = true, particles = true, glow = true, bgAnim = true, chem = true,
		sparkle = true, ambiance = true, goo = true, emblem = true, uiGlow = true,
	},

	Performance = { LowEffects = false, ReduceParticles = false, DisableBackground = false, DisableUnneeded = false },

	Keys = {
		ToggleUI = Enum.KeyCode.RightShift,
		FlightToggle = Enum.KeyCode.F,
		FlightUp = Enum.KeyCode.Space,
		FlightDown = Enum.KeyCode.LeftControl,
		NavNext = Enum.KeyCode.RightBracket,
		NavPrev = Enum.KeyCode.LeftBracket,
	},

	Limits = { MaxBubbles = 24, MaxParticles = 30, MaxChem = 10 },

	Icons = { Home = "⌂", Movement = "➤", Effects = "✦", Potions = "⚗", Custom = "⚙", Settings = "☰", About = "ⓘ" },

	Rarity = { Common = "#A3B7A0", Rare = "#5CC8FF", Epic = "#B66DFF", Legendary = "#FFB020", Mythic = "#FF4F6D" },

	-- Cosmetic UI themes. Colors override the theme; Fx sets effect intensities.
	Potions = {
		{ Id = "elixir", Name = "RADIOACTIVE ELIXIR", Rarity = "Rare", Liquid = "#39FF14",
			Desc = "Pure neon isotope solution. The signature CHEM-X glow.",
			Colors = { Accent = "#39FF14", Accent2 = "#8CFF3D", Glow = "#39FF14", Border = "#376B3F" },
			Fx = { bubbles = 1, particles = 1, glow = 1, sparkle = 1 } },
		{ Id = "slime", Name = "SLIME BREW", Rarity = "Common", Liquid = "#1F8A2E",
			Desc = "Thick, deep toxic green sludge with a swampy shimmer.",
			Colors = { Accent = "#2FBF4A", Accent2 = "#6BCB5A", Glow = "#2FBF4A", Border = "#2E5F36", Secondary = "#0F1A0F" },
			Fx = { bubbles = 1.4, particles = 0.6, glow = 0.7, sparkle = 0.5 } },
		{ Id = "mutation", Name = "MUTATION SERUM", Rarity = "Epic", Liquid = "#B7FF00",
			Desc = "Unstable lime serum. Everything glows a little too brightly.",
			Colors = { Accent = "#B7FF00", Accent2 = "#E2FF5C", Glow = "#B7FF00", Border = "#5B6B1E" },
			Fx = { bubbles = 1, particles = 1.4, glow = 1.2, sparkle = 1.2 } },
		{ Id = "chemx", Name = "CHEMICAL X", Rarity = "Legendary", Liquid = "#19FFB0",
			Desc = "Electric green with a cold, crackling edge.",
			Colors = { Accent = "#19FFB0", Accent2 = "#7DFFD8", Glow = "#19FFB0", Border = "#1F6B55", Secondary = "#0A1914" },
			Fx = { bubbles = 0.8, particles = 1.2, glow = 1.5, sparkle = 1.5 } },
		{ Id = "darktoxin", Name = "DARK TOXIN", Rarity = "Mythic", Liquid = "#0B7A4B",
			Desc = "Black as a sealed vault, veined with emerald.",
			Colors = { Background = "#030504", Secondary = "#080F0B", Accent = "#00C27A", Accent2 = "#12E39A", Glow = "#00C27A", Border = "#0E4A32" },
			Fx = { bubbles = 0.7, particles = 0.8, glow = 1, sparkle = 0.6 } },
	},
}

--====================================================================================
-- Services / authorization
--====================================================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local TOUCH = UIS.TouchEnabled
local camera = workspace.CurrentCamera

local authorized = RunService:IsStudio() or table.find(CONFIG.AuthorizedUserIds, player.UserId) ~= nil
if not authorized then
	warn("[CHEM-X] Not authorized in this server. Add your UserId to CONFIG.AuthorizedUserIds.")
	return
end
local AUTH_LABEL = RunService:IsStudio() and "STUDIO" or "WHITELISTED"

--====================================================================================
-- Maid (central cleanup)
--====================================================================================
local Maid = {}
Maid.__index = Maid
function Maid.new() return setmetatable({ items = {} }, Maid) end
function Maid:Give(x) table.insert(self.items, x) return x end
function Maid:Clean()
	local items = self.items
	self.items = {}
	for _, x in items do
		local t = typeof(x)
		if t == "RBXScriptConnection" then x:Disconnect()
		elseif t == "Instance" then x:Destroy()
		elseif t == "function" then x() end
	end
end
local Cleanup = Maid.new()

--====================================================================================
-- State (single source of truth) + listeners
--====================================================================================
local U, M, P = CONFIG.UI, CONFIG.Movement, CONFIG.Performance
local Defaults = {
	flight = false, flightSpeed = M.DefaultFlightSpeed,
	speedEnabled = false, walkSpeed = M.DefaultWalkSpeed,
	fxMaster = CONFIG.Effects.Master,
	uiScale = U.Scale, windowTransp = U.WindowTransparency, panelTransp = U.PanelTransparency,
	cornerRadius = U.CornerRadius, borderIntensity = U.BorderIntensity, glowIntensity = U.GlowIntensity,
	sidebarWidth = U.SidebarWidth, animSpeed = U.AnimationSpeed, particleQty = U.ParticleQuantity,
	animations = true, pageTransitions = true, bgEffects = true, sidebarCollapsed = false,
	lowEffects = P.LowEffects, reduceParticles = P.ReduceParticles, disableBg = P.DisableBackground, disableUnneeded = P.DisableUnneeded,
	showShortcuts = true, potion = "", profile = "Default",
}
local FX_IDS = { "bubbles", "particles", "glow", "bgAnim", "chem", "sparkle", "ambiance", "goo", "emblem", "uiGlow" }
for _, id in FX_IDS do
	Defaults["fx_" .. id] = CONFIG.Effects[id] ~= false
	Defaults["fxi_" .. id] = 1
end

local State = {}
for k, v in Defaults do State[k] = v end
local listeners, anyListeners = {}, {}

local function onState(key, fn)
	listeners[key] = listeners[key] or {}
	table.insert(listeners[key], fn)
end
local function onAnyState(fn) table.insert(anyListeners, fn) end
local function setState(key, value)
	if State[key] == value then return end
	State[key] = value
	if listeners[key] then for _, fn in listeners[key] do fn(value) end end
	for _, fn in anyListeners do fn(key, value) end
end

local Keys = {}
for k, v in CONFIG.Keys do Keys[k] = v end
local keysChanged = {}

--====================================================================================
-- Theme manager
--====================================================================================
local Theme = { colors = {}, bindings = {}, refreshers = {} }
for k, hex in CONFIG.Colors do Theme.colors[k] = Color3.fromHex(hex) end

function Theme.bind(inst, prop, key, fn)
	table.insert(Theme.bindings, { inst, prop, key, fn })
	local c = Theme.colors[key]
	inst[prop] = fn and fn(c) or c
end
function Theme.onRefresh(fn) table.insert(Theme.refreshers, fn) fn() end
function Theme.refresh()
	local live = {}
	for _, b in Theme.bindings do
		local inst = b[1]
		if inst:IsDescendantOf(game) then
			local c = Theme.colors[b[3]]
			inst[b[2]] = b[4] and b[4](c) or c
			table.insert(live, b)
		end
	end
	Theme.bindings = live
	for _, fn in Theme.refreshers do fn() end
end
function Theme.setMany(map)
	for k, hex in map do
		local ok, c = pcall(Color3.fromHex, hex)
		if ok then Theme.colors[k] = c end
	end
	Theme.refresh()
end
function Theme.reset()
	for k, hex in CONFIG.Colors do Theme.colors[k] = Color3.fromHex(hex) end
	Theme.refresh()
end

--====================================================================================
-- Animation helper
--====================================================================================
local Anim = {}
function Anim.tween(inst, props, t, style, dir)
	t = t or 0.2
	if not State.animations then
		for k, v in props do inst[k] = v end
		return nil, 0
	end
	local dur = t / math.max(State.animSpeed, 0.05)
	local tw = TweenService:Create(inst, TweenInfo.new(dur, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw, dur
end

--====================================================================================
-- Gui roots + element factory
--====================================================================================
local gui = Instance.new("ScreenGui")
gui.Name = "CHEM-X"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")
Cleanup:Give(gui)

local order = 0
local TEXT_CLASSES = { TextLabel = true, TextButton = true, TextBox = true }
local function new(class, props, parent)
	local inst = Instance.new(class)
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
		order += 1
		inst.LayoutOrder = order
		if TEXT_CLASSES[class] then
			inst.BackgroundTransparency = 1
			inst.Font = Enum.Font.Gotham
		end
	end
	for k, v in props do inst[k] = v end
	inst.Parent = parent
	return inst
end

local styled = { corners = {}, strokes = {}, panels = {} }

local function pill(inst) return new("UICorner", { CornerRadius = UDim.new(1, 0) }, inst) end
local function corner(inst, mult)
	local c = new("UICorner", { CornerRadius = UDim.new(0, State.cornerRadius * (mult or 1)) }, inst)
	table.insert(styled.corners, { c, mult or 1 })
	return c
end
local function strokeTarget(s)
	local glowOn = s:GetAttribute("Glow") == true and State.fx_uiGlow and State.fxMaster
	if glowOn then
		return { Color = Theme.colors.Glow, Transparency = 1 - 0.9 * State.glowIntensity, Thickness = 2 }
	end
	return { Color = Theme.colors[s:GetAttribute("Key")], Transparency = 1 - State.borderIntensity, Thickness = 1 }
end
local function stroke(inst, key)
	local s = new("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, inst)
	s:SetAttribute("Key", key or "Border")
	for k, v in strokeTarget(s) do s[k] = v end
	table.insert(styled.strokes, s)
	return s
end
local function setGlow(s, on)
	s:SetAttribute("Glow", on)
	Anim.tween(s, strokeTarget(s), 0.18)
end
local function panel(inst, key)
	Theme.bind(inst, "BackgroundColor3", key or "Panel")
	inst.BackgroundTransparency = State.panelTransp
	table.insert(styled.panels, inst)
end
local function restyle()
	local alive = {}
	for _, e in styled.corners do
		if e[1].Parent then e[1].CornerRadius = UDim.new(0, State.cornerRadius * e[2]) table.insert(alive, e) end
	end
	styled.corners = alive
	alive = {}
	for _, s in styled.strokes do
		if s.Parent then for k, v in strokeTarget(s) do s[k] = v end table.insert(alive, s) end
	end
	styled.strokes = alive
	alive = {}
	for _, p in styled.panels do
		if p.Parent then p.BackgroundTransparency = State.panelTransp table.insert(alive, p) end
	end
	styled.panels = alive
end
Theme.onRefresh(restyle)

local function list(parent, pad, dir, halign)
	return new("UIListLayout", {
		Padding = UDim.new(0, pad or 6), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = dir or Enum.FillDirection.Vertical,
		HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
	}, parent)
end
local function pad(parent, l, t, r, b)
	return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r or l), PaddingBottom = UDim.new(0, b or t) }, parent)
end
local function merge(a, b) local r = {} for k, v in a do r[k] = v end if b then for k, v in b do r[k] = v end end return r end

local function label(parent, text, size, colorKey, font, props)
	local l = new("TextLabel", merge({
		Text = text, TextSize = size, Font = font or Enum.Font.Gotham, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	}, props), parent)
	Theme.bind(l, "TextColor3", colorKey or "Text")
	return l
end

local ROW = TOUCH and 46 or 36

--====================================================================================
-- Tooltips
--====================================================================================
local tip = new("TextLabel", { Visible = false, ZIndex = 200, AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 0),
	Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = false, BackgroundTransparency = 0, Text = "" }, gui)
Theme.bind(tip, "BackgroundColor3", "Background")
Theme.bind(tip, "TextColor3", "Text")
pad(tip, 8, 5)
new("UICorner", { CornerRadius = UDim.new(0, 6) }, tip)
local tipStroke = new("UIStroke", { Thickness = 1 }, tip)
Theme.bind(tipStroke, "Color", "Accent")

local function attachTip(inst, text)
	if not text or TOUCH then return end
	local function place()
		local m = UIS:GetMouseLocation()
		local vp = camera.ViewportSize
		tip.Position = UDim2.fromOffset(math.min(m.X + 14, vp.X - tip.AbsoluteSize.X - 6), math.min(m.Y + 16, vp.Y - 30))
	end
	inst.MouseEnter:Connect(function() tip.Text = text tip.Visible = true place() end)
	inst.MouseMoved:Connect(place)
	inst.MouseLeave:Connect(function() tip.Visible = false end)
end

--====================================================================================
-- Drag manager (sliders + window)
--====================================================================================
local Drag = { fn = nil, onEnd = nil, scroll = nil }
function Drag.start(inst, fn, onEnd)
	Drag.fn, Drag.onEnd = fn, onEnd
	local sf = inst:FindFirstAncestorOfClass("ScrollingFrame")
	if sf then Drag.scroll = sf sf.ScrollingEnabled = false end
end
function Drag.stop()
	local e = Drag.onEnd
	Drag.fn, Drag.onEnd = nil, nil
	if Drag.scroll then Drag.scroll.ScrollingEnabled = true Drag.scroll = nil end
	if e then e() end
end
Cleanup:Give(UIS.InputChanged:Connect(function(input)
	if Drag.fn and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		Drag.fn(input.Position)
	end
end))
Cleanup:Give(UIS.InputEnded:Connect(function(input)
	if Drag.fn and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		Drag.stop()
	end
end))

--====================================================================================
-- Effects model (what is active, how many objects)
--====================================================================================
local BG_GROUP = { bubbles = true, particles = true, chem = true, bgAnim = true, ambiance = true }
local UNNEEDED = { ambiance = true, sparkle = true, chem = true, goo = true }
local function fxOn(id)
	if not State.fxMaster or not State["fx_" .. id] then return false end
	if BG_GROUP[id] and (not State.bgEffects or State.disableBg) then return false end
	if State.lowEffects and (id == "bgAnim" or id == "ambiance" or id == "sparkle") then return false end
	if State.disableUnneeded and UNNEEDED[id] then return false end
	return true
end
local function quantity()
	local q = State.particleQty
	if State.lowEffects then q *= 0.25 end
	if State.reduceParticles then q *= 0.5 end
	return q
end
local function countFor(id, limit)
	if not fxOn(id) then return 0 end
	return math.clamp(math.floor(limit * quantity() * State["fxi_" .. id] + 0.5), 0, limit)
end
local function activeFxCount()
	local n = 0
	for _, id in FX_IDS do if fxOn(id) then n += 1 end end
	return n
end

--====================================================================================
-- Notifications
--====================================================================================
local Notify = { recent = {}, active = {} }
local NOTIF_TYPES = {
	success = { icon = "✔", key = "Accent" }, info = { icon = "i", key = "Info" },
	warning = { icon = "!", key = "Warning" }, error = { icon = "✖", key = "Error" },
}
local notifHost = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -14, 0, 50), Size = UDim2.new(0, 290, 1, -70), ZIndex = 150 }, gui)
list(notifHost, 8, nil, Enum.HorizontalAlignment.Right)
new("UIScale", { Scale = TOUCH and 0.85 or 1 }, notifHost)

local function dismissNotif(holder)
	if holder:GetAttribute("Done") then return end
	holder:SetAttribute("Done", true)
	local idx = table.find(Notify.active, holder)
	if idx then table.remove(Notify.active, idx) end
	local card = holder:FindFirstChild("Card")
	if card and State.animations then
		local _, d = Anim.tween(card, { Position = UDim2.new(0, 320, 0, 0) }, 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		task.delay(d, function()
			if holder.Parent then
				Anim.tween(holder, { Size = UDim2.new(0, 290, 0, 0) }, 0.15)
				task.delay(0.2, function() if holder.Parent then holder:Destroy() end end)
			end
		end)
	else
		holder:Destroy()
	end
end

function Notify.push(kind, title, desc, duration)
	local sig = kind .. title
	local now = os.clock()
	if Notify.recent[sig] and now - Notify.recent[sig] < 1.2 then return end
	Notify.recent[sig] = now
	while #Notify.active >= 4 do dismissNotif(Notify.active[1]) end
	local ty = NOTIF_TYPES[kind] or NOTIF_TYPES.info
	local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, 290, 0, 66) }, notifHost)
	table.insert(Notify.active, holder)
	local card = new("Frame", { Name = "Card", Size = UDim2.fromScale(1, 1), Position = UDim2.new(0, State.animations and 320 or 0, 0, 0), BackgroundTransparency = 0.05 }, holder)
	Theme.bind(card, "BackgroundColor3", "Background")
	corner(card, 0.8)
	local st = new("UIStroke", { Thickness = 1.5 }, card)
	Theme.bind(st, "Color", ty.key)
	local ic = new("Frame", { Size = UDim2.fromOffset(34, 34), Position = UDim2.new(0, 10, 0.5, -17) }, card)
	pill(ic)
	Theme.bind(ic, "BackgroundColor3", ty.key, function(c) return c:Lerp(Theme.colors.Background, 0.7) end)
	local icl = new("TextLabel", { Size = UDim2.fromScale(1, 1), Text = ty.icon, Font = Enum.Font.GothamBlack, TextSize = 16 }, ic)
	Theme.bind(icl, "TextColor3", ty.key)
	local t = new("TextLabel", { Position = UDim2.new(0, 54, 0, 8), Size = UDim2.new(1, -62, 0, 18), Text = title, Font = Enum.Font.GothamBlack,
		TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)
	Theme.bind(t, "TextColor3", ty.key)
	local d = new("TextLabel", { Position = UDim2.new(0, 54, 0, 27), Size = UDim2.new(1, -62, 0, 32), Text = desc or "", TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, card)
	Theme.bind(d, "TextColor3", "TextDim")
	Anim.tween(card, { Position = UDim2.new(0, 0, 0, 0) }, 0.3, Enum.EasingStyle.Back)
	task.delay(duration or 3, function() if holder.Parent then dismissNotif(holder) end end)
end
local function notify(kind, title, desc, dur) Notify.push(kind, title, desc, dur) end

--====================================================================================
-- Reusable widgets
--====================================================================================
local function button(parent, text, size, onClick, o)
	o = o or {}
	local b = new("TextButton", { Size = size, Text = "", AutoButtonColor = false, BackgroundTransparency = 0 }, parent)
	corner(b, 0.8)
	local s = stroke(b, "Muted")
	local sc = new("UIScale", {}, b)
	local txt = new("TextLabel", { Size = UDim2.fromScale(1, 1), Text = (o.icon and (o.icon .. "  ") or "") .. text,
		Font = Enum.Font.GothamBold, TextSize = o.textSize or 12, TextWrapped = true }, b)
	local hovered = false
	local function base()
		local c = Theme.colors
		if o.danger then return c.Error:Lerp(c.Background, 0.65) end
		if o.primary then return c.DarkGreen:Lerp(c.Accent, 0.28) end
		return c.DarkGreen
	end
	local function visual(animate)
		local c = Theme.colors
		local dis = b:GetAttribute("Disabled") == true
		local col = dis and c.Disabled:Lerp(c.Background, 0.5) or (hovered and base():Lerp(c.Accent, 0.22) or base())
		if animate then Anim.tween(b, { BackgroundColor3 = col }, 0.15) else b.BackgroundColor3 = col end
		txt.TextColor3 = dis and c.Disabled or c.Text
		setGlow(s, hovered and not dis)
	end
	visual(false)
	Theme.onRefresh(function() if b.Parent then visual(false) end end)
	b:GetAttributeChangedSignal("Disabled"):Connect(function() visual(true) end)
	b.MouseEnter:Connect(function() hovered = true visual(true) end)
	b.MouseLeave:Connect(function() hovered = false sc.Scale = 1 visual(true) end)
	b.MouseButton1Down:Connect(function() if b:GetAttribute("Disabled") ~= true then Anim.tween(sc, { Scale = 0.95 }, 0.08) end end)
	b.MouseButton1Up:Connect(function() Anim.tween(sc, { Scale = 1 }, 0.1) end)
	b.Activated:Connect(function()
		if b:GetAttribute("Disabled") == true then return end
		if onClick then onClick() end
	end)
	b:SetAttribute("Label", text)
	b:GetAttributeChangedSignal("Text"):Connect(function()
		txt.Text = (o.icon and (o.icon .. "  ") or "") .. tostring(b:GetAttribute("Text"))
	end)
	attachTip(b, o.tip)
	return b
end
local function setBtn(b, t) b:SetAttribute("Text", t) end

-- Two-click confirmation for destructive actions
local function confirmButton(parent, text, size, onConfirm, o)
	local armed = false
	local btn
	btn = button(parent, text, size, function()
		if not armed then
			armed = true
			setBtn(btn, "CLICK AGAIN TO CONFIRM")
			task.delay(3, function() if armed and btn.Parent then armed = false setBtn(btn, text) end end)
		else
			armed = false
			setBtn(btn, text)
			onConfirm()
		end
	end, o)
	return btn
end

local function card(parent, title, subtitle)
	local f = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, parent)
	panel(f, "Panel")
	corner(f, 1)
	stroke(f, "Border")
	pad(f, 14, 12)
	list(f, 8)
	if title then label(f, title, 15, "Accent", Enum.Font.GothamBlack) end
	if subtitle then label(f, subtitle, 12, "TextDim") end
	return f
end

local function toggleRow(parent, o)
	local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, parent)
	new("UISizeConstraint", { MinSize = Vector2.new(0, ROW) }, row)
	local tf = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -78, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, row)
	list(tf, 2)
	local head = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18) }, tf)
	local dot
	if o.indicator then
		dot = new("Frame", { Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0, 0, 0.5, -4) }, head)
		pill(dot)
	end
	label(head, o.title, 13, "Text", Enum.Font.GothamBold, { Size = UDim2.new(1, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.None,
		TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd }).Position = UDim2.fromOffset(dot and 16 or 0, 0)
	if o.desc then label(tf, o.desc, 11, "TextDim") end
	local sw = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(64, TOUCH and 30 or 26),
		Text = "", AutoButtonColor = false, BackgroundTransparency = 0 }, row)
	pill(sw)
	local swStroke = stroke(sw, "Muted")
	local knob = new("Frame", { Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0) }, sw)
	pill(knob)
	local state = new("TextLabel", { Size = UDim2.new(1, -28, 1, 0), Font = Enum.Font.GothamBlack, TextSize = 11, Text = "OFF" }, sw)
	local function visual(v, animate)
		local c = Theme.colors
		local dis = row:GetAttribute("Disabled") == true
		local track = v and c.DarkGreen:Lerp(c.Accent, 0.55) or c.Disabled:Lerp(c.Background, 0.5)
		if dis then track = c.Disabled:Lerp(c.Background, 0.7) end
		local pos = v and UDim2.new(1, -23, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		if animate then
			Anim.tween(sw, { BackgroundColor3 = track }, 0.15)
			Anim.tween(knob, { Position = pos }, 0.15)
		else
			sw.BackgroundColor3 = track
			knob.Position = pos
		end
		knob.BackgroundColor3 = v and c.Text or c.TextDim
		state.Text = v and "ON" or "OFF"
		state.Position = v and UDim2.fromOffset(0, 0) or UDim2.fromOffset(26, 0)
		state.TextColor3 = v and c.Background or c.TextDim
		if dot then dot.BackgroundColor3 = (v and not dis) and c.Accent or c.Disabled end
		setGlow(swStroke, v and not dis)
	end
	local function current() return State[o.key] end
	visual(current(), false)
	onState(o.key, function(v) visual(v, true) if o.onChanged then o.onChanged(v) end end)
	Theme.onRefresh(function() if sw.Parent then visual(current(), false) end end)
	row:GetAttributeChangedSignal("Disabled"):Connect(function() visual(current(), true) end)
	sw.Activated:Connect(function()
		if row:GetAttribute("Disabled") == true then return end
		setState(o.key, not State[o.key])
	end)
	attachTip(row, o.tip)
	attachTip(sw, o.tip)
	return row
end

local function sliderRow(parent, o)
	local min, max, step = o.min, o.max, o.step or 1
	local fmt = o.fmt or function(v) return step >= 1 and tostring(math.floor(v + 0.5)) or string.format("%.2f", v) end
	local function snap(v)
		v = math.clamp(v, min, max)
		v = min + math.floor((v - min) / step + 0.5) * step
		return math.clamp(tonumber(string.format("%.4f", v)) or min, min, max)
	end
	local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, parent)
	list(row, 3)
	local head = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24) }, row)
	label(head, o.title, 13, "Text", Enum.Font.GothamBold, { Size = UDim2.new(1, -86, 1, 0), AutomaticSize = Enum.AutomaticSize.None,
		TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
	local box = new("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(78, 24),
		Font = Enum.Font.GothamBold, TextSize = 13, ClearTextOnFocus = false, Text = "", BackgroundTransparency = 0 }, head)
	Theme.bind(box, "TextColor3", "Accent")
	Theme.bind(box, "BackgroundColor3", "Background")
	corner(box, 0.6)
	stroke(box, "Border")
	if o.desc then label(row, o.desc, 11, "TextDim") end
	local hit = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TOUCH and 34 or 24) }, row)
	local track = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 8) }, hit)
	pill(track)
	Theme.bind(track, "BackgroundColor3", "Background")
	local tStroke = stroke(track, "Border")
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1) }, track)
	pill(fill)
	local handle = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(TOUCH and 24 or 18, TOUCH and 24 or 18), Position = UDim2.fromScale(0, 0.5), ZIndex = 3 }, track)
	pill(handle)
	local hStroke = stroke(handle, "Glow")
	local dragging = false

	local function colors()
		local dis = row:GetAttribute("Disabled") == true
		fill.BackgroundColor3 = dis and Theme.colors.Disabled or Theme.colors.Accent
		handle.BackgroundColor3 = dis and Theme.colors.Disabled or Theme.colors.Text
		setGlow(hStroke, not dis)
	end
	local function visual(v, animate)
		local a = (v - min) / (max - min)
		if animate then
			Anim.tween(fill, { Size = UDim2.fromScale(a, 1) }, 0.15)
			Anim.tween(handle, { Position = UDim2.fromScale(a, 0.5) }, 0.15)
		else
			fill.Size = UDim2.fromScale(a, 1)
			handle.Position = UDim2.fromScale(a, 0.5)
		end
		box.Text = fmt(v)
	end
	visual(State[o.key], false)
	colors()
	Theme.onRefresh(function() if row.Parent then colors() end end)
	row:GetAttributeChangedSignal("Disabled"):Connect(colors)
	onState(o.key, function(v) visual(v, not dragging) if o.onChanged then o.onChanged(v) end end)

	local function setFromX(x)
		if row:GetAttribute("Disabled") == true then return end
		local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		setState(o.key, snap(min + (max - min) * a))
	end
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if row:GetAttribute("Disabled") == true then return end
			dragging = true
			setFromX(input.Position.X)
			Drag.start(hit, function(pos) setFromX(pos.X) end, function() dragging = false end)
		end
	end)
	box.FocusLost:Connect(function()
		local n = tonumber((box.Text:gsub("[^%d%.%-]", "")))
		if n and row:GetAttribute("Disabled") ~= true then setState(o.key, snap(n)) end
		box.Text = fmt(State[o.key])
	end)
	attachTip(row, o.tip)
	return row
end

-- DECREASE / INCREASE / RESET row bound to a numeric state key
local function stepper(parent, key, min, max, step, default, unitName)
	local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TOUCH and 40 or 34) }, parent)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	local third = UDim2.new(1 / 3, -6, 1, 0)
	local dec = button(f, "DECREASE", third, function() setState(key, math.max(min, State[key] - step)) end, { icon = "−", tip = "Lower " .. unitName .. " by " .. step })
	local inc = button(f, "INCREASE", third, function() setState(key, math.min(max, State[key] + step)) end, { icon = "+", tip = "Raise " .. unitName .. " by " .. step })
	local rst = button(f, "RESET", third, function() setState(key, default) end, { icon = "↺", tip = "Back to " .. default })
	local function upd()
		dec:SetAttribute("Disabled", State[key] <= min)
		inc:SetAttribute("Disabled", State[key] >= max)
		rst:SetAttribute("Disabled", State[key] == default)
	end
	upd()
	onState(key, upd)
	return f
end

local function row(parent, h)
	local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h) }, parent)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, f)
	return f
end

--====================================================================================
-- Emblem (radioactive trefoil made from UI shapes)
--====================================================================================
local Emblems = {}
local function makeEmblem(parent, px)
	local root = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(px, px) }, parent)
	local spin = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) }, root)
	local ring = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.96, 0.96) }, spin)
	pill(ring)
	local base = math.max(1.5, px / 30)
	local rs = new("UIStroke", { Thickness = base, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, ring)
	Theme.bind(rs, "Color", "Glow")
	for i = 0, 2 do
		local a = math.rad(90 + i * 120)
		local lobe = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5 + math.cos(a) * 0.2, 0.5 - math.sin(a) * 0.2), Size = UDim2.fromScale(0.42, 0.42) }, spin)
		pill(lobe)
		local ls = new("UIStroke", { Thickness = math.max(1.5, px / 18), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, lobe)
		Theme.bind(ls, "Color", "Accent")
	end
	local core = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.15, 0.15) }, spin)
	pill(core)
	Theme.bind(core, "BackgroundColor3", "Accent")
	table.insert(Emblems, { spin = spin, ring = rs, base = base })
	return root
end

local Wings = {}
local function makeWings(parent)
	local root = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(52, 40) }, parent)
	local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, root)
	for _, side in { -1, 1 } do
		local w = new("Frame", { AnchorPoint = Vector2.new(side == -1 and 1 or 0, 0.5), Position = UDim2.new(0.5, side * 5, 0.5, 0),
			Size = UDim2.fromOffset(22, 9), Rotation = side * -22 }, holder)
		pill(w)
		Theme.bind(w, "BackgroundColor3", "Accent")
	end
	local body = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 18) }, holder)
	pill(body)
	Theme.bind(body, "BackgroundColor3", "Accent2")
	table.insert(Wings, holder)
	return root
end

--====================================================================================
-- Window skeleton
--====================================================================================
local BASE_W, BASE_H, TITLE_H, STATUS_H = 800, 520, 44, 26

local main = new("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(BASE_W, BASE_H), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = State.windowTransp,
	ClipsDescendants = true, Active = true }, gui)
local uiScale = new("UIScale", { Scale = 0.01 }, main)
corner(main, 1.3)
local mainStroke = new("UIStroke", { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, main)
Theme.bind(mainStroke, "Color", "Glow")
local mainGrad = new("UIGradient", { Rotation = 90 }, main)
Theme.onRefresh(function()
	local c = Theme.colors
	mainGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, c.Background),
		ColorSequenceKeypoint.new(0.5, c.Background:Lerp(c.DarkGreen, 0.55)),
		ColorSequenceKeypoint.new(1, c.Background),
	})
end)

local bgLayer = new("Frame", { Name = "BG", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 1, ClipsDescendants = true }, main)
local body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, TITLE_H), Size = UDim2.new(1, 0, 1, -(TITLE_H + STATUS_H)), ZIndex = 2 }, main)
pad(body, 8, 8)
local gooLayer = new("Frame", { Name = "Goo", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, TITLE_H - 4), Size = UDim2.new(1, 0, 0, 40), ZIndex = 8, Active = false }, main)

-- Title bar
local titleBar = new("Frame", { Name = "TitleBar", Size = UDim2.new(1, 0, 0, TITLE_H), ZIndex = 10, Active = true }, main)
Theme.bind(titleBar, "BackgroundColor3", "Secondary")
corner(titleBar, 1.3)
local titleFill = new("Frame", { Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0.5, 0) }, titleBar)
Theme.bind(titleFill, "BackgroundColor3", "Secondary")
local titleLine = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 2), ZIndex = 2 }, titleBar)
Theme.bind(titleLine, "BackgroundColor3", "Accent2")
titleLine.BackgroundTransparency = 0.45

local logo = makeEmblem(titleBar, 30)
logo.Position = UDim2.fromOffset(12, 7)
logo.ZIndex = 11
local nameLbl = new("TextLabel", { Position = UDim2.fromOffset(50, 4), Size = UDim2.fromOffset(110, 22), Text = CONFIG.Name, Font = Enum.Font.GothamBlack, TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 11 }, titleBar)
Theme.bind(nameLbl, "TextColor3", "Accent")
local verLbl = new("TextLabel", { Position = UDim2.fromOffset(50, 24), Size = UDim2.fromOffset(110, 14), Text = "LAB v" .. CONFIG.Version .. "  •  " .. CONFIG.Developer,
	TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 11 }, titleBar)
Theme.bind(verLbl, "TextColor3", "TextDim")
local pageTitle = new("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(240, 24),
	Text = "// HOME", Font = Enum.Font.GothamBold, TextSize = 14, ZIndex = 11 }, titleBar)
Theme.bind(pageTitle, "TextColor3", "Accent2")

-- Status bar
local statusBar = new("Frame", { Name = "Status", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, STATUS_H), ZIndex = 10 }, main)
Theme.bind(statusBar, "BackgroundColor3", "Secondary")
corner(statusBar, 1.3)
local statusFill = new("Frame", { Size = UDim2.new(1, 0, 0.5, 0) }, statusBar)
Theme.bind(statusFill, "BackgroundColor3", "Secondary")
local statusDot = new("Frame", { Position = UDim2.new(0, 12, 0.5, -4), Size = UDim2.fromOffset(8, 8), ZIndex = 11 }, statusBar)
pill(statusDot)
Theme.bind(statusDot, "BackgroundColor3", "Accent")
local statusText = new("TextLabel", { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -40, 1, 0), Text = "", TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 11, Font = Enum.Font.Code }, statusBar)
Theme.bind(statusText, "TextColor3", "TextDim")

-- Sidebar + content
local sidebar = new("Frame", { Name = "Sidebar", Size = UDim2.new(0, State.sidebarWidth, 1, 0) }, body)
panel(sidebar, "Secondary")
corner(sidebar, 1)
stroke(sidebar, "Border")
local content = new("Frame", { Name = "Content", BackgroundTransparency = 1, Position = UDim2.new(0, State.sidebarWidth + 8, 0, 0),
	Size = UDim2.new(1, -(State.sidebarWidth + 8), 1, 0), ClipsDescendants = true }, body)

--====================================================================================
-- Pages registry + navigation
--====================================================================================
local PAGES = {
	{ Id = "Home",     Title = "HOME",           Icon = CONFIG.Icons.Home,     Desc = "Dashboard and quick start" },
	{ Id = "Movement", Title = "MOVEMENT",       Icon = CONFIG.Icons.Movement, Desc = "Flight, speed and presets" },
	{ Id = "Effects",  Title = "VISUAL EFFECTS", Icon = CONFIG.Icons.Effects,  Desc = "Toggle and tune decorations" },
	{ Id = "Potions",  Title = "POTIONS",        Icon = CONFIG.Icons.Potions,  Desc = "Cosmetic UI themes" },
	{ Id = "Custom",   Title = "CUSTOMIZATION",  Icon = CONFIG.Icons.Custom,   Desc = "Colors, sizes and animation" },
	{ Id = "Settings", Title = "SETTINGS",       Icon = CONFIG.Icons.Settings, Desc = "Controls, performance, saving" },
	{ Id = "About",    Title = "ABOUT",          Icon = CONFIG.Icons.About,    Desc = "Version, guide and credits" },
}
local pageFrames, navButtons = {}, {}
local Nav = { current = nil, index = 1 }
local Effects = {}
local animT = 0
local NAV_H = TOUCH and 46 or 40
local NAV_TOP = 46

for i, pg in PAGES do
	local sf = new("ScrollingFrame", { Name = pg.Id, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false,
		ScrollBarThickness = TOUCH and 6 or 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, BorderSizePixel = 0 }, content)
	Theme.bind(sf, "ScrollBarImageColor3", "Accent")
	pad(sf, 4, 2, 10, 12)
	list(sf, 10)
	pageFrames[pg.Id] = sf
end

local indicator = new("Frame", { Size = UDim2.fromOffset(4, NAV_H - 12), Position = UDim2.fromOffset(2, NAV_TOP + 6), ZIndex = 3 }, sidebar)
pill(indicator)
Theme.bind(indicator, "BackgroundColor3", "Accent")
local indGlow = new("UIStroke", { Thickness = 2, Transparency = 0.5 }, indicator)
Theme.bind(indGlow, "Color", "Glow")

local collapseBtn
local function sidebarCollapsed() return State.sidebarCollapsed or camera.ViewportSize.X < 700 end

local goPage
for i, pg in PAGES do
	local b = new("TextButton", { Position = UDim2.fromOffset(8, NAV_TOP + (i - 1) * (NAV_H + 4)), Size = UDim2.new(1, -16, 0, NAV_H),
		Text = "", AutoButtonColor = false, BackgroundTransparency = 0 }, sidebar)
	corner(b, 0.8)
	local ic = new("TextLabel", { Size = UDim2.fromOffset(34, NAV_H), Font = Enum.Font.GothamBold, TextSize = 18, Text = pg.Icon }, b)
	local lb = new("TextLabel", { Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -40, 1, 0), Text = pg.Title, Font = Enum.Font.GothamBold, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, b)
	local sc = new("UIScale", {}, b)
	local hovered = false
	local function vis()
		local c = Theme.colors
		local sel = Nav.current == pg.Id
		local col = sel and c.DarkGreen:Lerp(c.Accent, 0.22) or (hovered and c.DarkGreen or c.Secondary)
		Anim.tween(b, { BackgroundColor3 = col }, 0.15)
		ic.TextColor3 = sel and c.Accent or (hovered and c.Accent2 or c.TextDim)
		lb.TextColor3 = sel and c.Text or c.TextDim
		Anim.tween(ic, { Position = UDim2.fromOffset(hovered and 3 or 0, 0) }, 0.12)
	end
	b.BackgroundColor3 = Theme.colors.Secondary
	b:SetAttribute("Refresh", true)
	navButtons[pg.Id] = { btn = b, label = lb, icon = ic, vis = vis, index = i }
	b.MouseEnter:Connect(function() hovered = true vis() end)
	b.MouseLeave:Connect(function() hovered = false sc.Scale = 1 vis() end)
	b.MouseButton1Down:Connect(function() Anim.tween(sc, { Scale = 0.96 }, 0.08) end)
	b.MouseButton1Up:Connect(function() Anim.tween(sc, { Scale = 1 }, 0.1) end)
	b.Activated:Connect(function() goPage(pg.Id) end)
	attachTip(b, pg.Title .. " — " .. pg.Desc)
	vis()
end
Theme.onRefresh(function() for _, n in navButtons do n.vis() end end)

function goPage(id)
	if Nav.current == id then return end
	local old = Nav.current
	Nav.current = id
	Nav.index = navButtons[id].index
	if old then pageFrames[old].Visible = false end
	local pf = pageFrames[id]
	pf.Visible = true
	if State.pageTransitions and State.animations then
		pf.Position = UDim2.fromOffset(26, 0)
		Anim.tween(pf, { Position = UDim2.fromOffset(0, 0) }, 0.28, Enum.EasingStyle.Quint)
	else
		pf.Position = UDim2.fromOffset(0, 0)
	end
	pf.CanvasPosition = Vector2.zero
	Anim.tween(indicator, { Position = UDim2.fromOffset(2, NAV_TOP + 6 + (Nav.index - 1) * (NAV_H + 4)) }, 0.25, Enum.EasingStyle.Back)
	for _, n in navButtons do n.vis() end
	for _, pg in PAGES do if pg.Id == id then pageTitle.Text = "// " .. pg.Title end end
	if Effects.refreshLoop then
		Effects.render(animT)
		Effects.refreshLoop()
	end
end

collapseBtn = button(sidebar, "COLLAPSE", UDim2.new(1, -16, 0, 34), function() setState("sidebarCollapsed", not State.sidebarCollapsed) end,
	{ tip = "Collapse or expand the sidebar" })
collapseBtn.Position = UDim2.fromOffset(8, 6)

-- Sidebar decoration: a tiny potion + warning label
local sideDeco = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 56) }, sidebar)
local warn1 = new("TextLabel", { Size = UDim2.new(1, 0, 1, 0), Text = "⚠ CAUTION\nTOXIC MATERIALS\nAUTHORIZED USE ONLY", Font = Enum.Font.Code, TextSize = 10, TextWrapped = true }, sideDeco)
Theme.bind(warn1, "TextColor3", "Warning")
local warnStroke = new("UIStroke", { Thickness = 1, Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, warn1)
Theme.bind(warnStroke, "Color", "Warning")
corner(warn1, 0.6)

--====================================================================================
-- Movement systems
--====================================================================================
local function getParts()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and hum.Health > 0 and root and root:IsA("BasePart") then return char, hum, root end
	return nil
end

local Flight = { maid = Maid.new(), active = false, vel = Vector3.zero, up = false, down = false, prevAutoRotate = true }

function Flight.stop()
	if not Flight.active then return end
	Flight.active = false
	Flight.maid:Clean()
	Flight.vel = Vector3.zero
	local _, hum, root = getParts()
	if hum then
		hum.PlatformStand = false
		hum.AutoRotate = Flight.prevAutoRotate
	end
	if root then root.AssemblyLinearVelocity = Vector3.zero end
end

function Flight.start()
	if Flight.active then return true end
	local _, hum, root = getParts()
	if not hum then return false end
	Flight.active = true
	Flight.prevAutoRotate = hum.AutoRotate
	local att = Flight.maid:Give(new("Attachment", { Name = "ChemXFlightAttachment" }, root))
	local lv = Flight.maid:Give(new("LinearVelocity", { Name = "ChemXFlightVelocity", Attachment0 = att, RelativeTo = Enum.ActuatorRelativeTo.World,
		ForceLimitMode = Enum.ForceLimitMode.Magnitude, MaxForce = math.huge, VectorVelocity = Vector3.zero }, root))
	hum.PlatformStand = true
	hum.AutoRotate = false
	Flight.vel = Vector3.zero
	Flight.maid:Give(RunService.Heartbeat:Connect(function(dt)
		local _, h, r = getParts()
		if not h then Flight.stop() return end
		local cam = workspace.CurrentCamera
		local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		flatLook = flatLook.Magnitude > 1e-3 and flatLook.Unit or Vector3.zero
		local flatRight = Vector3.new(right.X, 0, right.Z)
		flatRight = flatRight.Magnitude > 1e-3 and flatRight.Unit or Vector3.zero
		local md = h.MoveDirection
		local typing = UIS:GetFocusedTextBox() ~= nil
		if md.Magnitude < 0.01 and not typing then
			-- fallback if the humanoid does not report MoveDirection while platform-standing
			local f = (UIS:IsKeyDown(Enum.KeyCode.W) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
			local s = (UIS:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
			md = flatLook * f + flatRight * s
		end
		local dir = look * md:Dot(flatLook) + right * md:Dot(flatRight)
		local vert = 0
		if not typing then
			if UIS:IsKeyDown(Keys.FlightUp) or Flight.up then vert += 1 end
			if UIS:IsKeyDown(Keys.FlightDown) or Flight.down then vert -= 1 end
		end
		dir += Vector3.yAxis * vert
		if dir.Magnitude > 1 then dir = dir.Unit end
		Flight.vel = Flight.vel:Lerp(dir * State.flightSpeed, math.min(1, dt * 8))
		lv.VectorVelocity = Flight.vel
		if md.Magnitude > 0.1 and flatLook.Magnitude > 0 then
			local target = CFrame.lookAt(Vector3.zero, flatLook)
			r.CFrame = CFrame.new(r.Position) * (r.CFrame.Rotation:Lerp(target, math.min(1, dt * 10)))
		end
	end))
	return true
end

local Speed = { hum = nil, base = 16, modified = false, maid = Maid.new() }
function Speed.apply()
	local hum = Speed.hum
	if not hum or not hum.Parent then return end
	if State.speedEnabled then
		local v = math.clamp(State.walkSpeed, 0, M.MaxWalkSpeed)
		Speed.modified = true
		if hum.WalkSpeed ~= v then hum.WalkSpeed = v end
	elseif Speed.modified then
		Speed.modified = false
		hum.WalkSpeed = Speed.base
	end
end

local UIState = {}  -- filled in later (dashboard refresh)

local charMaid = Maid.new()
local function onCharacter(char)
	Flight.stop()
	charMaid:Clean()
	Speed.hum = nil
	Speed.modified = false
	local hum = char:WaitForChild("Humanoid", 10)
	local root = char:WaitForChild("HumanoidRootPart", 10)
	if not hum or not root or not char.Parent then return end
	Speed.hum = hum
	Speed.base = hum.WalkSpeed
	charMaid:Give(hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		if State.speedEnabled and Speed.modified and hum.WalkSpeed ~= State.walkSpeed then Speed.apply() end
		UIState.refresh()
	end))
	charMaid:Give(hum.Died:Connect(function() Flight.stop() UIState.refresh() end))
	Speed.apply()
	if State.flight then Flight.start() end
	UIState.refresh()
end
Cleanup:Give(player.CharacterAdded:Connect(onCharacter))
Cleanup:Give(player.CharacterRemoving:Connect(function() Flight.stop() UIState.refresh() end))

-- Mobile flight buttons
local flightPad = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -20, 1, -120), Size = UDim2.fromOffset(70, 150), Visible = false }, gui)
list(flightPad, 10)
local function holdButton(txt, flag)
	local b = new("TextButton", { Size = UDim2.fromOffset(70, 70), Text = txt, Font = Enum.Font.GothamBlack, TextSize = 26, AutoButtonColor = false, BackgroundTransparency = 0.15 }, flightPad)
	Theme.bind(b, "BackgroundColor3", "DarkGreen")
	Theme.bind(b, "TextColor3", "Accent")
	pill(b)
	stroke(b, "Accent")
	b.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then Flight[flag] = true end end)
	b.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then Flight[flag] = false end end)
end
holdButton("▲", "up")
holdButton("▼", "down")

onState("flight", function(v)
	flightPad.Visible = v and TOUCH
	if v then
		if Flight.start() then
			notify("success", "FLIGHT ENABLED", "Use your move controls plus " .. Keys.FlightUp.Name .. " / " .. Keys.FlightDown.Name .. " to rise and sink.")
		else
			setState("flight", false)
			notify("error", "FLIGHT UNAVAILABLE", "No living character found. Try again after you spawn.")
		end
	else
		Flight.stop()
		notify("info", "FLIGHT DISABLED", "Normal movement restored.")
	end
	UIState.refresh()
end)
onState("speedEnabled", function(v)
	Speed.apply()
	notify(v and "success" or "info", v and "SPEED OVERRIDE ON" or "SPEED OVERRIDE OFF", v and ("WalkSpeed set to " .. State.walkSpeed .. ".") or "Original WalkSpeed restored.")
	UIState.refresh()
end)
onState("walkSpeed", function() Speed.apply() UIState.refresh() end)

--====================================================================================
-- Layout / window controls
--====================================================================================
local Layout, Window = {}, { open = true, minimized = false, token = 0, ox = 0, oy = 0 }

local function computeScale()
	local vp = camera.ViewportSize
	local fit = math.min(vp.X * 0.96 / BASE_W, vp.Y * 0.94 / BASE_H)
	return math.max(0.35, math.min(math.clamp(fit, 0.4, 1.1) * State.uiScale, fit))
end

function Layout.apply()
	Layout.scale = computeScale()
	if Window.open and not Window.animating then uiScale.Scale = Layout.scale end
	local col = sidebarCollapsed()
	local w = col and 58 or State.sidebarWidth
	Anim.tween(sidebar, { Size = UDim2.new(0, w, 1, 0) }, 0.2)
	Anim.tween(content, { Position = UDim2.new(0, w + 8, 0, 0), Size = UDim2.new(1, -(w + 8), 1, 0) }, 0.2)
	for _, n in navButtons do n.label.Visible = not col end
	setBtn(collapseBtn, col and "»" or "COLLAPSE")
	collapseBtn:SetAttribute("Disabled", camera.ViewportSize.X < 700)
	sideDeco.Visible = (not col) and not TOUCH
end

local launcher = new("TextButton", { Name = "Launcher", Size = UDim2.fromOffset(52, 52), Position = UDim2.new(0, 12, 0.5, -26), Text = "", AutoButtonColor = false, Visible = false, BackgroundTransparency = 0.1 }, gui)
Theme.bind(launcher, "BackgroundColor3", "Background")
pill(launcher)
local launchStroke = stroke(launcher, "Glow")
launchStroke:SetAttribute("Glow", true)
local lEmb = makeEmblem(launcher, 36)
lEmb.Position = UDim2.fromOffset(8, 8)
attachTip(launcher, "Open CHEM-X")

function Window.show()
	Window.token += 1
	Window.open = true
	launcher.Visible = false
	main.Visible = true
	Layout.scale = computeScale()
	Window.animating = true
	uiScale.Scale = Layout.scale * 0.85
	local tw, d = Anim.tween(uiScale, { Scale = Layout.scale }, 0.3, Enum.EasingStyle.Back)
	local tk = Window.token
	task.delay(d, function() if tk == Window.token then Window.animating = false uiScale.Scale = Layout.scale end end)
	if not tw then Window.animating = false end
	Effects.refreshLoop()
end
function Window.hide()
	Window.token += 1
	local tk = Window.token
	Window.open = false
	local _, d = Anim.tween(uiScale, { Scale = Layout.scale * 0.85 }, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	Window.animating = true
	task.delay(d, function()
		if tk == Window.token then
			main.Visible = false
			launcher.Visible = true
			Window.animating = false
		end
	end)
	Effects.refreshLoop()
end
function Window.setMinimized(v)
	Window.minimized = v
	if v then
		body.Visible = false
		statusBar.Visible = false
		Anim.tween(main, { Size = UDim2.fromOffset(BASE_W, TITLE_H) }, 0.2)
	else
		Anim.tween(main, { Size = UDim2.fromOffset(BASE_W, BASE_H) }, 0.2)
		body.Visible = true
		statusBar.Visible = true
	end
	Effects.refreshLoop()
end
function Window.toggle() if Window.open then Window.hide() else Window.show() end end
function Window.resetPosition()
	Window.ox, Window.oy = 0, 0
	main.Position = UDim2.fromScale(0.5, 0.5)
	if Window.minimized then Window.setMinimized(false) end
end
launcher.Activated:Connect(Window.show)

local function titleButton(text, xOff, onClick, danger, tipText)
	local b = button(titleBar, text, UDim2.fromOffset(30, 28), onClick, { danger = danger, tip = tipText, textSize = 14 })
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, xOff, 0.5, 0)
	b.ZIndex = 12
	return b
end
titleButton("X", -10, Window.hide, true, "Close (reopen with the launcher or your toggle key)")
local minBtn = titleButton("—", -46, function() Window.setMinimized(not Window.minimized) end, false, "Minimize / restore")

titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		local sx, sy = input.Position.X, input.Position.Y
		local ox, oy = Window.ox, Window.oy
		Anim.tween(mainStroke, { Thickness = 3 }, 0.1)
		Drag.start(titleBar, function(pos)
			local vp = camera.ViewportSize
			Window.ox = math.clamp(ox + (pos.X - sx), -vp.X / 2 + 60, vp.X / 2 - 60)
			Window.oy = math.clamp(oy + (pos.Y - sy), -vp.Y / 2 + 30, vp.Y / 2 - 30)
			main.Position = UDim2.new(0.5, Window.ox, 0.5, Window.oy)
		end, function() Anim.tween(mainStroke, { Thickness = 2 }, 0.15) end)
	end
end)

--====================================================================================
-- Background effects objects (fixed pools, no per-frame allocation)
--====================================================================================
local rng = Random.new(1337)
local bubblePool, particlePool, chemPool, dripPool = {}, {}, {}, {}
for i = 1, CONFIG.Limits.MaxBubbles do
	local s = rng:NextInteger(8, 26)
	local b = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(s, s), BackgroundTransparency = 0.85, Visible = false, ZIndex = 1 }, bgLayer)
	pill(b)
	Theme.bind(b, "BackgroundColor3", "Accent2")
	local st = new("UIStroke", { Thickness = 1, Transparency = 0.5 }, b)
	Theme.bind(st, "Color", "Accent2")
	bubblePool[i] = { f = b, s = st, x = rng:NextNumber(0.03, 0.97), v = rng:NextNumber(0.02, 0.06), f2 = rng:NextNumber(0.4, 1.2), amp = rng:NextNumber(0.01, 0.035), ph = rng:NextNumber() }
end
for i = 1, CONFIG.Limits.MaxParticles do
	local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(3, 3), Visible = false, ZIndex = 1 }, bgLayer)
	Theme.bind(f, "BackgroundColor3", "Accent")
	particlePool[i] = { f = f, x = rng:NextNumber(), y = rng:NextNumber(), vx = rng:NextNumber(-0.01, 0.01), vy = rng:NextNumber(-0.02, -0.005), ph = rng:NextNumber() * 6.28 }
end
local SYMBOLS = { "Cu", "U", "Pu", "Hg", "As", "Rn", "Pb", "Cl₂", "H₂O", "Sr" }
for i = 1, CONFIG.Limits.MaxChem do
	local l = new("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(40, 20), Text = SYMBOLS[(i - 1) % #SYMBOLS + 1],
		Font = Enum.Font.Code, TextSize = 14, Visible = false, ZIndex = 1 }, bgLayer)
	Theme.bind(l, "TextColor3", "Accent")
	chemPool[i] = { f = l, x = rng:NextNumber(), y = rng:NextNumber(), vx = rng:NextNumber(-0.006, 0.006), vy = rng:NextNumber(-0.012, 0.012), ph = rng:NextNumber() * 6.28 }
end
local ambiance = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 1 }, bgLayer)
Theme.bind(ambiance, "BackgroundColor3", "Accent")
local scan = new("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundTransparency = 0.9, Visible = false, ZIndex = 1 }, bgLayer)
Theme.bind(scan, "BackgroundColor3", "Accent")

local DRIPS = 14
for i = 1, DRIPS do
	local w = rng:NextInteger(7, 13)
	local d = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new((i - 0.5) / DRIPS + rng:NextNumber(-0.02, 0.02), 0, 0, 0), Size = UDim2.fromOffset(w, 10), BackgroundTransparency = 0.2 }, gooLayer)
	pill(d)
	Theme.bind(d, "BackgroundColor3", "Accent2", function(c) return c:Lerp(Theme.colors.DarkGreen, 0.15) end)
	dripPool[i] = { f = d, base = rng:NextInteger(6, 14), ph = rng:NextNumber() * 6.28, sp = rng:NextNumber(0.6, 1.4) }
end

local bottles = {}        -- potion bottle animation records (filled by Potions page)
local wobblers = {}       -- pulsing warning indicators

--====================================================================================
-- Effects render + loop
--====================================================================================
local counts = { bubbles = 0, particles = 0, chem = 0 }

function Effects.apply()
	counts.bubbles = countFor("bubbles", CONFIG.Limits.MaxBubbles)
	counts.particles = countFor("particles", CONFIG.Limits.MaxParticles)
	counts.chem = countFor("chem", CONFIG.Limits.MaxChem)
	for i, b in bubblePool do b.f.Visible = i <= counts.bubbles end
	for i, p in particlePool do p.f.Visible = i <= counts.particles end
	for i, c in chemPool do c.f.Visible = i <= counts.chem end
	ambiance.Visible = fxOn("ambiance")
	scan.Visible = fxOn("bgAnim")
	for _, e in Emblems do e.ring.Thickness = e.base end
	Effects.render(animT)
	Effects.refreshLoop()
end

function Effects.render(t)
	local sin, cos = math.sin, math.cos
	for i = 1, counts.bubbles do
		local b = bubblePool[i]
		local prog = (t * b.v + b.ph) % 1
		b.f.Position = UDim2.fromScale(b.x + sin(t * b.f2 + b.ph * 6.28) * b.amp, 1.05 - prog * 1.15)
		local tr = 0.8 + prog * 0.15
		b.f.BackgroundTransparency = tr
		b.s.Transparency = 0.35 + prog * 0.5
	end
	for i = 1, counts.particles do
		local p = particlePool[i]
		p.f.Position = UDim2.fromScale((p.x + t * p.vx) % 1, (p.y + t * p.vy) % 1)
		p.f.BackgroundTransparency = 0.5 + 0.4 * sin(t * 1.3 + p.ph)
	end
	for i = 1, counts.chem do
		local c = chemPool[i]
		c.f.Position = UDim2.fromScale((c.x + t * c.vx) % 1, (c.y + t * c.vy) % 1)
		c.f.TextTransparency = 0.8 + 0.12 * sin(t * 0.8 + c.ph)
	end
	if ambiance.Visible then
		ambiance.BackgroundTransparency = 1 - (0.05 + 0.035 * (0.5 + 0.5 * sin(t * 0.7))) * State.fxi_ambiance
	end
	if scan.Visible then
		scan.Position = UDim2.new(0, 0, ((t * 0.08) % 1), 0)
		mainGrad.Rotation = 90 + sin(t * 0.15) * 20
	else
		mainGrad.Rotation = 90
	end
	-- emblems + glow pulse
	local spinOn, glowOn = fxOn("emblem"), fxOn("glow")
	local pulse = 0.5 + 0.5 * sin(t * 2)
	for _, e in Emblems do
		if spinOn then e.spin.Rotation = (t * 18) % 360 end
		e.ring.Thickness = glowOn and (e.base * (1 + 0.8 * pulse * State.fxi_glow)) or e.base
	end
	if glowOn then
		mainStroke.Transparency = 0.55 - 0.35 * pulse * math.min(State.fxi_glow, 1.5) * State.glowIntensity
	else
		mainStroke.Transparency = 1 - 0.6 * State.borderIntensity
	end
	indGlow.Transparency = glowOn and (0.7 - 0.5 * pulse) or 0.6
	statusDot.BackgroundTransparency = glowOn and (0.55 * (1 - pulse)) or 0
	for _, w in wobblers do w.TextTransparency = glowOn and (0.45 * (1 - pulse)) or 0 end
	-- wings bob
	for _, w in Wings do w.Position = UDim2.fromOffset(0, spinOn and math.floor(sin(t * 2.2) * 3) or 0) end
	-- goo drips
	local gooOn = fxOn("goo")
	for _, d in dripPool do
		local len = d.base
		if gooOn then len = d.base + 5 + sin(t * d.sp + d.ph) * 5 end
		d.f.Size = UDim2.fromOffset(d.f.Size.X.Offset, math.floor(len))
	end
	-- potion bottles (only while the Potions page is open)
	if Nav.current == "Potions" and Window.open then
		local live = State.fxMaster
		for _, b in bottles do
			b.wave.Position = UDim2.new(0, live and (-38 + sin(t * 1.6 + b.ph) * 22) or -38, b.waveY, 0)
			for i, bub in b.bubs do
				local prog = live and ((t * 0.35 + bub.ph) % 1) or bub.ph
				bub.f.Position = UDim2.new(bub.x, 0, 1 - prog * b.fill, 0)
				bub.f.BackgroundTransparency = 0.3 + prog * 0.6
			end
			local sparkleOn = fxOn("sparkle")
			for _, sp in b.sparks do
				sp.f.Visible = sparkleOn
				if sparkleOn then
					local v = 0.5 + 0.5 * sin(t * 3 * sp.sp + sp.ph)
					sp.f.BackgroundTransparency = 1 - v * math.min(State.fxi_sparkle, 1)
					sp.f.Rotation = 45
					sp.f.Size = UDim2.fromOffset(3 + 5 * v, 3 + 5 * v)
				end
			end
		end
	end
end

function Effects.refreshLoop()
	local want = Window.open and not Window.minimized and State.animations and (activeFxCount() > 0 or Nav.current == "Potions")
	if want and not Effects.conn then
		Effects.conn = RunService.Heartbeat:Connect(function(dt)
			animT += dt * State.animSpeed
			Effects.render(animT)
		end)
		Cleanup:Give(Effects.conn)
	elseif not want and Effects.conn then
		Effects.conn:Disconnect()
		Effects.conn = nil
	end
end

--====================================================================================
-- PAGE: HOME
--====================================================================================
local UI = {}
local function goTo(id) return function() goPage(id) end end

local function shortcutsText()
	return ("%s  Show / hide CHEM-X\n%s  Toggle flight\n%s / %s  Fly up / down\n%s / %s  Next / previous page\nMouse or touch  Drag the title bar to move the window"):format(
		Keys.ToggleUI.Name, Keys.FlightToggle.Name, Keys.FlightUp.Name, Keys.FlightDown.Name, Keys.NavNext.Name, Keys.NavPrev.Name)
end

do
	local pg = pageFrames.Home
	local hero = new("Frame", { Size = UDim2.new(1, 0, 0, 150) }, pg)
	panel(hero, "Panel")
	corner(hero, 1)
	stroke(hero, "Glow"):SetAttribute("Glow", true)
	local emb = makeEmblem(hero, 112)
	emb.Position = UDim2.fromOffset(18, 19)
	local ht = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(148, 14), Size = UDim2.new(1, -162, 1, -28) }, hero)
	list(ht, 4)
	label(ht, "WELCOME TO THE LABORATORY", 22, "Accent", Enum.Font.GothamBlack)
	label(ht, "Your personal radioactive movement and customization control center.", 13, "TextDim")
	local warnRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22) }, ht)
	local wl = new("TextLabel", { Size = UDim2.fromScale(1, 1), Text = "⚠  RADIATION LEVEL: NOMINAL  •  " .. AUTH_LABEL .. " ACCESS", Font = Enum.Font.Code,
		TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left }, warnRow)
	Theme.bind(wl, "TextColor3", "Warning")
	table.insert(wobblers, wl)

	local grid = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, pg)
	new("UIGridLayout", { CellSize = UDim2.new(0.5, -5, 0, 124), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, grid)

	local function dashCard(title, goTarget, extraBtn)
		local c = new("Frame", {}, grid)
		panel(c, "Panel")
		corner(c, 1)
		stroke(c, "Border")
		pad(c, 12, 10)
		local t = new("TextLabel", { Size = UDim2.new(1, 0, 0, 16), Text = title, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, c)
		Theme.bind(t, "TextColor3", "TextDim")
		local v = new("TextLabel", { Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 30), Text = "", Font = Enum.Font.GothamBlack, TextSize = 24, TextXAlignment = Enum.TextXAlignment.Left }, c)
		Theme.bind(v, "TextColor3", "Accent")
		local s = new("TextLabel", { Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 0, 16), Text = "", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, c)
		Theme.bind(s, "TextColor3", "Text")
		local btns = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, TOUCH and 36 or 28) }, c)
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, btns)
		if extraBtn then
			button(btns, extraBtn.text, UDim2.new(0.5, -3, 1, 0), extraBtn.fn, { primary = true, tip = extraBtn.tip })
			button(btns, "OPEN", UDim2.new(0.5, -3, 1, 0), goTarget, { tip = "Open the full page" })
		else
			button(btns, "OPEN", UDim2.new(1, 0, 1, 0), goTarget, { primary = true, tip = "Open the full page" })
		end
		return v, s
	end
	UI.flightVal, UI.flightSub = dashCard("FLIGHT", goTo("Movement"), { text = "TOGGLE", fn = function() setState("flight", not State.flight) end, tip = "Quick toggle flight" })
	UI.speedVal, UI.speedSub = dashCard("SPEED", goTo("Movement"), { text = "TOGGLE", fn = function() setState("speedEnabled", not State.speedEnabled) end, tip = "Quick toggle the WalkSpeed override" })
	UI.fxVal, UI.fxSub = dashCard("VISUAL EFFECTS", goTo("Effects"))
	UI.cfgVal, UI.cfgSub = dashCard("CONFIGURATION", goTo("Custom"))

	local lab = card(pg, "LABORATORY STATUS", "Live readout of the tool and your character.")
	UI.labLines = {}
	for i = 1, 5 do UI.labLines[i] = label(lab, "", 12, "Text", Enum.Font.Code) end

	local qs = card(pg, "QUICK START")
	label(qs, "1. Open MOVEMENT and switch FLIGHT on (or press the flight key).\n2. Tune speeds with the sliders, buttons or presets.\n3. Pick a potion on POTIONS to re-theme the whole interface.\n4. Fine-tune everything under CUSTOMIZATION and SETTINGS.", 12, "TextDim")

	local sc = card(pg, "SHORTCUTS")
	UI.shortcuts = label(sc, shortcutsText(), 12, "Text", Enum.Font.Code)
end

--====================================================================================
-- PAGE: MOVEMENT
--====================================================================================
do
	local pg = pageFrames.Movement

	-- Flight
	local fc = card(pg)
	local head = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) }, fc)
	local wings = makeWings(head)
	local ft = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(62, 0), Size = UDim2.new(1, -62, 1, 0) }, head)
	list(ft, 0)
	label(ft, "FLIGHT", 22, "Accent", Enum.Font.GothamBlack, { Size = UDim2.new(1, 0, 0, 26), AutomaticSize = Enum.AutomaticSize.None })
	UI.flightStatus = label(ft, "STATUS: INACTIVE", 12, "TextDim", Enum.Font.GothamBold, { Size = UDim2.new(1, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.None })
	toggleRow(fc, { key = "flight", title = "ENABLE FLIGHT", desc = "Lets your character fly freely using physics forces, then restores normal movement when turned off.", tip = "Toggle flight on or off" })
	sliderRow(fc, { key = "flightSpeed", title = "FLIGHT SPEED", desc = "Studs per second while flying.", min = M.MinFlightSpeed, max = M.MaxFlightSpeed, step = 5, fmt = function(v) return math.floor(v + 0.5) .. " st/s" end, tip = "Drag, tap, or type a value" })
	stepper(fc, "flightSpeed", M.MinFlightSpeed, M.MaxFlightSpeed, M.FlightStep, M.DefaultFlightSpeed, "flight speed")
	UI.flightControls = label(fc, "", 11, "TextDim")

	-- Speed
	local sc = card(pg, "WALKSPEED", "Overrides your Humanoid's WalkSpeed. It is re-applied after respawn and restored when switched off.")
	UI.speedStatus = label(sc, "", 12, "Accent2", Enum.Font.GothamBold)
	toggleRow(sc, { key = "speedEnabled", title = "ENABLE SPEED OVERRIDE", desc = "Applies the WalkSpeed below to your character.", tip = "Turn the speed override on or off" })
	sliderRow(sc, { key = "walkSpeed", title = "WALKSPEED", min = 0, max = M.MaxWalkSpeed, step = 1, tip = "Drag, tap, or type a value" })
	stepper(sc, "walkSpeed", 0, M.MaxWalkSpeed, M.WalkStep, M.DefaultWalkSpeed, "WalkSpeed")

	-- Presets
	local pc = card(pg, "MOVEMENT PRESETS", "One tap to set a ready-made WalkSpeed.")
	local pr = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TOUCH and 42 or 34) }, pc)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, pr)
	UI.presetBtns = {}
	UI.presetDesc = label(pc, "Select a preset to see what it does.", 12, "TextDim")
	for _, p in CONFIG.Presets do
		UI.presetBtns[p.Name] = button(pr, p.Name, UDim2.new(1 / #CONFIG.Presets, -6, 1, 0), function()
			setState("walkSpeed", p.Speed)
			setState("speedEnabled", p.Name ~= "DEFAULT")
			UI.presetDesc.Text = p.Name .. " (" .. p.Speed .. "): " .. p.Desc
			notify("success", "PRESET: " .. p.Name, "YOUR MOVEMENT SETTINGS HAVE BEEN UPDATED")
		end, { tip = p.Desc })
	end
end

--====================================================================================
-- PAGE: VISUAL EFFECTS
--====================================================================================
local FX_DEFS = {
	{ id = "bubbles",   title = "FLOATING TOXIC BUBBLES",     desc = "Translucent chemical bubbles drifting up behind the interface.", intensity = true },
	{ id = "particles", title = "GREEN PARTICLE EFFECTS",     desc = "Tiny radioactive motes floating across the window.", intensity = true },
	{ id = "glow",      title = "RADIOACTIVE GLOW",           desc = "Pulsing glow on the window border and emblems.", intensity = true },
	{ id = "bgAnim",    title = "ANIMATED LAB BACKGROUND",    desc = "A slowly shifting gradient and a faint scanning line." },
	{ id = "chem",      title = "FLOATING CHEMICAL PARTICLES", desc = "Element symbols that drift through the background.", intensity = true },
	{ id = "sparkle",   title = "POTION SPARKLE EFFECTS",     desc = "Twinkling sparkles around the potion bottles.", intensity = true },
	{ id = "ambiance",  title = "SUBTLE SCREEN AMBIANCE",     desc = "A soft green atmospheric tint that breathes slowly.", intensity = true },
	{ id = "goo",       title = "GOO DECORATION ANIMATIONS",  desc = "Slime dripping from the title bar. When off, the goo stays still." },
	{ id = "emblem",    title = "ANIMATED RADIOACTIVE EMBLEM", desc = "Slowly rotating emblem and floating flight wings." },
	{ id = "uiGlow",    title = "UI GLOW EFFECTS",            desc = "Glowing outlines on hovered buttons and active controls.", glowSlider = true },
}
do
	local pg = pageFrames.Effects
	local mc = card(pg, "MASTER EFFECTS", "When off, every decorative effect stops and the animation loop shuts down completely.")
	toggleRow(mc, { key = "fxMaster", title = "MASTER EFFECTS", desc = "Turns all decorative effects on or off at once.", indicator = true,
		tip = "Master switch for every decoration", onChanged = function(v) notify(v and "success" or "info", v and "VISUAL EFFECTS ENABLED" or "VISUAL EFFECTS DISABLED", v and "Decorations are animating again." or "Decorative animations have been stopped.") end })
	UI.fxRows = {}
	for _, def in FX_DEFS do
		local c = card(pg)
		local tr = toggleRow(c, { key = "fx_" .. def.id, title = def.title, desc = def.desc, indicator = true, tip = def.desc })
		local sl
		if def.intensity then
			sl = sliderRow(c, { key = "fxi_" .. def.id, title = "INTENSITY", min = 0.1, max = 1.5, step = 0.05, fmt = function(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end, tip = "How strong this effect is" })
		elseif def.glowSlider then
			sl = sliderRow(c, { key = "glowIntensity", title = "GLOW INTENSITY", min = 0, max = 1, step = 0.05, fmt = function(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end })
		end
		UI.fxRows[def.id] = { toggle = tr, slider = sl }
	end
end

--====================================================================================
-- PAGE: POTIONS
--====================================================================================
local potionCards = {}
local function applyPotion(p)
	Theme.reset()
	Theme.setMany(p.Colors)
	for fx, v in p.Fx or {} do setState("fxi_" .. fx, v) end
	setState("potion", p.Id)
	setState("profile", p.Name)
	notify("success", "POTION EQUIPPED", p.Name .. " theme applied.")
end

local function previewPotion(rec)
	if not State.animations then return end
	task.spawn(function()
		for _, r in { -8, 8, -5, 5, 0 } do
			local tw = Anim.tween(rec.art, { Rotation = r }, 0.08)
			if tw then tw.Completed:Wait() end
		end
	end)
	local flash = rec.liquid.BackgroundColor3
	Anim.tween(rec.liquid, { BackgroundColor3 = flash:Lerp(Color3.new(1, 1, 1), 0.45) }, 0.15)
	task.delay(0.25, function() if rec.liquid.Parent then Anim.tween(rec.liquid, { BackgroundColor3 = flash }, 0.3) end end)
end

do
	local pg = pageFrames.Potions
	local info = card(pg, "POTION COLLECTION", "Cosmetic UI themes. Equipping a potion recolors the whole interface and tunes effect intensities. Nothing here affects gameplay.")
	UI.potionInfo = label(info, "Equipped: none (custom theme).", 12, "Accent2", Enum.Font.GothamBold)

	local grid = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, pg)
	new("UIGridLayout", { CellSize = UDim2.new(0.5, -5, 0, 292), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, grid)

	for _, p in CONFIG.Potions do
		local liquidCol = Color3.fromHex(p.Liquid)
		local rarCol = Color3.fromHex(CONFIG.Rarity[p.Rarity])
		local c = new("Frame", {}, grid)
		panel(c, "Panel")
		corner(c, 1)
		local cs = stroke(c, "Border")
		pad(c, 10, 10)

		local art = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(84, 126) }, c)
		local glassCol = Color3.new(1, 1, 1)
		local cork = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(20, 10), BackgroundColor3 = Color3.fromRGB(120, 86, 52) }, art)
		corner(cork, 0.3)
		local neck = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(24, 30), BackgroundColor3 = glassCol, BackgroundTransparency = 0.88 }, art)
		corner(neck, 0.4)
		new("UIStroke", { Color = liquidCol, Thickness = 1.5, Transparency = 0.2 }, neck)
		local bodyF = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 34), Size = UDim2.fromOffset(80, 90), BackgroundColor3 = Color3.fromRGB(8, 12, 9), ClipsDescendants = true }, art)
		new("UICorner", { CornerRadius = UDim.new(0, 28) }, bodyF)
		new("UIStroke", { Color = liquidCol, Thickness = 2, Transparency = 0.1 }, bodyF)
		local fillFrac = 0.66
		local liquid = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, fillFrac), BackgroundColor3 = liquidCol }, bodyF)
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 0) }) }, liquid)
		local waveY = 1 - fillFrac
		local wave = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -38, waveY, 0), Size = UDim2.fromOffset(156, 12), BackgroundColor3 = liquidCol:Lerp(Color3.new(1, 1, 1), 0.28) }, bodyF)
		new("UICorner", { CornerRadius = UDim.new(0, 6) }, wave)
		local bubs = {}
		for i = 1, 4 do
			local sz = rng:NextInteger(4, 9)
			local bf = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(sz, sz), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.5 }, bodyF)
			pill(bf)
			bubs[i] = { f = bf, x = 0.2 + 0.2 * i - rng:NextNumber(0, 0.1), ph = rng:NextNumber() }
		end
		new("Frame", { Position = UDim2.fromOffset(9, 14), Size = UDim2.fromOffset(5, 46), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.82 }, bodyF).ZIndex = 3
		local sparks = {}
		for i = 1, 3 do
			local sf = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(i == 1 and -6 or (i == 2 and 92 or 84), i == 1 and 52 or (i == 2 and 30 or 96)),
				Size = UDim2.fromOffset(5, 5), Rotation = 45, BackgroundColor3 = liquidCol:Lerp(Color3.new(1, 1, 1), 0.5) }, art)
			sparks[i] = { f = sf, ph = rng:NextNumber() * 6.28, sp = rng:NextNumber(0.7, 1.4) }
		end
		table.insert(bottles, { wave = wave, waveY = waveY, fill = fillFrac, bubs = bubs, sparks = sparks, ph = rng:NextNumber() * 6.28 })

		local nameL = new("TextLabel", { Position = UDim2.fromOffset(0, 132), Size = UDim2.new(1, 0, 0, 18), Text = p.Name, Font = Enum.Font.GothamBlack, TextSize = 13 }, c)
		Theme.bind(nameL, "TextColor3", "Text")
		new("TextLabel", { Position = UDim2.fromOffset(0, 150), Size = UDim2.new(1, 0, 0, 14), Text = "● " .. string.upper(p.Rarity), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = rarCol }, c)
		local d = new("TextLabel", { Position = UDim2.fromOffset(0, 168), Size = UDim2.new(1, 0, 0, 44), Text = p.Desc, TextSize = 11, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top }, c)
		Theme.bind(d, "TextColor3", "TextDim")
		local btns = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, TOUCH and 38 or 30) }, c)
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, btns)
		local rec = { art = art, liquid = liquid }
		local eq = button(btns, "EQUIP", UDim2.new(0.6, -3, 1, 0), function() applyPotion(p) end, { primary = true, tip = "Apply this potion's theme to CHEM-X" })
		button(btns, "PREVIEW", UDim2.new(0.4, -3, 1, 0), function() previewPotion(rec) end, { tip = "Play a short bottle animation" })
		potionCards[p.Id] = { stroke = cs, equip = eq, potion = p }
	end
end

local function refreshPotionSelection()
	for id, rec in potionCards do
		local sel = State.potion == id
		setGlow(rec.stroke, sel)
		setBtn(rec.equip, sel and "EQUIPPED" or "EQUIP")
		rec.equip:SetAttribute("Disabled", sel)
	end
	if UI.potionInfo then
		local name = "none (custom theme)"
		for _, p in CONFIG.Potions do if p.Id == State.potion then name = p.Name end end
		UI.potionInfo.Text = "Equipped: " .. name
	end
end
onState("potion", refreshPotionSelection)
refreshPotionSelection()

--====================================================================================
-- PAGE: CUSTOMIZATION
--====================================================================================
local hexBoxes = {}
local function colorToHex(c) return "#" .. c:ToHex():upper() end
local function pct(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end

do
	local pg = pageFrames.Custom
	local tc = card(pg, "THEME CUSTOMIZATION", "Type a hex color (like #39FF14) and press Enter. The whole interface updates live.")
	for _, def in CONFIG.EditableColors do
		local r = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TOUCH and 38 or 30) }, tc)
		local sw = new("Frame", { Size = UDim2.fromOffset(26, 26), Position = UDim2.new(0, 0, 0.5, -13) }, r)
		corner(sw, 0.6)
		stroke(sw, "Border")
		label(r, def.Label, 13, "Text", Enum.Font.GothamBold, { Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -140, 1, 0), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextYAlignment = Enum.TextYAlignment.Center })
		local box = new("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(96, 26), Font = Enum.Font.Code, TextSize = 13,
			ClearTextOnFocus = false, Text = "", BackgroundTransparency = 0 }, r)
		Theme.bind(box, "BackgroundColor3", "Background")
		Theme.bind(box, "TextColor3", "Accent")
		corner(box, 0.6)
		stroke(box, "Border")
		local function sync() sw.BackgroundColor3 = Theme.colors[def.Key] box.Text = colorToHex(Theme.colors[def.Key]) end
		sync()
		Theme.onRefresh(sync)
		hexBoxes[def.Key] = box
		box.FocusLost:Connect(function()
			local hex = box.Text:match("^%s*#?(%x%x%x%x%x%x)%s*$")
			if hex then
				Theme.setMany({ [def.Key] = "#" .. hex })
				setState("potion", "")
				setState("profile", "Custom")
			else
				notify("warning", "INVALID COLOR", "Use six hex digits, like #39FF14.")
				sync()
			end
		end)
	end
	label(tc, "COLOR PRESETS", 12, "Accent2", Enum.Font.GothamBlack)
	local pr = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TOUCH and 42 or 34) }, tc)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, pr)
	for _, p in CONFIG.ColorPresets do
		button(pr, p.Name, UDim2.new(1 / #CONFIG.ColorPresets, -6, 1, 0), function()
			Theme.reset()
			local hexes = {}
			for k, v in p.Colors do hexes[k] = v end
			Theme.setMany(hexes)
			setState("potion", "")
			setState("profile", p.Name)
			notify("success", "THEME APPLIED", p.Name .. " color preset.")
		end, { tip = "Apply the " .. p.Name .. " colors" })
	end
	button(tc, "RESET COLORS", UDim2.new(1, 0, 0, TOUCH and 40 or 32), function()
		Theme.reset()
		setState("potion", "")
		setState("profile", "Default")
		notify("info", "COLORS RESET", "Original CHEM-X colors restored.")
	end, { icon = "↺", danger = true, tip = "Restore the colors from CONFIG" })

	local ic = card(pg, "INTERFACE CUSTOMIZATION", "Everything here changes the interface instantly.")
	sliderRow(ic, { key = "uiScale", title = "UI SCALE", min = 0.6, max = 1.4, step = 0.05, fmt = pct })
	sliderRow(ic, { key = "windowTransp", title = "WINDOW TRANSPARENCY", min = 0, max = 0.6, step = 0.02, fmt = pct })
	sliderRow(ic, { key = "panelTransp", title = "PANEL TRANSPARENCY", min = 0, max = 0.8, step = 0.02, fmt = pct })
	sliderRow(ic, { key = "cornerRadius", title = "CORNER RADIUS", min = 0, max = 24, step = 1, fmt = function(v) return math.floor(v) .. " px" end })
	sliderRow(ic, { key = "borderIntensity", title = "BORDER INTENSITY", min = 0, max = 1, step = 0.05, fmt = pct })
	sliderRow(ic, { key = "glowIntensity", title = "GLOW INTENSITY", min = 0, max = 1, step = 0.05, fmt = pct })
	sliderRow(ic, { key = "sidebarWidth", title = "SIDEBAR WIDTH", desc = "Applies when the sidebar is expanded.", min = 120, max = 240, step = 4, fmt = function(v) return math.floor(v) .. " px" end })

	local ac = card(pg, "ANIMATION CUSTOMIZATION")
	toggleRow(ac, { key = "animations", title = "ENABLE ANIMATIONS", desc = "Turn off to make every tween and effect instant and static.", tip = "Global animation switch" })
	sliderRow(ac, { key = "animSpeed", title = "ANIMATION SPEED", min = 0.25, max = 3, step = 0.05, fmt = function(v) return string.format("%.2fx", v) end })
	sliderRow(ac, { key = "particleQty", title = "PARTICLE QUANTITY", min = 0.1, max = 2, step = 0.05, fmt = pct })
	sliderRow(ac, { key = "glowIntensity", title = "GLOW INTENSITY", min = 0, max = 1, step = 0.05, fmt = pct })
	toggleRow(ac, { key = "pageTransitions", title = "PAGE TRANSITIONS", desc = "Slide pages in when navigating." })
	toggleRow(ac, { key = "bgEffects", title = "BACKGROUND EFFECTS", desc = "Bubbles, particles, chemical symbols, gradient and ambiance." })
end

--====================================================================================
-- Persistence (session only) + defaults
--====================================================================================
local PROFILE_ATTR = "ChemX_Profile"
local function saveProfile()
	local data = { v = {}, colors = {}, keys = {} }
	for k, def in Defaults do
		if k ~= "flight" then data.v[k] = State[k] end
	end
	for k, c in Theme.colors do data.colors[k] = colorToHex(c) end
	for k, kc in Keys do data.keys[k] = kc.Name end
	player:SetAttribute(PROFILE_ATTR, HttpService:JSONEncode(data))
end
local function loadProfile()
	local raw = player:GetAttribute(PROFILE_ATTR)
	if type(raw) ~= "string" then return false end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or type(data) ~= "table" then return false end
	if type(data.colors) == "table" then Theme.setMany(data.colors) end
	if type(data.keys) == "table" then
		for k, name in data.keys do
			local kc = Enum.KeyCode[name]
			if Keys[k] and kc then Keys[k] = kc end
		end
		for _, fn in keysChanged do fn() end
	end
	if type(data.v) == "table" then
		for k, v in data.v do
			if Defaults[k] ~= nil and type(v) == type(Defaults[k]) then setState(k, v) end
		end
	end
	return true
end
local function restoreDefaults()
	Theme.reset()
	for k, v in Defaults do setState(k, v) end
	for k, v in CONFIG.Keys do Keys[k] = v end
	for _, fn in keysChanged do fn() end
	Window.resetPosition()
end

--====================================================================================
-- PAGE: SETTINGS
--====================================================================================
local Binding = { pending = nil }
local ACTIONS = {
	{ "ToggleUI", "Show / hide interface" }, { "FlightToggle", "Toggle flight" }, { "FlightUp", "Fly up" },
	{ "FlightDown", "Fly down" }, { "NavNext", "Next page" }, { "NavPrev", "Previous page" },
}
local unload

do
	local pg = pageFrames.Settings
	local gc = card(pg, "GENERAL")
	local g1 = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TOUCH and 42 or 34) }, gc)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, g1)
	button(g1, "CLOSE", UDim2.new(1 / 3, -6, 1, 0), Window.hide, { tip = "Hide the interface. Use the launcher button or your toggle key to bring it back." })
	button(g1, "MINIMIZE", UDim2.new(1 / 3, -6, 1, 0), function() Window.setMinimized(not Window.minimized) end, { tip = "Collapse the window to its title bar" })
	button(g1, "RESET WINDOW", UDim2.new(1 / 3, -6, 1, 0), function() Window.resetPosition() notify("info", "WINDOW RESET", "Position restored and window expanded.") end, { tip = "Recenter the window" })
	confirmButton(gc, "RESTORE DEFAULT SETTINGS", UDim2.new(1, 0, 0, TOUCH and 40 or 32), function()
		restoreDefaults()
		notify("success", "DEFAULTS RESTORED", "All settings, colors and keybinds are back to their CONFIG values.")
	end, { danger = true, tip = "Resets every setting. Click twice to confirm." })
	confirmButton(gc, "UNLOAD CHEM-X", UDim2.new(1, 0, 0, TOUCH and 40 or 32), function() unload() end,
		{ danger = true, tip = "Stops flight, restores WalkSpeed and removes the interface. Click twice to confirm." })

	local cc = card(pg, "CONTROLS", "Click a key button, then press the new key. Esc cancels.")
	toggleRow(cc, { key = "showShortcuts", title = "SHOW KEYBOARD SHORTCUTS", desc = "Show the shortcut list on the Home page.", onChanged = function(v) UI.shortcutsCard.Visible = v end })
	for _, a in ACTIONS do
		local r = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TOUCH and 40 or 32) }, cc)
		label(r, a[2], 13, "Text", Enum.Font.GothamBold, { Size = UDim2.new(1, -150, 1, 0), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextYAlignment = Enum.TextYAlignment.Center })
		local kb
		kb = button(r, Keys[a[1]].Name, UDim2.fromOffset(140, TOUCH and 36 or 28), function()
			Binding.pending = { action = a[1], btn = kb }
			setBtn(kb, "PRESS A KEY...")
		end, { tip = "Rebind this action" })
		kb.AnchorPoint = Vector2.new(1, 0.5)
		kb.Position = UDim2.new(1, 0, 0.5, 0)
		table.insert(keysChanged, function() setBtn(kb, Keys[a[1]].Name) end)
	end
	button(cc, "RESET KEYBINDS", UDim2.new(1, 0, 0, TOUCH and 40 or 32), function()
		for k, v in CONFIG.Keys do Keys[k] = v end
		for _, fn in keysChanged do fn() end
		notify("info", "KEYBINDS RESET", "Default controls restored.")
	end, { icon = "↺", tip = "Restore default keys" })

	local pc = card(pg, "PERFORMANCE", "Use these on slower devices.")
	toggleRow(pc, { key = "lowEffects", title = "LOW EFFECTS MODE", desc = "Fewer objects and no ambiance, sparkles or animated background." })
	toggleRow(pc, { key = "reduceParticles", title = "REDUCE PARTICLE COUNT", desc = "Halves the number of floating particles and bubbles." })
	toggleRow(pc, { key = "disableBg", title = "DISABLE BACKGROUND ANIMATIONS", desc = "Removes bubbles, particles, symbols, ambiance and the animated gradient." })
	toggleRow(pc, { key = "disableUnneeded", title = "DISABLE UNNECESSARY EFFECTS", desc = "Turns off ambiance, sparkles, chemical symbols and goo animation." })
	sliderRow(pc, { key = "particleQty", title = "PARTICLE QUANTITY", min = 0.1, max = 2, step = 0.05, fmt = pct })

	local sc = card(pg, "CONFIGURATION", "Preferences are stored for this play session only (clients cannot use DataStores).")
	local sr = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TOUCH and 42 or 34) }, sc)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, sr)
	button(sr, "SAVE", UDim2.new(1 / 3, -6, 1, 0), function() saveProfile() setState("profile", "Saved") notify("success", "THEME SAVED SUCCESSFULLY", "Preferences saved for this session.") end, { primary = true, icon = "💾", tip = "Save the current preferences" })
	button(sr, "LOAD", UDim2.new(1 / 3, -6, 1, 0), function()
		if loadProfile() then notify("success", "PREFERENCES LOADED", "Your saved profile was applied.") else notify("warning", "NOTHING SAVED", "Save your preferences first.") end
	end, { tip = "Load the saved preferences" })
	confirmButton(sr, "RESET", UDim2.new(1 / 3, -6, 1, 0), function()
		player:SetAttribute(PROFILE_ATTR, nil)
		restoreDefaults()
		notify("info", "PREFERENCES RESET", "Saved profile cleared and defaults restored.")
	end, { danger = true, tip = "Clears the saved profile and restores defaults. Click twice to confirm." })
end
UI.shortcutsCard = UI.shortcuts.Parent
table.insert(keysChanged, function() UI.shortcuts.Text = shortcutsText() UI.flightControls.Text = "Controls: move with your normal movement keys / thumbstick. " .. Keys.FlightUp.Name .. " = up, " .. Keys.FlightDown.Name .. " = down, " .. Keys.FlightToggle.Name .. " = toggle flight. On mobile use the on-screen ▲ ▼ buttons." end)
for _, fn in keysChanged do fn() end

--====================================================================================
-- PAGE: ABOUT
--====================================================================================
do
	local pg = pageFrames.About
	local ac = card(pg)
	local h = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 70) }, ac)
	local emb = makeEmblem(h, 64)
	local ht = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(78, 0), Size = UDim2.new(1, -78, 1, 0) }, h)
	list(ht, 2)
	label(ht, "CHEM-X", 26, "Accent", Enum.Font.GothamBlack, { Size = UDim2.new(1, 0, 0, 30), AutomaticSize = Enum.AutomaticSize.None })
	label(ht, "Version: " .. CONFIG.Version .. "   •   Developer: " .. CONFIG.Developer, 12, "Accent2", Enum.Font.GothamBold)
	label(ht, "A radioactive-inspired movement and customization interface.", 12, "TextDim")
	local f = card(pg, "FEATURE OVERVIEW")
	label(f, "• Flight with smooth physics-based control, configurable speed, mobile buttons\n• WalkSpeed override with presets, re-applied after respawn\n• Ten toggleable visual effects with intensity control and a master switch\n• Five cosmetic potion themes\n• Full color, size, transparency and animation customization\n• Rebindable controls, performance modes, session profiles", 12, "Text")
	local g = card(pg, "CONTROL GUIDE")
	UI.aboutControls = label(g, shortcutsText(), 12, "Text", Enum.Font.Code)
	table.insert(keysChanged, function() UI.aboutControls.Text = shortcutsText() end)
	UI.aboutControls.Text = shortcutsText()
	local cm = card(pg, "COMPATIBILITY")
	label(cm, "Runs as a LocalScript on the Roblox client using documented APIs only (TweenService, UIStroke, UIGradient, UIGridLayout, LinearVelocity, UserInputService). It is active in Roblox Studio and for UserIds listed in CONFIG.AuthorizedUserIds. No executor-specific functions are used. Preferences last for the current session.", 12, "TextDim")
	local cr = card(pg, "CREDITS")
	label(cr, "Interface and systems: " .. CONFIG.Developer .. "\nBuilt with Roblox's built-in UI and physics APIs.", 12, "TextDim")
end

--====================================================================================
-- UIState refresh (dashboard, status bar, indicators)
--====================================================================================
function UIState.refresh()
	if not UI.flightVal then return end
	local _, hum = getParts()
	local liveSpeed = hum and math.floor(hum.WalkSpeed + 0.5) or "--"
	UI.flightVal.Text = State.flight and "ON" or "OFF"
	UI.flightSub.Text = "Speed: " .. State.flightSpeed .. " st/s"
	UI.speedVal.Text = tostring(liveSpeed)
	UI.speedSub.Text = State.speedEnabled and ("Override ON → " .. State.walkSpeed) or "Override OFF (default)"
	local n = 0
	for _, id in FX_IDS do if fxOn(id) then n += 1 end end
	UI.fxVal.Text = n .. " / " .. #FX_IDS
	UI.fxSub.Text = State.fxMaster and "enabled effects" or "master effects OFF"
	local pname = "Custom"
	for _, p in CONFIG.Potions do if p.Id == State.potion then pname = p.Name end end
	UI.cfgVal.Text = State.potion ~= "" and pname or "Standard"
	UI.cfgSub.Text = "Profile: " .. State.profile
	UI.flightStatus.Text = State.flight and (Flight.active and "STATUS: ACTIVE" or "STATUS: WAITING FOR CHARACTER") or "STATUS: INACTIVE"
	UI.flightStatus.TextColor3 = State.flight and Theme.colors.Accent or Theme.colors.TextDim
	UI.speedStatus.Text = ("CURRENT WALKSPEED: %s   |   OVERRIDE: %s"):format(tostring(liveSpeed), State.speedEnabled and "ON" or "OFF")
	local L = UI.labLines
	L[1].Text = "RUNTIME    : CLIENT / OK"
	L[2].Text = "ACCESS     : " .. AUTH_LABEL
	L[3].Text = "CHARACTER  : " .. (hum and "READY" or "NOT SPAWNED")
	L[4].Text = "PERFORMANCE: " .. ((State.lowEffects or State.reduceParticles or State.disableBg or State.disableUnneeded) and "REDUCED" or "FULL")
	L[5].Text = "ANIMATIONS : " .. (State.animations and "ON" or "OFF")
	statusText.Text = ("FLIGHT %s  |  SPEED %s  |  FX %d/%d  |  THEME %s"):format(State.flight and "ON" or "OFF", tostring(liveSpeed), n, #FX_IDS, State.potion ~= "" and pname or "STANDARD")
	for name, b in UI.presetBtns or {} do
		local match = false
		for _, p in CONFIG.Presets do
			if p.Name == name then match = (p.Name == "DEFAULT" and not State.speedEnabled) or (State.speedEnabled and State.walkSpeed == p.Speed) end
		end
		b:SetAttribute("Selected", match)
		setBtn(b, match and ("✔ " .. name) or name)
	end
	if UI.fxRows then
		for id, r in UI.fxRows do
			local off = not fxOn(id)
			r.toggle:SetAttribute("Disabled", not State.fxMaster)
			if r.slider then r.slider:SetAttribute("Disabled", off) end
		end
	end
end
Theme.onRefresh(function() if UI.flightVal then UIState.refresh() end end)

--====================================================================================
-- Wire state -> interface
--====================================================================================
onState("windowTransp", function(v) main.BackgroundTransparency = v end)
for _, k in { "panelTransp", "cornerRadius", "borderIntensity", "glowIntensity", "fx_uiGlow", "fxMaster" } do onState(k, restyle) end
for _, k in { "uiScale", "sidebarWidth", "sidebarCollapsed" } do onState(k, function() Layout.apply() end) end
onState("sidebarCollapsed", function() end)
onState("animations", function(v)
	Effects.apply()
	if not v then notify("info", "ANIMATIONS DISABLED", "Interface is now static.") end
end)
onAnyState(function(key)
	if key == "flight" or key == "walkSpeed" or key == "speedEnabled" then UIState.refresh() return end
	Effects.apply()
	UIState.refresh()
end)
Cleanup:Give(camera:GetPropertyChangedSignal("ViewportSize"):Connect(function() Layout.apply() end))

--====================================================================================
-- Input
--====================================================================================
Cleanup:Give(UIS.InputBegan:Connect(function(input, gp)
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	local k = input.KeyCode
	if Binding.pending then
		local p = Binding.pending
		Binding.pending = nil
		if k == Enum.KeyCode.Escape then
			setBtn(p.btn, Keys[p.action].Name)
			return
		end
		for action, existing in Keys do
			if existing == k and action ~= p.action then
				notify("warning", "KEY IN USE", k.Name .. " is already bound to another action.")
				setBtn(p.btn, Keys[p.action].Name)
				return
			end
		end
		Keys[p.action] = k
		for _, fn in keysChanged do fn() end
		notify("success", "KEY BOUND", k.Name .. " assigned.")
		return
	end
	if gp then return end
	if k == Keys.ToggleUI then
		Window.toggle()
	elseif k == Keys.FlightToggle then
		setState("flight", not State.flight)
	elseif Window.open and k == Keys.NavNext then
		goPage(PAGES[Nav.index % #PAGES + 1].Id)
	elseif Window.open and k == Keys.NavPrev then
		goPage(PAGES[(Nav.index - 2) % #PAGES + 1].Id)
	end
end))

--====================================================================================
-- Unload (central cleanup)
--====================================================================================
function unload()
	Flight.stop()
	setState("speedEnabled", false)
	charMaid:Clean()
	Flight.maid:Clean()
	Cleanup:Clean()
	print("[CHEM-X] Unloaded.")
end
Cleanup:Give(function()
	if Speed.hum and Speed.hum.Parent and Speed.modified then Speed.hum.WalkSpeed = Speed.base end
end)

--====================================================================================
-- Start
--====================================================================================
Theme.refresh()
Layout.apply()
goPage("Home")
Effects.apply()
UIState.refresh()
Window.show()
task.defer(function()
	if player.Character then task.spawn(onCharacter, player.Character) end
	notify("success", "CHEM-X ONLINE", "Welcome to the laboratory, v" .. CONFIG.Version .. ". Press " .. Keys.ToggleUI.Name .. " to hide or show.", 4)
end)
