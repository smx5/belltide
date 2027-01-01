-- Test-only: a mid-skill player that uses the real input actions. Not shipped.
return function(skill)
	local Players,RS,Run=game:GetService("Players"),game:GetService("ReplicatedStorage"),game:GetService("RunService")
	local me=Players.LocalPlayer
	local ctx=me.PlayerGui:WaitForChild("BelltideControls"):WaitForChild("BelltideInput")
	me:SetAttribute("Bot",true)
	local function tap(n) local a=ctx[n] a:Fire(true) task.delay(0.05,function() a:Fire(false) end) end
	local dodgeAt,move,avoid=0,Vector3.zero,nil
	local log={hurt=0,rolls=0}
	local function root() return me.Character and me.Character:FindFirstChild("HumanoidRootPart") end
	local conn=RS.Net.Fx.OnClientEvent:Connect(function(k,a,b,c,d,e)
		local r=root() if not r then return end
		local err=(math.random()+math.random()-1)*0.2
		if k=="tell" and a and a:FindFirstChild("HumanoidRootPart") and (a.HumanoidRootPart.Position-r.Position).Magnitude<30*a:GetScale() then
			if math.random()<skill then dodgeAt=os.clock()+b-0.16+err end
		elseif k=="tele" and (Vector3.new(b.X,0,b.Z)-Vector3.new(r.Position.X,0,r.Position.Z)).Magnitude<c+2 then
			if math.random()<skill then avoid={b,c,os.clock()+d} dodgeAt=os.clock()+d-0.2+err end
		elseif k=="flood" then local best,bd for _,s in c do local q=(s-r.Position).Magnitude if not bd or q<bd then best,bd=s,q end end avoid={best,0,os.clock()+e,true}
		elseif k=="ring" then local dist=(a-r.Position).Magnitude local t=dist/(b/c) if math.random()<skill then task.delay(math.max(0,t-0.22+err),function() local h=me.Character and me.Character:FindFirstChild("Humanoid") if h then h.Jump=true end end) end
		elseif k=="relics" then task.delay(1,function() tap("Relic"..math.random(3)) end)
		elseif k=="struck" then log.hurt+=1 end
	end)
	Run:BindToRenderStep("BotMove",Enum.RenderPriority.Character.Value+5,function() if me:GetAttribute("Bot") then me:Move(move,false) end end)
	local locked,rollN
	while me:GetAttribute("Bot") do
		task.wait(1/30)
		local r=root()
		if not r or not me:GetAttribute("Alive") or (me:GetAttribute("Downed") or 0)>0 then move=Vector3.zero continue end
		local best,bd=nil,130
		for _,f in workspace.Live:GetChildren() do
			local q=f:GetAttribute("Foe") and (f:GetAttribute("HP") or 0)>0 and f:FindFirstChild("HumanoidRootPart")
			if q then local d=(q.Position-r.Position).Magnitude if f:GetAttribute("Boss") then d=1 end if d<bd then best,bd=f,d end end
		end
		if not best then
			local go=me:GetAttribute("BotGoal") move=if go and (go-r.Position).Magnitude>8 then ((go-r.Position)*Vector3.new(1,0,1)).Unit else Vector3.zero locked=nil continue end
		local q=best.HumanoidRootPart local to=(q.Position-r.Position)*Vector3.new(1,0,1) local d=to.Magnitude local u=to.Unit
		if best:GetAttribute("Boss") and locked~=best and os.clock()>(me:GetAttribute("LockT") or 0) then locked=best end
		local w=require(RS.Shared.Data).Weapons[me:GetAttribute("Weapon")]
		local reach=if w.kind=="melee" then w.range*0.72+q.Size.X*0.8 else 40
		local t=os.clock()
		local strafe=Vector3.new(-u.Z,0,u.X)
		move=if d>reach then u elseif w.kind~="melee" and d<24 then -u else strafe*0.3
		if avoid and t<avoid[3] then local o=(r.Position-avoid[1])*Vector3.new(1,0,1) if avoid[4] then move=if o.Magnitude>4 then -o.Unit else Vector3.zero elseif o.Magnitude<avoid[2]+2 then move=if o.Magnitude>0.5 then o.Unit else strafe end else avoid=nil end
		if dodgeAt>0 and t>=dodgeAt then dodgeAt=0 log.rolls+=1 if not avoid then move=strafe end tap("Roll")
		elseif avoid and avoid[4] then
		elseif me:GetAttribute("HP")<me:GetAttribute("MaxHP")*0.45 and me:GetAttribute("Flasks")>0 and t>(log.fl or 0) and (dodgeAt==0) then log.fl=t+1.6 tap("Flask")
		elseif dodgeAt>0 and dodgeAt-t<0.45 then
		elseif d<reach+3 and me:GetAttribute("Stamina")>28 and t>(log.at or 0) then
			log.at=t+0.16
			if (me:GetAttribute("Ult") or 0)>=1 then tap("Ult")
			elseif workspace:GetServerTimeNow()>=(me:GetAttribute("SkillAt") or 0) and math.random()<0.3 then tap("Skill")
			elseif math.random()<0.12 then tap("Heavy") else tap("Light") end
		end
		me:SetAttribute("BotHurt",log.hurt) me:SetAttribute("BotRolls",log.rolls)
	end
	conn:Disconnect() Run:UnbindFromRenderStep("BotMove")
end
