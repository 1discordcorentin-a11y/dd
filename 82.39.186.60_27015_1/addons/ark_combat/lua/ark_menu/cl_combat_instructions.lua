-- oink.industries
-- lua source: addons/ark_combat/lua/ark_menu/cl_combat_instructions.lua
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
--
-- LES CONSIGNES DES TECHNIQUES : les commandes qui s'ajoutent au lancer.
--
-- Affichees au-dessus de la barre quand le slot est choisi
-- (cl_combat_hud.lua). Une entree = { commande, texte } :
--
--   commande  ce que le joueur appuie, DIT PAR SA FONCTION, jamais par une
--             lettre : la touche affichee est celle que CE joueur a liee.
--               "use"      +use (E par defaut)
--               "reload"   +reload (R)
--               "attack"   clic gauche        "attack2"  clic droit
--               "jump"     espace             "duck"     accroupi
--               "speed"    sprint (Maj)       "walk"     marche (Alt)
--               "touche:G" une touche fixe lue par la technique elle-meme
--               "bind:id"  une action du menu des touches d'Arkaia
--   texte     ce qu'elle fait, a l'imperatif ou en nom, 22 caracteres au plus.
--             « (maintenir) » quand il faut garder appuye.
--
-- Une technique peut aussi porter ses consignes dans sa config, champ
-- `consignes` (meme forme) : il passe avant cette table.
--
-- N'y entre qu'une commande LUE PAR LE CODE de la technique : une consigne qui
-- ne fait rien est pire que pas de consigne.

if SERVER then return end

ARK_COMBAT = ARK_COMBAT or {}
ARK_JUTSU_CONSIGNES = ARK_JUTSU_CONSIGNES or {}
local T = ARK_JUTSU_CONSIGNES

