-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_nv2/cl_prechauffe.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- NATURES V2 : PRECHAUFFE et PRECHARGEMENT, cote client (voir sv_prechauffe.lua).
--
-- PRECHAUFFE (04/12) : le serveur previent au debut des signes ; on charge alors, quelques millisecondes par image, les
-- matieres et modeles que la technique lit a son premier lancer (cl_prechauffe_liste.lua, tiree du banc).
--
-- PRECHARGEMENT (06/12, Slayn : « faisons un prechargement pour tout… il faut de la fluidite ») : peu apres l'arrivee en
-- jeu, on fait de la meme facon, pour TOUTES les techniques, ce que leur 1er lancer faisait la 1re fois
-- (cl_prechargement_liste.lua, releve au banc). Releve des fichiers ouverts par le moteur (-log_opened_files) : presque
-- tout est deja lu a la connexion ; ce qui coutait 100 a 450 ms au 1er lancer, c'etait la 1re CREATION des PCF et le
-- 1er DESSIN (envoi des textures a la carte graphique, shaders). Donc : chaque matiere est dessinee une fois, chaque
-- modele aussi, chaque PCF est cree puis dessine 3 images, tout derriere un plan de coupe : rien a l'ecran. Le rendu des
-- techniques ne change pas.
--   · mode 2 : tout le monde ; mode 1 : les comptes de la liste blanche (les seuls a lancer la V2) ;
--   · ark_nv2_prechargement 0 (serveur, replique, lu au depart) le coupe pour tous ; ark_nv2_prechargement_perso 0
--     (client, archive) pour soi.

local N = ARK_NV2
local LISTE = include("ark_nv2/cl_prechauffe_liste.lua") or {}
local PLUS = include("ark_nv2/cl_prechargement_liste.lua") or {}
-- 08/12 (Slayn, freeze au lancer du Miroir) : releve STATIQUE des Material() et tables Mat() du code V2 contre les deux listes
-- (generees, pas editees ici). Seules 2 matieres publiees que le code dessine manquaient : la couronne cyan du Miroir (branche
-- cyan > 0, jamais jouee au banc) et roche_main des rochers du Hiden Doton (SetSubMaterial, cl_hiden.lua). Ajoutees au
-- prechargement d'arrivee comme les autres (dessinees une fois, invisibles).
for cle, l in pairs({
    nv2_suiton_miroir = { "slayn/arkaia/arkaia_storm/suiton_miroir/arkaia_storm_suiton_miroir_couronne" },
    nv2_doton_hiden_prison = { "slayn/arkaia/arkaia_doton/rt/roche_main" },
}) do
    if not istable(PLUS[cle]) then PLUS[cle] = {} end
    if not istable(PLUS[cle].mat) then PLUS[cle].mat = {} end
    for _, m in ipairs(l) do table.insert(PLUS[cle].mat, m) end
end
local FAIT = {}             -- assets deja charges ("mat" .. chemin, "mdl" .. chemin)
local FAIT_FN = {}          -- travail d'un kit deja lance (une fois par technique)
local FILE = {}
local GARDE = {}            -- garde les matieres chargees (pas de dechargement entre les signes et l'effet)
local A_DESSINER = {}       -- modeles (entites) et matieres a dessiner une fois, invisibles
local A_RENDRE = {}         -- PCF crees pour le prechargement : { effet, rendus }
local BUDGET = 0.003        -- s par image : plusieurs elements legers par image, un lourd a la fois
local RENDUS_PCF = 3        -- un PCF est dessine 3 images (ses enfants et emetteurs ont demarre), puis detruit
local DELAI = 5             -- s apres l'arrivee en jeu avant le prechargement

local CV_SV = CreateConVar("ark_nv2_prechargement", "1", FCVAR_REPLICATED,
    "Natures V2 : prechargement des techniques a l'arrivee en jeu (0 = coupe pour tous).", 0, 1)
local CV_PERSO = CreateClientConVar("ark_nv2_prechargement_perso", "1", true, false,
    "Natures V2 : 0 = ne pas precharger les techniques a l'arrivee en jeu (moins de memoire, a-coups au 1er lancer).", 0, 1)

-- 05/12 : util.PrecacheModel ne charge pas les maillages : le premier dessin d'un modele (dragon du Kirin, maillages des
-- gerbes Storm dessines par les PCF) coutait 67 a 279 ms. On le dessine une fois, derriere un plan de coupe qui ne
-- laisse rien passer : rien a l'ecran, mais maillages et textures sont charges.
-- 06/12 : idem pour une matiere (un petit carre) : le moteur avait deja lu ses fichiers a la connexion, mais l'envoi de
-- la texture a la carte graphique et la preparation du shader se faisaient au 1er dessin, en plein effet.
local function Plan(on)
    if on then
        local av = render.EnableClipping(true)
        render.PushCustomClipPlane(Vector(0, 0, 1), 1e7)
        return av
    end
