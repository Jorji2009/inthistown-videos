-- EP13: In this town, every time someone says your name, you get one dollar. voice 20.6 s
local EP = {duration = 22.6, fadeIn = 0.03}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl, bro
local P = {}
local popPart, popEm
local SY, RY = 0.8, 0.5
local PX, PZ, PH = 30, 5, 4.4   -- cash mountain on the road
local TX, TZ = -10, 11.6        -- Tyler / Nova spot on the sidewalk
local BX, BZ = 10, 11.6         -- the kid's lonely spot, later the little brother's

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
-- BillboardGuis don't show up in Studio captures, so labels are camera-facing parts with a SurfaceGui
local function card(w, h)
	local p = part(V(w, h, 0.05), C(0, 0, 0)); p.Transparency = 1
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.AlwaysOnTop = false; sg.LightInfluence = 0
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; sg.CanvasSize = Vector2.new(w * 100, h * 100); sg.Parent = p
	return p, sg
end
local function label(_, text, col, size, stroke)
	local p, sg = card(5, 2)
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Font = Enum.Font.FredokaOne; l.TextScaled = true
	l.TextColor3 = col; l.TextStrokeTransparency = 1; l.Text = text; l.Parent = sg
	local st = Instance.new("UIStroke"); st.Thickness = 10; st.Color = stroke or C(20, 40, 20); st.Parent = l
	return {p = p, lab = l, frac = size}
end
local function tag(_, text)
	local p, sg = card(1.0, 0.64)
	local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = C(230, 40, 50); f.Parent = sg
	Instance.new("UICorner", f).CornerRadius = UDim.new(0.12, 0)
	local h = Instance.new("TextLabel"); h.Size = UDim2.fromScale(1, 0.3); h.BackgroundTransparency = 1; h.Font = Enum.Font.FredokaOne; h.TextScaled = true; h.TextColor3 = C(255, 255, 255); h.Text = "HELLO my name is"; h.Parent = f
	local w = Instance.new("Frame"); w.Size = UDim2.fromScale(0.92, 0.6); w.Position = UDim2.fromScale(0.04, 0.33); w.BackgroundColor3 = C(255, 255, 255); w.Parent = f
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Font = Enum.Font.FredokaOne; l.TextScaled = true; l.TextColor3 = C(20, 20, 30); l.Text = text; l.Parent = w
	return {p = p, lab = l, w = 1.0, h = 0.64}
end
local function anchorPart() return nil end
local function show(lb, pos, on, text, scale)
	if not on then lb.p.CFrame = CFrame.new(0, -300, 0); return end
	if text then lb.lab.Text = text end
	local s = scale or 1
	local cam = workspace.CurrentCamera
	if lb.frac then -- size as a fraction of the vertical crop's width
		local w = lb.frac * s * (pos - cam.CFrame.Position).Magnitude * math.tan(math.rad(cam.FieldOfView / 2)) * 1.12
		lb.p.Size = V(w, w * 0.4, 0.05)
	else lb.p.Size = V(lb.w * s, lb.h * s, 0.05) end
	pos = pos + (cam.CFrame.Position - pos).Unit * (lb.frac and 1.2 or 0.25) -- nudge toward the camera so heads don't cover it
	lb.p.CFrame = CFrame.lookAt(pos, pos - cam.CFrame.LookVector)
end
local function money(n)
	local s = tostring(math.floor(n)); local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if out:sub(1, 1) == "," then out = out:sub(2) end
	return "$" .. out
end
local function chest(c) return c.UpperTorso.Position + c.UpperTorso.CFrame.LookVector * 0.75 * c:GetScale() + V(0, 0.15, 0) end
local function above(c, dy) return c.ClassicHead.Position + V(0, (dy or 1.9) * c:GetScale(), 0) end

local BILL = C(110, 190, 100)
local function bill(parent)
	local b = part(V(1.1, 0.06, 0.52), BILL, Enum.Material.SmoothPlastic, nil, parent)
	local band = part(V(0.22, 0.07, 0.53), C(235, 245, 225), nil, nil, parent)
	band.CFrame = b.CFrame; band.Anchored = false; band.Massless = true
	local w = Instance.new("WeldConstraint"); w.Part0 = b; w.Part1 = band; w.Parent = b
	return b
