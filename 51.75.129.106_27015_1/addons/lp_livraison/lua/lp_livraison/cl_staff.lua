-- oink.industries
-- lua source: addons/lp_livraison/lua/lp_livraison/cl_staff.lua
--[[-------------------------------------------------------------------------
    lp_livraison : page « Livraison » du panneau staff F6 (lp_moderation, M.PagesExtra) — accès ULX « lp_livraison_gerer ».
    - Poser un restaurant ou une adresse là où l'on se tient (nom dans le champ).
    - Liste de tous les points de la carte : aller au point, retirer (deux clics).
    - « Voir les points » : colonnes et noms pendant 10 min après le clic, uniquement pour soi.
    Rien n'est décidé ici : le serveur revérifie l'accès à chaque action.
    lp_moderation se charge après lp_livraison : la page est ajoutée à Initialize.
---------------------------------------------------------------------------]]
local R = LPLivraison
local cfg = R.Config

local st = { points = {}, finApercu = 0, confirmer = nil, confirmerT = 0, demande = 0 }
R.StaffEtat = st

local function envoyer(op, ecrire)
    net.Start("LPLivraison.Staff")
    net.WriteUInt(op, 3)
    if ecrire then ecrire() end
    net.SendToServer()
end

net.Receive("LPLivraison.StaffListe", function()
    local l = {}
    for i = 1, net.ReadUInt(10) do
        l[i] = { id = net.ReadUInt(24), type = net.ReadUInt(2), nom = net.ReadString(), pos = net.ReadVector() }
    end
    local sig = {}
    for i, p in ipairs(l) do sig[i] = p.id .. ":" .. p.nom end
    sig = table.concat(sig, "|")
    st.points = l
    if sig ~= st.sig then st.sig = sig if st.remplir then st.remplir() end end
end)

local function actif() return RealTime() < st.finApercu end