end
local function Dessiner(profondeur, ciel, ciel3d)
    if profondeur or ciel3d or (ciel and render.GetRenderTarget()) then return end
    local t0 = SysTime()
    local av = Plan(true)
    local pos, ang = EyePos(), EyeAngles()
    local devant = pos + ang:Forward() * 32
    while A_DESSINER[1] do
        local c = table.remove(A_DESSINER, 1)
        if isstring(c) then
            local m = GARDE[c]
            if m and not m:IsError() then
                render.SetMaterial(m)
                render.DrawQuadEasy(devant, -ang:Forward(), 4, 4, color_white, 0)
            end
        elseif IsValid(c) then
            c:SetPos(pos)
            c:DrawModel()
            c:Remove()
        end
        if SysTime() - t0 > BUDGET then break end
    end
    render.PopCustomClipPlane()
    render.EnableClipping(av)
    if not A_DESSINER[1] then hook.Remove("PostDrawOpaqueRenderables", "ArkNV2_Prechauffe") end
end

-- 06/12 : un PCF cree pour le prechargement n'est jamais dessine par le moteur (SetShouldDraw false) ; on l'appelle
-- nous-memes, derriere le meme plan de coupe, pendant RENDUS_PCF images, puis on le detruit.
local function RendrePCF(profondeur, ciel, ciel3d)
    if profondeur or ciel or ciel3d then return end
    local av = Plan(true)
    for i = #A_RENDRE, 1, -1 do
        local r = A_RENDRE[i]
        if IsValid(r[1]) then r[1]:Render() end
        r[2] = r[2] + 1
        if r[2] >= RENDUS_PCF or not IsValid(r[1]) then
            if IsValid(r[1]) then r[1]:StopEmissionAndDestroyImmediately() end
            table.remove(A_RENDRE, i)
        end
    end
    render.PopCustomClipPlane()
    render.EnableClipping(av)
    if not A_RENDRE[1] then hook.Remove("PostDrawTranslucentRenderables", "ArkNV2_PrechauffePCF") end
end

