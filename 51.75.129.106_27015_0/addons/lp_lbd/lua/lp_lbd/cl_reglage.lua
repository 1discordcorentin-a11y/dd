-- oink.industries
-- lua source: addons/lp_lbd/lua/lp_lbd/cl_reglage.lua
--[[-------------------------------------------------------------------------
    lp_lbd : réglage du modèle en main, en direct (superadmin) — commande « lp_lbd_reglage »
    Curseurs décalage / correction d'angle / échelle pour la vue (1re personne) et le monde (3e personne).
    Le changement est visible tout de suite ; en visant (clic droit), le viseur se recentre tout seul.
    « Copier » met dans le presse-papiers les deux lignes à coller dans lp_lbd/sh_config.lua. Rien n'est enregistré.
---------------------------------------------------------------------------]]
local L = LPLBD
local cfg = L.Config

local function copie(r) return { pos = Vector(r.pos.x, r.pos.y, r.pos.z), ang = Angle(r.ang.p, r.ang.y, r.ang.r), echelle = r.echelle or 1 } end
local function ligne(nom, r)
    return string.format("    %s = { pos = Vector(%.1f, %.1f, %.1f), ang = Angle(%.1f, %.1f, %.1f), echelle = %.2f },",
        nom, r.pos.x, r.pos.y, r.pos.z, r.ang.p, r.ang.y, r.ang.r, r.echelle)
end

local troisieme = false
hook.Add("ShouldDrawLocalPlayer", "LPLBD.Reglage", function() if troisieme then return true end end)
hook.Add("CalcView", "LPLBD.Reglage", function(ply, pos, ang, fov)
    if not troisieme then return end
    return { origin = pos - ang:Forward() * 70 + ang:Right() * 28 + ang:Up() * 4, angles = ang, fov = fov, drawviewer = true }
end)

concommand.Add("lp_lbd_reglage", function(ply)
    if not ply:IsSuperAdmin() then return end
    L.Reglage = L.Reglage or { Vue = copie(cfg.Vue), Monde = copie(cfg.Monde) }
    if IsValid(L.FenetreReglage) then L.FenetreReglage:Remove() end
    local f = vgui.Create("DFrame")
    L.FenetreReglage = f
    f:SetTitle("LBD 40 : placement en main (arme en main pour voir le résultat)")
    f:SetSize(430, 560)
    f:SetPos(20, 80)
    f:MakePopup()
    local nuit, carte, bord = Color(11,20,40), Color(19,30,54), Color(34,48,77)
    local orLogo, ivoire = Color(198,163,94), Color(243,239,227)
    f.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, bord)
        draw.RoundedBox(9, 1, 1, w-2, h-2, nuit)
        draw.RoundedBoxEx(9, 1, 1, w-2, 25, carte, true, true, false, false)
    end
    local function habiller(b, principal)
        b:SetTextColor(principal and nuit or ivoire)
        b.Paint = function(self, w, h)
            local fond = principal and (self:IsHovered() and ivoire or orLogo) or (self:IsHovered() and bord or carte)
            draw.RoundedBox(7, 0, 0, w, h, fond)
        end
    end
    f:SetKeyboardInputEnabled(false)
    f.OnRemove = function() troisieme = false end

    local sc = vgui.Create("DScrollPanel", f)
    if LPHud and LPHud.StyliserListe then LPHud.StyliserListe(sc) end
    sc:Dock(FILL)
    local function titre(t)
        local l = sc:Add("DLabel")
        l:Dock(TOP) l:DockMargin(4, 8, 4, 2) l:SetText(t) l:SetFont("DermaDefaultBold") l:SetTextColor(orLogo)
    end
    local function curseur(texte, mini, maxi, dec, lire, ecrire)
        local s = sc:Add("DNumSlider")
        s:Dock(TOP) s:DockMargin(4, 0, 4, 0)
        s:SetText(texte) s:SetMin(mini) s:SetMax(maxi) s:SetDecimals(dec) s:SetValue(lire())
        s.OnValueChanged = function(_, v) ecrire(v) end
    end
    for _, bloc in ipairs({ { "Vue", "1re personne" }, { "Monde", "3e personne" } }) do
        local r = L.Reglage[bloc[1]]
        titre(bloc[2])
        curseur("Avant / arrière", -15, 15, 1, function() return r.pos.x end, function(v) r.pos.x = v end)
        curseur("Droite / gauche", -10, 10, 1, function() return r.pos.y end, function(v) r.pos.y = v end)
        curseur("Haut / bas", -10, 10, 1, function() return r.pos.z end, function(v) r.pos.z = v end)
        curseur("Canon vers le haut / bas", -45, 45, 1, function() return r.ang.p end, function(v) r.ang.p = v end)
        curseur("Canon vers la gauche / droite", -45, 45, 1, function() return r.ang.y end, function(v) r.ang.y = v end)
        curseur("Inclinaison", -45, 45, 1, function() return r.ang.r end, function(v) r.ang.r = v end)
        curseur("Échelle", 0.5, 1.5, 2, function() return r.echelle end, function(v) r.echelle = v end)
    end
    local bas = vgui.Create("DPanel", f)
    bas:Dock(BOTTOM) bas:SetTall(30) bas:SetPaintBackground(false)
    local b1 = vgui.Create("DButton", bas)
    b1:Dock(LEFT) b1:SetWide(130) b1:SetText("Vue extérieure")
    habiller(b1, false)
    b1.DoClick = function() troisieme = not troisieme b1:SetText(troisieme and "Vue intérieure" or "Vue extérieure") end
    local b2 = vgui.Create("DButton", bas)
    b2:Dock(LEFT) b2:SetWide(130) b2:DockMargin(6, 0, 0, 0) b2:SetText("Copier les lignes")
    habiller(b2, true)
    b2.DoClick = function()
        local t = ligne("Vue  ", L.Reglage.Vue) .. "\n" .. ligne("Monde", L.Reglage.Monde)
        SetClipboardText(t)
        print(t)
        chat.AddText(Color(120, 200, 255), "[LBD] ", color_white, "Réglages copiés. Colle-les dans lp_lbd/lua/lp_lbd/sh_config.lua.")
    end
    local b3 = vgui.Create("DButton", bas)
    b3:Dock(LEFT) b3:SetWide(130) b3:DockMargin(6, 0, 0, 0) b3:SetText("Valeurs d'origine")
    habiller(b3, false)
    b3.DoClick = function() L.Reglage = nil f:Remove() end
end)

