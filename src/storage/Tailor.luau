-- Everyone in the game who is shaped like a person wears the stock blocky body: a drawn shirt and pants, a drawn face,
-- and a few accessories (hat, hair, cape, pack, shoulder piece). Only true monsters are allowed a body of their own.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local V3, CF = Vector3.new, CFrame.new
local TURN = CFrame.Angles(0, math.pi, 0)
local PLAIN = Enum.Material.SmoothPlastic
local T = {}
local function hex(h)
	return Color3.fromHex(h)
end
-- shirt, pants, face, skin of the head and of the body, colours of the accessories, how much bulk
local WHO = {
	Leviathan={S=99698097503382,P=87645753921174,F="Tide",sk={"4a96a8","4a96a8"},bulk={arm=1.18,torso=V3(1.16,1.04,1.16)},a="24486a",bone="e8dec2",coral="ec6862",kelp="1f6a70"},
	ThornRegent={S=79561722492534,P=120480255294497,F="Rose",sk={"f6ece2","f6ece2"},a="78122c",b="c42646",brass="d6a656",glow="ff466e",ink="1e1018",skin="f4e8de",thorn="4a2a2e"},
	VesperKnight={S=81879731654891,P=121115079054689,sk={"282440","282440"},bulk={arm=1.08,torso=V3(1.08,1,1.08)},a="4a4886",b="6e6ca6",cloth="4a2680",glow="c4a0ff",silver="d6dcec"},
	PalePrior={S=115354898730094,P=122764648017627,sk={"c6bcaa","d2c8b8"},a="eee8da",b="c6bcaa",glow="ffd66e",gold="deac48",red="96202c",wax="faf0d4"},
	Bellringer={S=107859252398614,P=77668931497355,sk={"282830","7e828a"},bulk={arm=1.3,torso=V3(1.24,1.04,1.24),leg=1.06},a="b0803e",b="60462e",cloth="5c2828",glow="ffb046",ink="1c1c22",patina="548e7c"},
	Sealkeeper={S=123731193695651,P=97199573902492,sk={"2c363c","2c363c"},bulk={arm=1.16,torso=V3(1.18,1.04,1.18),leg=1.05},a="4a6c6c",b="74968e",brass="cea254",cloth="b0642e",glow="ffba50",stone="a8a294"},
	Husk={S=86082053166306,P=78328605704142,F="Husk",sk={"96bea6","96bea6"},a="704e3e",ink="22282c",shell="ded4be",weed="507e4e"},
	Archer={S=139772650479651,P=92930988080638,F="Ember",sk={"282632","a0785c"},a="2e3448",brass="9a7c4c",feather="e2dcc8",leather="6c4a32",scarf="c4542e",glow="ffaa3c"},
	Harpooner={S=94984709727569,P=140577485278490,F="Ember",sk={"24242e","788282"},a="7a6a40",b="5c4e30",beard="b4b0a8",rope="ceba8e"},
	Knight={S=111140352252741,P=119429618845900,F="Visor",sk={"66728c","282a36"},a="5e687e",b="464e62",brass="a08048",cloth="265c70",ink="1c1e28",plume="c83e36",trim="d8ccb0"},
	Brute={S=134314872205643,P=92350456432077,F="Ember",sk={"28262e","8c9e94"},bulk={arm=1.34,torso=V3(1.3,1.06,1.34),leg=1.12},ink="262428",iron="585e6e",rope="c8ac78",wood="845434",woodd="5c3a28"},
	Cantor={S=70638986945142,P=112898203401048,F="Choir",sk={"1a1622","78828c"},a="463a58",book="5e2630",glow="b4ffec",page="eee2c4",wax="f4eace"},
	Keeper={S=112705450221862,P=78003356214073,F="Kind",sk={"eec6aa","eec6aa"},b="ece2cc",brass="cea458",glow="ffd682",hair="965c36",red="b0463c",skin="ecc4a8"},
	Peddler={S=84225261601223,P=115955931526286,F="Smile",sk={"d8a480","d8a480"},b="d8aa5c",beard="78482c",brass="d6a854",cloth="3c706a",dark="221c22",feather="ece2c8",glow="ffc86e",iron="6e7482",pack="7c5436",roll="c46054"},
	Smith={S=94503050602970,P=103557528426107,F="Stern",sk={"ce9470","ce9470"},bulk={arm=1.18,torso=V3(1.1,1,1.12)},b="523426",beard="c45428",brass="d6a654",dark="221c20",iron="6e7484"},
	Archivist={S=130914433168828,P=114375253637141,F="Wise",sk={"eac8aa","eac8aa"},a="4a3a74",b="705aa0",gold="daae5c",green="3a745c",hair="dedce2",page="eee4c8",red="a4383a"},
	Drill={S=93784658281373,P=98921687427630,F="Stern",sk={"d49e7c","d49e7c"},bulk={arm=1.06,torso=V3(1.05,1,1.05)},a="7a8292",brass="d4a656",cloth="aa342e",leather="6e4a32",tash="e2dcd2"},
}
local FACE = { Choir=82133784188541, Ember=117534659358422, Husk=97136548037993, Visor=81112667541842, Sleep=137911915398349, Kind=92731510128261, Rose=108550215280570, Smile=90066394730689, Stern=128751499267749, Tide=85666465593872, Wise=131912784512806 }
-- small choices about what suits a stock head: these pieces were drawn for a mask or are now painted instead
local DROP = { ThornRegent = { Head__skin = true, Head__ink = true, Head__b = true }, Smith = { Head__dark = false }, Archivist = {}, Husk = { Head__ink = true }, Knight = { Head__ink = true, Head__a = true }, Keeper = { Head__skin = true, Head__red = true } }
local HANG = { Shield = true }

