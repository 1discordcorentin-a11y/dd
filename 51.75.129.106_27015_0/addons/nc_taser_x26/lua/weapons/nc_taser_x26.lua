-- oink.industries
-- lua source: addons/nc_taser_x26/lua/weapons/nc_taser_x26.lua
-- Taser X26 sur les modèles de « The Ultimate Taser » (Sgt.Val, Workshop 1729622779)
AddCSLuaFile()

local CONFIG = NcTaser.Config
local TEMPS_SURETE = 0.3
local TEMPS_RECHARGE = 1
local DEMI_CONTACT = Vector(4, 4, 4)
local CHUTE_SONDE = Vector(0, 0, 4096)

SWEP.PrintName = "Taser X26"
SWEP.Category = "NC - Police"
SWEP.Author = "NC (modèles : Sgt.Val)"
SWEP.Instructions = "Clic gauche : tirer / nouveau cycle de 5 s\nClic droit : sûreté (laser + écran)\n"
	.. "R : changer la cartouche\nF (ou touche lampe torche) : lampe LED"
SWEP.Spawnable = true
-- Les policiers le reçoivent par leur métier ; seul un admin peut le sortir du menu
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 2
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = false
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.ViewModel = "models/defcon/taser/c_taser.mdl"
SWEP.WorldModel = "models/defcon/taser/w_taser.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1 + CONFIG.CartouchesReserve
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "nc_taser_cartouche"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Arme")
	self:NetworkVar("Bool", 1, "Lampe")
	self:NetworkVar("Bool", 2, "Fils")
	self:NetworkVar("Bool", 3, "ArcAVide")
	self:NetworkVar("Float", 0, "FinCycle")
	self:NetworkVar("Float", 1, "TirTemps")
	self:NetworkVar("Entity", 0, "EntHaut")
	self:NetworkVar("Entity", 1, "EntBas")
	self:NetworkVar("Int", 0, "OsHaut")
	self:NetworkVar("Int", 1, "OsBas")
	self:NetworkVar("Int", 2, "Cycles")
	self:NetworkVar("Vector", 0, "PosHaut")
	self:NetworkVar("Vector", 1, "PosBas")
end

function SWEP:Initialize()
	self:SetHoldType("pistol")
	if CLIENT then NcTaser.Armes[self] = true end
end

function SWEP:Animer(activite)
	self:SendWeaponAnim(activite)
	local vm = self:GetOwner():GetViewModel()
	self.NcRetourRepos = CurTime() + (IsValid(vm) and vm:SequenceDuration() or 0.5)
end

function SWEP:Deploy()
	self:Animer(ACT_VM_DRAW)

	return true
end

function SWEP:EnCycle()
	return self:GetFinCycle() > CurTime()
end

function SWEP:ArreterCycle()
	if not self:EnCycle() then return end
	self:SetFinCycle(CurTime())
	self:SetNextPrimaryFire(CurTime() + TEMPS_SURETE)
	self:StopSound("NcTaser.Tir")
	self:StopSound("NcTaser.Cycle")
	self:StopSound("NcTaser.Arc")
	if SERVER and IsValid(self.NcCible) then NcTaser.ArreterCycle(self.NcCible) end
end

function SWEP:CouperFils()
	self:ArreterCycle()
	self:SetFils(false)
	self:SetArcAVide(false)
	self.NcCible = nil
end

function SWEP:Holster()
	self:CouperFils()
	if CLIENT then self:RemettreViewModel() end

	return true
end

function SWEP:OnRemove()
	if CLIENT then
		self:RemettreViewModel()
		self:EteindreLampe()
	end
end

function SWEP:OnDrop()
	self:CouperFils()
	self:SetArme(false)
	self:SetLampe(false)
end

local function osTouche(ent, tr)
	if ent:GetClass() == "prop_ragdoll" then return ent:TranslatePhysBoneToBone(tr.PhysicsBone) end
	if ent:IsPlayer() or ent:IsNPC() then return ent:GetHitBoxBone(tr.HitBox, ent:GetHitboxSet()) end
end

