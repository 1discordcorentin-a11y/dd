-- oink.industries
-- lua source: addons/lp_autoecole/lua/lp_autoecole/cl_autoecole.lua
--[[-------------------------------------------------------------------------
    lp_autoecole : client — fenêtre du PC (accueil, questions du code, résultat), bandeau et balises de l'examen.
    Le client n'a jamais les bonnes réponses : il affiche ce que le serveur envoie et renvoie le numéro choisi.
---------------------------------------------------------------------------]]
local A = LPAutoEcole
local cfg = A.Config

---------------------------------------------------------------- style (lp_hud si présent)
-- lp_hud se charge après lp_autoecole (ordre alphabétique) : toujours relire LPHud au moment de l'appel
local function S(v) return LPHud and LPHud.S and LPHud.S(v) or v end
local COUL = {
    fond = Color(11, 20, 40, 250), carte = Color(19, 30, 54), bord = Color(34, 48, 77), texte = Color(243, 239, 227),
    gris = Color(155, 164, 185), doux = Color(155, 164, 185), or_ = Color(198, 163, 94), vert = Color(70, 190, 110),
    rouge = Color(229, 72, 77), bouton = Color(243, 239, 227), boutonTexte = Color(11, 20, 40), survol = Color(27, 41, 66),
}
local P = {}
local function polices()
    local H = LPHud
    local function f(nom, poids, taille)
        if H and H.Police then P[nom] = H.Police("AE" .. nom, poids, taille) return end
        surface.CreateFont("LPAE." .. nom, { font = "Roboto", size = taille, weight = poids, extended = true })
        P[nom] = "LPAE." .. nom
    end
    f("Titre", 800, 22) f("Sous", 600, 13) f("Corps", 500, 15) f("Question", 700, 19) f("Bouton", 800, 14) f("Grand", 800, 44) f("Petit", 600, 12)
end
polices()
hook.Add("Initialize", "LPAE.Polices", polices)
hook.Add("LPHud_Echelle", "LPAE.Polices", polices)