local ETAT = { faits = 0, debut = nil, fin = nil, pire = 0 }
local function Un(e)
    local g = e[1]
    if g == "mat" or g == "mdl" or g == "pcf" then
        local k = g .. e[2]
        if FAIT[k] then return end          -- deja charge (une autre technique, ou deja passe par la prechauffe)
        FAIT[k] = true
        ETAT.faits = ETAT.faits + 1
    elseif g == "fn" then
        if e.fait then return end
        e.fait = true
    end
    if g == "mdl" then
        util.PrecacheModel(e[2])
        local c = ClientsideModel(e[2], RENDERGROUP_OPAQUE)
        if IsValid(c) then
            c:SetNoDraw(true)
            A_DESSINER[#A_DESSINER + 1] = c
            hook.Add("PostDrawOpaqueRenderables", "ArkNV2_Prechauffe", Dessiner)
        end
    elseif g == "fn" then
        local ok, err = pcall(e[2])
        if not ok then ErrorNoHalt("[Natures V2] prechauffe : " .. tostring(err) .. "\n")
        elseif type(err) == "thread" then table.insert(FILE, 1, { "co", err }) end   -- 05/12 : travail long en tranches
    elseif g == "co" then
        -- 06/12 : reprise EN TETE de file (derriere un prechargement, le dragon arriverait avant la fin des tranches)
        if coroutine.status(e[2]) == "dead" then return end                            -- deja fini par son proprietaire
        local ok, err = coroutine.resume(e[2])
        if not ok then ErrorNoHalt("[Natures V2] prechauffe : " .. tostring(err) .. "\n")
        elseif coroutine.status(e[2]) ~= "dead" then table.insert(FILE, 1, e) end
    elseif g == "pcf" then
        local ang = EyeAngles()
        local ok, fx = pcall(CreateParticleSystemNoEntity, e[2], EyePos() + ang:Forward() * 64, Angle(0, ang.y, 0))
        if ok and IsValid(fx) then
            fx:SetShouldDraw(false)
            A_RENDRE[#A_RENDRE + 1] = { fx, 0 }
            hook.Add("PostDrawTranslucentRenderables", "ArkNV2_PrechauffePCF", RendrePCF)
        end
        return true                         -- lourd : un seul PCF par image (son 1er rendu a lieu a l'image suivante)
    else
        GARDE[e[2]] = Material(e[2])
        A_DESSINER[#A_DESSINER + 1] = e[2]
        hook.Add("PostDrawOpaqueRenderables", "ArkNV2_Prechauffe", Dessiner)
    end
end

local function Suivant()
    local t0 = SysTime()
    repeat
        local e = table.remove(FILE, 1)
        if not e then
            hook.Remove("Think", "ArkNV2_Prechauffe")
            if ETAT.debut and not ETAT.fin then ETAT.fin = SysTime() end
            return
        end
        if Un(e) then break end
    until SysTime() - t0 > BUDGET
    local d = SysTime() - t0
    if d > ETAT.pire then ETAT.pire = d end
end

-- Un kit peut ajouter un travail a faire pendant les signes : ARK_NV2_PRECHAUFFE_FN[cle] = function() ... end
-- S'il rend une coroutine, elle est reprise a chaque image dans le budget jusqu'a sa fin (travail long en tranches).
ARK_NV2_PRECHAUFFE_FN = ARK_NV2_PRECHAUFFE_FN or {}
-- 08/12 : un kit peut ajouter au prechargement d'arrivee ce que le releve au banc ne voit pas (ex. variante lointaine d'un PCF) :
-- ARK_NV2_PRECHARGEMENT_PLUS[cle] = { mat = {...}, mdl = {...}, pcf = {...} } (lu a l'appel, l'ordre de chargement des fichiers ne compte pas)
ARK_NV2_PRECHARGEMENT_PLUS = ARK_NV2_PRECHARGEMENT_PLUS or {}

--- Elements a charger pour `cle` : liste de la prechauffe, plus (prechargement) ce que dessinent ses PCF.
local function Elements(cle, plus)
    local t = {}
    for i = 1, plus and 3 or 1 do
        local l = (i == 1 and LISTE or i == 2 and PLUS or ARK_NV2_PRECHARGEMENT_PLUS)[cle]       -- (pas d'ipairs sur { LISTE[cle], PLUS[cle] } : il s'arrete au 1er nil)
        if istable(l) then
            for _, m in ipairs(l.mat or {}) do t[#t + 1] = { "mat", m } end
            for _, m in ipairs(l.mdl or {}) do t[#t + 1] = { "mdl", m } end
            for _, m in ipairs(l.pcf or {}) do t[#t + 1] = { "pcf", m } end
        end
    end
    -- le travail du kit n'est lance qu'une fois ; s'il attend encore dans la file, on le remet en tete (meme element :
    -- la 2e copie est sautee)
    local fn = ARK_NV2_PRECHAUFFE_FN[cle]
    if isfunction(fn) then
        local e = FAIT_FN[cle]
        if not e then
            e = { "fn", fn }
            FAIT_FN[cle] = e
            t[#t + 1] = e
        elseif not e.fait then
            t[#t + 1] = e
        end
    end
    return t
end

-- Signes d'une technique : ses elements passent EN TETE de la file (avant le reste d'un prechargement en cours) ; ce
-- qui est deja charge est saute sans rien couter.
net.Receive("ArkNV2_Prechauffe", function()
    local t = Elements(net.ReadString(), false)
    for i = #t, 1, -1 do table.insert(FILE, 1, t[i]) end
    if FILE[1] then hook.Add("Think", "ArkNV2_Prechauffe", Suivant) end
end)

--- Prechargement de toutes les techniques (une fois par session). Rend true s'il demarre.
function N.Precharger(pourquoi)
    if ETAT.debut or not CV_SV:GetBool() or not CV_PERSO:GetBool() then return false end
    -- Clients 32 bits : leur memoire est deja au bord (ecrans de chargement, crashs « out of memory ») ; tout charger
    -- d'avance la ferait monter d'un coup. Ils gardent la prechauffe aux signes, comme cl_precharge_combat (23/11).
    if jit and jit.arch ~= "x64" then return false end
    local cles, vu = {}, {}
    for _, src in ipairs({ LISTE, PLUS, ARK_NV2_PRECHAUFFE_FN, ARK_NV2_PRECHARGEMENT_PLUS }) do
        for cle in pairs(src) do
            if not vu[cle] then vu[cle] = true cles[#cles + 1] = cle end
        end
    end
    table.sort(cles)
    -- matieres d'abord (les modeles trouvent ensuite leurs textures chargees), puis modeles, PCF, travaux des kits
    local rang, t = { mat = 1, mdl = 2, pcf = 3, fn = 4 }, {}
    for _, cle in ipairs(cles) do
        for _, e in ipairs(Elements(cle, true)) do
            e.n = #t
            t[#t + 1] = e
        end
    end
    table.sort(t, function(a, b)
        if rang[a[1]] ~= rang[b[1]] then return rang[a[1]] < rang[b[1]] end
        return a.n < b.n
    end)
    local a_faire = {}
    for _, e in ipairs(t) do
        FILE[#FILE + 1] = e
        if e[1] ~= "fn" and not FAIT[e[1] .. e[2]] then a_faire[e[1] .. e[2]] = true end
    end
    ETAT.debut, ETAT.pourquoi, ETAT.total, ETAT.faits0 = SysTime(), pourquoi, table.Count(a_faire), ETAT.faits
    hook.Add("Think", "ArkNV2_Prechauffe", Suivant)
    return true
end

--- Etat du prechargement (banc, console) : assets charges / a charger, duree, pire tranche d'image.
function N.PrechargementEtat()
    if not ETAT.debut then return "pas commence" end
    return string.format("%s : %d/%d assets, file %d, %s, pire tranche %.0f ms", tostring(ETAT.pourquoi),
        ETAT.faits - ETAT.faits0, ETAT.total, #FILE,
        ETAT.fin and string.format("fini en %.1f s", ETAT.fin - ETAT.debut) or "en cours", ETAT.pire * 1000)
end

-- Mode 2 : tout le monde, peu apres l'arrivee en jeu. Mode 1 : cl_liste_blanche.lua appelle N.Precharger a la
-- confirmation de la liste blanche.
if N.MODE == 2 then
    hook.Add("InitPostEntity", "ArkNV2_Prechargement", function()
        timer.Simple(DELAI, function() N.Precharger("arrivee") end)
    end)
end
N.PRECHARGEMENT_DELAI = DELAI

