-- oink.industries
-- lua source: addons/lp_police/lua/weapons/lp_belier.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : bélier de police (modèle maison lp_belier.mdl, pack lp_belier_contenu), 23/10
    Dotation de toute la police : Police nationale (tous grades), commissaires, RAID (remplace le door_ram de DarkRP).
    Clic gauche : un coup de bélier. Une porte cède au bout de Config.Belier.Coups coups rapprochés (RAID : CoupsRaid).
    Tout est décidé côté serveur (lp_police/sv_belier.lua) ; l'arme n'envoie rien d'autre que le clic.
    1re personne : le bélier est dessiné devant la caméra (mains hors champ) et part vers l'avant à chaque coup.
    3e personne : tenu à deux mains (posture « physgun »), geste de poussée envoyé par le serveur aux joueurs proches.
    Sans le pack de contenu : l'arme fonctionne, rien n'est dessiné en main.
---------------------------------------------------------------------------]]
AddCSLuaFile()

local function cfg() return LPPolice and LPPolice.Config and LPPolice.Config.Belier end

SWEP.PrintName = "Bélier"
SWEP.Author = "Liberty Paris"
SWEP.Category = "Liberty Paris"
SWEP.Purpose = "Enfoncer une porte verrouillée."
SWEP.Instructions = "Clic gauche : frapper (plusieurs coups pour enfoncer une porte)"
SWEP.Spawnable = true          -- menu Q (Armes > Liberty Paris), admins seulement : pour tester
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
local MODELE = "models/libertyparis/police/lp_belier.mdl"
SWEP.ViewModel = "models/weapons/c_arms.mdl"   -- modèle d'animation invisible : seul le bélier est dessiné
SWEP.WorldModel = util.IsValidModel(MODELE) and MODELE or ""
SWEP.UseHands = false
SWEP.ViewModelFOV = 62
SWEP.AutoSwitchTo = false
SWEP.Weight = 0

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:Initialize() self:SetHoldType("physgun") end
function SWEP:ShouldDropOnDie() return false end
function SWEP:Reload() end
function SWEP:SecondaryAttack() end

function SWEP:PrimaryAttack()
    local c = cfg()
    if not c then return end
    self:SetNextPrimaryFire(CurTime() + c.Cadence)
    if CLIENT and IsFirstTimePredicted() then self.LPCoup = CurTime() end
    if SERVER then
        local own = self:GetOwner()
        if IsValid(own) and LPPolice.Belier and LPPolice.Belier.Frapper then LPPolice.Belier.Frapper(own) end
    end
end

if SERVER then return end

---------------------------------------------------------------- bélier de DarkRP caché du menu Q (retiré côté serveur)
local function cacherDoorRam()
    local c = cfg()
    if c and c.RetirerDoorRam == false then return end
    local t = weapons.GetStored("door_ram")
    if t then t.Spawnable = false end
end
hook.Add("Initialize", "LPPolice.SansDoorRam", function() cacherDoorRam() end)
hook.Add("InitPostEntity", "LPPolice.SansDoorRam", function() cacherDoorRam() end)

---------------------------------------------------------------- geste en 3e personne (envoyé par le serveur)
local GESTE = ACT_GMOD_GESTURE_MELEE_SHOVE_2HAND or ACT_GMOD_GESTURE_ITEM_THROW
net.Receive("LPPolice.BelierGeste", function()
    local ply = net.ReadEntity()
    if IsValid(ply) and ply:IsPlayer() then ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, GESTE, true) end
end)

---------------------------------------------------------------- modèle
local function modele(self, cle)
    local c = cfg()
    local chemin = c and c.Modele or MODELE
    if IsValid(self[cle]) then return self[cle] end
    if not util.IsValidModel(chemin) then return end
    local e = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return end
    e:SetNoDraw(true)
    self[cle] = e
    return e
end
local function placer(e, r, pos, ang, flags)
    local p, a = LocalToWorld(r.Pos, r.Ang, pos, ang)
    e:SetModelScale(r.Echelle or 1, 0)
    e:SetPos(p)
    e:SetAngles(a)
    e:SetupBones()
    e:DrawModel(flags)
end

-- 3e personne : main droite (attache « anim_attachment_RH », sinon os de la main), axe du bélier = regard
function SWEP:DrawWorldModel(flags)
    local ply = self:GetOwner()
    if not IsValid(ply) then if self.WorldModel ~= "" then self:DrawModel(flags) end return end
    local c = cfg()
    local e = modele(self, "LPModeleMain")
    if not c or not e then return end
    local id = ply:LookupAttachment("anim_attachment_RH")
    local att = id and id > 0 and ply:GetAttachment(id)
    local pos = att and att.Pos
    if not pos then
        local idOs = ply:LookupBone("ValveBiped.Bip01_R_Hand")
        local m = idOs and ply:GetBoneMatrix(idOs)
        pos = m and m:GetTranslation()
    end
    if not pos then return end
    placer(e, c.EnMain, pos, Angle(0, ply:EyeAngles().y, 0), flags)
end

-- 1re personne : devant la caméra, élan vers l'avant pendant 0,35 s après chaque coup, léger balancement à la marche
local function elan(t)
    if not t then return 0 end
    local k = (CurTime() - t) / 0.35
    if k < 0 or k > 1 then return 0 end
    return math.sin(k * math.pi)
end
function SWEP:ViewModelDrawn(vm)
    local c = cfg()
    local e = modele(self, "LPModeleVue")
    if not c or not e then return end
    local ply = self:GetOwner()
    local pos, ang = EyePos(), EyeAngles()
    local v = IsValid(ply) and ply:GetVelocity():Length2D() or 0
    local balance = math.min(v / 200, 1) * math.sin(CurTime() * 9) * 0.6
    local r = c.Vue
    local avance = elan(self.LPCoup) * (c.Elan or 7)
    local p, a = LocalToWorld(r.Pos + Vector(avance, 0, balance), r.Ang, pos, ang)
    e:SetModelScale(r.Echelle or 1, 0)
    e:SetPos(p)
    e:SetAngles(a)
    e:SetupBones()
    e:DrawModel()
end

local function nettoyer(self)
    if IsValid(self.LPModeleMain) then self.LPModeleMain:Remove() end
    if IsValid(self.LPModeleVue) then self.LPModeleVue:Remove() end
end
function SWEP:Holster() return true end
function SWEP:OnRemove() nettoyer(self) end

