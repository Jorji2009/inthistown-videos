-- EP10: In this town, if something touches the floor for 5 seconds, the floor keeps it. 35.6 s
local EP = {duration = 35.6}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl, buddy
local home = workspace.Sets.Home
local P = {}
local popPart, popEm, dustEm, grade, gradeOrig
local U = V(0, -80, 300) -- underground world
local KX, KZ, KY = 5, 11, 0.8 -- kid spot on the south sidewalk

local function far(c) c.HumanoidRootPart.CFrame = CFrame.new(0, -300, 0) end
local function L(a, b, u) return a + (b - a) * math.clamp(u, 0, 1) end
local function S(t, a, b) return math.clamp((t - a) / (b - a), 0, 1) end
local function sm(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
local function hide(p) if p:IsA("Model") then p:PivotTo(CFrame.new(0, -300, 0)) else p.CFrame = CFrame.new(0, -300, 0) end end

local function part(sz, col, mat, shape, parent)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.Size = sz; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent or workspace; return p
end

local function timer(anchor, size)
	local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromScale(size, size * 0.8); bb.AlwaysOnTop = true; bb.LightInfluence = 0; bb.Adornee = anchor; bb.Parent = anchor
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Font = Enum.Font.FredokaOne; l.TextScaled = true
	l.TextColor3 = C(255, 60, 60); l.TextStrokeTransparency = 0; l.TextStrokeColor3 = C(255, 255, 255); l.Text = "1"; l.Parent = bb
	return {gui = bb, lab = l}
end

local function sock(col, parent)
	local m = Instance.new("Model")
	local a = part(V(0.5, 1.3, 0.5), col, Enum.Material.Fabric, nil, m)
	local b = part(V(0.5, 0.5, 0.9), col, Enum.Material.Fabric, nil, m); b.CFrame = CFrame.new(0, -0.4, -0.45)
	local s = part(V(0.52, 0.25, 0.52), C(255, 255, 255), Enum.Material.Fabric, nil, m); s.CFrame = CFrame.new(0, 0.55, 0)
	m.PrimaryPart = a; m.Parent = parent; return m
end
local function key(parent)
	local m = Instance.new("Model")
	local r = part(V(0.12, 0.6, 0.6), C(240, 200, 60), Enum.Material.Metal, Enum.PartType.Cylinder, m)
	local b = part(V(0.12, 0.14, 0.9), C(240, 200, 60), Enum.Material.Metal, nil, m); b.CFrame = CFrame.new(0, 0, -0.7)
	local tth = part(V(0.12, 0.25, 0.12), C(240, 200, 60), Enum.Material.Metal, nil, m); tth.CFrame = CFrame.new(0, -0.15, -1.0)
	m.PrimaryPart = r; m.Parent = parent; return m
end

local function buildUnder()
	local old = workspace:FindFirstChild("Under"); if old then old:Destroy() end
	local w = Instance.new("Model"); w.Name = "Under"; w.Parent = workspace
	local fl = part(V(70, 2, 70), C(130, 100, 160), Enum.Material.Slate, nil, w); fl.CFrame = CFrame.new(U - V(0, 1, 0))
	local ce = part(V(70, 2, 70), C(70, 45, 100), Enum.Material.Slate, nil, w); ce.CFrame = CFrame.new(U + V(0, 30, 0))
	for _, o in ipairs({V(35, 15, 0), V(-35, 15, 0), V(0, 15, 35), V(0, 15, -35)}) do
		local wl = part(V(o.X ~= 0 and 2 or 70, 32, o.Z ~= 0 and 2 or 70), C(120, 80, 170), Enum.Material.Slate, nil, w); wl.CFrame = CFrame.new(U + o)
	end
	local hole = part(V(0.3, 7, 7), C(255, 200, 255), Enum.Material.Neon, Enum.PartType.Cylinder, w); hole.CFrame = CFrame.new(U + V(0, 29, 0)) * CFrame.Angles(0, 0, math.rad(90))
	local rnd = Random.new(7)
	-- sock mountain
	local m1 = part(V(18, 9, 16), C(90, 70, 110), Enum.Material.Slate, Enum.PartType.Ball, w); m1.CFrame = CFrame.new(U + V(-9, -1, 14))
	for i = 1, 70 do
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(0, 1)
		local pos = U + V(-9 + math.cos(a) * r * 8.5, 0, 14 + math.sin(a) * r * 7.5)
		pos = pos + V(0, 3.4 * math.sqrt(math.max(0, 1 - r * r)) + 0.3, 0)
		local cols = {C(255, 255, 255), C(240, 80, 80), C(80, 160, 240), C(250, 210, 70), C(120, 220, 120), C(230, 120, 220)}
		local s = sock(cols[rnd:NextInteger(1, #cols)], w)
		s:PivotTo(CFrame.new(pos) * CFrame.Angles(rnd:NextNumber(0, 6), rnd:NextNumber(0, 6), rnd:NextNumber(0, 6)))
	end
	-- toy pile
	for i = 1, 26 do
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(0, 4.5)
		local pos = U + V(8 + math.cos(a) * r, 0.7 + (4.5 - r) * 0.35, 10 + math.sin(a) * r)
		local col = Color3.fromHSV(rnd:NextNumber(), 0.75, 1)
		local p = (i % 3 == 0) and part(V(1.4, 1.4, 1.4), col, nil, Enum.PartType.Ball, w) or part(V(1.2, 1.2, 1.2), col, nil, nil, w)
		p.CFrame = CFrame.new(pos) * CFrame.Angles(rnd:NextNumber(0, 6), rnd:NextNumber(0, 6), 0)
	end
	local duck = part(V(1.6, 1.4, 1.8), C(255, 220, 40), nil, Enum.PartType.Ball, w); duck.CFrame = CFrame.new(U + V(6.5, 2.4, 7.5))
	-- key pile (glittering)
	for i = 1, 30 do
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(0, 3.2)
		local k = key(w); k:PivotTo(CFrame.new(U + V(1 + math.cos(a) * r, 0.2 + (3.2 - r) * 0.3, 15 + math.sin(a) * r)) * CFrame.Angles(rnd:NextNumber(0, 6), rnd:NextNumber(0, 6), 0))
	end
	-- phones, a bike wheel, a lamp
	for i = 1, 8 do local ph = part(V(0.6, 0.1, 1.1), C(30, 30, 40), nil, nil, w); ph.CFrame = CFrame.new(U + V(rnd:NextNumber(-12, 12), 0.1, rnd:NextNumber(-3, 6))) * CFrame.Angles(0, rnd:NextNumber(0, 6), 0) end
	local wh = part(V(0.3, 4, 4), C(40, 40, 40), nil, Enum.PartType.Cylinder, w); wh.CFrame = CFrame.new(U + V(13, 2, 16)) * CFrame.Angles(0, math.rad(30), math.rad(10))
	for i, o in ipairs({V(-8, 10, 6), V(8, 9, 6), V(0, 12, -4), V(0, 8, 14), V(-6, 6, -8), V(6, 6, -8)}) do
		local lp = part(V(1, 1, 1), C(255, 220, 160), Enum.Material.Neon, Enum.PartType.Ball, w); lp.CFrame = CFrame.new(U + o)
		local pl = Instance.new("PointLight"); pl.Range = 35; pl.Brightness = 0.3; pl.Color = (i % 2 == 0) and C(255, 190, 120) or C(200, 150, 255); pl.Parent = lp
	end
	-- the lonely floor kid's seat (a crate)
	local cr = part(V(2.4, 1.6, 2.4), C(150, 100, 60), Enum.Material.WoodPlanks, nil, w); cr.CFrame = CFrame.new(U + V(2.5, 0.8, 4))
	return w
end

function EP.setup(E)
	local cast = workspace.Cast
	kid, mom, man, girl, buddy = cast.Kid, cast.Mom, cast.Man, cast.Girl, cast.Buddy
	E.dress(kid, {top = "hoodie", color = C(240, 60, 70), accent = C(255, 255, 255), mark = "star", bottom = "jeans"})
	E.dress(buddy, {top = "hoodie", color = C(60, 50, 90), accent = C(180, 160, 255), mark = "stripe", bottom = "jeans"})
	E.skin(buddy, C(215, 205, 225))
	E.dress(mom, {top = "sweater", color = C(90, 160, 200), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(man, {top = "shirt", color = C(240, 200, 80), tie = C(40, 40, 90), bottom = "slacks", bcolor = C(70, 70, 80), shoes = C(40, 30, 30)})
	E.dress(girl, {top = "tee", color = C(120, 220, 160), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(60, 90, 160)})
	EP.castList = {kid, mom, man, girl, buddy}
	grade = game.Lighting:FindFirstChild("Grade"); if grade then gradeOrig = {grade.Saturation, grade.TintColor, grade.Brightness} end
	local diary = home:FindFirstChild("Diary"); if diary then diary:PivotTo(CFrame.new(0, -300, 0)) end
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and ({Tank = 1, Chute = 1, Clouds = 1, Umbrella = 1, Bolt = 1, Bird = 1})[m.Name] then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	buildUnder()
	-- magic hole on the floor
	P.hole = part(V(0.12, 5.5, 5.5), C(20, 0, 40), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	P.ring = part(V(0.14, 6.2, 6.2), C(190, 90, 255), Enum.Material.Neon, Enum.PartType.Cylinder)
	P.ball = part(V(1.4, 1.4, 1.4), C(255, 140, 30), nil, Enum.PartType.Ball)
	P.phone = part(V(0.7, 0.12, 1.2), C(30, 30, 40))
	local scr = part(V(0.6, 0.02, 1.0), C(80, 200, 255), Enum.Material.Neon, nil, P.phone); scr.Name = "Scr"
	P.tAnchor = part(V(0.2, 0.2, 0.2), C(0, 0, 0)); P.tAnchor.Transparency = 1
	P.timer = timer(P.tAnchor, 5.0)
	P.toss = part(V(1.2, 1.2, 1.2), C(255, 80, 160), nil, Enum.PartType.Ball)
	P.fly = {}
	for i = 1, 14 do P.fly[i] = (i % 2 == 0) and key(workspace) or sock(Color3.fromHSV(i / 14, 0.6, 1), workspace) end
	popPart = part(V(1, 1, 1), C(0, 0, 0)); popPart.Transparency = 1
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.5, 1.0); popEm.Speed = NumberRange.new(6, 14)
	popEm.SpreadAngle = Vector2.new(70, 70); popEm.EmissionDirection = Enum.NormalId.Top
	popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(200, 120, 255), C(255, 255, 255)); popEm.LightEmission = 0.9; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	local function burst(pos, n) return function() popPart.Position = pos; popEm:Emit(n or 40) end end
	E.at(2.6, burst(V(KX, KY, KZ), 70)); E.at(4.85, burst(V(1, KY, 11), 40)); E.at(10.9, burst(V(KX, KY, KZ - 1.2), 80))
	E.at(11.9, burst(U + V(0, 0.3, 0), 50)); E.at(27.3, burst(V(0, KY, 11), 90)); E.at(34.8, burst(V(304, 0.6, 2), 60))
end

EP.anims = {"idle", "wave", "laugh", "joy", "sad", "walk", "sit", "carry"}
EP.clock = {{0, 14}, {36, 15}}
function EP.shake(t)
	if t >= 2.5 and t < 2.85 then return 0.35 end
	if t >= 10.4 and t < 11.5 then return 0.3 end
	if t >= 27.25 and t < 27.8 then return 0.25 end
	if t >= 34.6 and t < 35.0 then return 0.15 end
	return 0
end

local function setTimer(pos, n, show)
	P.tAnchor.Position = pos
	P.timer.gui.Enabled = show
	P.timer.lab.Text = tostring(n)
	P.timer.lab.TextColor3 = (n >= 5) and C(255, 40, 40) or C(255, 200, 60)
end
local function holeAt(pos, s)
	P.hole.Size = V(0.12, 5.5 * s, 5.5 * s); P.ring.Size = V(0.14, 6.2 * s, 6.2 * s)
	P.hole.CFrame = CFrame.new(pos + V(0, 0.07, 0)) * CFrame.Angles(0, 0, math.rad(90))
	P.ring.CFrame = CFrame.new(pos + V(0, 0.05, 0)) * CFrame.Angles(0, 0, math.rad(90))
end

function EP.update(E, t)
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	E.scale(kid, 0.88); E.scale(buddy, 0.82); E.scale(mom, 1.0); E.scale(man, 1.05); E.scale(girl, 0.85)
	for _, k in ipairs({"hole", "ring", "ball", "phone", "toss"}) do hide(P[k]) end
	for _, f in ipairs(P.fly) do hide(f) end
	setTimer(V(0, -300, 0), 1, false)
	if grade and gradeOrig then grade.Brightness = gradeOrig[3] end
	local under = t >= 11.6 and t < 27.15
	local bl = game.Lighting:FindFirstChild("Bloom"); if bl then bl.Enabled = not under end
	local dof = game.Lighting:FindFirstChild("DepthOfField"); if dof then dof.Enabled = not under end
	local atm = game.Lighting:FindFirstChild("Atmosphere"); if atm then atm.Density = under and 0 or (EP.atmD or atm.Density); EP.atmD = EP.atmD or atm.Density end

	if t < 2.8 then -- cold open: half swallowed, 4... 5!
		local depth = L(1.6, 3.4, sm(S(t, 1.5, 2.6)))
		E.place(kid, KX, KY - depth, KZ, 0); E.play(kid, "joy"); E.face(kid, "scared")
		holeAt(V(KX, KY, KZ), 1)
		setTimer(V(KX, KY + 3.9, KZ), t < 1.5 and 4 or 5, true)
		if t >= 2.6 then grade.Brightness = 0.25 end
	elseif t < 5.68 then -- a ball touches the floor... gone forever
		E.place(kid, KX + 3, KY, KZ, -30); E.play(kid, "idle"); E.face(kid, "nervous")
		local n = 1 + math.floor(S(t, 2.8, 4.85) * 4.99)
		local sink = sm(S(t, 4.6, 5.3)) * 1.6
		P.ball.CFrame = CFrame.new(1, KY + 0.7 - sink, 11)
		if t > 4.6 then holeAt(V(1, KY, 11), 0.5) end
		setTimer(V(1, KY + 3.2, 11), n, t < 5.3)
	elseif t < 8.24 then -- I dropped my phone, counted to four
		E.place(kid, KX, KY, KZ, 0); E.play(kid, "idle"); E.face(kid, t < 7.1 and "shocked" or "nervous")
		local u = sm(S(t, 5.9, 6.5))
		local hp = kid.RightHand.Position
		P.phone.CFrame = CFrame.new(hp:Lerp(V(KX - 0.6, KY + 0.08, KZ - 1.6), u)) * CFrame.Angles(0, 0.4, u * 0.3)
		if t >= 6.5 then setTimer(V(KX - 0.6, KY + 3.0, KZ - 1.6), 1 + math.floor(S(t, 6.5, 8.24) * 3.99), true) end
	elseif t < 9.44 then -- then I tripped
		E.place(kid, KX, KY, KZ, 0); E.play(kid, "idle"); E.face(kid, "shocked")
		local u = sm(S(t, 8.4, 8.95))
		local r = kid.HumanoidRootPart
		r.CFrame = r.CFrame * CFrame.new(0, -u * 1.9, -u * 1.2) * CFrame.Angles(math.rad(-u * 85), 0, 0)
		P.phone.CFrame = CFrame.new(KX - 0.6, KY + 0.08, KZ - 1.6) * CFrame.Angles(0, 0.4, 0.3)
		setTimer(V(KX, KY + 3.4, KZ - 1.4), 4, true)
	elseif t < 11.6 then -- the floor swallowed me whole
		local u = sm(S(t, 9.6, 11.2))
		E.place(kid, KX, KY - u * 5.5, KZ - 0.8, 0); E.play(kid, "joy"); E.face(kid, "scared")
		holeAt(V(KX, KY, KZ - 0.8), 1 + u * 0.3)
		setTimer(V(KX, KY + 4.4, KZ - 0.8), 5, t < 11.2)
		if t > 10.85 and t < 11.0 then grade.Brightness = 0.3 end
	elseif t < 18.0 then -- down there: toys, keys, a thousand left socks
		local fall = sm(S(t, 11.6, 12.1))
		E.place(kid, U.X, U.Y + (1 - fall) * 22, U.Z, 0); E.play(kid, t < 12.1 and "joy" or "idle"); E.face(kid, t < 12.3 and "shocked" or "happy")
		if t >= 14.4 then E.place(kid, U.X - 2, U.Y, U.Z + 6, E.yawTo(U.X - 2, U.Z + 6, U.X - 9, U.Z + 14)); E.play(kid, "idle"); E.face(kid, "shocked") end
	elseif t < 24.5 then -- and a kid, sitting alone
		E.place(buddy, U.X + 2.5, U.Y + 1.6, U.Z + 4, E.yawTo(U.X + 2.5, U.Z + 4, U.X - 1, U.Z + 1.5), -0.35); E.play(buddy, "sit"); E.face(buddy, "sad")
		E.place(kid, U.X - 1, U.Y, U.Z + 1.5, E.yawTo(U.X - 1, U.Z + 1.5, U.X + 2.5, U.Z + 4)); E.play(kid, "idle"); E.face(kid, t < 20.4 and "neutral" or "sad")
	elseif t < 27.15 then -- so I played with him, all afternoon
		local a, b = U + V(-2.5, 0, 2), U + V(3.5, 0, 4)
		E.place(kid, a.X, a.Y, a.Z, E.yawTo(a.X, a.Z, b.X, b.Z)); E.place(buddy, b.X, b.Y, b.Z, E.yawTo(b.X, b.Z, a.X, a.Z))
		E.play(kid, "laugh"); E.play(buddy, "joy"); E.face(kid, "laugh"); E.face(buddy, "laugh")
		local ph = (t - 24.5) % 1.2 / 1.2; local dir = math.floor((t - 24.5) / 1.2) % 2 == 0
		local p0, p1 = (dir and a or b) + V(0, 3, 0), (dir and b or a) + V(0, 3, 0)
		P.toss.CFrame = CFrame.new(p0:Lerp(p1, ph) + V(0, math.sin(ph * math.pi) * 3.5, 0))
	elseif t < 30.56 then -- he gave everything back
		E.place(kid, KX, KY, KZ, 0); E.play(kid, "joy"); E.face(kid, "happy")
		E.place(girl, -2.5, KY, 11, 0); E.play(girl, "joy"); E.face(girl, "shocked")
		E.place(man, 1.2, KY, 11.4, 0); E.play(man, "wave"); E.face(man, "happy")
		for i, f in ipairs(P.fly) do
			local t0 = 27.3 + (i % 7) * 0.15
			local u = S(t, t0, t0 + 1.6)
			if u > 0 then
				local ang = i * 2.4
				local pos = V(0, KY, 11) + V(math.cos(ang) * u * 7, math.sin(u * math.pi) * 9 + u * 0.5, math.sin(ang) * u * 3)
				f:PivotTo(CFrame.new(pos) * CFrame.Angles(t * 3 + i, t * 2, 0))
			end
		end
		holeAt(V(0, KY, 11), 1.2 * (1 - S(t, 29.2, 29.8)))
	else -- every Friday, five seconds, on purpose
		local n = 1 + math.floor(S(t, 31.36, 34.6) * 4.99)
		local sink = sm(S(t, 34.6, 35.5)) * 1.2
		local r = kid.HumanoidRootPart
		E.place(kid, 304, 0, 2, 180); r.CFrame = CFrame.new(304, 1.35 - sink, 2) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.Angles(0, math.pi, 0)
		E.play(kid, "idle"); E.face(kid, t < 34.6 and "smile" or "wink")
		holeAt(V(304, 0.55, 2), t > 34.4 and 1.2 or 0)
		if t < 34.4 then hide(P.hole); hide(P.ring) end
		setTimer(V(304, 4.4, 2), n, true)
	end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	EP.shots = {
		{0.00, 1.50, V(KX + 1.2, 4.8, KZ - 8.5), V(KX + 0.8, 4.4, KZ - 7.2), V(KX, 2.6, KZ), V(KX, 2.6, KZ), 50},
		{1.50, 2.80, V(KX + 0.5, 4.0, KZ - 6.6), V(KX + 0.3, 3.4, KZ - 5.4), V(KX, 2.2, KZ), V(KX, 1.8, KZ), 50},
		{2.80, 5.68, V(1.5, 5.0, 2.2), V(1.4, 4.4, 3.6), V(1, 1.6, 11), V(1, 1.4, 11), 52},
		{5.68, 8.24, V(KX - 1.0, 5.0, KZ - 9.0), V(KX - 0.8, 4.6, KZ - 8.0), V(KX - 0.3, 2.4, KZ - 0.6), V(KX - 0.4, 1.8, KZ - 1.0), 52},
		{8.24, 9.44, V(KX + 6.5, 3.6, KZ - 6.0), V(KX + 6.0, 3.2, KZ - 5.6), V(KX, 1.6, KZ - 0.8), V(KX, 1.2, KZ - 1.0), 54},
		{9.44, 11.60, V(KX, 9.0, KZ - 8.0), V(KX, 7.0, KZ - 6.4), V(KX, 1.0, KZ - 0.8), V(KX, 0.4, KZ - 0.8), 56, false, 6},
		{11.60, 14.52, U + V(0, 4.0, -13), U + V(0, 5.5, -16), U + V(0, 3.0, 2), U + V(0, 3.4, 8), 60},
		{14.52, 15.36, U + V(3.5, 4.2, 0.5), U + V(4.2, 4.0, 1.8), U + V(8, 2, 10), U + V(8, 2, 10), 52},
		{15.36, 15.92, U + V(-1.5, 3.8, 8.5), U + V(-1.0, 3.6, 9.5), U + V(1, 0.6, 15), U + V(1, 0.6, 15), 50},
		{15.92, 18.00, U + V(2.0, 4.4, 3.0), U + V(3.0, 7.5, -2.0), U + V(-9, 3.4, 14), U + V(-8, 4.0, 13), 58},
		{18.00, 20.40, U + V(-4.5, 5.0, -6.5), U + V(-3.8, 4.8, -5.6), U + V(1.5, 2.6, 3.4), U + V(1.8, 2.6, 3.6), 52},
		{20.40, 24.50, U + V(5.5, 4.2, -2.5), U + V(5.0, 4.0, -1.8), E.H(buddy, -0.3), E.H(buddy, -0.3), 46, true},
		{24.50, 27.15, U + V(0.5, 5.6, -9.5), U + V(0.5, 5.2, -8.2), U + V(0.5, 3.4, 3), U + V(0.5, 3.4, 3), 56},
		{27.15, 30.56, V(0.5, 6.0, 1.0), V(0.5, 7.0, -1.0), V(0.5, 4.0, 11), V(0.5, 5.0, 11), 62},
		{30.56, 35.60, V(304, 9.0, -1.8), V(304, 7.6, -0.6), V(304, 1.2, 2.2), V(304, 1.2, 2.2), 52},
	}
	-- pull every camera back (user: shots were too close)
	local K = 1.45
	local function val(x) if type(x) == "function" then return x() end return x end
	for i, sh in ipairs(EP.shots) do
		if i == #EP.shots then break end
		local cf, ct, lf, lt = sh[3], sh[4], sh[5], sh[6]
		sh[3] = function() local l = val(lf); return l + (val(cf) - l) * K end
		sh[4] = function() local l = val(lt); return l + (val(ct) - l) * K end
		sh[8] = true
	end
end

return EP
