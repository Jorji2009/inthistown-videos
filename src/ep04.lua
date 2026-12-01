-- EP04: In this town, if you lie, you turn blue. 34.5 s
local EP = {duration = 34.5, fadeIn = 0.05}
local C = Color3.fromRGB
local V = Vector3.new
local kid, mom, man, girl, buddy, baby
local home = workspace.Sets.Home
local P = {}
local popPart, popEm
local FY, SY = 0.5, 0.8
local BLUE, LBLUE = C(70, 135, 235), C(140, 185, 245)
local skin0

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

local function buildProps(w)
	-- bench + lunchbox in town
	part(V(4.2, 0.3, 1.3), C(150, 100, 60), Enum.Material.WoodPlanks, nil, w).CFrame = CFrame.new(-14, 2.25, 13.3)
	for _, x in ipairs({-15.8, -12.2}) do part(V(0.3, 1.4, 1.1), C(60, 60, 60), Enum.Material.Metal, nil, w).CFrame = CFrame.new(x, 1.5, 13.3) end
	part(V(4.2, 1.2, 0.25), C(150, 100, 60), Enum.Material.WoodPlanks, nil, w).CFrame = CFrame.new(-14, 3.2, 13.95)
	P.lunch = part(V(1.0, 0.7, 0.6), C(240, 80, 80), nil, nil, w)
	-- mom's notebook, propped open on the table
	local nb = Instance.new("Model"); nb.Name = "Notebook"; nb.Parent = w; P.nb = nb
	local book = part(V(2.3, 3.0, 0.08), C(255, 252, 240), nil, nil, nb); book.CFrame = CFrame.new(300.6, 5.15, -4.0) * CFrame.Angles(-0.22, 0, 0)
	local cover = part(V(2.5, 3.2, 0.06), C(60, 90, 170), nil, nil, nb); cover.CFrame = book.CFrame * CFrame.new(0, 0, -0.08)
	part(V(0.12, 2.2, 0.6), C(90, 60, 40), nil, nil, nb).CFrame = CFrame.new(300.6, 4.6, -4.5) * CFrame.Angles(0.4, 0, 0)
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Back; sg.CanvasSize = Vector2.new(460, 600); sg.LightInfluence = 0.15; sg.Parent = book
	local title = Instance.new("TextLabel"); title.Size = UDim2.fromOffset(420, 90); title.Position = UDim2.fromOffset(20, 20); title.BackgroundTransparency = 1
	title.TextScaled = true; title.Font = Enum.Font.PatrickHand; title.TextColor3 = C(30, 40, 90); title.Text = "my lies"; title.Parent = sg
	P.title = title
	nb.PrimaryPart = book; P.nbHome = book.CFrame
	P.lines = {}
	local texts = {"\"Your drawing is amazing.\"", "\"We're not poor.\"", "\"Your dog went to live on a farm.\""}
	for i, tx in ipairs(texts) do
		local blot = Instance.new("Frame"); blot.Size = UDim2.fromOffset(150, 120); blot.Position = UDim2.fromOffset(155, 140); blot.BackgroundColor3 = BLUE
		Instance.new("UICorner", blot).CornerRadius = UDim.new(0.5, 0); blot.Parent = sg
		local l = Instance.new("TextLabel"); l.Size = UDim2.fromOffset(420, 300); l.Position = UDim2.fromOffset(20, 280); l.BackgroundTransparency = 1
		l.TextScaled = true; l.TextWrapped = true; l.Font = Enum.Font.PatrickHand; l.TextColor3 = C(30, 40, 90); l.Text = tx; l.Parent = sg
		P.lines[i] = {blot = blot, lab = l}
	end
	P.blots = {}
	for i = 1, 3 do
		local b2 = Instance.new("Frame"); b2.Size = UDim2.fromOffset(110, 90); b2.Position = UDim2.fromOffset(30 + (i - 1) * 140, 200 + (i % 2) * 120); b2.BackgroundColor3 = BLUE
		Instance.new("UICorner", b2).CornerRadius = UDim.new(0.5, 0); b2.Parent = sg; P.blots[i] = b2
	end
	-- the notebook the kid holds
	P.held = part(V(1.4, 1.8, 0.18), C(60, 90, 170), nil, nil, w)
	-- drawing / wallet / dog photo flashes are told by the page; keep it simple
