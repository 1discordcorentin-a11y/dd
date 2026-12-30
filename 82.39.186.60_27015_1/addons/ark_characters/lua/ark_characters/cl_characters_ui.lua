-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/cl_characters_ui.lua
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

if not CLIENT then return end

local ARK_OcularOverrides = {
    -- Œil crevé (système hospitalier ark_medical) : UN SEUL œil prend la
    -- texture morte, l'autre garde l'œil de la fiche (retour en table =
    -- application par slot). En tête de liste : la mutilation prime sur les
    -- dojutsu. Résiste aux resyncs : ré-appliqué à chaque ARK_ApplyVisuals.
    { flag = "ArkMed_BlindEye", texture = function(ply)
        local MORT = "models/ark_characters/ark_eyecolor/ark_autre/ark_oeil_creve"
        local cache = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]
        local base = cache and cache.subMats and cache.subMats.eyes
            or "models/ark_characters/ark_eyecolor/ark_marron1"

        -- LES DEUX YEUX DE LA FICHE, chacun de son côté. Avant, on ne gardait
        -- que le gauche et on le recopiait : une pupille greffée à droite
        -- disparaissait dès que le porteur perdait l'œil gauche.
        local gauche, droit = base, base
        if istable(base) then gauche, droit = base[1], base[2] or base[1] end

        -- QUELLE ORBITE EST MORTE. L'entier vient du système hospitalier :
        -- 1 gauche, 2 droit, 3 les deux. Zéro ou absent = les deux, ce que
        -- faisait cette fonction avant qu'on sache distinguer les côtés — les
        -- œils crevés posés avant cette version n'ont pas de côté en base.
        local cote = ply:GetNWInt("ArkMed_BlindEyeSide", 0)
        if cote == 1 then      return { MORT, droit }
        elseif cote == 2 then  return { gauche, MORT }
        end
        return { MORT, MORT }
    end },
    { flag = "SharinganActive",     texture = function(ply)
        local lvl = ply:GetNWInt("SharinganActiveLevel", 1)
        return "models/ark_characters/ark_uchiha/ark_sharingan_" .. math.Clamp(lvl, 1, 3)
    end },
    -- Le Tenseigan reste AVANT le Byakugan, par prudence.
    --
    -- Les deux ne peuvent plus être ouverts en même temps (chaque pupille refuse
    -- de s'éveiller sur l'autre), donc l'ordre ne devrait plus rien décider. Il
    -- a compté : le Tenseigan levait alors le drapeau du Byakugan et, placé
    -- après, son entrée n'était jamais atteinte — son porteur affichait des yeux
    -- de Byakugan. L'exclusion rend ça impossible ; garder l'ordre coûte zéro et
    -- protège d'un futur oubli.
    { flag = "Ark_TenseiganActive",  texture = "models/ark_characters/ark_tenseigan/ark_tenseigan" },
    { flag = "Hyuga_ByakuganActive", texture = "models/ark_characters/ark_hyuga/ark_hyuga" },
    { flag = "KetsuryuganActive",    texture = "models/ark_characters/ark_chinoike/ark_chinoike" },
    { flag = "SenjuErmiteActive",    texture = "models/ark_characters/ark_senju/ark_senju" },
    { flag = "MugenPupilsActive",    texture = "models/ark_characters/ark_mugen/ark_mugen" },
    { flag = "KibutsujiPupilleActive", texture = "ark_tomoe/ark_tomoe" },
    -- Taiyogan : l'iris de son etape (1 eveil .. 4 soleil eternel)
    { flag = "Ark_TaiyoganActive", texture = function(ply)
        return "models/ark_characters/ark_soleil/ark_soleil_" .. math.Clamp(ply:GetNWInt("Ark_TaiyoganNiveau", 1), 1, 4)
    end },
    -- Yeux du Renouveau (clan Suiko) : l'iris en fleur de glycine. `voir` : en mode dev du clan, seul un client qui a
    -- le droit de le voir (staff, perso d'equilibrage) pose l'iris ; les autres n'ont pas encore sa texture.
    { flag = "Ark_SuikoYeuxActive", texture = "models/ark_characters/ark_suiko/ark_suiko_1", voir = function()
        local fx = ARK_SUIKO and ARK_SUIKO.FX
        return fx ~= nil and fx.VoitClan ~= nil and fx.VoitClan() == true
    end },
}

