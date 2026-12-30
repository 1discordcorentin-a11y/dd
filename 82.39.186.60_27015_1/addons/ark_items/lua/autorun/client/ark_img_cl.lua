-- oink.industries
-- lua source: addons/ark_items/lua/autorun/client/ark_img_cl.lua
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

include("ark_items/sh_items.lua")

-- Table PERSISTANTE entre deux inclusions du fichier.
--
-- Elle etait locale : le moindre rechargement Lua (et le serveur DEV re-inclut
-- tous les autorun a chaque ecriture) la remettait a vide, sans jamais
-- redemander l'etat. Tous les objets au sol disparaissaient de l'ecran jusqu'a
-- la reconnexion, et les modeles/particules de l'ancienne table fuyaient avec.
Ark_Img_CL = Ark_Img_CL or {}
Ark_Img_CL.items = Ark_Img_CL.items or {}
local ITEMS = Ark_Img_CL.items

-- Revision de ITEMS : +1 a chaque ajout/retrait d'entree (Full, Add, Remove).
-- La boucle de rendu s'en sert pour savoir que sa liste des objets proches est
-- perimee (voir « OBJETS PROCHES » plus bas).
Ark_Img_CL.rev = Ark_Img_CL.rev or 0

local USEDIST = 100

game.AddParticles("particles/arkaia_ark_items.pcf")
PrecacheParticleSystem("arkaia_ui_basic_2")
PrecacheParticleSystem("arkaia_ui_rare_2")
PrecacheParticleSystem("arkaia_ui_epic_2")
PrecacheParticleSystem("arkaia_ui_legendary_2")

local GROUND_WEAPON_OFFSET = Vector(0, 0, -10)
local GROUND_WEAPON_ANGLE  = Angle(90, 0, 0)
local GROUND_WEAPON_SCALE  = 0.7

local RARITY_TO_PARTICLE = {
    ["commun"]     = "arkaia_ui_basic_2",
    ["rare"]       = "arkaia_ui_rare_2",
    ["epique"]     = "arkaia_ui_epic_2",
    ["legendaire"] = "arkaia_ui_legendary_2",
}

local MAT_CACHE = setmetatable({}, { __mode = "v" })

local function GetMat(id)
    local m = MAT_CACHE[id]
    if not m or m:IsError() then
        local cfg = ArkItemConfig and ArkItemConfig[id]
        local stem = (cfg and cfg.icon) or (ArkItem_GetIconStem and ArkItem_GetIconStem(id)) or ("ark_entities/" .. id)
        stem = stem:gsub("%.png$", ""):gsub("%.vmt$", "")

        m = Material(stem .. ".vmt")

        if m:IsError() then
            m = Material(stem .. ".png", "smooth noclamp")
        end

        if m:IsError() then
            m = Material("ark_inventory/ark_bag/ark_rempli_slot.png", "smooth noclamp")
        end

        MAT_CACHE[id] = m
    end
    return m
end

-- Libere l'AURA seule (particules + ancre), en gardant le modele : entre la
-- portee d'aura et le cull du modele, l'objet doit rester visible sans traîner
-- son systeme de particules.
local function ReleaseAura(it)
    if not it then return end

    -- On DETACHE avant d'arreter. Le test d'origine ne verifiait que l'existence
    -- de la methode, jamais celle de la particule : une aura dont l'ancre a deja
    -- disparu laisse une poignee morte, et l'arret levait « Tried to use a NULL
    -- CNewParticleEffect ». Comme it.fx restait en place, la boucle de rendu
    -- retombait dessus a chaque image et repetait l'erreur sans fin.
    local fx = it.fx
    it.fx = nil

    if fx and (not fx.IsValid or fx:IsValid()) then
        if fx.StopEmissionAndDestroyImmediately then
            fx:StopEmissionAndDestroyImmediately()
        elseif fx.StopEmission then
            fx:StopEmission()
        end
    end

    if IsValid(it.anchor) then it.anchor:Remove() end
    it.anchor = nil
end

-- Libere TOUT le visuel d'un objet (aura + modele).
local function RemoveAura(id)
    local it = ITEMS[id]
    if not it then return end
    ReleaseAura(it)
    if IsValid(it.preview) then it.preview:Remove() end
    it.preview = nil
end

local function CreateAura(id)
    local it = ITEMS[id]
    if not it then return end

    if not ArkItemConfig then return end
    local cfg = ArkItemConfig[it.itemID]
    if not cfg then return end

    local r = string.lower(tostring(cfg.rarity or ""))
    local particle = RARITY_TO_PARTICLE[r]
    -- Memorise l'absence : toutes les raretes n'ont pas d'aura (`unique` n'en a
    -- aucune). Sans ce temoin, la boucle de rendu retenterait la creation a
    -- CHAQUE frame pour ces objets-la, puisque it.fx resterait nil.
    if not particle then it.auraNone = true return end

    if IsValid(it.anchor) then it.anchor:Remove() end
    it.anchor = ClientsideModel("models/props_junk/PopCan01a.mdl")
    if not IsValid(it.anchor) then return end
    it.anchor:SetNoDraw(true)
    it.anchor:SetPos(it.pos + Vector(0, 0, 40))

    it.fx = CreateParticleSystem(it.anchor, particle, PATTACH_ABSORIGIN_FOLLOW, 0)
    if not it.fx then
        if IsValid(it.anchor) then it.anchor:Remove() end
        it.anchor = nil
    end
