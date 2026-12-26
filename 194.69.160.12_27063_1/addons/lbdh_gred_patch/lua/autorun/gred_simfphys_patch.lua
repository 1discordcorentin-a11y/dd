-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/gred_simfphys_patch.lua
-- Patch OverrideSimfphys de gredwitch.
-- Fichier séparé du Workshop : jamais écrasé par les mises à jour.
-- Polling direct (timer) car PostGamemodeLoaded tire avant les addons locaux.

if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("autorun/client/gred_driver_thirdperson.lua")
end

-- Damiers roses : materiaux qu'un modele reclame mais qui ne sont montes nulle part.
--
--   M3 GMC / M3 PC (pack Workshop 2991617507) : les .mdl declarent trois $cdmaterials
--   (models/gordon/, .../usa/mg/, .../usa/groundforces/m3/) et y cherchent 5 materiaux
--   qui vivent en realite dans "Beeman Shared", absent de la collection du serveur ->
--   M2 Browning, phares et tube de canon roses.
--
--
-- Des equivalents existent deja cote client (Gredwitch's Base, et le materiau de caisse
-- du Sherman lui-meme). On ne livre donc aucun fichier -- resource.AddFile ne prend effet
-- qu'au demarrage du serveur et le FastDL n'a pas les VMT -- on remappe les slots de
-- materiau avec SetSubMaterial, qui se replique aux clients.
--
-- On indexe par NUMERO de slot plutot que par nom : c'est stable meme quand
-- GetMaterials() ne rend pas le nom d'origine. Les index viennent de la table des
-- textures du .mdl (studiohdr, offset 204).

local GRED_COMMON = "models/gredwitch/common/"

local MATERIAL_FIXES = {
	["models/gordon/usa/groundforces/m3_htpc.mdl"] = {
		[3] = GRED_COMMON .. "headlight_glass",
		[6] = GRED_COMMON .. "mg_browning_m2hb_mount",
		[7] = GRED_COMMON .. "mg_browning_m2hb_ammo",
		[8] = GRED_COMMON .. "mg_browning_m2hb",
	},
	["models/gordon/usa/groundforces/m3_gmc.mdl"] = {
		[2] = GRED_COMMON .. "rifled_barrel_b",
		[6] = GRED_COMMON .. "headlight_glass",
	},
}

-- Retry : le modele n'est pas toujours pose des la creation de l'entite, surtout cote
-- client ou elle arrive par le reseau.
local function FixMaterials(ent, attempt)
	if not IsValid(ent) then return end

	local model = ent:GetModel()

	if not model or model == "" then
		if (attempt or 1) < 8 then
			timer.Simple(0.25, function() FixMaterials(ent, (attempt or 1) + 1) end)
		end
		return
	end

	local fixes = MATERIAL_FIXES[model]
	if not fixes then return end

	for slot, replacement in pairs(fixes) do
		ent:SetSubMaterial(slot, replacement)
	end
end

hook.Add("OnEntityCreated", "lbdh_gred_missing_materials", function(ent)
	timer.Simple(0, function() FixMaterials(ent, 1) end)
end)

-- Vehicules deja spawnes (lua refresh, ou joueur qui se reconnecte)
timer.Simple(1, function()
	for _, ent in ipairs(ents.FindByClass("gmod_sent_vehicle_fphysics_base")) do
		FixMaterials(ent, 1)
	end
end)

