--[[ Cleus | universal | luau | black/purple ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local TS = game:GetService("TweenService")
local WS = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local LP = Players.LocalPlayer
local Cam = WS.CurrentCamera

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
	keyAim = true, keyFly = true, open = true, aiming = false,
	_conns = {}
}

local function conn(sig, fn)
	local c = sig:Connect(fn)
	table.insert(S._conns, c)
	return c
end

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function tween(o, t, props, style)
	local tw = TS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function round(n) return math.floor(n + 0.5) end

local function w2s(p)
	local sp, on = Cam:WorldToViewportPoint(p)
	return Vector2.new(sp.X, sp.Y), on and sp.Z > 0
end

local D = { pool = {}, active = {} }
local function dget(kind)
	local o = table.remove(D.pool)
	if o then return o end
	return Drawing.new(kind)
end
local function dclear()
	for _, o in pairs(D.active) do o.Visible = false; table.insert(D.pool, o) end
	D.active = {}
end
local function dadd(kind, props)
	local o = dget(kind)
	for k, v in pairs(props) do o[k] = v end
	o.Visible = true
	table.insert(D.active, o)
	return o
end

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
			local s1, v1 = w2s(a.Position)
			local s2, v2 = w2s(b.Position)
			if v1 and v2 then
				dadd("Line", { From = s1, To = s2, Color = col, Thickness = 1, Transparency = 0.25 })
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
	local head = c:FindFirstChild("Head")
	if not hrp or not h or not head then return end
	if (Cam.CFrame.Position - hrp.Position).Magnitude > S.espRange then return end

	local top, tv = w2s(head.Position + Vector3.new(0, 0.6, 0))
	local bot, bv = w2s(hrp.Position - Vector3.new(0, 2.6, 0))
	if not (tv and bv) then return end

	local col = S.espColor
	local hgt = bot.Y - top.Y
	local wid = hgt * 0.55
	local x = top.X - wid / 2

	if S.box then
		dadd("Square", { Position = Vector2.new(x-1, top.Y-1), Size = Vector2.new(wid+2, hgt+2), Color = Color3.new(0,0,0), Thickness = 1, Filled = false, Transparency = 0.7 })
		dadd("Square", { Position = Vector2.new(x, top.Y), Size = Vector2.new(wid, hgt), Color = col, Thickness = 1, Filled = false, Transparency = 0.15 })
	end
	if S.health then
		local pct = math.clamp(h.Health / h.MaxHealth, 0, 1)
		dadd("Square", { Position = Vector2.new(x - 5, top.Y), Size = Vector2.new(2, hgt), Color = Color3.new(0,0,0), Filled = true, Transparency = 0.5 })
		dadd("Square", { Position = Vector2.new(x - 5, top.Y + hgt * (1 - pct)), Size = Vector2.new(2, hgt * pct), Color = Color3.fromRGB(60, 220, 130), Filled = true })
	end
	if S.name then
		dadd("Text", { Text = p.Name, Position = Vector2.new(top.X, top.Y - 15), Size = 13, Center = true, Color = col, Outline = true, OutlineColor = Color3.new(0,0,0) })
	end
	if S.dist then
		dadd("Text", { Text = round((Cam.CFrame.Position - hrp.Position).Magnitude) .. "m", Position = Vector2.new(top.X, bot.Y + 3), Size = 12, Center = true, Color = C.SUB, Outline = true })
	end
	if S.tracer then
		dadd("Line", { From = Vector2.new(Cam.ViewportSize.X / 2, Cam.ViewportSize.Y), To = Vector2.new(top.X, bot.Y), Color = col, Thickness = 1, Transparency = 0.4 })
	end
	if S.skel then drawSkeleton(c, col) end
end

local function fovCenter() return Vector2.new(Cam.ViewportSize.X / 2, Cam.ViewportSize.Y / 2) end

local function closestTarget()
	local best, bestD = nil, S.aimFov
	local center = fovCenter()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and alive(p) and (not S.aimTeam or teamOK(p)) then
			local hrp = p.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				local sp, on = w2s(hrp.Position + hrp.AssemblyLinearVelocity * S.aimPred)
				if on then
					local d = (sp - center).Magnitude
					if d < bestD and (Cam.CFrame.Position - hrp.Position).Magnitude <= S.aimRange then
						best, bestD = p, d
					end
				end
			end
		end
	end
	return best
end

local function aimAt(p)
	local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local target = hrp.Position + hrp.AssemblyLinearVelocity * S.aimPred
	if S.snap then
		Cam.CFrame = CFrame.new(Cam.CFrame.Position, target)
	else
		Cam.CFrame = Cam.CFrame:Lerp(CFrame.new(Cam.CFrame.Position, target), S.aimSmooth)
	end
end

local flyBV, flyBG
local function setFly(on)
	local r = root()
	if not r then return end
	if on then
		flyBV = new("BodyVelocity", { MaxForce = Vector3.new(1e5,1e5,1e5), Velocity = Vector3.zero }, r)
		flyBG = new("BodyGyro", { MaxTorque = Vector3.new(1e5,1e5,1e5), P = 9e4, D = 500, CFrame = r.CFrame }, r)
	else
		if flyBV then flyBV:Destroy() end
		if flyBG then flyBG:Destroy() end
	end
end

local noclipConn
local function setNoclip(on)
	if on then
		noclipConn = RunService.Stepped:Connect(function()
			local c = LP.Character
			if c then
				for _, v in ipairs(c:GetDescendants()) do
					if v:IsA("BasePart") and v.CanCollide then v.CanCollide = false end
				end
			end
		end)
	else
		if noclipConn then noclipConn:Disconnect() end
	end
end

local function hitmarker()
	local g = new("ScreenGui", { Name = "CleusHit", ResetOnSpawn = false }, LP:WaitForChild("PlayerGui"))
	local f = new("Frame", { Size = UDim2.fromOffset(26,26), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundTransparency = 1 }, g)
	for i = 1, 4 do
		local ang = math.rad(45 + (i-1) * 90)
		local l = new("Frame", { Size = UDim2.fromOffset(2, 9), BackgroundColor3 = C.ACC, BorderSizePixel = 0, Position = UDim2.new(0.5, math.cos(ang)*9, 0.5, math.sin(ang)*9), AnchorPoint = Vector2.new(0.5,0.5), Rotation = math.deg(ang) + 90 }, f)
		tween(l, 0.25, { BackgroundTransparency = 1 })
	end
	task.delay(0.3, function() g:Destroy() end)
end

local function hitSound()
	local s = new("Sound", { SoundId = "rbxassetid://131886985", Volume = 0.45, PlaybackSpeed = 1.3 }, LP:WaitForChild("PlayerGui"))
	s:Play()
	task.delay(1, function() s:Destroy() end)
end

-- GUI
local gui = new("ScreenGui", { Name = "Cleus", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, LP:WaitForChild("PlayerGui"))

local main = new("Frame", { Size = UDim2.fromOffset(780, 520), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = C.BG, BorderSizePixel = 0, ClipsDescendants = true }, gui)
new("UICorner", { CornerRadius = UDim.new(0, 14) }, main)
new("UIStroke", { Color = C.LINE, Thickness = 1 }, main)

local side = new("Frame", { Size = UDim2.new(0, 170, 1, 0), BackgroundColor3 = C.PANEL, BorderSizePixel = 0 }, main)
new("UICorner", { CornerRadius = UDim.new(0, 14) }, side)

new("TextLabel", { Size = UDim2.new(1, -24, 0, 52), Position = UDim2.fromOffset(18, 8), BackgroundTransparency = 1, Text = "CLEUS", Font = Enum.Font.GothamBold, TextSize = 22, TextColor3 = C.TXT, TextXAlignment = Enum.TextXAlignment.Left }, side)

local tabs, pages = {}, {}
local tabList = { "Combat", "Visuals", "Movement", "Misc", "Preview" }
for i, name in ipairs(tabList) do
	local b = new("TextButton", { Size = UDim2.new(1, -24, 0, 38), Position = UDim2.fromOffset(12, 62 + (i-1) * 42), BackgroundColor3 = C.SURF, BackgroundTransparency = 1, Text = name, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.SUB, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0 }, side)
	new("UIPadding", { PaddingLeft = UDim.new(0, 12) }, b)
	local ind = new("Frame", { Size = UDim2.new(0, 2, 0, 0), Position = UDim2.fromOffset(0, 19), BackgroundColor3 = C.ACC, BorderSizePixel = 0 }, b)
	tabs[name] = { btn = b, ind = ind }
	local pg = new("ScrollingFrame", { Size = UDim2.new(1, -194, 1, -24), Position = UDim2.fromOffset(182, 12), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = C.ACC, CanvasSize = UDim2.new(0,0,0,0), Visible = false }, main)
	new("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, pg)
	new("UIPadding", { PaddingRight = UDim.new(0, 10) }, pg)
	pages[name] = pg
end

local function switch(name)
	for n, t in pairs(tabs) do
		local on = n == name
		t.btn.TextColor3 = on and C.TXT or C.SUB
		tween(t.ind, 0.18, { Size = UDim2.new(0, 2, 0, on and 20 or 0) })
		pages[n].Visible = on
	end
end
for n, t in pairs(tabs) do
	t.btn.MouseButton1Click:Connect(function() switch(n) end)
end
switch("Combat")

local function label(pg, text)
	new("TextLabel", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.SUB, TextXAlignment = Enum.TextXAlignment.Left }, pg)
end

local function toggle(pg, text, key, cb)
	local row = new("TextButton", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.SURF, Text = "", BorderSizePixel = 0 }, pg)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, row)
	new("TextLabel", { Size = UDim2.new(1, -56, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.TXT, TextXAlignment = Enum.TextXAlignment.Left }, row)
	local pill = new("Frame", { Size = UDim2.fromOffset(32, 18), Position = UDim2.new(1, -44, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.LINE }, row)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)
	local knob = new("Frame", { Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = C.SUB }, pill)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

	local function render()
		local on = S[key]
		tween(pill, 0.15, { BackgroundColor3 = on and C.ACC or C.LINE })
		tween(knob, 0.15, { Position = UDim2.fromOffset(on and 16 or 2, 2), BackgroundColor3 = on and C.TXT or C.SUB })
	end
	row.MouseButton1Click:Connect(function()
		S[key] = not S[key]
		render()
		if cb then cb(S[key]) end
	end)
	render()
end

local function slider(pg, text, key, min, max, decimals)
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = C.SURF, BorderSizePixel = 0 }, pg)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, row)
	new("TextLabel", { Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(12, 5), BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.TXT, TextXAlignment = Enum.TextXAlignment.Left }, row)
	local val = new("TextLabel", { Size = UDim2.new(0, 70, 0, 20), Position = UDim2.new(1, -82, 0, 5), BackgroundTransparency = 1, Text = tostring(S[key]), Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.ACC, TextXAlignment = Enum.TextXAlignment.Right }, row)
	local track = new("Frame", { Size = UDim2.new(1, -24, 0, 5), Position = UDim2.fromOffset(12, 34), BackgroundColor3 = C.LINE }, row)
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
			if track.AbsoluteSize.X > 0 and i.Position.X >= track.AbsolutePosition.X - 5 and i.Position.X <= track.AbsolutePosition.X + track.AbsoluteSize.X + 5 then set(i.Position.X) end
		end
	end)
