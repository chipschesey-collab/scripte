--[[ Cleus | universal | luau | black/purple ]]
local Players, RunService, UIS = game:GetService("Players"), game:GetService("RunService"), game:GetService("UserInputService")
local TS, WS, HttpService = game:GetService("TweenService"), game:GetService("Workspace"), game:GetService("HttpService")
local LP, Cam = Players.LocalPlayer, WS.CurrentCamera
if getgenv().CleusUnload then pcall(getgenv().CleusUnload) end

local C = {
	BG = Color3.fromRGB(8,8,11), PANEL = Color3.fromRGB(13,13,18), SURF = Color3.fromRGB(20,20,27),
	LINE = Color3.fromRGB(34,34,44), ACC = Color3.fromRGB(139,92,246), ACC2 = Color3.fromRGB(168,85,247),
	TXT = Color3.fromRGB(238,238,245), SUB = Color3.fromRGB(130,130,148)
}

local S = {
	esp = false, box = true, name = true, health = true, dist = false, tracer = false, skel = false,
	objEsp = false, teamCheck = true, espRange = 1500, espColor = Color3.fromRGB(139,92,246),
	aim = false, aimKey = Enum.KeyCode.Q, aimFov = 120, aimRange = 900, aimPred = 0.16, aimSmooth = 0.35,
	snap = false, silent = false, trigger = false, triggerRange = 60, wallPen = true, aimTeam = true,
	fly = false, flySpeed = 60, swim = false, noclip = false, infJump = false, spin = false, spinSpeed = 120,
	cfs = 16, speed = 16, hitSound = false, hitMarker = false, antiFling = false, walkFling = false,
	keyAim = true, keyFly = true, open = true
}

-- utils
local function conn(sig, fn) local c = sig:Connect(fn) table.insert(S._conns, c) return c end
S._conns = {}
local function new(class, props, parent)
	local o = Instance.new(class)
	for k,v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function tween(o, t, props, style)
	local tw = TS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	tw:Play(); return tw
end
local function round(n) return math.floor(n + 0.5) end
local function worldToScreen(p)
	local sp, on = Cam:WorldToViewportPoint(p)
	return Vector2.new(sp.X, sp.Y), on and sp.Z > 0
end
local function dist3(a, b) return (a - b).Magnitude end

-- drawing pool
local D = { pool = {}, active = {} }
function D.get(kind)
	local o = table.remove(D.pool)
	if o then return o end
	return Drawing.new(kind)
end
function D.release(o)
	o.Visible = false
	table.insert(D.pool, o)
end
function D.clear()
	for _, o in pairs(D.active) do D.release(o) end
	D.active = {}
end
function D.add(kind, props)
	local o = D.get(kind)
	for k, v in pairs(props) do o[k] = v end
	o.Visible = true
	table.insert(D.active, o)
	return o
end

-- character helpers
local function char() return LP.Character or LP.CharacterAdded:Wait() end
local function root() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = LP.Character; return c and c:FindFirstChildOfClass("Humanoid") end
local function alive(p)
	local c = p.Character
	if not c then return false end
	local h = c:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 then return false end
	return c:FindFirstChild("HumanoidRootPart") ~= nil
end
local function teamOK(p)
	if not S.teamCheck then return true end
	return p.Team ~= LP.Team or p.Team == nil
end

-- ESP
local function drawSkeleton(c, col)
	local parts = {
		{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},
		{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},{"UpperTorso","RightUpperArm"},
		{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},{"LowerTorso","LeftUpperLeg"},
		{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},{"LowerTorso","RightUpperLeg"},
		{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}
	}
	for _, pair in ipairs(parts) do
		local a, b = c:FindFirstChild(pair[1]), c:FindFirstChild(pair[2])
		if a and b then
			local s1, v1 = worldToScreen(a.Position)
			local s2, v2 = worldToScreen(b.Position)
			if v1 and v2 then
				D.add("Line", { From = s1, To = s2, Color = col, Thickness = 1, Transparency = 0.25 })
			end
		end
	end
