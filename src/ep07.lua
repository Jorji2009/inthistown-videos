-- EP07: In this town, every secret you keep turns into a mouse. 39.1 s
local EP = {duration = 39.1, fadeIn = 0.05}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl, gma
local home = workspace.Sets.Home
local P = {}
local popPart, popEm, dustEm, grade, gradeOrig, lamp, lampB
local FY = 0.5 -- home floor top
local DX, DZ = 285.5, -2 -- basement door (west wall)
local GX, GY, GZ = -4, 0.8, 11.5 -- girl on the sidewalk
local MX, MZ, KX, KZ = 291.5, 6.5, 299.8, 9.0
local GRAY, PINK = C(170, 170, 184), C(255, 160, 182)

local function far(c) c.HumanoidRootPart.CFrame = CFrame.new(0, -300, 0) end
local function L(a, b, u) return a + (b - a) * math.clamp(u, 0, 1) end
local function S(t, a, b) return math.clamp((t - a) / (b - a), 0, 1) end
local function sm(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
local function hide(p) if p:IsA("Model") then p:PivotTo(CFrame.new(0, -300, 0)) else p.CFrame = CFrame.new(0, -300, 0) end end

local function part(sz, col, mat, shape, parent)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p.Size = sz; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent or workspace; return p
end
local function egg(sz, col, parent)
	local p = part(sz, col, nil, nil, parent); local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p; return p
end

-- a cute mouse, facing -z, feet at y=0, pivot at feet
local function mouse(s, detail, parent)
	local m = Instance.new("Model"); m.Name = "Mouse"
	local root = part(V(0.2, 0.2, 0.2) * s, C(0, 0, 0), nil, nil, m); root.Transparency = 1; root.Name = "Root"
	local function at(p, cf) p.CFrame = CFrame.new(cf.Position * s) * cf.Rotation; return p end
	at(egg(V(2.0, 1.7, 3.0) * s, GRAY, m), CFrame.new(0, 1.05, 0.4))
	at(egg(V(1.6, 1.2, 2.2) * s, C(225, 220, 230), m), CFrame.new(0, 0.85, 0.1))
	at(egg(V(1.5, 1.35, 1.6) * s, GRAY, m), CFrame.new(0, 1.6, -1.3))
	at(egg(V(0.8, 0.65, 0.9) * s, GRAY, m), CFrame.new(0, 1.38, -2.05))
	at(part(V(0.34, 0.34, 0.34) * s, C(255, 110, 150), nil, Enum.PartType.Ball, m), CFrame.new(0, 1.48, -2.5))
	for _, sx in ipairs({-1, 1}) do
		local eye = at(part(V(0.32, 0.32, 0.32) * s, C(15, 15, 20), nil, Enum.PartType.Ball, m), CFrame.new(0.38 * sx, 1.88, -1.98)); eye.Name = "Eye"
		at(part(V(0.14, 1.2, 1.2) * s, GRAY, nil, Enum.PartType.Cylinder, m), CFrame.new(0.62 * sx, 2.4, -1.0) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, 0))
		at(part(V(0.15, 0.82, 0.82) * s, PINK, nil, Enum.PartType.Cylinder, m), CFrame.new(0.62 * sx, 2.38, -1.08) * CFrame.Angles(0, math.pi / 2, 0))
		at(egg(V(0.45, 0.25, 0.6) * s, PINK, m), CFrame.new(0.6 * sx, 0.12, -0.5))
		at(egg(V(0.5, 0.28, 0.7) * s, PINK, m), CFrame.new(0.65 * sx, 0.13, 1.25))
		if detail then
			at(part(V(0.1, 0.1, 0.1) * s, C(255, 255, 255), Enum.Material.Neon, Enum.PartType.Ball, m), CFrame.new(0.33 * sx, 1.95, -2.12))
			at(part(V(1.1, 0.04, 0.04) * s, C(40, 40, 40), nil, nil, m), CFrame.new(0.62 * sx, 1.42, -2.3) * CFrame.Angles(0, 0.25 * sx, 0.12))
			at(part(V(1.1, 0.04, 0.04) * s, C(40, 40, 40), nil, nil, m), CFrame.new(0.62 * sx, 1.32, -2.3) * CFrame.Angles(0, 0.25 * sx, -0.12))
			at(part(V(0.13, 0.24, 0.06) * s, C(255, 255, 255), nil, nil, m), CFrame.new(0.07 * sx, 1.08, -2.42))
		end
	end
	-- curly tail
	local prev = V(0, 0.55, 1.85)
	for i = 1, 7 do
		local nxt = V(math.sin(i * 0.7) * 0.35, 0.55 + i * i * 0.025, 1.85 + i * 0.42)
		local mid = (prev + nxt) / 2; local len = (nxt - prev).Magnitude
		local sg = part(V(0.17 - i * 0.012, 0.17 - i * 0.012, len + 0.05) * s, PINK, nil, nil, m)
		sg.CFrame = CFrame.lookAt(mid * s, nxt * s)
		prev = nxt
	end
	m.PrimaryPart = root; m.Parent = parent or workspace
	return m
