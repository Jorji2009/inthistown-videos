-- A2: In this town, every time you scream, your hair turns gold. (current town, dusk -> blackout night) voice 21.2 s
local EP = {duration = 22.4, fadeIn = 0.02}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl, gma, buddy
local P = {}
local popPart, popEm
local SY = 0.8                  -- sidewalk top
local KX, KZ = 8, -9.9          -- kid's spot in front of the pink house (door at x 9, z -12.3)
local GOLD = C(255, 205, 40)
local function far(c) c.HumanoidRootPart.CFrame = CFrame.new(0, -300, 0) end
local function L(a, b, u) return a + (b - a) * math.clamp(u, 0, 1) end
local function S(t, a, b) return math.clamp((t - a) / (b - a), 0, 1) end
local function hide(p) p.CFrame = CFrame.new(0, -300, 0) end
local function part(sz, col, mat, shape, parent)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p.Size = sz; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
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
	pos = pos + (cam.CFrame.Position - pos).Unit * 3
	lb.p.CFrame = CFrame.lookAt(pos, pos - cam.CFrame.LookVector)
end
local function above(c, dy) return c.ClassicHead.Position + V(0, (dy or 1.6) * c:GetScale(), 0) end


-- scream face: squeezed eyes and a huge open mouth
local screamImg
local function scream(c)
	if not screamImg then
		local img = game:GetService("AssetService"):CreateEditableImage({Size = Vector2.new(256, 256)})
		local B = Enum.ImageCombineType.BlendSourceOver
		local function dot(x, y, r, col) img:DrawCircle(Vector2.new(math.floor(x), math.floor(y)), r, col, 0, B) end
		local INK = C(15, 10, 10)
		for k = 0, 24 do local u = k / 24 -- > <  eyes
			dot(62 + u * 34, 84 + (u < 0.5 and u or 1 - u) * 36, 5, INK); dot(194 - u * 34, 84 + (u < 0.5 and u or 1 - u) * 36, 5, INK)
		end
		for y = 0, 84 do local w = 52 * math.sqrt(math.max(0, 1 - ((y - 42) / 42) ^ 2)); img:DrawRectangle(Vector2.new(math.floor(128 - w), 136 + y), Vector2.new(math.max(1, math.floor(2 * w)), 1), C(70, 15, 20), 0, B) end
		img:DrawRectangle(Vector2.new(96, 140), Vector2.new(64, 9), C(255, 255, 255), 0, B)
		for y = 0, 22 do local w = 26 * math.sqrt(math.max(0, 1 - (y / 22) ^ 2)); img:DrawRectangle(Vector2.new(math.floor(128 - w), 196 + y), Vector2.new(math.max(1, math.floor(2 * w)), 1), C(230, 100, 115), 0, B) end
		screamImg = img
	end
	local d = c.ClassicHead:FindFirstChild("face"); if not d then return end
	d:SetAttribute("Kind", "scream"); d.TextureContent = Content.fromObject(screamImg)
end
-- faces on a plate in front of the head (decal faces drop out of the video capture while the take runs)
local plates, faceImgs = {}, {}
local function F(c, k)
	local pl = plates[c]
	if not pl then
		local p = part(V(1, 1, 0.05), C(0, 0, 0), nil, nil, workspace:FindFirstChild("A02")); p.Transparency = 1; p.CastShadow = false
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.LightInfluence = 1; sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; sg.CanvasSize = Vector2.new(256, 256); sg.Parent = p
		local il = Instance.new("ImageLabel"); il.Size = UDim2.fromScale(1, 1); il.BackgroundTransparency = 1; il.Parent = sg
		pl = {p = p, il = il}; plates[c] = pl
		local d = c.ClassicHead:FindFirstChild("face"); if d then d:SetAttribute("BaseT", 1); d.Transparency = 1 end
	end
	if pl.k ~= k then
		if k == "scream" then scream(buddy); faceImgs.scream = screamImg end
		faceImgs[k] = faceImgs[k] or EP.E.makeFace(k)
		pl.il.ImageContent = Content.fromObject(faceImgs[k]); pl.k = k
	end
	local s = c:GetScale()
	pl.p.Size = V(1.25, 1.25, 0.05) * s
	pl.p.CFrame = c.ClassicHead.CFrame * CFrame.new(0, 0, -0.78 * s)
	pl.used = true