end

local function drawPlayer(p)
	if p == LP or not alive(p) then return end
	if not teamOK(p) then return end
	local c = p.Character
	local hrp = c:FindFirstChild("HumanoidRootPart")
	local h = c:FindFirstChildOfClass("Humanoid")
	if not hrp or not h then return end
	if (Cam.CFrame.Position - hrp.Position).Magnitude > S.espRange then return end

	local head = c:FindFirstChild("Head")
	if not head then return end
	local top, topVis = worldToScreen(head.Position + Vector3.new(0, 0.6, 0))
	local bot, botVis = worldToScreen(hrp.Position - Vector3.new(0, 2.6, 0))
	if not (topVis and botVis) then return end
	local col = S.espColor
	local hgt = bot.Y - top.Y
	local wid = hgt * 0.55
	local x = top.X - wid / 2

	if S.box then
		D.add("Square", { Position = Vector2.new(x, top.Y), Size = Vector2.new(wid, hgt), Color = col, Thickness = 1, Filled = false, Transparency = 0.15 })
		D.add("Square", { Position = Vector2.new(x-1, top.Y-1), Size = Vector2.new(wid+2, hgt+2), Color = Color3.new(0,0,0), Thickness = 1, Filled = false, Transparency = 0.7 })
	end
	if S.health then
		local pct = math.clamp(h.Health / h.MaxHealth, 0, 1)
		D.add("Square", { Position = Vector2.new(x - 5, top.Y), Size = Vector2.new(2, hgt), Color = Color3.new(0,0,0), Filled = true, Transparency = 0.5 })
		D.add("Square", { Position = Vector2.new(x - 5, top.Y + hgt * (1 - pct)), Size = Vector2.new(2, hgt * pct), Color = Color3.fromRGB(60, 220, 130), Filled = true })
	end
	if S.name then
		D.add("Text", { Text = p.Name, Position = Vector2.new(top.X, top.Y - 15), Size = 13, Center = true, Color = col, Outline = true, OutlineColor = Color3.new(0,0,0) })
	end
	if S.dist then
		D.add("Text", { Text = round((Cam.CFrame.Position - hrp.Position).Magnitude) .. "m", Position = Vector2.new(top.X, bot.Y + 3), Size = 12, Center = true, Color = S.SUB or C.SUB, Outline = true })
	end
	if S.tracer then
		local from = Vector2.new(Cam.ViewportSize.X / 2, Cam.ViewportSize.Y)
		D.add("Line", { From = from, To = Vector2.new(top.X, bot.Y), Color = col, Thickness = 1, Transparency = 0.4 })
	end
	if S.skel then drawSkeleton(c, col) end
end

local function drawObject(v)
	if not v:IsA("BasePart") then return end
	if v:IsDescendantOf(LP.Character or Instance.new("Folder")) then return end
	local pos, on = worldToScreen(v.Position)
	if not on then return end
	if (Cam.CFrame.Position - v.Position).Magnitude > S.espRange then return end
	D.add("Text", { Text = v.Name, Position = pos, Size = 12, Center = true, Color = S.espColor, Outline = true })
	D.add("Square", { Position = Vector2.new(pos.X - 3, pos.Y - 3), Size = Vector2.new(6,6), Color = S.espColor, Filled = false, Thickness = 1 })
end

-- aimbot
local function fovCenter()
	return Vector2.new(Cam.ViewportSize.X / 2, Cam.ViewportSize.Y / 2)
end
local function closestTarget()
	local best, bestD = nil, S.aimFov
	local center = fovCenter()
	for _, p in ipairs(Players:GetPlayers()) do
		if p == LP or not alive(p) then continue end
		if S.aimTeam and not teamOK(p) then continue end
		local hrp = p.Character.HumanoidRootPart
		local sp = worldToScreen(hrp.Position + hrp.Velocity * S.aimPred)
		if not sp then continue end
		local d = (sp - center).Magnitude
		if d < bestD and (Cam.CFrame.Position - hrp.Position).Magnitude <= S.aimRange then
			best, bestD = p, d
		end
	end
	return best
