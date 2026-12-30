-- oink.industries
-- lua source: addons/ark_toshi/lua/ark_toshi/cl_ark_toshi_equipement.lua
-- ───────────────────────────────────────────────────────────────
-- Équipement du joueur sur le corps du proxy, côté client (22/11/2026)
--
-- Toshi, 22/11 (taijutsu expert, deux captures) : « quand je bouge, les équipements disparaissent ». À l'arrêt, dans la
-- garde (corps du proxy) : ni masque, ni katana dans le dos ; sur le vrai modèle : tout est là. Depuis pret/22-11, le
-- proxy sert aussi en marchant et en courant : l'équipement aurait disparu presque tout le temps.
--
-- POURQUOI. Pendant le proxy, le vrai modèle n'est pas dessiné (PrePlayerDraw « Ark_Toshi_Proxy » rend true). Le moteur
-- saute alors aussi TOUS les PostPlayerDraw du joueur, et c'est là que se dessine l'équipement porté : masque, chapeau,
-- objets au dos, lame rangée, accessoires posés à la main, badge, marques... Ce qui est fusionné aux os (EF_BONEMERGE :
-- tête, chevelure, accessoires fusionnés) passait déjà sur le corps (greffes, sh_ark_toshi_anim.lua) ; le reste, non.
--
-- LA RÈGLE, UNE SEULE POUR TOUT L'ÉQUIPEMENT. Quand le corps du proxy remplace le vrai modèle, ce qui suit le vrai
-- modèle suit le corps :
--  * fusionné aux os (EF_BONEMERGE, enfant du joueur) : reparenté au corps, rendu au joueur à la fin (PrendreGreffes /
--    RendreGreffes, inchangé) ;
--  * dessiné à la main sur un os du joueur, dans un PostPlayerDraw : ce dessin est rejoué au dessin du corps, par le
--    code de l'équipement lui-même, pendant que les os du joueur se lisent sur le corps (GetBoneMatrix, GetBonePosition,
--    SetupBones redirigés : Ark_Toshi.DessinRedirige, la lecture qui sert déjà à l'arme tenue et à la lame gauche du
--    Kenjutsu Expert). Même modèle, mêmes os : chaque objet se pose exactement comme sur le vrai modèle, sur la pose
--    affichée.
-- Au retour au vrai modèle, rien à rendre : le corps n'est plus dessiné, le PostPlayerDraw du joueur reprend à l'image
-- suivante (aucune image sans équipement, aucune image avec deux). Rien n'est créé ni retiré à la bascule : les modèles
-- de l'équipement restent ceux de leur propre système, par joueur.
--
-- UNE LAME, UNE PLACE. Le vrai modèle n'étant pas dessiné, son PostPlayerDraw ne tourne pas : la lame au dos n'existe
-- qu'une fois, sur le corps, et garde sa règle « l'arme de cet objet en main ne se dessine pas aussi au dos »
-- (ARK_KenjutsuMemeLame, cl_kenjutsu_back.lua). La lame tenue est dessinée sur le corps (DessinerArme) et jamais sur le
-- vrai modèle (NeRienDessiner).
--
-- UNE FOIS PAR VUE. Les dessins d'équipement s'abstiennent au second passage d'un joueur dans une vue
-- (ARK_UneFoisParVue), compté par joueur. Pendant le rejeu, ce garde est neutralisé : en fin de proxy (préchauffe), le
-- vrai modèle est dessiné invisible juste avant ou juste après le corps, et son passage consommait la vue : le corps
-- restait deux images sans équipement (clignotement). Le corps, lui, est une entité à part : chacun de ses dessins
-- porte son équipement, comme chaque dessin d'un joueur avant ce garde.
--
-- CE QUI NE SUIT PAS (et pourquoi) :
--  * les particules attachées au joueur par le SERVEUR (auras, effets de technique : ParticleEffectAttach) : le client
--    n'a pas leur poignée, il ne peut pas les déplacer ; elles suivent les attaches du vrai modèle (même position, pose
--    du moteur) ;
--  * les entités de technique accrochées par le serveur aux os du joueur (FollowBone, SetParent : armure de Kaguya,
--    créatures d'encre...) : entités réseau, le serveur réimpose leur parent ;
--  * un PostPlayerDraw qui n'est pas dans le catalogue ci-dessous (techniques rares, éditeurs du staff, outil de
--    récolte, menottes, portage : situations où le combat n'affiche pas de proxy). Un nouvel équipement s'y inscrit par
--    une ligne (ou Ark_Toshi.Equipement.Inscrire(nom du hook)).
--
-- Coût : celui des mêmes dessins sur le vrai modèle (ils ne s'y font plus). Rien d'alloué par image : les fonctions d'os
-- échangées le temps du rejeu (DessinRedirige), une recherche de table par dessin du catalogue.
-- ───────────────────────────────────────────────────────────────

if SERVER then return end

Ark_Toshi = Ark_Toshi or {}
local EQ = Ark_Toshi.Equipement or {}
Ark_Toshi.Equipement = EQ

-- Le catalogue : les PostPlayerDraw qui dessinent ce que le joueur porte. Nom exact du hook ; s'il est repris par le
-- répartiteur du dessin des joueurs (cl_ark_dessin_joueur.lua, ARK_DESSIN.repris), il est pris là. Ceux qu'un autre
-- fichier inscrit (EQ.Inscrire) survivent au rechargement de celui-ci.
EQ.DESSINS = {
    "ArkInventory_DrawMask",                    -- masque (ark_items, ark_img_cl.lua) : os Head1
    "ArkInventory_DrawHat",                     -- chapeau, chapeau rangé au dos, sac / cape / jarre (cl_hats_system.lua)
    "ArkAccessories:PlayerDrawAccessories",     -- accessoires posés à la main, katana d'accessoire au dos (cl_accessories.lua)
    "ARK_Kenjutsu_DrawBackModel",               -- lame rangée au dos, deux lames du Kenjutsu Expert (cl_kenjutsu_back.lua)
    "ArkLamesAilees_Dessin",                    -- Enketsu : lames croisées au dos et créatures d'encre (cl_lames_ailees.lua)
    "ArkChastiefol_Dessin",                     -- Chastiefol : la lance qui flotte dans le dos ou à l'épaule (cl_chastiefol.lua)
    "ArkPeche_Badge",                           -- badge de pêche sur la poitrine (ark_peche, cl_progression.lua)
    "Ark_MarqueMaudite_PostPlayerDraw",         -- ailes du Ciel, marque de la Terre (cl_marque_maudite.lua)
    "ArkKatsuyuSymbiose_Dessin",                -- Katsuyu portée sur le corps (cl_katsuyu_symbiose.lua)
    "ARK_PlayerMarkStack_Draw",                 -- marques de combat au-dessus de la tête (cl_player_marks_stack.lua)
}
-- dessins posés en coordonnées du monde (cam.Start3D2D charge sa propre matrice) : faux sous la matrice du corps
-- dessiné sur place (essai ark_toshi_corps_fixe, coupé par défaut), où ils sont sautés comme avant
EQ.HORS_FIXE = {ARK_PlayerMarkStack_Draw = true}
EQ.inscrits = EQ.inscrits or {}
local DESSINS = EQ.DESSINS
for _, nom in ipairs(EQ.inscrits) do DESSINS[#DESSINS + 1] = nom end

function EQ.Inscrire(nom)
    for i = 1, #DESSINS do if DESSINS[i] == nom then return end end
    DESSINS[#DESSINS + 1] = nom
    EQ.inscrits[#EQ.inscrits + 1] = nom
end

-- la fonction du hook, là où elle est : reprise par le répartiteur (il la retire de la table des hooks), sinon la table
local function Fonction(nom, R, t)
    local f = R and R[nom]
    if f then return f end
    return t and t[nom]
end
function EQ.Fonction(nom) return Fonction(nom, ARK_DESSIN and ARK_DESSIN.repris, hook.GetTable().PostPlayerDraw) end

local signales = {}
local function JamaisVu() return false end
local HORS_FIXE = EQ.HORS_FIXE
local function Rejouer(ply, fixe)
    local R, t = ARK_DESSIN and ARK_DESSIN.repris, hook.GetTable().PostPlayerDraw
    for i = 1, #DESSINS do
        local nom = DESSINS[i]
        local f = not (fixe and HORS_FIXE[nom]) and Fonction(nom, R, t)
        if f then
            local ok, err = pcall(f, ply)
            if not ok and not signales[nom] then
                signales[nom] = true
                ErrorNoHalt("[Ark_Toshi] équipement « " .. nom .. " » sur le corps du proxy : " .. tostring(err) .. "\n")
            end
        end
    end
end

-- 23/11 (Toshi, en marchant : « les accessoires sont mal positionnés ») : LES CACHES D'OS PAR IMAGE TENUS SUR LE JOUEUR.
-- L'équipement mémorise par image, sur le joueur, la place lue sur ses os (ark_accessories : pPlayer._ArkAccBoneCache,
-- par os et par numéro d'image). Le vrai modèle et le corps du proxy sont deux squelettes pour un même joueur : à chaque
-- fin de proxy (préchauffe : le vrai modèle est dessiné invisible deux images, ombres comprises, pendant que le corps est
-- encore affiché), c'est-à-dire à chaque coup du Kenjutsu Expert, dash ou arrêt pendant la marche en garde, le premier
-- dessin de l'image remplissait le cache avec les os du VRAI modèle, et le corps relisait ce cache : accessoire posé sur
-- le squelette caché (banc_marche_anims.lua : 0,5 u et 2,4° à l'arrêt du Kenjutsu Expert, 15 u à 430 u/s pour une lame).
-- Pendant le rejeu sur le corps, ces champs sont ceux du corps (échangés, puis rendus) : chaque squelette a son cache,
-- relu à chaque image comme avant. Un nouveau cache d'équipement s'inscrit ici. Rien d'alloué par image (une table par
-- proxy, créée au premier rejeu).
EQ.CACHES = EQ.CACHES or {"_ArkAccBoneCache"}
local CACHES = EQ.CACHES
local function EchangerCaches(ent, p)
    local c = p.cachesEquipement
    if not c then c = {} p.cachesEquipement = c end
    for i = 1, #CACHES do
        local k = CACHES[i]
        ent[k], c[k] = c[k], ent[k]
    end
end

local enCours = false
-- Appelé au dessin du corps du proxy (son RenderOverride, ou DessinerFixe), après le corps et l'arme tenue.
function Ark_Toshi.DessinerEquipement(ent, p)
    if enCours or not (IsValid(ent) and ent:IsPlayer()) then return end
    local corps = p and p.corps
    -- os lus par index : il faut le même modèle (même squelette) que le joueur
    if not IsValid(corps) or corps:GetModel() ~= ent:GetModel() then return end
    local redirige = Ark_Toshi.DessinRedirige
    if not redirige then return end
    enCours = true
    local vu = ARK_UneFoisParVue
    if vu then ARK_UneFoisParVue = JamaisVu end
    ent.Ark_Toshi_EquipementImage = FrameNumber()        -- diagnostic : équipement dessiné sur le corps à cette image
    EchangerCaches(ent, p)                               -- 23/11 : les caches d'os du corps, pas ceux du vrai modèle
    redirige(ent, corps, nil, nil, Rejouer, ent, p.fixe)
    EchangerCaches(ent, p)
    if vu then ARK_UneFoisParVue = vu end
    enCours = false
end

