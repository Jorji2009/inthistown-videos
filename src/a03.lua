-- A3: In this town, every time you say "I don't want to", a clone of you appears. (Ninja Village, sunset, HUSS) voice 21.6 s
local EP = {duration = 22.9, fadeIn = 0.02}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, girl, buddy
local P = {}
local popPart, popEm, smokeEm
local OX = 1500
local SY = 0.4                    -- village street top
local KX, KZ = OX + 64, 4         -- in front of the kid's house (house at x+64, z+20)
local NCL = 30
local CL = {}                     -- clones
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


-- faces on a plate in front of the head (decal faces drop out of the video capture while the take runs)
local plates, faceImgs = {}, {}
local function F(c, k)
	local pl = plates[c]
	if not pl then
		local p = part(V(1, 1, 0.05), C(0, 0, 0), nil, nil, workspace:FindFirstChild("A03")); p.Transparency = 1; p.CastShadow = false
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.LightInfluence = 1; sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; sg.CanvasSize = Vector2.new(256, 256); sg.Parent = p
		local il = Instance.new("ImageLabel"); il.Size = UDim2.fromScale(1, 1); il.BackgroundTransparency = 1; il.Parent = sg
		pl = {p = p, il = il}; plates[c] = pl
		local d = c.ClassicHead:FindFirstChild("face"); if d then d:SetAttribute("BaseT", 1); d.Transparency = 1 end
	end
	if pl.k ~= k then
		faceImgs[k] = faceImgs[k] or EP.E.makeFace(k)
		pl.il.ImageContent = Content.fromObject(faceImgs[k]); pl.k = k
	end
	local s = c:GetScale()
	pl.p.Size = V(1.25, 1.25, 0.05) * s
	pl.p.CFrame = c.ClassicHead.CFrame * CFrame.new(0, 0, -0.78 * s)
	pl.used = true
end


-- where each clone stands in the crowd (rows facing the camera at -z)
local SPOT = {}
for i = 1, NCL do
	local row = math.floor((i - 1) / 6); local col = (i - 1) % 6
	SPOT[i] = V(KX - 7.5 + col * 3 + (row % 2) * 1.5, 0, KZ + 3 + row * 2.6)
end
SPOT[1] = V(KX - 2.4, 0, KZ); SPOT[2] = V(KX - 4.6, 0, KZ + 0.6); SPOT[3] = V(KX - 6.8, 0, KZ + 0.4)
-- when each clone pops in
local function born(i)
	if i == 1 then return 3.2 elseif i == 2 then return 6.16 elseif i == 3 then return 7.6 end
	return 9.12 + (i - 4) * 0.025
end

