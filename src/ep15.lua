-- EP15: In this town, when you hug someone, you swap ages. voice 20.1 s
local EP = {duration = 21.8, fadeIn = 0.03}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl, gma, bro
local P = {}
local popPart, popEm, puffEm
local SY, RY = 0.8, 0.5
local KX, KZ = 0.8, 12.2      -- main spot on the sidewalk in front of the kid's house
local DX, DZ = -14, 12.0      -- the neighbours' demo spot
local GREY = C(205, 205, 210)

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
local function label(text, col, frac, stroke)
	local p = part(V(5, 2, 0.05), C(0, 0, 0)); p.Transparency = 1
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.LightInfluence = 0
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; sg.CanvasSize = Vector2.new(500, 200); sg.Parent = p
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Font = Enum.Font.FredokaOne; l.TextScaled = true
	l.TextColor3 = col; l.TextStrokeTransparency = 1; l.Text = text; l.Parent = sg
	local st = Instance.new("UIStroke"); st.Thickness = 10; st.Color = stroke or C(20, 20, 30); st.Parent = l
	return {p = p, lab = l, frac = frac}
end
local function show(lb, pos, on, text, scale)
	if not on then lb.p.CFrame = CFrame.new(0, -300, 0); return end
	if text then lb.lab.Text = text end
	local cam = workspace.CurrentCamera
	local w = lb.frac * (scale or 1) * (pos - cam.CFrame.Position).Magnitude * math.tan(math.rad(cam.FieldOfView / 2)) * 1.12
	lb.p.Size = V(w, w * 0.4, 0.05)
	pos = pos + (cam.CFrame.Position - pos).Unit * 1.0
	lb.p.CFrame = CFrame.lookAt(pos, pos - cam.CFrame.LookVector)
end
local function above(c, dy) return c.ClassicHead.Position + V(0, (dy or 1.3) * c:GetScale(), 0) end

local hairOrig = {}
local function hairOf(c) local t = {}; for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") and d.Name == "Hair" then table.insert(t, d) end end; return t end
local function setOld(c, old)
	for _, h in ipairs(hairOf(c)) do hairOrig[h] = hairOrig[h] or h.Color; h.Color = old and GREY or hairOrig[h] end
end