-- UNE PUPILLE NE S'ALLUME QUE DANS L'OEIL QUI LA PORTE.
--
-- L'hopital retire et greffe les yeux un par un : un borgne a qui il reste son
-- Sharingan, un greffe qui n'a la pupille que d'un cote. Le serveur dit quel
-- oeil porte une pupille (ArkMed_Orbites : 1 le gauche, 2 le droit, 4
-- « l'hopital sait ») ; a 0, personne n'a jamais ete opere et les deux yeux
-- s'allument comme toujours. Une orbite videe garde l'oeil mort dans tous les
-- cas, y compris celles videes avant que le serveur sache les compter.
--
-- La table rendue est GARDEE sur le joueur : on la remplit, on ne la recree
-- pas a chaque application.
local OEIL_VIDE = "models/ark_characters/ark_eyecolor/ark_autre/ark_oeil_creve"
local function MasquerPupille(ply, fiche, tex)
    local g0, d0 = fiche, fiche
    if istable(fiche) then g0, d0 = fiche[1], fiche[2] or fiche[1] end
    local tg, td = tex, tex
    if istable(tex) then tg, td = tex[1], tex[2] or tex[1] end

    local m = ply:GetNWInt("ArkMed_Orbites", 0)
    local connu = m >= 4
    local porteG = g0 ~= OEIL_VIDE and (not connu or bit.band(m, 1) ~= 0)
    local porteD = d0 ~= OEIL_VIDE and (not connu or bit.band(m, 2) ~= 0)
    if porteG and porteD then return tex end

    local t = ply._ArkOeilMasque or {}
    ply._ArkOeilMasque = t
    t[1] = porteG and tg or g0
    t[2] = porteD and td or d0
    return t
end

-- Flex ANIMÉS par le client (clignement, bouche sur la voix), par opposition aux morphs
-- statiques du personnage. Déclarés ici car les boucles qui appliquent ARK_Flexes doivent
-- les ignorer : sinon un personnage dont la fiche contient ces noms (à 0) écraserait
-- l'animation en cours 4 fois par seconde. La logique d'animation est plus bas.
local ARK_FLEX_BLINK = "basic_blink"
local ARK_FLEX_JAW   = "jaw_drop"

-- Échelle des flex de toutes les têtes de perso (monde et aperçus), posée à leur création.
-- À 1, le trait supérieur, les cils et le coin relevé de l'œil restent dans la peau : l'œil paraît
-- petit et sans contour. À 1.08 ils sortent (banc rendu visuel 21/12/2026, photos
-- Rendu_Visuel/mesures/20261221_portrait/kairen_flexscale_contour.jpg).
ARK_TETE_ECHELLE_FLEX = 1.08

local function ARK_IsAnimatedFlex(name)
    return name == ARK_FLEX_BLINK or name == ARK_FLEX_JAW
end

-- Cache flexName -> flexID par tête (par modèle) : évite GetFlexIDByName(string)
-- (hash lookup) à chaque draw/apply pour chaque flex pour chaque joueur rendu.
-- Invalidé au changement de modèle. Retourne -1 tant que le flex n'est pas résolu.
function ARK_GetHeadFlexID(head, name, knownModel)
    local model = knownModel or head:GetModel()
    local cache = head._ArkFlexIDCache
    if not cache or head._ArkFlexIDModel ~= model then
        cache = {}
        head._ArkFlexIDCache = cache
        head._ArkFlexIDModel = model
    end
    local id = cache[name]
    if id == nil then
        -- On ne met en cache QUE si le flex est réellement trouvé. Sur une tête
        -- fraîchement créée les contrôleurs de flex ne sont pas dispo immédiatement :
        -- cacher -1 figerait l'expression du visage (visage neutre). On re-tente donc
        -- tant que GetFlexIDByName renvoie nil. (0 est un index valide et truthy.)
        id = head:GetFlexIDByName(name)
        if id then
            cache[name] = id
        else
            return -1
        end
    end
    return id
end

-- Maintenir les morphs avant CHAQUE rendu : le moteur peut relacher les flex
-- entre deux images. Une verification a 4 Hz rend leur reapparition visible.
-- Seule la preparation nom -> index/poids est espacee. La liste numerique
-- est appliquee a CHAQUE rendu, meme si le moteur vient de remettre les poids
-- a zero. Une nouvelle fiche, un modele neuf ou un dirty-flag la rebâtit
-- immediatement ; le controle periodique couvre les editions en place.
local ARK_EMPTY_FLEXES = {}
function ARK_ApplyStaticHeadFlexes(head, now)
    local model = head:GetModel()
    local flexes = head.ARK_Flexes or ARK_EMPTY_FLEXES
    if ARK_FACE then ARK_FACE.Apply(head, flexes) end
    local changed = head._ArkStaticFlexModel ~= model
    local list = head._ArkStaticFlexList
    if changed or not list or head.ARK_FlexesDirty
        or head._ArkStaticFlexSource ~= flexes or head._ArkStaticFlexPending
        or now >= (head._ArkStaticFlexCheck or 0) then
        head._ArkStaticFlexModel = model
        head._ArkStaticFlexSource = flexes
        head._ArkStaticFlexCheck = now + 0.25
        local pending = false
        local applied = head._ArkStaticFlexValues
        if changed or not applied then applied = {}; head._ArkStaticFlexValues = applied end
        for name in pairs(applied) do
            if flexes[name] == nil then
                local id = ARK_GetHeadFlexID(head, name, model)
                if id >= 0 then
                    head:SetFlexWeight(id, 0)
                    applied[name] = nil
                else
                    pending = true
                end
            end
        end
        list = list or {}
        local count = 0
        for name, weight in pairs(flexes) do
            if not ARK_IsAnimatedFlex(name) and not (ARK_FACE and ARK_FACE.IsMetadata(name))
                and not (ARK_PILOSITE and ARK_PILOSITE.EstCle(name)) then
                local id = ARK_GetHeadFlexID(head, name, model)
                if id >= 0 then
                    weight = weight or 0
                    list[count + 1], list[count + 2] = id, weight
                    count = count + 2
                    applied[name] = weight
                else
                    pending = true
                end
            end
        end
        for i = count + 1, #list do list[i] = nil end
        head._ArkStaticFlexList = list
        head._ArkStaticFlexPending = pending
        head.ARK_FlexesDirty = false
    end
    local setWeight = head.SetFlexWeight
    for i = 1, #list, 2 do
        setWeight(head, list[i], list[i + 1])
    end
end

-- TÊTE LÉGÈRE (09/12/2026, FPS de l'apparence). ARK_DrawCharacterHead tourne à CHAQUE dessin de la tête (vue, reflet,
-- ombre...). Ses ~9 lectures `head.X` passaient chacune par le __index Lua d'entity.lua (meta, puis GetTable) : ici, une
-- GetTable par dessin et les champs lus dans la table (la même table vivante, les écritures `head.X = v` y arrivent).
-- Mêmes appels moteur dans le même ordre, même reconstruction de la liste (4 Hz, fiche ou modèle changés, flex en
-- attente). Preuve hors jeu : test_tete_legere.py. Coupe-circuit : ark_apparence_legere 0 (ancien chemin, intact).
local cvTeteLegere
local GetTableTete = FindMetaTable("Entity").GetTable
local function teteLegere()
    if not cvTeteLegere then cvTeteLegere = GetConVar("ark_apparence_legere") end
    return not cvTeteLegere or cvTeteLegere:GetBool()
end

-- Même cache nom -> index que ARK_GetHeadFlexID (mêmes champs, même règle : un raté n'est jamais retenu), lu dans ht.
local function flexIDT(head, ht, name, knownModel)
    local model = knownModel or head:GetModel()
    local cache = ht._ArkFlexIDCache
    if not cache or ht._ArkFlexIDModel ~= model then
        cache = {}
        ht._ArkFlexIDCache = cache
        ht._ArkFlexIDModel = model
    end
    local id = cache[name]
    if id == nil then
        id = head:GetFlexIDByName(name)
        if id then
            cache[name] = id
        else
            return -1
        end
    end
    return id
end

-- ARK_ApplyStaticHeadFlexes, champs lus et écrits dans ht ; seuls les réglages non nuls sont reposés à chaque dessin.
local function ARK_ApplyStaticHeadFlexesT(head, now, ht)
    local model = head:GetModel()
    local flexes = ht.ARK_Flexes or ARK_EMPTY_FLEXES
    if ARK_FACE then ARK_FACE.Apply(head, flexes, ht) end
    local changed = ht._ArkStaticFlexModel ~= model
    local list = ht._ArkStaticFlexList
    if changed or not list or ht.ARK_FlexesDirty
        or ht._ArkStaticFlexSource ~= flexes or ht._ArkStaticFlexPending
        or now >= (ht._ArkStaticFlexCheck or 0) then
        ht._ArkStaticFlexModel = model
        ht._ArkStaticFlexSource = flexes
        ht._ArkStaticFlexCheck = now + 0.25
        local pending = false
        local applied = ht._ArkStaticFlexValues
        if changed or not applied then applied = {}; ht._ArkStaticFlexValues = applied end
        for name in pairs(applied) do
            if flexes[name] == nil then
                local id = flexIDT(head, ht, name, model)
                if id >= 0 then
                    head:SetFlexWeight(id, 0)
                    applied[name] = nil
                else
                    pending = true
                end
            end
        end
        list = list or {}
        local count = 0
        for name, weight in pairs(flexes) do
            if not ARK_IsAnimatedFlex(name) and not (ARK_FACE and ARK_FACE.IsMetadata(name))
                and not (ARK_PILOSITE and ARK_PILOSITE.EstCle(name)) then
                local id = flexIDT(head, ht, name, model)
                if id >= 0 then
                    weight = weight or 0
                    -- 16/12/2026 : un visage porte ~97 réglages dont 4 non nuls. Zéro est la valeur de repos des têtes, celle que
                    -- le moteur remet de lui-même : les nuls sont posés ici (4 Hz), plus à chaque dessin de chaque tête.
                    if weight == 0 then
                        head:SetFlexWeight(id, 0)
                    else
                        list[count + 1], list[count + 2] = id, weight
                        count = count + 2
                    end
                    applied[name] = weight
                else
                    pending = true
                end
            end
        end
        for i = count + 1, #list do list[i] = nil end
        ht._ArkStaticFlexList = list
        ht._ArkStaticFlexPending = pending
        ht.ARK_FlexesDirty = false
    end
    local setWeight = head.SetFlexWeight
    for i = 1, #list, 2 do
        setWeight(head, list[i], list[i + 1])
    end
end

local function ARK_DrawCharacterHead(self)
    -- Reflet de l'eau : la tete est au-dessus de la surface tant que le joueur
    -- n'a pas la tete sous l'eau, cette vue la couperait (et ses expressions,
    -- calculees sur le processeur a chaque dessin, coutaient pour rien).
    if ARK_HorsRefraction and ARK_HorsRefraction(self:GetParent()) then return end
    if ARK_MasquerCheveuxIntegres then ARK_MasquerCheveuxIntegres(self) end
    if not ARK_OutlinePass then
        local ht = teteLegere() and GetTableTete(self)
        if ht then ARK_ApplyStaticHeadFlexesT(self, RealTime(), ht)
        else ARK_ApplyStaticHeadFlexes(self, RealTime()) end
    end
    -- Visage déjà fait à la place du visage calculé (sh_visages_graves.lua, éteint par défaut).
    if ARK_GRAVE then ARK_GRAVE.Dessiner(self, GetTableTete(self)) else self:DrawModel() end
    if ARK_PILOSITE and ARK_PILOSITE.Dessiner then ARK_PILOSITE.Dessiner(self) end
end

-- Les entites deja presentes gardent sinon leur ancienne closure apres reload.
for _, ply in ipairs(player.GetAll()) do
    if IsValid(ply.ARKHead) then
        ply.ARKHead.RenderOverride = ARK_DrawCharacterHead
        ply.ARKHead.ArkPilositeSeule = true
        ply.ARKHead.ARK_FlexesDirty = true
    end
end

-- La coiffure integree a la tete. Au-dela de la 184e, la valeur stockee est un index global et non un bodygroup : le
-- crane reste nu, une entite de cheveux fait le reste (ARK_PoserCheveuxEntite).
local function PoserCoiffureIntegree(ply, head, hairBG)
    local bgTete = ARK_BodygroupCraneNu(hairBG)
    for _, target in ipairs({ ply, head }) do
        for i = 0, target:GetNumBodyGroups() - 1 do
            local bgName = target:GetBodygroupName(i)
            if bgName and bgName:lower():find("headgear") then
                target:SetBodygroup(i, bgTete)
                break
            end
        end
    end
end

-- La couleur des cheveux et des sourcils. ARK_PoserPilosite et pas SetSubMaterial : la valeur peut etre une COULEUR libre
-- plutot qu'un chemin de materiau, et il faut alors fabriquer la teinte. Les sourcils ont leur propre couleur ; vide, ils
-- suivent les cheveux (voir ARK_HabillerTete).
local function PoserCouleurCheveux(head, subMats)
    if not subMats.hair or subMats.hair == "" then return end
    ARK_PoserPilosite(head, 5, subMats.hair)
    ARK_PoserPilosite(head, 3, (subMats.brow and subMats.brow ~= "") and subMats.brow or subMats.hair)
end

local function ARK_ApplyVisuals(ply, bodyModel, headModel, hairBG, flexes, subMats, skin, scale)
    if not IsValid(ply) then return end

    if ply:GetNWBool("ARK_InStaffMode", false) then return end

    -- Metamorphose Hoshigaki : ne RIEN appliquer sur le model (shark pur : pas de model
    -- humain, pas de skin, pas de tete/flex/submats). Tout est re-applique a la fin.
    if ply:GetNWBool("HoshigakiMeta_Active", false) then return end

    if bodyModel and bodyModel ~= "" and ply:GetModel() ~= bodyModel then
        ply:SetModel(bodyModel)
    end

    if scale then
        ply:SetModelScale(scale, 0)
    end

    if headModel and headModel ~= "" then
        if not IsValid(ply.ARKHead) then
            ply.ARKHead = ClientsideModel(headModel, RENDERGROUP_OPAQUE)
            if IsValid(ply.ARKHead) then ply.ARKHead:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
            ply.ARKHead:SetParent(ply)
            ply.ARKHead:AddEffects(EF_BONEMERGE)

            ply.ARKHead:AddEffects(EF_BONEMERGE_FASTCULL)
            ply.ARKHead:SetNoDraw(false)

            ply.ARKHead.RenderOverride = ARK_DrawCharacterHead
            ply.ARKHead.ArkPilositeSeule = true
        elseif ply.ARKHead:GetModel() ~= headModel then
            ply.ARKHead:SetModel(headModel)

            ply.ARKHead:AddEffects(EF_BONEMERGE)
            ply.ARKHead:AddEffects(EF_BONEMERGE_FASTCULL)
        end
    end

    local head = ply.ARKHead
    if not IsValid(head) then return end

    if hairBG then PoserCoiffureIntegree(ply, head, hairBG) end

    if subMats then

        local bandeauBase = subMats.bandeau_base or "models/ark_characters/ark_bandeau/ark_bandeau_1"
        ARK_PoserTeinte(head, 6, bandeauBase, true)

        if subMats.bandeau and subMats.bandeau ~= "" then head:SetSubMaterial(7, subMats.bandeau) end
        PoserCouleurCheveux(head, subMats)
        if subMats.eyes and subMats.eyes ~= "" then
            local eyeTex = subMats.eyes
            local special = false

            for _, override in ipairs(ARK_OcularOverrides) do
                if ply:GetNWBool(override.flag, false) and (override.voir == nil or override.voir()) then
                    if isfunction(override.texture) then
                        eyeTex = override.texture(ply)
                    else
                        eyeTex = override.texture
                    end
                    special = true
                    -- l'oeil creve est deja pose cote par cote ; une pupille
                    -- ne s'allume que la ou elle est
                    if override.flag ~= "ArkMed_BlindEye" then
                        eyeTex = MasquerPupille(ply, subMats.eyes, eyeTex)
                    end
                    break
                end
            end

            -- L'IRIS REGLE PAR LE JOUEUR passe APRES les pupilles speciales :
            -- un sharingan actif doit rester un sharingan.
            local pose = false
            if not special and ARK_YEUX and ARK_YEUX.Poser then
                pose = ARK_YEUX.Poser(head, ARK_YEUX.Decoder(subMats.yeux))
            end

            if not pose then
                if ARK_YEUX and ARK_YEUX.Retirer then ARK_YEUX.Retirer(head) end
                if istable(eyeTex) then
                    head:SetSubMaterial(0, eyeTex[1])
                    head:SetSubMaterial(1, eyeTex[2])
                else
                    head:SetSubMaterial(0, eyeTex)
                    head:SetSubMaterial(1, eyeTex)
                end
            end
        end
    end

    -- Override Hoshigaki via le helper partage (source unique, cf ARK_ResolveEffectiveSkin).
    local skinVec = ARK_ResolveEffectiveSkin(ply, ARK_ToVector(skin))

    ply:SetPlayerColor(skinVec)

    if ARK_SetOutfitBandeau then ARK_SetOutfitBandeau(ply, subMats and subMats.bandeau) end
    ARK_ApplyBodySkinColor(ply, skinVec)
    -- Les cicatrices AVANT la peau : ARK_ApplyHeadSkinColor met la cuisson en
    -- file, il faut que la liste soit deja posee quand il passe.
    if ARK_MARQUES and ARK_MARQUES.Poser then
        ARK_MARQUES.Poser(head, ARK_MARQUES.Decoder(subMats and subMats.marques))
    end
    if ARK_MARQUES_CORPS then ARK_MARQUES_CORPS.Poser(ply, subMats and subMats.marques_corps) end
    ARK_ApplyHeadSkinColor(head, skinVec)
    ply._ArkSkinR = nil  -- force un re-sync du dirty-guard ARK_ForceSkinColor sur la nouvelle tête/matériau

    -- Brassard d'équipe des tenues greffées.
    --
    -- SUR UN VRAI JOUEUR, ON NE TOUCHE À RIEN. Le serveur pose la couleur par
    -- `SetSubMaterial`, qui est networké : c'est lui qui fait foi, et cette
    -- fonction ne repose ni le modèle du corps ni ses sous-matériaux — elle ne
    -- travaille que sur la tête. La version précédente re-appliquait quand même
    -- la couleur depuis la NWInt `Ark_EquipeCouleur` : or cette NWInt arrive par
    -- un autre canal que la mise à jour de personnage qui déclenche cet appel.
    -- Quand elle arrivait APRÈS, on écrasait localement la bonne couleur (déjà
    -- reçue du serveur) par l'ancienne — et comme la valeur serveur n'avait plus
    -- à changer, elle ne revenait jamais. C'est le brassard qui « reprend son
    -- ancienne couleur trois secondes après », rarement, sur certains clients.
    --
    -- Les APERÇUS (ClientsideModel des menus), eux, n'ont rien de networké : on
    -- les teinte depuis la NWInt du joueur local, c'est le seul cas où elle sert.
    if ARK_BRASSARD and ARK_BRASSARD.AppliquerEntite and not ply:IsPlayer() then
        local lp = LocalPlayer()
        ARK_BRASSARD.AppliquerEntite(ply,
            IsValid(lp) and lp:GetNWInt("Ark_EquipeCouleur", 0) or 0)
    end

    -- LA COIFFURE, SOUS LA MEME GARDE QUE SON BODYGROUP.
    --
    -- Elle etait posee dans le bloc `if subMats then`, alors que le bodygroup du
    -- crane l'est dans `if hairBG then` : le jour ou un appelant passe subMats a
    -- nil, le crane part au bodygroup chauve et la chevelure n'est jamais creee.
    -- Chauve, sans erreur, sans rien a chercher.
    --
    -- Elle reste APRES la pilosite : celle-ci vient d'ecrire sur le materiau 5,
    -- et c'est le poseur de cheveux qui doit avoir le dernier mot pour l'effacer
    -- quand la coiffure vient d'un modele a part.
    if ARK_PoserCheveuxEntite then
        ARK_PoserCheveuxEntite(head, ply, hairBG, subMats)
    end

    head.ARK_Flexes = flexes or {}
    head.ARK_FlexesDirty = true
    head.ARK_VisualsApplied = true

    -- Cache immediate si l'admin a masque la tete (evite un flash a la (re)creation).
    if ply:GetNWBool("Ark_HideHead", false) then
        head:SetNoDraw(true)
    end
end

local ARK_FLEX_DIST_SQ = 1500 * 1500

_G.ArkPlayerModels = _G.ArkPlayerModels or {}
local PendingUpdates = {}

local function ReadFlexNet()
    local count = net.ReadUInt(8)
    local flexes = {}
    for i = 1, count do
        flexes[net.ReadString()] = net.ReadFloat()
    end
    return flexes
end

--- L'ORDRE DE LECTURE SUIT L'ORDRE D'ECRITURE, A LA VIRGULE PRES.
--- `net.ReadString` depile : intervertir deux lignes ici donnerait des
--- cheveux dans les yeux, sans la moindre erreur.
local function ReadSubMatsNet()
    local t = {
        hair = net.ReadString(),
        eyes = net.ReadString(),
        face = net.ReadString(),
        bandeau = net.ReadString(),
        bandeau_base = net.ReadString()
    }

    -- L'OEIL DROIT, quand il differe du gauche. Le serveur ne l'envoie que
    -- dans ce cas ; vide, les deux orbites gardent le meme oeil et `eyes`
    -- reste une chaine, comme avant la greffe.
    --
    -- La forme TABLE est celle que les applicateurs attendent deja pour
    -- l'oeil creve : `{ gauche, droit }`.
    local droit = net.ReadString()
    if droit ~= "" and droit ~= t.eyes then
        t.eyes = { t.eyes, droit }
    end

    -- LES CICATRICES, en JSON. Se lit meme quand on n'en fait rien : ce qui est
    -- ecrit sur le fil doit etre lu, sinon le champ suivant demarre au milieu
    -- de cette chaine.
    t.marques = net.ReadString()
    -- L'IRIS. Meme regle : ce qui est ecrit doit etre lu, sinon le champ
    -- suivant demarre au milieu de cette chaine.
    t.yeux = net.ReadString()
    -- La couleur des sourcils. Vide = ils suivent les cheveux.
    t.brow = net.ReadString()
    -- Les cicatrices du corps.
    t.marques_corps = net.ReadString()

    return t
end

-- LA TENUE D'UN JOUEUR HORS DE VUE ATTEND SON RETOUR (16/12/2026, à-coups).
-- Chaque changement de tenue est envoyé à tout le serveur. Une tenue jamais vue se charge depuis le disque : mesuré chez de vrais
-- joueurs, 70 à 140 ms d'image figée chez la moitié d'entre eux, au même instant, pour quelqu'un à l'autre bout de la map. La fiche
-- est gardée tout de suite (menus et aperçus la lisent) ; le corps et la tête sont faits quand il revient dans le champ, ou quand un
-- double de lui est dessiné. Pendant les deux premières minutes, rien n'attend : le jeu finit de se charger. Coupe-circuit à chaud : ark_tenue_reveil 0.
-- (réglage du serveur, créé dans sh_characters_core.lua, chargé APRÈS ce fichier : il se lit à l'usage, jamais ici).
local TENUE_REVEIL
local TenuesEnAttente = {}
local FinDeRafale = 0   -- heure de la dernière tenue à poser après une micro-coupure (PoserEnFile, plus bas)
local ARRIVEE
hook.Add("InitPostEntity", "ARK_TenueReveil", function() ARRIVEE = RealTime() end)

local function AttendSonRetour(ply)
    TENUE_REVEIL = TENUE_REVEIL or GetConVar("ark_tenue_reveil")
    if not ARRIVEE or RealTime() - ARRIVEE < 120 or not TENUE_REVEIL or not TENUE_REVEIL:GetBool() then return false end
    if not ply:IsDormant() or ply == LocalPlayer() then return false end
    TenuesEnAttente[ply] = true
    return true
end

local function PoserTenue(ply)
    TenuesEnAttente[ply] = nil
    if not IsValid(ply) or ply:GetNWBool("HoshigakiMeta_Active", false) then return end
    local d = _G.ArkPlayerModels[ply:EntIndex()]
    if not d then return end
    -- pcall : une tête peut ne pas naître à la limite de modèles du jeu. L'erreur se voit dans la console, mais n'arrête ni la
    -- minuterie d'en bas ni le dessin qui demande la tenue ; ARK_FixHeadFloating réessaie.
    local bien, err = pcall(ARK_ApplyVisuals, ply, d.body, d.head, d.hairBG, d.flexes, d.subMats, d.skin, d.scale)
    if not bien then ErrorNoHalt("[ARK] tenue au retour d'un joueur : " .. tostring(err) .. "\n") end
    ply:SetSkin(d.bodySkin or 0)
end

--- Pose tout de suite la tenue d'un joueur en attente. Pour qui dessine un double de lui pendant qu'il est hors de vue : cavalier
--- d'une monture (le serveur le cache, il n'est donc plus envoyé), clone (cl_ark_fakeplayermodel.lua).
function ARK_PoserTenueEnAttente(ply)
    if TenuesEnAttente[ply] then PoserTenue(ply) end
end

-- Les cheveux seuls, depuis la fiche gardée.
local function Recoiffer(ply)
    if not IsValid(ply) or AttendSonRetour(ply) then return end
    local d, head = _G.ArkPlayerModels[ply:EntIndex()], ply.ARKHead
    if not d then return end
    -- L'autre tête (elle porte les coiffures 93 à 184), ou une tête pas encore habillée : la tenue entière.
    if not IsValid(head) or not head.ARK_VisualsApplied or head:GetModel() ~= d.head then return PoserTenue(ply) end
    PoserCoiffureIntegree(ply, head, d.hairBG)
    PoserCouleurCheveux(head, d.subMats)
    ARK_PoserCheveuxEntite(head, ply, d.hairBG, d.subMats)
end

--- Un joueur a changé de coupe (cl_ark_coupe.lua) : `coupe`, index global de la coiffure ; `teinte`, sa couleur ; `delai`, le temps
--- que le nuage mette à la cacher. Sans fiche gardée, rien à faire : celle que le serveur enverra porte déjà la nouvelle coupe.
function ARK_PoserCoiffure(idx, coupe, teinte, delai)
    local d = _G.ArkPlayerModels[idx]
    if not d then return end
    d.head, d.hairBG = ARK_ResolveHeadByHairBodygroup(coupe)
    d.subMats.hair = teinte
    timer.Simple(delai, function() Recoiffer(Entity(idx)) end)
end

-- Posée juste après, jamais pendant l'annonce : d'autres systèmes l'écoutent (NetVars, poses, natures), et une erreur ici les priverait
-- de leur reprise.
hook.Add("NotifyShouldTransmit", "ARK_TenueReveil", function(ent, oui)
    if not oui or not TenuesEnAttente[ent] then return end
    timer.Simple(0, function() ARK_PoserTenueEnAttente(ent) end)
    timer.Simple(0.25, function() PoserTenue(ent) end)   -- les états réseau du joueur arrivent avec lui, parfois juste après
end)

-- Jeu en arrière-plan ou menu Échap ouvert : on avance, une tenue par seconde, sans gêner personne. Filet : un joueur réveillé sans
-- que l'annonce soit passée.
timer.Create("ARK_TenueReveil", 1, 0, function()
    if CurTime() < FinDeRafale then return end
    local calme = not system.HasFocus() or gui.IsGameUIVisible()
    for ply in pairs(TenuesEnAttente) do
        if not IsValid(ply) then TenuesEnAttente[ply] = nil
        elseif calme or not ply:IsDormant() then PoserTenue(ply) return end
    end
end)

net.Receive("Ark_UpdateCharacterModels", function()
    local plyIndex = net.ReadUInt(16)
    local ply = Entity(plyIndex)

    local body = net.ReadString()
    local head = net.ReadString()
    local hairBG = net.ReadUInt(9)
    local flexes = ReadFlexNet()
    local subMats = ReadSubMatsNet()
    local skin = net.ReadType()
    local scale = net.ReadFloat()
    local bodySkin = net.ReadUInt(8) or 0

    local data = {
        body = body,
        head = head,
        hairBG = hairBG,
        flexes = flexes,
        subMats = subMats,
        skin = skin,
        scale = scale,
        bodySkin = bodySkin
    }

    _G.ArkPlayerModels[plyIndex] = data
    if IsValid(ply) and AttendSonRetour(ply) then return end

    if IsValid(ply) and not ply:GetNWBool("HoshigakiMeta_Active", false) then
        ARK_ApplyVisuals(ply, body, head, hairBG, flexes, subMats, skin, scale)
        ply:SetSkin(bodySkin)
    end

    local capturedIdx = plyIndex
    timer.Simple(0.25, function()
        local e = Entity(capturedIdx)
        if not IsValid(e) or AttendSonRetour(e) then return end
        if e:GetNWBool("HoshigakiMeta_Active", false) then return end
        local d = _G.ArkPlayerModels[capturedIdx]
        if not d then return end
        ARK_ApplyVisuals(e, d.body, d.head, d.hairBG, d.flexes, d.subMats, d.skin, d.scale)
        e:SetSkin(d.bodySkin or 0)
    end)
end)

-- ─── Animation faciale : clignement des yeux + bouche sur la voix ───────────────
--
-- Ces deux flex viennent des tetes head_01/head_02 recompilees. Ils sont ANIMES, donc
-- mis a jour PAR FRAME. Les morphs statiques sont maintenus separement avant le rendu.
--
-- Cout par tete rendue et par frame : deux lectures du cache d'id + de l'arithmetique,
-- deux SetFlexWeight. Aucune allocation (l'etat vit en champs numeriques sur la tete),
-- aucun reseau (IsSpeaking/VoiceVolume sont connus du client), et le cull distance du
-- hook (ARK_FLEX_DIST_SQ) comme le test shouldHide s'appliquent AVANT l'appel.
local ARK_BLINK_LEN  = 0.18   -- duree d'un clignement (s)
local ARK_BLINK_MIN  = 2.5    -- attente min entre deux clignements (s)
local ARK_BLINK_MAX  = 6.0    -- attente max (s)
local ARK_JAW_MAX    = 0.5    -- ouverture max de la bouche a plein volume
local ARK_JAW_SMOOTH = 12     -- vitesse de lissage de la machoire

local ARK_FaceAnimCV = CreateClientConVar("ark_face_anim", "1", true, false,
    "Animation faciale des tetes : clignement des yeux et bouche qui suit la voix")

-- Champs de la tete lus dans sa table (06/12/2026, FPS en foule) : `head.X` passait par le __index Lua d'entity.lua
-- (meta, puis GetTable) a chaque lecture, a chaque dessin du joueur. ht est la table de la tete, prise une fois par le
-- hook ci-dessous (la meme table vivante : les ecritures `head.X = v` y arrivent). Lu a l'appel, comme player.lua.
local ENT_META_TETE = FindMetaTable("Entity")

local function ARK_UpdateAnimatedFlexes(ply, head, now, ht)
    local frame, model = FrameNumber(), head:GetModel()
    if ht._ArkFaceAnimFrame == frame and ht._ArkFaceAnimModel == model then return end
    local blinkID = ARK_GetHeadFlexID(head, ARK_FLEX_BLINK, model)
    local jawID   = ARK_GetHeadFlexID(head, ARK_FLEX_JAW, model)
    -- Tete d'avant la recompilation, ou flex pas encore resolus : rien a animer.
    -- ARK_GetHeadFlexID ne met pas -1 en cache, donc on retentera au prochain draw.
    if blinkID < 0 and jawID < 0 then return end
    head._ArkFaceAnimFrame, head._ArkFaceAnimModel = frame, model

    if not ARK_FaceAnimCV:GetBool() then
        -- Remise a plat explicite : sans ca le dernier poids ecrit resterait fige.
        if blinkID >= 0 then head:SetFlexWeight(blinkID, 0) end
        if jawID   >= 0 then head:SetFlexWeight(jawID, 0) end
        return
    end

    if blinkID >= 0 then
        -- Yeux tenus FERMES (eveil du Mangekyou). Le test vit ici et pas
        -- ailleurs : le clignement automatique reecrit ce flex a chaque frame,
        -- toute fermeture posee de l'exterieur serait effacee aussitot.
        -- CurTime et non `now` (= RealTime) : la fin est datee par le serveur.
        if ply:GetNWFloat("Ark_MSAwaken_Until", 0) > CurTime() then
            head:SetFlexWeight(blinkID, 1)
            ht._ArkVisageBouge = frame
            -- Repart sur un cycle neuf a la reouverture, sinon un clignement
            -- en retard se declenche dans la seconde qui suit.
            head._ArkBlinkStart = nil
            if jawID >= 0 then head:SetFlexWeight(jawID, ht._ArkJaw or 0) end
            return
        end

        local start = ht._ArkBlinkStart
        if not start then
            -- Premier passage : premier clignement tire au hasard pour que les joueurs
            -- ne clignent pas tous sur la meme frame.
            start = now + math.Rand(0, ARK_BLINK_MAX)
            head._ArkBlinkStart = start
        end

        local w = 0
        local t = now - start
        if t >= 0 then
            if t < ARK_BLINK_LEN then
                w = math.sin(t / ARK_BLINK_LEN * math.pi)   -- 0 -> 1 -> 0
            else
                head._ArkBlinkStart = now + math.Rand(ARK_BLINK_MIN, ARK_BLINK_MAX)
            end
        end
        head:SetFlexWeight(blinkID, w)
        if w > 0.001 then ht._ArkVisageBouge = frame end   -- lu par sh_visages_graves.lua : ce visage se calcule
    end

    if jawID >= 0 then
        local target = 0
        if ply:IsSpeaking() then
            target = math.Clamp((ply:VoiceVolume() or 0) * 2, 0, ARK_JAW_MAX)
        end
        -- Lissage : le volume micro est bruite, l'appliquer brut fait claquer la machoire.
        local cur = ht._ArkJaw or 0
        cur = cur + (target - cur) * math.min(1, FrameTime() * ARK_JAW_SMOOTH)
        head._ArkJaw = cur
        head:SetFlexWeight(jawID, cur)
        if cur > 0.01 then ht._ArkVisageBouge = frame end
    end
end

-- Position du joueur local lue une fois par image (elle ne bouge pas pendant le
-- rendu) au lieu d'une fois par tete preparee : un Vector de moins par joueur.
local _lpPosImage, _lpPos = -1, nil
hook.Add("PostPlayerDraw", "ARK_ApplyHeadFlexes", function(ply)
    if ARK_OutlinePass then return end -- passe RT contour : effet invisible sous MaterialOverride
    local pt = ENT_META_TETE.GetTable(ply)
    local head = pt and pt.ARKHead   -- = ply.ARKHead (aucune meta ne porte ce nom), sans le __index Lua
    if not IsValid(head) then return end
    local ht = ENT_META_TETE.GetTable(head) or head

    -- Les etats du personnage se preparent une fois par image. Les morphs
    -- restent reassertes a chaque rendu : le moteur peut les relacher.
    local frame = FrameNumber()
    if ht._ArkLoinImage == frame then return end     -- deja juge trop loin pendant cette image
    local noDraw = ply:GetNoDraw()
    local shouldHide = ht._ArkVisibilityHidden
    if ht._ArkVisibilityFrame ~= frame or ht._ArkVisibilityNoDraw ~= noDraw then
        local lp = LocalPlayer()
        local isLocal = ply == lp
        local distSq
        if not isLocal and IsValid(lp) then
            if frame ~= _lpPosImage then _lpPosImage, _lpPos = frame, lp:GetPos() end
            distSq = ply:GetPos():DistToSqr(_lpPos)
            if distSq > ARK_FLEX_DIST_SQ then ht._ArkLoinImage = frame return end
        end

        local inStaffMode = ply:GetNWBool("ARK_InStaffMode", false)
        local isDragonForm = ply:GetNWBool("Ark_IsDragonForm", false)
        local isDevoured = ply:GetNWBool("Samehada_Devoured", false)
        local isKamui = ply:GetNWBool("Ark_KamuiActive", false)
        local isInvisible = ply:GetNWBool("Ark_Invisible", false) or ply:GetNWBool("Ark_EclaireurInvisible", false)
        local isPalourde = ply:GetNWBool("Ark_PalourdeInvisible", false)
        local isCaptured = ply:GetNWBool("Ark_CapturedByPuppet", false)
        local isCarried = ply.IsCarried and ply:IsCarried()
        local isDead = not ply:Alive()
        local isHoshigakiMeta = ply:GetNWBool("HoshigakiMeta_Active", false)

        shouldHide = inStaffMode or isDragonForm or isDevoured or isKamui or isInvisible or isPalourde or isCaptured or isCarried or isDead or isHoshigakiMeta or noDraw or ply:GetNWBool("Ark_HideHead", false)
        if isLocal and (isDragonForm or isKamui or isInvisible or isPalourde or isHoshigakiMeta) then
            shouldHide = true
        end
        head._ArkVisibilityFrame, head._ArkVisibilityNoDraw = frame, noDraw
        head._ArkVisibilityHidden = shouldHide
    end
    if head:GetNoDraw() ~= shouldHide then head:SetNoDraw(shouldHide) end

    if shouldHide then return end

    local now = RealTime()

    -- Flex animes : PAR FRAME. Volontairement
    -- hors du test ARK_Flexes ci-dessous : un personnage sans morph doit quand meme cligner.
    ARK_UpdateAnimatedFlexes(ply, head, now, ht)

    -- Les morphs STATIQUES ne sont plus reposes ici : le RenderOverride de la
    -- tete (ARK_DrawCharacterHead) les applique avant CHAQUE dessin de la
    -- tete, dans toutes les vues. Les reposer aussi a chaque passage du corps
    -- faisait le meme travail deux fois (~1,8 ms par image en foule).
end)

-- UNE MICRO-COUPURE NE FAIT PLUS OUBLIER L'APPARENCE DES AUTRES (17/12/2026).
-- Quand la connexion saute un instant, le jeu retire puis recrée toutes les entités (fullUpdate). La fiche de tout le monde était
-- alors oubliée et redemandée un joueur à la fois : 12 s pour 90 joueurs. La fiche est gardée avec le numéro de connexion du joueur :
-- celui qui prendrait sa place entre-temps ne la reçoit pas.
local ApparencesGardees = {}

-- Tous les joueurs renaissent dans la même image. Poser une tenue coûte environ 11 ms (mesuré le 16/12 chez un joueur) : elles sont
-- posées l'une après l'autre. En attente, une tenue est aussi laissée tranquille par ARK_FixHeadFloating.
local ECART_POSE = 0.06
local function PoserEnFile(ply)
    FinDeRafale = math.max(FinDeRafale, CurTime()) + ECART_POSE
    TenuesEnAttente[ply] = true
    timer.Simple(FinDeRafale - CurTime(), function()
        -- reparti hors de vue : posée à son retour (ARK_TenueReveil)
        if IsValid(ply) and not ply:IsDormant() then ARK_PoserTenueEnAttente(ply) end
    end)
end

hook.Add("EntityRemoved", "ARK_CleanupHeadOnRemove", function(ent, fullUpdate)
    if ent:IsPlayer() then
        if IsValid(ent.ARKHead) then
            ent.ARKHead:Remove()
            ent.ARKHead = nil
        end

        -- Purge du cache visuals : sans ca, un NOUVEAU joueur qui reutilise
        -- cet EntIndex heritait de l'apparence complete de l'ANCIEN (bandeau/
        -- tete/peau) via OnEntityCreated, jusqu'au sync periodique 120s.
        local idx = ent:EntIndex()
        local data = _G.ArkPlayerModels[idx]
        if not fullUpdate then
            ApparencesGardees[idx] = nil
        elseif data then
            ApparencesGardees[idx] = { connexion = ent:UserID(), data = data, fin = RealTime() + 5 }
        end
        _G.ArkPlayerModels[idx] = nil
        TenuesEnAttente[ent] = nil
    end
end)

local _ARK_VisualsRequestQueue = {}
local _ARK_VisualsRequestSet   = {}

local function ARK_QueueVisualsRequest(idx)
    if _ARK_VisualsRequestSet[idx] then return end
    _ARK_VisualsRequestSet[idx] = true
    table.insert(_ARK_VisualsRequestQueue, idx)
end

timer.Create("ARK_VisualsRequestQueue", 0.4, 0, function()
    if #_ARK_VisualsRequestQueue == 0 then return end
    local batch = math.min(3, #_ARK_VisualsRequestQueue)
    for i = 1, batch do
        local idx = table.remove(_ARK_VisualsRequestQueue, 1)
        _ARK_VisualsRequestSet[idx] = nil
        local ent = Entity(idx)
        if IsValid(ent) then
            net.Start("Ark_RequestSingleVisuals")
            net.WriteUInt(idx, 16)
            net.SendToServer()
        end
    end
end)

hook.Add("OnEntityCreated", "ARK_ApplyVisualsOnCreated", function(ent)
    if not ent:IsPlayer() then return end

    timer.Simple(0.5, function()
        if not IsValid(ent) then return end

        local idx = ent:EntIndex()
        local gardee = ApparencesGardees[idx]
        ApparencesGardees[idx] = nil
        local rendue = gardee and not _G.ArkPlayerModels[idx] and gardee.connexion == ent:UserID()
        if rendue then _G.ArkPlayerModels[idx] = gardee.data end
        local data = _G.ArkPlayerModels[idx]
        if data and AttendSonRetour(ent) then return end
        if rendue and ent ~= LocalPlayer() then PoserEnFile(ent) return end

        if data and not ent:GetNWBool("HoshigakiMeta_Active", false) then

            pcall(function()
                ARK_ApplyVisuals(ent, data.body, data.head, data.hairBG,
                                data.flexes, data.subMats, data.skin, data.scale)
                ent:SetSkin(data.bodySkin or 0)
            end)

        else

            ARK_QueueVisualsRequest(idx)
        end
    end)
end)

-- UNE TETE PORTEE PAR UN CORPS DE REMPLACEMENT N'EST PAS DECROCHEE.
-- Les animations Minato (kunai en main) dessinent un corps de remplacement a la
-- place du joueur et y greffent la tete (ArkGreffeProxy). La recoller ici au
-- joueur -- qui n'est alors pas dessine -- la faisait clignoter toutes les 2 s,
-- et les autres la voyaient parfois au sol, sur un squelette pas a jour.
local function TenueParProxy(ent)
    local g = ent.ArkGreffeProxy
    return g ~= nil and IsValid(g) and ent:GetParent() == g
end

timer.Create("ARK_FixHeadFloating", 2, 0, function()

    for idx, data in pairs(PendingUpdates) do
         PendingUpdates[idx] = nil
    end

    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) or not ply:IsPlayer() then continue end

        local head = ply.ARKHead

        local cache = _G.ArkPlayerModels[ply:EntIndex()]

        if cache and not TenuesEnAttente[ply] and not ply:GetNWBool("ARK_InStaffMode", false) and ply:Alive() then

            local needsRecreate = false

            if not IsValid(head) then
                needsRecreate = true
            elseif head:GetModel() ~= cache.head then
                needsRecreate = true
            else

                if not head.ARK_VisualsApplied then
                    needsRecreate = true
                end
            end

            if needsRecreate and not AttendSonRetour(ply) then   -- hors de vue : a son retour
                pcall(ARK_ApplyVisuals, ply, cache.body, cache.head, cache.hairBG, cache.flexes, cache.subMats, cache.skin, cache.scale)
                continue
            end
        end

        if IsValid(head) and not TenueParProxy(head) then
            if head:GetParent() ~= ply then
                head:SetParent(nil)
                head:SetParent(ply)
                head:AddEffects(EF_BONEMERGE)
                head:AddEffects(EF_BONEMERGE_FASTCULL)
            end

            if head:GetPos():DistToSqr(ply:GetPos()) > 10000 then
                head:SetParent(nil)
                head:SetParent(ply)
                head:AddEffects(EF_BONEMERGE)
                head:AddEffects(EF_BONEMERGE_FASTCULL)
            end

            -- LA CHEVELURE SE RACCROCHE PAREIL.
            --
            -- Les deux blocs au-dessus existent parce qu'un TP laisse la tete en
            -- arriere : le parentage se defait et l'entite reste ou elle etait.
            -- La chevelure est montee exactement de la meme facon, sur le meme
            -- parent — elle restait donc en arriere de la meme facon. Et comme
            -- rien ne la recreait, le joueur restait CHAUVE jusqu'a ce qu'il
            -- rhabille son personnage.
            --
            -- Le seuil est celui de la tete : cent unites, soit largement plus
            -- qu'un pas, largement moins qu'un TP.
            -- Greffee au double ou porteur dormant : on n'y touche pas (voir
            -- ARK_FixCheveuxFloating plus bas).
            local poil = head.ArkCheveux
            if IsValid(poil) then
                if not TenueParProxy(poil) and not ply:IsDormant()
                   and (poil:GetParent() ~= ply
                   or poil:GetPos():DistToSqr(ply:GetPos()) > 10000) then
                    poil:SetParent(nil)
                    poil:SetParent(ply)
                    poil:AddEffects(EF_BONEMERGE)
                    poil:AddEffects(EF_BONEMERGE_FASTCULL)
                end
            elseif cache and ARK_PoserCheveuxEntite and not TenuesEnAttente[ply]
                and (tonumber(cache.hairBG) or 0) >= (ARK_HAIR_BG_SUR_TETE or 184) then
                -- Partie sans que la tete parte — le balayage des orphelines
                -- vient de la reprendre, par exemple. On la refait ici, sinon
                -- rien ne le fera avant le prochain changement de tenue.
                ARK_PoserCheveuxEntite(head, ply, cache.hairBG, cache.subMats)
            end

            local isKamui = ply:GetNWBool("Ark_KamuiActive", false)
            local isCaptured = ply:GetNWBool("Ark_CapturedByPuppet", false)
            local isPalourde = ply:GetNWBool("Ark_PalourdeInvisible", false)
            local isHoshigakiMeta = ply:GetNWBool("HoshigakiMeta_Active", false)
            -- DEUX ETATS QUI MANQUAIENT A CETTE LISTE, ET C'EST GRAVE.
            --
            -- Le portage et la liquefaction cachent le corps par un PrePlayerDraw
            -- qui rend true. Or ca coupe AUSSI le PostPlayerDraw — donc le hook
            -- par image qui devait cacher la tete ne tourne jamais (le depot le
            -- dit deja mot pour mot dans yoton_visage.lua). Ce timer restait la
            -- seule autorite vivante pendant ces etats, et comme ni l'un ni
            -- l'autre n'y figurait, il ecrivait explicitement SetNoDraw(false)
            -- toutes les deux secondes : il ne ratait pas le masquage, il le
            -- DEFAISAIT. Tete et chevelure flottaient dans la flaque, ou en
            -- l'air au-dessus du porteur.
            local isPorte = ply.IsCarried and ply:IsCarried()
            local isLiquefie = ply:GetNWBool("Hozuki_Liquefaction_Active", false)
            -- Phenix (Komyoton) : le corps est remplace par l'oiseau de lumiere
            -- (komyoton/cl_k5_phenix.lua) ; la vraie tete reste cachee pendant le vol.
            local isLumiere = ply:GetNWBool("Ark_Komyoton5_Channeling", false)
            local shouldNoDraw = isPorte or isLiquefie or isLumiere
                or ply:GetNWBool("ARK_InStaffMode", false) or ply:GetNWBool("Ark_IsDragonForm", false) or ply:GetNWBool("Ark_IsEnmaForm", false) or ply:GetNWBool("Samehada_Devoured", false) or isKamui or isCaptured or isPalourde or isHoshigakiMeta or not ply:Alive() or ply:GetNoDraw() or ply:GetNWBool("Ark_HideHead", false) or (ply == LocalPlayer() and (ply:GetNWBool("Ark_IsDragonForm", false) or isKamui or isCaptured or isPalourde or isHoshigakiMeta))

            if head:GetNoDraw() ~= shouldNoDraw then
                head:SetNoDraw(shouldNoDraw)
            end

            -- ON RALLUME LA CHEVELURE AVEC LA TETE.
            --
            -- Elle ne porte pas sa propre visibilite : elle suit la tete AU
            -- RENDU, par son RenderOverride. Sauf que plusieurs techniques
            -- eteignent TOUS LES ENFANTS du joueur d'un coup — le Kamui le fait
            -- a chaque image (cl_kamui.lua, boucle sur ply:GetChildren()) — et
            -- la chevelure en est un. Aucune de ces boucles ne rallume quoi que
            -- ce soit en sortant.
            --
            -- Le joueur restait donc CHAUVE POUR LE RESTE DE SA SESSION : ni le
            -- retour a la normale, ni un changement de tenue ne le reparaient,
            -- puisque le poseur ne repasse par SetNoDraw(false) que dans sa
            -- branche de CREATION, et qu'une chevelure de meme modele et de meme
            -- parent est reutilisee telle quelle.
            --
            -- Un seul endroit rattrape les quatre boucles (Kamui, Kamui
            -- intangible, et leurs jumeaux en PostPlayerDraw) et repare aussi
            -- les sessions deja cassees. Le garde est la valeur calculee juste
            -- au-dessus : on ne rallume que dans l'image ou la tete elle-meme
            -- redevient visible, donc aucun etat de masquage ne peut etre perdu.
            if not shouldNoDraw then
                local poil = head.ArkCheveux
                if IsValid(poil) and poil:GetNoDraw() then poil:SetNoDraw(false) end
            end
        end
    end
end)

concommand.Add("ark_fix_head_client", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if IsValid(ply.ARKHead) then
        ply.ARKHead:Remove()
        ply.ARKHead = nil
    end

    local cache = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]
    if cache then
        ARK_ApplyVisuals(ply, cache.body, cache.head, cache.hairBG, cache.flexes, cache.subMats, cache.skin, cache.scale)
        ply:SetSkin(cache.bodySkin or 0)
        print("[ARK] Tête client réinitialisée avec succès.")
    else
        print("[ARK] Aucune donnée de tête en cache. Essayez de changer de personnage ou demandez un refresh staff.")

        net.Start("Ark_RequestSingleVisuals")
        net.WriteUInt(ply:EntIndex(), 16)
        net.SendToServer()
    end
end)

concommand.Add("ark_debug_materials", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    print("\n========== BODY ==========")
    print("Model: " .. ply:GetModel())
    print("PlayerColor: " .. tostring(ply:GetPlayerColor()))
    print("Skin: " .. tostring(ply:GetSkin()))
    for i, mat in ipairs(ply:GetMaterials()) do
        local sm = ply:GetSubMaterial(i - 1)
        local line = "[" .. (i - 1) .. "] " .. mat
        if sm ~= "" then line = line .. "  ->  OVERRIDE: " .. sm end
        print(line)
    end

    if IsValid(ply.ARKHead) then
        print("========== HEAD ==========")
        print("Model: " .. ply.ARKHead:GetModel())
        if ply.ARKHead.GetPlayerColor then
            print("Head PlayerColor: " .. tostring(ply.ARKHead:GetPlayerColor()))
        end
        for i, mat in ipairs(ply.ARKHead:GetMaterials()) do
            local sm = ply.ARKHead:GetSubMaterial(i - 1)
            local line = "[" .. (i - 1) .. "] " .. mat
            if sm ~= "" then line = line .. "  ->  OVERRIDE: " .. sm end
            print(line)
        end
        if ply.ARKHead.ARK_Flexes then
            print("--- Flexes ---")
            for name, weight in pairs(ply.ARKHead.ARK_Flexes) do
                print("  " .. name .. " = " .. tostring(weight))
            end
        end
    else
        print("========== HEAD: NONE ==========")
    end

    local idx = ply:EntIndex()
    local data = _G.ArkPlayerModels and _G.ArkPlayerModels[idx]
    if data then
        print("========== NET CACHE (EntIndex " .. idx .. ") ==========")
        print("body: " .. tostring(data.body))
        print("head: " .. tostring(data.head))
        print("hairBG: " .. tostring(data.hairBG))
        print("skin: " .. tostring(data.skin))
        print("scale: " .. tostring(data.scale))
        print("bodySkin: " .. tostring(data.bodySkin))
        if data.subMats then
            print("--- subMats ---")
            for k, v in pairs(data.subMats) do
                print("  " .. k .. " = " .. tostring(v))
            end
        end
    else
        print("========== NET CACHE: EMPTY ==========")
    end
    print("")
end)

hook.Add("InitPostEntity", "ARK_RequestVisuals_OnJoin", function()
    net.Start("Ark_RequestFullVisuals")
    net.SendToServer()
end)

if IsValid(LocalPlayer()) then
    net.Start("Ark_RequestFullVisuals")
    net.SendToServer()
end

timer.Create("ARK_PeriodicVisualSync", 120, 0, function()
    if IsValid(LocalPlayer()) then
        net.Start("Ark_RequestFullVisuals")
        net.SendToServer()
    end
end)

-- LA DERIVE DE POSITION, A CADENCE COURTE.
--
-- Le filet par image ci-dessous ne teste QUE le pointeur de parent : le
-- GetPos/DistToSqr en a ete retire pour la performance, et sa derive est laissee
-- au timer de deux secondes. C'est ce qui donnait jusqu'a deux secondes de crane
-- nu apres un teleport.
--
-- Personne ne peut dire, en lisant le code, lequel des deux modes un TP
-- declenche — pointeur perdu ou transformation perimee. Ce tic couvre les DEUX,
-- avec exactement le code qui repare deja aujourd'hui, mais toutes les 250 ms au
-- lieu de 2 s. Un quart de seconde au pire, au lieu de deux.
--
-- Il ne RECREE rien : cette branche-la reste dans le timer de 2 s, pour qu'un
-- modele introuvable ne parte pas en boucle de creation a quatre hertz.
--
-- ET IL RESPECTE LA GREFFE, COMME LES DEUX AUTRES FILETS (21/11). Pendant le
-- nouveau combat (arme sortie, garde, marche en garde), la coiffure est greffee
-- au corps du double (ArkGreffeProxy) et le vrai modele n'est pas dessine. Ce tic
-- l'en arrachait toutes les 250 ms, le combat la reprenait 200 ms apres : mesure
-- en jeu, ~107 arrachages en 45 s chez chaque client, la coiffure clignotait.
-- Joueur dormant (hors de la zone envoyee) : sa position est perimee, on ne
-- recolle rien ; on le fera a son retour.
timer.Create("ARK_FixCheveuxFloating", 0.25, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) or not ply:IsPlayer() or ply:IsDormant() then continue end
        local head = ply.ARKHead
        if not IsValid(head) then continue end
        local poil = head.ArkCheveux
        if not IsValid(poil) or TenueParProxy(poil) then continue end
        if poil:GetParent() ~= ply
           or poil:GetPos():DistToSqr(ply:GetPos()) > 10000 then
            poil:SetParent(nil)
            poil:SetParent(ply)
            poil:AddEffects(EF_BONEMERGE)
            poil:AddEffects(EF_BONEMERGE_FASTCULL)
        end
    end
end)

