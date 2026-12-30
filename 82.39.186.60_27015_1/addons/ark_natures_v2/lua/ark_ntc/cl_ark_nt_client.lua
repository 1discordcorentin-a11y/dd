-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/cl_ark_nt_client.lua
-- ───────────────────────────────────────────────────────────────
-- Côté client : ce que le client d'origine faisait pour les jutsus
--  * Client.Subscribe("Tick"), Input.Subscribe("MouseScroll"), LP / LC ;
--  * miroirs des acteurs du serveur (hitbox, blueprints, projectiles) ; une
--    hitbox dont ce joueur a l'autorité (Katon_09, Raiton_10…) est pilotée
--    ici et sa position remonte au serveur ;
--  * particules (entity_fx d'origine) -> systèmes PCF (sh_ark_nt_assets.lua :
--    VFX[nom] = {pcf, systeme}), point de contrôle 0 recollé à chaque image ;
--    champs optionnels : reglages (CP2), echelle (CP3), variantes cuites,
--    angles (CP7), axe (CP8), sol (CP9), vue (CP10) ; bTraceScale d'origine
--    émulé (échelle + CP1 = bout du faisceau), bScaled, tParameters animés
--    ({nFrom, nTo, nTime, nExp, nDelay}) ; un VFX absent ne fait rien (une
--    ligne de journal par nom) ; convention complète : CONVENTIONS.md des natures,
--    « Runtime : points de contrôle » ;
--  * StaticMesh dont le nom a une entrée VFX -> système PCF porté par l'acteur ;
--  * décals livrés en PCF (VFX[nom du décal]) : CP0 / CP2 / CP3, détruits à nTime ;
--  * sons -> sound/ark_nt/<nom>.wav (SONS[nom]) ;
--  * visuels des AOIHitBox (Prop local, particule et son attachés) ;
--  * instances de Skill répliquées : Execute côté client (caméra, traces),
--    résultat renvoyé au serveur (CallRemote « Execute »).
-- ───────────────────────────────────────────────────────────────

local C = ARK_NTC.Config
local UE = ARK_NTC.UE
local CL = ARK_NTC.ClassLib
local R = ARK_NTC.Reseau
local K = ARK_NTC.Classes
local V, Rot = UE.Vector, UE.Rotator
local AR = ARK_NTC.Enums.AttachmentRule
local Protege = ARK_NTC.Protege

local function Valide(e) return e and e.IsValid and e:IsValid() end

-- identifiants des acteurs locaux (négatifs : jamais ceux du serveur)
local idLocal = 0
function ARK_NTC.IdLocal()
    idLocal = idLocal - 1
    return idLocal
end

-- API Client / Input du moteur ------------------------------------------------------------

local ticks = {}
ARK_NTC.ClientAPI = {
    GetTime = function() return CurTime() * 1000 end,
    Subscribe = function(ev, fn)
        if ev == "Tick" then ticks[#ticks + 1] = fn end
        return fn
    end,
    Unsubscribe = function(ev, fn)
        if ev ~= "Tick" or not fn then return end
        for i = #ticks, 1, -1 do if ticks[i] == fn then table.remove(ticks, i) end end
    end,
    GetEntityByID = function(id) return R.ResoudreActeur(id) end,
    GetLocalPlayer = function() return ARK_NTC.LP() end,
}

hook.Add("Think", "ArkNT_Tick", function()
    local dt = FrameTime()
    local l = {}
    for i, fn in ipairs(ticks) do l[i] = fn end
    for _, fn in ipairs(l) do Protege(fn, dt) end
end)

local molette = {}
ARK_NTC.InputAPI = {
    Subscribe = function(ev, fn)
        if ev == "MouseScroll" then molette[#molette + 1] = fn end
        return fn
    end,
    Unsubscribe = function(ev, fn)
        if ev ~= "MouseScroll" then return end
        for i = #molette, 1, -1 do if fn == nil or molette[i] == fn then table.remove(molette, i) end end
    end,
    Register = function() end, Unregister = function() end, Bind = function() end,
    IsMouseEnabled = function() return vgui.CursorVisible() end,
}
function ARK_NTC.MoletteCapturee() return #molette > 0 end

-- molette : haut = +1 (invprev), bas = -1 (invnext), comme MouseScroll d'origine
hook.Add("PlayerBindPress", "ArkNT_Molette", function(ply, bind, presse)
    if not presse or #molette == 0 then return end
    local d = (bind == "invprev" and 1) or (bind == "invnext" and -1) or nil
    if not d then return end
    local l = {}
    for i, fn in ipairs(molette) do l[i] = fn end
    for _, fn in ipairs(l) do Protege(fn, 0, 0, d) end
    return true
end)

-- vue locale (caméra d'origine = vue du joueur)
function ARK_NTC.VueLocale()
    local p = LocalPlayer()
    return {origine = p:EyePos(), angles = p:EyeAngles()}
end

-- lacet du perso local (RotateTo du client quand le jutsu fige la rotation)
local lacetEnvoi, lacetEnvoye = 0, nil
function ARK_NTC.FixerLacetLocal(yaw)
    ARK_NTC.LacetLocal = yaw
end

-- Miroirs des acteurs du serveur ---------------------------------------------------------------

local function AppliquerEtat(m, t)
    if not t then return end
    if t.a then
        local p = R.ResoudreActeur(t.a)
        local ancien = rawget(m, "__parent")
        if ancien and ancien ~= p and rawget(ancien, "__enfants") then ancien.__enfants[m] = nil end
        if p then
            rawset(m, "__parent", p)
            rawset(m, "__relPos", t.rp or V(0, 0, 0))
            rawset(m, "__relRot", t.rr or Rot(0, 0, 0))
            rawset(m, "__os", t.o or "")
            rawset(m, "__absolu", t.ab)
            local e = rawget(p, "__enfants") or {}
            rawset(p, "__enfants", e)
            e[m] = true
        end
    else
        local ancien = rawget(m, "__parent")
        if ancien and rawget(ancien, "__enfants") then ancien.__enfants[m] = nil end
        rawset(m, "__parent", nil)
        if t.p then rawset(m, "__pos", t.p) end
        if t.r then rawset(m, "__rot", t.r) end
        rawset(m, "__vel", t.v or V(0, 0, 0))
        rawset(m, "__tVel", CurTime())
        rawset(m, "__interpPos", t.ip)
        rawset(m, "__interpRot", t.ir)
        rawset(m, "__extrapoler", t.v ~= nil and not t.v:IsNearlyZero())
    end
    if t.s then rawset(m, "__echelle", t.s) end
    rawset(m, "__autorite", t.au and ARK_NTC.Joueur(Entity(t.au)) or nil)
    if t.c then rawset(m, "__collision", t.c) end
end

-- crochets visuels (blueprints, maillages) : ARK_NTC.CrochetsVisuels[nom](acteur)
ARK_NTC.CrochetsVisuels = ARK_NTC.CrochetsVisuels or {}

local modeles = {}             -- acteur -> ClientsideModel (maillage résolu)

local function Visuel(m, sModele)
    local nom = ARK_NTC.NomAsset and ARK_NTC.NomAsset(sModele) or sModele
    local f = ARK_NTC.CrochetsVisuels[nom]
    if f then return Protege(f, m) end
    -- maillage livré comme système PCF (VFX[nom du maillage]) : porté par l'acteur
    if ARK_NTC.PorterSysteme and ARK_NTC.PorterSysteme(m, sModele) then return end
    local mdl = ARK_NTC.Resoudre("maillage", sModele)
    if not mdl then return end
    local cs = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if IsValid(cs) then modeles[m] = cs end
end

R.InternesCL["__ent+"] = function(id, sClasse, sModele, etat, vals, eProprio)
    if type(id) ~= "number" then return end
    local m = CL.Instances[id]
    if not m or not m:IsValid() then
        local cls = CL.Registre[sClasse] or K.Prop
        m = CL.Instancier(cls, id)
        ARK_NTC.InitActeur(m)
        rawset(m, "__miroir", true)
        rawset(m, "__modele", sModele)
        if m:IsA(K.CharacterSimple) then rawset(m, "__proj", {vol = false}) end
    end
    AppliquerEtat(m, etat)
    local t = rawget(m, "__valeurs")
    for k, v in pairs(vals or {}) do t[k] = v end
    if eProprio then m.GM_pOwner = eProprio end
    if sModele then Visuel(m, sModele) end
    CL.Declencher(m, "Spawn")
end

-- StaticMesh créé par le code CLIENT d'origine (Doton_05 : rocher « Rang_B_B_lower » attaché à la hitbox, qui
-- tourne à 600 °/s) : acteur local, visuel comme un miroir (système PCF livré, sinon MDL résolu, sinon rien)
rawset(K.StaticMesh, "__fabrique", function(cls, tPos, tRot, sAsset, eCollision)
    local m = ARK_NTC.NouvelActeur(cls, tPos and tPos:Clone() or V(0, 0, 0), tRot and tRot:Clone() or Rot(0, 0, 0), ARK_NTC.IdLocal())
    rawset(m, "__modele", sAsset)
    if ARK_NTC.NoterAsset then ARK_NTC.NoterAsset("maillage", sAsset) end
    if sAsset then Visuel(m, sAsset) end
    CL.Declencher(m, "Spawn")
    return m
end)

R.InternesCL["__ent~"] = function(id, etat)
    local m = CL.Instances[id]
    if m and m:IsValid() then AppliquerEtat(m, etat) end
end

R.InternesCL["__ent-"] = function(id)
    local m = CL.Instances[id]
    if m and m:IsValid() then m:Destroy() end
end

R.InternesCL["__val"] = function(e, k, v)
    if e and e.IsValid and e:IsValid() and type(k) == "string" then e:SetValue(k, v) end
end

ARK_NTC.Acteur.ClassSubscribe("Destroy", function(m)
    local cs = modeles[m]
    if IsValid(cs) then cs:Remove() end
    modeles[m] = nil
end)

-- hitbox pilotées par ce joueur : la position remonte au serveur (30 Hz au plus)
local aEnvoyer = {}
local autoEnvoi = 0            -- prochain envoi des positions pilotées (20 Hz au plus)
local function Autorite(self)
    if self:HasNetworkAuthority() and rawget(self, "__miroir") then aEnvoyer[self] = true end
end
for _, cls in ipairs({K.HitBox, K.SphereBox}) do
    for _, nom in ipairs({"SetLocation", "SetRotation", "TranslateTo", "RotateTo"}) do
        local base = ARK_NTC.Acteur[nom]
        cls[nom] = function(self, ...)
            base(self, ...)
            Autorite(self)
        end
    end
end

-- persos de jutsu : l'ABP d'origine reçoit du client SetOwner / SetTarget
-- (Suiton_10::Wave, valeurs Owner / Target) : remontés au serveur par le lanceur
local ancienABP = K.CharacterSimple.CallAnimationBlueprintEvent
function K.CharacterSimple:CallAnimationBlueprintEvent(sEv, ...)
    if rawget(self, "__miroir") and (sEv == "SetOwner" or sEv == "SetTarget") then
        -- (S2, 02/10, MESURÉ en jeu banc : « GM_pOwner=false » au SetOwner de Suiton_10) : Suiton.lua pose
        -- eProjectile.GM_pOwner APRÈS la création du CharacterSimple -> le miroir client n'en a pas, SetOwner ne remontait jamais
        -- et le lanceur n'était pas porté par la vague (nanos : +43 m). Repli : le propriétaire passé à SetOwner (mémorisé pour
        -- le SetOwner(nil) de fin) ; le serveur vérifie toujours son propre GM_pOwner (sv_ark_nt_lancer « __abp »).
        local x = (...)
        if sEv == "SetOwner" and x ~= nil and rawget(self, "__proprioABP") == nil then rawset(self, "__proprioABP", x) end
        local p = self.GM_pOwner or rawget(self, "__proprioABP")
        if p and rawget(p, "__ent") == LocalPlayer() then R.EnvoyerServeur("__abp", self, sEv, x) end
        return
    end
    return ancienABP(self, sEv, ...)
end

-- Particules (PCF) ------------------------------------------------------------------------------

local Particule = K.Particle
local actives = {}             -- particule -> true
-- particle.lua d'origine, DeactivateDelayed : Deactivate() puis Destroy() 4000 ms plus tard (le Niagara
-- détruit efface ses particules) ; un système encore visible 4 s après l'arrêt d'émission est donc coupé
-- dans nanos aussi : ne pas allonger (cratère de Futon_11, décal de Katon_05 : mêmes coupes que nanos)
local TRAINE = 4

