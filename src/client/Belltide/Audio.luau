-- Music crossfades and pooled one-shots. All ids are licensed APM / Pro Sound Effects / Distrokid catalogue entries.
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local A = {}

local SFX = { -- ids, volume, base pitch
	swing = { { 9120718279, 9126283592, 9126284289 }, 0.45, 1.25 },
	swingBig = { { 9120718279 }, 0.7, 0.72 },
	hit = { { 9114486900, 9114486901, 9114487171 }, 0.7, 1 },
	hitBig = { { 9114486900, 9114487171 }, 0.95, 0.75 },
	metal = { { 9119747138, 9119747120, 9119747163 }, 0.6, 1.05 },
	parry = { { 9119747163 }, 1, 1.45 },
	boom = { { 9125484367, 9125484743 }, 0.8, 1 },
	rock = { { 9125869504, 9125869797 }, 0.8, 0.85 },
	bell = { { 9114352428 }, 0.8, 1 },
	bell2 = { { 9113804175 }, 0.6, 0.8 },
	roar = { { 9113980319 }, 1, 0.8 },
	roarBig = { { 9113987603 }, 1.1, 0.72 },
	growl = { { 9125467848 }, 0.5, 1 },
	howl = { { 9120790529 }, 0.8, 1 },
	weep = { { 9113951479 }, 0.55, 0.62 },
	creak = { { 9120831000 }, 0.8, 0.8 },
	grind = { { 9113559651 }, 0.9, 0.5 },
	snarl = { { 9120791804 }, 0.9, 1.1 },
	cast = { { 9125646918, 9125647212 }, 0.5, 1.2 },
	shimmer = { { 9116418035 }, 0.6, 1.1 },
	arrow = { { 9126283272 }, 0.5, 1.6 },
	zap = { { 9114277757, 9114277402 }, 0.5, 1 },
	fire = { { 9114446852, 9114444052 }, 0.6, 0.9 },
	ice = { { 9114858583 }, 0.5, 1.4 },
	drink = { { 9117642899 }, 0.6, 1.25 },
	splash = { { 9120585530, 9120585252 }, 0.7, 0.9 },
	wood = { { 9120957493 }, 0.6, 1.2 },
	coin = { { 9125509503 }, 0.25, 1.7 },
	roll = { { 9120718279 }, 0.3, 0.9 },
	step = { { "rbxasset://sounds/action_footsteps_plastic.mp3" }, 0.16, 0.85 },
	-- one voice for each kind of incoming blow, always the same moment before it lands
	tellSwing = { { 9119747138 }, 0.55, 1.95 },
	tellHeavy = { { 9113804175 }, 0.75, 1.55 },
	tellRed = { { 9113804175 }, 1, 0.62 },
	tellGrab = { { 9125646918 }, 0.9, 0.55 },
	tellArea = { { 9116418035 }, 0.6, 0.75 },
	ready = { { 9119747163 }, 0.5, 2 },
}
local MUSIC = { -- id, volume. No "menu" track on purpose: the old hall has only the sea and wind
	hub1 = { 9044559513, 0.24 }, hub2 = { 1842456107, 0.24 }, hub3 = { 1837020589, 0.24 },
	explore1 = { 78412222844913, 0.3 }, explore2 = { 111236456699695, 0.34 }, tide = { 86167344898101, 0.36 },
	boss1 = { 93280557270748, 0.46 }, boss2 = { 9048706704, 0.5 }, final1 = { 1837435800, 0.55 }, final2 = { 1837460196, 0.55 },
	dread = { 1842402327, 0.4 }, victory = { 1837435712, 0.5 }, defeat = { 135190078276534, 0.36 },
}

local group = Instance.new("SoundGroup")
group.Name = "Belltide"
group.Parent = SoundService
A.group = group
local music = Instance.new("SoundGroup")
music.Name = "BelltideMusic"
music.Parent = SoundService

local last = {}
function A.play(name, at, pitch, vol)
	local d = SFX[name]
	if not d then
		return
	end
	local t = os.clock()
	if last[name] and t - last[name] < 0.035 then -- several identical sounds on one frame only add noise
		return
	end
	last[name] = t
	local id = d[1][math.random(#d[1])]
	local s = Instance.new("Sound")
	s.SoundId = if type(id) == "number" then "rbxassetid://" .. id else id
	s.Volume = d[2] * (vol or 1)
	s.PlaybackSpeed = d[3] * (pitch or 1) * (0.94 + math.random() * 0.12)
	s.SoundGroup = if name:sub(1, 4) == "tell" then A.cues else group
	s.RollOffMaxDistance, s.RollOffMinDistance = 260, 16
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	local holder
	if typeof(at) == "Vector3" then
		holder = Instance.new("Attachment")
		holder.WorldPosition = at
		holder.Parent = workspace.Terrain
		s.Parent = holder
	else
		s.Parent = at or SoundService
	end
	s:Play()
	Debris:AddItem(holder or s, 9)
	return s
end

local cur, curName
function A.music(name)
	if name == curName then
		return
	end
	curName = name
	if cur then
		local old = cur
		TweenService:Create(old, TweenInfo.new(1.8), { Volume = 0 }):Play()
		Debris:AddItem(old, 2)
		cur = nil
	end
	local m = MUSIC[name]
	if not m then
		return
	end
	local s = Instance.new("Sound")
	s.Name = "Music_" .. name
	s.SoundId = "rbxassetid://" .. m[1]
	s.Looped, s.Volume, s.SoundGroup = true, 0, music
	s.Parent = SoundService
	s:Play()
	TweenService:Create(s, TweenInfo.new(if name:find("boss") or name:find("final") then 0.5 else 2.5), { Volume = m[2] }):Play()
	cur = s
end
function A.setMusic(on)
	music.Volume = if on then 0.5 else 0
end
-- the player's own choices, kept with their save
A.cue = 1
do
	local me = game:GetService("Players").LocalPlayer
	local cues = Instance.new("SoundGroup")
	cues.Name = "BelltideCues"
	cues.Parent = SoundService
	A.cues = cues
	local base = music.Volume
	local function apply()
		group.Volume = ({ 0.5, 0.3, 0.15, 0 })[(me:GetAttribute("P_oFx") or 0) + 1] or 0.5
		cues.Volume = ({ 0.5, 0.9, 0.25, 0 })[(me:GetAttribute("P_oCue") or 0) + 1] or 0.5
		music.Volume = ({ base, base * 0.5, 0 })[(me:GetAttribute("P_oMusic") or 0) + 1] or base
	end
	for _, k in { "P_oFx", "P_oCue", "P_oMusic" } do
		me:GetAttributeChangedSignal(k):Connect(apply)
	end
	apply()
end

-- sea and wind bed
local sea = Instance.new("Sound")
sea.SoundId = "rbxassetid://9117143228"
sea.Looped, sea.Volume, sea.SoundGroup = true, 0.12, group
sea.Parent = SoundService
sea:Play()
function A.storm(k)
	sea.Volume = 0.1 + 0.5 * k
end

function A.preload()
	local list = {}
	for _, d in SFX do
		for _, id in d[1] do
			if type(id) == "number" then
				local s = Instance.new("Sound")
				s.SoundId = "rbxassetid://" .. id
				table.insert(list, s)
			end
		end
	end
	task.spawn(function()
		game:GetService("ContentProvider"):PreloadAsync(list)
	end)
end
return A