end

-- gold hair: neon hair, flame spikes, a light on the head
local G = {}
local function makeGold(c, w)
	local g = {hair = {}, spikes = {}}
	for _, p in ipairs(c:GetChildren()) do if p:IsA("BasePart") and p.Name == "Hair" then table.insert(g.hair, {p = p, col = p.Color, mat = p.Material}) end end
	for i = 1, 7 do
		local s = part(V(0.5, 1.8, 0.5), GOLD, Enum.Material.Neon, nil, w)
		local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = s
		g.spikes[i] = s
	end
	local l = Instance.new("PointLight"); l.Color = C(255, 200, 70); l.Shadows = false; l.Brightness = 0; l.Range = 0; l.Parent = c.ClassicHead
	g.light = l
	G[c] = g
end
local SP = {{-0.62, 0.30, 0.10, 34}, {-0.35, 0.48, -0.05, 18}, {0, 0.55, 0.05, 0}, {0.35, 0.48, -0.05, -18}, {0.62, 0.30, 0.10, -34}, {-0.2, 0.42, 0.35, 8}, {0.2, 0.42, 0.35, -8}}
local function gold(c, lvl, flick, lm)
	local g = G[c]; if not g then return end
	for _, h in ipairs(g.hair) do
		if lvl > 0 then h.p.Color = GOLD; h.p.Material = Enum.Material.Neon else h.p.Color = h.col; h.p.Material = h.mat end
	end
	local s = c:GetScale()
	local hcf = c.ClassicHead.CFrame
	for i, sp in ipairs(g.spikes) do
		if lvl >= 2 then
			local o = SP[i]; local len = (lvl >= 3 and 2.3 or 1.6) * (1 + 0.08 * math.sin((flick or 0) * 30 + i))
			sp.Size = V(0.55, len, 0.55) * s
			sp.CFrame = hcf * CFrame.new(o[1] * s, (o[2] + 0.62) * s, (o[3] + 0.25) * s) * CFrame.Angles(0, 0, math.rad(o[4])) * CFrame.new(0, len * 0.42 * s, 0)
		else hide(sp) end
	end
	g.light.Brightness = ({0, 0.5, 1.0, 1.8})[lvl + 1] * (lm or 1); g.light.Range = ({0, 9, 14, 24})[lvl + 1]
end

local lamps = {}
local function power(on)
	for _, l in ipairs(lamps) do
		l.light.Enabled = on
		l.p.Material = on and l.mat or Enum.Material.SmoothPlastic; l.p.Color = on and l.col or C(60, 60, 65)
	end
end

