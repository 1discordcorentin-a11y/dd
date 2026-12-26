-- oink.industries
-- lua source: addons/lbdh_pistolet_signal/lua/weapons/lbdh_signal_base.lua
--[[ LBDH - Pistolet de signalisation, base commune (voir lua/autorun/lbdh_signal.lua).

     Sous la base ARC9 depuis le 04/11 (catégorie « ARC9 - La Bataille des
     Haies »), comme les autres armes. Un coup, puis rechargement automatique.
     Clic droit : viser. Couleur (19/12, demande d'Antonio) : emplacement
     « FUSÉE » du menu de customisation d'ARC9 (accessoires lbdh_fusee_rouge,
     _verte, _blanche : arc9/common/attachments_bulk/lbdh_fusee_signal.lua) ;
     son nom s'affiche dans le HUD (« (ROUGE) »). La couleur se lit au moment
     du tir : changer de cartouche ne coûte pas de fusée. Avant le 19/12 : un
     mode de tir par couleur.
     Munitions (18/12) : LBDH_Signal.FuseesParKit (2) par kit, plus d'illimité.

     Sons : tir et tir lointain de la Sturmpistole d'Enlisted, rechargement
     LP34 de Day of Infamy (pack ARC9 LBDH : sound/weapons/arc9_lbdh/signal et
     sound/weapons/arc9_doi/flaregun/handling).

     Vue à la 1re personne : le viewmodel du .357 de HL2 garde ses animations
     (mains, recul, rechargement) mais son revolver est caché (os « Python » et
     ses enfants, Hook_HideBones) et notre modèle est dessiné dans la main
     droite. Vue des autres : même modèle accroché à la main du joueur.

     Rechargement visible (18/12) : un pistolet peut donner un modèle articulé
     (SWEP.ModeleVue, os « canon » et « cartouche », réglages SWEP.Charniere) :
     au rechargement, le canon bascule, la douille sort, une fusée entre, le
     canon se referme, calés sur les temps du rechargement du .357 (plus bas).
     En vue à la 1re personne le temps se lit sur la séquence du viewmodel ;
     vu par les autres, depuis le début du rechargement (GetReloading). ]]

AddCSLuaFile()
DEFINE_BASECLASS("arc9_base")

SWEP.Base = "arc9_base"
SWEP.Spawnable = false
SWEP.Category = "ARC9 - La Bataille des Haies"
SWEP.PrintName = "Pistolet de signalisation"
SWEP.Class = "Pistol" -- famille ARC9 ; le holster automatique (lbdh_weapon_holster) le range en pistolet
SWEP.Description = [[Pistolet lance-fusées, deux fusées par kit. Trois couleurs, au choix dans le menu de customisation : leur sens se décide en RP.]]
SWEP.Credits = { Author = "LBDH", Assets = "Enlisted (modèle, sons de tir), New World Interactive (rechargement)" }

SWEP.LBDH_Signal = true

