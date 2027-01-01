-- oink.industries
-- lua source: addons/lp_police/lua/weapons/lp_herse.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : herse (« stop stick »), dotation de tous les agents (lp_police, décision du 23/10)
    Clic gauche : dérouler la herse devant soi, dans la direction du regard (jusqu'au premier obstacle, 10 m au plus).
    E sur une herse posée : la ramasser. Une seule herse posée par agent (en poser une autre retire la première).
    En main : aperçu au sol de l'endroit où elle se déroulerait (calcul identique à celui du serveur).
    Tout est décidé côté serveur (lp_police/sv_herse.lua) ; l'arme n'envoie rien d'autre que le clic.
    Modèle maison « lp_herse.mdl » (pack lp_herse_contenu) ; sans le pack, l'arme fonctionne (rien en main).
    Vue 1re personne : mains du modèle « c_grenade » (la grenade est cachée), un bâton dans la main droite.
---------------------------------------------------------------------------]]
AddCSLuaFile()

local function cfg() return LPPolice and LPPolice.Config and LPPolice.Config.Herse end

SWEP.PrintName = "Herse"
SWEP.Author = "Liberty Paris"
SWEP.Category = "Liberty Paris"
SWEP.Purpose = "Arrêter un véhicule en fuite."
SWEP.Instructions = "Clic gauche : dérouler la herse devant toi · E sur la herse : la ramasser"
SWEP.Spawnable = true          -- menu Q (Armes > Liberty Paris), admins seulement : pour tester
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 8
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
local MODELE = "models/libertyparis/police/lp_herse.mdl"
local present = util.IsValidModel(MODELE)
SWEP.ViewModel = present and "models/weapons/c_grenade.mdl" or ""
SWEP.WorldModel = present and MODELE or ""
SWEP.UseHands = true
SWEP.ViewModelFOV = 58
SWEP.AutoSwitchTo = false
SWEP.Weight = 0

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:Initialize() self:SetHoldType("slam") end
function SWEP:ShouldDropOnDie() return false end
function SWEP:Reload() end
function SWEP:SecondaryAttack() end

function SWEP:Deploy()
    local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
    if IsValid(vm) and vm:SelectWeightedSequence(ACT_VM_DRAW) >= 0 then
        self:SendWeaponAnim(ACT_VM_DRAW)
        self.RetourRepos = CurTime() + vm:SequenceDuration()
    end
    return true
end
function SWEP:Think()
    if self.RetourRepos and CurTime() >= self.RetourRepos then
        self.RetourRepos = nil
        local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
        if IsValid(vm) and vm:SelectWeightedSequence(ACT_VM_IDLE) >= 0 then self:SendWeaponAnim(ACT_VM_IDLE) end
    end
end

function SWEP:PrimaryAttack()
    local c = cfg()
    if not c then return end
    self:SetNextPrimaryFire(CurTime() + c.DelaiPose)
    if SERVER then
        local own = self:GetOwner()
        if IsValid(own) and LPPolice.Herse and LPPolice.Herse.Poser then LPPolice.Herse.Poser(own) end
    end
end

if SERVER then return end

---------------------------------------------------------------- modèle en main (même méthode que les serflex)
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

function SWEP:DrawWorldModel(flags)
    local ply = self:GetOwner()
    if not IsValid(ply) then if self.WorldModel ~= "" then self:DrawModel(flags) end return end
    local c = cfg()
    local e = modele(self, "LPModeleMain")
    if not c or not e then return end
    local id = ply:LookupAttachment("anim_attachment_RH")
    local att = id and id > 0 and ply:GetAttachment(id)
    if att then return placer(e, c.EnMain, att.Pos, att.Ang, flags) end
    local idOs = ply:LookupBone("ValveBiped.Bip01_R_Hand")
    local m = idOs and ply:GetBoneMatrix(idOs)
    if m then placer(e, c.EnMain, m:GetTranslation(), Angle(0, ply:EyeAngles().y, 0), flags) end
end

local function cacherGrenade(vm, cache)
    if not IsValid(vm) then return end
    for i = 0, vm:GetBoneCount() - 1 do
        local n = string.lower(vm:GetBoneName(i) or "")
        if string.find(n, "grenade", 1, true) or n:match("[%._]pin$") or n:match("[%._]pin[%._]") then
            vm:ManipulateBoneScale(i, cache and Vector(0.001, 0.001, 0.001) or Vector(1, 1, 1))
        end
    end
