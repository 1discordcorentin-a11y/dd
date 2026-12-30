-- oink.industries
-- lua source: addons/ark_accessories/lua/ark_accessories/cl_accessory_offsets.lua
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

-- Client-side : récepteurs réseau + éditeur UI (perso ou global).
-- L'éditeur en mode global est gated par staff côté serveur. En
-- mode perso, c'est toujours l'accessoire actuellement équipé.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

-- ───────────── Récepteurs réseau ─────────────

-- Compteur de revision des offsets : bumpe a CHAQUE re-sync. Les renderers
-- qui cachent une resolution d'offset par (joueur, model) — ex masques dans
-- ark_img_cl — invalident leur cache quand cette valeur change.
ARK_AccOffsetsRev = ARK_AccOffsetsRev or 0

-- Angles ramenes dans [-180, 180) avant chaque sauvegarde (24/11/2026) : l'anneau de rotation tourne sans fin
-- (Roll -439,99) et le serveur bornait a +-360, ce qui changeait l'angle sauve. Le serveur normalise aussi.
local function NormaliserAngles(e)
    if not (e and istable(e.ang)) then return end
    for _, k in ipairs({ "p", "w", "r" }) do
        local v = tonumber(e.ang[k])
        if v then e.ang[k] = math.NormalizeAngle(v) end
    end
end

