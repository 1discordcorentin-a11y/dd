-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_sec_confirm.lua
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

-- Toast de confirmation ARK_SEC : quand une commande staff sensible (setclan,
-- rpk...) demande la confirmation en deux etapes, le message chat est invisible
-- derriere le menu SAM plein ecran -> le staff croyait a un bouton bugue.
-- Ce bandeau est dessine PAR-DESSUS tout (SetDrawOnTop), ne bloque aucun clic,
-- et disparait a la confirmation ou a l'expiration de la fenetre.

if not CLIENT then return end

local function BuildFonts()
    local s = math.max(0.6, ScrH() / 1080)
    surface.CreateFont("ArkSecConfirm_Title", { font = "Chinese Rocks Rg", size = math.floor(30 * s), weight = 500, antialias = true })
    surface.CreateFont("ArkSecConfirm_Text",  { font = "Poppins",          size = math.floor(19 * s), weight = 500, antialias = true, extended = true })
end
BuildFonts()
hook.Add("OnScreenSizeChanged", "ARK_SecConfirm_Fonts", BuildFonts)

local COL_BG     = Color(24, 26, 34, 246)
local COL_ACCENT = Color(235, 150, 55)
local COL_TXT    = Color(228, 231, 238)

local toast

local function KillToast()
    if IsValid(toast) then toast:Remove() end
    toast = nil
    timer.Remove("ARK_SEC_ConfirmToast")
end

net.Receive("ARK_SEC_ConfirmAsk", function()
    local cmdName = net.ReadString()
    local win = net.ReadUInt(8)
    KillToast()

    local s = math.max(0.6, ScrH() / 1080)
    local w = math.floor(560 * s)
    local h = math.floor(96 * s)
    local expires = CurTime() + win

    toast = vgui.Create("DPanel")
    toast:SetSize(w, h)
    toast:SetPos(math.floor((ScrW() - w) / 2), math.floor(ScrH() * 0.10))
    toast:SetDrawOnTop(true)               -- dessine au-dessus du menu SAM (popup)
    toast:SetMouseInputEnabled(false)      -- ne mange AUCUN clic
    toast:SetKeyboardInputEnabled(false)

    toast.Paint = function(_, pw, ph)
        draw.RoundedBox(math.floor(10 * s), 0, 0, pw, ph, COL_BG)
        surface.SetDrawColor(COL_ACCENT)
        surface.DrawOutlinedRect(0, 0, pw, ph, 2)

        draw.SimpleText("CONFIRMATION REQUISE — " .. string.upper(cmdName), "ArkSecConfirm_Title",
            pw / 2, math.floor(24 * s), COL_ACCENT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Action sensible : re-clique sur le bouton (mêmes valeurs) pour confirmer.",
            "ArkSecConfirm_Text", pw / 2, math.floor(54 * s), COL_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- barre de temps restante
        local frac = math.Clamp((expires - CurTime()) / math.max(1, win), 0, 1)
        draw.RoundedBox(2, math.floor(14 * s), ph - math.floor(12 * s),
            math.floor((pw - 28 * s) * frac), math.floor(5 * s), COL_ACCENT)
    end

    surface.PlaySound("buttons/button17.wav")

    timer.Create("ARK_SEC_ConfirmToast", win, 1, KillToast)
end)

net.Receive("ARK_SEC_ConfirmDone", function()
    KillToast()
    surface.PlaySound("buttons/button14.wav")
end)

