-- oink.industries
-- lua source: addons/ark_accessories/lua/ark_accessories/cl_accessories.lua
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

ArkAccessories.tModels = ArkAccessories.tModels or {}
ArkAccessories.tEntities = ArkAccessories.tEntities or {}

local function RX(x) return x * (ScrW() / 1920) end
local function RY(y) return y * (ScrH() / 1080) end

local vector_zero = Vector()
local ang_zero = Angle()
local scale_one = Vector(1, 1, 1)
local emptyOffsets = {}

-- LECTURES DE CHAMPS SANS LE __index LUA (06/12/2026, FPS en foule). `ent.X` passe par le __index de player.lua ou
-- d'entity.lua (meta, puis meta Entity, puis Entity.GetTable(ent)[X]) : un appel Lua et un appel moteur par lecture,
-- une trentaine par joueur proche et par image ici. Aucune meta ne porte les champs lus ci-dessous : on prend la
-- table de l'entite une fois (la meme table vivante) et on y lit. Les ecritures, rares, restent `ent.X = v`.
-- ENT_META.GetTable est lu a l'appel, comme le fait player.lua.
local ENT_META = FindMetaTable("Entity")

-- Une matrice propre a chaque entite ; jamais de scratch partage entre lames.
function ArkAccessories.ApplyRenderScale(ent, scale)
    local model = ent:GetModel()
    local t = ENT_META.GetTable(ent) or ent   -- ent valide : GetModel vient de reussir
    local x, y, z = scale:Unpack()
    if t._ArkScaleModel == model and t._ArkScaleX == x and t._ArkScaleY == y and t._ArkScaleZ == z then return end
    local matrix = ent._ArkScaleMatrix or Matrix()
    matrix:Identity()
    matrix:Scale(scale)
    ent:EnableMatrix("RenderMultiply", matrix)
    ent._ArkScaleMatrix = matrix
    ent._ArkScaleModel = model
    ent._ArkScaleX, ent._ArkScaleY, ent._ArkScaleZ = x, y, z
end

-- ───────────────────────────────────────────────────────────────
-- Cull distance PARTAGE pour tous les cosmetiques dessines manuellement
-- (accessoires, chapeaux/sacs ark_items, armes au dos ark_kenjutsu).
-- Au-dela de ~1732u un accessoire fait quelques pixels : ne plus payer
-- SetupBones+DrawModel pour lui. Tunable client (jamais force serveur).
-- ───────────────────────────────────────────────────────────────
CreateClientConVar("ark_cosmetic_cull_dist", "1732", true, false,
    "Distance (HU) au-dela de laquelle les cosmetiques (accessoires/chapeaux/armes au dos) ne sont plus dessines", 800, 4000)

local iCullSqr = 1732 * 1732
do
    local cv = GetConVar("ark_cosmetic_cull_dist")
    if cv then
        local d = cv:GetFloat()
        iCullSqr = d * d
    end
end
cvars.AddChangeCallback("ark_cosmetic_cull_dist", function(_, _, sNew)
    local d = tonumber(sNew) or 1732
    iCullSqr = d * d
end, "ark_accessories_cull")

-- ───────────────────────────────────────────────────────────────
-- Masquage TOTAL des cosmetiques (mode ULTRA de la boutique FPS).
--
-- Le cull par distance est borne a 800u minimum : il ne peut pas tout couper.
-- Cet interrupteur, lui, coupe net — accessoires, chapeaux, sacs et armes au
-- dos disparaissent quelle que soit la distance.
--
-- Pourquoi ici et pas dans chaque systeme : tous ces rendus passent deja par
-- ARK_CosmeticCulled. Un seul point a modifier, aucun hook nouveau, et le gain
-- porte exactement la ou ca coute — le bloc PostPlayerDraw, mesure a 25 % de la
-- fenetre en guerre.
--
-- 100 % LOCAL : ce client ne voit plus les cosmetiques des autres, personne
-- d'autre n'est affecte et rien n'est force cote serveur.
-- ───────────────────────────────────────────────────────────────
local cvHideCosmetics = CreateClientConVar("ark_hide_cosmetics", "0", true, false,
    "1 = ne dessiner aucune decoration des autres (accessoires, sacs). Mode ULTRA.")

local bHideCosmetics = cvHideCosmetics:GetBool()
cvars.AddChangeCallback("ark_hide_cosmetics", function(_, _, sNew)
    bHideCosmetics = (tonumber(sNew) or 0) ~= 0
end, "ark_accessories_hide")

-- Une image peut contenir plusieurs vues (reflet, portail, camera).
-- EyePos appartient a la vue courante : le cacher par FrameNumber peut
-- masquer un joueur proche a partir de la camera d'une autre passe.

-- UNE REPONSE PAR VUE ET PAR JOUEUR (22/11/2026). Accessoires, chapeaux et masques posent la meme question pour le
-- meme joueur dans la meme vue (131 appels par image en foule, 2 vecteurs crees a chaque fois) ; rien de ce qu'elle
-- lit ne change dans une vue (oeil, position du joueur, reglages). Mesure : 0,22 -> 0,10 ms par image.
local _cullVue, _cullRep = setmetatable({}, {__mode = "k"}), setmetatable({}, {__mode = "k"})
local CosmeticCulledCalcul
function ARK_CosmeticCulled(pPlayer)
    local vue = ARK_DESSIN and ARK_DESSIN.Vue and ARK_DESSIN.Vue()
    if vue and _cullVue[pPlayer] == vue then return _cullRep[pPlayer] end
    local r = CosmeticCulledCalcul(pPlayer)
    if vue then _cullVue[pPlayer], _cullRep[pPlayer] = vue, r end
    return r
end

