-- oink.industries
-- lua source: addons/lp_valise/lua/lp_valise/cl_staff.lua
--[[-------------------------------------------------------------------------
    lp_valise : page « Valises » du panneau staff F6 (lp_moderation, M.PagesExtra) — 1.1.0
    - Poser une valise devant soi : compte à rebours (2 à 30 min), piégée ou fausse alerte.
    - Valises en place : type, temps restant, démineur au travail, auteur, distance ; Aller voir, Retirer (deux clics).
    Accès ULX « lp_valise » (superadmin par défaut). Tout est revérifié par le serveur (sv_valise.lua).
    lp_valise se charge après lp_moderation (ordre alphabétique) ; l'enregistrement est refait à Initialize par sécurité.
---------------------------------------------------------------------------]]
local V = LPValise
local cfg = V.Config

local st = { minutes = cfg.Minutes.Defaut, fausse = false, liste = {}, recu = 0, demande = 0, confirmer = nil }

local function envoyer(op, a, b)
    net.Start("LPValise.Staff")
    net.WriteUInt(op, 3)
    if op == 1 then net.WriteUInt(a, 5) net.WriteBool(b) elseif op == 2 or op == 3 then net.WriteUInt(a, 16) end
    net.SendToServer()
end

net.Receive("LPValise.StaffListe", function()
    local l = {}
    for i = 1, net.ReadUInt(6) do
        l[i] = { index = net.ReadUInt(16), fausse = net.ReadBool(), finie = net.ReadBool(), reste = net.ReadUInt(16),
                 operateur = net.ReadString(), par = net.ReadString(), pos = net.ReadVector() }
    end
    st.liste, st.recu = l, RealTime()
    if st.remplir then st.remplir() end
end)

local function chrono(s) s = math.max(0, math.floor(s)) return string.format("%d:%02d", math.floor(s / 60), s % 60) end

