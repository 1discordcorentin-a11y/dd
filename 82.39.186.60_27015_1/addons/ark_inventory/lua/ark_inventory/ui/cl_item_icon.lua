-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/ui/cl_item_icon.lua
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

local MAT_CACHE = setmetatable({}, { __mode = "v" })
-- UN FICHIER ABSENT LE RESTE. Un materiau introuvable etait redemande a CHAQUE
-- appel (le cache le jetait parce qu'en erreur) : Material() refait alors la
-- recherche dans tout le contenu monte, et la fiche de survol d'un coffre
-- l'appelle a chaque image. On retient l'absence pour la session.
local MANQUE = {}

local function materialFor(path)
    if MANQUE[path] then return MANQUE[path] end
    local m = MAT_CACHE[path]
    if not m then
        m = Material(path, "smooth mips noclamp")
        if m:IsError() then
            MANQUE[path] = m
        else
            MAT_CACHE[path] = m
        end
    end
    return m
end

-- Le survol du coffre dessine l'icone directement avec surface. Le resolveur
-- reste partage avec les DImage afin qu'une fiche et sa case montrent toujours
-- exactement le meme fichier, avec le meme cache de Material.
function ArkInventory_GetItemIconMaterial(itemID)
    local stem
    if ArkItem_GetIconStem then
        stem = ArkItem_GetIconStem(itemID)
    else
        local cfg = ArkItemConfig and ArkItemConfig[itemID]
        stem = (cfg and isstring(cfg.icon) and cfg.icon ~= "") and cfg.icon or ("ark_entities/" .. tostring(itemID))
    end

    local m = materialFor(stem .. ".vmt")
    if not m:IsError() then return m end
    m = materialFor(stem .. ".png")
    if not m:IsError() then return m end
    return nil
end

-- ── LA VIGNETTE CUITE, POUR TOUTES LES CASES ────────────────────────────
--
-- Les coffres et le coffre-banque montraient chaque objet par un DModelPanel :
-- un modele charge (parfois de force, depuis le disque), une entite et une
-- passe 3D PAR CASE ET PAR IMAGE. Ouvrir un coffre de cent objets chargeait
-- cent modeles dans la meme image — le jeu semblait sur le point de planter.
--
-- Le nouvel inventaire cuit chaque modele UNE fois dans une texture, une
-- cuisson a la fois, et partage ces vignettes (ARK_INV.DessinerVignette) : une
-- case ne coute plus que le dessin d'une image, et les objets apparaissent un
-- a un au lieu de geler l'ecran. La fenetre qui affiche des vignettes fait
-- avancer la cuisson dans son Think (ARK_INV.ChargerVignette).
function ArkInventory_VignettesDisponibles()
    return ARK_INV ~= nil and isfunction(ARK_INV.DessinerVignette) and isfunction(ARK_INV.ChargerVignette)
end

local COUL_ATTENTE = Color(200, 208, 220, 160)

--- Panneau qui remplit `parent` et y dessine la vignette de l'objet.
--- Tant qu'elle se prepare, trois points pulsent a sa place.
function ArkInventory_CreerVignette(parent, itemID, cfg)
    local p = vgui.Create("DPanel", parent)
    p:Dock(FILL)
    p:SetMouseInputEnabled(false)
    p:SetPaintBackground(false)
    p.ArkItemID, p.ArkCfg = itemID, cfg
    p.Paint = function(self, w, h)
        local dessiner = ARK_INV and ARK_INV.DessinerVignette
        if not dessiner or not self.ArkCfg then return end
        local m = math.floor(math.min(w, h) * 0.08)
        if dessiner(self.ArkCfg, self.ArkItemID, m, m, w - 2 * m, h - 2 * m) then return end
        -- pas encore prete : on le DIT, une case vide ferait croire l'objet absent
        COUL_ATTENTE.a = 110 + 90 * math.abs(math.sin(RealTime() * 3))
        draw.SimpleText("•••", "DermaDefaultBold", w * 0.5, h * 0.5, COUL_ATTENTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return p
end

function ArkInventory_SetItemIcon(img, itemID)
    if not IsValid(img) then return false end
    local m = ArkInventory_GetItemIconMaterial(itemID)
    if m then
        img:SetMaterial(m)
        return true
    end

    img:SetImage("ark_inventory/ark_bag/ark_rempli_slot.png")
    return false
end