-- Points de contrôle posés par le runtime (CONVENTIONS.md, « Runtime : points de contrôle ») :
--   0 = repère de l'appel (toujours) ; 1 = fin de faisceau (bTraceScale) / repère de projection (décal) ;
--   2 = réglages ; 3 = échelle ; 7 = angles ; 8 = axe choisi ; 9 = sol sous CP0 ; 10 = vue du joueur.
--   4, 5, 6 : réservés aux PCF (posés DANS les systèmes par les familles), jamais écrits ici.
local CP = {TRACE = 1, REGLAGES = 2, ECHELLE = 3, ANGLES = 7, AXE = 8, SOL = 9, VUE = 10}
ARK_NTC.CP = CP
-- axe local d'Unreal -> {indice du vecteur de base Source (1 = avant = X, 2 = droite = Y, 3 = haut = Z), signe}
local AXES = {X = {1, 1}, ["-X"] = {1, -1}, Y = {2, 1}, ["-Y"] = {2, -1}, Z = {3, 1}, ["-Z"] = {3, -1}}

-- Champs optionnels de VFX[nom] (table générée) :
--   reglages  = {Size = d, Duration = d, Z = {"<Param>", d}} : CP2 = (Size, Duration, Z),
--               valeurs reçues (tParameters / SetParameterFloat, noms sans casse), sinon défauts ;
--   echelle   = true : CP3 = échelle posée par SetScale (tScale, multiplicateurs d'Unreal) ;
--   variantes = {{Size = 2.2, systeme = "..."}, ...} : systèmes cuits du même PCF ; à la
--               création, le plus proche des paramètres connus (le système de base vaut les défauts) ;
--   angles    = true : CP7 = (tangage, lacet, roulis) en degrés Source du repère de CP0, chaque image ;
--   axe       = "X" | "-X" | "Y" | "-Y" | "Z" | "-Z" : CP8 = CP0 dont l'AVANT est cet axe local d'Unreal
--               (pour « Remap Control Point Direction to Vector » -> normale -> « orient model z to normal ») ;
--   sol       = true | distance cm : CP9 = point du sol sous CP0 (trace verticale, 5000 cm par défaut), haut = normale ;
--   vue       = true : CP10 = œil du joueur local (position + orientation de la vue rendue), chaque image ;
--   arret     = "effacer" : à l'arrêt (Deactivate), le système est effacé (StopEmissionAndDestroyImmediately) ;
--   sous_sol  = "<système>" : système du même PCF créé à la place quand CP0 est sous la surface du sol (D2, 03/10).

local function Minuscule(s) return type(s) == "string" and s:lower() or s end

local function Nombre(v)
    if type(v) == "number" then return v end
    if type(v) == "boolean" then return v and 1 or 0 end
end

-- valeur d'un paramètre : reçue, sinon défaut des réglages
local function Parametre(p, sNom, nDefaut)
    local v = Nombre(rawget(p, "__pmin")[Minuscule(sNom)])
    if v == nil then v = Nombre(nDefaut) end
    return v
end

local function PoserCP2(p)
    local r, fx = rawget(p, "__reglages"), rawget(p, "__fx")
    if not r or not IsValid(fx) then return end
    local z = type(r.Z) == "table" and r.Z or nil
    fx:SetControlPoint(2, Vector(Parametre(p, "Size", r.Size) or 0, Parametre(p, "Duration", r.Duration) or 0,
        z and Parametre(p, z[1], z[2]) or 0))
end

-- CP3 : true = échelle de la particule (SetScale), vecteur = valeur imposée (décal)
local function PoserCP3(p)
    local c, fx = rawget(p, "__cp3"), rawget(p, "__fx")
    if not c or not IsValid(fx) then return end
    local s = type(c) == "table" and c or rawget(p, "__echelle") or V(1, 1, 1)
    fx:SetControlPoint(3, Vector(s.X, s.Y, s.Z))
end

-- variante cuite la plus proche des paramètres connus (écart absolu, rapporté à l'étendue
-- des valeurs de chaque paramètre) ; à égalité, le système de base puis l'ordre déclaré
local function Systeme(p, vfx)
    local l = vfx.variantes
    if type(l) ~= "table" or #l == 0 then return vfx.systeme end
    local r = rawget(p, "__reglages") or {}
    local defauts = {size = r.Size, duration = r.Duration}
    if type(r.Z) == "table" and r.Z[1] ~= nil then defauts[Minuscule(r.Z[1])] = r.Z[2] end
    local cands = {{systeme = vfx.systeme, v = {}}}
    local cles = {}
    for _, x in ipairs(l) do
        if type(x) == "table" and type(x.systeme) == "string" then
            local c = {systeme = x.systeme, v = {}}
            for k, n in pairs(x) do
                if k ~= "systeme" and Nombre(n) ~= nil then
                    c.v[Minuscule(k)] = Nombre(n)
                    cles[Minuscule(k)] = true
                end
            end
            cands[#cands + 1] = c
        end
    end
    local ecarts = {}
    for k in pairs(cles) do
        local connu = Parametre(p, k, defauts[k])
        if connu ~= nil then
            local mn, mx = connu, connu
            for _, c in ipairs(cands) do
                local n = c.v[k]
                if n == nil then n = Nombre(defauts[k]) end
                c.v[k] = n
                if n ~= nil then mn, mx = math.min(mn, n), math.max(mx, n) end
            end
            ecarts[k] = {connu = connu, etendue = (mx - mn > 0) and (mx - mn) or 1}
        end
    end
    local choix, meilleur = vfx.systeme, math.huge
    for _, c in ipairs(cands) do
        local d = 0
        for k, e in pairs(ecarts) do
            local n = c.v[k]
            d = d + (n == nil and 1 or math.abs(n - e.connu) / e.etendue)
        end
        if d < meilleur - 1e-9 then choix, meilleur = c.systeme, d end
    end
    return choix
end

-- tParametres (7e argument, runtime seulement) : paramètres connus avant l'activation
-- (tParameters de CL_Particule), pour que CP2 et la variante soient justes dès la création
rawset(Particule, "__fabrique", function(cls, tPos, tRot, sAsset, bAutoDestroy, bAutoActivate, tParametres)
    local p = ARK_NTC.NouvelActeur(cls, tPos and tPos:Clone() or V(0, 0, 0), tRot and tRot:Clone() or Rot(0, 0, 0), ARK_NTC.IdLocal())
    local vfx = ARK_NTC.Resoudre("vfx", sAsset)
    rawset(p, "__asset", sAsset)
    rawset(p, "__vfx", vfx)
    rawset(p, "__params", {})
    rawset(p, "__pmin", {})
    if vfx then
        if type(vfx.reglages) == "table" then rawset(p, "__reglages", vfx.reglages) end
        if vfx.echelle then rawset(p, "__cp3", true) end
        -- CP7 / CP8 / CP9 / CP10 demandés par la livraison
        local o = {}
        if vfx.angles then o.angles = true end
        if AXES[vfx.axe] then o.axe = vfx.axe end
        if vfx.sol then o.sol = {dist = (type(vfx.sol) == "number" and vfx.sol > 0) and vfx.sol or 5000} end
        if vfx.vue then o.vue = true end
        if next(o) then rawset(p, "__cpOpt", o) end
    end
    for k, v in pairs(tParametres or {}) do p:SetParameterFloat(k, v) end
    actives[p] = true
    if bAutoActivate ~= false then p:Activate(true) end
    CL.Declencher(p, "Spawn")
    return p
end)

local function Pose(p)
    local pos, rot = p:GetLocation(), p:GetRotation()
    return UE.VersSource(pos), UE.AngleVersSource(rot)
end

local detruitsImage = {}       -- (D1, tour de reprise 2) systèmes détruits : {fx, image} (voir __ApresDestruction)
local function ImageCourante() return FrameNumber and FrameNumber() or CurTime() end
local imageCreation = nil      -- (F1 q4b) image de la dernière création de système (voir __ApresDestruction)

function Particule:Activate(b)
    if b == false then return self:Deactivate() end
    if rawget(self, "__actif") then return end
    rawset(self, "__actif", true)
    rawset(self, "__arrete", nil)
    rawset(self, "__efface", nil)
    local vfx = rawget(self, "__vfx")
    if not vfx then return end
    local pos, ang = Pose(self)
    local sys = Systeme(self, vfx)
    local ok, fx = pcall(CreateParticleSystemNoEntity, sys, pos, ang)
    if ok and IsValid(fx) then
        rawset(self, "__fx", fx)
        PoserCP2(self)
        PoserCP3(self)
        -- (D1, tour de reprise 2) relève : les systèmes détruits dans CETTE image restent dessinés pour ce rendu (voir
        -- __ApresDestruction : le nouveau système n'y dessine encore rien)
        local img = ImageCourante()
        imageCreation = img
        for _, d in ipairs(detruitsImage) do
            if d[2] == img and IsValid(d[1]) then d[1]:SetShouldDraw(true) d[3] = true end
        end
    else
        ARK_NTC.LogUnique("pcfref" .. sys, "système PCF refusé par le moteur : " .. tostring(sys))
    end
end

-- Deactivate d'origine (particle.lua, entity_fx.lua : StopParticle sans bDestroy / bInstantDestroy, fin de nTime,
-- destruction du porteur) = arrêt d'émission ; les particules vont au bout de leur vie, SAUF pour les systèmes
-- Niagara qui les tuent à l'arrêt (vérité nanos : Katon_10 smoke_start / smoke_base, Katon_09 Effect_Final) :
-- champ de livraison `arret = "effacer"` -> effacement immédiat (le Destroy d'origine suit toujours à TRAINE).
function Particule:Deactivate()
    rawset(self, "__actif", false)
    local fx = rawget(self, "__fx")
    local vfx = rawget(self, "__vfx")
    if IsValid(fx) then
        if vfx and vfx.arret == "effacer" then
            fx:StopEmissionAndDestroyImmediately()
            rawset(self, "__fx", nil)
            rawset(self, "__efface", true)
        else
            fx:StopEmission(false, false)
        end
    end
    rawset(self, "__arrete", CurTime())
end

-- fin d'émission : les particules vont au bout de leur vie, puis l'effet disparaît
function Particule:DeactivateDelayed()
    self:Deactivate()
    rawset(self, "__finRetardee", true)
end

-- (D1, tour de reprise 2, 03/10) MESURÉ en jeu (partie à pas fixe banc, Doton_04 côté / dos / dessus) : un
-- système PCF créé dans une image ne dessine RIEN à son premier rendu ; l'appel d'origine « StopParticle(bDestroy) puis
-- Particle(...) » dans la même image (Doton.lua:440-441, prison -> blocs) laissait UNE image VIDE (tout l'effet disparaît, 3 vues
-- sur 3). Le système détruit est masqué tout de suite ; si un système est CRÉÉ dans la même image, il redevient visible pour ce
-- seul rendu ; l'effacement réel a lieu au Think de l'image suivante.
function Particule:__ApresDestruction()
    local fx = rawget(self, "__fx")
    if IsValid(fx) then
        if fx.SetShouldDraw then
            -- (F1 q4b, 13/10) ordre INVERSE dans la même image : « Particle(impact) puis Destroy() » (Futon.lua:325-327, Futon_04) ->
            -- le système neuf ne dessine rien à ce rendu, le détruit restait masqué = image VIDE (relecture q3, MESURÉ) : gardé
            -- dessiné pour ce rendu aussi quand une création a DÉJÀ eu lieu dans cette image
            local img = ImageCourante()
            local garde = imageCreation == img
            fx:SetShouldDraw(garde)
            detruitsImage[#detruitsImage + 1] = { fx, img, garde or nil }
        else
            fx:StopEmissionAndDestroyImmediately()
        end
    end
    actives[self] = nil
end
hook.Add("Think", "ArkNT_DestructionsReportees", function()
    local img = ImageCourante()
    for i = #detruitsImage, 1, -1 do
        local d = detruitsImage[i]
        if d[2] ~= img then
            if IsValid(d[1]) then d[1]:StopEmissionAndDestroyImmediately() end
            table.remove(detruitsImage, i)
        end
    end
end)

-- paramètre reçu : CP2 re-posé aussitôt s'il en dépend (système créé ; sinon à l'Activate)
function Particule:SetParameterFloat(k, v)
    rawget(self, "__params")[k] = v
    local cle = Minuscule(k)
    rawget(self, "__pmin")[cle] = v
    local r = rawget(self, "__reglages")
    if r and (cle == "size" or cle == "duration" or (type(r.Z) == "table" and cle == Minuscule(r.Z[1]))) then PoserCP2(self) end
end
Particule.SetParameterInt = Particule.SetParameterFloat
Particule.SetParameterBool = Particule.SetParameterFloat
Particule.SetParameterVector = Particule.SetParameterFloat
Particule.SetParameterColor = Particule.SetParameterFloat
Particule.SetParameterMaterial = Particule.SetParameterFloat
Particule.SetParameterTexture = Particule.SetParameterFloat

local echelleActeur = Particule.SetScale
function Particule:SetScale(s)
    echelleActeur(self, s)
    PoserCP3(self)
end

-- vue rendue du joueur local (RenderScene : cinématique SetCalcView comprise), sinon l'œil
local vueRendue = {}
hook.Add("RenderScene", "ArkNT_Vue", function(origine, angles)
    vueRendue.origine, vueRendue.angles, vueRendue.t = origine, angles, CurTime()
end)
function ARK_NTC.VueRendue()
    if vueRendue.origine and vueRendue.t and CurTime() - vueRendue.t < 0.5 then return vueRendue.origine, vueRendue.angles end
    local ply = LocalPlayer()
    if IsValid(ply) then return ply:EyePos(), ply:EyeAngles() end
    return Vector(0, 0, 0), Angle(0, 0, 0)
end

-- repère d'avant d (vecteur unitaire Source) : haut = h0 rendu perpendiculaire (convention Source :
-- droite = avant x haut)
local function Repere(d, h0)
    local r = d:Cross(h0)
    if r:LengthSqr() < 1e-8 then r = d:Cross(Vector(1, 0, 0)) end
    if r:LengthSqr() < 1e-8 then r = d:Cross(Vector(0, 1, 0)) end
    r:Normalize()
    return d, r, r:Cross(d)
end

local CC, TM = ARK_NTC.Enums.CollisionChannel, ARK_NTC.Enums.TraceMode

-- CP9 : sol sous CP0 (trace verticale vers le bas ; retracé si CP0 bouge de plus de 4 u, 10 fois / s au plus)
local function PoserSol(p, fx, pos, ang, o)
    local s = o.sol
    local t = CurTime()
    if s.pos and s.de and s.de:DistToSqr(pos) < 16 then
        -- inchangé
    elseif not s.t or t - s.t >= 0.1 or not s.pos then
        s.t, s.de = t, Vector(pos.x, pos.y, pos.z)
        local de = UE.DepuisSource(pos)
        local r = ARK_NTC.TraceUE.LineSingle(de, de - V(0, 0, s.dist), CC.WorldStatic + CC.WorldDynamic, TM.TraceOnlyVisibility, {})
        if r and r.Success and r.Location then
            s.pos = UE.VersSource(r.Location)
            s.haut = r.Normal and UE.DirVersSource(r.Normal) or Vector(0, 0, 1)
        else
            s.pos = pos - Vector(0, 0, UE.U(s.dist))
            s.haut = Vector(0, 0, 1)
        end
        if s.haut:LengthSqr() < 1e-6 then s.haut = Vector(0, 0, 1) end
        s.haut:Normalize()
    end
    -- haut = normale du sol ; avant = avant de CP0 rabattu dans le plan du sol
    local h = s.haut
    local av = ang:Forward() - h * ang:Forward():Dot(h)
    if av:LengthSqr() < 1e-6 then av = ang:Up() - h * ang:Up():Dot(h) end
    av:Normalize()
    local f, r, u = Repere(av, h)
    fx:SetControlPoint(CP.SOL, s.pos)
    fx:SetControlPointOrientation(CP.SOL, f, r, u)
end

-- CP7 / CP8 / CP9 / CP10 (champs de livraison angles / axe / sol / vue)
local function PoserOptions(p, fx, pos, ang, o)
    if o.angles then
        fx:SetControlPoint(CP.ANGLES, Vector(math.NormalizeAngle(ang.p), math.NormalizeAngle(ang.y), math.NormalizeAngle(ang.r)))
    end
    if o.axe then
        local a = AXES[o.axe]
        local base = {ang:Forward(), ang:Right(), ang:Up()}
        local d = base[a[1]] * a[2]
        -- haut de CP8 : haut de CP0 (ou avant de CP0 si l'axe choisi est Z)
        local f, r, u = Repere(d, a[1] == 3 and base[1] or base[3])
        fx:SetControlPoint(CP.AXE, pos)
        fx:SetControlPointOrientation(CP.AXE, f, r, u)
    end
    if o.sol then PoserSol(p, fx, pos, ang, o) end
    if o.vue then
        local vo, va = ARK_NTC.VueRendue()
        fx:SetControlPoint(CP.VUE, vo)
        fx:SetControlPointOrientation(CP.VUE, va:Forward(), va:Right(), va:Up())
    end
end

-- CP1 du faisceau (bTraceScale) : CP0 + avant x (tScale.X x échelle courante x nTraceScaleRef), même orientation
local function PoserCP1Trace(p, fx, ang)
    local tr = rawget(p, "__trace")
    if not tr or not tr.bout then return end
    fx:SetControlPoint(CP.TRACE, UE.VersSource(tr.bout))
    fx:SetControlPointOrientation(CP.TRACE, ang:Forward(), ang:Right(), ang:Up())
end

-- CP0 = repère de la particule (position + orientation)
local function PoserCP0(p)
    local fx = rawget(p, "__fx")
    if not IsValid(fx) then return end
    local pos, ang = Pose(p)
    -- (D2, tour de reprise 2, 04/10) livraison `sous_sol` : système de remplacement quand CP0 est SOUS la surface du sol (Explode1 posé
    -- 9-12 cm sous le sol par Doton_05 : ses roches à collision n'en sortent pas dans nanos, vérité ; Doton_06 le pose 2 cm au-dessus).
    -- Vérifié à la 1re pose hors de l'origine (le système est créé à l'origine du monde, puis posé : journal « pos=0 0 0 », 1er essai
    -- en jeu jeu61004_030343_e2 sans effet) : trace du décor seul de CP0 + 40 u à CP0, sol (normale vers le haut) touché = enterré ->
    -- système recréé sous le nom `sous_sol` (même image : le 1er n'a encore rien dessiné).
    local vfx = rawget(p, "__vfx")
    if vfx and isstring(vfx.sous_sol) and not rawget(p, "__ssVerifie") and pos:LengthSqr() > 1 then
        rawset(p, "__ssVerifie", true)
        local tr = util.TraceLine({ start = pos + Vector(0, 0, 40), endpos = pos, mask = MASK_SOLID_BRUSHONLY })
        if tr and tr.Hit and not tr.StartSolid and tr.HitNormal and tr.HitNormal.z > 0.5 then
            local ok, f2 = pcall(CreateParticleSystemNoEntity, vfx.sous_sol, pos, ang)
            if ok and IsValid(f2) then
                fx:StopEmissionAndDestroyImmediately()
                fx = f2
                rawset(p, "__fx", f2)
                PoserCP2(p)
                PoserCP3(p)
            end
        end
    end
    fx:SetControlPoint(0, pos)
    fx:SetControlPointOrientation(0, ang:Forward(), ang:Right(), ang:Up())
    -- décal : CP1 = repère de PROJECTION (haut = axe X du décal Unreal, avant = son axe Y) ; le plan XY
    -- de CP1 est celui où Unreal plaque la texture (u = Z, v = Y du décal)
    if rawget(p, "__decal") then
        local av, haut = ang:Right(), ang:Forward()
        fx:SetControlPoint(1, pos)
        fx:SetControlPointOrientation(1, av, av:Cross(haut), haut)
    end
    PoserCP1Trace(p, fx, ang)
    local o = rawget(p, "__cpOpt")
    if o then PoserOptions(p, fx, pos, ang, o) end
end
ARK_NTC.PoserCP0 = PoserCP0

-- maillage (StaticMesh / miroir) dont le nom a une entrée VFX : système PCF porté par l'acteur (CP0 = repère
-- complet de l'acteur chaque image, rotation relative comprise), détruit avec lui (vie détachée 0 : un maillage
-- disparaît d'un coup) ; faux si le nom n'a pas d'entrée VFX
function ARK_NTC.PorterSysteme(m, sAsset)
    local nom = ARK_NTC.NomAsset(sAsset)
    if not (ARK_NTC.Assets.VFX and ARK_NTC.Assets.VFX[nom]) then return false end
    if not ARK_NTC.Resoudre("vfx", sAsset) then return true end     -- PCF absent : journalisé, rien d'autre
    local p = Particule(V(0, 0, 0), Rot(0, 0, 0), sAsset, false, false)
    p:AttachTo(m, AR.SnapToTarget, "", 0)
    p:Activate(true)
    PoserCP0(p)
    rawset(m, "__systeme", p)
    return true
end

-- entity_fx.lua d'origine, bTraceScale (Tick client) : trace de la particule le long de son avant jusqu'à
-- nTraceMaxDist (800), persos exclus, le propriétaire ignoré ; échelle cible = distance / nTraceScaleRef (défaut
-- nTraceMaxDist), 1 sans impact ; lissage exponentiel à nTraceLerpSpeed (15) ; SetScale(tScale x échelle).
-- (nTraceMinScale est lu par l'original mais jamais utilisé : idem ici.)
local function MajTrace(p, dt)
    local tr = rawget(p, "__trace")
    if not tr then return end
    if not p:IsValid() or not Valide(tr.proprio) then
        rawset(p, "__trace", nil)
        return
    end
    local de = p:GetLocation()
    local dir = p:GetRotation():GetForwardVector()
    local r = ARK_NTC.TraceUE.LineSingle(de, de + dir * tr.max, CC.WorldStatic + CC.WorldDynamic, TM.TraceOnlyVisibility, {tr.proprio})
    local cible = 1
    if r and r.Success and r.Location then cible = (r.Location - de):Size() / tr.ref end
    if tr.cur < 0 then tr.cur = cible else tr.cur = tr.cur + (cible - tr.cur) * math.min(1, dt * tr.vitesse) end
    tr.bout = de + dir * (tr.orig.X * tr.cur * tr.ref)
    p:SetScale(V(tr.orig.X * tr.cur, tr.orig.Y * tr.cur, tr.orig.Z * tr.cur))
end

-- tParameters animés d'origine ({nFrom, nTo, nTime, nExp, nDelay} ou liste d'étapes) : Tick client
local lerps = {}               -- {p, sParam, tSteps, nStep, nDelay, nElapsed}
local function MajLerps(dt)
    for i = #lerps, 1, -1 do
        local l = lerps[i]
        local fini = true
        if l.p:IsValid() then
            if l.nStep <= #l.tSteps then
                fini = false
                if l.nDelay > 0 then
                    l.nDelay = l.nDelay - dt
                else
                    local st = l.tSteps[l.nStep]
                    l.nElapsed = l.nElapsed + dt
                    local a = math.min(1, l.nElapsed / (st.nTime or 1))
                    local e = st.nExp or 0
                    if e > 0 then a = a ^ (1 + e) end
                    local de, a1 = st.nFrom or 0, st.nTo
                    l.p:SetParameterFloat(l.sParam, de + (a1 - de) * a)
                    if a >= 1 then
                        l.nStep, l.nElapsed = l.nStep + 1, 0
                        if l.nStep <= #l.tSteps then l.nDelay = l.tSteps[l.nStep].nDelay or 0 end
                    end
                end
            end
        end
        if fini then table.remove(lerps, i) end
    end
end

local scales = {}              -- bScaled : {p, proprio, orig}

hook.Add("Think", "ArkNT_Particules", function()
    local t, dt = CurTime(), FrameTime()
    if #lerps > 0 then MajLerps(dt) end
    for i = #scales, 1, -1 do
        local s = scales[i]
        if not s.p:IsValid() or not Valide(s.proprio) then
            table.remove(scales, i)
        else
            local e = s.proprio:GetScale()
            s.p:SetScale(V(s.orig.X * e.X, s.orig.Y * e.Y, s.orig.Z * e.Z))
        end
    end
    for p in pairs(actives) do
        if not p:IsValid() then
            actives[p] = nil
        else
            local fx = rawget(p, "__fx")
            if rawget(p, "__trace") then MajTrace(p, dt) end
            PoserCP0(p)
            local arret = rawget(p, "__arrete")
            if rawget(p, "__finRetardee") and arret and (t - arret >= TRAINE or (IsValid(fx) and fx:IsFinished())) then
                p:Destroy()
            elseif rawget(p, "__finRetardee") and not IsValid(fx) and not rawget(p, "__efface") then
                p:Destroy()
            end
        end
    end
end)

-- Ciel 3D (sky_camera) : Source redessine dans la passe du ciel 3D les systèmes dont les bornes touchent la salle du ciel
-- (gm_flatgrass : salle SOUS le sol, sky_camera (32, 0, -15040), échelle 16) ; vus depuis la caméra du ciel, ils forment une
-- COPIE « dans le ciel » (Katon_11 vue large : Floordamaged et brûlure 18° au-dessus de l'horizon, calculé = mesuré,
-- 2026-09-30). Unreal n'a pas cette passe : nos systèmes sont masqués pendant le ciel 3D, puis rétablis.
local masquesCiel = {}
hook.Add("PreDrawSkyBox", "ArkNT_PasDansLeCiel", function()
    for p in pairs(actives) do
        local fx = rawget(p, "__fx")
        if IsValid(fx) then
            fx:SetShouldDraw(false)
            masquesCiel[#masquesCiel + 1] = fx
        end
    end
    for _, d in ipairs(detruitsImage) do          -- (D1, tour de reprise 2) détruits gardés visibles une image
        if d[3] and IsValid(d[1]) then
            d[1]:SetShouldDraw(false)
            masquesCiel[#masquesCiel + 1] = d[1]
        end
    end
end)
hook.Add("PostDrawSkyBox", "ArkNT_PasDansLeCiel", function()
    for i = #masquesCiel, 1, -1 do
        local fx = masquesCiel[i]
        if IsValid(fx) then fx:SetShouldDraw(true) end
        masquesCiel[i] = nil
    end
end)

-- entity_fx.lua d'origine (branche client de Particle)
function ARK_NTC.CL_Particule(self, sParticle, tData)
    local GM = ARK_NTC.Env.GM
    -- tParameters lus avant l'activation (réglages CP2, variante cuite) ; reposés plus bas comme à l'origine
    -- (paramètre animé : valeur FINALE pour choisir la variante cuite ; CP2 part ensuite de nFrom, plus bas)
    local tParametres = {}
    for sParam, xValue in pairs(tData.tParameters or {}) do
        if type(xValue) == "table" then
            if xValue.nTo ~= nil then xValue = xValue.nTo
            elseif type(xValue[1]) == "table" then xValue = xValue[#xValue].nTo
            else xValue = nil end
        end
        if xValue ~= nil then tParametres[sParam] = xValue end
    end
    local eParticle = Particule(V(0, 0, 0), Rot(0, 0, 0), sParticle, false, not tData.bNoActivate, tParametres)
    local sParticleFullID = tData.sID and (tData.sID .. "_" .. self:GetID()) or nil
    local function ClearParticleID()
        if sParticleFullID and GM.tParticlesIDs[sParticleFullID] == eParticle then GM.tParticlesIDs[sParticleFullID] = nil end
    end
    if tData.bGround then
        local CC = ARK_NTC.Enums.CollisionChannel
        local tTrace = ARK_NTC.TraceUE.LineSingle(tData.tPos, tData.tPos + (tData.tDir or V(0, 0, -1)) * 2000,
            CC.WorldStatic + CC.WorldDynamic, ARK_NTC.Enums.TraceMode.TraceOnlyVisibility, {self})
        if tTrace and tTrace.Location then
            tData.tPos = tTrace.Location
            tData.tAng = tTrace.Normal:ToOrientationRotator() + Rot(90, 0, 0)
            tData.bNoRelative = true
        end
    end
    if not tData.bNoRelative then
        eParticle:AttachTo(self, AR.KeepRelative, tData.sBone, nil, tData.bAbsolute)
        eParticle:SetRelativeLocation(tData.tPos or V(0, 0, 0))
        eParticle:SetRelativeRotation(tData.tAng or Rot(0, 0, 0))
    else
        eParticle:SetLocation(tData.tPos or V(0, 0, 0))
        eParticle:SetRotation(tData.tAng or Rot(0, 0, 0))
    end
    tData.tScale = tData.tScale or tData.tSize or V(1, 1, 1)
    eParticle:SetScale(tData.tScale)
    -- tParameters comme l'original : nombre, vecteur, couleur {R, G, B}, ou valeur animée (une étape
    -- {nFrom, nTo, nTime, nExp, nDelay} ou une liste d'étapes) : nFrom tout de suite, puis interpolée à chaque image
    for sParam, xValue in pairs(tData.tParameters or {}) do
        if type(xValue) == "table" and not UE.EstVector(xValue) then
            if xValue.R and xValue.G and xValue.B then
                eParticle:SetParameterColor(sParam, xValue)
            end
            local tSteps
            if xValue.nTo ~= nil then tSteps = {xValue} elseif xValue[1] ~= nil then tSteps = xValue end
            if tSteps then
                eParticle:SetParameterFloat(sParam, tSteps[1].nFrom or 0)
                lerps[#lerps + 1] = {p = eParticle, sParam = sParam, tSteps = tSteps, nStep = 1, nDelay = tSteps[1].nDelay or 0, nElapsed = 0}
            end
        elseif type(xValue) == "number" then
            eParticle:SetParameterFloat(sParam, xValue)
        elseif xValue ~= nil then
            eParticle:SetParameterVector(sParam, xValue)
        end
    end
    if not tData.bNoRelative then
        if tData.bNoAttach then
            eParticle:Detach()
            -- (S2, 02/10 tour de reprise 2, MESURÉ banc Suiton_10 dos) : posé à la position INTERPOLÉE du
            -- personnage côté client (~0,15 s de retard) ; sur une victime qui retombe à ~15 m/s, l'anneau de
            -- NS_Landing_Smoke_higher_OP (rappel de fin de Projection, appelé à l'atterrissage SERVEUR) naissait ~2-3 m
            -- au-dessus du sol (« anneau dans le ciel »). Racine sans os : décalage ramené à la dernière position reçue.
            local ent = (not tData.sBone or tData.sBone == "") and rawget(self, "__ent")
            local o, p = IsValid(ent) and ent.GetNetworkOrigin and ent:GetNetworkOrigin(), IsValid(ent) and ent:GetPos()
            if isvector(o) and isvector(p) then
                local d = UE.DepuisSource(o) - UE.DepuisSource(p)
                if d:Size() > 5 and d:Size() < 2000 then eParticle:SetLocation(eParticle:GetLocation() + d) end
            end
        else
            self:Subscribe("Destroy", function()
                if not eParticle:IsValid() then return end
                if tData.bInstantDestroy then
                    eParticle:Destroy()
                    ClearParticleID()
                    return
                end
                if tData.bDetachOnDestroy then eParticle:Detach() end
                eParticle:DeactivateDelayed()
                ClearParticleID()
            end)
        end
    end
    -- bScaled : l'échelle suit celle de l'entité (Tick client d'origine)
    if tData.bScaled then
        local s0 = eParticle:GetScale()
        scales[#scales + 1] = {p = eParticle, proprio = self, orig = V(s0.X, s0.Y, s0.Z)}
    end
    -- bTraceScale (Futon_06) : échelle = distance au décor / nTraceScaleRef, CP1 = bout du faisceau ; première
    -- évaluation tout de suite (CP1 juste dès la première image, comme CP0)
    if tData.bTraceScale then
        local nMax = tData.nTraceMaxDist or 800
        local s = tData.tScale
        if type(s) == "number" then s = V(s, s, s) end
        rawset(eParticle, "__trace", {proprio = self, max = nMax, ref = tData.nTraceScaleRef or nMax,
            vitesse = tData.nTraceLerpSpeed or 15, orig = V(s.X, s.Y, s.Z), cur = -1})
        MajTrace(eParticle, 0)
    end
    -- le système est créé à l'activation, avant la pose : CP0 recollé tout de suite (sinon les salves
    -- instantanées de la première image partent de l'origine du monde si le Think passe après)
    PoserCP0(eParticle)
    if tData.sID then
        local ancien = GM.tParticlesIDs[sParticleFullID]
        if ancien and ancien.IsValid and ancien:IsValid() then ancien:DeactivateDelayed() end
        GM.tParticlesIDs[sParticleFullID] = eParticle
    end
    if tData.bNoActivate then return eParticle end
    tData.nTime = tData.nTime or 2
    if tData.nTime and tData.nTime > 0 then
        ARK_NTC.Wait(tData.nTime, function()
            if not eParticle:IsValid() then return end
            if tData.bInstantDestroy then
                eParticle:Destroy()
                ClearParticleID()
                return
            end
            eParticle:DeactivateDelayed()
            eParticle.GM_bStopDecals = true
            ClearParticleID()
        end)
    end
    if tData.tDecals then
        for _, tDecal in ipairs(tData.tDecals) do eParticle:Decal(tDecal.sDecal, tDecal) end
    end
    return eParticle
end

-- Sons ---------------------------------------------------------------------------------------
-- entity_fx.lua d'origine : Sound(pos, asset, 2D faux, autoDestroy, SFX, nVolume, nPitch, nMinDistance, nMaxDistance,
-- nil, true, bLoop) d'Unreal, rendu par des CSoundPatch (passe « rendu fidèle » du 2026-09-30, rapport
-- natures/rapports/runtime_rendu.md, mesures au banc audio outils/son_gmod.py + étape nt_son_essai) :
--  * une ANCRE (ClientsideModel invisible) PAR voie de son, qui suit l'acteur porteur : GMod n'admet qu'un CSoundPatch par
--    fichier et par entité (MESURÉ : le 2e coupe le 1er, -78 dB), alors que nanos superpose chaque Sound ;
--  * STÉRÉO : MESURÉ, « ) » de Source = BALANCE (source à gauche -> seule la voie gauche du fichier s'entend) ; Unreal
--    spatialise chaque voie comme une source à part, écartées de StereoSpread (200 cm par défaut, C.SON_ECART_STEREO) sur
--    l'axe droit de l'auditeur -> un .wav stéréo est joué en DEUX patches mono (A.SONS_VOIES, natures/outils/sons_voies.py) ;
--  * nVolume > 1 (Unreal : jusqu'à 4) et nStart : variante WAV pré-amplifiée avec limiteur / commencée à nStart
--    (A.SONS_VARIANTES, natures/outils/sons_variantes.py), jouée au volume nVolume / gain de la variante ;
--  * atténuation d'Unreal (Sound de nanos : rayon intérieur nMinDistance, 400 cm par défaut, puis décroissance LINÉAIRE
--    sur nMaxDistance, 3 600 cm par défaut, muet au-delà) appliquée en VOLUME à chaque image d'après la distance à
--    l'auditeur (vue rendue ; MESURÉ : l'auditeur de Source est la caméra CalcView) ; patch au niveau Source
--    C.SON_NIVEAU_PLAT (140) : MESURÉ, gain Source constant à 0,5 dB près de 64 à 4 000 u ;
--  * fondus (FadeIn, FadeOut, nTime + nFadeOut) : enveloppe calculée ici, volume reposé à chaque image SEULEMENT tant que
--    le patch joue (MESURÉ : ChangeVolume sur un patch terminé le relance).
-- (sons du Katon, 02/10 ; ALERTES §57, natures/outils/pan_ks.py + sons_katon.py, parties banc « avant » et
-- banc : mixeur Source mesuré au bruit mono depuis la caméra d'écoute, niveau 140, « ) ») :
--  * CALIBRATION : patch mono de face au volume 1 = fichier x 0,443 par oreille (-7,07 dB, corrigé du volume joueur) contre
--    x 0,351 dans le vrai client nanos (-9,07 dB, étalonnage son_a1) -> GAIN_SORTIE 0,794 (-2,0 dB) sur tout patch ; avant :
--    Katon_01 à 10 +0,5 à +2,6 dB par appel (médiane +1,5) ;
--  * LOI DE PANORAMIQUE : Source = oreille opposée MUETTE dès 45° d'azimut (balance 158 dB ; nanos : 17 dB pour le dragon de
--    Katon_11 à gauche), -2,5 dB derrière, -8 dB quand le décor cache l'ancre ; nanos = oreille G (1 -/+ s) / 2, s = direction
--    3D . droite de l'auditeur, avant = arrière, sans occlusion -> chaque voie est jouée depuis une ancre VIRTUELLE à
--    DIST_VIRT devant l'auditeur, à l'azimut dont la balance Source (table PAN, mesurée tous les 3°) égale celle de nanos,
--    volume corrigé de l'écart de l'oreille proche ; l'atténuation par la distance reste calculée sur la VRAIE position ;
--  * nVolume > 2 : k COPIES du fichier d'origine sur k ancres, lancées dans la même image (MESURÉ au bruit court : 2 copies
--    +5,9 dB, 3 copies +9,5 dB = somme en phase) au lieu d'une variante pré-amplifiée LIMITÉE (Impact_dragon_sol_explosion
--    g300 : +2,5 dB RMS au lieu de +9,5 ; avec copies -2,0 dB contre -4,3) ; PIÈGE MESURÉ : sur un gros .wav (lu en flux
--    par Source) une copie peut partir UNE IMAGE plus tard (33 ms) -> somme partielle : Explosion_With_Fire_4 (1,2 Mo, x 1,5)
--    -2 à -5,7 dB -> 1,26 < nVolume <= 2 : variante g (limiteur léger) jouée à nVolume x GAIN_SORTIE / g ;
--  * SEUIL du mixeur : un patch sous ~0,02 de volume est MUET (MESURÉ : 0,02 -> -42 dB, 0,015 -> rien) ; N appels du même
--    fichier lancés dans la même image au même endroit (nanos : somme en phase, Katon_04__loin 6 x Explosion_With_Fire_5 à
--    -22,6 dB) sont FUSIONNÉS en un patch de volume N x (sinon chacun, à 39 m, tombe sous le seuil : explosions muettes).

local Son = K.Sound
local sons = {}
local ANCRE = "models/hunter/blocks/cube025x025x025.mdl"
local SON_MIN, SON_MAX = 400, 3600             -- Sound d'origine : inner_radius / falloff_distance par défaut (cm)
local NIVEAU_PLAT = C.SON_NIVEAU_PLAT or 140
local DEMI_ECART = (C.SON_ECART_STEREO or 200) / 2
local GAIN_SORTIE = C.SON_GAIN_SORTIE or 0.794   -- (02/10) sortie GMod / nanos, voir ci-dessus
local DIST_VIRT = 64                             -- (02/10) ancres virtuelles (u) : loi identique à 60 et 1 500 u (MESURÉ)
local COPIES_MAX = 6
local PLANCHER_FONDU = 0.02                      -- (D1, 03/10) départ d'un FadeIn depuis 0 (voir Lancer) ; seuil du mixeur, ALERTES §60
-- (02/10) loi de Source MESURÉE (bruit mono, caméra d'écoute, niveau 140) : { azimut °, oreille proche dB / face,
-- balance proche - lointaine dB } ; au-delà de 45° l'oreille lointaine est muette
local PAN = {
    {0, 0.00, 0.00}, {3, 0.38, 0.92}, {6, 0.78, 1.94}, {9, 1.20, 2.88}, {12, 1.51, 3.88}, {15, 1.91, 4.99},
    {18, 2.16, 6.20}, {21, 2.44, 7.32}, {24, 2.70, 8.75}, {27, 2.94, 10.10}, {30, 3.11, 11.84}, {33, 3.31, 13.82},
    {36, 3.44, 16.65}, {39, 3.62, 20.15}, {42, 3.62, 26.75}, {45, 3.77, 200},
}
-- s (produit scalaire direction 3D . droite de l'auditeur) -> azimut virtuel signé (°, + = droite), facteur de volume
local LN10 = math.log(10)
local function Pan(s)
    local a = math.min(math.abs(s), 0.99999)
    local b = 20 * math.log((1 + a) / (1 - a)) / LN10       -- balance de nanos (loi linéaire)
    local th, proche = 45, 3.77
    for i = 2, #PAN do
        local p0, p1 = PAN[i - 1], PAN[i]
        if b <= p1[3] then
            local u = (b - p0[3]) / math.max(p1[3] - p0[3], 1e-6)
            th, proche = p0[1] + (p1[1] - p0[1]) * u, p0[2] + (p1[2] - p0[2]) * u
            break
        end
    end
    local fac = 10 ^ ((20 * math.log(1 + a) / LN10 - proche) / 20)
    return (s < 0) and -th or th, fac
end

-- auditeur (cm d'Unreal) et son axe droit horizontal (Source) : vue rendue, une fois par image
local auditeur, droiteAuditeur, tAuditeur = V(0, 0, 0), Vector(0, -1, 0), -1
local function Auditeur()
    local t = FrameNumber and FrameNumber() or CurTime()
    if t ~= tAuditeur then
        tAuditeur = t
        local o, a = ARK_NTC.VueRendue()
        auditeur = UE.DepuisSource(o)
        local r = a:Right()
        r.z = 0
        if r:LengthSqr() > 1e-6 then r:Normalize() droiteAuditeur = r end
    end
    return auditeur
end

-- K1, reprise 2 (30/09 soir) : distance d'ATTÉNUATION mesurée depuis le PERSONNAGE local (centre de capsule, C.CENTRE), la
-- caméra restant l'auditeur de la stéréo (Source). Preuve [MESURÉ, verite/index_son.json + son_index.json] : sur les 12 appels
-- de la vérité portés par une cible à plus de 7 m (hors saut), écart médian mesuré - modèle 1,06 dB avec la distance caméra,
-- 0,23 dB avec la distance au personnage ; Katon_04__touche -12,97 dB mesuré contre -14,18 (caméra) / -13,26 (personnage) ;
-- Katon_04__loin : 6 Explosion_With_Fire_5 à -22,63 dB alors que la caméra est à 42,1 m (modèle caméra : MUET au-delà de
-- 40 m) et le personnage à ~39 m (-25,9 dB prévu, saut compris). Repli : caméra (joueur mort, banc headless).
local function AuditeurAttenuation()
    local ply = LocalPlayer and LocalPlayer()
    if IsValid(ply) and ply.Alive and ply:Alive() and ply.GetPos then
        return UE.DepuisSource(ply:GetPos()) + V(0, 0, C.CENTRE or 88)
    end
    return Auditeur()
end

-- atténuation linéaire d'Unreal (AttenuationFunction.Linear, forme sphère : 1 dans le rayon intérieur, puis 1 - x / falloff)
local function GainDistance(s)
    local nMin, nMax = rawget(s, "__nMin"), rawget(s, "__nMax")
    local d = (s:GetLocation() - AuditeurAttenuation()):Size()
    if d <= nMin then return 1 end
    if nMax <= 0 then return 0 end
    return math.Clamp(1 - (d - nMin) / nMax, 0, 1)
end

-- variante WAV : clé [b_][d<ms>_][g<gain x 100>] ; gain : la variante exacte, sinon la plus forte de même départ sans
-- dépasser le gain demandé ; départ sans variante : fichier de base (journalisé une fois)
local function Variante(s, nDepart)
    local t = ARK_NTC.Assets.SONS_VARIANTES and ARK_NTC.Assets.SONS_VARIANTES[rawget(s, "__nom")]
    local vol = rawget(s, "__volumeNanos")
    local ms = (type(nDepart) == "number" and nDepart > 0) and math.floor(nDepart * 1000 + 0.5) or 0
    -- (02/10) gain nVolume x GAIN_SORTIE <= 1 : fichier d'origine ; gain <= 2 : variante (limiteur léger, une voix par voie) ;
    -- gain > 2 : fichier d'origine en COPIES (la variante limitée perdait jusqu'à 7 dB : Impact_dragon_sol_explosion g300)
    local copies = vol > 2
    if ms == 0 and (vol * GAIN_SORTIE <= 1 or copies) then return nil, 1 end
    local tete = {}
    if rawget(s, "__boucleNative") then tete[#tete + 1] = "b" end
    if ms > 0 then tete[#tete + 1] = "d" .. ms end
    local base = table.concat(tete, "_")
    local choix, g = nil, 1
    if t then
        if base ~= "" and t[base] then
            if (copies or vol * GAIN_SORTIE <= 1) and file.Exists("sound/" .. t[base], "GAME") then return t[base], 1 end   -- (02/10)
            choix = t[base]
        end
        local voulu = math.floor(vol * 100 + 0.5)
        for k, chemin in pairs(t) do
            local b, gc = string.match(k, "^(.-)_?g(%d+)$")
            gc = tonumber(gc)
            if gc and b == base and gc <= voulu and gc / 100 > g then choix, g = chemin, gc / 100 end
        end
    end
    if ms > 0 and not choix and ARK_NTC.LogUnique then
        ARK_NTC.LogUnique("sondep" .. tostring(rawget(s, "__nom")) .. ms, "son : pas de variante de départ " .. ms .. " ms pour " .. tostring(rawget(s, "__nom")) .. " (joué depuis 0)")
    end
    if choix and not file.Exists("sound/" .. choix, "GAME") then return nil, 1 end
    return choix, g
end

rawset(Son, "__fabrique", function(cls, tPos, sAsset, b2D, bAutoDestroy, eType, nVolume, nPitch, nMin, nMax, _, _, bBoucle)
    local s = ARK_NTC.NouvelActeur(cls, tPos and tPos:Clone() or V(0, 0, 0), Rot(0, 0, 0), ARK_NTC.IdLocal())
    -- en boucle : fichier à boucle native (marqueurs) si livré, sinon relance à la fin
    local chemin, natif
    if bBoucle then chemin, natif = ARK_NTC.ResoudreSonBoucle(sAsset) else chemin = ARK_NTC.Resoudre("son", sAsset) end
    rawset(s, "__nom", ARK_NTC.NomAsset(sAsset))
    rawset(s, "__chemin", chemin)
    rawset(s, "__boucleNative", natif or false)
    rawset(s, "__volumeNanos", math.max(0, tonumber(nVolume) or 0.5))
    rawset(s, "__volumeBase", rawget(s, "__volumeNanos"))   -- (D1, 03/10) VolumeMultiplier d'Unreal (voir Son:FadeIn)
    rawset(s, "__niveauFader", 1)
    rawset(s, "__gainVariante", 1)
    rawset(s, "__pitch", math.Clamp((nPitch or 1) * 100, 1, 255))
    rawset(s, "__nMin", math.max(0, tonumber(nMin) or SON_MIN))
    rawset(s, "__nMax", math.max(0, tonumber(nMax) or SON_MAX))
    rawset(s, "__boucle", bBoucle and true or false)
    rawset(s, "__env", {de = 1, a = 1, t0 = 0, d = 0})
    sons[s] = true
    return s
end)

-- volume des patches : nVolume / gain de la variante x enveloppe (fondus) x atténuation d'Unreal ; (02/10) x GAIN_SORTIE x
-- nombre d'appels fusionnés ; chaque patch reçoit ce volume x facteur de panoramique / nombre de copies, borné à [0, 1]
function Son:__Volume()
    local env = rawget(self, "__env")
    local e = env.a
    if env.d > 0 then e = env.de + (env.a - env.de) * math.Clamp((CurTime() - env.t0) / env.d, 0, 1) end
    return math.Clamp(rawget(self, "__volumeNanos") / rawget(self, "__gainVariante") * e * GainDistance(self) * GAIN_SORTIE
        * (rawget(self, "__mult") or 1), 0, 8)
end

function Son:__Enveloppe(de, a, d)
    rawset(self, "__env", {de = de, a = a, t0 = CurTime(), d = d or 0})
end

-- K3, reprise 2 (30/09 soir) : Source ATTÉNUE un son dont la source est cachée à l'auditeur par le décor (occlusion) ;
-- Unreal (nanos) n'en a pas. MESURÉ contre nanos (banc / 194441_e1, journal des ancres « k3son ») : dragon
-- de Katon_11 né 1,8 m SOUS le sol -> Cast_dragon_apparition -8,3 dB ; impact 1,3 m dessous -> Impact_dragon_sol_explosion
-- -7,5 dB, Zone_de_feu_a_la_fin -10 dB ; même tir, Lunch_sphere 0,3 m AU-DESSUS du sol : -1,8 dB [cause SUPPOSÉE : occlusion,
-- vérifiée par la mesure après correction, rapports/runtime_rendu.md]. -> une ancre DANS le décor (sol plein) est remontée
-- à sa surface (+4 u), même position horizontale.
local function HorsDecor(p)
    if not (util.PointContents and CONTENTS_SOLID and bit and bit.band) then return p end      -- banc headless
    if bit.band(util.PointContents(p), CONTENTS_SOLID) == 0 then return p end
    local tr = util.TraceLine({ start = p, endpos = p + Vector(0, 0, 2000), mask = MASK_SOLID_BRUSHONLY })
    if tr.StartSolid and tr.FractionLeftSolid and tr.FractionLeftSolid > 0 and tr.FractionLeftSolid < 1 then
        return Vector(p.x, p.y, p.z + 2000 * tr.FractionLeftSolid + 4)
    end
    return p
end

-- position d'une voie : émetteur (+/- demi-écart stéréo sur l'axe droit de l'auditeur pour les voies gauche / droite)
-- (02/10) -> ancre VIRTUELLE à DIST_VIRT devant l'auditeur (vue rendue), à l'azimut qui donne la balance de nanos ; rend
-- aussi le facteur de volume de la voie (oreille proche de nanos / oreille proche de Source)
local function PosVoie(s, cote)
    local p = UE.VersSource(s:GetLocation())
    Auditeur()
    if cote ~= 0 then p = p + droiteAuditeur * (cote * UE.U(DEMI_ECART)) end
    local o, a = ARK_NTC.VueRendue()
    local d = p - o
    local l = d:Length()
    local th, fac = Pan(l > 1e-3 and math.Clamp(d:Dot(droiteAuditeur) / l, -1, 1) or 0)
    return HorsDecor(o + Angle(0, a.y - th, 0):Forward() * DIST_VIRT), fac
end

-- (02/10) place les ancres (et note le facteur de panoramique de chaque voie) ; volume de chaque patch
local function Placer(s, voix)
    local parCote = {}
    for _, x in ipairs(voix) do
        local c = parCote[x.cote]
        if not c then c = {PosVoie(s, x.cote)} parCote[x.cote] = c end
        if IsValid(x.ent) then x.ent:SetPos(c[1]) end
        x.fac = c[2]
    end
end
local function VolumePatch(s, x, v)
    return math.Clamp(v * (x.fac or 1) / (rawget(s, "__copies") or 1), 0, 1)
end

-- (02/10) appels identiques (même fichier, même volume, même image, même endroit) : fusionnés (voir l'en-tête)
local jumeaux, jumeauxImage = {}, -1

-- voies du son : {ent, patch, cote} (cote 0 = mono ; -1 / +1 = voies gauche / droite d'un .wav stéréo) ; (02/10) k copies
-- de chaque voie quand nVolume / gain de la variante x GAIN_SORTIE > 1 (en pratique nVolume > 2, voir Variante)
function Son:__Voix(nDepart)
    local voix = rawget(self, "__voix")
    if voix then return voix end
    local chemin = rawget(self, "__chemin")
    if not chemin then return end
    local var, g = Variante(self, nDepart)
    -- (S2, 03/10 tr5) variante PRÉ-AMPLIFIÉE (limitée / écrêtée) inutile quand le volume RÉEL de chaque patch (pan de la voie x
    -- atténuation) reste <= 1 : fichier d'origine, une seule copie. MESURÉ (Suiton_07, WATRFlow nVolume 1,8, voies v = 0,607) :
    -- variante g143 écrêtée au niveau du FICHIER (fichier -0,2 dBFS x 1,43) = plateau -5,4 dB à 1,8-2,4 s contre -2,8 dB dans nanos
    -- (sortie nanos = fichier -3,5 dB, linéaire). Ni départ ni boucle (la variante porte alors aussi nStart / la boucle).
    local uneSeule = false
    if var and g > 1 and not (type(nDepart) == "number" and nDepart > 0) and not rawget(self, "__boucle") then
        local sv0 = ARK_NTC.Assets.SONS_VOIES and ARK_NTC.Assets.SONS_VOIES[chemin]
        local fmax = 0
        for _, c in ipairs((type(sv0) == "table" and #sv0 == 2) and {-1, 1} or {0}) do
            local _, f = PosVoie(self, c)
            fmax = math.max(fmax, f or 1)
        end
        if rawget(self, "__volumeNanos") * GAIN_SORTIE * GainDistance(self) * fmax <= 1 then var, g, uneSeule = nil, 1, true end
    end
    if var then
        chemin = var
        rawset(self, "__gainVariante", g)
    end
    if not rawget(self, "__boucle") then
        local img = FrameNumber and FrameNumber() or CurTime()
        if img ~= jumeauxImage then jumeaux, jumeauxImage = {}, img end
        local p = self:GetLocation()
        local cle = string.format("%s|%s|%.3f|%d|%d|%d", chemin, tostring(nDepart or 0), rawget(self, "__volumeNanos"),
            math.floor(p.X / 100), math.floor(p.Y / 100), math.floor(p.Z / 100))
        local chef = jumeaux[cle]
        if chef and chef:IsValid() and rawget(chef, "__voix") then
            rawset(chef, "__mult", (rawget(chef, "__mult") or 1) + 1)
            rawset(self, "__chef", chef)
            rawset(self, "__voix", {})
            local v = chef:__Volume()
            for _, x in ipairs(rawget(chef, "__voix")) do
                x.vPose = VolumePatch(chef, x, v)
                x.patch:ChangeVolume(x.vPose, 0)
            end
            return rawget(self, "__voix")
        end
        jumeaux[cle] = self
    end
    local k = uneSeule and 1 or math.Clamp(math.ceil(rawget(self, "__volumeNanos") / rawget(self, "__gainVariante") * GAIN_SORTIE - 1e-6), 1, COPIES_MAX)
    rawset(self, "__copies", k)
    local sv = ARK_NTC.Assets.SONS_VOIES and ARK_NTC.Assets.SONS_VOIES[chemin]
    local fichiers = (type(sv) == "table" and #sv == 2) and {{sv[1], -1}, {sv[2], 1}} or {{chemin, 0}}
    voix = {}
    for _, f in ipairs(fichiers) do
        for _ = 1, k do
            -- une ancre par voie (jamais l'entité du porteur : un seul patch par fichier et par entité dans GMod)
            local ent = ClientsideModel(ANCRE, RENDERGROUP_OTHER)
            if IsValid(ent) then
                ent:SetNoDraw(true)
                local patch = CreateSound(ent, ")" .. f[1])
                if patch then
                    patch:SetSoundLevel(NIVEAU_PLAT)
                    voix[#voix + 1] = {ent = ent, patch = patch, cote = f[2]}
                else
                    ent:Remove()
                end
            end
        end
    end
    Placer(self, voix)
    rawset(self, "__voix", voix)
    rawset(self, "__cheminJoue", chemin)
    return voix
end

-- K1, rendu fidèle (30/09 après-midi) : durée d'un .wav PCM lue dans son en-tête (octets du bloc « data » / octets par
-- seconde du bloc « fmt »), mise en cache. MESURÉ (son_gmod.py, banc, Katon_04 x 3 scènes) :
-- plusieurs_shurikens.wav (MONO, 1,466 s) RELANCÉ à sa fin malgré __tFin (écho de 2,1 à 3,5 s, +6,7 dB RMS contre nanos) ;
-- cause SUPPOSÉE : SoundDuration faux pour un .wav mono (les stéréo passent par le fichier d'origine). 0 si illisible.
local dureesWav = {}
local function DureeWav(chemin)
    if not chemin or chemin == "" then return 0 end
    if dureesWav[chemin] then return dureesWav[chemin] end
    local d = 0
    local f = file.Open and file.Open("sound/" .. chemin, "rb", "GAME")
    if f then
        if f:Read(4) == "RIFF" then
            f:Skip(4)
            if f:Read(4) == "WAVE" then
                local parSec
                while f:Tell() + 8 <= f:Size() do
                    local id, taille = f:Read(4), f:ReadULong()
                    if not id or not taille then break end
                    if id == "fmt " then
                        f:Skip(8)
                        parSec = f:ReadULong()
                        f:Skip(taille - 12 + (taille % 2))
                    elseif id == "data" then
                        if parSec and parSec > 0 then d = taille / parSec end
                        break
                    else
                        f:Skip(taille + (taille % 2))
                    end
                end
            end
        end
        f:Close()
    end
    dureesWav[chemin] = d
    return d
end

-- S2, tour 4 (03/10) : fin AUDIBLE d'un .wav PCM 16 bits (dernier échantillon |x| > 3 / 32768, toutes voies), mise en cache.
-- MESURÉ (Suiton_05, son_gmod.py banc + journal banc) : chaque Water_Impact_1 (fichier de
-- 6,0 s, SILENCIEUX après 3,75 s) revenait à -33..-38 dB juste après sa coupure nTime (4 s + 0,08) : le fondu de coupure fait
-- ChangeVolume sur une voie que le mixeur a déjà libérée [mécanisme SUPPOSÉ : voie libérée après la fin audible] -> le patch
-- repart du DÉBUT ; nanos : silence. Un fondu après la fin audible est inaudible dans nanos : plus aucun ChangeVolume au-delà.
local finsAudibles = {}
local function FinAudibleWav(chemin)
    if not chemin or chemin == "" then return 0 end
    if finsAudibles[chemin] then return finsAudibles[chemin] end
    local fa = 0
    local f = file.Open and file.Open("sound/" .. chemin, "rb", "GAME")
    if f then
        if f:Read(4) == "RIFF" then
            f:Skip(4)
            if f:Read(4) == "WAVE" then
                local parSec, bloc, bits
                while f:Tell() + 8 <= f:Size() do
                    local id, taille = f:Read(4), f:ReadULong()
                    if not id or not taille then break end
                    if id == "fmt " then
                        f:Skip(8)                                   -- format, voies, fréquence
                        parSec = f:ReadULong()                      -- octets / s
                        bloc = f:ReadUShort()
                        bits = f:ReadUShort()
                        f:Skip(taille - 16 + (taille % 2))
                    elseif id == "data" then
                        if parSec and parSec > 0 and bits == 16 and bloc and bloc > 0 then
                            local debut, n = f:Tell(), math.floor(taille / 2)
                            local MORCEAU = 8192                    -- échantillons lus par bloc, de la fin vers le début
                            local fin = n
                            while fin > 0 and fa == 0 do
                                local a = math.max(0, fin - MORCEAU)
                                f:Seek(debut + a * 2)
                                local s = f:Read((fin - a) * 2) or ""
                                for k = #s - 1, 1, -2 do
                                    local v = string.byte(s, k) + string.byte(s, k + 1) * 256
                                    if v >= 32768 then v = v - 65536 end
                                    if v > 3 or v < -3 then
                                        fa = (a * 2 + k + 1) / parSec
                                        break
                                    end
                                end
                                fin = a
                            end
                        end
                        break
                    else
                        f:Skip(taille + (taille % 2))
                    end
                end
            end
        end
        f:Close()
    end
    finsAudibles[chemin] = fa
    return fa
end

local function Lancer(self, v)
    -- (D1, 03/10) FadeIn depuis 0 (enveloppe de = 0) : le patch partait à 0,001 (sous le seuil du mixeur, ALERTES §60) et n'était
    -- entendu qu'1 à 2 images plus tard [MESURÉ : NATDQuak de Doton_03 +0,097 s contre nanos au filtre adapté, le whoosh du même
    -- lancer +0,057 s ; cause SUPPOSÉE : départ réel du patch au 1er ChangeVolume audible] -> départ au plancher audible
    -- PLANCHER_FONDU quand le volume visé (fin du fondu) est audible ; inchangé pour un son hors de portée (volume visé nul)
    local env = rawget(self, "__env")
    local vVise
    if env and env.d > 0 and env.de <= 0 and env.a > 0 then
        vVise = math.Clamp(rawget(self, "__volumeNanos") / rawget(self, "__gainVariante") * env.a * GainDistance(self) * GAIN_SORTIE
            * (rawget(self, "__mult") or 1), 0, 8)
    end
    for _, x in ipairs(self:__Voix() or {}) do
        x.vPose = VolumePatch(self, x, v)
        if vVise and x.vPose < PLANCHER_FONDU and VolumePatch(self, x, vVise) >= PLANCHER_FONDU then x.vPose = PLANCHER_FONDU end
        -- S1 (02/10 20 h) : PlayEx au volume 0 N'EST PAS MUET [MESURÉ : bulles de Suiton_03 en fin de vie, à ~200 m, « PlayEx 0 »
        -- dans le journal, salves à -37 dB dans le .wav de la partie banc aux mêmes instants ; nanos : muettes] ;
        -- 0,001 est sous le seuil du mixeur (< 0,015 = rien, ALERTES §60) et ChangeVolume peut le remonter ensuite
        x.patch:PlayEx(math.max(x.vPose, 0.001), rawget(self, "__pitch"))
    end
    rawset(self, "__vPose", v)
    -- R1, rendu fidèle (30/09) : MESURÉ (son_gmod.py, banc) : IsPlaying() reste VRAI après la fin d'un
    -- fichier court non bouclé -> le fondu de la coupure (4 s) faisait ChangeVolume sur le patch terminé et le RELANÇAIT
    -- (salve à ~4,1 s après chaque son court). Fin attendue = durée du fichier / hauteur (SoundDuration) ; au-delà, plus
    -- jamais de ChangeVolume (voir le hook Think).
    -- K1 (30/09 après-midi) : durée lue dans l'en-tête du .wav joué d'abord (DureeWav), SoundDuration en repli.
    if not rawget(self, "__boucle") then
        local d = DureeWav(rawget(self, "__cheminJoue"))
        if d <= 0 and SoundDuration then d = tonumber(SoundDuration(rawget(self, "__cheminJoue") or "")) or 0 end
        -- K1, reprise 1 (30/09 soir) : MESURÉ (banc, Katon_04__touche / __loin, spectrogrammes corrélés à
        -- plusieurs_shurikens.wav : 0,92 à 0,63 s puis 0,89-0,92 à 2,09-2,13 s) : le fichier est encore RELANCÉ une fois à sa
        -- fin -> le mixeur finit le fichier un peu AVANT CurTime + durée, et un ChangeVolume (porteur qui saute) tombé entre les
        -- deux le relance. Plus aucun ChangeVolume dans les 0,25 dernières secondes d'un son non bouclé.
        if d > 0 then
            -- S2, tour 4 : borne aussi à la fin AUDIBLE du fichier (FinAudibleWav)
            local fa = FinAudibleWav(rawget(self, "__cheminJoue"))
            local h = 100 / math.max(rawget(self, "__pitch") or 100, 1)
            local utile = d * h - 0.25
            if fa > 0 then utile = math.min(utile, fa * h) end
            rawset(self, "__tFin", CurTime() + math.max(utile, 0.05))
        end
    end
end

-- Play(nStart) / FadeIn(nTemps, nVolume, nStart) d'Unreal (le départ choisit la variante)
function Son:Play(nDepart)
    self:__Voix(nDepart)
    self:__Enveloppe(1, 1, 0)
    Lancer(self, self:__Volume())
    rawset(self, "__joue", true)
end
-- (D1, 03/10) UE 5.7 LU (AudioComponent.h l. 496 « FadeVolumeLevel : percentage of the AudioComponent's calculated volume »,
-- ActiveSound.cpp l. 1691 : Volume = VolumeMultiplier x ComponentVolumeFader.GetVolume(), VolumeFader.cpp StartFade sans borne) :
-- le niveau du fondu MULTIPLIE le volume du constructeur ; entity_fx.lua d'origine (l. 119 / 161) passe nVolume aux DEUX ->
-- nVolume² dans nanos. MESURÉ (verite/Doton_03/son_index.json) : NATDQuak (nVolume 1,5, nFadeIn 0,2) +3,5 dB au filtre adapté
-- pour un modèle à nVolume 1,5 de +0,9 dB (2,25 : +4,4 dB, sortie nanos écrêtée à 0 dBFS : 8 666 échantillons).
function Son:FadeIn(nTemps, nVolume, nDepart)
    if nVolume then rawset(self, "__niveauFader", math.max(0, tonumber(nVolume) or 1)) end
    rawset(self, "__volumeNanos", (rawget(self, "__volumeBase") or 0.5) * (rawget(self, "__niveauFader") or 1))
    self:__Voix(nDepart)
    self:__Enveloppe(0, 1, nTemps or 0)
    Lancer(self, self:__Volume())
    rawset(self, "__joue", true)
end
-- FadeOut(durée, volume visé, bDestroy) : fondu vers le volume visé (0 par défaut), puis destruction
function Son:FadeOut(nTemps, nCible, bDetruire)
    local env = rawget(self, "__env")
    local e = env.a
    if env.d > 0 then e = env.de + (env.a - env.de) * math.Clamp((CurTime() - env.t0) / env.d, 0, 1) end
    self:__Enveloppe(e, tonumber(nCible) or 0, nTemps or 0)
    local s = self
    ARK_NTC.Wait(nTemps or 0, function()
        if not s:IsValid() then return end
        rawset(s, "__joue", false)
        s:Destroy()
    end)
end
function Son:Stop()
    for _, x in ipairs(rawget(self, "__voix") or {}) do x.patch:Stop() end
    rawset(self, "__joue", false)
end
function Son:SetPitch(n)
    rawset(self, "__pitch", math.Clamp((n or 1) * 100, 1, 255))
    for _, x in ipairs(rawget(self, "__voix") or {}) do x.patch:ChangePitch(rawget(self, "__pitch"), 0) end
end
function Son:SetVolume(n)
    rawset(self, "__volumeBase", math.max(0, tonumber(n) or 0.5))          -- (D1, 03/10) VolumeMultiplier ; fader inchangé
    rawset(self, "__volumeNanos", rawget(self, "__volumeBase") * (rawget(self, "__niveauFader") or 1))
end
function Son:IsPlaying()
    local chef = rawget(self, "__chef")                 -- (02/10) appel fusionné : état de l'appel qui joue
    if chef then return chef:IsValid() and chef:IsPlaying() end
    for _, x in ipairs(rawget(self, "__voix") or {}) do if x.patch:IsPlaying() then return true end end
    return false
end
function Son:__ApresDestruction()
    for _, x in ipairs(rawget(self, "__voix") or {}) do
        x.patch:Stop()
        if IsValid(x.ent) then x.ent:Remove() end
    end
    sons[self] = nil
end

-- K1 (30/09 après-midi) : son de chute du moteur coupé après un Impulse de jutsu, côté client aussi (son prédit) ; voir
-- sv_ark_nt_effets.lua (CS:Impulse, hook serveur « ArkNT_ChuteMuette »)
hook.Add("EntityEmitSound", "ArkNT_ChuteMuette", function(t)
    local e = t.Entity
    if IsValid(e) and e:IsPlayer() and e.GetNW2Float and e:GetNW2Float("ArkNT_ChuteMuette", 0) > CurTime() then
        local s = tostring(t.SoundName or "") .. " " .. tostring(t.OriginalSoundName or "")
        if string.find(s, "pl_fallpain", 1, true) or string.find(s, "Player.FallDamage", 1, true) then return false end
        -- K1, reprise 1 : pas de RETOMBÉE (volume 1) aussi (voir sv_ark_nt_effets.lua, hook du même nom)
        if string.find(s, "footsteps", 1, true) and (t.Volume or 1) >= 0.9 then return false end
    end
end)

hook.Add("Think", "ArkNT_Sons", function()
    for s in pairs(sons) do
        if not s:IsValid() then
            sons[s] = nil
        else
            local voix = rawget(s, "__voix")
            if voix and #voix > 0 then Placer(s, voix) end         -- (02/10) ancres virtuelles + facteur par voie
            if voix and #voix > 0 and rawget(s, "__joue") and not rawget(s, "__fini") then
                local enCours = s:IsPlaying()
                local tFin = rawget(s, "__tFin")
                if enCours and tFin and not rawget(s, "__boucle") and CurTime() >= tFin then enCours = false end
                if not enCours and not rawget(s, "__boucle") then
                    -- son non bouclé arrivé au bout du fichier : plus jamais de ChangeVolume (MESURÉ : ChangeVolume sur un
                    -- patch terminé le RELANCE -> écho du son à la coupure nTime)
                    rawset(s, "__fini", true)
                else
                    -- volume : enveloppe x distance x panoramique (reposé seulement s'il change, patch par patch)
                    local v = s:__Volume()
                    for _, x in ipairs(voix) do
                        local vx = VolumePatch(s, x, v)
                        if math.abs(vx - (x.vPose or -1)) > 0.002 then
                            x.patch:ChangeVolume(vx, 0)
                            x.vPose = vx
                        end
                    end
                    rawset(s, "__vPose", v)
                    -- boucle sans marqueurs : relancée à la fin du fichier
                    if rawget(s, "__boucle") and not rawget(s, "__boucleNative") and not enCours then
                        for _, x in ipairs(voix) do x.patch:PlayEx(math.max(VolumePatch(s, x, v), 0.001), rawget(s, "__pitch")) end
                    end
                end
            end
        end
    end
end)

-- entity_fx.lua d'origine (branche client de Sound)
function ARK_NTC.CL_Son(self, sSound, tData)
    local sSoundPath = sSound:find("::") and sSound or ("arkaia-game::" .. sSound)
    local oSound = Son(tData.tPos or self:GetLocation(), sSoundPath, false, not tData.bNoDestroy, 0,
        tData.nVolume or 0.5, tData.nPitch or 1, tData.nMinDistance, tData.nMaxDistance, nil, true, tData.bLoop, false)
    local function ClearSoundID()
        if tData.sID and self.tSounds and self.tSounds[tData.sID] == oSound then self.tSounds[tData.sID] = nil end
    end
    local fCallback = function()
        if not tData.bLoop then tData.nTime = tData.nTime or 4 end
        if tData.nTime and tData.nTime > 0 then
            ARK_NTC.Wait(tData.nTime, function()
                if not oSound:IsValid() then return end
                oSound:FadeOut(tData.nFadeOut or 1, 0, true)
                ClearSoundID()
            end)
        end
        if tData.sID then
            self.tSounds = self.tSounds or {}
            self.tSounds[tData.sID] = oSound
        end
        if not tData.bNoAttach then
            oSound:AttachTo(self, AR.KeepWorld)          -- le son suit l'entité depuis où il est né (voir rapport)
            if tData.bLoop then
                self:Subscribe("Destroy", function()
                    if not oSound:IsValid() then return end
                    oSound:FadeOut(tData.nFadeOut or 1, 0, true)
                    ClearSoundID()
                end)
            end
        end
        if tData.nFadeIn then oSound:FadeIn(tData.nFadeIn, tData.nVolume or 0.5, tData.nStart) else oSound:Play(tData.nStart) end
    end
    if not tData.nDelay then
        fCallback()
    else
        ARK_NTC.Wait(tData.nDelay, function()
            if not oSound:IsValid() then return end
            fCallback()
        end)
    end
    return oSound
end

-- Décals (M_Decal_*) : système PCF si le décal est livré comme tel (VFX[nom du décal]),
-- sinon matériau DECALS (util.DecalEx), sinon rien ---------------------------------------

local DECAL_INFINI = 99999999999

-- sh_features.lua d'origine (branche client) : Decal(pos, rot, sDecal, tScale, nTime or 10)
-- rattaché en KeepRelative, fondu d'entrée 0,1 s (dans le PCF), disparition d'un coup à nTime.
-- CP0 = repère du décal, CP2 = (1, nTime, 0), CP3 = tScale (taille du décal d'Unreal)
local function DecalPCF(self, sDecal, tData)
    local sFullID = tData.sID and (tData.sID .. "_" .. self:GetID()) or nil
    local bParent = false
    if tData.nTime and tData.nTime <= 0 then
        tData.nTime = DECAL_INFINI
        bParent = true
    end
    local nTime = tData.nTime or 10
    local p = Particule(tData.bNoRelative and tData.tPos or V(0, 0, 0), tData.bNoRelative and tData.tAng or Rot(0, 0, 0), sDecal, false, false)
    local s = tData.tScale or V(1, 1, 1)
    if type(s) == "number" then s = V(s, s, s) end
    rawset(p, "__reglages", {Size = 1, Duration = nTime})
    rawset(p, "__cp3", V(s.X, s.Y, s.Z))
    rawset(p, "__decal", true)
    if not tData.bNoRelative then
        p:AttachTo(self, AR.KeepRelative, tData.sBone, (bParent and 0 or nil), tData.bAbsolute)
        p:SetRelativeLocation(tData.tPos or V(0, 0, 0))
        p:SetRelativeRotation(tData.tAng or Rot(0, 0, 0))
        if tData.bNoAttach then p:Detach() end
    end
    p:Activate(true)
    PoserCP0(p)
    if sFullID then ARK_NTC.Env.GM.tDecalsIDs[sFullID] = p end
    if nTime < DECAL_INFINI then
        ARK_NTC.Wait(nTime, function() if p:IsValid() then p:Destroy() end end)
    end
    return p
end

function ARK_NTC.CL_Decal(self, sDecal, tData)
    local vfx = ARK_NTC.Assets.VFX[ARK_NTC.NomAsset(sDecal)] and ARK_NTC.Resoudre("vfx", sDecal)
    local mat = not vfx and ARK_NTC.Resoudre("decal", sDecal)
    if vfx then
        DecalPCF(self, sDecal, tData)
    elseif mat and util.DecalEx then
        local pos = tData.bNoRelative and tData.tPos or (self:GetLocation() + self:GetRotation():RotateVector(tData.tPos or V(0, 0, 0)))
        local rot = tData.bNoRelative and tData.tAng or UE.Composer(self:GetRotation(), tData.tAng or Rot(0, 0, 0))
        local s = tData.tScale or V(1, 1, 1)
        local imat = Material(mat)
        if imat and not imat:IsError() then
            util.DecalEx(imat, game.GetWorld(), UE.VersSource(pos), -UE.DirVersSource(rot:GetForwardVector()), color_white, UE.U(s.Y) * 2, UE.U(s.Z) * 2)
        end
    end
    if tData.tRepeat and (tData.tRepeat.nCount > 0 or tData.tRepeat.nCount == -1) then
        ARK_NTC.Wait(tData.tRepeat.nTime, function()
            if not self:IsValid() or self.GM_bStopDecals then return end
            if tData.tRepeat.nCount ~= -1 then tData.tRepeat.nCount = tData.tRepeat.nCount - 1 end
            self:Decal(sDecal, tData)
        end)
    end
end

-- Messages d'effets du serveur (entity_fx.lua) ----------------------------------------------

R.InternesCL["Entity_FX::Sound"] = function(self, sSound, tData)
    if not Valide(self) then return end
    tData = tData or {}
    if tData.nDelay and tData.nDelay > 0 then
        ARK_NTC.Wait(tData.nDelay, function()
            if not Valide(self) then return end
            self:Sound(sSound, tData)
        end)
        return
    end
    self:Sound(sSound, tData)
end
R.InternesCL["Entity_FX::StopSound"] = function(self, sID, nTime)
    if not Valide(self) then return end
    self:StopSound(sID, nTime)
end
R.InternesCL["Entity_FX::Particle"] = function(self, sParticle, tData)
    if not Valide(self) then return end
    tData = tData or {}
    if tData.nDelay and tData.nDelay > 0 then
        ARK_NTC.Wait(tData.nDelay, function()
            if not Valide(self) then return end
            self:Particle(sParticle, tData)
        end)
        return
    end
    self:Particle(sParticle, tData)
end
R.InternesCL["Entity_FX::StopParticle"] = function(self, sID, tData)
    if not Valide(self) then return end
    self:StopParticle(sID, tData or {})
end
R.InternesCL["CharacterSimple::Decal"] = function(self, sDecal, tData)
    if not Valide(self) then return end
    self:Decal(sDecal, tData or {})
end

-- Visuels des AOIHitBox (ProcessAOICreatePayload d'origine, sans les traces) ----------------

local aoi = {}                 -- nID -> {prop, particule, son, vel, grav}

local function CreerAOI(p)
    if type(p) ~= "table" or not p.nID or aoi[p.nID] then return end
    local prop = ARK_NTC.NouvelActeur(K.Prop, V(0, 0, 0), Rot(0, 0, 0), ARK_NTC.IdLocal())
    prop:SetVisibility(false)
    local attache = (not p.vWorldPos) and ((Valide(p.eAttachEntity) and p.eAttachEntity) or p.eOwnerEntity) or nil
    local vEchelle = p.sShape == "sphere" and V((p.nRadius or 60) / 50, (p.nRadius or 60) / 50, (p.nRadius or 60) / 50) or (p.tSize or V(60, 60, 60)) / 50
    if Valide(attache) then
        prop:AttachTo(attache, AR.KeepRelative, (p.sBone ~= "" and p.sBone) or "", 0)
        prop:SetScale(vEchelle)
        prop:SetRelativeLocation(p.tPos or V(0, 0, 0))
        prop:SetRelativeRotation(p.tRot or Rot(0, 0, 0))
    else
        prop:SetScale(vEchelle)
        prop:SetLocation(p.vWorldPos or p.tPos or V(0, 0, 0))
        prop:SetRotation(p.tRot or Rot(0, 0, 0))
    end
    if p.bNoAttach and Valide(attache) then prop:Detach() end
    local d = {prop = prop, grav = 0}
    if p.tVel or p.nAimSpeed then
        if not prop:GetAttachedTo() and p.tLaunchRot then prop:SetRotation(p.tLaunchRot) end
        -- SetGravityScale d'origine = SetMassScale + SetEnableGravity : gravité du monde si l'échelle est non nulle
        d.grav = ((p.nGrav or 0) ~= 0) and C.GRAVITE_UE or 0
        if p.tVel then
            local vVel = p.tVel
            ARK_NTC.OnNextTick(function() if prop:IsValid() and not prop:GetAttachedTo() then d.vel = vVel end end)
        end
    end
    if p.tParticle and p.tParticle.sPath then d.particule = prop:Particle(p.tParticle.sPath, table.Copy(p.tParticle.tData or {})) end
    if p.tSound and p.tSound.sPath then d.son = prop:Sound(p.tSound.sPath, table.Copy(p.tSound.tData or {})) end
    aoi[p.nID] = d
end

R.InternesCL["GM::AOIHitBox::Create"] = CreerAOI
R.InternesCL["GM::AOIHitBox::CreateBatch"] = function(l)
    for _, p in ipairs(l or {}) do CreerAOI(p) end
end
R.InternesCL["GM::AOIHitBox::Particle"] = function(nID, sPath, tPData, vPos)
    local d = aoi[nID]
    if not d or not d.prop:IsValid() then return end
    tPData = tPData or {}
    if not tPData.tPos then
        tPData.tPos = vPos or d.prop:GetLocation()
        tPData.bNoRelative = true
    end
    d.prop:Particle(sPath, tPData)
end
R.InternesCL["GM::AOIHitBox::StopParticle"] = function(nID, sID, tData)
    local d = aoi[nID]
    if d and d.prop:IsValid() then d.prop:StopParticle(sID, tData or {}) end
end
R.InternesCL["GM::AOIHitBox::Sound"] = function(nID, sPath, tSData, vPos)
    local d = aoi[nID]
    if not d or not d.prop:IsValid() then return end
    if vPos and not d.prop:GetAttachedTo() then rawset(d.prop, "__pos", vPos) end
    d.prop:Sound(sPath, tSData or {})
end
R.InternesCL["GM::AOIHitBox::ImpulseSync"] = function(nID, vVelocity, rRotation, vPos)
    local d = aoi[nID]
    if not d or not d.prop:IsValid() then return end
    if d.prop:GetAttachedTo() then return end
    if vPos then rawset(d.prop, "__pos", vPos) end
    if rRotation then rawset(d.prop, "__rot", rRotation) end
    d.vel = vVelocity
end
R.InternesCL["GM::AOIHitBox::Detach"] = function(nID, vPos, rRot)
    local d = aoi[nID]
    if not d or not d.prop:IsValid() then return end
    d.prop:Detach()
    if vPos then rawset(d.prop, "__pos", vPos) end
    if rRot then rawset(d.prop, "__rot", rRot) end
end
R.InternesCL["GM::AOIHitBox::TranslateTo"] = function(nID, vPos, nTime, nWait)
    local d = aoi[nID]
    if not d or not d.prop:IsValid() then return end
    if d.prop:GetAttachedTo() then d.prop:Detach() end
    d.vel = nil
    d.prop:TranslateTo(vPos, nTime, nWait)
end
R.InternesCL["GM::AOIHitBox::RotateTo"] = function(nID, rRot, nTime, nWait)
    local d = aoi[nID]
    if d and d.prop:IsValid() then d.prop:RotateTo(rRot, nTime, nWait) end
end
R.InternesCL["GM::AOIHitBox::Destroy"] = function(nID)
    local d = aoi[nID]
    if not d then return end
    if d.prop:IsValid() then d.prop:Destroy() end
    if d.particule and d.particule.IsValid and d.particule:IsValid() then d.particule:Destroy() end
    aoi[nID] = nil
end

hook.Add("Think", "ArkNT_AOI", function()
    local dt = FrameTime()
    for nID, d in pairs(aoi) do
        local prop = d.prop
        if not prop:IsValid() then
            aoi[nID] = nil
        elseif d.vel and not prop:GetAttachedTo() and not rawget(prop, "__interpPos") then
            if d.grav ~= 0 then d.vel = d.vel - V(0, 0, d.grav * dt) end
            rawset(prop, "__pos", rawget(prop, "__pos") + d.vel * dt)
        end
    end
    -- hitbox pilotées par ce joueur, 20 Hz (réplication de nanos) au plus (D2, 03/10 : envoyé à CHAQUE image, les rochers de
    -- Doton_05 font TranslateTo à chaque Tick -> 3 hitbox x ~300 i/s = ~900 messages / s ; le serveur jette tout au-delà de
    -- 90 / s (sh_ark_nt_reseau Debit) : relances, visées (Execute) et lancers suivants PERDUS, VU en jeu banc ;
    -- 3 x 20 + lacet 20 = 80 / s < 90)
    if CurTime() >= autoEnvoi then
        autoEnvoi = CurTime() + 1 / 20
        for hb in pairs(aEnvoyer) do
            if hb:IsValid() then R.EnvoyerServeur("__auto", hb:GetID(), hb:GetLocation(), hb:GetRotation()) end
        end
        aEnvoyer = {}
    end
    -- lacet du perso local
    local ply = LocalPlayer()
    if IsValid(ply) then
        if not ply:GetNW2Bool("ArkNT_LacetFixe", false) then
            ARK_NTC.LacetLocal = nil
            lacetEnvoye = nil
        elseif ARK_NTC.LacetLocal and ARK_NTC.LacetLocal ~= lacetEnvoye and CurTime() >= lacetEnvoi then
            lacetEnvoi = CurTime() + 0.05
            lacetEnvoye = ARK_NTC.LacetLocal
            R.EnvoyerServeur("__lacet", ARK_NTC.LacetLocal)
        end
    end
end)

-- Instances de Skill répliquées (BaseSkill:SetSkill : Spawn -> CallRemote("Execute", self:Execute())) --

R.InternesCL["__skill+"] = function(id, sClasse, eOwner)
    if type(id) ~= "number" or CL.Instances[id] then return end
    local cls = CL.Registre[sClasse]
    local BS = ARK_NTC.Env.BaseSkill
    if not cls or not BS then return end
    -- (21/10) repli du préchargement : jutsu hors kit -> le reste de sa nature (cl_ark_nt_prechargement.lua)
    if ARK_NTC.PrechargerNatureDe then ARK_NTC.PrechargerNatureDe(sClasse) end
    local obj = CL.Instancier(cls, id)
    Protege(obj.Constructor, obj, ARK_NTC.LP(), eOwner, BS.Get(sClasse), 1)
    CL.Declencher(obj, "Spawn")
end

R.InternesCL["__skill-"] = function(id)
    local obj = CL.Instances[id]
    if obj and obj:IsValid() then obj:Destroy() end
end

