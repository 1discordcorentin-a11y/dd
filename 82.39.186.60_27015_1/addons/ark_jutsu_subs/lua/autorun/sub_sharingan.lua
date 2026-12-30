-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_sharingan.lua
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

AddCSLuaFile()
-- Lueur d'yeux commune aux 6 Mangekyou : pas de handler proprietaire, c'est
-- la pupille unifiee qui l'embarque. Idem pour le plan d'eveil.
AddCSLuaFile("autorun/client/cl_mangekyo_eye_glow.lua")
AddCSLuaFile("autorun/client/cl_ms_awaken.lua")

-- ─────────────────────────────────────────────────────────────────
-- Filtre de familles copiables par le Sharingan
-- ─────────────────────────────────────────────────────────────────
-- Le Sharingan ne copie QUE ce qui s'apprend : natures, sub-jutsus "classiques",
-- taijutsu, kenjutsu et techniques de classe. Tout ce qui se transmet par le sang
-- (Kekkei Genkai, arbres de clan) ou qui est attribue hors progression (outils
-- staff, techniques cachees) est refuse.
--
-- Historique : ce filtre etait IMPLICITE (les arbres KG et de clan n'etaient pas
-- parcourus -> le rang restait nil -> l'appelant refusait la copie). Le rendre
-- EXPLICITE evite qu'un futur ajout d'arbre de recherche ne le recasse.
-- Ces helpers sont SHARED a dessein : le gate autoritaire est cote serveur
-- (net.Receive), l'UI client s'en sert juste pour ne pas afficher un faux succes.

-- Familles hereditaires : Kekkei Genkai + jutsu_tree des clans. Jamais copiables.
local function IsHereditaryJutsu(jutsuId)
    if istable(ARK_KEKKEI_GENKAI_TREES) then
        for _, tree in pairs(ARK_KEKKEI_GENKAI_TREES) do
            if istable(tree) and tree[jutsuId] then return true end
        end
    end
    if istable(ARK_CLANS) then
        for _, clan in pairs(ARK_CLANS) do
            if istable(clan) and istable(clan.jutsu_tree) and clan.jutsu_tree[jutsuId] then
                return true
            end
        end
    end
    return false
end

-- SUB_JUTSU_TREE est une table fourre-tout : elle heberge du ninjutsu copiable
-- mais aussi des etats propres au personnage. Categories exclues :
--   "Dojutsu"         -> pupilles : hereditaires / obtenues en RP, jamais copiables
--   "Staff"           -> outils d'administration, hors gameplay
--   "Transformations" -> etats lies au porteur (modes ermites, marques maudites,
--                        metamorphoses, transformations de porteur)
local SUB_CATEGORY_BLACKLIST = {
    ["Dojutsu"]         = true,
    ["Staff"]           = true,
    ["Transformations"] = true,
}

-- Techniques de Kekkei Genkai HEBERGEES dans SUB_JUTSU_TREE (portees en sub-jutsu
-- pour l'UI, mais qui restent hereditaires) : la boucle KG ci-dessus ne les voit pas.
local SUB_HEREDITARY_IDS = {
    ["mokuton_miriade"] = true,
}

-- ─────────────────────────────────────────────────────────────────
-- Techniques EXCLUSIVES DE CLAN hebergees dans SUB_JUTSU_TREE
-- ─────────────────────────────────────────────────────────────────
-- Elles ne vivent PAS dans ARK_CLANS[*].jutsu_tree : elles sont declarees comme
-- des sub-jutsus ordinaires, et seule l'attribution (setclan + givesubjutsu) les
-- reserve a un clan. IsHereditaryJutsu ne peut donc pas les voir, et sans le
-- filtre ci-dessous le Sharingan les copie : la majorite s'executent alors
-- integralement chez un joueur hors clan (les rares qui ont un garde-fou clan
-- dans leur handler occuperaient quand meme le slot de copie).
--
-- Trois criteres, du plus generique au plus specifique :
--   1. namespace d'icone reserve (convention d'assets "<famille>/<clan>/...")
--   2. tag "[NomDeClan]" en tete de description, valide contre les cles ARK_CLANS
--   3. liste explicite, pour les cas que 1 et 2 ne voient pas
-- 1 et 2 sont des marqueurs de convention, pas des champs semantiques : ils
-- servent de filet pour les futures techniques, la liste 3 reste la reference.

-- Critere 1 : une icone rangee sous un dossier de clan / de KG trahit une
-- technique reservee. Verifie sur l'integralite de SUB_JUTSU_TREE : les 20
-- entrees concernees sont toutes reellement des techniques de clan ou de KG.
local RESTRICTED_ICON_PREFIXES = {
    "ark_clan/",    -- uchiha, hyuga, senju, mugen, chinoike, kibutsuji, izuno...
    "hiddenclan/",  -- clans caches
    "jugo/",        -- clan Jugo
    "ark_kg/",      -- Kekkei Genkai porte en sub-jutsu
}

local function HasRestrictedIconNamespace(node)
    local icon = node.icon
    if not isstring(icon) then return false end
    for _, prefix in ipairs(RESTRICTED_ICON_PREFIXES) do
        if string.sub(icon, 1, #prefix) == prefix then return true end
    end
    return false
end

-- Critere 2 : les techniques de clan a l'icone generique se signalent par un tag
-- "[Clan]" en tete de description. On ne l'accepte que si le tag correspond a un
-- clan REELLEMENT enregistre dans ARK_CLANS, pour ne pas bloquer une description
-- qui commencerait par un crochet quelconque.
local function HasClanTaggedDescription(node)
    if not istable(ARK_CLANS) or not istable(node.levels) then return false end
    for _, lvl in pairs(node.levels) do
        if istable(lvl) and isstring(lvl.description) then
            local tag = string.match(lvl.description, "^%s*%[([^%]]+)%]")
            if tag then
                tag = string.lower(tag)
                for clanName in pairs(ARK_CLANS) do
                    if isstring(clanName) and clanName ~= ""
                       and string.lower(clanName) == tag then
                        return true
                    end
                end
            end
        end
    end
    return false
end

-- Critere 3 : liste explicite. A TENIR A JOUR — toute nouvelle technique reservee
-- a un clan et declaree dans SUB_JUTSU_TREE doit etre ajoutee ici, meme si elle
-- respecte deja le critere 1 ou 2 (icone et description sont cosmetiques : une
-- refonte d'icone ou une reecriture de description ne doit pas rouvrir la faille).
-- Liste etablie en parcourant l'integralite de SUB_JUTSU_TREE.
local SUB_CLAN_EXCLUSIVE_IDS = {
    ["sub_kamui"]                    = true,  -- Uchiha
    ["sub_kamui_intangibility"]      = true,  -- Uchiha
    ["sub_uchiha_clone_amaterasu"]   = true,  -- Uchiha
    ["sub_hyuga_lions_jumeaux"]      = true,  -- Hyuga
    ["sub_hyuga_tigre_zenith"]       = true,  -- Hyuga (29/11/2026)
    ["sub_juken_parfait"]            = true,  -- Hyuga
    ["sub_parade_mugen"]             = true,  -- Mugen
    -- (sub_hoshigaki_requin_bleu, Invocation : Megalodons : passee dans l'arbre du clan
    -- Hoshigaki le 13/11/2026, refusee par IsHereditaryJutsu comme tout arbre de clan.)
    ["hoshigaki_metamorphose"]       = true,  -- Hoshigaki (sub-jutsu depuis le 13/11/2026)
    ["sub_hozuki_corne_sang_pur"]    = true,  -- Hozuki
    ["sub_poing_hache_destructeur"]  = true,  -- Jugo
    ["sub_transfert_cellules_regen"] = true,  -- Jugo
    ["sub_aburame_calvaire"]         = true,  -- Aburame (hijutsu, 24/11/2026)
    -- Deja couvertes par un autre filtre, listees pour que la liste reste la
    -- reference complete si categorie / rang venaient a changer.
    ["sub_propulseurs_chakra"]       = true,  -- Jugo     (categorie "Transformations")
    ["sub_ermite_senju"]             = true,  -- Senju    (categorie "Transformations")
    ["sub_chinoike_golem_sang"]      = true,  -- Chinoike (rang X, hors filtre de rang)
}

-- Critere 4 : ni hereditaire ni de clan, mais retirees de la copie par
-- decision de jeu. La Voie du Fer : « fait en sorte que les Uchiha ne
-- peuvent pas copier la Voie du Fer », 25 septembre 2026.
local SUB_NON_COPIABLE_IDS = {
    ["sub_trame_souris"] = true,
    ["sub_trame_queue"] = true,
    ["sub_trame_assaut"] = true,
    ["sub_trame_chute"] = true,
    ["sub_trame_forme"] = true,
    ["sub_trame_eveil"] = true,
    ["sub_voie_du_fer"] = true,
    -- La Voie du Fer en jeu depuis le 28/09 est celle du kenjutsu expert (report #43).
    ["ken_expert_voie_fer"] = true,
    -- Les petites limaces de soin : reservees au Mode Ermite Limace, 8 octobre 2026.
    ["sub_katsuyu_symbiose"] = true,
    -- Invocations de Katsuyu (categorie Katsuyu, 25 octobre 2026) : un contrat d'invocation ne se
    -- copie pas. Le coup de talon (sub_ermite_limace_talon), geste de taijutsu, reste copiable.
    ["sub_ermite_limace_bave"]           = true,
    ["sub_ermite_limace_katsuyu"]        = true,
    ["sub_ermite_limace_katsuyu_geante"] = true,
    -- Techniques du Dieu de la Foudre (categorie Hiraishin) : liees aux marques et aux kunai de leur
    -- lanceur, aucune ne se copie.
    ["sub_minato_kunai"]     = true,
    ["sub_minato_kunai_tp"]  = true,
    ["sub_minato_eclair"]    = true,
    ["sub_minato_etoile"]    = true,
    ["sub_minato_ascension"] = true,
    ["sub_minato_tempete"]   = true,
    -- Techniques de l'ermite crapaud : crapauds invoques ou d'epaule, liees au mode ermite, aucune ne se copie.
    ["sub_ermite_crapaud_huile"]     = true,
    ["sub_ermite_crapaud_bain"]      = true,
    ["sub_ermite_crapaud_gamachu"]   = true,
    ["sub_ermite_crapaud_chant"]     = true,
    ["sub_ermite_crapaud_gamabunta"] = true,
    -- Techniques de l'ermite serpent : serpents du corps, invocations et senpo, aucune ne se copie.
    ["sub_ermite_serpent_bras"]       = true,
    ["sub_ermite_serpent_aoda"]       = true,
    ["sub_ermite_serpent_puits"]      = true,
    ["sub_ermite_serpent_pluie"]      = true,
    ["sub_ermite_serpent_aoda_geant"] = true,
    -- Saiken (05/12/2026) : le chakra d'un bijū scelle en son hote, rien ne se copie.
    ["sub_saiken_manteau"] = true,
    ["sub_saiken_bulles"]  = true,
    ["sub_saiken_prison"]  = true,
    ["sub_saiken_liquide"] = true,
    ["sub_saiken_gueule"]  = true,
    ["sub_saiken_forme"]   = true,
    -- Fuinjutsu des bijū (05/12/2026) : techniques RP donnees par le staff.
    ["sub_fuinjutsu_scellement"] = true,
    ["sub_fuinjutsu_gedo"]       = true,
}

-- true = la technique sub ne doit jamais etre copiable.
local function IsSubJutsuCopyBlacklisted(jutsuId, node)
    if SUB_HEREDITARY_IDS[jutsuId] then return true end
    if SUB_NON_COPIABLE_IDS[jutsuId] then return true end
    if SUB_CLAN_EXCLUSIVE_IDS[jutsuId] then return true end
    if not istable(node) then return false end

    -- Reservee a un clan : hereditaire au meme titre qu'un arbre ARK_CLANS.
    if HasRestrictedIconNamespace(node) then return true end
    if HasClanTaggedDescription(node) then return true end

    -- Attribuee par le staff : hors progression, donc hors copie.
    if node.admin_only then return true end
    -- Outils du personnel de l'hopital (Radiographie, Chirurgie) : donnes par
    -- l'embauche, et leur lanceur refuse quiconque n'est pas soignant. Copies,
    -- ils occupaient le slot sans jamais rien faire.
    if node.slot_medical then return true end
    -- no_scroll : "s'obtient par le RP / la naissance / le vol de pupille, pas en
    -- lisant un rouleau" -> par definition non apprenable, donc non copiable.
    if node.no_scroll then return true end
    -- hidden : absente de l'arbre visible, jamais acquise par progression normale.
    if node.hidden then return true end

    if isstring(node.category) and SUB_CATEGORY_BLACKLIST[node.category] then return true end
    -- Auras liees au porteur (eq_category "aura_*") : etat de porteur, pas une technique.
    if isstring(node.eq_category) and string.sub(node.eq_category, 1, 5) == "aura_" then return true end

    return false
end

-- Rend le rang de la technique ET le grade requis pour l'apprendre. Le second
-- retour est ce qui decide de la copie (ARK_CanCopyJutsuGrade) ; le rang ne sert
-- plus que de repli pour les arbres qui ne declarent pas de prereq_grade.
function ARK_Sharingan_FindJutsuRank(jutsuId)
    if not isstring(jutsuId) or jutsuId == "" then return nil end

    -- TECHNIQUE RETIREE DU JEU (`hide_from_inventory`, sh_ark_retirees.lua) : ni copiee, ni
    -- lancee depuis une copie (le lancer de la copie revalide par cette fonction). Le lancer
    -- d'une copie appelle le handler directement, sans passer par la barre (13/11/2026).
    if ARK_EstTechniqueRetiree and ARK_EstTechniqueRetiree(jutsuId) then return nil end
    -- BLACKLIST DURE en tete : KG + arbres de clan. nil = copie refusee par l'appelant.
    if IsHereditaryJutsu(jutsuId) then return nil end
    -- Retraits par decision de jeu : valent pour tous les arbres (kenjutsu, taijutsu, classe).
    if SUB_NON_COPIABLE_IDS[jutsuId] then return nil end
    -- Voie experte (kenjutsu ET taijutsu) : non copiable, par decision du
    -- 11/11/2026. Le marqueur est celui des deux voies (`expert = true` dans
    -- l'arbre), jamais une liste a part. Les techniques de CLASSE restent
    -- copiables. Fonction partagee : les deux modules sont charges des deux
    -- cotes bien avant la premiere copie, le garde couvre un rechargement.
    if (ARK_KEN_EXPERT and ARK_KEN_EXPERT.EstTechniqueExpert and ARK_KEN_EXPERT.EstTechniqueExpert(jutsuId))
    or (ARK_TAI_EXPERT and ARK_TAI_EXPERT.EstTechniqueExpert and ARK_TAI_EXPERT.EstTechniqueExpert(jutsuId)) then
        return nil
    end

    -- Natures
    if JUTSU_SKILL_TREES then
        for _, tree in pairs(JUTSU_SKILL_TREES) do
            local node = tree[jutsuId]
            if node then return node.rank, node.prereq_grade end
        end
    end
    -- Sub-jutsus (Rasengan, Chidori, invocations...) hors categories non copiables
    if SUB_JUTSU_TREE and SUB_JUTSU_TREE[jutsuId] then
        local node = SUB_JUTSU_TREE[jutsuId]
        if IsSubJutsuCopyBlacklisted(jutsuId, node) then return nil end
        return node.rank, node.prereq_grade
    end
    -- Taijutsu / Kenjutsu (base + expert)
    if TAIJUTSU_TREE and TAIJUTSU_TREE[jutsuId] then
        return TAIJUTSU_TREE[jutsuId].rank, TAIJUTSU_TREE[jutsuId].prereq_grade
    end
    if KENJUTSU_TREE and KENJUTSU_TREE[jutsuId] then
        return KENJUTSU_TREE[jutsuId].rank, KENJUTSU_TREE[jutsuId].prereq_grade
    end
    if KENJUTSU_EXPERT_TREE and KENJUTSU_EXPERT_TREE[jutsuId] then
        return KENJUTSU_EXPERT_TREE[jutsuId].rank, KENJUTSU_EXPERT_TREE[jutsuId].prereq_grade
    end
    if BUKIJUTSU_TREE and BUKIJUTSU_TREE[jutsuId] then
        return BUKIJUTSU_TREE[jutsuId].rank, BUKIJUTSU_TREE[jutsuId].prereq_grade
    end
    -- Techniques de classe
    if CLASS_SKILL_TREES then
        for _, cls in pairs(CLASS_SKILL_TREES) do
            if cls.jutsus and cls.jutsus[jutsuId] then
                return cls.jutsus[jutsuId].rank, cls.jutsus[jutsuId].prereq_grade
            end
        end
    end
    return nil
end

-- ─────────────────────────────────────────────────────────────────
-- Ce que le Sharingan voit : portee et ligne de vue de la copie
-- ─────────────────────────────────────────────────────────────────
-- LA MEME REGLE DES DEUX COTES. Le client s'en sert pour choisir sa cible et
-- refuser tout de suite ce que le serveur refuserait ; le serveur la rejoue a
-- la reception, avec une marge de latence sur la distance. Sans ca, un client
-- modifie annoncait n'importe quelle cible, ou aucune.
local COPY_MAX_DIST = 4000
ARK_SHARINGAN_COPY_DIST = COPY_MAX_DIST   -- lu par sv_combat_menu.lua : qui recoit la technique en main

-- Un mur du monde entre les yeux du copieur et la cible bloque la copie ; les
-- props ne comptent pas. Tete puis torse : une cible a moitie a couvert reste vue.
local function SharinganLigneLibre(a, b)
    return not util.TraceLine({ start = a, endpos = b, mask = MASK_SOLID_BRUSHONLY }).Hit
end

local function SharinganVoitCible(ply, target)
    local eye = ply:EyePos()
    return SharinganLigneLibre(eye, target:EyePos())
        or SharinganLigneLibre(eye, target:WorldSpaceCenter())
end

if SERVER then

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

util.AddNetworkString("Ark_Sharingan_SetCopiedJutsu")
util.AddNetworkString("Ark_Sharingan_CopieResultat")

local SafeNetReceive = ARK_SafeNetReceive or include("ark_core/net/sv_safe_receive.lua")

-- Marge de latence sur la portee : la cible a pu avancer entre l'appui et la
-- reception. Au-dela, la cible annoncee n'etait pas a portee.
local COPY_MAX_DIST_SRV_SQR = (COPY_MAX_DIST + 250) * (COPY_MAX_DIST + 250)

-- Cadence propre au message : le client ne l'envoie qu'au front de la touche.
-- Une rafale ne doit pas faire tourner le filtre de familles en boucle.
local COPY_NET_CADENCE = 0.25

local function GetTargetJutsuLevel(target, jutsu)
    if not IsValid(target) or not jutsu or jutsu == "" then return nil end
    local lvl
    if ARK_GetSubJutsuLevel then
        lvl = ARK_GetSubJutsuLevel(target, jutsu)
        if lvl and lvl > 0 then return lvl end
    end
    if ARK_GetTaiJutsuLevel then
        lvl = ARK_GetTaiJutsuLevel(target, jutsu)
        if lvl and lvl > 0 then return lvl end
    end
    if ARK_GetKenJutsuLevel then
        lvl = ARK_GetKenJutsuLevel(target, jutsu)
        if lvl and lvl > 0 then return lvl end
    end
    if ARK_GetClassJutsuLevel then
        lvl = ARK_GetClassJutsuLevel(target, jutsu)
        if lvl and lvl > 0 then return lvl end
    end
    -- Sur-ensemble, en dernier : c'est le seul accesseur qui lit les natures.
    -- Sans lui, aucune des quatre fonctions ci-dessus ne rendait de niveau pour
    -- un jutsu de nature et le repli attribuait le max_level de la technique :
    -- la Boule electrique d'un genin niveau 1 se copiait au niveau 5.
    if ARK_GetJutsuLevel then
        lvl = ARK_GetJutsuLevel(target, jutsu)
        if lvl and lvl > 0 then return lvl end
    end
    return nil
end

--- La copie elle-meme. Vrai si elle a pris ; le receveur en informe le client.
local function Copier(ply)
    if not IsValid(ply) or not ply:Alive() then return false end

    if not ply:GetNWBool("SharinganActive", false) then return false end

    local now = CurTime()

    -- Anti-faille (copie infinie) : cooldown de copie AUTORITAIRE cote serveur,
    -- conserve a travers les desactivations/reactivations du Sharingan.
    if ply.Ark_Sharingan_NextCopy and now < ply.Ark_Sharingan_NextCopy then return false end

    local jutsu = net.ReadString() or ""
    if jutsu == "" then return false end
    local target = net.ReadEntity()

    -- LE CLIENT DESIGNE, LE SERVEUR CONSTATE. La cible doit etre un autre joueur
    -- vivant, dans ce monde, a portee et a vue ; la technique copiee est celle
    -- qu'elle tient en main COTE SERVEUR, et son niveau est le sien. Avant, une
    -- cible nulle et un nom de technique au choix donnaient n'importe quelle
    -- technique copiable au niveau maximal, sans que personne ne l'ait montree.
    if not IsValid(target) or not target:IsPlayer() or target == ply or not target:Alive() then return false end
    -- personnage d'equilibrage d'un cote, vrai joueur de l'autre : aucun echange (ark_equilibreur)
    if ARK_EquilibrageSepares and ARK_EquilibrageSepares(ply, target) then return false end
    -- On ne copie pas ce qu'on ne voit pas (eclaireur, palourde...).
    if ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(target) then return false end
    if ARK_HyugaHorsDeVue and ARK_HyugaHorsDeVue(target) then return false end
    if ply:GetPos():DistToSqr(target:GetPos()) > COPY_MAX_DIST_SRV_SQR then return false end
    if not SharinganVoitCible(ply, target) then return false end

    if target:GetNWString("Sharingan_Copied_TargetJutsu", "") ~= jutsu then return false end

    if jutsu:sub(1, 9) == "tai_gate_" then return false end

    local jutsuRank, jutsuPrereqGrade = ARK_Sharingan_FindJutsuRank(jutsu)
    if not jutsuRank then return false end

    local playerGrade = ply.Ark_CharacterData and ply.Ark_CharacterData.ark_grade or "genin"
    if not ARK_CanCopyJutsuGrade(playerGrade, jutsuPrereqGrade, jutsuRank) then
        return false
    end

    -- Pas de niveau connu chez la cible = rien a copier. Plus aucun repli sur le
    -- niveau maximal de la technique.
    local copiedLevel = tonumber(GetTargetJutsuLevel(target, jutsu))
    if not copiedLevel or copiedLevel < 1 then return false end
    copiedLevel = math.floor(copiedLevel)

    ply.Ark_Sharingan_CopiedLevel = copiedLevel
    ply:SetNWString("Sharingan_CopiedJutsuID", jutsu)
    ply:SetNWInt("Sharingan_CopiedJutsuLevel", copiedLevel)

    -- Cooldown de copie lu depuis la config sub_sharingan via GetJutsuConfig
    -- -> applique automatiquement les overrides du panel d'equilibrage
    -- (cle EQ : sub_sharingan_copy_cooldown_lv<n>).
    local slvl = ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, "sub_sharingan") or 1
    local scfg = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig
        and ARK_SUBJUTSU_SV.GetJutsuConfig("sub_sharingan", slvl)
    local copyCd = (scfg and tonumber(scfg.copy_cooldown)) or ply:GetNWFloat("Sharingan_CopyCooldownSecs", 30) or 30
    ply.Ark_Sharingan_NextCopy = CurTime() + copyCd
    ply:SetNWFloat("Sharingan_CopyNextAt", ply.Ark_Sharingan_NextCopy)
    -- LA RECHARGE DE COPIE SE VOIT. Elle ne se signalait que par un bip au
    -- refus : aucune barre, aucun chiffre (7 octobre 2026).
    if ARK_StartDuration then
        ARK_StartDuration(ply, "sharingan_copie", "Copie Sharingan", copyCd, Color(200, 40, 40))
    end

    print(string.format("[ARK Sharingan] %s a copie '%s' de %s (niveau: %d)",
        ply:Nick(), jutsu,
        (IsValid(target) and target:Nick()) or "?",
        copiedLevel))
    return true
end

-- LE CLIENT N'ECRIT PLUS LA COPIE LUI-MEME. Il posait Sharingan_CopiedJutsuID
-- AVANT la reponse : quand le serveur refusait (cible hors de vue de SON cote,
-- niveau introuvable, technique deja changee chez la cible...), le slot montrait
-- une copie qui n'existait pas, et l'appui eteignait le Sharingan au lieu de
-- lancer quoi que ce soit (report du 14 octobre 2026). Le serveur repond, le
-- client joue le son, et le slot n'affiche que ce que le serveur a pose.
SafeNetReceive("Ark_Sharingan_SetCopiedJutsu", function(_, ply)
    if not IsValid(ply) then return end
    local now = CurTime()
    if (ply._SharinganCopyNet or 0) > now then return end   -- rafale : pas de reponse
    ply._SharinganCopyNet = now + COPY_NET_CADENCE
    local ok = Copier(ply) == true
    net.Start("Ark_Sharingan_CopieResultat")
        net.WriteBool(ok)
    net.Send(ply)
end)

local JUTSU_ID = "sub_sharingan"

local function SharinganEyePathForLevel(lvl)

    lvl = math.Clamp(tonumber(lvl) or 1, 1, 3)
    return "models/ark_characters/ark_uchiha/ark_sharingan_" .. lvl
end

local function EnableSharingan(ply, stats, jutsuLevel)
    ply.Ark_Runtime = ply.Ark_Runtime or {}
    ply.Ark_Runtime.SpeedLayers      = ply.Ark_Runtime.SpeedLayers      or {}
    ply.Ark_Runtime.DamageLayers     = ply.Ark_Runtime.DamageLayers     or { physical = {}, jutsu = {} }
    ply.Ark_Runtime.ResistanceLayers = ply.Ark_Runtime.ResistanceLayers or { physical = {}, jutsu = {} }

    local buffs = stats.buffs
    if type(buffs) ~= "table" then
        buffs = {
            dmg_physical = 0,
            dmg_jutsu = 0,
            resistance = 0,
            speed_bonus = 0,
        }
    end
    local dmgPhys = (buffs.dmg_physical or 0) * 0.01
    local dmgJutsu= (buffs.dmg_jutsu   or 0) * 0.01
    local resist  = (buffs.resistance  or 0) * 0.01

    local speedBonus = buffs.speed_bonus or 0
    ply.Ark_Runtime.SpeedLayers.sharingan = speedBonus
    ply.Ark_Runtime.DamageLayers.physical.sharingan       = dmgPhys
    ply.Ark_Runtime.DamageLayers.jutsu.sharingan          = dmgJutsu
    ply.Ark_Runtime.ResistanceLayers.physical.sharingan   = resist
    ply.Ark_Runtime.ResistanceLayers.jutsu.sharingan      = resist

    ARK_RecalculateFinalSpeed(ply)
    ARK_RecalculateFinalResistance(ply)

    if ply.Ark_CharacterData then
        ply.SharinganOriginalEyes = {
            left  = ply.Ark_CharacterData.ark_eye_submat_left,
            right = ply.Ark_CharacterData.ark_eye_submat_right
        }

        local eyeMat = SharinganEyePathForLevel(jutsuLevel)
        local char = table.Copy(ply.Ark_CharacterData)
        char.ark_eye_submat_left  = eyeMat
        char.ark_eye_submat_right = eyeMat
        ARK_SendCharacterUpdate(nil, ply, char, true)
    end

    return true
end

local function DisableSharingan(ply)
    if not IsValid(ply) then return end

    ply:SetNWBool("SharinganActive", false)
    if ARK_UnregisterSharinganActive then ARK_UnregisterSharinganActive(ply) end
    timer.Remove("SharinganChakraDrain_" .. ply:EntIndex())

    if ply.Ark_Runtime then
        if ply.Ark_Runtime.SpeedLayers then
            ply.Ark_Runtime.SpeedLayers.sharingan = nil
        end
        if ply.Ark_Runtime.DamageLayers then
            if ply.Ark_Runtime.DamageLayers.physical then
                ply.Ark_Runtime.DamageLayers.physical.sharingan = nil
            end
            if ply.Ark_Runtime.DamageLayers.jutsu then
                ply.Ark_Runtime.DamageLayers.jutsu.sharingan = nil
            end
        end
        if ply.Ark_Runtime.ResistanceLayers then
            if ply.Ark_Runtime.ResistanceLayers.physical then
                ply.Ark_Runtime.ResistanceLayers.physical.sharingan = nil
            end
            if ply.Ark_Runtime.ResistanceLayers.jutsu then
                ply.Ark_Runtime.ResistanceLayers.jutsu.sharingan = nil
            end
        end
        ARK_RecalculateFinalSpeed(ply)
        ARK_RecalculateFinalResistance(ply)
    end

    if ply.Ark_CharacterData and ply.SharinganOriginalEyes then
        ply.Ark_CharacterData.ark_eye_submat_left  = ply.SharinganOriginalEyes.left
        ply.Ark_CharacterData.ark_eye_submat_right = ply.SharinganOriginalEyes.right
        ARK_SendCharacterUpdate(nil, ply, ply.Ark_CharacterData, true)
        ply.SharinganOriginalEyes = nil
    end

    ply:SetNWString("Sharingan_CopiedJutsuID", "")
    ply:SetNWString("Sharingan_CopiedJutsuID_LastCast", "")
    ply.Ark_Sharingan_CdSkip = nil
    ply:SetNWInt("SharinganActiveLevel", 0)
    ply:SetNWFloat("Sharingan_VisionRange", 0)
    ply:SetNWFloat("Sharingan_CopyCooldownSecs", 30)
end

function ARK_DisableSharingan(ply)
    DisableSharingan(ply)
end

local function PerformJutsu(ply, stats)
    if not IsValid(ply) then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1

    if not EnableSharingan(ply, stats, lvl) then
        return
    end

    ply:SetNWBool("SharinganActive", true)
    ply:SetNWInt("SharinganActiveLevel", lvl)
    ARK_ApplyDojutsuVision(ply, JUTSU_ID, "Sharingan_VisionRange", lvl, 2000)
    ply:SetNWFloat("Sharingan_CopyCooldownSecs", stats.copy_cooldown or 30)
    if ARK_RegisterSharinganActive then ARK_RegisterSharinganActive(ply) end
    if ARK_PlaySoundLocal then
        ARK_PlaySoundLocal(ply, "slayn/arkaia/arkaia_x/sharingan.mp3", 75, 100, 1, CHAN_AUTO)
    else
        ply:EmitSound("slayn/arkaia/arkaia_x/sharingan.mp3", 75, 100, 1, CHAN_AUTO)
    end

    local timerName = "SharinganChakraDrain_" .. ply:EntIndex()

    timer.Create(timerName, 1, 0, function()
        if not IsValid(ply) or not ply:GetNWBool("SharinganActive", false) then
            timer.Remove(timerName)
            return
        end

        if not (ARK_DrainPupille or ARK_TryConsumeChakra)(ply, stats.chakra_per_second) then
            if ARK_PlaySoundLocal then
                ARK_PlaySoundLocal(ply, "slayn/arkaia/arkaia_itachi/deactivation.wav", 75, 100)
            else
                ply:EmitSound("slayn/arkaia/arkaia_itachi/deactivation.wav", 75, 100)
            end
            DisableSharingan(ply)
            timer.Remove(timerName)
        end
    end)
end

-- Pupille unique : l'attribut ark_ms (NWString Ark_MS, accordé par /setms)
-- mappe vers le handler du MS. "madara" pilote le module ex-Indra (flag
-- Ark_IndraMSJ_Active conservé). Voir project_uchiha_pupille_unification.
local MS_HANDLER_KEYS = {
    itachi = "sub_mangekyo_sharingan_itachi",
    shisui = "sub_mangekyo_sharingan_shisui",
    sasuke = "sub_mangekyo_sharingan_sasuke",
    madara = "sub_mangekyo_sharingan_indra",
    obito  = "sub_mangekyo_sharingan_obito",
    sarada = "sub_mangekyo_sharingan_sarada",
}

function ARK_ResolveMSHandlerKey(ply)
    if not IsValid(ply) then return nil end
    local t = ply:GetNWString("Ark_MS", "")
    if t == "" and ply.Ark_CharacterData then t = ply.Ark_CharacterData.ark_ms or "" end
    t = string.lower(tostring(t):Trim())
    return MS_HANDLER_KEYS[t]
end

-- Le MS a SES propres stats, sans scaling avec le tomoé ni addition avec le sharingan de base (la pupille
-- délègue, seule la couche du MS s'applique). Depuis le 08/12/2026 (« toutes les techniques doivent être
-- niveau 5 ») il a un VRAI niveau, 1 à 5 : celui de la ligne ark_sub_jutsu de son module (donnée par
-- givesubjutsu ou une montée de suivi, seulement sur le MS que porte le personnage). Sans ligne : niveau 1,
-- comme avant. Borné au plafond de la technique (max_level, plafond du panel compris). Réglable au panel :
-- sub_mangekyo_sharingan_<type>_buffs_<stat>_lv<n>.
function ARK_MS_ResolveLevel(ply, msJID)
    local lvl = ARK_GetSubJutsuLevel and IsValid(ply) and msJID and ARK_GetSubJutsuLevel(ply, msJID)
    lvl = math.floor(tonumber(lvl) or 1)
    local cfg = SUB_JUTSU_TREE and msJID and SUB_JUTSU_TREE[msJID]
    local max = math.max(1, math.floor(tonumber(cfg and cfg.max_level) or 5))
    return math.Clamp(lvl, 1, max)
end

-- ─────────────────────────────────────────────────────────────────
-- Éveil du Mangekyou : yeux clos, caméra qui tourne jusqu'au visage,
-- puis ouverture d'un coup, avec le son et la pupille au même instant.
-- ─────────────────────────────────────────────────────────────────

local MS_ACTIVE_FLAG = {
    sub_mangekyo_sharingan_itachi = "Ark_ItachiMSJ_Active",
    sub_mangekyo_sharingan_shisui = "Ark_ShisuiMSJ_Active",
    sub_mangekyo_sharingan_sasuke = "Ark_SasukeMSJ_Active",
    sub_mangekyo_sharingan_indra  = "Ark_IndraMSJ_Active",
    sub_mangekyo_sharingan_obito  = "Ark_ObitoMSJ_Active",
    sub_mangekyo_sharingan_sarada = "Ark_SaradaMSJ_Active",
}

-- LE PLAN TIENT PLUS LONGTEMPS SUR LES YEUX OUVERTS. L'ouverture tombait à
-- 1,85 s pour un plan de 2,9 s : une seconde de révélation, dont un tiers déjà
-- mangé par le fondu de sortie. On voyait la pupille apparaître et la caméra
-- repartait aussitôt. L'approche ne bouge pas — c'est l'APRÈS qui manquait.
local AWAKEN_CINE_DUR = 3.8   -- durée totale du plan
local AWAKEN_REVEAL   = 1.85  -- instant où les yeux s'ouvrent
-- Les six handlers MS jouent une anim puis attendent avant d'appliquer.
-- On les lance en avance de ce délai pour que le son et la pupille tombent
-- PILE à l'ouverture des yeux, pas après.
local MS_HANDLER_LEAD = 0.55

if SERVER then
    util.AddNetworkString("ARK_MS_Awaken")

    local function ClearAwaken(ply)
        if not IsValid(ply) then return end
        ply.Ark_MSAwaken_Pending = nil
        ply:SetNWFloat("Ark_MSAwaken_Until", 0)

        -- Mourir ou partir en plein plan : le mode combat se rend tout de
        -- suite, sans attendre une fin de plan qui n'arrivera pas.
        timer.Remove("ARK_MSAwaken_Combat_" .. ply:EntIndex())
        if ARK_TransformUnlockCombat then ARK_TransformUnlockCombat(ply) end
    end

    function ARK_MS_PlayAwakening(ply, msKey)
        if not IsValid(ply) or ply.Ark_MSAwaken_Pending then return end

        -- Pré-vérification : sans elle, un lancement refusé plus tard pour
        -- chakra ou cooldown jouerait quand même toute la cinématique pour
        -- ne rien produire à la fin.
        local cfg = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig
            and ARK_SUBJUTSU_SV.GetJutsuConfig(msKey, 1)
        if not cfg then return end
        if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, msKey) then return end
        if ARK_GetChakra and ARK_GetChakra(ply) < (tonumber(cfg.chakra_cost) or 25) then return end

        ply.Ark_MSAwaken_Pending = true
        ply:SetNWFloat("Ark_MSAwaken_Until", CurTime() + AWAKEN_REVEAL)

        -- LE MODE COMBAT S'EFFACE PENDANT TOUT LE PLAN.
        --
        -- La caméra tourne autour d'un personnage qui tient sa garde, arme au
        -- poing : ce n'est pas l'éveil d'une pupille, c'est une pose de duel.
        -- On coupe le mode d'un bout à l'autre du plan et on le REND à la fin.
        --
        -- Par `ARK_TransformLockCombat` / `Unlock`, le couple des métamorphoses
        -- et des menottes : il est idempotent et il mémorise l'état d'avant,
        -- donc un éveil pendant une transformation ne vole pas la restitution.
        if ARK_TransformLockCombat then ARK_TransformLockCombat(ply) end

        net.Start("ARK_MS_Awaken")
            net.WriteFloat(AWAKEN_CINE_DUR)
            net.WriteFloat(AWAKEN_REVEAL)
        net.Send(ply)

        timer.Simple(AWAKEN_REVEAL - MS_HANDLER_LEAD, function()
            if not IsValid(ply) then return end
            ply.Ark_MSAwaken_Pending = nil
            if not ply:Alive() then ClearAwaken(ply) return end

            local fn = ARK_JUTSU_HANDLER[msKey]
            if fn then fn(ply) end
        end)

        -- ET ON LE REND QUAND LE PLAN EST FINI, pas quand la pupille s'allume :
        -- la caméra est encore sur le visage à cet instant-là.
        --
        -- Nommé par joueur : deux éveils qui se suivent (mort, ré-activation)
        -- ne doivent pas laisser un ancien minuteur rendre le mode combat au
        -- milieu du second plan.
        timer.Create("ARK_MSAwaken_Combat_" .. ply:EntIndex(), AWAKEN_CINE_DUR, 1,
            function()
                if not IsValid(ply) then return end
                if ARK_TransformUnlockCombat then ARK_TransformUnlockCombat(ply) end
            end)
    end

    -- Mourir pendant l'éveil laisserait les yeux clos au respawn.
    hook.Add("PlayerDeath", "ARK_MS_Awaken_Clear", ClearAwaken)
    hook.Add("PlayerDisconnected", "ARK_MS_Awaken_ClearDC", ClearAwaken)
end

-- COMBIEN DE TEMPS LE NIVEAU COPIE RESTE LISIBLE APRES LE LANCER. Il mourait a
-- 15 s fixes : une technique qui dure (mode, boules en orbite, invocation) relit
-- son niveau en cours de route, ne trouvait plus rien et s'arretait d'agir. Au
-- moins 15 s, toute la duree configuree de la technique (+5 s), 2 min au plus.
local function FenetreCopie(key, lvl)
    local function niveaux(node) return istable(node) and istable(node.levels) and node.levels or nil end
    local lv
    if istable(JUTSU_SKILL_TREES) then
        for _, t in pairs(JUTSU_SKILL_TREES) do
            if istable(t) and t[key] then lv = niveaux(t[key]) break end
        end
    end
    lv = lv or niveaux(SUB_JUTSU_TREE and SUB_JUTSU_TREE[key]) or niveaux(TAIJUTSU_TREE and TAIJUTSU_TREE[key])
        or niveaux(KENJUTSU_TREE and KENJUTSU_TREE[key]) or niveaux(KENJUTSU_EXPERT_TREE and KENJUTSU_EXPERT_TREE[key])
        or niveaux(BUKIJUTSU_TREE and BUKIJUTSU_TREE[key])
    if not lv and istable(CLASS_SKILL_TREES) then
        for _, c in pairs(CLASS_SKILL_TREES) do
            if istable(c) and istable(c.jutsus) and c.jutsus[key] then lv = niveaux(c.jutsus[key]) break end
        end
    end
    local cfg = lv and (lv[tonumber(lvl) or 1] or lv[1])
    local d = 0
    if istable(cfg) then
        for _, champ in ipairs({ "duration", "duree", "life_time", "lifetime", "duration_no_hit", "max_duration" }) do
            local v = tonumber(cfg[champ])
            if v and v > d then d = v end
        end
    end
    return math.Clamp(d + 5, 15, 120)
end

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end

    -- Si un MS est accordé, la pupille EST ce MS : délègue le toggle au
    -- handler du MS (qui gère buffs/capacité/flag/drain). Sinon sharingan base.
    local msKey = ARK_ResolveMSHandlerKey(ply)
    if msKey and ARK_JUTSU_HANDLER[msKey] then
        -- Seule l'ACTIVATION passe par l'éveil : l'extinction reste immédiate,
        -- personne ne veut trois secondes de cinématique pour ranger sa pupille.
        local flag = MS_ACTIVE_FLAG[msKey]
        local isOn = flag and (ply:GetNWBool(flag, false) or ply[flag])
        if SERVER and not isOn and ARK_MS_PlayAwakening then
            return ARK_MS_PlayAwakening(ply, msKey)
        end
        return ARK_JUTSU_HANDLER[msKey](ply)
    end

    if not ply:GetNWBool("SharinganActive", false) then
        if ply:GetNWBool("Ark_SasukeMSJ_Active", false) or ply.Ark_SasukeMSJ_Active or ply.Ark_SasukeMSJ_Pending
            or ply:GetNWBool("Ark_IndraMSJ_Active", false) or ply.Ark_IndraMSJ_Active or ply.Ark_IndraMSJ_Pending
            or ply:GetNWBool("Ark_ItachiMSJ_Active", false) or ply.Ark_ItachiMSJ_Active or ply.Ark_ItachiMSJ_Pending
            or ply:GetNWBool("Ark_ShisuiMSJ_Active", false) or ply.Ark_ShisuiMSJ_Active or ply.Ark_ShisuiMSJ_Pending
            or ply:GetNWBool("Ark_ObitoMSJ_Active", false) or ply.Ark_ObitoMSJ_Active or ply.Ark_ObitoMSJ_Pending
            or ply:GetNWBool("Ark_SaradaMSJ_Active", false) or ply.Ark_SaradaMSJ_Active or ply.Ark_SaradaMSJ_Pending then
            return
        end
    end

    local copiedJutsu = ply:GetNWString("Sharingan_CopiedJutsuID", "")

    if ply:GetNWBool("SharinganActive", false) then

        if copiedJutsu ~= "" then

            -- Aligne sur le dispatcher officiel (sv_combat_menu) : une technique peut
            -- ne vivre que dans ARK_TAIJUTSU_HANDLER -> fallback sinon elle est copiee
            -- mais ne se declenche jamais.
            local copiedFunc = ARK_JUTSU_HANDLER[copiedJutsu]
                or (ARK_TAIJUTSU_HANDLER and ARK_TAIJUTSU_HANDLER[copiedJutsu])
            -- La copie se revalide AU LANCEMENT, pas seulement a la copie : une
            -- technique retiree de la copie entre-temps (liste mise a jour, copie
            -- faite avant) ne part plus. La copie est consommee sans effet.
            if copiedFunc and not ARK_Sharingan_FindJutsuRank(copiedJutsu) then
                copiedFunc = nil
            end
            -- UNE TECHNIQUE DE LAME COPIEE PART LAME EN MAIN, comme l'originale. Sans
            -- epee, les handlers de kenjutsu retombaient sur leur ancienne version
            -- (pour la Percee du Faucon : l'ancien Rite, sept coups lus dans des champs
            -- que le panel dit « sans effet », donc jamais regles pour ce chemin).
            -- Refus, et la copie est gardee : elle part une fois l'epee equipee.
            local copieDeLame = (KENJUTSU_TREE and KENJUTSU_TREE[copiedJutsu])
                or (KENJUTSU_EXPERT_TREE and KENJUTSU_EXPERT_TREE[copiedJutsu])
            if copiedFunc and copieDeLame and not (ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.ClassiqueDisponible
                    and ARK_KEN_CLASSIC.ClassiqueDisponible(ply)) then
                if ARK_SendNotification then
                    ARK_SendNotification(ply, "Sharingan", "Il faut une épée équipée", "error", 3)
                end
                return
            end
            -- 18/12 (Audit, J01 n.2) : LA COPIE REPASSE PAR LA PORTE DES TECHNIQUES, AVEC SA CLE. Le lanceur commun
            -- (sv_combat_menu.lua) n'a demande CanPlayerUseJutsu que pour « sub_sharingan » : les gardes qui jugent la cle
            -- ne voyaient jamais la technique copiee. Prouve par le code : un Hiden V2 partait copie sans la maitrise du
            -- passif de sa nature (ARK_NV2_HidenMaitre, sv_hiden_maitre.lua : « on ne les lance qu'en etant MAITRE ») ;
            -- l'anti-cumul des boosts (ARK_BOOST_GateCast) et la garde des techniques V2 hors jeu (ARK_NV2_Garde) aussi.
            -- Refusee, la copie est consommee sans effet, comme une technique retiree ; le crochet qui refuse dit pourquoi.
            if copiedFunc and hook.Run("CanPlayerUseJutsu", ply, copiedJutsu) == false then
                copiedFunc = nil
            end
            if copiedFunc then

                ply:SetNWString("Sharingan_CopiedJutsuID_LastCast", copiedJutsu)
                -- Jeton a usage unique lu par ARK_SetJutsuCooldown : une technique
                -- copiee ne pose pas son cooldown sur la barre du copieur. Il est
                -- SEPARE du marqueur ci-dessus, qui doit survivre a la pose du
                -- cooldown pour que les handlers a effet differe (mudras puis
                -- effet) relisent bien le niveau copie.
                ply.Ark_Sharingan_CdSkip = copiedJutsu

                if (KENJUTSU_TREE and KENJUTSU_TREE[copiedJutsu]) or (KENJUTSU_EXPERT_TREE and KENJUTSU_EXPERT_TREE[copiedJutsu]) then
                    ply._sharinganKenjutsuBypass = true
                end
                copiedFunc(ply)
                ply._sharinganKenjutsuBypass = nil

                local tname = "ArkSharinganLastCastClear_" .. ply:EntIndex()
                timer.Remove(tname)
                timer.Create(tname, FenetreCopie(copiedJutsu, ply.Ark_Sharingan_CopiedLevel), 1, function()
                    if IsValid(ply) then
                        if ply:GetNWString("Sharingan_CopiedJutsuID_LastCast", "") == copiedJutsu then
                            ply:SetNWString("Sharingan_CopiedJutsuID_LastCast", "")
                            ply.Ark_Sharingan_CopiedLevel = nil
                            ply.Ark_Sharingan_CdSkip = nil
                            ply:SetNWInt("Sharingan_CopiedJutsuLevel", 0)
                        end
                    end
                end)
            end

            ply:SetNWString("Sharingan_CopiedJutsuID", "")

            return
        end
    end

    if ply:GetNWBool("SharinganActive", false) then
        if ARK_PlaySoundLocal then
            ARK_PlaySoundLocal(ply, "slayn/arkaia/arkaia_itachi/deactivation.wav", 75, 100)
        else
            ply:EmitSound("slayn/arkaia/arkaia_itachi/deactivation.wav", 75, 100)
        end
        DisableSharingan(ply)
        return
    end

    local lvl   = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local cfg   = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not cfg then return end

    local stats = cfg

    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then
        return
    end

    PerformJutsu(ply, stats)
end

hook.Add("PlayerDeath", "Uchiha_Sharingan_OnDeath", function(ply)
    if not IsValid(ply) then return end
    if not ply:GetNWBool("SharinganActive", false) and not ply.SharinganOriginalEyes then return end
    DisableSharingan(ply)
end)

concommand.Add("ark_sharingan_stade", function(ply, cmd, args)
    if not IsValid(ply) then
        print("[ARK] ark_sharingan_stade doit être utilisé en jeu (pas depuis la console serveur)")
        return
    end
    if not ply:IsSuperAdmin() then return end

    local lvl = math.Clamp(tonumber(args[1]) or 1, 1, 3)
    if not ARK_GiveSubJutsu then
        ply:ChatPrint("[ARK Sharingan] Erreur : ARK_GiveSubJutsu introuvable")
        return
    end

    if ARK_GiveSubJutsu(ply, JUTSU_ID, lvl, "ark_sharingan_stade") then
        ply:ChatPrint("[ARK Sharingan] Stade défini → niveau " .. lvl .. " (rechargez le Sharingan)")
    end
end)

end

if CLIENT then

-- KeyPress reçoit des enums IN_* alors que le bind est un code KEY_* :
-- détection via Think + input.IsButtonDown (même pattern que le TP Mugen)
local sharinganCopyHeld = false
hook.Add("Think", "Sharingan_CopyJutsu", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if not ply:GetNWBool("SharinganActive", false) then
        sharinganCopyHeld = false
        return
    end

    local speKey = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("pupille_special")
    if not speKey then
        sharinganCopyHeld = false
        return
    end

    if ply:IsTyping() or gui.IsConsoleVisible() or IsValid(vgui.GetKeyboardFocus()) then
        sharinganCopyHeld = false
        return
    end

    if not input.IsButtonDown(speKey) then
        sharinganCopyHeld = false
        return
    end
    if sharinganCopyHeld then return end
    sharinganCopyHeld = true
    -- appui pris par une technique en cours (sh_ark_touche_e.lua)
    if ARK_ToucheEPrise and ARK_ToucheEPrise(ply) then return end

    local slots = ARK_COMBAT.EquippedJutsus or {}
    local selected = ARK_COMBAT.SelectedSlot or 0
    if slots[selected] ~= "sub_sharingan" then return end

    local tr = ply:GetEyeTrace()
    local target = tr.Entity
    local maxDistSqr = COPY_MAX_DIST * COPY_MAX_DIST

    -- La visee directe suit la meme portee que le cone : sans elle, un joueur
    -- vise a 6 000 u partait au serveur, qui le refuse desormais.
    if IsValid(target) and target:IsPlayer()
       and ply:GetPos():DistToSqr(target:GetPos()) > maxDistSqr then
        target = nil
    end

    if not IsValid(target) or not target:IsPlayer() then
        local bestTarget = nil
        local bestDot = 0.85

        for _, v in ipairs(player.GetAll()) do
            if v == ply then continue end
            if not v:Alive() then continue end
            if ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(v) then continue end

            local dir = (v:GetPos() - ply:GetShootPos()):GetNormalized()
            local dot = ply:GetAimVector():Dot(dir)
            local dist = ply:GetPos():DistToSqr(v:GetPos())

            -- Le cone ne traverse plus les murs : le serveur refuse une cible
            -- qu'il ne voit pas, autant ne pas la choisir.
            if dist < maxDistSqr and dot > bestDot and SharinganVoitCible(ply, v) then

                bestDot = dot
                bestTarget = v
            end
        end
        target = bestTarget
    end

    if not IsValid(target) or not target:IsPlayer() then return end

    -- Visee directe sur une cible dont seuls les pieds depassent d'un muret :
    -- le serveur ne la voit pas, on refuse ici avec le meme son que les autres.
    if not SharinganVoitCible(ply, target) then
        surface.PlaySound("buttons/button10.wav")
        return
    end

    local jutsu = ARK_TechniqueVue and ARK_TechniqueVue(target) or ""
    if jutsu == "" then
        return
    end

    if jutsu:sub(1, 9) == "tai_gate_" then
        surface.PlaySound("buttons/button10.wav")
        return
    end

    local jutsuRank, jutsuPrereqGrade = ARK_Sharingan_FindJutsuRank(jutsu)
    if not jutsuRank then
        surface.PlaySound("buttons/button10.wav")
        return
    end

    -- Refus de grade : il sonne comme les autres refus. Muet, le joueur ne pouvait
    -- pas distinguer "trop haut pour moi" de "la touche n'a rien fait".
    --
    -- Garde d'ordre de chargement : ce pre-check est purement local (le serveur
    -- retranche de toute facon), et un client encore connecte pendant un deploy
    -- a chaud garde son ancien sh_grades.lua en cache. Sans repli, l'appui sur la
    -- touche de copie appellerait une globale nil.
    local playerGrade = ply:GetNWString("CharacterGrade", "genin")
    local canCopy
    if ARK_CanCopyJutsuGrade then
        canCopy = ARK_CanCopyJutsuGrade(playerGrade, jutsuPrereqGrade, jutsuRank)
    else
        canCopy = ARK_CanCopyJutsuRank(playerGrade, jutsuRank)
    end
    if not canCopy then
        surface.PlaySound("buttons/button10.wav")
        return
    end

    -- Cooldown de copie autoritaire serveur (Sharingan_CopyNextAt) : empeche
    -- la re-copie tant que le CD court, meme en desactivant/reactivant.
    if CurTime() < ply:GetNWFloat("Sharingan_CopyNextAt", 0) then
        surface.PlaySound("buttons/button10.wav")
        return
    end

    -- Rien n'est ecrit ici : le slot montrera la copie quand le SERVEUR l'aura
    -- posee, et le son suit sa reponse (Ark_Sharingan_CopieResultat).
    net.Start("Ark_Sharingan_SetCopiedJutsu")
    net.WriteString(jutsu)
    net.WriteEntity(target)
    net.SendToServer()
end)

net.Receive("Ark_Sharingan_CopieResultat", function()
    surface.PlaySound(net.ReadBool() and "buttons/button17.wav" or "buttons/button10.wav")
end)

end

