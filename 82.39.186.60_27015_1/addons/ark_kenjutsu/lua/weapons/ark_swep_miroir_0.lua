-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_miroir.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LE MIROIR DU SOUVERAIN (kenjutsu/miroir) : un artefact porte a sa place de repos (ceinture par defaut, reglable au
-- gizmo), tenu au bras gauche une fois degaine.
--   degainer          il se defait de sa place dans le sable et se forme au bras gauche ; pret une fois forme
--   en main           resistance aux degats (resistance_main, sh_miroir.lua / sv_damage.lua)
--   clic gauche       coups de bouclier (comboAnims de son entree ARK_SWORD_CONFIG) ; en garde : poussee du bouclier
--   clic droit tenu   la garde (sv_miroir.lua), sauf quand un slot de technique est selectionne ou en course de chakra
--   E                 en garde : Couronne Imperiale ; sinon, pierres pleines : Sable Reflechi (sv_sword_core -> sv_miroir)
--   ranger            il se defait au bras et se reforme a sa place
-- Le bouclier est dessine par cl_miroir.lua (repos, transitions, main), pas par le modele de l'arme.
AddCSLuaFile()

SWEP.Base = "ark_swep_base_kenjutsu"
SWEP.ArkClassicKenjutsu = false
SWEP.PrintName = "Miroir du Souverain"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_miroir_souverain/arkaia_miroir_souverain.mdl"
SWEP.Spawnable = false
SWEP.IsArkKenjutsu = true
SWEP.Damage = 40

local function MI() return ARK_MIROIR end

-- les coups de bouclier : degats et vitesse de chacun au panel (bouclierN_mult, bouclierN_vitesse), recopies dans
-- comboAnims juste avant le coup, la ou le M1 commun (HandleAttack) les lit
local COUPS_PANEL = { { "bouclier1_mult", "bouclier1_vitesse" }, { "bouclier2_mult", "bouclier2_vitesse" } }
local function CoupsDuPanel(M)
    local cfg = M.Cfg and M.Cfg()
    local ca = cfg and cfg.comboAnims
    if not istable(ca) then return end
    for i, cles in ipairs(COUPS_PANEL) do
        local e = ca[i]
        if istable(e) then
            e.dmgMult = tonumber(cfg[cles[1]]) or e.dmgMult
            e.speed = tonumber(cfg[cles[2]]) or e.speed
        end
    end
end

function SWEP:PrimaryAttack()
    local ply, M = self:GetOwner(), MI()
    if not IsValid(ply) or not M then return end
    if not M.Pret(ply) then return end
    -- garde levee : le clic gauche pousse avec le bouclier (repousse au contact, coute de la jauge)
    if ply:GetNWBool("ArkMiroirGarde", false) then
        if SERVER and M.Poussee then M.Poussee(ply) end
        return
    end
    local avant = self.NextAttack
    CoupsDuPanel(M)
    self.BaseClass.PrimaryAttack(self)
    if SERVER and self.NextAttack ~= avant then
        ply:EmitSound(M.SON .. "coup_" .. math.random(1, 2) .. ".wav", 78, 100 + math.random(-5, 5), 0.9)
    end
end

-- clic droit tenu : la garde, sauf quand un slot de technique est selectionne (le clic droit le lance alors)
function SWEP:SecondaryAttack()
    local ply, M = self:GetOwner(), MI()
    if not IsValid(ply) or not M then return end
    if ply:GetNWInt("Ark_SelectedSlot", 0) ~= 0 or M.CourseChakra(ply) then return end
    if not ply:GetNWBool("InKenjutsu", false) or self:ArkPorteurEntrave(ply) then return end
    if SERVER and M.Garde then M.Garde(ply, self, true) end
end

-- posture : bouclier leve pendant la garde, sinon celle de l'arme (resolue a Initialize). Deux affectations de
-- champ par image, aucune allocation (sh_movement_anims.lua les lit a chaque image).
function SWEP:Think()
    self.BaseClass.Think(self)
    local ply, M = self:GetOwner(), MI()
    if not IsValid(ply) or not M then return end
    if self.ArkMiroirIdle == nil then
        self.ArkMiroirIdle = self.ArkStanceIdle or false
        self.ArkMiroirWalk = self.ArkStanceWalk or false
    end
    if ply:GetNWBool("ArkMiroirGarde", false) then
        self.ArkStanceIdle = M.POSTURE_GARDE
        self.ArkStanceWalk = M.POSTURE_GARDE_MARCHE or self.ArkMiroirWalk or nil
    else
        self.ArkStanceIdle = M.POSTURE_REPOS or self.ArkMiroirIdle or nil
        self.ArkStanceWalk = self.ArkMiroirWalk or nil
    end
end

-- degainer / ranger : aucun geste du corps, le bouclier se forme et se defait dans le sable (cl_miroir.lua). Les
-- instants partent aux clients (ArkMiroir_Sortie / _Range) pour que tout le monde voie la meme apparition.
function SWEP:Deploy()
    local ply, M = self:GetOwner(), MI()
    if SERVER and IsValid(ply) and M then
        ply:SetNWFloat("ArkMiroir_Sortie", CurTime())
        ply:SetNWFloat("ArkMiroir_Range", 0)
        ply:EmitSound(M.SON .. "sortie.wav", 75, 100, 0.9)
    end
    return self.BaseClass.Deploy(self)
end

function SWEP:Holster()
    local ply, M = self:GetOwner(), MI()
    if SERVER and IsValid(ply) and M then
        if M.Garde then M.Garde(ply, self, false) end
        ply:SetNWFloat("ArkMiroir_Range", CurTime())
        ply:EmitSound(M.SON .. "rangement.wav", 72, 100, 0.8)
    end
    return self.BaseClass.Holster(self)
end

if CLIENT then
    -- le bouclier est dessine par cl_miroir.lua (PostPlayerDraw) ou qu'il soit : rien ici
    function SWEP:DrawWorldModel() end
    function SWEP:DrawWorldModelTranslucent() end
    function SWEP:OnRemove()
        local o = self:GetOwner()
        if IsValid(self.ArkMiroirCSM) then self.ArkMiroirCSM:Remove() end
        if IsValid(o) and not o:Alive() and ARK_MIROIR and ARK_MIROIR.LibererModeles then ARK_MIROIR.LibererModeles(o) end
    end
end

