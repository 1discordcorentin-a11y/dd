-- oink.industries
-- lua source: addons/lp_police/lua/weapons/lp_menottes/shared.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : menottes (objet des agents en service)
    Actions directes selon ce qui est visé (aides affichées à côté du viseur) :
      personne libre    : clic gauche = menotter (2 s, de dos ou mains vides)
      personne menottée : E = escorter (aussi sans les menottes en main), clic droit = retirer, R = fouiller
      en escorte        : E sur lui = lâcher, clic droit sur un véhicule = l'y installer
      véhicule avec un menotté : clic droit = sortir le suspect
    Modèles : Workshop « Realistic Handcuffs Content » (761228248), à garder dans la collection.
    Tout est revérifié côté serveur (lp_police/sv_menottes.lua).
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName = "Menottes"
SWEP.Author = "Liberty Paris"
SWEP.Instructions = "Vise une personne ou un véhicule : les actions possibles s'affichent à côté du viseur"
SWEP.Category = "Liberty Paris"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 4
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/tobadforyou/c_hand_cuffs.mdl"
SWEP.WorldModel = "models/tobadforyou/handcuffs.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
-- ne pas basculer automatiquement sur les menottes quand on les reçoit (prise de service : on garde les mains)
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = true
SWEP.Weight = 0

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

local function cfg() return LPPolice and LPPolice.Config and LPPolice.Config.Menottes end

function SWEP:Initialize() self:SetHoldType("slam") end

-- joue une animation du modèle si elle existe (le modèle peut ne pas toutes les avoir)
function SWEP:Anim(act)
    local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
    if IsValid(vm) and vm:SelectWeightedSequence(act) >= 0 then
        self:SendWeaponAnim(act)
        self.RetourRepos = CurTime() + vm:SequenceDuration()
    end
end

function SWEP:Deploy()
    self:Anim(ACT_VM_DRAW)
    return true
end

function SWEP:Think()
    if self.RetourRepos and CurTime() >= self.RetourRepos then
        self.RetourRepos = nil
        self:Anim(ACT_VM_IDLE)
    end
end

---------------------------------------------------------------- contexte : ce que vise l'agent
-- Calculé à l'identique sur le client (aides à l'écran) et sur le serveur (actions, seul juge).
local PORTEE_JOUEUR, PORTEE_VEHICULE = 110, 230
function SWEP:Contexte()
    local ply = self:GetOwner()
    if not IsValid(ply) then return {} end
    local c = cfg()
    local ctx = { escorte = LPPolice.Escorte and LPPolice.Escorte(ply) or nil }
    local depart, dir = ply:GetShootPos(), ply:GetAimVector()
    local tr = util.TraceHull({
        start = depart, endpos = depart + dir * PORTEE_JOUEUR, filter = ply,
        mins = Vector(-5, -5, -5), maxs = Vector(5, 5, 5), mask = MASK_SHOT_HULL,
    })
    local e = tr.Entity
    if IsValid(e) and e:IsPlayer() and e:Alive() then
        ctx.joueur = e
        ctx.menotte = LPPolice.EstMenottePolice(e)
        ctx.serflex = LPPolice.EstSerflex(e)
        ctx.distance = depart:Distance(tr.HitPos)
        ctx.aPortee = ctx.menotte or ctx.distance <= ((c and c.Distance) or 90)
    end
    -- véhicule visé (la personne escortée ne bloque pas la visée)
    local trV = util.TraceLine({
        start = depart, endpos = depart + dir * PORTEE_VEHICULE,
        filter = { ply, ctx.escorte }, mask = MASK_SHOT,
    })
    local v = trV.Entity
    if IsValid(v) and not v:IsPlayer() then
        if not LPPolice.EstVehicule(v) and IsValid(v:GetParent()) and LPPolice.EstVehicule(v:GetParent()) then v = v:GetParent() end
        if LPPolice.EstVehicule(v) then
            ctx.vehicule = v
            ctx.passager = LPPolice.PassagerMenotte(v)
        end
    end
    return ctx
end

-- actions possibles dans ce contexte : { gauche, droite, recharger } → { id, texte }
function SWEP:Actions(ctx)
    local a = {}
    local j = ctx.joueur
    if ctx.escorte then
        -- en escorte : E sur lui le lâche, clic droit sur un véhicule l'y installe
        if ctx.vehicule then a.droite = { "vehicule", "Installer dans le véhicule" } end
        if j == ctx.escorte then
            a.utiliser = { "lacher", "Lâcher" }
            a.recharger = { "fouiller", "Fouiller" }
            if not a.droite then a.droite = { "retirer", "Retirer les menottes" } end
        end
        return a
    end
    if j and ctx.serflex then
        return a   -- otage aux serflex : on les coupe avec G (« Couper les serflex »), pas avec les menottes
    end
    if j and ctx.menotte then
        a.utiliser = { "escorter", "Escorter" }   -- touche E (sv_menottes.lua, KeyPress)
        a.droite = { "retirer", "Retirer les menottes" }
        a.recharger = { "fouiller", "Fouiller" }
    elseif j and ctx.aPortee and not j:InVehicle() then
        a.gauche = { "menotter", "Menotter" }
    elseif ctx.vehicule and ctx.passager then
        a.droite = { "sortir", "Sortir le suspect" }
    end
    return a
end

