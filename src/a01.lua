-- A1: In this town, every time you get angry, you grow ten times bigger. (Castle Kingdom) voice 21.5 s
local EP = {duration = 23.4, fadeIn = 0.02}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl, gma
local P = {}
local popPart, popEm, dustEm
local OX = -1500
local SY = 0.42                 -- cobblestone street top
local SX, SZ = OX - 40, 0       -- street spot for the hook / phone scene
local CX, CZ = OX - 52, 98      -- courtyard next to the castle keep
local WX, WZ = OX - 128, 0      -- just inside the great wall
local HX, HZ = OX - 112, 0       -- hug spot

local rageImg
local function rage(c)
	if not rageImg then
		local AS = game:GetService("AssetService")
		local img = AS:CreateEditableImage({Size = Vector2.new(256, 256)})
		local function dot(x, y, r, col) img:DrawCircle(Vector2.new(math.floor(x), math.floor(y)), r, col, 0, Enum.ImageCombineType.BlendSourceOver) end
		local INK = Color3.fromRGB(15, 10, 10)
		for k = 0, 40 do local u = k / 40; dot(52 + u * 56, 62 + u * 26, 9, INK); dot(204 - u * 56, 62 + u * 26, 9, INK) end -- thick V brows
		for _, x in ipairs({84, 172}) do dot(x, 112, 22, INK); dot(x, 112, 17, Color3.new(1, 1, 1)); dot(x, 114, 8, INK) end
		img:DrawRectangle(Vector2.new(58, 158), Vector2.new(140, 56), INK, 0, Enum.ImageCombineType.BlendSourceOver)
		img:DrawRectangle(Vector2.new(66, 164), Vector2.new(124, 44), Color3.new(1, 1, 1), 0, Enum.ImageCombineType.BlendSourceOver)
		for k = 1, 5 do img:DrawRectangle(Vector2.new(66 + k * 20.6, 164), Vector2.new(4, 44), INK, 0, Enum.ImageCombineType.BlendSourceOver) end
		img:DrawRectangle(Vector2.new(66, 184), Vector2.new(124, 4), INK, 0, Enum.ImageCombineType.BlendSourceOver)
		for _, p in ipairs({{28, 40}, {228, 40}}) do for k = -1, 1, 2 do for j = 0, 10 do dot(p[1] + k * j * 1.2 + (k > 0 and 6 or -6), p[2] + j * 1.6, 3, Color3.fromRGB(230, 30, 30)) end end end -- anger marks
		rageImg = img
	end
	local d = c.ClassicHead:FindFirstChild("face"); if not d then return end
	d:SetAttribute("Kind", "rage"); d.TextureContent = Content.fromObject(rageImg)
end
local function KF(c, k) if k == "angry" then return rage(c) end; local E = EP.E; local d = c.ClassicHead:FindFirstChild("face"); if d then d:SetAttribute("Kind", nil) end; E.face(c, k) end
local function far(c) c.HumanoidRootPart.CFrame = CFrame.new(0, -300, 0) end
local function L(a, b, u) return a + (b - a) * math.clamp(u, 0, 1) end
local function S(t, a, b) return math.clamp((t - a) / (b - a), 0, 1) end
local function back(u) u = math.clamp(u, 0, 1); local s = 2.0; return 1 + (s + 1) * (u - 1) ^ 3 + s * (u - 1) ^ 2 end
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

-- how big each of them is over time
local function kidS(t)
	if t < 1.0 then return 8.8 end
	if t < 5.9 then return 0.88 end
	if t < 8.88 then return L(0.88, 8.8, back(S(t, 5.9, 6.5))) end
	if t < 10.48 then return L(8.8, 11.5, back(S(t, 8.88, 9.25))) end
	if t < 19.0 then return L(11.5, 15, back(S(t, 10.48, 10.9))) end
	return L(15, 0.88, S(t, 19.0, 19.9) ^ 0.6)
end
local function momS(t)
	if t < 12.4 then return 1.0 end
	if t < 19.0 then return L(1.0, 21, back(S(t, 12.4, 13.3))) end
	return L(21, 1.0, S(t, 19.0, 19.9) ^ 0.6)
end

