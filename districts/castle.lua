-- Castle Kingdom district, centre (-1500, 0, 0): cobblestone streets, timber houses, a castle with a courtyard,
-- a giant outer wall to the north, and a harbour with a pirate ship to the south. No coplanar overlapping faces.
local OX, OZ = -1500, 0
local C = Color3.fromRGB
local V = Vector3.new
local root = workspace:FindFirstChild("Districts") or Instance.new("Folder")
root.Name = "Districts"; root.Parent = workspace
local old = root:FindFirstChild("Castle"); if old then old:Destroy() end
local M = Instance.new("Model"); M.Name = "Castle"
local count = 0
local function P(size, cf, col, mat, shape, parent)
	local p = Instance.new("Part")
	p.Anchored = true; p.Size = size; p.CFrame = cf; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent or M; count += 1
	return p
end
local function W(size, cf, col, mat, parent)
	local p = Instance.new("WedgePart"); p.Anchored = true; p.Size = size; p.CFrame = cf; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
	p.Parent = parent or M; count += 1
	return p
end
local function at(x, y, z) return CFrame.new(OX + x, y, OZ + z) end
local STONE, DSTONE, COB = C(150, 145, 135), C(105, 100, 95), C(125, 118, 110)

-- ground, main street (x axis) and cross street toward the castle (z axis)
P(V(420, 2, 236), at(0, -1, 63), C(95, 135, 70), Enum.Material.Grass) -- ends at the quay (z -55)
P(V(420, 6, 130), at(0, -6, -120), C(194, 178, 128), Enum.Material.Sand) -- sea bed, top y -3
P(V(240, 0.4, 16), at(0, 0.2, 0), COB, Enum.Material.Cobblestone)
P(V(16, 0.4, 70), at(0, 0.21, 43), COB, Enum.Material.Cobblestone)
P(V(60, 0.4, 44), at(0, 0.22, 100), COB, Enum.Material.Cobblestone) -- courtyard

-- timber-framed houses along the main street
local ROOFS = {C(150, 60, 45), C(120, 70, 50), C(80, 95, 130), C(160, 90, 50)}
local WALLS = {C(235, 225, 200), C(225, 210, 180), C(240, 235, 220)}
local BEAM = C(80, 50, 35)
local function house(x, z, w, d, rot, floors, i)
	local f = Instance.new("Model"); f.Name = "House"; f.Parent = M
	local base = at(x, 0, z) * CFrame.Angles(0, math.rad(rot), 0)
	local h = floors * 5.5
	P(V(w + 0.8, 1.2, d + 0.8), base * CFrame.new(0, 0.6, 0), STONE, Enum.Material.Cobblestone, nil, f)
	P(V(w, h, d), base * CFrame.new(0, 1.2 + h / 2, 0), WALLS[i % 3 + 1], Enum.Material.Plaster, nil, f)
	for _, sx in ipairs({-1, -0.33, 0.33, 1}) do
		P(V(0.5, h + 0.02, 0.4), base * CFrame.new(sx * w / 2, 1.2 + h / 2, -d / 2 - 0.15), BEAM, Enum.Material.Wood, nil, f)
	end
	for fl = 1, floors do
		P(V(w + 0.2, 0.5, 0.4), base * CFrame.new(0, 1.2 + fl * 5.5 - 0.25, -d / 2 - 0.16), BEAM, Enum.Material.Wood, nil, f)
		for _, sx in ipairs({-0.33, 0.33}) do
			P(V(1.6, 2, 0.2), base * CFrame.new(sx * w * 0.9, 1.2 + (fl - 1) * 5.5 + 3.3, -d / 2 - 0.12), C(255, 210, 130), Enum.Material.Neon, nil, f).Transparency = 0.2
		end
	end
	P(V(2.4, 4, 0.25), base * CFrame.new(0, 1.2 + 2, -d / 2 - 0.14), C(90, 55, 35), Enum.Material.Wood, nil, f) -- door
	local rc = ROOFS[i % 4 + 1]
	for _, s in ipairs({-1, 1}) do
		W(V(w + 1.6, 5, d / 2 + 1), base * CFrame.new(0, 1.2 + h + 2.5, s * (d / 4 + 0.5)) * CFrame.Angles(0, s > 0 and math.pi or 0, 0), rc, Enum.Material.Slate, f)
	end
	P(V(1.6, 4, 1.6), base * CFrame.new(w * 0.25, 1.2 + h + 3.5, d * 0.15), DSTONE, Enum.Material.Brick, nil, f) -- chimney
