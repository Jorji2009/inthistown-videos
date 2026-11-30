-- EP08: In this town, when you fall asleep, your dream walks around without you. 35.0 s
local EP = {duration = 35.0, fadeIn = 0.05}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl, gma, buddy
local home = workspace.Sets.Home
local P = {}
local popPart, popEm, dustEm
local RY, SY, SZ = 0.5, 0.8, 11 -- road top, sidewalk top, south sidewalk z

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
local function glowify(m, col, tr, range, bright)
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p.Name ~= "Root" and p.Name ~= "Eye" then p.Material = Enum.Material.Neon; p.Color = col; p.Transparency = tr end
	end
	local pl = Instance.new("PointLight"); pl.Color = col; pl.Range = range; pl.Brightness = bright; pl.Parent = m.PrimaryPart
end

-- dream bunny, facing -z, feet at y=0
local function bunny(s, col, parent)
	local m = Instance.new("Model"); m.Name = "Bunny"
	local root = part(V(0.2, 0.2, 0.2) * s, C(0, 0, 0), nil, nil, m); root.Transparency = 1; root.Name = "Root"
	local function at(p, cf) p.CFrame = CFrame.new(cf.Position * s) * cf.Rotation; return p end
	at(egg(V(1.4, 1.3, 1.6) * s, col, m), CFrame.new(0, 0.72, 0.2))
	at(egg(V(1.1, 1.0, 1.0) * s, col, m), CFrame.new(0, 1.5, -0.5))
	for _, sx in ipairs({-1, 1}) do
		at(egg(V(0.32, 1.3, 0.2) * s, col, m), CFrame.new(0.24 * sx, 2.45, -0.45) * CFrame.Angles(0, 0, -0.15 * sx))
		local e = at(part(V(0.18, 0.18, 0.18) * s, C(20, 20, 40), nil, Enum.PartType.Ball, m), CFrame.new(0.25 * sx, 1.62, -0.96)); e.Name = "Eye"
	end
	at(egg(V(0.55, 0.55, 0.55) * s, col, m), CFrame.new(0, 0.85, 1.05))
	local n = at(part(V(0.14, 0.12, 0.1) * s, C(255, 140, 170), nil, nil, m), CFrame.new(0, 1.45, -1.0)); n.Name = "Eye"
	m.PrimaryPart = root; m.Parent = parent; return m
end
-- giant teddy dream
local function teddy(s, col, parent)
	local m = Instance.new("Model"); m.Name = "Teddy"
	local root = part(V(0.2, 0.2, 0.2) * s, C(0, 0, 0), nil, nil, m); root.Transparency = 1; root.Name = "Root"
	local function at(p, cf) p.CFrame = CFrame.new(cf.Position * s) * cf.Rotation; return p end
	at(egg(V(2.4, 2.6, 2.0) * s, col, m), CFrame.new(0, 2.1, 0))
	at(part(V(1.9, 1.9, 1.9) * s, col, nil, Enum.PartType.Ball, m), CFrame.new(0, 4.1, 0))
	at(egg(V(0.85, 0.6, 0.5) * s, col, m), CFrame.new(0, 3.85, -0.85))
	for _, sx in ipairs({-1, 1}) do
		at(part(V(0.75, 0.75, 0.75) * s, col, nil, Enum.PartType.Ball, m), CFrame.new(0.78 * sx, 4.95, 0))
		local e = at(part(V(0.26, 0.26, 0.26) * s, C(30, 10, 40), nil, Enum.PartType.Ball, m), CFrame.new(0.36 * sx, 4.3, -0.86)); e.Name = "Eye"
		at(egg(V(0.8, 1.7, 0.8) * s, col, m), CFrame.new(1.45 * sx, 2.6, -0.1) * CFrame.Angles(0, 0, 0.35 * sx))
		at(egg(V(0.95, 1.3, 1.0) * s, col, m), CFrame.new(0.68 * sx, 0.62, 0))
	end
	local nose = at(part(V(0.3, 0.22, 0.2) * s, C(30, 10, 40), nil, nil, m), CFrame.new(0, 3.95, -1.1)); nose.Name = "Eye"
	m.PrimaryPart = root; m.Parent = parent; return m
