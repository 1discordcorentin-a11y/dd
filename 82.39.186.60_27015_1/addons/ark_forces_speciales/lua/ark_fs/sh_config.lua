-- oink.industries
-- lua source: addons/ark_forces_speciales/lua/ark_fs/sh_config.lua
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

-- FORCES SPÉCIALES : réglages partagés.
--
-- Le Kage nomme le gérant depuis son bureau : c'est le responsable de la section « Force Spéciale » (clé `fs`, ou toute
-- section dont le libellé parle de forces spéciales / ANBU). Le gérant recrute lui-même ses agents en leur apposant le
-- sceau (cérémonie : il prend la main de la recrue et trace le sceau du doigt sur sa paume), leur donne un nom de code
-- et un rang, les convoque (cinématique à la première personne, le sceau brûle dans la paume) ; un agent peut se fondre
-- dans l'ombre et rejoindre son gérant par shunshin.

ARK_FS = ARK_FS or {}
local P = ARK_FS

-- ── rangs (le gérant est toujours « chef ») ─────────────────────────────
P.Rangs = {
    { id = "recrue",    nom = "Recrue" },
    { id = "agent",     nom = "Agent" },
    { id = "capitaine", nom = "Capitaine" },
    { id = "chef",      nom = "Gérant" },
}
P.RangParId = {}
for i, r in ipairs(P.Rangs) do r.ordre = i P.RangParId[r.id] = r end

-- Noms de code, TIRÉS AU HASARD au sceau (Slayn, 18/11/2026) : des bêtes qu'on craint, comme les masques, jamais
-- chien, chat ou rat. Uniques par village ; le gérant peut en tirer un autre au bureau.
P.NomsDeCode = { "Puma", "Tigre", "Serpent", "Cobra", "Vipère", "Mamba", "Faucon", "Aigle", "Corbeau", "Hibou",
    "Vautour", "Condor", "Épervier", "Lynx", "Jaguar", "Panthère", "Léopard", "Guépard", "Loup", "Ours", "Sanglier",
    "Scorpion", "Mante", "Frelon", "Requin", "Orque", "Murène", "Barracuda", "Crocodile", "Varan", "Salamandre",
    "Dragon", "Grue", "Héron", "Belette", "Hermine", "Chacal", "Hyène", "Renard", "Taureau", "Bison", "Bélier" }
P.CodeMax = 20

-- ── convocations ────────────────────────────────────────────────────────
P.Messages = {
    "Ordre de rassemblement. Devant les portes du village.",
    "Rassemblement immédiat. À mes côtés.",
    "Mission. Rendez-vous au quartier général.",
    "Alerte. Intrus dans le village, restez dans l'ombre.",
    "Rapport attendu. Bureau du Kage.",
}
P.MessageMax = 90

-- lieux nommés par map : { nom, pos }. « À mes côtés » et « Où je regarde » sont toujours proposés.
P.Lieux = {
    -- rp_arkaia_v1_1 = { { nom = "Portes de Konoha", pos = Vector(0, 0, 0) } },
}

P.Reglages = {
    delaiAppel          = 20,   -- s entre deux convocations d'un même chef
    fenetreShunshin     = 25,   -- s pendant lesquelles on peut rejoindre son chef par shunshin
    dureeRepere         = 180,  -- s d'affichage du repère du lieu de rendez-vous
    arriveRepere        = 220,  -- u : arrivé au rendez-vous, le repère s'éteint
    shunshinDistanceMax = 0,    -- u ; 0 = sans limite
    effectifMax         = 10,   -- agents par village (gérant compris) ; 10 au plus (Slayn, 18/11)
    sceauDistance       = 140,  -- u : portée pour proposer le sceau
    sceauReponse        = 25,   -- s pour accepter le sceau
    sceauEcart          = 26,   -- u entre la recrue et le gérant pendant la cérémonie
    capitaineConvoque   = true, -- un capitaine peut convoquer en l'absence du gérant
    bureauDistance      = 220,  -- u : le gérant gère son effectif à côté du bureau des forces spéciales
}