function CosmeticCulledCalcul(pPlayer)
    -- Forme geante pilotee : le joueur n'est plus la, ses cosmetiques non plus (ark_trame/_forme_pilotable.lua).
    if pPlayer.ArkCosmetiquesCaches then return true end

    -- Mode ULTRA : coupe avant meme de lire une position. Les cosmetiques des
    -- AUTRES seulement, comme l'annonce le mode (cl_fpsboost.lua) : le joueur
    -- garde les siens, sinon il les voit sur le mannequin et jamais sur lui.
    if bHideCosmetics and pPlayer ~= LocalPlayer() then return true end

    local eye = EyePos()
    local vPos = pPlayer:GetPos()
    local dx, dy, dz = vPos.x - eye.x, vPos.y - eye.y, vPos.z - eye.z
    -- Guerre fluide (cl_guerre_fluide.lua) : sous charge, la distance raccourcit le temps du combat, jamais
    -- au-dela du reglage du joueur.
    local guerre = ARK_GF_COSM2
    if (dx * dx + dy * dy + dz * dz) > ((guerre and guerre < iCullSqr) and guerre or iCullSqr) then return true end
    -- Metamorphose Hoshigaki (report du 04/11, « modele bugge ») : la tete et les cheveux du
    -- personnage sont caches sur le requin (cl_characters_ui.lua) ; masque, chapeau, sac,
    -- accessoires et griffures du clan (trucsrequintete, posees d'office a tout Hoshigaki)
    -- restaient dessines sur lui. Variable ARK_NV : deux lectures de table, pas d'appel moteur.
    return pPlayer:GetNWBool("HoshigakiMeta_Active", false)
end

-- CE QUI SE PORTE AU VISAGE ET LES ARMES NE SONT PAS DES DECORATIONS (16/12/2026, Slayn : « les masques, ca reste une
-- des seules choses [...] ainsi que le fait de voir une arme sur quelqu'un [...] qu'il faut laisser »). Masque, chapeau
-- sur la tete, lame au dos, accessoire de visage : dessines aussi loin que le corps, dans tous les modes. Ni le mode
-- ULTRA, ni la distance des cosmetiques, ni la guerre fluide ne les coupent ; seules restent les deux formes ou le
-- joueur n'a plus son corps. Deux lectures de table : rien a garder par vue.
function ARK_PorteCulled(pPlayer)
    if pPlayer.ArkCosmetiquesCaches then return true end
    return pPlayer:GetNWBool("HoshigakiMeta_Active", false)
end

-- Les accessoires qui en font partie, par modele. Trois sources reunies, construites une fois au premier besoin :
--   1. la liste des masques de la config (tMaskedNamesModels) ;
--   2. ce qui couvre la bouche, calcule sur la geometrie (ark_pilosite, cl_pilosite_masques.lua) ;
--   3. le nom de l'objet : un accessoire ajoute demain est range sans toucher a ce fichier.
-- Un modele range a tort est seulement dessine plus loin ; on prefere en garder trop.
-- Poses par le jeu pendant la Marque maudite : un etat de combat, pas une decoration.
local FACE_MAUDIT = "models/slayn/arkaia/arkaia_face_maudit_01/arkaia_face_maudit_01.mdl"
local ETATS_GARDES = {
    ["models/arkaia/slayn/398/sign_maudit01.mdl"] = true,
    [FACE_MAUDIT] = true,
}
-- Ceux que leur nom range mal (206 modeles regardes un par un le 16/12/2026). Pas dans ETATS_GARDES : le corps de
-- remplacement n'en dessine les modeles que pendant la Marque maudite.
local MODELES_GARDES = {
    ["models/slayn/arkaia/arkaia_glasses_bolt/arkaia_glasses_bolt.mdl"] = true,       -- « Collier Noir a Vis » : visiere sur les yeux
    ["models/slayn/arkaia/arkaia_shibuki_1/arkaia_shibuki_1.mdl"] = true,             -- « Liasse de Billets Epinglee » : une epee
    ["models/slayn/arkaia/arkaia_weapon_sword_1/arkaia_weapon_sword_1.mdl"] = true,   -- une epee, sans nom d'objet
}
local MOTS_GARDES = {
    "masque", "lunette", "capuche", "cagoule", "chapeau", "casque", "heaume", "visi\195\168re", "turban", "bonnet",
    "b\195\169ret", "haut-de-forme", "fedora", "coiffe", "voile", "charpe", "cache-", "bandana", "citrouille", "monocle",
    "viseur", "fant\195\180me violet", "aile ombre",
    "bandeau",   -- ceux qui couvrent les yeux, et ceux de village : ils disent le camp, comme le brassard
    "brassard",
    "katana", "p\195\169e", "lame", "faux ", "lance", "griffes", "griffe de", "sabre", "hache", "dague", "kunai", "bouclier",
    "naginata", "rapi\195\168re", "ninjat", "massue", "marteau", "faucille", "poignard", "shuriken de combat", "shuriken g",
    "sarbacane", "b\195\162ton", "poing am", "ventail de guerre", "ventail \195\160 plumes", "salamandre sombre", "fourreau",
}
local tGardes, tGardesVus = nil, {}
local function ConstruireGardes()
    if not istable(ArkItemConfig) or next(ArkItemConfig) == nil then return nil end
    local t = {}
    for sModel in pairs((ArkAccessories.Config and ArkAccessories.Config["tMaskedNamesModels"]) or emptyOffsets) do
        t[string.lower(sModel)] = true
    end
    for sModel in pairs(ETATS_GARDES) do t[sModel] = true end
    for sModel in pairs(MODELES_GARDES) do t[sModel] = true end
    local tBouche = ARK_PILOSITE and ARK_PILOSITE.COUVRE and ARK_PILOSITE.COUVRE.accessoires
    for sModel in pairs(tBouche or emptyOffsets) do t[string.lower(sModel)] = true end
    for _, tItem in pairs(ArkItemConfig) do
        if istable(tItem) and tItem.equipable == "accessoire" and isstring(tItem.model) and isstring(tItem.name) then
            local sNom = string.lower(tItem.name)
            for i = 1, #MOTS_GARDES do
                if string.find(sNom, MOTS_GARDES[i], 1, true) then t[string.lower(tItem.model)] = true break end
            end
        end
    end
    return t
end

--- Cet accessoire (modele) reste-t-il dessine quand les decorations ne le sont plus ?
function ArkAccessories.EstGarde(sModel)
    local r = tGardesVus[sModel]
    if r ~= nil then return r end
    if not tGardes then
        tGardes = ConstruireGardes()
        if not tGardes then return false end   -- catalogue pas encore la : on redemande, sans rien retenir
    end
    r = tGardes[string.lower(sModel)] or false
    tGardesVus[sModel] = r
    return r
end
-- Les objets et leurs noms arrivent en plusieurs fois (sh_ark_item_names.lua) : la liste se refait au besoin suivant.
local function OublierGardes() tGardes, tGardesVus = nil, {} end
hook.Add("ARK_ItemConfigLoaded", "ArkAccessories:Gardes", OublierGardes)
hook.Add("ARK_ItemsCatalogueMerged", "ArkAccessories:Gardes", OublierGardes)
hook.Add("InitPostEntity", "ArkAccessories:Gardes", function() timer.Simple(12, OublierGardes) end)

local function PorteUnGarde(tModels)
    if not tModels then return false end
    for sModel in pairs(tModels) do
        if ArkAccessories.EstGarde(sModel) then return true end
    end
    return false
end
--- Ce joueur porte-t-il un accessoire de visage ou une arme en accessoire ? (corps de remplacement, ark_core)
function ArkAccessories.PorteUnGarde(pPlayer)
    local sid = pPlayer._ArkAccessorySID or pPlayer:SteamID64()
    return PorteUnGarde(sid and ArkAccessories.tModels[sid])
end

-- tP : table vivante du joueur (ENT_META.GetTable), deja prise par le dessin
local function Ark_GetAccessoryBonePosAng(pPlayer, iBoneId, tP)

    if not iBoneId then return end

    local iFrame = FrameNumber()

    -- meme lecture-ou-creation du champ vivant, sans le reecrire a chaque appel
    local tTous = tP._ArkAccBoneCache
    if not tTous then tTous = {} pPlayer._ArkAccBoneCache = tTous end
    local tCache = tTous[iBoneId]

    if (not tCache) or (tCache.frame ~= iFrame) then

        local oMatrix = pPlayer:GetBoneMatrix(iBoneId)

        -- LES OS D'UN JOUEUR ASSIS NE SONT PAS TOUJOURS PRETS.
        --
        -- En vehicule (les places de l'academie sont un pod invisible), le
        -- moteur ne monte pas forcement le squelette avant que quelqu'un ne le
        -- demande : `GetBoneMatrix` rend alors nil, on sortait, et TOUS les
        -- accessoires disparaissaient — d'ou l'impression que s'asseoir les
        -- retire. Un `SetupBones` explicite les monte, une seule fois par frame
        -- et seulement quand la matrice manque.
        if not oMatrix then
            if pPlayer._ArkAccSetupFrame ~= iFrame then
                pPlayer:SetupBones()
                pPlayer._ArkAccSetupFrame = iFrame
            end
            oMatrix = pPlayer:GetBoneMatrix(iBoneId)
        end

        -- Toujours rien : on garde la DERNIERE position connue plutot que de ne
        -- rien dessiner. Un accessoire figé une frame se voit infiniment moins
        -- qu'un accessoire qui clignote.
        if not oMatrix then
            return tCache and tCache.pos, tCache and tCache.ang
        end

        -- Garder la table, mais relire la pose a chaque image : aucun
        -- ralentissement des animations ni de changement du repere des os.
        if not tCache then
            tCache = {}
            pPlayer._ArkAccBoneCache[iBoneId] = tCache
        end
        tCache.frame = iFrame
        tCache.pos = oMatrix:GetTranslation()
        tCache.ang = oMatrix:GetAngles()

    end

    return tCache.pos, tCache.ang

end

-- Cache de l'index de bone par joueur+nom (invalidé au changement de modèle) : évite
-- LookupBone(string) — un scan strcmpi de tous les os — par accessoire par frame.
local function Ark_GetBoneIndex(pPlayer, sBoneName, sPlayerModel, tP)
    if not sBoneName then return nil end
    local sModel = sPlayerModel or pPlayer:GetModel()
    local tCache = tP._ArkAccBoneIdx
    if not tCache or tCache._model ~= sModel then
        tCache = { _model = sModel, _missing = {} }
        pPlayer._ArkAccBoneIdx = tCache
        pPlayer._ArkAccBoneCache = nil
        pPlayer._ArkAccSetupFrame = nil
    end
    local idx = tCache[sBoneName]
    if idx == false and RealTime() >= ((tCache._missing or {})[sBoneName] or 0) then idx = nil end
    if idx == nil then
        idx = pPlayer:LookupBone(sBoneName)
        tCache[sBoneName] = idx
        if idx == nil then
            tCache[sBoneName] = false
            tCache._missing = tCache._missing or {}
            tCache._missing[sBoneName] = RealTime() + 0.25
        end
    end
    if idx == false then return nil end
    return idx
end

-- Une fois par vue : les passages suivants du meme joueur dans la meme vue
-- (translucide...) retomberaient sur les memes pixels (cl_ark_dessin_joueur.lua).
local _vuAccessoires = setmetatable({}, {__mode = "k"})

-- PAS PLUS DE DEUX MODELES CREES PAR IMAGE (21/11, FPS du convoi). `ClientsideModel`
-- charge le .mdl de facon SYNCHRONE : une foule qui entre dans la zone (convoi,
-- arrivee sur un champ de bataille) demandait ses dizaines d'accessoires dans la
-- MEME image, d'ou des images figees de 17 ms et plus chez tout le monde
-- (OPTIMISATION.md, §2 : file drainee). Les suivants apparaissent aux images
-- d'apres, quelques centiemes de seconde plus tard ; rien ne change une fois poses.
local CREATIONS_PAR_IMAGE = 2
local _creeImage, _creeN = -1, 0
local function CreationPermise()
    local n = FrameNumber()
    if _creeImage ~= n then _creeImage, _creeN = n, 0 end
    if _creeN >= CREATIONS_PAR_IMAGE then return false end
    _creeN = _creeN + 1
    return true
end
-- 19/12/2026 : ArkInventory:GetItemData n'existe pas (reste de l'ancien systeme d'objets, comme les champs sModel,
-- sRarity et bIsDoubleKatana qu'il attend) : sans cette garde, une arme qui rendrait un objet par GetSwordItem
-- planterait ce dessin chez le client a chaque image.
local function DonneesObjet(sItem)
    if not sItem or not ArkInventory or not isfunction(ArkInventory.GetItemData) then return nil end
    return ArkInventory:GetItemData(sItem)
end

hook.Add("PostPlayerDraw", "ArkAccessories:PlayerDrawAccessories", function(pPlayer, flags)
    -- Reflet de l'eau : ce passage ne montre que les jambes du joueur, ce qui
    -- se dessine ici est au-dessus de la surface (cl_ark_refraction_legere.lua).
    if ARK_PasseRefraction then return end
    if ARK_UneFoisParVue and ARK_UneFoisParVue(_vuAccessoires, pPlayer, flags) then return end

    local tP = ENT_META.GetTable(pPlayer) or pPlayer   -- champs du joueur (voir en tete de fichier)
    if tP.DO_NOT_DRAW_HEAD then return end
    if pPlayer:GetNWBool("ARK_InStaffMode", false) then return end

    -- Cull distance EN PREMIER : les joueurs lointains ne paient plus les
    -- checks NWBool/AdminMode/usurpation ci-dessous.
    -- Coupe : il ne reste a dessiner que ses accessoires de visage et ses armes (ArkAccessories.EstGarde).
    -- Sur un corps de remplacement (cadavre, monture, clone : ARK_DessinerVisageCouvert), de meme : ceux-la seuls.
    local bSurCorps = ARK_SUR_REMPLACANT ~= nil
    local bGardesSeuls = false
    if bSurCorps or ARK_CosmeticCulled(pPlayer) then
        if ARK_PorteCulled(pPlayer) then return end
        bGardesSeuls = true
    end

    local pLocal = LocalPlayer()
    local bLocal = pPlayer == pLocal   -- compare une fois (__eq moteur), relu plus bas

    if bLocal then
        local inCombat = pLocal.CombatMode and pLocal:CombatMode() or false
        if not inCombat and InFirstPerson() and not pLocal:GetNetworkVar("bNarutoRun") then return end
    end

    if pPlayer.AdminMode and pPlayer:AdminMode() then return end
    if pPlayer:GetNoDraw() and not bSurCorps then return end

    local pUsurp
    -- TheftIdentity, ByakuganEnabled et NaturalHermit:Passif : variables de l'ancien module, que rien n'ecrit ici. Trois
    -- appels moteur par joueur et par vue, meme pour qui ne porte rien (retires le 16/12/2026, image identique).
    if not bLocal then
        local tCauchemar = pLocal._buffs and pLocal._buffs["cauchemar"]
        if tCauchemar then
            local iCaster = pLocal:GetNetworkVar("CauchemarCaster") or 0
            local pCaster = Entity(iCaster)
            if IsValid(pCaster) and pPlayer != pCaster then
                pUsurp = pCaster
            end
        end
    end

    -- (un _ArkAccessorySID deja pose etait reecrit tel quel a chaque image : on ne l'ecrit plus que la premiere fois)
    local sOriginalSteamId = tP._ArkAccessorySID
    if not sOriginalSteamId then
        sOriginalSteamId = pPlayer:SteamID64()
        if sOriginalSteamId and sOriginalSteamId ~= "0" then pPlayer._ArkAccessorySID = sOriginalSteamId end
    end

    if not tP.UsurpModels then pPlayer.UsurpModels = {} end
    local sSteamId = pUsurp and pUsurp:SteamID64() or sOriginalSteamId
    local bEveilDirty = pPlayer:GetNWBool("Ark_EveilCielActive", false)   -- lu une fois, sert aux deux
    local bMauditMark = (pPlayer:GetNWBool("Ark_MarqueCielActive", false) or pPlayer:GetNWBool("Ark_MarqueTerreActive", false) or bEveilDirty)
    -- la marque n'entre dans la liste du joueur que plus bas : sans ce test, elle n'y entrait jamais chez un joueur coupe
    if bGardesSeuls and not bMauditMark and not PorteUnGarde(sSteamId and ArkAccessories.tModels[sSteamId]) then return end

    local bByakugan, bHermitPassif = false, false
    local sClan = (pPlayer.GetClan and pPlayer:GetClan()) or pPlayer:GetNWString("CharacterClan", "")

    if not bSurCorps and (tP._ArkAccLastSteamId ~= sSteamId
        or tP._ArkAccLastByakugan ~= bByakugan
        or tP._ArkAccLastClan ~= sClan
        or tP._ArkAccLastHermit ~= bHermitPassif
        or tP._ArkAccLastMaudit ~= bMauditMark
        or (bMauditMark and not (ArkAccessories.tModels[sSteamId] and ArkAccessories.tModels[sSteamId][FACE_MAUDIT]))   -- liste recue en entier pendant la marque
        or tP._ArkAccLastEveilDirty ~= bEveilDirty) then

        pPlayer._ArkAccLastSteamId = sSteamId
        pPlayer._ArkAccLastByakugan = bByakugan
        pPlayer._ArkAccLastClan = sClan
        pPlayer._ArkAccLastHermit = bHermitPassif
        pPlayer._ArkAccLastMaudit = bMauditMark
        pPlayer._ArkAccLastEveilDirty = bEveilDirty

        ArkAccessories.tModels[sSteamId] = ArkAccessories.tModels[sSteamId] or {}
        if bByakugan then
            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/byuactive/byuactive.mdl"] = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/byuactive/byuactive.mdl"] or {
                ["bBoneMerge"] = true
            }
            local tData = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/668/trucsrequintete.mdl"] or {}
            if IsValid(tData.eModel) then tData.eModel._ArkToRemove = true; tData.eModel:Remove() end
            if IsValid(tData.eModel2) then tData.eModel2._ArkToRemove = true; tData.eModel2:Remove() end
            if IsValid(tData.eAccessory) then tData.eAccessory._ArkToRemove = true; tData.eAccessory:Remove() end
            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/668/trucsrequintete.mdl"] = nil
            tData = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/marquesanin/marquesanin.mdl"] or {}
            if IsValid(tData.eModel) then tData.eModel._ArkToRemove = true; tData.eModel:Remove() end
            if IsValid(tData.eModel2) then tData.eModel2._ArkToRemove = true; tData.eModel2:Remove() end
            if IsValid(tData.eAccessory) then tData.eAccessory._ArkToRemove = true; tData.eAccessory:Remove() end
            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/marquesanin/marquesanin.mdl"] = nil

        elseif string.lower(sClan) == "hoshigaki" then

            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/668/trucsrequintete.mdl"] = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/668/trucsrequintete.mdl"] or {}
            local tData = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/byuactive/byuactive.mdl"] or {}
            if IsValid(tData.eModel) then tData.eModel._ArkToRemove = true; tData.eModel:Remove() end
            if IsValid(tData.eModel2) then tData.eModel2._ArkToRemove = true; tData.eModel2:Remove() end
            if IsValid(tData.eAccessory) then tData.eAccessory._ArkToRemove = true; tData.eAccessory:Remove() end
            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/byuactive/byuactive.mdl"] = nil
            tData = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/marquesanin/marquesanin.mdl"] or {}
            if IsValid(tData.eModel) then tData.eModel._ArkToRemove = true; tData.eModel:Remove() end
            if IsValid(tData.eModel2) then tData.eModel2._ArkToRemove = true; tData.eModel2:Remove() end
            if IsValid(tData.eAccessory) then tData.eAccessory._ArkToRemove = true; tData.eAccessory:Remove() end
            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/marquesanin/marquesanin.mdl"] = nil

        elseif bHermitPassif then
            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/marquesanin/marquesanin.mdl"] = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/marquesanin/marquesanin.mdl"] or {}
            local tData = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/byuactive/byuactive.mdl"] or {}
            if IsValid(tData.eModel) then tData.eModel._ArkToRemove = true; tData.eModel:Remove() end
            if IsValid(tData.eModel2) then tData.eModel2._ArkToRemove = true; tData.eModel2:Remove() end
            if IsValid(tData.eAccessory) then tData.eAccessory._ArkToRemove = true; tData.eAccessory:Remove() end
            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/byuactive/byuactive.mdl"] = nil
            tData = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/668/trucsrequintete.mdl"] or {}
            if IsValid(tData.eModel) then tData.eModel._ArkToRemove = true; tData.eModel:Remove() end
            if IsValid(tData.eModel2) then tData.eModel2._ArkToRemove = true; tData.eModel2:Remove() end
            if IsValid(tData.eAccessory) then tData.eAccessory._ArkToRemove = true; tData.eAccessory:Remove() end
            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/668/trucsrequintete.mdl"] = nil

        else
            local tData = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/byuactive/byuactive.mdl"] or {}
            if IsValid(tData.eModel) then tData.eModel._ArkToRemove = true; tData.eModel:Remove() end
            if IsValid(tData.eModel2) then tData.eModel2._ArkToRemove = true; tData.eModel2:Remove() end
            if IsValid(tData.eAccessory) then tData.eAccessory._ArkToRemove = true; tData.eAccessory:Remove() end
            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/byuactive/byuactive.mdl"] = nil

            tData = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/marquesanin/marquesanin.mdl"] or {}
            if IsValid(tData.eModel) then tData.eModel._ArkToRemove = true; tData.eModel:Remove() end
            if IsValid(tData.eModel2) then tData.eModel2._ArkToRemove = true; tData.eModel2:Remove() end
            if IsValid(tData.eAccessory) then tData.eAccessory._ArkToRemove = true; tData.eAccessory:Remove() end
            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/83/marquesanin/marquesanin.mdl"] = nil

            tData = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/668/trucsrequintete.mdl"] or {}
            if IsValid(tData.eModel) then tData.eModel._ArkToRemove = true; tData.eModel:Remove() end
            if IsValid(tData.eModel2) then tData.eModel2._ArkToRemove = true; tData.eModel2:Remove() end
            if IsValid(tData.eAccessory) then tData.eAccessory._ArkToRemove = true; tData.eAccessory:Remove() end
            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/668/trucsrequintete.mdl"] = nil
        end

        if bMauditMark then
            if not bEveilDirty then
                ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/398/sign_maudit01.mdl"] = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/398/sign_maudit01.mdl"] or {}
            else
                local tData = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/398/sign_maudit01.mdl"] or {}
                if IsValid(tData.eModel) then tData.eModel:Remove() end
                if IsValid(tData.eModel2) then tData.eModel2:Remove() end
                if IsValid(tData.eAccessory) then tData.eAccessory:Remove() end
                ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/398/sign_maudit01.mdl"] = nil
            end

            ArkAccessories.tModels[sSteamId]["models/slayn/arkaia/arkaia_face_maudit_01/arkaia_face_maudit_01.mdl"] = ArkAccessories.tModels[sSteamId]["models/slayn/arkaia/arkaia_face_maudit_01/arkaia_face_maudit_01.mdl"] or {}
        else
            local tData = ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/398/sign_maudit01.mdl"] or {}
            if IsValid(tData.eModel) then tData.eModel:Remove() end
            if IsValid(tData.eModel2) then tData.eModel2:Remove() end
            if IsValid(tData.eAccessory) then tData.eAccessory:Remove() end
            ArkAccessories.tModels[sSteamId]["models/arkaia/slayn/398/sign_maudit01.mdl"] = nil

            tData = ArkAccessories.tModels[sSteamId]["models/slayn/arkaia/arkaia_face_maudit_01/arkaia_face_maudit_01.mdl"] or {}
            if IsValid(tData.eModel) then tData.eModel:Remove() end
            if IsValid(tData.eModel2) then tData.eModel2:Remove() end
            if IsValid(tData.eAccessory) then tData.eAccessory:Remove() end
            ArkAccessories.tModels[sSteamId]["models/slayn/arkaia/arkaia_face_maudit_01/arkaia_face_maudit_01.mdl"] = nil
        end

    end

    local tItemData = emptyOffsets

    local bIsDoubleKatana = false

    if not pUsurp and not bSurCorps then
        -- Résolution katana avec cache + throttle : GetWeapon(class) scanne toute la
        -- weapon-list. Pour la foule de non-porteurs on évite 2x GetWeapon chaque frame
        -- en ne re-scannant qu'à ~4Hz tant qu'aucun katana n'est trouvé (latence <0.25s
        -- sur l'apparition d'un modèle de dos cosmétique, aucun impact PvP).
        local eWeapon = tP._ArkKatanaWep
        if not IsValid(eWeapon) then
            eWeapon = nil
            local now = CurTime()
            if (tP._ArkKatanaNextScan or 0) <= now then
                pPlayer._ArkKatanaNextScan = now + 0.25
                eWeapon = pPlayer:GetWeapon("naruto_katana_swep")
                if not IsValid(eWeapon) then
                    eWeapon = pPlayer:GetWeapon("naruto_sarbacane_swep")
                end
                if not IsValid(eWeapon) then eWeapon = nil end
                pPlayer._ArkKatanaWep = eWeapon
            end
        end

        -- Court-circuit : sans arme katana ET sans modèle déjà posé, tout le bloc
        -- ci-dessous n'est qu'un no-op — on l'évite entièrement.
        if IsValid(eWeapon) or tP._ArkKatanaModel then
        local eActiveWeapon = pPlayer:GetActiveWeapon()

        local bUniqueSword = false
        if IsValid(eWeapon) then
            local sSwordItem = (eWeapon.GetSwordItem and eWeapon:GetSwordItem()) or nil
            if sSwordItem then
                local tTmpData = DonneesObjet(sSwordItem)
                bUniqueSword = tTmpData and tTmpData.sRarity == "unique"
            end
        end

        if IsValid(eWeapon) and eActiveWeapon != eWeapon and (not ArkAccessories.GetSetting("perf_mode") or (LocalPlayer() == pPlayer) or bUniqueSword) then

            local sSword = eWeapon.GetSwordItem and eWeapon:GetSwordItem()
            tItemData = DonneesObjet(sSword)

            if tItemData and tItemData.bIsDoubleKatana then
                bIsDoubleKatana = true
            end

            if tItemData then

                local sKatanaSkin = pPlayer:GetNetworkVar("sKatanaSkin")
                if sKatanaSkin and sKatanaSkin != "" and tItemData.sRarity != "unique" then
                    local tCustomSkinData = DonneesObjet(sKatanaSkin)
                    if tCustomSkinData then
                        tItemData = tCustomSkinData
                    end
                end

                if pPlayer._ArkKatanaModel != tItemData.sModel and pPlayer._ArkKatanaModel then
                    local tOldKatanaData = ArkAccessories.tModels[sSteamId][pPlayer._ArkKatanaModel] or {}
                    if IsValid(tOldKatanaData.eModel) then tOldKatanaData.eModel:Remove() end
                    if IsValid(tOldKatanaData.eModel2) then tOldKatanaData.eModel2:Remove() end
                    if IsValid(tOldKatanaData.eAccessory) then tOldKatanaData.eAccessory:Remove() end
                    ArkAccessories.tModels[sSteamId][pPlayer._ArkKatanaModel] = nil
                    pPlayer._ArkKatanaModel = nil
                end

                ArkAccessories.tModels[sSteamId][tItemData.sModel] = ArkAccessories.tModels[sSteamId][tItemData.sModel] or {}
                pPlayer._ArkKatanaModel = tItemData.sModel

            end

        else

            if pPlayer._ArkKatanaModel then
                local tOldKatanaData = ArkAccessories.tModels[sSteamId][pPlayer._ArkKatanaModel] or {}
                if IsValid(tOldKatanaData.eModel) then tOldKatanaData.eModel:Remove() end
                if IsValid(tOldKatanaData.eModel2) then tOldKatanaData.eModel2:Remove() end
                if IsValid(tOldKatanaData.eAccessory) then tOldKatanaData.eAccessory:Remove() end
                ArkAccessories.tModels[sSteamId][pPlayer._ArkKatanaModel] = nil
                pPlayer._ArkKatanaModel = nil

                if tItemData.bIsDoubleKatana then
                    bIsDoubleKatana = false
                end
            end

        end
        end -- court-circuit bloc katana (IsValid(eWeapon) or _ArkKatanaModel)

    end

    local tModels = ArkAccessories.tModels[sSteamId]
    if not tModels or next(tModels) == nil then return end

    local iSizeRatio = pPlayer:GetModelScale()/0.85
    local sPlayerModel = pPlayer:GetModel()
    local bHideSword = pPlayer:GetNetworkVar("HideSwordModel", false)
    -- Lus une fois pour tout le joueur : rien dans la boucle ne les ecrit (le modele de dos n'est pose qu'au-dessus,
    -- ArkSID64 n'est ecrit qu'ici). Un SteamID64 nil se relit a chaque accessoire, comme avant.
    local sKatanaModel = tP._ArkKatanaModel
    local sidAcc

    for sModel, tData in pairs(tModels) do

        if bGardesSeuls and not ArkAccessories.EstGarde(sModel) then continue end
        if bSurCorps and not bMauditMark and ETATS_GARDES[sModel] then continue end   -- marque finie, pas encore retiree
        -- Fusionne aux os du vrai joueur, dessine par le moteur : rien a poser sur le corps de remplacement.
        if bSurCorps and tData.bBoneMerge then continue end

        if not IsValid(tData.eModel) then
            if not CreationPermise() then continue end
            tData.eModel = ClientsideModel(sModel, RENDERGROUP_BOTH)
            -- ClientsideModel peut renvoyer NULL (limite de clientside models
            -- atteinte / modele absent cote client) -> on saute cette entree au
            -- lieu d'indexer un nil (crash DrawModel).
            if not IsValid(tData.eModel) then tData.eModel = nil continue end

            tData.eModel:DrawShadow(false)
            if not tData.bBoneMerge then
                tData.eModel:SetNoDraw(true)
            else
                tData.eModel:SetNoDraw(false)
                tData.eModel:AddEffects(EF_BONEMERGE + EF_BONEMERGE_FASTCULL)
                tData.eModel:SetParent(pPlayer)
            end
        end

        local tOffsetsBase = ArkAccessories.Config["tMaskOffsets"][sModel] or emptyOffsets
        local legacy = ArkAccessoryEditing.Players[pPlayer] and ArkAccessoryEditing.Players[pPlayer][sModel]
        local sid = sidAcc
        if sid == nil then
            sid = tP.ArkSID64 or pPlayer:SteamID64()
            if sid ~= "0" then   -- un "0" (joueur pas encore authentifie) n'est pas garde : on relit au prochain appel
                pPlayer.ArkSID64 = sid
                sidAcc = sid
            end
        end
        local keepLegacy = false
        if legacy and tOffsetsBase._ArkPlacementDefault then   -- (aucun reglage de l'ancien editeur : rien a chercher)
            local personal = ArkAccessoryOffsets and ArkAccessoryOffsets.PlayerOffsets[sid]
            keepLegacy = not ((personal and personal[sModel])
                or (ArkAccessoryOffsets and ArkAccessoryOffsets.GlobalOffsets[sModel]))
        end
        if keepLegacy then tOffsetsBase = emptyOffsets end
        local tOffsets = tOffsetsBase

        -- Résolution effective (perso > global > hardcode) via ArkAccessoryOffsets
        local effPos, effAng, effScale, effBone
        if not keepLegacy and ArkAccessoryOffsets and ArkAccessoryOffsets.Rendu then
            tData._ArkOffsetsCache = tData._ArkOffsetsCache or {}
            -- L'os naturel d'un calage de base est deja mesure sur la geometrie.
            -- Certains modeles ont une origine eloignee de leur partie visible :
            -- ne pas la confondre avec l'endroit porte et re-ancrer le defaut.
            -- Perso/staff continuent de passer par Reancrer, sans changement.
            -- Les deux etapes sont dans Rendu, qui garde le resultat tant que rien ne change.
            effPos, effAng, effScale, effBone = ArkAccessoryOffsets:Rendu(pPlayer, sModel, tData._ArkOffsetsCache,
                sPlayerModel, tP._ArkAccSid)
        end

        if effPos and effAng and effBone then
            tData._ArkResolvedOffsets = tData._ArkResolvedOffsets or {}
            tOffsets = tData._ArkResolvedOffsets
            tOffsets.vecPos, tOffsets.angAngle = effPos, effAng
            tOffsets.vecMatrix, tOffsets.sBoneId = effScale or scale_one, effBone
            tOffsets.bNotScale, tOffsets.tTwice = tOffsetsBase.bNotScale, tOffsetsBase.tTwice
        end

        -- `continue` et NON `return` : on est dans `for sModel, tData in pairs(tModels)`.
        --
        -- Un `return` ici sortait de TOUTE la fonction de dessin du joueur : le
        -- premier accessoire dont l'os est introuvable (os absent du modele
        -- courant, joueur transforme, modele pas encore charge) faisait
        -- disparaitre tous les accessoires SUIVANTS. Et comme `pairs` n'a pas
        -- d'ordre garanti, ce ne sont pas les memes qui disparaissent d'un
        -- client a l'autre : chacun voit un jeu different sur le meme joueur.
        local iBoneId = Ark_GetBoneIndex(pPlayer, tOffsets.sBoneId or "ValveBiped.Bip01_Head1", sPlayerModel, tP)
        if not iBoneId then continue end
        -- Corps a la premiere personne (cl_ark_corps_pp.lua) : un masque ou un chapeau serait colle a l'oeil.
        if bLocal and ARK_CORPS_PP and ARK_CORPS_PP.Actif() and ARK_CORPS_PP.OsTete(pPlayer, iBoneId) then continue end

        local vecBonePos, angBone = Ark_GetAccessoryBonePosAng(pPlayer, iBoneId, tP)
        if not vecBonePos or not angBone then continue end

        local bModel = ArkAccessoryEditing.sModelSelected == sModel
        local vecPreview = vector_zero
        local angPreview = ang_zero
        local fScalePreview = 1

        if bModel and bLocal then

            vecPreview = ArkAccessoryEditing.iOffsetPos or vector_zero
            angPreview = ArkAccessoryEditing.iOffsetAngle or ang_zero
            fScalePreview = ArkAccessoryEditing.fOffsetScale or 1

        end

        -- Preview live du nouvel éditeur (perso / staff global)
        local bLiveEdit = ArkAccessoryOffsetEditing
            and ArkAccessoryOffsetEditing.modelPath == sModel
            and bLocal
        if bLiveEdit then
            local e = ArkAccessoryOffsetEditing
            tOffsets = {
                vecPos    = Vector(e.pos.x or 0, e.pos.y or 0, e.pos.z or 0),
                angAngle  = Angle(e.ang.p or 0, e.ang.w or 0, e.ang.r or 0),
                vecMatrix = Vector(e.scale.x or 1, e.scale.y or 1, e.scale.z or 1),
                sBoneId   = e.bone,
                bNotScale = tOffsetsBase.bNotScale,
                tTwice    = tOffsetsBase.tTwice,
            }
            -- Re-resolve bone si edit change la bone
            -- `continue` (et non `return`, qui effacait les accessoires suivants du joueur local pendant l'edition :
            -- meme raison que plus haut, 06/12/2026)
            iBoneId = Ark_GetBoneIndex(pPlayer, tOffsets.sBoneId, sPlayerModel, tP)
            if not iBoneId then continue end
            vecBonePos, angBone = Ark_GetAccessoryBonePosAng(pPlayer, iBoneId, tP)
            if not vecBonePos or not angBone then continue end
        end

        -- Lecture seule (06/12/2026) : on creait ici une table vide pour CHAQUE joueur croise, a chaque image, jamais
        -- purgee (elle gardait les joueurs partis). Les ecrivains (editeur, reception reseau) la creent eux-memes.
        local tEdition = ArkAccessoryEditing.Players[pUsurp or pPlayer]
        local tPersoEditing = tEdition and tEdition[sModel] or emptyOffsets

        -- LA TETE DE LA SILHOUETTE (12/12/2026, sh_ark_silhouette.lua) : un masque ou un
        -- chapeau suit la POSITION de l'os de la tete, pas son echelle ; quand le curseur
        -- Tete l'agrandit, il grandit avec elle, ecart compris. Un modele fusionne la suit
        -- deja seul. Tete a 0 (tous les persos d'avant) : 1, rien ne change.
        local fTete = tP.ARKSilTete
        if not fTete or tData.bBoneMerge
            or (tOffsets.sBoneId or "ValveBiped.Bip01_Head1") ~= "ValveBiped.Bip01_Head1" then fTete = 1 end
        local fPosScale = ((tOffsets.bNotScale and 1) or iSizeRatio) * fTete
        local basePos = tOffsets.vecPos or vector_zero
        local editPos = bModel and vecPreview or (tPersoEditing.vec or vector_zero)
        local baseAng = tOffsets.angAngle or ang_zero
        local editAng = bModel and angPreview or (tPersoEditing.ang or ang_zero)
        local vecPosOffset = tData._ArkDrawOffset or Vector()
        local angOffset = tData._ArkDrawAngle or Angle()
        tData._ArkDrawOffset, tData._ArkDrawAngle = vecPosOffset, angOffset
        -- (composantes lues et ecrites en un appel : `v.x` est un appel moteur a chaque lecture)
        local bx, by, bz = basePos:Unpack()
        local ex, ey, ez = editPos:Unpack()
        vecPosOffset:SetUnpacked((bx + ex) * fPosScale, (by + ey) * fPosScale, (bz + ez) * fPosScale)
        bx, by, bz = baseAng:Unpack()
        ex, ey, ez = editAng:Unpack()
        angOffset:SetUnpacked(bx + ex, by + ey, bz + ez)

        local vecPos, angAngle = LocalToWorld(
            vecPosOffset,
            angOffset,
            vecBonePos,
            angBone
        )

        if tData.eModel:GetSkin() != (tData.iSkin or 0) then
            tData.eModel:SetSkin(tData.iSkin or 0)
        end

        -- La matrice reste propre a cette entite, y compris pour le port double.
        local baseScale = tOffsets.vecMatrix or scale_one
        local bodyScale = (tOffsets.bNotScale and 1 or iSizeRatio) * fTete
        local vecScale = tData._ArkDrawScale or Vector()
        tData._ArkDrawScale = vecScale
        local k = bodyScale * (bModel and fScalePreview or (tPersoEditing.scale or 1))
        bx, by, bz = baseScale:Unpack()
        vecScale:SetUnpacked(bx * k, by * k, bz * k)

        if sKatanaModel == sModel and tItemData and tItemData.OverrideBackScale then
            vecScale = vecScale * tItemData.tUsedModelScale
        elseif sKatanaModel == sModel and tItemData and tItemData.tUsedModelScaleMatrix then
            vecScale = vecScale * tItemData.tUsedModelScaleMatrix
        end

        ArkAccessories.ApplyRenderScale(tData.eModel, vecScale)

        -- Modèle bonemerge : transform + bones + draw pilotés par le moteur (SetParent
        -- + EF_BONEMERGE). SetPos/SetAngles seraient écrasés et SetupBones refait par le
        -- moteur au draw — on ne garde que EnableMatrix (échelle) ci-dessus.
        if not tData.bBoneMerge then
            tData.eModel:SetPos(vecPos)
            tData.eModel:SetAngles(angAngle)
            tData.eModel:SetupBones()
        end

        local bIsBackKatana = (sKatanaModel == sModel)

        -- Couleur d'equipe des brassards. Le modele est dessine A LA MAIN ici : dans ce cas
        -- Entity:SetColor n'est pas applique par le moteur, il faut moduler la couleur de
        -- rendu autour du draw. La texture du brassard etant blanche, la multiplication
        -- donne la couleur en saturation pleine.
        -- Retourne nil des que le modele n'est pas un brassard : cout nul pour tous les
        -- autres accessoires.
        local cEquipe = ARK_BRASSARD and ARK_BRASSARD.Couleur(sModel, tData.iSkin)
        if cEquipe then
            render.SetColorModulation(cEquipe.r / 255, cEquipe.g / 255, cEquipe.b / 255)
        end

        if not tData.bBoneMerge and not (bIsBackKatana and bHideSword) then
            tData.eModel:DrawModel()
        end

        -- Remise a blanc INCONDITIONNELLE : la modulation est un etat global du renderer.
        -- Si on ne la remet pas, tout ce qui est dessine ensuite dans la frame — les autres
        -- accessoires, les armes, le joueur suivant — hérite de la teinte de l'equipe.
        if cEquipe then
            render.SetColorModulation(1, 1, 1)
        end

        if tOffsets.tTwice or (bIsDoubleKatana and bIsBackKatana) then

            local tTwiceData = tOffsets.tTwice
            if not tTwiceData and bIsDoubleKatana and bIsBackKatana then

                tTwiceData = tOffsets
            end

            local sTargetModel = (tOffsets.tTwice and tTwiceData.sModel) or sModel

            if not IsValid(tData.eModel2) then
                if not CreationPermise() then continue end
                tData.eModel2 = ClientsideModel(sTargetModel, RENDERGROUP_BOTH)

                -- ClientsideModel rend NULL quand le plafond du moteur est
                -- atteint (et il l'est d'autant plus vite qu'on ne purgeait
                -- jamais les modeles des joueurs partis). Sans ce test, le
                -- SetNoDraw juste en dessous levait une erreur Lua a CHAQUE
                -- frame dans PostPlayerDraw, ce qui coupe non seulement le
                -- reste des accessoires mais aussi les renderers voisins
                -- inscrits sur le meme hook (masques, armes de dos).
                if not IsValid(tData.eModel2) then
                    tData.eModel2 = nil
                    continue
                end

                tData.eModel2:SetNoDraw(true)

                if IsValid(tData.eModel) then
                    local sMaterial = tData.eModel:GetMaterial()
                    if sMaterial and sMaterial ~= "" then
                        tData.eModel2:SetMaterial(sMaterial)
                    end
                    local cColor = tData.eModel:GetColor()
                    if cColor and (cColor.r ~= 255 or cColor.g ~= 255 or cColor.b ~= 255 or cColor.a ~= 255) then
                        tData.eModel2:SetColor(cColor)
                    end
                end
            end

            if tData.eModel2:GetModel() != sTargetModel then
                tData.eModel2:SetModel(sTargetModel)
            end

            local baseScale2 = tOffsets.vecMatrix or scale_one
            local bodyScale2 = (tOffsets.bNotScale and 1 or iSizeRatio) * fTete
            local vecScale2 = tData._ArkDrawScale2 or Vector()
            tData._ArkDrawScale2 = vecScale2
            vecScale2.x, vecScale2.y, vecScale2.z = baseScale2.x * bodyScale2, baseScale2.y * bodyScale2, baseScale2.z * bodyScale2

            if sKatanaModel == sModel and tItemData and tItemData.OverrideBackScale then
                vecScale2 = vecScale2 * tItemData.tUsedModelScale
            end

            local fCustomScale = bModel and fScalePreview or (tPersoEditing.scale or 1)
            vecScale2.x, vecScale2.y, vecScale2.z = vecScale2.x * fCustomScale, vecScale2.y * fCustomScale, vecScale2.z * fCustomScale

            -- vecScale2 et NON vecScale : le second modele (2e lame d'un port
            -- double) recevait l'echelle du PREMIER. Tout ce qui est calcule
            -- juste au-dessus pour lui (OverrideBackScale, taille perso) etait
            -- jete, et sa taille suivait silencieusement l'autre lame.
            ArkAccessories.ApplyRenderScale(tData.eModel2, vecScale2)

            -- Meme calcul que la premiere lame, avec ses propres objets :
            -- ni les offsets de configuration ni l'autre lame ne sont mutes.
            local basePos2 = tTwiceData.vecPos or vector_zero
            local editPos2 = bModel and vecPreview or (tPersoEditing.vec or vector_zero)
            local baseAng2 = tTwiceData.angAngle or ang_zero
            local editAng2 = bModel and angPreview or (tPersoEditing.ang or ang_zero)
            local vecPosOffset2 = tData._ArkDrawOffset2 or Vector()
            local angOffset2 = tData._ArkDrawAngle2 or Angle()
            tData._ArkDrawOffset2, tData._ArkDrawAngle2 = vecPosOffset2, angOffset2
            vecPosOffset2.x = (basePos2.x + editPos2.x) * fPosScale
            vecPosOffset2.y = (basePos2.y + editPos2.y) * fPosScale
            vecPosOffset2.z = (basePos2.z + editPos2.z) * fPosScale
            angOffset2.p, angOffset2.y, angOffset2.r = baseAng2.p + editAng2.p, baseAng2.y + editAng2.y, baseAng2.r + editAng2.r

            if bIsDoubleKatana and bIsBackKatana then
                vecPosOffset2.y, vecPosOffset2.z = vecPosOffset2.y + 3, vecPosOffset2.z - 15
                angOffset2.p = angOffset2.p + 180
            end

            local vecPos2, angAngle2 = LocalToWorld(
                vecPosOffset2,
                angOffset2,
                vecBonePos,
                angBone
            )

            tData.eModel2:SetPos(vecPos2)
            tData.eModel2:SetAngles(angAngle2)
            tData.eModel2:SetupBones()
            if not (bIsBackKatana and bHideSword) then
                tData.eModel2:DrawModel()
            end
        end
    end

end)