function EP.setup(E)
	local cast = workspace.Cast
	kid, mom, man, girl, gma = cast.Kid, cast.Mom, cast.Man, cast.Girl, cast.Grandma
	E.dress(kid, {top = "hoodie", color = C(240, 60, 70), accent = C(255, 255, 255), mark = "star", bottom = "jeans"})
	E.dress(mom, {top = "sweater", color = C(150, 90, 200), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(man, {top = "shirt", color = C(90, 170, 220), tie = C(40, 40, 90), bottom = "slacks", bcolor = C(70, 70, 80), shoes = C(40, 30, 30)})
	E.dress(girl, {top = "tee", color = C(255, 205, 60), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(60, 90, 160)})
	E.dress(gma, {top = "sweater", color = C(220, 110, 150), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(90, 80, 110), shoes = C(80, 50, 50)})
	EP.castList = {kid, mom, man, girl, gma}
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and m.Name:match("^Ep%d") then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	for _, c in ipairs(EP.castList) do local d = c.ClassicHead:FindFirstChild("face"); if d then d:SetAttribute("Kind", nil) end end -- saved Kind without its image would block E.face
	local oldw = workspace:FindFirstChild("A01"); if oldw then oldw:Destroy() end
	local w = Instance.new("Model"); w.Name = "A01"; w.Parent = workspace
	P.phone = part(V(0.5, 0.9, 0.12), C(20, 20, 25), nil, nil, w)
	local scr = part(V(0.42, 0.78, 0.02), C(90, 170, 255), Enum.Material.Neon, nil, w); P.screen = scr
	P.angry = label("ANGRY!", C(255, 70, 60), 0.7)
	P.say = label("", C(255, 255, 255), 0.75)
	P.x = label("x10", C(255, 220, 60), 0.5, C(150, 40, 20))
	-- dust burst on growth, sparkles on the hug
	popPart = part(V(1, 1, 1), C(0, 0, 0), nil, nil, w); popPart.Transparency = 1
	dustEm = Instance.new("ParticleEmitter"); dustEm.Rate = 0; dustEm.Lifetime = NumberRange.new(0.8, 1.4); dustEm.Speed = NumberRange.new(10, 25)
	dustEm.SpreadAngle = Vector2.new(80, 80); dustEm.EmissionDirection = Enum.NormalId.Top; dustEm.Drag = 3
	dustEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 9)}); dustEm.Transparency = NumberSequence.new(0.3, 1)
	dustEm.Color = ColorSequence.new(C(200, 190, 170)); dustEm.Texture = "rbxasset://textures/particles/smoke_main.dds"; dustEm.Parent = popPart
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.5, 1.0); popEm.Speed = NumberRange.new(8, 16)
	popEm.SpreadAngle = Vector2.new(180, 180); popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(255, 230, 120), C(255, 150, 200)); popEm.LightEmission = 0.8; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	local function dust(pos, n) return function() popPart.Position = pos; dustEm:Emit(n) end end
	E.at(0.05, dust(V(SX, SY + 1, SZ), 40))
	E.at(5.95, dust(V(CX, SY + 1, CZ), 50))
	E.at(8.9, dust(V(CX, SY + 1, CZ), 40))
	E.at(10.5, dust(V(WX, SY + 1, WZ + 10), 60))
	E.at(12.45, dust(V(WX - 10, SY + 1, WZ - 20), 70))
	E.at(19.95, function() popPart.Position = V(HX, SY + 7.5, HZ); popEm:Emit(45) end)
end

EP.anims = {"idle", "joy", "sad", "wave", "carry", "gwalk", "laugh"}
EP.clock = {{0, 15.2}, {30, 15.2}}
function EP.shake(t)
	local function k(a, s, d) d = d or 0.35; return (t >= a and t < a + d) and s * (1 - (t - a) / d) or 0 end
	local m = math.max(k(5.95, 0.5), k(8.9, 0.6), k(10.5, 0.9), k(12.45, 1.1), k(19.95, 0.3))
	if t < 1.0 then m = math.max(m, 0.35 * math.abs(math.sin(t * 7))) end -- giant footsteps
	return m
end