function EP.setup(E)
	EP.E = E
	local cast = workspace.Cast
	kid, mom, girl, buddy = cast.Kid, cast.Mom, cast.Girl, cast.Buddy
	E.dress(kid, {top = "hoodie", color = C(255, 140, 40), accent = C(30, 30, 40), mark = "star", bottom = "jeans"})
	E.dress(mom, {top = "sweater", color = C(150, 90, 200), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(girl, {top = "tee", color = C(255, 205, 60), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(60, 90, 160)})
	E.dress(buddy, {top = "hoodie", color = C(60, 200, 120), accent = C(255, 255, 255), bottom = "jeans"})
	EP.castList = {kid, mom, girl, buddy}
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and (m.Name:match("^Ep%d") or m.Name:match("^A%d%d$")) then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	for _, c in ipairs(EP.castList) do local d = c.ClassicHead:FindFirstChild("face"); if d then d:SetAttribute("Kind", nil) end end
	for _, d in ipairs(workspace.Districts.Ninja.Lanterns:GetDescendants()) do if d:IsA("Light") then d.Enabled = false end end -- daytime: lantern lights blow out the heads
	local oldw = workspace:FindFirstChild("A03"); if oldw then oldw:Destroy() end
	local w = Instance.new("Model"); w.Name = "A03"; w.Parent = workspace
	for _, k in ipairs({"smile", "happy", "laugh", "shocked", "nervous", "determined", "sad", "sleepy", "angry"}) do faceImgs[k] = E.makeFace(k) end
	-- the clones: copies of the kid
	E.scale(kid, 0.88)
	local cf = Instance.new("Folder"); cf.Name = "Clones"; cf.Parent = w
	for i = 1, NCL do
		local c = kid:Clone(); c.Name = "Clone" .. i; c.Parent = cf
		c.HumanoidRootPart.Anchored = true
		CL[i] = c
	end
	-- props: school bag, broom, tooth sign
	P.bag = part(V(1.2, 1.4, 0.6), C(220, 60, 60), nil, nil, w)
	P.broom = part(V(0.18, 4.2, 0.18), C(150, 110, 60), Enum.Material.Wood, nil, w)
	P.bristle = part(V(1.0, 0.8, 0.3), C(220, 190, 110), nil, nil, w)
	P.school = label("SCHOOL?", C(255, 255, 255), 0.6)
	P.chores = label("CHORES?", C(255, 255, 255), 0.6)
	P.dentist = label("DENTIST?", C(255, 255, 255), 0.6)
	P.no = label("NO!", C(255, 90, 80), 0.45)
	P.x50 = label("x50", C(255, 220, 60), 0.5, C(150, 40, 20))
	P.huss = {}
	for i = 1, 3 do P.huss[i] = label("HUSS!", C(255, 255, 255), 0.55, C(200, 30, 120)) end
	P.bored = label("BORED.", C(200, 200, 220), 0.55)
	P.go = label("I WANT\nTO GO!", C(255, 220, 60), 0.55, C(150, 40, 20))
	-- smoke puffs for every clone
	popPart = part(V(1, 1, 1), C(0, 0, 0), nil, nil, w); popPart.Transparency = 1
	smokeEm = Instance.new("ParticleEmitter"); smokeEm.Rate = 0; smokeEm.Lifetime = NumberRange.new(0.4, 0.8); smokeEm.Speed = NumberRange.new(4, 9)
	smokeEm.SpreadAngle = Vector2.new(180, 180); smokeEm.Drag = 4
	smokeEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 3.2)}); smokeEm.Transparency = NumberSequence.new(0.1, 1)
	smokeEm.Color = ColorSequence.new(C(245, 245, 255)); smokeEm.Texture = "rbxasset://textures/particles/smoke_main.dds"; smokeEm.Parent = popPart
	for i = 1, NCL do
		local tb = born(i)
		if i <= 3 or i % 3 == 0 then E.at(tb, function() popPart.Position = SPOT[i] + V(0, SY + 2, 0); smokeEm:Emit(i <= 3 and 30 or 12) end) end
	end
end

EP.anims = {"idle", "joy", "sad", "wave", "gwalk", "sit", "laugh"}
EP.clock = {{0, 15.2}, {30, 15.2}}
function EP.shake(t)
	local function k(a, s, d) d = d or 0.3; return (t >= a and t < a + d) and s * (1 - (t - a) / d) or 0 end
	local m = math.max(k(3.2, 0.12), k(6.16, 0.12), k(7.6, 0.12), k(9.12, 0.35, 0.5), k(11.59, 0.35), k(12.08, 0.4), k(12.61, 0.5))
	if t < 0.96 then m = math.max(m, 0.18) end
	return m
end

local function bounce(t, a) -- HUSS jump height
	local u = (t - a) / 0.38
	if u < 0 or u > 1 then return 0 end
	return 1.6 * math.sin(u * math.pi)
end

