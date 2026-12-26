-- oink.industries
-- lua source: addons/lbdh_biere_cigarettes/lua/weapons/lbdh_cigarettes_base.lua
--[[---------------------------------------------------------------------------
    LBDH · Paquet de cigarettes (base des trois variantes)
    ---------------------------------------------------------------------------
    Clic gauche : sortir une cigarette du paquet, l'allumer au briquet, puis
    tirer dessus (la fumée est recrachée quelques secondes plus tard).
    Clic droit : offrir la cigarette au camarade qu'on regarde (de près).

    Un paquet = 20 cigarettes. Une cigarette se consume toute seule une fois
    allumée ; ranger l'arme avec une cigarette allumée la jette (mégot).
    L'arme est retirée quand le paquet est vide.

    Animations, délais et fumée repris du « TPS Smoke System ».
-----------------------------------------------------------------------------]]

AddCSLuaFile()

SWEP.PrintName      = "Cigarettes"
SWEP.Author         = "LBDH"
SWEP.Purpose        = "Un paquet de cigarettes et un briquet."
SWEP.Instructions   = "Clic gauche : sortir, allumer, fumer · Clic droit : offrir la cigarette"
SWEP.Category       = "LBDH - Bière et tabac"

SWEP.Spawnable      = false
SWEP.AdminOnly      = true

SWEP.Slot           = 1
SWEP.SlotPos        = 8
SWEP.Weight         = 1
SWEP.AutoSwitchTo   = false
SWEP.AutoSwitchFrom = false
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = false
SWEP.BounceWeaponIcon  = false
SWEP.DrawWeaponInfoBox = false

SWEP.ViewModelFOV   = 70
SWEP.ViewModel      = "models/customhq/v_cig.mdl"
SWEP.WorldModel     = "models/customhq/cig_w.mdl"
SWEP.UseHands       = true
SWEP.HoldType       = "normal"
SWEP.BobScale       = 0.5
SWEP.SwayScale      = 0.5

SWEP.Primary.ClipSize     = -1
SWEP.Primary.DefaultClip  = -1
SWEP.Primary.Automatic    = false
SWEP.Primary.Ammo         = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.LBDH_Cigarette = true
SWEP.Variante = "juno"

local MODELE_ALLUMEE = "models/customhq/ciglit_w.mdl"

-- Délais calés sur les séquences de v_cig.mdl (repris tels quels).
local D = {
    paquet = 3.3, sortie = 3.2,
    allumer = 6, allumee = 1.5, ouvrir = 0.7, pierre = 1.24, fermer = 4.08, flamme = 3.9,
    finBouffee = 4, souffle = 5, toux = 6, apresBouffee = 6.8,
}

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "Allumee")
    self:NetworkVar("Bool", 1, "Recue")     -- cigarette allumée reçue d'un camarade (décale la fumée)
    self:NetworkVar("Int", 0, "Tabac")      -- 100 -> 0
    self:NetworkVar("Int", 1, "Etape")      -- 0 paquet, 1 cigarette en main, 2 allumée
    self:NetworkVar("Int", 2, "Restantes")  -- cigarettes dans le paquet, celle en main comprise
    -- Geste vu des autres (cl_geste_bras.lua) : début et fin de la montée du bras.
    self:NetworkVar("Float", 0, "GesteA")
    self:NetworkVar("Float", 1, "GesteB")
    self:NetworkVar("Int", 3, "GesteN")     -- geste joué (BC.AnimsOrdre : 3 allumer, 4 fumer)
end

-- Lu par cl_geste_bras.lua : gestes animés (cl_anims.lua) vus des autres.
SWEP.LBDH_BC_Geste = true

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
    self.Differes = {}
    if SERVER then
        self:SetTabac(100)
        self:SetRestantes(LBDH_BC.CigarettesParPaquet)
    end
end

-- Action différée, exécutée dans Think (prédite comme l'attaque qui l'a lancée).
function SWEP:Differer(id, delai, fn)
    self.Differes = self.Differes or {}
    self.Differes[id] = { CurTime() + delai, fn }
end