function EP.setup(E)
	local cast = workspace.Cast
	kid, mom, man, girl, gma = cast.Kid, cast.Mom, cast.Man, cast.Girl, cast.Grandma
	local old = cast:FindFirstChild("LilBro"); if old then old:Destroy() end
	bro = kid:Clone(); bro.Name = "LilBro"; bro.Parent = cast
	E.dress(kid, {top = "hoodie", color = C(240, 60, 70), accent = C(255, 255, 255), mark = "star", bottom = "jeans"})
	E.dress(bro, {top = "tee", color = C(120, 200, 255), mark = "heart", accent = C(255, 120, 160), bottom = "shorts", bcolor = C(250, 250, 250)})
	E.dress(gma, {top = "sweater", color = C(220, 110, 150), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(90, 80, 110), shoes = C(80, 50, 50)})
	E.dress(mom, {top = "sweater", color = C(150, 90, 200), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(man, {top = "shirt", color = C(90, 170, 220), tie = C(40, 40, 90), bottom = "slacks", bcolor = C(70, 70, 80), shoes = C(40, 30, 30)})
	E.dress(girl, {top = "tee", color = C(255, 205, 60), mark = "star", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(60, 90, 160)})
	EP.castList = {kid, mom, man, girl, gma, bro}
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and ({Tank = 1, Chute = 1, Clouds = 1, Umbrella = 1, Bolt = 1, Bird = 1, Under = 1, Ep4 = 1, Ep7 = 1, Ep8 = 1, Ep9 = 1, Ep12 = 1, Ep13 = 1, Ep14 = 1})[m.Name] then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	for _, p in ipairs(workspace.Town.Props:GetDescendants()) do
		if p:IsA("BasePart") and math.abs(p.Position.Z - 12.8) < 0.6 and (math.abs(p.Position.X - KX) < 7 or math.abs(p.Position.X - DX) < 6) then p.CFrame = p.CFrame + V(0, -300, 0) end
	end
	local oldw = workspace:FindFirstChild("Ep15"); if oldw then oldw:Destroy() end
	local w = Instance.new("Model"); w.Name = "Ep15"; w.Parent = workspace
	-- skateboard
	local sb = Instance.new("Model"); sb.Name = "Board"; sb.Parent = w
	local deck = part(V(2.6, 0.16, 0.9), C(255, 90, 60), nil, nil, sb)
	local grip = part(V(2.5, 0.02, 0.86), C(30, 30, 35), nil, nil, sb); grip.CFrame = deck.CFrame * CFrame.new(0, 0.09, 0)
	for _, o in ipairs({{0.85, 0.35}, {0.85, -0.35}, {-0.85, 0.35}, {-0.85, -0.35}}) do
		local wh = part(V(0.22, 0.3, 0.3), C(255, 230, 80), nil, Enum.PartType.Cylinder, sb); wh.CFrame = deck.CFrame * CFrame.new(o[1], -0.2, o[2]) * CFrame.Angles(0, math.pi / 2, 0)
	end
	sb.PrimaryPart = deck; P.board = sb
	-- canes and a beard
	local function cane() local m = Instance.new("Model"); m.Parent = w
		local s = part(V(0.14, 3.0, 0.14), C(120, 75, 40), Enum.Material.Wood, nil, m)
		local hk = part(V(0.14, 0.14, 0.6), C(120, 75, 40), Enum.Material.Wood, nil, m); hk.CFrame = s.CFrame * CFrame.new(0, 1.45, -0.25)
		m.PrimaryPart = s; return m end
	P.cane, P.cane2 = cane(), cane()
	P.beard = part(V(1.0, 0.7, 0.3), GREY, nil, nil, w)
	P.diaper = part(V(1.0, 0.5, 0.6), C(255, 255, 255), nil, nil, w)
	-- labels
	P.ageA = label("80", C(255, 255, 255), 0.75); P.ageB = label("8", C(255, 255, 255), 0.75)
	P.zz = label("Zzz", C(170, 200, 255), 0.55)
	P.ow = label("OUCH!", C(255, 90, 90), 0.55)
	-- poof
	popPart = part(V(1, 1, 1), C(0, 0, 0), nil, nil, w); popPart.Transparency = 1
	puffEm = Instance.new("ParticleEmitter"); puffEm.Rate = 0; puffEm.Lifetime = NumberRange.new(0.5, 0.9); puffEm.Speed = NumberRange.new(4, 9)
	puffEm.SpreadAngle = Vector2.new(180, 180); puffEm.Drag = 3
	puffEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(0.4, 2.6), NumberSequenceKeypoint.new(1, 3.2)})
	puffEm.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
	puffEm.Color = ColorSequence.new(C(255, 255, 255)); puffEm.Texture = "rbxasset://textures/particles/smoke_main.dds"; puffEm.Parent = popPart
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.4, 0.8); popEm.Speed = NumberRange.new(8, 14)
	popEm.SpreadAngle = Vector2.new(180, 180); popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(255, 230, 120), C(255, 255, 255)); popEm.LightEmission = 0.8; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	local function poof(pos) return function() popPart.Position = pos; puffEm:Emit(40); popEm:Emit(40) end end
	E.at(2.4, poof(V(DX, SY + 2.6, DZ)))
	E.at(4.1, poof(V(KX, SY + 2.6, KZ)))
	E.at(16.12, poof(V(KX, SY + 1.8, KZ)))
end

EP.anims = {"idle", "joy", "laugh", "sad", "wave", "carry", "gwalk"}
EP.clock = {{0, 14.5}, {30, 14.5}}
function EP.shake(t)
	local function k(a, s) return (t >= a and t < a + 0.3) and s * (1 - (t - a) / 0.3) or 0 end
	return math.max(k(2.4, 0.2), k(4.1, 0.25), k(10.7, 0.15), k(16.12, 0.4), k(19.4, 0.2))
end

-- grandma (age 8) skating along the sidewalk, flipping the board now and then
local function skate(E, t, t0, x0, z, dir)
	local x = x0 + dir * 7 * (t - t0)
	local ph = (t - t0) % 1.6
	local air = ph < 0.6 and math.sin(ph / 0.6 * math.pi) * 1.4 or 0
	local flip = ph < 0.6 and (ph / 0.6) * math.pi * 2 or 0
	local yaw = dir > 0 and -90 or 90
	P.board:PivotTo(CFrame.new(x, SY + 0.32 + air * 0.8, z) * CFrame.Angles(0, math.rad(yaw + 90), 0) * CFrame.Angles(flip, 0, 0))
	E.place(gma, x, SY + 0.4 + air, z, yaw); E.play(gma, "joy"); E.face(gma, "laugh")
	return x
end
local function holdCane(c, cane)
	local h = c.RightHand
	local s = c:GetScale()
	cane:ScaleTo(math.max(0.3, s))
	cane:PivotTo(CFrame.new(h.Position + V(0, -1.4 * s, 0)) * (c.HumanoidRootPart.CFrame - c.HumanoidRootPart.Position) * CFrame.new(0, 0, -0.2))
end

