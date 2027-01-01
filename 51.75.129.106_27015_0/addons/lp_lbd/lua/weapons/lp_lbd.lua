-- oink.industries
-- lua source: addons/lp_lbd/lua/weapons/lp_lbd.lua
--[[-------------------------------------------------------------------------
    lp_lbd : l'arme (partagé). Bras et animations de c_smg1 (l'arme d'origine est masquée), modèle LBD 40 posé
    sur la main (1re et 3e personne). Clic gauche : tir. Clic droit maintenu : viser. R : recharger (1 balle).
---------------------------------------------------------------------------]]
AddCSLuaFile()
local L = LPLBD
local cfg = L.Config

SWEP.PrintName      = "LBD 40"
SWEP.Author         = "Liberty Paris"
SWEP.Instructions   = "Clic gauche : tirer · Clic droit : viser · R : recharger"
SWEP.Category       = "Liberty Paris"
SWEP.Spawnable      = true
SWEP.AdminOnly      = true
SWEP.Slot           = 3
SWEP.SlotPos        = 2
SWEP.DrawAmmo       = true
SWEP.DrawCrosshair  = true
SWEP.ViewModelFOV   = 56
SWEP.UseHands       = true
SWEP.ViewModel      = "models/weapons/c_smg1.mdl"
SWEP.WorldModel     = "models/weapons/w_smg1.mdl"
SWEP.HoldType       = "ar2"

SWEP.Primary.ClipSize    = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = cfg.Munition
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

function SWEP:SetupDataTables()
    self:NetworkVar("Float", 0, "FinRecharge")     -- 0 = pas en rechargement
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    self:SendWeaponAnim(ACT_VM_DRAW)
    self:SetFinRecharge(0)
    self:SetNextPrimaryFire(CurTime() + 0.6)
    if SERVER and IsValid(self:GetOwner()) then L.Plafonner(self:GetOwner()) end
    return true
end

function SWEP:Holster()
    self:SetFinRecharge(0)
    return true
end

function SWEP:Vise()
    local o = self:GetOwner()
    return IsValid(o) and o:KeyDown(IN_ATTACK2) and self:GetFinRecharge() == 0 and not o:IsSprinting()
end

function SWEP:PrimaryAttack()
    local o = self:GetOwner()
    if not IsValid(o) or self:GetFinRecharge() ~= 0 then return end
    if not L.PeutTirer(o) then
        self:SetNextPrimaryFire(CurTime() + 1)
        if SERVER and DarkRP and DarkRP.notify then DarkRP.notify(o, 1, 4, "Le LBD est réservé aux agents en service.") end
        return
    end
    if self:Clip1() <= 0 then
        self:EmitSound(cfg.Sons.Vide, 60, 100, 0.8, CHAN_ITEM)
        self:SetNextPrimaryFire(CurTime() + 0.4)
        self:Reload()
        return
    end
    self:SetNextPrimaryFire(CurTime() + cfg.DelaiTir)
    self:TakePrimaryAmmo(1)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    o:SetAnimation(PLAYER_ATTACK1)
    self:EmitSound(cfg.Sons.Tir, 85, 92, 1, CHAN_WEAPON)
    o:ViewPunch(Angle(-3.2, util.SharedRandom("lp_lbd_r", -0.8, 0.8), 0))
    if SERVER then
        local c = self:Vise() and cfg.DispersionVise or cfg.Dispersion
        local ang = o:GetAimVector():Angle()
        local dir = ang:Forward() + ang:Right() * math.Rand(-c, c) + ang:Up() * math.Rand(-c, c)
        dir:Normalize()
        L.Tirer(o, self, dir)
    end
end

function SWEP:SecondaryAttack() end      -- viser = clic droit maintenu (voir Vise)

function SWEP:Reload()
    local o = self:GetOwner()
    if not IsValid(o) or self:GetFinRecharge() ~= 0 then return end
    if self:Clip1() >= 1 or o:GetAmmoCount(self.Primary.Ammo) <= 0 then return end
    if CurTime() < self:GetNextPrimaryFire() then return end
    self:SendWeaponAnim(ACT_VM_RELOAD)
    o:SetAnimation(PLAYER_RELOAD)
    self:SetFinRecharge(CurTime() + cfg.DelaiRecharge)
    self:SetNextPrimaryFire(CurTime() + cfg.DelaiRecharge + 0.1)
    if IsFirstTimePredicted() then
        self:EmitSound(cfg.Sons.Ouvrir, 65, 90, 0.8, CHAN_ITEM)
    end
end

