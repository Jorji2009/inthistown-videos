-- Ninja Village district, centre (1500, 0, 0). Every overlapping pair of parts is offset so no two faces share a plane (no flicker).
local OX, OZ = 1500, 0
local C = Color3.fromRGB
local V = Vector3.new
local root = workspace:FindFirstChild("Districts") or Instance.new("Folder")
root.Name = "Districts"; root.Parent = workspace
local old = root:FindFirstChild("Ninja"); if old then old:Destroy() end
local M = Instance.new("Model"); M.Name = "Ninja"
local count = 0
local function P(size, cf, col, mat, shape, parent)
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = true; p.Size = size; p.CFrame = cf; p.Color = col
	p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent or M
	count += 1
	return p
end
local function W(size, cf, col, mat, parent)
	local p = Instance.new("WedgePart")
	p.Anchored = true; p.Size = size; p.CFrame = cf; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
	p.Parent = parent or M
	count += 1
	return p
end
local function at(x, y, z) return CFrame.new(OX + x, y, OZ + z) end

-- ground and paths
P(V(420, 2, 300), at(0, -1, 0), C(98, 150, 70), Enum.Material.Grass)
P(V(260, 0.4, 16), at(0, 0.2, 0), C(170, 140, 100), Enum.Material.Ground) -- main street (top y 0.4)
P(V(16, 0.4, 90), at(-60, 0.21, 45), C(170, 140, 100), Enum.Material.Ground)
-- stone border strips (slightly higher so faces never coincide)
for _, s in ipairs({-1, 1}) do P(V(260, 0.5, 0.8), at(0, 0.25, s * 8.4), C(140, 140, 135), Enum.Material.Slate) end

-- house builder: wooden frame, white plaster walls, two-tier dark tile roof with upturned eaves
local WOOD, DARK, PLASTER, TILE = C(110, 70, 45), C(60, 40, 30), C(238, 232, 215), C(55, 60, 70)
local function house(x, z, w, d, rot, tall)
	local f = Instance.new("Model"); f.Name = "House"; f.Parent = M
	local base = at(x, 0, z) * CFrame.Angles(0, math.rad(rot), 0)
	local h = tall and 9 or 6.5
	P(V(w + 1.2, 1, d + 1.2), base * CFrame.new(0, 0.5, 0), C(120, 115, 105), Enum.Material.Cobblestone, nil, f) -- stone plinth top y 1
	P(V(w, h, d), base * CFrame.new(0, 1 + h / 2, 0), PLASTER, Enum.Material.Plaster, nil, f)
	-- dark beams 0.15 proud of the wall faces
	for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do
		P(V(0.6, h + 0.02, 0.6), base * CFrame.new(sx * (w / 2), 1 + h / 2, sz * (d / 2)), DARK, Enum.Material.Wood, nil, f)
	end end
	P(V(w + 0.3, 0.5, d + 0.3), base * CFrame.new(0, 1 + h * 0.5, 0), DARK, Enum.Material.Wood, nil, f)
	P(V(w + 0.3, 0.5, d + 0.3), base * CFrame.new(0, 1 + h - 0.25, 0), DARK, Enum.Material.Wood, nil, f)
	-- front door (sliding paper screen) and windows on -z face (local)
	P(V(2.6, 4.2, 0.2), base * CFrame.new(0, 1 + 2.1, -d / 2 - 0.12), C(245, 235, 200), Enum.Material.SmoothPlastic, nil, f)
	P(V(2.9, 0.25, 0.3), base * CFrame.new(0, 1 + 4.3, -d / 2 - 0.2), DARK, Enum.Material.Wood, nil, f)
	for _, sx in ipairs({-1, 1}) do
		local win = P(V(2, 1.6, 0.2), base * CFrame.new(sx * w * 0.3, 1 + h * 0.72, -d / 2 - 0.12), C(255, 220, 150), Enum.Material.Neon, nil, f)
		win.Transparency = 0.15
	end
	-- roof: two wedges meeting at a ridge, overhanging; then a smaller upper tier
	local function roof(y, ww, dd, rise)
		for _, s in ipairs({-1, 1}) do
			W(V(ww, rise, dd / 2), base * CFrame.new(0, y + rise / 2, s * dd / 4) * CFrame.Angles(0, s > 0 and math.pi or 0, 0), TILE, Enum.Material.Slate, f)
		end
		P(V(ww + 0.4, 0.5, 0.8), base * CFrame.new(0, y + rise + 0.2, 0), C(35, 38, 45), Enum.Material.Slate, nil, f)
		-- upturned eave tips
		for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do
			W(V(0.8, 0.9, 1.4), base * CFrame.new(sx * (ww / 2 - 0.4), y + 0.45, sz * (dd / 2 - 0.7)) * CFrame.Angles(0, sz > 0 and math.pi or 0, 0), TILE, Enum.Material.Slate, f)
		end end
	end
	roof(1 + h, w + 3, d + 3.4, 3.2)
	if tall then
		P(V(w * 0.6, 3, d * 0.6), base * CFrame.new(0, 1 + h + 3.2 + 1.5, 0), PLASTER, Enum.Material.Plaster, nil, f)
		roof(1 + h + 3.2 + 3, w * 0.6 + 2.6, d * 0.6 + 2.8, 2.6)
	end
	return f