end

local function keybind(pg, text, key)
	local row = new("TextButton", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.SURF, Text = "", BorderSizePixel = 0 }, pg)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, row)
	new("TextLabel", { Size = UDim2.new(1, -120, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.TXT, TextXAlignment = Enum.TextXAlignment.Left }, row)
	local kb = new("TextButton", { Size = UDim2.fromOffset(80, 22), Position = UDim2.new(1, -92, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.PANEL, Text = S[key].Name, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.ACC, BorderSizePixel = 0 }, row)
	new("UICorner", { CornerRadius = UDim.new(0, 5) }, kb)
	local listening = false
	kb.MouseButton1Click:Connect(function() listening = true; kb.Text = "..." end)
	UIS.InputBegan:Connect(function(i, gpe)
		if listening and not gpe and i.KeyCode ~= Enum.KeyCode.Unknown then
			S[key] = i.KeyCode
			kb.Text = i.KeyCode.Name
			listening = false
		end
	end)
end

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

label(pages.Movement, "MOVEMENT")
toggle(pages.Movement, "Fly", "fly", function(v) setFly(v) end)
slider(pages.Movement, "Fly Speed", "flySpeed", 10, 300)
toggle(pages.Movement, "Swim Fly", "swim")
toggle(pages.Movement, "Noclip", "noclip", function(v) setNoclip(v) end)
toggle(pages.Movement, "Infinite Jump", "infJump")
slider(pages.Movement, "Walk Speed", "speed", 8, 200)
slider(pages.Movement, "CFrame Speed", "cfs", 1, 60)
keybind(pages.Movement, "Fly Keybind", "flyKey")

label(pages.Misc, "MISC")
toggle(pages.Misc, "Hit Sounds", "hitSound")
toggle(pages.Misc, "Hit Marker", "hitMarker")
toggle(pages.Misc, "Anti Fling", "antiFling")
toggle(pages.Misc, "Walk Fling", "walkFling")
toggle(pages.Misc, "Spinbot", "spin")
slider(pages.Misc, "Spin Speed", "spinSpeed", 30, 720)
label(pages.Misc, "ACTIONS")

local tBtn = new("TextButton", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.SURF, Text = "Teleport To Mouse", Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.TXT, BorderSizePixel = 0 }, pages.Misc)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, tBtn)
tBtn.MouseButton1Click:Connect(function()
	local r = root()
	if not r then return end
	local m = UIS:GetMouseLocation()
	local ray = Cam:ViewportPointToRay(m.X, m.Y)
	r.CFrame = CFrame.new(ray.Origin + ray.Direction * 25)
end)