function EP.setup(E)
	EP.E = E
	local cast = workspace.Cast
	kid, mom, man, girl, gma, buddy = cast.Kid, cast.Mom, cast.Man, cast.Girl, cast.Grandma, cast.Buddy
	E.dress(kid, {top = "hoodie", color = C(240, 60, 70), accent = C(255, 255, 255), mark = "star", bottom = "jeans"})
	E.dress(mom, {top = "sweater", color = C(150, 90, 200), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(man, {top = "shirt", color = C(90, 170, 220), tie = C(40, 40, 90), bottom = "slacks", bcolor = C(70, 70, 80), shoes = C(40, 30, 30)})
	E.dress(girl, {top = "tee", color = C(255, 205, 60), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(60, 90, 160)})
	E.dress(gma, {top = "sweater", color = C(220, 110, 150), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(90, 80, 110), shoes = C(80, 50, 50)})
	E.dress(buddy, {top = "hoodie", color = C(60, 200, 120), accent = C(255, 255, 255), bottom = "jeans"})
	EP.castList = {kid, mom, man, girl, gma, buddy}
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and (m.Name:match("^Ep%d") or m.Name:match("^A%d%d$")) then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	for _, c in ipairs(EP.castList) do local d = c.ClassicHead:FindFirstChild("face"); if d then d:SetAttribute("Kind", nil) end end
	local oldw = workspace:FindFirstChild("A02"); if oldw then oldw:Destroy() end
	local w = Instance.new("Model"); w.Name = "A02"; w.Parent = workspace
	for _, c in ipairs({kid, mom, man, gma, girl}) do makeGold(c, w) end
	for _, k in ipairs({"smile", "shocked", "nervous", "determined", "laugh", "happy"}) do faceImgs[k] = E.makeFace(k) end
	scream(buddy); local d0 = buddy.ClassicHead:FindFirstChild("face"); if d0 then d0:SetAttribute("Kind", nil) end -- warm up the scream face long before the take
	for _, d in ipairs(workspace.Town.Props:GetDescendants()) do
		if d:IsA("Light") and d.Parent:IsA("BasePart") then table.insert(lamps, {light = d, p = d.Parent, mat = d.Parent.Material, col = d.Parent.Color}) end
	end
	-- phone with GAME OVER
	P.phone = part(V(0.5, 0.9, 0.12), C(20, 20, 25), nil, nil, w)
	P.screen = part(V(0.44, 0.8, 0.02), C(200, 30, 40), Enum.Material.Neon, nil, w)
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Back; sg.LightInfluence = 0; sg.CanvasSize = Vector2.new(88, 160); sg.Parent = P.screen
	local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.Font = Enum.Font.FredokaOne; tl.TextScaled = true; tl.Text = "GAME\nOVER"; tl.TextColor3 = C(255, 255, 255); tl.Parent = sg
	P.say = label("", C(255, 255, 255), 0.75)
	P.gold = label("GOLD!", GOLD, 0.6, C(150, 70, 10))
	P.gold2 = label("GOLD.", GOLD, 0.6, C(150, 70, 10)); P.bright = label("BRIGHTER!", GOLD, 0.6, C(150, 70, 10)); P.tog = label("TOGETHER!", GOLD, 0.6, C(150, 70, 10))
	P.ouch = label("OUCH!", C(255, 255, 255), 0.75); P.dots = label("...", C(255, 255, 255), 0.75)
	-- sparkle bursts
	popPart = part(V(1, 1, 1), C(0, 0, 0), nil, nil, w); popPart.Transparency = 1
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.5, 1.1); popEm.Speed = NumberRange.new(8, 18)
	popEm.SpreadAngle = Vector2.new(180, 180); popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.1), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(255, 220, 90), C(255, 255, 220)); popEm.LightEmission = 1; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	local function burst(c, n) return function() popPart.Position = c.ClassicHead.Position + V(0, 1, 0); popEm:Emit(n) end end
	E.at(0.3, burst(kid, 18)); E.at(2.72, burst(girl, 40)); E.at(5.04, burst(kid, 25)); E.at(7.09, burst(kid, 25)); E.at(7.9, burst(kid, 30))
	E.at(17.9, function() for _, c in ipairs({kid, mom, man, gma}) do popPart.Position = c.ClassicHead.Position + V(0, 1.5, 0); popEm:Emit(15) end end)
end

EP.anims = {"idle", "joy", "sad", "wave", "read", "laugh"}
EP.clock = {{0, 18.0}, {7.7, 18.0}, {9.0, 18.9}, {12.83, 18.9}, {12.84, 0.3}, {30, 0.3}}
function EP.shake(t)
	local function k(a, s, d) d = d or 0.35; return (t >= a and t < a + d) and s * (1 - (t - a) / d) or 0 end
	local m = math.max(k(4.6, 0.15), k(7.09, 0.25), k(12.84, 0.2))
	if t < 0.96 then m = math.max(m, 0.22) end
	if t >= 7.85 and t < 9.7 then m = math.max(m, 0.28) end
	if t >= 17.88 and t < 19.9 then m = math.max(m, 0.3) end
	return m
