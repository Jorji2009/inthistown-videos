-- EP16: In this town, every time you lie, your head gets bigger. (huss huss huss) voice 26.1 s
local EP = {duration = 27.0, fadeIn = 0.03}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl, gma, buddy
local P = {}
local popPart, popEm, waterEm, tearEm
local SY, RY = 0.8, 0.5
local DX, DZ = 0.8, 8.6        -- dad's spot on the road in front of the houses
local GX, GZ = -14, 11.8       -- the girl's demo spot
local RZ = 7.4                 -- running / rolling lane
local SPEED = 8

local function far(c) c.HumanoidRootPart.CFrame = CFrame.new(0, -300, 0) end
local function L(a, b, u) return a + (b - a) * math.clamp(u, 0, 1) end
local function S(t, a, b) return math.clamp((t - a) / (b - a), 0, 1) end
local function sm(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
local function pop(u) u = math.clamp(u, 0, 1); return 1 - (1 - u) ^ 3 end
local function back(u) u = math.clamp(u, 0, 1); local s = 2.2; return 1 + (s + 1) * (u - 1) ^ 3 + s * (u - 1) ^ 2 end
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

-- big heads: an anchored copy of head + hair that is scaled up and sits on the neck; the real head stays inside it
local BIG = {}
local function makeBig(c, w)
	local m = Instance.new("Model"); m.Name = "Big" .. c.Name; m.Parent = w
	local head = c.ClassicHead
	local hc
	for _, p in ipairs(c:GetChildren()) do
		if p:IsA("BasePart") and (p == head or p.Name == "Hair" or p.Name == "Extra" or p.Name == "Glasses") then
			local q = p:Clone()
			for _, d in ipairs(q:GetDescendants()) do if not (d:IsA("Decal") or d:IsA("DataModelMesh") or d:IsA("SurfaceAppearance")) then d:Destroy() end end
			q.Anchored = true; q.CanCollide = false; q.Massless = true; q.CFrame = p.CFrame; q.Parent = m
			if p == head then hc = q end
		end
	end
	m.PrimaryPart = hc
	BIG[c] = {m = m, hh = 1.45 * c:GetScale(), d0 = (head.Position - c.HumanoidRootPart.Position).Y, k = 1}
end
local function bigCF(c, k) local b = BIG[c]; return c.ClassicHead.CFrame * CFrame.new(0, (k - 1) * b.hh / 2, 0) end
local function setBig(c, k, cf)
	local b = BIG[c]; b.k = k
	if k <= 1.01 then hide(b.m); return end
	if math.abs(b.m:GetScale() - k) > 1e-3 then b.m:ScaleTo(k) end
	b.m:PivotTo(cf or bigCF(c, k))
end
local function face(E, c, kind) E.face(c, kind); if BIG[c] then E.face(BIG[c].m, kind) end end
local function headTop(c) local b = BIG[c]; local k = b and b.k or 1; return (b and k > 1.01 and b.m:GetPivot().Position or c.ClassicHead.Position) + V(0, (k > 1.5 and k * 0.5 * 1.45 + 0.2 or 1.5) * c:GetScale(), 0) end

local RUN = {}

function EP.setup(E)
	local cast = workspace.Cast
	kid, mom, man, girl, gma, buddy = cast.Kid, cast.Mom, cast.Man, cast.Girl, cast.Grandma, cast.Buddy
	E.dress(kid, {top = "hoodie", color = C(240, 60, 70), accent = C(255, 255, 255), mark = "star", bottom = "jeans"})
	E.dress(mom, {top = "sweater", color = C(150, 90, 200), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(man, {top = "shirt", color = C(90, 170, 220), tie = C(40, 40, 90), bottom = "slacks", bcolor = C(70, 70, 80), shoes = C(40, 30, 30)})
	E.dress(girl, {top = "tee", color = C(255, 205, 60), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(60, 90, 160)})
	E.dress(gma, {top = "sweater", color = C(220, 110, 150), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(90, 80, 110), shoes = C(80, 50, 50)})
	E.dress(buddy, {top = "hoodie", color = C(60, 200, 120), accent = C(255, 255, 255), bottom = "jeans"})
	EP.castList = {kid, mom, man, girl, gma, buddy}
	RUN = {mom, kid, girl, buddy, gma}
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and ({Tank = 1, Chute = 1, Clouds = 1, Umbrella = 1, Bolt = 1, Bird = 1, Under = 1, Ep4 = 1, Ep7 = 1, Ep8 = 1, Ep9 = 1, Ep12 = 1, Ep13 = 1, Ep14 = 1, Ep15 = 1})[m.Name] then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	for _, p in ipairs(workspace.Town.Props:GetDescendants()) do
		if p:IsA("BasePart") and math.abs(p.Position.Z - 12.8) < 0.6 and (math.abs(p.Position.X - DX) < 7 or math.abs(p.Position.X - GX) < 6) then p.CFrame = p.CFrame + V(0, -300, 0) end
	end
	local oldw = workspace:FindFirstChild("Ep16"); if oldw then oldw:Destroy() end
	local w = Instance.new("Model"); w.Name = "Ep16"; w.Parent = workspace
	-- big heads, made at the episode scale with the rig upright
	E.scale(man, 1.0); E.scale(girl, 0.85)
	E.place(man, DX, RY, DZ, 0); E.place(girl, GX, SY, GZ, 0)
	task.wait(0.1)
	makeBig(man, w); makeBig(girl, w)
	-- tears
	local tp = part(V(0.2, 0.2, 0.2), C(0, 0, 0), nil, nil, w); tp.Transparency = 1; P.tearPart = tp
	tearEm = Instance.new("ParticleEmitter"); tearEm.Rate = 0; tearEm.Lifetime = NumberRange.new(0.5, 0.8); tearEm.Speed = NumberRange.new(4, 7)
	tearEm.SpreadAngle = Vector2.new(25, 25); tearEm.Acceleration = V(0, -30, 0); tearEm.EmissionDirection = Enum.NormalId.Front
	tearEm.Size = NumberSequence.new(0.5); tearEm.Color = ColorSequence.new(C(110, 190, 255)); tearEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; tearEm.LightEmission = 0.3; tearEm.Parent = tp
	-- the map and the broken pipe
	P.map = part(V(1.6, 1.1, 0.05), C(240, 225, 180), nil, nil, w)
	local msg = Instance.new("SurfaceGui"); msg.Face = Enum.NormalId.Front; msg.Parent = P.map; msg.CanvasSize = Vector2.new(160, 110)
	local ml = Instance.new("TextLabel"); ml.Size = UDim2.fromScale(1, 1); ml.BackgroundTransparency = 1; ml.Font = Enum.Font.FredokaOne; ml.TextScaled = true; ml.Text = "MAP"; ml.Rotation = 180; ml.TextColor3 = C(150, 90, 40); ml.Parent = msg
	P.hydrant = part(V(0.8, 1.6, 0.8), C(220, 40, 40), nil, Enum.PartType.Cylinder, w)
	waterEm = Instance.new("ParticleEmitter"); waterEm.Rate = 0; waterEm.Lifetime = NumberRange.new(0.8, 1.2); waterEm.Speed = NumberRange.new(14, 20)
	waterEm.SpreadAngle = Vector2.new(12, 12); waterEm.Acceleration = V(0, -25, 0); waterEm.EmissionDirection = Enum.NormalId.Right
	waterEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1.4)}); waterEm.Transparency = NumberSequence.new(0.2, 0.8)
	waterEm.Color = ColorSequence.new(C(140, 210, 255)); waterEm.Texture = "rbxasset://textures/particles/smoke_main.dds"; waterEm.Parent = P.hydrant
	-- labels
	P.say = label("", C(255, 255, 255), 0.9)
	P.big = label("BIGGER!", C(255, 220, 60), 0.75, C(170, 40, 20))
	P.huss = {}
	for i = 1, 3 do P.huss[i] = label("HUSS!", C(255, 255, 255), 0.62, C(200, 30, 120)) end
	-- pops
	popPart = part(V(1, 1, 1), C(0, 0, 0), nil, nil, w); popPart.Transparency = 1
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.4, 0.9); popEm.Speed = NumberRange.new(8, 16)
	popEm.SpreadAngle = Vector2.new(180, 180); popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.0), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(255, 230, 120), C(255, 255, 255)); popEm.LightEmission = 0.8; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	local function burst(c, n) return function() popPart.Position = BIG[c].m:GetPivot().Position; popEm:Emit(n) end end
	E.at(2.92, burst(girl, 40)); E.at(7.4, burst(man, 40)); E.at(9.4, burst(man, 60)); E.at(11.68, burst(man, 90))
	E.at(22.9, function() popPart.Position = man.ClassicHead.Position; popEm:Emit(100) end)