end
local function aimAt(p)
	local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local target = hrp.Position + hrp.Velocity * S.aimPred
	if S.snap then
		Cam.CFrame = CFrame.new(Cam.CFrame.Position, target)
	else
		Cam.CFrame = Cam.CFrame:Lerp(CFrame.new(Cam.CFrame.Position, target), S.aimSmooth)
	end
end

-- silent aim hook
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)
mt.__namecall = newcclosure(function(self, ...)
	local method = getnamecallmethod()
	if S.silent and (method == "Fire" or method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList") then
		local t = closestTarget()
		if t then aimAt(t) end
	end
	return oldNamecall(self, ...)
end)
setreadonly(mt, true)

-- movement
local flyBV, flyBG
local function setFly(on)
	local r = root(); if not r then return end
	if on then
		flyBV = new("BodyVelocity", { MaxForce = Vector3.new(1e5,1e5,1e5), Velocity = Vector3.zero }, r)
		flyBG = new("BodyGyro", { MaxTorque = Vector3.new(1e5,1e5,1e5), P = 9e4, D = 500, CFrame = r.CFrame }, r)
	else
		if flyBV then flyBV:Destroy() end
		if flyBG then flyBG:Destroy() end
	end
end

local function setNoclip(on)
	if on then
		S._noclipConn = RunService.Stepped:Connect(function()
			local c = LP.Character
			if c then for _, v in ipairs(c:GetDescendants()) do
				if v:IsA("BasePart") and v.CanCollide then v.CanCollide = false end
			end end
		end)
	else
		if S._noclipConn then S._noclipConn:Disconnect() end
	end
end

-- hit effects
local function hitmarker()
	local g = new("ScreenGui", { Name = "CleusHit", ResetOnSpawn = false }, LP:WaitForChild("PlayerGui"))
	local f = new("Frame", { Size = UDim2.fromOffset(26,26), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundTransparency = 1 }, g)
	for i = 1, 4 do
		local ang = math.rad(45 + (i-1) * 90)
		local l = new("Frame", { Size = UDim2.fromOffset(2, 9), BackgroundColor3 = C.ACC, BorderSizePixel = 0,
			Position = UDim2.new(0.5, math.cos(ang)*9, 0.5, math.sin(ang)*9), AnchorPoint = Vector2.new(0.5,0.5),
			Rotation = math.deg(ang) + 90 }, f)
		tween(l, 0.25, { BackgroundTransparency = 1 })
	end
	task.delay(0.3, function() g:Destroy() end)
end

local function hitSound()
	local s = new("Sound", { SoundId = "rbxassetid://131886985", Volume = 0.45, PlaybackSpeed = 1.3 }, LP:WaitForChild("PlayerGui"))
	s:Play(); task.delay(1, function() s:Destroy() end)
end

-- fling
local function fling(target)
	local r = root(); if not r then return end
	local orig = r.CFrame
	for i = 1, 40 do
		r.CFrame = orig * CFrame.Angles(0, math.rad(i * 90), 0)
		RunService.Heartbeat:Wait()
	end
	r.Velocity = Vector3.new(0, 0, 0)
end

-- GUI
local gui = new("ScreenGui", { Name = "Cleus", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, LP:WaitForChild("PlayerGui"))

local main = new("Frame", { Size = UDim2.fromOffset(560, 400), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5),
	BackgroundColor3 = C.BG, BorderSizePixel = 0, ClipsDescendants = true }, gui)
new("UICorner", { CornerRadius = UDim.new(0, 12) }, main)
new("UIStroke", { Color = C.LINE, Thickness = 1 }, main)

local side = new("Frame", { Size = UDim2.new(0, 130, 1, 0), BackgroundColor3 = C.PANEL, BorderSizePixel = 0 }, main)
new("UICorner", { CornerRadius = UDim.new(0, 12) }, side)

local title = new("TextLabel", { Size = UDim2.new(1, -20, 0, 46), Position = UDim2.fromOffset(14, 6), BackgroundTransparency = 1,
	Text = "CLEUS", Font = Enum.Font.GothamBold, TextSize = 19, TextColor3 = C.TXT, TextXAlignment = Enum.TextXAlignment.Left }, side)

local tabs = {}
local pages = {}
local tabList = { "Combat", "Visuals", "Movement", "Misc", "Preview" }
for i, name in ipairs(tabList) do
	local b = new("TextButton", { Size = UDim2.new(1, -20, 0, 32), Position = UDim2.fromOffset(10, 52 + (i-1) * 36),
		BackgroundColor3 = C.SURF, BackgroundTransparency = 1, Text = name, Font = Enum.Font.Gotham, TextSize = 13,
		TextColor3 = C.SUB, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0 }, side)
	new("UIPadding", { PaddingLeft = UDim.new(0, 10) }, b)
	local ind = new("Frame", { Size = UDim2.new(0, 2, 0, 0), Position = UDim2.fromOffset(0, 16), BackgroundColor3 = C.ACC, BorderSizePixel = 0 }, b)
	tabs[name] = { btn = b, ind = ind }
	local pg = new("ScrollingFrame", { Size = UDim2.new(1, -150, 1, -20), Position = UDim2.fromOffset(140, 10),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = C.ACC,
		CanvasSize = UDim2.new(0,0,0,0), Visible = false }, main)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, pg)
	new("UIPadding", { PaddingRight = UDim.new(0, 8) }, pg)
	pages[name] = pg