end

function EP.setup(E)
	local cast = workspace.Cast
	kid, mom, man, girl, buddy = cast.Kid, cast.Mom, cast.Man, cast.Girl, cast.Buddy
	baby = girl
	E.dress(kid, {top = "hoodie", color = C(240, 60, 70), accent = C(255, 255, 255), mark = "star", bottom = "jeans"})
	E.dress(mom, {top = "sweater", color = C(250, 200, 90), accent = C(255, 255, 255), bottom = "slacks", bcolor = C(60, 60, 80), shoes = C(110, 60, 60)})
	E.dress(man, {top = "shirt", color = C(120, 200, 140), tie = C(40, 40, 90), bottom = "slacks", bcolor = C(70, 70, 80), shoes = C(40, 30, 30)})
	E.dress(girl, {top = "tee", color = C(255, 160, 210), mark = "heart", accent = C(230, 60, 90), bottom = "shorts", bcolor = C(200, 120, 220)})
	E.dress(buddy, {top = "hoodie", color = C(80, 170, 110), accent = C(255, 255, 255), mark = "stripe", bottom = "jeans"})
	EP.castList = {kid, mom, man, girl, buddy}
	skin0 = skin0 or kid.ClassicHead.Color
	E.skin(mom, BLUE); E.skin(man, BLUE)
	local diary = home:FindFirstChild("Diary"); if diary then diary:PivotTo(CFrame.new(0, -300, 0)) end
	for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and ({Tank = 1, Chute = 1, Clouds = 1, Umbrella = 1, Bolt = 1, Bird = 1, Under = 1, Ep7 = 1, Ep8 = 1, Ep9 = 1})[m.Name] then m:PivotTo(CFrame.new(0, -300, 0)) end end
	for _, c in ipairs(EP.castList) do for _, g in ipairs(c.ClassicHead:GetChildren()) do if g:IsA("BillboardGui") then g:Destroy() end end end
	local old = workspace:FindFirstChild("Ep4"); if old then old:Destroy() end
	local w = Instance.new("Model"); w.Name = "Ep4"; w.Parent = workspace
	buildProps(w)
	popPart = part(V(1, 1, 1), C(0, 0, 0)); popPart.Transparency = 1
	popEm = Instance.new("ParticleEmitter"); popEm.Rate = 0; popEm.Lifetime = NumberRange.new(0.5, 1.1); popEm.Speed = NumberRange.new(5, 12)
	popEm.SpreadAngle = Vector2.new(180, 180)
	popEm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 0)})
	popEm.Color = ColorSequence.new(C(90, 160, 255), C(220, 240, 255)); popEm.LightEmission = 0.9; popEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"; popEm.Parent = popPart
	local function burst(pos, n) return function() popPart.Position = pos; popEm:Emit(n) end end
	E.at(0.6, burst(V(300, 4.6, 1.2), 70))
	E.at(19.2, burst(V(300.6, 4.0, -5.2), 25)); E.at(21.5, burst(V(300.6, 4.0, -4.0), 25)); E.at(23.0, burst(V(300.6, 4.0, -2.8), 25))
	E.at(31.95, burst(V(300, 4.6, 1.2), 80))
end

EP.anims = {"idle", "wave", "laugh", "joy", "sad", "sit", "carry", "read"}
EP.clock = {{0, 0.5}, {2.3, 0.5}, {2.31, 14}, {27.6, 14}, {27.61, 0.5}, {40, 0.5}}
function EP.shake(t)
	if t >= 0.6 and t < 1.0 then return 0.3 end
	if t >= 31.95 and t < 32.4 then return 0.3 end
	return 0
end

