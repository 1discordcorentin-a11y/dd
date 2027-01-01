-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/cl_besoins.lua
local H = LPHud
local T = LPMod.Tickets
if not H or not T then return end
local S, C = H.S, H.Config.Couleurs
local A = LPMod.Acces
local cfg = LPMod.Config.Besoins
local ouverte

local function entier(champ, min, max)
    local v = tonumber(champ.saisie:GetValue())
    return v and v >= min and v <= max and v == math.floor(v) and v or nil
end

function LPMod.Panneau.OuvrirBesoins(cible, ouvrirZone)
    local staff = LocalPlayer()
    if not IsValid(cible) or not cible:IsPlayer() then return H.Notifier("Joueur introuvable.", 1) end
    if not LPMod.Peut(staff, A.panel) or not LPMod.Peut(staff, A.besoins)
        or not LPMod.PeutCibler(staff, cible, A.besoins) then
        return H.Notifier("Tu ne peux pas ajuster les jauges de ce joueur.", 1)
    end
    if IsValid(ouverte) then ouverte:Remove() end

    local w, h = S(440), S(322)
    local voile, f = T.Fenetre(w, h)
    ouverte = voile
    local pad = S(20)
    local nom = cible == staff and "toi" or cible:Nick()
    local P = T.P
    f.Paint = function(_, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(16), C.Fond, C.Bord)
        H.Texte("Faim et soif", P.Titre, pad, S(16), C.Texte)
        H.Texte(H.Couper("Cible · " .. nom, P.Texte, pw - 2 * pad), P.Texte, pad, S(46), C.TexteGris)
        H.Texte("Faim", P.Texte, pad, S(167), C.Texte)
        H.Texte("Soif", P.Texte, pad, S(212), C.Texte)
        H.Texte("100 % = jauge pleine", P.Petit, pad, S(249), C.TexteGris)
    end

    local function liste(x, y, largeur, choix, initial, changer)
        local b = vgui.Create("DComboBox", f)
        b:SetPos(x, y)
        b:SetSize(largeur, S(32))
        b:SetSortItems(false)
        for i, label in ipairs(choix) do b:AddChoice(label, i - 1) end
        b.OnSelect = function(_, _, _, valeur) changer(valeur) end
        b:ChooseOptionID(initial)
    end

    local rayon = T.ZoneTexte(f, w - 2 * pad, S(34),
        ("Rayon (%d–%d unités Source)"):format(cfg.RayonMin, cfg.RayonMax))
    rayon:SetPos(pad, S(116))
    rayon.saisie:SetNumeric(true)
    local zone
    liste(pad, S(76), w - 2 * pad, { "Joueur seul", "Joueurs autour de la cible (cible comprise)" },
        ouvrirZone and 2 or 1, function(mode)
            zone = mode == 1
            rayon:SetVisible(zone)
        end)

    local function jauge(y)
        local x = pad + S(66)
        local champ = T.ZoneTexte(f, S(100), S(34), "0–100")
        champ:SetPos(w - pad - S(100), y)
        champ.saisie:SetNumeric(true)
        local mode
        liste(x, y, w - pad - S(110) - x, { "Laisser tel quel", "Fixer à (%)", "Ajouter (points)", "Retirer (points)" },
            1, function(valeur)
                mode = valeur
                champ:SetVisible(mode ~= 0)
            end)
        return function()
            return mode, mode == 0 and 0 or entier(champ, mode == 1 and 0 or 1, 100)
        end
    end
    local faim, soif = jauge(S(157)), jauge(S(202))

    local annuler = T.PetitBouton(f, "Annuler", nil, nil, function() voile:Remove() end)
    annuler:SetPos(pad, S(274))
    local appliquer = T.PetitBouton(f, "Appliquer", nil, C.Bouton, function()
        if not IsValid(cible) then voile:Remove() return H.Notifier("Joueur déconnecté.", 1) end
        local mf, vf = faim()
        local ms, vs = soif()
        if mf == 0 and ms == 0 then return H.Notifier("Choisis un réglage pour la faim ou la soif.", 1) end
        if not vf or not vs then return H.Notifier("Saisis de 0 à 100 pour fixer, ou de 1 à 100 pour ajouter ou retirer.", 1) end
        local r = zone and entier(rayon, cfg.RayonMin, cfg.RayonMax) or (not zone and 0)
        if not r then return H.Notifier("Indique un rayon valide.", 1) end
        net.Start("LPMod.Besoins")
            net.WriteUInt(cible:EntIndex(), 16)
            net.WriteUInt(r, 16)
            net.WriteUInt(mf, 2)
            net.WriteUInt(vf, 7)
            net.WriteUInt(ms, 2)
            net.WriteUInt(vs, 7)
        net.SendToServer()
        voile:Remove()
    end)
    appliquer:SetPos(w - pad - appliquer:GetWide(), S(274))
end