end

local function switch(name)
	for n, t in pairs(tabs) do
		local on = n == name
		t.btn.TextColor3 = on and C.TXT or C.SUB
		tween(t.ind, 0.18, { Size = UDim2.new(0, 2, 0, on and 18 or 0) })
		pages[n].Visible = on
	end
end
for n, t in pairs(tabs) do
	t.btn.MouseButton1Click:Connect(function() switch(n) end)
end
switch("Combat")

local function label(pg, text)
	local l = new("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = text,
		Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.SUB, TextXAlignment = Enum.TextXAlignment.Left }, pg)
	return l
end

local function toggle(pg, text, key, cb)
	local row = new("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.SURF, Text = "", BorderSizePixel = 0 }, pg)
	new("UICorner", { CornerRadius = UDim.new(0, 7) }, row)
	local l = new("TextLabel", { Size = UDim2.new(1, -46, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
		Text = text, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.TXT, TextXAlignment = Enum.TextXAlignment.Left }, row)
	local pill = new("Frame", { Size = UDim2.fromOffset(28, 16), Position = UDim2.new(1, -38, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = C.LINE }, row)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)
	local knob = new("Frame", { Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = C.SUB }, pill)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

	local function render()
		local on = S[key]
		tween(pill, 0.15, { BackgroundColor3 = on and C.ACC or C.LINE })
		tween(knob, 0.15, { Position = UDim2.fromOffset(on and 14 or 2, 2), BackgroundColor3 = on and C.TXT or C.SUB })
	end
	row.MouseButton1Click:Connect(function()
		S[key] = not S[key]
		render()
		if cb then cb(S[key]) end
	end)
	render()
	return row
end

local function slider(pg, text, key, min, max, decimals)
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.SURF, BorderSizePixel = 0 }, pg)
	new("UICorner", { CornerRadius = UDim.new(0, 7) }, row)
	local l = new("TextLabel", { Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 4), BackgroundTransparency = 1,
		Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.TXT, TextXAlignment = Enum.TextXAlignment.Left }, row)
	local val = new("TextLabel", { Size = UDim2.new(0, 60, 0, 18), Position = UDim2.new(1, -70, 0, 4), BackgroundTransparency = 1,
		Text = tostring(S[key]), Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.ACC, TextXAlignment = Enum.TextXAlignment.Right }, row)
	local track = new("Frame", { Size = UDim2.new(1, -20, 0, 4), Position = UDim2.fromOffset(10, 30), BackgroundColor3 = C.LINE }, row)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, track)
	local fill = new("Frame", { Size = UDim2.fromScale((S[key]-min)/(max-min), 1), BackgroundColor3 = C.ACC }, track)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)

	local function set(px)
		local a = math.clamp((px - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		local v = min + (max - min) * a
		if decimals then v = tonumber(string.format("%." .. decimals .. "f", v)) else v = round(v) end
		S[key] = v
		fill.Size = UDim2.fromScale(a, 1)
		val.Text = tostring(v)
	end
	track.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then set(i.Position.X) end end)
	UIS.InputChanged:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
			if track.AbsoluteSize.X > 0 and i.Position.X >= track.AbsolutePosition.X - 4 and i.Position.X <= track.AbsolutePosition.X + track.AbsoluteSize.X + 4 then set(i.Position.X) end
		end
	end)
	return row