-- ── le bureau des forces spéciales (entités ark_fs_bureau_<village>, posées par le staff, PermaProps) ──
-- Le gérant y gère son effectif (rang, nom de code, lever le sceau) ; un agent y consulte l'effectif ; le Kage en
-- lit le dossier ; tout autre y trouve « CONFIDENTIEL ». Tant qu'aucun bureau n'est posé dans un village, la
-- gestion reste possible partout (sinon personne ne pourrait gérer avant que le staff l'ait posé).
P.ModeleBureau = "models/slayn/arkaia/arkaia_bureau_hokage/arkaia_bureau_hokage.mdl"
P.TeinteBureau = Color(70, 66, 72)   -- le bureau du Kage, assombri
P.Bureaux = P.Bureaux or {}          -- [entité] = true (tenu par les entités elles-mêmes)

-- ── sons (ceux des vidéos de référence) ─────────────────────────────────
local DS = "slayn/arkaia/arkaia_fs/arkaia_fs_"
P.Sons = {
    apparition  = DS .. "apparition.wav",
    disparition = DS .. "disparition.wav",
    battement   = DS .. "battement.wav",   -- 6 s : double battement toutes les 0,6 s (joué à 80 % : 0,75 s)
    marque      = DS .. "marque.wav",
    aura        = DS .. "aura.wav",
    eveil       = DS .. "eveil.wav",
    sceau       = { DS .. "sceau_1.wav", DS .. "sceau_2.wav", DS .. "sceau_3.wav" },
    clic        = DS .. "clic.wav",
}
P.BattementTon = 80
P.BattementPics = { 0.2, 0.8, 1.4, 2.0, 2.6, 3.2, 3.8, 4.4, 5.0, 5.6 } -- 1er coup de chaque double battement (s, à 100 %)
for _, s in pairs(P.Sons) do
    if istable(s) then for _, x in ipairs(s) do util.PrecacheSound(x) end else util.PrecacheSound(s) end
end

-- matériaux (item Workshop de contenu 1)
local DM = "slayn/arkaia/arkaia_fs/arkaia_fs_"
P.Mat = {
    encre = { DM .. "encre_1", DM .. "encre_2", DM .. "encre_3", DM .. "encre_4", DM .. "encre_5" },
    tache = DM .. "tache_sol",
    braise = DM .. "braise",
    sceau = DM .. "sceau",
    halo = DM .. "sceau_halo",
    vignette = "materials/" .. DM .. "vignette_rouge.png",
    ombreEcran = "materials/" .. DM .. "ombre_ecran.png",
}

-- ── identité (personnage Arkaia) ────────────────────────────────────────
function P.Village(ply)
    if not IsValid(ply) then return "" end
    return ply:GetNWString("CharacterFaction", "")
end
function P.Perso(ply) return IsValid(ply) and ply:GetNWInt("CharacterId", 0) or 0 end
function P.NomPerso(ply) return IsValid(ply) and ply:GetNWString("CharacterName", ply:Nick()) or "" end

-- Peut-on recevoir l'appel / disparaître / rejoindre / recevoir le sceau ? (combat, prison, mort…)
-- hooks ArkFS_PeutRecevoir, ArkFS_PeutOmbre, ArkFS_PeutShunshin, ArkFS_PeutSceau : renvoyer false pour refuser
function P.Autorise(nom, ply, ...)
    return hook.Run(nom, ply, ...) ~= false
end

-- ── état réseau (posé par le serveur, lu des deux côtés) ────────────────
-- ArkFS_Membre (bool) et ArkFS_Rang (string) : envoyes a l'interesse SEUL (ARK_NV) ; chez un client ils ne
-- valent donc que pour LocalPlayer. ArkFS_Code (string) : seulement pendant que le masque est porte.
-- ArkFS_Ombre (bool), ArkFS_AGenoux (float : fin),
-- ArkFS_Scene (float : fin de la cérémonie du sceau, déplacements bloqués)
function P.EstMembre(ply) return IsValid(ply) and ply:GetNWBool("ArkFS_Membre", false) end
function P.Rang(ply) return IsValid(ply) and ply:GetNWString("ArkFS_Rang", "") or "" end
function P.EstChef(ply) return P.EstMembre(ply) and P.Rang(ply) == "chef" end
--- Kage du village : nomme le chef au bureau des Kages et peut appeler les agents.
--- La convocation ne donne ni acces a la gestion du bureau FS ni techniques (Slayn, 23/11).
function P.EstKage(ply)
    return IsValid(ply) and ply:GetNWString("CharacterGrade", "") == "kage" and P.Village(ply) ~= ""
end
function P.PeutConvoquer(ply)
    local r = P.Rang(ply)
    return (P.EstMembre(ply) and (r == "chef" or (r == "capitaine" and P.Reglages.capitaineConvoque))) or P.EstKage(ply)
end
function P.EstDansOmbre(ply) return IsValid(ply) and ply:GetNW2Bool("ArkFS_Ombre", false) end
function P.NomCode(ply)
    if not IsValid(ply) then return "" end
    if SERVER then local f = P.Fiche and P.Fiche(ply) return f and f.code or "" end
    return ply:GetNWString("ArkFS_Code", "")
end
function P.EnScene(ply) return IsValid(ply) and ply:GetNW2Float("ArkFS_Scene", 0) > CurTime() end

-- La section du bureau des Kages est-elle celle des forces spéciales ? (clé `fs` par défaut, libellé libre)
function P.EstSectionFS(key, label)
    local function norm(t)
        t = string.lower(tostring(t or ""))
        return (t:gsub("\195[\168-\171]", "e"))
    end
    local k, l = norm(key), norm(label)
    if k == "fs" then return true end
    if string.find(l, "anbu", 1, true) then return true end
    return string.find(l, "force", 1, true) ~= nil and string.find(l, "special", 1, true) ~= nil
end

-- ── tracé du sceau (même formule que la texture, outils/gen_textures_fs.py) ──
-- r(θ) = R0 + K θ, θ de 0 à THETA_MAX ; coordonnées dans [-0.5, 0.5] de la texture
P.Sceau = { R0 = 0.03, K = 0.0185, THETA_MAX = 2.35 * 2 * math.pi, ECHELLE = 0.9 }
function P.PointSceau(k) -- k de 0 à 1 le long de la spirale -> u, v, largeur
    local S = P.Sceau
    local th = S.THETA_MAX * k
    local r = S.R0 + S.K * th
    local l = 0.03 + 0.045 * math.sin(math.pi * math.min(1, th / S.THETA_MAX)) ^ 0.7
    return r * math.cos(th) * S.ECHELLE, r * math.sin(th) * S.ECHELLE, l * S.ECHELLE
end