local fBtn = new("TextButton", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.SURF, Text = "Fling Nearest", Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.TXT, BorderSizePixel = 0 }, pages.Misc)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, fBtn)
fBtn.MouseButton1Click:Connect(function()
	local best, bd
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and alive(p) then
			local d = (p.Character.HumanoidRootPart.Position - Cam.CFrame.Position).Magnitude
			if not bd or d < bd then best, bd = p, d end
		end
	end
	if best then
		local r = root()
		if r then
			local orig = r.CFrame
			for i = 1, 40 do
				r.CFrame = orig * CFrame.Angles(0, math.rad(i * 90), 0)
				RunService.Heartbeat:Wait()
			end
			r.AssemblyLinearVelocity = Vector3.zero
		end
	end
end)

local prev = new("Frame", { Size = UDim2.new(1, 0, 0, 300), BackgroundColor3 = C.PANEL, BorderSizePixel = 0 }, pages.Preview)
new("UICorner", { CornerRadius = UDim.new(0, 9) }, prev)
local vp = new("ViewportFrame", { Size = UDim2.new(1, -12, 1, -12), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.BG }, prev)
new("UICorner", { CornerRadius = UDim.new(0, 7) }, vp)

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

local previewEsp = new("Frame", { Size = UDim2.fromScale(0.28, 0.72), Position = UDim2.fromScale(0.36, 0.12), BackgroundTransparency = 1, BorderSizePixel = 0 }, vp)
local pStroke = new("UIStroke", { Color = S.espColor, Thickness = 1 }, previewEsp)
local pName = new("TextLabel", { Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 0, -18), BackgroundTransparency = 1, Text = "Player", TextSize = 12, Font = Enum.Font.Gotham, TextColor3 = S.espColor }, previewEsp)
new("Frame", { Size = UDim2.new(0, 2, 0.6, 0), Position = UDim2.new(0, -6, 0.4, 0), BackgroundColor3 = Color3.fromRGB(60,220,130) }, previewEsp)