end

-- Reclame l'etat complet au serveur. Appele au chargement du fichier (donc a
-- chaque rechargement Lua, qui vidait la table sans jamais la reremplir) et a
-- InitPostEntity pour la connexion normale.
local function DemanderSync()
    net.Start("Ark_Img_Ready")
    net.SendToServer()
end

hook.Add("InitPostEntity", "Ark_Img_Ready", DemanderSync)

-- Rechargement a chaud : le jeu tourne deja, InitPostEntity ne repassera pas.
if LocalPlayer and IsValid(LocalPlayer()) then
    timer.Simple(0.5, DemanderSync)
end

net.Receive("Ark_Img_Full", function()
    -- La liste arrive en un ou plusieurs morceaux : seul le premier vide la table (ark_img_sv.lua).
    -- Vider EN PLACE : ITEMS est maintenant un alias de Ark_Img_CL.items, une
    -- reaffectation locale laisserait le reste du fichier sur l'ancienne table.
    if net.ReadBool() then
        for id in pairs(ITEMS) do
            RemoveAura(id)
            ITEMS[id] = nil
        end
    end

    while net.ReadBool() do
        local id = net.ReadUInt(32)
        RemoveAura(id)
        local pos = net.ReadVector()
        local itemID = net.ReadString()
        local skin = net.ReadString()
        local qty = net.ReadUInt(16)
        ITEMS[id] = { pos = pos, itemID = itemID, skin = skin, qty = qty, anchor = nil, fx = nil, preview = nil }
    end
    Ark_Img_CL.rev = Ark_Img_CL.rev + 1
end)

net.Receive("Ark_Img_Add", function()
    local id = net.ReadUInt(32)
    local pos = net.ReadVector()
    local itemID = net.ReadString()
    local skin = net.ReadString()
    local qty = net.ReadUInt(16)
    -- L'aura n'est plus creee ici mais dans la boucle de rendu, sous cull
    -- distance : la creer a la reception revenait a allumer un systeme de
    -- particules pour chaque objet de la carte, ou qu'il soit.
    ITEMS[id] = { pos = pos, itemID = itemID, skin = skin, qty = qty, anchor = nil, fx = nil, preview = nil }
    Ark_Img_CL.rev = Ark_Img_CL.rev + 1
end)

net.Receive("Ark_Img_Remove", function()
    local count = net.ReadUInt(16)
    for i = 1, count do
        local id = net.ReadUInt(32)
        RemoveAura(id)
        ITEMS[id] = nil
    end
    Ark_Img_CL.rev = Ark_Img_CL.rev + 1
end)

net.Receive("Ark_Img_UpdateQty", function()
    local id = net.ReadUInt(32)
    local qty = net.ReadUInt(16)
    if ITEMS[id] then
        ITEMS[id].qty = qty
    end
end)

-- Pas de contour halo sur les previews au sol : ils sont SetNoDraw(true)
-- (dessines a la main dans PreDrawEffects) et halo.Render saute toute entite
-- NoDraw, donc l'ancien hook "Ark_Img_DebugHalos" payait une passe RT
-- complete par frame (copies plein ecran + blur) sans jamais marquer un pixel.