-- Trajet d'une sonde : {ent, os, pos, cible (joueur ou PNJ touché), distance}
local function lancerSonde(ply, baisse)
	local ang = ply:EyeAngles()
	ang.p = math.min(ang.p + baisse, 89)
	local depart = ply:GetShootPos()
	local tr = util.TraceLine({
		start = depart,
		endpos = depart + ang:Forward() * CONFIG.Portee,
		filter = ply,
		mask = MASK_SHOT,
	})
	local sonde = {distance = tr.Fraction * CONFIG.Portee}
	local ent = tr.Entity
	if not IsValid(ent) then
		local pos = tr.HitPos
		if not tr.Hit then
			pos = util.TraceLine({start = pos, endpos = pos - CHUTE_SONDE, mask = MASK_SOLID_BRUSHONLY}).HitPos
		end
		sonde.ent, sonde.os, sonde.pos = NULL, NcTaser.SUR_MONDE, pos

		return sonde
	end

	-- Le ragdoll d'un joueur déjà neutralisé renvoie au joueur (même modèle, mêmes os)
	local proprietaire = IsValid(ent.NcTaserCible) and ent.NcTaserCible or ent
	if proprietaire:IsPlayer() or proprietaire:IsNPC() then sonde.cible = proprietaire end
	sonde.ent = proprietaire
	local os = osTouche(ent, tr)
	local matrice = os and ent:GetBoneMatrix(os)
	if matrice then
		sonde.os = os
		sonde.pos = WorldToLocal(tr.HitPos, angle_zero, matrice:GetTranslation(), matrice:GetAngles())
	else
		sonde.os = NcTaser.SUR_ENTITE
		sonde.pos = ent:WorldToLocal(tr.HitPos)
	end

	return sonde
end

function SWEP:Tirer()
	local ply = self:GetOwner()
	self:TakePrimaryAmmo(1)
	self:Animer(ACT_VM_PRIMARYATTACK)
	ply:SetAnimation(PLAYER_ATTACK1)
	self:EmitSound("NcTaser.Tir")
	self:SetTirTemps(CurTime())
	self:SetCycles(1)
	self:SetArcAVide(false)
	-- Fils et positions des sondes partent ensemble du serveur (sinon le tireur voit les anciennes)
	if CLIENT then return end

	self:SetFils(true)
	ply:LagCompensation(true)
	local haut = lancerSonde(ply, 0)
	local bas = lancerSonde(ply, CONFIG.AngleSondeBas)
	ply:LagCompensation(false)
	self:SetEntHaut(haut.ent)
	self:SetOsHaut(haut.os)
	self:SetPosHaut(haut.pos)
	self:SetEntBas(bas.ent)
	self:SetOsBas(bas.os)
	self:SetPosBas(bas.pos)

	-- Les deux sondes doivent toucher la même personne pour fermer le circuit
	if not haut.cible or haut.cible ~= bas.cible then return end
	self.NcCible = haut.cible
	local vol = math.max(haut.distance, bas.distance) / CONFIG.VitesseSonde
	timer.Simple(vol, function()
		if not IsValid(self) or not self:GetFils() or not self:EnCycle() or not IsValid(self.NcCible) then return end
		NcTaser.Neutraliser(self.NcCible, self:GetFinCycle())
	end)
end

function SWEP:NouveauCycle()
	self:SetCycles(self:GetCycles() + 1)
	self:EmitSound("NcTaser.Cycle")
	if SERVER and IsValid(self.NcCible) then NcTaser.Neutraliser(self.NcCible, self:GetFinCycle()) end
end

-- Sans cartouche : arc électrique à l'avant (« spark test »), douloureux au contact
function SWEP:ArcAVide()
	self:SetArcAVide(true)
	self:EmitSound("NcTaser.Arc")
	if CLIENT then return end

	local ply = self:GetOwner()
	local depart = ply:GetShootPos()
	ply:LagCompensation(true)
	local tr = util.TraceHull({
		start = depart,
		endpos = depart + ply:GetAimVector() * CONFIG.ContactPortee,
		filter = ply,
		mins = -DEMI_CONTACT,
		maxs = DEMI_CONTACT,
		mask = MASK_SHOT_HULL,
	})
	ply:LagCompensation(false)
	local ent = tr.Entity
	if not IsValid(ent) then return end
	if IsValid(ent.NcTaserCible) then ent = ent.NcTaserCible end
	if ent:IsPlayer() or ent:IsNPC() then NcTaser.Contact(ent, ply) end
end

