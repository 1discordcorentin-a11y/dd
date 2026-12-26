-- oink.industries
-- lua source: addons/lbdh_specialites/lua/lbdh_specialites/cl_hud.lua
--[[---------------------------------------------------------------------------
    LBDH - Maîtrise des Spécialités
    DONNÉES CLIENT & NOTIFICATIONS

    - Miroir local des données du joueur (alimenté par sv_save.lua).
    - Notifications : montée de niveau, palier débloqué.

    Refait le 10/11 avec LimuleLib v3 : les deux annonces sont des pilules
    Limule.Notify.Show (en haut à droite, au-dessus des menus). L'ancien
    affichage maison (HUDPaint, polices Roboto, file de quatre cartes) est
    retiré. Une montée de niveau qui débloque un palier ne laisse qu'UNE
    pilule : les deux messages portent le même identifiant, le second remplace
    le premier. Sans la lib v3, le message part dans le chat, avec les sons de
    sh_config.lua.
-----------------------------------------------------------------------------]]

local cfg = LBDH_SPEC.Config

-- Miroir local : [specId] = { xp, level, playtime }
LBDH_SPEC.Client = LBDH_SPEC.Client or {}

--- Données locales d'une spécialité (toujours une table, jamais nil).
function LBDH_SPEC.GetClientData(specId)
    return LBDH_SPEC.Client[specId] or { xp = 0, level = 0, playtime = 0 }
end

-------------------------------------------------------------------------------
-- NOTIFICATIONS
-------------------------------------------------------------------------------

--- La version anglaise (lbdh_langue) traduit les textes au moment où ils sont
--- dessinés. Une pilule ou une fenêtre de la lib coupe son texte en lignes
--- avant de le dessiner : on le traduit donc avant de le lui donner.
function LBDH_SPEC.Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

local COL_TAG = Color(210, 160, 50)

--- Message au joueur : pilule LimuleLib v3 si elle tourne, sinon le chat.
--- @param genre string  "INFO", "SUCCESS", "WARN" ou "ERROR" (clés de Limule.NOTIFY).
--- @param id    string  Une pilule de même identifiant est remplacée.
--- @return boolean      Vrai si la pilule a été affichée.
function LBDH_SPEC.Notifier(texte, genre, duree, id)
    local L = Limule

    if L and L.Booted and not L.BootError and L.Notify and L.Notify.Show and L.NOTIFY then
        L.Notify.Show(LBDH_SPEC.Tr(texte), L.NOTIFY[genre] or L.NOTIFY.INFO, duree, id)
        return true
    end

    chat.AddText(COL_TAG, "[Spécialités] ", color_white, texte)
    return false
end

--- Annonce de progression. La lib joue son propre son ; sans elle, celui de
--- sh_config.lua.
local function Annoncer(specId, texte, duree, son)
    if LBDH_SPEC.Notifier(texte, "SUCCESS", duree, "lbdh_spec_" .. specId) then return end
    if son then surface.PlaySound(son) end
end

-------------------------------------------------------------------------------
-- RÉCEPTION DES DONNÉES
-------------------------------------------------------------------------------

-- Réglage de la progression (onglet Progression). Sans lui, le client
-- calculerait les seuils d'XP avec les valeurs par défaut de sh_config.lua et
-- afficherait des barres fausses.
net.Receive("lbdh_spec_tuning", function()
    LBDH_SPEC.Tuning.base     = net.ReadUInt(16)
    LBDH_SPEC.Tuning.perLevel = net.ReadUInt(16)
end)

-- Surcharges de limite. Seules les spécialités surchargées sont envoyées : les
-- autres gardent la valeur déduite de jobs.lua, que le client connaît déjà.
net.Receive("lbdh_spec_limits", function()
    local count = net.ReadUInt(8)

    LBDH_SPEC.Limits = {}

    for _ = 1, count do
        local specId = net.ReadString()
        LBDH_SPEC.Limits[specId] = net.ReadUInt(8)
    end
end)

net.Receive("lbdh_spec_full", function()
    local openMenu = net.ReadBool()

    -- Affichent les onglets d'administration. N'accordent aucun droit : le
    -- serveur revérifie la permission à chaque action reçue.
    LBDH_SPEC.IsAdmin  = net.ReadBool()
    LBDH_SPEC.IsTuning = net.ReadBool()   -- onglet Progression, accès nominatif

    local count = net.ReadUInt(8)

    LBDH_SPEC.Client = {}

    for _ = 1, count do
        local specId = net.ReadString()

        LBDH_SPEC.Client[specId] = {
            xp       = net.ReadUInt(32),
            level    = net.ReadUInt(16),
            playtime = net.ReadUInt(32),
        }
    end

    if openMenu and LBDH_SPEC.OpenMenu then
        LBDH_SPEC.OpenMenu()
    end
end)

net.Receive("lbdh_spec_update", function()
    local specId = net.ReadString()

    LBDH_SPEC.Client[specId] = {
        xp       = net.ReadUInt(32),
        level    = net.ReadUInt(16),
        playtime = net.ReadUInt(32),
    }

    -- Le menu ouvert se rafraîchit tout seul au prochain Paint.
end)

net.Receive("lbdh_spec_levelup", function()
    local specId = net.ReadString()
    local level  = net.ReadUInt(16)

    LBDH_SPEC.EnsureBuilt()

    local spec = LBDH_SPEC.Specialities[specId]
    if not spec then return end

    Annoncer(specId, string.format("Niveau %d atteint en %s", level, spec.name),
        cfg.NotifDuration, cfg.Sounds.LevelUp)
end)

net.Receive("lbdh_spec_tier", function()
    local specId = net.ReadString()
    local label  = net.ReadString()
    local level  = net.ReadUInt(16)

    LBDH_SPEC.EnsureBuilt()

    local spec = LBDH_SPEC.Specialities[specId]
    if not spec then return end

    -- Même phrase que l'ancienne notification du serveur (sv_rewards.lua), qui
    -- doublait cette annonce : elle n'est plus envoyée, celle-ci la remplace.
    Annoncer(specId, string.format(
        "Vous avez atteint le niveau %d en %s. La spécialité %s est désormais débloquée.",
        level, spec.name, label), 8, cfg.Sounds.Tier)
end)