end

function EP.update(E, t)
	EP.E = E
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	hide(P.phone); hide(P.screen)
	for _, k in ipairs({"say", "gold", "gold2", "bright", "tog", "ouch", "dots"}) do show(P[k], nil, false) end
	for _, c in ipairs({kid, mom, man, gma}) do E.scale(c, c == kid and 0.88 or (c == gma and 0.95 or 1.0)) end
	E.scale(girl, 0.85); E.scale(buddy, 0.88)
	power(t < 12.84)
	for c in pairs(G) do gold(c, 0) end
	for _, pl in pairs(plates) do hide(pl.p) end

	if t < 0.96 then -- HOOK: mid-scream, hair blazing gold, the street lit up
		E.place(kid, KX, SY, KZ, 180); E.play(kid, "idle", 0); F(kid, "scream"); gold(kid, 3, t)
		E.place(girl, KX + 6, SY, KZ + 1.5, 120); E.play(girl, "sad"); F(girl, "shocked")
		E.place(buddy, KX - 6, SY, KZ + 1.5, -120); E.play(buddy, "sad"); F(buddy, "shocked")
		return
	end
	if t < 3.92 then -- the rule: the neighbour girl screams -> gold
		local gx = KX + 16
		E.place(girl, gx, SY, KZ, 180)
		if t < 1.56 then E.play(girl, "idle"); F(girl, "smile")
		else E.play(girl, "idle"); F(girl, "scream"); gold(girl, t >= 2.72 and 2 or 0, t) end
		if t >= 2.75 then show(P.gold, above(girl, 2.6), true, nil, 1 + 0.3 * (1 - S(t, 2.75, 3.0))) end
		return
	end
	if t < 5.84 then -- I stubbed my toe. Gold.
		E.place(kid, KX, SY, KZ, 200); E.play(kid, "idle"); F(kid, t < 4.48 and "smile" or "scream"); gold(kid, t >= 5.04 and 1 or 0)
		if t >= 4.5 and t < 5.04 then show(P.ouch, above(kid, 1.6), true) end
		if t >= 5.04 then show(P.gold2, above(kid, 1.9), true, nil, 0.8) end
		return
	end
	if t < 7.76 then -- I lost my game. Brighter!
		E.place(kid, KX, SY, KZ, 180)
		if t < 7.0 then
			E.play(kid, "read"); F(kid, t < 6.32 and "smile" or "shocked")
			local cf = kid.RightHand.CFrame * CFrame.new(0, -0.55, -0.1) * CFrame.Angles(math.rad(-70), 0, 0)
			P.phone.CFrame = cf; P.screen.CFrame = cf * CFrame.new(0, 0, 0.07)
		else E.play(kid, "idle"); F(kid, "scream") end
		gold(kid, t >= 7.09 and 2 or 1, t)
		if t >= 7.1 then show(P.bright, above(kid, 2.6), true, nil, 1 + 0.3 * (1 - S(t, 7.1, 7.4))) end
		return
	end
	if t < 9.77 then -- MOM, WHERE'S MY CHARGER?!
		E.place(kid, KX, SY, KZ + 0.5, 180); E.play(kid, "idle"); F(kid, "scream"); gold(kid, 3, t)
		E.place(mom, KX + 1, SY, -11.7, 180); E.play(mom, "sad"); F(mom, "shocked")
		return
	end
	if t < 12.84 then -- I lit up the whole street / then the power went out
		local lit = t < 11.84
		E.place(kid, KX, SY, KZ, 180); E.play(kid, "idle"); F(kid, lit and "scream" or "smile"); gold(kid, lit and 3 or 0, t)
		E.place(girl, KX + 14, SY, KZ, 90); E.play(girl, lit and "sad" or "idle"); F(girl, "shocked")
		E.place(buddy, KX - 12, SY, KZ, -90); E.play(buddy, lit and "sad" or "idle"); F(buddy, "shocked")
		E.place(man, KX + 22, SY, 10.5, 180); E.play(man, "idle"); F(man, "shocked")
		return
	end
	-- the family in the dark
	local fam = {{kid, KX, 180}, {mom, KX - 2.4, 165}, {man, KX + 2.4, 195}, {gma, KX + 4.8, 200}}
	local together = t >= 17.88
	for i, f in ipairs(fam) do
		local c = f[1]
		E.place(c, f[2], SY, KZ + (i == 1 and 0 or 0.4), f[3])
		if t < 15.04 then E.play(c, "idle"); F(c, "nervous")
		elseif not together then E.play(c, "idle"); F(c, t < 16.8 and "nervous" or "determined")
		elseif t < 19.84 then E.play(c, "idle"); F(c, "scream"); gold(c, 3, t + i, i == 1 and 0.8 or 0)
		else E.play(c, "joy"); F(c, "laugh"); gold(c, 3, t + i, i == 1 and 0.8 or 0) end
	end
	if t >= 13.56 and t < 15.04 then show(P.dots, above(kid, 2.0), true, nil, 0.6) end
	if t >= 19.08 and t < 19.84 then show(P.tog, above(kid, 3.2), true, nil, 1 + 0.3 * (1 - S(t, 19.08, 19.35))) end
	if t >= 19.84 then -- neighbours come out to dance in the light
		E.place(girl, KX + 12, SY, KZ + 3, 150); E.play(girl, "joy"); F(girl, "happy")
		E.place(buddy, KX - 9, SY, KZ + 3, -150); E.play(buddy, "joy"); F(buddy, "happy")
	end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	EP.shots = {
		{0.00, 0.96, V(KX + 1.2, 3.0, KZ + 8.8), V(KX + 1.0, 3.1, KZ + 7.8), V(KX, 3.7, KZ), V(KX, 3.8, KZ), 66},
		{0.96, 3.92, V(KX + 16, 3.4, KZ + 9.5), V(KX + 16, 3.4, KZ + 8.2), V(KX + 16, 3.3, KZ), V(KX + 16, 3.5, KZ), 58},
		{3.92, 5.84, V(KX + 3.0, 3.3, KZ + 7.8), V(KX + 2.6, 3.3, KZ + 7.0), V(KX, 3.2, KZ), V(KX, 3.4, KZ), 56},
		{5.84, 7.76, V(KX, 3.4, KZ + 8.0), V(KX, 3.4, KZ + 7.0), V(KX, 3.3, KZ), V(KX, 3.5, KZ), 58},
		{7.76, 9.77, V(KX - 3, 1.4, KZ + 8), V(KX - 1.5, 1.2, KZ + 6), V(KX, 4.0, KZ - 1), V(KX, 4.5, KZ - 1.5), 72, false, -6},
		{9.77, 11.84, V(KX + 2, 18, KZ + 34), V(KX + 2, 22, KZ + 42), V(KX, 2, KZ), V(KX, 2, KZ), 60},
		{11.84, 13.56, V(KX + 2, 22, KZ + 42), V(KX + 2, 23, KZ + 44), V(KX, 2, KZ), V(KX, 2, KZ), 60},
		{13.56, 17.88, V(KX + 2.4, 3.4, KZ + 12), V(KX + 2.4, 3.4, KZ + 9.5), V(KX + 2.4, 3.3, KZ), V(KX + 2.4, 3.4, KZ), 60},
		{17.88, 19.84, V(KX + 2.4, 3.0, KZ + 10), V(KX + 2.4, 4.0, KZ + 16), V(KX + 2.4, 3.8, KZ), V(KX + 2.4, 4.0, KZ), 68},
		{19.84, 22.40, V(KX + 2, 6, KZ + 20), V(KX + 2, 8, KZ + 26), V(KX + 2, 3, KZ), V(KX + 2, 3, KZ), 62},
	}
end

return EP
