-- oink.industries
-- lua source: addons/lbdh_walking_sound/lua/autorun/lbdh_footsteps.lua

-- LBDH Walking Sound - bruits de pas immersifs (style Escape From Tarkov)
-- Fusion autonome de "DLib" + "Walking Sound" (EFT Footsteps par DBotThePony, licence MIT).
-- Réécrit sans dépendance DLib et optimisé pour 40-50 joueurs :
--   * aucun hook permanent en dehors des deux hooks de gameplay d'origine
--   * envoi réseau limité par distance réelle (le PAS inclut toute la map sur les maps ouvertes)
--   * anti-spam sur les sons de rotation
-- Les fichiers sons (sound/eft/*.ogg) sont fournis aux clients par le pack
-- workshop "Military Stuff 1" ; ce dossier-ci ne contient que du Lua.

AddCSLuaFile()

if SERVER then
	AddCSLuaFile('lbdh/footsteps_registry.lua')
	util.AddNetworkString('lbdh_footsteps')
end

-- Convars serveur (répliquées : lisibles par les clients, modifiables via la console serveur
-- ou le panneau admin du spawnmenu). FCVAR_ARCHIVE uniquement côté serveur : l'archiver
-- côté client ferait persister la valeur d'un serveur dans la config perso du joueur
-- (bug moteur, garrysmod-issues #3323 — même contournement que DLib)
local SHARED_FLAGS = SERVER and {FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY} or {FCVAR_REPLICATED}

local EFT_ENABLE_SV = CreateConVar('sv_eft_footsteps_enable', '1', SHARED_FLAGS, 'Active les bruits de pas EFT sur le serveur')
local EFT_ENABLE_LANDING_SV = CreateConVar('sv_eft_footsteps_landing', '1', SHARED_FLAGS, "Active les sons d'atterrissage")
local EFT_ENABLE_JUMPING_SV = CreateConVar('sv_eft_footsteps_jumping', '1', SHARED_FLAGS, 'Active les sons de saut')
local EFT_ENABLE_TURN_SV = CreateConVar('sv_eft_footsteps_turning', '1', SHARED_FLAGS, 'Active les sons de rotation')
local EFT_ENABLE_STOP_SV = CreateConVar('sv_eft_footsteps_stopping', '1', SHARED_FLAGS, "Active les sons d'arrêt")
local EFT_ENABLE_GEAR_SV = CreateConVar('sv_eft_footsteps_gear', '1', SHARED_FLAGS, "Active les sons d'équipement")

local EFT_ENABLE, EFT_ENABLE_LANDING, EFT_ENABLE_JUMPING, EFT_ENABLE_TURN, EFT_ENABLE_STOP, EFT_ENABLE_GEAR, EFT_HEAR_OTHERS

if CLIENT then
	EFT_ENABLE = CreateConVar('cl_eft_footsteps_enable', '1', FCVAR_ARCHIVE, 'Active tes propres bruits de pas EFT')
	EFT_ENABLE_LANDING = CreateConVar('cl_eft_footsteps_landing', '1', FCVAR_ARCHIVE, "Active tes sons d'atterrissage")
	EFT_ENABLE_JUMPING = CreateConVar('cl_eft_footsteps_jumping', '1', FCVAR_ARCHIVE, 'Active tes sons de saut')
	EFT_ENABLE_TURN = CreateConVar('cl_eft_footsteps_turning', '1', FCVAR_ARCHIVE, 'Active tes sons de rotation')
	EFT_ENABLE_STOP = CreateConVar('cl_eft_footsteps_stopping', '1', FCVAR_ARCHIVE, "Active tes sons d'arrêt")
	EFT_ENABLE_GEAR = CreateConVar('cl_eft_footsteps_gear', '1', FCVAR_ARCHIVE, "Active tes sons d'équipement")
	EFT_HEAR_OTHERS = CreateConVar('cl_eft_footsteps_others', '1', FCVAR_ARCHIVE, 'Entendre les bruits de pas EFT des autres joueurs')
end

local registry = include('lbdh/footsteps_registry.lua')

-- Neige LBDH (addon lbdh_neige) : sur un sol ou un toit enneigé, sons de pas dans la neige
local function NeigeMat(tr, matType, surfName)
	local neige = LBDH_Neige
	if neige and neige.EstEnneige and neige.EstEnneige(tr) then
		return MAT_SNOW, 'snow'
	end

	return matType, surfName
end

-- Pool d'identifiants : on envoie un UInt16 sur le réseau au lieu du chemin complet du son
local soundpool = {}
local soundpool_rev = {}

do
	local nextid = 0

	for _, sub in pairs(registry) do
		for _, list in pairs(sub) do
			for _, snd in ipairs(list) do
				if not soundpool[snd] then
					soundpool[snd] = nextid
					soundpool_rev[nextid] = snd
					nextid = nextid + 1
				end
			end
		end
	end
end

-- player.Iterator n'existe que sur les versions récentes de GMod
local playerIterator = player.Iterator or function() return ipairs(player.GetAll()) end

-- Portée réseau : au-delà de ces distances l'atténuation Source rend le son
-- inaudible, inutile de l'envoyer (économie majeure à 40-50 joueurs dispersés)
local DIST_NORMAL = 2000 * 2000 -- pas, sauts, atterrissages (sndlvl 75)
local DIST_QUIET = 700 * 700    -- sons discrets (rotation, sndlvl 45)

-- Diagnostic (30/09) : en prod, un EmitSound de pas bloque parfois l'image
-- 80-110 ms ou 280-340 ms (moteur, pas le Lua). On note le fichier et le nombre
-- de lectures dans le contexte de l'enregistreur de freezes (lbdh_freeze) : une
-- première lecture = chargement du fichier, une lecture déjà faite = autre cause.
-- Le son joué ne change pas (mêmes arguments qu'avant).
-- Coût : deux SysTime et une écriture de table par son joué.
local SLOW_EMIT = 0.03
local playCount = {}

local function TimedEmitSound(ent, path, level, volume)
	local t0 = SysTime()
	ent:EmitSound(path, level, 100, volume)
	local dt = SysTime() - t0

	local n = (playCount[path] or 0) + 1
	playCount[path] = n

	if dt >= SLOW_EMIT and LBDHFreeze and LBDHFreeze.Mark then
		LBDHFreeze.Mark(string.format("son lent %s %d ms (lecture %d)", path, math.floor(dt * 1000), n))
	end
end

local function LEmitSound(self, path, level, volume)
	if CLIENT then
		-- son prédit du joueur local, joué directement chez lui
		if not game.SinglePlayer() then
			TimedEmitSound(self, path, level or 75, volume)
		end

		return
	end

	if game.SinglePlayer() then
		self:EmitSound(path, level or 75, 100, volume)
		return
	end

	local id = soundpool[path]
	if not id then return end

	local pos = self:GetPos()
	local maxdist = (level or 75) <= 60 and DIST_QUIET or DIST_NORMAL

	local filter = RecipientFilter()

	for _, ply in playerIterator() do
		if ply ~= self and ply:GetPos():DistToSqr(pos) <= maxdist then
			filter:AddPlayer(ply)
		end
	end

	if filter:GetCount() == 0 then return end

	net.Start('lbdh_footsteps', true)
	net.WriteUInt(self:EntIndex(), 8)
	net.WriteUInt(id, 16)
	net.WriteUInt(level or 75, 8)
	net.WriteUInt(math.floor((volume or 1) * 100), 8)
	net.Send(filter)
end

if CLIENT then
	net.Receive('lbdh_footsteps', function()
		if not EFT_HEAR_OTHERS:GetBool() then return end

		local ply = Entity(net.ReadUInt(8))
		local snd = soundpool_rev[net.ReadUInt(16)]
		local level = net.ReadUInt(8)
		local volume = net.ReadUInt(8) / 100

		if snd and IsValid(ply) then
			TimedEmitSound(ply, snd, level, volume)
		end
	end)
end

local vec1 = Vector(0, 0, 15)
local vec2 = Vector(0, 0, 5)

local function gettrace(self, dropToGround)
	local mins, maxs = self:GetHull()

	local trData = {
		start = self:GetPos(),
		endpos = self:GetPos() - (dropToGround and vec1 or vec2),
		mins = mins, maxs = maxs,
		filter = self
	}

	return util.TraceHull(trData)
end

local function PlayerFootstep(self, pos, foot, sound, volume, rf)
	if not EFT_ENABLE_SV:GetBool() then return end
	if EFT_ENABLE and self == LocalPlayer() and not EFT_ENABLE:GetBool() then return end
	if not self:Alive() then return end

	local vel = self:GetVelocity():Length()
	local runspeed = math.min(self:GetWalkSpeed(), self:GetRunSpeed() * 1.1)

	local weapon = self:GetActiveWeapon()

	if weapon:IsValid() and weapon.IsTFAWeapon then
		runspeed = runspeed * weapon:GetStat('MoveSpeed', 1)
	end

	local isrunning = vel >= runspeed * 1.1
	local iswalking = vel < runspeed * 0.9
	local waterlevel = self:WaterLevel()

	local tr = gettrace(self, false)
	local matType = tr.MatType == 0 and MAT_DEFAULT or tr.MatType
	local surfName = tr.SurfaceProps == 0 and 'default' or util.GetSurfacePropName(tr.SurfaceProps)
	matType, surfName = NeigeMat(tr, matType, surfName)

	if self:GetMoveType() == MOVETYPE_LADDER then
		matType = MAT_GRATE
	end

	if waterlevel >= 1 and waterlevel ~= 3 then
		local splashreg = registry[isrunning and 'sprint' or (iswalking and 'walk' or 'run')][MAT_SLOSH]
		local splashsound = splashreg[math.random(1, #splashreg)]

		if splashsound then
			LEmitSound(self, splashsound)
		end
	end

	local usegear, usereg

	if isrunning then
		usegear = EFT_ENABLE_GEAR_SV:GetBool() and (SERVER or self ~= LocalPlayer() or EFT_ENABLE_GEAR:GetBool()) and registry.gearfast[1]
		usereg = registry.sprint[surfName] or registry.sprint[matType]
	else
		usegear = EFT_ENABLE_GEAR_SV:GetBool() and (SERVER or self ~= LocalPlayer() or EFT_ENABLE_GEAR:GetBool()) and registry.gear[1]

		if iswalking then
			usereg = registry.walk[surfName] or registry.walk[matType]
		else
			usereg = registry.run[surfName] or registry.run[matType]
		end
	end

	if usegear then
		local gsound = usegear[math.random(1, #usegear)]

		if gsound then
			LEmitSound(self, gsound, nil, 0.6)
		end
	end

	if not usereg then return end
	local snd = usereg[math.random(1, #usereg)]
	if not snd then return end

	LEmitSound(self, snd)

	return true
end

local function FinishMove(self, move)
	if not IsFirstTimePredicted() then return end
	if not EFT_ENABLE_SV:GetBool() then return end
	if EFT_ENABLE and self == LocalPlayer() and not EFT_ENABLE:GetBool() then return end
	if not self:Alive() then return end

	local fwd = math.abs(move:GetForwardSpeed())
	local side = math.abs(move:GetSideSpeed())
	local velvec = self:GetVelocity()
	local vel = velvec:Length()
	local ground = self:OnGround() and self:GetMoveType() == MOVETYPE_WALK

	local self2 = self:GetTable()
	local waterlevel = self:WaterLevel()

	if EFT_ENABLE_LANDING_SV:GetBool() and (not EFT_ENABLE_LANDING or self ~= LocalPlayer() or EFT_ENABLE_LANDING:GetBool()) then
		if ground and self2.__eft_land then
			self2.__eft_land = false
			local tr = gettrace(self, false)
			local matType = tr.MatType == 0 and MAT_DEFAULT or tr.MatType
			local surfName = tr.SurfaceProps == 0 and 'default' or util.GetSurfacePropName(tr.SurfaceProps)
			matType, surfName = NeigeMat(tr, matType, surfName)

			-- correction d'un bug de l'original ("waterleven") : pas de son
			-- d'atterrissage quand on est totalement immergé
			if waterlevel ~= 3 then
				if waterlevel >= 1 then
					local sreg = registry.landing[MAT_SLOSH]

					if sreg and #sreg ~= 0 then
						LEmitSound(self, sreg[math.random(1, #sreg)])
					end
				end

				local reg = registry.landing[surfName] or registry.landing[matType]

				if reg and #reg ~= 0 then
					LEmitSound(self, reg[math.random(1, #reg)])
				end
			end
		elseif not ground and velvec.z <= -100 then
			self2.__eft_land = true
		end
	end

	if EFT_ENABLE_JUMPING_SV:GetBool() and (not EFT_ENABLE_JUMPING or self ~= LocalPlayer() or EFT_ENABLE_JUMPING:GetBool()) then
		if move:KeyDown(IN_JUMP) and not self2.__eft_jump and not ground then
			self2.__eft_jump = true
			local tr = gettrace(self, true)
			local matType = tr.MatType == 0 and MAT_DEFAULT or tr.MatType
			local surfName = tr.SurfaceProps == 0 and 'default' or util.GetSurfacePropName(tr.SurfaceProps)
			matType, surfName = NeigeMat(tr, matType, surfName)

			if waterlevel >= 1 and waterlevel ~= 3 then
				local sreg = registry.jump[MAT_SLOSH]

				if sreg and #sreg ~= 0 then
					LEmitSound(self, sreg[math.random(1, #sreg)])
				end
			end

			local reg = registry.jump[surfName] or registry.jump[matType]

			if reg and #reg ~= 0 and waterlevel == 0 then
				LEmitSound(self, reg[math.random(1, #reg)])
			end
		elseif not move:KeyDown(IN_JUMP) and self2.__eft_jump and ground then
			self2.__eft_jump = false
		end
	end

	if EFT_ENABLE_TURN_SV:GetBool() and (SERVER or self ~= LocalPlayer() or EFT_ENABLE_TURN:GetBool()) then
		local ang = move:GetAngles()
		local head = self:GetPoseParameter('head_yaw') * 150 + 90
		local yaw = math.floor((ang.y - head) / 45)

		if yaw == -9 or yaw == -8 then
			yaw = 0
		end

		self2.__eft_turn = self2.__eft_turn or yaw

		-- anti-spam : maximum un son de rotation par joueur toutes les 0.25s
		if ground and self2.__eft_turn ~= yaw and (self2.__eft_turn_cd or 0) <= CurTime() then
			self2.__eft_turn_cd = CurTime() + 0.25
			local tr = gettrace(self, false)
			local matType = tr.MatType == 0 and MAT_DEFAULT or tr.MatType
			local surfName = tr.SurfaceProps == 0 and 'default' or util.GetSurfacePropName(tr.SurfaceProps)
			matType, surfName = NeigeMat(tr, matType, surfName)

			if waterlevel ~= 3 then
				if waterlevel >= 1 then
					local sreg = registry.turn[MAT_SLOSH]

					if sreg and #sreg ~= 0 then
						LEmitSound(self, sreg[math.random(1, #sreg)], 45, 0.1)
					end
				end

				local reg = registry.turn[surfName] or registry.turn[matType]

				if reg and #reg ~= 0 then
					LEmitSound(self, reg[math.random(1, #reg)], 45, 0.1)
				end
			end
		end

		self2.__eft_turn = yaw
	end

	self2.__eft_velocity = self2.__eft_velocity or 0

	if ground then
		if self2.__eft_velocity < vel then
			self2.__eft_velocity = Lerp(FrameTime() * 66, self2.__eft_velocity, vel)
		elseif vel < 10 then
			self2.__eft_velocity = Lerp(FrameTime() * 177, self2.__eft_velocity, vel)
		else
			self2.__eft_velocity = Lerp(FrameTime(), self2.__eft_velocity, vel)
		end
	else
		self2.__eft_velocity = 0
	end

	if EFT_ENABLE_STOP_SV:GetBool() and (SERVER or self ~= LocalPlayer() or EFT_ENABLE_STOP:GetBool()) then
		if (fwd > 40 or side > 40) and vel > 70 then
			self2.__eft_walk = true
		elseif self2.__eft_walk and vel <= 70 then
			self2.__eft_walk = false

			local tr = gettrace(self, false)
			local matType = tr.MatType == 0 and MAT_DEFAULT or tr.MatType
			local surfName = tr.SurfaceProps == 0 and 'default' or util.GetSurfacePropName(tr.SurfaceProps)
			matType, surfName = NeigeMat(tr, matType, surfName)

			if waterlevel ~= 3 then
				local velf = self2.__eft_velocity - 140

				if velf > 0 then
					velf = math.sqrt(velf) / 22

					if waterlevel >= 1 then
						local sreg = registry.stop[MAT_SLOSH]

						if sreg and #sreg ~= 0 then
							LEmitSound(self, sreg[math.random(1, #sreg)], nil, math.Clamp(velf, 0, 1))
						end
					end

					local reg = registry.stop[surfName] or registry.stop[matType]

					if reg and #reg ~= 0 then
						LEmitSound(self, reg[math.random(1, #reg)], nil, math.Clamp(velf, 0, 1))
					end
				end
			end
		end
	end
end

hook.Add('PlayerFootstep', 'LBDH.EFTFootsteps', PlayerFootstep)
hook.Add('FinishMove', 'LBDH.EFTFootsteps', FinishMove)

-- Commande protégée permettant aux superadmins de changer les options serveur
-- depuis le panneau du spawnmenu (les convars répliquées ne sont pas modifiables
-- directement par un client)
if SERVER then
	local ALLOWED_CVARS = {
		sv_eft_footsteps_enable = true,
		sv_eft_footsteps_landing = true,
		sv_eft_footsteps_jumping = true,
		sv_eft_footsteps_turning = true,
		sv_eft_footsteps_stopping = true,
		sv_eft_footsteps_gear = true,
	}

	concommand.Add('lbdh_footsteps_set', function(ply, cmd, args)
		if IsValid(ply) and not ply:IsSuperAdmin() then return end
		if not args[1] or not ALLOWED_CVARS[args[1]] then return end

		RunConsoleCommand(args[1], args[2] == '1' and '1' or '0')
	end)
end

