-- EP14: In this town, everybody goes out partying... except me. (huss huss huss) voice 23.7 s
local EP = {duration = 25.0, fadeIn = 0.03}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl, gma, buddy
local P = {}
local popPart, popEm, confA, confB, grade, gradeOrig
local SY, RY = 0.8, 0.5
local HX, HZ = 0.8, 20.9          -- the kid's house door (House6)
local WX, WZ = -3.4, 19.3         -- the window frame left of the door
local RZ = 6.8                    -- running lane on the road
local SPEED = 8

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
-- labels: camera-facing parts with a SurfaceGui (BillboardGuis and AlwaysOnTop guis don't show in captures)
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
	pos = pos + (cam.CFrame.Position - pos).Unit * 1.2
	lb.p.CFrame = CFrame.lookAt(pos, pos - cam.CFrame.LookVector)
end
local function above(c, dy) return c.ClassicHead.Position + V(0, (dy or 1.6) * c:GetScale(), 0) end

-- the chant: three syllables 0.2 s apart in each group (from the mixed voice track)
local HUSS = {6.04, 10.76, 14.36, 22.49}
local function hussAt(t)
	for _, g in ipairs(HUSS) do
		for k = 0, 2 do local a = g + k * 0.2; if t >= a and t < a + 0.2 then return k + 1, a end end
	end
end

local RUN, GLOW = {}, {C(255, 60, 200), C(60, 255, 120), C(80, 200, 255), C(255, 220, 60), C(255, 120, 40), C(180, 90, 255)}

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
	RUN = {man, mom, girl, buddy, gma}
	grade = game.Lighting:FindFirstChild("Grade"); if grade then gradeOrig = {grade.Saturation, grade.TintColor, grade.Brightness} end
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and ({Tank = 1, Chute = 1, Clouds = 1, Umbrella = 1, Bolt = 1, Bird = 1, Under = 1, Ep4 = 1, Ep7 = 1, Ep8 = 1, Ep9 = 1, Ep12 = 1, Ep13 = 1})[m.Name] then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	for _, p in ipairs(workspace.Town.Props:GetDescendants()) do
		if p:IsA("BasePart") and math.abs(p.Position.Z - 12.8) < 0.6 and math.abs(p.Position.X - HX) < 7 then p.CFrame = p.CFrame + V(0, -300, 0) end
	end
	local oldw = workspace:FindFirstChild("Ep14"); if oldw then oldw:Destroy() end
	local w = Instance.new("Model"); w.Name = "Ep14"; w.Parent = workspace
	P.w = w
	-- window in a wall panel, warm light behind the kid
	local wall = C(236, 226, 205)
	local function blk(sz, cf, col, mat) local b = part(sz, col or wall, mat, nil, w); b.CFrame = cf; b.CastShadow = true; return b end
	blk(V(1.2, 7, 0.4), CFrame.new(WX - 2.2, SY + 3.5, WZ)); blk(V(1.2, 7, 0.4), CFrame.new(WX + 2.2, SY + 3.5, WZ))
	blk(V(5.6, 2.6, 0.4), CFrame.new(WX, SY + 1.3, WZ)); blk(V(5.6, 1.4, 0.4), CFrame.new(WX, SY + 6.3, WZ))
	local frame = C(255, 255, 255)
	blk(V(3.4, 0.25, 0.5), CFrame.new(WX, SY + 2.65, WZ), frame); blk(V(3.4, 0.25, 0.5), CFrame.new(WX, SY + 5.6, WZ), frame)
	blk(V(0.18, 3.0, 0.5), CFrame.new(WX, SY + 4.1, WZ), frame); blk(V(3.4, 0.16, 0.5), CFrame.new(WX, SY + 4.1, WZ), frame)
	local room = blk(V(5.6, 7, 0.2), CFrame.new(WX, SY + 3.5, WZ + 1.6), C(255, 200, 140))
	local rl = Instance.new("PointLight"); rl.Color = C(255, 190, 120); rl.Range = 9; rl.Brightness = 2.2; rl.Parent = room
	P.roomLight = rl
	-- glow sticks
	P.glow = {}
	for i, col in ipairs(GLOW) do
		local g = part(V(0.18, 1.1, 0.18), col, Enum.Material.Neon, nil, w)
		local pl = Instance.new("PointLight"); pl.Color = col; pl.Range = 6; pl.Brightness = 0.9; pl.Parent = g
		P.glow[i] = g
	end
	-- party: string lights, banner, coloured flood lights
	P.bulbs = {}
	for i = 1, 14 do local b = part(V(0.45, 0.45, 0.45), GLOW[(i - 1) % #GLOW + 1], Enum.Material.Neon, Enum.PartType.Ball, w); P.bulbs[i] = b end
	P.banner = part(V(8, 1.6, 0.1), C(255, 80, 160), nil, nil, w)
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.LightInfluence = 0; sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; sg.CanvasSize = Vector2.new(800, 160); sg.Parent = P.banner
	local bl = Instance.new("TextLabel"); bl.Size = UDim2.fromScale(1, 1); bl.BackgroundColor3 = C(255, 70, 150); bl.Font = Enum.Font.FredokaOne; bl.TextScaled = true; bl.TextColor3 = C(255, 255, 255); bl.Text = "HAPPY BIRTHDAY!"; bl.Parent = sg
	local bst = Instance.new("UIStroke"); bst.Thickness = 6; bst.Color = C(120, 20, 70); bst.Parent = bl
	P.flood = {}
	for i = 1, 3 do
		local f = part(V(0.3, 0.3, 0.3), C(0, 0, 0), nil, nil, w); f.Transparency = 1
		local pl = Instance.new("PointLight"); pl.Range = 14; pl.Brightness = 0; pl.Parent = f
		f.CFrame = CFrame.new(HX + (i - 2) * 4, SY + 6, HZ - 6); P.flood[i] = pl
	end
	-- labels
	P.huss = {}
	for i = 1, 3 do P.huss[i] = label("HUSS!", C(255, 255, 255), 0.62, C(200, 30, 120)) end
	P.surprise = label("SURPRISE!", C(255, 230, 60), 1.0, C(200, 30, 120))
	P.name = label("MOM", C(255, 255, 255), 0.45)
	-- bursts
	popPart = part(V(1, 1, 1), C(0, 0, 0), nil, nil, w); popPart.Transparency = 1
	local function em(cols, tex)
		local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.Lifetime = NumberRange.new(1.2, 2.2); e.Speed = NumberRange.new(10, 22)
		e.SpreadAngle = Vector2.new(70, 70); e.Acceleration = V(0, -14, 0); e.Drag = 1.5; e.RotSpeed = NumberRange.new(-300, 300); e.Rotation = NumberRange.new(0, 360)
		e.Size = NumberSequence.new(0.35); e.Color = cols; e.LightEmission = 0.05; e.Texture = tex; e.EmissionDirection = Enum.NormalId.Top; e.Parent = popPart
		return e
	end
	local sq = "rbxasset://textures/particles/sparkles_main.dds"
	confA = em(ColorSequence.new({ColorSequenceKeypoint.new(0, C(255, 60, 160)), ColorSequenceKeypoint.new(0.5, C(255, 230, 60)), ColorSequenceKeypoint.new(1, C(60, 200, 255))}), sq)
	confB = em(ColorSequence.new(C(120, 255, 140), C(200, 120, 255)), sq)
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.4, 0.8); popEm.Speed = NumberRange.new(6, 12)
	popEm.SpreadAngle = Vector2.new(180, 180); popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(255, 120, 220), C(255, 255, 255)); popEm.LightEmission = 0.3; popEm.Texture = sq; popEm.Parent = popPart
	local function confetti() popPart.Position = V(HX, SY + 5, HZ - 5); confA:Emit(140); confB:Emit(90); popEm:Emit(60) end
	E.at(19.6, confetti); E.at(20.6, confetti); E.at(22.5, confetti)
end

EP.anims = {"idle", "gwalk", "joy", "laugh", "sad", "wave"}
EP.clock = {{0, 0.5}, {40, 0.5}}
function EP.shake(t)
	local function k(a, s) return (t >= a and t < a + 0.25) and s * (1 - (t - a) / 0.25) or 0 end
	local m = k(19.6, 0.5)
	for _, g in ipairs(HUSS) do for j = 0, 2 do m = math.max(m, k(g + j * 0.2, 0.12)) end end
	return m
end

-- runner i (1 = leader) along the road, heading +x
local function runnerPos(i, lead, lane)
	return lead - (i - 1) * 2.4, (lane or RZ) + ((i % 2 == 0) and 0.7 or -0.7)
end
local function runLine(E, t, list, lead, lane)
	for i, c in ipairs(list) do
		local x, z = runnerPos(i, lead, lane)
		local bob = math.abs(math.sin(t * 9 + i)) * 0.35
		E.place(c, x, RY, z, -90, bob); E.play(c, "gwalk", 0.1, 2.6)
		E.face(c, "happy")
	end
end
local function glowFor(list)
	for i, g in ipairs(P.glow) do
		local c = list[i]
		if c then g.CFrame = c.RightHand.CFrame * CFrame.new(0, -0.5, 0) * CFrame.Angles(math.sin(os.clock() * 8 + i) * 0.6, 0, 0.3) else hide(g) end
	end
end
local function hussLabels(t, who)
	local k, a = hussAt(t)
	for i = 1, 3 do
		local c = who[((i - 1) % #who) + 1]
		show(P.huss[i], c and above(c, 1.4) + V(0, (i - 1) * 0.0, 0) or V(), k ~= nil and i == k and c ~= nil, "HUSS!", k and (1 + 0.35 * (1 - S(t, a, a + 0.15))) or 1)
	end
end

function EP.update(E, t)
	P.t = t
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	E.scale(kid, 0.88); E.scale(mom, 1.0); E.scale(man, 1.0); E.scale(girl, 0.85); E.scale(gma, 0.95); E.scale(buddy, 0.9)
	if grade and gradeOrig then grade.Brightness = gradeOrig[3] - 0.04; grade.TintColor = C(185, 195, 255) end
	for _, g in ipairs(P.glow) do hide(g) end
	for i = 1, 3 do show(P.huss[i], nil, false) end
	show(P.surprise, nil, false); show(P.name, nil, false)
	local party = t >= 19.6
	for i, b in ipairs(P.bulbs) do
		if party then
			local u = (i - 1) / (#P.bulbs - 1)
			b.CFrame = CFrame.new(HX - 6.5 + u * 13, SY + 8.2 - math.sin(u * math.pi * 3) ^ 2 * 0.5, HZ - 0.6)
			b.Color = GLOW[((i + math.floor(t * 6)) % #GLOW) + 1]
		else hide(b) end
	end
	if party then P.banner.CFrame = CFrame.new(HX, SY + 7.2, HZ - 0.5) * CFrame.Angles(0, 0, math.sin(t * 3) * 0.03) else hide(P.banner) end
	for i, pl in ipairs(P.flood) do pl.Brightness = party and 0.8 or 0; pl.Color = GLOW[((i + math.floor(t * 4)) % #GLOW) + 1] end

	if t < 2.72 or (t >= 6.0 and t < 8.0) or (t >= 10.72 and t < 12.16) then -- the crowd running at camera
		local t0 = t < 2.72 and 0 or (t < 8 and 6 or 10.72)
		local lead = (t < 2.72 and -30 or (t < 8 and 10 or 40)) + SPEED * (t - t0)
		runLine(E, t, RUN, lead); glowFor(RUN)
		if t >= 6 then hussLabels(t, RUN) end
		P.lead = lead
		return
	end
	if t < 6.0 then -- the kid at his window; they run past
		E.place(kid, WX, SY, WZ + 0.75, 0); E.play(kid, "idle"); E.face(kid, t < 4.4 and "sad" or "neutral")
		local lead = WX + SPEED * (t - 5.1)
		runLine(E, t, RUN, lead, 17.4); glowFor(RUN)
		return
	end
	if t < 10.72 then -- Mom. Dad. Even Grandma.
		local who, t0, sp = mom, 8.0, SPEED
		if t >= 8.8 then who, t0 = man, 8.8 end
		if t >= 9.52 then who, t0, sp = gma, 9.52, 10.5 end
		local lead = 60 + sp * (t - t0)
		E.place(who, lead, RY, RZ, -90, math.abs(math.sin(t * 10)) * 0.35); E.play(who, "gwalk", 0.1, who == gma and 3.4 or 2.6); E.face(who, who == gma and "determined" or "happy")
		glowFor({who})
		show(P.name, above(who, 1.5), true, who == mom and "MOM" or (who == man and "DAD" or "GRANDMA"))
		P.lead = lead
		return
	end
	if t < 15.6 then -- the kid joins at the back
		local list = {man, mom, girl, buddy, gma, kid}
		local lead = 80 + SPEED * (t - 12.16)
		runLine(E, t, list, lead); glowFor(list)
		E.face(kid, t < 14.32 and "determined" or "happy")
		if t >= 14.32 then hussLabels(t, list) end
		P.lead = lead
		return
	end
	if t < 17.72 then -- down the street, around the corner (from above)
		local list = {man, mom, girl, buddy, gma, kid}
		local lead = 120 + SPEED * (t - 15.6)
		runLine(E, t, list, lead); glowFor(list)
		P.lead = lead
		return
	end
	-- back home: the crowd stops in front of the kid's house
	local spots = {{man, 3.9, 15.4}, {mom, -2.3, 15.4}, {girl, 2.2, 16.8}, {buddy, -0.6, 16.9}, {gma, 0.8, 18.2}}
	for _, s in ipairs(spots) do
		E.place(s[1], s[2], SY, s[3], 0, party and math.abs(math.sin(t * 7 + s[2])) * 0.6 or 0)
		E.play(s[1], party and "joy" or "idle"); E.face(s[1], party and "laugh" or "smile")
	end
	if t < 18.9 or t >= 19.6 then glowFor({man, mom, girl, buddy, gma}) end
	E.place(kid, HX - 0.4, SY, 12.2, t < 19.6 and 180 or 0); E.play(kid, party and (t > 22 and "joy" or "laugh") or "idle")
	E.face(kid, t < 19.6 and "shocked" or (t < 22 and "happy" or "laugh"))
	if t >= 19.6 and t < 20.6 then show(P.surprise, V(HX, SY + 9.3, HZ - 2), true, nil, 1 + 0.3 * (1 - S(t, 19.6, 19.9))) end
	if t >= 22.4 then hussLabels(t, {mom, man, gma}) end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	local function ahead(dx, y, dz) return function() return V((P.lead or 0) + dx, y, RZ + (dz or 0)) end end
	EP.shots = {
		{0.00, 2.72, ahead(10.5, 2.2, 0.6), ahead(9.5, 2.4, 0.6), ahead(-4, 3.8, 0), ahead(-4, 4.0, 0), 60, true, 4},
		{2.72, 6.00, V(WX, 4.2, WZ - 7.6), V(WX, 4.2, WZ - 6.6), V(WX, 4.4, WZ), V(WX, 4.4, WZ), 46},
		{6.00, 8.00, ahead(10.5, 3.2, 0.4), ahead(9.5, 3.4, 0.4), ahead(-4, 4.2, 0), ahead(-4, 4.4, 0), 58, true, -4},
		{8.00, 8.80, ahead(7.0, 4.0, 0.6), ahead(6.6, 4.0, 0.6), ahead(0, 4.8, 0), ahead(0, 4.8, 0), 54, true, 5},
		{8.80, 9.52, ahead(7.0, 4.2, -0.6), ahead(6.6, 4.2, -0.6), ahead(0, 5.0, 0), ahead(0, 5.0, 0), 54, true, -5},
		{9.52, 10.72, function() return V(60 + SPEED * ((P.t or 9.52) - 9.52) + 8.5, 3.6, RZ + 0.8) end, function() return V(60 + SPEED * ((P.t or 9.52) - 9.52) + 8.5, 3.6, RZ + 0.8) end, ahead(0, 4.2, 0), ahead(0, 4.2, 0), 60, true},
		{10.72, 12.16, ahead(11, 3.4, 0.4), ahead(10, 3.2, 0.4), ahead(-4, 4.2, 0), ahead(-4, 4.0, 0), 60, true, 4},
		{12.16, 14.32, ahead(-20, 4.4, -1.2), ahead(-19.5, 4.2, -1.0), ahead(-6, 4.0, 0), ahead(-6, 4.0, 0), 56, true},
		{14.32, 15.60, ahead(11, 3.2, 0.4), ahead(10, 3.4, 0.4), ahead(-5, 4.2, 0), ahead(-5, 4.4, 0), 60, true, -4},
		{15.60, 17.72, ahead(2, 26, -2), ahead(4, 30, -2), ahead(-5, 0, 0), ahead(-4, 0, 0), 55, true},
		{17.72, 18.90, V(HX - 0.4, 5.0, 2.6), V(HX - 0.4, 4.8, 4.0), V(HX, 4.6, 16), V(HX, 4.6, 16), 56},
		{18.90, 19.60, V(HX - 0.4, 4.2, 16.0), V(HX - 0.4, 4.2, 15.4), V(HX - 0.4, 4.0, 12.2), V(HX - 0.4, 4.0, 12.2), 52},
		{19.60, 20.56, V(HX - 0.4, 5.6, 2.0), V(HX - 0.4, 5.2, 3.6), V(HX, 5.6, 16), V(HX, 5.4, 16), 62, false, 3},
		{20.56, 22.00, V(HX - 0.4, 4.6, 7.4), V(HX - 0.4, 4.5, 8.2), V(HX - 0.4, 4.1, 12.2), V(HX - 0.4, 4.1, 12.2), 54},
		{22.00, 25.00, V(HX - 0.4, 5.0, 3.6), V(HX - 0.4, 5.3, 2.6), V(HX, 4.6, 16), V(HX, 5.0, 16), 60, false, -3},
	}
end

return EP
