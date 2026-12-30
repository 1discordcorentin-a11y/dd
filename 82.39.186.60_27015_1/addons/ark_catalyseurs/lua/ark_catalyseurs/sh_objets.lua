-- oink.industries
-- lua source: addons/ark_catalyseurs/lua/ark_catalyseurs/sh_objets.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────
--
-- CATALYSEURS DE LAME, EMPREINTES DE PAS ET AURAS DE RECHARGE : les objets (partagé).
--
-- Le parcours est celui de toute la collection web : achat sur le site, le pont
-- (ark_webshop) écrit le déblocage, le joueur le récupère dans « Ma collection »
-- de la boutique en jeu, l'objet arrive dans le sac (onglet cosmétique), et il
-- s'équipe dans sa case : « Catalyseur », « Empreintes » ou « Aura ». Un seul porté à la
-- fois par case ; les autres restent dans le sac.
--
-- L'objet équipé est diffusé à tous par deux NW (sv_catalyseurs.lua) ; le rendu
-- (cl_rendu.lua) les lit. Les identifiants sont CEUX DE LA BOUTIQUE WEB
-- (objets-vitrine.json) : cat_<clé du moteur>, pas_<clé du moteur>, aur_<clé du moteur>.
-- AURA (16/11/2026) : remplace la lueur commune de la recharge de chakra pendant que le
-- joueur recharge (sv_catalyseurs.lua : O.AuraDeRecharge ; ark_combat : sv_mode_combat.lua).

ARK_CATALYSEURS_OBJETS = ARK_CATALYSEURS_OBJETS or {}
local O = ARK_CATALYSEURS_OBJETS

O.CASE_LAME = "catalyseur"
O.CASE_PAS  = "empreinte"
O.NW_LAME   = "Ark_Catalyseur"
O.NW_PAS    = "Ark_Empreinte"
O.CASE_AURA = "aura"
O.NW_AURA   = "Ark_Aura"            -- l'aura portée (équipement)
O.NW_AURA_ACTIVE = "Ark_AuraRecharge" -- vrai pendant une recharge où l'aura remplace la lueur commune
O.DOSSIER   = "slayn/arkaia/arkaia_catalyseurs/"

-- Secours de SESSION (OPTIMISATION.md §8 bis) : répliqué, jamais archivé.
-- 0 = plus aucun effet chez personne jusqu'au prochain redémarrage.
O.CV_ACTIF = CreateConVar("ark_catalyseurs_actif", "1", { FCVAR_REPLICATED },
    "Effets des catalyseurs et des empreintes (0 = coupés pour tous)", 0, 1)
-- Secours du dessin des sprites en nombres (cl_moteur.lua, 09/12/2026) : 0 = ancien chemin pour tous, même image.
O.CV_SPRITES_NOMBRES = CreateConVar("ark_catalyseurs_sprites_nombres", "1", { FCVAR_REPLICATED },
    "Sprites des catalyseurs dessinés en nombres (0 = ancien chemin)", 0, 1)
-- Secours du niveau léger des pas (cl_rendu.lua + C.Pas, 09/12/2026) : 0 = les porteurs lointains posent leurs pas
-- comme ceux d'à côté.
O.CV_PAS_LEGER = CreateConVar("ark_catalyseurs_pas_leger", "1", { FCVAR_REPLICATED },
    "Pas des porteurs lointains au niveau léger (0 = comme de près)", 0, 1)
-- Secours de la traînée des lames en nombres (09/12/2026, FPS) : 0 = ancien chemin (vecteurs).
O.CV_RUBAN_NOMBRES = CreateConVar("ark_catalyseurs_ruban_nombres", "1", { FCVAR_REPLICATED },
    "Traînée des lames dessinée en nombres (0 = ancien chemin)", 0, 1)

-- Secours des hélices des lames en nombres (09/12/2026, FPS) : 0 = ancien chemin (vecteurs).
O.CV_HELICE_NOMBRES = CreateConVar("ark_catalyseurs_helice_nombres", "1", { FCVAR_REPLICATED },
    "Hélices des lames dessinées en nombres (0 = ancien chemin)", 0, 1)

