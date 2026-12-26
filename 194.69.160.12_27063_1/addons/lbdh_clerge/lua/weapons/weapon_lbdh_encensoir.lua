-- oink.industries
-- lua source: addons/lbdh_clerge/lua/weapons/weapon_lbdh_encensoir.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · Encensoir
    ---------------------------------------------------------------------------
    Clic gauche : balancer l'encensoir (volée de fumée, cliquetis de chaîne).
    Clic droit  : allumer / éteindre les braises (fumée continue).

    Encensoir en laiton du pack Military Stuff 1 (models/lbdh_clerge/encensoir.mdl,
    origine = anneau de prise). Sans le pack, la petite lanterne allemande du
    pack de props LBDH en tient lieu. Il se balance (pendule amorti) en vue
    subjective comme dans la main des autres joueurs, et la fumée part de sa
    position réelle chez chaque client.
-----------------------------------------------------------------------------]]

AddCSLuaFile()

SWEP.PrintName      = "Encensoir"
SWEP.Author         = "LBDH"
SWEP.Purpose        = "Encenser l'autel, le cercueil, l'assemblée."
SWEP.Instructions   = "Clic gauche : balancer · Clic droit : allumer / éteindre les braises"
SWEP.Category       = "LBDH - Clergé"

SWEP.Spawnable      = true
SWEP.AdminOnly      = true

SWEP.Slot           = 1
SWEP.SlotPos        = 6
SWEP.Weight         = 1
SWEP.AutoSwitchTo   = false
SWEP.AutoSwitchFrom = false
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = false

SWEP.HoldType       = "normal"
SWEP.ViewModel      = "models/weapons/c_arms.mdl"
SWEP.UseHands       = false

local ENCENSOIR = "models/lbdh_clerge/encensoir.mdl"
local LANTERNE  = "models/props_supplies/german/lantern01.mdl"
local REPLI     = "models/props_junk/garbage_metalcan001a.mdl"
-- file.Exists et non util.IsValidModel : côté client, ce dernier répond faux
-- tant que le modèle n'a pas encore été chargé une fois.
SWEP.VraiEncensoir = file.Exists(ENCENSOIR, "GAME")
SWEP.WorldModel = SWEP.VraiEncensoir and ENCENSOIR or (file.Exists(LANTERNE, "GAME") and LANTERNE or REPLI)

SWEP.Primary.ClipSize     = -1
SWEP.Primary.DefaultClip  = -1
SWEP.Primary.Automatic    = false
SWEP.Primary.Ammo         = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

local CHAINES = {
    "physics/metal/metal_chainlink_impact_soft1.wav",
    "physics/metal/metal_chainlink_impact_soft2.wav",
    "physics/metal/metal_chainlink_impact_soft3.wav",
}

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "Braises")
    self:NetworkVar("Float", 0, "Elan") -- dernier balancement (pour tous les clients)
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    if SERVER then self:SetBraises(true) end
end