-- découpe en lignes (lp_hud si présent, sinon découpe simple par mots)
local function lignes(t, police, largeur)
    if LPHud and LPHud.Lignes then return LPHud.Lignes(t, police, largeur, 8) end
    surface.SetFont(police)
    local res, cur = {}, ""
    for mot in string.gmatch(t, "%S+") do
        local essai = cur == "" and mot or (cur .. " " .. mot)
        if surface.GetTextSize(essai) > largeur and cur ~= "" then res[#res + 1] = cur cur = mot else cur = essai end
    end
    if cur ~= "" then res[#res + 1] = cur end
    return res
end
local function duree(s)
    s = math.max(0, math.floor(s))
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

---------------------------------------------------------------- fenêtre
local F                 -- panneau ouvert
local etat = {}         -- données de l'écran courant

local function envoyer(action, choix)
    net.Start("LPAE.Action")
        net.WriteUInt(action, 3)
        if choix then net.WriteUInt(choix, 3) end
    net.SendToServer()
end

local function fermer()
    if IsValid(F) then F:Remove() end
    F = nil
end
-- fermer et se lever de la chaise du poste
local function quitter()
    envoyer(4)
    fermer()
end

local function bouton(parent, texte, actif, fn, principal)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Texte, b.Actif, b.Principal = texte, actif ~= false, principal
    b.Paint = function(s, w, h)
        local survol = s:IsHovered() and s.Actif
        local fond = s.Principal and (s.Actif and COUL.bouton or COUL.bord) or (survol and COUL.survol or COUL.carte)
        draw.RoundedBox(S(8), 0, 0, w, h, s.Principal and fond or COUL.bord)
        if not s.Principal then draw.RoundedBox(S(8), 1, 1, w - 2, h - 2, fond) end
        local c = s.Principal and (s.Actif and COUL.boutonTexte or COUL.doux) or (s.Actif and COUL.texte or COUL.doux)
        draw.SimpleText(s.Texte, P.Bouton, w / 2, h / 2, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function(s) if s.Actif then surface.PlaySound("ui/buttonclick.wav") fn() end end
    b.SetBounds = function(s, x, y, w, h) s:SetPos(x, y) s:SetSize(w, h) return s end   -- (n'existe pas dans GMod)
    return b
end

local function ouvrirFenetre()
    if IsValid(F) then F:Clear() return F end
    F = vgui.Create("EditablePanel")
    F:SetSize(S(760), S(520))
    F:Center()
    F:MakePopup()
    F:SetKeyboardInputEnabled(false)
    F.Paint = function(s, w, h)
        draw.RoundedBox(S(14), 0, 0, w, h, COUL.bord)
        draw.RoundedBox(S(14), 1, 1, w - 2, h - 2, COUL.fond)
        draw.SimpleText("AUTO-ÉCOLE · LIBERTY PARIS", P.Sous, S(28), S(22), COUL.or_)
        draw.SimpleText(s.Titre or "", P.Titre, S(28), S(40), COUL.texte)
        if s.Dessin then s:Dessin(w, h) end
    end
    F.Fermeture = function() quitter() end
    return F
end

-- 1. accueil
local function accueil(d)
    local f = ouvrirFenetre()
    f.Titre = "Permis de conduire"
    f.Dessin = nil
    local w, h = f:GetSize()
    local function carte(y, titre, statut, couleur, details)
        local c = vgui.Create("DPanel", f)
        c:SetPos(S(28), y)
        c:SetSize(w - S(56), S(150))
        c.Paint = function(s, cw, ch)
            draw.RoundedBox(S(10), 0, 0, cw, ch, COUL.bord)
            draw.RoundedBox(S(10), 1, 1, cw - 2, ch - 2, COUL.carte)
            draw.SimpleText(titre, P.Question, S(20), S(16), COUL.texte)
            draw.SimpleText(statut, P.Sous, cw - S(20), S(20), couleur, TEXT_ALIGN_RIGHT)
            for i, l in ipairs(details) do draw.SimpleText(l, P.Corps, S(20), S(46) + (i - 1) * S(22), COUL.gris) end
        end
        return c
    end
    -- code
    local statutCode, coulCode = "À passer", COUL.or_
    if d.permis == "valide" then statutCode, coulCode = "Permis déjà obtenu", COUL.vert
    elseif d.code then statutCode, coulCode = "Obtenu", COUL.vert
    elseif d.attenteCode > 0 then statutCode, coulCode = "Nouvel essai dans " .. math.ceil(d.attenteCode / 60) .. " min", COUL.rouge end
    local c1 = carte(S(80), "1. Code de la route", statutCode, coulCode, {
        d.questions .. " questions tirées au hasard, " .. d.requis .. " bonnes réponses pour réussir.",
        cfg.Code.Duree .. " secondes par question. Frais : " .. d.prixCode .. " € (banque, sinon liquide).",
    })
    local okCode = not d.code and d.attenteCode == 0 and d.permis ~= "valide"
    bouton(c1, (d.code or d.permis == "valide") and "Code obtenu" or ("Commencer le code · " .. d.prixCode .. " €"), okCode,
        function() envoyer(1) end, true):SetBounds(c1:GetWide() - S(260), S(100), S(240), S(36))
    -- conduite
    local statutC, coulC = "Disponible", COUL.vert
    if d.permis == "valide" then statutC, coulC = "Permis valide", COUL.vert
    elseif not d.possible then statutC, coulC = "Indisponible", COUL.rouge end
    local det = { "Voiture de l'auto-école, parcours balisé : suis les balises, respecte les limites.",
                  cfg.Conduite.FautesMax .. " fautes ou une faute grave = échec. Frais : " .. d.prixConduite .. " €." }
    if not d.possible and d.raison ~= "" and d.permis ~= "valide" then det[2] = d.raison end
    local c2 = carte(S(246), "2. Examen de conduite", statutC, coulC, det)
    bouton(c2, "Passer l'examen · " .. d.prixConduite .. " €", d.possible, function() envoyer(3) fermer() end, true)
        :SetBounds(c2:GetWide() - S(260), S(100), S(240), S(36))
    bouton(f, "Se lever", true, quitter):SetBounds(w - S(148), h - S(62), S(120), S(38))
end

-- 2. question
local function question(d)
    local f = ouvrirFenetre()
    f.Titre = "Code de la route — question " .. d.i .. " / " .. d.total
    local w, h = f:GetSize()
    local fin = CurTime() + d.duree
    local lignesQ = lignes(d.q, P.Question, w - S(56))
    f.Dessin = function(s, fw)
        -- temps restant
        local k = math.Clamp((fin - CurTime()) / cfg.Code.Duree, 0, 1)
        draw.RoundedBox(S(3), S(28), S(76), fw - S(56), S(6), COUL.carte)
        draw.RoundedBox(S(3), S(28), S(76), (fw - S(56)) * k, S(6), k > 0.3 and COUL.or_ or COUL.rouge)
        draw.SimpleText(math.ceil(math.max(0, fin - CurTime())) .. " s", P.Sous, fw - S(28), S(48), COUL.gris, TEXT_ALIGN_RIGHT)
        for i, l in ipairs(lignesQ) do draw.SimpleText(l, P.Question, S(28), S(100) + (i - 1) * S(26), COUL.texte) end
    end
    local y = S(110) + #lignesQ * S(26) + S(16)
    local lettres = { "A", "B", "C", "D" }
    local boutons = {}
    for i, o in ipairs(d.opts) do
        local b = bouton(f, "", true, function()
            for _, x in ipairs(boutons) do x.Actif = false end
            boutons[i].Choisi = true
            envoyer(2, i)
        end)
        b:SetBounds(S(28), y, w - S(56), S(56))
        b.Paint = function(s, bw, bh)
            local survol = s:IsHovered() and s.Actif
            draw.RoundedBox(S(10), 0, 0, bw, bh, s.Choisi and COUL.or_ or COUL.bord)
            draw.RoundedBox(S(10), 1, 1, bw - 2, bh - 2, (survol or s.Choisi) and COUL.survol or COUL.carte)
            draw.RoundedBox(S(8), S(10), S(10), bh - S(20), bh - S(20), COUL.fond)
            draw.SimpleText(lettres[i], P.Bouton, S(10) + (bh - S(20)) / 2, bh / 2, COUL.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(o, P.Corps, bh + S(4), bh / 2, s.Actif and COUL.texte or COUL.gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        boutons[i] = b
        y = y + S(66)
    end
    f.Touche = function(k) if boutons[k] and boutons[k].Actif then boutons[k]:DoClick() end end
    bouton(f, "Abandonner", true, function() envoyer(4) end):SetBounds(w - S(148), h - S(62), S(120), S(38))
    f.Fermeture = function() envoyer(4) end
end

-- 3. résultat
local function resultat(d)
    local f = ouvrirFenetre()
    f.Titre = "Code de la route — résultat"
    local w, h = f:GetSize()
    f.Dessin = function(s, fw)
        draw.SimpleText(d.score .. " / " .. d.total, P.Grand, S(28), S(76), d.reussi and COUL.vert or COUL.rouge)
        draw.SimpleText(d.reussi and "Code réussi : tu peux passer l'examen de conduite." or
            (d.attente > 0 and ("Code échoué. Nouvel essai dans " .. math.ceil(d.attente / 60) .. " min.")
                or "Code échoué. Tu peux le repasser tout de suite."), P.Corps, S(28), S(134), COUL.texte)
    end
    if #d.corrections > 0 then
        local sc = vgui.Create("DScrollPanel", f)
        if LPHud and LPHud.StyliserListe then LPHud.StyliserListe(sc) end
        sc:SetPos(S(28), S(166))
        sc:SetSize(w - S(56), h - S(166) - S(80))
        for _, c in ipairs(d.corrections) do
            local p = sc:Add("DPanel")
            p:Dock(TOP)
            p:DockMargin(0, 0, 0, S(8))
            local lq = lignes(c.q, P.Corps, w - S(100))
            local le = c.e ~= "" and lignes(c.e, P.Petit, w - S(100)) or {}
            p:SetTall(S(16) + #lq * S(20) + S(22) + #le * S(17) + S(10))
            p.Paint = function(s, pw, ph)
                draw.RoundedBox(S(8), 0, 0, pw, ph, COUL.carte)
                local yy = S(8)
                for _, l in ipairs(lq) do draw.SimpleText(l, P.Corps, S(14), yy, COUL.texte) yy = yy + S(20) end
                draw.SimpleText("Bonne réponse : " .. c.bonne, P.Sous, S(14), yy + S(2), COUL.vert) yy = yy + S(22)
                for _, l in ipairs(le) do draw.SimpleText(l, P.Petit, S(14), yy, COUL.gris) yy = yy + S(17) end
            end
        end
    end
    bouton(f, "Se lever", true, quitter, true):SetBounds(w - S(148), h - S(62), S(120), S(38))
end

net.Receive("LPAE.Ecran", function()
    local typ = net.ReadUInt(3)
    if typ == 1 then
        accueil({ code = net.ReadBool(), attenteCode = net.ReadUInt(16), prixCode = net.ReadUInt(20), prixConduite = net.ReadUInt(20),
            permis = net.ReadString(), parcours = net.ReadBool(), possible = net.ReadBool(), raison = net.ReadString(),
            questions = net.ReadUInt(8), requis = net.ReadUInt(8) })
    elseif typ == 2 then
        local d = { i = net.ReadUInt(8), total = net.ReadUInt(8), q = net.ReadString(), opts = {} }
        for k = 1, net.ReadUInt(3) do d.opts[k] = net.ReadString() end
        d.duree = net.ReadUInt(8)
        question(d)
    elseif typ == 3 then
        local d = { score = net.ReadUInt(8), total = net.ReadUInt(8), reussi = net.ReadBool(), corrections = {} }
        for k = 1, net.ReadUInt(8) do d.corrections[k] = { q = net.ReadString(), bonne = net.ReadString(), e = net.ReadString() } end
        d.attente = net.ReadUInt(16)
        resultat(d)
    elseif typ == 4 then
        fermer()
    end
end)

-- touches 1 à 4 pendant une question
hook.Add("PlayerButtonDown", "LPAE.Touches", function(ply, b)
    if ply ~= LocalPlayer() or not IsValid(F) or not F.Touche or not IsFirstTimePredicted() then return end
    local k = (b >= KEY_1 and b <= KEY_4) and (b - KEY_1 + 1) or ((b >= KEY_PAD_1 and b <= KEY_PAD_4) and (b - KEY_PAD_1 + 1)) or nil
    if k then F.Touche(k) end
end)

---------------------------------------------------------------- examen de conduite : parcours, balises, bandeau
local parcours = { etapes = {}, courante = 0, jusqu = 0 }
net.Receive("LPAE.Parcours", function()
    local dureeAff = net.ReadUInt(12)
    local courante = net.ReadUInt(8)
    local n = net.ReadUInt(8)
    local etapes = {}
    for i = 1, n do etapes[i] = { pos = net.ReadVector(), limite = net.ReadUInt(8) } end
    local depart = net.ReadBool() and net.ReadVector() or nil
    if n == 0 or (dureeAff == 0 and courante == 0) then parcours = { etapes = {}, courante = 0, jusqu = 0 } return end
    parcours = { etapes = etapes, courante = courante, jusqu = dureeAff > 0 and (CurTime() + dureeAff) or 0, depart = depart }
end)

local MAT = Material("effects/laser1")
local OR_ = Color(198, 163, 94, 220)
local BLANC = Color(243, 239, 227, 120)
hook.Add("PostDrawTranslucentRenderables", "LPAE.Balises", function(prof, ciel)
    if prof or ciel or #parcours.etapes == 0 then return end
    local apercu = parcours.jusqu > 0
    if apercu and CurTime() > parcours.jusqu then parcours = { etapes = {}, courante = 0, jusqu = 0 } return end
    render.SetMaterial(MAT)
    for i, e in ipairs(parcours.etapes) do
        local afficher = apercu or i == parcours.courante
        if afficher then
            local c = i == parcours.courante and OR_ or BLANC
            render.DrawBeam(e.pos, e.pos + Vector(0, 0, 220), 18, 0, 1, c)
            local r = cfg.Conduite.Rayon * 0.35
            local precedent
            for k = 0, 24 do
                local a = k / 24 * math.pi * 2
                local p = e.pos + Vector(math.cos(a) * r, math.sin(a) * r, 4)
                if precedent then render.DrawBeam(precedent, p, 6, 0, 1, c) end
                precedent = p
            end
        end
    end
end)

hook.Add("HUDPaint", "LPAE.Bandeau", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    -- aperçu staff : numéros des étapes
    if parcours.jusqu > 0 then
        for i, e in ipairs(parcours.etapes) do
            local s = (e.pos + Vector(0, 0, 230)):ToScreen()
            if s.visible then draw.SimpleTextOutlined(i .. " · " .. e.limite .. " km/h", "DermaLarge", s.x, s.y, OR_, 1, 1, 1, color_black) end
        end
    end
    if not ply:GetNW2Bool("LPAE_EnExamen", false) then return end
    local n = #parcours.etapes
    local etape = ply:GetNW2Int("LPAE_Etape", 0)
    local e = parcours.etapes[etape]
    local limite = e and (e.limite > 0 and e.limite or cfg.Conduite.LimiteDefaut) or cfg.Conduite.LimiteDefaut
    local fautes = ply:GetNW2Int("LPAE_Fautes", 0)
    local reste = ply:GetNW2Float("LPAE_Fin", 0) - CurTime()
    local textes = { "EXAMEN DE CONDUITE", "Étape " .. math.min(etape, n) .. " / " .. n, "Limite " .. limite .. " km/h",
                     "Fautes " .. fautes .. " / " .. cfg.Conduite.FautesMax, duree(reste) }
    surface.SetFont(P.Bouton)
    local larg, esp = 0, S(22)
    for _, t in ipairs(textes) do larg = larg + surface.GetTextSize(t) + esp end
    local x, y, h = ScrW() / 2 - larg / 2, S(18), S(38)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("permis", x-S(10), y, larg+S(20), h, 0.5, 0) end
    draw.RoundedBox(S(10), x - S(10), y, larg + S(20) - esp, h, COUL.fond)
    for i, t in ipairs(textes) do
        local c = (i == 1 and COUL.or_) or (i == 4 and fautes > 0 and COUL.rouge) or (i == 5 and reste < 60 and COUL.rouge) or COUL.texte
        local tw = draw.SimpleText(t, P.Bouton, x, y + h / 2, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + tw + esp
    end
    if disposition then disposition.Fin() end
    -- direction de la balise
    if e then
        local s = (e.pos + Vector(0, 0, 120)):ToScreen()
        local dist = math.floor(ply:GetPos():Distance(e.pos) * 0.01905)
        if s.visible then draw.SimpleTextOutlined(dist .. " m", P.Bouton, s.x, s.y, OR_, 1, 1, 1, color_black) end
    end
end)

