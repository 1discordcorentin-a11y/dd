-- oink.industries
-- lua source: addons/lp_bar/lua/weapons/lp_bar_boisson.lua
--[[-------------------------------------------------------------------------
    lp_bar_boisson : verre en main (donné quand le client prend son verre au comptoir)
    Clic gauche : une gorgée (alcool ajouté par le serveur) · Clic droit : lâcher le verre par terre (2.3.0, avant : retiré)
    · R : le ranger dans le sac à dos (2.3.0). Pas de /drop.
    Rendu :
      1re personne : mains du modèle c_grenade (grenade cachée) qui tiennent le verre ; pendant une gorgée, le bras
                     monte et le verre bascule vers la bouche (GetViewModelPosition).
      3e personne  : verre droit dans la main droite (attache anim_attachment_RH) ; pendant une gorgée (vue par TOUS
                     les joueurs, NetworkVar GorgeeT0), bras levés (posture « camera ») et verre incliné à la bouche.
    Modèles : pack « Liberty Paris - Bar » s'il est installé, sinon modèles HL2 (LPBar.ModeleBoisson).
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName = "Verre"
SWEP.Author = "Liberty Paris"
SWEP.Category = "Liberty Paris"
SWEP.Instructions = "Clic gauche : boire. Clic droit : poser par terre. R : ranger dans le sac."
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 7
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.WorldModel = "models/props_junk/PopCan01a.mdl"   -- jamais dessiné tel quel : DrawWorldModel dessine la vraie boisson
SWEP.ViewModelFOV = 58
SWEP.UseHands = true
SWEP.DrawCrosshair = false
SWEP.DrawAmmo = false
SWEP.HoldType = "slam"
SWEP.Primary.ClipSize, SWEP.Primary.DefaultClip, SWEP.Primary.Automatic, SWEP.Primary.Ammo = -1, -1, false, "none"
SWEP.Secondary.ClipSize, SWEP.Secondary.DefaultClip, SWEP.Secondary.Automatic, SWEP.Secondary.Ammo = -1, -1, false, "none"

local function T() return LPBar.Config.Tenue end

function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Boisson")
    self:NetworkVar("Int", 1, "Gorgees")
    self:NetworkVar("Float", 0, "GorgeeT0")
end

function SWEP:Initialize()
    -- deux postures : verre tenu (slam) et bras levés pendant la gorgée (camera)
    self:SetHoldType("camera")
    self.LPActBoire = table.Copy(self.ActivityTranslate or {})
    self:SetHoldType(self.HoldType)
    self.LPActTenir = table.Copy(self.ActivityTranslate or {})
end

-- 0 → 1 → 0 pendant une gorgée (partagé : même calcul chez tous les joueurs grâce à GorgeeT0)
function SWEP:LPLevee()
    local d = T().Gorgee.Duree
    local t = (CurTime() - self:GetGorgeeT0()) / d
    if t <= 0 or t >= 1 then return 0 end
    return math.sin(t * math.pi) ^ 0.8
end

function SWEP:TranslateActivity(act)
    local tbl = (self:LPLevee() > 0.15 and self.LPActBoire) or self.LPActTenir or self.ActivityTranslate
    if tbl and tbl[act] ~= nil then return tbl[act] end
    return -1
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    self:SetNextPrimaryFire(CurTime() + 0.6)
    -- 1.3.0 : après la sortie, on passe à l'animation de repos (sinon la main reste figée sur la fin de la sortie)
    local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
    self.LPIdle = CurTime() + ((IsValid(vm) and vm:SequenceDuration()) or 0.5)
    return true
end

function SWEP:Think()
    if self.LPIdle and CurTime() >= self.LPIdle then
        self.LPIdle = nil
        self:SendWeaponAnim(ACT_VM_IDLE)
    end
end

function SWEP:PrimaryAttack()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    local d = T().Gorgee.Duree
    self:SetNextPrimaryFire(CurTime() + d + 0.5)
    self:SetNextSecondaryFire(CurTime() + d)
    self:SetGorgeeT0(CurTime())
    if CLIENT then return end
    local b = LPBar.Boisson(self:GetBoisson())
    if not b or self:GetGorgees() <= 0 then LPBar.RetirerVerre(ply, self) return end
    timer.Simple(d * 0.35, function()
        if IsValid(ply) then ply:EmitSound("npc/barnacle/barnacle_gulp" .. math.random(1, 2) .. ".wav", 55, math.random(112, 125), 0.55) end
    end)
    LPBar.Boire(ply, (b.alcool or 0) / math.max(1, b.gorgees))
    if LPBar.Desalterer then LPBar.Desalterer(ply, b) end   -- 2.2.0 : soif
    self:SetGorgees(self:GetGorgees() - 1)
    if self:GetGorgees() <= 0 then
        timer.Simple(d, function()
            if IsValid(self) and IsValid(ply) and self:GetOwner() == ply then
                LPBar.Notifier(ply, 0, "Verre terminé.", 2)
                LPBar.RetirerVerre(ply, self)
            end
        end)
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 1)
    if CLIENT then return end
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    LPBar.Lacher(ply, self)
end

function SWEP:Reload()
    if (self.LPProchainR or 0) > CurTime() then return end
    self.LPProchainR = CurTime() + 1
    if CLIENT then return end
    local ply = self:GetOwner()
    if IsValid(ply) and self:GetGorgeeT0() + LPBar.Config.Tenue.Gorgee.Duree < CurTime() then LPBar.RangerSac(ply, self) end
end

if CLIENT then
    local modeles = {}
    local function modele(chemin)
        local m = modeles[chemin]
        if not IsValid(m) then
            m = ClientsideModel(chemin, RENDERGROUP_BOTH)
            if not IsValid(m) then return nil end
            m:SetNoDraw(true)
            modeles[chemin] = m
        end
        return m
    end
    local function matrice(pos, ang) local m = Matrix() m:SetTranslation(pos) m:SetAngles(ang) return m end
    -- place le modèle pour que son CENTRE soit en p (origine sous le pied pour le pack, au centre pour HL2)
    local function placer(m, p, a)
        m:SetAngles(a)
        m:SetPos(p)
        m:SetPos(p - (m:LocalToWorld(m:OBBCenter()) - p))
    end
    -- réglage local en jeu (lp_bar_reglage)
    local reglage = {}

    function SWEP:LPModele()
        local b = LPBar.Boisson(self:GetBoisson())
        return b and modele(LPBar.ModeleBoisson(b))
    end

    ------------------------------------------------------------ 1re personne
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

    -- la gorgée : tout le bras monte vers la bouche et le poignet bascule
    function SWEP:GetViewModelPosition(pos, ang)
        local k = self:LPLevee()
        if k <= 0 then return pos, ang end
        local g = T().Gorgee
        ang = Angle(ang.p, ang.y, ang.r)
        pos = pos + ang:Up() * g.Monte * k - ang:Forward() * g.Recul * k - ang:Right() * 2.2 * k
        ang:RotateAroundAxis(ang:Right(), g.Inclinaison * k)
        ang:RotateAroundAxis(ang:Forward(), -10 * k)
        return pos, ang
    end

    -- 2.0.1 : le verre suit la MAIN. Config.Tenue.Vue donne où il doit être à l'écran (repère caméra : avant, gauche,
    -- haut = centre du verre) quand la main est au repos ; à la première image de repos on mesure où ça tombe par
    -- rapport à l'os de la main (calibrage, gardé pour toute la session), puis le verre est porté par la main :
    -- il bouge avec le balancement, la sortie de l'arme et la gorgée.
    local calibre   -- { pos, ang } du verre dans le repère de l'os de la main
    local function repos(vm)
        local seq = vm:GetSequence()
        return seq and seq >= 0 and vm:GetSequenceActivity(seq) == ACT_VM_IDLE
    end
    function SWEP:ViewModelDrawn(vm)
        local m = self:LPModele()
        if not m or not IsValid(vm) then return end
        local id = vm:LookupBone("ValveBiped.Bip01_R_Hand")
        local mh = id and vm:GetBoneMatrix(id)
        local p, a
        if mh then
            local hp, ha = mh:GetTranslation(), mh:GetAngles()
            if not calibre and self:LPLevee() <= 0 and repos(vm) then
                local v = reglage.vue or T().Vue
                local cp, ca = LocalToWorld(v.Pos, v.Ang, EyePos(), EyeAngles())
                local lp, la = WorldToLocal(cp, ca, hp, ha)
                calibre = { lp, la }
            end
            if calibre then p, a = LocalToWorld(calibre[1], calibre[2], hp, ha) end
        end
        if not p then
            -- pas encore calibré (sortie de l'arme la toute première fois) ou pas d'os : repère caméra
            if mh then return end
            local v = reglage.vue or T().Vue
            local cp, ca = self:GetViewModelPosition(EyePos(), EyeAngles())
            p, a = LocalToWorld(v.Pos, v.Ang, cp, ca)
        end
        placer(m, p, a)
        m:SetupBones()
        m:DrawModel()
    end
    function LPBar.RecalibrerVerre() calibre = nil end

    local function nettoyer(self)
        local ply = self:GetOwner()
        if IsValid(ply) and ply == LocalPlayer() then cacherGrenade(ply:GetViewModel(), false) end
    end
    function SWEP:Holster() nettoyer(self) return true end
    function SWEP:OnRemove() nettoyer(self) end

    ------------------------------------------------------------ 3e personne (vu par tous les joueurs)
    function SWEP:DrawWorldModel()
        local ply = self:GetOwner()
        -- 2.0.0 : son propre verre en 1re personne n'est jamais dessiné ici (corps visible par un autre addon :
        -- le verre de 3e personne apparaissait au-dessus de la caméra)
        if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
        local m = self:LPModele()
        if not m then return end
        if not IsValid(ply) then
            placer(m, self:GetPos(), self:GetAngles()) m:SetupBones() m:DrawModel()
            return
        end
        local w = reglage.main or T().Main
        local base = Angle(0, ply:EyeAngles().y, 0)
        local pMain
        local id = ply:LookupAttachment("anim_attachment_RH")
        local att = id and id > 0 and ply:GetAttachment(id)
        if att then
            pMain = att.Pos
        else
            local os = ply:LookupBone("ValveBiped.Bip01_R_Hand")
            local mat = os and ply:GetBoneMatrix(os)
            if not mat then return end
            pMain = mat:GetTranslation()
        end
        pMain = pMain + base:Forward() * w.Pos.x + base:Right() * -w.Pos.y + base:Up() * w.Pos.z
        local a = Angle(base.p + w.Ang.p, base.y + w.Ang.y, base.r + w.Ang.r)
        -- gorgée : le verre va à la bouche et s'incline vers le visage
        local k = self:LPLevee()
        if k > 0 then
            local idb = ply:LookupAttachment("mouth")
            local ab = idb and idb > 0 and ply:GetAttachment(idb)
            local bouche = ab and ab.Pos or (ply:EyePos() - Vector(0, 0, 3))
            local cible = bouche + base:Forward() * 3.2 - Vector(0, 0, 2.6)
            pMain = LerpVector(k, pMain, cible)
            a:RotateAroundAxis(base:Right(), T().Gorgee.InclinaisonVerre * k)
        end
        placer(m, pMain, a)
        m:SetupBones()
        m:DrawModel()
    end

    ------------------------------------------------------------ aide en bas de l'écran
    function SWEP:DrawHUD()
        local H = LPHud
        local b = LPBar.Boisson(self:GetBoisson())
        if not H or not b then return end
        local S = H.S
        self.LPPol = self.LPPol or H.Police("BarVerreHud", 600, 13)
        local n = self:GetGorgees()
        local texte = b.nom .. " · " .. n .. " gorgée" .. (n > 1 and "s" or "") .. "  ·  clic gauche : boire  ·  clic droit : poser  ·  R : sac"
        local w, h = H.Largeur(texte, self.LPPol) + S(32), S(30)
        local y = (H.BasY and H.BasY("lp_bar_verre", h, 20)) or (math.floor(ScrH() * 0.86) - h)
        H.Boite((ScrW() - w) / 2, y, w, h, S(9), { 11, 20, 40 }, 215)
        H.Texte(texte, self.LPPol, ScrW() / 2, y + (h - H.Hauteur(self.LPPol)) / 2, { 243, 239, 227 }, 255, 1)
    end

    -- lp_bar_reglage vue|main x y z [tangage lacet roulis] : essai local du placement (à recopier dans sh_config, Tenue)
    concommand.Add("lp_bar_reglage", function(_, _, a)
        local quoi = a[1]
        if quoi ~= "vue" and quoi ~= "main" then
            print("lp_bar_reglage vue|main x y z [tangage lacet roulis]   ·   lp_bar_reglage raz")
            if quoi == "raz" then reglage = {} LPBar.RecalibrerVerre() end
            return
        end
        local n = function(i) return tonumber(a[i]) or 0 end
        reglage[quoi] = { Pos = Vector(n(2), n(3), n(4)), Ang = Angle(n(5), n(6), n(7)) }
        if quoi == "vue" then LPBar.RecalibrerVerre() end   -- 2.0.1 : nouveau calibrage sur la main
        print(string.format("[lp_bar] %s = { Pos = Vector(%s, %s, %s), Ang = Angle(%s, %s, %s) }", quoi == "vue" and "Vue" or "Main", n(2), n(3), n(4), n(5), n(6), n(7)))
    end)
end

