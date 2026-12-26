-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/weapons/weapon_lbdh_detecteur.lua
-- weapon_lbdh_detecteur : détecteur de mines d'exercice. SCR-625 pour les US (cadran), Frankfurt 42 pour les
-- Allemands (écoute au casque, zéro à régler bobine en l'air). Le serveur calcule l'intensité (positions jamais
-- envoyées) et l'envoie seulement dans la parcelle, pendant un exercice ; ici on ne fait que l'entendre.
-- Aucun nouveau modèle : canne et bobine dessinées avec des modèles HL2 / hunter (client/mines/30_outils.lua) ;
-- le viewmodel est caché. LBDH_ENTR est lu au moment de servir.
AddCSLuaFile()

-- Repli (menu Q des admins) ; chez le joueur, nom et aide sont traduits dans sa langue (Initialize / Deploy).
SWEP.PrintName = "Détecteur de mines"
SWEP.Author = "LBDH"
SWEP.Category = "LBDH Entraînements"
SWEP.Instructions = "Clic gauche : jalon · Clic droit : sensibilité · R maintenu, bobine en l'air : zéro (Frankfurt 42)"

local function traduire(self)
    if CLIENT and Limule and Limule.L then
        self.PrintName = Limule.L("lbdh_entr.mines.arme.detecteur")
        self.Instructions = Limule.L("lbdh_entr.mines.arme.detecteur_aide")
    end
end
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 8
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/props_c17/signpole001.mdl"
SWEP.UseHands = false
SWEP.ViewModelFOV = 60

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local function M() return LBDH_ENTR and LBDH_ENTR.Mines end

function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Modele")       -- 1 = SCR-625 (US), 2 = Frankfurt 42 (allemand)
    self:NetworkVar("Int", 1, "Zero")         -- 0 = à régler, 1 = bon, 2 = faux
    self:NetworkVar("Bool", 0, "Sensible")    -- sensibilité haute
    self:NetworkVar("Float", 0, "ZeroDebut")  -- CurTime() du début du réglage (0 = pas en cours)
end

function SWEP:Initialize()
    self:SetHoldType("passive")
    traduire(self)
    if SERVER then
        if self:GetModele() == 0 then self:SetModele(1) self:SetZero(1) end
        self:SetSensible(true)
    end
end

function SWEP:Deploy()
    traduire(self)
    self:SetZeroDebut(0)
    return true
end

local function notif(ply, cle, kind)
    if SERVER and IsValid(ply) and Limule and Limule.Notify then
        Limule.Notify(ply, { "lbdh_entr.mines.notif." .. cle }, kind or Limule.NOTIFY.INFO, nil, { id = "lbdh_entr_mines_det" })
    end
end

-- Clic gauche : jalon (repère de l'élève, chez lui seul).
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.4)
    if CLIENT and IsFirstTimePredicted() then
        local m = M()
        if m and m.PlanterJalon then m.PlanterJalon() end
    end
end

-- Clic droit : sensibilité haute / basse (décidée par le serveur, lue par lui pour le signal).
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.5)
    if SERVER then
        local haute = not self:GetSensible()
        self:SetSensible(haute)
        notif(self:GetOwner(), haute and "sensibilite_haute" or "sensibilite_basse")
    end
end

function SWEP:Reload() end

function SWEP:Think()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    if CLIENT then
        local m = M()
        if m and m.SonDetecteur and owner == LocalPlayer() then m.SonDetecteur(self) end
        return
    end
    -- Zéro du Frankfurt 42 : R maintenu 2 s ; le serveur juge si la bobine était en l'air et loin du métal.
    if self:GetModele() ~= 2 then
        if owner:KeyPressed(IN_RELOAD) then notif(owner, "zero_inutile") end
        return
    end
    if owner:KeyDown(IN_RELOAD) then
        if self.lbdhAttendreRelache then return end
        local debut = self:GetZeroDebut()
        if debut == 0 then
            self:SetZeroDebut(CurTime())
        else
            local m = M()
            local duree = m and m.Detecteur.DureeZero or 2
            if CurTime() - debut >= duree then
                local ok = LBDH_ENTR and LBDH_ENTR.MinesZero and LBDH_ENTR.MinesZero(owner) or false
                self:SetZero(ok and 1 or 2)
                self:SetZeroDebut(0)
                self.lbdhAttendreRelache = true
                notif(owner, ok and "zero_ok" or "zero_faux", ok and Limule.NOTIFY.SUCCESS or Limule.NOTIFY.WARN)
            end
        end
    else
        self.lbdhAttendreRelache = false
        if self:GetZeroDebut() ~= 0 then self:SetZeroDebut(0) end
    end
end

function SWEP:Holster()
    if CLIENT then
        local m = M()
        if m and m.ArreterSon and self:GetOwner() == LocalPlayer() then m.ArreterSon() end
    end
    return true
end

function SWEP:OnRemove()
    if CLIENT then
        local m = M()
        if m and m.ArreterSon and self:GetOwner() == LocalPlayer() then m.ArreterSon() end
    end
end

if CLIENT then
    -- Viewmodel caché : la canne est dessinée dans le monde (30_outils.lua, première personne).
    function SWEP:PreDrawViewModel() return true end

    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()
        local m = M()
        if IsValid(owner) and m and m.DessinerDetecteur then
            m.DessinerDetecteur(owner, false)
        else
            self:DrawModel()
        end
    end

    function SWEP:DrawHUD()
        local m = M()
        if m and m.HUDDetecteur then m.HUDDetecteur(self) end
    end
end

