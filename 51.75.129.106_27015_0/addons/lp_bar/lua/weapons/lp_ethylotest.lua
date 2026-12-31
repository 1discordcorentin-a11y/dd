-- oink.industries
-- lua source: addons/lp_bar/lua/weapons/lp_ethylotest.lua
--[[-------------------------------------------------------------------------
    lp_ethylotest : éthylotest électronique (police, commissaires — dotation lp_police ajoutée par lp_bar)
    Clic gauche en visant une personne à moins de Config.Ethylotest.Distance : il souffle pendant Duree s
    (rester proche). Résultat en g/L affiché à l'agent ET à la personne contrôlée (calcul serveur).
    Le PV « alcool » se dresse ensuite à la tablette comme d'habitude.
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName = "Éthylotest"
SWEP.Author = "Liberty Paris"
SWEP.Category = "Liberty Paris"
SWEP.Instructions = "Clic gauche en visant une personne : contrôle d'alcoolémie."
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 8
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.ViewModelFOV = 58
SWEP.WorldModel = "models/props_lab/reciever01d.mdl"   -- jamais dessiné tel quel : DrawWorldModel
SWEP.UseHands = true
SWEP.DrawCrosshair = true
SWEP.DrawAmmo = false
SWEP.HoldType = "slam"
SWEP.Primary.ClipSize, SWEP.Primary.DefaultClip, SWEP.Primary.Automatic, SWEP.Primary.Ammo = -1, -1, false, "none"
SWEP.Secondary.ClipSize, SWEP.Secondary.DefaultClip, SWEP.Secondary.Automatic, SWEP.Secondary.Ammo = -1, -1, false, "none"

local function MODELE()
    local c = LPBar.Config.Ethylotest
    return LPBar.Modele(c.Modele, c.Secours)
end

function SWEP:SetupDataTables()
    self:NetworkVar("Entity", 0, "Cible")
    self:NetworkVar("Float", 0, "Fin")
end

function SWEP:Initialize()
    -- deux postures : appareil tenu (slam) et bras tendu pendant le contrôle (pistol), choisies chez TOUS les joueurs
    self:SetHoldType("pistol")
    self.LPActTendu = table.Copy(self.ActivityTranslate or {})
    self:SetHoldType(self.HoldType)
    self.LPActTenu = table.Copy(self.ActivityTranslate or {})
end
function SWEP:TranslateActivity(act)
    local tbl = (IsValid(self:GetCible()) and self.LPActTendu) or self.LPActTenu or self.ActivityTranslate
    if tbl and tbl[act] ~= nil then return tbl[act] end
    return -1
end

function SWEP:PrimaryAttack()
    local cfg = LPBar.Config.Ethylotest
    self:SetNextPrimaryFire(CurTime() + 1)
    if CLIENT then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or IsValid(self:GetCible()) then return end
    local tr = util.TraceLine({ start = ply:EyePos(), endpos = ply:EyePos() + ply:GetAimVector() * cfg.Distance, filter = ply })
    local c = tr.Entity
    if IsValid(c) and c:IsVehicle() and IsValid(c:GetDriver()) then c = c:GetDriver() end
    if not (IsValid(c) and c:IsPlayer() and c:Alive()) then return end
    self:SetNextPrimaryFire(CurTime() + cfg.Delai)
    self:SetCible(c)
    self:SetFin(CurTime() + cfg.Duree)
    LPBar.Notifier(c, 0, "Contrôle d'alcoolémie : soufflez dans l'éthylotest (" .. cfg.Duree .. " s).", 4)
    ply:EmitSound("buttons/button17.wav", 55, 120, 0.5)
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Think()
    if CLIENT then return end
    local c = self:GetCible()
    if not IsValid(c) then return end
    local ply = self:GetOwner()
    local garde = LPBar.Config.Ethylotest.Garde
    if not IsValid(ply) or not c:Alive() or ply:GetPos():DistToSqr(c:GetPos()) > garde * garde then
        if IsValid(ply) then LPBar.Notifier(ply, 1, "Contrôle interrompu : la personne s'est éloignée.", 3) end
        self:SetCible(NULL)
        return
    end
    if CurTime() < self:GetFin() then return end
    self:SetCible(NULL)
    ply:EmitSound("buttons/button9.wav", 55, 110, 0.5)
    LPBar.ResultatEthylotest(ply, c)
end

function SWEP:Holster()
    self:SetCible(NULL)
    return true
end

if CLIENT then
    -- 1re personne : mains c_grenade (grenade cachée) qui tiennent l'appareil ; 3e personne : dans la main droite
    local m
    local function modele()
        if not IsValid(m) then
            local chemin = MODELE()
            m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
            if IsValid(m) then m:SetNoDraw(true) if chemin == LPBar.Config.Ethylotest.Secours then m:SetModelScale(0.6) end end
        end
        return m
    end
    local function matrice(pos, ang) local x = Matrix() x:SetTranslation(pos) x:SetAngles(ang) return x end
    local function cacherGrenade(vm, cache)
        if not IsValid(vm) then return end
        for i = 0, vm:GetBoneCount() - 1 do
            local n = string.lower(vm:GetBoneName(i) or "")
            if string.find(n, "grenade", 1, true) or n:match("[%._]pin$") or n:match("[%._]pin[%._]") then
                vm:ManipulateBoneScale(i, cache and Vector(0.001, 0.001, 0.001) or Vector(1, 1, 1))
            end
        end
    end
    function SWEP:PreDrawViewModel(vm) cacherGrenade(vm, true) end
    -- 2.1.2 : comme le verre (lp_bar_boisson), l'appareil est calé à l'écran au repos (Config.Ethylotest.Vue,
    -- repère caméra : avant, gauche, haut ; origine = bas de l'appareil), puis porté par l'os de la main.
    -- Avant, le calage attendait une séquence précise (SelectWeightedSequence) qui pouvait ne jamais revenir :
    -- l'appareil n'était alors jamais dessiné.
    local calibre
    local function repos(vm)
        local seq = vm:GetSequence()
        return seq and seq >= 0 and vm:GetSequenceActivity(seq) == ACT_VM_IDLE
    end
    local function vue()
        local v = LPBar.Config.Ethylotest.Vue
        return v and v.Pos or Vector(27, -5.4, -9), v and v.Ang or Angle(-10, 180, 0)
    end
    function SWEP:ViewModelDrawn(vm)
        local e = modele()
        if not IsValid(e) or not IsValid(vm) then return end
        local id = vm:LookupBone("ValveBiped.Bip01_R_Hand")
        local mh = id and vm:GetBoneMatrix(id)
        local p, a
        if mh then
            local hp, ha = mh:GetTranslation(), mh:GetAngles()
            if not calibre and repos(vm) then
                local vp, va = vue()
                local cp, ca = LocalToWorld(vp, va, EyePos(), EyeAngles())
                local lp, la = WorldToLocal(cp, ca, hp, ha)
                calibre = { lp, la }
            end
            if calibre then p, a = LocalToWorld(calibre[1], calibre[2], hp, ha) end
        end
        if not p then
            -- pas encore calé (sortie de l'arme) : dessiné dans le repère de la caméra, jamais invisible
            local vp, va = vue()
            p, a = LocalToWorld(vp, va, EyePos(), EyeAngles())
        end
        e:SetPos(p)
        e:SetAngles(a)
        e:SetupBones()
        e:DrawModel()
    end
    function LPBar.RecalibrerEthylotest() calibre = nil end
    local function nettoyer(self)
        local ply = self:GetOwner()
        if IsValid(ply) and ply == LocalPlayer() then cacherGrenade(ply:GetViewModel(), false) end
    end
    function SWEP:OnRemove() nettoyer(self) end
    function SWEP:DrawWorldModel()
        local ply = self:GetOwner()
        local e = modele()
        if not IsValid(e) then return end
        if not IsValid(ply) then e:SetPos(self:GetPos()) e:SetAngles(self:GetAngles()) e:SetupBones() e:DrawModel() return end
        local id = ply:LookupAttachment("anim_attachment_RH")
        local att = id and id > 0 and ply:GetAttachment(id)
        if not att then return end
        local base = Angle(0, ply:EyeAngles().y, 0)
        -- pendant le contrôle, l'appareil est tendu vers la personne contrôlée
        local tendu = IsValid(self:GetCible()) and 1 or 0
        e:SetAngles(Angle(0, base.y + 180, 0))
        e:SetPos(att.Pos + base:Forward() * (1 + 4 * tendu) + Vector(0, 0, -2 + 3 * tendu))
        e:SetupBones()
        e:DrawModel()
    end
    function SWEP:DrawHUD()
        local H = LPHud
        if not H then return end
        local S = H.S
        local c = self:GetCible()
        self.LPPol = self.LPPol or H.Police("BarEthyloHud", 600, 13)
        local texte, k
        if IsValid(c) then
            local d = LPBar.Config.Ethylotest.Duree
            k = 1 - math.Clamp((self:GetFin() - CurTime()) / d, 0, 1)
            texte = "Analyse en cours…"
        else
            texte = "Éthylotest · clic gauche en visant une personne"
        end
        local w, h = H.Largeur(texte, self.LPPol) + S(32), S(30)
        local y = (H.BasY and H.BasY("lp_ethylotest", h, 20)) or (math.floor(ScrH() * 0.86) - h)
        local x = (ScrW() - w) / 2
        H.Boite(x, y, w, h, S(9), { 11, 20, 40 }, 215)
        if k then H.Boite(x, y + h - S(3), w * k, S(3), S(1), { 198, 163, 94 }, 255) end
        H.Texte(texte, self.LPPol, ScrW() / 2, y + (h - H.Hauteur(self.LPPol)) / 2, { 243, 239, 227 }, 255, 1)
    end
end

