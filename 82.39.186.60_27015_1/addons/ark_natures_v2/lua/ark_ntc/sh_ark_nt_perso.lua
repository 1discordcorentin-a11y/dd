-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_perso.lua
-- ───────────────────────────────────────────────────────────────
-- Persos et joueurs du moteur d'origine :
--  * Player : enveloppe du joueur GMod (GetControlledCharacter, caméra…) ;
--  * CharacterSimple / Shinobi : enveloppe d'un joueur ou d'un PNJ GMod.
--    GetLocation() = centre de capsule (88 cm au-dessus des pieds), en cm
--    d'Unreal ; GetRotation() = lacet du perso ; GetControlRotation() = visée.
--    L'identifiant est l'EntIndex (le même côté client).
-- Les autres classes d'entités (Prop, HitBox, Blueprint…) sont déclarées ici ;
-- leur fabrication est dans les fichiers serveur / client.
-- ───────────────────────────────────────────────────────────────

ARK_NTC = ARK_NTC or {}
local C = ARK_NTC.Config
local UE = ARK_NTC.UE
local CL = ARK_NTC.ClassLib
local R = ARK_NTC.Reseau
local V, Rot = UE.Vector, UE.Rotator
local K = ARK_NTC.Classes
local Acteur = ARK_NTC.Acteur

local function Classe(nom, parent)
    return CL.Registre[nom] or CL.CreerClasse(nom, parent)
end

K.CharacterSimple = Classe("CharacterSimple", Acteur)
K.Shinobi = Classe("Shinobi", K.CharacterSimple)
K.Puppet = Classe("Puppet", K.CharacterSimple)
K.Prop = Classe("Prop", Acteur)
K.HitBox = Classe("HitBox", K.Prop)
K.SphereBox = Classe("SphereBox", K.Prop)
K.Blueprint = Classe("Blueprint", Acteur)
K.StaticMesh = Classe("StaticMesh", Acteur)
K.Particle = Classe("Particle", Acteur)
K.Decal = Classe("Decal", Acteur)
K.Sound = Classe("Sound", Acteur)
K.Player = Classe("Player", CL.BaseClass)

local CS, Shinobi, Joueur = K.CharacterSimple, K.Shinobi, K.Player

-- Joueur ------------------------------------------------------------------------------

rawset(Joueur, "__estJoueur", true)
local cacheJ = setmetatable({}, {__mode = "k"})