local colorRow = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.SURF }, pages.Preview)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, colorRow)
new("TextLabel", { Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = "ESP Colour", Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.TXT, TextXAlignment = Enum.TextXAlignment.Left }, colorRow)
local swatch = new("TextButton", { Size = UDim2.fromOffset(48, 24), Position = UDim2.new(1, -60, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = S.espColor, Text = "", BorderSizePixel = 0 }, colorRow)
new("UICorner", { CornerRadius = UDim.new(0, 6) }, swatch)

local picker = new("Frame", { Size = UDim2.fromOffset(170, 100), Position = UDim2.new(1, -180, 0, 44), BackgroundColor3 = C.PANEL, Visible = false, ZIndex = 5 }, pages.Preview)
new("UICorner", { CornerRadius = UDim.new(0, 9) }, picker)
local hS = new("Frame", { Size = UDim2.new(1, -24, 0, 9), Position = UDim2.fromOffset(12, 14), BackgroundColor3 = C.LINE }, picker)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, hS)
local hF = new("Frame", { Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = C.ACC }, hS)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, hF)
local sS = new("Frame", { Size = UDim2.new(1, -24, 0, 9), Position = UDim2.fromOffset(12, 32), BackgroundColor3 = C.LINE }, picker)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, sS)
local sF = new("Frame", { Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = C.ACC }, sS)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, sF)
local hexBox = new("TextBox", { Size = UDim2.new(1, -24, 0, 26), Position = UDim2.fromOffset(12, 54), BackgroundColor3 = C.SURF, Text = "#8B5CF6", Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = C.TXT, BorderSizePixel = 0, ClearTextOnFocus = false }, picker)
new("UICorner", { CornerRadius = UDim.new(0, 6) }, hexBox)
new("UIPadding", { PaddingLeft = UDim.new(0, 8) }, hexBox)

local h, s = 0.72, 0.6
local function applyColor()
	S.espColor = Color3.fromHSV(h, s, 1)
	swatch.BackgroundColor3 = S.espColor
	hF.Size = UDim2.fromScale(h, 1)
	sF.Size = UDim2.fromScale(s, 1)
	pStroke.Color = S.espColor
	pName.TextColor3 = S.espColor
	hexBox.Text = "#" .. S.espColor:ToHex()
end