-- Cull distance des items au sol : la boucle iterait TOUS les drops de la
-- map chaque frame (SetPos/SetupBones/DrawModel meme a 5000u derriere soi).
-- Au-dela de 3000u un item de ~26u est invisible ; son preview est libere
-- (recree a l'approche, pop-in imperceptible a cette distance).
local IMG_CULL_SQR = 3000 * 3000

-- Portee de l'AURA de rarete. Une particule d'interface ne se lit pas de loin,
-- et chacune coute une entite ancre + un systeme de particules vivant.
local AURA_RANGE_SQR = 1200 * 1200

-- Portee de l'ETIQUETTE (nom + rarete). Plus courte que celle du modele, mais
-- assez longue pour reperer un objet et decider d'aller le chercher : le cout
-- est borne par le cap d'etiquettes et le cull hemisphere arriere de la
-- bibliotheque, pas par cette valeur. Le compteur nu prend le relais au-dela,
-- jusqu'au cull du modele.
local LABEL_RANGE = 1400
local LABEL_RANGE_SQR = LABEL_RANGE * LABEL_RANGE

-- Candidats a l'etiquette, remplis pendant la passe modele et relus par la
-- couche ARK_LABEL3D dans la passe translucide de la MEME frame
-- (PreDrawEffects s'execute avant PostDrawTranslucentRenderables).
-- Les entrees sont reutilisees en place : aucune allocation par frame.
local NEAR = {}
local nNear = 0

-- OBJETS PROCHES (09/12/2026, FPS).
--
-- La boucle repassait chaque image sur TOUS les objets poses de la carte, pour
-- n'en garder que ceux a moins de IMG_CULL. Elle tient maintenant la liste des
-- objets a moins de IMG_CULL + SOL_MARGE de l'oeil, prise dans l'ordre de
-- pairs(ITEMS) ; on ne la refait que si l'oeil s'est eloigne de plus de
-- SOL_MARGE du point ou elle a ete prise, ou si ITEMS a change (Ark_Img_CL.rev).
-- L'image ou on la refait passe sur TOUS les objets exactement comme avant
-- (meme ordre, memes nettoyages des objets trop loin) et retient au passage les
-- proches. Entre deux, l'oeil reste dans la marge : un objet hors liste est a
-- plus de IMG_CULL, l'ancienne boucle n'en aurait rien fait (son aura et son
-- modele ont ete liberes quand il est passe au-dela, pendant qu'il etait encore
-- dans la liste ou a l'image de la refonte). Meme ordre de dessin (ordre de
-- pairs, ITEMS inchange entre deux listes), memes objets dessines, memes
-- creations et retraits. Preuve hors jeu : labo fps_menus, outils/test_img_sol.py.
--
-- Coupe-circuit serveur : ark_hud_sol_rapide 0 -> la boucle sur tous les objets
-- comme avant (sh_ark_hud_reglages.lua).
local SOL_MARGE = 400
local SOL_MARGE_SQR = SOL_MARGE * SOL_MARGE
local SOL_RAYON = 3000 + SOL_MARGE + 1          -- IMG_CULL + marge (+1 : arrondis)
local SOL_RAYON_SQR = SOL_RAYON * SOL_RAYON
local solIds, solIts, nSol = {}, {}, 0
local solRef = Vector(0, 0, 0)
local solRev = -1

local cvSol
local function SolRapide()
    cvSol = cvSol or GetConVar("ark_hud_sol_rapide")
    return cvSol == nil or cvSol:GetBool()
end

-- Valeurs fixes et vecteurs de travail de la boucle : les memes valeurs que les
-- Vector/Angle/Color crees a chaque objet et a chaque image, sans les creer.
local DECAL_FLOTTE = Vector(0, 0, 35)
local DRAW = Vector(0, 0, 0)
local DRAW2 = Vector(0, 0, 0)
local ANG_NUL = Angle(0, 0, 0)
local VEC_NUL = Vector(0, 0, 0)
local COL_SPRITE = Color(255, 255, 255, 255)
local COL_QTY = Color(255, 255, 255, 255)
local COL_QTY_CONTOUR = Color(0, 0, 0, 200)

-- 18/12 (FPS) : ce qui est entierement dans le dos de la vue en cours ne peut
-- rien dessiner. L'oeil et la direction sont relus a CHAQUE appel du hook (une
-- vue rendue par render.RenderView a les siens). Marges larges : seul ce qui est
-- loin derriere l'oeil est saute, l'image reste la meme.
local OEIL_X, OEIL_Y, OEIL_Z, AV_X, AV_Y, AV_Z = 0, 0, 0, 0, 0, 0
local MARGE_COMPTEUR = 32   -- le "x99" a l'echelle 0,1 tient dans 10 u autour de son point
local function DerriereOeil(x, y, z, rayon)
    return (x - OEIL_X) * AV_X + (y - OEIL_Y) * AV_Y + (z - OEIL_Z) * AV_Z < -rayon
end
-- Rayon d'un modele autour de son origine : le coin le plus loin de ses deux
-- boites (modele et rendu), x echelle, x 1,5 + 32. Sans boite lisible : jamais saute.
local function RayonModele(ent, scale)
    local a, b = ent:GetModelBounds()
    local c, d = ent:GetModelRenderBounds()
    if not (a and b and c and d) then return nil end
    local abs, max = math.abs, math.max
    local x = max(abs(a.x), abs(b.x), abs(c.x), abs(d.x))
    local y = max(abs(a.y), abs(b.y), abs(c.y), abs(d.y))
    local z = max(abs(a.z), abs(b.z), abs(c.z), abs(d.z))
    return math.sqrt(x * x + y * y + z * z) * math.abs(scale) * 1.5 + 32
end
local QTY_POS = Vector(0, 0, 0)
local QTY_OFF = Vector(0, 0, 0)
local QTY_ANG = Angle(0, 0, 0)

-- Un objet de la boucle de rendu (corps de l'ancienne boucle, inchange a part
-- les valeurs fixes ci-dessus).
local function TraiterObjet(id, it, eyePos, labelReady, lp)
        local cfg = ArkItemConfig and ArkItemConfig[it.itemID]
        if not cfg then
            -- Feuille medicale posee au sol : sa fiche nait en jeu et ce client
            -- ne l'a peut-etre jamais vue. On la reclame (la demande est
            -- limitee a une toutes les deux secondes par objet) et on redessine
            -- des qu'elle arrive.
            -- SEULEMENT A PORTEE DE DESSIN. Le sol est diffuse a toute la carte :
            -- sans ce test, un papier pose n'importe ou faisait reclamer sa fiche
            -- par TOUS les joueurs dans la meme seconde (NET-GUARD
            -- ARK_MED_Doc_Def 35,7/s, 26/09), pour un objet qu'aucun ne voyait.
            if ARK_MED_DOCS and ARK_MED_DOCS.Reclamer
                and eyePos:DistToSqr(it.pos) <= IMG_CULL_SQR then
                ARK_MED_DOCS.Reclamer(it.itemID)
            end
            return
        end

        local d2 = eyePos:DistToSqr(it.pos)
        if d2 > IMG_CULL_SQR then
            -- Liberer TOUT le visuel, pas seulement le modele. L'aura de rarete
            -- (une entite ancre + un systeme de particules PAR objet) n'etait
            -- creee qu'a la reception reseau et n'etait JAMAIS detruite : une
            -- carte chargee gardait autant de systemes de particules vivants
            -- que d'objets au sol, a l'autre bout du monde comme sous le nez.
            if it.fx or IsValid(it.anchor) or IsValid(it.preview) then
                RemoveAura(id)
            end
            return
        end

        -- Une particule d'interface n'a aucun sens au-dela de quelques centaines
        -- d'unites : l'aura vit dans un rayon bien plus court que le modele, et
        -- se recree a l'approche (CreateAura est idempotente).
        if d2 <= AURA_RANGE_SQR then
            if not it.fx and not it.auraNone then CreateAura(id) end
        elseif it.fx then
            ReleaseAura(it)
        end

        -- it.pos + Vector(0, 0, 35 + float) : DECAL_FLOTTE.z est pose une fois
        -- par appel du hook, la meme valeur pour tous les objets.
        local drawPos = DRAW
        drawPos:Set(it.pos)
        drawPos:Add(DECAL_FLOTTE)

        if IsValid(it.anchor) then
            it.anchor:SetPos(drawPos)
        end

        local model = cfg.model
        if it.skin and it.skin ~= "" then model = it.skin end
        -- Comme dans le sac, une illustration explicite prime sur le modele.
        -- Les cartes et pochons utilisent ainsi le sprite flottant des ressources.
        -- Sauf `modeleAuSol` : un objet qui a un vrai modele ET une icone de sac
        -- (les fioles de la pharmacie) se montre en 3D une fois pose.
        if isstring(cfg.icon) and cfg.icon ~= "" and not cfg.modeleAuSol then
            model = nil
            if IsValid(it.preview) then it.preview:Remove(); it.preview = nil end
            it._ArkTop, it._ArkTopScale = nil, nil
        end

        if model and model ~= "" then

            -- Modele invalide (asset absent chez ce client, chemin errone en
            -- config) : sans ce temoin, ClientsideModel echouait et on le
            -- recreait a CHAQUE frame, pour toujours. On abandonne et on
            -- retombe sur l'icone.
            if it._badModel == model then
                model = nil
            elseif not IsValid(it.preview) or it.preview:GetModel() ~= model then
                if IsValid(it.preview) then it.preview:Remove() end
                it.preview = ClientsideModel(model, RENDERGROUP_BOTH)
                if IsValid(it.preview) then
                    it.preview:SetNoDraw(true)
                else
                    it._badModel = model
                    model = nil
                end
            end
        end

        if model and model ~= "" then

            if IsValid(it.preview) then
                local scale = cfg.groundScale or ((cfg.equipable == "arme") and (GROUND_WEAPON_SCALE or 0.7) or 1.1)
                -- SetModelScale recompute les bounds : seulement au changement.
                -- Flag sur le PREVIEW (il est recree apres un cull distance).
                if it.preview._ArkImgScale ~= scale then
                    it.preview:SetModelScale(scale, 0)
                    it.preview._ArkImgScale = scale
                end

                -- Hauteur du SOMMET du modele, pour poser le texte au-dessus.
                -- Il etait ecrit a 18 unites au-dessus de l'origine : pour un
                -- vetement (playermodel complet, ~72 u, origine aux pieds) le
                -- "x2" tombait donc dans les jambes du mannequin, teste en
                -- profondeur, donc invisible sous tout angle utile. Le tas
                -- etait bien cumule, seul le chiffre etait cache — et les
                -- ressources, qui n'ont pas de modele, l'affichaient tres
                -- bien : d'ou l'impression que ca marchait au hasard.
                -- Memoise avec l'echelle : GetModelBounds n'est pas gratuit.
                if it._ArkTopScale ~= scale then
                    local _, maxs = it.preview:GetModelBounds()
                    it._ArkTop = maxs and math.max(18, maxs.z * scale + 6) or 18
                    it._ArkTopScale = scale
                end

                local ang = cfg.groundAng or ((cfg.equipable == "arme") and GROUND_WEAPON_ANGLE or ANG_NUL)
                local offset = cfg.groundPos or ((cfg.equipable == "arme") and GROUND_WEAPON_OFFSET or VEC_NUL)

                DRAW2:Set(drawPos)
                DRAW2:Add(offset)
                it.preview:SetPos(DRAW2)
                it.preview:SetAngles(ang)
                -- Rayon pose sur le PREVIEW, comme l'echelle : un autre modele = un autre preview.
                local pv = it.preview
                if pv._ArkRayonScale ~= scale then
                    pv._ArkRayon = RayonModele(pv, scale)
                    pv._ArkRayonScale = scale
                end
                local devant = not (pv._ArkRayon and DerriereOeil(DRAW2.x, DRAW2.y, DRAW2.z, pv._ArkRayon))
                if devant then pv:SetupBones() end
                render.SetColorModulation(1, 1, 1)
                render.SetBlend(1)
                if devant then pv:DrawModel() end
            end
        else

            local mat = GetMat(it.itemID)
            if mat and not mat:IsError() then
                render.SetMaterial(mat)
                render.DrawSprite(drawPos, 26, 26, COL_SPRITE)
            end
        end

        -- Etiquette de pres : deleguee a ARK_LABEL3D. On se contente d'inscrire
        -- le candidat ici, ou la distance vient d'etre calculee — la boucle
        -- balaie deja TOUS les items, en refaire une seconde pour le texte
        -- doublerait le cout pour rien.
        local qty = it.qty or 1
        if labelReady and d2 <= LABEL_RANGE_SQR then
            nNear = nNear + 1
            local e = NEAR[nNear]
            if not e then
                e = { pos = Vector(0, 0, 0), opts = {} }
                NEAR[nNear] = e
            end
            e.id = id
            e.itemID = it.itemID
            e.pos.x, e.pos.y, e.pos.z = drawPos.x, drawPos.y, drawPos.z + (it._ArkTop or 18)
            e.dist = math.sqrt(d2)
            e.cfg = cfg
            e.qty = qty

        elseif qty > 1 then
            -- Hors portee de l'etiquette : on garde le compteur nu, qui reste
            -- lisible jusqu'au cull du modele. Sans lui on ne repererait plus
            -- ses propres tas de loin.
            QTY_OFF.z = it._ArkTop or 18
            QTY_POS:Set(drawPos)
            QTY_POS:Add(QTY_OFF)
            if DerriereOeil(QTY_POS.x, QTY_POS.y, QTY_POS.z, MARGE_COMPTEUR) then
                -- Dans le dos : rien ne se dessine. On laisse la police et la couleur
                -- de texte comme le dessin les aurait laissees.
                surface.SetFont("DermaLarge")
                surface.SetTextColor(COL_QTY.r, COL_QTY.g, COL_QTY.b, COL_QTY.a)
            else
                local versJoueur = lp:GetPos()
                versJoueur:Sub(QTY_POS)
                QTY_ANG:SetUnpacked(0, versJoueur:Angle().y - 90, 90)
                if it._ArkQtyN ~= qty then it._ArkQtyN, it._ArkQtyTxt = qty, "x" .. qty end
                cam.Start3D2D(QTY_POS, QTY_ANG, 0.1)
                    draw.SimpleTextOutlined(it._ArkQtyTxt, "DermaLarge", 0, 0, COL_QTY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, COL_QTY_CONTOUR)
                cam.End3D2D()
            end
        end