end

-- two rows of houses facing the street
local xs = {-110, -88, -66, -40, -18, 18, 40, 64, 88, 110}
for i, x in ipairs(xs) do
	house(x, 20, 14, 11, 0, i % 3 == 0) -- north row, door faces -z (street)
	house(x + 4, -20, 13, 11, 180, i % 4 == 1)
end

-- torii gate at the west end of the street, big and red
local RED, BLACK = C(200, 40, 35), C(25, 25, 28)
local function torii(x, z, s)
	local g = Instance.new("Model"); g.Name = "Torii"; g.Parent = M
	for _, sz in ipairs({-1, 1}) do
		P(V(18 * s, 1.6 * s, 1.6 * s), at(x, 9 * s, z + sz * 7 * s) * CFrame.Angles(0, 0, math.pi / 2), RED, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, g)
		P(V(1.8 * s, 1.2 * s, 1.8 * s), at(x, 0.6 * s, z + sz * 7 * s), BLACK, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, g).CFrame = at(x, 0.6 * s, z + sz * 7 * s) * CFrame.Angles(0, 0, math.pi / 2)
	end
	P(V(1.2 * s, 1 * s, 19 * s), at(x, 14 * s, z), RED, Enum.Material.SmoothPlastic, nil, g) -- nuki
	P(V(1.8 * s, 1.4 * s, 22 * s), at(x, 17.2 * s, z), RED, Enum.Material.SmoothPlastic, nil, g) -- kasagi
	P(V(2.1 * s, 0.6 * s, 23 * s), at(x, 18.2 * s, z), BLACK, Enum.Material.SmoothPlastic, nil, g)
	P(V(0.9 * s, 3 * s, 2.4 * s), at(x, 15.6 * s, z), RED, Enum.Material.SmoothPlastic, nil, g)
end
torii(-128, 0, 1)
torii(-60, 60, 0.8)

-- pagoda landmark at the end of the side path
local function pagoda(x, z)
	local g = Instance.new("Model"); g.Name = "Pagoda"; g.Parent = M
	local y = 0
	P(V(16, 2, 16), at(x, 1, z), C(150, 145, 135), Enum.Material.Cobblestone, nil, g); y = 2
	for i = 1, 5 do
		local s = 11 - i * 1.3
		P(V(s, 5, s), at(x, y + 2.5, z), RED, Enum.Material.Wood, nil, g)
		for _, a in ipairs({0, 90, 180, 270}) do
			W(V(s + 5, 2, 3.2), at(x, y + 5 + 1, z) * CFrame.Angles(0, math.rad(a), 0) * CFrame.new(0, 0, -(s / 2 + 0.8)), TILE, Enum.Material.Slate, g)
		end
		P(V(s + 0.6, 0.6, s + 0.6), at(x, y + 5 + 0.3, z), TILE, Enum.Material.Slate, nil, g)
		y += 7
	end
	P(V(0.6, 8, 0.6), at(x, y + 4, z), C(200, 170, 60), Enum.Material.Metal, nil, g)
