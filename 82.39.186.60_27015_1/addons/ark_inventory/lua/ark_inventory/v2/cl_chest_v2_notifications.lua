-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/v2/cl_chest_v2_notifications.lua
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

local Toasts = {}
local TOAST_LIFE = 6
local TOAST_FADE = 0.4

-- couleur de l'action : on lit le mouvement d'un coup d'œil
local actions = {
    OPEN          = { label = "a ouvert",  col = "INFO"    },
    CLOSE         = { label = "a fermé",   col = "DIM"     },
    TAKE          = { label = "a retiré",  col = "WARN"    },
    DEPOSIT       = { label = "a déposé",  col = "SUCCESS" },
    RYOS_DEPOSIT  = { label = "a déposé",  col = "GOLD"    },
    RYOS_WITHDRAW = { label = "a retiré",  col = "GOLD"    },
    DESTROY       = { label = "a détruit", col = "DANGER"  },
}

local function Push(chestName, fromName, action, itemID, qty)
    local def = actions[action]
    local detail
    if action == "RYOS_DEPOSIT" or action == "RYOS_WITHDRAW" then
        detail = string.Comma(qty or 0) .. " ryos"
    elseif itemID and itemID ~= "" then
        local cfg = ArkItemConfig and ArkItemConfig[itemID]
        detail = string.format("%dx %s", qty or 1, cfg and cfg.name or itemID)
    end

    table.insert(Toasts, {
        chest  = chestName or "Coffre",
        from   = fromName or "?",
        label  = def and def.label or action,
        accent = def and def.col or "INFO",
        detail = detail,
        spawn  = SysTime(),
    })
end

net.Receive("ArkChestV2_Notify", function()
    local cName  = net.ReadString()
    local from   = net.ReadString()
    local action = net.ReadString()
    local item   = net.ReadString()
    local qty    = net.ReadUInt(16)
    Push(cName, from, action, item, qty)
end)

-- couleurs scratch : un HUDPaint n'alloue pas (voir OPTIMISATION.md)
local sc1, sc2, sc3, sc4 = Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0)
local function C(sc, col, a)
    sc.r, sc.g, sc.b, sc.a = col.r, col.g, col.b, a
    return sc
end

hook.Add("HUDPaint", "ArkChestV2_Toasts", function()
    if #Toasts == 0 then return end
    local UI = ARK_UI
    if not UI then return end

    local S = UI.S
    local now = SysTime()
    local W, H = S(320), S(62)
    local pad  = S(14)
    local x    = ScrW() - W - S(28)
    local y    = ScrH() - S(220)

    local i = 1
    while i <= #Toasts do
        local t = Toasts[i]
        local age = now - t.spawn
        if age > TOAST_LIFE then
            table.remove(Toasts, i)
        else
            local a = 1
            local slide = 0
            if age < TOAST_FADE then
                a = age / TOAST_FADE
                slide = (1 - UI.EaseOut(a)) * S(40)   -- entrée par la droite
            elseif age > TOAST_LIFE - TOAST_FADE then
                a = (TOAST_LIFE - age) / TOAST_FADE
            end

            local accent = UI[t.accent] or UI.INFO
            local px = x + slide

            UI.Shadow(S(UI.R.md), px, y, W, H, C(sc1, UI.SHADOW, 150 * a), S(18), S(24))
            UI.Draw(S(UI.R.md), px, y, W, H, C(sc2, UI.SURFACE_2, 245 * a))
            UI.AccentBar(px, y, H, C(sc3, accent, 255 * a), UI.R.md)

            draw.SimpleText(UI.Clip(t.chest, UI.F("Small"), W - pad * 2),
                UI.F("Small"), px + pad, y + S(10), C(sc4, UI.TEXT, 255 * a))
            draw.SimpleText(t.from .. " " .. t.label,
                UI.F("Tiny"), px + pad, y + S(30), C(sc4, UI.MUTED, 235 * a))
            if t.detail then
                draw.SimpleText(t.detail, UI.F("Tiny"),
                    px + W - pad, y + S(30), C(sc4, accent, 245 * a), TEXT_ALIGN_RIGHT)
            end

            y = y - H - S(8)
            i = i + 1
        end
    end
end)

net.Receive("ArkChestV2_ForceClose", function()

    if ArkChests and ArkChests.CloseUI then ArkChests.CloseUI() end
    hook.Run("ArkChestV2_OnForceClose")
end)