function SWEP:Think()
    local fin = self:GetFinRecharge()
    if fin ~= 0 and CurTime() >= fin then
        self:SetFinRecharge(0)
        local o = self:GetOwner()
        if IsValid(o) and self:Clip1() < 1 and o:GetAmmoCount(self.Primary.Ammo) > 0 then
            if SERVER then o:RemoveAmmo(1, self.Primary.Ammo) end
            self:SetClip1(1)
            self:SendWeaponAnim(ACT_VM_IDLE)
            if SERVER then L.Plafonner(o) end
        end
    end
end

function SWEP:TranslateFOV(fov)
    -- client : zoom progressif (même progression que l'arme qui monte à l'œil) ; serveur : valeur directe
    local t = self.LPViseT or (self:Vise() and 1 or 0)
    if t <= 0 then return fov end
    return Lerp(t, fov, math.min(fov, cfg.FovVise))
end

function SWEP:AdjustMouseSensitivity()
    if self:Vise() then return 0.7 end
end

if SERVER then return end

---------------------------------------------------------------- client : modèle en main
local function modele(self)
    if IsValid(self.LPModele) then return self.LPModele end
    local m = ClientsideModel(cfg.Modele, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return nil end
    m:SetNoDraw(true)
    self.LPModele = m
    return m
end

-- pose le modèle : origine (poignée) en « point », canon selon « ang », avec le décalage et la correction du réglage
local function poser(m, point, ang, r)
    ang = Angle(ang.p, ang.y, ang.r)
    ang:RotateAroundAxis(ang:Up(), r.ang.y)
    ang:RotateAroundAxis(ang:Right(), r.ang.p)
    ang:RotateAroundAxis(ang:Forward(), r.ang.r)
    local pos = point + ang:Forward() * r.pos.x + ang:Right() * r.pos.y + ang:Up() * r.pos.z
    -- 1.1.1 : dans le .mdl compilé, le canon est tourné d'un quart de tour par rapport au repère du jeu
    -- (vu en jeu : canon vers la gauche). On le redresse ici ; « pos » et « ang » restent ceux du canon réel.
    local angModele = Angle(ang.p, ang.y, ang.r)
    angModele:RotateAroundAxis(ang:Up(), cfg.LacetModele)
    m:SetPos(pos)
    m:SetAngles(angModele)
    if m.LPEchelle ~= r.echelle then
        m:SetModelScale(r.echelle or 1, 0)
        m.LPEchelle = r.echelle
    end
    m:SetupBones()
    m:DrawModel()
    return pos, ang
end

-- visée : progression 0 (hanche) → 1 (visée), et recentrage de la vue sur la fenêtre du viseur.
-- LPMire = écart (droite, haut) entre le centre du viseur et l'axe du regard, mesuré à la hanche.
function SWEP:GetViewModelPosition(pos, ang)
    local cible = self:Vise() and 1 or 0
    self.LPViseT = math.Approach(self.LPViseT or 0, cible, FrameTime() * cfg.ViseVitesse)
    local t = self.LPViseT
    t = t * t * (3 - 2 * t)                                  -- départ et arrivée adoucis
    self.LPVuePos, self.LPVueAng = pos, ang
    local d = self.LPMire
    if not d or t <= 0 then self.LPAppliqueD, self.LPAppliqueH = 0, 0 return pos, ang end
    self.LPAppliqueD, self.LPAppliqueH = d.d * t, d.h * t
    return pos - ang:Right() * self.LPAppliqueD - ang:Up() * self.LPAppliqueH - ang:Forward() * cfg.ViseRecul * t, ang
end

-- 1re personne : l'arme de c_smg1 est rendue invisible (les bras sont redessinés opaques dans PreDrawPlayerHands)
function SWEP:PreDrawViewModel(vm)
    render.SetBlend(0)
end
function SWEP:PostDrawViewModel(vm)
    render.SetBlend(1)
    local m = modele(self)
    if not m or not IsValid(vm) then return end
    vm:SetupBones()
    local idx = vm:LookupBone("ValveBiped.Bip01_R_Hand")
    local mat = idx and vm:GetBoneMatrix(idx)
    if not mat then return end
    local r = L.Reglage and L.Reglage.Vue or cfg.Vue
    local pos, ang = poser(m, mat:GetTranslation(), vm:GetAngles(), r)
    L.DernierVM, L.DernierePose = vm, pos        -- pour lp_lbd_mains (mesure des mains)
    -- mesure de l'écart du viseur par rapport à l'axe du regard (seulement à la hanche, arme au repos)
    if self.LPVuePos and (self.LPViseT or 0) <= 0 and self:GetFinRecharge() == 0 and CurTime() > self:GetNextPrimaryFire() then
        local e = r.echelle or 1
        local mire = pos + ang:Forward() * cfg.Mire.x * e + ang:Right() * -cfg.Mire.y * e + ang:Up() * cfg.Mire.z * e
        local rel = mire - self.LPVuePos
        local dd, hh = rel:Dot(self.LPVueAng:Right()), rel:Dot(self.LPVueAng:Up())
        local d = self.LPMire
        if not d then
            self.LPMire = { d = dd, h = hh }
        else
            d.d, d.h = Lerp(0.15, d.d, dd), Lerp(0.15, d.h, hh)   -- lissé : le balancement de la marche ne fausse pas la mesure
        end
    end
end

function SWEP:DrawWorldModel()
    local m = modele(self)
    local o = self:GetOwner()
    if not m then self:DrawModel() return end
    if not IsValid(o) then
        -- arme au sol : le modèle à la place de l'entité
        local au = self:GetAngles()
        au:RotateAroundAxis(au:Up(), cfg.LacetModele)
        m:SetPos(self:GetPos())
        m:SetAngles(au)
        m:SetupBones()
        m:DrawModel()
        return
    end
    local id = o:LookupBone("ValveBiped.Bip01_R_Hand")
    local md = id and o:GetBoneMatrix(id)
    if not md then return end
    -- 1.1.1 : le canon suit le regard du joueur (haut / bas compris), la poignée reste dans la main droite.
    -- (1.1.0 : ligne main droite → main gauche ; en jeu la main gauche est bien plus basse que le canon → arme de travers.)
    local regard = o:EyeAngles()
    poser(m, md:GetTranslation(), Angle(regard.p, regard.y, 0), L.Reglage and L.Reglage.Monde or cfg.Monde)
end

function SWEP:OnRemove()
    if IsValid(self.LPModele) then self.LPModele:Remove() end
end

-- viseur : en visant, le viseur du jeu disparaît ; le réticule rouge est dessiné dans la fenêtre du viseur
function SWEP:DoDrawCrosshair(x, y)
    if (self.LPViseT or 0) > 0.2 then return true end
    return false
end

local function cercle(x, y, r, n)
    local px, py
    for i = 0, n do
        local a = math.rad(i / n * 360)
        local cx, cy = x + math.cos(a) * r, y + math.sin(a) * r
        if px then surface.DrawLine(px, py, cx, cy) end
        px, py = cx, cy
    end
end
function SWEP:DrawHUD()
    local t = self.LPViseT or 0
    if t < 0.85 then return end
    local c = cfg.Reticule.Couleur
    local k = ScrH() / 1080
    local x, y, r = ScrW() / 2, ScrH() / 2, cfg.Reticule.Rayon * k
    local a = 255 * math.Clamp((t - 0.85) / 0.15, 0, 1)
    surface.SetDrawColor(c.r, c.g, c.b, a)
    cercle(x, y, r, 40)
    cercle(x, y, r - 1, 40)
    surface.DrawRect(x - 1, y - 1, 3, 3)
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do                 -- 4 repères autour du cercle
        surface.DrawLine(x + d[1] * r, y + d[2] * r, x + d[1] * (r + 5 * k), y + d[2] * (r + 5 * k))
    end
end

-- 1.1.3 : mesure des mains en 1re personne (pour caler l'arme sur les deux poignées sans deviner).
-- À taper arme en main, à la hanche, sans bouger. Positions dans le repère du regard : avant, droite, haut (en unités).
concommand.Add("lp_lbd_mains", function()
    local vm = L.DernierVM
    if not IsValid(vm) then return print("[lp_lbd] prends le LBD en main d'abord") end
    vm:SetupBones()
    local o, a = vm:GetPos(), vm:GetAngles()
    local function rel(p) local d = p - o return string.format("%6.2f %6.2f %6.2f", d:Dot(a:Forward()), d:Dot(a:Right()), d:Dot(a:Up())) end
    print("[lp_lbd " .. L.Version .. "] mains (avant, droite, haut) · séquence " .. tostring(vm:GetSequenceName(vm:GetSequence())))
    for _, nom in ipairs({ "R_Hand", "R_Finger0", "R_Finger1", "R_Finger11", "R_Finger2", "R_Finger4", "L_Hand", "L_Finger0", "L_Finger1", "L_Finger11", "L_Finger2", "L_Finger4", "R_Forearm", "L_Forearm" }) do
        local i = vm:LookupBone("ValveBiped.Bip01_" .. nom)
        local m = i and vm:GetBoneMatrix(i)
        print(string.format("  %-11s %s", nom, m and rel(m:GetTranslation()) or "os absent"))
    end
    if L.DernierePose then print("  arme        " .. rel(L.DernierePose)) end
    local r = L.Reglage and L.Reglage.Vue or cfg.Vue
    print(string.format("  réglage Vue : pos %s · ang %s · échelle %.2f", tostring(r.pos), tostring(r.ang), r.echelle or 1))
end)

