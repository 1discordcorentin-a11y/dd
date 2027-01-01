-- oink.industries
-- lua source: addons/lp_carburant/lua/weapons/lp_jerrican.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : jerrican (lp_carburant 1.3.0)
    Clic gauche maintenu en visant une pompe : remplir (payé quand on relâche) ; en visant un véhicule : verser.
    Contenu = chargeur de l'arme (LPCarburant.JerricanEtat) : il suit le bidon dans le sac (lp_inventaire), à la mort, au /drop.
    Logique serveur : lp_carburant/sv_jerrican.lua. Modèle : bidon rouge de Half-Life 2 ; vue 1re personne : mains de
    « c_grenade » (grenade cachée), comme le pistolet de pompe. Réglage : lp_carburant_reglage <jerrican_main|jerrican_vue> …
---------------------------------------------------------------------------]]
AddCSLuaFile()

local function cfg() return LPCarburant and LPCarburant.Config end

SWEP.PrintName = "Jerrican"
SWEP.Author = "Liberty Paris"
SWEP.Category = "Liberty Paris"
SWEP.Instructions = "Clic gauche maintenu : remplir (en visant une pompe) ou verser (en visant un véhicule)"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 8
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.WorldModel = "models/props_junk/gascan001a.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 58
SWEP.Weight = 1
-- le « chargeur » porte le contenu (type × 1000 + décilitres) : jamais affiché, jamais rechargé
SWEP.Primary = { ClipSize = 9999, DefaultClip = 0, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:Initialize()
    -- lp_inventaire : un numéro de série fixe évite d'inscrire chaque bidon rangé au journal des armes
    if SERVER then self.LPInvSerie = "JERRICAN" end
    self:SetHoldType("normal")
end
function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Deploy()
    local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
    if IsValid(vm) and vm:SelectWeightedSequence(ACT_VM_IDLE) >= 0 then self:SendWeaponAnim(ACT_VM_IDLE) end
    return true
end

function SWEP:Think()
    if CLIENT then return end
    local own = self:GetOwner()
    if not IsValid(own) or not LPCarburant or not LPCarburant.Jerrican then return end
    self.LPProprio = own
    LPCarburant.Jerrican(own, self)
end

if SERVER then
    function SWEP:Holster()
        if self.LPSession and LPCarburant.JerricanFin then LPCarburant.JerricanFin(self:GetOwner(), self) end
        return true
    end
    function SWEP:OnRemove()
        if self.LPSession and LPCarburant.JerricanFin then LPCarburant.JerricanFin(self.LPProprio, self) end
    end
    function SWEP:OnDrop()
        if self.LPSession and LPCarburant.JerricanFin then LPCarburant.JerricanFin(self.LPProprio, self) end
    end
    return
end

---------------------------------------------------------------- client : bidon en main
local function bidon(self, cle)
    local c = cfg()
    if IsValid(self[cle]) then return self[cle] end
    if not c then return end
    local e = ClientsideModel(c.Jerrican.Modele, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return end
    e:SetNoDraw(true)
    self[cle] = e
    return e
end

function SWEP:DrawWorldModel(flags)
    local ply = self:GetOwner()
    local c = cfg()
    if not IsValid(ply) or not c then return self:DrawModel(flags) end
    local id = ply:LookupAttachment("anim_attachment_RH")
    local att = id and id > 0 and ply:GetAttachment(id)
    local e = bidon(self, "LPModeleMain")
    if not att or not e then return end
    local r = c.Jerrican.EnMain
    -- La poignée suit la main, le bidon reste vertical même quand le poignet tourne.
    local corps = Angle(0, ply:GetRenderAngles().y, 0)
    local prise, a = LocalToWorld(r.Pos, r.Ang, att.Pos, corps)
    local echelle = r.Echelle or 1
    local pivot = r.Poignee * echelle
    pivot:Rotate(a)
    e:SetModelScale(echelle, 0)
    e:SetPos(prise - pivot)
    e:SetAngles(a)
    e:SetupBones()
    e:DrawModel(flags)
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
function SWEP:PreDrawViewModel(vm) cacherGrenade(vm, true) end
local function matrice(pos, ang) local m = Matrix() m:SetTranslation(pos) m:SetAngles(ang) return m end
function SWEP:ViewModelDrawn(vm)
    local c = cfg()
    local e = bidon(self, "LPModeleVue")
    if not c or not e or not IsValid(vm) then return end
    local r = c.Jerrican.Vue
    local id = vm:LookupBone("ValveBiped.Bip01_R_Hand")
    local mh = id and vm:GetBoneMatrix(id)
    if not mh then return end
    if not self.LPRef then
        if vm:GetSequence() ~= vm:SelectWeightedSequence(ACT_VM_IDLE) then self.LPReposVu = nil return end
        self.LPReposVu = self.LPReposVu or RealTime()
        if RealTime() - self.LPReposVu < 0.03 then return end
        self.LPRef = mh:GetInverseTR() * matrice(EyePos(), EyeAngles())
    end
    local m = mh * self.LPRef * matrice(r.Pos, r.Ang)
    e:SetModelScale(r.Echelle or 1, 0)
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

---------------------------------------------------------------- client : aide
local policeHUD
hook.Add("LPHud_Echelle", "LPCarburant.Jerrican", function() policeHUD = nil end)
function SWEP:DrawHUD()
    local H, C = LPHud, LPCarburant
    local c = cfg()
    if not H or not c or not C.JerricanEtat then return end
    local S = H.S
    local typ, l = C.JerricanEtat(self)
    local carb = typ and c.Carburants[typ]
    local ply = LocalPlayer()
    local tr = ply:GetEyeTrace()
    local lignes = {}
    lignes[1] = { string.format("Jerrican · %s / %d L%s", C.L(l), c.Jerrican.Capacite, carb and (" · " .. carb.court) or " · vide"), { 243, 239, 227 } }
    local ent = tr.Entity
    local proche = tr.HitPos:DistToSqr(ply:EyePos()) < (c.Jerrican.Viser + 60) ^ 2
    if IsValid(ent) and proche and ent:GetClass() == "lp_carburant_pompe" then
        local tp = ent:GetNW2String("LPType")
        local ok = not typ or typ == tp
        lignes[2] = { ok and string.format("Maintiens clic gauche pour remplir · %s €/L", string.format("%.3f", C.Prix(tp)):gsub("%.", ","))
            or "Autre carburant dans le bidon : vide-le d'abord", ok and { 92, 184, 120 } or { 217, 71, 77 } }
    else
        local v = proche and C.VehiculeDe(ent)
        if v and C.Litres(v) >= 0 then
            local ok = typ == C.Type(v)
            lignes[2] = { string.format("Réservoir : %s / %d L", C.L(C.Litres(v)), C.Reservoir(v)), { 155, 164, 185 } }
            lignes[3] = { ok and "Maintiens clic gauche pour verser" or (typ and "Mauvais carburant" or "Jerrican vide"), ok and { 92, 184, 120 } or { 217, 71, 77 } }
        else
            lignes[2] = { "Vise une pompe pour le remplir, ou un véhicule pour verser", { 155, 164, 185 } }
        end
    end
    policeHUD = policeHUD or (H.Police and H.Police("CarbHUD", 600, 14)) or "DermaDefaultBold"
    local hl = S(22)
    local w = 0
    for _, li in ipairs(lignes) do w = math.max(w, H.Largeur(li[1], policeHUD)) end
    w = w + S(32)
    local x, y = ScrW() / 2 - w / 2, ScrH() - S(170) - #lignes * hl
    H.Boite(x, y, w, #lignes * hl + S(16), S(10), { 11, 20, 40 }, 215)
    H.Boite(x, y, S(4), #lignes * hl + S(16), S(2), carb and carb.couleur or { 120, 120, 120 }, 255)
    for i, li in ipairs(lignes) do H.Texte(li[1], policeHUD, ScrW() / 2, y + S(8) + (i - 1) * hl, li[2], 255, 1) end
end