end

hook.Add("PreDrawEffects", "Ark_Img_MainDraw", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    nNear = 0
    if next(ITEMS) == nil then return end
    local t = CurTime()
    local eyePos = EyePos()
    OEIL_X, OEIL_Y, OEIL_Z = eyePos.x, eyePos.y, eyePos.z
    local av = EyeVector()
    AV_X, AV_Y, AV_Z = av.x, av.y, av.z
    local labelReady = ARK_LABEL3D ~= nil
    DECAL_FLOTTE.z = 35 + math.sin(t * 2) * 6

    if SolRapide() then
        if solRev ~= Ark_Img_CL.rev or eyePos:DistToSqr(solRef) > SOL_MARGE_SQR then
            -- Liste a refaire : la boucle complete d'avant, qui retient au
            -- passage les objets proches.
            solRef:Set(eyePos)
            solRev = Ark_Img_CL.rev
            local n = 0
            for id, it in pairs(ITEMS) do
                if eyePos:DistToSqr(it.pos) <= SOL_RAYON_SQR then
                    n = n + 1
                    solIds[n], solIts[n] = id, it
                end
                TraiterObjet(id, it, eyePos, labelReady, lp)
            end
            for i = nSol, n + 1, -1 do
                solIds[i], solIts[i] = nil, nil
            end
            nSol = n
        else
            for i = 1, nSol do
                TraiterObjet(solIds[i], solIts[i], eyePos, labelReady, lp)
            end
        end
    else
        for id, it in pairs(ITEMS) do
            TraiterObjet(id, it, eyePos, labelReady, lp)
        end
    end

    -- Les slots au-dela de nNear sont volontairement CONSERVES : c'est ce qui
    -- rend la liste sans allocation. Les tronquer forcerait a recreer une table
    -- des que le compte remonte, a chaque frame ou l'on marche entre deux tas.
end)