ARK_BIGNET.Receive("ARK_AccessoryOffsets_GlobalSync", function(tbl)
    if not istable(tbl) then return end
    -- Anti-clobber : une snapshot vide ne remplace pas un etat deja peuple (une sync
    -- vide sous charge desynchronisait tout le monde jusqu'au reboot).
    if next(tbl) == nil and ArkAccessoryOffsets.GlobalOffsets and next(ArkAccessoryOffsets.GlobalOffsets) ~= nil then
        return
    end
    ArkAccessoryOffsets.GlobalOffsets = tbl
    ARK_AccOffsetsRev = ARK_AccOffsetsRev + 1
end)

net.Receive("ARK_AccessoryOffsets_GlobalUpdate", function()
    local modelPath = net.ReadString()
    local n = net.ReadUInt(17)
    local raw = net.ReadData(n)
    local data = util.JSONToTable(raw)
    if modelPath and data then
        ArkAccessoryOffsets.GlobalOffsets[modelPath] = data
        ARK_AccOffsetsRev = ARK_AccOffsetsRev + 1
    end
end)

-- Full-replace par sid (identique a l'ancien format) : purge les entrees de
-- l'ancien perso au switch. Le transport BIGNET (chunks + coalescing par sid)
-- remplace le net.Broadcast brut ~3.6KB x N joueurs.
ARK_BIGNET.Receive("ARK_AccessoryOffsets_PersoSync", function(tbl)
    if not tbl or not tbl.sid then return end
    ArkAccessoryOffsets.PlayerOffsets[tbl.sid] = tbl.data or {}
    ARK_AccOffsetsRev = ARK_AccOffsetsRev + 1
end)

-- ───────────── État d'édition (preview live) ─────────────

ArkAccessoryOffsetEditing = nil  -- { modelPath, scope = "perso"|"global", pos, ang, scale, bone }

local function CurrentEquippedAccessory()
    local ply = LocalPlayer()
    if not IsValid(ply) then return nil end

    if ArkAccessories and ArkAccessories.GetEquipped then
        local id = ArkAccessories.GetEquipped(ply, "accessoire")
        if id and ArkItemConfig and ArkItemConfig[id] then
            return ArkItemConfig[id].model
        end
    end

    local mdl = ply:GetNWString("Ark_AccessoryModel", "")
    if mdl ~= "" then return mdl end

    return nil
end

-- ───────────── Objets portés au dos ─────────────
--
-- Sacs, capes (Hokage, Mizukage), jarres, marionnettes, chapeau rangé dans le
-- dos : ils passent par cet éditeur, mais c'est ark_items qui les dessine
-- (cl_hats_system.lua), sur l'os du dos, en position brute et à la taille de
-- leur config. L'éditeur doit composer EXACTEMENT comme ce rendu et s'ouvrir
-- sur SA config. tMaskOffsets a bien une entrée pour les capes et les jarres,
-- mais c'est un autre placement : le fantôme partait de là, décalé de la vraie
-- cape dès l'ouverture, et c'était lui que le gizmo déplaçait.
local OS_DOS       = "ValveBiped.Bip01_Spine2"
local OS_DOS_REPLI = "ValveBiped.Bip01_Spine"
-- mêmes valeurs par défaut que cl_hats_system.lua pour un sac sans placement
local SAC_POS, SAC_ANG = Vector(-8, 0, 0), Angle(0, 90, 0)

local function DecrireSac(cfg)
    return {
        cle    = cfg.backpackModel or cfg.model,   -- le modèle que dessine le rendu
        nom    = cfg.name,
        pos    = cfg.backpackPos or SAC_POS,
        ang    = cfg.backpackAng or SAC_ANG,
        taille = cfg.scale or 1,
        sac    = true,
    }
end

local function DecrireChapeauDos(cfg)
    return {
        cle    = cfg.backModel,
        nom    = cfg.name,
        pos    = cfg.backPos or vector_origin,
        ang    = cfg.backAng or angle_zero,
        taille = cfg.backScale or cfg.scale or 1,
    }
end

--- L'objet de dos que vise `modelPath` pour le joueur local, ou nil si c'est un
--- accessoire (ou un chapeau porté sur la tête, qu'ark_items compose comme un
--- accessoire). Le sac et le chapeau rangé PORTÉS passent en premier : c'est
--- ce que le joueur voit sur lui.
---
--- `modelPath` est le `model` de l'OBJET cliqué, jamais son modèle de dos :
--- les modèles de dos des chapeaux de Kage sont aussi des accessoires
--- (ark_accessoire_N). Les reconnaître ici détournait l'éditeur de cet
--- accessoire vers le chapeau rangé, et sa sauvegarde partait au dos, où
--- l'accessoire ne la relit jamais.
local function CibleDos(lp, modelPath)
    local cfgs = ArkItemConfig
    if not cfgs or not IsValid(lp) or not modelPath then return nil end
    if lp:GetNWString("ArkHatModel", "") == modelPath then return nil end

    local sac = cfgs[lp:GetNWString("ArkBackpackID", "")]
    if sac and sac.model == modelPath then
        return DecrireSac(sac)
    end

    local chapeau = cfgs[lp:GetNWString("ArkBackHatID", "")]
    if chapeau and chapeau.backModel and chapeau.model == modelPath then
        return DecrireChapeauDos(chapeau)
    end

    -- Sac non porté : on le règle quand même selon SON rendu (fantôme).
    for _, cfg in pairs(cfgs) do
        if cfg.equipable == "sac_a_dos" and cfg.model == modelPath then
            return DecrireSac(cfg)
        end
    end
    return nil
end

--- L'objet de dos `dos` est-il dessiné sur `lp` en ce moment ?
local function DosPorte(lp, dos)
    local cfgs = ArkItemConfig
    if not cfgs then return false end
    if dos.sac then
        local c = cfgs[lp:GetNWString("ArkBackpackID", "")]
        return c ~= nil and (c.backpackModel or c.model) == dos.cle
    end
    local c = cfgs[lp:GetNWString("ArkBackHatID", "")]
    return c ~= nil and c.backModel == dos.cle
end

-- LES GRANDS OBJETS SANS PLACEMENT PARTENT DU DOS.
--
-- Les accessoires de la collection web (capes, ailes...) n'ont aucune entrée
-- dans tMaskOffsets : ils naissaient sur la tête, décalage nul, et flottaient
-- au-dessus d'elle. Le joueur cherchait alors un os qui « marche », et
-- l'éditeur le met en T-pose : calée sur un os du BRAS tendu, la cape
-- semblait juste, puis partait avec le bras dès la fin de la pose — « ça se
-- remet à zéro » (Cape du Crépuscule, 05/10/2026). Un objet de plus de 30 u
-- de haut part donc du dos, et l'éditeur prévient si on l'accroche au bras.
local GRANDE_TAILLE = 30
local grandsObjets = {}
local function GrandObjet(modelPath)
    if grandsObjets[modelPath] ~= nil then return grandsObjets[modelPath] end
    local lp = LocalPlayer()
    local t = IsValid(lp) and ArkAccessories and ArkAccessories.tModels and ArkAccessories.tModels[lp:SteamID64()]
    local e = t and t[modelPath] and t[modelPath].eModel
    if not IsValid(e) then return false end   -- pas encore dessiné : on ne sait pas, on ne retient rien
    local mn, mx = e:GetModelBounds()
    local grand = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z) >= GRANDE_TAILLE
    grandsObjets[modelPath] = grand
    return grand
end

local function OsDuBras(bone)
    return isstring(bone) and (bone:find("Arm", 1, true) or bone:find("Hand", 1, true)
        or bone:find("Clavicle", 1, true) or bone:find("Finger", 1, true)) ~= nil
end

local function AvertirBras(accName)
    chat.AddText(Color(240, 170, 80), "[Position] « " .. tostring(accName) .. " » est grand : sur un os du bras, "
        .. "il suivra le bras dès la fin de la pose d'édition. Pour une cape, choisissez Spine2 (le dos).")
end

-- `dos` (optionnel, voir CibleDos) : ne relit que les réglages marqués `dos`,
-- et part sinon du placement de SA config, jamais de tMaskOffsets. Même règle
-- que ArkAccessoryOffsets:GetEffective : l'éditeur s'ouvre sur ce qui est
-- affiché, sinon sa première sauvegarde enregistre un placement jamais vu.
local function StartingValues(modelPath, dos)
    local data = nil
    local sid = LocalPlayer():SteamID64()
    local po = ArkAccessoryOffsets.PlayerOffsets[sid]
    local perso = po and po[modelPath]
    local glob = ArkAccessoryOffsets.GlobalOffsets[modelPath]
    local builtin = ArkAccessoryOffsets.GetDefault and ArkAccessoryOffsets:GetDefault(modelPath, dos ~= nil)
    if perso and (perso.dos == true) ~= (dos ~= nil) then perso = nil end
    if glob and (glob.dos == true) ~= (dos ~= nil) then glob = nil end

    if perso then
        data = perso
    elseif glob then
        data = glob
    elseif builtin then
        data = builtin
    elseif dos then
        data = {
            pos = { x = dos.pos.x, y = dos.pos.y, z = dos.pos.z },
            ang = { p = dos.ang.p, w = dos.ang.y, r = dos.ang.r },
            scale = { x = dos.taille, y = dos.taille, z = dos.taille },
            bone = OS_DOS,
        }
    elseif ArkAccessories and ArkAccessories.Config and ArkAccessories.Config["tMaskOffsets"] then
        local h = ArkAccessories.Config["tMaskOffsets"][modelPath]
        if h then
            data = {
                pos = { x = h.vecPos and h.vecPos.x or 0, y = h.vecPos and h.vecPos.y or 0, z = h.vecPos and h.vecPos.z or 0 },
                ang = { p = h.angAngle and h.angAngle.p or 0, w = h.angAngle and h.angAngle.y or 0, r = h.angAngle and h.angAngle.r or 0 },
                scale = { x = h.vecMatrix and h.vecMatrix.x or 1, y = h.vecMatrix and h.vecMatrix.y or 1, z = h.vecMatrix and h.vecMatrix.z or 1 },
                bone = h.sBoneId or "ValveBiped.Bip01_Head1",
            }
        end
    end

    local osDefaut = (dos or GrandObjet(modelPath)) and OS_DOS or "ValveBiped.Bip01_Head1"
    data = data or {
        pos = { x = 0, y = 0, z = 0 },
        ang = { p = 0, w = 0, r = 0 },
        scale = { x = 1, y = 1, z = 1 },
        bone = osDefaut,
    }
    -- copie profonde
    return {
        pos = { x = data.pos.x or 0, y = data.pos.y or 0, z = data.pos.z or 0 },
        ang = { p = data.ang.p or 0, w = data.ang.w or 0, r = data.ang.r or 0 },
        scale = { x = (data.scale and data.scale.x) or 1, y = (data.scale and data.scale.y) or 1, z = (data.scale and data.scale.z) or 1 },
        bone = data.bone or osDefaut,
    }
end

-- ───────────── UI ─────────────

-- CHOISIR L'OS LE PLUS PROCHE, TOUJOURS.
--
-- Un accessoire tourne AUTOUR de son os d'ancrage : plus il en est loin, plus
-- la moindre rotation de cet os le promène en arc de cercle. Un brassard placé
-- au poignet mais ancré sur `R_UpperArm` (donc à ~38 unités de son ancre) part
-- en vrille dès que le bras bouge — c'est le « avec les animations c'est
-- bizarre » remonté en jeu. Ancré sur l'avant-bras, l'offset devient minuscule
-- et l'accessoire suit proprement.
--
-- Les avant-bras et les jambes MANQUAIENT à cette liste : il n'y avait
-- littéralement aucun moyen d'ancrer correctement un brassard.
local BONES = {
    "ValveBiped.Bip01_Head1",
    "ValveBiped.Bip01_Neck1",
    "ValveBiped.Bip01_Spine",
    "ValveBiped.Bip01_Spine2",
    "ValveBiped.Bip01_Spine4",
    "ValveBiped.Bip01_Pelvis",
    "ValveBiped.Bip01_R_Clavicle",
    "ValveBiped.Bip01_L_Clavicle",
    "ValveBiped.Bip01_R_UpperArm",
    "ValveBiped.Bip01_L_UpperArm",
    "ValveBiped.Bip01_R_Forearm",
    "ValveBiped.Bip01_L_Forearm",
    "ValveBiped.Bip01_R_Hand",
    "ValveBiped.Bip01_L_Hand",
    "ValveBiped.Bip01_R_Thigh",
    "ValveBiped.Bip01_L_Thigh",
    "ValveBiped.Bip01_R_Calf",
    "ValveBiped.Bip01_L_Calf",
    "ValveBiped.Bip01_R_Foot",
    "ValveBiped.Bip01_L_Foot",
}

--- La position/orientation MONDE d'un os du joueur local.
local function TransformOs(bone)
    local lp = LocalPlayer()
    if not IsValid(lp) or not bone or bone == "" then return nil end

    local id = lp:LookupBone(bone)
    if not id then return nil end

    local m = lp:GetBoneMatrix(id)
    if not m then return nil end

    return m:GetTranslation(), m:GetAngles()
end

--- Reporte un offset d'un os vers un autre EN GARDANT LA PLACE À L'ÉCRAN.
---
--- Sans ça, changer d'os d'ancrage catapulte l'accessoire à l'autre bout du
--- corps et tout le placement est à refaire : personne n'ose donc corriger un
--- mauvais os, et on garde un offset énorme qui fait vriller l'animation. Ici,
--- on passe par le monde — l'accessoire ne bouge pas, seuls les chiffres
--- changent, et ils deviennent petits quand l'os est le bon.
local function ReporterSurOs(e, ancienOs, nouvelOs)
    if not e then return false end

    local pOld, aOld = TransformOs(ancienOs)
    local pNew, aNew = TransformOs(nouvelOs)
    if not pOld or not pNew then return false end

    local lp = LocalPlayer()
    local k = e.cible == "dos" and 1 or (IsValid(lp) and lp:GetModelScale() or 0.85) / 0.85
    local monde, mondeAng = LocalToWorld(
        Vector(e.pos.x * k, e.pos.y * k, e.pos.z * k),
        Angle(e.ang.p, e.ang.w, e.ang.r), pOld, aOld)

    local local2, localAng = WorldToLocal(monde, mondeAng, pNew, aNew)

    e.pos.x, e.pos.y, e.pos.z = local2.x / k, local2.y / k, local2.z / k
    e.ang.p, e.ang.w, e.ang.r = localAng.p, localAng.y, localAng.r
    return true
end

local function MakeSlider(parent, label, min, max, decimals, getter, setter)
    local s = vgui.Create("DNumSlider", parent)
    s:Dock(TOP)
    s:DockMargin(8, 4, 8, 4)
    s:SetTall(28)
    s:SetText(label)
    s:SetMin(min)
    s:SetMax(max)
    s:SetDecimals(decimals)
    s:SetValue(getter() or 0)
    s.OnValueChanged = function(_, v) setter(v) end
    return s
end

-- Choix automatique dans la pose de reference de l'editeur. La conversion
-- ne modifie que la preview : aucune sauvegarde n'est ecrite ici.
-- Objets de dos (sac, cape, jarre) : meme choix automatique (report #55, jarre Sakin qui « se balade partout »),
-- mais sur le tronc seulement (une jarre a la hanche passe au bassin, jamais a une cuisse) et en composition brute,
-- comme cl_hats_system.lua (OsDos). Avant, ils restaient sur Spine2 avec un grand decalage qui tournait en arc
-- autour du haut du dos a chaque animation.
local OS_TRONC_DOS = {
    ["ValveBiped.Bip01_Head1"] = true, ["ValveBiped.Bip01_Neck1"] = true,
    ["ValveBiped.Bip01_Spine"] = true, ["ValveBiped.Bip01_Spine2"] = true,
    ["ValveBiped.Bip01_Spine4"] = true, ["ValveBiped.Bip01_Pelvis"] = true,
}
function ArkAccessoryOffsets:ReancrerEdition(e, builtin, dos)
    if not e then return false end
    local point = Vector(e.pos.x,e.pos.y,e.pos.z)
    if builtin and builtin.pivot then
        local v = builtin.pivot
        point = LocalToWorld(Vector(v.x*e.scale.x,v.y*e.scale.y,v.z*e.scale.z),
            Angle(),point,Angle(e.ang.p,e.ang.w,e.ang.r))
    end
    if point:LengthSqr() <= 144 then return false end
    local lp = LocalPlayer()
    local p,a = TransformOs(e.bone)
    if not p or not IsValid(lp) then return false end
    local k = dos and 1 or lp:GetModelScale() / 0.85
    local world = LocalToWorld(point*k,Angle(),p,a)
    local closest, distance = e.bone, world:DistToSqr(p) / 4
    for _,bone in ipairs(BONES) do
        local bp = (not dos or OS_TRONC_DOS[bone]) and TransformOs(bone)
        if bp then
            local d = world:DistToSqr(bp)
            if d < distance then closest,distance = bone,d end
        end
    end
    if closest == e.bone or not ReporterSurOs(e,e.bone,closest) then return false end
    e.bone = closest
    return true
end

local function OpenEditor(scope)
    if IsValid(ArkAccessoryOffsetEditing_Panel) then ArkAccessoryOffsetEditing_Panel:Remove() end

    local modelPath = CurrentEquippedAccessory()
    if not modelPath then
        chat.AddText(Color(220, 100, 100), "[Accessory Editor] Aucun accessoire équipé. Equipe-en un d'abord.")
        return
    end

    -- Les anciennes commandes ouvrent aussi le gizmo : un seul editeur,
    -- et aucun choix manuel d'os.
    ArkAccessory_OpenOffsetEditor(modelPath, scope)
end

function ArkAccessoryOffsets_OpenPerso()
    OpenEditor("perso")
end

function ArkAccessoryOffsets_OpenGlobal()
    OpenEditor("global")
end

concommand.Add("ark_accessory_offset_perso", ArkAccessoryOffsets_OpenPerso)
concommand.Add("ark_accessory_offset_global", ArkAccessoryOffsets_OpenGlobal)

-- ───────────── Éditeur gizmo 3D (clic droit inventaire) ─────────────
-- Réutilise ARK_GIZMO3D : flèches/anneaux 3D pour pos/rotation + extras
-- (scale XYZ, bone d'ancrage). Preview live via ArkAccessoryOffsetEditing
-- que le vrai renderer (cl_accessories.lua) consomme chaque frame.

local SCALE_COL = Color(180, 120, 240)

function ArkAccessory_OpenOffsetEditor(modelPath, scope)
    scope = scope or "global"
    if not modelPath or modelPath == "" then return end
    if not ARK_GIZMO3D or not ARK_GIZMO3D.Open then
        chat.AddText(Color(220, 100, 100), "[Position Accessoire] Module gizmo indisponible.")
        return
    end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- Un animal de compagnie marche à côté du joueur (ark_animals) : il n'est
    -- accroché à aucun os, il n'y a rien à placer. L'éditeur ne dessinait
    -- qu'un fantôme sur la tête et sauvegardait un réglage que rien ne lit.
    -- Refusé AVANT la T-pose et la fermeture de l'inventaire.
    local animal, autre = false, false
    for _, cfg in pairs(ArkItemConfig or {}) do
        if cfg.model == modelPath then
            if cfg.equipable == "animal" then animal = true else autre = true end
        end
    end
    if animal and not autre then
        chat.AddText(Color(220, 100, 100), "[Position] Un animal de compagnie n'a pas de position à régler.")
        return
    end

    -- Fermer AVANT de construire l'état : ARK_GIZMO3D.Open commence par un
    -- Cleanup qui déclenche l'onClose de la session précédente, lequel remet
    -- ArkAccessoryOffsetEditing à nil — l'état tout juste bâti serait effacé
    -- et « Sauvegarder » n'enverrait plus rien.
    if ARK_GIZMO3D.IsOpen and ARK_GIZMO3D.IsOpen() then ARK_GIZMO3D.Close() end

    -- T-POSE le temps du placement : bras tendus, corps immobile — placer un
    -- brassard sur un bras qui pend le long du corps etait une torture. Le
    -- serveur revalide, et rend la pose a la fermeture (TTL en cas de crash).
    net.Start("ARK_AccessoryOffsets_TPose")
    net.WriteBool(true)
    net.SendToServer()

    -- l'éditeur prend la main : on ferme l'inventaire
    if ArkInventory and ArkInventory.CloseMenu and IsValid(ArkInventory.frame) then
        ArkInventory.CloseMenu()
    end

    -- Objet porté au dos (sac, cape, jarre, chapeau rangé) : on règle le modèle
    -- que dessine ark_items, composé comme lui. La clé du réglage devient ce
    -- modèle — pour un chapeau rangé, c'est son double de dos, pas le chapeau.
    local dos = CibleDos(ply, modelPath)
    if dos then modelPath = dos.cle end

    local vals = StartingValues(modelPath, dos)

    -- nom lisible (cherche l'item dont le model == modelPath)
    local accName = (dos and dos.nom) or modelPath:match("([^/]+)%.mdl$") or "Accessoire"
    if not dos then
        for _, cfg in pairs(ArkItemConfig or {}) do
            if cfg.model == modelPath and cfg.name then accName = cfg.name break end
        end
    end

    -- valeurs par défaut (hardcode) pour le bouton "Réinitialiser"
    local def = { x = 0, y = 0, z = 0, p = 0, w = 0, r = 0 }
    -- Taille d'origine : celle de la CONFIG (vecMatrix), pas 1. Beaucoup
    -- d'accessoires sont dessinés à une échelle non unitaire dans tMaskOffsets
    -- (un chapeau à 0.63, par exemple) : réinitialiser à 1 les ferait grossir
    -- au lieu de les rendre à leur taille de conception.
    local defScale = { x = 1, y = 1, z = 1 }
    -- L'os revient aussi à celui d'origine : les chiffres d'origine posés sur
    -- un autre os enverraient l'objet ailleurs sur le corps.
    local defBone = GrandObjet(modelPath) and OS_DOS or "ValveBiped.Bip01_Head1"
    if dos then
        -- objet de dos : sa config, exactement ce que dessine le rendu sans réglage
        def = {
            x = dos.pos.x, y = dos.pos.y, z = dos.pos.z,
            p = dos.ang.p, w = dos.ang.y, r = dos.ang.r,
        }
        defScale = { x = dos.taille, y = dos.taille, z = dos.taille }
        defBone = OS_DOS
    elseif ArkAccessories and ArkAccessories.Config and ArkAccessories.Config["tMaskOffsets"] then
        local h = ArkAccessories.Config["tMaskOffsets"][modelPath]
        if h then
            def = {
                x = h.vecPos and h.vecPos.x or 0, y = h.vecPos and h.vecPos.y or 0, z = h.vecPos and h.vecPos.z or 0,
                p = h.angAngle and h.angAngle.p or 0, w = h.angAngle and h.angAngle.y or 0, r = h.angAngle and h.angAngle.r or 0,
            }
            defScale = {
                x = h.vecMatrix and h.vecMatrix.x or 1,
                y = h.vecMatrix and h.vecMatrix.y or 1,
                z = h.vecMatrix and h.vecMatrix.z or 1,
            }
            defBone = h.sBoneId or defBone
        end
    end

    local builtin = ArkAccessoryOffsets.GetDefault and ArkAccessoryOffsets:GetDefault(modelPath, dos ~= nil)
    if builtin then
        def = { x = builtin.pos.x, y = builtin.pos.y, z = builtin.pos.z,
            p = builtin.ang.p, w = builtin.ang.w, r = builtin.ang.r }
        defScale, defBone = builtin.scale, builtin.bone
    end

    -- table plate mutée en place par le gizmo (x/y/z/p/w/r)
    local flat = {
        x = vals.pos.x, y = vals.pos.y, z = vals.pos.z,
        p = vals.ang.p, w = vals.ang.w, r = vals.ang.r,
    }

    -- état live lu par le vrai renderer → preview sur l'objet porté
    -- (cl_accessories et les chapeaux ; cl_hats_system pour `cible = "dos"`)
    ArkAccessoryOffsetEditing = {
        modelPath = modelPath,
        scope     = scope,
        cible     = dos and "dos" or nil,
        pos       = { x = flat.x, y = flat.y, z = flat.z },
        ang       = { p = flat.p, w = flat.w, r = flat.r },
        scale     = { x = vals.scale.x, y = vals.scale.y, z = vals.scale.z },
        bone      = vals.bone,
    }

    local lastEdit = table.Copy(flat)
    local function autoAnchor()
        local e = ArkAccessoryOffsetEditing
        if not e then return end
        if ArkAccessoryOffsets:ReancrerEdition(e,builtin,dos) then
            flat.x,flat.y,flat.z = e.pos.x,e.pos.y,e.pos.z
            flat.p,flat.w,flat.r = e.ang.p,e.ang.w,e.ang.r
            if ARK_GIZMO3D.InvalidateAnchor then ARK_GIZMO3D.InvalidateAnchor() end
        end
        for key,value in pairs(flat) do lastEdit[key] = value end
    end

    local function syncLive()
        local e = ArkAccessoryOffsetEditing
        if not e then return end
        e.pos.x, e.pos.y, e.pos.z = flat.x, flat.y, flat.z
        e.ang.p, e.ang.w, e.ang.r = flat.p, flat.w, flat.r
        for key,value in pairs(flat) do
            if lastEdit[key] ~= value then autoAnchor() break end
        end
    end

    local function scaleField(axis, label)
        return {
            label = label, min = builtin and builtin.minimumScale or 0.05, max = 10, decimals = 3, step = builtin and builtin.minimumScale or 0.05, color = SCALE_COL,
            -- repris par "Réinitialiser ce mode" : taille de CONFIG, pas 1
            default = defScale[axis] or 1,
            get = function()
                local e = ArkAccessoryOffsetEditing
                return e and e.scale[axis] or 1
            end,
            set = function(v)
                local e = ArkAccessoryOffsetEditing
                if e then e.scale[axis] = v; autoAnchor() end
            end,
        }
    end

    -- fantôme : seulement si l'objet n'est PAS porté (sinon le vrai renderer
    -- fait déjà la preview live sur le modèle porté)
    local ghost = nil
    local function CleanupGhost()
        if IsValid(ghost) then ghost:Remove() end
        ghost = nil
    end

    local function IsWorn(lp)
        -- Sac, cape, chapeau rangé : dessinés par ark_items, lus par leur NW.
        if dos then return DosPorte(lp, dos) end
        -- Les chapeaux sont dessines par ark_items, pas par tModels.
        if lp:GetNWString("ArkHatModel", "") == modelPath then return true end
        local t = ArkAccessories and ArkAccessories.tModels
        t = t and t[lp:SteamID64()]
        return t and t[modelPath] ~= nil
    end

    -- tampons du fantôme : rien d'alloué à chaque image
    local gPos, gAng, gTaille, gMat = Vector(), Angle(), Vector(), Matrix()

    local function DrawGhostModel()
        local e = ArkAccessoryOffsetEditing
        if not e then return end
        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        if IsWorn(lp) then CleanupGhost() return end

        if not IsValid(ghost) or ghost._path ~= modelPath then
            CleanupGhost()
            ghost = ClientsideModel(modelPath, RENDERGROUP_OPAQUE)
            if not IsValid(ghost) then return end
            ghost:SetNoDraw(true)
            ghost._path = modelPath
        end

        -- même ancre (figée) que les poignées du gizmo → fantôme immobile
        local bonePos, boneAng = ARK_GIZMO3D.GetAnchor("move")
        if not bonePos or not boneAng then return end

        -- math identique au renderer qui dessinera l'objet : rapport de taille
        -- du corps pour un accessoire (cl_accessories.lua), position et taille
        -- brutes pour un objet de dos (cl_hats_system.lua)
        local k = dos and 1 or (lp:GetModelScale() / 0.85)
        gPos:SetUnpacked(e.pos.x * k, e.pos.y * k, e.pos.z * k)
        gAng:SetUnpacked(e.ang.p, e.ang.w, e.ang.r)
        local fPos, fAng = LocalToWorld(gPos, gAng, bonePos, boneAng)

        ghost:SetPos(fPos)
        ghost:SetAngles(fAng)
        gTaille:SetUnpacked(e.scale.x * k, e.scale.y * k, e.scale.z * k)
        gMat:Identity()
        gMat:Scale(gTaille)
        ghost:EnableMatrix("RenderMultiply", gMat)
        ghost:SetupBones()
        ghost:DrawModel()
    end

    ARK_GIZMO3D.Open({
        title = "Position : " .. accName,
        sub   = (scope == "global") and "Pour tous les joueurs" or "Pour ton personnage",
        modes = {
            {
                key = "move",
                label = "Déplacer",
                composition = "l2w",
                freezeAnchor = true,
                defaults = def,
                getAnchor = function()
                    local lp = LocalPlayer()
                    if not IsValid(lp) then return end
                    lp:SetupBones(BONE_USED_BY_ANYTHING, 0)
                    local bn = (ArkAccessoryOffsetEditing and ArkAccessoryOffsetEditing.bone) or defBone
                    -- même repli que le renderer : le bas du dos pour un objet de dos
                    local b = lp:LookupBone(bn) or lp:LookupBone(dos and OS_DOS_REPLI or "ValveBiped.Bip01_Head1")
                    if not b then return end
                    local m = lp:GetBoneMatrix(b)
                    if not m then return end
                    return m:GetTranslation(), m:GetAngles()
                end,
            },
        },
        values = { move = flat },

        -- callback par-frame : synchronise flat → nested (preview live sur
        -- l'objet porté) + fantôme si l'objet n'est pas porté
        drawGhost = function()
            syncLive()
            DrawGhostModel()
        end,

        extras = {
            fields = {
                scaleField("x", "Taille X"),
                scaleField("y", "Taille Y"),
                scaleField("z", "Taille Z"),
            },

        },

        onSave = function()
            local e = ArkAccessoryOffsetEditing
            if not e then return end
            NormaliserAngles(e)
            syncLive()
            -- sauvé quand même : on prévient, on n'empêche pas
            if not dos and OsDuBras(e.bone) and GrandObjet(modelPath) then AvertirBras(accName) end
            -- `dos` : marque lue par le rendu du dos, et par lui seul (voir
            -- ArkAccessoryOffsets:GetEffective). Absente, le réglage d'un sac
            -- serait ignoré ; posée sur un accessoire, elle le rendrait muet.
            local payload = util.TableToJSON({ pos = e.pos, ang = e.ang, scale = e.scale, bone = e.bone,
                dos = dos and true or nil })
            local msg = (scope == "global") and "ARK_AccessoryOffsets_GlobalSave" or "ARK_AccessoryOffsets_PersoSave"
            net.Start(msg)
                net.WriteString(modelPath)
                net.WriteString(payload)
            net.SendToServer()
            chat.AddText(Color(120, 220, 120), "[Position Accessoire] Sauvegardé"
                .. (scope == "global" and " pour tout le monde." or " (perso)."))
        end,

        onClose = function()
            CleanupGhost()
            ArkAccessoryOffsetEditing = nil

            -- rendre le corps : fin de la T-pose d'edition
            net.Start("ARK_AccessoryOffsets_TPose")
            net.WriteBool(false)
            net.SendToServer()
        end,
    })
end

-- ───────────── Éditeur gizmo MASQUE (boutique / NPC) ─────────────
-- Les masques équipables ("masque", modèles boutique/NPC) ne passent PAS par
-- le pipeline accessoire l2w : ils ont un placement de base historique
-- (ARK_MaskBaseTransform, os Head1 + rotations fixes, défini dans ark_img_cl).
-- On édite donc un DELTA ADDITIF par-dessus cette base, en composition "fru",
-- l'ancre du gizmo étant exactement ce placement de base → défaut nul = rendu
-- strictement inchangé. La preview live + la sauvegarde réutilisent l'infra
-- accessoire (ArkAccessoryOffsetEditing + ARK_AccessoryOffsets_*Save).

function ArkMask_OpenOffsetEditor(maskModel, scope)
    scope = scope or "global"
    if not maskModel or maskModel == "" then return end
    if not ARK_GIZMO3D or not ARK_GIZMO3D.Open then
        chat.AddText(Color(220, 100, 100), "[Position Masque] Module gizmo indisponible.")
        return
    end
    if not ARK_MaskBaseTransform then
        chat.AddText(Color(220, 100, 100), "[Position Masque] Renderer masque introuvable.")
        return
    end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- Fermer AVANT de construire l'état : ARK_GIZMO3D.Open commence par un
    -- Cleanup qui déclenche l'onClose de la session précédente, lequel remet
    -- ArkAccessoryOffsetEditing à nil — l'état tout juste bâti serait effacé
    -- et « Sauvegarder » n'enverrait plus rien.
    if ARK_GIZMO3D.IsOpen and ARK_GIZMO3D.IsOpen() then ARK_GIZMO3D.Close() end

    -- T-POSE le temps du placement : bras tendus, corps immobile — placer un
    -- brassard sur un bras qui pend le long du corps etait une torture. Le
    -- serveur revalide, et rend la pose a la fermeture (TTL en cas de crash).
    net.Start("ARK_AccessoryOffsets_TPose")
    net.WriteBool(true)
    net.SendToServer()

    -- l'éditeur prend la main : on ferme l'inventaire
    if ArkInventory and ArkInventory.CloseMenu and IsValid(ArkInventory.frame) then
        ArkInventory.CloseMenu()
    end

    -- valeurs de départ PERSO uniquement (jamais le global d'un autre) : si
    -- ce perso n'a aucune position pour ce masque -> tout à zéro (= baseline),
    -- cohérent avec le renderer perso-only.
    local vals
    do
        local po = ArkAccessoryOffsets.PlayerOffsets[LocalPlayer():SteamID64()]
        local d = po and po[maskModel]
        if not d and ArkAccessoryOffsets.GetMaskDefault then d = ArkAccessoryOffsets:GetMaskDefault(maskModel, LocalPlayer()) end
        if d then
            vals = {
                pos   = { x = d.pos and d.pos.x or 0, y = d.pos and d.pos.y or 0, z = d.pos and d.pos.z or 0 },
                ang   = { p = d.ang and d.ang.p or 0, w = d.ang and d.ang.w or 0, r = d.ang and d.ang.r or 0 },
                scale = { x = (d.scale and d.scale.x) or 1, y = (d.scale and d.scale.y) or 1, z = (d.scale and d.scale.z) or 1 },
                bone  = "ValveBiped.Bip01_Head1",
            }
        else
            vals = {
                pos   = { x = 0, y = 0, z = 0 },
                ang   = { p = 0, w = 0, r = 0 },
                scale = { x = 1, y = 1, z = 1 },
                bone  = "ValveBiped.Bip01_Head1",
            }
        end
    end

    local maskName = maskModel:match("([^/]+)%.mdl$") or "Masque"
    for _, cfg in pairs(ArkItemConfig or {}) do
        if cfg.model == maskModel and cfg.equipable == "masque" and cfg.name then maskName = cfg.name break end
    end
    local maskDefault = ArkAccessoryOffsets.GetMaskDefault and ArkAccessoryOffsets:GetMaskDefault(maskModel, LocalPlayer())
    local defaultMove = maskDefault and {
        x = maskDefault.pos.x, y = maskDefault.pos.y, z = maskDefault.pos.z,
        p = maskDefault.ang.p, w = maskDefault.ang.w, r = maskDefault.ang.r,
    } or { x = 0, y = 0, z = 0, p = 0, w = 0, r = 0 }

    -- table plate mutée en place par le gizmo (x/y/z/p/w/r)
    local flat = {
        x = vals.pos.x, y = vals.pos.y, z = vals.pos.z,
        p = vals.ang.p, w = vals.ang.w, r = vals.ang.r,
    }

    -- état live lu par le renderer masque (ark_img_cl) → preview sur le masque porté
    ArkAccessoryOffsetEditing = {
        modelPath = maskModel,
        scope     = scope,
        pos       = { x = flat.x, y = flat.y, z = flat.z },
        ang       = { p = flat.p, w = flat.w, r = flat.r },
        scale     = { x = vals.scale.x, y = vals.scale.y, z = vals.scale.z },
        bone      = "ValveBiped.Bip01_Head1",
    }

    local function syncLive()
        local e = ArkAccessoryOffsetEditing
        if not e then return end
        e.pos.x, e.pos.y, e.pos.z = flat.x, flat.y, flat.z
        e.ang.p, e.ang.w, e.ang.r = flat.p, flat.w, flat.r
    end

    local function scaleField(axis, label)
        return {
            label = label, min = 0.05, max = 10, decimals = 3, step = 0.05, color = SCALE_COL,
            -- repris par "Réinitialiser ce mode" (taille d'origine)
            default = maskDefault and maskDefault.scale[axis] or 1,
            get = function()
                local e = ArkAccessoryOffsetEditing
                return e and e.scale[axis] or 1
            end,
            set = function(v)
                local e = ArkAccessoryOffsetEditing
                if e then e.scale[axis] = v end
            end,
        }
    end

    -- fantôme : seulement si le masque n'est PAS équipé (sinon le vrai renderer
    -- fait déjà la preview live sur le masque porté)
    local ghost = nil
    local function CleanupGhost()
        if IsValid(ghost) then ghost:Remove() end
        ghost = nil
    end

    local function IsWorn(lp)
        return lp:GetNWString("ArkMaskModel", "") == maskModel
    end

    local function DrawGhostModel()
        local e = ArkAccessoryOffsetEditing
        if not e then return end
        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        if IsWorn(lp) then CleanupGhost() return end

        if not IsValid(ghost) or ghost._path ~= maskModel then
            CleanupGhost()
            ghost = ClientsideModel(maskModel, RENDERGROUP_OPAQUE)
            if not IsValid(ghost) then return end
            ghost:SetNoDraw(true)
            ghost._path = maskModel
        end

        -- même ancre (figée) que les poignées + math identique au renderer (fru)
        local basePos, baseAng = ARK_GIZMO3D.GetAnchor("move")
        if not basePos or not baseAng then return end

        local fPos = basePos
            + baseAng:Forward() * e.pos.x
            + baseAng:Right()   * e.pos.y
            + baseAng:Up()      * e.pos.z
        local fAng = Angle(baseAng.p, baseAng.y, baseAng.r)
        fAng:RotateAroundAxis(fAng:Up(),      e.ang.w)
        fAng:RotateAroundAxis(fAng:Right(),   e.ang.p)
        fAng:RotateAroundAxis(fAng:Forward(), e.ang.r)

        ghost:SetPos(fPos)
        ghost:SetAngles(fAng)
        local mat = Matrix()
        mat:Scale(Vector(e.scale.x, e.scale.y, e.scale.z))
        ghost:EnableMatrix("RenderMultiply", mat)
        ghost:SetupBones()
        ghost:DrawModel()
    end

    ARK_GIZMO3D.Open({
        title = "Position : " .. maskName,
        sub   = (scope == "global") and "Pour tous les joueurs" or "Pour ton personnage",
        modes = {
            {
                key = "move",
                label = "Déplacer",
                composition = "fru",
                freezeAnchor = true,
                defaults = defaultMove,
                getAnchor = function()
                    local lp = LocalPlayer()
                    if not IsValid(lp) then return end
                    lp:SetupBones(BONE_USED_BY_ANYTHING, 0)
                    return ARK_MaskBaseTransform(lp, lp:GetNWString("ArkMaskModel", ""))
                end,
            },
        },
        values = { move = flat },

        -- callback par-frame : sync flat → nested (preview live) + fantôme
        drawGhost = function()
            syncLive()
            DrawGhostModel()
        end,

        extras = {
            fields = {
                scaleField("x", "Taille X"),
                scaleField("y", "Taille Y"),
                scaleField("z", "Taille Z"),
            },
        },

        onSave = function()
            local e = ArkAccessoryOffsetEditing
            if not e then return end
            NormaliserAngles(e)
            syncLive()
            local payload = util.TableToJSON({ pos = e.pos, ang = e.ang, scale = e.scale, bone = e.bone })
            local msg = (scope == "global") and "ARK_AccessoryOffsets_GlobalSave" or "ARK_AccessoryOffsets_PersoSave"
            net.Start(msg)
                net.WriteString(maskModel)
                net.WriteString(payload)
            net.SendToServer()
            chat.AddText(Color(120, 220, 120), "[Position Masque] Sauvegardé"
                .. (scope == "global" and " pour tout le monde." or " (perso)."))
        end,

        onClose = function()
            CleanupGhost()
            ArkAccessoryOffsetEditing = nil

            -- rendre le corps : fin de la T-pose d'edition
            net.Start("ARK_AccessoryOffsets_TPose")
            net.WriteBool(false)
            net.SendToServer()
        end,
    })
end

