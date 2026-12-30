-- oink.industries
-- lua source: addons/ark_ui/lua/autorun/client/cl_ark_ui_derma.lua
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

-- ============================================================================
--  ARK_UI — les popups du jeu passent sous la charte
--
--  On réécrit les trois globales Derma (Query / StringRequest / Message) avec
--  les dialogues ARK_UI. Même signature : TOUT le serveur en hérite sans
--  qu'aucun addon ne soit touché — coffres, inventaire, HDV, forge, vente…
--
--  Ce fichier charge APRÈS ark_core (ordre alphabétique des addons) : c'est
--  bien notre version qui reste en place, et ark_core garde le skin des menus
--  contextuels, qui n'est pas concerné.
-- ============================================================================

if not CLIENT then return end
if not ARK_UI then return end   -- socle absent : on laisse les popups d'origine

local UI = ARK_UI

-- Un titre en Chinese Rocks tout en majuscules crie ; les appelants écrivent
-- « Confirmation » ou « CONFIRMATION » sans cohérence. On normalise en
-- Capitale simple : c'est le style des dialogues validés.
local function Titre(s)
    s = tostring(s or "")
    if s == "" then return nil end
    if s == string.upper(s) and #s > 3 then
        return string.upper(string.sub(s, 1, 1)) .. string.lower(string.sub(s, 2))
    end
    return s
end

-- mots qui rendent une action destructrice (bouton rouge, accent rouge)
local DANGER = { "detruire", "détruire", "supprim", "renvoy", "retirer",
                 "annuler la vente", "vider", "kick", "ban", "reset" }
local function EstDangereux(...)
    local blob = string.lower(table.concat({ ... }, " "))
    for _, m in ipairs(DANGER) do
        if string.find(blob, m, 1, true) then return true end
    end
    return false
end

-- ── Derma_Query(text, title, btn1, fn1, btn2, fn2, ...) ─────────────────────
function Derma_Query(text, title, ...)
    local args = { ... }
    local list = {}
    -- les paires (libellé, fonction) arrivent dans l'ordre GMod ; le premier
    -- bouton est l'action affirmative. Dans notre charte elle se place à
    -- DROITE : on inverse et on ne met en avant que celui-là.
    for i = 1, #args, 2 do
        local label = tostring(args[i] or "")
        local fn = args[i + 1]
        if label ~= "" then
            table.insert(list, 1, { label = label, fn = fn, primary = (i == 1) })
        end
    end
    if #list == 0 then
        list[1] = { label = "OK", primary = true }
    end

    local danger = EstDangereux(text, title, list[#list] and list[#list].label)
    local buttons = {}
    for i, b in ipairs(list) do
        buttons[i] = {
            label = b.label,
            style = b.primary and (danger and "danger" or "primary") or "ghost",
            onClick = b.fn,
        }
    end

    return UI.Dialog{
        title = Titre(title) or "Confirmation",
        text = text,
        danger = danger,
        buttons = buttons,
    }
end

-- ── Derma_StringRequest(title, text, default, onOk, onCancel, ok, cancel) ───
function Derma_StringRequest(title, text, default, onOk, onCancel, okText, cancelText)
    return UI.Prompt{
        title = Titre(title) or "Saisie",
        text = text,
        default = default,
        placeholder = default and "" or "…",
        confirm = okText or "VALIDER",
        cancel = cancelText or "ANNULER",
        onConfirm = onOk,
        onCancel = onCancel,
    }
end

-- ── Derma_Message(text, title, button) ──────────────────────────────────────
function Derma_Message(text, title, button)
    return UI.Alert{
        title = Titre(title) or "Information",
        text = text,
        button = button or "COMPRIS",
    }
end

-- ARK_POPUP reste appelable : certains addons passent par lui directement.
if ARK_POPUP then
    ARK_POPUP.Query         = Derma_Query
    ARK_POPUP.StringRequest = Derma_StringRequest
    ARK_POPUP.Message       = Derma_Message
end