-- Réglés par chaque pistolet : modèle, place dans la main du viewmodel (Vue*)
-- et dans celle du joueur vu par les autres (Main*), par rapport à l'os
-- ValveBiped.Bip01_R_Hand.
SWEP.Modele = "models/lbdh/signal/leuchtpistole34.mdl"
SWEP.VuePos, SWEP.VueAng = Vector(0, 0, 0), Angle(0, 0, 0)
SWEP.MainPos, SWEP.MainAng = Vector(0, 0, 0), Angle(0, 0, 0)
SWEP.ModeleVue = nil -- modèle articulé dessiné en main (repère identique à Modele), sinon Modele
SWEP.Charniere = nil -- { ouvert = Angle (canon basculé, local à l'os), sortie = Vector (recul de la cartouche, local) }

SWEP.ViewModel = "models/weapons/c_357.mdl"
SWEP.WorldModel = "models/lbdh/signal/leuchtpistole34.mdl"
SWEP.ViewModelFOVBase = 56
SWEP.MirrorVMWM = false
SWEP.Slot = 1

-------------------------- TIR : une fusée (ShootRocket plus bas), pas de balle

SWEP.ShootEnt = "lbdh_fusee_signal"
SWEP.DamageMax = 0
SWEP.DamageMin = 0
SWEP.Num = 1
SWEP.Spread = 0
SWEP.RPM = 60
SWEP.Firemodes = {
    { Mode = 1 }, -- coup par coup ; le HUD affiche la couleur (GetFiremodeName plus bas)
}

-- Couleur de la fusée : emplacement du menu de customisation. Integral : il
-- n'est jamais vide (rouge d'office, l'enlever remet la rouge).
SWEP.LBDHFusee = 1
SWEP.Attachments = {
    {
        PrintName = "FUSÉE",
        Category = "lbdh_fusee_signal",
        Integral = "lbdh_fusee_rouge",
    },
}
-- Une fusée chargée à la remise, le reste en réserve : ARC9 donne
-- ForceDefaultAmmo au premier déploiement (sh_init.lua, InitialDefaultClip).
local FUSEES = LBDH_Signal and LBDH_Signal.FuseesParKit or 2
SWEP.Ammo = LBDH_Signal and LBDH_Signal.Munition or "lbdh_fusee_signal"
SWEP.InfiniteAmmo = false
SWEP.ForceDefaultAmmo = math.max(FUSEES - 1, 0)
SWEP.ClipSize = 1
SWEP.ChamberSize = 0
SWEP.ReloadWhileSprint = true
SWEP.ReloadInSights = false
SWEP.CanFireUnderwater = false

SWEP.Recoil = 2
SWEP.RecoilUp = 2
SWEP.RecoilSide = 0.5
SWEP.RecoilRandomUp = 0.5
SWEP.RecoilRandomSide = 0.5
SWEP.FreeAimRadius = 5
-- Visée (18/12) : aucune visée libre en visant, comme les pistolets DOI (Luger, P38, M1911,
-- Browning HP : FreeAimRadiusMultSights = 0). Sans cette ligne, le défaut d'ARC9 (0,25)
-- laissait 1,25° de jeu en visant (si arc9_mod_freeaim est actif) : le viewmodel suit ce
-- décalage (cl_vmposition.lua), l'œil sort de la ligne de visée.
SWEP.FreeAimRadiusMultSights = 0
SWEP.Sway = 1.5 -- comme P38, M1911 et Browning HP (Luger 1,25) ; en visant ×0,5 comme eux
SWEP.SwayMultSights = 0.5
SWEP.AimDownSightsTime = 0.3
SWEP.SprintToFireTime = 0.3
SWEP.SpeedMult = 1

SWEP.NoMuzzleEffect = true -- l'éclair sortirait du revolver caché ; la fusée suffit
SWEP.NoShellEject = true   -- la douille sort au rechargement, pas au tir

-------------------------- SONS

local SONS = "weapons/arc9_lbdh/signal/"
local MANIP = "weapons/arc9_doi/flaregun/handling/lp34_"

SWEP.ShootVolume = 125
SWEP.ShootPitch = 100
SWEP.ShootPitchVariation = 0.04
SWEP.ShootSound = { SONS .. "tir_proche_1.wav", SONS .. "tir_proche_2.wav", SONS .. "tir_proche_3.wav" }
SWEP.DistantShootSound = { SONS .. "tir_loin_1.wav", SONS .. "tir_loin_2.wav", SONS .. "tir_loin_3.wav" }
SWEP.DryFireSound = MANIP .. "cockhammer.wav"
SWEP.EnterSightsSound = ARC9DOI and ARC9DOI.AimIn
SWEP.ExitSightsSound = ARC9DOI and ARC9DOI.AimOut

-------------------------- POSITIONS (viewmodel du .357)

SWEP.IronSights = {
    Pos = Vector(-4.64, -2, 0.64),
    Ang = Angle(0, 0, 0),
    Magnification = 1,
    ViewModelFOV = 56,
}
SWEP.ActivePos = Vector(0, 0, 0)
SWEP.ActiveAng = Angle(0, 0, 0)
SWEP.CrouchPos = Vector(0, -1, -0.5)
SWEP.CrouchAng = Angle(0, 0, 0)
SWEP.RestPos = Vector(0, 0, -8)
SWEP.RestAng = Angle(0, 45, 0)
SWEP.HolsterPos = Vector(0, 0, -5)
SWEP.HolsterAng = Angle(0, -15, 25)
SWEP.SprintPos = Vector(0, 0, -2)
SWEP.SprintAng = Angle(0, 30, -20)
SWEP.CustomizePos = Vector(16, 32, 0)
SWEP.CustomizeAng = Angle(90, 0, 0)

SWEP.HoldType = "revolver"
SWEP.HoldTypeSprint = "normal"
SWEP.HoldTypeSights = "revolver"
SWEP.HoldTypeCustomize = "slam"
SWEP.HoldTypeNPC = "pistol"
SWEP.AnimShoot = ACT_HL2MP_GESTURE_RANGE_ATTACK_PISTOL
SWEP.AnimReload = ACT_HL2MP_GESTURE_RELOAD_REVOLVER
SWEP.NonTPIKAnimReload = ACT_HL2MP_GESTURE_RELOAD_REVOLVER
SWEP.AnimDraw = false

-------------------------- ANIMATIONS (séquences du c_357)

-- Rechargement du .357 (3,67 s) : ses temps d'ouverture (0,93), d'éjection
-- (1,30), d'insertion (2,23) et de fermeture (3,07) reçoivent les gestes
-- d'un pistolet à canon basculant.
SWEP.Animations = {
    ["idle"] = { Source = "idle01" },
    ["fire"] = { Source = "fire" },
    ["draw"] = { Source = "draw", EventTable = {
        { t = 0, s = ARC9DOI and ARC9DOI.PistolDraw },
    } },
    ["ready"] = { Source = "draw", EventTable = {
        { t = 0, s = ARC9DOI and ARC9DOI.PistolDraw },
    } },
    ["holster"] = { Source = "holster", EventTable = {
        { t = 0, s = ARC9DOI and ARC9DOI.PistolHolster },
    } },
    ["reload"] = { Source = "reload", MinProgress = 0.9, MagSwapTime = 2.3, EventTable = {
        { t = 0.93, s = MANIP .. "barrelopen.wav" },
        { t = 1.30, s = MANIP .. "ejectshell.wav" },
        { t = 1.85, s = MANIP .. "removeshell.wav" },
        { t = 2.23, s = MANIP .. "insertshell.wav" },
        { t = 3.07, s = MANIP .. "barrelclose.wav" },
        { t = 3.30, s = MANIP .. "cockhammer.wav" },
    } },
}

-- Le revolver du .357 et ses pièces (os relevés dans c_357.mdl) : l'échelle
-- d'un os ne se transmet pas à ses enfants. Des noms et pas des numéros : sur
-- le modèle monde (le nôtre), LookupBone ne les trouve pas et rien n'est caché.
local OS_REVOLVER = { "Python", "Cylinder_release", "Cylinder", "Bullet1", "Bullet2", "Bullet3", "Bullet4", "Bullet5", "Bullet6" }

SWEP.Hook_HideBones = function(self, os)
    for _, nom in ipairs(OS_REVOLVER) do os[nom] = true end
    return os
end

-- Trop de fusées en vol : pas de tir (même réponse des deux côtés).
SWEP.HookP_BlockFire = function(self)
    local ply = self:GetOwner()
    if not IsValid(ply) or not ply:IsPlayer() then return end
    local ok, raison = LBDH_Signal.PeutTirer(ply)
    if ok then return end
    if SERVER and (self.ProchainAvis or 0) < CurTime() then
        self.ProchainAvis = CurTime() + 2
        if DarkRP and DarkRP.notify then DarkRP.notify(ply, 1, 3, raison) else ply:ChatPrint(raison) end
    end
    return true
end

-- Le tir d'ARC9 crée l'entité de ShootEnt avec une vitesse physique ; la
-- fusée suit sa propre trajectoire calculée : on la lance nous-mêmes.
function SWEP:ShootRocket()
    if CLIENT then return end
    local ply = self:GetOwner()
    if IsValid(ply) and ply:IsPlayer() then LBDH_Signal.Lancer(ply, self:CouleurFusee()) end
end

-- Couleur choisie (index dans LBDH_Signal.Couleurs), posée par l'accessoire
-- de l'emplacement FUSÉE ; 1 (rouge) par défaut.
function SWEP:CouleurFusee()
    local i = tonumber(self:GetValue("LBDHFusee")) or 1
    return LBDH_Signal.Couleurs[i] and i or 1
end

-- Nom du « mode de tir » dans le HUD (LimuleLib l'affiche à côté du nom de
-- l'arme) : la couleur chargée, sauf sûreté mise.
function SWEP:GetFiremodeName()
    if self.GetSafe and self:GetSafe() then return BaseClass.GetFiremodeName(self) end
    return LBDH_Signal.Couleurs[self:CouleurFusee()].nom
end

-- Rechargement automatique une fois la fusée partie.
function SWEP:Think()
    BaseClass.Think(self)
    if self:Clip1() == 0 and not self:GetReloading() and CurTime() >= self:GetNextPrimaryFire()
        and IsValid(self:GetOwner()) and not self:GetOwner():KeyDown(IN_ATTACK) then
        self:Reload()
    end
end

if CLIENT then
    local OR = Color(210, 160, 50)

    function SWEP:ModeleCl()
        if not IsValid(self.CModele) then
            local nom = self.ModeleVue
            if not (nom and util.IsValidModel(nom)) then nom = self.Modele end -- modèle articulé absent : l'ancien, fixe
            self.CModele = ClientsideModel(nom, RENDERGROUP_OPAQUE)
            if IsValid(self.CModele) then
                self.CModele:SetNoDraw(true)
                local c = self.Charniere
                self.OsCanon = c and self.CModele:LookupBone("canon")
                self.OsCartouche = c and self.CModele:LookupBone("cartouche")
            end
        end
        return self.CModele
    end

    -- Temps (s) du rechargement du .357 : 0,93 ouverture, 1,30 éjection,
    -- 2,23 insertion, 3,07 fermeture (voir SWEP.Animations).
    local function Rampe(t, a, b)
        local x = math.Clamp((t - a) / (b - a), 0, 1)
        return x * x * (3 - 2 * x)
    end
    local V0, A0, V1 = Vector(0, 0, 0), Angle(0, 0, 0), Vector(1, 1, 1)
    local CACHE = Vector(0, 0, 0)

    -- Pose du canon et de la cartouche au temps t du rechargement (nil : fermé).
    function SWEP:PoserCharniere(m, t)
        local c, oc, ok = self.Charniere, self.OsCanon, self.OsCartouche
        if not (c and oc) then return end
        if not t then
            m:ManipulateBoneAngles(oc, A0)
            if ok then m:ManipulateBonePosition(ok, V0) m:ManipulateBoneScale(ok, V1) end
            return
        end
        local ouv = Rampe(t, 0.80, 1.02) * (1 - Rampe(t, 2.95, 3.10))
        m:ManipulateBoneAngles(oc, c.ouvert * ouv)
        if not ok then return end
        if t < 1.45 then
            -- douille tirée : extraite à l'ouverture, éjectée vers 1,30 s
            local sortie = 0.25 * Rampe(t, 0.95, 1.15) + 0.75 * Rampe(t, 1.20, 1.45)
            m:ManipulateBonePosition(ok, c.sortie * (sortie * 2.5))
            m:ManipulateBoneScale(ok, V1)
        elseif t < 1.85 then
            m:ManipulateBoneScale(ok, CACHE)
        else
            -- fusée neuve : présentée derrière la culasse, poussée à fond vers 2,23 s
            m:ManipulateBonePosition(ok, c.sortie * (1 - Rampe(t, 1.85, 2.23)))
            m:ManipulateBoneScale(ok, V1)
        end
    end

    -- Temps du rechargement : séquence du viewmodel (vue à la 1re personne,
    -- changement de couleur compris), sinon depuis GetReloading (vu des autres).
    function SWEP:TempsRecharge(vm)
        if IsValid(vm) then
            local seq = vm:GetSequence()
            if seq >= 0 and seq == vm:LookupSequence("reload") then
                return vm:GetCycle() * vm:SequenceDuration(seq)
            end
            return nil
        end
        if self:GetReloading() then
            self.DebutRechargeVu = self.DebutRechargeVu or CurTime()
            return CurTime() - self.DebutRechargeVu
        end
        self.DebutRechargeVu = nil
    end

    -- Dessine le modèle à la main droite de `ent`, décalé de pos/ang.
    function SWEP:DessinerA(ent, pos, ang, flags, t)
        local m = self:ModeleCl()
        local b = IsValid(m) and ent:LookupBone("ValveBiped.Bip01_R_Hand")
        local mat = b and ent:GetBoneMatrix(b)
        if not mat then return end
        local p, a = LocalToWorld(pos, ang, mat:GetTranslation(), mat:GetAngles())
        m:SetPos(p)
        m:SetAngles(a)
        self:PoserCharniere(m, t)
        -- même modèle pour la vue et pour la main du joueur : os recalculés à chaque dessin
        m:InvalidateBoneCache()
        m:SetupBones()
        m:DrawModel(flags)
    end

    -- Avant le reste d'ARC9 : même caméra et même profondeur que le viewmodel.
    function SWEP:ViewModelDrawn(vm, flags)
        self:DessinerA(vm, self.VuePos, self.VueAng, flags, self:TempsRecharge(vm))
        BaseClass.ViewModelDrawn(self, vm, flags)
    end

    function SWEP:DrawWorldModel(flags)
        local o = self:GetOwner()
        if IsValid(o) then
            self:DessinerA(o, self.MainPos, self.MainAng, flags, self:TempsRecharge())
        else
            self:DrawModel(flags)
        end
    end

    function SWEP:OnRemove()
        if IsValid(self.CModele) then self.CModele:Remove() end
        if BaseClass.OnRemove then BaseClass.OnRemove(self) end
    end

    -- Disques et anneaux anticrénelés : maillage dont les bords portent une
    -- frange d'un pixel qui passe à l'alpha 0 (même méthode que lbdh_capture/cl_aa.lua).
    local MAT_AA = CreateMaterial("lbdh_signal_aa", "UnlitGeneric", {
        ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
        ["$translucent"] = "1", ["$ignorez"] = "1", ["$nocull"] = "1",
    })
    local P = Vector()
    local function Sommet(x, y, col, a)
        P:SetUnpacked(x, y, 0)
        mesh.Position(P)
        mesh.Color(col.r, col.g, col.b, a)
        mesh.AdvanceVertex()
    end

    -- r1 = 0 : disque plein de rayon r2.
    local function Couronne(cx, cy, r1, r2, col, a)
        local rayons = r1 > 0.5 and { r1 - 1, r1, r2, r2 + 1 } or { 0, r2, r2 + 1 }
        local alphas = r1 > 0.5 and { 0, a, a, 0 } or { a, a, 0 }
        local n = math.max(24, math.ceil(r2 * 1.6))
        render.SetMaterial(MAT_AA)
        mesh.Begin(MATERIAL_TRIANGLES, n * (#rayons - 1) * 2)
        for i = 0, n - 1 do
            local t0, t1 = i / n * math.pi * 2, (i + 1) / n * math.pi * 2
            local c0, s0, c1, s1 = math.cos(t0), math.sin(t0), math.cos(t1), math.sin(t1)
            for k = 1, #rayons - 1 do
                local ra, rb, aa, ab = rayons[k], rayons[k + 1], alphas[k], alphas[k + 1]
                Sommet(cx + c0 * ra, cy + s0 * ra, col, aa) Sommet(cx + c0 * rb, cy + s0 * rb, col, ab) Sommet(cx + c1 * rb, cy + s1 * rb, col, ab)
                Sommet(cx + c0 * ra, cy + s0 * ra, col, aa) Sommet(cx + c1 * rb, cy + s1 * rb, col, ab) Sommet(cx + c1 * ra, cy + s1 * ra, col, aa)
            end
        end
        mesh.End()
    end

    -- Au-dessus du nom de l'arme (que le HUD de LimuleLib suit du mode de tir,
    -- « (ROUGE) ») : les trois couleurs, la choisie en grand, cerclée d'or.
    function SWEP:DrawHUD()
        BaseClass.DrawHUD(self)
        local S = LBDH_Signal
        local s = ScrH() / 1440
        local choix = self:CouleurFusee()
        local n = #S.Couleurs
        local r, ecart = 10 * s, 40 * s
        local R = r * 1.4
        -- bord droit et bas du nom de l'arme dans le HUD de LimuleLib (cl_hud.lua : HUD_PADDING, BAR_HEIGHT)
        local droite = ScrW() - ScrW() / 2560 * 50
        local bas = ScrH() - ScrW() / 2560 * 50 - 8 * s
        local y = bas - 40 * s - 34 * s - R
        local x0 = droite - R - (n - 1) * ecart

        for i, c in ipairs(S.Couleurs) do
            local cx = x0 + (i - 1) * ecart
            if i == choix then
                Couronne(cx, y, 0, R, c.col, 255)
                Couronne(cx, y, R + 4 * s, R + 6 * s, OR, 255)
            else
                Couronne(cx, y, 0, r, c.col, 120)
            end
        end
    end
end

