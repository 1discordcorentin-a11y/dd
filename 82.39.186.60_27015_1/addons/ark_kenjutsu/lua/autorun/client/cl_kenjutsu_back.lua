-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/client/cl_kenjutsu_back.lua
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

local DEFAULT_BACK_POS = Vector(-7, 38, -30)
local DEFAULT_BACK_ANG = Angle(20, 170, 20)
-- La seconde piece pendant qu'on la regle : ecrite en place, rien d'alloue par image.
local EDIT_POS2, EDIT_ANG2 = Vector(0, 0, 0), Angle(0, 0, 0)

ARK_KenjutsuBackModels = ARK_KenjutsuBackModels or {}
local backModels = ARK_KenjutsuBackModels

local function RemoveBackModel(ply)
    local t = backModels[ply]
    if t then
        for _, data in ipairs(t) do
            if IsValid(data.mdl) then data.mdl:Remove() end
        end
    end
    backModels[ply] = nil
end

local function RecomputeBackModel(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:Alive() then
        RemoveBackModel(ply)
        return
    end

    local itemID = ply:GetNWString("ArkMainItem", "")
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    if itemID == "" or not cfg or not cfg.isSword or not cfg.backModel then
        RemoveBackModel(ply)
        return
    end

    if ply:GetNWBool("ARK_InStaffMode", false) then
        RemoveBackModel(ply)
        return
    end

    local classicSwap=cfg and ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.ClassicClass(cfg.swordSWEP) and ply:GetNWFloat("ArkClassicSwordSwapAt",0) or 0
    -- Garder le modèle pendant la transition ; le rendu tranche à la frame
    -- exacte, sans attendre le prochain poll de 0,2 seconde.
    if ply:GetNWBool("InKenjutsu", false) and classicSwap<=0 then
        RemoveBackModel(ply)
        return
    end

    local isSamehadaItem = itemID == "samehada_1" or (cfg and cfg.swordSWEP == "ark_swep_samehada")
    if ply:GetNWBool("HoshigakiMeta_Active", false) and isSamehadaItem then
        RemoveBackModel(ply)
        return
    end

    local skinOverride = nil
    if ArkKatanaSkins and ArkKatanaSkins:PorteDesSkins(itemID) then
        local skinModel = ply:GetNWString("Ark_KatanaSkinModel", "")
        if skinModel ~= "" then
            skinOverride = skinModel
        end
    end

    -- DEUX LAMES DANS LE DOS. Un joueur du Kenjutsu Expert (voie ouverte,
    -- katana de forge) range deux katanas : le second est le meme modele, pose
    -- en miroir du premier de l'autre cote du dos (voir le dessin).
    local X = ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.Expert
    local deuxLames = not cfg.backModel2 and X ~= nil and X.DeuxLamesEquipees ~= nil
        and X.DeuxLamesEquipees(ply) == true

    local cur = backModels[ply]
    local skinData = skinOverride and ArkKatanaSkins:GetByBoutiqueId(ply:GetNWString('Ark_KatanaSkinID', ''))
    local skinIndex = skinData and skinData.skin or 0
    local skinKey = itemID .. "|" .. (skinOverride or "") .. '|' .. skinIndex .. (deuxLames and "|2" or "")
    if not cur or cur.item ~= skinKey then
        RemoveBackModel(ply)

        -- Le skin resolu est fige ici avec le modele : la cle `item` contient
        -- deja le modele de skin, donc un changement de skin recree cette
        -- table au tick suivant (0,2 s, meme latence que le modele lui-meme).
        -- Le rendu n'a plus a relire Ark_KatanaSkinModel a chaque frame.
        local backModelPath = skinOverride or cfg.backModel
        backModels[ply] = {
            item     = skinKey,
            itemID   = itemID,
            skinData = skinOverride and ArkKatanaSkins:GetByModel(skinOverride) or nil,
            modele   = backModelPath,      -- ce qui est au dos : reconnu en main par son modele (ARK_KenjutsuMemeLame)
        }

        local mdl1 = ClientsideModel(backModelPath, RENDERGROUP_OPAQUE)
        if IsValid(mdl1) then
            mdl1:SetNoDraw(true)
            mdl1:SetSkin(skinIndex)
            if cfg.backScale then mdl1:SetModelScale(cfg.backScale, 0) end
            table.insert(backModels[ply], { mdl = mdl1, isSecondary = false })
        end

        if deuxLames then
            local mdlMiroir = ClientsideModel(backModelPath, RENDERGROUP_OPAQUE)
            if IsValid(mdlMiroir) then
                mdlMiroir:SetNoDraw(true)
                mdlMiroir:SetSkin(skinIndex)
                if cfg.backScale then mdlMiroir:SetModelScale(cfg.backScale, 0) end
                table.insert(backModels[ply], { mdl = mdlMiroir, isSecondary = false, miroir = true })
            end
        end

        if cfg.backModel2 then
            local mdl2 = ClientsideModel(cfg.backModel2, RENDERGROUP_OPAQUE)
            if IsValid(mdl2) then
                mdl2:SetNoDraw(true)
                if cfg.backScale then mdl2:SetModelScale(cfg.backScale, 0) end
                table.insert(backModels[ply], { mdl = mdl2, isSecondary = true })
            end
        end
    end
end

-- UNE LAME N'A QU'UNE PLACE (retours 4 du 16/11/2026, « encore deux lames sur un joueur qui n'en a qu'une »).
--
-- Le dos ne se cachait que si l'arme en main avait EXACTEMENT la classe `swordSWEP` de l'objet du dos. Une meme lame
-- peut etre tenue sous une autre classe : une technique qui la tend sous une classe a elle (Danse de la Clematite :
-- ark_swep_kaguya_colonne, classe dediee pour l'equilibrer a part, meme modele que l'objet), ou une arme dont le
-- modele EST celui du dos (skin de katana, lame de technique taillee sur l'objet). On la reconnait donc :
--   1. par la classe de l'objet (swordSWEP), comme avant ;
--   2. par la famille : classes declarees ici comme la meme lame que l'objet ;
--   3. par le modele : l'arme tenue dessine le modele qui serait au dos.
-- Tout le reste (canne a peche, poings, arme d'une technique au modele different, lame d'un autre objet) n'est PAS la
-- lame du dos : l'objet equipe reste range au dos. L'art de combat n'y change rien : la case de l'arme accepte une
-- epee sans l'art Kenjutsu (ark_inventory, PeutAccueillir), et la degainer aussi (ARK_EnsureKenjutsuActive).
ARK_KenjutsuFamillesLames = ARK_KenjutsuFamillesLames or {}
ARK_KenjutsuFamillesLames.ark_swep_kaguya_colonne = "ark_swep_kaguya_sword"
local FAMILLES = ARK_KenjutsuFamillesLames

--- L'arme `w` est-elle la lame de cet objet (cfg, modele dessine au dos) ? Rend la raison ("classe", "famille",
--- "modele") ou nil. Lu a chaque image du dessin du dos : rien d'alloue, deux appels C au plus.
function ARK_KenjutsuMemeLame(w, cfg, modeleDos)
    if not cfg or not IsValid(w) then return nil end
    local c, s = w:GetClass(), cfg.swordSWEP
    if s then
        if c == s then return "classe" end
        if (FAMILLES[c] or c) == (FAMILLES[s] or s) then return "famille" end
    end
    local m = w:GetModel()
    if m and m ~= "" and (m == modeleDos or m == cfg.backModel or m == cfg.model) then return "modele" end
    return nil
end

hook.Add("PlayerSpawn", "ARK_Kenjutsu_BackModel_Spawn", function(ply)
    timer.Simple(0.5, function() RecomputeBackModel(ply) end)
end)

timer.Create("ARK_Kenjutsu_BackModelTick", 0.2, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        RecomputeBackModel(ply)
    end
end)

-- Scratchs du rendu dos : SetPos/SetAngles COPIENT la valeur, donc une seule
-- paire suffit pour toutes les lames de tous les porteurs (OPTIMISATION §2 :
-- pas de Vector()/Angle() par frame). Jamais partagees avec un autre effet.
local SCR_POS = Vector(0, 0, 0)
local SCR_ANG = Angle(0, 0, 0)

-- Une fois par vue : les passages suivants du meme joueur dans la meme vue
-- (translucide...) retomberaient sur les memes pixels (cl_ark_dessin_joueur.lua).
-- 09/12/2026 (FPS des armes portees) : coupe-circuit replique ark_armes_portees_rapide, relu chaque seconde. Allume :
-- chez un porteur, les champs du joueur sont lus dans sa table (une fois). Ses methodes et celles du modele au dos
-- passent par l'objet, comme avant : la meta Player n'herite pas de la meta Entity (KEN1c, meme jour : PLAYER.GetModel
-- valait nil). La marque de vue reste avant tout test, comme avant.
local cvArmesRapide = GetConVar("ark_armes_portees_rapide")
    or CreateConVar("ark_armes_portees_rapide", "1", FCVAR_REPLICATED, "", 0, 1)
local rapideArmes = cvArmesRapide:GetBool()
timer.Create("ARK_Kenjutsu_DosRapide", 1, 0, function() rapideArmes = cvArmesRapide:GetBool() end)
local ENTITE_DOS = FindMetaTable("Entity")
local GetTableDos = ENTITE_DOS.GetTable

local _vuArmesDos = setmetatable({}, {__mode = "k"})
hook.Add("PostPlayerDraw", "ARK_Kenjutsu_DrawBackModel", function(ply, flags)
    -- Reflet de l'eau : ce passage ne montre que les jambes du joueur, ce qui
    -- se dessine ici est au-dessus de la surface (cl_ark_refraction_legere.lua).
    if ARK_PasseRefraction then return end
    if ARK_UneFoisParVue and ARK_UneFoisParVue(_vuArmesDos, ply, flags) then return end
    -- Le lookup de table d'abord : la grande majorite des joueurs rendus ne
    -- portent rien dans le dos et sortent ici sans payer les deux appels C.
    local t = backModels[ply]
    if not t then return end
    -- pm : le joueur lui-meme (ses methodes par son __index : la meta Player n'herite PAS de la meta Entity, player.lua
    -- les cherche dans l'une puis dans l'autre) ; pt : ses champs, lus dans sa table. Coupe-circuit a 0 : le joueur.
    local pm, pt = ply, ply
    if rapideArmes then
        local tb = GetTableDos(ply)
        if tb then pt = tb end
    end
    -- Le mode staff retire deja le modele dans RecomputeBackModel (poll 0,2 s) ;
    -- ce test n'est que la fermeture immediate.
    if pm.GetNWBool(ply, "ARK_InStaffMode", false) or pm.GetNoDraw(ply) then return end

    -- Une arme n'est pas une decoration : dessinee aussi loin que le corps, dans tous les modes (ARK_PorteCulled,
    -- ark_accessories ; jamais ARK_CosmeticCulled), comme la Chastiefol et le Miroir. Purement rendu : la
    -- creation/suppression des modeles vit dans le timer 0.2s, aucune desync possible.
    if ARK_PorteCulled and ARK_PorteCulled(ply) then return end

    -- Cache d'index de bone guardé par le modèle (henge/usurpation) : évite le
    -- LookupBone(string) par porteur d'arme par frame.
    local model = pm.GetModel(ply)
    if pt._ArkBackBoneModel ~= model then
        pt._ArkBackBone = pm.LookupBone(ply, "ValveBiped.Bip01_Spine2") or pm.LookupBone(ply, "ValveBiped.Bip01_Spine")
        pt._ArkBackBoneModel = model
    end
    local bone = pt._ArkBackBone
    if not bone then return end

    -- GetBoneMatrix (et non GetBonePosition) : transforme courante de la frame,
    -- sans jitter ni valeur stale. En PostPlayerDraw les os sont deja prepares
    -- par le rendu du joueur (meme approche que le renderer accessoire). Colle
    -- le katana/epee au dos de maniere fluide.
    local matrix = pm.GetBoneMatrix(ply, bone)
    if not matrix then return end

    local pos = matrix:GetTranslation()
    local ang = matrix:GetAngles()

    local cfg = ArkItemConfig[t.itemID]
    if not cfg then return end
    -- UNE SEULE LAME A L'ECRAN (retours 3 du 16/11/2026, « Kubikiribocho en double ») : l'arme de cet objet EN MAIN ne
    -- se dessine pas aussi au dos. Le dos ne suivait que InKenjutsu ; une lame tenue sans lui (nouveau combat, corps
    -- masque un instant, technique qui la tend) restait dessinee aux deux places. Seule exception : la bascule du
    -- classique, ou la lame est encore (ou deja) au dos pendant le geste.
    local swap = pm.GetNWFloat(ply, "ArkClassicSwordSwapAt", 0)
    local drawing = pm.GetNWBool(ply, "ArkClassicSwordDrawing", true)
    local basculeAuDos = swap > 0 and ((drawing and CurTime() < swap) or (not drawing and CurTime() >= swap))
    -- Retours 4 : la meme lame est reconnue aussi par sa famille et par son modele (ARK_KenjutsuMemeLame).
    if not basculeAuDos and ARK_KenjutsuMemeLame(pm.GetActiveWeapon(ply), cfg, t.modele) then return end
    if ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.ClassicClass(cfg.swordSWEP) and pm.GetNWBool(ply, "InKenjutsu",false) then
        if swap<=0 or not basculeAuDos then return end
    end
    -- corps masque par le proxy du nouveau combat (prechauffe : dessine sans couleur) : rien au dos non plus
    if pt.Ark_Toshi_Invisible then return end

    -- LA SECONDE LAME DU DOS PEUT AVOIR SON PROPRE REGLAGE (cle `back2`).
    --
    -- Sans lui, elle n'etait QUE le miroir de la premiere (z, tangage et roulis
    -- inverses) : impossible de la deplacer, puisque bouger la premiere
    -- emmenait la seconde avec elle. Regle, on POSE la valeur telle quelle et
    -- on ne miroite plus rien. Absent, le miroir d'avant reste mot pour mot.
    local back2 = nil
    -- KEN3 (09/12/2026) : back2 ne sert qu'a la lame miroir d'un port double ; sans elle, on ne la construit pas.
    local besoinBack2 = true
    if rapideArmes then
        besoinBack2 = false
        for i = 1, #t do if t[i].miroir then besoinBack2 = true break end end
    end
    if besoinBack2 and ArkKatanaSkins and ArkKatanaSkins:PorteDesSkins(t.itemID) then
        if ArkKatanaEditing and ply == LocalPlayer() then
            back2 = ArkKatanaEditing.back2
        else
            local sid = pt.ArkSID64
            if not sid then sid = pm.SteamID64(ply); if sid ~= "0" then pt.ArkSID64 = sid end end   -- un "0" (joueur pas encore authentifie) n'est pas garde : on relit au prochain appel
            local po = sid and ArkKatanaSkins.PlayerOffsets and ArkKatanaSkins.PlayerOffsets[sid]
            local entry = po and (po[ArkKatanaSkins:GetModelKey(t.skinData)] or po._legacy)
            back2 = entry and entry.back2
        end
        -- Aucun reglage perso : le DEFAUT de la seconde lame, pose tel quel.
        -- C'est une vraie place reglee a l'oeil ; le miroir calcule plus bas ne
        -- sert plus que si ce defaut manque.
        if not back2 and ArkKatanaSkins.GetBack2Offsets then
            local p2, a2 = ArkKatanaSkins:GetBack2Offsets(t.skinData)
            if p2 and a2 then
                back2 = { x = p2.x, y = p2.y, z = p2.z, p = a2.p, w = a2.y, r = a2.r,
                    s = ArkKatanaSkins.GetReferenceScale and ArkKatanaSkins:GetReferenceScale(t.skinData, "back2") or 1 }
            end
        end
    end

    -- Position/angle/taille reglees : les accesseurs combines rendent des
    -- Vector/Angle memorises et PARTAGES (un seul arbitrage, un seul SteamID64,
    -- zero allocation). On les lit, on ne les mute jamais.
    local skinBackPos, skinBackAng, skinBackScale = nil, nil, nil
    if ArkKatanaSkins and ArkKatanaSkins:PorteDesSkins(t.itemID) then
        local skinData = t.skinData

        if ArkKatanaEditing and ply == LocalPlayer() then
            local b = ArkKatanaEditing.back
            skinBackPos = Vector(b.x or 0, b.y or 0, b.z or 0)
            skinBackAng = Angle(b.p or 0, b.w or 0, b.r or 0)
            skinBackScale = tonumber(b.s) or 1
        elseif ArkKatanaSkins.GetEffectiveBack then
            skinBackPos, skinBackAng, skinBackScale = ArkKatanaSkins:GetEffectiveBack(ply, skinData)
        else
            skinBackPos, skinBackAng = ArkKatanaSkins:GetEffectiveBackOffsets(ply, skinData)
            skinBackScale = ArkKatanaSkins.GetEffectiveBackScale
                and ArkKatanaSkins:GetEffectiveBackScale(ply, skinData) or 1
        end
    elseif ArkSwordOffsets then

        if ArkSwordEditing and ArkSwordEditing.itemID == t.itemID and ply == LocalPlayer() then
            local b = ArkSwordEditing.back
            skinBackPos = Vector(b.x or 0, b.y or 0, b.z or 0)
            skinBackAng = Angle(b.p or 0, b.w or 0, b.r or 0)
            skinBackScale = tonumber(b.s) or 1

        elseif StaffSwordEditing and ply == LocalPlayer()
            and StaffSwordEditing.swepClass ~= nil
            and StaffSwordEditing.swepClass == ArkSwordOffsets:GetSwepClass(t.itemID) then
            local b = StaffSwordEditing.back
            skinBackPos = Vector(b.x or 0, b.y or 0, b.z or 0)
            skinBackAng = Angle(b.p or 0, b.w or 0, b.r or 0)
            skinBackScale = tonumber(b.s) or 1

        elseif ArkSwordOffsets.GetEffectiveBack then
            skinBackPos, skinBackAng, skinBackScale = ArkSwordOffsets:GetEffectiveBack(ply, t.itemID)
        else
            skinBackPos, skinBackAng = ArkSwordOffsets:GetEffectiveBackOffsets(ply, t.itemID)
            skinBackScale = ArkSwordOffsets.GetEffectiveBackScale
                and ArkSwordOffsets:GetEffectiveBackScale(ply, t.itemID) or 1
        end
    end

    -- Axes de l'os, une fois par porteur et non par lame : les deux lames d'un
    -- port double partent de la meme transforme.
    local f, r, u = ang:Forward(), ang:Right(), ang:Up()

    for _, data in ipairs(t) do
        if IsValid(data.mdl) then
            local mdlPos, mdlAng

            -- Taille reglee dans l'editeur (cle "s"), multipliee par l'echelle
            -- de config de l'objet. Rappele seulement quand la valeur change :
            -- SetModelScale recompose les bones du modele.
            --
            -- Appliquee AUX DEUX modeles : la seconde lame d'un port double ne
            -- recevait sa taille qu'a la creation et restait figee sur la
            -- config, donc les deux lames se desaccordaient des qu'on touchait
            -- la taille. Sans taille reglee (s absent = 1) le resultat est
            -- exactement celui d'avant.
            -- Compare a la derniere valeur POSEE et non a celle relue du
            -- moteur : GetModelScale rend un float32, l'egalite avec le double
            -- Lua echouait presque toujours et on recomposait les bones a
            -- chaque frame, pour chaque porteur visible.
            -- La seconde lame reglee porte SA taille ; sinon elle garde celle
            -- de la premiere, comme avant.
            local echelle = skinBackScale or 1
            if data.isSecondary and ArkBladeDefaults and ArkSwordOffsets and ArkSwordOffsets.GetEffectiveSource then
                local defaults = ArkBladeDefaults[cfg.backModel2]
                local source = ArkSwordOffsets:GetEffectiveSource(ply, t.itemID, "back2")
                if source and (source._arkDefault or (defaults and source == defaults.back2)) then echelle = source.s or 1 end
            end
            if data.miroir and back2 and tonumber(back2.s) then echelle = tonumber(back2.s) end
            local wantScale = (cfg.backScale or 1) * echelle
            -- mm/mt : le modele au dos lui-meme (modele client : sa resolution ne se prouve pas hors jeu)
            local mm, mt = data.mdl, data.mdl
            if mt._arkScaleApplied ~= wantScale then
                mm.SetModelScale(data.mdl, wantScale, 0)
                mt._arkScaleApplied = wantScale
            end

            if data.isSecondary == true then
                local pos2, ang2
                if ArkSwordOffsets then
                    if ArkSwordEditing and ArkSwordEditing.back2 and ArkSwordEditing.itemID == t.itemID and ply == LocalPlayer() then
                        local b = ArkSwordEditing.back2
                        EDIT_POS2:SetUnpacked(b.x or 0, b.y or 0, b.z or 0)
                        EDIT_ANG2:SetUnpacked(b.p or 0, b.w or 0, b.r or 0)
                        pos2, ang2 = EDIT_POS2, EDIT_ANG2
                    elseif ArkSwordOffsets.GetEffectiveBack2 then
                        pos2, ang2 = ArkSwordOffsets:GetEffectiveBack2(ply, t.itemID)
                    end
                end
                mdlPos = pos2 or cfg.backPos2 or DEFAULT_BACK_POS
                mdlAng = ang2 or cfg.backAng2 or DEFAULT_BACK_ANG
            else

                mdlPos = skinBackPos or cfg.backPos or DEFAULT_BACK_POS
                mdlAng = skinBackAng or cfg.backAng or DEFAULT_BACK_ANG
            end

            -- pos + Forward*x + Right*y + Up*z, en scalaires dans la scratch :
            -- memes maths que l'ancienne somme de Vector (l'axe y suit Right(),
            -- PAS LocalToWorld, qui prend l'axe oppose et mettrait en miroir
            -- les 92 reglages perso et 32 reglages globaux deja en base).
            local mx, my, mz = mdlPos.x, mdlPos.y, mdlPos.z
            local ap, ay, ar = mdlAng.p, mdlAng.y, mdlAng.r
            -- La seconde lame d'un port double : son propre reglage s'il
            -- existe, sinon le miroir du premier (z de l'os oppose, tangage et
            -- roulis aussi), exactement comme avant.
            if data.miroir then
                if back2 then
                    mx, my, mz = back2.x or mx, back2.y or my, back2.z or mz
                    ap, ay, ar = back2.p or ap, back2.w or ay, back2.r or ar
                else
                    mz, ap, ar = -mz, -ap, -ar
                end
            end
            SCR_POS:SetUnpacked(
                pos.x + f.x * mx + r.x * my + u.x * mz,
                pos.y + f.y * mx + r.y * my + u.y * mz,
                pos.z + f.z * mx + r.z * my + u.z * mz)

            -- Composition d'angles inchangee : lacet autour du Up de l'os (=u,
            -- pas encore tourne), puis tangage autour du Right DEJA tourne,
            -- puis roulis autour du Forward deux fois tourne.
            SCR_ANG:SetUnpacked(ang.p, ang.y, ang.r)
            SCR_ANG:RotateAroundAxis(u,                 ay)
            SCR_ANG:RotateAroundAxis(SCR_ANG:Right(),   ap)
            SCR_ANG:RotateAroundAxis(SCR_ANG:Forward(), ar)

            mm.SetPos(data.mdl, SCR_POS)
            mm.SetAngles(data.mdl, SCR_ANG)
            if t.skinData and ArkKatanaSkins then
                ArkKatanaSkins:DessinerPlace(data.mdl, t.skinData, data.miroir and "back2" or "back", ply)
            else
                mm.DrawModel(data.mdl)
            end
            pt.Ark_LameAuDosVue = FrameNumber()     -- diagnostic ark_toshi_diag_lames : dessinee au dos a cette image
        end
    end
