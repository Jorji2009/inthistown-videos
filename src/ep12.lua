-- EP12: In this town, every time you say no, your neck gets longer. 23.2 s
local EP = {duration = 25.0, fadeIn = 0.03}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl
local P = {}
local popPart, popEm, cloudEm
local SY, RY = 0.8, 0.5
local MX, MZ = -5.5, 11.8 -- mom on the sidewalk
local KX, KZ = -5.5, 7.6   -- kid on the road facing her

local function far(c) c.HumanoidRootPart.CFrame = CFrame.new(0, -300, 0) end
local function L(a, b, u) return a + (b - a) * math.clamp(u, 0, 1) end
local function S(t, a, b) return math.clamp((t - a) / (b - a), 0, 1) end
local function sm(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
local function pop(u) u = math.clamp(u, 0, 1); return 1 - (1 - u) ^ 3 end
local function hide(p) if p:IsA("Model") then p:PivotTo(CFrame.new(0, -300, 0)) else p.CFrame = CFrame.new(0, -300, 0) end end
local function part(sz, col, mat, shape, parent)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p.Size = sz; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent or workspace; return p
end

-- neck stretch: move the torso's neck attachment up and draw a skin-coloured neck between
local necks = {}
local function setNeck(c, len)
	local att = c.UpperTorso:FindFirstChild("NeckRigAttachment")
	local n = necks[c]
	if not n then
		n = {orig = att.Position, part = part(V(0.6, 1, 0.6), c.ClassicHead.Color, nil, Enum.PartType.Cylinder, workspace:FindFirstChild("Ep12"))}
		necks[c] = n
	end
	att.Position = n.orig + V(0, len, 0)
	if len < 0.05 then hide(n.part); return end
	local base = c.UpperTorso.CFrame * CFrame.new(n.orig)
	-- the head is moved by the rig solver and can trail the target; size the neck from where the head really is
	local hy = base:PointToObjectSpace(c.ClassicHead.Position).Y
	if n.last and math.abs(n.last - len) < 1e-3 then n.k = hy - len end
	n.last = len
	if n.k then len = math.max(0.05, hy - n.k) end
	local top = c.UpperTorso.CFrame * CFrame.new(n.orig + V(0, len, 0))
	local s = c:GetScale()
	n.part.Size = V(len + 0.3, 0.75 * s, 0.75 * s)
	n.part.CFrame = CFrame.new((base.Position + top.Position) / 2) * (base - base.Position) * CFrame.Angles(0, 0, math.pi / 2)
end

-- BillboardGuis don't show up in Studio captures, so labels are camera-facing parts with a SurfaceGui
local function label(_, text, col, size)
	local p = part(V(4, 2, 0.05), C(0, 0, 0)); p.Transparency = 1
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.AlwaysOnTop = false; sg.LightInfluence = 0
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; sg.CanvasSize = Vector2.new(400, 200); sg.Parent = p
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Font = Enum.Font.FredokaOne; l.TextScaled = true
	l.TextColor3 = col; l.TextStrokeTransparency = 1; l.Text = text; l.Parent = sg
	local st = Instance.new("UIStroke"); st.Thickness = 10; st.Color = C(20, 20, 30); st.Parent = l
	return {p = p, lab = l, frac = size}
end
local function anchorPart() return nil end
local function show(lb, pos, on, text)
	if not on then lb.p.CFrame = CFrame.new(0, -300, 0); return end
	if text then lb.lab.Text = text end
	local cam = workspace.CurrentCamera
	local w = lb.frac * (pos - cam.CFrame.Position).Magnitude * math.tan(math.rad(cam.FieldOfView / 2)) * 1.12 -- fraction of the vertical crop's width
	lb.p.Size = V(w, w * 0.5, 0.05)
	pos = pos + (cam.CFrame.Position - pos).Unit * 1.2 -- nudge toward the camera so heads don't cover it
	lb.p.CFrame = CFrame.lookAt(pos, pos - cam.CFrame.LookVector)
end

local function buildPlane(w)
	local m = Instance.new("Model"); m.Name = "Plane"
	local body = part(V(9, 1.6, 1.6), C(245, 245, 250), nil, Enum.PartType.Cylinder, m)
	body.CFrame = CFrame.new(0, 0, 0)
	part(V(0.3, 0.3, 11), C(235, 235, 240), nil, nil, m).CFrame = CFrame.new(0.5, -0.2, 0)
	part(V(1.6, 2.2, 0.25), C(220, 50, 60), nil, nil, m).CFrame = CFrame.new(4.0, 1.1, 0)
	part(V(1.2, 0.2, 3.6), C(235, 235, 240), nil, nil, m).CFrame = CFrame.new(4.1, 0.2, 0)
	local nose = part(V(1.6, 1.6, 1.6), C(245, 245, 250), nil, Enum.PartType.Ball, m); nose.CFrame = CFrame.new(-4.5, 0, 0)
	part(V(7, 0.35, 1.65), C(220, 50, 60), nil, nil, m).CFrame = CFrame.new(0, 0, 0)
	for i = -2, 2 do part(V(0.4, 0.4, 0.1), C(120, 190, 255), Enum.Material.Neon, nil, m).CFrame = CFrame.new(i * 1.2, 0.35, -0.8) end
	m.PrimaryPart = body; m.Parent = w; return m
end

function EP.setup(E)
	local cast = workspace.Cast
	kid, mom, man, girl = cast.Kid, cast.Mom, cast.Man, cast.Girl
	E.dress(kid, {top = "hoodie", color = C(240, 60, 70), accent = C(255, 255, 255), mark = "star", bottom = "jeans"})
	E.dress(mom, {top = "sweater", color = C(150, 90, 200), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(man, {top = "shirt", color = C(90, 170, 220), tie = C(40, 40, 90), bottom = "slacks", bcolor = C(70, 70, 80), shoes = C(40, 30, 30)})
	E.dress(girl, {top = "tee", color = C(255, 200, 80), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(60, 90, 160)})
	EP.castList = {kid, mom, man, girl}
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and ({Tank = 1, Chute = 1, Clouds = 1, Umbrella = 1, Bolt = 1, Bird = 1, Under = 1, Ep4 = 1, Ep7 = 1, Ep8 = 1, Ep9 = 1})[m.Name] then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	local old = workspace:FindFirstChild("Ep12"); if old then old:Destroy() end
	local w = Instance.new("Model"); w.Name = "Ep12"; w.Parent = workspace
	-- cloud layer
	local rnd = Random.new(7)
	for i = 1, 70 do
		local cl = part(V(1, 1, 1) * rnd:NextNumber(7, 15), C(255, 255, 255), nil, Enum.PartType.Ball, w)
		cl.Position = V(rnd:NextNumber(-60, 60), rnd:NextNumber(40, 45), rnd:NextNumber(-40, 60))
	end
	P.plane = buildPlane(w)
	P.post = {}
	for _, p in ipairs(workspace.Town.Props:GetChildren()) do if p:IsA("BasePart") and p.Position.X > -24 and p.Position.X < 4 and math.abs(p.Position.Z - 12.8) < 0.4 then table.insert(P.post, {p = p, cf = p.CFrame}); p.CFrame = p.CFrame + V(0, -300, 0) end end
	P.candy = part(V(0.5, 0.5, 0.5), C(255, 80, 160), Enum.Material.Neon, Enum.PartType.Ball, w)
	P.noA = anchorPart(); P.no = label(P.noA, "NO", C(255, 60, 60), 1.0)
	P.yesA = anchorPart(); P.yes = label(P.yesA, "YES 💚", C(80, 230, 110), 1.1)
	P.askA = anchorPart(); P.ask = label(P.askA, "🍬?", C(255, 255, 255), 0.9)
	popPart = part(V(1, 1, 1), C(0, 0, 0), nil, nil, w); popPart.Transparency = 1
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.5, 1.0); popEm.Speed = NumberRange.new(8, 16)
	popEm.SpreadAngle = Vector2.new(180, 180); popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.0), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(255, 230, 120), C(255, 255, 255)); popEm.LightEmission = 0.9; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	local function burst(pos, n) return function() popPart.Position = pos; popEm:Emit(n) end end
	for _, tt in ipairs({2.7, 6.9, 8.32, 10.04}) do E.at(tt, function() local h = (tt < 3) and man.ClassicHead.Position or mom.ClassicHead.Position; popPart.Position = h; popEm:Emit(40) end) end
	E.at(18.64, function() popPart.Position = mom.ClassicHead.Position; popEm:Emit(60) end)
	E.at(21.9, burst(V(MX, 4, (MZ + KZ) / 2 + 1.5), 80))
