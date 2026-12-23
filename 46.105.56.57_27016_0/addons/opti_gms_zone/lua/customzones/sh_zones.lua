-- oink.industries
-- lua source: addons/opti_gms_zone/lua/customzones/sh_zones.lua
// Multiple Customizable Zone Areas
// The Commander
-- SUNSET 28/10/2026 : "or {}" : un lua refresh de ce fichier ne vide plus les
-- zones chargees (CZ_LoadMap ne repasse qu'au demarrage).
Zones = Zones or {}

function RegisterZone( dat )
	Zones[ dat.Name ] = dat
end

function GetZoneInfo( name )
	return Zones[ name ]
end

local Player = FindMetaTable( "Entity" )

local function checkVec( v1, v2, cv ) -- small , big
	local temp = 0 -- 86621894
	if v1 > v2 then -- if v1 is bigger than v2
		temp = v2 -- store small temp value
		v2  = v1 -- v2 is bigger.
		v1 = temp -- v1 is now small.
	end
	if ( v1 <= cv && cv <= v2 ) then
		return true
	end
	return false
end

function Player:IsDonator()
	-- Grade SAM de la liste OU VIP à part (addon sunseteasy_vip, 14/12/2026)
	return ( table.HasValue( CS.vip, (self:GetUserGroup()) ) ) or ( SunsetVIP and SunsetVIP.Est( self ) ) or false
end

function Player:IsModerator()
	return ( table.HasValue( CS.admin, (self:GetUserGroup()) ) )
end

local function inZoneData( data, px, py, pz )
	local s, e = data.StartVector, data.EndVector
	return checkVec( s.x, e.x, px ) && checkVec( s.y, e.y, py ) && checkVec( s.z, e.z, pz )
end

local function zoneAt( px, py, pz )
	if not Zones then return end
	for name, data in pairs( Zones ) do
		if inZoneData( data, px, py, pz ) then
			return name
		end
	end
	return nil
end

function Player:GetZone( )
	local pos = self:GetPos()
	return zoneAt( pos.x, pos.y, pos.z )
end

-- SUNSET PERF 28/10/2026 : cote serveur, la position vient de SunsetGCPos
-- (zz_fix_darkrp_perf/fix_gc_positions.lua) : lue une fois par tick et
-- partagee avec l'anti-stuck, les teleporteurs et les gangs, qui passent dans
-- le meme tick. Cette passe creait 196 Vector/s (capture du 28/10 15h40, 49
-- joueurs). Sans ce fichier, et cote client : GetPos comme avant.
local function getPos( ply )
	local P = SunsetGCPos
	if P then return P.Get( ply ) end
	local pos = ply:GetPos()
	return pos.x, pos.y, pos.z
end

-- Le joueur a pu etre deplace (Spawn, hooks AreaEnter / AreaExit) : position
-- relue par la passe suivante du meme tick
local function forget( ply )
	if SunsetGCPos then SunsetGCPos.Forget( ply ) end
end

-- SUNSET PERF 22/12/2026 : 0,40 ms par passe a 114 joueurs, surtout des .x/.y/.z de Vector relus pour
-- chaque joueur et chaque zone. Les bornes des zones sont lues une fois au debut de chaque passe
-- (rien a vider quand une zone change), puis comparees en nombres. Meme ordre de zones, meme resultat.
local tNom, tData, nZones = {}, {}, 0
local tX1, tY1, tZ1, tX2, tY2, tZ2 = {}, {}, {}, {}, {}, {}
local function lireBornes()
	nZones = 0
	if not Zones then return end
	for name, data in pairs( Zones ) do
		local s, e = data.StartVector, data.EndVector
		local n = nZones + 1
		nZones = n
		tNom[n], tData[n] = name, data
		local a, b = s.x, e.x
		if a > b then a, b = b, a end
		tX1[n], tX2[n] = a, b
		a, b = s.y, e.y
		if a > b then a, b = b, a end
		tY1[n], tY2[n] = a, b
		a, b = s.z, e.z
		if a > b then a, b = b, a end
		tZ1[n], tZ2[n] = a, b
	end
end

local function dansZone( i, px, py, pz )
	return tX1[i] <= px and px <= tX2[i] and tY1[i] <= py and py <= tY2[i] and tZ1[i] <= pz and pz <= tZ2[i]
end

-- Zone du joueur : celle d'avant s'il y est encore, sinon la premiere trouvee
local function chercherZone( prevZone, px, py, pz )
	local iTrouve
	for i = 1, nZones do
		if tNom[i] == prevZone then
			if dansZone( i, px, py, pz ) then return prevZone, tData[i] end
		elseif not iTrouve and dansZone( i, px, py, pz ) then
			iTrouve = i
		end
	end
	if iTrouve then return tNom[iTrouve], tData[iTrouve] end
end

-- Joueurs sans armes (copie de ply.cz_noweapons, lue a chaque commande de chaque joueur)
local tSansArmes = setmetatable( {}, { __mode = "k" } )

local intThinkRate = .25
local timeThinkTime = CurTime()
local iEvery = math.max( 1, math.Round( intThinkRate / engine.TickInterval() ) )
local function funcCheckZoneThink( )
	-- Cote serveur on doit verifier tous les joueurs (le serveur applique les effets).
	-- Cote client, seul le joueur local nous interesse (musique / affichage de zone) :
	-- inutile de parcourir les 100 joueurs sur la machine de chacun.
	-- SUNSET PERF 28/10/2026 : serveur = hook Tick tous les 4 ticks (0,25 s), dans
	-- le meme tick que les autres passes de fond (voir en bas) ; player.Iterator
	-- au lieu d'une table player.GetAll() neuve a chaque passe.
	local fIter, tList, iStart
	if SERVER then
		fIter, tList, iStart = player.Iterator()
	else
		if CurTime() < timeThinkTime then return end
		timeThinkTime = CurTime() + intThinkRate
		fIter, tList, iStart = ipairs( { LocalPlayer() } )
	end

	lireBornes()
	local bPurge = GetGlobalBool( "SPurge:SansSafezone", false )
	local bSalles = SAdmin and SAdmin.ZoneSafeXYZ

	for _, ply in fIter, tList, iStart do
		if not IsValid( ply ) then continue end

		local t = ply:GetTable()
		local prevZone = t.strCurZone

		local px, py, pz = getPos( ply )
		-- zoneData : donnees de la zone, resolues une seule fois
		local curZone, zoneData = chercherZone( prevZone, px, py, pz )

		t.strCurZone = curZone

		if !prevZone and curZone then
			hook.Call( "AreaEnter", nil, ply )
		end
		if prevZone and !curZone then
			hook.Call( "AreaExit", nil, ply )
		end
		if ( prevZone and curZone and prevZone != curZone ) then
			hook.Call( "AreaExit", nil, ply )
			hook.Call( "AreaEnter", nil, ply )
		end
		if prevZone != curZone then forget( ply ) end

		-- Zone "desactiver les armes" : on memorise un flag (re)lu chaque tick par
		-- le hook StartCommand, qui neutralise alors le clic gauche/droit. Aucune
		-- arme n'est retiree -> tout refonctionne des la sortie de zone.
		-- Purge d'Halloween (sunseteasy_purge) : safezones coupees pendant la purge (SPurge:SansSafezone)
		-- SUNSET 13/12/2026 : les salles admin sous la map (opti_sunset_adminsys, sh_salles.lua) sont
		-- aussi des safezones, toujours actives (meme pendant la purge). Sans cet addon : comme avant.
		local bSansArmes = (( bSalles and SAdmin:ZoneSafeXYZ( px, py, pz )) or (zoneData and zoneData.NoWeapons and not bPurge)) and true or false
		t.cz_noweapons = bSansArmes
		tSansArmes[ ply ] = bSansArmes or nil

		if zoneData then
			-- VIP ZONE CODE
			if zoneData.VIP then
				if ply:IsDonator() then
				elseif !ply:IsDonator() && CS.teleport then
					ply:Spawn()
					forget( ply )
				elseif !ply:IsDonator() then
					ply:SetVelocity( ply:GetVelocity() *-4 )
					if SERVER then
						ply:Ignite( 0.1 )
					end
				end
			end
			-- ADMIN ZONE CODE
			if zoneData.Admin then
				if ply:IsModerator() then
				elseif !ply:IsModerator() && CS.teleport then
					ply:Spawn()
					forget( ply )
				elseif !ply:IsModerator() then
					ply:SetVelocity( ply:GetVelocity() *-4 )
					if SERVER then
						ply:Ignite( 0.1 )
					end
				end
			end
			-- GOD MODE ZONE CODE
			if zoneData.GodMode and SERVER then
				ply:GodEnable()
			end
			-- GRAVITY MODE ZONE CODE
			if zoneData.Gravity then
				ply:SetGravity( zoneData.GravityAmount )
			end
			-- DEATH ZONE CODE
			if zoneData.deathzone and SERVER then
				if ply:Alive() then ply:Kill() end
			end
			-- DEATH ZONE SILENT CODE
			if zoneData.deathzonesilent and SERVER then
				if ply:Alive() then ply:KillSilent() end
			end
			-- RESTORE MAX HEALTH ZONE CODE
			if zoneData.maxhealth then
				ply:SetHealth( ply:GetMaxHealth() )
			end
		end

		-- Sortie de zone : on retire le godmode et on remet la gravite normale.
		if prevZone and !curZone then
			if ply:HasGodMode(true) and SERVER then
				ply:GodDisable()
			end
			ply:SetGravity( 0 )
		end
	end
end
if SERVER then
	-- Une erreur reste isolee : elle ne saute pas les autres hooks Tick du tick
	hook.Remove( "Think", "CheckZoneThink" ) -- avant le 28/10 (lua refresh)
	hook.Add( "Tick", "CheckZoneThink", function()
		if engine.TickCount() % iEvery != 0 then return end
		local bOk, sErr = xpcall( funcCheckZoneThink, debug.traceback )
		if not bOk then ErrorNoHalt( tostring( sErr ) .. "\n" ) end
	end )
else
	hook.Add( "Think", "CheckZoneThink", funcCheckZoneThink )
end

-- Blocage du tir / de l'usage d'arme dans les zones "Disable Weapons".
-- On retire simplement les touches d'attaque de la commande : l'arme reste en
-- main mais devient inerte (tir, melee, physgun, medkit, gravgun...). Rien n'est
-- retire au joueur, donc tout refonctionne instantanement a la sortie de zone.
-- Le flag ply.cz_noweapons est entretenu par funcCheckZoneThink (toutes les 0.1s).
-- StartCommand est partage : cote serveur c'est autoritatif, cote client ca
-- evite la prediction d'un tir (pas de flash de bouche fantome) pour le joueur local.
hook.Add( "StartCommand", "CZ_NoWeaponsBlockAttack", function( ply, cmd )
	if not tSansArmes[ ply ] then return end

	-- Whitelist : si l'arme tenue est autorisee (physgun, toolgun, keys...), on ne
	-- bloque rien -> le build et le staff (attraper un cheater) restent possibles.
	local wep = ply:GetActiveWeapon()
	if IsValid( wep ) and CS.noweapons_whitelist and CS.noweapons_whitelist[ wep:GetClass() ] then
		return
	end

	cmd:RemoveKey( IN_ATTACK )
	cmd:RemoveKey( IN_ATTACK2 )
end )

-- Protection degats : dans une zone "Disable Weapons", le joueur ne prend AUCUN
-- degat. Sinon on pourrait lui tirer dessus depuis l'exterieur de la zone safe
-- sans qu'il puisse riposter (ses armes y sont desactivees). Server-side : les
-- degats sont autoritatifs cote serveur. Le flag ply.cz_noweapons n'existe que
-- sur les joueurs, donc les autres entites ne sont pas affectees.
if SERVER then
	hook.Add( "EntityTakeDamage", "CZ_SafeZoneNoDamage", function( ent, dmginfo )
		if ent.cz_noweapons then
			dmginfo:SetDamage( 0 )
			dmginfo:SetDamageForce( vector_origin )
		end
	end )
end