end
-- nightmare: dark blob with horns and red eyes
local function nightmare(s, parent)
	local m = Instance.new("Model"); m.Name = "Nightmare"
	local root = part(V(0.2, 0.2, 0.2) * s, C(0, 0, 0), nil, nil, m); root.Transparency = 1; root.Name = "Root"
	local function at(p, cf) p.CFrame = CFrame.new(cf.Position * s) * cf.Rotation; return p end
	local dark = C(45, 25, 70)
	at(egg(V(2.0, 3.2, 1.7) * s, dark, m), CFrame.new(0, 2.0, 0))
	for i, x in ipairs({-0.6, 0, 0.6}) do at(egg(V(0.9, 1.0, 0.9) * s, dark, m), CFrame.new(x, 0.5, (i % 2) * 0.3)) end
	for _, sx in ipairs({-1, 1}) do
		at(part(V(0.3, 1.1, 0.3) * s, C(25, 10, 40), nil, nil, m), CFrame.new(0.5 * sx, 3.8, 0) * CFrame.Angles(0, 0, -0.35 * sx))
		local e = at(part(V(0.42, 0.42, 0.42) * s, C(255, 40, 40), Enum.Material.Neon, Enum.PartType.Ball, m), CFrame.new(0.4 * sx, 2.7, -0.78)); e.Name = "NEye"
		at(egg(V(0.5, 1.2, 0.5) * s, dark, m), CFrame.new(1.05 * sx, 1.9, -0.1) * CFrame.Angles(0, 0, 0.3 * sx))
	end
	m.PrimaryPart = root; m.Parent = parent; return m
end
local function put(m, x, y, z, yaw, extra)
	m:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw), 0) * (extra or CFrame.new()))
end
local function eyes(m, col) for _, p in ipairs(m:GetDescendants()) do if p.Name == "NEye" then p.Color = col end end end

local function label(anchor, text, col, size)
	local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromScale(size, size * 0.42); bb.AlwaysOnTop = true; bb.LightInfluence = 0; bb.Adornee = anchor; bb.Parent = anchor
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Font = Enum.Font.FredokaOne; l.TextScaled = true
	l.TextColor3 = col; l.TextStrokeTransparency = 0; l.TextStrokeColor3 = C(20, 20, 40); l.Text = text; l.Parent = bb
	return {gui = bb, lab = l, anchor = anchor}
end
local function anchorPart() local a = part(V(0.2, 0.2, 0.2), C(0, 0, 0)); a.Transparency = 1; return a end
local function showLabel(lb, pos, on) lb.anchor.Position = on and pos or V(0, -300, 0); lb.gui.Enabled = on end

