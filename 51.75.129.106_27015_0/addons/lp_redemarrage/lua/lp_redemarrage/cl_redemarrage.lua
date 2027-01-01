-- oink.industries
-- lua source: addons/lp_redemarrage/lua/lp_redemarrage/cl_redemarrage.lua
--[[-------------------------------------------------------------------------
    lp_redemarrage : client — préavis (bandeau en haut de l'écran, chat, son) et compte à rebours final
    Style lp_hud (bleu nuit opaque, Manrope) si lp_hud est présent ; sinon polices et couleurs de secours.
---------------------------------------------------------------------------]]
local R = LPReboot
local cfg = R.Config

local H = LPHud
local function S(v) return H and H.S and H.S(v) or math.floor(v * math.max(0.6, ScrH() / 1080) + 0.5) end
local function coul(nom, defaut)
    local c = H and H.Config and H.Config.Couleurs and H.Config.Couleurs[nom]
    c = c or defaut
    return Color(c[1], c[2], c[3])
end
local FOND, BORD = coul("Fond", { 11, 20, 40 }), coul("Bord", { 34, 48, 77 })
local TEXTE, GRIS, ROUGE = coul("Texte", { 243, 239, 227 }), coul("TexteGris", { 155, 164, 185 }), coul("Rouge", { 229, 72, 77 })

local polices = {}
local function police(nom, poids, taille)
    if H and H.Police then return H.Police("Reboot" .. nom, poids, taille) end
    if not polices[nom] then
        surface.CreateFont("LPReboot." .. nom, { font = "Manrope", size = S(taille), weight = poids, extended = true, antialias = true })
        polices[nom] = "LPReboot." .. nom
    end
    return polices[nom]
end
local P_TITRE, P_SOUS, P_GRAND
local function creerPolices()
    P_TITRE = police("Titre", 700, 19)
    P_SOUS  = police("Sous", 500, 14)
    P_GRAND = police("Grand", 800, 96)
end
creerPolices()
hook.Add("LPHud_Echelle", "LPReboot", creerPolices)
hook.Add("OnScreenSizeChanged", "LPReboot", function() polices = {} creerPolices() end)

---------------------------------------------------------------- état
local visibleJusqua, raison, annule = 0, "", false
local function fin() return GetGlobal2Float("LPReboot_Fin", 0) end
local function restant() local f = fin() return f > 0 and (f - CurTime()) or nil end

net.Receive("LPReboot.Avis", function()
    local s = net.ReadUInt(17)
    local r = net.ReadString()
    if s == 0 then
        visibleJusqua, annule = 0, true
        chat.AddText(ROUGE, "[Serveur] ", TEXTE, "Le redémarrage prévu est annulé.")
        surface.PlaySound("buttons/button14.wav")
        return
    end
    annule, raison = false, r
    visibleJusqua = RealTime() + 10
    local suite = s <= (cfg.BlocageActivites or 0) and " Les braquages et go-fast sont fermés jusqu'au redémarrage." or ""
    local titre = (r == "Arrêt demandé depuis le panel" or GetGlobal2Bool("LPReboot_Arret",false)) and "Arrêt" or "Redémarrage"
    chat.AddText(ROUGE, "[Serveur] ", TEXTE, titre .. " du serveur dans " .. R.FormatDuree(s) .. ". Termine ta scène et mets tes affaires à l'abri." .. suite,
        (r ~= "" and GRIS or TEXTE), (r ~= "" and (" (" .. r .. ")") or ""))
    surface.PlaySound("buttons/blip1.wav")
end)

---------------------------------------------------------------- dessin
local dernierTic = -1
-- Le rendu plein écran est assuré par lp_reconnexion si les deux addons sont présents.
function R.Finale()
    local r = restant()
    local duree = GetGlobal2Bool("LPReboot_Arret",false) and 12 or (cfg.CompteARebours or 10)
    if annule or not r or duree <= 0 or r > duree or r < -2 then return end
    return math.max(0, r), duree, GetGlobal2String("LPReboot_Motif", raison)
end

hook.Add("HUDPaint", "LPReboot", function()
    R.BandeauBas = nil                                  -- bas du bandeau (lu par le plan Vigipirate pour se placer dessous)
    local r = restant()
    if not r or annule then return end
    if r < -5 then return end
    if LPReconnexionPleinEcran and R.Finale() then
        local n = math.ceil(r)
        if n > 0 and n ~= dernierTic then dernierTic = n surface.PlaySound("buttons/button16.wav") end
        return
    end
    local W, Ht = ScrW(), ScrH()

    -- bandeau : 10 s après chaque préavis, et en continu pendant la dernière minute
    if RealTime() < visibleJusqua or r <= 60 then
        local w, h = S(560), S(66)
        local x, y = (W - w) / 2, (LPHud and LPHud.HautY) and LPHud.HautY("redemarrage", h, 10) or S(22)   -- file commune (lp_hud 2.3.11)
        local disposition = LPHud and LPHud.Disposition
        if disposition then disposition.Debut("redemarrage", x, y, w, h, 0.5, 0) end
        R.BandeauBas = y + h
        draw.RoundedBox(S(12), x - 1, y - 1, w + 2, h + 2, BORD)
        draw.RoundedBox(S(12), x, y, w, h, FOND)
        local pulse = 0.55 + 0.45 * math.abs(math.sin(RealTime() * 3))
        local orFin = Color(198,163,94)
        draw.RoundedBox(S(5), x + S(20), y + h / 2 - S(5), S(10), S(10), ColorAlpha(orFin, 255 * pulse))
        local sec = math.max(0, math.ceil(r))
        local mm = string.format("%d:%02d", math.floor(sec / 60), sec % 60)
        draw.SimpleText(GetGlobal2Bool("LPReboot_Arret",false) and "Arrêt du serveur" or "Redémarrage du serveur", P_TITRE, x + S(44), y + S(14), TEXTE)
        draw.SimpleText(mm, P_TITRE, x + w - S(20), y + S(14), orFin, TEXT_ALIGN_RIGHT)
        local sous = raison ~= "" and raison
            or (r <= (cfg.BlocageActivites or 0) and "Termine ta scène · braquages et go-fast fermés" or "Termine ta scène et mets tes affaires à l'abri")
        surface.SetFont(P_SOUS)
        if surface.GetTextSize(sous) > w - S(64) then sous = "Termine ta scène et mets tes affaires à l’abri." end
        draw.SimpleText(sous, P_SOUS, x + S(44), y + S(40), GRIS)
        if disposition then disposition.Fin() end
    end

    -- grand compte à rebours au centre
    local n = math.ceil(r)
    if n >= 1 and n <= (cfg.CompteARebours or 10) then
        local frac = r - math.floor(r)
        local a = 255 * math.Clamp(frac * 1.6, 0, 1)
        draw.SimpleText(tostring(n), P_GRAND, W / 2, Ht * 0.38, ColorAlpha(TEXTE, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(GetGlobal2Bool("LPReboot_Arret",false) and "Arrêt du serveur" or "Redémarrage du serveur", P_SOUS, W / 2, Ht * 0.38 + S(64), ColorAlpha(GRIS, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if n ~= dernierTic then dernierTic = n surface.PlaySound("buttons/button16.wav") end
    end
end)