-- UNE FOIS PAR JOUEUR ET PAR IMAGE. Un joueur est dessine ~8 fois par image
-- en foule (scene, passage translucide, ombre, refraction de l'eau...), et
-- PostPlayerDraw tourne a chacun de ces passages. Ce qui suit pose un ETAT
-- persistant sur l'entite : une fois par image suffit (profil du 27/09/2026 :
-- 46 joueurs, 374 passages par image).
local _ArkGlueFrame = setmetatable({}, {__mode = "k"})
local _ArkSkinFrame = setmetatable({}, {__mode = "k"})
-- 08/12 soir (FPS en foule) : Vector de peau lu une fois par chaine (« r g b »). ARK_ToVector creait un Vector neuf par joueur
-- et par image ; personne ne modifie ce Vector (SetPlayerColor et les materiaux le copient ; ARK_SkinColorMap rend deja des
-- Vector partages). Une chaine nouvelle est convertie comme avant ; une valeur qui n'est pas une chaine passe sans cache.
local _ArkVecPeau = {}
local _ArkVecPeauN = 0
local function VecPeau(s)
    if not isstring(s) then return ARK_ToVector(s) end
    local v = _ArkVecPeau[s]
    if v then return v end
    v = ARK_ToVector(s)
    if _ArkVecPeauN < 512 then _ArkVecPeau[s] = v _ArkVecPeauN = _ArkVecPeauN + 1 end
    return v
