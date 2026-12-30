-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/client/cl_sword_offset_editor.lua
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
-- Éditeur de position des épées (clic droit inventaire) : gizmo 3D
-- (ARK_GIZMO3D) — flèches/anneaux cliquables, preview temps réel via
-- ArkSwordEditing (lu par le SWEP en main et le rendu dans le dos).
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ArkSwordEditing = nil

-- Armes qui ne se tiennent pas comme une epee (lance flottante de la Chastiefol...) : elles fournissent leur propre
-- editeur, enregistre ici par objet (ArkSwordEditeursPropres[itemID] = fonction), et ouvert a la place de celui-ci.
ArkSwordEditeursPropres = ArkSwordEditeursPropres or {}

function ArkSword_OpenOffsetEditor(itemID)
    if not itemID or itemID == "" then return end
    local propre = ArkSwordEditeursPropres[itemID]
    if isfunction(propre) then return propre(itemID) end
    if not ARK_GIZMO3D then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- Fermer AVANT de construire l'etat : ARK_GIZMO3D.Open commence par un
    -- Cleanup qui declenche l'onClose de la session precedente, lequel remet
    -- ArkSwordEditing a nil — donc l'etat tout juste bati etait efface et
    -- "Sauvegarder" n'envoyait plus rien.
    if ARK_GIZMO3D.IsOpen and ARK_GIZMO3D.IsOpen() then ARK_GIZMO3D.Close() end

    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local itemName = cfg and cfg.name or itemID

    local swepClass = ArkSwordOffsets and ArkSwordOffsets:GetSwepClass(itemID)
    if not swepClass then
        chat.AddText(Color(220, 100, 100), "[Position Épée] swepClass introuvable pour " .. tostring(itemID))
        return
    end

    -- l'éditeur prend la main : on ferme l'inventaire
    if ArkInventory and ArkInventory.CloseMenu and IsValid(ArkInventory.frame) then
        ArkInventory.CloseMenu()
    end

    -- valeurs de départ = ce qui est réellement affiché, par la MÊME source que
    -- le rendu (perso récent > global > perso ancien, sh_sword_offsets.lua).
    -- Lire le global d'abord rouvrait l'éditeur d'un joueur sur le réglage du
    -- staff, et sa sauvegarde suivante effaçait sa propre position. Une lame
    -- qui se dessine elle-même ignore les réglages de main d'avant sa marque :
    -- on ne rouvre pas sur une valeur qu'elle n'affiche pas.
    local current
    if ArkSwordOffsets.GetEffectiveSource then
        current = {
            hand = ArkSwordOffsets:HandAppliquee(swepClass,
                ArkSwordOffsets:GetEffectiveSource(ply, itemID, "hand")),
            back = ArkSwordOffsets:GetEffectiveSource(ply, itemID, "back"),
            back2 = ArkSwordOffsets:GetEffectiveSource(ply, itemID, "back2"),
        }
    else
        current = (ArkSwordOffsets.GlobalOffsets and ArkSwordOffsets.GlobalOffsets[swepClass])
            or ArkSwordOffsets:GetPlayerData(ply, itemID)
            or {}
    end

    -- Défaut de main PROPRE à la lame : celles qui posent elles-mêmes leur
    -- modèle (double lame, éventail, flûte, faux...) s'ouvrent et se
    -- réinitialisent sur leur vrai placement, pas sur le défaut commun qui les
    -- mettait de travers dès l'ouverture.
    local defHandPos, defHandAng, defHandScale
    if ArkSwordOffsets.GetDefaultHand then
        defHandPos, defHandAng, defHandScale = ArkSwordOffsets:GetDefaultHand(swepClass)
    end
    defHandPos = defHandPos or ArkSwordOffsets.DefaultHandPos or Vector(3, 1, 0)
    defHandAng = defHandAng or ArkSwordOffsets.DefaultHandAng or Angle(0, 0, 0)
    local defBackPos = (cfg and cfg.backPos) or Vector(15, -30, -5)
    local defBackAng = (cfg and cfg.backAng) or Angle(30, 260, 55)
    local defBackScale = 1
    if ArkSwordOffsets.GetDefaultBack then
        local p, a, s = ArkSwordOffsets:GetDefaultBack(itemID)
        if p then defBackPos, defBackAng, defBackScale = p, a, s end
    end

    ArkSwordEditing = {
        itemID = itemID,
        hand = current.hand and table.Copy(current.hand) or {
            x = defHandPos.x, y = defHandPos.y, z = defHandPos.z,
            p = defHandAng.p, w = defHandAng.y, r = defHandAng.r
        },
        back = current.back and table.Copy(current.back) or {
            x = defBackPos.x, y = defBackPos.y, z = defBackPos.z,
            p = defBackAng.p, w = defBackAng.y, r = defBackAng.r
        }
    }

    -- La taille ("s") doit exister dans l'etat live AVANT le premier rendu :
    -- pendant l'edition, le SWEP et le rendu dos lisent h.s / b.s en direct.
    -- Sans cette valeur ils retombaient sur 1, l'epee reprenait sa taille
    -- d'origine des l'ouverture de l'editeur, et la sauvegarde (payload sans
    -- "s") effacait pour de bon une taille reglee ailleurs.
    ArkSwordEditing.hand.s = tonumber(ArkSwordEditing.hand.s) or (current.hand and 1 or defHandScale or 1)
    ArkSwordEditing.back.s = tonumber(ArkSwordEditing.back.s) or (current.back and 1 or defBackScale)

    -- La seconde piece du dos (Kabutowari, kiba, griffes). Le rendu retombe sur
    -- cfg.backPos2 / backAng2 sans reglage : l'editeur s'ouvre donc dessus. Ce
    -- mode n'existe que pour ces armes.
    local modeDos2
    if cfg and cfg.backModel2 then
        local defPos2 = cfg.backPos2 or Vector(-7, 38, -30)
        local defAng2 = cfg.backAng2 or Angle(20, 170, 20)
        local defScale2 = 1
        if ArkSwordOffsets.GetDefaultBack then
            local p, a, s = ArkSwordOffsets:GetDefaultBack(itemID, true)
            if p then defPos2, defAng2, defScale2 = p, a, s end
        end
        ArkSwordEditing.back2 = current.back2 and table.Copy(current.back2) or {
            x = defPos2.x, y = defPos2.y, z = defPos2.z,
            p = defAng2.p, w = defAng2.y, r = defAng2.r
        }
        ArkSwordEditing.back2.s = tonumber(ArkSwordEditing.back2.s) or (current.back2 and 1 or defScale2)
        modeDos2 = {
            key = "back2",
            label = "Dos (2e pièce)",
            composition = "fru",
            freezeAnchor = true,
            defaults = {
                x = defPos2.x, y = defPos2.y, z = defPos2.z,
                p = defAng2.p, w = defAng2.y, r = defAng2.r,
                s = defScale2
            },
            getAnchor = function()
                local lp = LocalPlayer()
                if not IsValid(lp) then return end
                local bone = lp:LookupBone("ValveBiped.Bip01_Spine2") or lp:LookupBone("ValveBiped.Bip01_Spine")
                if not bone then return end
                local pos, ang = lp:GetBonePosition(bone)
                return pos, ang
            end,
        }
    end

    local ghost = nil

    -- Le rendu en main cumule SetModelScale(s) ET EnableMatrix(WorldModelScale)
    -- — les deux se MULTIPLIENT. Sans ce facteur, le fantome des lames qui
    -- declarent un WorldModelScale (1.4) etait affiche plus petit que l'arme
    -- reelle, et on reglait la taille sur un mensonge.
    local swepTbl = weapons.GetStored and weapons.GetStored(swepClass)
    local wmScale = (swepTbl and tonumber(swepTbl.WorldModelScale)) or 1
    -- Même mensonge pour les lames qui se dessinent elles-mêmes avec une
    -- taille propre (SWEP.ModelScale : flûte, bubulle) : le réglage la multiplie.
    wmScale = wmScale * ((swepTbl and tonumber(swepTbl.ModelScale)) or 1)

    ARK_GIZMO3D.Open({
        title = "Position : " .. itemName,

        modes = {
            {
                key = "back",
                label = "Dos",
                composition = "fru",
                freezeAnchor = true,
                defaults = {
                    x = defBackPos.x, y = defBackPos.y, z = defBackPos.z,
                    p = defBackAng.p, w = defBackAng.y, r = defBackAng.r,
                    s = defBackScale
                },
                getAnchor = function()
                    local lp = LocalPlayer()
                    if not IsValid(lp) then return end
                    local bone = lp:LookupBone("ValveBiped.Bip01_Spine2") or lp:LookupBone("ValveBiped.Bip01_Spine")
                    if not bone then return end
                    local pos, ang = lp:GetBonePosition(bone)
                    return pos, ang
                end,
            },
            {
                key = "hand",
                label = "Main",
                composition = "l2w",
                freezeAnchor = true,
                defaults = {
                    x = defHandPos.x, y = defHandPos.y, z = defHandPos.z,
                    p = defHandAng.p, w = defHandAng.y, r = defHandAng.r,
                    s = defHandScale or 1
                },
                getAnchor = function()
                    local lp = LocalPlayer()
                    if not IsValid(lp) then return end
                    lp:SetupBones(BONE_USED_BY_ANYTHING, 0)
                    local bone = lp:LookupBone("ValveBiped.Bip01_R_Hand")
                    if not bone then return end
                    local matrix = lp:GetBoneMatrix(bone)
                    if not matrix then return end
                    return matrix:GetTranslation(), matrix:GetAngles()
                end,
            },
            modeDos2,
        },

        values = { hand = ArkSwordEditing.hand, back = ArkSwordEditing.back, back2 = ArkSwordEditing.back2 },

        -- Taille par mode : le dos et la main sont deux rendus separes, on
        -- peut vouloir une epee imposante dans le dos et plus sobre en main.
        -- Bornes alignees sur le clamp serveur (0.05-10).
        extras = {
            fields = {
                {
                    label    = "Taille",
                    field    = "s",
                    isScale  = true,
                    min      = 0.05,
                    max      = 10,
                    step     = 0.05,
                    decimals = 2,
                    color    = Color(255, 200, 90),
                },
            },
        },

        -- fantôme du modèle à la position éditée : on l'affiche dans le mode
        -- dont le modèle réel est ABSENT, pour toujours voir l'épée —
        --   Main : si l'arme n'est pas dégainée (le SWEP ne dessine rien)
        --   Dos  : si l'arme EST en main (mode kenjutsu, pas de modèle au dos)
        drawGhost = function(modeKey, pos, ang)
            local lp = LocalPlayer()
            if not IsValid(lp) then return end
            local wep = lp:GetActiveWeapon()
            local inHand = IsValid(wep) and wep:GetClass() == swepClass

            local showGhost = (modeKey == "hand" and not inHand)
                or ((modeKey == "back" or modeKey == "back2") and inHand)
            if not showGhost then return end

            local mdl = cfg and (modeKey == "back2" and cfg.backModel2 or cfg.model or cfg.backModel)
            if not mdl or mdl == "" then return end

            if not IsValid(ghost) or ghost._path ~= mdl then
                if IsValid(ghost) then ghost:Remove() end
                ghost = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
                if not IsValid(ghost) then return end
                ghost:SetNoDraw(true)
                ghost._path = mdl
            end

            ghost:SetPos(pos)
            ghost:SetAngles(ang)

            -- Le fantome doit refleter la taille en cours d'edition, sinon on
            -- regle une valeur sans rien voir bouger. Le rendu du dos multiplie
            -- par l'echelle de config de l'objet, celui de la main non : on
            -- reproduit exactement les deux formules.
            -- SetModelScale recompose les bones, on ne le rappelle donc que
            -- lorsque la valeur a change.
            -- La seconde piece prend la taille de la premiere, comme au rendu.
            local src = ArkSwordEditing and ArkSwordEditing[modeKey == "back2" and "back" or modeKey]
            local s = tonumber(src and src.s) or 1
            local wantScale = s * wmScale
            if modeKey == "back" or modeKey == "back2" then
                wantScale = ((cfg and cfg.backScale) or 1) * s
            end
            if ghost._arkScaleApplied ~= wantScale then
                ghost:SetModelScale(wantScale, 0)
                ghost._arkScaleApplied = wantScale
            end

            ghost:SetupBones()
            ghost:DrawModel()
        end,

        onSave = function()
            if not ArkSwordEditing then return end
            local payload = util.TableToJSON({
                hand = ArkSwordEditing.hand,
                back = ArkSwordEditing.back,
                back2 = ArkSwordEditing.back2,
            })
            -- Le staff règle la position de RÉFÉRENCE de la lame, pour tout le
            -- serveur ; un joueur règle la sienne, par personnage, visible par
            -- tous. Tout partait sur le canal global, réservé au staff côté
            -- serveur depuis le durcissement de juillet : la sauvegarde de
            -- chaque joueur était rejetée en silence, et position comme taille
            -- revenaient au défaut à la fermeture, sur toutes les lames hors
            -- katana (Faux Saiya comprise).
            local estStaff = ARK_STAFF and ARK_STAFF.IsStaffOrWhitelisted
                and ARK_STAFF.IsStaffOrWhitelisted(LocalPlayer())
            if estStaff then
                net.Start("ARK_SwordGlobal_Save")
                    net.WriteString(swepClass)
                    net.WriteString(payload)
                net.SendToServer()
                chat.AddText(Color(120, 220, 120), "[Position Épée] Sauvegardé pour tout le monde sur " .. swepClass)
            else
                -- Chemin perso (sv_katana_skin.lua) : lame vérifiée, valeurs
                -- bornées, persisté par personnage, rediffusé à tous, et marqué
                -- pour passer devant le réglage global.
                net.Start("ARK_Sword_SaveOffsets")
                    net.WriteString(itemID)
                    net.WriteString(payload)
                net.SendToServer()
                chat.AddText(Color(120, 220, 120), "[Position Épée] Position sauvegardée (perso, visible par tous).")
            end
        end,

        onClose = function()
            if IsValid(ghost) then ghost:Remove() end
            ghost = nil
            ArkSwordEditing = nil
        end,
    })