local function group(n)
	return if n:find("Arm") or n:find("Hand") then "arm" elseif n:find("Leg") or n:find("Foot") then "leg" elseif n:find("Torso") then "torso" else nil
end
function T.weld(p, to, cf)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
	local w = Instance.new("Weld")
	p.CFrame = to.CFrame * cf
	w.Part0, w.Part1, w.C0 = to, p, cf
	w.Parent = p
	p.Parent = to.Parent
end
function T.make(id)
	local d = WHO[id]
	local m = game.Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	m.Name = id
	for _, x in m:GetDescendants() do
		if x:IsA("LuaSourceContainer") or x:IsA("BodyColors") or x:IsA("Clothing") or x:IsA("Accessory") or x:IsA("Decal") then
			x:Destroy()
		end
	end
	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.AutomaticScalingEnabled = false
	local K = {}
	for _, x in m:GetChildren() do
		if x:IsA("MeshPart") then
			x.Material, x.TextureID = PLAIN, ""
			x.Color = hex(d.sk[if x.Name == "Head" then 1 else 2])
			local b = d.bulk and d.bulk[group(x.Name)]
			if b then -- a bigger build is the same body, scaled limb by limb
				b = if typeof(b) == "Vector3" then b else V3(b, 1, b)
				K[x.Name] = b
				x.Size *= b
				for _, a in x:GetChildren() do
					if a:IsA("Attachment") then
						a.CFrame = a.CFrame.Rotation + a.Position * b
					end
				end
			end
		end
	end
	local s, p = Instance.new("Shirt"), Instance.new("Pants")
	s.ShirtTemplate, p.PantsTemplate = "rbxassetid://" .. d.S, "rbxassetid://" .. d.P
	s.Parent, p.Parent = m, m
	-- the classic head: a face drawn as a decal sits on it the way it always has
	local was = m.Head
	local head = Instance.new("Part")
	head.Name, head.Size, head.CFrame, head.Color, head.Material = "Head", was.Size, was.CFrame, was.Color, PLAIN
	head.TopSurface, head.BottomSurface, head.CanCollide, head.Massless = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth, was.CanCollide, was.Massless
	local shape = Instance.new("SpecialMesh")
	shape.MeshType, shape.Scale = Enum.MeshType.Head, V3(1.06, 1.02, 1.06)
	shape.Parent = head
	for _, x in was:GetChildren() do
		if x:IsA("Attachment") or x:IsA("JointInstance") or x:IsA("Constraint") then
			x.Parent = head
			if x:IsA("JointInstance") then
				if x.Part1 == was then x.Part1 = head end
				if x.Part0 == was then x.Part0 = head end
			end
		end
	end
	was:Destroy()
	head.Parent = m
	if d.F then
		local f = Instance.new("Decal")
		f.Name, f.Face, f.Texture = "face", Enum.NormalId.Front, "rbxassetid://" .. FACE[d.F]
		f.Parent = m.Head
	end
	local set = SS.Gear[id]
	local lo, hi, cape = V3(1, 1, 1) * 99, V3(1, 1, 1) * -99, false
	for _, t in set:GetChildren() do
		if t:GetAttribute("Limb") == "Cape" then
			cape = true
			lo, hi = lo:Min(t:GetAttribute("Off") - t.Size / 2), hi:Max(t:GetAttribute("Off") + t.Size / 2)
		end
	end
	local board, mid = nil, (lo + hi) / 2
	local tk = K.UpperTorso or V3(1, 1, 1)
	if cape then -- an unseen board carries the cape, so all of it swings from the shoulders as one
		board = Instance.new("Part")
		board.Name, board.Size, board.Transparency, board.CastShadow = "Cape", (hi - lo) * V3(tk.X, 1, 1), 1, false
		T.weld(board, m.UpperTorso, CF(mid * V3(tk.X, 1, 1) + V3(0, 0, 0.5 * (tk.Z - 1))))
	end
	for _, t in set:GetChildren() do
		if not (DROP[id] and DROP[id][t.Name]) then
			local limb, mat = t:GetAttribute("Limb"), t:GetAttribute("Mat")
			local k = if limb == "Cape" then V3(tk.X, 1, 1) else K[limb] or V3(1, 1, 1)
			local q = t:Clone()
			q.Name, q.Size = "Trim", t.Size * k
			q.Color = hex(d[mat] or "808080")
			q.Material = if mat == "glow" then Enum.Material.Neon else PLAIN
			local at = (t:GetAttribute("Off") - (if limb == "Cape" then mid else V3())) * k
			T.weld(q, if limb == "Cape" then board else m[limb], CF(at) * TURN)
		end
	end
	m.PrimaryPart = m.HumanoidRootPart
	return m
