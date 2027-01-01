-- oink.industries
-- lua source: addons/lp_afk/lua/darkrp_modules/lp_afk/cl_afk.lua
--[[-------------------------------------------------------------------------
    Liberty Paris • pause AFK — interface 2.0 (25/12/2026)
    Affichage seulement : le serveur reste seul responsable de la pause et de la reprise.
      1. avertissement « Passage AFK » (pastille en haut à droite)
      2. écran de pause (jeu flouté, chrono, bouton Reprendre, liens en bas)
    Polices : « LP Condensee » (pack Liberty Paris - Polices). Si elles ne sont pas installées,
    l'interface passe toute seule sur Manrope.
---------------------------------------------------------------------------]]
local H   = LPHud or {}
local cfg = H.Config or {}
local floor, ceil, max, min = math.floor, math.ceil, math.max, math.min

---------------------------------------------------------------- échelle (référence 1080p)
local echelle = 1
local function calculer() echelle = max(0.6, ScrH() / 1080 * (cfg.Echelle or 1)) end
calculer()
local function S(v) return floor(v * echelle + 0.5) end

---------------------------------------------------------------- couleurs
local encre   = Color(14, 17, 24)
local ivoire  = Color(244, 241, 234)
local gris    = Color(244, 241, 234, 170)
local doux    = Color(244, 241, 234, 110)
local filet   = Color(244, 241, 234, 40)
local orLP    = Color(216, 178, 110)
local lumiere = Color(239, 209, 147)
local rouge   = Color(232, 97, 107)
local voile   = Color(8, 11, 18, 175)
local voileSeul = Color(8, 11, 18, 225)     -- sans flou : voile plus dense
local pastille  = Color(14, 17, 24, 228)

---------------------------------------------------------------- polices
local P, condensee = {}, false
local mesures = {}                           -- cache des textes espacés, vidé quand les polices changent
local function manrope(poids)
    return (cfg.Polices and cfg.Polices[poids]) or "Roboto"
end
local function police(nom, def)
    surface.CreateFont("LPAFK." .. nom, def)
    P[nom] = "LPAFK." .. nom
end
local function polices()
    -- Une police absente est remplacée par celle du jeu : même largeur qu'un nom inventé → pack pas à jour.
    surface.CreateFont("LPAFK.TestA", { font = "LP Condensee ExtraBold", size = 40, weight = 800 })
    surface.CreateFont("LPAFK.TestB", { font = "LP Police Absente 0", size = 40, weight = 800 })
    surface.SetFont("LPAFK.TestA") local a = surface.GetTextSize("REPRENDRE 0123456789")
    surface.SetFont("LPAFK.TestB") local b = surface.GetTextSize("REPRENDRE 0123456789")
    condensee = a ~= b
    local function titre(nom, taille, poids)
        if condensee then
            police(nom, { font = poids >= 800 and "LP Condensee ExtraBold" or "LP Condensee Bold", size = S(taille),
                weight = poids >= 800 and 800 or 700, extended = true, antialias = true })
        else
            police(nom, { font = manrope(poids), size = S(taille * 0.72), weight = poids, extended = true, antialias = true })
        end
    end
    titre("Chrono", 112, 800)
    titre("Etiquette", 19, 700)
    titre("Bouton", 23, 800)
    titre("Lien", 17, 700)
    titre("Secondes", 34, 800)
    titre("Alerte", 17, 700)
    police("Corps", { font = manrope(600), size = S(15), weight = 600, extended = true, antialias = true })
    police("Note",  { font = manrope(500), size = S(13), weight = 500, extended = true, antialias = true })
    police("Petit", { font = manrope(500), size = S(12), weight = 500, extended = true, antialias = true })
    mesures = {}
end
polices()

