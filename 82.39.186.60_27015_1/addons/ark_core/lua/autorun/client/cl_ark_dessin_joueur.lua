-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_dessin_joueur.lua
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

if SERVER then return end

-- ============================================================================
--  UN SEUL HOOK POUR LES ETATS RARES DU DESSIN DES JOUEURS (28/09/2026).
--
--  LE PROBLEME. Une trentaine de techniques posaient chacune leur
--  PrePlayerDraw ou PostPlayerDraw : une invisibilite, une forme geante, un
--  golem, un portage... Chacune commencait par « ce joueur est-il concerne ? »
--  et sortait aussitot dans 99 % des cas. Mais un joueur est dessine ~8 fois
--  par image en foule, et chaque hook etait appele a chaque fois : 36 + 28
--  appels par dessin, 374 dessins par image, soit ~9 ms par image rien qu'en
--  PrePlayerDraw (profil du 27/09/2026, 46 joueurs, 16 FPS).
--
--  CE QU'ON FAIT. Ce fichier REPREND ces hooks tels quels (leur code ne
--  change pas) et les remplace par un seul PrePlayerDraw et un seul
--  PostPlayerDraw. Pour chaque joueur, la question « est-il concerne ? » est
--  posee UNE fois par image (les etats reseau ne changent qu'entre deux
--  images) ; a chaque dessin, seuls les hooks des etats actifs sont appeles.
--  Un joueur normal ne coute plus qu'une lecture de table par dessin.
--
--  LES REGLES QUI GARDENT LE RENDU IDENTIQUE.
--    * Chaque condition du catalogue est VRAIE des que le hook d'origine ferait
--      quelque chose (elle peut etre plus large, jamais plus etroite). Le hook
--      d'origine refait ensuite son propre test, exactement comme avant.
--    * Quand un etat s'eteint, le hook est appele UNE derniere fois : sa branche
--      « pas concerne » fait le menage (modele de la forme retire, tete rendue).
--      Idem la premiere fois qu'un joueur est vu.
--    * Ordre : les masqueurs (invisibilites, staff, portage) passent avant les
--      formes. Avant, l'ordre des hooks etait tire au hasard (pairs()).
--    * Un hook recharge a chaud est repris au balayage suivant (2 s).
--
--  Coupe-circuit, pose par le serveur pour tout le monde (sh_ark_dessin_reglages.lua) :
--  ark_dessin_regroupe 0 rend chaque hook a sa place.
--
--  LES REPETITIONS (16/12/2026). Un joueur n'est dessine qu'UNE fois par vue, mais ses hooks tournaient 6 fois : chaque
--  piece accrochee a son corps (tete, cheveux, pilosite, arme) redemande sa pose au corps, et le moteur rappelle alors
--  PrePlayerDraw et PostPlayerDraw avec flags = 0, SANS rien dessiner (releve chez un client : 1 passage flags 1,
--  5 passages flags 0). Les hooks de la liste COURANTS ne font rien de plus a ces rappels : ils ont deja leur garde
--  « une fois par vue » ou « une fois par image », ou reposent la meme valeur. Ici, ils ne sont plus appeles du tout
--  aux rappels d'une vue ou ils ont deja tourne. Ce qu'un PrePlayerDraw a repondu (« ne le dessine pas ») est redonne
--  aux rappels : la tete d'un joueur masque reste masquee.
--  Toujours appeles en entier : le premier passage de chaque vue, les passes de contour, les passes d'ombre.
--  Coupe-circuit : ark_dessin_repetitions 0 rend ces hooks a leur place.
--
--  Ajouter une technique : une ligne dans CATALOGUE (evenement, nom exact du
--  hook, priorite, condition). Un hook absent du catalogue reste un hook normal.
-- ============================================================================

local cvActif = GetConVar("ark_dessin_regroupe")
    or CreateConVar("ark_dessin_regroupe", "1", FCVAR_REPLICATED, "", 0, 1)