end)

hook.Add("EntityRemoved", "ARK_Kenjutsu_BackModelCleanup", function(ent)
    if ent:IsPlayer() then
        RemoveBackModel(ent)
    end
end)

-- DIAGNOSTIC « QUI DESSINE QUOI » (retours 4) : avec ark_toshi_diag_lames 1 (convar d'ark_toshi), une ligne par
-- seconde pour CHAQUE joueur visible, pas seulement ceux qui tiennent une lame : l'arme en main (classe, modele,
-- famille), l'objet de la case de l'arme, et tout ce qui peut dessiner une lame dans le dos, systeme par systeme
-- (ce fichier, lames ailees, accessoires, chapeau de dos), avec le verdict « meme lame » de ARK_KenjutsuMemeLame.
-- Une fois par seconde (minuterie), jamais par image : le cout en jeu, interrupteur coupe, est une lecture de convar.
local MOTS_LAME = { "sword", "epee", "katana", "lame", "blade", "sabre", "saber", "fourreau", "wakizashi", "tanto" }
local function ModeleDeLame(m)
    m = string.lower(m or "")
    for _, mot in ipairs(MOTS_LAME) do
        if string.find(m, mot, 1, true) then return true end
    end
    return false
end

local function DiagDos(ply)
    local n = FrameNumber()
    local w = ply:GetActiveWeapon()
    local main = "rien"
    if IsValid(w) then
        local genre = w.ArkCanne and "canne a peche" or (w.IsArkKenjutsu and "lame kenjutsu" or "autre")
        main = w:GetClass() .. " (" .. tostring(w:GetModel()) .. ", " .. genre .. ")"
    end
    local itemID = ply:GetNWString("ArkMainItem", "")
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local objet = itemID == "" and "vide" or (itemID .. (cfg and cfg.isSword and (" -> " .. tostring(cfg.swordSWEP))
        or (cfg and cfg.isCanne and " (canne)" or " (pas une epee)")))

    local dos = {}
    local t = backModels[ply]
    if t then
        local modeles = {}
        for _, data in ipairs(t) do
            if IsValid(data.mdl) then modeles[#modeles + 1] = data.mdl:GetModel() .. (data.miroir and " (miroir)" or "") end
        end
        local vue = n - (ply.Ark_LameAuDosVue or -100) <= 2
        local raison = ARK_KenjutsuMemeLame(w, cfg, t.modele)
        dos[#dos + 1] = "cl_kenjutsu_back : objet " .. tostring(t.itemID) .. " [" .. table.concat(modeles, ", ") .. "] "
            .. (vue and "DESSINEE" or (raison and ("cachee, meme lame que la main (" .. raison .. ")") or "pas dessinee"))
    end
    local LA = ARK_LAMES_AILEES
    if LA and LA.Porte and LA.Porte(ply) then dos[#dos + 1] = "lames ailees (cl_lames_ailees)" end
    local sid = ply._ArkAccessorySID or ply:SteamID64()
    local acc = ArkAccessories and ArkAccessories.tModels and sid and ArkAccessories.tModels[sid]
    if acc then
        for m in pairs(acc) do
            if isstring(m) and ModeleDeLame(m) then dos[#dos + 1] = "accessoire (ark_accessories) " .. m end
        end
    end
    local chapeauDos = ply:GetNWString("ArkBackHatID", "")
    if chapeauDos ~= "" then dos[#dos + 1] = "chapeau de dos " .. chapeauDos end

    MsgN(string.format("[Ark_Kenjutsu diag dos] %s | art %s | InKenjutsu %s | main : %s | case de l'arme : %s | dos : %s",
        ply:Nick(), ply.Ark_GetArt and (ply:Ark_GetArt() ~= "" and ply:Ark_GetArt() or "aucun") or "?",
        ply:GetNWBool("InKenjutsu", false) and "oui" or "non", main, objet,
        #dos > 0 and table.concat(dos, " + ") or "rien"))
end

local cvDiag
timer.Create("ARK_Kenjutsu_DiagDos", 1, 0, function()
    cvDiag = cvDiag or GetConVar("ark_toshi_diag_lames")
    if not (cvDiag and cvDiag:GetBool()) then return end
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and ply:Alive() and not ply:IsDormant() then DiagDos(ply) end
    end
end)

if not CLIENT then return end

net.Receive("ARK_Katana_SyncOffsets", function()
    local sid = net.ReadString()
    local json = net.ReadString()
    local data = util.JSONToTable(json)
    if sid and data and ArkKatanaSkins then
        ArkKatanaSkins:SetPlayerOffsets(sid, data)
    end
end)

-- Une sauvegarde de position ne renvoie plus que le modele regle : on le fusionne
-- dans la table du joueur au lieu de la remplacer (sv_katana_skin.lua).
net.Receive("ARK_Katana_SyncOffsetEntry", function()
    local sid = net.ReadString()
    local modelKey = net.ReadString()
    local data = util.JSONToTable(net.ReadString())
    if sid ~= "" and modelKey ~= "" and istable(data) and ArkKatanaSkins then
        ArkKatanaSkins:SetPlayerModelOffset(sid, modelKey, data)
    end
end)

-- Sync batché (FullSync au join) : liste [{sid, data}] via ARK_BIGNET
ARK_BIGNET.Receive("ARK_Katana_SyncAllOffsets", function(tbl)
    if not ArkKatanaSkins then return end
    -- Payload = LISTE [{sid, data}] et non map {sid -> data} : un SteamID64 ne
    -- survit pas a l'aller-retour JSON d'ARK_BIGNET comme CLE de table (17
    -- chiffres -> converti en flottant, precision perdue), alors qu'en VALEUR
    -- la chaine est preservee. Cf. le commentaire de PushAllOffsetsTo dans
    -- sv_katana_skin.lua. Sans ca le lookup par ply:SteamID64() echoue toujours
    -- et l'arme s'affiche a sa position par defaut.
    for _, entry in ipairs(tbl or {}) do
        if istable(entry) and entry.sid and istable(entry.data) then
            ArkKatanaSkins:SetPlayerOffsets(tostring(entry.sid), entry.data)
        end
    end
end)

net.Receive("ARK_KenjutsuPVS", function()
    local ply = net.ReadEntity()
    local state = net.ReadBool()
    if IsValid(ply) and ply ~= LocalPlayer() then
        ply:SetNWBool("InKenjutsu", state)
    end
end)

net.Receive("ARK_UpdateKenjutsu", function()
    local state = net.ReadBool()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    ply:SetNWBool("InKenjutsu", state)
end)