local function ApplyGredPatch()
	local ENT = scripted_ents.Get("gmod_sent_vehicle_fphysics_base")
	if not ENT then return end

	-- Anti-ejection de l'equipage par les explosions gredwitch.
	-- gred.CreateExplosion applique SetMoveType(MOVETYPE_WALK) + SetVelocity a TOUS les
	-- joueurs du rayon (le souffle). Sur un joueur ASSIS dans un vehicule, ces deux appels
	-- le sortent de son siege : tirer au lance-grenades TFA (qui passe par gred, config
	-- TFAUseGredwitchExplosions) sur un char occupe ejectait donc tout l'equipage.
	-- On neutralise SetVelocity/SetMoveType pour les seuls occupants de vehicule pendant
	-- l'appel. Le shellshock et les degats de blast (util.BlastDamage) restent appliques.
	if SERVER and gred and gred.CreateExplosion and not gred.LBDH_CreateExplosion_Patched then
		gred.LBDH_CreateExplosion_Patched = true

		local noop = function() end
		local origCreateExplosion = gred.CreateExplosion

		function gred.CreateExplosion(pos, radius, ...)
			local protected

			if isvector(pos) and isnumber(radius) then
				for _, ply in ipairs(ents.FindInSphere(pos, radius)) do
					if IsValid(ply) and ply:IsPlayer() and ply:InVehicle() then
						protected = protected or {}
						ply.LBDH_OldSetVelocity = ply.SetVelocity
						ply.LBDH_OldSetMoveType = ply.SetMoveType
						ply.SetVelocity = noop
						ply.SetMoveType = noop
						protected[#protected + 1] = ply
					end
				end
			end

			local ok, err = pcall(origCreateExplosion, pos, radius, ...)

			if protected then
				for _, ply in ipairs(protected) do
					if IsValid(ply) then
						ply.SetVelocity = ply.LBDH_OldSetVelocity
						ply.SetMoveType = ply.LBDH_OldSetMoveType
						ply.LBDH_OldSetVelocity = nil
						ply.LBDH_OldSetMoveType = nil
					end
				end
			end

			if not ok then ErrorNoHalt("[lbdh_gred_patch] CreateExplosion: " .. tostring(err) .. "\n") end
		end
	end

	ENT.Gred_OldThink = ENT.Gred_OldThink or ENT.Think

	if SERVER then
		ENT.Gred_OldInit = ENT.Gred_OldInit or ENT.Initialize

		function ENT:Initialize()
			self:Gred_OldInit()

			local function tryGredInit(attempt)
				if !IsValid(self) or self.FullyInitialized then return end
				self.CachedSpawnList = self:GetSpawn_List()
				if gred.simfphys[self.CachedSpawnList] then
					gred.InitializeSimfphys(self)
					local k = table.insert(gred.ActiveSimfphysVehicles, self)
					self:CallOnRemove("RemoveFromVehicleTable", function(ent)
						table.remove(gred.ActiveSimfphysVehicles, k)
					end)
				elseif attempt < 5 then
					timer.Simple(1, function() tryGredInit(attempt + 1) end)
				end
			end

			timer.Simple(0.5, function() tryGredInit(1) end)
		end

		-- Ré-initialise les véhicules existants après un lua refresh
		timer.Simple(2, function()
			for _, ent in ipairs(ents.FindByClass("gmod_sent_vehicle_fphysics_base")) do
				if IsValid(ent) and not ent.FullyInitialized then
					if not ent.CachedSpawnList then
						ent.CachedSpawnList = ent.GetSpawn_List and ent:GetSpawn_List()
					end
					if ent.CachedSpawnList and gred.simfphys[ent.CachedSpawnList] then
						gred.InitializeSimfphys(ent)
					end
				end
			end
		end)
	else
		-- Nettoie les restes d'anciens patches de debug si présents
		hook.Remove("Think", "lbdh_diag_think")
		gred.LBDH_PlayerEnteredSeat_Patched = nil

		-- gred.ClearStuff ne remet pas ply.HookAdded à nil.
		-- Si le joueur entre dans un 2ème siège (ex: SeatID=0 puis SeatID=2),
		-- TankHandleSeats voit HookAdded=true et ne ré-enregistre jamais le HUDPaint.
		if not gred.LBDH_ClearStuff_Patched then
			gred.LBDH_ClearStuff_Patched = true
			local origClearStuff = gred.ClearStuff
			gred.ClearStuff = function(ply)
				ply.HookAdded = nil
				origClearStuff(ply)
			end
		end

		ENT.Gred_OldManageSounds = ENT.Gred_OldManageSounds or ENT.ManageSounds
		ENT.VolumeMul = 0.3

		function ENT:ManageSounds(Active, Throttle, LimitRPM)
			self:Gred_OldManageSounds(Active, Throttle, LimitRPM)
			local ply = LocalPlayer()
			local mul = 1
			if ply:GetSimfphys() == self and self.LocalPlayerActiveSeat and gred.PlayerIsInsideVehicle(ply, self, self.LocalPlayerActiveSeat, self.LocalPlayerActiveSeatID) then
				-- 08/11 : VolumeMul manquait sur certaines tables de véhicule (erreur client « arithmetic on field
				-- 'VolumeMul' », 8 fois sur le test) : repli sur 0,3
				mul = self.VolumeMul or 0.3
			end
			-- 18/12 : réglage du joueur (menu C > Réglages > Son des véhicules, lbdh_volume_vehicules.lua). Seulement
			-- moteur en marche : simfphys ne redonne le volume de ses boucles qu'à ce moment-là, à chaque image.
			local joueur = (Active and LBDH_VolumeVehicules) and LBDH_VolumeVehicules() or 1
			local m = mul * joueur
			if m ~= 1 then
				if self.Idle    then self.Idle:ChangeVolume(self.Idle:GetVolume()        * m) end
				if self.LowRPM  then self.LowRPM:ChangeVolume(self.LowRPM:GetVolume()   * m) end
				if self.HighRPM then self.HighRPM:ChangeVolume(self.HighRPM:GetVolume() * m) end
			end
			if joueur ~= 1 then
				-- Valves n'est réglé à chaque image que dans le mode de son 1 ; DamageSnd, moteur abîmé
				if self.Valves and self.SoundMode ~= 2 then self.Valves:ChangeVolume(self.Valves:GetVolume() * joueur) end
				if self.DamageSnd then self.DamageSnd:ChangeVolume(self.DamageSnd:GetVolume() * joueur) end
			end
		end

		function ENT:Think()
			self.Think = self.Gred_OldThink
			self.CachedSpawnList = self:GetSpawn_List()
			if gred.simfphys[self.CachedSpawnList] then
				gred.InitializeSimfphys(self)
				local k = table.insert(gred.ActiveSimfphysVehicles, self)
				self:CallOnRemove("RemoveFromVehicleTable", function(ent)
					table.remove(gred.ActiveSimfphysVehicles, k)
				end)
			else
				local entIdx = self:EntIndex()
				timer.Simple(1, function()
					local ent = ents.GetByIndex(entIdx)
					if not IsValid(ent) or ent.TankInitialized then return end
					ent.CachedSpawnList = ent:GetSpawn_List()
					if gred.simfphys[ent.CachedSpawnList] then
						gred.InitializeSimfphys(ent)
						local k = table.insert(gred.ActiveSimfphysVehicles, ent)
						ent:CallOnRemove("RemoveFromVehicleTable", function(e)
							table.remove(gred.ActiveSimfphysVehicles, k)
						end)
					end
				end)
			end
			self:Gred_OldThink()
		end
	end

	scripted_ents.Register(ENT, "gmod_sent_vehicle_fphysics_base")
end

local patched = false

local function tryApplyPatch(attempt)
	if patched then return end
	local ENT = scripted_ents.Get("gmod_sent_vehicle_fphysics_base")
	if ENT and gred and gred.InitializeSimfphys then
		patched = true
		ApplyGredPatch()
	elseif attempt < 15 then
		timer.Simple(1, function() tryApplyPatch(attempt + 1) end)
	end
end

hook.Add("PostGamemodeLoaded", "lbdh_gred_simfphys_patch", function()
	timer.Simple(0, function() tryApplyPatch(0) end)
end)

timer.Simple(1, function() tryApplyPatch(1) end)

-- Diagnostic damier rose : "lbdh_mats" en console client, en visant l'objet fautif.
-- Inventorie toutes les entites dans 400u du point vise -- modeles clientside compris,
-- que ents.FindInSphere rate -- avec leur parent, et signale leurs materiaux en erreur.
--
-- PIEGE : GetMaterials() renvoie "___error" pour un slot que le client n'a jamais
-- charge, c'est-a-dire jamais rendu (variante de bodygroup inactive, entree morte du
-- .mdl). Ce n'est PAS un materiau manquant et ce n'est jamais ce qui est rose : on
-- l'ignore, sinon il noie le vrai coupable. Un materiau reellement absent, lui, sort
-- avec son vrai nom et Material():IsError() vaut true dessus.
--
-- Le tag de build dit si le client tourne bien le lua deploye : apres un push
-- incremental il garde l'ancien tant qu'il ne s'est pas reconnecte.
local BUILD = "2026-07-29-f"