end
pagoda(-60, 100)

-- cherry blossom trees (pink) and wisteria (purple hanging) with petal particles
local PINKS = {C(255, 183, 197), C(255, 160, 185), C(250, 200, 215)}
local function cherry(x, z, s)
	local g = Instance.new("Model"); g.Name = "Cherry"; g.Parent = M
	P(V(1.2 * s, 7 * s, 1.2 * s), at(x, 3.5 * s, z) * CFrame.Angles(0, 0, 0.12), C(90, 55, 45), Enum.Material.Wood, nil, g)
	P(V(0.8 * s, 4 * s, 0.8 * s), at(x + 1.5 * s, 6.5 * s, z) * CFrame.Angles(0, 0, -0.7), C(90, 55, 45), Enum.Material.Wood, nil, g)
	local rnd = Random.new(math.floor(x * 7 + z * 13))
	local top
	for i = 1, 7 do
		local b = P(V(1, 1, 1) * rnd:NextNumber(4.5, 6.5) * s, at(x + rnd:NextNumber(-3, 3) * s, (8 + rnd:NextNumber(-1, 2)) * s, z + rnd:NextNumber(-3, 3) * s), PINKS[rnd:NextInteger(1, 3)], Enum.Material.SmoothPlastic, Enum.PartType.Ball, g)
		b.CanCollide = false; top = top or b
	end
	local e = Instance.new("ParticleEmitter"); e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(C(255, 190, 210)); e.Size = NumberSequence.new(0.35); e.Rate = 6; e.Lifetime = NumberRange.new(4, 6)
	e.Speed = NumberRange.new(1, 2); e.Acceleration = V(0.6, -1.2, 0); e.SpreadAngle = Vector2.new(180, 180); e.RotSpeed = NumberRange.new(-90, 90); e.LightEmission = 0.2
	e.Parent = top
end
local function wisteria(x, z)
	local g = Instance.new("Model"); g.Name = "Wisteria"; g.Parent = M
	for _, sx in ipairs({-1, 1}) do P(V(0.8, 9, 0.8), at(x + sx * 4, 4.5, z), C(80, 55, 40), Enum.Material.Wood, nil, g) end
	P(V(10, 0.6, 6), at(x, 9.3, z), C(80, 55, 40), Enum.Material.Wood, nil, g)
	local rnd = Random.new(math.floor(x * 3 + z))
	for i = 1, 22 do
		local L = rnd:NextNumber(2.5, 4.5)
		local h = P(V(0.9, L, 0.9), at(x + rnd:NextNumber(-4.6, 4.6), 9 - L / 2, z + rnd:NextNumber(-2.6, 2.6)), rnd:NextNumber() < 0.5 and C(170, 120, 220) or C(200, 160, 240), Enum.Material.SmoothPlastic, nil, g)
		h.CanCollide = false
	end
end
for _, x in ipairs({-99, -54, -29, 29, 52, 99}) do cherry(x, 29, 1) end
for _, x in ipairs({-77, -7, 7, 76}) do cherry(x, -30, 1.1) end
wisteria(0, 14)
wisteria(-40, 60)
wisteria(-80, 60)

