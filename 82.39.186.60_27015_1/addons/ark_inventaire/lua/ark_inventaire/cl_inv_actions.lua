-- oink.industries
-- lua source: addons/ark_inventaire/lua/ark_inventaire/cl_inv_actions.lua
if not CLIENT then return end
ARK_INV = ARK_INV or {}
local M = {}
ARK_INV.Actions = M

-- Toute confirmation relit la case et le personnage : une ancienne fenetre
-- ne doit pas agir sur un objet remplace entre-temps.
function M.Garde(slot, id)
    local cid = LocalPlayer():GetNWInt("CharacterId", 0)
    return function()
        if ARK_INV.Apercu or LocalPlayer():GetNWInt("CharacterId", 0) ~= cid then return end
        local vue = ARK_INV.Etat.Vue()
        local pile = vue and vue.bag[slot]
        local cfg = ARK_INV.Cat.Fiche(id)
        if pile and pile.item == id and cfg then return pile, cfg end
    end
end

function M.Detruire(slot, id)
    local verifier = M.Garde(slot, id)
    local pile, cfg = verifier()
    if not pile or cfg.no_destroy or cfg.scroll then return end
    local function confirmer()
        local actuel, fiche = verifier()
        if actuel and not fiche.no_destroy and not fiche.scroll then ARK_INV.Reseau.Detruire(slot, id) end
    end
    ARK_PAPIER.Confirm{title="Confirmer la destruction", text="Détruire définitivement cet objet et toute sa pile ?",
        confirm="Détruire", onConfirm=confirmer}
end