local function dinner(E, t, kidBlue, mood)
	E.place(mom, 298, 2.4, -0.9, 0, -0.35); E.play(mom, "sit")
	E.place(man, 302, 2.4, -0.9, 0, -0.35); E.play(man, "sit")
	E.place(kid, 300, FY, 1.2, 0); E.play(kid, mood == "joy" and "joy" or "idle")
	E.skin(kid, kidBlue and BLUE or skin0)
end

function EP.update(E, t)
	for _, c in ipairs(workspace.Cast:GetChildren()) do far(c) end
	E.scale(kid, 0.88); E.scale(mom, 1.0); E.scale(man, 1.05); E.scale(girl, 0.5); E.scale(buddy, 0.82)
	E.skin(girl, LBLUE); E.skin(kid, skin0)
	hide(P.lunch); hide(P.held)
	P.nb:PivotTo((t >= 13.5 and t < 27.6) and P.nbHome or CFrame.new(0, -300, 0))
	for i, ln in ipairs(P.lines) do
		local tl = ({18.9, 21.3, 22.9})[i]
		local on = t >= tl and t < (({21.3, 22.9, 99})[i])
		ln.lab.Visible = on; ln.blot.Visible = on
	end
	for _, b2 in ipairs(P.blots) do b2.Visible = t < 18.9 end
	P.title.Visible = t < 18.9

	if t < 2.3 then -- HOOK: the kid turns blue at dinner
		dinner(E, t, t >= 0.6, t >= 0.6 and "joy" or "idle")
		E.face(kid, t < 0.6 and "nervous" or (t < 1.3 and "shocked" or "laugh"))
		E.face(mom, t < 0.6 and "smile" or "laugh"); E.face(man, t < 0.6 and "smile" or "laugh")
	elseif t < 8.4 then -- my whole family is blue: mom, dad, baby sister
		E.place(mom, 300.5, FY, 4.5, 180); E.place(man, 302.5, FY, 5.6, 180); E.place(girl, 301.3, FY, 3.0, 180)
		E.play(mom, t < 4.85 and "idle" or "wave"); E.play(man, (t >= 5.5 and t < 6.2) and "wave" or "idle"); E.play(girl, t >= 6.2 and "joy" or "idle")
		E.face(mom, "smile"); E.face(man, "happy"); E.face(girl, "laugh")
	elseif t < 10.2 then -- I'm the only normal one
		E.place(mom, 300.5, FY, 4.5, 180); E.place(man, 302.5, FY, 5.6, 180); E.place(girl, 301.3, FY, 3.0, 180)
		E.play(mom, "idle"); E.play(man, "idle"); E.play(girl, "idle"); E.face(mom, "smile"); E.face(man, "smile"); E.face(girl, "smile")
		E.place(kid, 299.6, FY, 7.4, 180); E.play(kid, "idle"); E.face(kid, "angry")
	elseif t < 13.5 then -- I ate lunch alone
		E.place(kid, -14, 2.4, 13.1, 0, -0.35); E.play(kid, "sit"); E.face(kid, "sad")
		local hp = kid.RightHand.Position; P.lunch.CFrame = CFrame.new(-13.0, 2.75, 13.1)
		E.place(buddy, -21.5, SY, 12.2, 150); E.place(girl, -20.2, SY, 11.5, -150)
		E.scale(girl, 0.85); E.skin(girl, skin0)
		E.play(buddy, "laugh"); E.play(girl, "laugh"); E.face(buddy, "laugh"); E.face(girl, "laugh")
	elseif t < 15.6 then -- then I found mom's notebook
		E.place(kid, 300.6, FY, -0.7, 0); E.play(kid, "read"); E.face(kid, "shocked")
	elseif t < 25.5 then -- every blue spot had a lie written next to it
		E.place(kid, 298.4, FY, -0.6, E.yawTo(298.4, -0.6, 300.6, -4)); E.play(kid, "idle"); E.face(kid, t < 24 and "sad" or "cry")
	elseif t < 27.6 then -- every lie was for me
		E.place(kid, 300.6, FY, -0.7, 0); E.play(kid, "sad"); E.face(kid, "cry")
	elseif t < 30.9 then -- that night at dinner, I told my first lie
		dinner(E, t, false, "idle"); E.face(kid, "determined"); E.face(mom, "smile"); E.face(man, "smile")
	elseif t < 32.75 then -- "I love being blue."
		dinner(E, t, t >= 31.95, t >= 31.95 and "joy" or "idle")
		E.face(kid, t < 31.95 and "smile" or "laugh"); E.face(mom, t < 31.95 and "smile" or "shocked"); E.face(man, t < 31.95 and "smile" or "shocked")
	else -- and now we match
		dinner(E, t, true, "joy"); E.face(kid, "laugh"); E.face(mom, "laugh"); E.face(man, "laugh")
	end
