-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/cl_ark_nt_blueprints.lua
-- ───────────────────────────────────────────────────────────────
-- Visuels des Blueprints et des porteurs, côté client (spécification :
-- sh_ark_nt_blueprints.lua / blueprints.json). Le Lua ne dessine rien : il
-- pose des MDL (ClientsideModel) et lance / place des systèmes PCF livrés.
--  * dragons (Katon_A_Dragon, Dragon_Katon_Ult, Dragon_Suiton_Ult) : modèle
--    sk_wep_eff_d28dragon (peau du Blueprint, séquence attackloop en boucle)
--    au repère de l'acteur ; composants Niagara = particules attachées au
--    Blueprint (position / rotation / échelle relatives des gabarits),
--    actives à la création ou à ActiveTrail ; détruites avec l'acteur ;
--  * BP_Parent / BP_Suiton_Jet : ReceiveTick de BP_Parent rejoué ici (le
--    Blueprint tourne vers la visée à RotationSpeed °/s, se pose à l'os +
--    Location) ; jet : trace depuis la particule (3900 cm, persos traversés),
--    Size = distance / 1450 (2 sans impact) -> SetParameterFloat("Size") et
--    dispatcher OnHit (lié par Suiton.lua) ;
--  * porteurs CharacterSimple : balle invisible (M_Transparent), requin
--    (modèle + rotation / position relatives du maillage relayées) ;
--    rotation lissée entre deux synchronisations (20 Hz).
-- ───────────────────────────────────────────────────────────────

local C = ARK_NTC.Config
local UE = ARK_NTC.UE
local R = ARK_NTC.Reseau
local K = ARK_NTC.Classes
local BP = ARK_NTC.BP
local V, Rot = UE.Vector, UE.Rotator
local AR = ARK_NTC.Enums.AttachmentRule
local Protege = ARK_NTC.Protege
local Valide = BP.Valide
local Acteur = ARK_NTC.Acteur

local function Faire(o, m, ...)
    local f = o and o[m]
    if f then return f(o, ...) end
end

local dragons = {}        -- mirroir Blueprint -> état visuel
local rayons = {}         -- mirroir BP_Parent / BP_Suiton_Jet -> état
local porteurs = {}       -- mirroir CharacterSimple -> état (modèle éventuel)

local function VecT(t) return t and V(t[1] or 0, t[2] or 0, t[3] or 0) or V(0, 0, 0) end
local function RotT(t) return t and Rot(t[1] or 0, t[2] or 0, t[3] or 0) or Rot(0, 0, 0) end

-- système livré pour un nom nanos (ou un de ses alias)
local function NomVFX(c)
    local A = ARK_NTC.Assets.VFX
    if A[c.nom] then return c.nom end
    for _, a in ipairs(c.alias or {}) do if A[a] then return a end end
    return c.nom
end

local function Modele(chemin)
    if not ClientsideModel or not chemin then return nil end
    if util and util.IsValidModel and not file.Exists(chemin, "GAME") then
        ARK_NTC.LogUnique("mdl" .. chemin, "modèle absent (sans visuel) : " .. chemin)
        return nil
    end
    local cs = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
    if not IsValid(cs) then return nil end
    return cs
end

local function Sequence(cs, nom)
    local seq = Faire(cs, "LookupSequence", nom) or -1
    if seq and seq >= 0 then
        Faire(cs, "ResetSequence", seq)
        Faire(cs, "SetPlaybackRate", 1)
        return seq, math.max(Faire(cs, "SequenceDuration", seq) or 1, 0.01)
    end
    return nil, 1
end

local function Bornes(cs, marge)
    local a, b = Faire(cs, "GetModelBounds")
    if a and b then Faire(cs, "SetRenderBounds", a * marge, b * marge) end
end

-- Dragons -----------------------------------------------------------------------------------

-- composant Niagara -> particule attachée au Blueprint (aucune activation avant la pose : CP0 juste)
local function Composant(m, c)
    local nom = NomVFX(c)
    local p = K.Particle(V(0, 0, 0), Rot(0, 0, 0), "arkaia-game::" .. nom, false, false, c.parametres)
    p:AttachTo(m, AR.KeepRelative, "", nil)
    p:SetRelativeLocation(VecT(c.pos))
    p:SetRelativeRotation(RotT(c.rot))
    if c.echelle then p:SetScale(VecT(c.echelle)) end
    p:Activate(true)
    return p
end