---------------------------------------------------------------- aperçu dans le monde
local faisceau = Material("trails/laser")
hook.Add("PostDrawTranslucentRenderables", "LPLivraison.ApercuStaff", function(_, ciel)
    if ciel or not actif() then return end
    render.SetMaterial(faisceau)
    local oeil = EyePos()
    for _, p in ipairs(st.points) do
        if p.pos:DistToSqr(oeil) < 6000 ^ 2 then
            local c = p.type == 1 and cfg.Couleurs.Resto or cfg.Couleurs.Adresse
            render.DrawBeam(p.pos, p.pos + Vector(0, 0, 400), 24, 0, 1, Color(c[1], c[2], c[3], 190))
        end
    end
end)
hook.Add("HUDPaint", "LPLivraison.ApercuStaff", function()
    if not actif() then return end
    local oeil = EyePos()
    for _, p in ipairs(st.points) do
        if p.pos:DistToSqr(oeil) < 4000 ^ 2 then
            local sc = (p.pos + Vector(0, 0, 90)):ToScreen()
            if sc.visible then
                local c = p.type == 1 and cfg.Couleurs.Resto or cfg.Couleurs.Adresse
                draw.SimpleTextOutlined(string.format("#%d %s", p.id, p.nom), "DermaDefaultBold", sc.x, sc.y, Color(c[1], c[2], c[3]), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
                draw.SimpleTextOutlined(p.type == 1 and "restaurant" or "adresse", "DermaDefault", sc.x, sc.y + 14, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
            end
        end
    end
end)

---------------------------------------------------------------- page
local function page(zone)
    local H, M = LPHud, LPMod.Panneau
    local C, S = H.Config.Couleurs, H.S
    local P, L = {}, {}
    P.Titre  = LPMod.Police("LPLivSTitre", 700, 14)
    P.Texte  = LPMod.Police("LPLivSTexte", 500, 12)
    P.Petit  = LPMod.Police("LPLivSPetit", 600, 11)
    P.Bouton = LPMod.Police("LPLivSBouton", 700, 12)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
    local ROUGE = C.Rouge or { 229, 72, 77 }

    local function bouton(parent, label, w, h, couleur, allume, fn)
        local b = vgui.Create("DButton", parent)
        b:SetText("") b:SetCursor("hand") b:SetSize(w, h)
        b.Paint = function(self, pw, ph)
            local on = allume and allume()
            H.Boite(0, 0, pw, ph, ph / 2, on and (couleur or C.Actif) or (self:IsHovered() and C.ActifBord or C.Champ))
            H.Texte(isfunction(label) and label() or label, P.Bouton, pw / 2, (ph - L.Bouton) / 2, (on and couleur == C.Bouton) and C.BoutonTexte or C.Texte, 255, 1)
        end
        b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") fn() end
        return b
    end
    local function deuxClics(cle) return st.confirmer == cle and RealTime() < st.confirmerT end
    local function armer(cle) st.confirmer, st.confirmerT = cle, RealTime() + 3 end
    local oui = function() return true end

    local zw, zh = zone:GetSize()
    local pad = S(26)
    local gw = S(260)

    -- colonne de gauche : poser un point
    local champ = M.ChampTexte and M.ChampTexte(zone, gw, S(34), "Nom (ex. Pizza Bella, 12 rue de Rivoli)…", nil)
    if champ then
        champ:SetPos(pad, S(16))
        champ.saisie:SetUpdateOnType(false)
    end
    local function nomSaisi()
        local nom = champ and string.Trim(champ.saisie:GetValue() or "") or ""
        if nom == "" then if H.Notifier then H.Notifier("Écris d'abord le nom du point.", 1, 3) end return nil end
        champ.saisie:SetText("")
        return nom
    end
    local b1 = bouton(zone, "Restaurant ici", gw, S(32), C.Bouton, oui, function()
        local nom = nomSaisi() if nom then envoyer(2, function() net.WriteString(nom) end) end
    end)
    b1:SetPos(pad, S(58))
    local b2 = bouton(zone, "Adresse ici", gw, S(32), C.Bouton, oui, function()
        local nom = nomSaisi() if nom then envoyer(3, function() net.WriteString(nom) end) end
    end)
    b2:SetPos(pad, S(96))
    local b3 = bouton(zone, function() return actif() and "Masquer les points" or "Voir les points · 10 min" end,
        gw, S(32), C.Actif, actif, function()
            st.finApercu = actif() and 0 or RealTime() + 600
        end)
    b3:SetPos(pad, S(134))
    local aide = vgui.Create("DPanel", zone)
    aide:SetPos(pad, S(178)) aide:SetSize(gw, zh - S(194))
    aide.Paint = function(_, w)
        local nr, na = 0, 0
        for _, p in ipairs(st.points) do if p.type == 1 then nr = nr + 1 else na = na + 1 end end
        local y = 0
        H.Texte(nr .. " restaurants · " .. na .. " adresses", P.Titre, 0, y, C.Texte) y = y + L.Titre + S(10)
        for _, t in ipairs({
            "Restaurant : mets-toi là où doit se tenir le serveur,",
            "regard vers la rue. Il n'est visible que par les livreurs.",
            "",
            "Adresse : sur le trottoir, devant la porte du client,",
            "à plus de " .. LPLivraison.Metres(cfg.DistanceMin) .. " m d'un restaurant.",
            "",
            "Doré = restaurant · vert = adresse.",
        }) do
            H.Texte(t, P.Petit, 0, y, C.TexteGris) y = y + L.Petit + S(3)
        end
    end

    -- partie droite : liste des points
    local dx = pad + gw + S(20)
    local dw = zw - dx - pad
    local liste = vgui.Create("DScrollPanel", zone)
    liste:SetPos(dx, S(16)) liste:SetSize(dw, zh - S(32))
    if M.Defilement then M.Defilement(liste) end

    function st.remplir()
        if not IsValid(liste) then st.remplir = nil return end
        liste:Clear()
        local tri = {}
        for _, p in ipairs(st.points) do tri[#tri + 1] = p end
        local moi = LocalPlayer():GetPos()
        table.sort(tri, function(a, b)
            if a.type ~= b.type then return a.type < b.type end
            return a.pos:DistToSqr(moi) < b.pos:DistToSqr(moi)
        end)
        if #tri == 0 then
            local v = liste:Add("DPanel") v:SetSize(dw - S(10), S(50))
            v.Paint = function(_, w) H.Texte("Aucun point sur cette carte.", P.Texte, w / 2, S(16), C.TexteGris, 255, 1) end
        end
        local y = 0
        for _, p in ipairs(tri) do
            local l = liste:Add("DPanel")
            l:SetPos(0, y) l:SetSize(dw - S(10), S(48))
            l.Paint = function(_, w, h)
                H.Boite(0, 0, w, h, S(10), C.Carte)
                local c = p.type == 1 and cfg.Couleurs.Resto or cfg.Couleurs.Adresse
                H.Boite(S(12), h / 2 - S(5), S(10), S(10), S(5), c)
                H.Texte(H.Couper(p.nom, P.Titre, w - S(330)), P.Titre, S(32), S(8), C.Texte)
                local m = R.Metres(LocalPlayer():GetPos():Distance(p.pos))
                H.Texte(string.format("#%d · %s · à %d m", p.id, p.type == 1 and "restaurant" or "adresse", m), P.Petit, S(32), S(8) + L.Titre + S(3), C.TexteGris)
            end
            local al = bouton(l, "Aller", S(90), S(30), nil, nil, function() envoyer(5, function() net.WriteUInt(p.id, 24) end) end)
            al:SetPos(dw - S(10) - S(90) - S(140) - S(18), S(9))
            local rt = bouton(l, function() return deuxClics("suppr" .. p.id) and "Confirmer" or "Retirer" end, S(130), S(30), ROUGE,
                function() return deuxClics("suppr" .. p.id) end, function()
                    if deuxClics("suppr" .. p.id) then st.confirmer = nil envoyer(4, function() net.WriteUInt(p.id, 24) end) else armer("suppr" .. p.id) end
                end)
            rt:SetPos(dw - S(10) - S(130) - S(10), S(9))
            y = y + S(54)
        end
    end
    st.sig = nil
    st.remplir()
    envoyer(1)
    zone.Think = function()
        if RealTime() >= st.demande then
            st.demande = RealTime() + 5
            envoyer(1)
        end
    end
end

local function enregistrer()
    local M = LPMod and LPMod.Panneau
    if not M or not LPHud then return false end
    M.PagesExtra = M.PagesExtra or {}
    local def = { id = "livraison", titre = "Livraison", icone = "timer", acces = "lp_livraison_gerer", construire = page }
    for i, pe in ipairs(M.PagesExtra) do if pe.id == def.id then M.PagesExtra[i] = def return true end end
    M.PagesExtra[#M.PagesExtra + 1] = def
    return true
end
if not enregistrer() then hook.Add("Initialize", "LPLivraison.PageStaff", function() if not enregistrer() then timer.Simple(5, enregistrer) end end) end

