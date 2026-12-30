-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_silhouette.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- SILHOUETTE DU PERSONNAGE (26/11/2026) : sept curseurs de -10 à +10, choisis à
-- la création (étape « Corps ») et chez le chirurgien — corpulence, ventre,
-- carrure, bras, hanches, jambes, poitrine. 0 partout = la tenue telle quelle.
--
-- POURQUOI DES ÉCHELLES D'OS, PAS DES BODYGROUPS NI DES FLEX (banc du 26/11,
-- Documents/Arkaia Project/Morphologie/RAPPORT.md). Une échelle d'os posée en
-- travers de l'os donne, en skinning linéaire, EXACTEMENT le gonflement d'une
-- coupe de mesh pondérée par os : aucune tenue à refaire, zéro octet de plus dans
-- les articles, valable pour toutes les tenues d'un coup ; tête, cheveux, mains et
-- pieds restent justes. Coût moteur nul (SetupBones identique), ~1,3 µs par
-- joueur et par image en Lua. Bodygroups gros/mince : ~5 Go d'articles ; flex :
-- +1,6 ms à 40 joueurs et effacés par r_flex 0.
--
-- LE VENTRE ET LA POITRINE AVANCENT. Une échelle se fait autour de l'axe de l'os,
-- au milieu du tronc : seule, elle gonfle autant le dos que le ventre. Ces deux
-- curseurs avancent aussi l'os (ManipulateBonePosition, repère du parent) et
-- reculent d'autant l'os suivant : le pivot recule, seul l'avant pousse.
--
-- LE VENTRE SUIT UNE COURBE (27/11, retour de Slayn : ventre « hyper pointu »).
-- Chaque os de la colonne déplace sa bande de tenue presque d'un bloc ; entre deux
-- os, la surface est une rampe droite. La v2 poussait surtout Spine/Spine1 et
-- laissait le bassin et la poitrine : deux rampes = une pointe. Ici l'avancée du
-- DEVANT de chaque bande suit un arc (bassin 0,22 ; Spine 1 ; Spine1 1 ; Spine2
-- 0,45 ; Spine4 0,12 ; 3 unités au curseur +10, v2 : ~7), et
-- échelle + avance sont calculées pour que le dos ne bouge pas (profondeur
-- avant/dos de chaque bande mesurée sur quatre tenues). Le bassin, racine du
-- squelette, et Spine4, qui porte le cou et les bras, ne sont jamais décalés.
-- Spine et Spine1 reçoivent la même poussée : sur certaines tenues Spine1 n'est
-- qu'une fine bande devant le ventre, elle faisait la crête.
-- PLAFONDS (27/11, tests en jeu et hors jeu jugés par Slayn) : une tenue est faite
-- de couches (ceinture sur la robe, veste sur l'obi) portées par des os différents ;
-- dès que les os du tronc gonflent différemment, ou fortement, les couches se
-- décalent et font une étagère ou un bec (13 puis 8 unités : refusés). Plafonds
-- retenus : ventre 3 unités, corpulence au niveau de la v2 (forme sans marche).
-- Un perso vraiment gros et rond demande une forme sculptée par tenue, pas des os.
--
-- POSÉE PAR LE CLIENT, PAS PAR LE SERVEUR :
--   * les hitbox du serveur ne bougent pas : un « très mince » n'est pas plus dur
--     à toucher qu'un autre (posée par le serveur, la forte gagnait 1 à 2 unités) ;
--   * une seule valeur réseau par joueur (NWString CharacterSilhouette, au plus
--     une vingtaine de caractères), et la même fonction sert aux doubles, aux
--     ragdolls et aux aperçus.
-- Le serveur peut renvoyer ses propres réglages d'os (amputation du médical) : ils
-- écrasent les nôtres. Un contrôle toutes les 0,5 s par joueur dessiné les repose.
-- Un os replié à zéro (bras amputé, tête du corps 1re personne) n'est jamais
-- touché : il appartient à celui qui l'a replié.
--
-- Les valeurs sont celles de Morphologie/outils/silhouette_essai.py (rendus hors
-- jeu exacts) : modifier les deux ensemble.

ARK_SILHOUETTE = ARK_SILHOUETTE or {}
local S = ARK_SILHOUETTE

-- 12/12/2026 : la tete et le cou A LA SUITE. L'ordre est le format stocke : on
-- ajoute a la fin, on ne reordonne jamais. La tete grandit d'un bloc (le visage
-- est pondere sur Head1 a 99 %, ses traits sont des formes, pas des os) et tout
-- ce qui y est fusionne la suit (cheveux, bandeau) ; ce qui y est seulement pose
-- par decalage (masques, chapeaux d'ark_accessories) ne grandit pas avec elle.
S.CLES = { "corpulence", "ventre", "carrure", "bras", "hanches", "jambes", "poitrine", "tete", "cou" }
S.NOMS = { "Corpulence", "Ventre", "Carrure", "Bras", "Hanches", "Jambes", "Poitrine", "Tête", "Cou" }
-- les sept premiers champs sont toujours ecrits, les suivants seulement jusqu'au
-- dernier non nul : un code d'avant le 12/12 reste identique au caractere pres
local ANCIENS = 7
S.MIN, S.MAX = -10, 10
S.NW = "CharacterSilhouette"

local function Entier(v)
    local n = tonumber(v)
    if not n or n ~= n or n == math.huge or n == -math.huge then return 0 end
    n = math.floor(n + 0.5)
    if n < S.MIN then return S.MIN end
    if n > S.MAX then return S.MAX end
    return n
end

--- texte « c:v:e:b:h:j:p » -> { corpulence = n, ventre = n, ... } ; tout champ
--- absent, illisible ou hors bornes vaut 0 (ou la borne).
function S.Decoder(code)
    local t, i = {}, 0
    if isstring(code) and #code <= 64 then
        for morceau in string.gmatch(code .. ":", "([^:]*):") do
            i = i + 1
            local cle = S.CLES[i]
            if not cle then break end
            t[cle] = Entier(morceau)
        end
    end
    for _, cle in ipairs(S.CLES) do t[cle] = t[cle] or 0 end
    return t
end

--- table -> texte canonique ; "" quand tout vaut 0 (la colonne garde son défaut)
function S.Encoder(t)
    local parts, dernier = {}, 0
    for i, cle in ipairs(S.CLES) do
        local n = Entier(istable(t) and t[cle] or 0)
        if n ~= 0 then dernier = i end
        parts[i] = tostring(n)
    end
    if dernier == 0 then return "" end
    return table.concat(parts, ":", 1, math.max(dernier, ANCIENS))
end

--- n'importe quoi -> texte canonique (seule forme écrite en base et diffusée)
function S.Valider(code) return S.Encoder(S.Decoder(code)) end

if SERVER then return end

-- Écart d'échelle { Y, Z } de chaque os au curseur +10 et -10. X, le long de l'os,
-- n'est jamais touché : les membres ne s'allongent pas. Colonne : Y = avant,
-- Z = côté ; bassin : Z = avant, Y = côté ; membres : les deux (rayon).
-- « pos » : unités vers l'avant du corps (voir LE VENTRE ET LA POITRINE AVANCENT).
local DELTAS = {
    corpulence = {
        ["+"] = { Pelvis = { 0.26, 0.28 }, Spine = { 0.38, 0.30 }, Spine1 = { 0.38, 0.30 },
                  Spine2 = { 0.30, 0.24 }, Spine4 = { 0.16, 0.15 }, L_Clavicle = { 0.06, 0.06 },
                  R_Clavicle = { 0.06, 0.06 }, L_UpperArm = { 0.20, 0.20 }, R_UpperArm = { 0.20, 0.20 },
                  L_Forearm = { 0.10, 0.10 }, R_Forearm = { 0.10, 0.10 }, L_Thigh = { 0.22, 0.22 },
                  R_Thigh = { 0.22, 0.22 }, L_Calf = { 0.10, 0.10 }, R_Calf = { 0.10, 0.10 } },
        ["-"] = { Pelvis = { -0.135, -0.175 }, Spine = { -0.27, -0.175 }, Spine1 = { -0.256, -0.175 },
                  Spine2 = { -0.135, -0.108 }, Spine4 = { -0.054, -0.054 }, L_Clavicle = { -0.04, -0.04 },
                  R_Clavicle = { -0.04, -0.04 }, L_UpperArm = { -0.135, -0.135 }, R_UpperArm = { -0.135, -0.135 },
                  L_Forearm = { -0.067, -0.067 }, R_Forearm = { -0.067, -0.067 }, L_Thigh = { -0.148, -0.148 },
                  R_Thigh = { -0.148, -0.148 }, L_Calf = { -0.067, -0.067 }, R_Calf = { -0.067, -0.067 } },
    },
    -- ventre + : voir LE VENTRE SUIT UNE COURBE (Morphologie/outils/ventre_bandes.py, 27/11)
    ventre = {
        ["+"] = { Pelvis = { 0.022, 0.108 }, Spine = { 0.25, 0.075 }, Spine1 = { 0.252, 0.076 },
                  Spine2 = { 0.112, 0.017 }, Spine4 = { 0.072, 0.004 },
                  pos = { Spine = 1.2, Spine1 = -0.066, Spine2 = -0.732, Spine4 = -0.402 } },
        ["-"] = { Spine = { -0.22, -0.06 }, Spine1 = { -0.20, -0.06 }, pos = { Spine = -0.8, Spine2 = 0.8 } },
    },
    carrure = {
        ["+"] = { Spine2 = { 0.10, 0.32 }, Spine4 = { 0.12, 0.42 }, L_Clavicle = { 0.40, 0.40 },
                  R_Clavicle = { 0.40, 0.40 } },
        ["-"] = { Spine2 = { -0.05, -0.18 }, Spine4 = { -0.06, -0.20 }, L_Clavicle = { -0.18, -0.18 },
                  R_Clavicle = { -0.18, -0.18 } },
    },
    bras = {
        ["+"] = { L_UpperArm = { 0.48, 0.48 }, R_UpperArm = { 0.48, 0.48 }, L_Forearm = { 0.30, 0.30 },
                  R_Forearm = { 0.30, 0.30 } },
        ["-"] = { L_UpperArm = { -0.28, -0.28 }, R_UpperArm = { -0.28, -0.28 }, L_Forearm = { -0.16, -0.16 },
                  R_Forearm = { -0.16, -0.16 } },
    },
    hanches = {
        ["+"] = { Pelvis = { 0.50, 0.14 }, L_Thigh = { 0.12, 0.12 }, R_Thigh = { 0.12, 0.12 } },
        ["-"] = { Pelvis = { -0.22, -0.06 } },
    },
    jambes = {
        ["+"] = { L_Thigh = { 0.45, 0.45 }, R_Thigh = { 0.45, 0.45 }, L_Calf = { 0.28, 0.28 },
                  R_Calf = { 0.28, 0.28 } },
        ["-"] = { L_Thigh = { -0.26, -0.26 }, R_Thigh = { -0.26, -0.26 }, L_Calf = { -0.15, -0.15 },
                  R_Calf = { -0.15, -0.15 } },
    },
    poitrine = {
        ["+"] = { Spine2 = { 0.45, 0.06 }, Spine4 = { 0.18, 0.0 }, pos = { Spine2 = 1.4, Spine4 = -1.4 } },
        ["-"] = { Spine2 = { -0.18, -0.03 }, Spine4 = { -0.08, 0.0 }, pos = { Spine2 = -0.5, Spine4 = 0.5 } },
    },
    -- LA TETE (12/12) : la seule echelle des TROIS axes. Le troisieme nombre est X,
    -- le long de l'os, que les autres curseurs ne touchent jamais : une tete plus
    -- grosse doit aussi etre plus haute. Le pivot est l'articulation du cou.
    tete = {
        ["+"] = { Head1 = { 0.12, 0.12, 0.12 } },
        ["-"] = { Head1 = { -0.10, -0.10, -0.10 } },
    },
    -- LE COU (12/12) : son epaisseur seulement, jamais sa longueur.
    cou = {
        ["+"] = { Neck1 = { 0.35, 0.35 } },
        ["-"] = { Neck1 = { -0.22, -0.22 } },
    },
}

-- L'avant du corps dans le repère du PARENT de l'os (pose de référence
-- ValveBiped, Morphologie/outils/avant_local.py) : c'est le repère de
-- ManipulateBonePosition. Seuls ces trois os sont jamais déplacés.
local AVANT_LOCAL = {
    Spine  = Vector(0, 0, 1),
    Spine1 = Vector(-0.086, 0.996, 0),
    Spine2 = Vector(-0.115, 0.993, 0),
    Spine4 = Vector(-0.015, 1, 0),
}

-- 27/11 : 3,5 (avant 2,4), marge pour cumuler les curseurs ; corpulence et ventre au maximum : 1,63.
local ECH_MIN, ECH_MAX = 0.55, 3.5

-- Pièces de tissu posées sur le buste (rabat et épitoge de la robe d'avocat) : elles
-- pendent à leur propre os, que l'échelle du buste ne grossit pas. On avance cet os
-- d'autant que le tissu dessous (axe y du parent ; unités au curseur +10 puis -10).
-- Valeurs calculées sur 50 corpulences relevées en jeu (Atelier_Tenues/outils/robe_corpulence.py).
local TISSU = {
    tissu_rabat = { sens = 1, ["+"] = { corpulence = 2.3, ventre = 1.85, carrure = 0.6, hanches = 0.15, poitrine = 5.4 },
                    ["-"] = { corpulence = 1.0, carrure = 0.15, poitrine = 0.4 } },
    tissu_epav  = { sens = 1, ["+"] = { corpulence = 2.7, ventre = 0.7, carrure = 1.3, bras = 0.9, hanches = 0.7, poitrine = 2.4 },
                    ["-"] = { corpulence = 0.6 } },
    tissu_epar  = { sens = -1, ["+"] = { corpulence = 1.9, ventre = 1.7, bras = 0.8, hanches = 1.1 },
                    ["-"] = { corpulence = 0.8, ventre = 0.55, hanches = 0.15 } },
}

local ORDRE = {}
do
    local vus = {}
    for _, cote in pairs(DELTAS) do
        for _, t in pairs(cote) do
            for nom, d in pairs(t) do
                if nom ~= "pos" and not vus[nom] then vus[nom] = true ORDRE[#ORDRE + 1] = nom end
                -- un os seulement décalé doit aussi être posé (et remis à zéro)
                if nom == "pos" then
                    for o2 in pairs(d) do
                        if not vus[o2] then vus[o2] = true ORDRE[#ORDRE + 1] = o2 end
                    end
                end
            end
        end
    end
    table.sort(ORDRE)
end
local NB = #ORDRE

-- Témoins du contrôle : le tronc (échelle et position) et les deux bras (le
-- médical replie les bras, le tronc jamais).
local T_TRONC, T_BRAS_G, T_BRAS_D, T_SPINE
for k, nom in ipairs(ORDRE) do
    if nom == "Spine1" then T_TRONC = k
    elseif nom == "L_UpperArm" then T_BRAS_G = k
    elseif nom == "R_UpperArm" then T_BRAS_D = k
    elseif nom == "Spine" then T_SPINE = k end
end

-- Un code -> { ech[k] = Vector, pos[k] = Vector | false } : calculé une fois par
-- code distinct (un par silhouette différente en vue), jamais par image.
local COMPIL, nCompil = {}, 0
local function Compiler(code)
    local c = COMPIL[code]
    if c then return c end
    local v = S.Decoder(code)
    local ex, ey, ez, dp = {}, {}, {}, {}
    for _, cle in ipairs(S.CLES) do
        local n = v[cle]
        if n ~= 0 then
            local a = math.abs(n) / 10
            for nom, d in pairs(DELTAS[cle][n > 0 and "+" or "-"]) do
                if nom == "pos" then
                    for o2, u in pairs(d) do dp[o2] = (dp[o2] or 0) + a * u end
                else
                    ey[nom] = (ey[nom] or 1) + a * d[1]
                    ez[nom] = (ez[nom] or 1) + a * d[2]
                    if d[3] then ex[nom] = (ex[nom] or 1) + a * d[3] end
                end
            end
        end
    end
    c = { ech = {}, pos = {}, tissu = {} }
    for nom, t in pairs(TISSU) do
        local g = 0
        for _, cle in ipairs(S.CLES) do
            local n = v[cle]
            g = g + (t[n > 0 and "+" or "-"][cle] or 0) * n / 10
        end
        c.tissu[nom] = Vector(0, g * t.sens, 0)
    end
    for k, nom in ipairs(ORDRE) do
        c.ech[k] = Vector(ex[nom] and math.Clamp(ex[nom], ECH_MIN, ECH_MAX) or 1,
            math.Clamp(ey[nom] or 1, ECH_MIN, ECH_MAX), math.Clamp(ez[nom] or 1, ECH_MIN, ECH_MAX))
        c.pos[k] = AVANT_LOCAL[nom] and AVANT_LOCAL[nom] * (dp[nom] or 0) or false
    end
    -- l'echelle de la tete, pour ce qui y est pose sans y etre fusionne (ark_accessories) ; nil = 1
    c.tete = ex.Head1 and math.Clamp(ex.Head1, ECH_MIN, ECH_MAX) or nil
    -- borne de sécurité : des milliers de codes distincts ne restent pas en mémoire
    if nCompil >= 256 then COMPIL, nCompil = {}, 0 end
    COMPIL[code] = c
    nCompil = nCompil + 1
    return c
end
local NEUTRE = Compiler("")

-- Indices d'os par modèle : LookupBone est un appel moteur, une fois par modèle.
-- false = modèle sans aucun de ces os (transformation, objet).
local INDICES = {}
local function Indices(ent, mdl)
    local t = INDICES[mdl]
    if t ~= nil then return t or nil end
    -- squelette pas encore chargé : on retentera, sans rien retenir
    if ent:GetBoneCount() <= 0 then return nil end
    t = {}
    local n = 0
    for k, nom in ipairs(ORDRE) do
        local b = ent:LookupBone("ValveBiped.Bip01_" .. nom)
        t[k] = b or false
        if b then n = n + 1 end
    end
    for nom in pairs(TISSU) do
        local b = ent:LookupBone(nom)
        if b then t.tissu = t.tissu or {} t.tissu[nom] = b end
    end
    INDICES[mdl] = (n > 0) and t or false
    return (n > 0) and t or nil
end

-- Replie par un autre : a zero (bras ampute, corps a la 1re personne) ou presque
-- (la vue des echecs reduit la tete et le cou jusqu'a 0,001). La silhouette ne
-- descend jamais sous 0,55, et jamais sur les trois axes a la fois.
local function Replie(s) return s.x < 0.5 and s.y < 0.5 and s.z < 0.5 end

local function Poser(ent, idx, c)
    for k = 1, NB do
        local b = idx[k]
        if b and not Replie(ent:GetManipulateBoneScale(b)) then
            ent:ManipulateBoneScale(b, c.ech[k])
            local p = c.pos[k]
            if p then ent:ManipulateBonePosition(b, p) end
        end
    end
    if idx.tissu then
        for nom, b in pairs(idx.tissu) do ent:ManipulateBonePosition(b, c.tissu[nom]) end
    end
end

local function Temoin(ent, idx, c, k, avecPos)
    local b = k and idx[k]
    if not b then return true end
    local s = ent:GetManipulateBoneScale(b)
    if Replie(s) then return true end
    if s ~= c.ech[k] then return false end
    if avecPos and c.pos[k] and ent:GetManipulateBonePosition(b) ~= c.pos[k] then return false end
    return true
end

local function Intact(ent, idx, c)
    return Temoin(ent, idx, c, T_TRONC) and Temoin(ent, idx, c, T_BRAS_G) and Temoin(ent, idx, c, T_BRAS_D)
        and Temoin(ent, idx, c, T_SPINE, true)
end

local PERIODE = 0.5

--- Pose la silhouette `code` (texte de S.Encoder, "" = neutre) sur une entité au
--- squelette ValveBiped : joueur, double, ragdoll, aperçu. Sans effet sur un modèle
--- sans ces os. Appelable à chaque image : rien n'est reposé tant que le code et le
--- modèle ne changent pas, hormis un contrôle de quatre os toutes les 0,5 s.
--- tab (facultatif, 09/12/2026, FPS de l'apparence) : la table de l'entité (GetTable), lue et écrite à la place de
--- ent.X (la même table vivante). Sans tab : exactement comme avant.
function ARK_ApplySilhouette(ent, code, tab)
    if not IsValid(ent) then return end
    if not isstring(code) then code = "" end
    local tt = tab or ent
    local deja = tt.ARKSilhouette
    -- jamais touchée et neutre : rien à poser, rien à contrôler
    if deja == nil and code == "" then return end
    local mdl = ent:GetModel()
    if not mdl or mdl == "" then return end
    local idx = Indices(ent, mdl)
    if not idx then return end
    local c = Compiler(code)
    local avant = tt.ARKSilhouetteMdl
    if deja == code and avant == mdl then
        local t = RealTime()
        if t < (tt.ARKSilhouetteCtl or 0) then return end
        tt.ARKSilhouetteCtl = t + PERIODE
        if Intact(ent, idx, c) then return end
    elseif avant and avant ~= mdl then
        -- les réglages d'os suivent les INDICES, pas les noms : ceux de l'ancien
        -- modèle tomberaient sur d'autres os du nouveau
        local ancien = INDICES[avant]
        if ancien then Poser(ent, ancien, NEUTRE) end
    end
    Poser(ent, idx, c)
    tt.ARKSilhouette, tt.ARKSilhouetteMdl, tt.ARKSilTete = code, mdl, c.tete
    tt.ARKSilhouetteCtl = RealTime() + PERIODE
end

