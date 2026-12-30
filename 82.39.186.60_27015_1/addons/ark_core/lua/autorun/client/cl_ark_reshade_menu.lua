-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_reshade_menu.lua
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

-- Panneau "Filtres graphiques" dans le menu contextuel (hold C).
-- Le joueur choisit un filtre shader (ou Aucun). RIEN activé de base.
-- Applique les presets de cl_ark_reshade.lua via les concommands.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local baseW = 1920
local function RS(v) return math.Round(v * (ScrW() / baseW)) end

local COL_BG      = Color(16, 17, 19, 245)
local COL_HEADER  = Color(22, 23, 26)
local COL_BORDER  = Color(48, 52, 60)
local COL_ROW     = Color(26, 28, 33)
local COL_ROW_HOV = Color(45, 52, 66)
local COL_ACTIVE  = Color(56, 120, 180)
local COL_TEXT    = Color(223, 226, 231)
local COL_DIM     = Color(138, 143, 151)
local COL_OFF     = Color(150, 90, 90)

local function lerpColor(t, a, b)
    t = math.Clamp(t, 0, 1)
    return Color(
        a.r + (b.r - a.r) * t,
        a.g + (b.g - a.g) * t,
        a.b + (b.b - a.b) * t,
        (a.a or 255) + ((b.a or 255) - (a.a or 255)) * t
    )
end

-- key = "" special pour Aucun (off). Sinon = nom du preset.
local FILTERS = {
    { key = "",         label = "Aucun",     desc = "Rendu par defaut (off)" },
    { key = "realiste", label = "Realiste",  desc = "Contraste + ombres, filmique" },
    { key = "reve",     label = "Reveur",    desc = "Doux, bloom, pastel" },
    { key = "doux",     label = "Doux",      desc = "Leger, equilibre" },
    { key = "anime",    label = "Anime",     desc = "Net, colore" },
    { key = "vif",      label = "Vif",       desc = "Punchy, satures" },
}

local function RefreshFonts()
    surface.CreateFont("ArkFilter_Title", { font = "Poppins SemiBold", size = RS(17), weight = 600, antialias = true })
    surface.CreateFont("ArkFilter_Btn",   { font = "Poppins",          size = RS(14), weight = 500, antialias = true })
    surface.CreateFont("ArkFilter_Sub",   { font = "Poppins",          size = RS(11), weight = 400, antialias = true })
end
RefreshFonts()
hook.Add("OnScreenSizeChanged", "ARK_Filter_Rescale", RefreshFonts)

local function currentKey()
    local on = GetConVar("ark_reshade")
    if not on or not on:GetBool() then return "" end
    local p = GetConVar("ark_rs_preset")
    return p and p:GetString() or ""
end

local function apply(key)
    if key == "" then
        RunConsoleCommand("ark_reshade", "0")
        RunConsoleCommand("ark_rs_preset", "")
    else
        RunConsoleCommand("ark_reshade_preset", key)
    end
    surface.PlaySound("ui/buttonclickrelease.wav")
end

local panel

local function BuildPanel()
    if IsValid(panel) then panel:Remove() end

    local rowH = RS(46)
    local pad  = RS(12)
    local headH = RS(44)
    local W = RS(250)
    local H = headH + pad + (#FILTERS * (rowH + RS(6))) - RS(6) + pad

    -- IMPORTANT : parenter au menu contextuel (couche plein ecran qui capte la souris).
    -- Sans ça, un popup separe est "sous" le context menu -> les clics ne passent pas.
    local parent = IsValid(g_ContextMenu) and g_ContextMenu or nil
    panel = vgui.Create("DPanel", parent)
    panel:SetSize(W, H)
    panel:SetPos(ScrW() - W - RS(30), (ScrH() - H) / 2)
    panel:SetMouseInputEnabled(true)
    if not parent then panel:MakePopup() end  -- fallback si g_ContextMenu absent
    panel.Paint = function(_, w, h)
        draw.RoundedBox(RS(10), 0, 0, w, h, COL_BG)
        draw.RoundedBoxEx(RS(10), 0, 0, w, headH, COL_HEADER, true, true, false, false)
        surface.SetDrawColor(COL_BORDER)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("Filtres graphiques", "ArkFilter_Title", RS(14), headH / 2, COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local y = headH + pad
    for _, f in ipairs(FILTERS) do
        local b = vgui.Create("DButton", panel)
        b:SetText("")
        b:SetPos(pad, y)
        b:SetSize(W - pad * 2, rowH)
        b.anim = 0
        b.Paint = function(self, w, h)
            local active = currentKey() == f.key
            self.anim = Lerp(FrameTime() * 12, self.anim, self:IsHovered() and 1 or 0)
            local base = f.key == "" and COL_OFF or COL_ROW
            local bg = active and COL_ACTIVE or lerpColor(self.anim, base, COL_ROW_HOV)
            draw.RoundedBox(RS(8), 0, 0, w, h, bg)
            if active then
                surface.SetDrawColor(255, 255, 255, 40)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end
            draw.SimpleText(f.label, "ArkFilter_Btn", RS(12), h / 2 - RS(8), COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(f.desc, "ArkFilter_Sub", RS(12), h / 2 + RS(9), active and Color(230, 238, 245) or COL_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if active then
                draw.SimpleText("✓", "ArkFilter_Btn", w - RS(14), h / 2, COL_TEXT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        b.DoClick = function() apply(f.key) end
        y = y + rowH + RS(6)
    end
end

hook.Add("OnContextMenuOpen", "ARK_Filter_MenuOpen", function()
    BuildPanel()
end)

hook.Add("OnContextMenuClose", "ARK_Filter_MenuClose", function()
    if IsValid(panel) then panel:Remove() end
end)

print("[ARK ReShade Menu] Panneau filtres charge (menu contextuel / hold C).")

