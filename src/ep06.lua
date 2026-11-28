-- EP6: In this town, everyone has a luck number. Mine was -999. 38.2 s
local EP = {duration = 38.2}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl, buddy, gma
local home = workspace.Sets.Home
local P = {}
local LB = {}
local popPart, popEm, grade, gradeOrig
local DX = -27.3 -- BoyHouse door x

local function far(c) c.HumanoidRootPart.CFrame = CFrame.new(0, -300, 0) end
local function L(a, b, u) return a + (b - a) * math.clamp(u, 0, 1) end
local function S(t, a, b) return math.clamp((t - a) / (b - a), 0, 1) end
local function hide(p) if p:IsA("Model") then p:PivotTo(CFrame.new(0, -300, 0)) else p.CFrame = CFrame.new(0, -300, 0) end end

local function part(sz, col, mat, shape, parent)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.Size = sz; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent or workspace; return p
end

local function bird(col)
	local m = Instance.new("Model"); m.Name = "Bird"
	local b = part(V(0.7, 0.6, 0.9), col, nil, Enum.PartType.Ball, m); b.Name = "Body"; m.PrimaryPart = b
	local h = part(V(0.45, 0.45, 0.45), col, nil, Enum.PartType.Ball, m); h.CFrame = CFrame.new(0, 0.3, -0.45)
	local k = part(V(0.14, 0.12, 0.3), C(255, 160, 40), nil, nil, m); k.CFrame = CFrame.new(0, 0.28, -0.75)
	local e1 = part(V(0.08, 0.08, 0.08), C(10, 10, 10), nil, Enum.PartType.Ball, m); e1.CFrame = CFrame.new(0.15, 0.4, -0.62)
	local e2 = part(V(0.08, 0.08, 0.08), C(10, 10, 10), nil, Enum.PartType.Ball, m); e2.CFrame = CFrame.new(-0.15, 0.4, -0.62)
	local w1 = part(V(0.7, 0.08, 0.45), col, nil, nil, m); w1.Name = "W1"; w1.CFrame = CFrame.new(0.55, 0.1, 0)
	local w2 = part(V(0.7, 0.08, 0.45), col, nil, nil, m); w2.Name = "W2"; w2.CFrame = CFrame.new(-0.55, 0.1, 0)
	local fry = part(V(0.1, 0.1, 0.7), C(250, 200, 60), nil, nil, m); fry.Name = "Fry"; fry.CFrame = CFrame.new(0.2, 0.25, -0.95)
	m.Parent = workspace
	return m
end

local function label(c, text, col, size)
	local bb, l = nil, nil
	bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromScale(size or 3.0, (size or 3.0) * 0.42); bb.StudsOffsetWorldSpace = V(0, 2.35, 0)
	bb.AlwaysOnTop = true; bb.LightInfluence = 0; bb.Adornee = c.ClassicHead; bb.Parent = c.ClassicHead
	local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = C(20, 20, 28); f.BackgroundTransparency = 0.15; f.Parent = bb
	Instance.new("UICorner", f).CornerRadius = UDim.new(0.3, 0)
	local st = Instance.new("UIStroke", f); st.Color = C(255, 255, 255); st.Thickness = 2
	l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Font = Enum.Font.FredokaOne; l.TextScaled = true
	l.TextColor3 = col; l.Text = text; l.Parent = f
	local pad = Instance.new("UIPadding", l); pad.PaddingTop = UDim.new(0.1, 0); pad.PaddingBottom = UDim.new(0.1, 0); pad.PaddingLeft = UDim.new(0.06, 0); pad.PaddingRight = UDim.new(0.06, 0)
	return {gui = bb, lab = l}
end
local function setNum(o, n)
	n = math.floor(n + 0.5)
	o.lab.Text = "🍀 " .. n
	o.lab.TextColor3 = n < 0 and C(255, 70, 70) or (n >= 900 and C(255, 215, 60) or C(110, 235, 110))
end