end

net.Receive("ARK_Sword_SyncOffsets", function()
    local sid = net.ReadString()
    local json = net.ReadString()
    local data = util.JSONToTable(json)
    if sid and data and ArkSwordOffsets then
        ArkSwordOffsets:SetAllPlayerData(sid, data)
    end
end)

-- Une sauvegarde de position ne renvoie plus que la lame reglee : on la fusionne
-- dans la table du joueur au lieu de la remplacer (sv_katana_skin.lua).
net.Receive("ARK_Sword_SyncOffsetEntry", function()
    local sid = net.ReadString()
    local itemID = net.ReadString()
    local data = util.JSONToTable(net.ReadString())
    if sid ~= "" and itemID ~= "" and istable(data) and ArkSwordOffsets then
        ArkSwordOffsets:SetPlayerItemData(sid, itemID, data)
    end
end)

-- Sync batché (FullSync au join) : liste [{sid, data}] via ARK_BIGNET
ARK_BIGNET.Receive("ARK_Sword_SyncAllOffsets", function(tbl)
    if not ArkSwordOffsets then return end
    -- Payload = LISTE [{sid, data}] et non map {sid -> data} : un SteamID64 ne
    -- survit pas a l'aller-retour JSON d'ARK_BIGNET comme CLE de table (17
    -- chiffres -> converti en flottant, precision perdue), alors qu'en VALEUR
    -- la chaine est preservee. Cf. le commentaire de PushAllOffsetsTo dans
    -- sv_katana_skin.lua. Sans ca le lookup par ply:SteamID64() echoue toujours
    -- et l'arme s'affiche a sa position par defaut.
    for _, entry in ipairs(tbl or {}) do
        if istable(entry) and entry.sid and istable(entry.data) then
            ArkSwordOffsets:SetAllPlayerData(tostring(entry.sid), entry.data)
        end
    end
end)