end

hook.Add("PostPlayerDraw", "ARK_ForceHeadGlue", function(ply)
    if ARK_OutlinePass then return end -- passe RT contour : effet invisible sous MaterialOverride
    -- 09/12/2026 : lu dans la table du joueur (a chaque passage, avant la porte), sans le __index de player.lua.
    local head = (teteLegere() and GetTableTete(ply) or ply).ARKHead
    if not IsValid(head) then return end
    local frame = FrameNumber()
    if _ArkGlueFrame[ply] == frame then return end
    _ArkGlueFrame[ply] = frame

    -- Re-glue seulement si le parent a sauté (test pointeur, quasi gratuit). La dérive
    -- de position est déjà rattrapée par le timer ARK_FixHeadFloating (2s), donc on retire
    -- le GetPos/DistToSqr exécuté par joueur rendu par frame.
    if head:GetParent() ~= ply and not TenueParProxy(head) then
        head:SetParent(ply)
        head:AddEffects(EF_BONEMERGE)
        head:AddEffects(EF_BONEMERGE_FASTCULL)
    end

    -- LA CHEVELURE EST MONTEE COMME LA TETE, ELLE A DROIT AU MEME FILET.
    --
    -- Meme parent, memes deux effets, meme test de pointeur — et le meme cout,
    -- c'est-a-dire une lecture de champ et une comparaison. C'est l'asymetrie
    -- qui laissait le joueur chauve apres un TP : la tete se recollait a
    -- l'image, la chevelure attendait le tic du timer de deux secondes.
    local poil = head.ArkCheveux
    if IsValid(poil) and poil:GetParent() ~= ply and not TenueParProxy(poil) then
        poil:SetParent(ply)
        poil:AddEffects(EF_BONEMERGE)
        poil:AddEffects(EF_BONEMERGE_FASTCULL)
    end
end)