end
local function putMouse(m, x, y, z, yaw, bob)
	m:PivotTo(CFrame.new(x, y + (bob or 0), z) * CFrame.Angles(0, math.rad(yaw), 0))
end

local function label(anchor, text, col, size)
	local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromScale(size, size * 0.42); bb.AlwaysOnTop = true; bb.LightInfluence = 0; bb.Adornee = anchor; bb.Parent = anchor
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Font = Enum.Font.FredokaOne; l.TextScaled = true
	l.TextColor3 = col; l.TextStrokeTransparency = 0; l.TextStrokeColor3 = C(20, 20, 20); l.Text = text; l.Parent = bb
	local st = Instance.new("UIStroke"); st.Thickness = 3; st.Color = C(255, 255, 255); st.Parent = l
	return {gui = bb, lab = l, anchor = anchor}
end
local function anchorPart() local a = part(V(0.2, 0.2, 0.2), C(0, 0, 0)); a.Transparency = 1; return a end

local function buildProps()
	local old = workspace:FindFirstChild("Ep7"); if old then old:Destroy() end
	local w = Instance.new("Model"); w.Name = "Ep7"; w.Parent = workspace
	-- basement doorway (darkness) + trims
	local dark = part(V(0.1, 8, 6), C(0, 0, 0), nil, nil, w); dark.CFrame = CFrame.new(DX + 0.06, FY + 4, DZ)
	for _, z in ipairs({DZ - 3.15, DZ + 3.15}) do local tr = part(V(0.4, 8.4, 0.35), C(110, 70, 40), Enum.Material.Wood, nil, w); tr.CFrame = CFrame.new(DX + 0.15, FY + 4.2, z) end
	local top = part(V(0.4, 0.35, 6.7), C(110, 70, 40), Enum.Material.Wood, nil, w); top.CFrame = CFrame.new(DX + 0.15, FY + 8.2, DZ)
	-- the door
	P.door = Instance.new("Model"); P.door.Name = "Door"
	local d = part(V(0.3, 7.9, 5.9), C(150, 95, 55), Enum.Material.WoodPlanks, nil, P.door)
	local knob = part(V(0.4, 0.4, 0.4), C(230, 190, 60), Enum.Material.Metal, Enum.PartType.Ball, P.door); knob.CFrame = d.CFrame * CFrame.new(0.25, 0, -2.4)
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Right; sg.LightInfluence = 0.3; sg.CanvasSize = Vector2.new(600, 800); sg.Parent = d
	local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(0.9, 0.18); tl.Position = UDim2.fromScale(0.05, 0.12); tl.BackgroundColor3 = C(200, 30, 30)
	tl.TextColor3 = C(255, 255, 255); tl.Font = Enum.Font.FredokaOne; tl.TextScaled = true; tl.Text = "BASEMENT"; tl.Parent = sg
	P.door.PrimaryPart = d; P.door.Parent = w
	P.planks = {}
	for i = 1, 7 do P.planks[i] = part(V(0.3, 1.6 + (i % 3) * 0.4, 0.6), C(150, 95, 55), Enum.Material.WoodPlanks, nil, w) end
	-- glowing eyes in the dark
	P.eyes = {}
	for i = 1, 2 do P.eyes[i] = part(V(0.55, 0.55, 0.55), C(255, 250, 200), Enum.Material.Neon, Enum.PartType.Ball, w) end
	-- scratches + bulge on the east wall
	local we = home.WallE
	P.scr = {}
	for i = 1, 9 do
		local sc = part(V(0.08, 2.2 + (i % 3) * 0.6, 0.24), C(30, 20, 20), nil, nil, w)
		P.scr[i] = {p = sc, cf = CFrame.new(314.44, 3.6 + (i % 4) * 0.9, 2.2 + i * 0.55) * CFrame.Angles(math.rad(25 + (i % 2) * 20), 0, 0)}
	end
	P.bulge = egg(V(1, 3, 2.6), we.Color, w); P.bulge.Material = we.Material
	-- cookie, flashlight
	P.cookie = part(V(0.18, 0.9, 0.9), C(190, 130, 70), nil, Enum.PartType.Cylinder, w)
	P.flash = part(V(0.35, 0.35, 0.9), C(40, 40, 50), Enum.Material.Metal, nil, w)
	local spl = Instance.new("SpotLight"); spl.Brightness = 4; spl.Range = 30; spl.Angle = 45; spl.Face = Enum.NormalId.Front; spl.Color = C(255, 240, 200); spl.Parent = P.flash
	local tip = part(V(0.3, 0.3, 0.05), C(255, 250, 220), Enum.Material.Neon, nil, P.flash); tip.Name = "Tip"
	-- labels
	P.cA = anchorPart(); P.count = label(P.cA, "🐭 0", C(90, 255, 120), 4.2)
	P.sA = anchorPart(); P.sec = label(P.sA, "⬇ THE SECRET ⬇", C(255, 60, 60), 9)
	P.pA = anchorPart(); P.pip = label(P.pA, "PIP", C(255, 170, 200), 1.6)
	-- mice
	P.giant = mouse(1, true, w); P.gs = 1
	P.girlMouse = mouse(0.35, true, w)
	P.swarm = {}
	for i = 1, 30 do P.swarm[i] = mouse(0.42 + (i % 4) * 0.05, false, w) end
	return w
