-- oink.industries
-- lua source: addons/lbdh_clerge/lua/weapons/weapon_lbdh_bible.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · la Sainte Bible
    ---------------------------------------------------------------------------
    Modèle et animations : « Bible Mod Compressed » (Workshop 3014684206, par
    Freef et Kpyxa, dont la licence autorise la reprise du modèle et du code).
    Texte : Crampon 1923, servi par notre serveur (sv_bible.lua).

    Clic gauche / droit : chapitre suivant / précédent (la page tourne).
    R : ouvrir le livre (lecteur, prières, lecture à voix haute).

    Sans le modèle Workshop (item absent de la collection), l'arme reste
    entièrement utilisable : pas de livre en main, le lecteur marche pareil.
-----------------------------------------------------------------------------]]

AddCSLuaFile()

SWEP.PrintName      = "Sainte Bible"
SWEP.Author         = "LBDH"
SWEP.Purpose        = "Lire la Bible (Crampon 1923), prier, lire à voix haute."
SWEP.Instructions   = "Clic gauche / droit : tourner la page · R : ouvrir le livre"
SWEP.Category       = "LBDH - Clergé"

SWEP.Spawnable      = true
SWEP.AdminOnly      = true

SWEP.Slot           = 1
SWEP.SlotPos        = 4
SWEP.Weight         = 1
SWEP.AutoSwitchTo   = false
SWEP.AutoSwitchFrom = false
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = false