function EP.update(E, t)
	EP.E = E
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	for _, c in ipairs(CL) do far(c) end
	for _, pl in pairs(plates) do hide(pl.p) end
	hide(P.bag); hide(P.broom); hide(P.bristle)
	for _, k in ipairs({"school", "chores", "dentist", "no", "x50", "bored", "go"}) do show(P[k], nil, false) end
	for i = 1, 3 do show(P.huss[i], nil, false) end
	E.scale(kid, 0.88); E.scale(mom, 1.0)

	local function clonesAt(n, anim, face, yaw, dy)
		for i = 1, n do
			local c, s = CL[i], SPOT[i]
			E.place(c, s.X, SY, s.Z, yaw or 0, dy); E.play(c, anim); F(c, face)
		end
	end
	local function upTo(tt) local n = 0; for i = 1, NCL do if born(i) <= tt then n = i end end; return n end

	if t < 0.96 then -- HOOK: a crowd of clones doing HUSS around him
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "idle"); F(kid, "shocked")
		local h = bounce(t % 0.48, 0)
		for i = 1, NCL do local c, s = CL[i], SPOT[i]; E.place(c, s.X, SY, s.Z, 0, h / 0.88 * ((i % 2 == 0) and 1 or 0.8)); E.play(c, "idle"); F(c, "laugh") end
		show(P.x50, above(kid, 1.9), true, nil, 1 + 0.25 * math.abs(math.sin(t * 6)))
		return
	end
	if t < 4.56 then -- the rule: "I don't want to" -> poof, a clone
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "idle"); F(kid, t < 3.2 and "nervous" or "shocked")
		if t >= 1.92 and t < 3.2 then show(P.no, above(kid, 1.7), true) end
		if t >= 3.2 then clonesAt(1, "idle", "smile", 0) end
		return
	end
	if t < 8.4 then -- School? Chores?
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "idle"); F(kid, "angry")
		E.place(mom, KX + 3.2, SY, KZ - 0.6, 60); E.play(mom, "idle"); F(mom, "smile")
		local hand = mom.RightHand.CFrame
		if t < 6.88 then
			P.bag.CFrame = hand * CFrame.new(0, -0.9, 0)
			if t < 6.16 then show(P.school, V(KX + 1.2, SY + 6.2, KZ), true) end
		else
			P.broom.CFrame = hand * CFrame.new(0, -0.6, 0); P.bristle.CFrame = hand * CFrame.new(0, -2.8, 0)
			if t < 7.6 then show(P.chores, V(KX + 1.2, SY + 6.2, KZ), true) end
		end
		clonesAt(upTo(t), "idle", "smile", 0)
		return
	end
	if t < 10.0 then -- Dentist? CLONE!
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "idle"); F(kid, t < 9.12 and "nervous" or "shocked")
		E.place(mom, KX + 3.2, SY, KZ - 0.6, 60); E.play(mom, "idle"); F(mom, t < 9.12 and "smile" or "shocked")
		if t < 9.12 then show(P.dentist, V(KX + 1.0, SY + 6.4, KZ), true) end
		clonesAt(upTo(t), "idle", "laugh", 0)
		return
	end
	if t < 11.52 then -- now there are fifty of me
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "idle"); F(kid, "nervous")
		E.place(mom, KX + 3.2, SY, KZ - 0.6, 60); E.play(mom, "idle"); F(mom, "shocked")
		clonesAt(NCL, "wave", "happy", 0)
		return
	end
	if t < 13.68 then -- HUSS! HUSS! HUSS!
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "idle"); F(kid, "shocked")
		local h = math.max(bounce(t, 11.59), bounce(t, 12.08), bounce(t, 12.61))
		for i = 1, NCL do local c, s = CL[i], SPOT[i]; E.place(c, s.X, SY, s.Z, 0, h / 0.88); E.play(c, "idle"); F(c, "laugh") end
		for i, a in ipairs({11.59, 12.08, 12.61}) do
			if t >= a and t < 13.68 then show(P.huss[i], V(KX - 5 + (i - 1) * 5, SY + 6.5 + (i - 1) * 0.6, KZ + 4), true, nil, 1 + 0.35 * (1 - S(t, a, a + 0.2))) end
		end
		return
	end
	if t < 15.6 then -- they all ran off to school
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "idle"); F(kid, "shocked")
		local run = (t - 13.68) * 14
		for i = 1, NCL do local c, s = CL[i], SPOT[i]; E.place(c, s.X - run - (i % 4) * 1.2, SY, s.Z - 1, 90); E.play(c, "gwalk", 0.1, 2.4); F(c, "laugh") end
		return
	end
	if t < 18.4 then -- left me home alone. Bored.
		local sit = t >= 17.4
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "sad"); F(kid, sit and "sleepy" or "sad")
		if sit then show(P.bored, above(kid, 1.2), true) end
		return
	end
	if t < 21.3 then -- so I said something new: "I want to go."
		E.place(kid, KX, SY, KZ, 0); E.play(kid, "idle"); F(kid, t < 20.56 and "determined" or "happy")
		if t >= 20.56 then show(P.go, above(kid, 1.7), true, nil, 1 + 0.15 * (1 - S(t, 20.56, 20.8))) end
		return
	end
	-- he runs to join them; they cheer
	local x = KX - (t - 21.3) * 13
	E.place(kid, x, SY, KZ, 90); E.play(kid, "gwalk", 0.1, 2.4); F(kid, "laugh")
	for i = 1, NCL do local c, s = CL[i], SPOT[i]; E.place(c, s.X - 40, SY, s.Z - 2, -90); E.play(c, "joy"); F(c, "happy") end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	EP.shots = {
		{0.00, 0.96, V(KX + 0.6, 3.4, KZ - 8.5), V(KX + 0.5, 3.5, KZ - 7.6), V(KX, 3.4, KZ + 3), V(KX, 3.4, KZ + 3), 72},
		{0.96, 4.56, V(KX - 1.0, 3.4, KZ - 9), V(KX - 1.2, 3.4, KZ - 8.5), V(KX - 1.0, 3.1, KZ), V(KX - 1.2, 3.2, KZ), 58},
		{4.56, 8.40, V(KX + 0.5, 3.6, KZ - 11), V(KX + 0.2, 3.6, KZ - 11.5), V(KX + 0.5, 3.1, KZ), V(KX + 0.2, 3.1, KZ), 62},
		{8.40, 10.00, V(KX + 0.5, 4.0, KZ - 12), V(KX, 5.0, KZ - 16), V(KX + 0.5, 3.0, KZ + 2), V(KX, 3.0, KZ + 4), 64},
		{10.00, 11.52, V(KX + 4, 12, KZ - 10), V(KX + 2, 13, KZ - 11), V(KX, 1, KZ + 7), V(KX, 1, KZ + 7), 70},
		{11.52, 13.68, V(KX + 1, 2.2, KZ - 13), V(KX + 0.6, 2.4, KZ - 12), V(KX, 4.4, KZ + 5), V(KX, 4.6, KZ + 5), 74},
		{13.68, 15.60, V(KX + 6, 7, KZ - 10), V(KX - 8, 8, KZ - 10), V(KX - 8, 2, KZ + 5), V(KX - 30, 2, KZ + 5), 64},
		{15.60, 17.40, V(KX - 1, 6, KZ - 11.5), V(KX - 0.5, 4.2, KZ - 10), V(KX, 2.6, KZ), V(KX, 2.8, KZ), 58},
		{17.40, 18.40, V(KX + 0.8, 2.4, KZ - 8.5), V(KX + 0.6, 2.4, KZ - 8), V(KX, 1.8, KZ), V(KX, 1.8, KZ), 58},
		{18.40, 21.30, V(KX + 0.8, 3.4, KZ - 7.5), V(KX + 0.5, 3.4, KZ - 6.6), V(KX, 3.2, KZ), V(KX, 3.3, KZ), 58},
		{21.30, 22.90, function() return kid.HumanoidRootPart.Position + V(7, 2.5, -7) end, function() return kid.HumanoidRootPart.Position + V(7, 2.5, -7) end, function() return kid.HumanoidRootPart.Position + V(-12, 0, 3) end, function() return kid.HumanoidRootPart.Position + V(-12, 0, 3) end, 62, true},
	}
end

return EP
