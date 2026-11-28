-- EP11: In this town, one person in every family isn't human. (Robot Son) 37.6 s
local EP = {duration = 37.6}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl, buddy
local home = workspace.Sets.Home
local P = {}
local popPart, popEm, sparkEm, grade, gradeOrig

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
local function fr(parent, x, y, w, h, col, z)
	local f = Instance.new("Frame"); f.Position = UDim2.fromScale(x, y); f.Size = UDim2.fromScale(w, h); f.BackgroundColor3 = col or C(255, 255, 255); f.BorderSizePixel = 0; f.ZIndex = z or 2; f.Parent = parent; return f
end
local function txt(parent, x, y, w, h, s, col)
	local l = Instance.new("TextLabel"); l.Position = UDim2.fromScale(x, y); l.Size = UDim2.fromScale(w, h); l.BackgroundTransparency = 1; l.Font = Enum.Font.FredokaOne
	l.TextScaled = true; l.Text = s; l.TextColor3 = col or C(255, 255, 255); l.ZIndex = 3; l.Parent = parent; return l
end

function EP.setup(E)
	local cast = workspace.Cast
	kid, mom, man, girl, buddy = cast.Kid, cast.Mom, cast.Man, cast.Girl, cast.Buddy
	E.dress(kid, {top = "hoodie", color = C(250, 150, 50), accent = C(255, 255, 255), mark = "bolt", bottom = "jeans"})
	E.dress(mom, {top = "cardigan", color = C(70, 150, 170), bottom = "slacks", bcolor = C(70, 60, 90), shoes = C(150, 70, 60)})
	E.dress(man, {top = "shirt", color = C(120, 140, 170), tie = C(60, 60, 80), bottom = "slacks", bcolor = C(60, 60, 70), shoes = C(30, 30, 30)})
	E.dress(girl, {top = "tee", color = C(250, 190, 60), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(60, 90, 160)})
	E.dress(buddy, {top = "tee", color = C(220, 60, 60), mark = "stripe", accent = C(255, 255, 255), bottom = "jeans"})
	EP.castList = {kid, mom, man, girl, buddy}
	grade = game.Lighting:FindFirstChild("Grade"); if grade then gradeOrig = {grade.Saturation, grade.TintColor} end
	local diary = home:FindFirstChild("Diary"); if diary then diary:PivotTo(CFrame.new(0, -300, 0)) end
	for _, n in ipairs({"Tank", "Chute", "Clouds", "Umbrella", "Bolt", "Bird"}) do for _, m in ipairs(workspace:GetChildren()) do if m.Name == n and m:IsA("Model") then m:PivotTo(CFrame.new(0, -300, 0)) end end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	-- blueprint board on the east wall
	local bp = part(V(0.2, 5.0, 7.0), C(30, 80, 170)); bp.CFrame = CFrame.new(314.35, 5.6, -6) ; P.bp = bp
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Left; sg.CanvasSize = Vector2.new(700, 500); sg.LightInfluence = 0; sg.Parent = bp
	local bg = fr(sg, 0, 0, 1, 1, C(30, 80, 170), 1)
	for i = 1, 13 do fr(bg, i / 14, 0, 0.003, 1, C(90, 140, 220), 1) end
	for i = 1, 9 do fr(bg, 0, i / 10, 1, 0.004, C(90, 140, 220), 1) end
	local head = fr(bg, 0.3, 0.16, 0.4, 0.56, C(30, 80, 170), 2); local st = Instance.new("UIStroke", head); st.Color = C(255, 255, 255); st.Thickness = 5
	for k = 0, 4 do fr(bg, 0.3 + k * 0.08, 0.08 + (k % 2) * 0.03, 0.08, 0.1, C(255, 255, 255), 2) end
	fr(bg, 0.39, 0.34, 0.05, 0.08, C(255, 255, 255), 3); fr(bg, 0.56, 0.34, 0.05, 0.08, C(255, 255, 255), 3)
	fr(bg, 0.42, 0.55, 0.16, 0.025, C(255, 255, 255), 3); fr(bg, 0.40, 0.52, 0.025, 0.04, C(255, 255, 255), 3); fr(bg, 0.575, 0.52, 0.025, 0.04, C(255, 255, 255), 3)
	txt(bg, 0.03, 0.8, 0.94, 0.14, "PROJECT: OUR SON  v2.0", C(255, 255, 255))
	txt(bg, 0.74, 0.25, 0.24, 0.1, "KINDNESS: 100%", C(255, 240, 120))
	txt(bg, 0.02, 0.25, 0.26, 0.1, "BATTERY: FOREVER", C(255, 240, 120))
	-- photo frame for the flashback
	local ph = part(V(1.2, 1.5, 0.15), C(120, 80, 50)); P.photo = ph
	local sg2 = Instance.new("SurfaceGui"); sg2.Face = Enum.NormalId.Front; sg2.CanvasSize = Vector2.new(120, 150); sg2.LightInfluence = 0; sg2.Parent = ph
	local pbg = fr(sg2, 0.08, 0.08, 0.84, 0.84, C(180, 220, 250), 1); txt(pbg, 0, 0.15, 1, 0.7, "♥", C(230, 70, 90))
	P.plate = part(V(1.0, 0.1, 1.0), C(250, 250, 250), nil, Enum.PartType.Cylinder)
	P.cake = part(V(0.6, 0.45, 0.6), C(240, 170, 190))
	popPart = part(V(1, 1, 1), C(0, 0, 0)); popPart.Transparency = 1
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.4, 0.8); popEm.Speed = NumberRange.new(4, 9)
	popEm.SpreadAngle = Vector2.new(180, 180); popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(120, 220, 255), C(255, 255, 255)); popEm.LightEmission = 1; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	local function spark(c, n, dy) return function() popPart.Position = E.head(c) + V(0, dy or 0.2, 0); popEm:Emit(n or 25) end end
	E.at(1.3, spark(kid, 30)); E.at(5.3, spark(girl, 20)); E.at(19.8, spark(kid, 35)); E.at(35.7, spark(kid, 40)); E.at(14.0, spark(kid, 12, 1.6))