function SWEP:PrimaryAttack()
	local maintenant = CurTime()
	local cyclesEpuises = self:GetFils() and CONFIG.CyclesMax > 0 and self:GetCycles() >= CONFIG.CyclesMax
	if not self:GetArme() or cyclesEpuises then
		self:SetNextPrimaryFire(maintenant + TEMPS_SURETE)
		self:EmitSound("NcTaser.Vide")
		return
	end
	self:SetNextPrimaryFire(maintenant + CONFIG.DureeCycle)
	self:SetFinCycle(maintenant + CONFIG.DureeCycle)
	if self:GetFils() then
		self:NouveauCycle()
	elseif self:Clip1() > 0 then
		self:Tirer()
	else
		self:ArcAVide()
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + TEMPS_SURETE)
	local arme = not self:GetArme()
	self:SetArme(arme)
	self:EmitSound("NcTaser.Surete")
	if not arme then self:ArreterCycle() end
end

function SWEP:Reload()
	if self:EnCycle() or (self.NcProchaineRecharge or 0) > CurTime() then return end
	if not self:GetFils() and self:Clip1() > 0 then return end
	self.NcProchaineRecharge = CurTime() + TEMPS_RECHARGE
	self:CouperFils()
	if self:Ammo1() <= 0 then return end
	if self:DefaultReload(ACT_VM_RELOAD) then
		self:EmitSound("NcTaser.Cartouche")
		local vm = self:GetOwner():GetViewModel()
		self.NcRetourRepos = CurTime() + (IsValid(vm) and vm:SequenceDuration() or 1)
	end
end

function SWEP:FilsRompus()
	local ply = self:GetOwner()
	local limite = (CONFIG.Portee * CONFIG.RuptureFils) ^ 2
	local origine = ply:GetShootPos()
	local haut = NcTaser.PositionSonde(self:GetEntHaut(), self:GetOsHaut(), self:GetPosHaut())
	local bas = NcTaser.PositionSonde(self:GetEntBas(), self:GetOsBas(), self:GetPosBas())
	if not haut or not bas then return true end

	return origine:DistToSqr(haut) > limite or origine:DistToSqr(bas) > limite
end

function SWEP:Think()
	if self.NcRetourRepos and CurTime() >= self.NcRetourRepos then
		self.NcRetourRepos = nil
		self:SendWeaponAnim(ACT_VM_IDLE)
	end
	if self:GetArcAVide() and not self:EnCycle() then self:SetArcAVide(false) end
	if SERVER and self:GetFils() and self:FilsRompus() then
		self:CouperFils()
	end
end

if SERVER then return end

-- Fenêtre noire à l'arrière du modèle, dans le repère de l'os « bone_taser_body » (0,738 x 0,272 unité)
local ECRAN_POS = Vector(-0.003, 0.504, 1.549)
local ECRAN_ANGLE = Vector(-1, 0, 0):AngleEx(Vector(0, 0.896, 0.444))
local ECRAN_ECHELLE = 0.003
local DEMI_ECRAN_LARGEUR, DEMI_ECRAN_HAUTEUR = 122, 44
local COULEUR_ECRAN = Color(10, 12, 10, 255)
local COULEUR_CHIFFRES = Color(255, 40, 30)
local COULEUR_ETAT = Color(255, 255, 255, 180)
local OS_SONDES = {"bone_taser_dright", "bone_taser_dleft"}
local ECHELLE_CACHEE = Vector(0, 0, 0)
local ECHELLE_NORMALE = Vector(1, 1, 1)
local AVANCE_ARC = 1.6
local TOUCHE_LAMPE = string.upper(input.GetKeyName(CONFIG.ToucheLampe) or "?")

-- Index des os et attaches du viewmodel, cherchés une fois par modèle
local indexParModele = {}
local function indexVm(vm)
	local modele = vm:GetModel()
	local index = indexParModele[modele]
	if index then return index end
	index = {
		sondes = {vm:LookupBone(OS_SONDES[1]), vm:LookupBone(OS_SONDES[2])},
		corps = vm:LookupBone("bone_taser_body"),
		cartouche = vm:LookupBone("bone_taser_cartridge"),
		bouche = vm:LookupAttachment("attachment_muzzle"),
	}
	indexParModele[modele] = index

	return index
end

-- Position vue dans le viewmodel (champ de vision propre) -> point du monde affiché au même endroit
local function versMonde(pos, rapport)
	local oeil, angOeil = EyePos(), EyeAngles()
	local relatif = WorldToLocal(pos, angle_zero, oeil, angOeil)
	relatif.y = relatif.y * rapport
	relatif.z = relatif.z * rapport

	return (LocalToWorld(relatif, angle_zero, oeil, angOeil))
end

function SWEP:EteindreLampe()
	if IsValid(self.NcLampe) then self.NcLampe:Remove() end
	self.NcLampe = nil
end