-- Secours des modèles 3D en nombres (09/12/2026, FPS) : 0 = ancien chemin (vecteurs).
O.CV_MODELES_NOMBRES = CreateConVar("ark_catalyseurs_modeles_nombres", "1", { FCVAR_REPLICATED },
    "Modèles 3D des catalyseurs posés en nombres (0 = ancien chemin)", 0, 1)

-- Secours du halo des auras en nombres (09/12/2026, FPS) : 0 = ancien chemin.
O.CV_HALO_NOMBRES = CreateConVar("ark_catalyseurs_halo_nombres", "1", { FCVAR_REPLICATED },
    "Halo des auras : couleurs faites une fois par image (0 = ancien chemin)", 0, 1)

-- { identifiant, nom, famille, rareté, rouge, vert, bleu }
O.LISTE = {
    { "cat_brasier", "Brasier", "Katon", "commun", 255, 138, 26 },
    { "cat_flamme_bleue", "Flamme bleue", "Katon", "commun", 60, 140, 255 },
    { "cat_cendres", "Cendres ardentes", "Katon", "commun", 255, 100, 35 },
    { "cat_suiton", "Marée", "Suiton", "commun", 40, 150, 255 },
    { "cat_bulles", "Bulles d'écume", "Suiton", "rare", 110, 200, 255 },
    { "cat_vent", "Souffle du vent", "Fūton", "rare", 143, 245, 220 },
    { "cat_foudre_ecarlate", "Foudre écarlate", "Raiton", "rare", 255, 42, 58 },
    { "cat_chidori", "Chidori", "Raiton", "epique", 70, 150, 255 },
    { "cat_foudre_noire", "Foudre noire", "Raiton", "legendaire", 150, 60, 255 },
    { "cat_doton", "Roche ancestrale", "Doton", "unique", 235, 150, 60 },
    { "cat_givre", "Givre éternel", "Hyōton", "commun", 110, 200, 255 },
    { "cat_yoton", "Lave en fusion", "Yōton", "commun", 255, 78, 18 },
    { "cat_futton", "Vapeur bouillante", "Futton", "commun", 255, 140, 80 },
    { "cat_ranton", "Tempête", "Ranton", "commun", 60, 230, 255 },
    { "cat_shoton", "Cristal de jade rose", "Shōton", "commun", 255, 80, 200 },
    { "cat_bakuton", "Détonation", "Bakuton", "commun", 255, 160, 50 },
    { "cat_shakuton", "Soleils ardents", "Shakuton", "rare", 255, 136, 36 },
    { "cat_mokuton", "Bois sacré", "Mokuton", "rare", 110, 230, 90 },
    { "cat_sakin", "Sable d'or", "Sakin", "rare", 255, 186, 60 },
    { "cat_jiton", "Sable de fer", "Jiton", "rare", 140, 160, 210 },
    { "cat_jinton", "Désintégration", "Jinton", "rare", 225, 238, 255 },
    { "cat_ossements", "Danse des os", "Shikotsumyaku", "epique", 255, 232, 200 },
    { "cat_komyoton", "Lumière céleste", "Kōmyōton", "epique", 255, 214, 120 },
    { "cat_jikuton", "Temps suspendu", "Jikūton", "legendaire", 255, 196, 90 },
    { "cat_kuton", "Néant", "Kūton", "unique", 150, 70, 255 },
    { "cat_sharingan", "Sharingan", "Dōjutsu", "commun", 255, 18, 32 },
    { "cat_rinnegan", "Rinnegan", "Dōjutsu", "commun", 170, 125, 255 },
    { "cat_kyubi", "Chakra du Kyūbi", "Bijū", "commun", 255, 88, 18 },
    { "cat_hachimon", "Huit Portes", "Taijutsu", "rare", 60, 255, 170 },
    { "cat_sceau", "Fūinjutsu", "Fūinjutsu", "rare", 70, 170, 255 },
    { "cat_insectes", "Essaim", "Hiden", "epique", 150, 210, 90 },
    { "cat_sakura", "Pétales de sakura", "Printemps", "commun", 255, 120, 190 },
    { "cat_lucioles", "Lucioles", "Été", "commun", 190, 255, 80 },
    { "cat_momiji", "Érables d'automne", "Automne", "rare", 255, 110, 40 },
    { "cat_neige", "Flocons d'hiver", "Hiver", "epique", 165, 212, 255 },
    { "cat_flamme_noire", "Flamme noire", "Ténèbres", "commun", 154, 60, 255 },
    { "cat_encre", "Encre de Chine", "Sumi-e", "commun", 214, 38, 28 },
    { "cat_neon", "Néon", "Cyber", "commun", 255, 40, 200 },
    { "cat_glitch", "Glitch", "Cyber", "commun", 90, 255, 238 },
    { "cat_cosmos", "Galaxie", "Cosmos", "commun", 150, 90, 255 },
    { "cat_aurore", "Aurore boréale", "Ciel", "commun", 60, 255, 170 },
    { "cat_papillons", "Papillons", "Féerie", "rare", 170, 110, 255 },
    { "cat_feux_follets", "Feux follets", "Spectral", "rare", 80, 210, 255 },
    { "cat_sang", "Lame de sang", "Démon", "rare", 220, 10, 28 },
    { "cat_or_imperial", "Or impérial", "Prestige", "rare", 255, 190, 70 },
    { "cat_prisme", "Prisme", "Lumière", "epique", 240, 240, 255 },
    { "cat_roses", "Roses écarlates", "Romance", "legendaire", 255, 36, 70 },
    { "cat_venin", "Venin", "Poison", "unique", 120, 255, 60 },
    -- v5 (16/11/2026)
    { "cat_koi", "Koïs célestes", "Légende", "rare", 255, 140, 60 },
    { "cat_phenix", "Plumes de phénix", "Légende", "legendaire", 255, 130, 30 },
    { "cat_kitsune", "Feux de renard", "Légende", "epique", 110, 120, 255 },
    { "cat_dragon", "Esprit du dragon", "Légende", "legendaire", 60, 230, 150 },
    { "cat_grues", "Mille grues", "Légende", "rare", 255, 170, 200 },
    { "cat_lanternes", "Lanternes du festival", "Été", "commun", 255, 150, 60 },
    { "cat_glycine", "Pluie de glycine", "Printemps", "rare", 180, 130, 255 },
    { "cat_lotus", "Lotus sacré", "Lumière", "epique", 255, 190, 110 },
    { "cat_arcanes", "Cercles arcaniques", "Arcanes", "rare", 130, 100, 255 },
    { "cat_etoiles_filantes", "Pluie d'étoiles", "Cosmos", "commun", 120, 170, 255 },
    { "cat_abysses", "Abysses", "Océan", "rare", 40, 220, 255 },
    { "cat_trou_noir", "Horizon noir", "Cosmos", "unique", 170, 90, 255 },
    { "cat_solaire", "Éruption solaire", "Soleil", "epique", 255, 150, 40 },
    { "cat_jade", "Volutes de jade", "Jade", "commun", 80, 230, 170 },
    { "cat_chaines", "Chaînes de chakra", "Uzumaki", "epique", 255, 200, 80 },
    { "cat_ombres", "Ombres de Nara", "Hiden", "rare", 150, 100, 255 },
    -- exclusif au calendrier de l'Avent (07/12/2026), jamais vendu
    { "cat_noel", "Lame de Noël", "Noël", "legendaire", 225, 40, 50 },
    { "pas_feu", "Pas de feu", "Katon", "commun", 255, 122, 30 },
    { "pas_lave", "Pas de lave", "Yōton", "commun", 255, 90, 20 },
    { "pas_cendres", "Pas de cendres", "Katon", "commun", 255, 100, 35 },
    { "pas_givre", "Pas de givre", "Hyōton", "commun", 130, 210, 255 },
    { "pas_neige", "Pas de neige", "Hiver", "rare", 200, 225, 255 },
    { "pas_eau", "Pas sur l'eau", "Suiton", "rare", 70, 170, 255 },
    { "pas_bulles", "Pas de bulles", "Suiton", "rare", 110, 200, 255 },
    { "pas_foudre", "Pas de foudre", "Raiton", "epique", 100, 180, 255 },
    { "pas_vent", "Pas du vent", "Fūton", "legendaire", 150, 255, 226 },
    { "pas_sable", "Pas de sable", "Sakin", "unique", 255, 190, 90 },
    { "pas_fleurs", "Pas fleuris", "Printemps", "commun", 255, 150, 200 },
    { "pas_sakura", "Pas de sakura", "Sakura", "commun", 255, 120, 190 },
    { "pas_erables", "Pas d'automne", "Automne", "rare", 255, 110, 40 },
    { "pas_lucioles", "Pas de lucioles", "Été", "rare", 190, 255, 80 },
    { "pas_papillons", "Pas de papillons", "Féerie", "epique", 170, 110, 255 },
    { "pas_sharingan", "Pas du Sharingan", "Dōjutsu", "commun", 255, 20, 32 },
    { "pas_rinnegan", "Pas du Rinnegan", "Dōjutsu", "commun", 170, 125, 255 },
    { "pas_flammes_noires", "Pas d'Amaterasu", "Dōjutsu", "rare", 150, 50, 255 },
    { "pas_kanji", "Pas de sceaux", "Fūinjutsu", "rare", 70, 170, 255 },
    { "pas_cristal", "Pas de cristal", "Shōton", "epique", 255, 90, 210 },
    { "pas_lumiere", "Pas de lumière", "Lumière", "commun", 255, 210, 120 },
    { "pas_ombre", "Pas d'ombre", "Ombre", "commun", 150, 60, 255 },
    { "pas_cosmos", "Pas cosmiques", "Cosmos", "rare", 150, 90, 255 },
    { "pas_or_pur", "Pas d'or", "Prestige", "rare", 255, 190, 70 },
    { "pas_neon", "Pas néon", "Cyber", "epique", 255, 40, 200 },
    -- exclusif au calendrier de l'Avent (07/12/2026), jamais vendu
    { "pas_noel", "Pas de Noël", "Noël", "legendaire", 225, 40, 50 },
    -- auras de recharge de chakra (16/11/2026) : aur_<clé du moteur>
    { "aur_chakra_bleu", "Chakra bleu", "Chakra", "commun", 80, 140, 255 },
    { "aur_kyubi", "Manteau du Kyūbi", "Bijū", "rare", 255, 110, 30 },
    { "aur_huit_portes", "Huit Portes", "Taijutsu", "rare", 60, 240, 160 },
    { "aur_amaterasu", "Flammes d'Amaterasu", "Dōjutsu", "epique", 150, 60, 255 },
    { "aur_susanoo", "Esprit Susanoo", "Dōjutsu", "epique", 150, 100, 255 },
    { "aur_ermite", "Mode Ermite", "Senjutsu", "rare", 255, 170, 60 },
    { "aur_raiton", "Armure de foudre", "Raiton", "rare", 110, 175, 255 },
    { "aur_givre", "Souffle de glace", "Hyōton", "commun", 130, 205, 255 },
    { "aur_tourbillon", "Tourbillon de vent", "Fūton", "commun", 150, 255, 226 },
    { "aur_sable_or", "Sable d'or", "Sakin", "rare", 255, 186, 60 },
    { "aur_sakura", "Tempête de sakura", "Printemps", "commun", 255, 130, 195 },
    { "aur_tenebres", "Ténèbres", "Ombre", "rare", 150, 60, 255 },
    { "aur_celeste", "Lumière céleste", "Lumière", "epique", 255, 214, 130 },
    { "aur_galaxie", "Galaxie", "Cosmos", "epique", 150, 90, 255 },
    { "aur_sceau", "Sceau du clan", "Fūinjutsu", "rare", 70, 170, 255 },
    { "aur_lucioles", "Lucioles", "Été", "commun", 190, 255, 90 },
    { "aur_koi", "Esprit des koïs", "Eau", "epique", 70, 160, 255 },
    { "aur_lotus", "Lotus de lumière", "Lumière", "rare", 255, 190, 120 },
    { "aur_glycine", "Pluie de glycine", "Printemps", "commun", 180, 130, 255 },
    { "aur_abysses", "Abysses", "Océan", "rare", 40, 220, 255 },
    { "aur_phenix", "Plumes de phénix", "Légende", "legendaire", 255, 140, 40 },
    { "aur_kitsune", "Feux de renard", "Légende", "legendaire", 110, 120, 255 },
    { "aur_arcanes", "Cercles arcaniques", "Arcanes", "epique", 130, 110, 255 },
    { "aur_chaines", "Chaînes de chakra", "Uzumaki", "unique", 255, 200, 90 },
    { "aur_ombres", "Ombre de Nara", "Hiden", "legendaire", 150, 100, 255 },
    -- exclusive au calendrier de l'Avent (case 7, 07/12/2026), jamais vendue
    { "aur_noel", "Aura de Noël", "Noël", "legendaire", 225, 40, 50 },
}