function SWEP:Think()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    local t = CurTime()

    if SERVER and self:GetAllumee() then
        if owner:WaterLevel() > 2 then
            self:FinCigarette()
            return
        end
        if (self.ProchaineCendre or 0) < t then
            self.ProchaineCendre = t + 2
            self:SetTabac(self:GetTabac() - 1)
            if self:GetTabac() < 1 then
                self:FinCigarette()
                return
            end
        end
    end

    for id, d in pairs(self.Differes or {}) do
        if d[1] <= t then
            self.Differes[id] = nil
            d[2]()
        end
    end
end

function SWEP:PrimaryAttack()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    local etape = self:GetEtape()

    if etape == 0 then
        self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
        -- Vu des autres : le paquet monte aux lèvres, qui tirent une cigarette.
        self:SetGesteN(5)
        self:SetGesteA(CurTime())
        self:SetGesteB(CurTime() + D.paquet)
        self:SetNextPrimaryFire(CurTime() + D.paquet)
        self:Differer("sortie", D.sortie, function()
            if IsValid(self) then self:SetEtape(1) end
        end)

    elseif etape == 1 then
        self:SendWeaponAnim(ACT_VM_RELOAD)
        self:SetNextPrimaryFire(CurTime() + D.allumer)
        -- Allumage : le poing (briquet) sous le bout de la cigarette.
        self:SetGesteN(3)
        self:SetGesteA(CurTime() + 0.3)
        self:SetGesteB(CurTime() + D.flamme)
        self:Differer("allumee", D.allumee, function()
            if not IsValid(self) then return end
            self:SetAllumee(true)
            self:SetEtape(2)
            self.AllumageEnCours = true
        end)
        if CLIENT and IsFirstTimePredicted() then
            self:Differer("ouvrir", D.ouvrir, function()
                surface.PlaySound("lbdh/cigarettes/briquet_ouvrir.ogg")
            end)
            self:Differer("pierre", D.pierre, function() self:EtincelleBriquet() end)
            self:Differer("fermer", D.fermer, function()
                surface.PlaySound("lbdh/cigarettes/briquet_fermer.ogg")
            end)
            self:Differer("flamme", D.flamme, function()
                if not IsValid(self) then return end
                local o = self:GetOwner()
                local vm = IsValid(o) and o:GetViewModel()
                if IsValid(vm) then vm:StopParticleEmission() end
                self.AllumageEnCours = false
            end)
        end

    else
        self:SetRecue(false)
        self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
        -- Bouffée : la main prend la cigarette aux lèvres, l'emporte, la ramène.
        self:SetGesteN(4)
        self:SetGesteA(CurTime())
        self:SetGesteB(CurTime() + D.souffle)
        self.BobScale, self.SwayScale = 0.1, 0.1
        self:Differer("finBouffee", D.finBouffee, function()
            if not IsValid(self) then return end
            self:SendWeaponAnim(ACT_VM_PRIMARYATTACK_1)
            self.BobScale, self.SwayScale = 0.5, 0.5
        end)
        self:Differer("souffle", D.souffle, function()
            if IsValid(self) then self:Souffler() end
        end)
        self:Differer("bouffee", 0.3, function()
            if IsValid(self) then self.BouffeeEnCours = true end
        end)
        self:Differer("finFumee", 6.13, function()
            if IsValid(self) then self.BouffeeEnCours = false end
        end)
        self:Differer("toux", D.toux, function()
            if SERVER and IsValid(self) and math.random(5) == 1 then
                self:EmitSound("ambient/voices/cough" .. math.random(4) .. ".wav", 70)
            end
        end)
        self:SetNextPrimaryFire(CurTime() + D.apresBouffee)
    end
end

function SWEP:Souffler()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    self:EmitSound("player/suit_sprint.wav", 60, 60, 0.6)
    local fx = EffectData()
    fx:SetOrigin(owner:GetShootPos())
    fx:SetStart(owner:GetShootPos())
    fx:SetEntity(self)
    fx:SetNormal(owner:GetAimVector())
    fx:SetAttachment(1)
    util.Effect("lbdh_fumee_bouffee", fx)
    if SERVER then
        self:SetTabac(math.max(1, self:GetTabac() - 5))
    elseif IsFirstTimePredicted() and owner == LocalPlayer() and LBDH_BC.Bouffee then
        LBDH_BC.Bouffee()
    end