end

function EP.setup(E)
	local cast = workspace.Cast
	kid, mom, man, girl = cast.Kid, cast.Mom, cast.Man, cast.Girl
	local old = cast:FindFirstChild("LilBro"); if old then old:Destroy() end
	bro = kid:Clone(); bro.Name = "LilBro"; bro.Parent = cast
	E.dress(kid, {top = "hoodie", color = C(60, 120, 230), accent = C(255, 255, 255), mark = "star", bottom = "jeans"})
	E.dress(bro, {top = "tee", color = C(255, 205, 60), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(60, 90, 160)})
	E.dress(mom, {top = "sweater", color = C(150, 90, 200), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(man, {top = "shirt", color = C(90, 170, 220), tie = C(40, 40, 90), bottom = "slacks", bcolor = C(70, 70, 80), shoes = C(40, 30, 30)})
	E.dress(girl, {top = "tee", color = C(240, 70, 160), mark = "star", accent = C(255, 230, 90), bottom = "shorts", bcolor = C(40, 40, 50)})
	EP.castList = {kid, mom, man, girl, bro}
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and ({Tank = 1, Chute = 1, Clouds = 1, Umbrella = 1, Bolt = 1, Bird = 1, Under = 1, Ep4 = 1, Ep7 = 1, Ep8 = 1, Ep9 = 1, Ep12 = 1})[m.Name] then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	local oldw = workspace:FindFirstChild("Ep13"); if oldw then oldw:Destroy() end
	local w = Instance.new("Model"); w.Name = "Ep13"; w.Parent = workspace
	local rnd = Random.new(13)
	for _, p in ipairs(workspace.Town.Props:GetDescendants()) do
		if p:IsA("BasePart") and math.abs(p.Position.Z - 12.8) < 0.6 then
			local x = p.Position.X
			if math.abs(x - BX) < 5 or math.abs(x - TX) < 5 then p.CFrame = p.CFrame + V(0, -300, 0) end
		end
	end
	-- the cash mountain
	local R = 5.2
	for i = 1, 650 do
		local r = R * math.sqrt(rnd:NextNumber()); local a = rnd:NextNumber(0, math.pi * 2)
		local h = PH * (1 - (r / R) ^ 1.4) * rnd:NextNumber(0.75, 1.0)
		local b = bill(w)
		b.CFrame = CFrame.new(PX + math.cos(a) * r, RY + 0.05 + h, PZ + math.sin(a) * r) * CFrame.Angles(rnd:NextNumber(-0.5, 0.5), rnd:NextNumber(0, 6.3), rnd:NextNumber(-0.5, 0.5))
	end
	for i = 1, 26 do -- bricks of cash at the foot
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(3.6, 5.6)
		local s = part(V(1.1, 0.4, 0.55), BILL, nil, nil, w); s.CFrame = CFrame.new(PX + math.cos(a) * r, RY + 0.2, PZ + math.sin(a) * r) * CFrame.Angles(0, rnd:NextNumber(0, 6.3), 0)
		local band = part(V(0.25, 0.42, 0.57), C(235, 245, 225), nil, nil, w); band.CFrame = s.CFrame
	end
	-- falling bills (positions set every frame)
	P.rain = {}
	for i = 1, 60 do table.insert(P.rain, {p = bill(w), ox = rnd:NextNumber(-5, 5), oz = rnd:NextNumber(-4, 4), ph = rnd:NextNumber(), sp = rnd:NextNumber(4, 7), rx = rnd:NextNumber(-4, 4), ry = rnd:NextNumber(-3, 3)}) end
	-- Nova's bling: gold chain + shades
	P.chain = part(V(1.2, 0.18, 0.18), C(255, 200, 40), Enum.Material.Neon, nil, w)
	P.shades = part(V(1.15, 0.28, 0.12), C(15, 15, 20), Enum.Material.Glass, nil, w)
	-- labels
	P.cntA = anchorPart(); P.cnt = label(P.cntA, "$0", C(120, 255, 120), 0.95)
	P.cnt2A = anchorPart(); P.cnt2 = label(P.cnt2A, "$0", C(120, 255, 120), 1.1)
	P.plusA = anchorPart(); P.plus = label(P.plusA, "+$1", C(140, 255, 140), 0.7)
	P.sayA = {}; P.say = {}
	for i = 1, 4 do P.sayA[i] = anchorPart(); P.say[i] = label(P.sayA[i], "BRO!", C(255, 255, 255), 0.95, C(30, 30, 40)) end
	P.tagA = anchorPart(); P.tag = tag(P.tagA, "BRO")
	P.tag2A = anchorPart(); P.tag2 = tag(P.tag2A, "MOM")
	P.tag3A = anchorPart(); P.tag3 = tag(P.tag3A, "NOVA")
	popPart = part(V(1, 1, 1), C(0, 0, 0), nil, nil, w); popPart.Transparency = 1
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.5, 1.0); popEm.Speed = NumberRange.new(8, 16)
	popEm.SpreadAngle = Vector2.new(180, 180); popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.0), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(160, 255, 140), C(255, 255, 200)); popEm.LightEmission = 0.9; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	local function burst(fn, n) return function() popPart.Position = fn(); popEm:Emit(n) end end
	E.at(3.2, burst(function() return above(man, 1.0) end, 40))
	E.at(13.39, burst(function() return above(man, 1.0) end, 40))
	E.at(13.76, burst(function() return above(girl, 1.0) end, 40))
	E.at(14.12, burst(function() return above(mom, 1.0) end, 40))
	E.at(14.6, burst(function() return above(kid, 0.5) end, 80))
	E.at(19.95, burst(function() return above(bro, 0.5) end, 90))
	E.at(11.9, burst(function() return chest(kid) end, 30))