if CLIENT then
	concommand.Add("lbdh_mats", function()
		local origin = LocalPlayer():GetEyeTrace().HitPos
		local errors = 0

		print("=== lbdh_mats (build " .. BUILD .. ") : inventaire dans 400u ===")

		for _, ent in ipairs(ents.GetAll()) do
			if IsValid(ent) then
				local dist = ent:GetPos():Distance(origin)

				if dist < 400 then
					local parent = ent:GetParent()

					print(string.format("%s | %s | d=%.0f%s",
						ent:GetClass(), ent:GetModel() or "(sans modele)", dist,
						IsValid(parent) and (" | parent=" .. parent:GetClass()) or ""))

					local override = ent:GetMaterial()

					if override ~= "" and Material(override):IsError() then
						errors = errors + 1
						print("      >>> SetMaterial en erreur : " .. override)
					end

					for i, path in ipairs(ent:GetMaterials() or {}) do
						local sub = ent:GetSubMaterial(i - 1)
						local used = (sub ~= "" and sub) or path

						if used ~= "___error" and Material(used):IsError() then
							errors = errors + 1
							print(string.format("      >>> slot %d en erreur : %s", i - 1, used))
						end
					end
				end
			end
		end

		print(string.format("=== %d materiau(x) reellement en erreur ===", errors))
	end)
	-- "lbdh_look" : identifie precisement la surface sous le curseur. Complement de
	-- lbdh_mats, qui raisonne par entite : ici on part du pixel vise et on remonte a
	-- l'entite, au bone et au materiau, pour un damier qu'aucun scan d'entite ne trouve.
	concommand.Add("lbdh_look", function()
		local ply = LocalPlayer()
		local tr = util.TraceLine({
			start = ply:EyePos(),
			endpos = ply:EyePos() + ply:GetAimVector() * 600,
			filter = ply,
		})

		print("=== lbdh_look (build " .. BUILD .. ") ===")
		print("touche  : " .. tostring(tr.Hit) .. " | monde=" .. tostring(tr.HitWorld))
		print("texture : " .. tostring(tr.HitTexture))
		print("surface : " .. tostring(util.GetSurfacePropName(tr.SurfaceProps)))

		local ent = tr.Entity

		if not IsValid(ent) then
			print("entite  : aucune (monde ou vide)")
			return
		end

		print(string.format("entite  : %s | %s", ent:GetClass(), ent:GetModel() or "(sans modele)"))
		print("position locale du point touche : " .. tostring(ent:WorldToLocal(tr.HitPos)))
		print("bone touche : " .. tostring(tr.PhysicsBone) .. " | hitbox " .. tostring(tr.HitBox))

		for i, path in ipairs(ent:GetMaterials() or {}) do
			local sub = ent:GetSubMaterial(i - 1)
			local used = (sub ~= "" and sub) or path
			print(string.format("   slot %2d : %s%s%s", i - 1, used,
				sub ~= "" and " (submat)" or "",
				(used ~= "___error" and Material(used):IsError()) and "   <<< EN ERREUR" or ""))
		end
	end)
end

