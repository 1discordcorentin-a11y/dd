-- oink.industries
-- lua source: addons/lp_carburant/lua/weapons/lp_pistolet_carburant.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : pistolet de pompe à carburant (lp_carburant)
    Donné par la pompe (E), retiré quand on le raccroche. Ne se jette pas, ne se range pas dans le sac.
    Maintenir clic gauche en visant un véhicule : le serveur remplit (lp_carburant/sv_plein.lua, C.Remplir).
    Changer d'arme = raccrocher (et payer).
    Modèle maison « lp_pistolet.mdl » (pack lp_carburant_contenu), habillage selon le carburant ;
    vue 1re personne : mains de « c_grenade » (la grenade est cachée), même méthode que le kit anti-crevaison.
---------------------------------------------------------------------------]]
AddCSLuaFile()

local function cfg() return LPCarburant and LPCarburant.Config end

SWEP.PrintName = "Pistolet de pompe"
SWEP.Author = "Liberty Paris"
SWEP.Category = "Liberty Paris"
SWEP.Instructions = "Vise le véhicule et maintiens clic gauche · E sur la pompe : raccrocher"
SWEP.Spawnable = false
SWEP.Slot = 5
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
local MODELE = "models/libertyparis/carburant/lp_pistolet.mdl"
local present = util.IsValidModel(MODELE)
SWEP.ViewModel = present and "models/weapons/c_grenade.mdl" or ""
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.ViewModelFOV = 58
SWEP.AutoSwitchTo = true
SWEP.Weight = 0
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:SetupDataTables() self:NetworkVar("Entity", 0, "Pompe") end
function SWEP:Initialize() self:SetHoldType("pistol") end
function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end
function SWEP:ShouldDropOnDie() return false end

-- pas d'animation de sortie : la main est tout de suite au repos et le pistolet s'affiche aussitôt (23/10 : il apparaissait
-- 2 s après, le temps de l'animation de sortie de la grenade puis de la mesure main ↔ caméra)
function SWEP:Deploy()
    local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
    if IsValid(vm) and vm:SelectWeightedSequence(ACT_VM_IDLE) >= 0 then self:SendWeaponAnim(ACT_VM_IDLE) end
    return true
end

function SWEP:Think()
    if self.RetourRepos and CurTime() >= self.RetourRepos then
        self.RetourRepos = nil
        local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
        if IsValid(vm) and vm:SelectWeightedSequence(ACT_VM_IDLE) >= 0 then self:SendWeaponAnim(ACT_VM_IDLE) end
    end
    if CLIENT then return end
    local own = self:GetOwner()
    if not IsValid(own) then return end
    if own:KeyDown(IN_ATTACK) then LPCarburant.Remplir(own, self) else self.LPDernier = nil end
end

if SERVER then
    -- changer d'arme = raccrocher (on ne retire pas l'arme pendant son propre Holster : une image plus tard)
    function SWEP:Holster()
        local own = self:GetOwner()
        timer.Simple(0, function()
            if IsValid(own) and own.LPCarbPompe and (not IsValid(self) or own:GetActiveWeapon() ~= self) then
                LPCarburant.Raccrocher(own, "pistolet rangé")
            end
        end)
        return true
    end
    return
end

---------------------------------------------------------------- client : modèle en main
local function modele(self, cle)
    local c = cfg()
    if IsValid(self[cle]) then return self[cle] end
    if not c or not util.IsValidModel(c.ModelePistolet) then return end
    local e = ClientsideModel(c.ModelePistolet, RENDERGROUP_OPAQUE)
    if not IsValid(e) then return end
    e:SetNoDraw(true)
    local p = self:GetPompe()
    local carb = IsValid(p) and c.Carburants[p:GetNW2String("LPType")]
    if carb then e:SetSkin(carb.skin) end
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
    return p, a
end

-- 3e personne : dans la main droite ; on note le bout du tuyau pour la pompe (lp_carburant_pompe dessine le tuyau)
function SWEP:DrawWorldModel(flags)
    local ply = self:GetOwner()
    local c = cfg()
    if not IsValid(ply) or not c then return end
    local id = ply:LookupAttachment("anim_attachment_RH")
    local att = id and id > 0 and ply:GetAttachment(id)
    if not att then return end
    local e = modele(self, "LPModeleMain")
    local p, a
    if e then p, a = placer(e, c.EnMain, att.Pos, att.Ang, flags) else p, a = att.Pos, att.Ang end
    ply.LPCarbBout = LocalToWorld(c.BoutTuyau, angle_zero, p, a)
    ply.LPCarbBoutT = RealTime()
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
        if RealTime() - self.LPReposVu < 0.03 then return end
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