end

EP.anims = {"idle", "wave", "laugh", "joy", "sad"}
EP.clock = {{0, 14.5}, {30, 14.5}}
function EP.shake(t)
	local function k(a, s) return (t >= a and t < a + 0.3) and s * (1 - (t - a) / 0.3) or 0 end
	return math.max(k(0.05, 0.25), k(3.2, 0.15), k(13.39, 0.25), k(13.76, 0.25), k(14.12, 0.3), k(14.6, 0.35), k(19.95, 0.45))
end

local function rain(t, cx, cy, cz, on)
	for i, r in ipairs(P.rain) do
		if on then
			local y = cy + 9 - ((t * r.sp + r.ph * 9) % 9)
			r.p.CFrame = CFrame.new(cx + r.ox + math.sin(t * 1.3 + i) * 0.4, y, cz + r.oz) * CFrame.Angles(t * r.rx, t * r.ry + i, math.sin(t * 3 + i) * 0.8)
		else hide(r.p) end
	end
end

function EP.update(E, t)
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	E.scale(kid, 0.88); E.scale(mom, 1.0); E.scale(man, 1.0); E.scale(girl, 0.85); E.scale(bro, 0.62)
	hide(P.chain); hide(P.shades)
	show(P.cnt, nil, false); show(P.cnt2, nil, false); show(P.plus, nil, false)
	for i = 1, 4 do show(P.say[i], nil, false) end
	show(P.tag, nil, false); show(P.tag2, nil, false); show(P.tag3, nil, false)
	local pileTop = RY + PH - 1.3

	if t < 1.6 or (t >= 15.04 and t < 17.7) then -- the cash mountain (hook + richest kid)
		E.place(kid, PX, pileTop, PZ, 0); E.play(kid, t < 1.6 and "joy" or "laugh"); E.face(kid, t < 1.6 and "happy" or "laugh")
		local n = t < 1.6 and L(1204000, 1204880, S(t, 0, 1.5)) or L(9999000, 9999999, S(t, 15.04, 17.6))
		show(P.cnt, above(kid, 2.2), true, money(n), 1 + 0.06 * math.sin(t * 20))
		show(P.tag, chest(kid), t >= 15, nil)
		rain(t, PX, pileTop + 1, PZ, true)
		return
	end
	rain(t, 0, 0, 0, false)

	if t < 4.16 then -- the rule: someone yells TYLER
		E.place(man, TX, SY, TZ, 0); E.place(girl, TX - 1.6, RY, TZ - 3.6, 196)
		E.play(man, t < 3.2 and "idle" or "joy"); E.play(girl, "wave")
		E.face(girl, "happy"); E.face(man, t < 3.2 and "neutral" or "happy")
		if t > 1.9 and t < 3.0 then show(P.say[1], above(girl, 1.6), true, "TYLER!", 1 + 0.15 * pop(S(t, 1.9, 2.1))) end
		show(P.cnt, above(man, 1.7), true, money(t < 3.2 and 48211 or 48212), t < 3.2 and 1 or 1 + 0.25 * (1 - S(t, 3.2, 3.6)))
		if t >= 3.2 then
			local u = S(t, 3.2, 4.0)
			show(P.plus, above(man, 0.2) + V(0, u * 1.2, 0), true, "+$1", 1 + 0.4 * (1 - u))
		end
		return
	end

	if t < 6.72 then -- cool names are millionaires
		E.place(girl, TX, SY, TZ, 0); E.play(girl, "laugh"); E.face(girl, "laugh")
		local h = girl.ClassicHead; local s = girl:GetScale()
		P.shades.CFrame = h.CFrame * CFrame.new(0, 0.12 * s, -0.62 * s); P.shades.Size = V(1.15, 0.28, 0.12) * s
		P.chain.CFrame = girl.UpperTorso.CFrame * CFrame.new(0, 0.45 * s, -0.5 * s) * CFrame.Angles(0, 0, 0); P.chain.Size = V(1.0, 0.16, 0.16) * s
		show(P.cnt, above(girl, 2.4), true, money(L(2499000, 2500000, S(t, 4.16, 6.6))), 1)
		show(P.tag3, chest(girl) + V(0, -0.35, 0), true)
		rain(t, TX, SY + 1, TZ - 1, true)
		return
	end

	if t < 17.7 then -- the kid alone, then "Bro", then the BRO cuts
		E.place(kid, BX, SY, BZ, 0)
		if t < 10.32 then
			E.play(kid, "sad"); E.face(kid, "sad")
			show(P.cnt, above(kid, 2.0), true, "$0", t > 8.88 and 1 + 0.3 * (1 - S(t, 8.88, 9.3)) or 1)
			P.cnt.lab.TextColor3 = C(255, 80, 80)
		elseif t < 13.1 then
			P.cnt.lab.TextColor3 = C(120, 255, 120)
			E.play(kid, "idle"); E.face(kid, t < 11.9 and "determined" or (t > 12.24 and "wink" or "smile"))
			show(P.cnt, above(kid, 2.0), true, "$0")
			show(P.tag, chest(kid), t >= 11.9)
			P.cnt.lab.TextColor3 = C(255, 80, 80)
		elseif t < 14.6 then -- BRO! BRO! BRO!
			P.cnt.lab.TextColor3 = C(120, 255, 120)
			local who, i = man, 1
			if t >= 13.76 then who, i = girl, 2 end
			if t >= 14.12 then who, i = mom, 3 end
			E.place(who, BX, RY, BZ - 3.6, 180); E.play(who, "wave"); E.face(who, "happy")
			show(P.say[i], above(who, 1.5), true, i == 3 and "BRO!!!" or "BRO!", 1 + 0.25 * (1 - S(t, ({13.39, 13.76, 14.12})[i], ({13.39, 13.76, 14.12})[i] + 0.2)))
			far(kid) -- reaction shots look from where the kid stands
		else -- counter explodes
			E.play(kid, "joy"); E.face(kid, "laugh")
			show(P.tag, chest(kid), true)
			show(P.cnt, above(kid, 1.7), true, money(L(3, 9999999, S(t, 14.6, 15.0) ^ 2)), 1.05)
			rain(t, BX, SY + 1, BZ - 1, true)
		end
		return
	end

	-- little brother changed his name to MOM
	E.place(bro, BX, SY, BZ, 0); E.play(bro, t < 19.92 and "idle" or "joy"); E.face(bro, t < 19.92 and "smile" or "laugh")
	show(P.tag2, chest(bro), t >= 19.8)
	E.place(kid, BX + 3.5, RY, BZ - 3.0, 0); E.play(kid, "idle"); E.face(kid, t < 19.92 and "neutral" or "shocked")
	if t >= 19.92 then
		E.place(man, BX - 1.35, SY, BZ + 0.2, -70); E.place(girl, BX + 1.35, SY, BZ + 0.2, 70); E.place(mom, BX, SY, BZ + 1.8, 180)
		for i, c in ipairs({man, girl, mom}) do E.play(c, "wave"); E.face(c, "happy") end
		local k = math.floor((t - 19.92) * 6)
		for i, c in ipairs({man, girl, mom}) do
			local on = ((k + i) % 3) ~= 0
			show(P.say[i], above(c, 1.4), on, "MOM!", 0.8)
		end
		show(P.cnt2, above(bro, 2.6), true, money(L(0, 999999999, S(t, 19.92, 21.6) ^ 2)), 1.2 + 0.08 * math.sin(t * 30))
		rain(t, BX, SY + 1, BZ, true)
	else
		show(P.cnt2, above(bro, 2.6), true, "$0")
	end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	local top = RY + PH - 1.3
	EP.shots = {
		{0.00, 1.60, V(PX, top + 2.4, PZ - 11), V(PX, top + 2.0, PZ - 8.4), V(PX, top + 3.2, PZ), V(PX, top + 3.3, PZ), 64, false, 3},
		{1.60, 3.00, V(TX - 2.8, 4.0, TZ + 2.4), V(TX - 2.7, 3.9, TZ + 1.9), V(TX - 1.6, 3.5, TZ - 3.6), V(TX - 1.6, 3.5, TZ - 3.6), 52},
		{3.00, 4.16, V(TX + 0.4, 4.3, TZ - 3.4), V(TX + 0.3, 4.3, TZ - 2.9), V(TX, 4.6, TZ), V(TX, 4.7, TZ), 64},
		{4.16, 6.72, V(TX, 3.6, TZ - 5.6), V(TX, 3.4, TZ - 4.4), V(TX, 3.6, TZ), V(TX, 3.8, TZ), 55},
		{6.72, 8.88, V(BX, 3.2, BZ - 9), V(BX, 3.1, BZ - 7.2), V(BX, 3.4, BZ), V(BX, 3.5, BZ), 50},
		{8.88, 10.32, V(BX, 5.6, BZ - 4.2), V(BX, 5.6, BZ - 3.6), V(BX, 5.3, BZ), V(BX, 5.3, BZ), 50},
		{10.32, 13.10, V(BX + 0.4, 4.4, BZ - 5.2), V(BX + 0.3, 4.3, BZ - 4.4), V(BX, 4.0, BZ), V(BX, 3.9, BZ), 54},
		{13.10, 13.76, V(BX + 1.3, 4.2, BZ + 2.2), V(BX + 1.2, 4.2, BZ + 1.8), V(BX, 3.6, BZ - 3.6), V(BX, 3.6, BZ - 3.6), 55, false, -4},
		{13.76, 14.12, V(BX - 1.3, 3.9, BZ + 2.0), V(BX - 1.2, 3.9, BZ + 1.7), V(BX, 3.3, BZ - 3.6), V(BX, 3.3, BZ - 3.6), 55, false, 4},
		{14.12, 14.60, V(BX + 1.3, 4.4, BZ + 2.2), V(BX + 1.2, 4.4, BZ + 1.6), V(BX, 3.8, BZ - 3.6), V(BX, 3.8, BZ - 3.6), 52, false, -5},
		{14.60, 15.04, V(BX, 4.3, BZ - 6.6), V(BX, 4.3, BZ - 5.4), V(BX, 4.5, BZ), V(BX, 4.7, BZ), 60},
		{15.04, 17.70, V(PX + 5, top + 3.0, PZ - 8), V(PX - 5, top + 3.0, PZ - 8), V(PX, top + 3.0, PZ), V(PX, top + 3.0, PZ), 60},
		{17.70, 19.92, V(BX, 3.2, BZ - 5.4), V(BX, 3.1, BZ - 4.4), V(BX, 3.0, BZ), V(BX, 3.0, BZ), 52},
		{19.92, 21.30, V(BX, 3.6, BZ - 7.6), V(BX, 3.8, BZ - 8.4), V(BX, 3.2, BZ), V(BX, 3.4, BZ), 56, false, 2},
		{21.30, 22.60, V(BX + 3.5, 3.9, BZ - 6.0), V(BX + 3.5, 3.9, BZ - 5.2), V(BX + 3.5, 3.7, BZ - 3.0), V(BX + 3.5, 3.7, BZ - 3.0), 52, false, -3},
	}
end

return EP
