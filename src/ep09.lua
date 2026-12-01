-- EP09: In this town, when you cry, you turn into your pet. 36.0 s
local EP = {duration = 36.0, fadeIn = 0.05}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, buddy
local home = workspace.Sets.Home
local P = {}
local popPart, popEm, dustEm, splashEm
local FY, SY = 0.5, 0.8
local A = V(0, 80, 600) -- grandpa's attic
local KX, KZ = 296.5, 2.5 -- kid spot at home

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
local function egg(sz, col, parent, mat)
	local p = part(sz, col, mat, nil, parent); local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p; return p
end
local function model(name, parent, centerY)
	local m = Instance.new("Model"); m.Name = name
	local root = part(V(0.2, 0.2, 0.2), C(0, 0, 0), nil, nil, m); root.Transparency = 1; root.Name = "Root"
	m.PrimaryPart = root; m.Parent = parent; return m
end
local function at(p, cf, s) p.CFrame = CFrame.new(cf.Position * s) * cf.Rotation; return p end

local function dog(s, parent)
	local m = model("Dog", parent); local br, dk = C(190, 130, 70), C(110, 70, 40)
	at(egg(V(1.4, 1.3, 2.4) * s, br, m), CFrame.new(0, 1.4, 0.2), s)
	at(part(V(1.3, 1.3, 1.3) * s, br, nil, Enum.PartType.Ball, m), CFrame.new(0, 2.3, -1.2), s)
	at(egg(V(0.7, 0.6, 0.8) * s, C(230, 200, 160), m), CFrame.new(0, 2.05, -1.85), s)
	at(part(V(0.28, 0.24, 0.24) * s, C(20, 20, 20), nil, Enum.PartType.Ball, m), CFrame.new(0, 2.25, -2.25), s)
	for _, sx in ipairs({-1, 1}) do
		at(egg(V(0.35, 0.95, 0.6) * s, dk, m), CFrame.new(0.62 * sx, 2.25, -1.1) * CFrame.Angles(0, 0, 0.3 * sx), s)
		at(part(V(0.2, 0.2, 0.2) * s, C(20, 20, 20), nil, Enum.PartType.Ball, m), CFrame.new(0.3 * sx, 2.55, -1.78), s)
		at(egg(V(0.4, 1.0, 0.4) * s, br, m), CFrame.new(0.45 * sx, 0.5, -0.5), s)
		at(egg(V(0.4, 1.0, 0.4) * s, br, m), CFrame.new(0.45 * sx, 0.5, 0.9), s)
	end
	local tail = at(egg(V(0.25, 0.9, 0.25) * s, dk, m), CFrame.new(0, 2.0, 1.4) * CFrame.Angles(-0.6, 0, 0), s); tail.Name = "Tail"
	return m
end
local function cat(s, parent)
	local m = model("Cat", parent); local og = C(240, 150, 60)
	at(egg(V(1.1, 1.1, 2.0) * s, og, m), CFrame.new(0, 1.0, 0.2), s)
	at(part(V(1.15, 1.15, 1.15) * s, og, nil, Enum.PartType.Ball, m), CFrame.new(0, 1.9, -0.9), s)
	for _, sx in ipairs({-1, 1}) do
		at(egg(V(0.32, 0.65, 0.16) * s, og, m), CFrame.new(0.32 * sx, 2.55, -0.9) * CFrame.Angles(0, 0, -0.25 * sx), s)
		at(part(V(0.2, 0.22, 0.1) * s, C(80, 220, 120), Enum.Material.Neon, Enum.PartType.Ball, m), CFrame.new(0.25 * sx, 2.0, -1.42), s)
		at(egg(V(0.3, 0.8, 0.3) * s, og, m), CFrame.new(0.32 * sx, 0.4, -0.4), s)
		at(egg(V(0.3, 0.8, 0.3) * s, og, m), CFrame.new(0.32 * sx, 0.4, 0.8), s)
		at(part(V(0.7, 0.03, 0.03) * s, C(40, 40, 40), nil, nil, m), CFrame.new(0.4 * sx, 1.75, -1.4) * CFrame.Angles(0, 0.3 * sx, 0), s)
	end
	at(part(V(0.14, 0.1, 0.08) * s, C(255, 140, 170), nil, nil, m), CFrame.new(0, 1.82, -1.48), s)
	at(egg(V(0.22, 1.5, 0.22) * s, og, m), CFrame.new(0, 1.8, 1.3) * CFrame.Angles(0.5, 0, 0), s)
	return m