end

local function keybind(pg, text, key, cb)
	local row = new("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.SURF, Text = "", BorderSizePixel = 0 }, pg)
	new("UICorner", { CornerRadius = UDim.new(0, 7) }, row)
	new("TextLabel", { Size = UDim2.new(1, -100, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
		Text = text, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.TXT, TextXAlignment = Enum.TextXAlignment.Left }, row)
	local kb = new("TextButton", { Size = UDim2.fromOffset(70, 20), Position = UDim2.new(1, -80, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = C.PANEL, Text = S[key].Name, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.ACC, BorderSizePixel = 0 }, row)
	new("UICorner", { CornerRadius = UDim.new(0, 5) }, kb)
	local listening = false
	kb.MouseButton1Click:Connect(function()
		listening = true
		kb.Text = "..."
	end)
	UIS.InputBegan:Connect(function(i, gpe)
		if listening and not gpe and i.KeyCode ~= Enum.KeyCode.Unknown then
			S[key] = i.KeyCode
			kb.Text = i.KeyCode.Name
			listening = false
		end
	end)
	return row
end

-- combat page
label(pages.Combat, "AIMBOT")
toggle(pages.Combat, "Enabled", "aim")
toggle(pages.Combat, "Team Check", "aimTeam")
toggle(pages.Combat, "Wall Penetration", "wallPen")
toggle(pages.Combat, "Instant Snap", "snap")
toggle(pages.Combat, "Silent Aim", "silent")
slider(pages.Combat, "FOV", "aimFov", 10, 400)
slider(pages.Combat, "Max Range", "aimRange", 50, 2000)
slider(pages.Combat, "Prediction", "aimPred", 0, 0.5, 2)
slider(pages.Combat, "Smoothness", "aimSmooth", 0.05, 1, 2)
keybind(pages.Combat, "Aim Keybind", "aimKey")
label(pages.Combat, "TRIGGERBOT")
toggle(pages.Combat, "Enabled", "trigger")
slider(pages.Combat, "Trigger Range", "triggerRange", 5, 300)

-- visuals page
label(pages.Visuals, "PLAYER ESP")
toggle(pages.Visuals, "Enabled", "esp")
toggle(pages.Visuals, "Box", "box")
toggle(pages.Visuals, "Names", "name")
toggle(pages.Visuals, "Health Bar", "health")
toggle(pages.Visuals, "Distance", "dist")
toggle(pages.Visuals, "Tracers", "tracer")
toggle(pages.Visuals, "Skeleton", "skel")
toggle(pages.Visuals, "Team Check", "teamCheck")
slider(pages.Visuals, "Max Range", "espRange", 100, 3000)
label(pages.Visuals, "OBJECT ESP")
toggle(pages.Visuals, "Enabled", "objEsp")

-- movement
label(pages.Movement, "MOVEMENT")
toggle(pages.Movement, "Fly", "fly", function(v) setFly(v) end)
slider(pages.Movement, "Fly Speed", "flySpeed", 10, 300)
toggle(pages.Movement, "Swim Fly", "swim")
toggle(pages.Movement, "Noclip", "noclip", function(v) setNoclip(v) end)
toggle(pages.Movement, "Infinite Jump", "infJump")
slider(pages.Movement, "Walk Speed", "speed", 8, 200)
slider(pages.Movement, "CFrame Speed", "cfs", 1, 60)
keybind(pages.Movement, "Fly Keybind", "flyKey")

-- misc
label(pages.Misc, "MISC")
toggle(pages.Misc, "Hit Sounds", "hitSound")
toggle(pages.Misc, "Hit Marker", "hitMarker")
toggle(pages.Misc, "Anti Fling", "antiFling")
toggle(pages.Misc, "Walk Fling", "walkFling")
toggle(pages.Misc, "Spinbot", "spin")
slider(pages.Misc, "Spin Speed", "spinSpeed", 30, 720)
label(pages.Misc, "ACTIONS")
local tBtn = new("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.SURF, Text = "Teleport To Mouse", Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.TXT, BorderSizePixel = 0 }, pages.Misc)
new("UICorner", { CornerRadius = UDim.new(0, 7) }, tBtn)
tBtn.MouseButton1Click:Connect(function()
	local r = root(); if not r then return end
	local m = UIS:GetMouseLocation()
	local ray = Cam:ViewportPointToRay(m.X, m.Y)
	r.CFrame = CFrame.new(ray.Origin + ray.Direction * 25)
end)
local fBtn = new("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.SURF, Text = "Fling Nearest", Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.TXT, BorderSizePixel = 0 }, pages.Misc)
new("UICorner", { CornerRadius = UDim.new(0, 7) }, fBtn)
fBtn.MouseButton1Click:Connect(function()
	local best, bd
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and alive(p) then
			local d = (p.Character.HumanoidRootPart.Position - Cam.CFrame.Position).Magnitude
			if not bd or d < bd then best, bd = p, d end
		end
	end
	if best then fling(best) end
end)

-- preview page
local prev = new("Frame", { Size = UDim2.new(1, 0, 0, 210), BackgroundColor3 = C.PANEL, BorderSizePixel = 0 }, pages.Preview)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, prev)
local vp = new("ViewportFrame", { Size = UDim2.new(1, -10, 1, -10), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = C.BG }, prev)
new("UICorner", { CornerRadius = UDim.new(0, 6) }, vp)

local previewModel = Players:CreateHumanoidModelFromUserId(1)
previewModel.Parent = vp
local pmRoot = previewModel:FindFirstChild("HumanoidRootPart") or previewModel:FindFirstChild("Torso")
if pmRoot then pmRoot.CFrame = CFrame.new(0, -1.4, 0) end
for _, v in ipairs(previewModel:GetDescendants()) do
	if v:IsA("BasePart") then v.Anchored = true end
end

local prevCam = new("Camera", {}, vp)
vp.CurrentCamera = prevCam
prevCam.CFrame = CFrame.new(0, 0.2, 7) * CFrame.Angles(0, math.rad(180), 0)

local previewEsp = new("Frame", { Size = UDim2.fromScale(0.3, 0.72), Position = UDim2.fromScale(0.35, 0.12), BackgroundTransparency = 1,
	BorderSizePixel = 0 }, vp)
new("UIStroke", { Color = S.espColor, Thickness = 1 }, previewEsp)
local pName = new("TextLabel", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0, -16), BackgroundTransparency = 1,
	Text = "Player", TextSize = 11, Font = Enum.Font.Gotham, TextColor3 = S.espColor }, previewEsp)
local pBar = new("Frame", { Size = UDim2.new(0, 2, 0.6, 0), Position = UDim2.new(0, -5, 0.4, 0), BackgroundColor3 = Color3.fromRGB(60,220,130) }, previewEsp)

local colorRow = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.SURF }, pages.Preview)
new("UICorner", { CornerRadius = UDim.new(0, 7) }, colorRow)
new("TextLabel", { Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
	Text = "ESP Colour", Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.TXT, TextXAlignment = Enum.TextXAlignment.Left }, colorRow)