function ARK_NTC.Joueur(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end
    local j = cacheJ[ply]
    if j then return j end
    j = setmetatable({}, Joueur)
    rawset(j, "__ply", ply)
    rawset(j, "__valeurs", {})
    cacheJ[ply] = j
    return j
end

function Joueur:IsValid() return IsValid(rawget(self, "__ply")) end
function Joueur:GetID() return self.__ply:EntIndex() end
function Joueur:GetControlledCharacter() return ARK_NTC.Acteur_GMod(self.__ply) end
function Joueur:GetName() return self.__ply:Nick() end
Joueur.GetAccountName = Joueur.GetName
function Joueur:GetSteamID() return self.__ply:SteamID64() or "" end
function Joueur:GetPing() return self.__ply:Ping() end
function Joueur:IsLocalPlayer() return CLIENT and self.__ply == LocalPlayer() end
-- (K2, reprise 2 du 30/09 soir) CAMÉRA 3e PERSONNE du joueur nanos, MESURÉE dans les prises du vrai client
-- (verite/<J>/son_index.json « auditeur », 4 tangages -35,2° / -5,6° / 0° / +19,7°) : pivot 157,3 cm au-dessus des pieds
-- (67,1 cm au-dessus du centre de capsule), bras de 287 cm dans l'axe de la visée (écart <= 0,4 cm). Le code d'origine vise
-- par des traces DEPUIS GetCameraLocation (Katon_07 : trace de 300 cm -> tornade à 1,13 m devant le lanceur ; depuis l'œil
-- GMod, 1re personne : 4 m devant, MESURÉ). Bras « à ressort » d'Unreal : rentré devant le décor (trace pivot -> caméra).
local CAM_PIVOT_CM, CAM_BRAS_CM = 157.3, 287.0
local function Camera3P(ply, ang)
    local E = C.ECHELLE
    local pivot = ply:GetPos() + Vector(0, 0, CAM_PIVOT_CM * E)
    local fin = pivot - ang:Forward() * (CAM_BRAS_CM * E)
    if util and util.TraceHull then
        local tr = util.TraceHull({start = pivot, endpos = fin, mins = Vector(-5, -5, -5), maxs = Vector(5, 5, 5),
            mask = MASK_SOLID_BRUSHONLY})
        if tr and tr.Hit and tr.HitPos then return tr.HitPos end
    end
    return fin
end
function Joueur:GetCameraLocation()
    local ply = self.__ply
    local ang = (CLIENT and ply == LocalPlayer() and ARK_NTC.VueLocale) and ARK_NTC.VueLocale().angles or ply:EyeAngles()
    return UE.DepuisSource(Camera3P(ply, ang))
end
function Joueur:GetCameraRotation()
    if CLIENT and self.__ply == LocalPlayer() and ARK_NTC.VueLocale then return UE.RotDepuisSource(ARK_NTC.VueLocale().angles) end
    local a = self.__ply:EyeAngles()
    return Rot(-a.p, -a.y, 0)
end
function Joueur:GetControlRotation()
    local a = self.__ply:EyeAngles()
    return Rot(-a.p, -a.y, 0)
end
function Joueur:GetCameraArmLength() return 0 end
function Joueur:Notify(sText, xType, nDuree)
    if SERVER then R.Envoyer("GM::Notify", {self.__ply}, sText, tostring(xType or "info"), nDuree or 3) end
end
function Joueur:NotifyCustom(t)
    if SERVER and type(t) == "table" then R.Envoyer("GM::Notify", {self.__ply}, (t.sTitle or "") .. " " .. (t.sMessage or ""), "info", t.nDuration or 3) end
end

function ARK_NTC.LP()
    if not CLIENT then return nil end
    return ARK_NTC.Joueur(LocalPlayer())
end

-- joueurs « dans le déclencheur d'optimisation » : tous les joueurs
function ARK_NTC.JoueursAOI()
    local l = {}
    for _, p in ipairs(player.GetAll()) do l[#l + 1] = ARK_NTC.Joueur(p) end
    return l
end

-- Persos GMod ---------------------------------------------------------------------------

local cacheE = setmetatable({}, {__mode = "k"})
local pnjs = {}                 -- PNJ / nextbots vivants (évite de parcourir ents.GetAll)
ARK_NTC.PNJ = pnjs

local function EstPerso(ent)
    return IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or (ent.IsNextBot and ent:IsNextBot()))
end
ARK_NTC.EstPerso = EstPerso

function ARK_NTC.Acteur_GMod(ent)
    if not EstPerso(ent) then return nil end
    local w = cacheE[ent]
    if w and not rawget(w, "__detruit") then return w end
    w = CL.Instancier(Shinobi, ent:EntIndex())
    ARK_NTC.InitActeur(w)
    rawset(w, "__ent", ent)
    rawset(w, "__collision", ARK_NTC.Enums.CollisionType.Normal)
    w.GM_bIsShinobi = true
    cacheE[ent] = w
    if not ent:IsPlayer() then pnjs[ent] = true end
    CL.Declencher(w, "Spawn")
    return w
end

-- Arkaia (12/12/2026) : l'enveloppe d'un perso SANS la creer (nil si le moteur ne l'a jamais touche)
function ARK_NTC.ActeurExistant(ent)
    local w = cacheE[ent]
    if w and not rawget(w, "__detruit") then return w end
end

function ARK_NTC.LC()
    if not CLIENT then return nil end
    return ARK_NTC.Acteur_GMod(LocalPlayer())
end

R.ResoudreJoueur = function(idx)
    local e = Entity(idx)
    if IsValid(e) and e:IsPlayer() then return ARK_NTC.Joueur(e) end
end
R.ResoudreActeur = function(id)
    if id and id < 8192 then return ARK_NTC.Acteur_GMod(Entity(id)) end
    return CL.Instances[id]
end

hook.Add("OnEntityCreated", "ArkNT_PNJ", function(ent)
    timer.Simple(0, function()
        if IsValid(ent) and not ent:IsPlayer() and EstPerso(ent) then pnjs[ent] = true end
    end)
end)

hook.Add("EntityRemoved", "ArkNT_Persos", function(ent)
    pnjs[ent] = nil
    local w = cacheE[ent]
    if w and not rawget(w, "__detruit") then w:Destroy() end
    cacheE[ent] = nil
end)

-- CharacterSimple.GetAll : joueurs, PNJ et persos créés par les jutsus (projectiles)
ARK_NTC.PersosRuntime = ARK_NTC.PersosRuntime or {}
CS.GetAll = function()
    local l = {}
    for _, p in ipairs(player.GetAll()) do
        local w = ARK_NTC.Acteur_GMod(p)
        if w then l[#l + 1] = w end
    end
    for e in pairs(pnjs) do
        local w = IsValid(e) and ARK_NTC.Acteur_GMod(e)
        if w then l[#l + 1] = w end
    end
    for obj in pairs(ARK_NTC.PersosRuntime) do
        if obj:IsValid() then l[#l + 1] = obj else ARK_NTC.PersosRuntime[obj] = nil end
    end
    return l
end
Shinobi.GetAll = function()
    local l = {}
    for _, w in ipairs(CS.GetAll()) do if w:IsA(Shinobi) then l[#l + 1] = w end end
    return l
end
K.Puppet.GetAll = function() return {} end

-- Méthodes moteur des persos GMod (Shinobi) ----------------------------------------------

function Shinobi:IsValid()
    return not rawget(self, "__detruit") and IsValid(rawget(self, "__ent"))
end

function Shinobi:GetEntity() return rawget(self, "__ent") end

function Shinobi:GetLocation()
    local e = self.__ent
    return UE.DepuisSource(e:GetPos()) + V(0, 0, C.CENTRE)
end

function Shinobi:SetLocation(v)
    if not v then return end
    local e = self.__ent
    if SERVER or e == LocalPlayer() then e:SetPos(UE.VersSource(v - V(0, 0, C.CENTRE))) end
end

-- lacet du perso : celui fixé par le jutsu (SetForcedRotationMode(false) + RotateTo),
-- sinon celui de la visée
function ARK_NTC.Lacet(e)
    if e:IsPlayer() then
        if CLIENT and e == LocalPlayer() and ARK_NTC.LacetLocal then return ARK_NTC.LacetLocal end
        if e:GetNW2Bool("ArkNT_LacetFixe", false) then return e:GetNW2Float("ArkNT_Lacet", 0) end
        return e:EyeAngles().y
    end
    return e:GetAngles().y
end

function Shinobi:GetRotation() return Rot(0, -ARK_NTC.Lacet(self.__ent), 0) end

function Shinobi:SetRotation(r)
    if not r then return end
    local e = self.__ent
    if e:IsPlayer() then
        if e:GetNW2Bool("ArkNT_LacetFixe", false) then
            if SERVER then e:SetNW2Float("ArkNT_Lacet", -r.Yaw) end
            if CLIENT and e == LocalPlayer() then ARK_NTC.FixerLacetLocal(-r.Yaw) end
        elseif SERVER then
            local a = e:EyeAngles()
            e:SetEyeAngles(Angle(a.p, -r.Yaw, 0))
        end
    elseif SERVER then
        e:SetAngles(Angle(0, -r.Yaw, 0))
    end
end

function Shinobi:RotateTo(r, nTemps) self:SetRotation(r) end

function Shinobi:TranslateTo(pos, nTemps, nExp)
    if SERVER and ARK_NTC.TranslaterPerso then return ARK_NTC.TranslaterPerso(self, pos, nTemps, nExp) end
end

function Shinobi:GetControlRotation()
    local e = self.__ent
    if e:IsPlayer() then
        local a = e:EyeAngles()
        return Rot(-a.p, -a.y, 0)
    end
    return Rot(0, -e:GetAngles().y, 0)
end

function Shinobi:GetVelocity() return UE.DepuisSource(self.__ent:GetVelocity()) end

function Shinobi:GetScale()
    local s = self.__ent:GetModelScale() or 1
    return V(s, s, s)
end
function Shinobi:SetScale(s) rawset(self, "__echelle", s) end

function Shinobi:IsFalling()
    local e = self.__ent
    if e:IsPlayer() and e:GetMoveType() == MOVETYPE_NOCLIP then return false end
    return not e:IsOnGround() and e:WaterLevel() < 2
end
function Shinobi:IsOnGround() return self.__ent:IsOnGround() end
function Shinobi:WaterLevel() return self.__ent:WaterLevel() end
function Shinobi:IsSwimming() return self.__ent:WaterLevel() >= 2 end

function Shinobi:GetPlayer()
    local e = self.__ent
    if e:IsPlayer() then return ARK_NTC.Joueur(e) end
end
Shinobi.GetNetworkAuthority = Shinobi.GetPlayer
function Shinobi:HasNetworkAuthority()
    if SERVER then return not self.__ent:IsPlayer() end
    return self.__ent == LocalPlayer()
end

function Shinobi:GetHealth() return self.__ent:Health() end
function Shinobi:GetMaxHealth() return self.__ent:GetMaxHealth() end
function Shinobi:SetHealth(n) if SERVER then self.__ent:SetHealth(n) end end

function Shinobi:GetULID()
    local e = self.__ent
    if e:IsPlayer() then
        local s = e:SteamID64()
        if not s or s == "0" or e:IsBot() then return "bot_" .. e:EntIndex() end
        return "joueur_" .. s
    end
    return "pnj_" .. e:EntIndex()
end

-- repère LOCAL de l'os d'origine (squelette UE) par rapport au perso, pour les décalages tPos exprimés dans le
-- repère de l'os : tête = X vers le haut, Y vers l'arrière (Rot(90, 0, -90)). Mesuré sur la vérité nanos de
-- Raiton_10 (ARK_Stun_Final, sBone "Head", tPos (45, 24, 0), bAbsolute) : anneaux ~20 cm au-dessus du crâne et
-- en arrière de la tête ; sans ce repère ils tombaient 45 cm DEVANT le visage, à hauteur des yeux.
local REPERE_OS = {Head = Rot(90, 0, -90)}

function Shinobi:GetSocketTransform(sOs)
    local e = self.__ent
    local rot = self:GetRotation()
    if not sOs or sOs == "" then return {Location = self:GetLocation(), Rotation = rot} end
    local rotOs = REPERE_OS[sOs] and UE.Composer(rot, REPERE_OS[sOs]) or rot
    local loc
    local nom = C.OS[sOs]
    if nom then
        local id = e:LookupBone(nom)
        if id then
            local p = e:GetBonePosition(id)
            if p and p ~= e:GetPos() then loc = UE.DepuisSource(p) end
        end
    end
    if not loc then
        local d = C.OS_DEFAUT[sOs]
        if d then loc = self:GetLocation() + rot:RotateVector(V(d[1], d[2], d[3])) else loc = self:GetLocation() end
    elseif sOs == "Mouth" then
        loc = loc + rot:GetForwardVector() * 10 - V(0, 0, 4)
    end
    return {Location = loc, Rotation = rotOs}
end

function Shinobi:GetInputs()
    local e = self.__ent
    if not e:IsPlayer() then return {} end
    return {f = e:KeyDown(IN_FORWARD), b = e:KeyDown(IN_BACK), l = e:KeyDown(IN_MOVELEFT), r = e:KeyDown(IN_MOVERIGHT),
        j = e:KeyDown(IN_JUMP), c = e:KeyDown(IN_DUCK)}
end

function Shinobi:SetCollision(t)
    rawset(self, "__collision", t)
    if SERVER then
        local e = self.__ent
        if t == ARK_NTC.Enums.CollisionType.NoCollision then
            e:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
        else
            e:SetCollisionGroup(e:IsPlayer() and COLLISION_GROUP_PLAYER or COLLISION_GROUP_NPC)
        end
    end
end

function Shinobi:SetCharacterVisibility(b)
    if not SERVER then return end
    local e = self.__ent
    e:SetNoDraw(not b)
    local w = e.GetActiveWeapon and e:GetActiveWeapon()
    if IsValid(w) then w:SetNoDraw(not b) end
end
Shinobi.SetVisibility = Shinobi.SetCharacterVisibility

-- persos créés par les jutsus (projectiles, sans entité GMod) : réponses par défaut
function CS:GetPlayer() return nil end
function CS:GetHealth() return self.GM_nSante or 100 end
function CS:GetMaxHealth() return 100 end
function CS:SetHealth(n) self.GM_nSante = n end
function CS:IsFalling() return false end
function CS:IsOnGround() return not (rawget(self, "__proj") and self.__proj.vol) end
function CS:WaterLevel() return 0 end
function CS:GetControlRotation() return self:GetRotation() end

function CS:IsDeath()
    local e = rawget(self, "__ent")
    if IsValid(e) then
        if e:IsPlayer() then return not e:Alive() end
        return e:Health() <= 0
    end
    return self:GetValue("bDeath", false)
end

-- événements d'Animation Blueprint : sans équivalent GMod (cosmétiques) sauf
-- ceux traités par le runtime (gravité, vitesse…)
function CS:CallAnimationBlueprintEvent(sEv, ...)
    local f = self.__EvenementsABP and self.__EvenementsABP[sEv]
    if f then return f(self, ...) end
    ARK_NTC.LogUnique("abp" .. sEv, "événement d'Animation Blueprint sans équivalent (sans effet) : " .. sEv)
end

