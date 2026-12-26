-- oink.industries
-- lua source: addons/lbdh_clerge/lua/weapons/weapon_lbdh_benediction.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · Bénédiction
    ---------------------------------------------------------------------------
    Clic gauche : bénir le fidèle visé. S'il agonise (lbdh_blessures), c'est
                  l'extrême-onction : quelques dizaines de secondes de plus
                  pour qu'un médecin arrive.
    Clic droit  : bénir l'assemblée (formule latine sous-titrée).
    R           : se signer (geste RP).

    Tout est décidé côté serveur (sv_sacrements.lua) ; l'arme vise et joue le
    geste. En vue subjective : la main se lève (séquence seq_admire de c_arms).
-----------------------------------------------------------------------------]]

AddCSLuaFile()

SWEP.PrintName      = "Bénédiction"
SWEP.Author         = "LBDH"
SWEP.Purpose        = "Bénir, donner l'extrême-onction aux mourants."
SWEP.Instructions   = "Clic gauche : bénir / extrême-onction · Clic droit : bénir l'assemblée · R : se signer"
SWEP.Category       = "LBDH - Clergé"

SWEP.Spawnable      = true
SWEP.AdminOnly      = true

SWEP.Slot           = 1
SWEP.SlotPos        = 5
SWEP.Weight         = 1
SWEP.AutoSwitchTo   = false
SWEP.AutoSwitchFrom = false
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = true

SWEP.HoldType       = "normal"
SWEP.ViewModel      = "models/weapons/c_arms.mdl"
SWEP.WorldModel     = ""
SWEP.UseHands       = true
SWEP.ViewModelFOV   = 60

SWEP.Primary.ClipSize     = -1
SWEP.Primary.DefaultClip  = -1
SWEP.Primary.Automatic    = false
SWEP.Primary.Ammo         = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    self.GesteFin = 0
    return true
end

-- La main se lève : séquence « seq_admire » des mains de base (c_arms).
function SWEP:Geste()
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:IsPlayer() then return end

    local vm = owner:GetViewModel()
    if not IsValid(vm) then return end

    local seq = vm:LookupSequence("seq_admire")
    if seq and seq >= 0 then
        vm:SendViewModelMatchingSequence(seq)
        vm:SetPlaybackRate(1.4)
        self.GesteFin = CurTime() + vm:SequenceDuration(seq) / 1.4
    end
end

local function cibleVisee(owner, portee)
    local depart = owner:GetShootPos()
    local tr = util.TraceHull({
        start = depart,
        endpos = depart + owner:GetAimVector() * portee,
        filter = owner,
        mins = Vector(-6, -6, -6),
        maxs = Vector(6, 6, 6),
        mask = MASK_SHOT_HULL,
    })
    return tr.Entity
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1)
    self:Geste()

    if not SERVER then return end

    local L = LBDH_Clerge
    local owner = self:GetOwner()
    local cible = cibleVisee(owner, L.Config.Benediction.Portee + 20)

    if IsValid(cible) and cible:IsPlayer() then
        if L.Sacrements.EnAgonie(cible) then
            L.Sacrements.Onction(owner, cible)
        else
            L.Sacrements.Benir(owner, cible)
        end
    elseif L.PrendreDelai(owner, "benir_vise", 3) then
        L.Notifier(owner, "Visez un fidèle, tout près de vous.")
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 1.5)
    self:Geste()

    if SERVER then LBDH_Clerge.Sacrements.BenirZone(self:GetOwner()) end
end

function SWEP:Reload()
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:KeyPressed(IN_RELOAD) then return end
    if (self.ProchainSigne or 0) > CurTime() then return end
    self.ProchainSigne = CurTime() + 3

    self:Geste()
    if SERVER then
        local L = LBDH_Clerge
        L.Geste(owner, "se signe", 500)
        L.Poser(owner, "signe")
        L.SousTitres(L.JoueursProches(owner:GetPos(), 300), "Signe de croix", owner:Nick(), "", {
            { la = "In nomine Patris, et Filii, et Spiritus Sancti. Amen.",
              fr = "Au nom du Père, et du Fils, et du Saint-Esprit. Ainsi soit-il.", voix = "sacr/signe" },
        }, false, { ent = owner, lieu = L.LieuVoix(owner:GetPos()) })
    end
end

if not CLIENT then return end

-- Mains cachées au repos, visibles le temps du geste.
function SWEP:PreDrawViewModel(vm)
    if (self.GesteFin or 0) < CurTime() then return true end
end

function SWEP:DrawHUD()
    local L = LBDH_Clerge
    if not L or not L.UI then return end

    local owner = LocalPlayer()
    local cible = cibleVisee(owner, L.Config.Benediction.Portee + 20)
    if not IsValid(cible) or not cible:IsPlayer() then return end

    local mourant = LBDH_BLESSURES and LBDH_BLESSURES.EnAgonie and LBDH_BLESSURES.EnAgonie(cible)
    L.UI.Indice(mourant and "Donner l'extrême-onction" or ("Bénir " .. cible:Nick()), "Clic")
end