end

EP.anims = {"idle", "gwalk", "joy", "laugh", "sad", "wave", "carry"}
EP.clock = {{0, 14.5}, {30, 14.5}}
local HUSS = {16.24, 16.64, 17.12}
function EP.shake(t)
	local function k(a, s, d) d = d or 0.3; return (t >= a and t < a + d) and s * (1 - (t - a) / d) or 0 end
	local m = math.max(k(2.92, 0.15), k(7.4, 0.2), k(9.4, 0.25), k(11.68, 0.5), k(22.76, 0.3))
	for _, h in ipairs(HUSS) do m = math.max(m, k(h, 0.15)) end
	if (t < 1.6) or (t >= 13.4 and t < 19.2) then m = math.max(m, 0.06) end -- rumble
	return m
end

-- dad's head size over the story
local function dadK(t)
	if t < 1.6 then return 5 end
	if t < 7.4 then return 1 end
	if t < 9.4 then return L(1, 1.8, back(S(t, 7.4, 7.7))) end
	if t < 11.68 then return L(1.8, 2.8, back(S(t, 9.4, 9.7))) end
	if t < 22.76 then return L(2.8, 5, back(S(t, 11.68, 12.1))) end
	return L(5, 1, back(S(t, 22.76, 23.1)))
end

-- the rolling head (with the little body dangling from it), along the lane heading +x
local function roll(E, x, k, yawDeg)
	local b = BIG[man]
	local r = k * b.hh / 2
	local ang = (x - DX) / r
	local cf = CFrame.new(x, RY + r, RZ) * CFrame.Angles(0, 0, -ang) * CFrame.Angles(0, math.rad(yawDeg or -90), 0)
	setBig(man, k, cf)
	man.HumanoidRootPart.CFrame = cf * CFrame.new(0, -((k - 1) * b.hh / 2 + b.d0), 0)
	E.play(man, "joy"); face(E, man, "scared")