local swatch = new("TextButton", { Size = UDim2.fromOffset(40, 20), Position = UDim2.new(1, -50, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
	BackgroundColor3 = S.espColor, Text = "", BorderSizePixel = 0 }, colorRow)
new("UICorner", { CornerRadius = UDim.new(0, 5) }, swatch)

local picker = new("Frame", { Size = UDim2.fromOffset(150, 90), Position = UDim2.new(1, -160, 0, 40), BackgroundColor3 = C.PANEL,
	Visible = false, ZIndex = 5 }, pages.Preview)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, picker)
local hS = new("Frame", { Size = UDim2.new(1, -20, 0, 8), Position = UDim2.fromOffset(10, 12), BackgroundColor3 = C.LINE }, picker)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, hS)
local hF = new("Frame", { Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = C.ACC }, hS)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, hF)
local sS = new("Frame", { Size = UDim2.new(1, -20, 0, 8), Position = UDim2.fromOffset(10, 28), BackgroundColor3 = C.LINE }, picker)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, sS)
local sF = new("Frame", { Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = C.ACC }, sS)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, sF)
local hexBox = new("TextBox", { Size = UDim2.new(1, -20, 0, 22), Position = UDim2.fromOffset(10, 46), BackgroundColor3 = C.SURF,
	Text = "#8B5CF6", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.TXT, BorderSizePixel = 0, ClearTextOnFocus = false }, picker)
