-- A4: In this town, every time you eat candy, your body turns to rubber. (Castle district, sunny street + harbour) voice 19.8 s
local EP = {duration = 21.2, fadeIn = 0.02}
local C = Color3.fromRGB
local V = Vector3.new
local kid, gma, girl, buddy, boy
local P = {}
local popPart, popEm
local OX = -1500
local SY = 0.4                    -- cobblestone street
local GY = 0.0                    -- grass by the harbour
local KX, KZ = OX + 10, 0.5       -- kid on the street
local BX, BZ = OX + 10, -6.5      -- bakery stall across the street
local DX, DZ = OX + 6, -40        -- dodgeball on the grass by the harbour
local function far(c) c.HumanoidRootPart.CFrame = CFrame.new(0, -300, 0) end
local function L(a, b, u) return a + (b - a) * math.clamp(u, 0, 1) end
local function S(t, a, b) return math.clamp((t - a) / (b - a), 0, 1) end
local function hide(p) p.CFrame = CFrame.new(0, -300, 0) end
local function part(sz, col, mat, shape, parent)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CastShadow = false; p.Size = sz; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.Parent = parent or workspace; return p
end
local function partAt(sz, col, mat, cf, parent) local p = part(sz, col, mat, nil, parent); p.CFrame = cf; return p end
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
		local p = part(V(1, 1, 0.05), C(0, 0, 0), nil, nil, workspace:FindFirstChild("A04")); p.Transparency = 1; p.CastShadow = false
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



-- RUBBER ARMS: a noodle of balls+cylinders from the shoulder to a target, the real arm hidden
local NSEG = 14
local ARM = {}
local function makeArm(c, side, w, sleeve, skin)
	local a = {segs = {}, balls = {}, side = side}
	for i = 1, NSEG do
		local col = (i <= NSEG * 0.4) and sleeve or skin
		local s = part(V(1, 1, 1), col, nil, nil, w); s.Shape = Enum.PartType.Cylinder; a.segs[i] = s
		local b = part(V(1, 1, 1), col, nil, nil, w); b.Shape = Enum.PartType.Ball; a.balls[i] = b
	end
	a.hand = part(V(1, 1, 1), skin, nil, nil, w); a.hand.Shape = Enum.PartType.Ball
	ARM[c] = ARM[c] or {}; ARM[c][side] = a
end
local ARMPARTS = {R = {"RightUpperArm", "RightLowerArm", "RightHand"}, L = {"LeftUpperArm", "LeftLowerArm", "LeftHand"}}
local function realArm(c, side, vis)
	for _, n in ipairs(ARMPARTS[side]) do
		local p = c:FindFirstChild(n)
		if p then p.LocalTransparencyModifier = vis and 0 or 1; for _, d in ipairs(p:GetChildren()) do if d:IsA("Decal") then d.Transparency = vis and (d:GetAttribute("BaseT") or 0) or 1 end end end
	end
end
local function hideArm(c, side) local a = ARM[c] and ARM[c][side]; if not a then return end; for i = 1, NSEG do hide(a.segs[i]); hide(a.balls[i]) end; hide(a.hand); realArm(c, side, true) end
local function shoulder(c, side) local s = c:GetScale(); return (c.UpperTorso.CFrame * CFrame.new((side == "R" and 1 or -1) * 0.95 * s, 0.45 * s, 0)).Position end
-- target: world point for the hand; wig: wiggle amplitude; ph: phase
local function stretch(c, side, target, wig, ph)
	local a = ARM[c][side]; local s = c:GetScale(); local d = 0.85 * s
	realArm(c, side, false)
	local p0 = shoulder(c, side)
	local dir = target - p0; local len = dir.Magnitude; if len < 0.01 then return end
	local fwd = dir.Unit
	local side1 = fwd:Cross(V(0, 1, 0)); if side1.Magnitude < 0.1 then side1 = V(1, 0, 0) end; side1 = side1.Unit
	local up1 = side1:Cross(fwd).Unit
	local pts = {}
	for i = 0, NSEG do
		local u = i / NSEG
		local env = math.sin(u * math.pi)
		local off = side1 * math.sin(u * 7 + ph) * wig * env + up1 * math.cos(u * 5 + ph * 1.3) * wig * 0.6 * env
		pts[i] = p0 + dir * u + off
	end
	for i = 1, NSEG do
		local A, B = pts[i - 1], pts[i]; local m = (A + B) / 2; local l = (B - A).Magnitude
		a.segs[i].Size = V(l + 0.05, d, d); a.segs[i].CFrame = CFrame.lookAt(m, B) * CFrame.Angles(0, math.rad(90), 0)
		a.balls[i].Size = V(d, d, d); a.balls[i].CFrame = CFrame.new(B)
	end
	a.hand.Size = V(1.15, 1.15, 1.15) * s; a.hand.CFrame = CFrame.new(pts[NSEG])
	return pts[NSEG]