end
-- goldfish, pivot at body centre, facing -z
local function goldfish(s, parent)
	local m = model("Fish", parent); local og = C(255, 140, 30)
	at(egg(V(0.9, 1.2, 2.0) * s, og, m), CFrame.new(0, 0, 0), s)
	for _, sy in ipairs({-1, 1}) do at(egg(V(0.15, 1.0, 0.8) * s, C(255, 180, 60), m), CFrame.new(0, 0.32 * sy, 1.25) * CFrame.Angles(0.55 * sy, 0, 0), s) end
	at(egg(V(0.12, 0.6, 0.9) * s, C(255, 180, 60), m), CFrame.new(0, 0.65, 0.1), s)
	for _, sx in ipairs({-1, 1}) do
		at(egg(V(0.5, 0.1, 0.45) * s, C(255, 180, 60), m), CFrame.new(0.45 * sx, -0.25, -0.15) * CFrame.Angles(0, 0, 0.4 * sx), s)
		at(part(V(0.36, 0.36, 0.36) * s, C(255, 255, 255), nil, Enum.PartType.Ball, m), CFrame.new(0.36 * sx, 0.18, -0.6), s)
		at(part(V(0.2, 0.2, 0.2) * s, C(10, 10, 10), nil, Enum.PartType.Ball, m), CFrame.new(0.47 * sx, 0.2, -0.66), s)
	end
	at(egg(V(0.3, 0.22, 0.12) * s, C(255, 110, 130), m), CFrame.new(0, -0.1, -1.0), s)
	return m
end
local function put(m, cf) m:PivotTo(cf) end
local function yawCF(x, y, z, yaw) return CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0) end

local function label(anchor, text, col, size)
	local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromScale(size, size * 0.6); bb.AlwaysOnTop = true; bb.LightInfluence = 0; bb.Adornee = anchor; bb.Parent = anchor
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Font = Enum.Font.FredokaOne; l.TextScaled = true
	l.TextColor3 = col; l.TextStrokeTransparency = 0; l.TextStrokeColor3 = C(20, 20, 40); l.Text = text; l.Parent = bb
	return {gui = bb, lab = l, anchor = anchor}
end
local function anchorPart() local a = part(V(0.2, 0.2, 0.2), C(0, 0, 0)); a.Transparency = 1; return a end
local function showLabel(lb, pos, on) lb.anchor.Position = on and pos or V(0, -300, 0); lb.gui.Enabled = on end