function EP.setup(E)
	local cast = workspace.Cast
	kid, mom, man, girl, buddy, gma = cast.Kid, cast.Mom, cast.Man, cast.Girl, cast.Buddy, cast.Grandma
	E.dress(kid, {top = "hoodie", color = C(70, 170, 90), accent = C(255, 255, 255), mark = "star", bottom = "jeans"})
	E.dress(mom, {top = "cardigan", color = C(120, 90, 190), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(man, {top = "shirt", color = C(40, 40, 50), tie = C(200, 40, 50), bottom = "slacks", bcolor = C(30, 30, 40), shoes = C(20, 20, 20)})
	E.dress(girl, {top = "tee", color = C(250, 190, 60), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(60, 90, 160)})
	E.dress(buddy, {top = "tee", color = C(220, 60, 60), mark = "stripe", accent = C(255, 255, 255), bottom = "jeans"})
	E.dress(gma, {top = "cardigan", color = C(150, 100, 170), bottom = "skirt", bcolor = C(80, 70, 110), shoes = C(90, 60, 50)})
	EP.castList = {kid, mom, man, girl, buddy, gma}
	grade = game.Lighting:FindFirstChild("Grade"); if grade then gradeOrig = {grade.Saturation, grade.TintColor, grade.Brightness} end
	local diary = home:FindFirstChild("Diary"); if diary then diary:PivotTo(CFrame.new(0, -300, 0)) end
	for _, n in ipairs({"Tank", "Chute", "Clouds"}) do local m = workspace:FindFirstChild(n); if m then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	for _, c in ipairs(EP.castList) do LB[c] = label(c, "🍀 50", C(110, 235, 110)) end
	-- props
	P.birds = {bird(C(240, 240, 245)), bird(C(120, 120, 130)), bird(C(90, 140, 220))}
	P.banana = part(V(0.9, 0.12, 0.35), C(250, 220, 60), nil, nil)
	local um = Instance.new("Model"); um.Name = "Umbrella"; P.umb = um
	local can = part(V(4.2, 1.6, 4.2), C(60, 90, 200), Enum.Material.Fabric, Enum.PartType.Ball, um); can.CFrame = CFrame.new(0, 2.6, 0); um.PrimaryPart = can
	local stick = part(V(0.12, 2.8, 0.12), C(40, 40, 40), nil, nil, um); stick.CFrame = CFrame.new(0, 1.2, 0)
	um.Parent = workspace
	P.bolt = Instance.new("Model"); P.bolt.Name = "Bolt"
	local pts = {V(0, 40, 0), V(1.5, 30, 0.5), V(-1, 22, -0.5), V(1.2, 14, 0.3), V(-0.6, 7, 0), V(0, 3.4, 0)}
	for i = 1, #pts - 1 do local a, b = pts[i], pts[i + 1]; local s = part(V(0.35, 0.35, (b - a).Magnitude), C(255, 250, 170), Enum.Material.Neon, nil, P.bolt); s.CFrame = CFrame.lookAt((a + b) / 2, b) end
	P.bolt.PrimaryPart = P.bolt:GetChildren()[1]; P.bolt.Parent = workspace
	P.hat = part(V(1.0, 1.1, 1.0), C(20, 20, 24), nil, Enum.PartType.Cylinder)
	P.brim = part(V(0.08, 1.6, 1.6), C(20, 20, 24), nil, Enum.PartType.Cylinder)
	P.fry = part(V(0.14, 0.14, 1.0), C(250, 200, 60))
	-- fire on the hospital (House6)
	P.fire = {}
	for i, off in ipairs({V(-6, 12, 21.2), V(0, 15, 24), V(6, 12, 21.2), V(-3, 8, 21.2), V(4, 9, 21.2)}) do
		local fp = part(V(2, 2, 2), C(0, 0, 0)); fp.Transparency = 1
		local f = Instance.new("Fire"); f.Size = 25; f.Heat = 20; f.Color = C(255, 140, 30); f.SecondaryColor = C(255, 50, 0); f.Parent = fp
		local sm = Instance.new("Smoke"); sm.Opacity = 0.25; sm.RiseVelocity = 6; sm.Size = 6; sm.Color = C(80, 80, 80); sm.Parent = fp
		P.fire[i] = {p = fp, off = V(0.8, 0, 0) + off}
	end
	P.coins = {}
	for i = 1, 5 do local cn = part(V(0.15, 0.8, 0.8), C(255, 200, 40), Enum.Material.Metal, Enum.PartType.Cylinder); cn.Reflectance = 0.2; P.coins[i] = cn end
	popPart = part(V(1, 1, 1), C(0, 0, 0)); popPart.Transparency = 1
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.5, 1.0); popEm.Speed = NumberRange.new(5, 11)
	popEm.SpreadAngle = Vector2.new(180, 180); popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(255, 230, 90), C(120, 255, 140)); popEm.LightEmission = 0.8; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	local function pop(c, n, dy) return function() popPart.Position = E.head(c) + V(0, dy or 2.4, 0); popEm:Emit(n or 20) end end
	E.at(6.9, pop(kid, 15)); E.at(10.4, pop(kid, 25, 1.5)); E.at(11.6, pop(kid, 25, 1.5))
	E.at(32.64, pop(kid, 20)); E.at(33.36, pop(kid, 25)); E.at(34.84, pop(kid, 70)); E.at(35.3, pop(kid, 50, 1))