end

EP.anims = {"idle", "wave", "laugh", "joy", "sad", "walk", "sit", "carry"}
EP.clock = {{0, 14}, {5.79, 14}, {5.8, 19}, {33.43, 19}, {33.44, 14}, {38, 15}}

function EP.update(E, t)
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	E.scale(kid, 0.88); E.scale(mom, 1.0); E.scale(man, 1.05); E.scale(girl, 0.85); E.scale(buddy, 0.88)
	local fb = (t >= 21.0 and t < 23.68)
	if grade and gradeOrig then grade.Saturation = fb and -0.5 or gradeOrig[1]; grade.TintColor = fb and C(255, 228, 185) or gradeOrig[2] end
	home.Backdrop.Color = (t >= 5.8 and t < 33.44) and C(40, 50, 100) or C(140, 190, 240)
	for _, k in ipairs({"photo", "plate", "cake"}) do hide(P[k]) end
	local function sit(c, x, y, z, yaw) E.place(c, x, y, z, yaw, -0.35); E.play(c, "sit") end

	if t < 3.0 then -- hook: my face glitches
		E.place(kid, 5, 0.8, 11, 0); E.play(kid, "idle")
		local g = (t >= 1.3 and t < 3.0) and ((t * 9) % 1 < 0.7)
		E.face(kid, g and "robot" or "smile")
	elseif t < 5.8 then -- it's always the nicest one
		E.place(girl, -1.4, 0.8, 11, 0); E.play(girl, "wave"); E.face(girl, (t >= 5.3 and t < 5.6) and "robot" or "happy")
		E.place(buddy, 1.4, 0.8, 11, 0); E.play(buddy, "idle"); E.face(buddy, t < 5.3 and "smile" or "shocked")
	elseif t < 14.72 then -- at the dinner table, every family tests each other
		sit(kid, 298, 2.4, -0.9, 0); sit(mom, 302, 2.4, -0.9, 0)
		E.place(man, 295.4, 0.5, -4, -90); E.play(man, "idle")
		E.face(man, "neutral"); E.face(mom, "neutral")
		E.face(kid, t < 8.48 and "nervous" or "smile")
		P.cake.CFrame = CFrame.new(300, 3.75, -4)
		if t >= 8.48 and t < 10.08 then
			local u = S(t, 8.6, 9.6)
			P.plate.CFrame = CFrame.new(V(298, 3.6, -3.2):Lerp(V(296.5, 3.6, -4), u)) * CFrame.Angles(0, 0, math.rad(90))
		end
	elseif t < 19.44 then -- the blueprints in the garage
		E.place(kid, 309.5, 0.5, -6, -90); E.play(kid, "idle"); E.face(kid, t < 16.5 and "nervous" or "shocked")
	elseif t < 21.0 then -- I'm a robot
		E.place(kid, 309.5, 0.5, -6, -90); E.play(kid, "sad")
		E.face(kid, ((t * 7) % 1 < 0.6) and "robot" or "shocked")
	elseif t < 23.68 then -- flashback: they lost their real son
		sit(man, 298, 2.4, -0.9, 0); sit(mom, 302, 2.4, -0.9, 0)
		E.face(man, "sad"); E.face(mom, "cry")
		P.photo.CFrame = CFrame.new(300, 4.3, -3.2) * CFrame.Angles(math.rad(-12), math.pi, 0)
	elseif t < 26.32 then -- I ran to my room, Mom knocked
		sit(kid, 307.4, 2.75, 6, 90); E.face(kid, "cry")
		E.place(mom, 301.0, 0.5, 6, -90); E.play(mom, t >= 25.1 and "wave" or "idle"); E.face(mom, "sad")
	else -- we built you to be kind... but you chose to love us
		sit(kid, 307.4, 2.75, 6.3, 90); sit(mom, 307.4, 2.75, 4.2, 90)
		if t < 33.44 then
			E.face(mom, t < 29.0 and "sad" or "smile")
			E.face(kid, t < 30.3 and "cry" or (t < 32.0 and "sad" or "smile"))
		end
		if t >= 33.44 then -- out on the street, not hiding it anymore
			E.place(kid, 5, 0.8, 11, 0); E.play(kid, t < 35.7 and "wave" or "joy")
			E.face(kid, t < 35.7 and "happy" or ((t < 36.6) and "robot" or "wink"))
			E.place(girl, 1.4, 0.8, 11.6, E.yawTo(1.4, 11.6, 5, 11)); E.play(girl, "wave"); E.face(girl, "happy")
			E.place(buddy, -1.4, 0.8, 11.6, E.yawTo(-1.4, 11.6, 5, 11)); E.play(buddy, "wave"); E.face(buddy, "smile")
			far(mom)
		end
	end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	EP.shots = {
		{0.00, 3.00, E.CU(kid, 2.6, 0, 0.2), E.CU(kid, 1.9, 0, 0.2), E.H(kid, 0.2), E.H(kid, 0.2), 44, true},
		{3.00, 5.80, V(0, 4.2, 5.0), V(0, 4.0, 6.0), V(0, 3.4, 11), V(0, 3.5, 11), 50},
		{5.80, 8.48, V(299.6, 5.4, -11.0), V(299.8, 5.2, -10.0), V(299.4, 3.4, -1.5), V(299.6, 3.4, -1.5), 56},
		{8.48, 10.08, V(298.6, 4.5, -5.6), V(298.4, 4.4, -5.2), E.H(man, 0.0), E.H(man, 0.0), 46, true},
		{10.08, 11.76, E.CU(mom, 2.6, 0, 0.15), E.CU(mom, 2.2, 0, 0.15), E.H(mom, 0.0), E.H(mom, 0.0), 44, true},
		{11.76, 14.72, E.CU(kid, 2.6, 0, 0.15), E.CU(kid, 2.0, 0, 0.15), E.H(kid, 0.1), E.H(kid, 0.1), 44, true},
		{14.72, 17.84, V(305.6, 5.4, -2.6), V(306.4, 5.2, -3.4), V(314.3, 5.2, -6), V(314.3, 5.4, -6), 54},
		{17.84, 19.44, V(310.8, 5.6, -6), V(311.4, 5.6, -6), V(314.3, 5.6, -6), V(314.3, 5.6, -6), 46},
		{19.44, 21.00, E.CU(kid, 2.3, 0, 0.1), E.CU(kid, 1.9, 0, 0.1), E.H(kid, 0.0), E.H(kid, 0.0), 44, true},
		{21.00, 23.68, V(300, 5.0, -10.6), V(300, 4.8, -9.6), V(300, 3.6, -1.6), V(300, 3.5, -1.6), 50},
		{23.68, 26.32, V(304.4, 6.4, 12.6), V(304.6, 6.2, 11.8), V(304.4, 4.2, 5.5), V(304.6, 4.2, 5.5), 58},
		{26.32, 29.00, E.CU(mom, 2.5, 0, 0.1), E.CU(mom, 2.1, 0, 0.1), E.H(mom, 0.0), E.H(mom, 0.0), 44, true},
		{29.00, 33.44, V(301.6, 6.0, 5.25), V(302.4, 5.9, 5.25), V(307.4, 5.0, 5.25), V(307.4, 5.0, 5.25), 50},
		{33.44, 35.70, V(4.0, 4.6, 3.6), V(4.4, 4.4, 4.6), V(3.0, 3.4, 11), V(3.6, 3.4, 11), 54},
		{35.70, 37.60, E.CU(kid, 2.6, 0, 0.2), E.CU(kid, 2.0, 0, 0.2), E.H(kid, 0.2), E.H(kid, 0.2), 44, true},
	}
end

return EP