end
-- a wash of colour over cloth and trim, leaving skin and light alone
function T.tint(m, c, k)
	for _, b in m:GetDescendants() do
		if b:IsA("Shirt") or b:IsA("Pants") then
			b.Color3 = Color3.new(1, 1, 1):Lerp(c, k)
		elseif b:IsA("BasePart") and b.Name == "Trim" and b.Material ~= Enum.Material.Neon then
			b.Color = b.Color:Lerp(c, k)
		end
	end
end
T.FOES = { "Leviathan", "ThornRegent", "VesperKnight", "PalePrior", "Bellringer", "Sealkeeper", "Husk", "Archer", "Harpooner", "Knight", "Brute", "Cantor" }
T.FOLK = { "Keeper", "Peddler", "Smith", "Archivist", "Drill" }
function T.all()
	for f, l in { Rigs = T.FOES, Folk = T.FOLK } do
		for _, id in l do
			local was = RS.Assets[f]:FindFirstChild(id)
			local m = T.make(id)
			if was then
				for k, v in was:GetAttributes() do
					m:SetAttribute(k, v)
				end
				was:Destroy()
			end
			m.Parent = RS.Assets[f]
		end
	end
end

-- weapons and the coffer, from the same workshop
local ARM = {
	Sword={tip=4.95,brass="cea458",dark="1e2230",edge="eef4fa",glow="50f0dc",steel="b0bed2",wrap="223a54"},
	Scimitar={tip=4.6,brass="deac5c",dark="241820",edge="f6d6ce",glow="ff5460",steel="7a2a40",wrap="8c2434"},
	Greatsword={tip=6.7,edge="d6dcf0",glow="bc78ff",iron="36384c",silver="bcc0d4",steel="626886",wrap="48325c"},
	Maul={tip=4.7,brass="d6a452",dark="2c242a",glow="ff9640",stone="585c70",stonel="808294",wood="603e2e"},
	Spear={tip=6,brass="d0a458",edge="e4fcfa",glow="6efaf0",pole="283e52",steel="5cbec4",wrap="1e2a3a"},
	Staff={tip=5.3,bone="ece4ce",brass="dab062",dark="1c2232",glow="78ffee",pole="1e4854"},
	Bow={tip=2.9,brass="dab060",feather="e8e2ce",glow="aaff5a",leather="5c3c2c",string="faf8ec",wood="3a6842",woodd="223e30"},
	Cleaver={tip=3,dark="302826",edge="cec4b6",rust="865c4a",wrap="6c604a"},
	Key={tip=5.9,brass="cea254",edge="e2ece8",glow="ffba50",iron="3e4a52",steel="96a4aa",wrap="784228"},
	Harpoon={tip=5.6,edge="b0b8ba",iron="5c626a",rope="a69470",wood="684e3a"},
	Crook={tip=4.9,bell="8e703e",cloth="60487a",dark="262028",wood="584846"},
	BellMaul={tip=5.8,a="b0803e",b="6c4e30",dark="2e303c",glow="70280c",patina="5a9682",rope="ceb07a"},
	Coffer={brass="d6a654",glow="ffce6e",iron="464a5c",red="78222e",wood="7a4e34",woodd="543428"},
}
local function piece(t, c)
	local q = t:Clone()
	local mat = t:GetAttribute("Mat")
	q.Color, q.Material = hex(c[mat]), if mat == "glow" then Enum.Material.Neon else PLAIN
	q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = true, false, false, false, true
	return q