-- réglage en jeu : lp_carburant_reglage <main|vue> x y z pitch yaw roll [échelle] (ranger puis reprendre le pistolet)
concommand.Add("lp_carburant_reglage", function(_, _, args)
    local c = cfg()
    local cle = ({ main = "EnMain", vue = "Vue", support = "Support", jerrican_main = "EnMain", jerrican_vue = "Vue" })[args[1] or ""]
    if not cle or not c then return print("Usage : lp_carburant_reglage <main|vue|support|jerrican_main|jerrican_vue> x y z pitch yaw roll [échelle]") end
    local r = string.find(args[1], "jerrican", 1, true) and c.Jerrican[cle] or c[cle]
    -- le bidon recalcule sa référence main ↔ caméra au prochain dessin
    local w = IsValid(LocalPlayer()) and LocalPlayer():GetActiveWeapon()
    if IsValid(w) then w.LPRef = nil end
    local n = {}
    for i = 2, 8 do n[i - 1] = tonumber(args[i]) end
    if n[1] and n[2] and n[3] and n[4] and n[5] and n[6] then
        r.Pos, r.Ang = Vector(n[1], n[2], n[3]), Angle(n[4], n[5], n[6])
        if n[7] then r.Echelle = math.Clamp(n[7], 0.1, 3) end
    end
    print(string.format("%s = { Pos = Vector(%g, %g, %g), Ang = Angle(%g, %g, %g)%s },", cle, r.Pos.x, r.Pos.y, r.Pos.z,
        r.Ang.p, r.Ang.y, r.Ang.r, r.Echelle and (", Echelle = " .. r.Echelle) or ""))
end)

---------------------------------------------------------------- client : aide
local policeHUD
hook.Add("LPHud_Echelle", "LPCarburant.Pistolet", function() policeHUD = nil end)
function SWEP:DrawHUD()
    local H, C = LPHud, LPCarburant
    local c = cfg()
    if not H or not c then return end
    local S = H.S
    local pompe = self:GetPompe()
    local carb = IsValid(pompe) and c.Carburants[pompe:GetNW2String("LPType")]
    if not carb then return end
    local ply = LocalPlayer()
    local v = C.VehiculeDe(ply:GetEyeTrace().Entity)
    if v and ply:GetEyeTrace().HitPos:DistToSqr(ply:EyePos()) > (c.Viser + 60) ^ 2 then v = nil end
    local lignes = {}
    lignes[#lignes + 1] = { string.format("%s · %s L · %s", carb.court, C.L(pompe:GetNW2Float("LPLitres", 0)), C.Euros(pompe:GetNW2Float("LPMontant", 0))), { 243, 239, 227 } }
    if v and C.Litres(v) >= 0 then
        local t = c.Carburants[C.Type(v)]
        local ok = C.Type(v) == pompe:GetNW2String("LPType")
        lignes[#lignes + 1] = { string.format("Réservoir : %s / %d L (%s)", C.L(C.Litres(v)), C.Reservoir(v), t and t.nom or "?"), ok and { 155, 164, 185 } or { 217, 71, 77 } }
        lignes[#lignes + 1] = { ok and "Maintiens clic gauche pour remplir" or "Mauvais carburant : le pistolet ne rentre pas", ok and { 92, 184, 120 } or { 217, 71, 77 } }
    else
        lignes[#lignes + 1] = { "Vise le véhicule (moteur coupé) · E sur la pompe : raccrocher et payer", { 155, 164, 185 } }
    end
    policeHUD = policeHUD or (H.Police and H.Police("CarbHUD", 600, 14)) or "DermaDefaultBold"
    local police = policeHUD
    local hl = S(22)
    local w = 0
    for _, l in ipairs(lignes) do w = math.max(w, H.Largeur(l[1], police)) end
    w = w + S(32)
    local x, y = ScrW() / 2 - w / 2, ScrH() - S(170) - #lignes * hl
    H.Boite(x, y, w, #lignes * hl + S(16), S(10), { 11, 20, 40 }, 215)
    H.Boite(x, y, S(4), #lignes * hl + S(16), S(2), carb.couleur, 255)
    for i, l in ipairs(lignes) do H.Texte(l[1], police, ScrW() / 2, y + S(8) + (i - 1) * hl, l[2], 255, 1) end
end