O.PAR_ID = {}
for _, l in ipairs(O.LISTE) do O.PAR_ID[l[1]] = l end

function O.EstLame(id)
    return isstring(id) and string.sub(id, 1, 4) == "cat_" and O.PAR_ID[id] ~= nil
end

function O.EstPas(id)
    return isstring(id) and string.sub(id, 1, 4) == "pas_" and O.PAR_ID[id] ~= nil
end

function O.EstAura(id)
    return isstring(id) and string.sub(id, 1, 4) == "aur_" and O.PAR_ID[id] ~= nil
end

-- Clé du moteur d'effets : « cat_brasier » -> « brasier », « aur_koi » -> « koi » (moteur : « aura:koi »).
function O.Cle(id)
    return string.sub(id, 5)
end

local function Fiche(l)
    local prefixe = string.sub(l[1], 1, 4)
    local lame, aura = prefixe == "cat_", prefixe == "aur_"
    local description
    if lame then description = "Effet de lame (" .. l[3] .. "). Se pose dans la case Catalyseur et s'allume sur ton katana dégainé."
    elseif aura then description = "Aura de recharge de chakra (" .. l[3] .. "). Se pose dans la case Aura et remplace la lueur bleue quand tu recharges ton chakra."
    else description = "Effet de pas (" .. l[3] .. "). Se pose dans la case Empreintes." end
    return {
        name        = lame and ("Catalyseur " .. l[2]) or (aura and ("Aura " .. l[2]) or l[2]),
        description = description,
        -- Image de la case (PNG de l'article Workshop des particules) : pas de modèle.
        icon        = O.DOSSIER .. "ui/" .. l[1],
        equipable   = lame and O.CASE_LAME or (aura and O.CASE_AURA or O.CASE_PAS),
        rarity      = l[4],
        weight      = 0,
        stackable   = false,
        consommable = false,
        boutique    = false,
        webCollection = true,
        effetCosmetique = lame and "lame" or (aura and "aura" or "pas"),
        couleurEffet    = { l[5], l[6], l[7] },
    }
end

-- Inscrit les fiches dans le catalogue. Les champs que le pont boutique pose
-- en mode actif (prix, boutique) sur une fiche déjà là sont gardés : on ne
-- remplace que les nôtres. Côté serveur, ARK_ITEMS_SV.Config est une COPIE du
-- catalogue prise au chargement (sv_items_config.lua) : la réclamation dans
-- « Ma collection » la consulte (ARK_ITEMS_SV.Exists), on y écrit donc aussi.
function O.Inscrire()
    if not istable(ArkItemConfig) then return false end
    for _, l in ipairs(O.LISTE) do
        local id = l[1]
        local neuve = Fiche(l)
        local fiche = ArkItemConfig[id]
        if istable(fiche) then
            for k, v in pairs(neuve) do fiche[k] = v end
        else
            fiche = neuve
            ArkItemConfig[id] = fiche
        end
        if SERVER and ARK_ITEMS_SV and istable(ARK_ITEMS_SV.Config) then
            ARK_ITEMS_SV.Config[id] = fiche
        end
    end
    return true
end

-- Le catalogue est construit par ark_items, qui passe APRÈS cet addon dans
-- l'ordre alphabétique : on inscrit à chaque annonce, à l'initialisation, et
-- par un court filet qui s'arrête dès que c'est fait (même méthode que les
-- objets F4 de ark_craft).
-- sans valeur de retour : un ecouteur qui renvoie true/false coupe tous les suivants (21/11/2026)
local function Inscrire() O.Inscrire() end
hook.Add("ArkItemsLoaded", "ARK_Catalyseurs_Objets", Inscrire)
hook.Add("ARK_ItemsCatalogueMerged", "ARK_Catalyseurs_Objets", Inscrire)
hook.Add("Initialize", "ARK_Catalyseurs_Objets", Inscrire)
hook.Add("InitPostEntity", "ARK_Catalyseurs_Objets", Inscrire)
if not O.Inscrire() then
    timer.Create("ARK_Catalyseurs_Objets", 1, 30, function()
        if O.Inscrire() then timer.Remove("ARK_Catalyseurs_Objets") end
    end)
end