end
local i = 0
for x = -105, 105, 15 do
	i += 1
	if math.abs(x) > 12 then
		house(x, 15, 11, 10, 0, 1 + (i % 3 == 0 and 2 or 1), i)
		house(x + 3, -15, 11, 10, 180, 1 + (i % 2), i + 1)
	end
end

-- iron street lamps
local lamps = Instance.new("Model"); lamps.Name = "Lamps"; lamps.Parent = M
for x = -100, 100, 20 do
	for _, s in ipairs({-1, 1}) do
		local z = s * 9.2
		P(V(0.5, 9, 0.5), at(x, 4.5, z), C(35, 35, 38), Enum.Material.Metal, nil, lamps)
		local box = P(V(1.3, 1.6, 1.3), at(x, 9.6, z), C(255, 190, 110), Enum.Material.Neon, nil, lamps)
		P(V(1.8, 0.4, 1.8), at(x, 10.6, z), C(35, 35, 38), Enum.Material.Metal, nil, lamps)
		local pl = Instance.new("PointLight"); pl.Color = C(255, 190, 120); pl.Range = 16; pl.Brightness = 1.4; pl.Parent = box
	end
end

-- the castle: keep, four round towers with cone roofs, battlements, gate onto the courtyard
local castle = Instance.new("Model"); castle.Name = "Keep"; castle.Parent = M
local KZ = 140
P(V(70, 30, 34), at(0, 15, KZ), STONE, Enum.Material.Slate, nil, castle)
P(V(40, 18, 24), at(0, 39, KZ), STONE, Enum.Material.Slate, nil, castle)
for bx = -33, 33, 4 do P(V(2, 2.5, 2), at(bx, 31.25, KZ - 16), STONE, Enum.Material.Slate, nil, castle) end
for bx = -18, 18, 4 do P(V(2, 2.5, 2), at(bx, 49.25, KZ - 11), STONE, Enum.Material.Slate, nil, castle) end
P(V(12, 16, 1), at(0, 8, KZ - 17.2), C(70, 45, 30), Enum.Material.Wood, nil, castle) -- big gate
P(V(14, 1.2, 1.4), at(0, 16.6, KZ - 17.4), DSTONE, Enum.Material.Slate, nil, castle)
for _, wx in ipairs({-20, 20}) do for _, wy in ipairs({14, 23}) do
	P(V(3, 5, 0.3), at(wx, wy, KZ - 17.15), C(255, 200, 120), Enum.Material.Neon, nil, castle).Transparency = 0.15
end end
for _, t in ipairs({{-38, KZ - 17}, {38, KZ - 17}, {-38, KZ + 17}, {38, KZ + 17}, {0, KZ + 8}}) do
	local h = t[1] == 0 and 62 or 44
	local tw = P(V(h, 14, 14), at(t[1], h / 2, t[2]) * CFrame.Angles(0, 0, math.pi / 2), STONE, Enum.Material.Slate, Enum.PartType.Cylinder, castle)
	local cone = P(V(1, 1, 1), at(t[1], h + 7, t[2]), C(60, 80, 150), Enum.Material.Slate, nil, castle)
	local mesh = Instance.new("SpecialMesh"); mesh.MeshType = Enum.MeshType.FileMesh; mesh.MeshId = "rbxassetid://1033714"; mesh.Scale = V(9, 16, 9); mesh.Parent = cone
	P(V(0.3, 7, 0.3), at(t[1], h + 18, t[2]), C(40, 40, 40), Enum.Material.Metal, nil, castle)
	P(V(0.1, 2.4, 4), at(t[1], h + 20, t[2] + 2.1), C(200, 30, 40), Enum.Material.Fabric, nil, castle)
end

