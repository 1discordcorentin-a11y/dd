-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/cam/cl_ark_corps_pp.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LE CORPS EN PREMIERE PERSONNE.
--
-- En vue a la premiere personne, le moteur ne dessine pas le joueur local, et nos armes cachent toutes leur modele
-- de vue : on ne voyait ni ses mains, ni ses jambes, ni ses jutsu. Ici, la vue normale (ArkCam_CalcView, seul
-- CalcView de la vue de jeu : deux hooks qui rendent une vue se disputent, voir cl_ark_camera.lua) dessine le corps :
--   * la camera se pose a ses yeux : elle suit l'os de la tete, donc ses animations (accroupi, assis, jutsu), lissee
--     pour ne pas trembler, avancee quand on regarde ses pieds (le cou reste derriere l'objectif), jamais dans un mur ;
--   * la tete est repliee sur son os (echelle 0, vue locale seulement) : elle et tout ce qui y est fusionne (tete du
--     personnage, cheveux, voiles d'yeux) ne masquent plus la vue ;
--   * ce qui est porte sur la tete sans y etre fusionne (masques, chapeaux : ark_accessories) n'est pas dessine,
--     son ombre non plus, les modeles de vue des armes non plus (le corps tient l'arme).
-- Les outils de construction gardent la vue classique. Interrupteur client : ark_corps_pp (1 par defaut).
--
-- API : ARK_CORPS_PP.Appliquer(ply, view) -> bool (appele par la camera), .Actif() -> bool (le corps est dessine
-- a la premiere personne cette image), .OsTete(ply, os) -> bool (os de la tete ou un de ses enfants),
-- .Forcer[nom] = function(ply) -> bool (un module impose la premiere personne, ex. un geste sur son propre corps).

ARK_CORPS_PP = ARK_CORPS_PP or {}
local C = ARK_CORPS_PP
C.Forcer = C.Forcer or {}

local cv = CreateClientConVar("ark_corps_pp", "1", true, false, "Voir son corps a la premiere personne", 0, 1)

local TETE = "ValveBiped.Bip01_Head1"
local ZERO, UN = Vector(0, 0, 0), Vector(1, 1, 1)
-- l'oeil par rapport a l'articulation de la tete : un peu au-dessus, un peu devant. Regarder vers le bas penche la
-- tete en avant (on voit ses pieds par-dessus son torse, pas l'interieur du col) : l'oeil avance et descend, a partir
-- de BAS_DEBUT degres et sur BAS_PLAGE degres. Mesure au banc (13/11) : avancer de 12 sortait le torse du champ ; a 6,
-- le torse se voit des 70 degres et le col reste hors champ ; en dessous de 4 on voit l'interieur du col.
local OEIL_HAUT, OEIL_AVANT, OEIL_AVANT_BAS, OEIL_DESCEND = 3, 3.5, 6, 1.5
local BAS_DEBUT, BAS_PLAGE = 45, 40
-- au-dela, la pose est trop loin des yeux du moteur (roulade, pose couchee) : vue classique
local ECART_MAX = 40
-- les armes qui gardent leurs mains de vue
local VUE_CLASSIQUE = { gmod_tool = true, gmod_camera = true, weapon_physgun = true, weapon_physcannon = true }

local etat = { image = -10, ply = NULL, os = nil, avant = nil, replie = false, off = Vector(), init = false }
local trait = { mins = Vector(-3, -3, -3), maxs = Vector(3, 3, 3), mask = MASK_SOLID }
local CIBLE = Vector()

-- ── l'os de la tete, par modele ─────────────────────────────────────────
local osTete = {}
local function OsTeteDe(ply)
    local mdl = ply:GetModel() or ""
    local b = osTete[mdl]
    if b == nil then
        b = ply:LookupBone(TETE) or false
        osTete[mdl] = b
    end
    return b or nil
end

-- un os est-il la tete ou un de ses enfants ? (cache par modele)
local enfants = {}
function C.OsTete(ply, os)
    if not IsValid(ply) or not os then return false end
    local mdl = ply:GetModel() or ""
    local t = enfants[mdl]
    if not t then t = {} enfants[mdl] = t end
    local r = t[os]
    if r == nil then
        local tete = OsTeteDe(ply)
        r = false
        local b, garde = os, 0
        while b and b >= 0 and garde < 64 do
            if b == tete then r = true break end
            b = ply:GetBoneParent(b)
            garde = garde + 1
        end
        t[os] = r
    end
    return r
end

-- ── replier la tete / la rendre ─────────────────────────────────────────
local function Rendre()
    local ply, os = etat.ply, etat.os
    if etat.replie and IsValid(ply) and os then
        ply:ManipulateBoneScale(os, etat.avant or UN)
        ply:DrawShadow(true)
    end
    etat.replie, etat.ply, etat.os, etat.avant = false, NULL, nil, nil
end

local function Replier(ply, os)
    if etat.ply ~= ply or etat.os ~= os then
        Rendre()
        etat.ply, etat.os = ply, os
        etat.avant = ply:GetManipulateBoneScale(os)
        ply:DrawShadow(false)
    end
    -- le serveur peut renvoyer ses reglages d'os a tout moment : on retient sa valeur (a rendre) et on replie
    local s = ply:GetManipulateBoneScale(os)
    if s.x ~= 0 or s.y ~= 0 or s.z ~= 0 then
        if etat.replie then etat.avant = s end
        ply:ManipulateBoneScale(os, ZERO)
    end
    etat.replie = true
end

function C.Actif()
    return etat.replie and FrameNumber() - etat.image <= 1
end

function C.Force(ply)
    if next(C.Forcer) == nil then return false end
    for _, f in pairs(C.Forcer) do
        if f(ply) then return true end
    end
    return false
end

-- Un corps proxy d'animation (kits Ermite, Kuchiyose, Minato, Trame, AA) joue a la place du joueur : sa pose n'est
-- pas celle du joueur et sa tete n'est pas repliee. Vue classique le temps de la technique.
local KITS = { "ARK_ERMITE", "ARK_KUCHI", "ARK_MINATO", "ARK_MATATABI" }
local function ProxyActif(ply)
    for i = 1, #KITS do
        local E = _G[KITS[i]]
        if E and E.CorpsVisible and E.CorpsVisible(ply) then return true end
    end
    local p = ply.ArkAA_Proxy
    return p ~= nil and p.map ~= nil and p.map ~= false
end

local function Autorise(ply)
    if not cv:GetBool() and not C.Force(ply) then return false end
    if not ply:Alive() or ply:InVehicle() or ply:GetObserverMode() ~= OBS_MODE_NONE or ply:GetNoDraw() then return false end
    local w = ply:GetActiveWeapon()
    if IsValid(w) and (VUE_CLASSIQUE[w:GetClass()] or not w:IsScripted()) then return false end
    if ProxyActif(ply) then return false end
    return true
end

--- La camera a la premiere personne : pose l'oeil, dessine le corps. Rend false (vue inchangee) quand ce n'est pas
--- possible ; la tete est alors rendue a l'image suivante.
function C.Appliquer(ply, view)
    if not Autorise(ply) then return false end
    local os = OsTeteDe(ply)
    if not os then return false end
    -- replie AVANT de calculer les os : le cache de cette image part deja tete repliee (l'echelle ne bouge pas
    -- la position de l'articulation)
    Replier(ply, os)
    ply:SetupBones()
    local m = ply:GetBoneMatrix(os)
    if not m then Rendre() return false end
    local tete = m:GetTranslation()
    local ech = ply:GetModelScale() or 1
    local ang = view.angles
    local y = math.rad(ang.y)
    local bas = math.Clamp((ang.p - BAS_DEBUT) / BAS_PLAGE, 0, 1)
    bas = bas * bas * (3 - 2 * bas)
    local av = (OEIL_AVANT + OEIL_AVANT_BAS * bas) * ech
    CIBLE.x = tete.x + math.cos(y) * av
    CIBLE.y = tete.y + math.sin(y) * av
    CIBLE.z = tete.z + (OEIL_HAUT - OEIL_DESCEND * bas) * ech
    local oeil = ply:EyePos()
    if CIBLE:DistToSqr(oeil) > ECART_MAX * ECART_MAX then Rendre() return false end
    -- lisse par rapport a l'origine du joueur (predite, sans a-coups) : la tete qui balance a la course ne secoue
    -- pas la vue, et un deplacement rapide ne la laisse pas en arriere
    local o = ply:GetPos()
    local ox, oy, oz = CIBLE.x - o.x, CIBLE.y - o.y, CIBLE.z - o.z
    local off = etat.off
    local dt = math.min(FrameTime(), 0.1)
    if not etat.init or FrameNumber() - etat.image > 2 then
        off.x, off.y, off.z = ox, oy, oz
        etat.init = true
    else
        local k = 1 - math.exp(-dt * 18)
        off.x, off.y, off.z = off.x + (ox - off.x) * k, off.y + (oy - off.y) * k, off.z + (oz - off.z) * k
    end
    CIBLE.x, CIBLE.y, CIBLE.z = o.x + off.x, o.y + off.y, o.z + off.z
    -- jamais dans un mur : on part des yeux du moteur, qui sont toujours hors du decor
    trait.start, trait.endpos, trait.filter = oeil, CIBLE, ply
    -- (sans obstacle, HitPos vaut le point vise)
    view.origin = util.TraceHull(trait).HitPos
    view.drawviewer = true
    view.znear = 2
    etat.image = FrameNumber()
    return true
end

-- la tete revient des que la vue n'est plus a la premiere personne (troisieme personne, mort, vehicule...)
hook.Add("Think", "ArkCorpsPP_Rendre", function()
    if etat.replie and FrameNumber() - etat.image > 1 then Rendre() end
end)

-- le corps tient l'arme : pas de mains de vue par-dessus
hook.Add("PreDrawViewModel", "ArkCorpsPP", function()
    if C.Actif() then return true end
end)
hook.Add("PreDrawPlayerHands", "ArkCorpsPP", function()
    if C.Actif() then return true end
end)