function M.Ouvrir(slot, id, preparer)
    local verifier = M.Garde(slot, id)
    local pile, cfg = verifier()
    if not pile then return end
    local menu = ARK_PAPIER.Menu()
    local function option(nom, fn)
        menu:AddOption(nom, function()
            local courant, fiche = verifier()
            if courant then fn(courant, fiche) end
        end)
    end
    if (pile.qty or 1) > 1 then
        option("Diviser la pile", function(courant)
            ARK_PAPIER.Prompt{title="Diviser la pile", text="Quantité à séparer (1 à " .. ((courant.qty or 1) - 1) .. ")", value="1", numeric=true, onConfirm=function(txt)
                local actuel = verifier()
                local n = tonumber(txt)
                if not actuel or not n or n ~= n or n == math.huge then return end
                n = math.floor(n)
                if n > 0 and n < (actuel.qty or 1) and n <= 9999 then ARK_INV.Reseau.Separer(slot, n, id) end
            end}
        end)
    end
    -- Meme question que le serveur : l'objet verrouille, ou l'exemplaire lie a
    -- ce personnage (achat boutique) qui n'a pas de copie libre a cote.
    local boutique = ArkInventoryUtils and ArkInventoryUtils.EstLieLocal and ArkInventoryUtils.EstLieLocal(id, 1)
    if not cfg.scroll and not cfg.no_sell and not cfg.no_hdv and not boutique and ArkHDV and ArkHDV.ShowSellPopup then
        option("Vendre à l'HDV", function(courant, fiche)
            if not fiche.no_sell and not fiche.no_hdv and not fiche.scroll then ArkHDV.ShowSellPopup(slot, id, courant.qty or 1) end
        end)
    end
    if istable(cfg.action) and isstring(cfg.action.libelle) and isstring(cfg.action.message) then
        option(cfg.action.libelle, function(_, fiche)
            if not istable(fiche.action) or not isstring(fiche.action.message) then return end
            net.Start(fiche.action.message) net.WriteUInt(slot, 16) net.SendToServer()
        end)
    end
    if ArkKatanaSkins and ArkKatanaSkins:PorteDesSkins(id) then
        option("Changer de skin", function()
            if not (ARK_INV.OuvrirSkins and ARK_INV.OuvrirSkins()) then RunConsoleCommand("ark_boutique_open_katana_skins") end
        end)
    end
    -- Ni masque (rendu perso seul) ni animal (compagnon, rien a placer sur le corps).
    if cfg.model and cfg.equipable ~= "masque" and cfg.equipable ~= "animal"
        and ArkAccessories and ArkAccessories.IsAccessoryType
        and ArkAccessories.IsAccessoryType(cfg.equipable) and LocalPlayer():IsSuperAdmin() and ArkAccessory_OpenOffsetEditor then
        option("Placement pour tous les joueurs", function(_, fiche)
            if not LocalPlayer():IsSuperAdmin() then return end
            ARK_INV.Fermer()
            ArkAccessory_OpenOffsetEditor(fiche.model, "global")
        end)
    end
    if not cfg.no_destroy and not cfg.scroll and not boutique then option("Détruire…", function() M.Detruire(slot, id) end) end
    -- Les extensions recoivent un menu compatible, dont les callbacks sont gardes.
    local proxy = setmetatable({}, {__index = function(_, key)
        if key == "AddOption" then
            return function(_, label, callback)
                return menu:AddOption(label, function() if verifier() and callback then callback() end end)
            end
        end
        -- Le menu papier n'est pas un panneau, mais une extension qui teste
        -- IsValid(menu) avant d'ajouter sa ligne doit le trouver valide. Sans
        -- cette reponse elle s'arretait sans bruit : c'est ainsi que le cadrage
        -- des icones avait disparu de ce menu le 08/09.
        if key == "IsValid" then return function() return true end end
        local value = menu[key]
        if type(value) == "function" then return function(_, ...) return value(menu, ...) end end
        return value
    end})
    hook.Run("ARK_InventorySlotMenu", proxy, slot, id)
    -- Le cadrage de l'icone n'est plus ajoute ici : la fiche l'offre en
    -- bouton direct au superadmin (« Cadrer l'icône », voir M.Principales).
    if preparer then return menu end
    menu:Open()
end

-- cadrage : le joueur est superadmin et la case montre le modele de l'objet
-- (decide par l'ecran, qui sait ce que la case dessine).
function M.Principales(cfg, position, more, id, cadrage)
    local actions = {}
    if cfg then
        if cfg.scroll or (cfg.document and cfg.document ~= "ech" and cfg.document ~= "san") then
            actions[#actions+1] = {"read", "Ouvrir"}
        elseif cfg.consommable and not cfg.equipable and not cfg.isSword then
            actions[#actions+1] = {"consume", "Utiliser"}
        end
        if cfg.equipable or cfg.isSword or cfg.isCanne then actions[#actions+1] = {"equip", "Équiper"} end
        local boutique = id and ArkInventoryUtils and ArkInventoryUtils.EstLieLocal and ArkInventoryUtils.EstLieLocal(id, 1)
        if not cfg.no_drop and not cfg.scroll and not boutique then actions[#actions+1] = {"drop", "Jeter au sol"}
        elseif cfg.scroll and ARK_Scroll_OpenDropDialog then actions[#actions+1] = {"drop", "Jeter au sol"} end
        if position then actions[#actions+1] = {"position", "Modifier la position"} end
        if cadrage then actions[#actions+1] = {"cadrage", "Cadrer l'icône"} end
        if more then actions[#actions+1] = {"more", "Autres actions"} end
    end
    actions[#actions+1] = {"close", "Fermer"}
    return actions
end

function M.Valeur(id, cle, base)
    if not isnumber(base) then return nil end
    if ArkInventory and ArkInventory.GetEquipStatValue then return ArkInventory.GetEquipStatValue(id, cle, base) end
    return tonumber(ARK_EQ and ARK_EQ.Values and ARK_EQ.Values["equip_" .. id .. "_" .. cle .. "_lv1"]) or base
end

function M.Totaux(vue)
    local total = {}
    local function ajouter(id)
        local cfg = ARK_INV.Cat.Fiche(id)
        for cle, base in pairs(cfg and cfg.stats or {}) do
            local valeur = M.Valeur(id, cle, base)
            if valeur then total[cle] = (total[cle] or 0) + valeur end
        end
    end
    if vue.main then ajouter(vue.main) end
    for slot, id in pairs(vue.equipment or {}) do if slot ~= "kunai_qty" and isstring(id) then ajouter(id) end end
    return total
end

function M.Comparaison(vue, id, cfg)
    if not cfg or not (cfg.equipable or cfg.isSword or cfg.isCanne) then return {} end
    local porte = (cfg.isSword or cfg.isCanne) and vue.main or (vue.equipment or {})[cfg.equipable]
    if cfg.equipable == "accessoire" and not (vue.equipment or {}).accessoire2 then porte = nil end
    if porte == id then return {} end
    local autre = ARK_INV.Cat.Fiche(porte)
    if porte and not autre then return {} end
    local cles, lignes = {}, {}
    for cle, val in pairs(cfg.stats or {}) do if isnumber(val) then cles[cle] = true end end
    for cle, val in pairs(autre and autre.stats or {}) do if isnumber(val) then cles[cle] = true end end
    local trie = {} for cle in pairs(cles) do trie[#trie+1] = cle end table.sort(trie)
    for _, cle in ipairs(trie) do
        local nouveau = M.Valeur(id, cle, (cfg.stats or {})[cle]) or 0
        local ancien = porte and M.Valeur(porte, cle, (autre and autre.stats or {})[cle]) or 0
        local delta = nouveau - (ancien or 0)
        if delta ~= 0 then
            local label = ArkInventory and ArkInventory.StatLabelFR and ArkInventory.StatLabelFR[cle] or cle
            local valeur = ArkInventory and ArkInventory.FormatStatValue and ArkInventory.FormatStatValue(cle, delta) or string.format("%+g", delta)
            lignes[#lignes+1] = {texte = label .. " : " .. valeur, gain = delta > 0}
        end
    end
    return lignes
end

function M.Raison(action, cfg, id)
    if action == "close" then return end
    if ARK_INV.Apercu then return "Actions désactivées dans l'aperçu" end
    if not cfg then return "Informations de l'objet en cours de chargement" end
    if (action == "delete" or action == "drop") and ArkInventoryUtils and ArkInventoryUtils.IsBoutiqueItemBase
        and ArkInventoryUtils.IsBoutiqueItemBase(id) then return "Objet de boutique protégé" end
    if (action == "delete" or action == "drop") and ArkInventoryUtils and ArkInventoryUtils.EstLieLocal
        and ArkInventoryUtils.EstLieLocal(id, 1) then return "Lié à ce personnage (achat boutique)" end
    if action == "equip" then
        if not cfg.isSword and not cfg.isCanne and not cfg.equipable then return "Cet objet ne s'équipe pas" end
        if ARK_CanEquipTier and not ARK_CanEquipTier(LocalPlayer():GetNWString("CharacterGrade", "genin"), id) then return "Grade insuffisant pour cet équipement" end
    elseif action == "delete" and (cfg.no_destroy or cfg.scroll) then return "Objet protégé contre la destruction"
    elseif action == "drop" and cfg.no_drop and not (cfg.scroll and ARK_Scroll_OpenDropDialog) then return "Cet objet ne peut pas être jeté" end
end

