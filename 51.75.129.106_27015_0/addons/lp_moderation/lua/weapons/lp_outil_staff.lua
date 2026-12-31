-- oink.industries
-- lua source: addons/lp_moderation/lua/weapons/lp_outil_staff.lua
--[[-------------------------------------------------------------------------
    lp_moderation : outil staff (arme du métier « Staff en service »)
      Joueur visé : clic gauche = fiche dans le panneau F6 · clic droit = geler / dégeler · R = libérer
      Entité visée : clic gauche = infos (propriétaire…) · clic droit deux fois = supprimer
    Les actions sont exécutées et revérifiées par le serveur (lp_moderation/sv_outil.lua).
    Le panneau d'aide en bas de l'écran dit ce que fait chaque touche sur la cible visée.
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName    = "Outil staff"
SWEP.Author       = "Liberty Paris"
SWEP.Category     = "Liberty Paris"
SWEP.Instructions = "Clic gauche : fiche / infos · Clic droit : geler / supprimer · R : libérer"
SWEP.Spawnable    = false
SWEP.AdminOnly    = true
SWEP.Slot         = 5
SWEP.SlotPos      = 3
SWEP.DrawAmmo     = false
SWEP.DrawCrosshair = true
SWEP.ViewModel    = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel   = "models/weapons/w_toolgun.mdl"
SWEP.UseHands     = true
SWEP.ViewModelFOV = 54
SWEP.Primary   = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local function vise(ply)
    local d = (LPMod and LPMod.Config and LPMod.Config.Service.OutilPortee) or 4000
    return util.TraceLine({ start = ply:EyePos(), endpos = ply:EyePos() + ply:GetAimVector() * d, filter = ply, mask = MASK_SHOT }).Entity
end

function SWEP:Initialize() self:SetHoldType("pistol") end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.4)
    local ply = self:GetOwner()
    if not IsValid(ply) or not LPMod then return end
    local e = vise(ply)
    if not IsValid(e) then return end
    if e:IsPlayer() then
        -- fiche du joueur : panneau F6 (le serveur vérifie les droits à la demande de fiche)
        if CLIENT and IsFirstTimePredicted() and LPMod.Panneau and LPMod.Panneau.OuvrirSur then LPMod.Panneau.OuvrirSur(e) end
    elseif SERVER and LPMod.Outil then
        LPMod.Outil.Infos(ply, e)
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.4)
    if CLIENT then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or not (LPMod and LPMod.Outil) then return end
    local e = vise(ply)
    if not IsValid(e) then return end
    if e:IsPlayer() then LPMod.Outil.Geler(ply, e) else LPMod.Outil.Supprimer(ply, e) end
end

function SWEP:Reload()
    if CLIENT then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or not ply:KeyPressed(IN_RELOAD) or not (LPMod and LPMod.Outil) then return end
    if (self.LPProchainR or 0) > CurTime() then return end
    self.LPProchainR = CurTime() + 0.6
    local e = vise(ply)
    if IsValid(e) and e:IsPlayer() then LPMod.Outil.Liberer(ply, e) end
end

if SERVER then return end

---------------------------------------------------------------- aide en bas de l'écran (client)
local P, L = {}, {}
local function polices(H)
    P.Titre = H.Police("LPOutilStaffT", 700, 14)
    P.Texte = H.Police("LPOutilStaffX", 600, 12)
    L.Titre, L.Texte = H.Hauteur(P.Titre), H.Hauteur(P.Texte)
end
hook.Add("LPHud_Echelle", "LPOutilStaff", function() if LPHud then polices(LPHud) end end)

local function proprio(e)
    if e.CPPIGetOwner then
        local ok, o = pcall(e.CPPIGetOwner, e)
        if ok and IsValid(o) and o:IsPlayer() then return o end
    end
    if e.Getowning_ent then local o = e:Getowning_ent() if IsValid(o) and o:IsPlayer() then return o end end
    return nil
end

function SWEP:DrawHUD()
    local H = LPHud
    local ply = LocalPlayer()
    if not H or not IsValid(ply) or not LPMod then return end
    if not P.Titre then polices(H) end
    local S, C = H.S, H.Config.Couleurs
    local titre, lignes
    if not LPMod.EnService(ply) then
        titre, lignes = "Outil staff inactif", { "Tu n'es pas en service." }
    else
        local e = vise(ply)
        if IsValid(e) and e:IsPlayer() then
            local gele = e:IsFrozen()
            titre = e:Nick() .. "  ·  " .. team.GetName(e:Team())
            lignes = { "Clic gauche : fiche staff", "Clic droit : " .. (gele and "dégeler" or "geler"), "R : libérer (menottes, serflex, reddition)" }
        elseif IsValid(e) and not e:IsWorld() then
            local o = proprio(e)
            titre = e:GetClass() .. (o and ("  ·  " .. o:Nick()) or "")
            lignes = { "Clic gauche : infos (propriétaire, modèle)", "Clic droit deux fois : supprimer" }
        else
            titre, lignes = "Outil staff", { "Vise un joueur ou un objet." }
        end
    end
    local w = H.Largeur(titre, P.Titre)
    for _, l in ipairs(lignes) do w = math.max(w, H.Largeur(l, P.Texte)) end
    w = w + S(32)
    local h = S(12) + L.Titre + S(6) + #lignes * (L.Texte + S(3)) + S(10)
    local x, y = ScrW() / 2 - w / 2, ScrH() - S(120) - h
    H.BoiteBord(x, y, w, h, S(12), C.Fond, C.Bord)
    H.Texte(titre, P.Titre, x + S(16), y + S(12), { 229, 72, 77 })
    local ly = y + S(12) + L.Titre + S(6)
    for _, l in ipairs(lignes) do
        H.Texte(l, P.Texte, x + S(16), ly, C.TexteGris)
        ly = ly + L.Texte + S(3)
    end
end