local function buildAttic(w)
	local wood, dark = C(120, 85, 55), C(70, 50, 40)
	part(V(22, 1, 22), wood, Enum.Material.WoodPlanks, nil, w).CFrame = CFrame.new(A + V(0, -0.5, -2))
	part(V(22, 12, 1), dark, Enum.Material.WoodPlanks, nil, w).CFrame = CFrame.new(A + V(0, 6, 8.5))
	part(V(22, 12, 1), dark, Enum.Material.WoodPlanks, nil, w).CFrame = CFrame.new(A + V(0, 6, -13))
	for _, sx in ipairs({-1, 1}) do
		local r = part(V(1, 15, 22), dark, Enum.Material.WoodPlanks, nil, w)
		r.CFrame = CFrame.new(A + V(6.2 * sx, 5.5, -2)) * CFrame.Angles(0, 0, -0.68 * sx)
	end
	local win = part(V(0.2, 3.4, 3.4), C(150, 190, 255), Enum.Material.Neon, Enum.PartType.Cylinder, w); win.CFrame = CFrame.new(A + V(0, 7.5, 7.9)) * CFrame.Angles(0, math.pi / 2, 0)
	win.Transparency = 0.2
	for i, o in ipairs({V(-6.5, 1, 4), V(-7, 3, 4.5), V(6.5, 1.2, 3), V(7, 1, -6), V(-6.8, 1, -7)}) do
		part(V(2.2, 2, 2.2), C(150, 110, 70), Enum.Material.WoodPlanks, nil, w).CFrame = CFrame.new(A + o) * CFrame.Angles(0, i * 0.4, 0)
	end
	-- table + tank
	part(V(6.5, 0.4, 3.4), C(100, 65, 40), Enum.Material.Wood, nil, w).CFrame = CFrame.new(A + V(0, 2.8, 0))
	for _, o in ipairs({V(-2.9, 1.3, -1.4), V(2.9, 1.3, -1.4), V(-2.9, 1.3, 1.4), V(2.9, 1.3, 1.4)}) do part(V(0.35, 2.6, 0.35), C(100, 65, 40), Enum.Material.Wood, nil, w).CFrame = CFrame.new(A + o) end
	local glass = part(V(5, 3, 2.6), C(200, 240, 255), nil, nil, w); glass.Transparency = 0.82; glass.CFrame = CFrame.new(A + V(0, 4.5, 0))
	local rim = part(V(5.1, 0.15, 2.7), C(40, 40, 50), nil, nil, w); rim.CFrame = CFrame.new(A + V(0, 6.02, 0))
	local base = part(V(5.1, 0.25, 2.7), C(40, 40, 50), nil, nil, w); base.CFrame = CFrame.new(A + V(0, 3.1, 0))
	local water = part(V(4.8, 2.4, 2.4), C(70, 170, 235), nil, nil, w); water.Transparency = 0.55; water.CFrame = CFrame.new(A + V(0, 4.4, 0))
	local grav = part(V(4.8, 0.35, 2.4), C(220, 160, 120), Enum.Material.Pebble, nil, w); grav.CFrame = CFrame.new(A + V(0, 3.4, 0))
	local tl = Instance.new("PointLight"); tl.Color = C(120, 210, 255); tl.Range = 14; tl.Brightness = 1.2; tl.Parent = water
	P.plants = {}
	for i = 1, 4 do local pl = part(V(0.15, 1.6, 0.4), C(60, 190, 90), nil, nil, w); P.plants[i] = pl end
	P.bubbles = {}
	for i = 1, 12 do P.bubbles[i] = part(V(0.18, 0.18, 0.18), C(230, 250, 255), nil, Enum.PartType.Ball, w); P.bubbles[i].Transparency = 0.2 end
	-- the note
	local note = part(V(1.9, 1.4, 0.03), C(250, 240, 210), nil, nil, w); note.CFrame = CFrame.new(A + V(-1.1, 4.7, -1.33)) * CFrame.Angles(0, 0, 0.04)
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.CanvasSize = Vector2.new(380, 280); sg.LightInfluence = 0.2; sg.Parent = note
	local nt = Instance.new("TextLabel"); nt.Size = UDim2.fromScale(0.92, 0.9); nt.Position = UDim2.fromScale(0.04, 0.05); nt.BackgroundTransparency = 1; nt.TextScaled = true
	nt.Font = Enum.Font.PatrickHand; nt.TextColor3 = C(30, 30, 60); nt.Text = "For the boy.\nFor when he's ready to cry."; nt.Parent = sg
	local tape = part(V(0.6, 0.18, 0.04), C(240, 230, 180), nil, nil, w); tape.Transparency = 0.3; tape.CFrame = CFrame.new(A + V(-1.1, 5.4, -1.35))
	-- food can
	P.can = part(V(0.9, 0.55, 0.55), C(240, 120, 40), nil, Enum.PartType.Cylinder, w)
	P.flakes = {}
	for i = 1, 8 do P.flakes[i] = part(V(0.12, 0.03, 0.12), C(255, 170, 60), nil, nil, w) end
	local bulb = part(V(0.6, 0.6, 0.6), C(255, 220, 150), Enum.Material.Neon, Enum.PartType.Ball, w); bulb.CFrame = CFrame.new(A + V(0, 8.5, -2))
	local bl = Instance.new("PointLight"); bl.Color = C(255, 200, 140); bl.Range = 24; bl.Brightness = 0.6; bl.Parent = bulb
	part(V(0.05, 2.5, 0.05), C(30, 30, 30), nil, nil, w).CFrame = CFrame.new(A + V(0, 10, -2))
