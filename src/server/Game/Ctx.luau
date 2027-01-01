-- Shared server context: remotes, live tables, small helpers. Services attach themselves here.
local RS = game:GetService("ReplicatedStorage")
local Ctx = {}

Ctx.D = require(RS.Shared.Data)
Ctx.Rig = require(RS.Shared.Rig)
Ctx.Clips = require(RS.Shared.Clips)
Ctx.Net = RS:WaitForChild("Net")
Ctx.Players = {} -- [Player] = state
Ctx.Foes = {} -- [Model] = enemy
Ctx.now = os.clock
function Ctx.did(_, _) end -- (player, what): the training listens here
function Ctx.tale(_, _, _) end -- (player, what, how many): the characters' stories listen here

local live = Instance.new("Folder")
live.Name = "Live"
live.Parent = workspace
Ctx.Live = live

function Ctx.fx(...)
	Ctx.Net.Fx:FireAllClients(...)
end
function Ctx.fxTo(plr, ...)
	Ctx.Net.Fx:FireClient(plr, ...)
end
function Ctx.flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Exclude
Ctx.solid = groundParams -- everything but players and foes, as of the last ground call
function Ctx.ground(pos)
	local ex = { live }
	for p in Ctx.Players do
		if p.Character then
			table.insert(ex, p.Character)
		end
	end
	groundParams.FilterDescendantsInstances = ex
	local hit = workspace:Raycast(pos + Vector3.new(0, 60, 0), Vector3.new(0, -260, 0), groundParams)
	if hit and hit.Instance ~= workspace.Terrain and hit.Position.Y > pos.Y + 8 then -- that was a roof: look again from under it
		hit = workspace:Raycast(pos + Vector3.new(0, 5, 0), Vector3.new(0, -70, 0), groundParams) or hit
	end
	return if hit then hit.Position else Vector3.new(pos.X, 0, pos.Z)
end

-- the first floor found just under a height: works indoors, on ramparts and stairs
function Ctx.floor(pos, up)
	Ctx.ground(pos) -- refreshes the exclusion list
	local hit = workspace:Raycast(pos + Vector3.new(0, up or 7, 0), Vector3.new(0, -70, 0), groundParams)
	return if hit then hit.Position else Ctx.terrain(pos.X, pos.Z)
end
function Ctx.count() end -- bounties listen here
-- may this player call up that foe outside a run? Great ones and unfinished ones are for testers
function Ctx.mayWake(p, id)
	if p.plr:GetAttribute("Dev") or not Ctx.D.Enemies[id].boss and not Ctx.D.Off[id] then
		return true
	end
	Ctx.fxTo(p.plr, "note", if Ctx.D.Off[id] then "This one is not ready yet" else "The great ones only wake here for testers")
	return false
end

-- bare terrain height, ignoring roofs and props
local terr = RaycastParams.new()
terr.FilterType = Enum.RaycastFilterType.Include
terr.FilterDescendantsInstances = { workspace.Terrain }
function Ctx.terrain(x, z)
	local hit = workspace:Raycast(Vector3.new(x, 520, z), Vector3.new(0, -660, 0), terr)
	return if hit then hit.Position else Vector3.new(x, -20, z)
end

-- where somebody can really stand there: the Keep has a floor of its own well above the land, and whoever was put on the
-- bare land under it woke inside the stone and fell out of the world
local room = OverlapParams.new()
room.FilterType = Enum.RaycastFilterType.Include
function Ctx.stand(x, z)
	local land = Ctx.terrain(x, z)
	room.FilterDescendantsInstances = { workspace:FindFirstChild("World") }
	local body = Instance.new("Part") -- its real shape against theirs: an arch is not a block
	body.Size, body.Anchored, body.CanCollide, body.CanQuery, body.CanTouch, body.Transparency = Vector3.new(3, 6, 3), true, false, false, false, 1
	body.Parent = workspace
	for up = 0, 60, 2 do
		local free = true
		body.CFrame = CFrame.new(x, land.Y + up + 4, z)
		for _, p in workspace:GetPartsInPart(body, room) do
			if p.CanCollide then
				free = false
				break
			end
		end
		if free then
			body:Destroy()
			if up == 0 then
				return land
			end
			local hit = workspace:Raycast(Vector3.new(x, land.Y + up + 4, z), Vector3.new(0, -8, 0), groundParams)
			return if hit then hit.Position else Vector3.new(x, land.Y + up + 1, z)
		end
	end
	body:Destroy()
	return land
end

local Equip = require(RS.Shared.Equip)
Ctx.dye, Ctx.equip, Ctx.hold = Equip.dye, Equip.equip, Equip.hold

-- every weapon the place has no model of its own for is put together once, here, and shared with everyone
for _, id in Ctx.D.Arms do
	if not RS.Assets.Weapons:FindFirstChild(id) then
		local m = Ctx.D.forge(RS.Assets.Weapons, id)
		if m then
			m.Parent = RS.Assets.Weapons
		end
	end
end

return Ctx