local function CreerDragon(m, spec)
    if dragons[m] then return end
    local d = {spec = spec, particules = {}, t0 = CurTime()}
    dragons[m] = d
    d.cs = Modele(BP.MODELE_DRAGON)
    if d.cs then
        Faire(d.cs, "SetSkin", spec.peau or 0)
        d.seq, d.duree = Sequence(d.cs, spec.sequence)
        Bornes(d.cs, 1.5)
    end
    -- composants actifs à la création : posés à la première image (le Blueprint de Katon_08 naît à l'origine
    -- puis s'attache au porteur dans le même appel Lua ; Niagara ne tire rien avant le premier tick)
    d.aCreer = {}
    for _, c in ipairs(spec.niagara or {}) do
        if c.actif then d.aCreer[#d.aCreer + 1] = c end
    end
    local ev = {}
    for _, c in ipairs(spec.niagara or {}) do
        if c.evenement then
            ev[c.evenement] = function(self)
                -- Activate(bReset = true) : relance du système
                local ancien = d.actives and d.actives[c.nom]
                if ancien and ancien:IsValid() then ancien:Destroy() end
                d.actives = d.actives or {}
                d.actives[c.nom] = Composant(self, c)
                d.particules[#d.particules + 1] = d.actives[c.nom]
            end
        end
    end
    rawset(m, "__EvenementsBP", ev)
    local mat = rawget(m, "__materiauVisuel")
    if mat then d.peau = BP.PEAU_MATERIAU[ARK_NTC.NomAsset(mat)] end
end

local function MajDragon(m, d)
    if d.aCreer then
        for _, c in ipairs(d.aCreer) do d.particules[#d.particules + 1] = Composant(m, c) end
        d.aCreer = nil
    end
    local cs = d.cs
    if not IsValid(cs) then return end
    cs:SetPos(UE.VersSource(m:GetLocation()))
    cs:SetAngles(UE.AngleVersSource(m:GetRotation()))
    if d.peau and d.peau ~= d.peauPosee then
        Faire(cs, "SetSkin", d.peau)
        d.peauPosee = d.peau
    end
    if d.seq then Faire(cs, "SetCycle", ((CurTime() - d.t0) / d.duree) % 1) end
    Faire(cs, "SetNoDraw", not m:IsVisible())
end

local function DetruireDragon(m)
    local d = dragons[m]
    if not d then return end
    dragons[m] = nil
    if IsValid(d.cs) then d.cs:Remove() end
    -- composants détruits avec l'acteur (Niagara détruit : particules effacées aussitôt)
    for _, p in ipairs(d.particules) do if p:IsValid() then p:Destroy() end end
end

-- Rayons (BP_Parent, BP_Suiton_Jet) ---------------------------------------------------------

local function Perso(m, s)
    local p = s.perso or m:GetValue("Character")
    if Valide(p) then return p end
end

local function RepereRayon(m)
    local s = rayons[m]
    local perso = s and Perso(m, s)
    if not perso then return Acteur.GetLocation(m), Acteur.GetRotation(m) end
    local rot = s.rot
    if not s.rotVitesse or s.rotVitesse <= 0 then
        local c = perso:GetControlRotation()
        rot = Rot(c.Pitch, c.Yaw, c.Roll or 0)
    end
    return BP.PositionRayon(perso, s.os, rot, s.decalage), rot
end

local function CreerRayon(m, spec)
    if rayons[m] then return end
    local s = {spec = spec, rot = Acteur.GetRotation(m), rotVitesse = spec.vitesse_rotation or 0, os = spec.os,
        decalage = V(0, 0, 0), taille = spec.taille_defaut}
    rayons[m] = s
    rawset(m, "__EvenementsBP", {
        SetLocation = function(_, v) s.decalage = v and V(v.X or 0, v.Y or 0, v.Z or 0) or V(0, 0, 0) end,
        SetBone = function(_, x) s.os = x end,
        SetRotationSpeed = function(_, n) s.rotVitesse = tonumber(n) or 0 end,
        SetRotateCharacter = function(_, b) s.tournePerso = b and true or false end,
        SetRotation = function() end,
        SetUseControlRotation = function() end,
        SetCharacter = function(_, e) s.perso = e end,
        SetLocal = function(_, b) s.localActif = b and true or false end,
        SetParticle = function(_, p) s.particule = p end,
    })
    rawset(m, "GetLocation", function(self) return (RepereRayon(self)) end)
    rawset(m, "GetRotation", function(self) local _, r = RepereRayon(self) return r end)
end

local function EstPerso(e) return ARK_NTC.EstPerso and ARK_NTC.EstPerso(e) end

-- BP_Suiton_Jet (ExecuteUbergraph) : trace depuis la particule, taille, OnHit
local function TickJet(m, s)
    local p = s.particule
    if not (p and p.IsValid and p:IsValid()) then return end
    local de = p:GetLocation()
    local a = de + p:GetRotation():GetForwardVector() * s.spec.portee
    local tr = util.TraceLine({start = UE.VersSource(de), endpos = UE.VersSource(a), mask = MASK_SOLID,
        filter = function(e) return not EstPerso(e) end})
    local impact = tr and tr.Hit and not tr.StartSolid
    local taille = s.spec.taille_defaut
    local point
    if impact then
        point = UE.DepuisSource(tr.HitPos)
        taille = (point - de):Size() / s.spec.taille_ref
    end
    p:SetParameterFloat("Size", taille)
    s.taille = taille
    m.Size = taille
    -- sans impact, nanos diffuse ImpactPoint = (0,0,0) (origine du monde, invisible) : non diffusé ici
    if impact then BP.Diffuser(m, "OnHit", point, taille) end
end

local function TickRayon(m, s, dt)
    local perso = Perso(m, s)
    if not perso then return end
    -- OnRotation (Local vrai) : RInterpTo_Constant vers la visée ; OnRotationCharacter = serveur (perso)
    local c = perso:GetControlRotation()
    s.rot = BP.RInterpConst(s.rot, Rot(c.Pitch, c.Yaw, c.Roll or 0), dt, s.rotVitesse)
    if s.spec.jet then TickJet(m, s) end
end

-- Porteurs CharacterSimple ---------------------------------------------------------------------

local function CreerPorteur(m, def)
    if porteurs[m] then return end
    local rm = C.PROJECTILE.rotation_maillage
    local s = {def = def, rotMaillage = Rot(rm[1], rm[2], rm[3]), posMaillage = V(0, 0, 0), t0 = CurTime()}
    porteurs[m] = s
    if def.modele then
        s.cs = Modele(def.modele)
        if s.cs then
            s.seq, s.duree = Sequence(s.cs, def.sequence)
            Bornes(s.cs, 1.5)
        end
    end
end

local function MajPorteur(m, s)
    local cs = s.cs
    if not IsValid(cs) then return end
    local rot = m:GetRotation()
    local sc = m:GetScale()
    local pm = s.posMaillage
    local pos = m:GetLocation() + rot:RotateVector(V(pm.X * sc.X, pm.Y * sc.Y, pm.Z * sc.Z))
    cs:SetPos(UE.VersSource(pos))
    cs:SetAngles(UE.AngleVersSource(UE.Composer(rot, s.rotMaillage)))
    if sc.X ~= 1 then Faire(cs, "SetModelScale", sc.X, 0) end
    if s.seq then Faire(cs, "SetCycle", ((CurTime() - s.t0) / s.duree) % 1) end
end

local function DetruirePorteur(m)
    local s = porteurs[m]
    porteurs[m] = nil
    if s and IsValid(s.cs) then s.cs:Remove() end
end

-- rotation lissée des porteurs entre deux synchronisations (le serveur la tourne à RotationSpeed °/s)
local lisses = {}
local function Lisser(m)
    lisses[m] = {rot = Acteur.GetRotation(m)}
    rawset(m, "GetRotation", function(self)
        local l = lisses[self]
        if l and not rawget(self, "__parent") then return l.rot end
        return Acteur.GetRotation(self)
    end)
end

-- Crochets (appelés à la création du miroir, cl_ark_nt_client.lua : Visuel) ---------------------

ARK_NTC.CrochetsVisuels = ARK_NTC.CrochetsVisuels or {}
for nom, spec in pairs(BP.SPEC) do
    ARK_NTC.CrochetsVisuels[nom] = function(m)
        if spec.dragon then CreerDragon(m, spec) elseif spec.rayon then CreerRayon(m, spec) end
    end
end
for nom, def in pairs(BP.PORTEURS) do
    ARK_NTC.CrochetsVisuels[nom] = function(m)
        CreerPorteur(m, def)
        if not lisses[m] then Lisser(m) end
    end
end

K.Blueprint.ClassSubscribe("Destroy", function(m)
    DetruireDragon(m)
    rayons[m] = nil
end)
K.CharacterSimple.ClassSubscribe("Destroy", function(m)
    DetruirePorteur(m)
    lisses[m] = nil
end)

-- Relais du serveur -------------------------------------------------------------------------------

R.InternesCL["__bpev"] = function(m, sEv, ...)
    if not Valide(m) then return end
    local f = rawget(m, "__EvenementsBP") and m.__EvenementsBP[sEv]
    if f then Protege(f, m, ...) end
end

R.InternesCL["__abpev"] = function(m, sEv, x)
    if not Valide(m) then return end
    local s = porteurs[m]
    if not s then return end
    if sEv == "SetRelativeRotation" and x then s.rotMaillage = Rot(x.Pitch or 0, x.Yaw or 0, x.Roll or 0) end
    if sEv == "SetRelativeLocation" and x then s.posMaillage = V(x.X or 0, x.Y or 0, x.Z or 0) end
end

R.InternesCL["__mat"] = function(m, sMat, nIndex)
    if not Valide(m) then return end
    rawset(m, "__materiauVisuel", sMat)
    local d = dragons[m]
    if d then d.peau = BP.PEAU_MATERIAU[ARK_NTC.NomAsset(sMat)] or d.peau end
end

-- Boucle ------------------------------------------------------------------------------------------

hook.Add("Think", "ArkNT_Blueprints", function()
    local dt = FrameTime()
    for m, l in pairs(lisses) do
        if m:IsValid() then
            l.rot = UE.LerpRot(l.rot, Acteur.GetRotation(m), math.min(1, dt * 15))
        else
            lisses[m] = nil
        end
    end
    for m, s in pairs(rayons) do
        if m:IsValid() then Protege(TickRayon, m, s, dt) else rayons[m] = nil end
    end
    for m, s in pairs(porteurs) do
        if m:IsValid() then Protege(MajPorteur, m, s) else DetruirePorteur(m) end
    end
    for m, d in pairs(dragons) do
        if m:IsValid() then Protege(MajDragon, m, d) else DetruireDragon(m) end
    end
end)