local function autorise(owner)
    local L = LBDH_Clerge
    return L and L.Peut(owner, "encens")
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1.1)
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    if SERVER then
        if not autorise(owner) then
            if LBDH_Clerge.PrendreDelai(owner, "encens_refus", 3) then
                LBDH_Clerge.Notifier(owner, "L'encensoir est réservé au clergé.", true)
            end
            return
        end
        self:SetElan(CurTime())
        self:EmitSound(CHAINES[math.random(#CHAINES)], 62, math.random(95, 110), 0.55)
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.8)
    if not SERVER then return end

    local owner = self:GetOwner()
    if not autorise(owner) then return end

    self:SetBraises(not self:GetBraises())
    self:EmitSound("ambient/fire/mtov_flame2.wav", 50, self:GetBraises() and 130 or 170, 0.25)
end

function SWEP:Reload() end

if not CLIENT then return end

--[[---------------------------------------------------------------------------
    PENDULE : un léger balancement au repos, un grand élan à chaque clic,
    amorti en quelques secondes. Même calcul chez tous les clients (l'élan est
    une NetworkVar), donc la lanterne bat en mesure pour tout le monde.
-----------------------------------------------------------------------------]]

local function angleBalancement(self)
    local t = CurTime()
    local depuis = t - self:GetElan()
    local elan = depuis >= 0 and depuis < 6 and (38 * math.exp(-depuis * 0.7)) or 0
    return math.sin(t * 2.6) * (6 + elan)
end

local function lanterne(self)
    if not IsValid(self.CSLanterne) then
        self.CSLanterne = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
        if not IsValid(self.CSLanterne) then return nil end
        self.CSLanterne:SetNoDraw(true)
        if not self.VraiEncensoir then self.CSLanterne:SetModelScale(0.75, 0) end
    end
    return self.CSLanterne
end

local HAUTEUR = 14.3 * 0.75 -- la lanterne de secours pend par son anse
local BRAISES = 25.2       -- profondeur des braises sous l'anneau (encensoir)
local FUMEE = 20.5         -- fenêtres du couvercle
local lueur = Material("sprites/light_glow02_add")

-- Dessine l'encensoir pendu sous `pivot`, et renvoie le point où naît la fumée.
local function pendre(self, pivot, angBase)
    local cs = lanterne(self)
    if not cs then return pivot end

    local ang = Angle(angBase.p, angBase.y, 0)
    ang:RotateAroundAxis(ang:Right(), angleBalancement(self))

    if self.VraiEncensoir then
        cs:SetPos(pivot)
        cs:SetAngles(ang)
        cs:DrawModel()

        -- Les braises rougeoient à travers les fenêtres du couvercle.
        if self:GetBraises() then
            local vif = 0.75 + 0.25 * math.sin(CurTime() * 7.3) * math.sin(CurTime() * 3.1)
            render.SetMaterial(lueur)
            render.DrawSprite(pivot - ang:Up() * BRAISES, 5 * vif, 5 * vif, Color(255, 110, 35, 220 * vif))
        end
        return pivot - ang:Up() * FUMEE
    end

    local bas = pivot - ang:Up() * (HAUTEUR + 9) -- 9 unités de chaîne
    cs:SetPos(bas)
    cs:SetAngles(ang)
    cs:DrawModel()

    render.SetColorMaterial()
    render.DrawBeam(pivot, bas + ang:Up() * HAUTEUR, 0.25, 0, 1, Color(60, 55, 45))

    return bas + ang:Up() * (HAUTEUR * 0.6)
end

local function fumer(self, pos)
    if not self:GetBraises() then return end
    local t = CurTime()
    if (self.ProchaineFumee or 0) > t then return end

    local elan = t - self:GetElan() < 1.5
    self.ProchaineFumee = t + (elan and 0.12 or 0.45)

    local ed = EffectData()
    ed:SetOrigin(pos)
    ed:SetMagnitude(elan and 3 or 1)
    util.Effect("lbdh_encens", ed)
end

-- Vue subjective : pas de mains, la lanterne à droite, bas dans le champ.
function SWEP:PreDrawViewModel() return true end

function SWEP:DrawHUD()
    -- Vue à la troisième personne : DrawWorldModel s'en charge déjà.
    if LocalPlayer():ShouldDrawLocalPlayer() then return end

    local ang = EyeAngles()
    -- L'encensoir est long (chaînes comprises) : on le tient plus haut dans le champ.
    local haut = self.VraiEncensoir and 9 or -3
    local pivot = EyePos() + ang:Forward() * 26 + ang:Right() * 9 + ang:Up() * haut

    -- Profondeur vidée plutôt qu'ignorée : le décor ne cache pas l'encensoir,
    -- mais ses chaînes et son couvercle se cachent bien entre eux.
    cam.Start3D(EyePos(), ang)
        render.ClearDepth()
        local fumee = pendre(self, pivot, ang)
    cam.End3D()

    fumer(self, fumee)
end

-- Troisième personne : pendue à la main droite du porteur.
function SWEP:DrawWorldModel()
    local owner = self:GetOwner()
    if not IsValid(owner) then
        self:DrawModel()
        return
    end

    local main = owner:LookupBone("ValveBiped.Bip01_R_Hand")
    local m = main and owner:GetBoneMatrix(main)
    if not m then return end

    local fumee = pendre(self, m:GetTranslation(), Angle(0, owner:EyeAngles().y, 0))
    fumer(self, fumee)
end

function SWEP:OnRemove()
    if IsValid(self.CSLanterne) then self.CSLanterne:Remove() end
end

function SWEP:Holster()
    if IsValid(self.CSLanterne) then self.CSLanterne:Remove() end
    return true
end