end

function EP.setup(E)
	local cast = workspace.Cast
	kid, mom, man, girl, gma = cast.Kid, cast.Mom, cast.Man, cast.Girl, cast.Grandma
	E.dress(kid, {top = "hoodie", color = C(240, 60, 70), accent = C(255, 255, 255), mark = "star", bottom = "jeans"})
	E.dress(mom, {top = "sweater", color = C(90, 160, 200), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(man, {top = "shirt", color = C(240, 200, 80), tie = C(40, 40, 90), bottom = "slacks", bcolor = C(70, 70, 80), shoes = C(40, 30, 30)})
	E.dress(girl, {top = "tee", color = C(255, 150, 200), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(60, 90, 160)})
	EP.castList = {kid, mom, man, girl, gma}
	grade = game.Lighting:FindFirstChild("Grade"); if grade then gradeOrig = {grade.Saturation, grade.TintColor, grade.Brightness} end
	lamp = home.CeilLamp:FindFirstChildWhichIsA("Light"); lampB = lamp and lamp.Brightness
	local diary = home:FindFirstChild("Diary"); if diary then diary:PivotTo(CFrame.new(0, -300, 0)) end
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and ({Tank = 1, Chute = 1, Clouds = 1, Umbrella = 1, Bolt = 1, Bird = 1, Under = 1})[m.Name] then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	buildProps()
	P.post = {}
	for _, p in ipairs(workspace.Town.Props:GetChildren()) do if p:IsA("BasePart") and math.abs(p.Position.X) < 0.3 and math.abs(p.Position.Z - 12.8) < 0.3 then table.insert(P.post, {p = p, cf = p.CFrame}) end end
	popPart = part(V(1, 1, 1), C(0, 0, 0)); popPart.Transparency = 1
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.5, 1.0); popEm.Speed = NumberRange.new(6, 14)
	popEm.SpreadAngle = Vector2.new(80, 80); popEm.EmissionDirection = Enum.NormalId.Top
	popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(255, 200, 230), C(255, 255, 255)); popEm.LightEmission = 0.9; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	dustEm = Instance.new("ParticleEmitter"); dustEm.Rate = 0; dustEm.Lifetime = NumberRange.new(0.6, 1.2); dustEm.Speed = NumberRange.new(4, 10)
	dustEm.SpreadAngle = Vector2.new(90, 90); dustEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 2.5)})
	dustEm.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)}); dustEm.Color = ColorSequence.new(C(200, 180, 150))
	dustEm.Parent = popPart
	local function burst(pos, n, dust) return function() popPart.Position = pos; popEm:Emit(n or 40); if dust then dustEm:Emit(dust) end end end
	E.at(0.02, burst(V(DX + 1.5, FY + 4, DZ), 30, 40))
	E.at(2.95, burst(V(GX + 1.0, GY + 0.5, GZ - 0.8), 50))
	E.at(9.3, burst(V(300.5, FY + 6, 3.5), 40))
	E.at(21.55, burst(V(DX + 2, FY + 2, DZ), 10, 50))
	for i, tt in ipairs({34.95, 35.5, 36.05, 36.6, 37.0}) do E.at(tt, burst(V(294.5 + i * 0.6, FY + 4.5 - i * 0.8, 6.5 + i * 0.1), 50, 6)) end
	E.at(37.7, burst(V(301.5, FY + 3.5, 3.6), 40))