-- « slam » : un objet tenu devant soi. Surtout pas « pistol » (le holdtype
-- d'origine du Workshop) : lbdh_blessures classerait la bible en arme de poing
-- et la bloquerait sous 10 PV.
SWEP.HoldType       = "slam"
SWEP.UseHands       = true
SWEP.ViewModelFOV   = 66

local VUE, MONDE = "models/weapons/c_bible.mdl", "models/weapons/w_bible.mdl"
local REPLI_MONDE = "models/props_lab/binderblue.mdl"

-- file.Exists et non util.IsValidModel : côté client, ce dernier répond faux
-- tant que le modèle n'a pas encore été chargé une fois.
SWEP.ModeleOK   = file.Exists(VUE, "GAME")
SWEP.ViewModel  = SWEP.ModeleOK and VUE or "models/weapons/c_arms.mdl"
SWEP.WorldModel = file.Exists(MONDE, "GAME") and MONDE or REPLI_MONDE

SWEP.Primary.ClipSize     = -1
SWEP.Primary.DefaultClip  = -1
SWEP.Primary.Automatic    = false
SWEP.Primary.Ammo         = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

-- Scripts sonores des événements d'animation du modèle (normalement déclarés
-- par le mod Workshop ; on les déclare nous-mêmes s'ils manquent).
local PAGES = {
    "bible/turn-page-01.wav", "bible/turn-page-02.wav", "bible/turn-page-03.wav",
    "bible/turn-page-04.wav", "bible/turn-page-05.wav", "bible/turn-page-06.wav",
}
local function scriptSon(nom, volume)
    if sound.GetProperties(nom) then return end
    sound.Add({ name = nom, channel = CHAN_WEAPON, volume = volume, pitch = { 85, 115 }, sound = PAGES })
end
scriptSon("c_bible.pick_page", { 0.05, 0.10 })
scriptSon("c_bible.pick_page_swing", { 0.10, 0.15 })
scriptSon("c_bible.book_open", 0.12)
scriptSon("c_bible.book_close", 0.12)

-- Bodygroup du livre en main (3e personne) : 0 = fermé, 1 à 11 = ouvert.
local OUVERT_MONDE = 5

-- Le mod Workshop, s'il est monté, traite TOUTE arme dont la classe contient
-- « bible » dans ses messages réseau. Son handler Biblemod_Set_Bodygroup lirait
-- self.SkinConVar (absent ici : erreur Lua à chaque message forgé) ; il
-- s'arrête si l'arme fournit customSetBodygroup. On s'en sert pour ne rien
-- faire : les bodygroups de notre bible sont gérés ici, côté client.
function SWEP:customSetBodygroup() end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    self.PageSeule = 0
end

function SWEP:Deploy()
    if self.ModeleOK then self:SendWeaponAnim(ACT_VM_DRAW) end
    if SERVER then self:SetBodygroup(0, OUVERT_MONDE) end
    return true
end

-- En solo (game.SinglePlayer), le client ne prédit pas les armes : Reload, les
-- attaques et Holster ne tournent que côté serveur, et le lecteur (côté client)
-- ne recevait rien (R sans effet). Le serveur relaie alors par CallOnClient ;
-- sur un vrai serveur, la prédiction client suffit et rien n'est relayé.
local function relaisSolo(self, fonction, argument)
    if SERVER and game.SinglePlayer() then self:CallOnClient(fonction, argument or "") end
end

function SWEP:FermerLecteur()
    if LBDH_Clerge and LBDH_Clerge.Lecteur then LBDH_Clerge.Lecteur.Fermer() end
end

function SWEP:Holster()
    if SERVER then self:SetBodygroup(0, 0) end
    relaisSolo(self, "FermerLecteur")
    if CLIENT and LBDH_Clerge and LBDH_Clerge.Lecteur and IsFirstTimePredicted() then
        LBDH_Clerge.Lecteur.Fermer()
    end
    return true
end

function SWEP:OnDrop()
    self:SetBodygroup(0, 0)
end

function SWEP:OnRemove()
    if CLIENT and IsValid(self.CSRepli) then self.CSRepli:Remove() end
end

local function tourner(self, sens)
    self:SetNextPrimaryFire(CurTime() + 0.85)
    self:SetNextSecondaryFire(CurTime() + 0.85)

    if self.ModeleOK then
        self:SendWeaponAnim(sens > 0 and ACT_VM_PRIMARYATTACK or ACT_VM_SECONDARYATTACK)
    end

    relaisSolo(self, "TournerLecteur", tostring(sens))
    if CLIENT and IsFirstTimePredicted() and LBDH_Clerge and LBDH_Clerge.Lecteur then
        LBDH_Clerge.Lecteur.Tourner(sens)
    end
end

function SWEP:TournerLecteur(sens)
    if LBDH_Clerge and LBDH_Clerge.Lecteur then LBDH_Clerge.Lecteur.Tourner(tonumber(sens) or 1) end
end

function SWEP:PrimaryAttack() tourner(self, 1) end
function SWEP:SecondaryAttack() tourner(self, -1) end

function SWEP:BasculerLecteur()
    if (self.ProchainR or 0) > RealTime() then return end
    self.ProchainR = RealTime() + 0.4

    if LBDH_Clerge and LBDH_Clerge.Lecteur then LBDH_Clerge.Lecteur.Basculer() end
end

function SWEP:Reload()
    if SERVER then
        -- Reload revient à chaque tick tant que R est enfoncé : on ne relaie que l'appui.
        -- Relais vers BasculerLecteur, pas Reload : IsFirstTimePredicted() est faux
        -- dans un appel reçu par CallOnClient.
        local owner = self:GetOwner()
        if IsValid(owner) and owner:KeyPressed(IN_RELOAD) then relaisSolo(self, "BasculerLecteur") end
        return
    end
    if not IsFirstTimePredicted() then return end
    self:BasculerLecteur()
end

-- Événements du modèle : 3112 montre la feuille qui tourne, 3111 / 3113 la cachent.
function SWEP:FireAnimationEvent(pos, ang, event, options)
    if event == 3112 then
        self.PageSeule = 1
    elseif event == 3111 or event == 3113 then
        self.PageSeule = 0
    end
end

if not CLIENT then return end

--[[---------------------------------------------------------------------------
    VUE À LA PREMIÈRE PERSONNE
-----------------------------------------------------------------------------]]

-- Présence d'un fichier de modèle chez ce client (mise en cache).
local presents = {}
local function present(modele)
    modele = modele or ""
    if presents[modele] == nil then presents[modele] = modele ~= "" and file.Exists(modele, "GAME") end
    return presents[modele]
end

function SWEP:PreDrawViewModel(vm)
    -- Modèle absent chez CE client (le serveur l'a, lui) : pas d'ERROR à l'écran.
    if not present(vm:GetModel()) or not self.ModeleOK then return true end

    -- Épaisseur des pages lues : suit la progression dans la Bible.
    local lecteur = LBDH_Clerge and LBDH_Clerge.Lecteur
    local livre = lecteur and lecteur.Livre and lecteur.Livre() or 1

    self.BgPages = self.BgPages or vm:FindBodygroupByName("Page_set")
    self.BgFeuille = self.BgFeuille or vm:FindBodygroupByName("Single_page")

    if self.BgPages and self.BgPages >= 0 then
        vm:SetBodygroup(self.BgPages, math.Clamp(math.Round((livre - 1) / 72 * 10), 0, 10))
    end
    if self.BgFeuille and self.BgFeuille >= 0 then
        vm:SetBodygroup(self.BgFeuille, self.PageSeule or 0)
    end
end

--[[---------------------------------------------------------------------------
    TROISIÈME PERSONNE : repli sur un classeur tenu en main si le modèle manque
-----------------------------------------------------------------------------]]

function SWEP:DrawWorldModel()
    if present(self:GetModel()) and self:GetModel() ~= REPLI_MONDE then
        self:DrawModel()
        return
    end

    local owner = self:GetOwner()
    if not IsValid(owner) then
        self:DrawModel()
        return
    end

    local main = owner:LookupBone("ValveBiped.Bip01_R_Hand")
    local m = main and owner:GetBoneMatrix(main)
    if not m then return end

    if not IsValid(self.CSRepli) then
        self.CSRepli = ClientsideModel(REPLI_MONDE, RENDERGROUP_OPAQUE)
        if not IsValid(self.CSRepli) then return end
        self.CSRepli:SetNoDraw(true)
        self.CSRepli:SetModelScale(0.8, 0)
    end

    local pos, ang = LocalToWorld(Vector(4, -2, -1), Angle(0, 0, 90), m:GetTranslation(), m:GetAngles())
    self.CSRepli:SetPos(pos)
    self.CSRepli:SetAngles(ang)
    self.CSRepli:DrawModel()
end

--[[---------------------------------------------------------------------------
    HUD : référence en cours et rappel des touches (livre fermé)
-----------------------------------------------------------------------------]]

function SWEP:DrawHUD()
    local L = LBDH_Clerge
    if not L or not L.Lecteur or not L.UI then return end
    if L.Lecteur.EstOuvert() then return end
    L.UI.EtiquetteBible(L.Lecteur.Reference())
end

