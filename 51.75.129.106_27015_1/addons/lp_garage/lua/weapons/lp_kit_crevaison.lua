-- oink.industries
-- lua source: addons/lp_garage/lua/weapons/lp_kit_crevaison.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : kit anti-crevaison (lp_garage, lot 4, décision du 23/10)
    Viser une roue crevée d'un véhicule Glide à l'arrêt, maintenir clic gauche Config.Kit.Duree secondes :
    la roue est réparée (Glide : roue:Repair()) et le kit est consommé. S'arrête si on bouge, si on vise ailleurs,
    si le véhicule roule ou si on relâche. Une seule roue par kit.
    Le serveur décide de tout (Think de l'arme, côté serveur) ; le client affiche l'aide et la progression.
    Vendu dans le menu F4 (README : bloc à ajouter dans darkrp_customthings/entities.lua). Se range dans le sac.
    Modèle maison « lp_kit_crevaison.mdl » (pack lp_herse_contenu) ; vue 1re personne : mains de « c_grenade ».
---------------------------------------------------------------------------]]
AddCSLuaFile()

local function cfg() return LPGarage and LPGarage.Config and LPGarage.Config.Kit end

SWEP.PrintName = "Kit anti-crevaison"
SWEP.Author = "Liberty Paris"
SWEP.Category = "Liberty Paris"
SWEP.Purpose = "Réparer un pneu crevé."
SWEP.Instructions = "Vise une roue crevée et maintiens clic gauche"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 5
SWEP.SlotPos = 4
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
local MODELE = "models/libertyparis/vehicules/lp_kit_crevaison.mdl"
local present = util.IsValidModel(MODELE)
SWEP.ViewModel = present and "models/weapons/c_grenade.mdl" or ""
SWEP.WorldModel = present and MODELE or "models/props_junk/PopCan01a.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 58
SWEP.AutoSwitchTo = false
SWEP.Weight = 0

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:SetupDataTables()
    self:NetworkVar("Float", 0, "Debut")     -- 0 = pas de réparation en cours
    self:NetworkVar("Entity", 0, "Roue")
end

function SWEP:Initialize() self:SetHoldType("slam") end
function SWEP:PrimaryAttack() end            -- tout se passe dans Think (maintenir le clic)
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

local function vehiculeDe(e)
    if not IsValid(e) then return nil end
    if e.IsGlideVehicle then return e end
    local p = e:GetParent()
    if IsValid(p) and p.IsGlideVehicle then return p end
end

-- roue crevée visée (la plus proche du point visé) → roue, véhicule ; ou nil, raison
function SWEP:LPCible()
    local c = cfg()
    local ply = self:GetOwner()
    if not c or not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return nil end
    local tr = ply:GetEyeTrace()
    if tr.HitPos:DistToSqr(ply:EyePos()) > c.Distance ^ 2 then return nil end
    local v = vehiculeDe(tr.Entity)
    if not v or not istable(v.wheels) then return nil end
    local meilleure, md = nil, c.Roue ^ 2
    for _, r in pairs(v.wheels) do
        if IsValid(r) and r.IsBlown and r:IsBlown() then
            local d = r:GetPos():DistToSqr(tr.HitPos)
            if d < md then meilleure, md = r, d end
        end
    end
    if not meilleure then return nil, v end
    return meilleure, v
end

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
    if SERVER then self:LPServeur() end
end

if SERVER then
    function SWEP:LPArreter(son)
        if self:GetDebut() > 0 and son then self:EmitSound("player/sprayer.wav", 50, 70) end
        self:SetDebut(0)
        self:SetRoue(NULL)
        if self.LPSon then self.LPSon:Stop() self.LPSon = nil end
    end

    function SWEP:LPServeur()
        local c = cfg()
        local ply = self:GetOwner()
        if not c or not IsValid(ply) then return end
        if not ply:KeyDown(IN_ATTACK) then
            if self:GetDebut() > 0 then self:LPArreter(true) end
            return
        end
        local r, v = self:LPCible()
        local ok = r ~= nil and ply:GetVelocity():Length2D() <= c.Bouger
            and v:GetVelocity():Length() <= c.VehiculeArret
        if not ok then
            if self:GetDebut() > 0 then self:LPArreter(true) end
            if v and not r and LPCore.Delai(ply, "kit_msg", 3) then LPGarage.Notifier(ply, 1, "Vise une roue crevée.", 2)
            elseif r and LPCore.Delai(ply, "kit_msg", 3) then LPGarage.Notifier(ply, 1, "Le véhicule doit être à l'arrêt et toi immobile.", 3) end
            return
        end
        if self:GetRoue() ~= r or self:GetDebut() <= 0 then
            self:SetRoue(r)
            self:SetDebut(CurTime())
            if self.LPSon then self.LPSon:Stop() end
            self.LPSon = CreateSound(ply, "ambient/gas/steam_loop1.wav")
            if self.LPSon then self.LPSon:PlayEx(0.35, 140) end
            return
        end
        if CurTime() - self:GetDebut() < c.Duree then return end
        -- réparé : une roue, le kit est consommé
        self:LPArreter(false)
        r:Repair()
        r:EmitSound("physics/rubber/rubber_tire_impact_soft" .. math.random(1, 3) .. ".wav", 70)
        LPGarage.Notifier(ply, 0, "Pneu réparé.", 3)
        if LPGarage.Journal then
            LPGarage.Journal("kit", ply, string.format("%s répare un pneu (%s) avec un kit anti-crevaison", ply:Nick(), v:GetClass()))
        end
        hook.Run("LPGarage_PneuRepare", ply, v, r)
        ply:StripWeapon(self:GetClass())
    end

    function SWEP:Holster() self:LPArreter(false) return true end
    function SWEP:OnRemove() self:LPArreter(false) end
    return
