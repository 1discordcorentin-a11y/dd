-- oink.industries
-- lua source: addons/lp_enceinte/lua/lp_enceinte/cl_menu.lua
-- lp_enceinte 2 : menus (propriétaire, police / staff)
local cfg = LPEnceinte.Config
local E = LPEnceinte
local OP = E.OP

surface.CreateFont("LPEnc.Titre", { font = "Roboto", size = 22, weight = 900, extended = true })
surface.CreateFont("LPEnc.Morceau", { font = "Roboto", size = 19, weight = 700, extended = true })
surface.CreateFont("LPEnc.Texte", { font = "Roboto", size = 16, weight = 500, extended = true })
surface.CreateFont("LPEnc.Petit", { font = "Roboto", size = 14, weight = 500, extended = true })

local C = {
    fond = Color(11, 20, 40, 245), carte = Color(19, 30, 54), champ = Color(27, 41, 66), bord = Color(34, 48, 77),
    texte = Color(243, 239, 227), gris = Color(155, 164, 185), accent = Color(198, 163, 94), rouge = Color(205, 52, 48),
}

local function envoyer(op, ecrire)
    net.Start("LPEnceinte.Action")
    net.WriteUInt(op, E.BITS)
    if ecrire then ecrire() end
    net.SendToServer()
end

-- position + taille d'un panneau (Panel:SetBounds n'existe pas dans GMod)
local function placer(p, x, y, w, h)
    p:SetPos(x, y) p:SetSize(w, h)
    return p
end

