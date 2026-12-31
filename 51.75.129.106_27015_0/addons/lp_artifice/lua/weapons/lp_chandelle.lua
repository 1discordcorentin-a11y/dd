-- oink.industries
-- lua source: addons/lp_artifice/lua/weapons/lp_chandelle.lua
--[[-------------------------------------------------------------------------
    lp_artifice : mortier d'artifice (arme, classe lp_chandelle)
    Clic gauche : allumer. Après la mèche, les comètes partent une à une là où on vise, jusqu'à la dernière.
    Allumé : impossible de le ranger ; lâché ou propriétaire mort → il disparaît (pas de tube qui tire seul).
    Vide : le tube est jeté.
    Affichage : modèle models/lp_artifice/mortier.mdl (pack Workshop « Liberty Paris - Artifice ») : posé au sol,
    lâché (/drop), dans le sac à dos. En main, le tube est placé par cl_tube.lua (modèle s'il est présent, sinon
    cylindre dessiné par le code). 1re personne : pas de mains (c_arms sans UseHands),
    le tube seul en bas à droite de l'écran. Positions réglables : Config.Chandelle.Main3P et Vue1P.
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName    = "Mortier d'artifice"
SWEP.Category     = "Liberty Paris"
SWEP.Author       = "Liberty Paris"
SWEP.Instructions = "Clic gauche : allumer la mèche"
SWEP.Purpose      = "Mortier d'artifice : " .. (LPArtifice and LPArtifice.Config.Chandelle.Coups or 15) .. " comètes."
SWEP.Spawnable    = true
SWEP.AdminOnly    = true
SWEP.Slot         = 4
SWEP.SlotPos      = 6
SWEP.DrawAmmo     = false
SWEP.DrawCrosshair = true
SWEP.UseHands     = false
SWEP.ViewModel    = "models/weapons/c_arms.mdl"
SWEP.WorldModel   = "models/lp_artifice/mortier.mdl"
SWEP.ViewModelFOV = 75
SWEP.HoldType     = "shotgun"

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

local function R() return LPArtifice.Config.Chandelle end

function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Coups")
    self:NetworkVar("Float", 0, "Allumage")
    self:NetworkVar("Float", 1, "ProchainTir")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    if SERVER then self:SetCoups(R().Coups) end
end

function SWEP:Allumee() return self:GetAllumage() > 0 end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.5)
    if self:Allumee() or self:GetCoups() <= 0 then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or ply:InVehicle() then return end
    if CLIENT then return end
    self:SetAllumage(CurTime())
    self:SetProchainTir(CurTime() + R().Meche)
    self.LPMeche = CreateSound(self, LPArtifice.Config.Sons.Meche)
    if self.LPMeche then self.LPMeche:PlayEx(0.6, 140) end
    LPArtifice.Temoin(ply:GetPos())
    LPArtifice.Journal("%s (%s) allume un mortier d'artifice (%d coups) en %s", ply:Nick(), ply:SteamID(), self:GetCoups(),
        tostring(ply:GetPos()))
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Holster() return not self:Allumee() end

local function arreterMeche(self)
    if self.LPMeche then self.LPMeche:Stop() self.LPMeche = nil end
end

function SWEP:Think()
    if CLIENT or not self:Allumee() then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or not ply:Alive() then return self:Remove() end
    local t = CurTime()
    if t < self:GetProchainTir() then return end
    if self:GetCoups() <= 0 then
        arreterMeche(self)
        if t >= self:GetProchainTir() + 0.6 then ply:StripWeapon(self:GetClass()) end
        return
    end
    -- départ d'une comète depuis la bouche du tube, dans l'axe de la visée
    local r = R()
    local ang = ply:EyeAngles()
    local disp = r.Dispersion
    ang:RotateAroundAxis(ang:Up(), math.Rand(-disp, disp))
    ang:RotateAroundAxis(ang:Right(), math.Rand(-disp, disp))
    local dir = ang:Forward()
    local depart = ply:GetShootPos() + ply:GetAimVector() * (r.Tube.Longueur * 0.6) - ang:Up() * 6
    LPArtifice.Lancer(ply, self, depart, dir)
    self:EmitSound(LPArtifice.Config.Sons.Depart, 85, math.random(135, 155), 0.8)
    ply:ViewPunch(Angle(-1.5, math.Rand(-0.6, 0.6), 0))
    self:SetCoups(self:GetCoups() - 1)
    self:SetProchainTir(t + r.Intervalle)
end

function SWEP:OnDrop() if self:Allumee() then self:Remove() end end
function SWEP:OnRemove() arreterMeche(self) if CLIENT and LPArtifice.FinMeche then LPArtifice.FinMeche(self) end end

if CLIENT then
    -- 3e personne : tube qui part un peu derrière la main droite et va vers l'avant, dans l'axe de la visée
    -- (avec la tenue « shotgun », la main gauche tombe sur le devant du tube)
    function SWEP:DrawWorldModel()
        local ply = self:GetOwner()
        local r = R()
        local L, rayon = r.Tube.Longueur, r.Tube.Rayon
        if not IsValid(ply) then
            if util.IsValidModel(self.WorldModel) then return self:DrawModel() end
            return LPArtifice.DessinerTube(self:GetPos() - self:GetForward() * (L / 2), self:GetForward(), L, rayon)
        end
        local id = ply:LookupBone("ValveBiped.Bip01_R_Hand")
        local m = id and ply:GetBoneMatrix(id)
        if not m then return end
        local ang = ply:EyeAngles()
        local dir = ang:Forward()
        local o = r.Main3P or {}
        local debut = m:GetTranslation() - dir * (o.Recul or 10) + ang:Up() * (o.Haut or 0) + ang:Right() * (o.Droite or 0)
        LPArtifice.DessinerTube(debut, dir, L, rayon)
        if self:Allumee() and self:GetCoups() > 0 then LPArtifice.Meche(self, debut) end
    end

    -- 1re personne : pas de mains, le tube seul en bas à droite, tourné vers le centre de l'écran
    function SWEP:PostDrawViewModel()
        local r = R()
        local o = r.Vue1P or {}
        local ang = EyeAngles()
        local debut = EyePos() + ang:Forward() * (o.Avant or 2) + ang:Right() * (o.Droite or 7) - ang:Up() * (o.Bas or 7.5)
        local a = Angle(ang.p, ang.y, ang.r)
        a:RotateAroundAxis(a:Up(), o.Lacet or 4)
        a:RotateAroundAxis(a:Right(), -(o.Tangage or -2))
        LPArtifice.DessinerTube(debut, a:Forward(), r.Tube.Longueur, r.Tube.Rayon)
        if self:Allumee() and self:GetCoups() > 0 then LPArtifice.Meche(self, debut) end
    end

    function SWEP:DrawHUD()
        local coups = self:GetCoups()
        local txt
        if not self:Allumee() then txt = "Clic gauche : allumer la mèche · " .. coups .. " comètes"
        elseif CurTime() < self:GetProchainTir() and coups == R().Coups then txt = "La mèche brûle…"
        else txt = coups .. " comète" .. (coups > 1 and "s" or "") .. " restante" .. (coups > 1 and "s" or "") end
        draw.SimpleTextOutlined(txt, "DermaDefaultBold", ScrW() / 2, ScrH() - 140, Color(255, 235, 200), TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 200))
    end
end