end
function SWEP:PreDrawViewModel(vm)
    if self.ViewModel == "" then return true end
    cacherGrenade(vm, true)
end
local MAIN = "ValveBiped.Bip01_R_Hand"
local function matrice(pos, ang) local m = Matrix() m:SetTranslation(pos) m:SetAngles(ang) return m end
function SWEP:ViewModelDrawn(vm)
    local c = cfg()
    local e = modele(self, "LPModeleVue")
    if not c or not e or not IsValid(vm) then return end
    local id = vm:LookupBone(MAIN)
    local mh = id and vm:GetBoneMatrix(id)
    if not mh then return placer(e, c.Vue, EyePos(), EyeAngles()) end
    if not self.LPRef then
        local repos = vm:GetSequence() == vm:SelectWeightedSequence(ACT_VM_IDLE)
        if not repos then self.LPReposVu = nil return end
        self.LPReposVu = self.LPReposVu or RealTime()
        local depuis = RealTime() - self.LPReposVu
        local ply = self:GetOwner()
        local immobile = not IsValid(ply) or ply:GetVelocity():Length2D() < 5
        if depuis < 0.2 or (not immobile and depuis < 1.5) then return end
        self.LPRef = mh:GetInverseTR() * matrice(EyePos(), EyeAngles())
    end
    local m = mh * self.LPRef * matrice(c.Vue.Pos, c.Vue.Ang)
    e:SetModelScale(c.Vue.Echelle or 1, 0)
    e:SetPos(m:GetTranslation())
    e:SetAngles(m:GetAngles())
    e:SetupBones()
    e:DrawModel()
end
local function nettoyer(self)
    self.LPRef, self.LPReposVu = nil, nil
    local ply = self:GetOwner()
    if IsValid(ply) and ply == LocalPlayer() then cacherGrenade(ply:GetViewModel(), false) end
    if IsValid(self.LPModeleMain) then self.LPModeleMain:Remove() end
    if IsValid(self.LPModeleVue) then self.LPModeleVue:Remove() end
end
function SWEP:Holster() nettoyer(self) return true end
function SWEP:OnRemove() nettoyer(self) end

---------------------------------------------------------------- aperçu au sol + aide
local apercu = { t = 0 }
local VERT, ROUGE = Color(92, 184, 120, 200), Color(217, 71, 77, 200)
local VZ = Vector(0, 0, 1.5)

function SWEP:DrawHUD()
    local c = cfg()
    local ply = self:GetOwner()
    if not c or not IsValid(ply) or not LPPolice.Herse then return end
    -- calcul refait 10 fois par seconde (traces), pas à chaque image
    if RealTime() > apercu.t then
        apercu.t = RealTime() + 0.1
        apercu.o, apercu.a, apercu.n = LPPolice.Herse.Calculer(ply)
    end
    local o, a, n = apercu.o, apercu.a, apercu.n
    if o then
        local fin = o + a:Forward() * (n * c.Pas - (c.Pas - c.LongueurBaton))
        cam.Start3D()
            render.DrawLine(o + VZ, fin + VZ, VERT, false)
            local d = a:Right() * 6
            render.DrawLine(o + VZ - d, o + VZ + d, VERT, false)
            render.DrawLine(fin + VZ - d, fin + VZ + d, VERT, false)
        cam.End3D()
    end
    local texte = o and string.format("Clic gauche : dérouler la herse (%d m)  ·  E sur une herse : la ramasser", n)
        or ("Impossible ici : " .. tostring(a or "?"))
    local U = LPPolice.UI
    local x, y = ScrW() / 2, ScrH() - (U and U.S(150) or 150)
    surface.SetFont("DermaDefaultBold")
    local w, h = surface.GetTextSize(texte)
    draw.RoundedBox(8, x - w / 2 - 12, y - 6, w + 24, h + 12, Color(11, 20, 40, 200))
    draw.SimpleText(texte, "DermaDefaultBold", x, y, o and Color(243, 239, 227) or ROUGE, TEXT_ALIGN_CENTER)
end

