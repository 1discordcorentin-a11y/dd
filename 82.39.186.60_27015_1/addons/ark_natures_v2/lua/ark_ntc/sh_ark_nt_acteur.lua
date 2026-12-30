-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_acteur.lua
-- ───────────────────────────────────────────────────────────────
-- Acteurs du moteur d'origine (entités) : repère (cm d'Unreal), attaches
-- (AttachTo / Detach / SetRelativeLocation), TranslateTo / RotateTo,
-- minuteries et hooks par acteur (character.lua d'origine), valeurs
-- répliquées (SetValue), effets (Sound / Particle / Decal, entity_fx.lua
-- d'origine) et réplication des acteurs créés par le serveur vers les clients.
-- Les persos (joueurs, PNJ) sont des enveloppes de l'entité GMod
-- (sh_ark_nt_perso.lua) ; hitbox, blueprints, projectiles… n'existent que
-- dans ce runtime et sont simulés par le serveur.
-- ───────────────────────────────────────────────────────────────

ARK_NTC = ARK_NTC or {}
local C = ARK_NTC.Config
local UE = ARK_NTC.UE
local CL = ARK_NTC.ClassLib
local R = ARK_NTC.Reseau
local V, Rot = UE.Vector, UE.Rotator
local E = ARK_NTC.Enums

ARK_NTC.Classes = ARK_NTC.Classes or {}
local K = ARK_NTC.Classes

local Acteur = CL.Registre.Actor or CL.CreerClasse("Actor", CL.BaseClass)
rawset(Acteur, "__estActeur", true)
ARK_NTC.Acteur = Acteur

-- acteurs créés par le serveur : identifiants à partir d'un million
ARK_NTC.ProchainActeur = ARK_NTC.ProchainActeur or 1000000
function ARK_NTC.NouvelId()
    ARK_NTC.ProchainActeur = ARK_NTC.ProchainActeur + 1
    return ARK_NTC.ProchainActeur
end

local function Maintenant() return CurTime() end

-- Création ------------------------------------------------------------------------------

function ARK_NTC.InitActeur(obj, pos, rot)
    rawset(obj, "__pos", pos or V(0, 0, 0))
    rawset(obj, "__rot", rot or Rot(0, 0, 0))
    rawset(obj, "__echelle", V(1, 1, 1))
    rawset(obj, "__vel", V(0, 0, 0))
    rawset(obj, "__tVel", Maintenant())
    rawset(obj, "__enfants", {})
    rawset(obj, "__collision", E.CollisionType.NoCollision)
    obj.tSounds = {}
    return obj
end

-- acteur du runtime (serveur, ou miroir client d'identifiant connu)
function ARK_NTC.NouvelActeur(cls, pos, rot, id)
    local obj = CL.Instancier(cls, id or ARK_NTC.NouvelId())
    ARK_NTC.InitActeur(obj, pos, rot)
    return obj
end

-- Repère -------------------------------------------------------------------------------

-- repère de l'os (ou de l'acteur) auquel un enfant est attaché
function Acteur:GetSocketTransform(sOs)
    return {Location = self:GetLocation(), Rotation = self:GetRotation()}
end

local function Interp(i, t)
    local a = i.d > 0 and (t - i.t0) / i.d or 1
    return UE.Doux(a, i.exp), a >= 1
end

-- position libre (non attaché) : interpolation (TranslateTo), sinon position
-- + vitesse depuis la dernière synchro (projectiles vus par les clients)
function Acteur:__PosLibre()
    local i = rawget(self, "__interpPos")
    local t = Maintenant()
    if i then
        local a, fini = Interp(i, t)
        if fini then
            rawset(self, "__pos", i.a)
            rawset(self, "__interpPos", nil)
            return i.a
        end
        return UE.LerpVec(i.de, i.a, a)
    end
    local p = rawget(self, "__pos") or V(0, 0, 0)
    if CLIENT and rawget(self, "__extrapoler") then
        local v = rawget(self, "__vel")
        if v and not v:IsNearlyZero() then return p + v * (t - (rawget(self, "__tVel") or t)) end
    end
    return p
end

function Acteur:__RotLibre()
    local i = rawget(self, "__interpRot")
    if i then
        local a, fini = Interp(i, Maintenant())
        if fini then
            rawset(self, "__rot", i.a)
            rawset(self, "__interpRot", nil)
            return i.a
        end
        return UE.LerpRot(i.de, i.a, a)
    end
    return rawget(self, "__rot") or Rot(0, 0, 0)
end

local function Parent(self)
    local p = rawget(self, "__parent")
    if p and p:IsValid() then return p end
end

function Acteur:GetLocation()
    local p = Parent(self)
    if p then
        local base = p:GetSocketTransform(rawget(self, "__os") or "")
        local s = p:GetScale()
        local rel = rawget(self, "__relPos") or V(0, 0, 0)
        return base.Location + base.Rotation:RotateVector(V(rel.X * s.X, rel.Y * s.Y, rel.Z * s.Z))
    end
    -- une COPIE : le code d'origine modifie la valeur rendue (Katon_07 : GetLocation().Z = 0),
    -- ce qui ne doit pas déplacer l'acteur (dans nanos, GetLocation rend une valeur)
    return self:__PosLibre():Clone()
end

function Acteur:GetRotation()
    local p = Parent(self)
    if p then
        local rel = rawget(self, "__relRot") or Rot(0, 0, 0)
        if rawget(self, "__absolu") then return rel end
        return UE.Composer(p:GetSocketTransform(rawget(self, "__os") or "").Rotation, rel)
    end
    return self:__RotLibre():Clone()
end

function Acteur:GetScale()
    local s = rawget(self, "__echelle") or V(1, 1, 1)
    local p = Parent(self)
    if p then
        local ps = p:GetScale()
        return V(s.X * ps.X, s.Y * ps.Y, s.Z * ps.Z)
    end
    return s
end

function Acteur:GetRelativeLocation() return rawget(self, "__relPos") or rawget(self, "__pos") end
function Acteur:GetRelativeRotation() return rawget(self, "__relRot") or rawget(self, "__rot") end

function Acteur:GetVelocity() return rawget(self, "__vel") or V(0, 0, 0) end

function Acteur:SetScale(s)
    if type(s) == "number" then s = V(s, s, s) end
    rawset(self, "__echelle", s or V(1, 1, 1))
    self:__Maj()
end

function Acteur:SetLocation(v)
    if not v then return end
    local p = Parent(self)
    if p then
        local base = p:GetSocketTransform(rawget(self, "__os") or "")
        local s = p:GetScale()
        local l = base.Rotation:UnrotateVector(v - base.Location)
        rawset(self, "__relPos", V(l.X / (s.X ~= 0 and s.X or 1), l.Y / (s.Y ~= 0 and s.Y or 1), l.Z / (s.Z ~= 0 and s.Z or 1)))
    else
        rawset(self, "__interpPos", nil)
        rawset(self, "__pos", v:Clone())
        rawset(self, "__tVel", Maintenant())
    end
    self:__Maj()
end

function Acteur:SetRotation(r)
    if not r then return end
    local p = Parent(self)
    if p and not rawget(self, "__absolu") then
        local base = p:GetSocketTransform(rawget(self, "__os") or "").Rotation
        rawset(self, "__relRot", (base:Quaternion():Inverse() * r:Quaternion()):Rotator())
    elseif p then
        rawset(self, "__relRot", r:Clone())
    else
        rawset(self, "__interpRot", nil)
        rawset(self, "__rot", r:Clone())
    end
    self:__Maj()
end

-- d'un acteur non attaché, la position relative est sa position (racine d'Unreal)
function Acteur:SetRelativeLocation(v)
    if Parent(self) then rawset(self, "__relPos", v:Clone()) self:__Maj() else self:SetLocation(v) end
end
function Acteur:SetRelativeRotation(r)
    if Parent(self) then rawset(self, "__relRot", r:Clone()) self:__Maj() else self:SetRotation(r) end
end

function Acteur:AttachTo(parent, regle, sOs, nVie, bAbsolu)
    if not parent or not parent.IsValid or not parent:IsValid() or parent == self then return end
    local wpos, wrot = self:GetLocation(), self:GetRotation()
    local ancien = Parent(self)
    if ancien then
        local e = rawget(ancien, "__enfants")
        if e then e[self] = nil end
    end
    regle = regle or E.AttachmentRule.KeepRelative
    if regle == E.AttachmentRule.SnapToTarget then
        rawset(self, "__relPos", V(0, 0, 0))
        rawset(self, "__relRot", Rot(0, 0, 0))
    elseif regle == E.AttachmentRule.KeepRelative then
        if not ancien then
            rawset(self, "__relPos", (rawget(self, "__pos") or V(0, 0, 0)):Clone())
            rawset(self, "__relRot", (rawget(self, "__rot") or Rot(0, 0, 0)):Clone())
        end
    end
    rawset(self, "__parent", parent)
    rawset(self, "__os", sOs or "")
    rawset(self, "__vie", nVie)
    rawset(self, "__absolu", bAbsolu and true or nil)
    rawset(self, "__interpPos", nil)
    rawset(self, "__interpRot", nil)
    local e = rawget(parent, "__enfants")
    if not e then
        e = {}
        rawset(parent, "__enfants", e)
    end
    e[self] = true
    if regle == E.AttachmentRule.KeepWorld then
        self:SetLocation(wpos)
        self:SetRotation(wrot)
    end
    self:__Maj()
end

function Acteur:Detach()
    local p = Parent(self)
    if not p then
        rawset(self, "__parent", nil)
        return
    end
    local wpos, wrot, ws = self:GetLocation(), self:GetRotation(), self:GetScale()
    local e = rawget(p, "__enfants")
    if e then e[self] = nil end
    rawset(self, "__parent", nil)
    rawset(self, "__pos", wpos)
    rawset(self, "__rot", wrot)
    rawset(self, "__echelle", ws)
    rawset(self, "__tVel", Maintenant())
    self:__Maj()
end

function Acteur:GetAttachedTo() return Parent(self) end
function Acteur:GetAttachedEntities()
    local l = {}
    for c in pairs(rawget(self, "__enfants") or {}) do if c:IsValid() then l[#l + 1] = c end end
    return l
end

-- TranslateTo / RotateTo (Exp : lissage, 0 = linéaire)
function Acteur:TranslateTo(pos, nTemps, nExp)
    if not pos then return end
    nTemps = nTemps or 0
    if nTemps <= 0.0011 or Parent(self) then
        self:SetLocation(pos)
        return
    end
    rawset(self, "__interpPos", {de = self:GetLocation(), a = pos:Clone(), t0 = Maintenant(), d = nTemps, exp = nExp or 0})
    rawset(self, "__vel", V(0, 0, 0))
    self:__Maj()
end

function Acteur:RotateTo(rot, nTemps, nExp)
    if not rot then return end
    nTemps = nTemps or 0
    if nTemps <= 0.0011 or Parent(self) then
        self:SetRotation(rot)
        return
    end
    rawset(self, "__interpRot", {de = self:GetRotation(), a = rot:Clone(), t0 = Maintenant(), d = nTemps, exp = nExp or 0})
    self:__Maj()
end

-- Divers moteur ---------------------------------------------------------------------------

function Acteur:GetDimension() return 1 end
function Acteur:SetDimension() end
function Acteur:SetVisibility(b) rawset(self, "__visible", b ~= false) end
function Acteur:IsVisible() return rawget(self, "__visible") ~= false end
function Acteur:SetCollision(t) rawset(self, "__collision", t) self:__Maj() end
function Acteur:GetCollision() return rawget(self, "__collision") end
function Acteur:SetGravityEnabled(b) rawset(self, "__gravite", b and true or false) end
function Acteur:SetMaterial(sMat) rawset(self, "__materiau", sMat) end
function Acteur:SetMaterialScalarParameter() end
function Acteur:SetMaterialColorParameter() end
function Acteur:SetLifeSpan(n)
    if n and n > 0 then
        ARK_NTC.Wait(n, function() if self:IsValid() then self:Destroy() end end)
    end
end

-- autorité réseau (le client qui pilote l'acteur)
function Acteur:SetNetworkAuthority(p)
    rawset(self, "__autorite", p)
    self:__Maj()
end
function Acteur:GetNetworkAuthority() return rawget(self, "__autorite") end
function Acteur:SetNetworkAuthorityAutoDistributed(b) rawset(self, "__distribue", b and true or false) end
function Acteur:IsNetworkDistributed() return rawget(self, "__distribue") ~= false and false or false end
function Acteur:HasNetworkAuthority()
    if SERVER then return rawget(self, "__autorite") == nil end
    local a = rawget(self, "__autorite")
    return a ~= nil and a.__ply == LocalPlayer()
end

-- événements de blueprint / d'anim (émulés par sous-classe, sinon rien)
function Acteur:CallBlueprintEvent(sEv, ...)
    local f = self.__EvenementsBP and self.__EvenementsBP[sEv]
    if f then return f(self, ...) end
    ARK_NTC.LogUnique("bp" .. tostring(self:GetClassName()) .. sEv, "événement de blueprint sans émulation (sans effet) : " .. tostring(self:GetClassName()) .. ":" .. sEv)
end
function Acteur:BindBlueprintEventDispatcher(sEv)
    ARK_NTC.LogUnique("disp" .. sEv, "dispatcher de blueprint sans émulation (jamais appelé) : " .. sEv)
end

-- Valeurs ----------------------------------------------------------------------------------

function Acteur:SetValue(k, v, bSync)
    local t = rawget(self, "__valeurs")
    if not t then
        t = {}
        rawset(self, "__valeurs", t)
    end
    t[k] = v
    if bSync then
        local s = rawget(self, "__sync") or {}
        rawset(self, "__sync", s)
        s[k] = true
    end
    CL.Declencher(self, "ValueChange", k, v)
    if SERVER and bSync then R.Envoyer("__val", true, self, k, v) end
end

-- Minuteries (character.lua d'origine, repli Timer sans DelayedAction) ---------------------

function Acteur:CreateTimer(sID, nTime, nInterval, fCallback)
    self.tTimers = self.tTimers or {}
    self:DestroyTimer(sID)
    local T = ARK_NTC.Timer
    local ms = (nTime or 0) * 1000
    local id
    if not nInterval or nInterval == 1 then
        id = T.SetTimeout(function()
            fCallback()
            if not self:IsValid() then return end
            if self.tTimers then self.tTimers[sID] = nil end
        end, ms)
    elseif nInterval == 0 then
        id = T.SetInterval(function() fCallback() end, ms)
    else
        local n, max = 0, nInterval
        id = T.SetInterval(function()
            fCallback()
            n = n + 1
            if n >= max then
                if self:IsValid() and self.tTimers then self.tTimers[sID] = nil end
                return false
            end
        end, ms)
    end
    T.Bind(id, self)
    self.tTimers[sID] = id
end

function Acteur:DestroyTimer(sID)
    if not self.tTimers then return end
    local id = self.tTimers[sID]
    if not id then return end
    ARK_NTC.Timer.ClearInterval(id)
    self.tTimers[sID] = nil
end
Acteur.RemoveTimer = Acteur.DestroyTimer

function Acteur:GetTimeLeft(sID)
    if not self.tTimers then return 0 end
    local id = self.tTimers[sID]
    if not id then return 0 end
    return ARK_NTC.Timer.IsValid(id) and ARK_NTC.Timer.GetRemainingTime(id) or 0
end

function Acteur:IsValidTimer(sID)
    if not self.tTimers or not self.tTimers[sID] then return false end
    return ARK_NTC.Timer.IsValid(self.tTimers[sID])
end

function Acteur:DestroyAllTimers()
    if not self.tTimers then return end
    for _, id in pairs(self.tTimers) do ARK_NTC.Timer.ClearInterval(id) end
    self.tTimers = nil
end

-- Hooks (character.lua d'origine) ------------------------------------------------------------

function Acteur:AddHook(sEvent, sID, fCallback)
    local h = rawget(self, "__hooks") or {}
    rawset(self, "__hooks", h)
    h[sEvent] = h[sEvent] or {}
    h[sEvent][sID] = fCallback
end

function Acteur:RemoveHook(sEvent, sID)
    local h = rawget(self, "__hooks")
    if not h or not h[sEvent] then return end
    h[sEvent][sID] = nil
    if next(h[sEvent]) == nil then h[sEvent] = nil end
end

function Acteur:CallHook(sEvent, ...)
    local h = rawget(self, "__hooks")
    if not h or not h[sEvent] then return end
    local bBool = true
    local l = {}
    for sID, fn in pairs(h[sEvent]) do l[#l + 1] = fn end
    for _, fn in ipairs(l) do
        if fn(...) == false then bBool = false end
    end
    return bBool
end

function Acteur:OnUse(sID, fCallback)
    local sHookID = "GM::Use::Released::" .. tostring(sID)
    self:AddHook("UsePressed", sHookID, function(bPressed)
        if bPressed == false then return end
        if self:IsValid() then self:RemoveHook("UsePressed", sHookID) end
        if type(fCallback) == "function" then fCallback() end
    end)
end

-- Destruction -----------------------------------------------------------------------------

function Acteur:Destroy()
    if rawget(self, "__detruit") or rawget(self, "__enDestruction") then return end
    rawset(self, "__enDestruction", true)
    CL.Declencher(self, "Destroy")
    -- enfants : détruits avec lui si leur durée de vie détachée est >= 0 (0 = aussitôt)
    for enfant in pairs(rawget(self, "__enfants") or {}) do
        if enfant:IsValid() and rawget(enfant, "__parent") == self then
            local vie = rawget(enfant, "__vie")
            if vie ~= nil and vie >= 0 then
                if vie == 0 then
                    enfant:Destroy()
                else
                    enfant:Detach()
                    ARK_NTC.Wait(vie, function() if enfant:IsValid() then enfant:Destroy() end end)
                end
            else
                enfant:Detach()
            end
        end
    end
    self:DestroyAllTimers()
    for id in pairs(rawget(self, "__timersLies") or {}) do ARK_NTC.Timer.ClearInterval(id) end
    local p = Parent(self)
    if p then
        local e = rawget(p, "__enfants")
        if e then e[self] = nil end
    end
    rawset(self, "__detruit", true)
    CL.Instances[self:GetID()] = nil
    if SERVER and rawget(self, "__replique") then R.Envoyer("__ent-", true, self:GetID()) end
    if self.__ApresDestruction then self:__ApresDestruction() end
end

-- Réplication (serveur -> clients) --------------------------------------------------------------

-- état transmis d'un acteur : repère, attache, interpolations, vitesse
function Acteur:__Etat()
    local t = {}
    local p = Parent(self)
    if p then
        t.a = p:GetID()
        t.rp = rawget(self, "__relPos")
        t.rr = rawget(self, "__relRot")
        t.o = rawget(self, "__os")
        t.ab = rawget(self, "__absolu")
    else
        t.p = rawget(self, "__pos")
        t.r = rawget(self, "__rot")
        t.v = rawget(self, "__vel")
        t.ip = rawget(self, "__interpPos")
        t.ir = rawget(self, "__interpRot")
    end
    t.s = rawget(self, "__echelle")
    local aut = rawget(self, "__autorite")
    if aut and aut.__ply and IsValid(aut.__ply) then t.au = aut.__ply:EntIndex() end
    t.c = rawget(self, "__collision")
    return t
end

-- appelé à chaque changement de repère : réplique (serveur) si l'acteur l'est
function Acteur:__Maj(sauf)
    if not SERVER or not rawget(self, "__replique") or rawget(self, "__detruit") then return end
    if rawget(self, "__enDestruction") then return end
    local liste = true
    if sauf then
        liste = {}
        for _, p in ipairs(player.GetHumans and player.GetHumans() or player.GetAll()) do
            if p ~= sauf then liste[#liste + 1] = p end
        end
    end
    R.Envoyer("__ent~", liste, self:GetID(), self:__Etat())
end

-- première réplication : classe, modèle, propriétaire, valeurs synchronisées
function Acteur:__Repliquer(sModele)
    if not SERVER then return end
    rawset(self, "__replique", true)
    local vals = {}
    for k in pairs(rawget(self, "__sync") or {}) do vals[k] = self:GetValue(k) end
    local pOwner = self.GM_pOwner
    R.Envoyer("__ent+", true, self:GetID(), self:GetClassName(), sModele or rawget(self, "__modele"), self:__Etat(), vals,
        (type(pOwner) == "table" and pOwner.__estActeur) and pOwner or nil)
end

-- un nouveau joueur reçoit les acteurs existants
if SERVER then
    function ARK_NTC.EnvoyerActeurs(ply)
        for id, obj in pairs(CL.Instances) do
            if type(obj) == "table" and rawget(obj, "__replique") and obj:IsValid() then
                local vals = {}
                for k in pairs(rawget(obj, "__sync") or {}) do vals[k] = obj:GetValue(k) end
                R.Envoyer("__ent+", {ply}, id, obj:GetClassName(), rawget(obj, "__modele"), obj:__Etat(), vals, nil)
            end
        end
    end
end

-- Effets (entity_fx.lua d'origine) ------------------------------------------------------------

local function Asset(genre, nom)
    if ARK_NTC.NoterAsset then ARK_NTC.NoterAsset(genre, nom) end
end

function Acteur:GetPlayersInTrigger()
    return ARK_NTC.JoueursAOI and ARK_NTC.JoueursAOI(self) or {}
end

local function FiltrerJoueurs(t)
    if type(t) ~= "table" then return {} end
    local l = {}
    for _, p in ipairs(t) do if p and p.IsValid and p:IsValid() then l[#l + 1] = p end end
    return l
end

function Acteur:Sound(sSound, tData)
    tData = tData or {}
    if SERVER then
        Asset("son", sSound)
        -- (famille D2, passe « rendu fidèle » 30/09) son ATTACHÉ joué sur un acteur depuis son PROPRE abonnement « Destroy »
        -- (Doton.lua:544, eHitBox:Sound dans eHitBox:Subscribe("Destroy")) : MESURÉ muet dans le vrai client nanos
        -- (verite/Doton_05/son_index.json : Explosion_With_Fire_2/4 à -206 / -240 dB, la particule bNoAttach du même rappel est
        -- bien visible) ; mécanisme DÉDUIT : le son client s'attache à l'acteur, détruit aussitôt avec lui. Un son joué sur un
        -- AUTRE acteur dans un rappel Destroy (Katon.lua:1018) ou par une AOIHitBox (Suiton OnDestroy) reste entendu (mesuré).
        if rawget(self, "__enDestruction") and not tData.bNoAttach then return {} end
        if tData.sID then self:StopSound(tData.sID, tData.nFadeOutOther) end
        local pOwner = self.GM_pOwner or self
        local tPlayers = (pOwner.GM_tTrainingZonePlayers)
            or (pOwner.GetPlayersInTrigger and pOwner:GetPlayersInTrigger("Optimisation")) or {}
        if tData.sID then
            self.tSounds = self.tSounds or {}
            self.tSounds[tData.sID] = tPlayers
            local sSoundID = tData.sID
            local nLifeTime = tData.nTime
            if not tData.bLoop then nLifeTime = nLifeTime or 4 end
            if nLifeTime and nLifeTime > 0 then
                ARK_NTC.Wait(nLifeTime + (tData.nFadeOut or 1), function()
                    if self.tSounds and self.tSounds[sSoundID] == tPlayers then self.tSounds[sSoundID] = nil end
                end)
            end
        end
        R.Envoyer("Entity_FX::Sound", R.Joueurs(tPlayers), self, sSound, tData)
        return tPlayers
    end
    return ARK_NTC.CL_Son and ARK_NTC.CL_Son(self, sSound, tData)
end

function Acteur:StopSound(sID, nTime)
    if SERVER then
        if not self.tSounds or not self.tSounds[sID] then return end
        local tPlayers = FiltrerJoueurs(self.tSounds[sID])
        if #tPlayers == 0 then self.tSounds[sID] = nil return end
        R.Envoyer("Entity_FX::StopSound", R.Joueurs(tPlayers), self, sID, nTime)
    else
        if not self.tSounds then return end
        local s = self.tSounds[sID]
        if s and s.IsValid and s:IsValid() then
            if nTime and nTime > 0 then s:FadeOut(nTime, nil, true) else s:Destroy() end
        end
    end
    if self.tSounds then self.tSounds[sID] = nil end
end

function Acteur:Particle(sParticle, tData)
    tData = tData or {}
    if SERVER then
        Asset("vfx", sParticle)
        local GM = ARK_NTC.Env.GM
        local pOwner = self.GM_pOwner or self
        local tPlayers = pOwner.GetPlayersInTrigger and pOwner:GetPlayersInTrigger("Optimisation") or {}
        local sFullID = (tData.sID or "NO_ID") .. "_" .. self:GetID()
        if tData.sID then GM.tParticlesIDs[sFullID] = tPlayers end
        if tData.bNoInclude then
            local pP = pOwner.GetPlayer and pOwner:GetPlayer()
            for i, p in ipairs(tPlayers) do
                if p == pP then
                    table.remove(tPlayers, i)
                    break
                end
            end
        end
        if tPlayers and #tPlayers > 0 then
            R.Envoyer("Entity_FX::Particle", R.Joueurs(tPlayers), self, sParticle, tData)
        end
        return tPlayers, sFullID
    end
    return ARK_NTC.CL_Particule and ARK_NTC.CL_Particule(self, sParticle, tData)
end

function Acteur:StopParticle(sID, tData)
    tData = tData or {}
    local sFullID = sID .. "_" .. self:GetID()
    local GM = ARK_NTC.Env.GM
    if SERVER then
        local tPlayers = FiltrerJoueurs(GM.tParticlesIDs[sFullID])
        if #tPlayers == 0 then GM.tParticlesIDs[sFullID] = nil return end
        R.Envoyer("Entity_FX::StopParticle", R.Joueurs(tPlayers), self, sID, tData)
    else
        local p = GM.tParticlesIDs[sFullID]
        if p and p.IsValid and p:IsValid() then
            if tData.bDestroy or tData.bInstantDestroy then p:Destroy() else p:DeactivateDelayed() end
            if tData.bDetach and p:IsValid() then p:Detach() end
        end
    end
    GM.tParticlesIDs[sFullID] = nil
end

function Acteur:GetParticle(sID)
    return ARK_NTC.Env.GM.tParticlesIDs[sID .. "_" .. self:GetID()]
end

-- Decal (sh_features.lua d'origine)
function Acteur:Decal(sDecal, tData)
    tData = tData or {}
    local sFullID = tData.sID and (tData.sID .. "_" .. self:GetID()) or nil
    if SERVER then
        Asset("decal", sDecal)
        local pOwner = self.GM_pOwner or self
        local tPlayers = pOwner.GetPlayersInTrigger and pOwner:GetPlayersInTrigger("Optimisation") or {}
        R.Envoyer("CharacterSimple::Decal", R.Joueurs(tPlayers), self, sDecal, tData)
        if sFullID then ARK_NTC.Env.GM.tDecalsIDs[sFullID] = tPlayers end
        return
    end
    return ARK_NTC.CL_Decal and ARK_NTC.CL_Decal(self, sDecal, tData)
end

function Acteur:NetworkInPVS(sNetwork, ...)
    local pOwner = self.GM_pOwner or self
    local tPlayers = pOwner:GetPlayersInTrigger("Optimisation")
    R.Envoyer(sNetwork, R.Joueurs(tPlayers), self, ...)
    return tPlayers
end