end

-- Clic droit : la cigarette en main (ou une du paquet) passe au camarade regardé.
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 1)
    if CLIENT then return end
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    local cible = owner:GetEyeTrace().Entity
    local classe = self:GetClass()
    local donnable = IsValid(cible) and cible:IsPlayer() and cible:Alive()
        and owner:GetPos():Distance(cible:GetPos()) <= 78 and not cible:HasWeapon(classe)

    -- 12/11 : sans camarade à qui la tendre, clic droit = tapoter la cendre
    -- (cigarette allumée, hors d'un autre geste).
    if not donnable then
        local a, b = self:GetGesteA(), self:GetGesteB()
        if self:GetAllumee() and not (a > 0 and CurTime() < b) then
            self:SetGesteN(7)
            self:SetGesteA(CurTime())
            self:SetGesteB(CurTime() + 1.8)
            self:SetNextSecondaryFire(CurTime() + 2)
            self:SetNextPrimaryFire(math.max(self:GetNextPrimaryFire(), CurTime() + 1.8))
        end
        return
    end

    local w = cible:Give(classe)
    if not IsValid(w) then return end
    -- Vu des autres : le bras se tend, la cigarette au bout des doigts.
    self:SetGesteN(8)
    self:SetGesteA(CurTime())
    self:SetGesteB(CurTime() + 1.4)
    w:SetRestantes(1)
    w:SetEtape(self:GetEtape())
    w:SetAllumee(self:GetAllumee())
    w:SetRecue(self:GetAllumee())
    w:SetTabac(self:GetTabac())
    cible:SelectWeapon(classe)

    -- Le donneur garde le reste du paquet, sans mégot.
    self.Differes = {}
    self:SetAllumee(false)
    self:SetRecue(false)
    self:SetEtape(0)
    self:SetTabac(100)
    self:SetRestantes(self:GetRestantes() - 1)
    if self:GetRestantes() <= 0 then
        owner:StripWeapon(classe)
    else
        self:SendWeaponAnim(ACT_VM_DRAW)
    end
end

function SWEP:Reload() end

function SWEP:Deploy()
    self:Posture()
    if SERVER and self:GetEtape() == 1 then self:SetEtape(0) end -- pas allumée : retour au paquet
    self.Differes = {}
    self.ProchaineCendre = CurTime()
    self:SendWeaponAnim(ACT_VM_DRAW)
    self:SetNextPrimaryFire(CurTime() + 1)
    return true
end

function SWEP:Holster()
    self:RetirerModele()
    self.Differes = {}
    if self:GetAllumee() then
        if CLIENT then
            self:JeterMegot()
        else
            timer.Simple(0.05, function()
                if IsValid(self) then self:FinCigarette() end
            end)
        end
    elseif SERVER then
        self:SetEtape(0)
    end
    return true
end

function SWEP:OnDrop()
    self:RetirerModele()
    self.Differes = {}
    self:SetAllumee(false)
    self:SetEtape(0)
end

function SWEP:OnRemove()
    self:RetirerModele()
end

-- Cigarette finie, noyée ou jetée : une de moins dans le paquet.
function SWEP:FinCigarette()
    if CLIENT then return end
    self.Differes = {}
    self:SetAllumee(false)
    self:SetRecue(false)
    self:SetEtape(0)
    self:SetTabac(100)
    self:SetRestantes(self:GetRestantes() - 1)
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    if self:GetRestantes() <= 0 then
        owner:StripWeapon(self:GetClass())
    elseif owner:GetActiveWeapon() == self then
        self:SendWeaponAnim(ACT_VM_DRAW)
    end
end

function SWEP:RetirerModele()
    if IsValid(self.ModeleBouche) then self.ModeleBouche:Remove() end
    self.ModeleBouche = nil
    if CLIENT and LBDH_BC.RetirerAccessoire then LBDH_BC.RetirerAccessoire(self) end
    if self.EmetteurFumee and self.EmetteurFumee:IsValid() then self.EmetteurFumee:Finish() end
    self.EmetteurFumee = nil
end

if not CLIENT then return end

function SWEP:EtincelleBriquet()
    if not IsValid(self) then return end
    local owner = self:GetOwner()
    local vm = IsValid(owner) and owner:GetViewModel()
    if not IsValid(vm) then return end
    if GetViewEntity() == LocalPlayer() then
        ParticleEffectAttach("lighter_flame", PATTACH_POINT_FOLLOW, vm, 2)
    end
    surface.PlaySound("lbdh/cigarettes/pierre" .. math.random(1, 4) .. ".ogg")
    local att = vm:GetAttachment(2)
    if att then
        local fx = EffectData()
        fx:SetOrigin(att.Pos)
        fx:SetScale(0.01)
        fx:SetRadius(0.05)
        fx:SetMagnitude(0.01)
        fx:SetNormal(Vector(0, 0, 1))
        util.Effect("Sparks", fx)
    end
end

-- Mégot lancé devant soi (objet client, 10 s).
function SWEP:JeterMegot()
    if not IsFirstTimePredicted() then return end
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    local m = ents.CreateClientProp(MODELE_ALLUMEE)
    if not IsValid(m) then return end
    m:SetPos(owner:EyePos() + owner:EyeAngles():Forward() * 5)
    m:Spawn()
    m:PhysicsInit(SOLID_VPHYSICS)
    m:SetSolid(SOLID_VPHYSICS)
    m:SetMoveType(MOVETYPE_VPHYSICS)
    m:SetColor(Color(185, 185, 185))
    local phys = m:GetPhysicsObject()
    if IsValid(phys) then
        phys:Wake()
        phys:AddVelocity(owner:GetVelocity() + owner:EyeAngles():Forward() * 200)
        phys:AddAngleVelocity(Vector(200, 200, 50))
    end
    SafeRemoveEntityDelayed(m, 10)
end

function SWEP:PreDrawViewModel(vm)
    local v = LBDH_BC.Paquets[self.Variante]
    if not v then return end
    local i, j = LBDH_BC.IndexMateriau(vm, "cigbox"), LBDH_BC.IndexMateriau(vm, "lighter")
    if i then vm:SetSubMaterial(i, v.paquet) end
    if j then vm:SetSubMaterial(j, v.briquet) end
end

function SWEP:PostDrawViewModel(vm)
    vm:SetSubMaterial()
end

-- Cigarette au coin des lèvres (troisième personne et autres joueurs) ; même
-- calage que l'addon d'origine, rotation comprise autour de l'axe de l'arme.
local function positionBouche(wep, ply)
    local att = ply:LookupAttachment("mouth")
    if not att or att <= 0 then return end
    local a = ply:GetAttachment(att)
    local tete = ply:LookupBone("ValveBiped.Bip01_Head1")
    if not (a and tete) then return end
    local _, ang = ply:GetBonePosition(tete)
    if not ang then return end
    ang:RotateAroundAxis(wep:GetUp(), 90)
    return a.Pos + a.Ang:Forward() * 0.12, ang
end

function SWEP:DrawWorldModel(flags)
    local owner = self:GetOwner()

    -- Rappel du geste posé au premier dessin, chez qui voit ce joueur.
    if LBDH_BC.AccrocherGeste then LBDH_BC.AccrocherGeste(owner) end

    if not IsValid(owner) then
        self:DrawModel(flags)
        return
    end
    if owner:GetModel() == "models/error.mdl" then return end

    -- 12/11 : paquet et briquet vus des autres (cl_accessoires.lua).
    local geste, t = LBDH_BC.TempsGeste(self)
    local etape = self:GetEtape()
    local objet
    -- Le paquet est rangé une fois la cigarette prise aux lèvres (la main
    -- redescend, puis il disparaît) ; le briquet ne sort que pour allumer.
    local offre = geste == "offrir" and t < 0.62
    if geste == "sortir" then
        objet = (t < 0.62) and "sortie" or ((t < 0.8) and "paquet" or nil)
    elseif geste == "allumer" then
        objet = (t < 0.7) and "briquet" or nil
    elseif offre then
        objet = nil
    elseif etape == 0 then
        objet = "paquet"
    end
    if objet and LBDH_BC.DessinerAccessoire then
        local v = LBDH_BC.Paquets[self.Variante]
        local acc = LBDH_BC.DessinerAccessoire(owner, self, objet, v and self:MateriauxAccessoire(v))
        -- Flamme du briquet, de l'étincelle jusqu'à ce que la main reparte.
        if IsValid(acc) and geste == "allumer" and t > 0.26 and t < 0.66 then
            local a = acc:GetAttachment(2)
            if a then self:Flamme(a.Pos) end
        end
    end

    -- La cigarette : rien tant qu'elle est dans le paquet ; pendant « sortir »,
    -- aux lèvres dès qu'elles l'ont tirée du paquet.
    if etape < 1 and not (geste == "sortir" and t >= 0.62) and not offre then return end

    local mdl = self.ModeleBouche
    if not IsValid(mdl) then
        mdl = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
        if not IsValid(mdl) then return end
        mdl:SetNoDraw(true)
        mdl:SetModelScale(0.65)
        self.ModeleBouche = mdl
        self.ModeleAllume = false
    end
    local allumee = self:GetAllumee()
    if self.ModeleAllume ~= allumee then
        mdl:SetModel(allumee and MODELE_ALLUMEE or self.WorldModel)
        self.ModeleAllume = allumee
    end
    local pos, ang = positionBouche(self, owner)
    -- 12/11 : allumée, la cigarette est dans les doigts (entre l'index et le
    -- majeur, dans l'axe Y de la main), au repos bras le long du corps comme
    -- pendant la bouffée. Aux lèvres seulement avant d'être allumée et le
    -- temps du briquet.
    if self:CigEnMain() then
        local h = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        local mh = h and owner:GetBoneMatrix(h)
        local anim = LBDH_BC.Anims and LBDH_BC.Anims.fumer
        if mh and anim then
            local Y = mh:GetRight() * -1
            local p = mh * anim.prise
            pos = p - Y * 1.6
            local a = Y:Angle()
            a:RotateAroundAxis(a:Right(), -90)
            ang = a
        end
    end
    if not pos then return end
    mdl:SetPos(pos)
    mdl:SetAngles(ang)
    mdl:SetupBones()
    mdl:DrawModel()

    if allumee then self:FumeeBout(pos + ang:Up() * 3.0) end

    -- Cendre qui tombe à chaque petit coup de l'index (t 0,32 et 0,52).
    if geste == "cendre" then
        local coup = (t >= 0.52) and 2 or ((t >= 0.32) and 1 or 0)
        local cle = self:GetGesteA() * 10 + coup
        if coup > 0 and self.CendreVue ~= cle then
            self.CendreVue = cle
            self:Cendre(pos + ang:Up() * 3.0)
        end
    end
end

-- La cigarette est-elle dans la main ? Allumée, hors du temps où l'anim la
-- remet aux lèvres (briquet).
function SWEP:CigEnMain()
    local geste, t = LBDH_BC.TempsGeste(self)
    if geste == "offrir" then return t < 0.62 end
    if not self:GetAllumee() then return false end
    local t, a, b = CurTime(), self:GetGesteA(), self:GetGesteB()
    if a <= 0 or t <= a or t >= b then return true end
    local _, _, cig = LBDH_BC.EtatGeste(self)
    return cig == 1
end
SWEP.LBDH_BC_EnMain = SWEP.CigEnMain

-- Doigts au repos : la cigarette entre l'index et le majeur, ou le paquet serré.
function SWEP:LBDH_BC_DoigtsRepos()
    if self:CigEnMain() then return "repos" end
end

-- Pose de repos tant que le paquet est en main : bras le long du corps,
-- paquet debout dans la main (BC.Repos.paquet, doigts compris).
function SWEP:LBDH_BC_Repos()
    if self:GetEtape() == 0 then return "paquet" end
end

-- Sous-matériaux du paquet et du briquet de la variante (index de v_cig.mdl).
function SWEP:MateriauxAccessoire(v)
    if self.MatsAcc then return self.MatsAcc end
    local ent = self.Accessoire
    if not IsValid(ent) then return nil end
    local i, j = LBDH_BC.IndexMateriau(ent, "cigbox"), LBDH_BC.IndexMateriau(ent, "lighter")
    if not (i and j) then return nil end
    self.MatsAcc = { [i] = v.paquet, [j] = v.briquet }
    return self.MatsAcc
end

-- Quelques flocons de cendre qui tombent du bout.
function SWEP:Cendre(bout)
    local em = self.EmetteurFumee
    if not em or not em:IsValid() then
        em = ParticleEmitter(bout)
        self.EmetteurFumee = em
    end
    if not em then return end
    for _ = 1, 5 do
        local p = em:Add("particle/smokesprites_000" .. math.random(1, 9), bout + VectorRand() * 0.2)
        if p then
            p:SetVelocity(VectorRand() * 3 + Vector(0, 0, -6))
            p:SetGravity(Vector(0, 0, -90))
            p:SetAirResistance(20)
            p:SetDieTime(math.Rand(0.8, 1.4))
            p:SetStartAlpha(230) p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(0.15, 0.3)) p:SetEndSize(0.1)
            p:SetColor(95, 95, 95)
            p:SetCollide(true)
        end
    end
end

-- Petite flamme au bout du briquet.
function SWEP:Flamme(pos)
    local tps = CurTime()
    if (self.ProchaineFlamme or 0) > tps then return end
    self.ProchaineFlamme = tps + 0.03
    local em = self.EmetteurFumee
    if not em or not em:IsValid() then
        em = ParticleEmitter(pos)
        self.EmetteurFumee = em
    end
    if not em then return end
    local p = em:Add("effects/fire_cloud" .. math.random(1, 2), pos)
    if p then
        p:SetVelocity(Vector(0, 0, math.Rand(8, 14)))
        p:SetDieTime(math.Rand(0.12, 0.2))
        p:SetStartAlpha(220)
        p:SetEndAlpha(0)
        p:SetStartSize(math.Rand(0.5, 0.8))
        p:SetEndSize(0.1)
        p:SetRoll(math.Rand(0, 360))
        p:SetColor(255, 190, 110)
    end
end

-- Filet de fumée au bout de la cigarette allumée.
function SWEP:FumeeBout(bout)
    local t = CurTime()
    if (self.ProchaineVolute or 0) > t then return end
    self.ProchaineVolute = t + 0.09

    local em = self.EmetteurFumee
    if not em or not em:IsValid() then
        em = ParticleEmitter(bout)
        self.EmetteurFumee = em
    end
    if not em then return end
    em:SetPos(bout)

    local p = em:Add("particle/smokesprites_000" .. math.random(1, 9), bout)
    if p then
        p:SetVelocity(Vector(math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(6, 10)))
        p:SetGravity(Vector(0, 0, math.Rand(4, 9)))
        p:SetAirResistance(60)
        p:SetDieTime(math.Rand(1.6, 2.4))
        p:SetStartAlpha(math.Rand(45, 70))
        p:SetEndAlpha(0)
        p:SetStartSize(0.4)
        p:SetEndSize(math.Rand(3, 5))
        p:SetRoll(math.Rand(-3, 3))
        p:SetRollDelta(math.Rand(-0.6, 0.6))
        p:SetColor(175, 175, 175)
    end
end

-- Cigarettes restantes, discret en bas de l'écran.
surface.CreateFont("LBDH_BC_Paquet", { font = "Bahnschrift SemiBold", size = math.max(14, math.floor(ScrH() * 0.017)), weight = 600, antialias = true })

function SWEP:DrawHUD()
    local v = LBDH_BC.Paquets[self.Variante]
    if not v then return end
    local n = self:GetRestantes()
    local txt = string.format("%s · %d cigarette%s", v.nom, n, n > 1 and "s" or "")
    draw.SimpleTextOutlined(txt, "LBDH_BC_Paquet", ScrW() / 2, ScrH() * 0.93, Color(225, 220, 205), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 160))
end