local function dragBar(bar, key)
	local function set(px)
		local a = math.clamp((px - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		if key == "h" then h = a else s = a end
		applyColor()
	end
	bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then set(i.Position.X) end end)
	UIS.InputChanged:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
			if bar.AbsoluteSize.X > 0 and i.Position.X >= bar.AbsolutePosition.X - 5 and i.Position.X <= bar.AbsolutePosition.X + bar.AbsoluteSize.X + 5 then set(i.Position.X) end
		end
	end)
end
dragBar(hS, "h")
dragBar(sS, "s")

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

local dragging, dragStart, startPos
side.InputBegan:Connect(function(i)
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

local function setOpen(v)
	S.open = v
	if v then
		main.Visible = true
		main.Size = UDim2.fromOffset(750, 495)
		tween(main, 0.25, { Size = UDim2.fromOffset(780, 520) })
	else
		tween(main, 0.2, { Size = UDim2.fromOffset(750, 495) })
		task.delay(0.2, function() if not S.open then main.Visible = false end end)
	end
end

pcall(function()
	local mt = getrawmetatable(game)
	local old = mt.__namecall
	setreadonly(mt, false)
	mt.__namecall = newcclosure(function(self, ...)
		local m = getnamecallmethod()
		if S.silent and (m == "Fire" or m == "FindPartOnRay" or m == "FindPartOnRayWithIgnoreList") then
			local t = closestTarget()
			if t then aimAt(t) end
		end
		return old(self, ...)
	end)
	setreadonly(mt, true)
end)

UIS.InputBegan:Connect(function(i, gpe)
	if gpe then return end
	if i.KeyCode == Enum.KeyCode.RightShift then setOpen(not S.open) end
	if i.KeyCode == S.aimKey and S.aim then S.aiming = true end
	if i.KeyCode == S.flyKey then S.fly = not S.fly; setFly(S.fly) end
	if i.KeyCode == Enum.KeyCode.Space and S.infJump then
		local h2 = hum()
		if h2 then h2:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.KeyCode == S.aimKey then S.aiming = false end
end)

local espAcc = 0
RunService.RenderStepped:Connect(function(dt)
	if S.esp or S.objEsp then
		espAcc = espAcc + dt
		if espAcc >= 1/60 then
			espAcc = 0
			dclear()
			if S.esp then
				for _, p in ipairs(Players:GetPlayers()) do drawPlayer(p) end
			end
			if S.objEsp then
				for _, v in ipairs(WS:GetDescendants()) do
					if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" and not v:IsDescendantOf(LP.Character or workspace) then
						local pos, on = w2s(v.Position)
						if on and (Cam.CFrame.Position - v.Position).Magnitude <= S.espRange then
							dadd("Text", { Text = v.Name, Position = pos, Size = 12, Center = true, Color = S.espColor, Outline = true })
							dadd("Square", { Position = Vector2.new(pos.X - 3, pos.Y - 3), Size = Vector2.new(6,6), Color = S.espColor, Filled = false, Thickness = 1 })
						end
					end
				end
			end
		end
	end

	if S.aim and S.aiming then
		local t = closestTarget()
		if t then aimAt(t) end
	end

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
					VIM:SendMouseButtonEvent(0, 0, 0, true, game, 0)
					task.wait(0.02)
					VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0)
				end
			end
		end
	end
end)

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

	if S.swim then
		local r = root()
		if r then
			local dir = Vector3.zero
			if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + Cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - Cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - Cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + Cam.CFrame.RightVector end
			if dir.Magnitude > 0 then r.AssemblyLinearVelocity = dir.Unit * S.flySpeed end
		end
	end

	if S.spin then
		local r = root()
		if r then r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(S.spinSpeed * 0.016), 0) end
	end

	local h2 = hum()
	if h2 and not S.fly then h2.WalkSpeed = S.speed end
end)

RunService.Stepped:Connect(function()
	if not S.antiFling then return end
	local r = root()
	if r and r.AssemblyLinearVelocity.Magnitude > 500 then
		r.AssemblyLinearVelocity = r.AssemblyLinearVelocity.Unit * 50
	end
end)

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
LP.CharacterAdded:Connect(function() task.wait(0.5); hookHit() end)
task.spawn(hookHit)

getgenv().CleusUnload = function()
	for _, cc in ipairs(S._conns) do pcall(function() cc:Disconnect() end) end
	pcall(setFly, false)
	pcall(setNoclip, false)
	gui:Destroy()
	dclear()
	for _, o in ipairs(D.pool) do pcall(function() o:Remove() end) end
	getgenv().CleusUnload = nil
end

print("Cleus loaded")