end

EP.shots = {}
local _setup = EP.setup
EP.setup = function(E)
	_setup(E)
	EP.shots = {
		{0.00, 2.30, V(300.0, 6.2, -12.2), V(300.0, 5.6, -10.6), V(300.0, 4.0, 0.6), V(300.0, 4.0, 0.8), 52},
		{2.30, 4.85, V(301.4, 6.4, 13.0), V(301.4, 6.0, 12.4), V(301.4, 3.4, 4.4), V(301.4, 3.4, 4.4), 58},
		{4.85, 5.50, V(300.5, 5.4, 9.6), V(300.5, 5.3, 9.3), E.H(mom, -0.4), E.H(mom, -0.4), 52, true},
		{5.50, 6.20, V(302.5, 5.6, 10.6), V(302.5, 5.5, 10.3), E.H(man, -0.4), E.H(man, -0.4), 52, true},
		{6.20, 8.40, V(301.3, 2.8, 7.4), V(301.3, 2.6, 7.0), V(301.3, 1.7, 3.0), V(301.3, 1.7, 3.0), 50},
		{8.40, 10.20, V(299.8, 5.4, 13.0), V(299.8, 5.0, 12.4), V(300.4, 3.4, 5.5), V(300.2, 3.2, 6.0), 56},
		{10.20, 13.50, V(-10.0, 4.2, 6.0), V(-10.6, 4.0, 6.6), V(-15.5, 2.6, 13.0), V(-15.5, 2.6, 13.0), 56},
		{13.50, 15.60, V(304.6, 5.8, -10.6), V(304.3, 5.6, -10.0), V(300.6, 3.6, -1.0), V(300.6, 3.8, -1.0), 54},
		{15.60, 19.00, V(300.6, 6.4, 2.0), V(300.6, 5.6, 0.2), V(300.6, 5.0, -4.0), V(300.6, 5.0, -4.0), 52},
		{19.00, 21.30, V(300.6, 5.3, -0.6), V(300.6, 5.3, -0.9), V(300.6, 5.0, -4.0), V(300.6, 5.0, -4.0), 50},
		{21.30, 22.90, V(300.9, 5.4, -0.8), V(300.8, 5.3, -1.0), V(300.6, 5.0, -4.0), V(300.6, 5.0, -4.0), 50},
		{22.90, 25.50, V(300.3, 5.3, -0.5), V(300.5, 5.2, -1.0), V(300.6, 5.0, -4.0), V(300.6, 4.9, -4.0), 50},
		{25.50, 27.60, V(300.6, 5.6, -8.0), V(300.6, 5.4, -7.4), E.H(kid, -0.6), E.H(kid, -0.6), 52, true},
		{27.60, 30.90, V(300.0, 6.6, -12.6), V(300.0, 6.2, -11.8), V(300.0, 3.9, 0.0), V(300.0, 3.9, 0.3), 54},
		{30.90, 32.75, V(300.0, 5.6, -8.0), V(300.0, 5.4, -7.0), V(300.0, 4.0, 1.0), V(300.0, 4.0, 1.0), 50},
		{32.75, 34.50, V(300.0, 6.4, -12.4), V(300.0, 6.8, -12.8), V(300.0, 3.8, 0.0), V(300.0, 3.8, 0.0), 56},
	}
end

return EP