end

local function buildParty(w)
	local cake = part(V(1.0, 2.0, 2.0), C(240, 170, 200), nil, Enum.PartType.Cylinder, w); cake.CFrame = CFrame.new(300.8, 4.0, -4) * CFrame.Angles(0, 0, math.pi / 2)
	local icing = part(V(0.15, 2.05, 2.05), C(255, 250, 250), nil, Enum.PartType.Cylinder, w); icing.CFrame = CFrame.new(300.8, 4.5, -4) * CFrame.Angles(0, 0, math.pi / 2)
	for i = -1, 1 do
		part(V(0.12, 0.7, 0.12), C(120, 200, 255), nil, nil, w).CFrame = CFrame.new(300.8 + i * 0.5, 4.9, -4)
		local f = part(V(0.16, 0.26, 0.16), C(255, 190, 60), Enum.Material.Neon, Enum.PartType.Ball, w); f.CFrame = CFrame.new(300.8 + i * 0.5, 5.35, -4)
	end
	local gift = part(V(1.1, 1.0, 1.1), C(220, 50, 60), nil, nil, w); gift.CFrame = CFrame.new(302, 2.9, -0.9)
	part(V(1.15, 1.05, 0.2), C(250, 210, 60), nil, nil, w).CFrame = CFrame.new(302, 2.9, -0.9)
	part(V(0.2, 1.05, 1.15), C(250, 210, 60), nil, nil, w).CFrame = CFrame.new(302, 2.9, -0.9)
	for i, c in ipairs({C(240, 60, 70), C(80, 150, 255)}) do
		local b = egg(V(1.1, 1.3, 1.1), c, w); b.CFrame = CFrame.new(302 + (i - 1.5) * 1.1, 7.0 + i * 0.3, -1.6)
		local str = part(V(0.04, 3.4, 0.04), C(240, 240, 240), nil, nil, w); str.CFrame = CFrame.lookAt(V(302 + (i - 1.5) * 0.55, 4.6, -1.25), V(302 + (i - 1.5) * 1.1, 7 + i * 0.3, -1.6)) * CFrame.Angles(math.pi / 2, 0, 0)
	end
	-- grandpa photo on the north wall
	local ph = part(V(2.0, 2.6, 0.1), C(240, 230, 210), nil, nil, w); ph.CFrame = CFrame.new(304, 8, -13.2)
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Back; sg.CanvasSize = Vector2.new(200, 260); sg.LightInfluence = 0.3; sg.Parent = ph
	local a = Instance.new("TextLabel"); a.Size = UDim2.fromScale(1, 0.75); a.BackgroundTransparency = 1; a.TextScaled = true; a.Text = "👴"; a.Parent = sg
	local b = Instance.new("TextLabel"); b.Size = UDim2.fromScale(1, 0.22); b.Position = UDim2.fromScale(0, 0.76); b.BackgroundTransparency = 1; b.TextScaled = true
	b.Font = Enum.Font.FredokaOne; b.TextColor3 = C(60, 40, 30); b.Text = "GRANDPA"; b.Parent = sg
	P.puddle = part(V(0.05, 3.2, 3.2), C(90, 170, 240), nil, Enum.PartType.Cylinder, w); P.puddle.Transparency = 0.35
