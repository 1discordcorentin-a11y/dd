-- oink.industries
-- lua source: addons/ark_tournage/lua/ark_tournage/cl_panneau.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ArkCam : le PANNEAU (F10, arkcam_menu), en ARK_UI.
--
-- ARK_UI est resolu ICI, a l'ouverture : ark_ui se charge apres cet addon (CLAUDE.md §26).
-- Le panneau rend le clavier au jeu (UI.Frame), n'assombrit pas l'ecran, et ne laisse aucun
-- hook actif une fois ferme. Il ne doit jamais etre a l'image : le mode propre le ferme, et
-- l'ouvrir en mode propre sort du mode propre (on voit ce qu'on fait).

if SERVER then return end

local NOM = "ArkTournage_Panneau"
local fen

function ArkCam.FermerPanneau()
    if IsValid(fen) then fen:Remove() end
    fen = nil
    hook.Remove("ArkTournage_Change", NOM)
end

local function Ligne(UI, parent, texte, h)
    local l = vgui.Create("DPanel", parent)
    l:Dock(TOP)
    l:SetTall(UI.S(h or 44))
    l:DockMargin(0, 0, 0, UI.S(UI.SP.xs))
    l.Texte = texte
    l.Paint = function(self, w, hh)
        draw.SimpleText(self.Texte, UI.F("Body"), 0, hh * 0.5, UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return l
end

local function Interrupteur(UI, parent, texte, lire, ecrire, refs)
    local l = Ligne(UI, parent, texte)
    local t = UI.Toggle(l, lire(), ecrire)
    t:Dock(RIGHT)
    t:SetWide(UI.S(58))
    t:DockMargin(0, UI.S(7), 0, UI.S(7))
    refs[#refs + 1] = function() t.State = lire() and true or false end
end

local function Curseur(UI, parent, texte, min, max, dec, lire, ecrire)
    local s = vgui.Create("DNumSlider", parent)
    s:Dock(TOP)
    s:SetTall(UI.S(36))
    s:DockMargin(0, 0, 0, UI.S(UI.SP.xs))
    s:SetText(texte)
    s:SetMinMax(min, max)
    s:SetDecimals(dec)
    s:SetValue(lire())
    s.OnValueChanged = function(_, v) ecrire(v) end
    if s.Label then s.Label:SetFont(UI.F("Small")) s.Label:SetTextColor(UI.MUTED) end
    return s
end

local function Titre(UI, parent, texte)
    local l = vgui.Create("DPanel", parent)
    l:Dock(TOP)
    l:SetTall(UI.S(34))
    l:DockMargin(0, UI.S(UI.SP.md), 0, UI.S(UI.SP.xs))
    l.Paint = function(_, w, h)
        draw.SimpleText(texte, UI.F("Tiny"), 0, h - UI.S(6), UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        UI.Sep(0, h - 1, w)
    end
end

local function Bouton(UI, parent, texte, style, action)
    local b = UI.Button(parent, texte, { style = style, h = 38, onClick = action })
    b:Dock(TOP)
    b:DockMargin(0, 0, 0, UI.S(UI.SP.xs))
    return b
end

local function ConstruirePlans(UI, zone)
    zone:Clear()
    local P = ArkCam.Plans()
    local noms = {}
    for n in pairs(P) do noms[#noms + 1] = n end
    table.sort(noms)
    if #noms == 0 then
        local v = Ligne(UI, zone, "Aucun plan sur cette map.", 36)
        v.Paint = function(self, w, h) draw.SimpleText(self.Texte, UI.F("Small"), 0, h * 0.5, UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end
    for _, n in ipairs(noms) do
        local r = UI.Row(zone, { h = 46 })
        r.PaintInner = function(_, w, h) draw.SimpleText(n, UI.F("Body"), UI.S(UI.SP.md), h * 0.5, UI.TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        local function Petit(texte, style, f)
            local b = UI.Button(r, texte, { style = style, h = 32, onClick = f })
            b:Dock(RIGHT)
            b:SetWide(UI.S(texte == "ALLER" and 74 or 104))
            b:DockMargin(UI.S(UI.SP.xs), UI.S(7), UI.S(UI.SP.sm), UI.S(7))
        end
        Petit("SUPPRIMER", "danger", function()
            UI.Confirm{ title = "SUPPRIMER LE PLAN", text = "Supprimer « " .. n .. " » ?", danger = true,
                        onConfirm = function() ArkCam.PlanSupprimer(n) end }
        end)
        Petit("RENOMMER", "ghost", function()
            UI.Prompt{ title = "RENOMMER", text = "Nouveau nom du plan « " .. n .. " »", default = n,
                       onConfirm = function(v) ArkCam.PlanRenommer(n, string.Trim(v or "")) end }
        end)
        Petit("ALLER", "primary", function() ArkCam.PlanAller(n) end)
    end
    zone:InvalidateLayout(true)
    zone:SizeToChildren(false, true)
end

function ArkCam.OuvrirPanneau()
    if not ArkCam.Permis() then return end
    local UI = ARK_UI
    if not UI then print("[ArkCam] ARK_UI absent : panneau indisponible, les commandes arkcam_* restent.") return end
    if ArkCam.PropreStaff then ArkCam.ActiverPropre(false) end
    ArkCam.FermerPanneau()

    fen = UI.Frame{ title = "OUTIL DE TOURNAGE", sub = "Camera et interface pour filmer", w = 600, h = 860,
                    accent = UI.INFO, dim = false, onClose = function() ArkCam.FermerPanneau() end }
    local defil = UI.Scroll(fen.Body)
    defil:Dock(FILL)
    local refs = {}

    Titre(UI, defil, "AFFICHAGE")
    Interrupteur(UI, defil, "Mode propre (rien a l'ecran)", function() return ArkCam.PropreStaff end,
        function(v) ArkCam.ActiverPropre(v) end, refs)
    Interrupteur(UI, defil, "Cadre 9:16", function() return ArkCam.Cadre end,
        function(v) ArkCam.AfficherCadre(v) end, refs)
    Interrupteur(UI, defil, "Reperes automatiques", function() return ArkCam.Reperes end,
        function(v) ArkCam.ActiverReperes(v) end, refs)

    Titre(UI, defil, "CAMERA")
    Interrupteur(UI, defil, "Camera libre", function() return ArkCam.Mode == "libre" end,
        function(v) ArkCam.ChangerMode(v and "libre" or nil) end, refs)
    Interrupteur(UI, defil, "Suivre la cible", function() return ArkCam.Mode == "suivre" end,
        function(v) ArkCam.ChangerMode(v and "suivre" or nil) end, refs)
    Interrupteur(UI, defil, "Orbite autour de la cible", function() return ArkCam.Mode == "orbite" end,
        function(v) ArkCam.ChangerMode(v and "orbite" or nil) end, refs)
    local lc = Ligne(UI, defil, "")
    lc.Paint = function(_, w, h)
        local nom = ArkCam.CibleNom
        local txt = nom and ("Cible : " .. nom) or "Aucune cible"
        local recent = ArkCam.CibleT and RealTime() - ArkCam.CibleT < 3
        draw.SimpleText(txt, UI.F("Body"), 0, h * 0.5, recent and UI.INFO or UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    local bc = UI.Button(lc, "VISER LA CIBLE", { style = "ghost", h = 34, onClick = function() ArkCam.ViserCible() end })
    bc:Dock(RIGHT) bc:SetWide(UI.S(170)) bc:DockMargin(0, UI.S(5), 0, UI.S(5))

    Titre(UI, defil, "REGLAGES")
    Curseur(UI, defil, "Vitesse (molette)", 20, 6000, 0, function() return ArkCam.Vitesse end, function(v) ArkCam.Vitesse = v end)
    Curseur(UI, defil, "Lissage", 1, 30, 1, function() return ArkCam.Lissage end, function(v) ArkCam.Lissage = v end)
    Curseur(UI, defil, "Suivi : distance", 40, 3000, 0, function() return ArkCam.SuiviDist end, function(v) ArkCam.SuiviDist = v end)
    Curseur(UI, defil, "Suivi : hauteur", -200, 600, 0, function() return ArkCam.SuiviHaut end, function(v) ArkCam.SuiviHaut = v end)
    Curseur(UI, defil, "Suivi : cote", -600, 600, 0, function() return ArkCam.SuiviCote end, function(v) ArkCam.SuiviCote = v end)
    Curseur(UI, defil, "Orbite : degres / s", -120, 120, 0, function() return ArkCam.OrbiteVit end, function(v) ArkCam.OrbiteVit = v end)

    Titre(UI, defil, "PLANS DE LA MAP")
    Bouton(UI, defil, "SAUVER LE PLAN ACTUEL", "primary", function()
        UI.Prompt{ title = "SAUVER LE PLAN", text = "Nom du plan (position et angle de la camera)",
                   onConfirm = function(v) ArkCam.PlanSauver(string.Trim(v or "")) end }
    end)
    Bouton(UI, defil, "TRAVELLING A -> B", "ghost", function()
        UI.Prompt{ title = "TRAVELLING", text = "Plan A, plan B et duree en secondes (ex. : pont toit 6)",
                   onConfirm = function(v)
                       local a = string.Explode(" ", string.Trim(v or ""))
                       ArkCam.Travelling(a[1], a[2], a[3])
                   end }
    end)
    local zone = vgui.Create("DPanel", defil)
    zone:Dock(TOP)
    zone.Paint = nil
    ConstruirePlans(UI, zone)

    Titre(UI, defil, "REPERES")
    Bouton(UI, defil, "REPERE MANUEL", "ghost", function() RunConsoleCommand("arkcam_marque") end)
    local lr = Ligne(UI, defil, "", 30)
    lr.Paint = function(_, w, h)
        draw.SimpleText(ArkCam.DernierRepere and string.Trim(ArkCam.DernierRepere) or "Aucun repere ce jour.",
            UI.F("Tiny"), 0, h * 0.5, UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    hook.Add("ArkTournage_Change", NOM, function()
        if not IsValid(fen) then ArkCam.FermerPanneau() return end
        for _, f in ipairs(refs) do f() end
        ConstruirePlans(UI, zone)
    end)
end

concommand.Add("arkcam_menu", function()
    if not ArkCam.Permis() then return end
    if IsValid(fen) then ArkCam.FermerPanneau() else ArkCam.OuvrirPanneau() end
end)