end
local function wobble(c, t, amp) c.HumanoidRootPart.CFrame = c.HumanoidRootPart.CFrame * CFrame.Angles(0, 0, math.rad(amp * math.sin(t * 14))) end

local function candyAt(cf) P.candy.CFrame = cf; P.wrapA.CFrame = cf * CFrame.new(0.45, 0, 0); P.wrapB.CFrame = cf * CFrame.new(-0.45, 0, 0) end

function EP.setup(E)
	EP.E = E
	local cast = workspace.Cast
	kid, gma, girl, buddy, boy = cast.Kid, cast.Grandma, cast.Girl, cast.Buddy, cast.Man
	local HOOD = C(255, 60, 70)
	E.dress(kid, {top = "hoodie", color = HOOD, accent = C(255, 255, 255), mark = "star", bottom = "shorts", bcolor = C(40, 90, 200)})
	E.dress(gma, {top = "sweater", color = C(110, 200, 120), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(90, 80, 110), shoes = C(80, 50, 50)})
	E.dress(girl, {top = "tee", color = C(255, 205, 60), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(60, 90, 160)})
	E.dress(buddy, {top = "hoodie", color = C(60, 140, 230), accent = C(255, 255, 255), bottom = "jeans"})
	E.dress(boy, {top = "shirt", color = C(160, 90, 220), tie = C(40, 40, 90), bottom = "slacks", bcolor = C(50, 50, 60), shoes = C(40, 30, 30)})
	EP.castList = {kid, gma, girl, buddy, boy}
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and (m.Name:match("^Ep%d") or m.Name:match("^A%d%d$")) then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	for _, c in ipairs(EP.castList) do local d = c.ClassicHead:FindFirstChild("face"); if d then d:SetAttribute("Kind", nil) end end
	for _, d in ipairs(workspace.Districts.Castle:GetDescendants()) do if d:IsA("Light") then d.Enabled = false end end -- sunny day: lamp lights off
	local oldw = workspace:FindFirstChild("A04"); if oldw then oldw:Destroy() end
	local w = Instance.new("Model"); w.Name = "A04"; w.Parent = workspace
	for _, k in ipairs({"smile", "happy", "laugh", "shocked", "wink", "determined", "sad", "scared", "blush"}) do faceImgs[k] = E.makeFace(k) end
	makeArm(kid, "R", w, HOOD, kid.RightHand.Color); makeArm(kid, "L", w, HOOD, kid.LeftHand.Color)
	makeArm(gma, "R", w, C(110, 200, 120), gma.RightHand.Color)
	-- props
	P.candy = part(V(0.7, 0.7, 0.7), C(255, 80, 180), nil, nil, w); P.candy.Shape = Enum.PartType.Ball
	P.wrapA = part(V(0.35, 0.5, 0.5), C(255, 230, 90), nil, nil, w); P.wrapB = part(V(0.35, 0.5, 0.5), C(255, 230, 90), nil, nil, w)
	P.cookie = part(V(0.25, 1.0, 1.0), C(190, 120, 60), nil, nil, w); P.cookie.Shape = Enum.PartType.Cylinder
	P.bag = part(V(1.6, 1.8, 1.0), C(255, 120, 200), nil, nil, w)
	P.ball = part(V(1.3, 1.3, 1.3), C(230, 40, 40), nil, nil, w); P.ball.Shape = Enum.PartType.Ball
	P.ball2 = part(V(1.3, 1.3, 1.3), C(40, 120, 230), nil, nil, w); P.ball2.Shape = Enum.PartType.Ball
	P.trophy = part(V(0.9, 1.4, 0.9), C(255, 200, 40), Enum.Material.Metal, nil, w)
	-- bakery stall across the street, cookies on it
	local st = partAt(V(5, 3, 2), C(140, 90, 50), Enum.Material.Wood, CFrame.new(BX, SY + 1.5, BZ - 0.5), w)
	partAt(V(5.6, 0.3, 2.6), C(230, 70, 70), nil, CFrame.new(BX, SY + 5.2, BZ - 0.5), w)
	for _, x in ipairs({-2.6, 2.6}) do partAt(V(0.25, 2.2, 0.25), C(110, 70, 40), Enum.Material.Wood, CFrame.new(BX + x, SY + 4.1, BZ + 0.6), w) end
	for i = -2, 2 do local ck = partAt(V(0.2, 0.8, 0.8), C(190, 120, 60), nil, CFrame.new(BX + i * 0.9, SY + 3.12, BZ - 0.1) * CFrame.Angles(0, 0, math.rad(90)), w); ck.Shape = Enum.PartType.Cylinder end
	-- labels
	P.rubber = label("RUBBER!", C(255, 120, 200), 0.55, C(120, 20, 80))
	P.one = label("x1", C(255, 255, 255), 0.35)
	P.ten = label("x10", C(255, 220, 60), 0.4, C(150, 40, 20))
	P.boing = label("BOING!", C(120, 220, 255), 0.5, C(20, 60, 140))
	P.spag = label("SPAGHETTI", C(255, 220, 60), 0.6, C(150, 40, 20))
	P.win = label("WINNER!", C(255, 220, 60), 0.55, C(150, 40, 20))
	P.age = label("82", C(255, 255, 255), 0.35, C(40, 140, 60))
	P.out = label("OUT!", C(255, 80, 80), 0.4)
	popPart = part(V(1, 1, 1), C(0, 0, 0), nil, nil, w); popPart.Transparency = 1
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.4, 0.9); popEm.Speed = NumberRange.new(6, 14)
	popEm.SpreadAngle = Vector2.new(180, 180); popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(255, 120, 200), C(255, 240, 120)); popEm.LightEmission = 0.6; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	E.at(2.95, function() popPart.Position = kid.ClassicHead.Position; popEm:Emit(30) end)
	E.at(15.2, function() popPart.Position = gma.ClassicHead.Position; popEm:Emit(30) end)