new("UICorner", { CornerRadius = UDim.new(0, 5) }, hexBox)
new("UIPadding", { PaddingLeft = UDim.new(0, 6) }, hexBox)

local h, s = 0.72, 0.6
local function applyColor()
	S.espColor = Color3.fromHSV(h, s, 1)
	swatch.BackgroundColor3 = S.espColor
	hF.Size = UDim2.fromScale(h, 1)
	sF.Size = UDim2.fromScale(s, 1)
	local stroke = previewEsp:FindFirstChildOfClass("UIStroke")
	if stroke then stroke.Color = S.espColor end
	pName.TextColor3 = S.espColor
	hexBox.Text = "#" .. S.espColor:ToHex()
end

local function dragBar(bar, fill, key)
	local function set(px)
		local a = math.clamp((px - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		if key == "h" then h = a else s = a end
		applyColor()
	end
	bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then set(i.Position.X) end end)
	UIS.InputChanged:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
			if bar.AbsoluteSize.X > 0 and i.Position.X >= bar.AbsolutePosition.X - 4 and i.Position.X <= bar.AbsolutePosition.X + bar.AbsoluteSize.X + 4 then set(i.Position.X) end
		end
	end)
end
dragBar(hS, hF, "h")
dragBar(sS, sF, "s")

swatch.MouseButton1Click:Connect(function() picker.Visible = not picker.Visible end)
hexBox.FocusLost:Connect(function()
	local clean = hexBox.Text:gsub("#", "")
	if #clean == 6 then
		local ok, col = pcall(Color3.fromHex, clean)
		if ok then
			S.espColor = col
			local hh, ss = col:ToHSV()
			h, s = hh, ss
			applyColor()
		end
	end
end)
applyColor()

-- window drag
local dragging, dragStart, startPos
title.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = i.Position
		startPos = main.Position
	end
