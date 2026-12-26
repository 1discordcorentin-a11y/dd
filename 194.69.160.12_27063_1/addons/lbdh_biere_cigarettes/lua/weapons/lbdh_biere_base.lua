-- oink.industries
-- lua source: addons/lbdh_biere_cigarettes/lua/weapons/lbdh_biere_base.lua
--[[---------------------------------------------------------------------------
    LBDH · Bière (base des quatre variantes)
    ---------------------------------------------------------------------------
    Clic gauche : décapsuler, puis trois gorgées. La bouteille vide tombe au
    sol (elle disparaît au bout d'une minute) et l'arme est retirée.

    Le modèle de vue est partagé par toutes les armes du joueur : capsule,
    bouteille vide, étiquette et couleur de capsule y sont posées juste avant
    de le dessiner, puis remises à zéro juste après.
-----------------------------------------------------------------------------]]

AddCSLuaFile()

SWEP.PrintName      = "Bière"
SWEP.Author         = "LBDH"
SWEP.Purpose        = "Une bière bien méritée."
SWEP.Instructions   = "Clic gauche : décapsuler, puis boire (3 gorgées)"
SWEP.Category       = "LBDH - Bière et tabac"

SWEP.Spawnable      = false
SWEP.AdminOnly      = true

SWEP.Slot           = 1
SWEP.SlotPos        = 7
SWEP.Weight         = 1
SWEP.AutoSwitchTo   = false
SWEP.AutoSwitchFrom = false
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = false
SWEP.BounceWeaponIcon  = false
SWEP.DrawWeaponInfoBox = false

SWEP.ViewModelFOV   = 54
SWEP.ViewModel      = "models/casual/food/c_heineken.mdl"
SWEP.WorldModel     = "models/casual/food/w_heineken.mdl"
SWEP.UseHands       = true
SWEP.HoldType       = "normal"   -- bras le long du corps ; la bouteille est tenue par la pose de repos (cl_anims.lua)

SWEP.Primary.ClipSize     = -1
SWEP.Primary.DefaultClip  = -1
SWEP.Primary.Automatic    = false
SWEP.Primary.Ammo         = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.Variante = "hofbrau"

local GORGEES = 3
local SONS_GORGEE = { "lbdh/biere/gorgee1.ogg", "lbdh/biere/gorgee2.ogg" }

-- Groupes de corps : modèle de vue (0 mains, 1 bouteille, 2 capsule, 3 vide),
-- modèle en main / au sol (0 bouteille, 1 capsule, 2 vide).
local VM_BOUTEILLE, VM_CAPSULE, VM_VIDE = 1, 2, 3
local WM_BOUTEILLE, WM_CAPSULE, WM_VIDE = 0, 1, 2

function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Gorgees")
    self:NetworkVar("Float", 0, "CapsuleA") -- instant où la capsule quitte la bouteille (0 = capsulée)
    self:NetworkVar("Float", 1, "VideA")    -- instant où la bouteille apparaît vide (0 = pas encore)
    -- Geste vu des autres (cl_geste_bras.lua) : début et fin de la montée du bras.
    self:NetworkVar("Float", 2, "GesteA")
    self:NetworkVar("Float", 3, "GesteB")
    self:NetworkVar("Int", 1, "GesteN")     -- geste joué (BC.AnimsOrdre : 1 boire, 2 décapsuler)
end

-- Lu par cl_geste_bras.lua : gestes animés (cl_anims.lua) vus des autres.
SWEP.LBDH_BC_Geste = true
SWEP.LBDH_BC_Repos = "biere"

-- 13/11 : le weapon_base de military_stuff réécrit SetWeaponHoldType, mais
-- l'appel moteur SetHoldType ne passe pas par lui : la table d'animations
-- restait celle du PISTOLET (idle_pistol, bras en avant) chez le joueur.
-- On construit donc la table nous-mêmes, à l'initialisation et à chaque sortie.
function SWEP:Posture()
    self:SetHoldType(self.HoldType)
    if self.SetWeaponHoldType then self:SetWeaponHoldType(self.HoldType) end
end

function SWEP:Initialize()
    self:Posture()
end

local function dureeSequence(owner)
    local vm = IsValid(owner) and owner:GetViewModel()
    return IsValid(vm) and vm:SequenceDuration() or 1
end

function SWEP:PrimaryAttack()
    local owner = self:GetOwner()
    if not IsValid(owner) or self:GetVideA() > 0 then return end

    if self:GetCapsuleA() == 0 then
        self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
        local d = dureeSequence(owner)
        self:SetCapsuleA(CurTime() + math.min(4, d))
        self:SetNextPrimaryFire(CurTime() + d + 0.3)
        self:EmitSound("lbdh/biere/ouvrir.ogg", 65)
        -- Décapsulage : bouteille levée devant la poitrine, torsion du
        -- poignet, la capsule saute (vue des autres : DrawWorldModel).
        self:SetGesteN(2)
        self:SetGesteA(CurTime())
        self:SetGesteB(CurTime() + math.min(4, d))
        self:SetNextSecondaryFire(CurTime() + math.min(4, d))
        return
    end

    self:SetGorgees(self:GetGorgees() + 1)
    self:SendWeaponAnim(ACT_VM_RELEASE)
    local d = dureeSequence(owner)
    -- 04/11 : vu de l'extérieur, le bras monte la bouteille à la bouche le
    -- temps de la gorgée (le modèle de vue ne se voit que du porteur).
    self:SetGesteN(1)
    self:SetGesteA(CurTime())
    self:SetGesteB(CurTime() + d)
    self:SetNextPrimaryFire(CurTime() + d + 0.5)
    self:SetNextSecondaryFire(CurTime() + d)
    self:EmitSound(SONS_GORGEE[math.random(#SONS_GORGEE)], 60)
    if CLIENT and IsFirstTimePredicted() and LBDH_BC.Gorgee then LBDH_BC.Gorgee() end

    if self:GetGorgees() >= GORGEES then
        self:SetVideA(CurTime() + d * 0.8)
        if SERVER then self:Ranger(d) end
    end
end

-- Clic droit : trinquer, la bouteille levée devant soi (vu des autres).
function SWEP:SecondaryAttack()
    if self:GetVideA() > 0 then return end
    self:SetGesteN(6)
    self:SetGesteA(CurTime())
    self:SetGesteB(CurTime() + 2.4)
    self:SetNextSecondaryFire(CurTime() + 2.6)
    self:SetNextPrimaryFire(math.max(self:GetNextPrimaryFire(), CurTime() + 2.4))
end

function SWEP:Reload() end

function SWEP:Deploy()
    self:Posture()
    self:SendWeaponAnim(self:GetCapsuleA() > 0 and ACT_VM_DRAW_EMPTY or ACT_VM_DRAW)
    return true
end

function SWEP:Holster()
    if SERVER and self:GetVideA() > 0 then
        timer.Simple(0, function()
            if IsValid(self) then self:Finir() end
        end)
    end
    return true
end

function SWEP:OnRemove()
    timer.Remove("lbdh_biere_" .. self:EntIndex())
end

if SERVER then
    -- Fin de la dernière gorgée : bouteille vide en main, on la range, elle tombe.
    function SWEP:Ranger(d)
        local id = "lbdh_biere_" .. self:EntIndex()
        timer.Create(id, d, 1, function()
            if not IsValid(self) then return end
            local owner = self:GetOwner()
            self:SetBodygroup(WM_BOUTEILLE, 1)
            self:SetBodygroup(WM_VIDE, 1)
            if not (IsValid(owner) and owner:GetActiveWeapon() == self) then
                self:Finir()
                return
            end
            self:SendWeaponAnim(ACT_VM_HOLSTER)
            self:EmitSound("lbdh/biere/ranger.ogg", 60)
            timer.Create(id, dureeSequence(owner), 1, function()
                if IsValid(self) then self:Finir() end
            end)
        end)
    end

    function SWEP:Finir()
        if self.Fini then return end
        self.Fini = true
        local owner = self:GetOwner()
        if not IsValid(owner) then return end
        self:JeterBouteille(owner)
        owner:StripWeapon(self:GetClass())
    end

    function SWEP:JeterBouteille(owner)
        local b = ents.Create("lbdh_biere_vide")
        if not IsValid(b) then return end
        local depart = owner:GetShootPos()
        local cible = depart + owner:GetForward() * 12 + owner:GetRight() * 10 - owner:GetUp() * 20
        local tr = util.TraceLine({ start = depart, endpos = cible, filter = owner })
        b:SetPos(tr.HitPos + tr.HitNormal * 4)
        b:SetAngles(Angle(0, owner:EyeAngles().y, 0))
        b:SetVariante(self.Variante)
        b:Spawn()
        local phys = b:GetPhysicsObject()
        if IsValid(phys) then phys:SetVelocity(owner:GetVelocity() + owner:GetAimVector() * 60) end
        SafeRemoveEntityDelayed(b, 60)
    end
end

if not CLIENT then return end

function SWEP:PreDrawViewModel(vm)
    local t = CurTime()
    local capsule, vide = self:GetCapsuleA(), self:GetVideA()
    local estVide = vide > 0 and t >= vide
    vm:SetBodygroup(VM_CAPSULE, (capsule > 0 and t >= capsule) and 1 or 0)
    vm:SetBodygroup(VM_BOUTEILLE, estVide and 1 or 0)
    vm:SetBodygroup(VM_VIDE, estVide and 1 or 0)

    local v = LBDH_BC.Bieres[self.Variante]
    if not v then return end
    local i, j = LBDH_BC.IndexMateriau(vm, "sticker"), LBDH_BC.IndexMateriau(vm, "cap")
    if i then vm:SetSubMaterial(i, v.etiquette) end
    if j then vm:SetSubMaterial(j, v.capsule) end
end

function SWEP:PostDrawViewModel(vm)
    vm:SetBodygroup(VM_BOUTEILLE, 0)
    vm:SetBodygroup(VM_CAPSULE, 0)
    vm:SetBodygroup(VM_VIDE, 0)
    vm:SetSubMaterial()
end

-- 12/11 : le verre d'origine est translucide ; vu de loin, le haut du goulot
-- (sans bière dedans) paraissait transparent. Sur le modèle en main il est
-- remplacé par un verre brun opaque, brillant (le modèle de vue garde le sien).
local VERRE = CreateMaterial("lbdh_biere_verre_opaque", "VertexLitGeneric", {
    ["$basetexture"] = "models/debug/debugwhite",
    ["$bumpmap"] = "casual/food/heineken/glass_n",
    ["$color2"] = "[0.30 0.13 0.04]",
    ["$model"] = "1",
    ["$phong"] = "1",
    ["$phongboost"] = "3",
    ["$phongexponent"] = "45",
    ["$phongfresnelranges"] = "[.3 .6 1]",
    ["$envmap"] = "env_cubemap",
    ["$envmaptint"] = "[.18 .14 .1]",
})

-- Goulot de w_heineken.mdl dans le repère de la main (mesuré le 11/11).
local GOULOT = Vector(4.7, -2.2, -8.2)

function SWEP:DrawWorldModel(flags)
    -- Le rappel qui monte le bras est posé ici : au premier dessin de l'arme,
    -- donc seulement chez les clients qui voient ce joueur (cl_geste_bras.lua).
    if LBDH_BC.AccrocherGeste then LBDH_BC.AccrocherGeste(self:GetOwner()) end

    -- 12/11 : posés à CHAQUE dessin. Le serveur renvoie les sous-matériaux de
    -- l'arme (vides) et effaçait ceux posés une seule fois : ni étiquette ni
    -- verre opaque n'apparaissaient.
    local v = LBDH_BC.Bieres[self.Variante]
    local i, j = LBDH_BC.IndexMateriau(self, "sticker"), LBDH_BC.IndexMateriau(self, "cap")
    local g, ge = LBDH_BC.IndexMateriau(self, "glass"), LBDH_BC.IndexMateriau(self, "glassempty")
    if v and i and j then
        self:SetSubMaterial(i, v.etiquette)
        self:SetSubMaterial(j, v.capsule)
    end
    if g then self:SetSubMaterial(g, "!lbdh_biere_verre_opaque") end
    if ge then self:SetSubMaterial(ge, "!lbdh_biere_verre_opaque") end

    -- Capsule : en place jusqu'au « pop » du décapsulage (t 0,55).
    local geste, t = LBDH_BC.TempsGeste(self)
    local capsulee = self:GetCapsuleA() == 0 or (geste == "decapsuler" and t < 0.55)
    self:SetBodygroup(WM_CAPSULE, capsulee and 0 or 1)
    self:DrawModel(flags)

    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    local h = owner:LookupBone("ValveBiped.Bip01_R_Hand")
    local mh = h and owner:GetBoneMatrix(h)
    if not mh then return end
    local goulot = mh * GOULOT
    local sortie = mh:GetUp() * -1   -- l'axe de la bouteille, vers le goulot

    if geste == "decapsuler" and t >= 0.55 and self.PopA ~= self:GetGesteA() then
        self.PopA = self:GetGesteA()
        self:Pop(goulot, sortie)
    elseif geste == "boire" and t > 0.3 and t < 0.72 then
        self:Filet(goulot, sortie)
    end
end

local function Emetteur(self, pos)
    local em = self.Emetteur
    if not em or not em:IsValid() then
        em = ParticleEmitter(pos)
        self.Emetteur = em
    end
    if em then em:SetPos(pos) end
    return em
end

-- La capsule saute, un peu de mousse s'échappe du goulot.
function SWEP:Pop(goulot, sortie)
    local em = Emetteur(self, goulot)
    if not em then return end
    local c = em:Add("effects/spark", goulot)
    if c then
        c:SetVelocity(sortie * 40 + VectorRand() * 12 + Vector(0, 0, 30))
        c:SetGravity(Vector(0, 0, -400))
        c:SetDieTime(0.7)
        c:SetStartAlpha(255) c:SetEndAlpha(255)
        c:SetStartSize(0.7) c:SetEndSize(0.7)
        c:SetColor(210, 190, 120)
        c:SetCollide(true) c:SetBounce(0.3)
    end
    for _ = 1, 6 do
        local p = em:Add("particle/smokesprites_000" .. math.random(1, 9), goulot)
        if p then
            p:SetVelocity(sortie * math.Rand(6, 14) + VectorRand() * 3)
            p:SetGravity(Vector(0, 0, -20))
            p:SetAirResistance(80)
            p:SetDieTime(math.Rand(0.5, 0.9))
            p:SetStartAlpha(180) p:SetEndAlpha(0)
            p:SetStartSize(0.5) p:SetEndSize(math.Rand(1.5, 2.5))
            p:SetColor(245, 240, 225)
        end
    end
end

-- Filet de bière du goulot vers la bouche, et une goutte qui s'échappe parfois.
function SWEP:Filet(goulot, sortie)
    local tps = CurTime()
    if (self.ProchainFilet or 0) > tps then return end
    self.ProchainFilet = tps + 0.025
    local em = Emetteur(self, goulot)
    if not em then return end
    local p = em:Add("effects/slime1", goulot - sortie * 0.6)
    if p then
        p:SetVelocity(sortie * math.Rand(18, 26))
        p:SetDieTime(0.09)
        p:SetStartAlpha(230) p:SetEndAlpha(160)
        p:SetStartSize(0.45) p:SetEndSize(0.3)
        p:SetColor(205, 135, 40)
    end
    if math.random(14) == 1 then
        local g = em:Add("effects/slime1", goulot + VectorRand() * 0.4)
        if g then
            g:SetVelocity(Vector(0, 0, -4) + VectorRand() * 3)
            g:SetGravity(Vector(0, 0, -300))
            g:SetDieTime(0.6)
            g:SetStartAlpha(220) g:SetEndAlpha(0)
            g:SetStartSize(0.35) g:SetEndSize(0.25)
            g:SetColor(205, 135, 40)
        end
    end
end

function SWEP:OnRemove()
    if self.Emetteur and self.Emetteur:IsValid() then self.Emetteur:Finish() end
    timer.Remove("lbdh_biere_" .. self:EntIndex())
end