end

function EP.setup(E)
	local cast = workspace.Cast
	kid, mom, man, buddy = cast.Kid, cast.Mom, cast.Man, cast.Buddy
	E.dress(kid, {top = "hoodie", color = C(240, 60, 70), accent = C(255, 255, 255), mark = "star", bottom = "jeans"})
	E.dress(mom, {top = "sweater", color = C(90, 160, 200), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(man, {top = "shirt", color = C(240, 200, 80), tie = C(40, 40, 90), bottom = "slacks", bcolor = C(70, 70, 80), shoes = C(40, 30, 30)})
	EP.castList = {kid, mom, man, buddy}
	local diary = home:FindFirstChild("Diary"); if diary then diary:PivotTo(CFrame.new(0, -300, 0)) end
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and ({Tank = 1, Chute = 1, Clouds = 1, Umbrella = 1, Bolt = 1, Bird = 1, Under = 1, Ep7 = 1, Ep8 = 1})[m.Name] then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	local old = workspace:FindFirstChild("Ep9"); if old then old:Destroy() end
	local w = Instance.new("Model"); w.Name = "Ep9"; w.Parent = workspace
	buildAttic(w); buildParty(w)
	P.dog = dog(1.0, w); P.cat = cat(0.9, w)
	P.fish = goldfish(1.0, w); P.fs = 1
	P.tears = {}
	for i = 1, 6 do P.tears[i] = part(V(0.16, 0.22, 0.16), C(90, 180, 255), Enum.Material.Neon, Enum.PartType.Ball, w) end
	P.qA = anchorPart(); P.q = label(P.qA, "?", C(255, 220, 60), 2.2)
	P.nA = anchorPart(); P.no = label(P.nA, "NO PET", C(255, 80, 80), 4.5)
	P.bowl = part(V(0.5, 0.5, 0.5), C(0, 0, 0)); P.bowl.Transparency = 1
	popPart = part(V(1, 1, 1), C(0, 0, 0)); popPart.Transparency = 1
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.5, 1.0); popEm.Speed = NumberRange.new(6, 14)
	popEm.SpreadAngle = Vector2.new(80, 80); popEm.EmissionDirection = Enum.NormalId.Top
	popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(255, 230, 150), C(255, 255, 255)); popEm.LightEmission = 0.9; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	dustEm = Instance.new("ParticleEmitter"); dustEm.Rate = 0; dustEm.Lifetime = NumberRange.new(0.6, 1.2); dustEm.Speed = NumberRange.new(4, 10)
	dustEm.SpreadAngle = Vector2.new(90, 90); dustEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 2.5)})
	dustEm.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)}); dustEm.Color = ColorSequence.new(C(240, 240, 250))
	dustEm.Parent = popPart
	splashEm = Instance.new("ParticleEmitter"); splashEm.Rate = 0; splashEm.Lifetime = NumberRange.new(0.4, 0.8); splashEm.Speed = NumberRange.new(5, 9)
	splashEm.SpreadAngle = Vector2.new(50, 50); splashEm.EmissionDirection = Enum.NormalId.Top; splashEm.Acceleration = V(0, -30, 0)
	splashEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.1)}); splashEm.Color = ColorSequence.new(C(120, 200, 255)); splashEm.LightEmission = 0.4
	splashEm.Parent = popPart
	local function burst(pos, n, dust, splash) return function() popPart.Position = pos; if n > 0 then popEm:Emit(n) end; if dust then dustEm:Emit(dust) end; if splash then splashEm:Emit(splash) end end end
	for _, tt in ipairs({0.05, 0.55, 1.05, 1.55}) do E.at(tt, burst(V(KX, FY + 0.4, KZ), 0, nil, 30)) end
	E.at(2.9, burst(V(4, SY + 1.5, 11), 50, 40))
	E.at(5.65, burst(V(-6, SY + 1.5, -11), 50, 40))
	E.at(16.6, burst(V(KX, FY + 1.5, KZ), 60, 50, 40))
	for _, tt in ipairs({17.0, 17.5, 18.0, 18.5, 19.0}) do E.at(tt, burst(V(KX, FY + 0.4, KZ), 0, nil, 20)) end
	E.at(34.5, burst(A + V(0, 4.8, -0.6), 40))