function EP.setup(E)
	local cast = workspace.Cast
	kid, mom, man, girl, gma, buddy = cast.Kid, cast.Mom, cast.Man, cast.Girl, cast.Grandma, cast.Buddy
	E.dress(kid, {top = "hoodie", color = C(240, 60, 70), accent = C(255, 255, 255), mark = "star", bottom = "jeans"})
	E.dress(mom, {top = "sweater", color = C(90, 160, 200), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(man, {top = "shirt", color = C(240, 200, 80), tie = C(40, 40, 90), bottom = "slacks", bcolor = C(70, 70, 80), shoes = C(40, 30, 30)})
	E.dress(girl, {top = "tee", color = C(255, 150, 210), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(200, 120, 220)})
	E.dress(buddy, {top = "hoodie", color = C(80, 170, 110), accent = C(255, 255, 255), mark = "stripe", bottom = "jeans"})
	EP.castList = {kid, mom, man, girl, gma, buddy}
	local diary = home:FindFirstChild("Diary"); if diary then diary:PivotTo(CFrame.new(0, -300, 0)) end
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and ({Tank = 1, Chute = 1, Clouds = 1, Umbrella = 1, Bolt = 1, Bird = 1, Under = 1, Ep7 = 1})[m.Name] then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	local old = workspace:FindFirstChild("Ep8"); if old then old:Destroy() end
	local w = Instance.new("Model"); w.Name = "Ep8"; w.Parent = workspace
	P.teddy = teddy(1, C(200, 90, 160), w); glowify(P.teddy, C(200, 90, 160), 0.25, 40, 1.5); P.teddy:ScaleTo(4.2)
	P.bunny = bunny(0.7, C(170, 235, 255), w); glowify(P.bunny, C(110, 190, 235), 0.1, 12, 2)
	P.dreamY = bunny(0.55, C(255, 230, 120), w); glowify(P.dreamY, C(220, 180, 70), 0.15, 10, 1.5)
	P.nm = {}
	for i = 1, 4 do P.nm[i] = nightmare(1.15 - (i % 2) * 0.12, w) end
	P.mugs = {}
	for i = 1, 4 do P.mugs[i] = part(V(0.45, 0.55, 0.45), C(240, 240, 240), nil, Enum.PartType.Cylinder, w) end
	-- the street lamp near House6 (knocked over by a nightmare)
	P.post = {}
	for _, p in ipairs(workspace.Town.Props:GetChildren()) do if p:IsA("BasePart") and math.abs(p.Position.X) < 0.3 and math.abs(p.Position.Z - 12.8) < 0.3 then table.insert(P.post, {p = p, cf = p.CFrame}) end end
	P.zA = anchorPart(); P.zzz = label(P.zA, "z z Z", C(200, 220, 255), 3)
	popPart = part(V(1, 1, 1), C(0, 0, 0)); popPart.Transparency = 1
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.5, 1.0); popEm.Speed = NumberRange.new(6, 14)
	popEm.SpreadAngle = Vector2.new(80, 80); popEm.EmissionDirection = Enum.NormalId.Top
	popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(170, 235, 255), C(255, 255, 255)); popEm.LightEmission = 0.9; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	dustEm = Instance.new("ParticleEmitter"); dustEm.Rate = 0; dustEm.Lifetime = NumberRange.new(0.6, 1.2); dustEm.Speed = NumberRange.new(4, 10)
	dustEm.SpreadAngle = Vector2.new(90, 90); dustEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 2.5)})
	dustEm.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)}); dustEm.Color = ColorSequence.new(C(160, 150, 170))
	dustEm.Parent = popPart
	local function burst(pos, n, dust) return function() popPart.Position = pos; if n > 0 then popEm:Emit(n) end; if dust then dustEm:Emit(dust) end end end
	E.at(0.05, burst(V(-12, RY + 0.5, 1.5), 0, 40)); E.at(0.9, burst(V(-9.5, RY + 0.5, -1.5), 0, 40))
	E.at(9.0, burst(V(-3.5, SY + 0.5, 12.8), 10, 50))
	E.at(15.4, burst(V(308.5, 4.2, 6.2), 70))
	E.at(30.3, burst(V(0.8, 2.5, 20.4), 60)); E.at(30.95, burst(V(0.8, 2.5, 20.4), 60))
end

EP.anims = {"idle", "wave", "laugh", "joy", "sad", "walk", "sit", "carry", "gwalk"}
EP.clock = {{0, 0.3}, {9.6, 0.3}, {9.61, 9}, {13.0, 9}, {13.01, 0.3}, {40, 0.3}}
function EP.shake(t)
	local function step(a) return (t >= a and t < a + 0.35) and 0.35 * (1 - (t - a) / 0.35) or 0 end
	local s = 0
	if t < 2.1 then s = math.max(step(0), step(0.9), step(1.8)) end
	if t >= 4.45 and t < 5.6 then s = math.max(step(4.5), step(5.25)) * 0.7 end
	if t >= 8.95 and t < 9.5 then s = 0.3 end
	if t >= 17.7 and t < 20.5 then s = 0.06 end
	return s
end

local function teddyAt(x, z, yaw, t, rate)
	local ph = t * (rate or 3.4)
	local bob = math.abs(math.sin(ph)) * 1.2
	put(P.teddy, x, RY + bob, z, yaw, CFrame.Angles(0, 0, math.sin(ph) * 0.08))
end
local function hop(m, x, y, z, yaw, t, rate, h)
	put(m, x, y + math.abs(math.sin(t * (rate or 9))) * (h or 0.7), z, yaw)
end
local function nmAt(m, x, z, yaw, t, i, y)
	put(m, x, (y or SY) + 0.25 + math.sin(t * 3 + i) * 0.25, z, yaw, CFrame.Angles(0, 0, math.sin(t * 2.2 + i) * 0.06))