-- ─── PRECHARGEMENT PENDANT L'ECRAN DE SELECTION (22/11/2026) ────────────────
--
-- Un modele d'accessoire jamais charge coute ~18 ms a sa premiere creation (mediane au banc, jusqu'a 150 ms) : le
-- moteur lit le .mdl et ses textures en bloquant, en plein jeu, la premiere fois qu'on croise celui qui le porte.
-- util.PrecacheModel ne charge RIEN cote client (0 ms, et la creation suivante paie toujours) ; creer puis retirer
-- le modele, si : la creation suivante tombe a 0,03 ms. On le fait pendant l'ecran de selection de personnage (un
-- menu, pas un combat), un modele par image, pour les accessoires que portent les joueurs connectes (et les deux
-- tetes). Des que le joueur entre en jeu, on s'arrete : le reste se charge comme avant, a la vue.
local ArkAcc_Prechargement
do
    local vus, file, tete, vuMenu, limite = {}, {}, 1, false, 0
    local function Etape()
        -- 23/11 : IsValid et non « ~= nil » : la creation de personnage et l'animateur retirent l'ecran sans remettre la
        -- globale a nil ; le prechargement continuait alors en jeu
        local menu = IsValid(_G.ARK_CharacterSelectMenu)
        if not menu then
            -- menu pas encore ouvert (le snapshot arrive avant lui) : on l'attend un peu ; ferme : fini
            if vuMenu or CurTime() > limite then hook.Remove("Think", "ArkAccessories_Prechargement") file, tete = {}, 1 end
            return
        end
        vuMenu = true
        local m = file[tete]
        if not m then hook.Remove("Think", "ArkAccessories_Prechargement") return end
        tete = tete + 1
        local e = ClientsideModel(m, RENDERGROUP_OPAQUE)
        if IsValid(e) then e:Remove() end
    end
    function ArkAcc_Prechargement(m)
        -- desactive tant que le serveur ne l'a pas allume (autorun/sh_ark_precharge_accessoires.lua)
        local cv = GetConVar("ark_precharge_accessoires")
        if not (cv and cv:GetBool()) then return end
        if vuMenu and not IsValid(_G.ARK_CharacterSelectMenu) then return end   -- deja en jeu
        if not isstring(m) or m == "" or vus[m] then return end
        vus[m] = true
        if #file == 0 then
            for _, t in ipairs(ARK_HEAD_MODELS or {}) do if not vus[t] then vus[t] = true file[#file + 1] = t end end
        end
        file[#file + 1] = m
        if limite == 0 then limite = CurTime() + 30 end
        hook.Add("Think", "ArkAccessories_Prechargement", Etape)
    end
end

net.Receive("ArkAccessories_Sync", function()

    local iNetId = net.ReadUInt(2)

    if iNetId == 3 then

        local iCount = net.ReadUInt(8)

        for i = 1, iCount do

            local sPlayerSteamId = net.ReadString()
            local tOld = ArkAccessories.tModels[sPlayerSteamId]
            if tOld then
                for _, tData in pairs(tOld) do
                    if IsValid(tData.eModel) then tData.eModel:Remove() end
                    if IsValid(tData.eModel2) then tData.eModel2:Remove() end
                    if IsValid(tData.eAccessory) then tData.eAccessory:Remove() end
                end
            end
            ArkAccessories.tModels[sPlayerSteamId] = {}

            local iCount = net.ReadUInt(16)
            for i = 1, iCount do

                local sModel = net.ReadString()
                local iSkin = net.ReadUInt(5)

                ArkAccessories.tModels[sPlayerSteamId][sModel] = {
                    ["iSkin"] = iSkin,
                }
                ArkAcc_Prechargement(sModel)

            end

        end

    elseif iNetId == 1 then

        local sPlayerSteamId = net.ReadString()
        local sModel = net.ReadString()
        local iSkin = net.ReadUInt(5)

        ArkAccessories.tModels[sPlayerSteamId] = ArkAccessories.tModels[sPlayerSteamId] or {}
        local tExisting = ArkAccessories.tModels[sPlayerSteamId][sModel]
        if tExisting then
            -- Le message ne change que le skin. Le prochain dessin le pose
            -- sur le modele existant ; un modele invalide sera recree comme
            -- avant. Les retraits et les snapshots complets gardent leur purge.
            tExisting.iSkin = iSkin
            return
        end
        ArkAccessories.tModels[sPlayerSteamId][sModel] = {
            ["iSkin"] = iSkin,
        }
        ArkAcc_Prechargement(sModel)

    elseif iNetId == 2 then

        local sPlayerSteamId = net.ReadString()
        local sModel = net.ReadString()

        ArkAccessories.tModels[sPlayerSteamId] = ArkAccessories.tModels[sPlayerSteamId] or {}
        if not ArkAccessories.tModels[sPlayerSteamId][sModel] then return end

        local tData = ArkAccessories.tModels[sPlayerSteamId][sModel]
        if tData then
            if IsValid(tData.eModel) then tData.eModel:Remove() end
            if IsValid(tData.eModel2) then tData.eModel2:Remove() end
            if IsValid(tData.eAccessory) then tData.eAccessory:Remove() end
        end
        ArkAccessories.tModels[sPlayerSteamId][sModel] = nil

    end

end)

-- ─── Purge des modeles d'accessoires des joueurs partis ──────────────────────
--
-- Il n'y en avait AUCUNE : ni PlayerDisconnected, ni EntityRemoved, ni balayage.
-- Chaque joueur croise dans la partie laissait donc ses ClientsideModel vivants
-- jusqu'au changement de carte. Le moteur plafonne ces modeles : une fois le
-- budget epuise, ClientsideModel rend NULL et les accessoires des joueurs
-- SUIVANTS n'apparaissent plus — au hasard, selon qui s'est connecte avant.
-- C'est le « ca devient aleatoire » remonte en jeu, et l'amplificateur de tout
-- le reste.
local function ArkAcc_PurgerSeau(sSteamId)
    local tModels = ArkAccessories.tModels[sSteamId]
    if not tModels then return end
    for _, tData in pairs(tModels) do
        if IsValid(tData.eModel) then tData.eModel:Remove() end
        if IsValid(tData.eModel2) then tData.eModel2:Remove() end
        if IsValid(tData.eAccessory) then tData.eAccessory:Remove() end
    end
    ArkAccessories.tModels[sSteamId] = nil
end

hook.Add("PlayerDisconnected", "ArkAccessories_PurgeOnLeave", function(pPlayer)
    if not IsValid(pPlayer) then return end
    local sid = pPlayer:SteamID64()
    if sid then ArkAcc_PurgerSeau(sid) end
end)

-- Filet de securite : le hook ci-dessus a besoin d'une entite encore valide, et
-- il ne couvre ni un joueur sorti pendant un chargement, ni un seau ecrit sous
-- une identite usurpee. Un balayage lent rattrape tout ce qui n'a plus de
-- joueur connecte en face.
timer.Create("ArkAccessories_SweepOrphans", 20, 0, function()
    if not ArkAccessories or not ArkAccessories.tModels then return end

    local vivants = {}
    for _, p in ipairs(player.GetAll()) do
        local sid = p:SteamID64()
        if sid then vivants[sid] = true end
    end
    -- Aucun joueur resolu (chargement en cours) : ne rien purger, sinon on
    -- viderait tout au pire moment.
    if next(vivants) == nil then return end

    for sid in pairs(ArkAccessories.tModels) do
        if not vivants[sid] then ArkAcc_PurgerSeau(sid) end
    end
end)

concommand.Add("juk_opti", function()

    // Remove all accessories models
    for sSteamId, tModels in pairs(ArkAccessories.tModels) do

        for sModel, tData in pairs(tModels) do

            if IsValid(tData.eModel) then
                tData.eModel:Remove()
            end
            if IsValid(tData.eModel2) then
                tData.eModel2:Remove()
            end
            if IsValid(tData.eAccessory) then
                tData.eAccessory:Remove()
            end

        end

    end

    //ArkPlayersHeads
    //        ArkPlayersHeads[pPlayer:SteamID64()] = pPlayer._ArkHead

    for _, head in pairs(ArkPlayersHeads) do

        if IsValid(head) then
            head:Remove()
        end

    end

end)

// Edit accessories

ArkAccessoryEditing = ArkAccessoryEditing or {}

ArkAccessoryEditing.PresetFile = "arkaia/accessory_presets.json"

function ArkAccessoryEditing:LoadPresets()

    if self.bPresetsLoaded then return end
    self.bPresetsLoaded = true
    self.tPresets = {}

    if not file.Exists(self.PresetFile, "DATA") then return end

    local sData = file.Read(self.PresetFile, "DATA")
    if not sData or sData == "" then return end

    local tData = util.JSONToTable(sData)
    if istable(tData) then
        self.tPresets = tData
    end

end

function ArkAccessoryEditing:WritePresets()

    file.CreateDir("arkaia")
    file.Write(self.PresetFile, util.TableToJSON(self.tPresets or {}, true))

end

function ArkAccessoryEditing:GetPresetBucket(sSteamId, sModel)

    if not sSteamId or not sModel then return {} end

    self:LoadPresets()
    self.tPresets[sSteamId] = self.tPresets[sSteamId] or {}
    self.tPresets[sSteamId][sModel] = self.tPresets[sSteamId][sModel] or {}

    return self.tPresets[sSteamId][sModel]

end

function ArkAccessoryEditing:NormalizePresetName(sName)

    sName = string.Trim(tostring(sName or ""))
    if sName == "" then return nil end

    return sName

end

function ArkAccessoryEditing:SavePreset(sSteamId, sModel, sName, vecPos, ang, fScale)

    sName = self:NormalizePresetName(sName)
    if not sName then return end

    local tBucket = self:GetPresetBucket(sSteamId, sModel)
    tBucket[sName] = {
        pos = {x = vecPos.x, y = vecPos.y, z = vecPos.z},
        ang = {p = ang.p, y = ang.y, r = ang.r},
        scale = fScale or 1,
    }

    self:WritePresets()

    return sName

end

function ArkAccessoryEditing:DeletePreset(sSteamId, sModel, sName)

    sName = self:NormalizePresetName(sName)
    if not sName then return end

    local tBucket = self:GetPresetBucket(sSteamId, sModel)
    if not tBucket[sName] then return end

    tBucket[sName] = nil
    self:WritePresets()

    return true

end

function ArkAccessoryEditing:GetPresetData(sSteamId, sModel, sName)

    sName = self:NormalizePresetName(sName)
    if not sName then return end

    local tBucket = self:GetPresetBucket(sSteamId, sModel)
    return tBucket[sName]

end

-- 19/12/2026 : fond des boutons de l'editeur. Ils dessinaient l'image de l'ancien module de missives (ArkMissives,
-- retire le 09/05/2026, image comprise) : erreur Lua a chaque image, ni fond ni texte. Fond plat, comme le champ
-- « Nom du preset » du meme panneau.
local COL_BOUTON, COL_BOUTON_SURVOL, COL_BOUTON_BORD = Color(22, 27, 32), Color(32, 39, 46), Color(20, 24, 28)
local function FondBouton(pnl, w, h)
    draw.RoundedBox(6, 0, 0, w, h, pnl:IsHovered() and COL_BOUTON_SURVOL or COL_BOUTON)
    surface.SetDrawColor(COL_BOUTON_BORD)
    surface.DrawOutlinedRect(0, 0, w, h, 1)
end

function ArkAccessoryEditing:Menu(sModel)

    -- Les nouveaux calages sont absolus ; les faire editer par le gizmo qui
    -- enregistre ce meme repere, sans les convertir en anciens deltas.
    if ArkAccessoryOffsets and ArkAccessoryOffsets.GetDefault
        and ArkAccessoryOffsets:GetDefault(sModel, false) and ArkAccessory_OpenOffsetEditor then
        return ArkAccessory_OpenOffsetEditor(sModel, "perso")
    end

    if IsValid(self.vMenu) then
        self.vMenu:Remove()
    end

    if not sModel then return end
    self.sModelSelected = sModel

    local pLocal = LocalPlayer()
    local sSteamId = pLocal:SteamID64()

    ArkAccessoryEditing.Players[pLocal] = ArkAccessoryEditing.Players[pLocal] or {}
    local tEditing = table.Copy(ArkAccessoryEditing.Players[pLocal][sModel] or {})

    self.iOffsetPos = (tEditing.vec or Vector())
    self.iOffsetAngle = (tEditing.ang or Angle())
    self.fOffsetScale = (tEditing.scale or 1)

    local sKatanaModel = nil

    local sKatanaSkin = LocalPlayer():GetNetworkVar("sKatanaSkin", "")
    if sKatanaSkin and sKatanaSkin != "" then
        local tItemData = DonneesObjet(sKatanaSkin)
        sKatanaModel = tItemData and tItemData.sModel
    end

    if pLocal._ArkKatanaModel == sModel or sModel == sKatanaModel then
        self.fOffsetScale = 1
    end

    local iNumSliders = #ArkAccessories.Config["tEditConfig"]

    if pLocal._ArkKatanaModel == sModel or sModel == sKatanaModel then
        iNumSliders = iNumSliders - 1
    end

    local iSliderHeight = RY(90) + RY(8)
    local iTitleHeight = RY(75)
    local iPresetsHeight = RY(90)
    local iActionsHeight = RY(60)
    local iContainerMargins = RY(20)
    local iPadding = RY(35)

    local iTotalHeight = iTitleHeight + (iNumSliders * iSliderHeight) + iPresetsHeight + iActionsHeight + iContainerMargins + iPadding

    self.vMenu = vgui.Create("DFrame")
    self.vMenu:SetSize(RX(420), iTotalHeight)
    self.vMenu:SetPos(RX(50), RY(50))
    self.vMenu:SetTitle("")
    self.vMenu:SetDraggable(true)
    self.vMenu:SetSizable(false)
    self.vMenu:ShowCloseButton(false)
    self.vMenu:MakePopup()
    self.vMenu:SetAlpha(0)
    self.vMenu:AlphaTo(255, 0.3)
    self.vMenu.Paint = function(_self, w, h)

        ArkAccessoryEditing.angRotation = ArkAccessoryEditing.angRotation or ang_zero
        ArkAccessoryEditing.iZoom = ArkAccessoryEditing.iZoom or 1

        local iMouseX, iMouseY = gui.MouseX(), gui.MouseY()
        local iWinX, iWinY = _self:GetPos()
        local bInPanel = iMouseX >= iWinX and iMouseX <= iWinX + w and iMouseY >= iWinY and iMouseY <= iWinY + h

        if input.IsMouseDown(MOUSE_FIRST) and not bInPanel then

            ArkAccessoryEditing.iStart = ArkAccessoryEditing.iStart or iMouseX
            ArkAccessoryEditing.iBaseMouseX = ArkAccessoryEditing.iBaseMouseX or iMouseX
            ArkAccessoryEditing.iBaseMouseY = ArkAccessoryEditing.iBaseMouseY or iMouseY

            local iAngleToAdd = (iMouseX - ArkAccessoryEditing.iBaseMouseX) * 0.2
            ArkAccessoryEditing.angRotation = ArkAccessoryEditing.angRotation + Angle(0, iAngleToAdd, 0)
            ArkAccessoryEditing.iBaseMouseX = iMouseX

            local iZoomToAdd = (iMouseY - ArkAccessoryEditing.iBaseMouseY) * 0.2
            ArkAccessoryEditing.iZoom = ArkAccessoryEditing.iZoom + iZoomToAdd
            ArkAccessoryEditing.iBaseMouseY = iMouseY

        else
            ArkAccessoryEditing.iStart = nil
            ArkAccessoryEditing.iBaseMouseX = nil
            ArkAccessoryEditing.iBaseMouseY = nil
        end

        draw.RoundedBox(8, RX(4), RY(4), w, h, Color(0, 0, 0, 80))

        draw.RoundedBox(8, 0, 0, w, h, Color(26, 26, 26, 200))

        draw.RoundedBox(8, RX(2), RY(2), w - RX(4), h - RY(4), Color(31, 31, 31, 180))

        draw.RoundedBox(6, RX(4), RY(4), w - RX(8), h - RY(8), Color(40, 40, 40, 30))

        draw.SimpleText("ÉDITEUR D'ACCESSOIRES", ArkAccessories.AbsFont(36, 4), RX(15), RY(20), color_white)
        draw.SimpleText("Ajustez la position, la rotation et la taille", ArkAccessories.AbsFont(28, 2), RX(15), RY(45), Color(200, 200, 200))

    end

    ArkFocusedFrame = self.vMenu

    local w, h = self.vMenu:GetSize()

    local vClose = vgui.Create("DButton", self.vMenu)
    vClose:SetSize(RY(28), RY(28))
    vClose:SetPos(RX(420) - RY(28) - RX(15), RY(15))
    vClose:SetText("")
    function vClose:Paint(w, h)
        local col = self:IsHovered() and Color(220, 80, 80) or Color(180, 180, 180)
        draw.SimpleText("✕", ArkAccessories.AbsFont(18, 3), w / 2, h / 2, col, 1, 1)
    end
    function vClose:DoClick()
        ArkAccessoryEditing.vMenu:AlphaTo(0, 0.3, 0, function()
            if IsValid(ArkAccessoryEditing.vMenu) then ArkAccessoryEditing.vMenu:Remove() end
        end)
    end

    local vContent = vgui.Create("DPanel", self.vMenu)
    vContent:Dock(FILL)
    vContent:DockMargin(RX(10), RY(75), RX(10), RY(10))
    vContent.Paint = nil

    local vSlidersContainer = vgui.Create("DPanel", vContent)
    vSlidersContainer:Dock(FILL)
    vSlidersContainer:DockMargin(0, 0, 0, RY(10))
    function vSlidersContainer:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(40, 40, 40, 120))

        draw.RoundedBox(8, 2, 2, w - 4, h - 4, Color(50, 50, 50, 60))
    end

    local vSlidersPanel = vgui.Create("DPanel", vSlidersContainer)
    vSlidersPanel:Dock(FILL)
    vSlidersPanel:DockMargin(RX(10), RY(10), RX(10), RY(10))
    vSlidersPanel.Paint = nil

    local tAxisSliders = {}

    for i, tSlide in ipairs(ArkAccessories.Config["tEditConfig"]) do

        if tSlide.sAxis == "scale" and pLocal._ArkKatanaModel == sModel then
            continue
        end

        local iAxisValue
        if tSlide.sAxis == "scale" then
            iAxisValue = ArkAccessoryEditing.fOffsetScale or tSlide.iDefault
        else
            iAxisValue = ArkAccessoryEditing.iOffsetPos[tSlide.sAxis] or tSlide.iDefault
        end

        local vSliderContainer = vgui.Create("DPanel", vSlidersPanel)
        vSliderContainer:Dock(TOP)
        vSliderContainer:SetTall(RY(90))
        vSliderContainer:DockMargin(0, 0, 0, RY(8))
        function vSliderContainer:Paint(w, h)
            draw.RoundedBox(6, 0, 0, w, h, Color(45, 45, 45, 180))

            draw.RoundedBox(6, 1, 1, w - 2, h - 2, Color(55, 55, 55, 80))
        end

        local vLabel = vgui.Create("DLabel", vSliderContainer)
        vLabel:SetPos(RX(15), RY(10))
        vLabel:SetFont(ArkAccessories.AbsFont(24, 3))
        vLabel:SetText(tSlide.sName)
        vLabel:SetTextColor(color_white)
        vLabel:SizeToContents()

        local vSlider = vgui.Create("DNumSlider", vSliderContainer)
        vSlider:SetPos(RX(15), RY(35))
        vSlider:SetSize(RX(390), RY(50))
        vSlider:SetText("")
        vSlider:SetMin(tSlide.iMin)
        vSlider:SetMax(tSlide.iMax)
        vSlider:SetValue(iAxisValue)
        vSlider:SetDecimals(3)

        local vTextEntry = vgui.Create("DTextEntry", vSliderContainer)
        vTextEntry:SetSize(RX(60), RY(18))
        vTextEntry:SetPos(RX(330), RY(35) + RY(50)/2 - RY(30))
        vTextEntry:SetFont(ArkAccessories.AbsFont(18, 2))
        vTextEntry:SetTextColor(color_white)
        vTextEntry:SetCursorColor(color_white)
        vTextEntry:SetContentAlignment(6)
        vTextEntry:SetValue(string.format("%.1f", iAxisValue))

        function vTextEntry:Paint(w, h)
            self:DrawTextEntryText(self:GetTextColor(), self:GetHighlightColor(), self:GetCursorColor())
        end

        function vTextEntry:OnEnter()
            local fValue = tonumber(self:GetValue())
            if fValue and fValue >= tSlide.iMin and fValue <= tSlide.iMax then
                vSlider:SetValue(fValue)
            else
                self:SetValue(string.format("%.1f", vSlider:GetValue()))
            end
        end

        function vSliderContainer:PerformLayout()
            vSlider:SetSize(self:GetWide() - RX(30), RY(50))
            vTextEntry:SetPos(RX(330), RY(35) + RY(50)/2 - RY(30))
        end

        function vSlider:PerformLayout()
            if self.Label then
                self.Label:SetVisible(false)
            end
            if self.TextArea then
                self.TextArea:SetVisible(false)
            end
            if self.Slider then
                self.Slider:SetSize(self:GetWide(), self:GetTall())
                self.Slider:SetPos(0, 0)

                 function self.Slider:Paint(w, h)
                     draw.RoundedBox(6, 0, h / 2 - RY(6), w, RY(12), Color(30, 30, 30))

                     local fProgress = (vSlider:GetValue() - vSlider:GetMin()) / (vSlider:GetMax() - vSlider:GetMin())

                     local iKnobSize = RY(16)
                     local iProgressWidth = (w - iKnobSize) * fProgress + iKnobSize/2

                     draw.RoundedBox(6, 0, h / 2 - RY(6), iProgressWidth, RY(12), Color(120, 120, 120))
                 end

                 if self.Slider.Knob then
                     function self.Slider.Knob:Paint(w, h)
                         local bHovered = self:IsHovered()
                         local handleSize = bHovered and RY(18) or RY(16)
                         local handleColor = bHovered and Color(180, 180, 180) or Color(140, 140, 140)

                         local iCenterX = w / 2
                         local iCenterY = h / 2

                         draw.RoundedBox(8, iCenterX - handleSize/2, iCenterY - handleSize/2, handleSize, handleSize, handleColor)

                         draw.RoundedBox(8, iCenterX - handleSize/2 + 1, iCenterY - handleSize/2 + 1, handleSize - 2, handleSize - 2, Color(255, 255, 255, 40))
                     end

                    self.Slider.Knob:SetSize(RY(24), RY(24))
                end
            end
        end

        function vSlider:Paint(w, h)
            return true
        end

        function vSlider.OnValueChanged(_, iVal)
            vTextEntry:SetValue(string.format("%.1f", iVal))
            if not ArkAccessoryEditing.sModelSelected then return end
            if isfunction(tSlide.fnExec) then
                tSlide.fnExec(ArkAccessoryEditing, iVal)
            end
        end

        function vSlider:OnCursorEntered()
            self:SetCursor("hand")
        end

        function vSlider:OnCursorExited()
            self:SetCursor("arrow")
        end

        local sSliderKey = nil
        if tSlide.sAxis == "scale" then
            sSliderKey = "scale"
        elseif string.find(tSlide.sName, "Position", 1, true) then
            sSliderKey = "pos_" .. tSlide.sAxis
        elseif string.find(tSlide.sName, "Angle", 1, true) then
            sSliderKey = "ang_" .. tSlide.sAxis
        end
        if sSliderKey then
            tAxisSliders[sSliderKey] = vSlider
        end
    end

    local sSelectedPreset = nil
    local vPresets = vgui.Create("DPanel", vContent)
    vPresets:Dock(BOTTOM)
    vPresets:SetTall(iPresetsHeight)
    vPresets:DockMargin(0, 0, 0, RY(10))
    function vPresets:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(40, 40, 40, 120))
        draw.RoundedBox(8, 2, 2, w - 4, h - 4, Color(50, 50, 50, 60))
    end

    local vPresetCombo = vgui.Create("DComboBox", vPresets)
    vPresetCombo:SetFont(ArkAccessories.AbsFont(24, 3))
    vPresetCombo:SetText("Preset")

    local vApplyPreset = vgui.Create("DButton", vPresets)
    vApplyPreset:SetText("")
    function vApplyPreset:Paint(w, h)
        FondBouton(self, w, h)
        local textCol = self:IsHovered() and color_white or Color(200, 200, 200)
        draw.SimpleText("APPLIQUER", ArkAccessories.AbsFont(24, 3), w / 2, h / 2, textCol, 1, 1)
    end

    local vDeletePreset = vgui.Create("DButton", vPresets)
    vDeletePreset:SetText("")
    function vDeletePreset:Paint(w, h)
        FondBouton(self, w, h)
        local textCol = self:IsHovered() and color_white or Color(200, 200, 200)
        draw.SimpleText("SUPPRIMER", ArkAccessories.AbsFont(24, 3), w / 2, h / 2, textCol, 1, 1)
    end

    local vPresetName = vgui.Create("DTextEntry", vPresets)
    vPresetName:SetFont(ArkAccessories.AbsFont(24, 3))
    vPresetName:SetTextColor(ArkConstants["colors"]["FFFFFF"])
    vPresetName:SetCursorColor(ArkConstants["colors"]["FFFFFF"])
    vPresetName:SetValue("")
    vPresetName:SetPlaceholderText("Nom du preset")
    vPresetName:SetDrawLanguageID(false)
    vPresetName:SetTextInset(RX(6), 0)
    function vPresetName:Paint(w, h)
        draw.RoundedBox(6, 0, 0, w, h, ArkConstants["colors"]["161B20"])
        surface.SetDrawColor(ArkConstants["colors"]["14181C"])
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        if self:GetText() == "" then
            draw.SimpleText("Nom du preset", ArkAccessories.AbsFont(24, 3), RX(6), h / 2, Color(255, 255, 255, 170), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        self:DrawTextEntryText(
            ArkConstants["colors"]["FFFFFF"],
            ArkConstants["colors"]["2B323E"],
            ArkConstants["colors"]["FFFFFF"]
        )
    end

    local vSavePreset = vgui.Create("DButton", vPresets)
    vSavePreset:SetText("")
    function vSavePreset:Paint(w, h)
        FondBouton(self, w, h)
        local textCol = self:IsHovered() and color_white or Color(200, 200, 200)
        draw.SimpleText("SAUVEGARDER", ArkAccessories.AbsFont(22, 3), w / 2, h / 2, textCol, 1, 1)
    end

    local function RefreshPresetList()
        vPresetCombo.tValues = {}
        local tPresets = ArkAccessoryEditing:GetPresetBucket(sSteamId, sModel)
        for sName in SortedPairs(tPresets) do
            vPresetCombo:AddValue(sName, sName)
        end
        if sSelectedPreset and tPresets[sSelectedPreset] then
            vPresetCombo:SetValue(sSelectedPreset)
        else
            vPresetCombo:SetText("Preset")
        end
    end

    local function ApplyPresetByName(sPreset)
        local tPreset = ArkAccessoryEditing:GetPresetData(sSteamId, sModel, sPreset)
        if not tPreset then return end

        local tPos = tPreset.pos or {}
        local tAng = tPreset.ang or {}
        local vecPos = Vector(tonumber(tPos.x) or 0, tonumber(tPos.y) or 0, tonumber(tPos.z) or 0)
        local ang = Angle(tonumber(tAng.p) or 0, tonumber(tAng.y) or 0, tonumber(tAng.r) or 0)
        local fScale = tonumber(tPreset.scale) or 1

        ArkAccessoryEditing.iOffsetPos = vecPos
        ArkAccessoryEditing.iOffsetAngle = ang
        if tAxisSliders["scale"] then
            ArkAccessoryEditing.fOffsetScale = fScale
        else
            ArkAccessoryEditing.fOffsetScale = 1
        end

        if tAxisSliders["pos_x"] then tAxisSliders["pos_x"]:SetValue(vecPos.x) end
        if tAxisSliders["pos_y"] then tAxisSliders["pos_y"]:SetValue(vecPos.y) end
        if tAxisSliders["pos_z"] then tAxisSliders["pos_z"]:SetValue(vecPos.z) end
        if tAxisSliders["ang_x"] then tAxisSliders["ang_x"]:SetValue(ang.p) end
        if tAxisSliders["ang_y"] then tAxisSliders["ang_y"]:SetValue(ang.y) end
        if tAxisSliders["ang_z"] then tAxisSliders["ang_z"]:SetValue(ang.r) end
        if tAxisSliders["scale"] then tAxisSliders["scale"]:SetValue(fScale) end
    end

    vPresetCombo.OnSelect = function(_, tValue)
        if not tValue or not tValue.xData then return end
        sSelectedPreset = tValue.xData
        ApplyPresetByName(sSelectedPreset)
    end

    vApplyPreset.DoClick = function()
        local sPreset = ArkAccessoryEditing:NormalizePresetName(sSelectedPreset or vPresetCombo:GetDataValue())
        if not sPreset then return end
        ApplyPresetByName(sPreset)
    end

    vDeletePreset.DoClick = function()
        local sPreset = ArkAccessoryEditing:NormalizePresetName(sSelectedPreset or vPresetCombo:GetDataValue())
        if not sPreset then return end
        if ArkAccessoryEditing:DeletePreset(sSteamId, sModel, sPreset) then
            if sSelectedPreset == sPreset then
                sSelectedPreset = nil
                vPresetCombo:SetText("Preset")
            end
            RefreshPresetList()
        end
    end

    vSavePreset.DoClick = function()
        local sPreset = ArkAccessoryEditing:NormalizePresetName(vPresetName:GetValue())
        if not sPreset then return end

        ArkAccessoryEditing.iOffsetPos = ArkAccessoryEditing.iOffsetPos or Vector()
        ArkAccessoryEditing.iOffsetAngle = ArkAccessoryEditing.iOffsetAngle or Angle()

        local sSaved = ArkAccessoryEditing:SavePreset(
            sSteamId,
            sModel,
            sPreset,
            ArkAccessoryEditing.iOffsetPos,
            ArkAccessoryEditing.iOffsetAngle,
            ArkAccessoryEditing.fOffsetScale or 1
        )

        if sSaved then
            sSelectedPreset = sSaved
            RefreshPresetList()
            vPresetCombo:SetValue(sSaved)
        end
    end

    function vPresets:PerformLayout()
        local w = self:GetWide()
        local iRowHeight = RY(32)
        local iPadX = RX(10)
        local iPadY = RY(8)
        local iGap = RX(8)

        local iButtonWidth = RX(100)
        local iComboWidth = w - iPadX * 2 - iButtonWidth * 2 - iGap * 2
        local iInputHeight = iRowHeight
        local iInputY = iPadY + iRowHeight + RY(8)

        vPresetCombo:SetSize(iComboWidth, iRowHeight)
        vPresetCombo:SetPos(iPadX, iPadY)

        vApplyPreset:SetSize(iButtonWidth, iRowHeight)
        vApplyPreset:SetPos(iPadX + iComboWidth + iGap, iPadY)

        vDeletePreset:SetSize(iButtonWidth, iRowHeight)
        vDeletePreset:SetPos(iPadX + iComboWidth + iGap + iButtonWidth + iGap, iPadY)

        vPresetName:SetSize(w - iPadX * 2 - iButtonWidth - iGap, iInputHeight)
        vPresetName:SetPos(iPadX, iInputY)

        vSavePreset:SetSize(iButtonWidth, iRowHeight)
        vSavePreset:SetPos(iPadX + (w - iPadX * 2 - iButtonWidth - iGap) + iGap, iInputY)
    end

    RefreshPresetList()

    local vActions = vgui.Create("DPanel", vContent)
    vActions:Dock(BOTTOM)
    vActions:SetTall(RY(60))
    vActions:DockMargin(0, 0, 0, RY(10))
    function vActions:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(40, 40, 40, 120))
        draw.RoundedBox(8, 2, 2, w - 4, h - 4, Color(50, 50, 50, 60))
    end

    local vReset = vgui.Create("DButton", vActions)
    vReset:Dock(LEFT)
    vReset:SetWide(RX(150))

    vReset:DockMargin(0, 0, RX(10), 0)
    vReset:SetText("")
    function vReset:Paint(w, h)

        FondBouton(self, w, h)

        local textCol = self:IsHovered() and color_white or Color(200, 200, 200)
        draw.SimpleText("RESET", ArkAccessories.AbsFont(24, 3), w / 2, h / 2, textCol, 1, 1)
    end
    function vReset:DoClick()
        ArkAccessoryEditing.iOffsetPos = Vector()
        ArkAccessoryEditing.iOffsetAngle = Angle()
        ArkAccessoryEditing.fOffsetScale = 1

        for _, vChild in ipairs(vSlidersPanel:GetChildren()) do
            if vChild.GetChildren then
                for _, vSubChild in ipairs(vChild:GetChildren()) do
                    if vSubChild.SetValue then
                        local bIsScale = false
            local sLabel = vSubChild.GetText and vSubChild:GetText() or ""
            local bIsScaleSlider = sLabel == "Scale" or (vSubChild.GetMin and vSubChild:GetMin() == 0.8 and vSubChild.GetMax and vSubChild:GetMax() == 1.2)

            if bIsScaleSlider then
                vSubChild:SetVisible(ArkAccessoryEditing.bAllowScale ~= false)
                vSubChild:SetValue(1)
                bIsScale = true
            end
                        if not bIsScale then
                            vSubChild:SetValue(0)
                        end
                    end
                end
            end
        end
    end

    local vValidate = vgui.Create("DButton", vActions)
    vValidate:Dock(FILL)
    vValidate:SetText("")
    function vValidate:Paint(w, h)

        FondBouton(self, w, h)

        local textCol = self:IsHovered() and color_white or Color(200, 200, 200)
        draw.SimpleText("VALIDER LE POSING", ArkAccessories.AbsFont(26, 3), w / 2, h / 2, textCol, 1, 1)
    end
    function vValidate:DoClick()
        ArkAccessoryEditing.iOffsetPos = ArkAccessoryEditing.iOffsetPos or Vector()
        ArkAccessoryEditing.iOffsetAngle = ArkAccessoryEditing.iOffsetAngle or Angle()

        local sModel = ArkAccessoryEditing.sModelSelected
        net.Start("ArkAccessories_EditAccessory")
            net.WriteString(sModel)
            net.WriteVector(ArkAccessoryEditing.iOffsetPos)
            net.WriteAngle(ArkAccessoryEditing.iOffsetAngle)
            net.WriteFloat(ArkAccessoryEditing.fOffsetScale)
        net.SendToServer()

        ArkAccessoryEditing.iOffsetPos = nil
        ArkAccessoryEditing.iOffsetAngle = nil
        ArkAccessoryEditing.sModelSelected = nil

        ArkAccessoryEditing.vMenu:AlphaTo(0, 0.3, 0, function()
            if IsValid(ArkAccessoryEditing.vMenu) then ArkAccessoryEditing.vMenu:Remove() end
        end)
    end