local function bouton(parent, texte, couleur, clic)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Texte, b.Couleur = texte, couleur or C.champ
    b.Paint = function(s, w, h)
        local c = s.Couleur
        if s:IsHovered() then c = Color(math.min(255, c.r + 18), math.min(255, c.g + 18), math.min(255, c.b + 18)) end
        draw.RoundedBox(6, 0, 0, w, h, c)
        draw.SimpleText(s.Texte, "LPEnc.Texte", w / 2, h / 2, s.Couleur == C.accent and C.fond or C.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") clic() end
    return b
end

local function etiquette(parent, x, y, w, h, texte)
    local l = vgui.Create("DLabel", parent)
    placer(l, x, y, w, h) l:SetFont("LPEnc.Petit") l:SetTextColor(C.gris) l:SetText(texte)
    return l
end

local cadre
local function nouveauCadre(w, h)
    if IsValid(cadre) then cadre:Remove() end
    cadre = vgui.Create("DFrame")
    cadre:SetSize(w, h) cadre:Center() cadre:SetTitle("") cadre:ShowCloseButton(false) cadre:MakePopup()
    cadre:SetAlpha(0) cadre:AlphaTo(255, 0.15)
    local f = cadre
    placer(bouton(f, "✕", C.carte, function() f:Remove() end), w - 46, 14, 32, 32)
    return f
end

---------------------------------------------------------------- menu du propriétaire
local function menuProprietaire(ent)
    local W = 600
    local f = nouveauCadre(W, 520)
    f.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, C.fond)
        draw.SimpleText("ENCEINTE", "LPEnc.Titre", 22, 20, C.accent)
        draw.SimpleText(IsValid(ent) and ent:GetNW2Bool("lpenc_porte") and "en main" or "posée", "LPEnc.Petit", 130, 26, C.gris)
    end
    f.Think = function(s) if not IsValid(ent) then s:Remove() end end

    local carte = vgui.Create("DPanel", f)
    placer(carte, 20, 60, W - 40, 92)
    local titreCache, titreCourt = nil, ""
    carte.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, C.carte)
        if not IsValid(ent) then return end
        local titre = ent:GetNW2String("lpenc_titre", "")
        if titre == "" then
            draw.SimpleText("Rien en lecture", "LPEnc.Morceau", 16, 18, C.gris)
            draw.SimpleText("Colle un lien audio ou choisis une webradio.", "LPEnc.Texte", 16, 48, C.gris)
            return
        end
        if titre ~= titreCache then                -- raccourci une seule fois par titre, pas à chaque image
            titreCache, titreCourt = titre, titre
            surface.SetFont("LPEnc.Morceau")
            while #titreCourt > 4 and surface.GetTextSize(titreCourt) > w - 140 do
                titreCourt = titreCourt:sub(1, (utf8.offset(titreCourt, -1) or #titreCourt) - 1)
            end
        end
        draw.SimpleText(ent:GetNW2String("lpenc_type") == "radio" and "WEBRADIO" or "LIEN", "LPEnc.Petit", 16, 12, C.accent)
        draw.SimpleText(titreCourt, "LPEnc.Morceau", 16, 32, C.texte)
        draw.SimpleText("Son 3D · portée ~" .. math.Round(cfg.Portee * 0.0254) .. " m", "LPEnc.Texte", 16, 60, C.gris)
        local t = RealTime()
        for i = 0, 15 do
            local hh = 6 + math.abs(math.sin(t * (3 + i * 0.37) + i)) * 18
            draw.RoundedBox(2, w - 16 - (16 - i) * 7, h - 12 - hh, 5, hh, ColorAlpha(C.accent, 200))
        end
    end

    local y = 164
    placer(bouton(f, "Arrêter", C.champ, function() envoyer(OP.ARRET) end), 20, y, 130, 36)

    -- volume (curseur, envoi limité à ~3 par seconde)
    local vol = vgui.Create("DPanel", f)
    placer(vol, 160, y, W - 180, 36)
    vol:SetCursor("hand")
    local valeur = IsValid(ent) and ent:GetNW2Int("lpenc_vol", cfg.VolumeDefaut) or cfg.VolumeDefaut
    vol.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, C.champ)
        draw.SimpleText("Volume", "LPEnc.Petit", 10, h / 2, C.gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local x0, x1 = 66, w - 50
        local k = valeur / cfg.VolumeMax
        draw.RoundedBox(2, x0, h / 2 - 2, x1 - x0, 4, C.bord)
        draw.RoundedBox(2, x0, h / 2 - 2, (x1 - x0) * k, 4, C.accent)
        draw.RoundedBox(6, x0 + (x1 - x0) * k - 6, h / 2 - 6, 12, 12, C.texte)
        draw.SimpleText(valeur .. " %", "LPEnc.Petit", w - 8, h / 2, C.texte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    local envoiT, envoye = 0, valeur
    local function regler(final)
        local x = vol:CursorPos()
        valeur = math.Clamp(math.Round((x - 66) / (vol:GetWide() - 116) * cfg.VolumeMax), 0, cfg.VolumeMax)
        if valeur ~= envoye and (final or RealTime() > envoiT) then
            envoiT, envoye = RealTime() + 0.3, valeur
            envoyer(OP.VOLUME, function() net.WriteUInt(valeur, 7) end)
        end
    end
    vol.OnMousePressed = function(s) s.glisse = true s:MouseCapture(true) regler() end
    vol.OnMouseReleased = function(s) s.glisse = false s:MouseCapture(false) regler(true) end
    vol.Think = function(s) if s.glisse then regler() end end

    -- lien audio
    y = y + 50
    local lien = vgui.Create("DTextEntry", f)
    placer(lien, 20, y, W - 150, 36)
    lien:SetFont("LPEnc.Texte")
    lien:SetMaximumCharCount(500)
    lien.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, C.champ)
        s:DrawTextEntryText(C.texte, C.bord, C.accent)
        if s:GetValue() == "" and not s:HasFocus() then
            draw.SimpleText("Colle un lien audio (MP3 direct, webradio)…", "LPEnc.Texte", 8, h / 2, C.gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    local function lire()
        local v = string.Trim(lien:GetValue())
        if v == "" then return end
        envoyer(OP.LIEN, function() net.WriteString(v) end)
        lien:SetValue("")
    end
    lien.OnEnter = lire
    placer(bouton(f, "Lire", C.accent, lire), W - 122, y, 102, 36)
    y = y + 40
    etiquette(f, 22, y, W - 44, 18, "Sites acceptés : Dropbox, Catbox, Discord, webradios. YouTube n'est pas lisible.")
    y = y + 28

    -- webradios en un clic
    local rad = vgui.Create("DPanel", f)
    local hRad = 32 + math.ceil(#cfg.Radios / 4) * 40
    placer(rad, 20, y, W - 40, hRad)
    rad.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, C.carte)
        draw.SimpleText("WEBRADIOS", "LPEnc.Petit", 14, 9, C.gris)
    end
    local bw = (W - 40 - 20 - 3 * 8) / 4
    for i, r in ipairs(cfg.Radios) do
        local b = bouton(rad, r.nom, C.champ, function() envoyer(OP.RADIO, function() net.WriteUInt(i, 6) end) end)
        placer(b, 10 + ((i - 1) % 4) * (bw + 8), 30 + math.floor((i - 1) / 4) * 40, bw, 34)
        b.Think = function(s)
            s.Couleur = (IsValid(ent) and ent:GetNW2String("lpenc_type") == "radio" and ent:GetNW2String("lpenc_titre") == r.nom) and C.accent or C.champ
        end
    end
    y = y + hRad + 12

    if IsValid(ent) and not ent:GetNW2Bool("lpenc_porte") then
        placer(bouton(f, "Prendre en main", C.accent, function() envoyer(OP.PRENDRE) f:Remove() end), 20, y, 180, 36)
        etiquette(f, 214, y, W - 234, 36, "E sur l'écran de l'enceinte : ses commandes et listes de lecture.")
    else
        etiquette(f, 22, y, W - 44, 36, "En main : clic gauche pour la poser, clic droit pour ce menu.")
    end
    y = y + 48
    f:SetTall(y + 4) f:Center()
end

---------------------------------------------------------------- menu police / staff
local function menuForces(ent, mode)
    local f = nouveauCadre(420, 190)
    local p = E.Proprietaire(ent)
    local nom = IsValid(p) and p:Nick() or "?"
    f.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, C.fond)
        draw.SimpleText(mode == 3 and "ENCEINTE · STAFF" or "ENCEINTE · POLICE", "LPEnc.Titre", 20, 18, C.accent)
        draw.SimpleText("Propriétaire : " .. nom, "LPEnc.Texte", 20, 58, C.texte)
        local t = IsValid(ent) and ent:GetNW2String("lpenc_titre", "") or ""
        draw.SimpleText(t ~= "" and ("En lecture : " .. t) or "Aucune musique", "LPEnc.Texte", 20, 82, C.gris)
    end
    f.Think = function(s) if not IsValid(ent) then s:Remove() end end
    placer(bouton(f, "Couper la musique", C.champ, function() envoyer(OP.COUPER, function() net.WriteEntity(ent) end) f:Remove() end), 20, 126, 180, 40)
    placer(bouton(f, "Saisir l'enceinte", C.rouge, function() envoyer(OP.SAISIR, function() net.WriteEntity(ent) end) f:Remove() end), 220, 126, 180, 40)
end

net.Receive("LPEnceinte.Menu", function()
    local mode = net.ReadUInt(2)
    local ent = net.ReadEntity()
    if not IsValid(ent) then return end
    if mode == 1 then menuProprietaire(ent) else menuForces(ent, mode) end
end)