local _imgUseNextPickup = 0
local _IMG_USE_COOLDOWN = 0.3

-- Quel tas la touche ramasserait-elle MAINTENANT ? Extrait du KeyPress pour
-- que l'etiquette et l'action lisent exactement le meme predicat : sinon le
-- badge "E" se poserait sur un objet et un autre partirait dans le sac.
--
-- Le predicat est inchange : le plus proche des PIEDS sous USEDIST. Il doit le
-- rester tant que ark_img_sv.lua ne change pas, car le serveur revalide la
-- meme regle et rejette en SILENCE ce qui ne la respecte pas.
local function ResolveGroundTarget(ply)
    local p = ply:GetPos()
    local targetId, best = nil, USEDIST * USEDIST
    for id, it in pairs(ITEMS) do
        local d = p:DistToSqr(it.pos)
        if d < best then
            best, targetId = d, id
        end
    end
    return targetId
end

-- Meme predicat, cherche dans la liste des objets proches (voir « OBJETS
-- PROCHES ») au lieu de toute la carte, quand c'est sur : liste a jour de
-- ITEMS et boule de ramassage (USEDIST autour des pieds) entierement dans la
-- boule de la liste. Les candidats y sont dans le meme ordre relatif que dans
-- pairs(ITEMS) : a egalite, le meme objet l'emporte. Sinon, l'ancienne recherche.
local function ResolveGroundTargetProche(ply)
    if not SolRapide() or solRev ~= Ark_Img_CL.rev then
        return ResolveGroundTarget(ply)
    end
    local p = ply:GetPos()
    if math.sqrt(p:DistToSqr(solRef)) + USEDIST + 1 > SOL_RAYON then
        return ResolveGroundTarget(ply)
    end
    local targetId, best = nil, USEDIST * USEDIST
    for i = 1, nSol do
        local d = p:DistToSqr(solIts[i].pos)
        if d < best then
            best, targetId = d, solIds[i]
        end
    end
    return targetId