-- paper lanterns strung over the street + stone lanterns
local lanterns = Instance.new("Model"); lanterns.Name = "Lanterns"; lanterns.Parent = M
for x = -100, 100, 12 do
	P(V(0.15, 0.15, 30), at(x, 10, 0), C(50, 40, 35), Enum.Material.SmoothPlastic, nil, lanterns).CanCollide = false
	for _, z in ipairs({-6, 0, 6}) do
		local l = P(V(1.4, 1.8, 1.4), at(x, 8.8, z), C(220, 50, 40), Enum.Material.Neon, Enum.PartType.Cylinder, lanterns)
		l.CFrame = at(x, 8.8, z) * CFrame.Angles(0, 0, math.pi / 2); l.CanCollide = false
		local pl = Instance.new("PointLight"); pl.Color = C(255, 120, 80); pl.Range = 10; pl.Brightness = 1.2; pl.Parent = l
	end
end
for x = -100, 100, 25 do
	for _, s in ipairs({-1, 1}) do
		local z = s * 10.5
		P(V(1.6, 0.6, 1.6), at(x, 0.3, z), C(160, 158, 150), Enum.Material.Concrete, nil, lanterns)
		P(V(0.7, 2.2, 0.7), at(x, 1.7, z), C(160, 158, 150), Enum.Material.Concrete, nil, lanterns)
		local box = P(V(1.3, 1.1, 1.3), at(x, 3.35, z), C(255, 210, 140), Enum.Material.Neon, nil, lanterns)
		local pl = Instance.new("PointLight"); pl.Color = C(255, 200, 130); pl.Range = 9; pl.Brightness = 1; pl.Parent = box
		W(V(2.2, 0.8, 1.1), at(x, 4.3, z - 0.55), C(150, 148, 140), Enum.Material.Concrete, lanterns)
		W(V(2.2, 0.8, 1.1), at(x, 4.3, z + 0.55) * CFrame.Angles(0, math.pi, 0), C(150, 148, 140), Enum.Material.Concrete, lanterns)
	end
end

-- market stalls with awnings and food (night market / buffet)
local AWN = {C(230, 60, 60), C(240, 170, 40), C(60, 150, 220), C(240, 240, 240)}
local stalls = Instance.new("Model"); stalls.Name = "Market"; stalls.Parent = M
for i, x in ipairs({-30, -18, -6, 6, 18, 30}) do
	local z = (i % 2 == 0) and 11.5 or -11.5
	local face = z > 0 and -1 or 1
	P(V(8, 3, 3), at(x, 1.5, z), WOOD, Enum.Material.Wood, nil, stalls)
	for _, sx in ipairs({-1, 1}) do P(V(0.4, 6.5, 0.4), at(x + sx * 3.8, 3.25, z - face * 1.4), WOOD, Enum.Material.Wood, nil, stalls) end
	W(V(9, 1.2, 4.6), at(x, 7.1, z - face * 0.6) * CFrame.Angles(0, face > 0 and 0 or math.pi, 0), AWN[(i - 1) % 4 + 1], Enum.Material.Fabric, stalls)
	for k = -2, 2 do
		local food = P(V(1, 1, 1), at(x + k * 1.5, 3.5, z + face * 0.2), k % 2 == 0 and C(255, 200, 120) or C(200, 90, 60), Enum.Material.SmoothPlastic, Enum.PartType.Ball, stalls)
		food.CanCollide = false
	end
end

-- mountains far behind (north), never in the same plane as anything
local mts = Instance.new("Model"); mts.Name = "Mountains"; mts.Parent = M
for i, m in ipairs({{-140, 170, 70}, {-40, 200, 95}, {60, 180, 80}, {150, 190, 75}}) do
	local cone = P(V(m[3], m[3] * 1.5, m[3]), at(m[1], m[3] * 0.45, m[2]), C(85, 110, 95), Enum.Material.Rock, nil, mts)
	local mesh = Instance.new("SpecialMesh"); mesh.MeshType = Enum.MeshType.FileMesh; mesh.MeshId = "rbxassetid://1033714"; mesh.Scale = V(m[3] / 2, m[3] * 0.9, m[3] / 2); mesh.Parent = cone
	cone.Size = V(1, 1, 1)
end

M.Parent = root
return count