end)
UIS.InputChanged:Connect(function(i)
	if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
		local d = i.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- open / close
local function setOpen(v)
	S.open = v
	if v then
		main.Visible = true
		main.Size = UDim2.fromOffset(540, 380)
		tween(main, 0.25, { Size = UDim2.fromOffset(560, 400) })
	else
		tween(main, 0.2, { Size = UDim2.fromOffset(540, 380) })
		task.delay(0.2, function() if not S.open then main.Visible = false end end)
	end
end

-- key handlers
UIS.InputBegan:Connect(function(i, gpe)
	if gpe then return end
	if i.KeyCode == Enum.KeyCode.RightShift then setOpen(not S.open) end
	if i.KeyCode == S.aimKey and S.aim then S._aiming = true end
	if i.KeyCode == S.flyKey then S.fly = not S.fly; setFly(S.fly) end
	if i.KeyCode == Enum.KeyCode.Space and S.infJump then
		local h2 = hum()
		if h2 then h2:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.KeyCode == S.aimKey then S._aiming = false end
end)

-- main loops
local espAcc = 0
RunService.RenderStepped:Connect(function(dt)
	-- esp throttle to ~60fps max, skip when nothing on
	if S.esp or S.objEsp then
		espAcc = espAcc + dt
		if espAcc >= 1/60 then
			espAcc = 0
			D.clear()
			if S.esp then
				for _, p in ipairs(Players:GetPlayers()) do drawPlayer(p) end
			end
			if S.objEsp then
				for _, v in ipairs(WS:GetDescendants()) do
					if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" and v.Parent ~= LP.Character then drawObject(v) end
				end
			end
		end
	end

	-- aimbot
	if S.aim and S._aiming then
		local t = closestTarget()
		if t then aimAt(t) end
	end

	-- triggerbot
	if S.trigger then
		local t = closestTarget()
		if t then
			local hrp = t.Character and t.Character:FindFirstChild("HumanoidRootPart")
			if hrp and (Cam.CFrame.Position - hrp.Position).Magnitude <= S.triggerRange then
				local params = RaycastParams.new()
				params.FilterDescendantsInstances = { LP.Character }
				params.FilterType = Enum.RaycastFilterType.Exclude
				local hit = WS:Raycast(Cam.CFrame.Position, (hrp.Position - Cam.CFrame.Position).Unit * 500, params)
				if hit and hit.Instance and hit.Instance:IsDescendantOf(t.Character) then
					mouse1click()
				end
			end
		end
	end
end)

-- fly physics
RunService.Heartbeat:Connect(function()
	if S.fly and flyBV and flyBG then
		local r = root()
		if r then
			local dir = Vector3.zero
			if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + Cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - Cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - Cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + Cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.yAxis end
			if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.yAxis end
			flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * S.flySpeed or Vector3.zero
			flyBG.CFrame = Cam.CFrame
		end
	end

	-- swim fly
	if S.swim then
		local r = root()
		if r then
			local dir = Vector3.zero
			if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + Cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - Cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - Cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + Cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.yAxis end
			if dir.Magnitude > 0 then r.Velocity = dir.Unit * S.flySpeed end
		end
	end

	-- spinbot
	if S.spin then
		local r = root()
		if r then r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(S.spinSpeed * 0.016), 0) end
	end

	-- speed
	local h2 = hum()
	if h2 and not S.fly then h2.WalkSpeed = S.speed end
end)

-- antifling
RunService.Stepped:Connect(function()
	if not S.antiFling then return end
	local r = root()
	if r and r.Velocity.Magnitude > 500 then
		r.Velocity = r.Velocity.Unit * 50
	end
end)

-- walk fling
local function walkFling()
	local r = root(); if not r then return end
	local orig = r.CFrame
	for i = 1, 30 do
		r.CFrame = orig * CFrame.Angles(0, math.rad(i * 120), 0)
		RunService.Heartbeat:Wait()
	end
end

-- hit effects on damage
local function hookHit()
	local c = LP.Character
	if not c then return end
	local h2 = c:FindFirstChildOfClass("Humanoid")
	if not h2 then return end
	conn(h2.HealthChanged, function()
		if h2.Health < h2.MaxHealth then
			if S.hitSound then hitSound() end
			if S.hitMarker then hitmarker() end
		end
	end)
end
LP.CharacterAdded:Connect(function()
	task.wait(0.5)
	hookHit()
end)
task.spawn(hookHit)

-- cleanup
getgenv().CleusUnload = function()
	for _, cc in ipairs(S._conns) do pcall(function() cc:Disconnect() end) end
	pcall(setFly, false)
	pcall(setNoclip, false)
	gui:Destroy()
	D.clear()
	for _, o in ipairs(D.pool) do pcall(function() o:Remove() end) end
	getgenv().CleusUnload = nil
end

print("Cleus loaded · RightShift to toggle")