function SWEP:RemettreViewModel()
	local ply = self:GetOwner()
	local vm = IsValid(ply) and ply.GetViewModel and ply:GetViewModel()
	self.NcSondesCachees = nil
	if not IsValid(vm) then return end
	-- Le viewmodel est partagé avec les autres armes : on remet les sondes à leur taille
	for _, nom in ipairs(OS_SONDES) do
		local os = vm:LookupBone(nom)
		if os then vm:ManipulateBoneScale(os, ECHELLE_NORMALE) end
	end
end

function SWEP:PreDrawViewModel(vm)
	local sondesParties = self:GetFils() or self:Clip1() <= 0
	if self.NcSondesCachees == sondesParties then return end
	self.NcSondesCachees = sondesParties
	for _, os in pairs(indexVm(vm).sondes) do
		vm:ManipulateBoneScale(os, sondesParties and ECHELLE_CACHEE or ECHELLE_NORMALE)
	end
end

function SWEP:DessinerEcran(vm, index)
	if not self:GetArme() then return end
	local corps = vm:GetBoneMatrix(index.corps or 0)
	if not corps then return end
	local pos, ang = LocalToWorld(ECRAN_POS, ECRAN_ANGLE, corps:GetTranslation(), corps:GetAngles())
	-- Arme retournée (rechargement) : l'écran n'est pas visible du tireur
	if ang:Up():Dot(EyePos() - pos) <= 0 then return end
	local texte = tostring(CONFIG.Batterie)
	if self:EnCycle() then texte = tostring(math.ceil(self:GetFinCycle() - CurTime())) end
	cam.IgnoreZ(true)
	cam.Start3D2D(pos, ang, ECRAN_ECHELLE)
		surface.SetDrawColor(COULEUR_ECRAN)
		surface.DrawRect(-DEMI_ECRAN_LARGEUR, -DEMI_ECRAN_HAUTEUR, DEMI_ECRAN_LARGEUR * 2, DEMI_ECRAN_HAUTEUR * 2)
		draw.SimpleText(texte, "NcTaser.Ecran", 0, 0, COULEUR_CHIFFRES, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
	cam.IgnoreZ(false)
end

function SWEP:PostDrawViewModel(vm)
	local vue = render.GetViewSetup()
	local fovVm = vue.fov_viewmodel or self.ViewModelFOV
	local rapport = math.tan(math.rad(vue.fov) / 2) / math.tan(math.rad(fovVm) / 2)
	local index = indexVm(vm)
	local points, electrodes = {}, {}
	local corps, cartouche = vm:GetBoneMatrix(index.corps or 0), vm:GetBoneMatrix(index.cartouche or 0)
	local axe = corps and cartouche and (cartouche:GetTranslation() - corps:GetTranslation()):GetNormalized()
		or EyeAngles():Forward()
	for i = 1, 2 do
		local os = index.sondes[i]
		local m = os and vm:GetBoneMatrix(os)
		if m then
			electrodes[i] = m:GetTranslation() + axe * AVANCE_ARC
			points[i] = versMonde(m:GetTranslation(), rapport)
		end
	end
	if self:GetArcAVide() and self:EnCycle() and electrodes[1] and electrodes[2] then
		cam.IgnoreZ(true)
		NcTaser.DessinerArc(electrodes[1], electrodes[2])
		cam.IgnoreZ(false)
	end
	local att = vm:GetAttachment(index.bouche or 0)
	if att and points[1] and points[2] then
		local haut, bas = points[1], points[2]
		if (haut - bas):Dot(EyeAngles():Up()) < 0 then haut, bas = bas, haut end
		local vue = self.NcVue or {}
		vue.haut, vue.bas, vue.bouche, vue.image = haut, bas, att.Pos, FrameNumber()
		self.NcVue = vue
	end
	self:DessinerEcran(vm, index)
end

function SWEP:DrawHUD()
	if NcTaser.EstNeutralise(LocalPlayer()) then return end
	local etat = self:GetArme() and "ARMÉ" or "SÛRETÉ"
	etat = etat .. "  •  LAMPE " .. (self:GetLampe() and "ON" or "OFF") .. " (" .. TOUCHE_LAMPE .. ")"
	if self:GetFils() then etat = etat .. "  •  FILS SORTIS (R : cartouche)" end
	draw.SimpleText(etat, "NcTaser.Hud", ScrW() * 0.5, ScrH() * 0.62, COULEUR_ETAT, TEXT_ALIGN_CENTER)
end