end

EP.anims = {"idle", "wave", "laugh", "joy", "sad", "walk", "sit", "carry"}
EP.clock = {{0, 14}, {12.85, 14}, {12.86, 0.5}, {21.5, 0.5}, {21.51, 14}, {40, 14}}
function EP.shake(t)
	if t < 1.2 then return 0.4 * (1 - t / 1.2) + 0.08 end
	if t >= 14.95 and t < 16.4 then return 0.06 end
	if t >= 17.5 and t < 18.45 then return 0.3 end
	if t >= 21.5 and t < 22.4 then return 0.35 end
	if t >= 23.3 and t < 23.7 then return 0.15 end
	if t >= 28.6 and t < 28.95 then return 0.18 end
	if t >= 34.9 and t < 37.1 then return 0.12 end
	return 0
end

local function doorAt(a) -- a = open angle in radians (swing into the room)
	P.door:PivotTo(CFrame.new(DX + 0.2, FY + 4, DZ + 2.95) * CFrame.Angles(0, -a, 0) * CFrame.new(0, 0, -2.95))
end
local function giant(s, x, z, yaw, bob)
	if math.abs(P.gs - s) > 0.001 then P.giant:ScaleTo(s); P.gs = s end
	putMouse(P.giant, x, FY, z, yaw, bob)
end
local function showLabel(lb, pos, on) lb.anchor.Position = on and pos or V(0, -300, 0); lb.gui.Enabled = on end