function EP.update(E, t)
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	hide(P.board); hide(P.cane); hide(P.cane2); hide(P.beard); hide(P.diaper)
	show(P.ageA, nil, false); show(P.ageB, nil, false); show(P.zz, nil, false); show(P.ow, nil, false)
	E.scale(mom, 1.0); E.scale(man, 1.0); E.scale(girl, 0.85)
	local kidOld = t >= 4.1 and t < 16.12
	local kidBaby = t >= 16.12
	local gmaYoung = t >= 4.1 or t < 1.04
	local broOld = t >= 16.12
	E.scale(kid, kidBaby and 0.42 or (kidOld and 0.95 or 0.88))
	E.scale(gma, gmaYoung and 0.55 or 0.95)
	E.scale(bro, 0.42)
	setOld(kid, kidOld and not kidBaby); setOld(bro, broOld)

	if t < 1.04 then -- HOOK: tiny grandma kickflips past old hunched kid
		E.scale(kid, 0.95); setOld(kid, true)
		E.place(kid, KX, SY, KZ + 1.2, 0); E.play(kid, "sad"); E.face(kid, "sleepy"); holdCane(kid, P.cane)
		skate(E, t, 0, KX - 5, KZ - 1.0, 1)
		return
	end
	if t < 3.6 then -- the rule: a hug swaps ages
		local swapped = t >= 2.4
		E.scale(man, swapped and 0.45 or 1.0); E.scale(girl, swapped and 1.08 or 0.85)
		local u = sm(S(t, 1.3, 2.2))
		E.place(man, DX - L(1.6, 0.75, u), SY, DZ, -90); E.place(girl, DX + L(1.6, 0.75, u), SY, DZ, 90)
		E.play(man, u > 0.5 and not swapped and "carry" or (swapped and "joy" or "idle")); E.play(girl, u > 0.5 and not swapped and "carry" or (swapped and "sad" or "idle"))
		E.face(man, swapped and "laugh" or "smile"); E.face(girl, swapped and "shocked" or "smile")
		if swapped then setOld(girl, true) else setOld(girl, false) end
		show(P.ageA, above(man, 1.2), true, swapped and "7" or "41", swapped and 1 + 0.3 * (1 - S(t, 2.4, 2.7)) or 1)
		show(P.ageB, above(girl, 1.2), true, swapped and "41" or "7", swapped and 1 + 0.3 * (1 - S(t, 2.4, 2.7)) or 1)
		return
	end
	setOld(girl, false)
	if t < 5.04 then -- I hugged Grandma
		local u = sm(S(t, 3.6, 3.95))
		E.place(kid, KX - L(1.8, 0.7, u), SY, KZ, -90); E.place(gma, KX + L(1.8, 0.7, u), SY, KZ, 90)
		local swapped = t >= 4.1
		E.play(kid, swapped and "sad" or "carry"); E.play(gma, swapped and "joy" or "carry")
		E.face(kid, swapped and "shocked" or "happy"); E.face(gma, swapped and "laugh" or "happy")
		if swapped then holdCane(kid, P.cane) end
		return
	end
	if t < 6.24 then -- now I'm eighty
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "sad"); E.face(kid, "nervous"); holdCane(kid, P.cane)
		show(P.ageA, above(kid, 1.2), true, "80", 1 + 0.3 * (1 - S(t, 5.6, 5.9)))
		return
	end
	if t < 7.6 then -- and she's eight
		E.place(gma, KX + 1.2, SY, KZ, 0); E.play(gma, "joy"); E.face(gma, "laugh")
		show(P.ageB, above(gma, 1.3), true, "8", 1 + 0.3 * (1 - S(t, 6.8, 7.1)))
		return
	end
	if t < 9.36 then -- kickflips
		skate(E, t, 7.6, KX - 7, KZ - 1.0, 1)
		E.place(kid, KX + 2.5, SY, KZ + 2.0, 20); E.play(kid, "sad"); E.face(kid, "neutral"); holdCane(kid, P.cane)
		return
	end
	if t < 11.83 then -- I need a nap. My back hurts.
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "sad"); holdCane(kid, P.cane)
		E.face(kid, t < 10.6 and "sleepy" or "nervous")
		if t < 10.44 then show(P.zz, above(kid, 1.4) + V(0, math.sin(t * 3) * 0.2, 0), true) end
		if t >= 10.68 then show(P.ow, above(kid, 1.4), true, "OUCH!", 1 + 0.3 * (1 - S(t, 10.68, 11.0))) end
		return
	end
	if t < 14.28 then -- nobody wants to hug an old man
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "carry"); E.face(kid, "sad"); holdCane(kid, P.cane)
		local u = S(t, 12.2, 14.28)
		for i, c in ipairs({mom, man, girl}) do
			local x0 = KX + (i - 2) * 2.4
			local run = u * 14
			E.place(c, x0 + (i - 2) * run * 0.5, SY, KZ - 3.2 - run, 180); E.play(c, u > 0 and "gwalk" or "idle", 0.1, 2.4)
			E.face(c, u > 0 and "scared" or "neutral")
		end
		return
	end
	if t < 16.12 then -- except my baby brother
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "sad"); E.face(kid, t < 15.2 and "sad" or "happy"); holdCane(kid, P.cane)
		local u = sm(S(t, 14.3, 15.8))
		E.place(bro, KX, SY, KZ - L(3.4, 1.1, u), 180); E.play(bro, "carry"); E.face(bro, "happy")
		return
	end
	if t < 18.09 then -- now I'm one year old again
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "joy"); E.face(kid, "laugh")
		P.diaper.Size = V(1.0, 0.45, 0.55) * kid:GetScale() * 2.05; P.diaper.CFrame = kid.LowerTorso.CFrame
		show(P.ageA, above(kid, 1.4), true, "1", 1 + 0.3 * (1 - S(t, 16.72, 17.0)))
		return
	end
	-- and HE has my back pain
	E.place(bro, KX, SY, KZ, 0); E.play(bro, "sad"); E.face(bro, t < 19.4 and "nervous" or "sleepy"); holdCane(bro, P.cane2)
	local s = bro:GetScale(); P.beard.Size = V(0.75, 0.32, 0.12) * s * 2; P.beard.CFrame = bro.ClassicHead.CFrame * CFrame.new(0, -0.42 * s * 2, -0.27 * s * 2)
	show(P.ageB, above(bro, 1.5), true, "80", 1 + 0.3 * (1 - S(t, 18.6, 18.9)))
	if t >= 19.4 then show(P.ow, above(bro, 2.4), true, "OUCH!", 1 + 0.3 * (1 - S(t, 19.4, 19.7))) end
	if t > 20.2 then skate(E, t, 20.2, KX - 8, KZ + 2.4, 1) end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	EP.shots = {
		{0.00, 1.04, V(KX + 2.4, 2.0, KZ - 7.6), V(KX + 2.0, 2.1, KZ - 7.0), V(KX - 0.6, 3.0, KZ), V(KX + 0.4, 3.0, KZ), 60, false, 5},
		{1.04, 3.60, V(DX, 4.4, DZ - 9.8), V(DX, 4.3, DZ - 8.8), V(DX, 3.7, DZ), V(DX, 3.6, DZ), 52},
		{3.60, 5.04, V(KX, 4.2, KZ - 8.8), V(KX, 4.1, KZ - 7.8), V(KX, 3.6, KZ), V(KX, 3.6, KZ), 52},
		{5.04, 6.24, V(KX + 0.3, 4.8, KZ - 7.0), V(KX + 0.2, 4.8, KZ - 6.2), V(KX, 4.4, KZ), V(KX, 4.5, KZ), 54},
		{6.24, 7.60, V(KX + 1.2, 3.0, KZ - 5.6), V(KX + 1.2, 2.9, KZ - 4.8), V(KX + 1.2, 2.6, KZ), V(KX + 1.2, 2.7, KZ), 54},
		{7.60, 9.36, function() return V(gma.HumanoidRootPart.Position.X + 3.2, 2.2, KZ - 6.6) end, function() return V(gma.HumanoidRootPart.Position.X + 3.2, 2.2, KZ - 6.6) end, function() return gma.HumanoidRootPart.Position + V(0.6, 0.8, 0) end, function() return gma.HumanoidRootPart.Position + V(0.6, 0.8, 0) end, 58, true, 4},
		{9.36, 11.83, V(KX + 0.3, 4.6, KZ - 7.6), V(KX + 0.2, 4.5, KZ - 6.8), V(KX, 4.0, KZ), V(KX, 4.1, KZ), 54},
		{11.83, 14.28, V(KX + 1.4, 6.4, KZ + 6.6), V(KX + 1.3, 6.6, KZ + 7.0), V(KX, 2.6, KZ - 6), V(KX, 2.4, KZ - 9), 60},
		{14.28, 16.12, V(KX + 3.6, 3.0, KZ - 6.6), V(KX + 3.2, 2.9, KZ - 6.0), V(KX, 2.6, KZ - 1.4), V(KX, 2.8, KZ - 1.0), 56},
		{16.12, 18.09, V(KX, 2.4, KZ - 5.0), V(KX, 2.3, KZ - 4.4), V(KX, 1.9, KZ), V(KX, 1.9, KZ), 52, false, -3},
		{18.09, 21.80, V(KX, 2.5, KZ - 5.0), V(KX, 2.7, KZ - 6.0), V(KX, 2.1, KZ), V(KX, 2.4, KZ), 54},
	}
end

return EP