end
local function runLine(E, t, list, lead)
	for i, c in ipairs(list) do
		local x, z = lead - (i - 1) * 2.4, RZ + ((i % 2 == 0) and 1.2 or -1.2)
		E.place(c, x, RY, z, -90, math.abs(math.sin(t * 9 + i)) * 0.35); E.play(c, "gwalk", 0.1, 2.6); E.face(c, "scared")
	end
end
local function hussAt(t) for k, a in ipairs(HUSS) do if t >= a and t < a + 0.35 then return k, a end end end

function EP.update(E, t)
	P.t = t
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	E.scale(kid, 0.88); E.scale(mom, 1.0); E.scale(man, 1.0); E.scale(girl, 0.85); E.scale(gma, 0.95); E.scale(buddy, 0.9)
	hide(BIG[man].m); hide(BIG[girl].m); hide(P.map); hide(P.hydrant)
	show(P.say, nil, false); show(P.big, nil, false); for i = 1, 3 do show(P.huss[i], nil, false) end
	waterEm.Rate = 0; tearEm.Rate = 0
	local k = dadK(t)

	if t < 1.6 or (t >= 15.64 and t < 19.17) then -- the head rolls down the street, the town runs ahead of it
		local t0 = t < 1.6 and 0 or 15.64
		local hx = (t < 1.6 and -30 or 30) + SPEED * (t - t0)
		roll(E, hx, 5)
		runLine(E, t, RUN, hx + 11)
		P.lead = hx + 11
		local h, a = hussAt(t)
		if h then local c = RUN[h]; show(P.huss[h], headTop(c), true, "HUSS!", 1 + 0.35 * (1 - S(t, a, a + 0.15))) end
		return
	end
	if t < 3.76 then -- the rule: the girl lies, her head pops
		E.place(girl, GX, SY, GZ, 0); E.play(girl, "idle")
		local gk = t < 2.92 and 1 or L(1, 1.9, back(S(t, 2.92, 3.25)))
		setBig(girl, gk); face(E, girl, t < 2.92 and "smile" or "shocked")
		if t > 1.68 and t < 2.92 then show(P.say, headTop(girl), true, "\"I did my homework!\"") end
		if t >= 2.92 then show(P.big, headTop(girl), true, "BIGGER!", 1 + 0.3 * (1 - S(t, 2.92, 3.2))) end
		return
	end
	-- dad on the road in front of the houses
	E.place(man, DX, RY, DZ, 0)
	if t < 6.08 then
		E.play(man, "idle"); setBig(man, 1); face(E, man, "determined")
		return
	end
	if t < 8.24 then -- I'm not lost
		E.play(man, "carry"); setBig(man, k); face(E, man, t < 7.4 and "smile" or "shocked")
		P.map.CFrame = CFrame.new(man.UpperTorso.Position + V(0, 0.2, -1.0)) * CFrame.Angles(-0.25, 0, 0)
		if t < 7.4 then show(P.say, headTop(man), true, "\"I'm not lost.\"") else show(P.big, headTop(man), true, "BIGGER!", 1 + 0.3 * (1 - S(t, 7.4, 7.7))) end
		return
	end
	if t < 10.28 then -- I can fix it
		E.play(man, "idle"); setBig(man, k); face(E, man, t < 9.4 and "determined" or "nervous")
		P.hydrant.CFrame = CFrame.new(DX + 2.2, RY + 0.8, DZ) * CFrame.Angles(0, 0, math.pi / 2); waterEm.Rate = 120
		if t < 9.4 then show(P.say, headTop(man), true, "\"I can fix it.\"") else show(P.big, headTop(man), true, "BIGGER!!", 1 + 0.3 * (1 - S(t, 9.4, 9.7))) end
		return
	end
	if t < 12.88 then -- I'm not crying
		E.play(man, "sad"); setBig(man, k); face(E, man, "cry")
		local bh = BIG[man].m:GetPivot()
		P.tearPart.CFrame = bh * CFrame.new(0, 0, -0.6 * k); tearEm.Rate = 40
		if t < 11.68 then show(P.say, headTop(man), true, "\"I'm not crying.\"") else show(P.big, headTop(man), true, "HUGE!!!", 1.4 + 0.4 * (1 - S(t, 11.68, 12.0))) end
		return
	end
	if t < 15.64 then -- it starts rolling
		local u = S(t, 13.4, 15.64)
		if t < 13.4 then E.play(man, "sad"); setBig(man, 5); face(E, man, "nervous")
		else roll(E, DX + 9 * u * u, 5) end
		for i, c in ipairs({mom, kid, girl}) do
			E.place(c, DX + 6 + i * 2.2, SY, 11.6, 0); E.play(c, "idle"); E.face(c, "shocked")
		end
		return
	end
	-- he finally said it
	E.play(man, t < 22.76 and "sad" or (t < 23.6 and "joy" or "laugh")); setBig(man, k)
	face(E, man, t < 22.76 and "sad" or "laugh")
	if t >= 21.84 and t < 22.76 then show(P.say, headTop(man), true, "\"I was wrong.\"") end
	if t >= 23.3 then
		for i, c in ipairs({mom, kid, girl}) do
			local x = DX + ({-2.5, 2.4, 1.3})[i]; E.place(c, x, RY, DZ + ({0.2, 0.2, 1.6})[i], ({20, -20, -10})[i])
			E.play(c, "laugh"); E.face(c, "laugh")
		end
	end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	local function ahead(dx, y, dz) return function() return V((P.lead or 0) + dx, y, RZ + (dz or 0)) end end
	local function headAt(dy) return function() return BIG[man].m:GetPivot().Position + V(0, dy or 0, 0) end end
	EP.shots = {
		{0.00, 1.60, ahead(9, 6.5, 0.6), ahead(8, 6.7, 0.6), ahead(-11, 5.2, 0), ahead(-11, 5.6, 0), 66, true, 4},
		{1.60, 3.76, V(GX, 4.6, GZ - 9.0), V(GX, 4.5, GZ - 8.0), V(GX, 4.0, GZ), V(GX, 4.3, GZ), 52},
		{3.76, 6.08, V(DX + 0.4, 4.0, DZ - 8.4), V(DX + 0.3, 3.9, DZ - 7.4), V(DX, 3.4, DZ), V(DX, 3.5, DZ), 52},
		{6.08, 8.24, V(DX + 0.4, 4.4, DZ - 9.4), V(DX + 0.3, 4.4, DZ - 8.8), V(DX, 4.0, DZ), V(DX, 4.4, DZ), 54},
		{8.24, 10.28, V(DX + 1.6, 4.6, DZ - 11.0), V(DX + 1.4, 4.6, DZ - 10.4), V(DX + 0.8, 4.4, DZ), V(DX + 0.8, 4.8, DZ), 56},
		{10.28, 11.68, V(DX + 0.4, 4.0, DZ - 13.0), V(DX + 0.4, 3.8, DZ - 13.6), V(DX, 5.0, DZ), V(DX, 5.2, DZ), 58, false, 3},
		{11.68, 12.88, V(DX + 0.4, 3.0, DZ - 21.0), V(DX + 0.4, 2.6, DZ - 22.0), V(DX, 6.2, DZ), V(DX, 6.6, DZ), 62, false, -3},
		{12.88, 15.64, V(DX + 4.5, 5.6, DZ - 24.0), V(DX + 8, 5.6, DZ - 24.0), V(DX + 2, 5.0, DZ), V(DX + 8, 4.4, DZ), 58},
		{15.64, 19.17, ahead(9, 6.5, 0.6), ahead(8, 6.7, 0.6), ahead(-11, 5.2, 0), ahead(-11, 5.6, 0), 66, true, -4},
		{19.17, 21.84, V(DX + 0.4, 5.4, DZ - 23.0), V(DX + 0.4, 5.4, DZ - 21.5), V(DX, 6.0, DZ), V(DX, 6.0, DZ), 56},
		{21.84, 23.30, V(DX + 0.3, 6.4, DZ - 22.0), V(DX + 0.3, 4.8, DZ - 10.0), V(DX, 7.0, DZ), V(DX, 3.8, DZ), 56},
		{23.30, 27.00, V(DX, 4.0, DZ - 9.6), V(DX, 4.2, DZ - 10.6), V(DX, 3.2, DZ - 1), V(DX, 3.4, DZ - 1), 56},
	}
end

return EP