function EP.update(E, t)
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	E.scale(kid, 0.88); E.scale(mom, 1.0); E.scale(man, 1.05); E.scale(girl, 0.85); E.scale(gma, 0.95)
	for _, k in ipairs({"cookie", "flash", "bulge"}) do hide(P[k]) end
	for _, e in ipairs(P.eyes) do hide(e) end
	for _, pl in ipairs(P.planks) do hide(pl) end
	for _, s in ipairs(P.scr) do hide(s.p) end
	hide(P.girlMouse); for _, m in ipairs(P.swarm) do hide(m) end
	hide(P.giant)
	showLabel(P.count, nil, false); showLabel(P.sec, nil, false); showLabel(P.pip, nil, false)
	doorAt(0)
	for _, q in ipairs(P.post) do q.p.CFrame = (t >= 5.68 and t < 7.9) and (q.cf + V(0, -300, 0)) or q.cf end
	local night = t >= 12.86 and t < 21.5
	if grade and gradeOrig then
		grade.Brightness = gradeOrig[3] + (night and -0.08 or 0)
		grade.TintColor = night and C(170, 185, 255) or gradeOrig[2]
	end
	if lamp then lamp.Brightness = night and 0.25 or lampB; lamp.Color = night and C(140, 160, 255) or C(255, 240, 220) end
	local bob = math.abs(math.sin(t * 9)) * 0.25

	if t < 1.95 then -- cold open: giant mouse bursts through the basement door
		local u = sm(S(t, 0, 0.8))
		giant(2.6, L(283.2, 287.5, u), DZ, -90, bob * 2)
		local f = t + 0.25
		P.door:PivotTo(CFrame.new(DX + 0.5 + f * 5, FY + 4 + f * 4 - f * f * 7, DZ + f * 7) * CFrame.Angles(f * 2.5, f * 4, f * 1.5))
		for i, pl in ipairs(P.planks) do
			local a = i * 0.9
			pl.CFrame = CFrame.new(DX + 0.8 + f * (5 + i), FY + 3 + (i % 4) + f * (4 + i % 3) - f * f * 9, DZ + math.sin(a) * (1.5 + f * 4)) * CFrame.Angles(f * (3 + i), f * 5, i)
		end
		local fall = sm(S(t, 0.3, 0.9))
		E.place(kid, 295.5, FY, DZ + 2.2, 90); E.play(kid, "joy"); E.face(kid, "scared")
		local r = kid.HumanoidRootPart; r.CFrame = r.CFrame * CFrame.new(0, -fall * 1.0, fall * 0.6) * CFrame.Angles(math.rad(fall * 25), 0, 0)
	elseif t < 5.68 then -- a secret cookie -> POP, a little mouse
		E.place(girl, GX, GY, GZ, 0); E.play(girl, "idle"); E.face(girl, t < 2.95 and "smile" or (t < 3.84 and "shocked" or "blush"))
		local hp = girl.RightHand.Position
		P.cookie.CFrame = CFrame.new(hp + V(0.1, -0.3, 0.45)) * CFrame.Angles(0, math.pi / 2, 0)
		if t >= 2.95 then
			local a = (t - 2.95) * 3.2
			local x, z = GX + math.cos(a) * 1.4, GZ - 0.2 + math.sin(a) * 1.0
			local yaw = math.deg(math.atan2(math.sin(a) * 1.4, -math.cos(a) * 1.0)) + 180
			putMouse(P.girlMouse, x, GY, z, yaw, math.abs(math.sin(t * 14)) * 0.1)
		end
	elseif t < 7.9 then -- the neighbours' houses are full of them
		E.place(gma, -2.6, 0.4, 18.5, 0); E.play(gma, "joy"); E.face(gma, "scared")
		for i, m in ipairs(P.swarm) do
			local ph = t * (1.2 + (i % 5) * 0.25) + i * 1.7
			local x, y, z, yaw
			if i <= 6 then -- on the window sills
				local wx = (i % 2 == 0) and -5.2 or 6.8
				x = wx + math.sin(ph) * 1.8; y = 2.75; z = 20.5; yaw = math.cos(ph) > 0 and -90 or 90
			elseif i <= 14 then -- pouring out of the door down the path
				local u = ((t - 5.68) * 0.9 + (i - 6) * 0.13) % 1
				x = 0.8 + math.sin(i * 3.1) * 1.2; y = 0.4; z = L(20.5, 12.4, u); yaw = 180
			else -- scurrying over the lawn
				local cx, cz = ((i % 2 == 0) and -5 or 6.5) + math.sin(i) * 1.5, 16 + math.cos(i * 1.3) * 1.5
				local r = 1.6 + (i % 3) * 0.6
				x = cx + math.cos(ph) * r; z = cz + math.sin(ph) * r * 0.7; y = 0.4
				yaw = math.deg(math.atan2(math.sin(ph) * r, -math.cos(ph) * r * 0.7)) + 180
			end
			putMouse(m, x, y, z, yaw, math.abs(math.sin(t * 14 + i)) * 0.12)
		end
	elseif t < 10.62 then -- my house? not a single mouse
		E.place(kid, 300.5, FY, 3.5, 180); E.play(kid, t < 9.0 and "idle" or "joy"); E.face(kid, t < 9.2 and "smile" or "determined")
		if t >= 9.3 then showLabel(P.count, V(300.5, FY + 5.6 + math.max(0, 0.6 - (t - 9.3) * 3), 3.5), true) end
	elseif t < 12.86 then -- my family has no secrets
		E.place(mom, 298, 2.4, -0.9, t < 11.9 and 0 or -35, -0.35); E.play(mom, "sit")
		E.place(man, 302, 2.4, -0.9, t < 11.9 and 0 or 35, -0.35); E.play(man, "sit")
		E.face(mom, t < 11.9 and "smile" or "nervous"); E.face(man, t < 11.9 and "smile" or "nervous")
		E.place(kid, 300, FY, 1.4, 0); E.play(kid, "joy"); E.face(kid, "happy")
	elseif t < 18.45 then -- night: scratching inside the walls
		E.place(kid, 309, 0, 5.2, 180)
		kid.HumanoidRootPart.CFrame = CFrame.new(309, 3.25, 5.2) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.Angles(0, math.pi, 0)
		E.play(kid, "idle"); E.face(kid, t < 13.7 and "sleepy" or "scared")
		local n = math.floor(S(t, 13.6, 18.2) * 9.99)
		for i = 1, n do P.scr[i].p.CFrame = P.scr[i].cf end
		local amp = (t < 17.5) and (0.25 + 0.25 * S(t, 14, 17.4)) or 0.9
		local b = math.max(0, math.sin(t * (t < 17.5 and 11 or 18))) * amp
		P.bulge.Size = V(0.4 + b * 1.6, 2.8 + b, 2.4 + b)
		P.bulge.CFrame = CFrame.new(314.5 - b * 0.5, 5.2, 4.2)
	elseif t < 20.7 then -- so I opened the basement door
		E.place(kid, 290.3, FY, DZ - 0.4, E.yawTo(290.3, DZ - 0.4, DX, DZ)); E.play(kid, "idle"); E.face(kid, "nervous")
		local hand = kid.RightHand.Position
		P.flash.CFrame = CFrame.lookAt(hand + V(0, 0.1, 0), V(DX, FY + 4, DZ))
		P.flash.Tip.CFrame = P.flash.CFrame * CFrame.new(0, 0, -0.47)
		doorAt(math.rad(100) * sm(S(t, 18.9, 20.3)))
	elseif t < 21.5 then -- two eyes in the dark
		doorAt(math.rad(100))
		local blink = (t > 21.1 and t < 21.2) and 0.15 or 1
		for i, sx in ipairs({-1, 1}) do
			P.eyes[i].Size = V(0.55, 0.55 * blink, 0.55); P.eyes[i].CFrame = CFrame.new(DX + 0.25, FY + 5.1, DZ + sx * 1.0)
		end
		E.place(kid, 291.5, FY, DZ - 1.6, E.yawTo(291.5, DZ - 1.6, DX, DZ)); E.play(kid, "idle"); E.face(kid, "scared")
	elseif t < 23.25 then -- one mouse.
		doorAt(math.rad(100))
		local u = sm(S(t, 21.5, 22.1))
		giant(2.6, L(281.5, 288.5, u), DZ, -90, bob * 1.5)
		local back = sm(S(t, 21.6, 22.2))
		E.place(kid, L(291.5, 296.5, back), FY, L(DZ - 1.6, 2.0, back), 90); E.play(kid, "joy"); E.face(kid, "scared")
	elseif t < 24.1 then -- the size of a horse
		doorAt(math.rad(100))
		giant(2.6, MX, MZ, -90, bob)
		E.place(kid, 296.9, FY, 3.9, E.yawTo(296.9, 3.9, 295, 6.5)); E.play(kid, "idle"); E.face(kid, "shocked")
	elseif t < 34.8 then -- the parents' giant secret
		doorAt(math.rad(100))
		giant(2.6, MX, MZ, -90, math.abs(math.sin(t * 2)) * 0.15)
		local mx, mz = 302.6, 5.0
		local hx, hz = 303.8, 7.6
		if t >= 31.9 then -- the hug
			local u = sm(S(t, 31.9, 32.6))
			E.place(kid, L(KX, 302.0, u), FY, L(KZ, 6.2, u), E.yawTo(KX, KZ, 303.3, 6.2))
			E.play(kid, t < 32.6 and "walk" or "joy"); E.face(kid, t < 33.4 and "determined" or "happy")
			E.place(mom, mx, FY, mz, E.yawTo(mx, mz, 302.0, 6.2)); E.place(man, hx, FY, hz, E.yawTo(hx, hz, 302.0, 6.2))
			if t >= 32.6 then
				E.place(kid, 302.0, FY, 6.2, E.yawTo(302.0, 6.2, 297.6, 2.0))
				E.place(mom, mx, FY, mz, E.yawTo(mx, mz, 297.6, 2.0)); E.place(man, hx, FY, hz, E.yawTo(hx, hz, 297.6, 2.0))
			end
			E.play(mom, t < 33.2 and "sad" or "laugh"); E.play(man, t < 33.2 and "idle" or "laugh")
			E.face(mom, t < 33.2 and "cry" or "laugh"); E.face(man, t < 33.2 and "shocked" or "laugh")
		else
			E.place(kid, KX, FY, KZ, t < 29.85 and E.yawTo(KX, KZ, 294, MZ) or E.yawTo(KX, KZ, 303.3, 6.2))
			E.play(kid, "idle"); E.face(kid, t < 29.85 and "sad" or "determined")
			E.place(mom, mx, FY, mz, E.yawTo(mx, mz, KX, KZ)); E.place(man, hx, FY, hz, E.yawTo(hx, hz, KX, KZ))
			E.play(mom, t < 28.5 and "idle" or "sad"); E.play(man, t < 28.5 and "idle" or "sad")
			E.face(mom, t < 28.5 and "nervous" or "cry"); E.face(man, t < 28.5 and "nervous" or "sad")
		end
		if t >= 25.8 and t < 28.5 then showLabel(P.sec, V(MX + 3, FY + 9.6 + math.max(0, 0.5 - (t - 25.8) * 2.5), MZ), true) end
	elseif t < 37.6 then -- shrinks to the size of a bean
		doorAt(math.rad(100))
		local u = S(t, 34.85, 37.0)
		local s = L(2.6, 0.08, 1 - (1 - u) * (1 - u))
		giant(s, L(MX, 297.5, u), L(MZ, 7.0, u), -90, 0)
		E.place(kid, 300.8, FY, 6.0, E.yawTo(300.8, 6.0, 297.5, 7.0)); E.play(kid, "idle"); E.face(kid, "shocked")
		E.place(mom, 302.6, FY, 5.0, E.yawTo(302.6, 5.0, 297.5, 7.0)); E.place(man, 303.8, FY, 7.6, E.yawTo(303.8, 7.6, 297.5, 7.0))
		E.play(mom, "idle"); E.play(man, "idle"); E.face(mom, "shocked"); E.face(man, "happy")
	else -- we named him Pip
		doorAt(math.rad(100))
		E.place(kid, 301.5, FY, 3.6, 0); E.play(kid, "carry"); E.face(kid, t < 38.4 and "happy" or "wink")
		E.place(mom, 300.0, FY, 5.6, 0); E.place(man, 303.0, FY, 5.9, 0)
		E.play(mom, "laugh"); E.play(man, "laugh"); E.face(mom, "happy"); E.face(man, "laugh")
		local hp = (kid.RightHand.Position + kid.LeftHand.Position) / 2
		giant(0.16, hp.X, hp.Z - 0.1, 0, 0)
		P.giant:PivotTo(CFrame.new(hp + V(0, 0.15 + math.abs(math.sin(t * 8)) * 0.05, -0.15)))
		showLabel(P.pip, hp + V(0, 1.1, 0), true)
	end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	EP.shots = {
		{0.00, 1.00, V(301.5, 9.2, -0.6), V(300.8, 8.8, -0.8), V(289.5, 4.6, DZ), V(289.8, 4.8, DZ), 58, false, 6},
		{1.00, 1.95, V(296.5, 3.4, 4.5), V(296.0, 3.2, 4.0), V(289.0, 5.2, DZ), V(289.5, 5.4, DZ), 52, false, -4},
		{1.95, 3.84, V(GX - 0.4, 3.8, GZ - 9.5), V(GX - 0.3, 3.4, GZ - 8.3), V(GX + 0.2, 2.6, GZ), V(GX + 0.2, 2.3, GZ), 50},
		{3.84, 5.68, V(GX + 2.6, 2.8, GZ - 6.8), V(GX + 2.2, 2.6, GZ - 6.2), V(GX + 0.3, 1.9, GZ), V(GX + 0.3, 1.9, GZ), 50},
		{5.68, 7.90, V(-2.2, 8.0, 0.5), V(-2.2, 6.6, 2.6), V(-1.6, 3.2, 18.5), V(-1.6, 3.0, 18.5), 56},
		{7.90, 9.00, V(290.5, 1.6, 10.5), V(295.5, 1.8, 11.5), V(302, 1.2, -3), V(300.5, 2.2, 3.5), 54},
		{9.00, 10.62, V(300.5, 6.6, 12.8), V(300.5, 6.2, 12.2), V(300.5, 3.9, 3.5), V(300.5, 4.1, 3.5), 64},
		{10.62, 12.86, V(300.0, 6.6, -12.8), V(300.0, 6.3, -12.2), V(300.0, 3.9, -0.5), V(300.0, 3.9, -0.5), 56},
		{12.86, 14.95, V(300.5, 7.0, 5.6), V(301.5, 6.6, 5.4), V(311.5, 3.8, 5.0), V(311.5, 3.8, 5.0), 54},
		{14.95, 16.40, V(308.0, 5.4, 4.6), V(309.0, 5.2, 4.6), V(314.5, 5.0, 4.4), V(314.5, 5.0, 4.4), 54},
		{16.40, 17.50, V(309.0, 10.0, 7.5), V(309.0, 9.0, 6.8), V(309.0, 3.4, 5.0), V(309.0, 3.4, 5.0), 52},
		{17.50, 18.45, V(304.5, 6.0, 1.0), V(305.5, 5.8, 1.5), V(314.5, 4.8, 5.0), V(314.5, 4.8, 5.0), 56, false, 5},
		{18.45, 20.70, V(300.0, 5.4, 2.2), V(298.5, 5.0, 1.6), V(DX, 4.2, DZ), V(DX, 4.0, DZ), 52},
		{20.70, 21.50, V(292.5, 4.8, -0.6), V(291.8, 4.9, -0.9), V(DX, 5.0, DZ), V(DX, 5.1, DZ), 50},
		{21.50, 23.25, V(299.0, 6.8, -8.0), V(298.6, 6.9, -7.6), V(290.5, 4.6, DZ), V(291.5, 5.0, DZ), 56, false, -5},
		{23.25, 24.10, V(305.6, 4.6, 6.0), V(305.3, 4.4, 6.0), V(295.5, 4.3, 6.5), V(295.5, 4.5, 6.5), 58},
		{24.10, 26.20, V(297.4, 8.2, 12.6), V(297.7, 8.0, 12.4), V(303.2, 4.2, 6.4), V(303.2, 4.2, 6.4), 54},
		{26.20, 28.55, V(301.0, 5.5, 12.8), V(300.4, 5.9, 12.6), V(294.0, 5.2, 6.5), V(294.0, 6.0, 6.5), 58},
		{28.55, 29.85, V(301.0, 5.8, 10.8), V(301.1, 5.7, 10.5), E.H(mom, -0.6), E.H(mom, -0.6), 50, true},
		{29.85, 31.90, V(306.2, 6.6, 10.6), V(305.9, 6.4, 10.5), V(299.8, 3.6, 9.0), V(299.8, 3.6, 9.0), 54},
		{31.90, 34.80, V(297.6, 6.8, 2.0), V(297.9, 6.6, 2.3), V(303.0, 3.6, 6.3), V(303.0, 3.6, 6.3), 56},
		{34.80, 37.60, V(301.5, 6.8, 12.5), V(299.8, 2.4, 10.2), V(294.5, 5.0, 6.5), V(297.5, 0.9, 7.0), 56},
		{37.60, 39.10, V(301.5, 7.2, -1.8), V(301.5, 6.6, -0.8), V(301.5, 3.8, 3.6), V(301.5, 3.6, 3.6), 56},
	}
end

return EP