function SWEP:Executer(id, ctx)
    local ply = self:GetOwner()
    local M = LPPolice.Menottes
    if not LPPolice.EstAgent(ply) or LPPolice.EstMenotte(ply) then return end
    if id == "menotter" then
        if ply:GetNW2Float("LPPol_Menottage", 0) > 0 then return end
        M.Commencer(ply, ctx.joueur, self)
    elseif id == "escorter" or id == "lacher" then
        local cible = id == "lacher" and ctx.escorte or ctx.joueur
        if IsValid(cible) then M.BasculerEscorte(ply, cible) end
    elseif id == "retirer" then
        M.Retirer(ctx.joueur, ply, "retirées par un agent")
    elseif id == "fouiller" then
        LPPolice.Fouille.Ouvrir(ply, ctx.joueur)
    elseif id == "vehicule" then
        M.MettreEnVehicule(ply, ctx.escorte, ctx.vehicule)
    elseif id == "sortir" then
        M.SortirDuVehicule(ply, ctx.passager)
    end
end

function SWEP:Bouton(cle)
    local ctx = self:Contexte()
    local act = self:Actions(ctx)[cle]
    if not act then return false end
    if act[1] == "menotter" then
        self:Anim(ACT_VM_PRIMARYATTACK)
        self:GetOwner():SetAnimation(PLAYER_ATTACK1)
    end
    if SERVER then self:Executer(act[1], ctx) end
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.6)
    self:SetNextSecondaryFire(CurTime() + 0.6)
    self:Bouton("gauche")
end

function SWEP:SecondaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.6)
    self:SetNextSecondaryFire(CurTime() + 0.6)
    self:Bouton("droite")
end

function SWEP:Reload()
    if (self.ProchainR or 0) > CurTime() then return end
    self.ProchainR = CurTime() + 1
    self:Bouton("recharger")
end

---------------------------------------------------------------- menottes dans la main en vue 3e personne (client)
-- Le modèle du Workshop est un objet simple, sans attache de main : sans ce code, le moteur le pose
-- à l'origine du joueur (au niveau des fesses). On le dessine nous-mêmes dans la main droite.
-- Réglage : Config.Menottes.EnMain ; essai en direct : lp_police_menottes_main x y z pitch yaw roll [échelle]
if CLIENT then
    local MAIN = "ValveBiped.Bip01_R_Hand"
    function SWEP:DrawWorldModel(flags)
        local ply = self:GetOwner()
        if not IsValid(ply) then self:DrawModel(flags) return end   -- au sol : dessin normal
        local c = cfg()
        local r = c and c.EnMain
        local idMain = ply:LookupBone(MAIN)
        local m = idMain and ply:GetBoneMatrix(idMain)
        if not r or not m then return end
        if not IsValid(self.LPModeleMain) then
            if not util.IsValidModel(self.WorldModel) then return end
            self.LPModeleMain = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
            if not IsValid(self.LPModeleMain) then return end
            self.LPModeleMain:SetNoDraw(true)
        end
        local pos, ang = LocalToWorld(r.Pos, r.Ang, m:GetTranslation(), m:GetAngles())
        local e = self.LPModeleMain
        e:SetModelScale(r.Echelle or 1, 0)
        e:SetPos(pos)
        e:SetAngles(ang)
        e:SetupBones()
        e:DrawModel(flags)
    end
    function SWEP:OnRemove()
        if IsValid(self.LPModeleMain) then self.LPModeleMain:Remove() end
    end
    function SWEP:Holster()
        if IsValid(self.LPModeleMain) then self.LPModeleMain:Remove() end
        return true
    end
end

---------------------------------------------------------------- aides à l'écran (client)
if CLIENT then
    local TOUCHES = { gauche = "Clic gauche", utiliser = "E", droite = "Clic droit", recharger = "R" }
    local ORDRE = { "gauche", "utiliser", "droite", "recharger" }
    local fondu = 0
    function SWEP:DrawHUD()
        local H, U = LPHud, LPPolice.UI
        if not H or not U then return end
        local ctx = self:Contexte()
        local a = self:Actions(ctx)
        local lignes = {}
        for _, k in ipairs(ORDRE) do if a[k] then lignes[#lignes + 1] = { TOUCHES[k], a[k][2] } end end
        fondu = U.Approche(fondu, #lignes > 0 and 1 or 0, 12)
        if fondu < 0.02 or #lignes == 0 then return end
        local S, P, LH, C = U.S, U.P, U.LH, U.C
        local al = 255 * fondu
        local titre
        if ctx.joueur then
            titre = H.NomVisible(ctx.joueur) .. (ctx.menotte and (ctx.escorte == ctx.joueur and " · escorté" or " · menotté") or "")
        elseif ctx.vehicule then
            titre = ctx.passager and ("Véhicule · " .. H.NomVisible(ctx.passager)) or "Véhicule"
        elseif ctx.escorte then
            titre = "Escorte : " .. H.NomVisible(ctx.escorte)
        end
        local x, y = ScrW() / 2 + S(34), ScrH() / 2 + S(14)
        if titre then
            H.Texte(titre, P.Gras, x, y, C.Texte, al)
            y = y + LH.Gras + S(6)
        end
        for _, l in ipairs(lignes) do
            local kw = H.Largeur(l[1], P.Label) + S(14)
            local h = S(22)
            H.Boite(x, y, kw, h, S(6), C.Blanc, 235 * fondu)
            H.Texte(l[1], P.Label, x + kw / 2, y + (h - LH.Label) / 2, { 17, 17, 17 }, al, 1)
            H.Texte(l[2], P.Texte, x + kw + S(8), y + (h - LH.Texte) / 2, C.Texte, al)
            y = y + h + S(5)
        end
    end
end