end

-- ─── Etiquettes des objets au sol ──────────────────────────────────────────
--
-- On ne dessine rien ici : on declare des candidats. C'est ARK_LABEL3D qui
-- tranche laquelle porte l'invite "E", parce que lui seul voit les candidats
-- de TOUTES les couches (un coffre vise l'emporte sur un objet au sol).
--
-- Enregistrement differe a InitPostEntity : premier moment ou la bibliotheque
-- est garantie chargee, quel que soit l'ordre des addons.
--- EN DOUBLE FILET, comme les places d'academie et les lits d'hopital. Le hook
--- ne part QU'UNE FOIS, a l'entree en jeu : un rechargement a chaud du fichier,
--- apres coup, ne le rejouerait pas et la couche disparaitrait pour le reste de
--- la session. `Register` REMPLACE une couche de meme nom, donc l'appel
--- immediat ne coute rien.
local function Inscrire()
    if not ARK_LABEL3D then return end

    ARK_LABEL3D.Register("ark_img", 200, function(add, lp)
        if nNear == 0 then return end

        local cible = ResolveGroundTargetProche(lp)

        for i = 1, nNear do
            local e = NEAR[i]
            local cfg = e.cfg
            local o = e.opts

            o.id = "img:" .. e.id
            o.portee = LABEL_RANGE

            -- Un parchemin annonce le RANG de sa technique, pas sa rarete : la
            -- config force TOUS les rouleaux a "legendaire", ce qui afficherait
            -- "Legendaire" au-dessus d'un rouleau de rang E.
            local jutsu = cfg.scroll and cfg.scroll_jutsu
                and SUB_JUTSU_TREE and SUB_JUTSU_TREE[cfg.scroll_jutsu]

            if jutsu then
                o.titre = jutsu.name or cfg.name or ""
                local rang = jutsu.rank
                o.sous = (rang and rang ~= "") and ("Rang " .. rang) or nil
                o.colSous = nil
            else
                o.titre = cfg.name or ""
                o.sous = ARK_GetRarityLabel and ARK_GetRarityLabel(e.itemID) or nil
                o.colSous = ARK_GetRarityColor and ARK_GetRarityColor(e.itemID) or nil
            end

            if e.qty > 1 then
                o.titre = o.titre .. "  ×" .. e.qty
            end

            -- L'invite ne se pose que sur le tas que la touche prendrait
            -- vraiment : trois objets au sol donnaient trois "E" et plus aucun
            -- moyen de savoir lequel repondait.
            if e.id == cible then
                o.touche = "E"
                o.verbe = "Ramasser"
            else
                o.touche = nil
                o.verbe = nil
            end

            add(e.pos, e.dist, o)
        end
    end)
end

hook.Add("InitPostEntity", "Ark_Img_Label3D", Inscrire)
if ARK_LABEL3D then Inscrire() end

hook.Add("KeyPress", "Ark_Img_Use", function(ply, key)
    if ply ~= LocalPlayer() or key ~= IN_USE then return end
    if CurTime() < _imgUseNextPickup then return end

    local targetId = ResolveGroundTarget(ply)
    if targetId then
        _imgUseNextPickup = CurTime() + _IMG_USE_COOLDOWN
        net.Start("Ark_Img_Use")
        net.WriteUInt(targetId, 32)
        net.SendToServer()
    end
end)

Ark_Img_CL.playerMasks = Ark_Img_CL.playerMasks or {}
local playerMasks = Ark_Img_CL.playerMasks

-- Caches par joueur : index du bone tete (invalide au changement de model,
-- sentinelle false si absent) + offsets perso resolus (invalides quand les
-- offsets re-syncent via ARK_AccOffsetsRev). Evite LookupBone(string) +
-- SteamID64() + resolution de table par joueur masque par frame.
local maskBoneCache = {}
local maskOffsetCache = {}

hook.Add("EntityRemoved", "ArkInventory_MaskCachePurge", function(ent)
    maskBoneCache[ent] = nil
    maskOffsetCache[ent] = nil
end)

-- Placement de BASE d'un masque (boutique / NPC) : identique au système
-- historique (os Head1 + avancée/latéral fixes + rotations 90/180/90).
-- Source de vérité UNIQUE, partagée par le renderer ET l'éditeur gizmo
-- (ArkMask_OpenOffsetEditor) pour que l'ancre d'édition colle pile au rendu.
-- La plupart des masques sont modeles face a -Y. Celui-ci regarde +X : un quart
-- de tour le remet de face, dans le monde comme dans l'apercu de l'inventaire.
local MASQUE_QUART_DE_TOUR = {
    ["models/arkaia/slayn/966/mask_medic_custom.mdl"] = -90,
}

function ARK_MaskBaseTransform(ply, maskModel)
    if not IsValid(ply) then return end
    local mdl = ply:GetModel()
    local c = maskBoneCache[ply]
    if not c or c.mdl ~= mdl then
        c = { mdl = mdl }
        maskBoneCache[ply] = c
    end
    -- Un os introuvable se retente au quart de seconde au lieu d'etre grave
    -- jusqu'au changement de modele : le premier LookupBone tombe souvent
    -- avant que le modele soit charge chez ce client (voir ArkHatBone).
    if c.idx == nil or (c.idx == false and RealTime() >= (c.retry or 0)) then
        local idx = ply:LookupBone("ValveBiped.Bip01_Head1")
        if idx == nil then
            c.idx, c.retry = false, RealTime() + 0.25
        else
            c.idx, c.retry = idx, nil
        end
    end
    local bone = c.idx
    if bone == false then return end

    -- GetBoneMatrix, et non GetBonePosition : celle-ci peut rendre la pose du
    -- tick precedent, et le masque trainait derriere la tete a la course. Meme
    -- lecture que les accessoires (cl_accessories.lua, Ark_GetAccessoryBonePosAng),
    -- repli SetupBones compris : un squelette pas encore monte (joueur assis,
    -- modele d'apercu pas encore dessine) rend nil, on le monte une fois par image.
    local matrice = ply:GetBoneMatrix(bone)
    if not matrice then
        local image = FrameNumber()
        if ply._ArkMaskSetupFrame ~= image then
            ply:SetupBones()
            ply._ArkMaskSetupFrame = image
        end
        matrice = ply:GetBoneMatrix(bone)
    end
    if not matrice then return end
    local pos, ang = matrice:GetTranslation(), matrice:GetAngles()
    if not pos or not ang then return end

    -- Appele a chaque draw de chaque joueur masque : on mute en place le
    -- Vector et l'Angle FRAIS rendus par la matrice (personne d'autre ne
    -- les tient ; le gizmo copie ce qu'il conserve) au lieu d'allouer une
    -- dizaine de temporaires par appel. Les trois axes sont pris sur l'angle
    -- d'origine, et les rotations se font AVANT de scaler forward/right :
    -- RotateAroundAxis suppose un axe unitaire.
    local forward = ang:Forward()
    local right   = ang:Right()
    local up      = ang:Up()

    ang:RotateAroundAxis(right, 90)
    ang:RotateAroundAxis(up, 180)
    ang:RotateAroundAxis(forward, 90)

    forward:Mul(3)
    pos:Add(forward)
    right:Mul(3.5)
    pos:Add(right)

    local quart = maskModel and MASQUE_QUART_DE_TOUR[maskModel]
    if quart then ang:RotateAroundAxis(ang:Up(), quart) end

    return pos, ang
end

hook.Remove("PlayerDisconnected", "ArkInventory_CleanPlayerMask")
hook.Add("EntityRemoved", "ArkInventory_CleanPlayerMask", function(ply)
    if IsValid(playerMasks[ply]) then
        playerMasks[ply]:Remove()
    end
    playerMasks[ply] = nil
end)

-- Une fois par vue : les passages suivants du meme joueur dans la meme vue
-- (translucide...) retomberaient sur les memes pixels (cl_ark_dessin_joueur.lua).
local _vuMasques = setmetatable({}, {__mode = "k"})
hook.Add("PostPlayerDraw", "ArkInventory_DrawMask", function(ply, flags)
    -- Reflet de l'eau : ce passage ne montre que les jambes du joueur, ce qui
    -- se dessine ici est au-dessus de la surface (cl_ark_refraction_legere.lua).
    if ARK_PasseRefraction then return end
    if ARK_UneFoisParVue and ARK_UneFoisParVue(_vuMasques, ply, flags) then return end

    if not IsValid(ply) then return end
    -- Sans masque ni modele a retirer (presque tous les joueurs), rien a faire : on sort avant les tests de vie, de
    -- staff, de NoDraw et de distance, qui ne pouvaient mener qu'a la meme sortie (06/12/2026). Un modele encore en
    -- table suit le chemin complet ci-dessous, comme avant.
    local maskModel = ply:GetNWString("ArkMaskModel", "")
    if maskModel == "" and playerMasks[ply] == nil then return end

    -- Corps de remplacement (cadavre, monture, clone : ARK_DessinerVisageCouvert, ark_core) : le vrai joueur est mort
    -- ou cache, le masque se dessine sur le corps qu'on voit.
    local surCorps = ARK_SUR_REMPLACANT ~= nil
    if not surCorps and not ply:Alive() then return end
    if ply:GetNWBool("ARK_InStaffMode", false) or (not surCorps and ply:GetNoDraw()) then return end

    -- Un masque n'est pas une decoration : dessine aussi loin que le corps, dans tous les modes
    -- (ARK_PorteCulled, ark_accessories ; jamais ARK_CosmeticCulled).
    if ARK_PorteCulled and ARK_PorteCulled(ply) then return end

    local currentEnt = playerMasks[ply]

    if (maskModel == "") and IsValid(currentEnt) then
        currentEnt:Remove()
        playerMasks[ply] = nil
        return
    end

    if maskModel == "" then return end

    if not IsValid(currentEnt) or currentEnt:GetModel() ~= maskModel then
        if IsValid(currentEnt) then currentEnt:Remove() end
        playerMasks[ply] = ClientsideModel(maskModel, RENDERGROUP_OPAQUE)
        if not IsValid(playerMasks[ply]) then return end
        playerMasks[ply]:SetNoDraw(true)
    end

    local ent = playerMasks[ply]

    -- ancre = placement de base historique
    local basePos, baseAng = ARK_MaskBaseTransform(ply, maskModel)
    if not basePos then return end

    -- delta d'offset éditable, PERSO uniquement (par personnage) + preview live.
    -- Sémantique ADDITIVE par-dessus la base : pas de perso -> delta nul ->
    -- placement historique strictement inchangé. JAMAIS le global d'un autre
    -- joueur : un perso sans position garde le placement neutre par défaut.
    local dPos, dAng, dScale

    local e = ArkAccessoryOffsetEditing
    if e and e.modelPath == maskModel and ply == LocalPlayer() then
        -- preview live de l'editeur : bypass total du cache
        dPos   = Vector(e.pos.x or 0, e.pos.y or 0, e.pos.z or 0)
        dAng   = Angle(e.ang.p or 0, e.ang.w or 0, e.ang.r or 0)
        dScale = Vector(e.scale.x or 1, e.scale.y or 1, e.scale.z or 1)
    else
        -- resolution cachee par (joueur, model), invalidee quand les offsets
        -- re-syncent (ARK_AccOffsetsRev bumpe par les receivers d'offsets).
        local rev = ARK_AccOffsetsRev or 0
        local bodyScale = ply:GetModelScale()
        local oc = maskOffsetCache[ply]
        if not oc or oc.model ~= maskModel or oc.rev ~= rev or oc.bodyScale ~= bodyScale then
            oc = { model = maskModel, rev = rev, bodyScale = bodyScale }
            local sid = ply.ArkSID64
            if not sid then sid = ply:SteamID64() if sid ~= "0" then ply.ArkSID64 = sid end end   -- un "0" (joueur pas encore authentifie) n'est pas garde : on relit au prochain appel
            local po = ArkAccessoryOffsets and ArkAccessoryOffsets.PlayerOffsets
                and ArkAccessoryOffsets.PlayerOffsets[sid]
            local perso = po and po[maskModel]
            if not perso and ArkAccessoryOffsets and ArkAccessoryOffsets.GetMaskDefault then
                perso = ArkAccessoryOffsets:GetMaskDefault(maskModel, ply)
            end
            if perso then
                if perso.pos   then oc.dPos   = Vector(perso.pos.x or 0, perso.pos.y or 0, perso.pos.z or 0) end
                if perso.ang   then oc.dAng   = Angle(perso.ang.p or 0, perso.ang.w or 0, perso.ang.r or 0) end
                if perso.scale then oc.dScale = Vector(perso.scale.x or 1, perso.scale.y or 1, perso.scale.z or 1) end
            end
            maskOffsetCache[ply] = oc
        end
        dPos, dAng, dScale = oc.dPos, oc.dAng, oc.dScale
    end

    dPos = dPos or vector_origin
    dAng = dAng or angle_zero

    -- composition fru (identique à ComputeItemTransform du gizmo).
    -- Cas courant (aucun offset perso) : delta nul, le resultat EST la base,
    -- on ne compose rien. Sinon basePos/baseAng sont frais (voir
    -- ARK_MaskBaseTransform) : on les mute en place, la position d'abord
    -- (elle lit les axes de l'angle NON tourne), les rotations ensuite avec
    -- l'axe repris a chaque etape sur l'angle deja tourne, comme avant.
    local finalPos, finalAng
    if dPos == vector_origin and dAng == angle_zero then
        finalPos, finalAng = basePos, baseAng
    else
        finalPos = basePos
        local ax = baseAng:Forward()
        ax:Mul(dPos.x)
        finalPos:Add(ax)
        ax = baseAng:Right()
        ax:Mul(dPos.y)
        finalPos:Add(ax)
        ax = baseAng:Up()
        ax:Mul(dPos.z)
        finalPos:Add(ax)

        finalAng = baseAng
        finalAng:RotateAroundAxis(finalAng:Up(),      dAng.y)
        finalAng:RotateAroundAxis(finalAng:Right(),   dAng.p)
        finalAng:RotateAroundAxis(finalAng:Forward(), dAng.r)
    end

    ent:SetPos(finalPos)
    ent:SetAngles(finalAng)

    -- Matrice de scale posee uniquement quand la valeur CHANGE (Matrix()
    -- fraiche par entite — EnableMatrix peut REFERENCER la VMatrix, jamais
    -- de scratch partage/mute).
    if dScale and (dScale.x ~= 1 or dScale.y ~= 1 or dScale.z ~= 1) then
        if ent._ArkMaskSX ~= dScale.x or ent._ArkMaskSY ~= dScale.y or ent._ArkMaskSZ ~= dScale.z then
            local m = Matrix()
            m:Scale(dScale)
            ent:EnableMatrix("RenderMultiply", m)
            ent._ArkMaskSX, ent._ArkMaskSY, ent._ArkMaskSZ = dScale.x, dScale.y, dScale.z
        end
    elseif ent._ArkMaskSX then
        ent:DisableMatrix("RenderMultiply")
        ent._ArkMaskSX, ent._ArkMaskSY, ent._ArkMaskSZ = nil, nil, nil
    end

    ent:SetupBones()
    ent:DrawModel()
end)