-- ── LA TABLE ───────────────────────────────────────────────────────────────
--
-- Relevee dans le code de chaque technique le 02/10/2026 (touche lue, quand,
-- ce qu'elle fait). Quatre pastilles au plus : au-dela, on garde ce qui sert
-- le plus et on regroupe (« Griffe / Queue »). Une relance qui ne peut pas
-- arriver (recharge plus longue que l'effet, mode combat ferme) n'est pas citee.

-- La barre lance au clic droit, lu en dur : une relance s'affiche donc ainsi,
-- quelle que soit la liaison du joueur.
local RELANCE = "touche:MOUSE2"
local PUPILLE = "bind:pupille_special"
local MONTER  = { { "jump", "duck" }, "Monter / Descendre" }

-- Natures ----------------------------------------------------------------------

T["katon_chute_celeste"] = {
    { "use", "Faire exploser" },
    { RELANCE, "Éteindre le soleil" },
}
T["katon_tornade_ardente"] = {
    { "touche:E", "Annuler" },
}
T["katon_skills_burning_vitality"] = {
    { RELANCE, "Exploser (2e clic)" },
}
T["raiton_boule_elec"] = {
    { "use", "Lancer les boules" },
}
T["raiton_mode_foudre"] = {
    { "use", "Dash éclair" },
}
T["doton_stun_sol"] = {
    { "use", "Remonter" },
}
T["doton_golem"] = {
    { "attack", "Projectile de roche" },
    { "attack2", "Frappe au sol" },
    { "use", "Se détransformer" },
}

-- Taijutsu : les huit Portes --------------------------------------------------

for i = 1, 8 do
    T["tai_gate_" .. i] = {
        { RELANCE, "Refermer la porte" },
        { "speed", "Course (2 appuis)" },
    }
end

-- Sub-jutsus : pupilles ------------------------------------------------------------

T["sub_byakugan"] = {
    { PUPILLE, "Vision rayons X" },
    { RELANCE, "Fermer le Byakugan" },
}
T["sub_sharingan"] = {
    { PUPILLE, "Copier la technique" },
    { RELANCE, "Lancer copie ou fermer" },
}
T["sub_soryugan"] = {
    { PUPILLE, "TP dans le dos" },
    { RELANCE, "Fermer les pupilles" },
}
T["sub_tenseigan"] = {
    { "touche:E", "Changer de technique" },
}
T["sub_ohirume"] = {
    { "touche:E", "Changer de pouvoir" },
}
T["sub_mangekyo_sharingan_indra"] = {
    { "use", "Éclipse" },
    { RELANCE, "Fermer le Mangekyō" },
}
T["sub_mangekyo_sharingan_itachi"] = {
    { "use", "Forme corbeau" },
    MONTER,
    { RELANCE, "Fermer le Mangekyō" },
}
T["sub_mangekyo_sharingan_shisui"] = {
    { "use", "Nuée de corbeaux" },
    { RELANCE, "Fermer le Mangekyō" },
}
for _, cle in ipairs({ "sub_mangekyo_sharingan_obito", "sub_mangekyo_sharingan_sarada", "sub_mangekyo_sharingan_sasuke" }) do
    T[cle] = {
        { RELANCE, "Fermer le Mangekyō" },
    }
end
T["sub_pupille_izuno"] = {
    { RELANCE, "Fermer la pupille" },
}
T["sub_pupille_kibutsuji"] = {
    { RELANCE, "Fermer la pupille" },
}
T["sub_taiyogan"] = {
    { RELANCE, "Fermer la pupille" },
    { PUPILLE, "Soleils (soleil éternel) : naître, puis lancer" },
}
T["sub_kamui_intangibility"] = {
    { "touche:E", "Intangible on / off" },
}
T["sub_kamui"] = {
    { RELANCE, "Quitter Kamui" },
}

-- Sub-jutsus : transformations -----------------------------------------------------

T["sub_chinoike_golem_sang"] = {
    { "attack", "Lame de sang" },
    { "attack2", "Frappe au sol" },
    { "use", "Marées sanguines" },
}
T["sub_demon_poisson"] = {
    { "attack", "Morsure" },
    { "attack2", "Éclaboussure" },
    { "use", "Tornades Suiton" },
}
T["sub_ermite_araignee_transformation"] = {
    { "attack", "Attaque" },
    { "use", "Poser une toile" },
}
T["sub_ermite_crapaud_transformation"] = {
    { "attack", "Enchaînement au sabre" },
    { "attack2", "Balle d'eau" },
    { "jump", "Bond" },
    { "use", "Reprendre forme" },
}
T["sub_ermite_serpent_transformation"] = {
    { "attack", "Morsure" },
    { "attack2", "Attaque de zone" },
}
T["sub_ermite_scorpion_transformation"] = {
    { "use", "Monter / Cracher" },
    { { "attack", "attack2" }, "Griffe / Queue" },
    { "jump", "Descendre" },
    { "touche:F", "Saisir" },
}
T["sub_invocation_salamandre"] = {
    { "use", "Monter / Poison" },
    { { "attack", "attack2" }, "Balle / Crachat" },
    { "jump", "Descendre" },
}
T["sub_invocation_taureau"] = {
    { "attack", "Frappe" },
    { "use", "Séisme" },
    { "reload", "Ruée" },
}
T["sub_kurama_transformation"] = {
    { { "attack", "attack2" }, "Poing / Pied" },
    { "use", "Bijū Dama" },
    { "reload", "Forme humaine" },
}
T["sub_isobu_invoc"] = {
    { "attack", "Attaque" },
    { "attack2", "Bijūdama" },
}
T["sub_shukaku_invoc"] = {
    { "attack", "Attaque" },
    { "attack2", "Renkūdan" },
}
T["sub_susano_parfait"] = {
    { { "attack", "attack2" }, "Enchaînement / Orbe" },
    { "use", "Technique suivante" },
    { "reload", "Ranger (2 appuis)" },
    MONTER,
}
T["sub_metamorphose_oiseau"] = {
    { "use", "Forme humaine" },
    { "speed", "Sprint (maintenir)" },
    MONTER,
}
T["sub_narutocat_transformation"] = {
    { "attack", "Griffer" },
    { "attack2", "Miauler" },
    { "use", "Forme humaine" },
}
T["sub_transformation_enma"] = {
    { "attack", "Combo" },
    { "use", "Forme humaine" },
}
T["sub_kakuzu_bras"] = {
    { "attack", "Combo des bras" },
}
T["sub_kakuzu_monstre_suiton"] = {
    { "attack", "Combo aqueux" },
    { "use", "Bulle aqueuse" },
    MONTER,
}
T["sub_metamorphose_vol_apparence"] = {
    { RELANCE, "Toucher ou choisir" },
    { "bind:chakra_charge", "Reprendre son visage" },
}
T["sub_isobu_transformation_partielle"] = {
    { RELANCE, "Forme humaine" },
}

-- Sub-jutsus : invocations, marques, clones ------------------------------------

T["sub_hokai_no_in"] = {
    { "use", "Charger le sceau (maintenir, immobile)" },
    { RELANCE, "Faire exploser le sceau" },
}
T["sub_hiraishin"] = {
    { "use", "Se téléporter au kunai" },
    { { "duck", "use" }, "Retirer la balise", "+" },
}
T["sub_invocation_enma"] = {
    { "use", "Désigner la cible (combo de trois coups)" },
    { RELANCE, "Kongō Rōheki : barrière / la défaire" },
}
T["sub_invocation_limace"] = {
    { "use", "Renvoyer Katsuyu" },
}
T["sub_multiclonage"] = {
    { "bind:clone_return", "Revenir au clone" },
}
T["sub_uchiha_clone_amaterasu"] = {
    { "use", "Maintenir : retour" },
}
T["sub_lien_ame"] = {
    { "touche:I", "Transposition" },
    { "touche:T", "Rejoindre le jumeau" },
}
-- Relancer en visant un porteur de SA limace la reprend, sans cout.
T["sub_katsuyu_symbiose"] = {
    { RELANCE, "Reprendre sa limace" },
}
T["sub_juken_parfait"] = {
    { "use", "Dash" },
    { RELANCE, "Couper le mode" },
}
T["sub_meteore_volcanique"] = {
    { "attack2", "Charger puis lâcher" },
}
T["sub_petale_rose"] = {
    { "touche:E", "Changer de mode" },
}
T["sub_shting"] = {
    { "attack", "Coup de bâton" },
}
T["sub_shting_soft"] = {
    { "attack", "Coup de bâton" },
}

-- Sub-jutsus : ce que la relance arrete ------------------------------------------

local RELANCE_SEULE = {
    sub_aura_soin = "Désactiver l'aura",
    sub_hozuki_corne_sang_pur = "Désactiver la corne",
    sub_isobu_aura_chakra = "Désactiver l'aura",
    sub_isobu_aura_chakra_pvp = "Désactiver l'aura",
    sub_shukaku_aura_bestiale = "Désactiver l'aura",
    sub_shukaku_aura_bestiale_pvp = "Désactiver l'aura",
    sub_mode_ermite_araignee = "Quitter le mode",
    sub_mode_ermite_crapaud = "Quitter le mode",
    sub_mode_ermite_limace = "Quitter le mode",
    sub_ermite_singe_mode = "Quitter le mode",
    sub_mode_ermite_scorpion = "Quitter le mode",
    sub_mode_ermite_serpent = "Quitter le mode",
    sub_parade_mugen = "Libérer l'énergie",
    sub_poing_hache_destructeur = "Désactiver",
    sub_voie_du_fer = "Désactiver",
    sub_genjutsu = "Briser l'illusion",
    sub_aura_rp = "Retirer la pression",
    sub_invisibilite = "Redevenir visible",
    sub_itononome = "Ouvrir le cercueil",
}
for cle, texte in pairs(RELANCE_SEULE) do
    T[cle] = T[cle] or { { RELANCE, texte } }
end

-- Clans -------------------------------------------------------------------------
--
-- « SOURIS » : la technique suit le regard, aucune touche a presser — c'est
-- justement ce qu'on ne devine pas.
local VISEE = "touche:SOURIS"

T["sub_ketsuryugan"] = {
    { "use", "Hémorragie" },
    { RELANCE, "Désactiver" },
}
T["chinoike_ketsuryugan"] = T["sub_ketsuryugan"]
T["chinoike_dragon"] = {
    { VISEE, "Diriger le dragon" },
}
T["fuma_etranglement"] = {
    { "use", "Relâcher la cible" },
}
T["hoshigaki_hamecon"] = {
    { "use", "Tirer la proie" },
}
T["hoshigaki_metamorphose"] = {
    { "use", "Dévorer" },
    { "touche:H", "Quitter la forme" },
}
T["hoshigaki_megalodon"] = {
    { VISEE, "Diriger le requin" },
}
T["hoshigaki_traque_aqueuse"] = {
    { VISEE, "Diriger" },
}
T["hozuki_clone_eau"] = {
    { "use", "Maintenir : dissiper" },
}
T["inuzuka_two_headed_wolf"] = {
    { "attack", "Morsure" },
    { "attack2", "Rugissement" },
    { "reload", "Charge (une fois)" },
}
T["inuzuka_beast_mode"] = {
    { RELANCE, "Désactiver" },
}
T["inuzuka_beast_scent"] = {
    { RELANCE, "Désactiver" },
}
T["karatachi_kirisogan"] = {
    { "reload", "Verrouiller la cible" },
    { RELANCE, "Désactiver" },
}
T["sub_kirisogan"] = T["karatachi_kirisogan"]
T["karatachi_execution_fractale"] = {
    { "use", "Lancer la couronne" },
}
T["karatachi_deplacement_basilic"] = {
    { "use", "Descendre" },
}
T["kibutsuji_armure_chaos"] = {
    { "attack", "Taillade" },
}
T["mugen_ailes_buken"] = {
    { "attack", "Tirer" },
    { "speed", "Dash" },
    MONTER,
}
T["nara_kagemane"] = {
    { "reload", "Rappeler l'ombre" },
    { VISEE, "Guider l'ombre" },
}
T["aburame_mouchard"] = {
    { { "jump", "duck" }, "Monter / descendre" },
    { "attack", "Se poser et marquer" },
    { "use", "Retour au corps" },
}
T["aburame_essaim"] = {
    { "use", "Ruee sur la cible" },
}
T["aburame_ruche"] = {
    { "use", "Sortir de la ruche" },
}
T["sub_trame_forme"] = {
    { "attack", "Enchainement" },
    { "attack2", "Projection" },
    { "use", "Sphere" },
    { "reload", "Forme humaine" },
    { "jump", "Bond" },
}
T["sub_trame_eveil"] = {
    { "attack", "Griffes" },
}
T["shikamatsu_genin"] = {
    { "touche:ZQSD", "La cible vous imite" },
}
T["shikamatsu_chunin"] = {
    { "use", "Désigner la cible" },
}
T["shikamatsu_tokubetsu"] = {
    { "use", "Capturer la cible" },
}
T["shikamatsu_jonin"] = {
    { "use", "Attaque spéciale" },
}
T["shikamatsu_rang_s"] = {
    { "attack2", "Combo de l'armée" },
    { "use", "Désigner la cible" },
}
T["uchiha_susano_armure"] = {
    { "attack", "Enchaînement" },
    { "attack2", "Saisie / coup lourd" },
}
T["uchiha_susano_complet"] = {
    { "attack", "Premier coup" },
    { "attack2", "Second coup" },
}
T["uchiha_susano_parfait"] = {
    { "use", "Air / sol" },
    { "touche:R", "Flèche d'Amaterasu" },
    { "attack", "Frappe" },
    MONTER,
}
T["uzumaki_sceau"] = {
    { VISEE, "Diriger la ruée" },
}
T["kaguya_poing_os"] = {
    { VISEE, "Diriger la ruée" },
}
T["yamanaka_geole_paille"] = {
    { RELANCE, "Poser, entrer, sortir" },
    { "touche:G", "Revenir au corps" },
}
T["yamanaka_sonde_mentale"] = {
    { "attack", "Sonder une zone" },
    { { "touche:Z", "touche:S" }, "Zoom" },
    { "touche:R", "Parler" },
    { "touche:G", "Remonter" },
}
T["yamanaka_telepathie"] = {
    { RELANCE, "Gérer les liens" },
}
T["yamanaka_transposition"] = {
    { "touche:ZQSD", "Piloter le corps" },
}

-- Kekkei Genkai ----------------------------------------------------------------

T["inkuton_gardien"] = {
    { "touche:E", "Ordre d'attaque" },
}
T["inkuton_oiseaux"] = {
    { "use", "Saisir / lâcher" },
    { "attack", "Piqué final" },
    MONTER,
    { VISEE, "Diriger" },
}
T["mokuton_golem"] = {
    { "attack", "Frappe" },
    { "attack2", "Frappe lourde" },
    { "use", "Ronces" },
    { RELANCE, "Se détransformer" },
}
T["mokuton_miriade"] = {
    { "attack", "Mille mains" },
}
T["sakin_golem"] = {
    { "attack", "Au sommet : bras" },
    { "attack2", "Au sommet : revers" },
    { "reload", "Au sommet : sceau" },
    { "touche:E", "Avalanche / rentrer" },
}
T["sakin_nuage"] = {
    { "touche:E", "Diriger les soldats" },
}
T["sakin_trap"] = {
    { "touche:E", "Écraser plus tôt" },
}
T["sakin_vague"] = {
    { VISEE, "Diriger" },
    MONTER,
    { "touche:E", "Descendre du nuage" },
}
T["bakuton_araignee"] = {
    { "duck", "Au lancer : possession" },
    { "touche:ZQSD", "Piloter" },
    { "use", "Exploser" },
}
T["bakuton_vol"] = {
    { "touche:E", "Larguer / remonter" },
    MONTER,
}
T["shoton_armure"] = {
    { "touche:E", "Dash (coûte des PV)" },
}
T["shoton_dragon"] = {
    { "touche:E", "Projeter le dragon" },
    { VISEE, "Diriger" },
}
T["yoton_cendre"] = {
    { "use", "Faire détoner" },
}
T["yoton_golem"] = {
    { "attack", "Frappe" },
    { "attack2", "Onde de lave" },
}
T["yoton_visage"] = {
    { { "touche:↑", "touche:↓" }, "Distance" },
}
T["kami_roues"] = {
    { "touche:E", "Rappel" },
}
T["kami_cocon"] = {
    { "touche:E", "Libérer" },
}
T["kami_faucheuse"] = {
    { "touche:F", "Combo aérien" },
    { "speed", "Vol rapide" },
    MONTER,
}
T["kuton_ph_3"] = {
    { "use", "Orienter la sortie" },
}
T["kuton_ph_2"] = {
    { VISEE, "Diriger le rayon" },
}
T["meiton_capture"] = {
    { RELANCE, "Renvoyer la technique" },
}
T["sub_jiton_assaut"] = {
    { "attack", "Tirer" },
    { "speed", "Dash" },
    MONTER,
}
T["sub_jiton_clone"] = {
    { "attack2", "Rediriger" },
}
T["sub_jiton_poings"] = {
    { "attack", "Lancer un poing" },
}
T["sokuton_1"] = {
    { "use", "Cibler puis lancer" },
    { VISEE, "Marquer les cibles" },
}
T["sokuton_5"] = {
    { "use", "Poing (au sol)" },
    { "jump", "Sauter : +charge" },
}
T["taiton_4"] = {
    { "jump", "Saut aérien ×2" },
}
T["taiton_1"] = {
    { VISEE, "Diriger la tornade" },
}
T["ranton_3"] = {
    MONTER,
}

-- ── LA TOUCHE REELLE ───────────────────────────────────────────────────────

local LIAISONS = {
    use = "+use", reload = "+reload", attack = "+attack", attack2 = "+attack2",
    jump = "+jump", duck = "+duck", speed = "+speed", walk = "+walk",
}
local DEFAUTS = {
    use = "E", reload = "R", attack = "CLIC G", attack2 = "CLIC D",
    jump = "ESPACE", duck = "CTRL", speed = "MAJ", walk = "ALT",
}
-- Noms moteur -> ce qu'on lit sur un clavier francais.
local NOMS = {
    MOUSE1 = "CLIC G", MOUSE2 = "CLIC D", MOUSE3 = "CLIC M", MOUSE4 = "SOURIS 4", MOUSE5 = "SOURIS 5",
    MWHEELUP = "MOLETTE ↑", MWHEELDOWN = "MOLETTE ↓",
    SPACE = "ESPACE", SHIFT = "MAJ", LSHIFT = "MAJ", RSHIFT = "MAJ",
    CTRL = "CTRL", LCTRL = "CTRL", RCTRL = "CTRL", ALT = "ALT", LALT = "ALT", RALT = "ALT",
    TAB = "TAB", ENTER = "ENTRÉE", BACKSPACE = "RETOUR",
}

local function Affichage(nomMoteur)
    if not isstring(nomMoteur) or nomMoteur == "" then return nil end
    local k = string.upper(nomMoteur)
    return NOMS[k] or k
end

--- Le texte de la touche a afficher pour une commande, chez ce joueur.
function ARK_COMBAT.NomCommande(commande)
    if not isstring(commande) then return "?" end
    local cmd = LIAISONS[commande]
    if cmd then
        return Affichage(input.LookupBinding(cmd, true)) or DEFAUTS[commande]
    end
    if commande:sub(1, 7) == "touche:" then
        return Affichage(commande:sub(8)) or "?"
    end
    if commande:sub(1, 5) == "bind:" then
        -- La touche choisie dans le menu des touches, ou celle par defaut.
        local id = commande:sub(6)
        local k = Ark_GetKeyForAction and Ark_GetKeyForAction(id)
        return Affichage(k) or "?"
    end
    return Affichage(commande) or "?"
end

-- Une commande, ou plusieurs dans une meme pastille : { "jump", "duck" }
-- s'affiche « ESPACE / CTRL » ; avec "+" en troisieme champ, « CTRL + E ».
local function Touches(cmd, liaison)
    if isstring(cmd) then return ARK_COMBAT.NomCommande(cmd) end
    if not istable(cmd) or not cmd[1] then return nil end
    local t = {}
    for i = 1, #cmd do t[i] = ARK_COMBAT.NomCommande(cmd[i]) end
    return table.concat(t, liaison == "+" and " + " or " / ")
end

--- Les consignes d'une technique, touches resolues : { {touche=, texte=}, ... }
-- ou nil. Appele au choix du slot, jamais par image.
function ARK_COMBAT.Consignes(jutsuKey)
    if not isstring(jutsuKey) then return nil end
    local data = ARK_COMBAT.JutsuDataCache and ARK_COMBAT.JutsuDataCache[jutsuKey]
    local brut = (istable(data) and istable(data.consignes) and data.consignes) or T[jutsuKey]
    local out = {}
    if istable(brut) then
        for i = 1, #brut do
            local c = brut[i]
            local touche = istable(c) and isstring(c[2]) and Touches(c[1], c[3])
            if touche then out[#out + 1] = { touche = touche, texte = c[2] } end
        end
    end
    -- Les techniques « a tiroir » (soin ou degats) basculent toutes par la
    -- meme touche, lue en dur par la barre : on n'a pas a les recopier ici.
    if ARK_JUTSU_MODE and ARK_JUTSU_MODE.EstATiroir and ARK_JUTSU_MODE.EstATiroir(jutsuKey) then
        local infos = ARK_JUTSU_MODE.Techniques and ARK_JUTSU_MODE.Techniques[jutsuKey]
        out[#out + 1] = { touche = "E", texte = (istable(infos) and infos.aide) or "Mode soin / dégâts" }
    end
    -- Spheres gravitationnelles : en vol, Espace / Ctrl et le sprint.
    if jutsuKey == "sub_ohirume" then
        local lp = LocalPlayer()
        local enVol = IsValid(lp) and lp:GetNWBool("ArkOhirumeVol", false)
        if enVol then
            out[#out + 1] = { touche = Touches({ "jump", "duck" }), texte = "Monter / descendre" }
            out[#out + 1] = { touche = Touches("speed"), texte = "Vol rapide" }
        end
    end
    return out[1] and out or nil
end