end
local function lampTilt(a) -- fall toward -x about the base
	local pivot = CFrame.new(0, SY, 12.8)
	for _, q in ipairs(P.post) do q.p.CFrame = pivot * CFrame.Angles(0, 0, a) * pivot:Inverse() * q.cf end
end

function EP.update(E, t)
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	E.scale(kid, 0.88); E.scale(mom, 1.0); E.scale(man, 1.05); E.scale(girl, 0.62); E.scale(gma, 0.95); E.scale(buddy, 0.82)
	hide(P.teddy); hide(P.bunny); hide(P.dreamY)
	for _, n in ipairs(P.nm) do hide(n); eyes(n, C(255, 40, 40)) end
	for _, m in ipairs(P.mugs) do hide(m) end
	showLabel(P.zzz, nil, false)
	lampTilt(t >= 8.4 and math.rad(88) * sm(S(t, 8.4, 9.0)) or 0)
	if t < 2.1 then for _, q in ipairs(P.post) do q.p.CFrame = q.cf + V(0, -300, 0) end end

	if t < 2.1 then -- HOOK: the giant dream stomps down the street
		teddyAt(L(-14, -8, t / 2.1), 0.5, -90, t)
		E.place(kid, -2.0, SY, 9.2, E.yawTo(-2.0, 9.2, -10, 0)); E.play(kid, "idle"); E.face(kid, "shocked")
	elseif t < 4.45 then -- a sleeping man, his dream walks off
		E.place(man, 0.8, 0.85, 19.7, 0, -0.35); E.play(man, "sit"); E.face(man, "sleepy")
		showLabel(P.zzz, V(1.6, 5.2 + math.sin(t * 3) * 0.2, 19.6), true)
		local u = S(t, 2.4, 4.45)
		hop(P.dreamY, 0.9, 0.42, L(18.6, 14.0, u), 0, t, 10, 0.5)
	elseif t < 5.6 then -- that giant one?
		teddyAt(L(-10, -6.5, S(t, 4.45, 5.6)), 0.5, -90, t)
	elseif t < 7.5 then -- my little sister's dream
		E.place(girl, 309, 0, 5.2, 180)
		girl.HumanoidRootPart.CFrame = CFrame.new(309, 3.05, 5.4) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.Angles(0, math.pi, 0)
		E.play(girl, "idle"); E.face(girl, "smile")
		showLabel(P.zzz, V(309, 5.2 + math.sin(t * 3) * 0.2, 4.4), true)
	elseif t < 9.6 then -- bad dreams break things
		local u = sm(S(t, 7.5, 8.3))
		nmAt(P.nm[1], L(-5, -1.0, u), 11.6, -90, t, 1)
		local r = P.nm[1].PrimaryPart.CFrame
		if t > 8.2 and t < 8.6 then P.nm[1]:PivotTo(r * CFrame.new(0.4, 0, 0) * CFrame.Angles(0, 0, -0.2)) end
	elseif t < 13.0 then -- nobody sleeps anymore. everyone is exhausted.
		local line = {{gma, 9.5, 10.8}, {man, 6.5, 11.4}, {mom, 3.6, 10.7}, {buddy, 1.0, 11.3}}
		for i, d in ipairs(line) do
			local c = d[1]
			E.place(c, d[2] - (t - 9.6) * 0.35, SY, d[3], -90 + math.sin(t * 1.7 + i) * 8); E.play(c, "gwalk", 0.2, 0.5); E.face(c, "sleepy")
			local hp = c.RightHand.Position
			P.mugs[i].CFrame = CFrame.new(hp + V(0.25, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		end
	elseif t < 15.6 then -- but I was so tired, I fell asleep
		E.place(kid, 309, 0, 5.2, 180)
		kid.HumanoidRootPart.CFrame = CFrame.new(309, 3.25, 5.2) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.Angles(0, math.pi, 0)
		E.play(kid, "idle"); E.face(kid, t < 14.6 and "sleepy" or "smile")
		if t > 14.6 then showLabel(P.zzz, V(309, 5.4 + math.sin(t * 3) * 0.2, 4.2), true) end
	elseif t < 17.7 then -- my dream was a tiny bunny
		E.place(kid, 309, 0, 5.2, 180)
		kid.HumanoidRootPart.CFrame = CFrame.new(309, 3.25, 5.2) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.Angles(0, math.pi, 0)
		E.play(kid, "idle"); E.face(kid, "smile")
		local u = sm(S(t, 15.4, 16.2))
		hop(P.bunny, L(309, 308.2, u), L(3.6, 3.1, u) + (1 - u) * 1.5, L(5.6, 7.2, u), 160, t, 7, 0.5)
	elseif t < 19.0 then -- the nightmares chased it all over town
		local bx = L(-16, -1, S(t, 17.7, 19.0))
		hop(P.bunny, bx, SY, SZ, -90, t, 14, 0.8)
		for i = 1, 3 do nmAt(P.nm[i], bx - 4.5 - i * 2.8, SZ + ((i % 2) - 0.5) * 1.2, -90, t, i) end
	elseif t < 20.5 then
		local bx = L(-2, 12, S(t, 19.0, 20.5))
		hop(P.bunny, bx, SY, SZ, -90, t, 14, 0.8)
		for i = 1, 3 do nmAt(P.nm[i], bx - 4.0 - i * 2.6, SZ + ((i % 2) - 0.5) * 1.2, -90, t, i) end
	elseif t < 25.15 then -- then I saw it. they weren't attacking. they were lost.
		local stop = sm(S(t, 20.5, 21.0))
		hop(P.bunny, 3, SY, SZ, L(-90, 90, stop), t, 9, 0.3 * (1 - stop))
		for i = 1, 3 do
			local x = -2.5 - (i - 1) * 3.2
			local look = -90 + ((t > 23.9) and math.sin(t * 2 + i * 2) * 60 or 0)
			nmAt(P.nm[i], x, SZ + ((i % 2) - 0.5) * 1.6, look, t, i)
			if t > 22.9 then eyes(P.nm[i], C(90, 170, 255)) end
		end
	elseif t < 27.1 then -- looking for their owners
		nmAt(P.nm[2], -5.2, 19.0, 180, t, 2, 0.42)
		local cf = P.nm[2]:GetPivot(); P.nm[2]:PivotTo(cf * CFrame.Angles(math.rad(-10), 0, 0))
		eyes(P.nm[2], C(90, 170, 255))
		hop(P.bunny, -2.5, 0.42, 16.5, E.yawTo(-2.5, 16.5, -5.2, 19), t, 6, 0.25)
	elseif t < 29.6 then -- so my bunny walked every nightmare home
		local bx = L(-6, 0.0, S(t, 27.1, 29.6))
		hop(P.bunny, bx, SY, SZ, -90, t, 8, 0.4)
		for i = 1, 4 do nmAt(P.nm[i], bx - 2.8 * i, SZ + ((i % 2) - 0.5) * 0.8, -90, t, i); eyes(P.nm[i], C(90, 170, 255)) end
	elseif t < 31.4 then -- one by one
		hop(P.bunny, 2.4, 0.42, 19.0, 0, t, 6, 0.25)
		for i = 1, 2 do
			local st = 29.6 + (i - 1) * 0.65
			local u = S(t, st, st + 0.7)
			if t < st + 0.7 then
				nmAt(P.nm[i], 0.8, L(14.5, 20.4, u), 180, t, i, 0.42)
				eyes(P.nm[i], C(90, 170, 255))
			end
		end
		for i = 3, 4 do nmAt(P.nm[i], i == 3 and -2.6 or 4.0, i == 3 and 15.0 or 14.2, 180, t, i, 0.42); eyes(P.nm[i], C(90, 170, 255)) end
	elseif t < 33.2 then -- now I sleep every night
		E.place(kid, 309, 0, 5.2, 180)
		kid.HumanoidRootPart.CFrame = CFrame.new(309, 3.25, 5.2) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.Angles(0, math.pi, 0)
		E.play(kid, "idle"); E.face(kid, "smile")
		showLabel(P.zzz, V(309, 5.4 + math.sin(t * 3) * 0.2, 4.2), true)
		hop(P.bunny, 308.0, 3.1, L(7.5, 9.5, S(t, 31.4, 33.2)), 180, t, 7, 0.4)
	else -- somebody has to walk them home (loops into the giant dream)
		local u = S(t, 33.2, 35.0)
		teddyAt(L(-12, -7, u), 0.5, -90, t)
		hop(P.bunny, L(-6, -1, u), RY, 0.5, -90, t, 8, 0.4)
	end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	EP.shots = {
		{0.00, 2.10, V(4.0, 1.8, 16.5), V(3.4, 2.0, 15.9), V(-11, 10, 0.5), V(-9, 11, 0.5), 70, false, 4},
		{2.10, 4.45, V(2.6, 3.2, 12.4), V(2.3, 3.0, 12.6), V(0.8, 2.0, 18.0), V(0.8, 1.6, 16.5), 54},
		{4.45, 5.60, V(-8.0, 2.5, -15.0), V(-8.0, 2.8, -14.5), V(-8.5, 10, 0.5), V(-7.5, 10.5, 0.5), 74},
		{5.60, 7.50, V(306.0, 7.4, 10.0), V(306.5, 7.0, 9.4), V(309.0, 3.2, 5.2), V(309.0, 3.2, 5.2), 54},
		{7.50, 9.60, V(-6.5, 4.5, 2.5), V(-6.3, 4.3, 3.0), V(-0.5, 5.0, 12.8), V(-2.5, 2.5, 12.8), 62},
		{9.60, 11.30, V(19.0, 3.8, 11.2), V(18.4, 3.7, 11.1), V(4.0, 3.2, 11.0), V(4.0, 3.2, 11.0), 50},
		{11.30, 13.00, V(12.5, 4.4, 12.8), V(12.0, 4.3, 12.6), V(3.5, 3.6, 11.0), V(3.3, 3.6, 11.0), 52},
		{13.00, 15.60, V(305.6, 7.6, 10.2), V(306.2, 7.0, 9.4), V(309.0, 3.3, 5.2), V(309.0, 3.3, 5.2), 54},
		{15.60, 17.70, V(305.0, 6.0, 11.0), V(305.4, 5.8, 10.5), V(308.6, 3.6, 6.2), V(308.4, 3.4, 6.8), 54},
		{17.70, 19.00, V(2.0, 1.6, 11.3), V(1.6, 1.5, 11.3), V(-10, 2.0, 11.0), V(-8, 2.0, 11.0), 56, false, -5},
		{19.00, 20.50, V(-16.0, 4.2, 11.3), V(-14.0, 4.0, 11.3), V(4, 1.8, 11.0), V(8, 1.8, 11.0), 56},
		{20.50, 22.00, V(6.5, 1.3, 11.4), V(6.0, 1.4, 11.4), V(-3, 3.2, 11.0), V(-3, 3.2, 11.0), 56},
		{22.00, 24.20, V(2.6, 4.2, 11.7), V(2.2, 4.1, 11.6), V(-2.5, 3.4, 10.7), V(-2.5, 3.4, 10.7), 52},
		{24.20, 25.15, V(4.0, 8.0, 5.0), V(4.5, 8.5, 4.5), V(-5.5, 1.8, 11.0), V(-5.5, 1.8, 11.0), 58},
		{25.15, 27.10, V(-1.0, 4.4, 14.6), V(-1.4, 4.4, 14.8), V(-5.2, 3.6, 19.4), V(-5.2, 3.6, 19.4), 54},
		{27.10, 29.60, V(4.5, 1.8, 11.3), V(4.2, 1.8, 11.3), V(-6, 2.6, 11.0), V(-4, 2.6, 11.0), 56},
		{29.60, 31.40, V(0.8, 4.2, 9.4), V(0.8, 4.0, 10.0), V(0.8, 2.6, 19.0), V(0.8, 2.6, 19.0), 54},
		{31.40, 33.20, V(305.6, 7.6, 10.2), V(306.0, 7.2, 9.8), V(309.0, 3.3, 5.6), V(309.0, 3.3, 6.0), 54},
		{33.20, 35.00, V(3.0, 1.6, 6.0), V(2.6, 1.8, 5.6), V(-9, 10, 0.5), V(-7, 11, 0.5), 62},
	}
end

return EP
