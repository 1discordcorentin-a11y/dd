-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/45-sac-banque.lua






















KAVEN.SacBanque = KAVEN.SacBanque or {}
local S = KAVEN.SacBanque

S.Classe = "kvn_sac_banque"
S.Modele = "models/player/spike/bag.mdl"
S.Repli = "models/props_c17/suitcase001a.mdl"
S.Duree = 900

local ENT = {}
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Sac de billets"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Montant")
end

if SERVER then
	function ENT:Initialize()
		self:SetModel(util.IsValidModel(S.Modele) and S.Modele or S.Repli)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)

		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:Wake() end
		self.KvnFin = CurTime() + S.Duree
	end

	function ENT:OnTakeDamage() end

	function ENT:Think()
		if CurTime() >= (self.KvnFin or math.huge) and not self.KvnPris then
			self.KvnPris = true
			MsgN(string.format("[KAVEN] sac de la banque oublie : %d $ rendus a la banque", self:GetMontant()))
			self:Remove()
			return
		end
		self:NextThink(CurTime() + 5)
		return true
	end

	local function saisit(ply)
		return (ply.isCP and ply:isCP()) or (TEAM_STAFF ~= nil and ply:Team() == TEAM_STAFF)
	end

	local function dire(ply, texte)
		if DarkRP and DarkRP.notify then DarkRP.notify(ply, 0, 7, texte) end
	end

	function ENT:Use(ply)
		if self.KvnPris or not (IsValid(ply) and ply:IsPlayer() and ply:Alive()) then return end
		self.KvnPris = true
		local montant = math.max(0, self:GetMontant())
		self:Remove()
		local prix = DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(montant) or (montant .. " $")
		if saisit(ply) then
			dire(ply, "Butin saisi : " .. prix .. " rendus à la banque.")
			MsgN(string.format("[KAVEN] sac de la banque saisi par %s (%s) : %d $ rendus a la banque", ply:Nick(), ply:SteamID64(), montant))
			hook.Run("KavenSacBanque", ply, montant, true)
			return
		end
		if montant > 0 and ply.addMoney then
			local L = KAVEN.Ledger
			if L and L.Motif then L.Motif("braquage") end
			ply:addMoney(montant)
		end
		dire(ply, "Tu as pris le sac : " .. prix .. ".")
		MsgN(string.format("[KAVEN] sac de la banque pris par %s (%s) : %d $", ply:Nick(), ply:SteamID64(), montant))
		hook.Run("KavenSacBanque", ply, montant, false)
	end


	function S.Poser(coffre, montant, braqueur)
		montant = math.floor(tonumber(montant) or 0)
		if montant <= 0 or not IsValid(coffre) then return end
		local centre = coffre:WorldSpaceCenter()
		local dir = IsValid(braqueur) and (braqueur:GetPos() - centre) or coffre:GetForward()
		dir.z = 0
		if dir:LengthSqr() < 1 then dir = coffre:GetForward() dir.z = 0 end
		dir:Normalize()

		local tr = util.TraceLine({ start = centre, endpos = centre + dir * 70, filter = coffre, mask = MASK_SOLID_BRUSHONLY })
		local pos = tr.Hit and (tr.HitPos - dir * 16) or tr.HitPos
		local sol = util.TraceLine({ start = pos, endpos = pos - Vector(0, 0, 200), filter = coffre, mask = MASK_SOLID_BRUSHONLY })

		local origine = KvnMairie and KvnMairie.Config and KvnMairie.Config.OrigineBanque
		local sac = origine and KvnMairie.RamasserSac and scripted_ents.GetStored("kvn_mairie_sac_sol") and ents.Create("kvn_mairie_sac_sol")
		if not IsValid(sac) then
			origine = nil
			sac = ents.Create(S.Classe)
		end
		if not IsValid(sac) then

			if IsValid(braqueur) and braqueur.addMoney then
				local L = KAVEN.Ledger
				if L and L.Motif then L.Motif("braquage") end
				braqueur:addMoney(montant)
				if L and L.MotifAttendu == "braquage" then L.MotifAttendu = nil end
			end
			return
		end
		sac:SetPos(sol.HitPos + Vector(0, 0, 12))
		sac:SetAngles(Angle(0, math.random(0, 359), 0))
		sac:Spawn()
		sac:SetMontant(montant)
		local prix = DarkRP.formatMoney and DarkRP.formatMoney(montant) or montant
		if origine then
			sac:SetOrigine(origine)
			sac.KvnPresenceA = os.time()
			MsgN(string.format("[KAVEN] sac de la banque pose devant le coffre : %d (%s)", montant,
				IsValid(braqueur) and braqueur:SteamID64() or "sans braqueur"))
			if IsValid(braqueur) then

				local euros = KvnMairie.Euros and KvnMairie.Euros(montant) or prix
				dire(braqueur, "Le butin (" .. euros .. ") est sorti du coffre dans un sac. Prends-le (E) et apporte-le au receleur du port, avant la police !")
			end
		elseif IsValid(braqueur) then
			dire(braqueur, "Le butin (" .. prix .. ") est sorti du coffre dans un sac. Va le prendre (E) avant la police !")
		end
		return sac
	end


	hook.Add("PhysgunPickup", "kaven_sac_banque", function(_, ent)
		if IsValid(ent) and ent:GetClass() == S.Classe then return false end
	end)
	hook.Add("GravGunPickupAllowed", "kaven_sac_banque", function(_, ent)
		if IsValid(ent) and ent:GetClass() == S.Classe then return false end
	end)
	hook.Add("CanTool", "kaven_sac_banque", function(_, tr)
		if tr and IsValid(tr.Entity) and tr.Entity:GetClass() == S.Classe then return false end
	end)
end

if CLIENT then
	surface.CreateFont("KvnSacBanque.Titre", { font = "Kaven Titre", size = 34, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnSacBanque.Texte", { font = "Fredoka", size = 26, weight = 600, antialias = true, extended = true })
	local OR, ENCRE, CRAIE = Color(255, 209, 102), Color(6, 24, 30, 220), Color(244, 247, 243)

	function ENT:Draw()
		self:DrawModel()
		local oeil = EyePos()
		local pos = self:GetPos() + Vector(0, 0, 26)
		if oeil:DistToSqr(pos) > 400 * 400 then return end
		local ang = EyeAngles()
		ang = Angle(0, ang.y - 90, 90)
		cam.Start3D2D(pos, ang, 0.08)
			draw.RoundedBox(14, -150, -52, 300, 104, ENCRE)
			draw.SimpleText("SAC DE BILLETS", "KvnSacBanque.Titre", 0, -24, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			local m = self:GetMontant()
			if self.KvnMontantVu ~= m then
				self.KvnMontantVu = m
				self.KvnTexte = (DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(m) or tostring(m)) .. "  ·  E pour prendre"
			end
			draw.SimpleText(self.KvnTexte, "KvnSacBanque.Texte", 0, 18, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end

scripted_ents.Register(ENT, S.Classe)