function EP.update(E, t)
	EP.E = E
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	hide(P.phone); hide(P.screen)
	show(P.angry, nil, false); show(P.say, nil, false); show(P.x, nil, false)
	E.scale(man, 1.0); E.scale(girl, 0.85); E.scale(gma, 0.95)
	local ks, ms = kidS(t), momS(t)
	E.scale(kid, ks); E.scale(mom, ms)

	if t < 1.0 then -- HOOK: a giant kid in the street, the town runs
		E.place(kid, SX, SY, SZ, -90); E.play(kid, "idle"); KF(kid, "angry")
		for i, c in ipairs({man, girl, gma}) do
			local x = SX + 30 + t * 9 + i * 3
			E.place(c, x, SY, SZ + ({-3, 2, -1})[i], -90); E.play(c, "gwalk", 0.1, 2.4); E.face(c, "scared")
		end
		return
	end
	if t < 3.6 then -- the rule: the neighbour gets angry and grows x10
		local u = S(t, 1.76, 2.6)
		E.scale(man, L(1, 10, back(u)))
		E.place(man, SX + 20, SY, SZ + 2, -90); E.play(man, "idle"); E.face(man, "angry")
		if t >= 1.76 then show(P.x, above(man, 1.4), true, "x10", 1 + 0.3 * (1 - S(t, 2.5, 2.8))) end
		return
	end
	if t < 5.9 then -- Mom took my phone. I got angry.
		E.place(kid, SX + 4.7, SY, SZ, -90); E.place(mom, SX + 7.4, SY, SZ, 90)
		E.play(kid, t < 4.9 and "carry" or "idle"); E.play(mom, "idle")
		KF(kid, t < 5.5 and "shocked" or "angry"); KF(mom, "determined")
		local hand = t < 4.9 and kid.RightHand or mom.RightHand
		local cf = hand.CFrame * CFrame.new(0, -0.5, 0)
		P.phone.CFrame = cf; P.screen.CFrame = cf * CFrame.new(0, 0, -0.07)
		if t >= 5.5 then show(P.angry, above(kid, 1.3), true, "ANGRY!", 1 + 0.3 * (1 - S(t, 5.5, 5.8))) end
		return
	end
	if t < 10.48 then -- taller than the school / Grounded? Bigger.
		E.place(kid, CX, SY, CZ, 0); E.play(kid, t < 8.88 and "joy" or "idle"); KF(kid, t < 8.0 and "laugh" or "angry")
		E.place(mom, CX + 1, SY, CZ - 8 * ks / 8.8 - 4, 180); E.play(mom, "wave"); KF(mom, "angry")
		if t >= 8.0 and t < 8.88 then show(P.say, above(mom, 1.2), true, "GROUNDED!") end
		if t >= 9.6 then show(P.say, above(mom, 1.2), true, "NO DESSERT!") end
		return
	end
	if t < 15.28 then -- BIGGER at the wall, then Mom grows even bigger behind
		E.place(kid, WX + 22, SY, WZ + 8, -90); E.play(kid, t < 12.4 and "joy" or "idle"); KF(kid, t < 12.4 and "angry" or "scared")
		E.place(mom, WX + 2, SY, WZ - 18, -70); E.play(mom, "idle"); KF(mom, "angry")
		if t >= 12.45 then show(P.angry, above(mom, 1.3), true, "ANGRY!!!", 1 + 0.3 * (1 - S(t, 12.45, 12.8))) end
		return
	end
	if t < 19.0 then -- sorry / sorry: giant faces among the clouds
		if t < 17.28 then E.place(kid, WX + 22, SY, WZ + 8, -90) end; E.place(mom, WX + 2, SY, WZ - 18, -70)
		E.play(kid, "sad"); E.play(mom, t < 17.28 and "idle" or "sad")
		KF(kid, t < 16.0 and "sad" or "smile"); KF(mom, t < 17.28 and "angry" or "smile")
		if t >= 15.9 and t < 17.2 then show(P.say, above(kid, 1.0), true, "SORRY...") end
		if t >= 17.28 then show(P.say, above(mom, 1.0), true, "SORRY...") end
		return
	end
	-- shrink into one big hug
	local u = S(t, 19.0, 19.5)
	E.place(kid, L(WX + 22, HX - 0.7, u), SY, L(WZ + 8, HZ, u), -90); E.place(mom, L(WX + 2, HX + 0.7, u), SY, L(WZ - 18, HZ, u), 90)
	E.play(kid, "carry"); E.play(mom, "carry"); KF(kid, "happy"); KF(mom, "happy")
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	EP.shots = {
		{0.00, 1.00, V(SX + 48, 9, SZ + 4), V(SX + 42, 11, SZ + 3), V(SX, 30, SZ), V(SX, 33, SZ), 68, false, 6},
		{1.00, 3.60, V(SX + 44, 4.0, SZ + 2), V(SX + 82, 4.0, SZ + 2), V(SX + 20, 5, SZ + 2), V(SX + 20, 30, SZ + 2), 64},
		{3.60, 5.90, V(SX + 6, 5.0, SZ - 11.5), V(SX + 6, 4.8, SZ - 10.5), V(SX + 6, 4.3, SZ), V(SX + 5.6, 4.5, SZ), 56},
		{5.90, 8.00, V(CX + 26, 6, CZ - 60), V(CX + 30, 10, CZ - 78), V(CX + 6, 20, CZ + 10), V(CX + 6, 26, CZ + 10), 62},
		{8.00, 10.48, V(CX + 4, 1.6, CZ - 24), V(CX + 4, 1.4, CZ - 26), V(CX, 18, CZ), V(CX, 34, CZ), 70, false, -4},
		{10.48, 12.40, V(WX + 135, 6, WZ + 3), V(WX + 150, 8, WZ + 3), V(WX + 22, 46, WZ + 6), V(WX + 22, 54, WZ + 6), 62},
		{12.40, 15.28, V(WX + 160, 4, WZ + 3), V(WX + 175, 4, WZ + 3), V(WX + 14, 40, WZ - 4), V(WX + 6, 62, WZ - 12), 70, false, 5},
		{15.28, 17.28, function() return kid.ClassicHead.Position + V(84, 4, 34) end, function() return kid.ClassicHead.Position + V(74, 4, 30) end, function() return kid.ClassicHead.Position end, function() return kid.ClassicHead.Position end, 50, true},
		{17.28, 19.00, function() return mom.ClassicHead.Position + V(140, -8, 80) end, function() return mom.ClassicHead.Position + V(124, -8, 72) end, function() return mom.ClassicHead.Position end, function() return mom.ClassicHead.Position end, 50, true},
		{19.00, 23.40, V(HX - 1.5, 12, HZ - 40), V(HX - 1.2, 5.0, HZ - 14), V(HX - 4, 9, HZ), V(HX - 1.2, 3.2, HZ), 56},
	}
end

return EP