end

hook.Add("CalcView", "ArkEditAccessories:CalcView", function(_, vec, ang, fov)

    if not IsValid(ArkAccessoryEditing.vMenu) then return end

    local angRotation = ArkAccessoryEditing.angRotation
    if not angRotation then return end

    local iZoom = ArkAccessoryEditing.iZoom
    if not iZoom then return end

    return {
        origin = vec + angRotation:Forward()*-iZoom - Vector(0, 0, 10),
        angles = angRotation,
        fov = fov,
        drawviewer = true
    }

end)

ArkAccessoryEditing.Players = ArkAccessoryEditing.Players or {}

net.Receive("ArkAccessories_EditAccessory", function(_, pPlayer)

    local iNetId = net.ReadUInt(3)

    if iNetId == 1 then

        local pTarget = net.ReadEntity()
        local iCount = net.ReadUInt(16)

        ArkAccessoryEditing.Players[pTarget] = ArkAccessoryEditing.Players[pTarget] or {}

        for i = 1, iCount do

            local sModel = net.ReadString()
            local vec = net.ReadVector()
            local ang = net.ReadAngle()
            local scale = net.ReadFloat()

            ArkAccessoryEditing.Players[pTarget][sModel] = {vec = vec, ang = ang, scale = scale}

        end

    end

end)