end

EP.anims = {"idle", "joy", "sad", "wave", "laugh", "gwalk"}
EP.clock = {{0, 13.5}, {30, 13.5}}
function EP.shake(t)
	local function k(a, s, d) d = d or 0.3; return (t >= a and t < a + d) and s * (1 - (t - a) / d) or 0 end
	local m = math.max(k(2.95, 0.15), k(9.9, 0.3), k(10.55, 0.35), k(16.4, 0.3), k(17.25, 0.3))
	if t < 0.96 then m = math.max(m, 0.12) end
	return m
end

function EP.update(E, t)
	EP.E = E
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	for _, pl in pairs(plates) do hide(pl.p) end
	for c, sides in pairs(ARM) do for side in pairs(sides) do hideArm(c, side) end end
	for _, k in ipairs({"candy", "wrapA", "wrapB", "cookie", "bag", "ball", "ball2", "trophy"}) do hide(P[k]) end
	for _, k in ipairs({"rubber", "one", "ten", "boing", "spag", "win", "age", "out"}) do show(P[k], nil, false) end
	E.scale(kid, 0.88); E.scale(gma, 0.95); E.scale(girl, 0.85); E.scale(buddy, 0.88); E.scale(boy, 1.0)

	if t < 0.96 then -- HOOK: candy in one hand, the other arm stretched right at the camera holding a cookie
		E.place(kid, KX, SY, KZ, 180); E.play(kid, "idle"); F(kid, "laugh"); wobble(kid, t, 3)
		local cam = V(KX + 0.3, SY + 3.4, KZ + 6.5)
		local tip = stretch(kid, "R", cam + V(-0.55, -1.35, -3.3) + V(0, 0.15 * math.sin(t * 9), 0), 0.45, t * 6)
		P.cookie.CFrame = CFrame.new(tip + V(0.1, 0.35, 0.3)) * CFrame.Angles(0, math.rad(90), 0)
		candyAt(kid.LeftHand.CFrame * CFrame.new(0, -0.55, 0))
		return
	end
	if t < 4.08 then -- the rule: eat a candy -> the body goes rubber
		E.place(kid, KX, SY, KZ, 180); E.play(kid, "idle")
		if t < 1.9 then candyAt(kid.LeftHand.CFrame * CFrame.new(0, -0.55, 0)); F(kid, "happy")
		elseif t < 2.5 then candyAt(kid.ClassicHead.CFrame * CFrame.new(0, -0.2, -0.7)); F(kid, "happy")
		else F(kid, t < 2.95 and "smile" or "shocked") end
		if t >= 2.95 then
			wobble(kid, t, 8)
			local s = kid:GetScale()
			stretch(kid, "R", shoulder(kid, "R") + V(2.2 + 0.6 * math.sin(t * 7), -1.6 + 0.8 * math.sin(t * 9), 0.5), 0.35, t * 8)
			stretch(kid, "L", shoulder(kid, "L") + V(-2.2 - 0.6 * math.sin(t * 7 + 1), -1.6 + 0.8 * math.sin(t * 9 + 1), 0.5), 0.35, t * 8 + 2)
			show(P.rubber, above(kid, 1.8), true, nil, 1 + 0.3 * (1 - S(t, 3.36, 3.6)))
		end
		return
	end
	if t < 6.13 then -- one candy? stretchy arms
		E.place(kid, KX, SY, KZ, 180); E.play(kid, "idle"); F(kid, "laugh"); wobble(kid, t, 4)
		local u = S(t, 4.4, 5.3)
		stretch(kid, "R", shoulder(kid, "R") + V(L(1.5, 7, u), L(-1.4, 0.8, u), 0), 0.25 + u * 0.4, t * 6)
		stretch(kid, "L", shoulder(kid, "L") + V(-L(1.5, 7, u), L(-1.4, 0.8, u), 0), 0.25 + u * 0.4, t * 6 + 2)
		show(P.one, above(kid, 1.6), true)
		return
	end
	if t < 8.2 then -- grabbed cookies from across the street
		E.place(kid, KX, SY, KZ, 180); E.play(kid, "idle"); F(kid, t < 7.4 and "determined" or "laugh")
		local cookie = V(BX, SY + 3.25, BZ - 0.1)
		local out = S(t, 6.2, 7.0); local back = S(t, 7.4, 8.1)
		local target = shoulder(kid, "R"):Lerp(cookie, out * (1 - back)) + V(0, 0, 0)
		if out * (1 - back) < 0.12 then target = shoulder(kid, "R") + V(0.6, -1.5, -0.6) end
		local tip = stretch(kid, "R", target, 0.5 * out * (1 - back) + 0.1, t * 7)
		if t >= 7.0 then P.cookie.CFrame = CFrame.new(tip + V(0, 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)) end
		return
	end
	if t < 10.6 then -- ten candies? I bounced over houses
		show(P.ten, nil, false)
		if t < 9.2 then
			E.place(kid, KX, SY, KZ, 180); E.play(kid, "idle"); F(kid, "happy"); wobble(kid, t, 6)
			P.bag.CFrame = kid.LeftHand.CFrame * CFrame.new(0, -1.0, 0)
			show(P.ten, above(kid, 1.7), true, nil, 1 + 0.3 * (1 - S(t, 8.2, 8.45)))
			local sq = 1 - 0.25 * math.abs(math.sin(t * 10))
			return
		end
		local u = S(t, 9.2, 10.55)
		local z = L(KZ, DZ + 4, u); local h = 30 * math.sin(u * math.pi)
		E.place(kid, KX, SY + h, z, 180); E.play(kid, "joy"); F(kid, "laugh"); wobble(kid, t, 12)
		stretch(kid, "R", shoulder(kid, "R") + V(3, 1.5, 0), 0.6, t * 9); stretch(kid, "L", shoulder(kid, "L") + V(-3, 1.5, 0), 0.6, t * 9 + 2)
		if u > 0.15 and u < 0.85 then show(P.boing, above(kid, 1.8), true) end
		return
	end
	if t < 14.0 then -- a whole bag? spaghetti
		E.place(kid, DX + 4, GY, DZ + 2, 180); E.play(kid, "idle"); F(kid, "laugh"); wobble(kid, t, 14)
		local r = L(3, 6, S(t, 10.6, 11.6))
		stretch(kid, "R", shoulder(kid, "R") + V(r * math.cos(t * 3), 1 + r * 0.6 * math.sin(t * 3), r * 0.4 * math.sin(t * 2)), 1.6, t * 10)
		stretch(kid, "L", shoulder(kid, "L") + V(-r * math.cos(t * 3 + 1), 1 + r * 0.6 * math.sin(t * 3 + 1), r * 0.4 * math.cos(t * 2)), 1.6, t * 10 + 3)
		P.bag.CFrame = CFrame.new(DX + 2.2, GY + 0.9, DZ + 2.5)
		if t >= 12.3 then show(P.spag, above(kid, 2.4), true, nil, 1 + 0.25 * (1 - S(t, 12.3, 12.55))) end
		return
	end
	if t < 15.76 then -- then Grandma ate one...
		E.place(kid, DX + 4, GY, DZ + 2, 160); E.play(kid, "idle"); F(kid, t < 15.2 and "smile" or "shocked")
		E.place(gma, DX + 1.6, GY, DZ + 2.6, 200); E.play(gma, "idle"); F(gma, t < 15.2 and "smile" or "wink")
		if t < 15.0 then candyAt(gma.RightHand.CFrame * CFrame.new(0, -0.55, 0)) elseif t < 15.25 then candyAt(gma.ClassicHead.CFrame * CFrame.new(0, -0.2, -0.7)) end
		if t >= 15.25 then wobble(gma, t, 6) end
		return
	end
	if t < 18.33 then -- and won every dodgeball game in town
		E.place(gma, DX, GY, DZ, 0); E.play(gma, "idle"); F(gma, "determined"); wobble(gma, t, 3)
		E.place(girl, DX - 2.5, GY, DZ - 12.5, 180); E.place(buddy, DX + 3, GY, DZ - 13.5, 180); E.place(boy, DX + 0.3, GY, DZ - 14.6, 180)
		local hitG = t >= 16.4; local hitB = t >= 17.25
		E.play(girl, hitG and "sad" or "idle"); F(girl, hitG and "shocked" or "determined")
		E.play(buddy, hitB and "sad" or "idle"); F(buddy, hitB and "shocked" or "determined")
		E.play(boy, "idle"); F(boy, "scared")
		-- arm shoots out, slaps the ball at the girl, then the buddy
		local tgt
		if t < 16.4 then tgt = shoulder(gma, "R"):Lerp(girl.UpperTorso.Position, S(t, 15.8, 16.4)) 
		elseif t < 16.8 then tgt = girl.UpperTorso.Position:Lerp(shoulder(gma, "R"), S(t, 16.4, 16.8))
		elseif t < 17.25 then tgt = shoulder(gma, "R"):Lerp(buddy.UpperTorso.Position, S(t, 16.8, 17.25))
		else tgt = buddy.UpperTorso.Position:Lerp(shoulder(gma, "R") + V(0.6, 1.2, -0.3), S(t, 17.25, 17.8)) end
		local tip = stretch(gma, "R", tgt, 0.4, t * 8)
		P.ball.CFrame = CFrame.new(tip + V(0, 0, -0.3))
		if hitG and t < 17.8 then show(P.out, above(girl, 1.4), true) end
		if t >= 17.3 then show(P.win, above(gma, 2.0), true, nil, 1 + 0.3 * (1 - S(t, 17.3, 17.55))) end
		return
	end
	-- She's eighty-two: grandma with her trophy, arm stretched at the camera holding a candy (mirrors the hook)
	E.place(gma, DX, GY, DZ + 6, 180); E.play(gma, "idle"); F(gma, "wink"); wobble(gma, t, 3)
	P.trophy.CFrame = gma.LeftHand.CFrame * CFrame.new(0, -0.8, 0)
	local cam = V(DX + 0.3, GY + 3.5, DZ + 6 + 6.5)
	local tip = stretch(gma, "R", cam + V(-0.55, -1.35, -3.3) + V(0, 0.15 * math.sin(t * 9), 0), 0.45, t * 6)
	candyAt(CFrame.new(tip + V(0.1, 0.4, 0.25)))
	if t >= 18.8 then show(P.age, above(gma, 1.6), true, nil, 1 + 0.3 * (1 - S(t, 18.8, 19.05))) end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	EP.shots = {
		{0.00, 0.96, V(KX + 0.3, SY + 3.4, KZ + 6.5), V(KX + 0.3, SY + 3.5, KZ + 6.1), V(KX + 0.1, SY + 3.0, KZ), V(KX + 0.1, SY + 3.1, KZ), 72},
		{0.96, 2.95, V(KX + 0.6, SY + 3.5, KZ + 7.5), V(KX + 0.5, SY + 3.5, KZ + 6.6), V(KX, SY + 3.2, KZ), V(KX, SY + 3.4, KZ), 58},
		{2.95, 4.08, V(KX + 0.3, SY + 3.4, KZ + 8), V(KX + 0.3, SY + 3.6, KZ + 8.5), V(KX, SY + 3.0, KZ), V(KX, SY + 3.2, KZ), 66},
		{4.08, 6.13, V(KX, SY + 3.6, KZ + 8.5), V(KX, SY + 4.2, KZ + 8.8), V(KX, SY + 3.4, KZ), V(KX, SY + 3.6, KZ), 82},
		{6.13, 8.20, V(KX + 9, SY + 5, KZ + 1), V(KX + 9.5, SY + 5.2, KZ + 0.5), V(KX, SY + 2.8, (KZ + BZ) / 2), V(KX, SY + 2.8, (KZ + BZ) / 2), 66},
		{8.20, 9.20, V(KX + 0.5, SY + 3.4, KZ + 7.5), V(KX + 0.4, SY + 3.4, KZ + 6.8), V(KX, SY + 3.0, KZ), V(KX, SY + 3.2, KZ), 58},
		{9.20, 10.60, V(KX + 24, 10, -4), V(KX + 26, 12, -6), function() return kid.HumanoidRootPart.Position end, function() return kid.HumanoidRootPart.Position end, 62, true},
		{10.60, 14.00, V(DX + 4.5, GY + 4, DZ + 14), V(DX + 4.2, GY + 4.6, DZ + 16), V(DX + 4, GY + 3.4, DZ + 2), V(DX + 4, GY + 3.6, DZ + 2), 66},
		{14.00, 15.76, V(DX + 2.8, GY + 3.3, DZ + 9.5), V(DX + 2.8, GY + 3.3, DZ + 8.8), V(DX + 2.8, GY + 3.0, DZ + 2.3), V(DX + 2.8, GY + 3.1, DZ + 2.3), 58},
		{15.76, 16.80, V(DX + 1.0, GY + 4.6, DZ + 6), V(DX + 1.2, GY + 4.8, DZ + 6.5), V(DX - 0.3, GY + 2.2, DZ - 13), V(DX - 0.3, GY + 2.2, DZ - 13), 48},
		{16.80, 18.33, V(DX + 1.5, GY + 3.8, DZ - 21), V(DX + 1.3, GY + 3.8, DZ - 20), V(DX, GY + 3.0, DZ), V(DX, GY + 3.2, DZ), 36},
		{18.33, 21.20, V(DX + 0.3, GY + 3.5, DZ + 12.5), V(DX + 0.3, GY + 3.6, DZ + 12.1), V(DX + 0.1, GY + 3.1, DZ + 6), V(DX + 0.1, GY + 3.2, DZ + 6), 72},
	}
end

return EP