end

---------------------------------------------------------------- client : modèle en main (même méthode que les serflex)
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
    if not IsValid(ply) then self:DrawModel(flags) return end
    local c = cfg()
    local e = modele(self, "LPModeleMain")
    if not c or not e then return end
    local id = ply:LookupAttachment("anim_attachment_RH")
    local att = id and id > 0 and ply:GetAttachment(id)
    if att then return placer(e, c.EnMain, att.Pos, att.Ang, flags) end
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
local function matrice(pos, ang) local m = Matrix() m:SetTranslation(pos) m:SetAngles(ang) return m end
function SWEP:ViewModelDrawn(vm)
    local c = cfg()
    local e = modele(self, "LPModeleVue")
    if not c or not e or not IsValid(vm) then return end
    local id = vm:LookupBone("ValveBiped.Bip01_R_Hand")
    local mh = id and vm:GetBoneMatrix(id)
    if not mh then return placer(e, c.Vue, EyePos(), EyeAngles()) end
    if not self.LPRef then
        local repos = vm:GetSequence() == vm:SelectWeightedSequence(ACT_VM_IDLE)
        if not repos then self.LPReposVu = nil return end
        self.LPReposVu = self.LPReposVu or RealTime()
        if RealTime() - self.LPReposVu < 0.2 then return end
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

-- réglage en jeu (client, sans redémarrer) : lp_garage_modele_reglage <kit_main|kit_vue> x y z pitch yaw roll [échelle]
-- le placement de la vue est mesuré à la sortie de l'objet : ranger puis ressortir le kit après un réglage
local CLES = { kit_main = "EnMain", kit_vue = "Vue" }
concommand.Add("lp_garage_modele_reglage", function(_, _, args)
    local cle, c = CLES[args[1] or ""], cfg()
    if not cle or not c then return print("Usage : lp_garage_modele_reglage <kit_main|kit_vue> x y z pitch yaw roll [échelle]") end
    local r = c[cle]
    local n = {}
    for i = 2, 8 do n[i - 1] = tonumber(args[i]) end
    if n[1] and n[2] and n[3] and n[4] and n[5] and n[6] then
        r.Pos = Vector(n[1], n[2], n[3])
        r.Ang = Angle(n[4], n[5], n[6])
        r.Echelle = math.Clamp(n[7] or r.Echelle or 1, 0.1, 3)
    end
    print(string.format("%s = { Pos = Vector(%g, %g, %g), Ang = Angle(%g, %g, %g), Echelle = %g },",
        cle, r.Pos.x, r.Pos.y, r.Pos.z, r.Ang.p, r.Ang.y, r.Ang.r, r.Echelle or 1))
end)

---------------------------------------------------------------- client : aide et progression
function SWEP:DrawHUD()
    local c = cfg()
    local H = LPHud
    if not c or not H then return end
    local U = LPGarage.UI
    local S = H.S
    local cx, cy = ScrW() / 2, ScrH() / 2
    local debut = self:GetDebut()
    if debut > 0 then
        local k = math.Clamp((CurTime() - debut) / c.Duree, 0, 1)
        local w, h = S(220), S(8)
        H.Boite(cx - w / 2 - S(8), cy + S(40), w + S(16), h + S(36), S(10), U and U.C.Marine or { 11, 20, 40 }, 220)
        if U then H.Texte("Réparation du pneu…", U.P.Petit, cx, cy + S(46), U.C.Ivoire, 255, 1) end
        H.Boite(cx - w / 2, cy + S(66), w, h, S(4), U and U.C.Carte or { 19, 30, 54 }, 255)
        H.Boite(cx - w / 2, cy + S(66), math.max(S(8), w * k), h, S(4), U and U.C.Vert or { 92, 184, 120 }, 255)
        return
    end
    local r = self:LPCible()
    local texte = r and "Maintiens clic gauche pour réparer ce pneu" or "Vise une roue crevée d'un véhicule à l'arrêt"
    if not U then return end
    local w = H.Largeur(texte, U.P.Petit) + S(20)
    H.Boite(cx - w / 2, cy + S(40), w, U.L.Petit + S(10), S(8), U.C.Marine, 200)
    H.Texte(texte, U.P.Petit, cx, cy + S(45), r and U.C.Ivoire or U.C.Doux, 255, 1)
end