local _nextCapeAutoSend = 0

hook.Add("NRP_Vars::SetNetworkVar::bPVPMode", "ArkAccessories_CapeAutoRemove", function(ent, bPvp)
    if ent ~= LocalPlayer() or not bPvp then return end

    local now = CurTime()
    if now < _nextCapeAutoSend then return end
    _nextCapeAutoSend = now + 0.25

    local lp = LocalPlayer()
    if not lp or not lp:IsPlayer() then return end
    local cfg = ArkAccessories.CapeConfig and ArkAccessories.CapeConfig["tCapeSystem"]
    local hasCape = false
    if cfg and ArkAccessories and ArkAccessories.tModels then
        -- 19/12/2026 : ArkAccessories.GetMapVillage n'existe pas ; sans village, la cape par defaut
        local village = (lp.GetNetworkVar and lp:GetNetworkVar("sVillage"))
            or (isfunction(ArkAccessories.GetMapVillage) and ArkAccessories.GetMapVillage()) or "default"
        local tVM = cfg.tVillageModels or {}
        local mdl = tVM[village] or tVM["default"]
        local s64 = lp:SteamID64()
        local t = ArkAccessories.tModels[s64]
        hasCape = t and mdl and t[mdl] ~= nil
    end
    if not hasCape then return end

    net.Start("ArkAccessories_CapeAutoRemove")
    net.SendToServer()
end)

net.Receive("ArkAccessories_SwimwearToggle", function()
    local bActive = net.ReadBool()
    local pLocal = LocalPlayer()
    if IsValid(pLocal) then
        pLocal.Ark_HasSwimwear = bActive
    end
end)