end

EP.anims = {"idle", "wave", "laugh", "joy", "sad", "walk", "sit", "carry"}
EP.clock = {{0, 14}, {9.9, 14}, {9.91, 19.5}, {12.59, 19.5}, {12.6, 14}, {39, 15}}

local function E_smooth(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
local function kidNum(t)
	if t < 1.8 then return -999 end
	if t < 4.88 then return 0 end
	if t < 6.9 then return -math.floor(999 * E_smooth((t - 4.88) / 2.0)) end
	if t < 31.36 then return -999 end
	if t < 32.64 then return L(-999, 0, S(t, 31.5, 32.64)) end
	if t < 33.36 then return 0 end
	if t < 34.84 then return t < 34.2 and 500 or L(500, 999, S(t, 34.2, 34.84)) end
	return 999
end

function EP.update(E, t)
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	E.scale(kid, (t >= 23.67 and t < 27.0) and 0.38 or 0.88); E.scale(mom, 1.0); E.scale(man, 1.05); E.scale(girl, 0.85); E.scale(buddy, 0.88); E.scale(gma, 0.92)
	local fb = (t >= 19.15 and t < 27.0)
	if grade and gradeOrig then
		grade.Saturation = fb and -0.5 or gradeOrig[1]; grade.TintColor = fb and C(255, 228, 185) or gradeOrig[2]
		local flash = (t >= 10.4 and t < 10.55) or (t >= 11.6 and t < 11.75)
		grade.Brightness = flash and 0.5 or gradeOrig[3]
	end
	if t < 10.4 or t >= 12.6 then E.skin(kid, C(250, 214, 178)) end
	for _, b in ipairs(P.birds) do hide(b); b.Fry.Transparency = 1 end
	for _, k in ipairs({"banana", "umb", "bolt", "hat", "brim", "fry"}) do hide(P[k]) end
	for _, f in ipairs(P.fire) do f.p.CFrame = CFrame.new(0, -300, 0); f.p.Fire.Enabled = false; f.p.Smoke.Enabled = false end
	for _, cn in ipairs(P.coins) do hide(cn) end
	for c, o in pairs(LB) do o.gui.Enabled = true end
	setNum(LB[kid], kidNum(t)); setNum(LB[girl], 50); setNum(LB[buddy], 50); setNum(LB[man], t < 12.6 and 64 or 100); setNum(LB[mom], 71); setNum(LB[gma], 88)
	local function hat() local h = man.ClassicHead; local s = h.Size
		P.hat.Size = V(s.Y * 0.9, s.X * 0.62, s.X * 0.62); P.hat.CFrame = h.CFrame * CFrame.new(0, s.Y * 0.95, 0) * CFrame.Angles(0, 0, math.rad(90))
		P.brim.Size = V(0.08, s.X * 1.0, s.X * 1.0); P.brim.CFrame = h.CFrame * CFrame.new(0, s.Y * 0.55, 0) * CFrame.Angles(0, 0, math.rad(90)) end
	local function birdsAround(center, rad, fries)
		for i, b in ipairs(P.birds) do
			local a = t * 2.6 + i * 2.1
			local pos = center + V(math.cos(a) * rad, 0.4 + math.sin(t * 7 + i) * 0.25, math.sin(a) * rad)
			b:PivotTo(CFrame.lookAt(pos, pos + V(-math.sin(a), 0, math.cos(a))))
			local fl = math.sin(t * 30 + i) * 0.5
			b.W1.CFrame = b.Body.CFrame * CFrame.new(0.55, 0.1, 0) * CFrame.Angles(0, 0, fl); b.W2.CFrame = b.Body.CFrame * CFrame.new(-0.55, 0.1, 0) * CFrame.Angles(0, 0, -fl)
			b.Fry.Transparency = fries and 0 or 1
		end
	end

	if t < 7.12 then -- the street
		E.place(man, -5, 0.8, 11, 0); E.play(man, "idle"); E.face(man, "happy")
		E.place(girl, -1.5, 0.8, 11, 0); E.play(girl, (t >= 2.72 and t < 4.24) and "wave" or "idle"); E.face(girl, "happy")
		E.place(buddy, 1.5, 0.8, 11, 0); E.play(buddy, (t >= 2.72 and t < 4.24) and "joy" or "idle"); E.face(buddy, "smile")
		E.place(kid, 5, 0.8, 11, 0); E.play(kid, t < 4.24 and "idle" or "sad"); E.face(kid, t < 6.9 and "nervous" or "shocked")
	elseif t < 8.48 then -- birds picked me
		E.place(kid, 5, 0.8, 11, 0); E.play(kid, "sad"); E.face(kid, "angry")
		birdsAround(E.head(kid) + V(0, 0.9, 0), 1.3, false)
	elseif t < 9.92 then -- banana peel
		local u = S(t, 8.85, 9.3)
		E.place(kid, 5, 0.8, 11, 0); E.play(kid, "idle"); E.face(kid, u > 0 and "shocked" or "nervous")
		local r = kid.HumanoidRootPart
		r.CFrame = r.CFrame * CFrame.new(0, -u * 1.0, 0) * CFrame.Angles(math.rad(u * 80), 0, 0)
		P.banana.CFrame = CFrame.new(5, 0.87, 10.3 + u * -0.8) * CFrame.Angles(0, math.rad(30 + u * 200), 0)
	elseif t < 12.6 then -- lightning hits umbrella, twice
		E.place(kid, 5, 0.8, 11, 0); E.play(kid, "idle"); E.face(kid, t < 10.4 and "neutral" or "shocked")
		local hp = kid.RightHand.Position
		P.umb:PivotTo(CFrame.new(hp + V(0, -0.2, 0)))
		if (t >= 10.4 and t < 10.6) or (t >= 11.6 and t < 11.8) then P.bolt:PivotTo(CFrame.new(hp + V(0, 2.6, 0)) * CFrame.new(0, 18.5, 0)) end
		if t >= 10.4 then E.skin(kid, t >= 11.6 and C(70, 60, 55) or C(150, 130, 110)) end
	elseif t < 19.15 then -- the mayor
		E.place(kid, DX, 0.3, -20.2, 180); E.play(kid, "idle"); E.face(kid, t < 17.12 and "neutral" or "shocked")
		E.place(man, DX + 2.4, 0.3, -17.6, E.yawTo(DX + 2.4, -17.6, DX + 1.2, -12.0)); E.play(man, t < 14.64 and "wave" or "idle"); E.face(man, "neutral")
		hat()
	elseif t < 23.67 then -- flashback: hospital fire, nobody hurt
		for _, f in ipairs(P.fire) do f.p.CFrame = CFrame.new(f.off); f.p.Fire.Enabled = true; f.p.Smoke.Enabled = true end
		E.place(man, -3.2, 0.8, 15, 0); E.play(man, "idle"); E.face(man, "shocked")
		E.place(gma, -0.8, 0.8, 15.5, 0); E.play(gma, "idle"); E.face(gma, "shocked")
		E.place(mom, 1.8, 0.8, 15, 0); E.play(mom, "carry"); E.face(mom, "scared")
		E.place(girl, 4.3, 0.8, 15.5, 0); E.play(girl, "idle"); E.face(girl, "shocked")
		E.place(buddy, 6.5, 0.8, 15, 0); E.play(buddy, "idle"); E.face(buddy, "shocked")
		hat()
	elseif t < 27.0 then -- a newborn baby took all the bad luck
		E.place(mom, 1.8, 0.8, 15, 0); E.play(mom, "carry"); E.face(mom, "cry")
		local hp = (mom.RightHand.Position + mom.LeftHand.Position) / 2
		E.place(kid, 0, 0, 0, 0)
		kid.HumanoidRootPart.CFrame = CFrame.new(hp + V(0, 0.05, -0.55)) * mom.HumanoidRootPart.CFrame.Rotation * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(0, 0, math.rad(80))
		E.play(kid, "idle"); E.face(kid, "sleepy")
		LB[mom].gui.Enabled = false
		setNum(LB[kid], -math.floor(999 * E_smooth(S(t, 24.8, 26.6))))
	elseif t < 31.36 then -- the whole town lines up, one lucky coin each
		E.place(kid, DX, 0.3, -20.2, 180); E.play(kid, "idle"); E.face(kid, t < 29.7 and "shocked" or "happy")
		local line = {man, mom, gma, girl, buddy}
		for i, c in ipairs(line) do
			local x, z = DX + 1.6 + (i - 1) * 1.7, -18.4 + (i - 1) * 1.0
			E.place(c, x, 0.3, z, E.yawTo(x, z, DX, -20.2)); E.play(c, "idle"); E.face(c, "smile")
			local t0 = 29.7 + (i - 1) * 0.3
			if t >= t0 and t < t0 + 0.6 then
				local u = (t - t0) / 0.6
				local a = c.RightHand.Position; local b = E.head(kid) + V(0, 0.4, 0)
				P.coins[i].CFrame = CFrame.new(a:Lerp(b, u) + V(0, math.sin(u * math.pi) * 1.6, 0)) * CFrame.Angles(0, t * 8, math.rad(90))
			end
		end
		hat()
	elseif t < 35.9 then -- the number spun
		E.place(kid, DX, 0.3, -20.2, 180); E.play(kid, t < 34.84 and "idle" or "joy"); E.face(kid, t < 34.84 and "shocked" or "laugh")
	else -- birds bring me french fries
		E.place(kid, 5, 0.8, 11, 0); E.play(kid, "laugh"); E.face(kid, "happy")
		birdsAround(E.head(kid) + V(0, 0.9, 0), 1.5, true)
		P.fry.CFrame = CFrame.new(kid.RightHand.Position + V(0, 0.3, 0)) * CFrame.Angles(math.rad(70), 0, 0)
	end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	EP.shots = {
		{0.00, 1.80, E.CU(kid, 2.8, 0, 0.35), E.CU(kid, 2.3, 0, 0.35), E.H(kid, 0.9), E.H(kid, 0.9), 46, true},
		{1.80, 2.72, V(-1.0, 5.0, 1.5), V(0.0, 4.8, 2.5), V(0, 3.4, 11), V(0.3, 3.4, 11), 60},
		{2.72, 4.24, V(0, 4.1, 5.0), V(0, 4.0, 5.8), V(0, 3.4, 11), V(0, 3.5, 11), 50},
		{4.24, 7.12, E.CU(kid, 2.6, 0, 0.3), E.CU(kid, 2.0, 0, 0.3), E.H(kid, 0.9), E.H(kid, 0.9), 44, true},
		{7.12, 8.48, E.CU(kid, 3.2, 0.4, 0.4), E.CU(kid, 2.7, 0.4, 0.4), E.H(kid, 0.8), E.H(kid, 0.8), 50, true},
		{8.48, 9.92, V(6.5, 3.4, 4.5), V(6.8, 3.2, 5.2), V(5, 1.9, 11), V(5, 1.7, 11), 52},
		{9.92, 12.60, V(5, 4.4, 2.6), V(5, 4.3, 3.6), V(5, 4.4, 11), V(5, 4.4, 11), 58},
		{12.60, 14.64, V(-25.2, 4.8, -11.4), V(-25.5, 4.6, -12.6), V(-26.2, 3.4, -18.8), V(-26.2, 3.4, -18.8), 52},
		{14.64, 17.12, V(-24.3, 4.6, -13.0), V(-24.5, 4.5, -13.8), E.H(man, 0.6), E.H(man, 0.6), 46, true},
		{17.12, 19.15, V(-27.9, 4.0, -15.6), V(-27.8, 3.9, -16.4), E.H(kid, 0.4), E.H(kid, 0.4), 44, true},
		{19.15, 23.67, V(1.6, 4.6, 6.0), V(1.6, 4.8, 7.6), V(1.6, 6.5, 21), V(1.6, 6.0, 21), 64},
		{23.67, 27.00, E.CU(mom, 3.2, 0.3, 0.0), E.CU(mom, 2.7, 0.3, 0.0), E.H(mom, -0.6), E.H(mom, -0.6), 48, true},
		{27.00, 31.36, V(-31.5, 5.0, -11.0), V(-31.0, 4.8, -12.0), V(-24.5, 3.2, -18.0), V(-25.0, 3.2, -18.4), 56},
		{31.36, 35.90, E.CU(kid, 2.7, 0, 0.35), E.CU(kid, 2.0, 0, 0.35), E.H(kid, 1.0), E.H(kid, 1.0), 44, true},
		{35.90, 38.20, E.CU(kid, 3.4, 0.3, 0.4), E.CU(kid, 2.8, 0.3, 0.4), E.H(kid, 0.7), E.H(kid, 0.7), 50, true},
	}
end

return EP