end
-- the same arms as the heroes carry, salt-eaten and dull: no light left in them
local DULL = { OldSword = { "Sword", brass="7a6440",dark="1e2028",edge="a2a8ac",glow="3a4650",steel="6c747e",wrap="3a322e" }, OldBow = { "Bow", brass="7a6440",feather="8e8878",glow="5a4a34",leather="4a3a30",string="b8b4a4",wood="54483a",woodd="3a322c" }, OldMaul = { "Maul", brass="7e6440",dark="28242a",glow="ff9640",stone="50525e",stonel="6e7078",wood="4e3a30" } }
function T.weapon(id)
	local d = DULL[id]
	local c = d or ARM[id]
	local base = if d then d[1] else id
	local tip = ARM[base].tip
	local h = Instance.new("Part")
	h.Name, h.Size, h.CFrame, h.Transparency = id, V3(0.3, 0.9, 0.3), CF(), 1
	h.Anchored, h.CanCollide, h.CanQuery, h.CanTouch, h.CastShadow = true, false, false, false, false
	h:SetAttribute("Tip", tip)
	for _, t in SS.Arms[base]:GetChildren() do
		local q = piece(t, c)
		if d and q.Material == Enum.Material.Neon and id ~= "OldMaul" then
			q.Material = PLAIN
		end
		q.Name = t:GetAttribute("Mat")
		q.CFrame = CF(t:GetAttribute("Off")) * TURN
		q.Parent = h
	end
	return h
end
function T.coffer()
	local c, m, lid = ARM.Coffer, Instance.new("Model"), Instance.new("Model")
	m.Name, lid.Name = "Coffer", "Lid"
	for _, t in SS.Arms.Coffer:GetChildren() do
		local q, off = piece(t, c), t:GetAttribute("Off")
		q.Name = t:GetAttribute("Mat")
		local inLid = t:GetAttribute("Limb") == "Lid"
		q.CFrame = CF(-off.X, off.Y + (if inLid then 2.32 else 0), -off.Z - (if inLid then 1.63 else 0))
		q.Parent = if inLid then lid else m
	end
	lid.Parent = m
	m.WorldPivot = CF()
	return m
end
return T