end

EP.anims = {"idle", "wave", "laugh", "joy", "sad", "walk"}
EP.clock = {{0, 14}, {21.0, 14}, {21.01, 0.3}, {40, 0.3}}
function EP.shake(t)
	if t < 1.9 then return 0.18 end
	if t >= 2.85 and t < 3.2 then return 0.25 end
	if t >= 5.6 and t < 5.95 then return 0.25 end
	if t >= 16.55 and t < 17.2 then return 0.35 end
	return 0
end

local function tears(c, t, on)
	for i, d in ipairs(P.tears) do
		if not on then hide(d) else
			local side = (i % 2 == 0) and 1 or -1
			local ph = ((t * 1.6) + i * 0.33) % 1
			local hp = c.ClassicHead.CFrame
			d.CFrame = CFrame.new((hp * CFrame.new(0.28 * side * c:GetScale(), 0.05, -0.62 * c:GetScale())).Position + V(0, -ph * 2.2, 0))
		end
	end
end
local function fishScale(s) if math.abs(P.fs - s) > 0.001 then P.fish:ScaleTo(s); P.fs = s end end
local function flop(t, y)
	fishScale(1.0)
	put(P.fish, CFrame.new(KX, FY + 0.5 + math.abs(math.sin(t * 7)) * (y or 0.7), KZ) * CFrame.Angles(0, math.rad(60) + math.sin(t * 3) * 0.4, math.pi / 2 + math.sin(t * 14) * 0.35))
end

