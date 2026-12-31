-- oink.industries
-- lua source: addons/lp_maire/lua/lp_maire/cl_maire.lua
--[[-------------------------------------------------------------------------
    lp_maire : client — annonces (alertes du HUD), forçage du coffre (barre de progression), bandeau
    « Dictature », bandeau des élections (remplace le texte d'origine du DLC), onglet « Port d'arme » neutralisé.
---------------------------------------------------------------------------]]
local P = LPMaire
local cfg = P.Config

local OR, ROUGE, FOND, TEXTE, GRIS = Color(198, 163, 94), Color(229, 72, 77), Color(11, 20, 40, 225), Color(243, 239, 227), Color(155, 164, 185)
local PISTE = Color(255, 255, 255, 25)

local function polices()
    local h = ScrH() / 1080
    surface.CreateFont("LPMaire.Titre", { font = "Roboto", size = math.max(14, math.floor(17 * h)), weight = 700, extended = true })
    surface.CreateFont("LPMaire.Texte", { font = "Roboto", size = math.max(12, math.floor(14 * h)), weight = 500, extended = true })
end
polices()
hook.Add("OnScreenSizeChanged", "LPMaire.Polices", polices)

---------------------------------------------------------------- messages du serveur
local forcage = nil
net.Receive("LPMaire", function()
    local t = net.ReadUInt(3)
    if t == 1 then
        forcage = { debut = net.ReadFloat(), duree = math.max(0.1, net.ReadFloat()) }
    elseif t == 2 then
        forcage = nil
    elseif t == 3 then
        local titre, texte, rouge = net.ReadString(), net.ReadString(), net.ReadBool()
        if LPHud and LPHud.Alerte then
            -- lp_hud attend ses couleurs sous forme { r, g, b } (et non Color()) — corrigé en 1.0.1
            LPHud.Alerte(titre, texte, rouge and { 229, 72, 77 } or { 198, 163, 94 }, 10)
        else
            chat.AddText(rouge and ROUGE or OR, "[" .. titre .. "] ", color_white, texte)
        end
        surface.PlaySound(rouge and "ambient/alarms/warningbell1.wav" or "buttons/button17.wav")
    end
end)

---------------------------------------------------------------- dessin
local function capsule(id, texte, sous, y, accent, bouton)
    surface.SetFont("LPMaire.Titre")
    local w1, h1 = surface.GetTextSize(texte)
    local w2, h2 = 0, 0
    if sous then surface.SetFont("LPMaire.Texte") w2, h2 = surface.GetTextSize(sous) end
    local pad = math.floor(ScrH() / 1080 * 12)
    local w = math.max(w1, w2) + pad * 2 + 6
    local h = h1 + (sous and (h2 + 2) or 0) + pad
    local x = math.floor(ScrW() / 2 - w / 2)
    local D = LPHud and LPHud.Disposition
    local px, py, k = x,y,1
    if D then px,py,k = D.Debut(id,x,y,w + (bouton and h+6 or 0),h,0.5,0) end
    draw.RoundedBox(8, x, y, w, h, FOND)
    draw.RoundedBox(2, x, y + 6, 4, h - 12, accent)
    draw.SimpleText(texte, "LPMaire.Titre", x + 6 + pad, y + pad / 2, TEXTE)
    if sous then draw.SimpleText(sous, "LPMaire.Texte", x + 6 + pad, y + pad / 2 + h1 + 2, GRIS) end
    if D then D.Fin() end
    return h*k, px+w*k, py
end

local function duree(s)
    s = math.max(0, math.floor(s))
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

local hautPrecedent = 0
hook.Add("HUDPaint", "LPMaire.HUD", function()
    -- file commune en haut au centre (lp_hud 2.3.11) : sous le redémarrage et Vigipirate, au-dessus du vendeur d'armes
    local y0 = (LPHud and LPHud.HautY) and LPHud.HautY("mairiePile", hautPrecedent, 30) or math.floor(ScrH() * 0.012)
    local y = y0
    -- dictature
    if P.EnDictature() then
        local d = P.Dictateur()
        local hauteur = capsule("dictature", "DICTATURE", (IsValid(d) and d:Nick() or "Le maire") .. " a pris le pouvoir · la police peut l'arrêter", y, ROUGE)
        if not (LPHud and LPHud.Disposition and LPHud.Disposition.Deplace("dictature")) then y = y + hauteur + 6 end
    end
    -- élections
    local etat = GetGlobalInt("Slawer.Elections:CurrentState", 0)
    local vivant = LocalPlayer():Alive()
    local popup = Slawer and Slawer.Elections and Slawer.Elections.Popup
    if IsValid(popup) then popup:SetVisible(vivant and etat == 2) end
    if vivant and (etat == 1 or etat == 2) then
        local fin = GetGlobal2Float("LPM_ElectionFin", 0) - CurTime()
        local titre = etat == 1 and "Élections municipales · inscriptions" or "Élections municipales · vote en cours"
        local sous = (fin > 0 and (duree(fin) .. " · ") or "") .. (etat == 1 and "candidatures au PNJ de la mairie" or "vote depuis la fenêtre des élections")
        local h, droite, haut = capsule("mairie", titre, sous, y, OR, etat == 2 and IsValid(popup))
        if etat == 2 and IsValid(popup) then
            popup:SetSize(h, h)
            popup:SetPos(math.min(droite + 6, ScrW()-h), haut)
        end
        if not (LPHud and LPHud.Disposition and LPHud.Disposition.Deplace("mairie")) then y = y + h + 6 end
    end
    hautPrecedent = math.max(0, y - y0 - 6)
    -- forçage du coffre
    if forcage then
        local p = math.Clamp((CurTime() - forcage.debut) / forcage.duree, 0, 1)
        local w, h = math.floor(ScrH() / 1080 * 340), math.floor(ScrH() / 1080 * 58)
        local x, yb = math.floor(ScrW() / 2 - w / 2), math.floor(ScrH() * 0.72)
        draw.RoundedBox(8, x, yb, w, h, FOND)
        draw.SimpleText("Forçage du coffre de la ville", "LPMaire.Titre", x + 14, yb + 8, TEXTE)
        draw.SimpleText(math.ceil(forcage.duree * (1 - p)) .. " s", "LPMaire.Texte", x + w - 14, yb + 10, GRIS, TEXT_ALIGN_RIGHT)
        draw.RoundedBox(3, x + 14, yb + h - 18, w - 28, 6, PISTE)
        draw.RoundedBox(3, x + 14, yb + h - 18, math.floor((w - 28) * p), 6, OR)
    end
end)

---------------------------------------------------------------- remplacements dans l'interface des addons
function P.AppliquerClient()
    -- bandeau d'origine des élections (texte blanc au milieu de l'écran) remplacé par le nôtre
    hook.Remove("HUDPaint", "Slawer.Elections:HUDPaint")
    -- onglet « Port d'arme » : le module est coupé côté serveur (pas de permis sur Liberty Paris)
    local M = Slawer and Slawer.Mayor
    if M and not M.LPMLicences then
        M.LPMLicences = true
        M.ShowLicenses = function(_, pnl)
            local l = vgui.Create("DLabel", pnl)
            l:SetFont("LPMaire.Titre")
            l:SetTextColor(TEXTE)
            l:SetText("Le port d'arme n'est pas géré par la mairie sur ce serveur.")
            l:SizeToContents()
            l:SetPos(20, 20)
        end
    end
end

