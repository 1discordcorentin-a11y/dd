-- oink.industries
-- lua source: addons/ark_tournage/lua/ark_tournage/cl_outils.lua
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

-- ArkCam, client : etat commun et petits outils partages par les modules.

if SERVER then return end

ArkCam.PropreStaff = ArkCam.PropreStaff or false   -- mode propre du staff (rien a l'ecran que le monde)
ArkCam.Propre   = ArkCam.Propre or false    -- mode propre du staff OU ecran vide du joueur (F6) : voir MajPropre
ArkCam.Cadre    = ArkCam.Cadre or false     -- cadre 9:16
ArkCam.Reperes  = ArkCam.Reperes or false   -- reperes automatiques des techniques
ArkCam.Mode     = ArkCam.Mode               -- nil | "libre" | "suivre" | "orbite"

ArkCam.DOSSIER = "arkaia_camera"

--- Le joueur local a-t-il le droit d'utiliser l'outil ? (affichage seulement : le serveur juge)
function ArkCam.Permis()
    return ArkCam.Autorise(LocalPlayer())
end

--- Un mot au joueur. En mode propre, rien a l'ecran : la console seulement.
function ArkCam.Dire(texte)
    if ArkCam.Propre then print("[ArkCam] " .. texte) return end
    chat.AddText(Color(86, 152, 230), "[ArkCam] ", color_white, texte)
end

--- Dit au serveur ce qui est actif (camera pour le PVS, reperes). Envoye seulement quand ca change.
local dernierEtat
function ArkCam.EnvoyerEtat()
    local cam, rep = ArkCam.Mode ~= nil, ArkCam.Reperes == true
    local cle = (cam and 1 or 0) + (rep and 2 or 0)
    if cle == dernierEtat then return end
    dernierEtat = cle
    net.Start(ArkCam.NET_ETAT)
        net.WriteBool(cam)
        net.WriteBool(rep)
    net.SendToServer()
end

--- Le dossier des donnees du PC qui filme.
function ArkCam.Dossier()
    if not file.IsDir(ArkCam.DOSSIER, "DATA") then file.CreateDir(ArkCam.DOSSIER) end
    return ArkCam.DOSSIER
end

-- NOM AFFICHE ET RANG D'UNE TECHNIQUE, par sa cle. Aucun resolveur commun ne rend le nom
-- (celui du Sharingan ne rend que le rang) : on cherche dans les arbres partages, une fois
-- par cle (cache). Clé inconnue : la cle elle-meme.
local cacheNoms = {}
local function Chercher(cle)
    local function dans(t) local e = istable(t) and t[cle] if istable(e) and e.name then return e end end
    local e = dans(SUB_JUTSU_TREE) or dans(TAIJUTSU_TREE) or dans(KENJUTSU_TREE) or dans(KENJUTSU_EXPERT_TREE)
    if e then return e end
    for _, racine in ipairs({ JUTSU_SKILL_TREES, ARK_KEKKEI_GENKAI_TREES }) do
        if istable(racine) then for _, arbre in pairs(racine) do e = dans(arbre) if e then return e end end end
    end
    if istable(ARK_CLANS) then
        for _, clan in pairs(ARK_CLANS) do e = istable(clan) and dans(clan.jutsu_tree) if e then return e end end
    end
    if istable(CLASS_SKILL_TREES) then
        for _, c in pairs(CLASS_SKILL_TREES) do e = istable(c) and dans(c.jutsus) if e then return e end end
    end
end
function ArkCam.NomTechnique(cle)
    local c = cacheNoms[cle]
    if c then return c[1], c[2] end
    local e = Chercher(cle)
    local nom, rang = (e and e.name) or cle, e and e.rank or nil
    cacheNoms[cle] = { nom, rang }
    return nom, rang
end

-- Douceur : depart et arrivee adoucis (derivee nulle aux deux bouts).
function ArkCam.Doux(t)
    t = math.Clamp(t, 0, 1)
    return t * t * (3 - 2 * t)
end

-- Ecart d'angle par le plus court chemin, en degres.
function ArkCam.EcartAngle(a, b) return ((b - a + 180) % 360) - 180 end