function EP.update(E, t)
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	E.scale(kid, 0.88); E.scale(mom, 1.0); E.scale(man, 1.05); E.scale(buddy, 0.82)
	hide(P.dog); hide(P.cat); hide(P.fish); hide(P.puddle); hide(P.can)
	for _, f in ipairs(P.flakes) do hide(f) end
	tears(kid, t, false)
	showLabel(P.q, nil, false); showLabel(P.no, nil, false)
	-- tank life (always on)
	for i, b in ipairs(P.bubbles) do
		local ph = ((t * 0.45) + i / 12) % 1
		b.CFrame = CFrame.new(A + V(1.7 + math.sin(t * 4 + i) * 0.12 + (i % 3) * 0.12, 3.6 + ph * 2.0, 0.4 - (i % 2) * 0.5))
	end
	for i, pl in ipairs(P.plants) do pl.CFrame = CFrame.new(A + V(-1.9 + i * 0.5, 4.3, 0.6 - (i % 2) * 0.9)) * CFrame.Angles(0, i, math.sin(t * 1.5 + i) * 0.15) end

	if t < 1.9 then -- HOOK: a goldfish flopping on the floor in a puddle of tears
		flop(t)
		P.puddle.CFrame = CFrame.new(KX, FY + 0.03, KZ) * CFrame.Angles(0, 0, math.pi / 2)
	elseif t < 3.6 then -- you turn into your pet (man -> dog)
		if t < 2.9 then
			E.place(man, 4, SY, 11, -90); E.play(man, "sad"); E.face(man, "cry"); tears(man, t, true)
		else
			put(P.dog, yawCF(4, SY, 11, -90) * CFrame.new(0, math.abs(math.sin(t * 8)) * 0.3, 0))
		end
	elseif t < 5.0 then -- dog people become dogs
		put(P.dog, yawCF(4, SY, 11, -90 + math.sin(t * 2) * 15) * CFrame.new(0, math.abs(math.sin(t * 8)) * 0.25, 0))
		local tail = P.dog:FindFirstChild("Tail")
		E.place(buddy, 1.2, SY, 11.6, -90); E.play(buddy, "laugh"); E.face(buddy, "laugh")
	elseif t < 6.7 then -- cat people become cats (mom -> cat)
		if t < 5.6 then
			E.place(mom, -6, SY, -11, -90); E.play(mom, "sad"); E.face(mom, "cry"); tears(mom, t, true)
		else
			put(P.cat, yawCF(-6, SY, -11, -90 + math.sin(t * 3) * 10))
		end
	elseif t < 8.36 then -- but I don't have a pet
		E.place(kid, -14, SY, 11, -90); E.play(kid, "idle"); E.face(kid, "angry")
		showLabel(P.no, V(-14, SY + 5.6 + math.max(0, 0.5 - (t - 6.8) * 2), 11), t > 6.9)
		put(P.dog, yawCF(-9.5, SY, 9.8, 90 + math.sin(t * 2) * 10) * CFrame.new(0, math.abs(math.sin(t * 8)) * 0.25, 0))
	elseif t < 10.6 then -- so I never cry. ever.
		E.place(kid, -14, SY, 11, -90); E.play(kid, "idle"); E.face(kid, "determined")
		local r = kid.HumanoidRootPart; r.CFrame = r.CFrame * CFrame.new(math.sin(t * 40) * 0.03, 0, 0)
	elseif t < 12.75 then -- grandpa's birthday came
		E.place(mom, 300.5, FY, -8.2, 180); E.play(mom, "sad"); E.face(mom, "sad")
	elseif t < 14.5 then -- and he wasn't there anymore
		E.place(mom, 300.5, FY, -8.2, 180); E.play(mom, "sad"); E.face(mom, "sad")
	elseif t < 16.6 then -- I cried
		E.place(kid, KX, FY, KZ, E.yawTo(KX, KZ, 302, -0.9)); E.play(kid, "sad"); E.face(kid, "cry"); tears(kid, t, true)
		P.puddle.CFrame = CFrame.new(KX, FY + 0.03, KZ) * CFrame.Angles(0, 0, math.pi / 2)
		P.puddle.Size = V(0.05, L(0.3, 3.2, S(t, 14.6, 16.6)), L(0.3, 3.2, S(t, 14.6, 16.6)))
	elseif t < 21.05 then -- and I turned into a goldfish. I don't own a goldfish. then I remembered.
		P.puddle.Size = V(0.05, 3.2, 3.2); P.puddle.CFrame = CFrame.new(KX, FY + 0.03, KZ) * CFrame.Angles(0, 0, math.pi / 2)
		if t < 19.84 then flop(t, 0.6) else
			fishScale(1.0)
			put(P.fish, CFrame.new(KX, FY + 0.5, KZ) * CFrame.Angles(0, math.rad(60), math.pi / 2 - 0.2))
		end
		if t > 17.9 and t < 19.84 then showLabel(P.q, V(KX, FY + 2.8 + math.max(0, 0.4 - (t - 17.9) * 2), KZ), true) end
		if t >= 20.2 then P.q.lab.Text = "!"; P.q.lab.TextColor3 = C(255, 90, 90); showLabel(P.q, V(KX, FY + 2.6, KZ), true) else P.q.lab.Text = "?"; P.q.lab.TextColor3 = C(255, 220, 60) end
	elseif t < 34.45 then -- the attic
		if t >= 26.4 and t < 29.2 then
			P.can.CFrame = CFrame.new(A + V(2.2, 6.9, 0)) * CFrame.Angles(0, 0, math.rad(-35))
			for i, f in ipairs(P.flakes) do
				local ph = ((t * 0.9) + i / 8) % 1
				f.CFrame = CFrame.new(A + V(1.75 + math.sin(i * 2) * 0.3, 6.6 - ph * 1.2, math.cos(i * 3) * 0.3)) * CFrame.Angles(t * 2 + i, i, 0)
			end
		end
	else -- now I have a pet
		fishScale(0.55)
		local a = (t - 34.45) * 1.6
		put(P.fish, CFrame.new(A + V(1.1 + math.sin(a) * 0.7, 4.4 + math.sin(t * 3) * 0.15, -0.2)) * CFrame.Angles(0, math.rad(90) + math.cos(a) * 0.6, math.sin(t * 6) * 0.08))
	end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	EP.shots = {
		{0.00, 1.90, V(300.2, 2.6, 6.8), V(299.8, 2.3, 6.2), V(KX, 1.0, KZ), V(KX, 1.0, KZ), 56, false, 6},
		{1.90, 3.60, V(13.0, 3.8, 11.5), V(12.4, 3.6, 11.4), V(4.0, 2.6, 11.0), V(4.0, 2.4, 11.0), 52},
		{3.60, 5.00, V(10.5, 2.6, 12.2), V(10.0, 2.4, 12.0), V(3.0, 1.6, 11.2), V(3.0, 1.6, 11.2), 52},
		{5.00, 6.70, V(2.5, 3.6, -11.6), V(2.0, 3.4, -11.5), V(-6.0, 2.4, -11.0), V(-6.0, 1.8, -11.0), 52},
		{6.70, 8.36, V(-5.0, 3.8, 11.6), V(-5.6, 3.6, 11.5), V(-14.0, 3.4, 11.0), V(-14.0, 3.4, 11.0), 52},
		{8.36, 10.60, V(-8.0, 4.4, 11.4), V(-8.8, 4.2, 11.3), V(-14.0, 3.6, 11.0), V(-14.0, 3.7, 11.0), 50},
		{10.60, 12.75, V(300.8, 6.8, 7.5), V(300.8, 6.2, 6.0), V(301.5, 4.6, -6.5), V(301.5, 4.6, -6.5), 54},
		{12.75, 14.50, V(305.6, 4.6, 5.0), V(305.2, 4.4, 4.4), V(302.0, 3.4, -0.9), V(302.0, 3.6, -0.9), 52},
		{14.50, 16.55, V(301.6, 4.6, -1.4), V(301.2, 4.4, -1.1), E.H(kid, -0.8), E.H(kid, -0.8), 52, true},
		{16.55, 17.80, V(300.8, 5.2, 7.6), V(300.4, 4.6, 7.0), V(KX, 1.4, KZ), V(KX, 1.0, KZ), 56, false, -5},
		{17.80, 19.84, V(299.2, 1.6, 5.6), V(298.8, 1.5, 5.2), V(KX, 1.2, KZ), V(KX, 1.2, KZ), 52},
		{19.84, 21.05, V(299.6, 1.7, 5.2), V(299.2, 1.6, 4.9), V(KX, 1.2, KZ), V(KX, 1.2, KZ), 48},
		{21.05, 23.40, A + V(0, 6.5, -11.5), A + V(0, 5.4, -8.5), A + V(0, 4.2, 0), A + V(0, 4.4, 0), 56},
		{23.40, 26.40, A + V(2.4, 4.8, -5.2), A + V(1.8, 4.6, -4.5), A + V(0.8, 4.4, 0), A + V(1.2, 4.6, 0), 52},
		{26.40, 29.20, A + V(4.6, 6.0, -4.0), A + V(4.2, 5.8, -3.6), A + V(2.0, 5.6, 0), A + V(2.0, 5.2, 0), 52},
		{29.20, 31.30, A + V(-2.6, 5.0, -6.5), A + V(-1.6, 4.8, -4.6), A + V(-1.1, 4.7, -1.33), A + V(-1.1, 4.7, -1.33), 52},
		{31.30, 34.45, A + V(-1.1, 4.75, -5.2), A + V(-1.1, 4.72, -4.7), A + V(-1.1, 4.7, -1.33), A + V(-1.1, 4.7, -1.33), 50},
		{34.45, 36.00, A + V(1.6, 4.8, -5.2), A + V(1.3, 4.6, -4.4), A + V(1.0, 4.4, 0), A + V(1.0, 4.4, 0), 52},
	}
end

return EP