local function ForceSkinColor(ply)
    if ARK_OutlinePass then return end -- passe RT contour : effet invisible sous MaterialOverride
    -- 08/12 soir (FPS en foule, profil a chaud : 1,43 ms par image sur un PC faible) : porte « une fois par image » en tete.
    -- Avant, la lecture reseau Hoshigaki et la table du joueur passaient a CHAQUE passage (corps, tete, arme, reflet) avant
    -- la porte. Rien d'autre ne change : chaque branche ci-dessous fait la meme chose une fois par image (la file des
    -- demandes de visuels ignore deja un doublon).
    local frame = FrameNumber()
    if _ArkSkinFrame[ply] == frame then return end
    _ArkSkinFrame[ply] = frame
    -- Metamorphose Hoshigaki : ne pas re-teinter le shark (return AVANT d'armer le
    -- dirty-guard -> la teinte sera re-appliquee a la fin).
    if ply:GetNWBool("HoshigakiMeta_Active", false) then return end
    local idx = ply:EntIndex()
    local cache = _G.ArkPlayerModels and _G.ArkPlayerModels[idx]
    if not cache or not cache.skin then

        local gardee = ApparencesGardees[idx]   -- gardée : rendue dans la demi-seconde, rien à demander (5 s au plus)
        if ply:Alive() and not (gardee and RealTime() < gardee.fin) then
            ARK_QueueVisualsRequest(idx)
        end
        return
    end
    -- Override Hoshigaki (peau bleu-gris / blanche) via le helper partage, pour rester
    -- coherent avec les previews HUD/inventaire/clientside.
    local col = ARK_ResolveEffectiveSkin(ply, VecPeau(cache.skin))
    -- 09/12/2026 (FPS de l'apparence) : la porte ci-dessous lit la table du joueur (meme table vivante que ply.X :
    -- ARK_SetOutfitBandeau y ecrit), sans le __index de player.lua. Coupe-circuit : ark_apparence_legere 0.
    local pt = teteLegere() and GetTableTete(ply) or ply
    local villageBefore = pt._ArkOutfitVillage
    if ARK_SetOutfitBandeau then ARK_SetOutfitBandeau(ply, cache.subMats and cache.subMats.bandeau) end

    -- Dirty-guard : la peau ne change quasi jamais entre frames, et SetPlayerColor /
    -- SetSubMaterial sont persistants. Ne ré-appliquer que sur changement de couleur
    -- supprime le churn matériau par joueur rendu par frame (visuel identique). La clé
    -- (col.x/y/z) capture aussi le toggle hoshigaki (col est réécrit ci-dessus).
    if pt._ArkSkinR == col.x and pt._ArkSkinG == col.y and pt._ArkSkinB == col.z
        and villageBefore == pt._ArkOutfitVillage
        and pt._ArkBodySkinModel == ply:GetModel() and pt._ArkBodySkinSkin == ply:GetSkin() then return end

    -- 09/12/2026 (FPS des cosmétiques) : tête dont la texture du visage n'est pas chargée (contenu pas encore là chez ce
    -- client, parfois jamais). La porte ci-dessus ne s'arme qu'une fois le matériau de la tête construit : en attendant,
    -- chaque image refaisait SetPlayerColor, le corps (Vector neuf, bandeau, SetSubMaterial) et la tête (GetMaterials,
    -- GetKeyValues), une cinquantaine de µs par joueur au banc du 09/12. La chaîne de 0,25 s de ARK_ApplyHeadSkinColor
    -- (_ArkFaceRetryPending) reprend seule et construit le visage dès que la texture arrive ; le corps a déjà reçu cette
    -- teinte (même couleur, même matériau de corps) : on attend au lieu de tout refaire.
    local head = ply.ARKHead
    if IsValid(head) and not head._ArkSkinMat and head._ArkFaceRetryPending
        and ply._ArkSkinAttR == col.x and ply._ArkSkinAttG == col.y and ply._ArkSkinAttB == col.z
        and ply._ArkBodySkinVillage == ply._ArkOutfitVillage
        and ply._ArkBodySkinModel == ply:GetModel() and ply._ArkBodySkinSkin == ply:GetSkin() then return end

    ply:SetPlayerColor(col)

    -- La teinte du CORPS est un SOUS-MATERIAU (SetSubMaterial 0), pas SetPlayerColor :
    -- elle saute au retour de PVS (on s'approche d'un joueur qui etait loin) et n'etait
    -- re-appliquee QUE par ARK_ApplyVisuals (charload/creation). On la re-assert ici —
    -- ce chemin n'est atteint que quand le dirty-guard n'est pas arme (dormance,
    -- creation, changement de peau), donc zero cout par frame en regime etabli.
    -- Le materiau est cache sur l'entite (_ArkBodySkinMat) : re-assert = SetVector +
    -- SetSubMaterial, et la fonction a sa propre chaine de retry si le modele charge.
    ARK_ApplyBodySkinColor(ply, col)

    if IsValid(head) then
        if not head._ArkSkinMat then
            -- Matériau tête pas encore construit : ARK_ApplyHeadSkinColor attend le
            -- chargement des matériaux du corps via SA PROPRE chaîne de retry interne
            -- (0.1s, compteur _ArkHeadSkinRetry). On ne déclenche le build QUE si
            -- aucune chaîne n'est déjà en cours — relancer en parallèle multipliait
            -- les incréments du compteur (cap 30) et faisait basculer certains visages
            -- sur un matériau DÉGRADÉ sans bumpmap → reflets/phong incohérents entre
            -- joueurs ("reflets sur les visages parfois"). On n'arme pas le dirty-guard
            -- tant que le matériau n'existe pas.
            if head._ArkHeadSkinRetry == nil then
                ARK_ApplyHeadSkinColor(head, col)
            end
            -- teinte posée sur le corps en attendant le visage (voir l'attente plus haut)
            ply._ArkSkinAttR, ply._ArkSkinAttG, ply._ArkSkinAttB = col.x, col.y, col.z
            return
        end
        ARK_ApplyHeadSkinColor(head, col)
    end

    -- Peau réellement appliquée (matériau tête construit) : on peut armer le dirty-guard.
    ply._ArkSkinR, ply._ArkSkinG, ply._ArkSkinB = col.x, col.y, col.z
end
hook.Add("PostPlayerDraw", "ARK_ForceSkinColor", ForceSkinColor)
-- 22/12 (Toshi : peau Hoshigaki perdue en garde Bukijutsu, a l'arret) : un joueur montre par un corps de remplacement
-- (garde d'ark_toshi, techniques du Bukijutsu) n'est pas dessine : PrePlayerDraw rend true et ce PostPlayerDraw ne tourne
-- plus. Une teinte sautee juste avant (fin de la forme requin, retour dans le champ) n'etait jamais reposee, et le corps
-- copiait une peau sans teinte. Les corps de remplacement appellent cette porte avant de copier l'apparence (meme
-- dirty-guard : rien a refaire en regime etabli).
function ARK_ReappliquerPeau(ply)
    if IsValid(ply) and ply:IsPlayer() then ForceSkinColor(ply) end
end

-- Quand un joueur sort du PVS (dormant) puis y rentre — arrivée dans le champ,
-- téléportation hors-champ — le moteur peut réinitialiser sa couleur de peau
-- (SetPlayerColor du corps). Le dirty-guard de ARK_ForceSkinColor verrait la même
-- clé et sauterait la ré-application → peau par défaut. On invalide donc la clé tant
-- que le joueur est dormant : dès qu'il redevient rendu, la couleur est ré-appliquée
-- sur la première frame (aucun coût par frame côté joueurs visibles).
timer.Create("ARK_SkinColor_DormantInvalidate", 0.4, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) then
            if ply:IsDormant() then
                ply._ArkSkinR = nil
                ply._ArkSkinAttR = nil   -- l'attente du visage (ARK_ForceSkinColor) repasse aussi par le corps au retour
                -- Transition visible->dormant : au retour on re-demandera les
                -- visuals au serveur (chemin force, batche 0.4s). Repare un
                -- broadcast SendPVS rate (bandeau/peau perimes) en ~1s au
                -- lieu du sync periodique 120s.
                ply._ArkWasDormant = true
            else
                if ply._ArkWasDormant then
                    ply._ArkWasDormant = nil
                    ARK_QueueVisualsRequest(ply:EntIndex())
                end

                -- Verif d'INTEGRITE du dirty-guard peau : si le guard est arme
                -- mais que le sous-materiau 0 du corps n'est plus notre override
                -- (reset moteur pendant une dormance PLUS COURTE que ce poll —
                -- TP, spike reseau — que le check IsDormant ne voit jamais),
                -- on desarme pour que ARK_ForceSkinColor re-applique. Une
                -- comparaison de string a 2.5Hz par joueur, zero cout par frame.
                if ply._ArkSkinR ~= nil and ply._ArkBodySkinMatName then
                    if ply:GetSubMaterial(0) ~= "!" .. ply._ArkBodySkinMatName then
                        ply._ArkSkinR = nil
                    end
                end
            end

            -- Fin de Metamorphose Hoshigaki (true->false) : re-appliquer TOUS les visuels
            -- normaux (model/skin/tete/flex) depuis le cache. Le model + la scale sont deja
            -- restaures serveur ; ici on re-fait skin + tete + submats + on invalide le
            -- dirty-guard skin pour que ARK_ForceSkinColor re-teinte au prochain frame.
            local meta = ply:GetNWBool("HoshigakiMeta_Active", false)
            if meta and not ply._ArkWasMeta then
                -- ENTREE en Metamorphose : retirer les materiaux HUMAINS du model shark.
                -- ARK_ApplyBodySkinColor pose SetSubMaterial(0, "!ArkBodySkin") dont le
                -- $basetexture = la texture du corps/tenue ; ca persiste au SetModel(shark)
                -- -> le shark prenait la texture de la tenue. On efface tous les submaterials
                -- + le skin index + le cache de matiere (rebuild propre a la fin).
                ply:SetSubMaterial()
                ply:SetSkin(0)
                ply._ArkBodySkinMat = nil
                ply._ArkBodySkinMatName = nil
                ply._ArkBodySkinModel = nil
                ply._ArkBodySkinSkin = nil
            elseif ply._ArkWasMeta and not meta then
                -- On efface d'abord tout residu shark + on invalide le cache de matiere skin
                -- (sinon on garderait le materiau/couleur du shark).
                ply:SetSubMaterial()
                ply._ArkBodySkinMat = nil
                ply._ArkBodySkinMatName = nil
                ply._ArkBodySkinModel = nil
                ply._ArkBodySkinSkin = nil
                ply._ArkSkinR = nil

                local cache = _G.ArkPlayerModels and _G.ArkPlayerModels[ply:EntIndex()]
                -- Re-apply local instantane UNIQUEMENT si le model humain est deja restaure
                -- (sinon on reconstruirait la matiere skin depuis le shark -> couleurs shark).
                if cache and cache.body and ply:GetModel() == cache.body then
                    ARK_ApplyVisuals(ply, cache.body, cache.head, cache.hairBG,
                                     cache.flexes, cache.subMats, cache.skin, cache.scale)
                    ply:SetSkin(cache.bodySkin or 0)
                end
                -- Filet de securite autoritaire : le serveur re-pousse une application propre
                -- (model humain deja restaure serveur) -> couleurs/tenue correctes garanties.
                if ARK_QueueVisualsRequest then ARK_QueueVisualsRequest(ply:EntIndex()) end
            end
            ply._ArkWasMeta = meta
        end
    end
end)

-- refresh

-- refresh

-- refresh

-- refresh

