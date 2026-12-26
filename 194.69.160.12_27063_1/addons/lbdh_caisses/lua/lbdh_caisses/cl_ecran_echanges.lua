-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_ecran_echanges.lua
--[[
    LBDH - Intendance : echanges entre joueurs (CLIENT), 23/10.

    - Onglet « Echanges » : joueurs connectes (pieces echangeables, bouton « Proposer »), invitations
      recues et celle qu'on a envoyee dans la colonne.
    - Fenetre d'echange (ebauche C, son choix du 23/10) par-dessus le menu assombri : mon offre et la
      sienne (3 x 2 cases chacune), mon bouton (verrouiller / deverrouiller / confirmer), son etat, puis
      la bande « Ajouter une piece » (mes skins). Elle vit tant que le serveur dit qu'un echange est
      ouvert ; la fermer (croix, Echap, menu ferme) quitte l'echange.
    Le serveur decide de tout (sv_echanges.lua) : ce fichier n'envoie que des operations.
]]

local C = LBDH_Caisses.Config
local ST = LBDH_Caisses.Style
local P = ST.P
local M, Police, Titre = ST.M, ST.Police, ST.Titre
local ETAT = LBDH_Caisses.Etat

local ARMES = { { nil, "Tous" }, { "fusils", "Fusils" }, { "pm", "PM" }, { "pistolets", "Pistolets" }, { "lourdes", "Lourdes" } }

-- Etat recu du serveur. session = { sid, nom, mien, sien, monVerrou, sonVerrou, maConf, saConf, relFin, deja }
LBDH_Caisses.Echange = LBDH_Caisses.Echange or { delaiFin = 0, recues = {}, envoyee = nil, session = nil }
LBDH_Caisses.EchangeJoueurs = LBDH_Caisses.EchangeJoueurs or { liste = {}, t = -100 }

function LBDH_Caisses.OpEchange(op, arg)
    net.Start("lbdh_caisses_echange_op")
    net.WriteString(op)
    net.WriteString(arg or "")
    net.SendToServer()
end
local Op = LBDH_Caisses.OpEchange

function LBDH_Caisses.NbInvitations()
    local n, t = 0, CurTime()
    for _, r in ipairs(LBDH_Caisses.Echange.recues) do if r.fin > t then n = n + 1 end end
    return n
end

local function DelaiRestant() return math.max(0, math.ceil(LBDH_Caisses.Echange.delaiFin - CurTime())) end

local function LireIds()
    local out = {}
    for i = 1, net.ReadUInt(12) do out[i] = net.ReadString() end
    return out
end

net.Receive("lbdh_caisses_echange", function()
    local t = CurTime()
    local X = { delaiFin = t + net.ReadUInt(16), recues = {} }
    for i = 1, net.ReadUInt(5) do
        X.recues[i] = { sid = net.ReadString(), nom = net.ReadString() }
        X.recues[i].fin = t + net.ReadUInt(8)
    end
    if net.ReadBool() then
        X.envoyee = { sid = net.ReadString(), nom = net.ReadString() }
        X.envoyee.fin = t + net.ReadUInt(8)
    end
    if net.ReadBool() then
        local s = { sid = net.ReadString(), nom = net.ReadString() }
        s.mien, s.sien = LireIds(), LireIds()
        s.monVerrou, s.sonVerrou, s.maConf, s.saConf = net.ReadBool(), net.ReadBool(), net.ReadBool(), net.ReadBool()
        local r = net.ReadFloat()
        s.relFin = r >= 0 and (t + r) or nil
        s.deja = {}
        for _, id in ipairs(LireIds()) do s.deja[id] = true end
        X.session = s
    end
    local avant = LBDH_Caisses.Echange.session
    LBDH_Caisses.Echange = X
    hook.Run("LBDH_Caisses_Echange", avant, X.session)
end)

net.Receive("lbdh_caisses_echange_joueurs", function()
    local liste = {}
    for i = 1, net.ReadUInt(8) do
        liste[i] = { sid = net.ReadString(), nom = net.ReadString(), n = net.ReadUInt(12), occupe = net.ReadBool() }
    end
    LBDH_Caisses.EchangeJoueurs = { liste = liste, t = CurTime() }
    hook.Run("LBDH_Caisses_EchangeJoueurs")
end)

