-- Friends sailing together, and Robux purchases. Nothing is on sale until D.Store has real ids in it.
local Players = game:GetService("Players")
local MPS = game:GetService("MarketplaceService")
local Ctx = require(script.Parent.Ctx)
local D = Ctx.D
local Market = {}
Ctx.Market = Market

local known = {} -- [plr] = { [userId] = is a friend }
Players.PlayerRemoving:Connect(function(plr)
	known[plr] = nil
end)
function Market.friends(p)
	local mine = known[p.plr] or {}
	known[p.plr] = mine
	local n = 0
	for _, q in Ctx.Players do
		if q ~= p and q.ready then
			local id = q.plr.UserId
			if mine[id] == nil then
				local ok, r = pcall(function()
					return p.plr:IsFriendsWithAsync(id)
				end)
				mine[id] = ok and r == true
			end
			n += if mine[id] then 1 else 0
		end
	end
	return n
end

local NOT, DONE = Enum.ProductPurchaseDecision.NotProcessedYet, Enum.ProductPurchaseDecision.PurchaseGranted
MPS.ProcessReceipt = function(info)
	local item
	for _, it in D.Store do
		if it.kind == "product" and it.asset ~= 0 and it.asset == info.ProductId then
			item = it
		end
	end
	local plr = Players:GetPlayerByUserId(info.PlayerId)
	local p = plr and Ctx.Players[plr]
	if not item or not p or not p.loaded or not p.canSave then
		return NOT
	end
	p.receipts = p.receipts or {}
	local key = tostring(info.PurchaseId)
	if not p.receipts[key] then
		p.receipts[key] = true
		p.profile.marks += item.marks or 0
	end
	-- only answer "granted" once it is safely written down
	while p.saving do
		task.wait(0.1)
	end
	p.saved = false
	Ctx.Run.save(p)
	return if p.saved then DONE else NOT
end
return Market