local function page(zone)
    local H, M = LPHud, LPMod.Panneau
    local C, S = H.Config.Couleurs, H.S
    local P, L = {}, {}
    P.Titre  = LPMod.Police("LPValSTitre", 700, 14)
    P.Texte  = LPMod.Police("LPValSTexte", 500, 12)
    P.Petit  = LPMod.Police("LPValSPetit", 600, 11)
    P.Bouton = LPMod.Police("LPValSBouton", 700, 12)
    P.Grand  = LPMod.Police("LPValSGrand", 800, 20)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
    local ROUGE = C.Rouge or { 229, 72, 77 }
    local VERT = C.Vert or { 70, 190, 110 }

    local function petitBouton(parent, label, w, h, couleur, actif, action)
        local b = vgui.Create("DButton", parent)
        b:SetText("") b:SetCursor("hand") b:SetSize(w, h)
        b.Paint = function(self, pw, ph)
            local on = actif and actif()
            local fond = on and (couleur or C.Actif) or (self:IsHovered() and C.ActifBord or C.Champ)
            H.Boite(0, 0, pw, ph, ph / 2, fond)
            local tc = (on and couleur == C.Bouton) and C.BoutonTexte or C.Texte
            H.Texte(isfunction(label) and label() or label, P.Bouton, pw / 2, (ph - L.Bouton) / 2, tc, 255, 1)
        end
        b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") action() end
        return b
    end

    local zw, zh = zone:GetSize()
    local pad = S(26)
    local y = S(16)

    -- carte « Poser une valise »
    local hc = S(150)
    local carte = vgui.Create("DPanel", zone)
    carte:SetPos(pad, y) carte:SetSize(zw - pad * 2, hc)
    carte.Paint = function(_, w, h)
        H.Boite(0, 0, w, h, S(12), C.Carte)
        H.Texte("Poser une valise", P.Titre, S(18), S(14), C.Texte)
        H.Texte("Posée au sol, environ 1 m devant toi. Appel 17 « Colis suspect » " .. cfg.Appel17.Delai .. " s plus tard. Seul le RAID peut la désamorcer.",
            P.Texte, S(18), S(14) + L.Titre + S(3), C.TexteGris)
        H.Texte("COMPTE À REBOURS", P.Petit, S(18), S(66), C.TexteDoux)
        H.Texte(st.minutes .. " min", P.Grand, S(18) + S(64), S(84) + (S(34) - L.Grand) / 2, C.Texte, 255, 1)
        H.Texte("TYPE", P.Petit, S(330), S(66), C.TexteDoux)
    end
    local moins = petitBouton(carte, "−", S(34), S(34), nil, nil, function() st.minutes = math.max(cfg.Minutes.Min, st.minutes - 1) end)
    moins:SetPos(S(18) - S(2), S(84))
    local plus = petitBouton(carte, "+", S(34), S(34), nil, nil, function() st.minutes = math.min(cfg.Minutes.Max, st.minutes + 1) end)
    plus:SetPos(S(18) + S(94), S(84))
    local x = S(18) + S(140)
    for _, m in ipairs({ 5, 10, 15 }) do
        local b = petitBouton(carte, m .. "", S(42), S(34), C.Actif, function() return st.minutes == m end, function() st.minutes = m end)
        b:SetPos(x, S(84))
        x = x + S(48)
    end
    local piegee = petitBouton(carte, "Piégée", S(96), S(34), ROUGE, function() return not st.fausse end, function() st.fausse = false end)
    piegee:SetPos(S(330), S(84))
    local fausse = petitBouton(carte, "Fausse alerte", S(124), S(34), C.Actif, function() return st.fausse end, function() st.fausse = true end)
    fausse:SetPos(S(330) + S(102), S(84))
    local poser = petitBouton(carte, "Poser devant moi", S(170), S(40), C.Bouton, function() return true end, function()
        envoyer(1, st.minutes, st.fausse)
    end)
    poser:SetPos(carte:GetWide() - S(18) - S(170), S(81))
    y = y + hc + S(18)

    -- liste
    local titre = vgui.Create("DPanel", zone)
    titre:SetPos(pad, y) titre:SetSize(zw - pad * 2, S(24))
    titre.Paint = function(_, w)
        H.Texte("Valises en place", P.Titre, 0, 0, C.Texte)
        H.Texte(#st.liste .. " au total  ·  actualisé toutes les 2 s", P.Petit, w, S(3), C.TexteDoux, 255, 2)
    end
    y = y + S(30)
    local scroll = vgui.Create("DScrollPanel", zone)
    scroll:SetPos(pad, y) scroll:SetSize(zw - pad * 2, zh - y - S(16))
    if M.Defilement then M.Defilement(scroll) end

    function st.remplir()
        if not IsValid(scroll) then st.remplir = nil return end
        scroll:Clear()
        local lw = scroll:GetWide() - S(12)
        if #st.liste == 0 then
            local vide = scroll:Add("DPanel")
            vide:SetSize(lw, S(60))
            vide.Paint = function(_, w) H.Texte("Aucune valise en place.", P.Texte, w / 2, S(20), C.TexteGris, 255, 1) end
            return
        end
        local yy = 0
        for _, v in ipairs(st.liste) do
            local ligne = scroll:Add("DPanel")
            ligne:SetPos(0, yy) ligne:SetSize(lw, S(58))
            ligne.Paint = function(_, w, h)
                H.Boite(0, 0, w, h, S(10), C.Carte)
                local reste = v.reste - (RealTime() - st.recu)
                local etat, ce
                if v.finie then etat, ce = v.fausse and "Terminée (vide)" or "Désamorcée", VERT
                elseif v.fausse then etat, ce = "Fausse alerte", C.TexteGris
                else etat, ce = "Piégée", ROUGE end
                H.Boite(S(14), S(12), S(6), h - S(24), S(3), ce)
                H.Texte(etat, P.Titre, S(30), S(10), C.Texte)
                local dist = IsValid(LocalPlayer()) and math.floor(LocalPlayer():GetPos():Distance(v.pos) * 0.019) or 0
                H.Texte("Posée par " .. (v.par ~= "" and v.par or "?") .. "  ·  à " .. dist .. " m de toi" ..
                    (v.operateur ~= "" and ("  ·  démineur : " .. v.operateur) or ""), P.Petit, S(30), S(10) + L.Titre + S(4), C.TexteGris)
                if not v.finie then
                    H.Texte(chrono(reste), P.Grand, w - S(232), (h - L.Grand) / 2, reste < 60 and ROUGE or C.Texte, 255, 2)
                end
            end
            local retirer = petitBouton(ligne, function()
                return (st.confirmer == v.index and RealTime() < (st.confirmerT or 0)) and "Confirmer" or "Retirer"
            end, S(92), S(32), ROUGE, function() return st.confirmer == v.index and RealTime() < (st.confirmerT or 0) end, function()
                if st.confirmer == v.index and RealTime() < (st.confirmerT or 0) then
                    st.confirmer = nil
                    envoyer(2, v.index)
                else
                    st.confirmer, st.confirmerT = v.index, RealTime() + 3
                end
            end)
            retirer:SetPos(lw - S(12) - S(92), S(13))
            local aller = petitBouton(ligne, "Aller voir", S(100), S(32), nil, nil, function() envoyer(3, v.index) end)
            aller:SetPos(lw - S(12) - S(92) - S(8) - S(100), S(13))
            yy = yy + S(58) + S(6)
        end
    end
    st.remplir()

    -- actualisation tant que la page est ouverte
    zone.Think = function()
        if RealTime() >= st.demande then
            st.demande = RealTime() + 2
            envoyer(4)
        end
    end
end

local function enregistrer()
    local M = LPMod and LPMod.Panneau
    if not M or not LPHud then return false end
    M.PagesExtra = M.PagesExtra or {}
    local def = { id = "valises", titre = "Valises", icone = "warning", acces = "lp_valise", construire = page,
        badge = function()
            local n = 0
            for _, v in ipairs(st.liste) do if not v.finie then n = n + 1 end end
            return n
        end }
    for i, pe in ipairs(M.PagesExtra) do if pe.id == def.id then M.PagesExtra[i] = def return true end end
    M.PagesExtra[#M.PagesExtra + 1] = def
    return true
end
if not enregistrer() then hook.Add("Initialize", "LPValise.PageStaff", enregistrer) end