local function Pluriel(n, mot) return n .. " " .. mot .. (n > 1 and "s" or "") end

--------------------------------------------------------------------------------
--                              FENETRE D'ECHANGE                              --
--------------------------------------------------------------------------------
-- Mes pieces echangeables (skins possedes), filtrees par la bande.
local function MesPieces()
    local out = {}
    for _, o in ipairs(LBDH_Caisses.MesObjets()) do
        if LBDH_Caisses.Vendable(o) and (not ETAT.armeEch or o.filtre == ETAT.armeEch)
            and LBDH_Caisses.Correspond(o, ETAT.rechercheEch) then
            out[#out + 1] = o
        end
    end
    LBDH_Caisses.TrierObjets(out, "valeur")
    return out
end

-- Texte et style de mon bouton selon l'etat ; actif = false : grise.
local function MonBouton(s)
    if s.maConf then return "En attente de " .. s.nom, "gris", false end
    if s.monVerrou and s.sonVerrou then
        local reste = s.relFin and math.ceil(s.relFin - CurTime()) or 0
        if reste > 0 then return "Confirmer (" .. reste .. ")", "plein", false end
        return "Confirmer l'échange", "plein", true
    end
    if s.monVerrou then return "Déverrouiller", "gris", true end
    return "Verrouiller mon offre", "plein", true
end

local function SonEtat(s)
    if s.saConf then return "Il a confirmé" end
    if s.sonVerrou then return "Il a verrouillé" end
    return "Il compose son offre"
end

-- Pastille d'etat d'une colonne : carre laiton plein si verrouille.
local function Pastille(x, y, verrou, conf)
    local d = M(10)
    if ST.V3() then
        -- v3 : point rond (or plein si verrouille, cercle gris sinon)
        if verrou then ST.Point(x + d / 2, y, d, P.accent)
        else ST.Point(x + d / 2, y, d, P.ligne2) ST.Point(x + d / 2, y, d - 2, P.s1) end
    elseif verrou then ST.Carre(x, y - d / 2, d, P.accent) else ST.Contour(x, y - d / 2, d, d, P.i30) end
    local txt = conf and "confirmé" or (verrou and "verrouillé" or "en cours")
    ST.Texte(txt, Police(14, 500), x + d + M(8), y, verrou and P.accent or P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

-- Etiquette posee au milieu d'une carte (« DANS L'OFFRE », « IL L'A DÉJÀ »).
local function Etiquette(w, h, texte, plein)
    local f = Police(11, 600)
    local tw = ST.LargeurEtiquette(texte, f, M(1.8)) + M(14)
    local x, y = (w - tw) / 2, h * 0.42 - M(11)
    if ST.V3() then
        if plein then ST.Pilule(x, y, tw, M(22), P.accent) else ST.PiluleFilet(x, y, tw, M(22), P.s1, P.ligne2) end
    elseif plein then ST.Rect(x, y, tw, M(22), P.accent) else ST.Cadre(x, y, tw, M(22), P.noir, P.i30) end
    ST.Etiquette(texte, f, w / 2, y + M(11), plein and P.accentFg or P.texte2, M(1.8), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local Construire

local function Fermer()
    local fr = LBDH_Caisses.Menu
    if IsValid(fr) and IsValid(fr.echange) then fr.echange:Remove() end
end

-- La fenetre se ferme : on quitte l'echange (le serveur previent l'autre).
function LBDH_Caisses.QuitterEchange()
    if LBDH_Caisses.Echange.session then Op("quitter") end
    Fermer()
end

function LBDH_Caisses.OuvrirEchange()
    local fr = LBDH_Caisses.Menu
    local s = LBDH_Caisses.Echange.session
    if not IsValid(fr) or not s then return end
    if IsValid(fr.echange) then Construire(fr.echange.fen) return end
    LBDH_Caisses.FermerDialogue()

    local voile = vgui.Create("DPanel", fr)
    fr.echange = voile
    voile:SetPos(0, ST.HauteurBarre())
    voile:SetSize(fr:GetWide(), fr:GetTall() - ST.HauteurBarre())
    voile:MoveToFront()
    voile.debut = CurTime()
    voile.Paint = function(p, w, h)
        local a = math.Clamp((CurTime() - p.debut) / 0.18, 0, 1)
        ST.Rect(0, 0, w, h, ST.A(P.voile, ST.Ombre(0.72 * a)))
    end
    local W, H = M(1300), M(880)
    local fen = vgui.Create("DPanel", voile)
    voile.fen = fen
    fen:SetSize(W, H)
    local fx, fy = (voile:GetWide() - W) / 2, math.max(0, (voile:GetTall() - H) / 2)
    fen:SetPos(fx, fy)
    fen.t0 = CurTime()
    fen:SetAlpha(0)
    fen.Think = function(p)
        local e = ST.Ease((CurTime() - p.t0) / 0.22)
        p:SetAlpha(255 * e)
        p:SetPos(fx, fy - M(14) * (1 - e))
    end
    ST.Son("onglet")
    Construire(fen)
end

-- (Re)construit le contenu de la fenetre a chaque etat recu ; la position de la bande est gardee.
Construire = function(fen)
    if not IsValid(fen) then return end
    local s = LBDH_Caisses.Echange.session
    if not s then return end
    local defilAvant = fen.defil and IsValid(fen.defil) and fen.defil:GetVBar():GetScroll() or 0
    fen:Clear()
    local W, H = fen:GetWide(), fen:GetTall()
    local pad = M(30)
    local colW = math.floor((W - pad * 2 - M(61)) / 2)
    local xD = pad + colW + M(61)
    local cw, ch, ecart = math.floor((colW - M(20)) / 3), M(190), M(10)
    local ySlots = M(128)

    fen.Paint = function(p, w, h)
        local v3 = ST.V3()
        if v3 then
            -- v3 (07/11, vérif v3) : fenetre opaque a coins ronds, comme les dialogues ; plus de bande ni de degrade dores
            ST.BoiteFilet(0, 0, w, h, P.s1, P.ligne, M(10))
        else
            ST.Cadre(0, 0, w, h, P.panneau, P.a40)
            ST.DegradeBas(1, 1, w - 2, M(120), ST.V(P.accent, 0.08))
            ST.Rect(0, 0, w, M(2), P.accent)
        end
        local tw = ST.Etiquette("Échange", Titre(28, 600), pad, M(36), P.texte, M(2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        ST.Texte("avec " .. s.nom, Police(18, 400), pad + tw + M(16), M(38), P.texte2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        ST.Rect(0, M(72), w, 1, v3 and P.ligne or P.i10)
        ST.Rect(w / 2, M(94), 1, M(500), v3 and P.ligne or P.i10)
        -- tetes des deux colonnes
        ST.Etiquette("Vous donnez", Titre(16, 500), pad, M(104), P.texte, M(4), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        Pastille(pad + colW - M(110), M(104), s.monVerrou, s.maConf)
        ST.Etiquette("Vous recevez", Titre(16, 500), xD, M(104), P.texte, M(4), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        Pastille(xD + colW - M(110), M(104), s.sonVerrou, s.saConf)
        ST.Sur("Ajouter une pièce · " .. #s.mien .. " / " .. C.Echanges.MaxPieces, pad, M(626), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- croix : quitter
    local croix = LBDH_Caisses.Bouton(fen, function(b, w, h)
        local e = ST.Lisser(b, "survolE", b:IsHovered() and 1 or 0, 14)
        if ST.V3() and e > 0.01 then ST.Boite(0, 0, w, h, ST.Melange(P.s1, P.s3, e), M(6)) end
        ST.Croix(w / 2, h / 2, M(8), ST.Melange(P.dim, P.texte, e))   -- (icone en v3)
    end, LBDH_Caisses.QuitterEchange)
    croix:SetSize(M(44), M(44))
    croix:SetPos(W - pad - M(44) + M(12), M(14))

    -- cases des deux offres
    local function Cases(x0, ids, mienne)
        for i = 1, C.Echanges.MaxPieces do
            local id = ids[i]
            local o = id and LBDH_Caisses.ObjetParId[id]
            local col, rang = (i - 1) % 3, math.floor((i - 1) / 3)
            local case = mienne and o and LBDH_Caisses.Bouton(fen, nil, function() Op("retirer", id) end) or vgui.Create("DPanel", fen)
            case:SetSize(cw, ch)
            case:SetPos(x0 + col * (cw + ecart), ySlots + rang * (ch + ecart))
            case.Paint = function(p, w, h)
                if not o then
                    if ST.V3() then ST.BoiteFilet(0, 0, w, h, P.fond, P.ligne, M(8)) else ST.Contour(0, 0, w, h, P.i10) end
                    if mienne and i == #ids + 1 then
                        ST.Texte("Choisis en bas", Police(14, 400), w / 2, h / 2, P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                    return
                end
                local ox, oy = p:LocalToScreen(0, 0)
                local e = ST.Lisser(p, "survolE", (mienne and p:IsHovered()) and 1 or 0, 12)
                ST.CarteObjet(o, 0, 0, w, h, ox, oy, { grand = true, survolE = e })
                if mienne and e > 0.02 then
                    -- au survol : on comprend qu'un clic la reprend
                    ST.Rect(0, 0, w, h, ST.V(P.voile, 0.45 * e))
                    ST.Etiquette("Reprendre", Titre(14, 600), w / 2, h / 2, ST.A(P.texte, 255 * e), M(2.4), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
        end
    end
    Cases(pad, s.mien, true)
    Cases(xD, s.sien, false)

    -- mon bouton, son etat
    local yB = ySlots + 2 * ch + ecart + M(18)
    local moi = LBDH_Caisses.Bouton(fen, function(b, w, h)
        local texte, style, actif = MonBouton(s)
        ST.Bouton(b, w, h, texte, style, 16, actif)
    end, function()
        local _, _, actif = MonBouton(s)
        if not actif then return end
        if s.monVerrou and s.sonVerrou then Op("confirmer")
        else Op("verrouiller", s.monVerrou and "0" or "1") end
    end, true)
    moi:SetSize(colW, M(50))
    moi:SetPos(pad, yB)
    local lui = vgui.Create("DPanel", fen)
    lui:SetSize(colW, M(50))
    lui:SetPos(xD, yB)
    lui.Paint = function(b, w, h) ST.Bouton(b, w, h, SonEtat(s), "gris", 16, false) end

    -- bande : filtres, recherche, mes pieces
    local yF = M(608)
    local puces = LBDH_Caisses.Puces(fen, ARMES, function() return ETAT.armeEch end, function(v) ETAT.armeEch = v Construire(fen) end)
    local rech = LBDH_Caisses.Recherche(fen, M(240), "Chercher…", function() Construire(fen) end, "rechercheEch")
    rech:SetPos(W - pad - rech:GetWide(), yF)
    puces:SetPos(rech:GetX() - M(14) - puces:GetWide(), yF)

    local defil = ST.Defilement(fen)
    fen.defil = defil
    local yG = yF + M(56)
    defil:SetPos(pad, yG)
    defil:SetSize(W - pad * 2 + M(14), H - yG - M(24))
    local liste = MesPieces()
    if #liste == 0 then
        local v = vgui.Create("DPanel", fen)
        v:SetPos(pad, yG)
        v:SetSize(W - pad * 2, ch)
        v.Paint = function(_, w, h)
            ST.Cadre(0, 0, w, h, P.i4, P.i10)
            local msg = (ETAT.armeEch or (ETAT.rechercheEch or "") ~= "") and "Aucune pièce ne correspond à ces filtres."
                or "Tu n'as aucun skin à échanger : tu peux quand même recevoir."
            ST.Texte(msg, Police(16, 400), w / 2, h / 2, P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end
    local nbCol = 8
    local bw = math.floor((W - pad * 2 - ecart * (nbCol - 1)) / nbCol)
    local grille = defil:Add("DPanel")
    grille:SetPaintBackground(false)
    local pris = {}
    for _, id in ipairs(s.mien) do pris[id] = true end
    local plein = #s.mien >= C.Echanges.MaxPieces
    for i, o in ipairs(liste) do
        local col, rang = (i - 1) % nbCol, math.floor((i - 1) / nbCol)
        local etat = pris[o.id] and "pris" or (s.deja[o.id] and "deja") or (plein and "plein") or nil
        local carte = LBDH_Caisses.Bouton(grille, nil, function()
            if etat == "pris" then Op("retirer", o.id)
            elseif not etat then Op("ajouter", o.id) end
        end)
        carte:SetSize(bw, ch)
        carte:SetPos(col * (bw + ecart), rang * (ch + ecart))
        carte.Paint = function(p, w, h)
            local ox, oy = p:LocalToScreen(0, 0)
            local e = ST.Lisser(p, "survolE", (p:IsHovered() and etat ~= "deja") and 1 or 0, 12)
            ST.CarteObjet(o, 0, 0, w, h, ox, oy, { grand = true, survolE = e, alpha = etat and 0.35 or 1, clip = LBDH_Caisses.Clip(defil) })
            if etat == "pris" then Etiquette(w, h, "Dans l'offre", true)
            elseif etat == "deja" then Etiquette(w, h, "Il l'a déjà", false) end
        end
    end
    local rangs = math.ceil(#liste / nbCol)
    grille:SetSize(W - pad * 2, rangs * ch + (rangs - 1) * ecart)
    defil:InvalidateLayout(true)
    defil:GetVBar():SetScroll(defilAvant)
end

-- Etat recu : la fenetre s'ouvre, se met a jour ou se ferme.
hook.Add("LBDH_Caisses_Echange", "lbdh_caisses_fenetre_echange", function(avant, apres)
    local fr = LBDH_Caisses.Menu
    if not IsValid(fr) then return end
    if LBDH_Caisses.Echange.session then
        LBDH_Caisses.OuvrirEchange()
    elseif IsValid(fr.echange) then
        Fermer()
    end
end)

-- Mes pieces ont change (echange conclu, caisse ouverte, mise en vente) : la bande suit.
hook.Add("LBDH_Caisses_Etat", "lbdh_caisses_fenetre_echange", function()
    local fr = LBDH_Caisses.Menu
    if IsValid(fr) and IsValid(fr.echange) then Construire(fr.echange.fen) end
end)

-- Menu rouvert pendant un echange : la fenetre revient.
hook.Add("LBDH_Caisses_MenuOuvert", "lbdh_caisses_fenetre_echange", function()
    if LBDH_Caisses.Echange.session then timer.Simple(0, LBDH_Caisses.OuvrirEchange) end
end)

--------------------------------------------------------------------------------
--                              ONGLET ECHANGES                                --
--------------------------------------------------------------------------------
local function DemanderJoueurs()
    if CurTime() - LBDH_Caisses.EchangeJoueurs.t < 3 then return end
    LBDH_Caisses.EchangeJoueurs.t = CurTime()
    Op("joueurs")
end

-- Ligne d'invitation de la colonne : nom, sous-titre, boutons.
local function Invitation(col, nom, sous, boutons, attente)
    local p = vgui.Create("DPanel", col)
    p:Dock(TOP)
    p:SetTall(M(122))
    p:DockMargin(0, 0, 0, M(10))
    p.Paint = function(_, w, h)
        ST.Rect(0, 0, w, h, ST.V(P.texte, 0.04))
        ST.Rect(0, 0, M(3), h, attente and P.i30 or P.accent)
        ST.Texte(ST.Tronquer(nom, Titre(20, 500), w - M(32)), Titre(20, 500), M(18), M(14), P.texte)
        ST.Texte(ST.Tronquer(sous(), Police(14, 400), w - M(32)), Police(14, 400), M(18), M(44), P.dim)
    end
    local x = M(18)
    local bw = math.floor((col:GetWide() - M(30) - M(18) * 2 - M(8) * (#boutons - 1)) / #boutons)
    for _, b in ipairs(boutons) do
        local bt = LBDH_Caisses.BoutonTexte(p, b[1], b[2], 14, b[3])
        bt:SetSize(bw, M(38))
        bt:SetPos(x, M(72))
        x = x + bw + M(8)
    end
end

LBDH_Caisses.Ecrans.echanges = function(corps, fr)
    local X = LBDH_Caisses.Echange
    local J = LBDH_Caisses.EchangeJoueurs
    local Rafraichir = LBDH_Caisses.Rafraichir
    DemanderJoueurs()
    local t = CurTime()

    local col, zone = LBDH_Caisses.DeuxZones(corps)
    LBDH_Caisses.Section(col, "Invitations reçues")
    local nb = 0
    for _, r in ipairs(X.recues) do
        if r.fin > t then
            nb = nb + 1
            Invitation(col, r.nom, function() return "vous propose un échange · expire dans " .. math.max(0, math.ceil(r.fin - CurTime())) .. " s" end, {
                { "Accepter", "plein", function() Op("accepter", r.sid) end },
                { "Refuser", "gris", function() Op("refuser", r.sid) end },
            })
        end
    end
    if nb == 0 then
        local v = vgui.Create("DPanel", col)
        v:Dock(TOP)
        v:SetTall(M(30))
        v.Paint = function(_, w, h) ST.Texte("Aucune pour l'instant.", Police(15, 400), 0, h / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end
    if X.envoyee and X.envoyee.fin > t then
        LBDH_Caisses.Section(col, "Envoyée", M(26))
        local env = X.envoyee
        Invitation(col, env.nom, function() return "en attente de sa réponse · expire dans " .. math.max(0, math.ceil(env.fin - CurTime())) .. " s" end, {
            { "Annuler", "gris", function() Op("annuler") end },
        }, true)
    end
    if X.session then
        local s = X.session
        LBDH_Caisses.Section(col, "En cours", M(26))
        Invitation(col, s.nom, function() return "échange ouvert" end, {
            { "Reprendre", "plein", LBDH_Caisses.OuvrirEchange },
        })
    end
    LBDH_Caisses.Aide(col, "Un échange, c'est skin contre skin : pas de points. Un échange par minute. Une pièce en vente au Marché ne peut pas être échangée tant qu'elle y est.", BOTTOM)

    local tete = LBDH_Caisses.Tete(zone, "Échanges", "choisis un joueur connecté")
    tete:Ajouter(LBDH_Caisses.Recherche(nil, M(250), "Chercher un joueur…", function() Rafraichir() end, "rechercheJoueur"))

    local cherche = string.lower(ETAT.rechercheJoueur or "")
    local liste = {}
    for _, j in ipairs(J.liste) do
        if cherche == "" or string.find(string.lower(j.nom), cherche, 1, true) then liste[#liste + 1] = j end
    end
    table.sort(liste, function(a, b) return string.lower(a.nom) < string.lower(b.nom) end)

    local tab = LBDH_Caisses.Tableau(zone, { { nom = "Joueur" }, { nom = "Poste", w = 420 }, { nom = "Pièces", w = 120 }, { nom = "", w = 280, droite = true } }, 64)
    if #liste == 0 then
        tab.Vide(#J.liste == 0 and "Personne d'autre n'est connecté." or "Aucun joueur ne correspond à cette recherche.")
        return
    end
    local recuesDe = {}
    for _, r in ipairs(X.recues) do if r.fin > t then recuesDe[r.sid] = true end end
    for _, j in ipairs(liste) do
        local ply = player.GetBySteamID64(j.sid)
        local poste = IsValid(ply) and team.GetName(ply:Team()) or ""
        -- ce qui remplace le bouton (nil : bouton « Proposer »)
        local function Statut()
            if X.session then return X.session.sid == j.sid and "échange en cours" or "" end
            if j.occupe then return "déjà en échange" end
            if X.envoyee and X.envoyee.sid == j.sid and X.envoyee.fin > CurTime() then return "invitation envoyée" end
            return nil
        end
        local r = tab.Ligne(nil, function(_, w, h, cols)
            ST.Texte(ST.Tronquer(j.nom, Titre(19, 500), cols[1].w), Titre(19, 500), cols[1].x, h / 2, P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Texte(ST.Tronquer(poste, Police(15, 400), cols[2].w), Police(15, 400), cols[2].x, h / 2, P.texte2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Texte(tostring(j.n), Titre(18, 500), cols[3].x, h / 2, j.n > 0 and P.texte or P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local st = Statut()
            if st then ST.Texte(st, Police(14, 400), cols[4].x + cols[4].w, h / 2, P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
        end)
        local accepte = recuesDe[j.sid]
        local b = LBDH_Caisses.BoutonTexte(r, accepte and "Accepter son invitation" or "Proposer un échange", "plein", 14, function()
            if DelaiRestant() > 0 then return end
            Op(accepte and "accepter" or "inviter", j.sid)
        end, function()
            local d = DelaiRestant()
            if d > 0 then return "Possible dans " .. d .. " s" end
            return accepte and "Accepter son invitation" or "Proposer un échange"
        end, function() return DelaiRestant() == 0 end)
        b:SetSize(M(250), M(40))
        r.PerformLayout = function(_, w, h) b:SetPos(w - M(20) - b:GetWide(), h / 2 - M(20)) end
        r.Think = function() b:SetVisible(Statut() == nil) end
    end
end