ARK_DESSIN = ARK_DESSIN or {}
-- Les fonctions reprises survivent a un rechargement de ce fichier.
ARK_DESSIN.repris = ARK_DESSIN.repris or {}
local repris = ARK_DESSIN.repris

local IsValid = IsValid
-- P.GetNWBool lu A L'APPEL (une surcharge posee plus tard reste prise) : c'est la fonction que `ply:GetNWBool`
-- trouve, sans passer par le __index Lua des joueurs (player.lua), soit ~15 % du cout de ce hook en foule (22/11/2026).
local PLAYER = FindMetaTable("Player")
-- 09/12/2026 (FPS de l'apparence) : chaque condition NW(cle) est retenue avec sa cle ; Evaluer fait la meme lecture en
-- ligne (PLAYER.GetNWBool lu a l'appel), sans l'appel de la fermeture. Coupe-circuit : ark_dessin_rapide 0.
local NW_CLE = setmetatable({}, {__mode = "k"})
local function NW(cle)
    local f = function(ply) return PLAYER.GetNWBool(ply, cle, false) end
    NW_CLE[f] = cle
    return f
end
-- Champs Lua des joueurs (ply.X) : lus dans la table de l'entite, que le __index de player.lua consulte en
-- dernier (aucune methode Player ou Entity ne porte ces noms). Evaluer la prend une fois et la passe a chaque
-- condition (t pour le joueur dessine, lt pour le joueur local) : ~20 appels du __index en moins par joueur
-- et par image (06/12/2026). ENTITE.GetTable lu a l'appel, comme le fait player.lua.
local ENTITE = FindMetaTable("Entity")
local SANS_TABLE = {}   -- jamais ecrite : une entite sans table se lit comme avant (nil partout)

-- POSE : oriente ou pose le corps avant le dessin, ne renvoie jamais rien.
local MASQUE, FORME, POSE, APRES = 10, 20, 30, 50

-- Etats client du Kenjutsu Expert. Tant que la table n'existe pas (ancien
-- fichier), la condition reste vraie : le hook refait son propre test.
local function KenExpert(cle, ply, champ)
    local X = ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.Expert
    local v = X and X[cle]
    local t = v and v[champ]
    return t == nil or t[ply] ~= nil
end

-- { evenement, nom exact du hook, priorite, condition(ply, joueurLocal, t, lt) }
-- t, lt : tables Lua de ply et du joueur local (t.X vaut ply.X pour un champ pose par une technique).
local CATALOGUE = {
    -- ── Masqueurs (renvoient true : le joueur n'est pas dessine) ────────────
    {"PrePlayerDraw", "ARK_StaffMode_SkipPlayerDraw",       MASQUE, NW("ARK_InStaffMode")},
    {"PrePlayerDraw", "Ark_Carry_HideCarried",              MASQUE, function(ply)
        local f = PLAYER.IsCarried or ply.IsCarried
        return f ~= nil and f(ply) end},
    {"PrePlayerDraw", "ARK_Eclaireur_Invis_Render",         MASQUE, NW("Ark_EclaireurInvisible")},
    {"PrePlayerDraw", "ARK_Hozuki_Liquefaction_BodyHide",   MASQUE, NW("Hozuki_Liquefaction_Active")},
    {"PrePlayerDraw", "ArkMugenRealm_HideFromOutsiders",    MASQUE, function(ply, lp)
        return PLAYER.GetNWBool(lp, "InMugenRealm", false) ~= PLAYER.GetNWBool(ply, "InMugenRealm", false)
            or (ARK_MondeCache ~= nil and ARK_MondeCache(ply, lp)) end},
    {"PrePlayerDraw", "ChinoikeFogHideSelf",                MASQUE, function(ply, lp, t) return ply == lp and t.ChinoikeInvisible end},
    {"PrePlayerDraw", "Ark_TaupeDoton_HidePlayer",          MASQUE, NW("TaupeDoton_Underground")},
    {"PrePlayerDraw", "Ark_Kamui_BodyHide",                 MASQUE, NW("Ark_KamuiActive")},
    {"PrePlayerDraw", "Ark_KamuiIntang_BodyHide",           MASQUE, NW("Ark_KamuiIntangActive")},
    {"PrePlayerDraw", "ARK_Palourde_Invis_Body",            MASQUE, NW("Ark_PalourdeInvisible")},
    {"PrePlayerDraw", "Ark_Invisibility_Render",            MASQUE, NW("Ark_Invisible")},
    {"PrePlayerDraw", "ArkSusanoParfait_HideBody",          MASQUE, NW("Ark_SusanoParfait_Active")},
    {"PrePlayerDraw", "Ark_Yoton_HideTarget",               MASQUE, NW("Ark_YotonTrapped")},
    -- Etats du JOUEUR LOCAL (il ne voit plus les autres) : le hook refait le
    -- test complet (fondu, partenaire exclu).
    {"PrePlayerDraw", "Ark_Genjutsu_HideOthers",            MASQUE, function(ply, lp, t, lt) return lt.Ark_InGenjutsu end},
    {"PrePlayerDraw", "Ark_Vignes_HideOthers",              MASQUE, function(ply, lp, t, lt) return lt.Ark_InVignes end},

    -- ── Formes (dessinent leur propre modele puis renvoient true) ───────────
    {"PrePlayerDraw", "Ark_DotonGolemS_Draw",                                   FORME, NW("Ark_IsDotonGolemS")},
    {"PrePlayerDraw", "Ark_Golem_Draw_doton_golem_terre",                       FORME, NW("Ark_IsDotonGolem")},
    {"PrePlayerDraw", "Ark_ItachiCrow_Draw",                                    FORME, NW("Ark_ItachiCrowForm")},
    {"PrePlayerDraw", "ARK_ChinoikeGolem_Draw",                                 FORME, NW("Ark_IsChinoikeGolem")},
    {"PrePlayerDraw", "Ark_DemonPoisson_Draw_sub_demon_poisson",                FORME, NW("Ark_IsDemonPoisson")},
    {"PrePlayerDraw", "Ark_Spider_Draw_sub_ermite_araignee_transformation",     FORME, NW("Ark_IsSpider")},
    {"PrePlayerDraw", "Ark_ToadGiant_Draw_sub_ermite_crapaud_transformation",   FORME, NW("Ark_IsGiantToad")},
    {"PrePlayerDraw", "Ark_SerpentGiant_Draw_sub_ermite_serpent_transformation", FORME, NW("Ark_IsGiantSnake")},
    {"PrePlayerDraw", "Ark_Taureau_Draw_sub_invocation_taureau",                FORME, NW("Ark_IsTaureauTransform")},
    {"PrePlayerDraw", "Ark.Isobu.Draw",                                         FORME, NW("Isobu:Active")},
    {"PrePlayerDraw", "Ark_BirdMorph_Draw_sub_metamorphose_oiseau",             FORME, NW("Ark_BirdMorph")},
    {"PrePlayerDraw", "ArkNuee_Corps",                                          FORME, NW("ArkNuee")},
    {"PrePlayerDraw", "Ark_Cat_Draw_sub_narutocat_transformation",              FORME, NW("Ark_IsCat")},
    {"PrePlayerDraw", "Ark.Shukaku.Draw",                                       FORME, NW("Shukaku:Active")},
    {"PrePlayerDraw", "Ark_EnmaForm_Draw_sub_transformation_enma",              FORME, NW("Ark_IsEnmaForm")},
    {"PrePlayerDraw", "Ark_MokutonGolem_Draw",                                  FORME, NW("Ark_IsMokutonGolem")},
    {"PrePlayerDraw", "Ark_Miriade_GlobalDraw",                                 FORME, NW("Ark_IsMiriade")},
    {"PrePlayerDraw", "Ark_SakinGolem_Draw",                                    FORME, NW("Ark_IsSakinGolem")},
    {"PrePlayerDraw", "Ark_YotonGolem_Draw",                                    FORME, NW("Ark_IsYotonGolem")},
    {"PrePlayerDraw", "Ark_Komyoton5_FormePhenix",                              FORME, NW("Ark_Komyoton5_Channeling")},
    -- Kurama : etat local a son fichier, expose par ARK_KuramaActif. Sans
    -- l'accesseur (ancien fichier), la condition reste vraie : comme avant.
    {"PrePlayerDraw", "Ark_Kurama_Draw_sub_kurama_transformation",              FORME, function(ply)
        return ARK_KuramaActif == nil or ARK_KuramaActif(ply) end},
    -- (Le lit medical balaie les lits DANS son hook : il reste un hook normal.)

    -- ── Poses (orientent le corps, ne masquent rien) ────────────────────────
    {"PrePlayerDraw", "ArkaiaKenExpertExcalibur",           POSE, function(ply)
        return KenExpert("ExcaliburVisuel", ply, "Actifs") end},
    {"PrePlayerDraw", "ArkaiaKenExpertPerceuseFace",        POSE, function(ply)
        return KenExpert("PerceuseVisuel", ply, "Faces") end},
    -- Transe de l'insecte espion (clan Aburame) : le corps garde son cap. Etat client borne par sa fin.
    {"PrePlayerDraw", "ArkAburame_TranseCap",               POSE, function(ply, lp, t) return t.ArkAbuTranseFin ~= nil end},
    -- Coup aux poings du nouveau combat (ark_toshi) : le corps suit la camera a vitesse bornee. Etat client borne par sa fin.
    {"PrePlayerDraw", "Ark_Toshi_PoingsCap",                POSE, function(ply, lp, t) return t.Ark_Toshi_CoupPoings ~= nil end},
    -- Repos sur la Chastiefol (kenjutsu/chastiefol) : le corps allonge garde son cap.
    {"PrePlayerDraw", "ArkChastiefol_ReposCap",             POSE, NW("ArkChastiefol_Repos")},
    -- Bokushippu (Inkuton) : apres la ruee, le corps fait face a la cible pendant le coup de pinceau. Etat client borne par sa fin.
    {"PrePlayerDraw", "ArkBoku_Cap",                        POSE, function(ply, lp, t) return t.ArkBokuCapFin ~= nil end},

    -- ── Apres le dessin : etats rares ───────────────────────────────────────
    -- Les conditions couvrent aussi les restes a nettoyer (modele encore la).
    {"PostPlayerDraw", "Ark_Yoton_Render",                  APRES, function(ply, lp, t)
        return IsValid(PLAYER.GetNWEntity(ply, "Ark_YotonTarget")) or t.YotonFakeTarget ~= nil or IsValid(t.YotonGumball) end},
    {"PostPlayerDraw", "Ark_MarqueMaudite_PostPlayerDraw",  APRES, function(ply, lp, t)
        return PLAYER.GetNWBool(ply, "Ark_EveilCielActive", false) or PLAYER.GetNWBool(ply, "Ark_MarqueTerreActive", false)
            or IsValid(t._ArkEveilCielWings) or IsValid(t._ArkMarqueTerreModel) end},
    {"PostPlayerDraw", "Ark_Carry_Render",                  APRES, function(ply, lp, t)
        return IsValid(PLAYER.GetNWEntity(ply, "pCarriedPlayer")) or t.CarriedFakePlayer ~= nil end},
    {"PostPlayerDraw", "ARK_Academie_ParoleTete",           APRES, function(ply)
        return PLAYER.GetNWBool(ply, "Ark_Cours_Main", false) or PLAYER.GetNWBool(ply, "Ark_Cours_Parole", false) end},
    {"PostPlayerDraw", "ARK_StaffMode_WeaponNoDraw",        APRES, function(ply, lp, t)
        return PLAYER.GetNWBool(ply, "ARK_InStaffMode", false) or t._ArkStaffWepHidden ~= nil end},
    {"PostPlayerDraw", "ArkaiaKenExpertLameGauche",         APRES, function(ply)
        return ARK_KenExpertLameGauche == nil or ARK_KenExpertLameGauche(ply) end},
    {"PostPlayerDraw", "ArkaiaKenExpertPerceuseFaceFin",    APRES, function(ply)
        return KenExpert("PerceuseVisuel", ply, "Faces") end},
    {"PostPlayerDraw", "ArkAburame_TranseCapFin",           APRES, function(ply, lp, t)
        return t.ArkAbuTranseFin ~= nil or t.ArkAbuCapPose ~= nil end},
    {"PostPlayerDraw", "Ark_Toshi_PoingsCapFin",            APRES, function(ply, lp, t) return t.Ark_Toshi_PoingsCapPose ~= nil end},
    {"PostPlayerDraw", "ArkBoku_CapFin",                    APRES, function(ply, lp, t)
        return t.ArkBokuCapFin ~= nil or t.ArkBokuCapPose ~= nil end},
    {"PostPlayerDraw", "ArkKatsuyuSymbiose_Dessin",         APRES, function(ply)
        return PLAYER.GetNWBool(ply, "ArkKatsuyuPorte", false)
            or (ARK_KATSUYU ~= nil and ARK_KATSUYU.AUneLimace ~= nil and ARK_KATSUYU.AUneLimace(ply)) end},
    {"PostPlayerDraw", "ArkLamesAilees_Dessin",             APRES, function(ply)
        return ARK_LAMES_AILEES == nil or ARK_LAMES_AILEES.Porte == nil or ARK_LAMES_AILEES.Porte(ply) end},
    {"PostPlayerDraw", "ArkChastiefol_Dessin",              APRES, function(ply)
        return ARK_CHASTIEFOL == nil or ARK_CHASTIEFOL.Porte == nil or ARK_CHASTIEFOL.Porte(ply) end},
    {"PostPlayerDraw", "ArkChastiefol_ReposCapFin",         APRES, function(ply, lp, t)
        return t.ArkChastiefol_CapPose ~= nil or PLAYER.GetNWBool(ply, "ArkChastiefol_Repos", false) end},
}

-- Entrees triees : priorite, puis nom (ordre stable).
local ENTREES = {}
for i, c in ipairs(CATALOGUE) do
    ENTREES[i] = {evt = c[1], nom = c[2], prio = c[3], actif = c[4], index = i,
                  cle = NW_CLE[c[4]], pre = c[1] == "PrePlayerDraw"}
end
table.sort(ENTREES, function(a, b)
    if a.prio ~= b.prio then return a.prio < b.prio end
    return a.nom < b.nom
end)
for i, e in ipairs(ENTREES) do e.index = i end
local N = #ENTREES

-- ── Hooks qui tournent pour tous les joueurs, mais une seule fois par vue ───
-- N'y mettre qu'un hook dont un 2e appel dans la meme vue, pour le meme joueur, ne change RIEN : garde par vue ou par
-- image, ou meme valeur reposee. Jamais un hook qui dessine sans garde (un sprite dessine 6 fois est 6 fois plus
-- lumineux : l'appeler une fois changerait l'image), ni un hook que son addon ajoute et retire lui-meme.
local COURANTS = {
    PrePlayerDraw = {
        "ARK_PersonnagesLOD_Distance", "ARK_MorphologieTenue",             -- garde par image
        "ARK_Med_BedBodyLock",                                             -- meme angle repose
        -- en dernier, car leur reponse arrete la liste :
        "ArkAA_Proxy", "ArkMin_Proxy", "ArkErm_Proxy", "ArkKuchi_Proxy",   -- corps de remplacement : vrai joueur masque
        "ArkInv_Cache", "ArkDagues_Disparition",                           -- idem, etat tenu dans un Think
    },
    PostPlayerDraw = {
        "ARK_Anim_GestureWeight", "ARK_Emote_Gesture_Weight",              -- poids fonction de CurTime : constant dans l'image
        "ARK_ForceHeadGlue", "ARK_ForceSkinColor",                         -- garde par image
        "ARK_ApplyHeadFlexes",                                             -- visibilite et clignement : garde par image
        "Ark_HozukiClone_PlayerWaterMaterial", "Ark_UchihaAmaClone_HeadMat", "ArkDagues_Mains",   -- garde par image
        "ArkMin_KunaiMain",                                                -- note le numero de l'image
        "ArkAccessories:PlayerDrawAccessories", "ARK_PlayerMarkStack_Draw", "ArkInventory_DrawMask",   -- ARK_UneFoisParVue
        "ArkInventory_DrawHat", "ARK_Kenjutsu_DrawBackModel", "ArkMiroir_Bouclier", "ArkPeche_Badge",  -- ARK_UneFoisParVue
    },
}
local courants = {PrePlayerDraw = {}, PostPlayerDraw = {}}   -- les fonctions reprises, dans l'ordre ci-dessus
local cvRepete = GetConVar("ark_dessin_repetitions")
    or CreateConVar("ark_dessin_repetitions", "1", FCVAR_REPLICATED, "", 0, 1)
local uneFois = cvRepete:GetBool()
local band = bit.band
local PASSES_OMBRE = 0x60000000   -- STUDIO_SHADOWDEPTHTEXTURE | STUDIO_SHADOWTEXTURE
local serieVue = 0                -- numero de la vue en cours (voir « UNE FOIS PAR VUE » plus bas)

-- Les hooks vont dans ARK_DESSIN.repris sous leur nom, comme ceux du catalogue : l'equipement des corps de combat
-- (cl_ark_toshi_equipement.lua) les y cherche.
local function ReprendreCourants(t)
    for evt, noms in pairs(COURANTS) do
        local tab, neuf = t[evt], false
        for _, nom in ipairs(noms) do
            local fn = tab and tab[nom]
            if isfunction(fn) then
                repris[nom] = fn
                hook.Remove(evt, nom)
                neuf = true
            end
        end
        if neuf or #courants[evt] == 0 then
            local l = {}
            for _, nom in ipairs(noms) do l[#l + 1] = repris[nom] end
            courants[evt] = l
        end
    end
end

local function RendreCourants()
    for evt, noms in pairs(COURANTS) do
        courants[evt] = {}
        for _, nom in ipairs(noms) do
            local fn = repris[nom]
            if fn then
                repris[nom] = nil
                hook.Add(evt, nom, fn)
            end
        end
    end
end

local actif = cvActif:GetBool()
local cvRapide = GetConVar("ark_dessin_rapide")
    or CreateConVar("ark_dessin_rapide", "1", FCVAR_REPLICATED, "", 0, 1)
local rapide = cvRapide:GetBool()

-- ── Reprise des hooks ───────────────────────────────────────────────────────
local function Reprendre()
    local t = hook.GetTable()
    for _, e in ipairs(ENTREES) do
        local tab = t[e.evt]
        local fn = tab and tab[e.nom]
        if isfunction(fn) then
            repris[e.nom] = fn
            hook.Remove(e.evt, e.nom)
        end
    end
    if uneFois then ReprendreCourants(t) end
end

local function Rendre()
    for _, e in ipairs(ENTREES) do
        local fn = repris[e.nom]
        if fn then
            hook.Add(e.evt, e.nom, fn)
            repris[e.nom] = nil
        end
    end
    RendreCourants()
end

-- ── Etat par joueur, evalue une fois par image ──────────────────────────────
-- etat[ply] = { image, actifs = {[index] = bool}, pre = {entrees}, post = {entrees} }
local etat = setmetatable({}, {__mode = "k"})

local FrameNumber, LocalPlayer = FrameNumber, LocalPlayer
local imageLp, lpImage, lpOkImage, ltImage = -1, nil, false, SANS_TABLE   -- joueur local retenu pour une image (rapide)

local function Evaluer(ply, image, flags)
    local st = etat[ply]
    local premier = st == nil
    if premier then
        st = {actifs = {}, pre = {}, post = {}}
        etat[ply] = st
    end
    st.image = image
    st.vueAvant, st.vueApres = nil, nil   -- nouvelle image : les hooks courants repartent au premier passage
    local pre, post, np, nq = st.pre, st.post, 0, 0
    local actifs = st.actifs
    if rapide then
        -- Joueur local, sa validite et sa table : les memes pour tous les joueurs d'une image.
        if imageLp ~= image then
            imageLp = image
            lpImage = LocalPlayer()
            lpOkImage = IsValid(lpImage)
            ltImage = lpOkImage and ENTITE.GetTable(lpImage) or SANS_TABLE
        end
        local lp, lpOk, lt = lpImage, lpOkImage, ltImage
        local t = ENTITE.GetTable(ply) or SANS_TABLE
        for i = 1, N do
            local e = ENTREES[i]
            local fn = repris[e.nom]
            local on = false
            if fn and lpOk then
                local cle = e.cle
                if cle then on = PLAYER.GetNWBool(ply, cle, false) and true or false
                else on = e.actif(ply, lp, t, lt) and true or false end
            end
            if on then
                if e.pre then np = np + 1; pre[np] = e
                else nq = nq + 1; post[nq] = e end
            elseif fn and (premier or actifs[i]) then
                fn(ply, flags)
            end
            actifs[i] = on
        end
        for i = np + 1, #pre do pre[i] = nil end
        for i = nq + 1, #post do post[i] = nil end
        return st
    end
    local lp = LocalPlayer()
    local lpOk = IsValid(lp)   -- une fois par evaluation, pas une fois par entree du catalogue (49)
    local GetTable = ENTITE.GetTable
    local t = GetTable(ply) or SANS_TABLE
    local lt = lpOk and GetTable(lp) or SANS_TABLE
    for i = 1, N do
        local e = ENTREES[i]
        local fn = repris[e.nom]
        local on = false
        if fn and lpOk then on = e.actif(ply, lp, t, lt) and true or false end
        if on then
            if e.evt == "PrePlayerDraw" then np = np + 1; pre[np] = e
            else nq = nq + 1; post[nq] = e end
        elseif fn and (premier or actifs[i]) then
            -- Etat qui s'eteint (ou joueur vu pour la premiere fois) : un
            -- dernier appel, pour la branche « pas concerne » qui fait le menage.
            fn(ply, flags)
        end
        actifs[i] = on
    end
    for i = np + 1, #pre do pre[i] = nil end
    for i = nq + 1, #post do post[i] = nil end
    return st
end

local function DessinAvant(ply, flags)
    if not actif then return end
    local image = FrameNumber()
    local st = etat[ply]
    if not st or st.image ~= image then st = Evaluer(ply, image, flags) end
    local pre = st.pre
    for i = 1, #pre do
        local fn = repris[pre[i].nom]
        if fn then
            local r = fn(ply, flags)
            if r ~= nil then return r end
        end
    end
    local l = courants.PrePlayerDraw
    local n = #l
    if n == 0 then return end
    local contour = ARK_OutlinePass
    if flags == 0 and not contour and st.vueAvant == serieVue then return st.reponse end
    local r
    for i = 1, n do
        r = l[i](ply, flags)
        if r ~= nil then break end
    end
    if not contour and band(tonumber(flags) or 0, PASSES_OMBRE) == 0 then
        st.vueAvant, st.reponse = serieVue, r
    end
    return r
end

local function DessinApres(ply, flags)
    if not actif then return end
    local st = etat[ply]
    -- Toujours evalue par le PrePlayerDraw de la meme image : pas de dessin
    -- sans PrePlayerDraw. Par securite, on evalue s'il manque.
    local image = FrameNumber()
    if not st or st.image ~= image then st = Evaluer(ply, image, flags) end
    local post = st.post
    for i = 1, #post do
        local fn = repris[post[i].nom]
        if fn then fn(ply, flags) end
    end
    local l = courants.PostPlayerDraw
    local n = #l
    if n == 0 then return end
    local contour = ARK_OutlinePass
    if flags == 0 and not contour and st.vueApres == serieVue then return end
    for i = 1, n do l[i](ply, flags) end
    -- Marque posee APRES la boucle : si un dessin plante, les rappels suivants repassent et dessinent ceux qui restent (masque compris).
    if not contour and band(tonumber(flags) or 0, PASSES_OMBRE) == 0 then st.vueApres = serieVue end
end

hook.Add("PrePlayerDraw", "ARK_DessinJoueur", DessinAvant)
hook.Add("PostPlayerDraw", "ARK_DessinJoueur", DessinApres)

if actif then Reprendre() end
-- Balayage : reprend un hook recharge a chaud (ou charge apres ce fichier).
timer.Create("ARK_DessinJoueur_Reprise", 2, 0, function()
    if actif then Reprendre() end
end)
hook.Add("InitPostEntity", "ARK_DessinJoueur_Reprise", function()
    if actif then Reprendre() end
end)

-- Valeur repliquee par le serveur : relue chaque seconde (le rappel de
-- changement n'est pas garanti cote client pour une convar du serveur).
timer.Create("ARK_DessinJoueur_Reglage", 1, 0, function()
    rapide = cvRapide:GetBool()
    local v, u = cvActif:GetBool(), cvRepete:GetBool()
    if v == actif and u == uneFois then return end
    if u ~= uneFois then
        uneFois = u
        if not u then RendreCourants() end
    end
    actif = v
    etat = setmetatable({}, {__mode = "k"})
    if actif then Reprendre() else Rendre() end
end)

-- ============================================================================
--  UNE FOIS PAR VUE, POUR LES COSMETIQUES.
--
--  Dans une meme vue, le moteur rappelle PostPlayerDraw a chaque passage du
--  joueur (opaque, puis translucide si son modele a des materiaux
--  transparents). Un accessoire, un chapeau, une arme de dos redessines au
--  passage suivant retombent exactement sur les memes pixels. On ne les dessine
--  qu'au premier passage de chaque vue (la vue principale, le reflet de l'eau
--  quand il le faut : chaque vue a son propre passage).
--  Toujours dessines, comme avant : les passes de CONTOUR (leur silhouette fait
--  partie du contour) et les passes d'OMBRE (leur forme fait partie de l'ombre).
--
--  Usage en tete d'un PostPlayerDraw qui dessine :
--    local vu = setmetatable({}, {__mode = "k"})
--    if ARK_UneFoisParVue and ARK_UneFoisParVue(vu, ply, flags) then return end
-- ============================================================================
hook.Add("PreDrawOpaqueRenderables", "ARK_DessinJoueur_Vue", function()
    serieVue = serieVue + 1
end)

--- Numero de la vue en cours : ce qui ne depend que de la vue et du joueur (distance a l'oeil...) se calcule une
--- fois par vue et par joueur, meme quand le joueur est redessine (tete, arme, accessoires : flags 0).
function ARK_DESSIN.Vue()
    return serieVue
end

function ARK_UneFoisParVue(vu, ply, flags)
    if not actif or ARK_OutlinePass then return false end
    if band(tonumber(flags) or 0, PASSES_OMBRE) ~= 0 then return false end
    if vu[ply] == serieVue then return true end
    vu[ply] = serieVue
    return false
end

--- Pour un passage de dessin qui redessine des joueurs HORS du moteur, avec
--- leurs materiaux (la radiographie du Byakugan) : il compte comme une vue
--- neuve, sinon les cosmetiques deja poses dans la vue principale y manquent.
function ARK_DESSIN.NouvelleVue()
    serieVue = serieVue + 1
end

--- Pour le diagnostic : quels hooks sont regroupes en ce moment.
function ARK_DESSIN.Etat()
    local n, noms = 0, {}
    for _, e in ipairs(ENTREES) do
        if repris[e.nom] then n = n + 1; noms[#noms + 1] = e.nom end
    end
    for _, liste in pairs(COURANTS) do
        for _, nom in ipairs(liste) do
            if repris[nom] then n = n + 1; noms[#noms + 1] = nom end
        end
    end
    return n, noms
end