-- giant outer wall on the far west side, with towers and a gate arch (Attack-on-Titan scale)
local wall = Instance.new("Model"); wall.Name = "GreatWall"; wall.Parent = M
local WX = -150
P(V(14, 60, 320), at(WX, 30, 0), C(170, 160, 145), Enum.Material.Slate, nil, wall)
for z = -150, 150, 6 do P(V(3, 4, 3), at(WX + 5.5, 62, z), C(170, 160, 145), Enum.Material.Slate, nil, wall) end
for _, z in ipairs({-120, -60, 60, 120}) do P(V(20, 70, 20), at(WX, 35, z), C(155, 145, 132), Enum.Material.Slate, nil, wall) end
P(V(1, 22, 16), at(WX + 7.2, 11, 0), C(60, 45, 35), Enum.Material.Wood, nil, wall)

-- harbour to the south: stone quay, wooden pier, water and a pirate ship
local harbour = Instance.new("Model"); harbour.Name = "Harbour"; harbour.Parent = M
local HZ = -60
P(V(240, 3, 10), at(0, -0.5, HZ), STONE, Enum.Material.Cobblestone, nil, harbour) -- quay top y 1
local water = P(V(420, 0.6, 120), at(0, -1.3, HZ - 65), C(40, 110, 170), Enum.Material.Glass, nil, harbour)
water.Transparency = 0.25; water.Reflectance = 0.2; water.CanCollide = false
P(V(8, 0.6, 30), at(40, 0.7, HZ - 20), C(120, 80, 50), Enum.Material.WoodPlanks, nil, harbour)
for z = -32, -8, 6 do for _, sx in ipairs({-3.5, 3.5}) do P(V(0.8, 5, 0.8), at(40 + sx, -1.8, HZ + z), C(90, 60, 40), Enum.Material.Wood, nil, harbour) end end
local ship = Instance.new("Model"); ship.Name = "Ship"; ship.Parent = harbour
local SX, SZ = 0, HZ - 35
local HULL = C(85, 55, 35)
P(V(40, 7, 12), at(SX, 1.5, SZ), HULL, Enum.Material.WoodPlanks, nil, ship)
W(V(12, 7, 9), at(SX + 24.5, 1.5, SZ) * CFrame.Angles(0, -math.pi / 2, 0), HULL, Enum.Material.WoodPlanks, ship)
P(V(10, 4, 12.2), at(SX - 15, 6.5, SZ), HULL, Enum.Material.WoodPlanks, nil, ship) -- stern cabin
P(V(40.4, 0.8, 12.4), at(SX, 5.4, SZ), C(60, 35, 20), Enum.Material.Wood, nil, ship) -- rail
for k, mx in ipairs({-4, 10}) do
	P(V(1, 28, 1), at(SX + mx, 19, SZ), C(70, 45, 30), Enum.Material.Wood, nil, ship)
	P(V(0.3, 10, 14), at(SX + mx + 0.8, 18 + k, SZ), C(235, 230, 215), Enum.Material.Fabric, nil, ship)
	P(V(0.3, 7, 11), at(SX + mx + 0.8, 27 + k, SZ), C(235, 230, 215), Enum.Material.Fabric, nil, ship)
end
P(V(0.2, 3, 5), at(SX + 10, 34.5, SZ + 2.6), C(20, 20, 22), Enum.Material.Fabric, nil, ship)

-- a few trees and barrels for life
for _, t in ipairs({{-120, 30}, {-90, 34}, {90, 32}, {120, 28}, {60, 40}, {-60, 40}}) do
	P(V(1.4, 8, 1.4), at(t[1], 4, t[2]), C(90, 60, 40), Enum.Material.Wood)
	local b = P(V(9, 8, 9), at(t[1], 10, t[2]), C(70, 130, 60), Enum.Material.Grass, Enum.PartType.Ball); b.CanCollide = false
end
for k = 0, 5 do
	P(V(2.4, 3, 2.4), at(-30 + k * 2.6, 1.5 + 1, HZ + 3) * CFrame.Angles(0, 0, math.pi / 2), C(130, 85, 50), Enum.Material.Wood, Enum.PartType.Cylinder)
end

M.Parent = root
return count