end

EP.anims = {"idle", "wave", "laugh", "joy", "sad", "walk", "carry"}
EP.clock = {{0, 14.5}, {30, 14.5}}
function EP.shake(t)
	local function k(a, s) return (t >= a and t < a + 0.35) and s * (1 - (t - a) / 0.35) or 0 end
	return math.max(k(2.7, 0.25), k(6.9, 0.25), k(8.32, 0.3), k(10.04, 0.45), k(18.64, 0.2), k(21.2, 0.3))
end

-- mom's neck length over the story
local function momNeck(t)
	if t < 1.95 then return 52 end
	if t < 6.9 then return 1.2 end
	if t < 8.32 then return L(1.2, 6, pop(S(t, 6.9, 7.15))) end
	if t < 10.04 then return L(6, 15, pop(S(t, 8.32, 8.6))) end
	if t < 19.6 then return L(15, 46, pop(S(t, 10.04, 10.6))) end
	return L(46, 0.3, sm(S(t, 19.6, 21.2)))
end

function EP.update(E, t)
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	E.scale(kid, 0.88); E.scale(mom, 1.0); E.scale(man, 1.0); E.scale(girl, 0.85)
	hide(P.plane); hide(P.candy)
	show(P.no, nil, false); show(P.yes, nil, false); show(P.ask, nil, false)
	local nm = momNeck(t)
	if t >= 1.95 and t < 4.1 then -- rule demo: a neighbour says NO
		E.place(man, -16, SY, 11.6, 0); E.place(girl, -16, RY, 8.4, 180)
		E.play(man, "idle"); E.play(girl, "idle"); E.face(man, t < 2.7 and "neutral" or "shocked"); E.face(girl, "smile")
		setNeck(man, t < 2.7 and 0 or L(0, 4, pop(S(t, 2.7, 2.95))))
		if t > 2.0 then show(P.no, man.ClassicHead.Position + V(0, 1.5, 0), true) end
		setNeck(mom, 0)
		return
	end
	setNeck(man, 0)
	-- mom + kid on the street
	E.place(mom, MX, SY, MZ, 0); E.place(kid, KX, RY, KZ, 180)
	setNeck(mom, nm)
	local mh = mom.ClassicHead.Position
	E.play(kid, "idle"); E.play(mom, "idle")
	if t < 1.95 then -- HOOK
		E.face(mom, "smile"); E.face(kid, "shocked")
		local u = S(t, 0, 1.95)
		P.plane:PivotTo(CFrame.new(L(-40, 25, u), mh.Y + 1.5, MZ - 3) * CFrame.Angles(0, math.pi, 0))
	elseif t < 6.2 then
		E.face(mom, "angry"); E.face(kid, "nervous")
	elseif t < 10.85 then
		local items = {{6.2, 6.9, "🍬?"}, {7.52, 8.32, "🐶?"}, {9.12, 10.04, "🛏️ sleepover?"}}
		for _, it in ipairs(items) do if t >= it[1] and t < it[2] + 0.4 then show(P.ask, kid.ClassicHead.Position + V(0, 1.8, 0), true, it[3]) end end
		if t < 6.9 then P.candy.CFrame = CFrame.new(kid.RightHand.Position + V(0, 0.2, -0.3)) end
		E.face(kid, "smile"); local angry = (t > 6.88 and t < 7.6) or (t > 8.32 and t < 9.0) or t > 10.04
		E.face(mom, angry and "angry" or "neutral")
		for _, no in ipairs({6.88, 8.32, 10.04}) do if t >= no and t < no + 0.9 then show(P.no, mh + V(0, 2.4, 0), true) end end
	elseif t < 13.3 then -- above the clouds
		E.face(mom, (t % 2.2 < 0.15) and "sleepy" or "smile")
		local u = S(t, 10.85, 13.3)
		P.plane:PivotTo(CFrame.new(mh.X + L(30, -30, u), mh.Y + 2.5, mh.Z + 7))
	elseif t < 18.2 then -- the question
		E.face(kid, t < 15.6 and "neutral" or "sad"); E.face(mom, "neutral")
	elseif t < 19.6 then -- yes
		E.face(mom, "happy"); E.face(kid, "sad")
		show(P.yes, mh + V(0, 1.9, 0), true)
	else -- the neck comes down for a hug
		E.face(mom, "happy"); E.face(kid, t < 21.2 and "shocked" or "happy")
		if t > 21.2 then
			local u = sm(S(t, 21.2, 21.8))
			E.place(kid, KX, L(RY, SY, u), L(KZ, MZ - 1.6, u), 180); E.play(kid, "joy"); E.play(mom, "joy")
		end
	end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	local function momHead(dy) return function() return mom.ClassicHead.Position + V(0, dy or 0, 0) end end
	local function back(t0)
		return function()
			local hy = mom.ClassicHead.Position.Y
			local d = math.clamp(hy * 0.75, 8, 19)
			return V(MX + 2.4, 3.6 + hy * 0.12, MZ - d)
		end
	end
	local function mid() return V(MX, (2.2 + mom.ClassicHead.Position.Y) / 2 + 0.6, MZ) end
	EP.shots = {
		{0.00, 1.95, V(MX + 8, 45, MZ - 8), V(MX + 6.5, 46.5, MZ - 6.5), V(MX, 50, MZ), V(MX, 51.5, MZ), 70, false, 4},
		{1.95, 4.10, V(-15.0, 4.4, 1.8), V(-15.2, 4.6, 2.4), V(-16, 4.8, 11.6), V(-16, 7.0, 11.6), 60},
		{4.10, 6.20, V(MX + 2.6, 5.0, KZ - 3.4), V(MX + 2.3, 4.9, KZ - 2.6), V(MX, 4.3, MZ), V(MX, 4.4, MZ), 50},
		{6.20, 7.52, back(), back(), mid, mid, 56, true},
		{7.52, 9.12, back(), back(), mid, mid, 58, true, 3},
		{9.12, 10.85, back(), back(), mid, momHead(-2), 64, true, -6},
		{10.85, 13.30, function() return mom.ClassicHead.Position + V(7, 1.2, -7) end, function() return mom.ClassicHead.Position + V(5.5, 0.9, -5.5) end, momHead(0), momHead(0), 52, true},
		{13.30, 15.60, V(MX + 0.4, 1.4, KZ - 3.2), V(MX + 0.4, 1.3, KZ - 3.6), V(MX, 18, MZ), V(MX, 30, MZ), 70},
		{15.60, 18.20, V(MX + 2.2, 5.0, KZ + 3.8), V(MX + 2.0, 4.9, KZ + 3.4), V(KX, 3.9, KZ), V(KX, 3.9, KZ), 55},
		{18.20, 19.60, function() return mom.ClassicHead.Position + V(5, 0.6, -5) end, function() return mom.ClassicHead.Position + V(4, 0.5, -4) end, momHead(0.3), momHead(0.3), 50, true},
		{19.60, 21.90, function() return mom.ClassicHead.Position + V(7, 1, -7) end, function() return mom.ClassicHead.Position + V(7, 1.5, -7) end, momHead(-1), momHead(-1), 60, true},
		{21.90, 25.00, V(MX + 8.5, 5.2, MZ - 1.0), V(MX + 7.5, 5.0, MZ - 1.0), V(MX, 3.4, MZ - 1.3), V(MX, 3.4, MZ - 1.3), 58},
	}
end

return EP