---------------------------------------------------------------- texte
local function texte(t, f, x, y, c, align)
    draw.SimpleText(t, f, x, y, c, align or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
-- Texte en capitales espacées (les polices du jeu n'ont pas de réglage d'approche).
local function mesurer(t, f, pas)
    local cle = f .. "\0" .. pas .. "\0" .. t
    local m = mesures[cle]
    if m then return m end
    surface.SetFont(f)
    m = { n = 0, w = 0 }
    for car in string.gmatch(t, "[%z\1-\127\194-\244][\128-\191]*") do
        local w, h = surface.GetTextSize(car)
        m.n = m.n + 1
        m[m.n] = { car, m.w }
        m.w = m.w + w + pas
        m.h = h
    end
    m.w = max(0, m.w - pas)
    m.h = m.h or 0
    mesures[cle] = m
    return m
end
local function espace(t, f, x, y, c, align, pas)
    local m = mesurer(t, f, pas)
    if align == TEXT_ALIGN_CENTER then x = x - m.w / 2 elseif align == TEXT_ALIGN_RIGHT then x = x - m.w end
    surface.SetFont(f)
    surface.SetTextColor(c.r, c.g, c.b, c.a)
    local yy = floor(y - m.h / 2)
    for i = 1, m.n do
        surface.SetTextPos(floor(x + m[i][2]), yy)
        surface.DrawText(m[i][1])
    end
    return m.w
end
local function rect(x, y, w, h, c)
    surface.SetDrawColor(c.r, c.g, c.b, c.a)
    surface.DrawRect(x, y, w, h)
end

-- Chrono : chaque chiffre a sa case, rien ne bouge d'une seconde à l'autre.
local caseChiffre, caseDeux
local function chrono(cx, cy, t)
    local f = P.Chrono
    if not caseChiffre then
        surface.SetFont(f)
        caseChiffre = 0
        for i = 0, 9 do caseChiffre = max(caseChiffre, (surface.GetTextSize(tostring(i)))) end
        caseDeux = surface.GetTextSize(":") + S(6)
        caseChiffre = caseChiffre + S(2)
    end
    local s = string.format("%02d:%02d:%02d", floor(t / 3600), floor(t / 60) % 60, t % 60)
    local total = 0
    for i = 1, #s do total = total + (s:sub(i, i) == ":" and caseDeux or caseChiffre) end
    local x = cx - total / 2
    for i = 1, #s do
        local car = s:sub(i, i)
        local w = car == ":" and caseDeux or caseChiffre
        texte(car, f, x + w / 2, cy, ivoire, TEXT_ALIGN_CENTER)
        x = x + w
    end
end

---------------------------------------------------------------- 1. avertissement
local echeance, dernierTic
local visibilite, reste = 0, 0

net.Receive("LPAFK.Alerte", function()
    local fin = net.ReadFloat()
    echeance = fin > 0 and fin or nil
    dernierTic = nil
    if echeance and echeance - CurTime() > 10 then
        LocalPlayer():EmitSound("buttons/lightswitch2.wav", 0, 115, 0.12)
    end
end)

hook.Add("Think", "LPAFK.Alerte", function()
    if not echeance and visibilite == 0 then return end
    local p = LocalPlayer()
    if not IsValid(p) then return end
    if echeance then
        reste = max(0, echeance - CurTime())
        local secondes = ceil(reste)
        if secondes <= 10 and secondes ~= dernierTic then
            dernierTic = secondes
            p:EmitSound("buttons/button17.wav", 0, 145, 0.04 + (10 - secondes) * 0.016)
        end
        if reste == 0 or p:getDarkRPVar("AFK") then echeance = nil end
    end
    visibilite = math.Approach(visibilite, echeance and 1 or 0, FrameTime() * 4)
end)

local function progression()
    return visibilite * visibilite * (3 - 2 * visibilite)
end

local LARGEUR, HAUTEUR = 232, 46
-- Les notifications de lp_hud se décalent sous la pastille.
if LPHud then
    function LPHud.HauteurAlerteAFK()
        local D = LPHud.Disposition
        if D and D.Deplace and D.Deplace("afk") then return 0 end
        return S(HAUTEUR + 8) * progression() * (D and D.Taille and D.Taille("afk") or 1)
    end
end

hook.Add("HUDPaint", "LPAFK.Alerte", function()
    if visibilite == 0 then return end
    local a = progression()
    local w, h = S(LARGEUR), S(HAUTEUR)
    local x = ScrW() - S(28) - w + S(24 * (1 - a))
    local y = S(28) + (H.DecalageNotifs and H.DecalageNotifs() or 0)
    local D = H.Disposition
    if D and D.Debut then D.Debut("afk", x, y, w, h, 1, 0) end
    local urgent = reste <= 10
    local accent = urgent and rouge or lumiere
    surface.SetAlphaMultiplier(a)
    draw.RoundedBox(S(7), x, y, w, h, filet)
    draw.RoundedBox(S(6), x + 1, y + 1, w - 2, h - 2, pastille)
    texte(tostring(ceil(reste)), P.Secondes, x + S(30), y + h / 2 - S(2), accent, TEXT_ALIGN_CENTER)
    rect(x + S(58), y + S(11), 1, h - S(22), filet)
    espace("PASSAGE AFK", P.Alerte, x + S(70), y + S(15), ivoire, TEXT_ALIGN_LEFT, S(1.6))
    texte("Bouge pour rester en jeu", P.Petit, x + S(70), y + S(31), gris)
    local lw = w - S(14)
    rect(x + S(7), y + h - S(4), lw, S(2), filet)
    rect(x + S(7), y + h - S(4), lw * min(1, reste / 60), S(2), accent)
    surface.SetAlphaMultiplier(1)
    if D and D.Fin then D.Fin() end
end)

---------------------------------------------------------------- 2. écran de pause
local avecFlou = CreateClientConVar("lp_afk_flou", "1", true, false, "Écran de pause AFK : flouter le jeu (0 = simple voile sombre)")
local matFlou = Material("pp/blurscreen")
local function fondPause(w, h)
    if avecFlou:GetBool() and not matFlou:IsError() then
        surface.SetMaterial(matFlou)
        surface.SetDrawColor(255, 255, 255, 255)
        for i = 1, 3 do
            matFlou:SetFloat("$blur", i * 1.7)
            matFlou:Recompute()
            render.UpdateScreenEffectTexture()
            surface.DrawTexturedRect(0, 0, w, h)
        end
        rect(0, 0, w, h, voile)
    else
        rect(0, 0, w, h, voileSeul)
    end
end

local function urlPropre(url)
    if not url or url == "" then return nil end
    if not url:find("^https?://") then url = "https://" .. url end
    return url
end

-- Les liens ouvrent le navigateur sans envoyer la commande de retour.
local function lien(parent, nom, url)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetCursor("hand")
    b:SetTooltip(url)
    local m = mesurer(nom, P.Lien, S(2))
    b:SetSize(ceil(m.w) + S(16), S(32))
    b.DoClick = function() gui.OpenURL(url) end
    b.Paint = function(self, w, h)
        local actif = self:IsHovered()
        espace(nom, P.Lien, w / 2, h / 2 - S(1), actif and ivoire or gris, TEXT_ALIGN_CENTER, S(2))
        if actif then rect(S(8), h - S(5), w - S(16), max(1, S(1.5)), orLP) end
    end
    return b
end

local panneau
local function creer()
    local cadre = vgui.Create("DPanel")
    panneau = cadre
    cadre:SetSize(ScrW(), ScrH())
    cadre:MakePopup()
    cadre:SetKeyboardInputEnabled(false)
    cadre:SetAlpha(0)
    cadre:AlphaTo(255, 0.22)
    local cx, cy = floor(ScrW() / 2), floor(ScrH() / 2)

    local bouton = vgui.Create("DButton", cadre)
    bouton:SetText("")
    bouton:SetCursor("hand")
    bouton:SetSize(S(236), S(44))
    bouton:SetPos(cx - S(118), cy + S(72))
    bouton.DoClick = function() RunConsoleCommand("lp_afk_retour") end
    local survol, teinte = 0, Color(0, 0, 0)
    bouton.Paint = function(self, w, h)
        survol = math.Approach(survol, self:IsHovered() and 1 or 0, FrameTime() * 7)
        teinte.r = Lerp(survol, ivoire.r, lumiere.r)
        teinte.g = Lerp(survol, ivoire.g, lumiere.g)
        teinte.b = Lerp(survol, ivoire.b, lumiere.b)
        draw.RoundedBox(S(8), 0, 0, w, h, teinte)
        espace("REPRENDRE", P.Bouton, w / 2, h / 2 + (self:IsDown() and S(1) or 0), encre, TEXT_ALIGN_CENTER, S(1.4))
    end

    -- Liens : une ligne de texte en bas de l'écran.
    local f4 = cfg.F4 or {}
    local boutique = (Prometheus and Prometheus.WebsiteUrl) or f4.BoutiqueURL
    local liste = {}
    for _, l in ipairs({
        { "SITE WEB",  urlPropre(f4.SiteURL or "https://libertyparis-rp.fr/") },
        { "BOUTIQUE",  urlPropre(boutique) },
        { "DISCORD",   urlPropre(f4.DiscordURL) },
        { "RÈGLEMENT", urlPropre(f4.ReglementURL) },
        { "WORKSHOP",  urlPropre(f4.WorkshopURL) },
    }) do
        if l[2] then liste[#liste + 1] = lien(cadre, l[1], l[2]) end
    end
    local ecart, total = S(28), 0
    for _, b in ipairs(liste) do total = total + b:GetWide() end
    total = total + ecart * max(0, #liste - 1)
    local points, x, yl = {}, cx - floor(total / 2), ScrH() - S(60)
    for i, b in ipairs(liste) do
        b:SetPos(x, yl)
        x = x + b:GetWide()
        if i < #liste then points[#points + 1] = x + floor(ecart / 2) end
        x = x + ecart
    end

    cadre.Paint = function(self, w, h)
        local p = LocalPlayer()
        if not IsValid(p) then return end
        fondPause(w, h)
        -- « EN PAUSE » précédé du signe pause
        local m = mesurer("EN PAUSE", P.Etiquette, S(3))
        local lx = cx - floor((m.w + S(16)) / 2)
        local ye = cy - S(129)
        rect(lx, ye - S(7), S(3), S(14), orLP)
        rect(lx + S(6), ye - S(7), S(3), S(14), orLP)
        espace("EN PAUSE", P.Etiquette, lx + S(16), ye, orLP, TEXT_ALIGN_LEFT, S(3))
        local t = max(0, floor(CurTime() - p:GetNW2Float("LPAFK.Debut", CurTime())))
        chrono(cx, cy - S(59), t)
        texte(p:GetNW2Bool("LPAFK.Auto") and "Pause automatique pour inactivité" or "Pause volontaire",
            P.Corps, cx, cy + S(11), gris, TEXT_ALIGN_CENTER)
        texte("Vie, faim, soif et salaire sont gelés.", P.Note, cx, cy + S(34), doux, TEXT_ALIGN_CENTER)
        texte("ou /afk dans le chat  ·  retour au point d’apparition", P.Note, cx, cy + S(140), doux, TEXT_ALIGN_CENTER)
        for _, px in ipairs(points) do
            draw.RoundedBox(S(1.5), px - S(1.5), yl + S(14), S(3), S(3), filet)
        end
    end
end

hook.Add("Think", "LPAFK.Interface", function()
    local p = LocalPlayer()
    if IsValid(p) and p:getDarkRPVar("AFK") then
        if not IsValid(panneau) then creer() end
    elseif IsValid(panneau) then
        panneau:Remove()
    end
end)

-- Changement de résolution : tout est refait à la nouvelle taille.
local function refaire()
    calculer()
    caseChiffre = nil
    polices()
    if IsValid(panneau) then panneau:Remove() end
end
hook.Add("OnScreenSizeChanged", "LPAFK.Interface", refaire)
hook.Add("LPHud_Echelle", "LPAFK.Interface", refaire)

