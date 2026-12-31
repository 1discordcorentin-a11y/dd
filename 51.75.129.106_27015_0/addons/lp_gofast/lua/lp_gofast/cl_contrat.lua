-- oink.industries
-- lua source: addons/lp_gofast/lua/lp_gofast/cl_contrat.lua
--[[-------------------------------------------------------------------------
    lp_gofast : fenêtre du Contact et invitations (client)
    Le serveur revérifie tout : ce fichier n'affiche que ce qu'il reçoit et envoie des demandes.
---------------------------------------------------------------------------]]
local G = LPGoFast
local H = LPHud
if not H then
    ErrorNoHalt("[lp_gofast] lp_hud est introuvable : l'interface ne sera pas affichée.\n")
    return
end
local S = H.S
local HC = H.Config and H.Config.Couleurs or {}
local C = {
    Marine = HC.Marine or { 11, 20, 40 }, Carte = HC.MarineCarte or { 19, 30, 54 }, Bord = HC.MarineBord or { 34, 48, 77 },
    Ivoire = HC.Ivoire or { 243, 239, 227 }, Or = HC.Or or { 198, 163, 94 }, Gris = HC.TexteMarine or { 155, 164, 185 },
    Doux = HC.DouxMarine or { 155, 164, 185 }, Rouge = { 217, 71, 77 }, Vert = { 92, 184, 120 },
}
G.C = C

local P, L = {}, {}
local function polices()
    P.Titre = H.Police("GFTitre", 800, 18)
    P.Sous = H.Police("GFSous", 600, 13)
    P.Texte = H.Police("GFTexte", 500, 13)
    P.Gras = H.Police("GFGras", 700, 14)
    P.Petit = H.Police("GFPetit", 600, 12)
    P.Bouton = H.Police("GFBouton", 700, 14)
    P.Chiffre = H.Police("GFChiffre", 800, 22)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPGoFast", polices)
G.P, G.L = P, L

local function argent(n) return H.Argent and H.Argent(n) or (tostring(n) .. " €") end
local function sortie(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end

---------------------------------------------------------------- bouton maison
local function bouton(parent, texte, principal, fn)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.survol = 0
    function b:Paint(w, h)
        self.survol = H.Lisser(self.survol, self:IsHovered() and self:IsEnabled() and 1 or 0, 14)
        local a = self:IsEnabled() and 255 or 110
        local fond = principal and H.Melange(C.Or, C.Ivoire, self.survol * 0.35) or H.Melange(C.Carte, C.Bord, self.survol)
        H.Boite(0, 0, w, h, S(10), fond, a)
        if not principal then H.BoiteBord(0, 0, w, h, S(10), fond, C.Bord, a) end
        H.Texte(texte, P.Bouton, w / 2, (h - L.Bouton) / 2, principal and C.Marine or C.Ivoire, a, 1)
        return true
    end
    b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") fn() end
    return b
end

---------------------------------------------------------------- fenêtre du Contact
local fenetre
local function fermer() if IsValid(fenetre) then fenetre:Remove() end fenetre = nil end

local function ouvrir(d)
    fermer()
    local w = S(440)
    local candidats = {}
    for _, i in ipairs(d.c or {}) do
        local e = Entity(i)
        if IsValid(e) and e:IsPlayer() then candidats[#candidats + 1] = e end
    end
    local choisis = {}
    local hLigne = S(34)
    local hListe = (#candidats > 0 and (#candidats * (hLigne + S(6)) + L.Gras + S(14)) or 0)
    local intro = (d.bl or 6) .. " blocs à charger dans une caisse, tu roules " .. LPGoFast.Duree(d.ch or 300) .. " sans jamais t'arrêter, puis tu les livres à mon acheteur. Plus tu lui en remets, plus tu touches. Les flics vont te pister. Tu poses la mise, je t'envoie l'adresse sur ton téléphone. Si tu te fais serrer, je ne te connais pas."
    local lignes = H.Lignes(intro, P.Texte, w - S(48), 6)
    local h = S(78) + #lignes * (L.Texte + S(3)) + S(16) + S(150) + hListe + S(70)

    local p = vgui.Create("EditablePanel")
    fenetre = p
    p:SetSize(w, h)
    p:Center()
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.t0 = RealTime()
    function p:Think()
        if input.IsKeyDown(KEY_ESCAPE) then fermer() gui.HideGameUI() end
        if not IsValid(LocalPlayer()) or not LocalPlayer():Alive() then fermer() end
    end
    function p:Paint(pw, ph)
        local k = sortie((RealTime() - self.t0) / 0.2)
        local a = 255 * k
        H.BoiteBord(0, 0, pw, ph, S(18), C.Marine, C.Bord, 245 * k)
        H.Rond(S(36), S(38), S(16), C.Carte, a)
        H.Icone("user", S(36), S(38), S(16), C.Or, a)
        H.Texte("Le Contact", P.Titre, S(62), S(18), C.Ivoire, a)
        H.Texte("« T'as besoin de travail ? »", P.Sous, S(62), S(18) + L.Titre + S(2), C.Gris, a)
        H.Rect(S(24), S(70), pw - S(48), 1, C.Bord, a)
        local y = S(80)
        for _, l in ipairs(lignes) do H.Texte(l, P.Texte, S(24), y, C.Doux, a) y = y + L.Texte + S(3) end
        y = y + S(12)
        -- valeurs
        local cases = {
            { "Mise", argent(d.m) }, { "Gain seul · à deux (" .. (d.bl or 6) .. " blocs)", argent(d.g) .. " · " .. argent(d.g2 or d.g) },
            { "À tenir", LPGoFast.Duree(d.ch or 210) }, { "Immobile au plus", (d.im or 30) .. " s" },
        }
        local cw = (pw - S(48) - S(10)) / 2
        for i, c in ipairs(cases) do
            local cx = S(24) + ((i - 1) % 2) * (cw + S(10))
            local cy = y + math.floor((i - 1) / 2) * S(56)
            H.Boite(cx, cy, cw, S(48), S(10), C.Carte, a)
            H.Texte(c[1], P.Petit, cx + S(12), cy + S(7), C.Doux, a)
            H.Texte(c[2], P.Gras, cx + S(12), cy + S(7) + L.Petit + S(3), i == 2 and C.Or or C.Ivoire, a)
        end
        y = y + S(116)
        -- état
        local ok = d.ok == 1
        H.Rond(S(30), y + L.Petit / 2, S(4), ok and C.Vert or C.Rouge, a)
        H.Texte(ok and ("Prêt · " .. d.po .. " agent(s) de police en service") or d.r, P.Petit, S(42), y, ok and C.Gris or C.Rouge, a)
        if #candidats > 0 then
            y = y + L.Petit + S(14)
            H.Texte("Équipiers (" .. (d.eq - 1) .. " au plus, ils devront accepter)", P.Gras, S(24), y, C.Ivoire, a)
        end
    end
    -- équipiers proposés
    local y = S(80) + #lignes * (L.Texte + S(3)) + S(12) + S(116) + L.Petit + S(14) + L.Gras + S(10)
    for _, e in ipairs(candidats) do
        local c = vgui.Create("DButton", p)
        c:SetText("")
        c:SetPos(S(24), y)
        c:SetSize(w - S(48), hLigne)
        function c:Paint(cw, ch)
            local on = choisis[e] == true
            H.Boite(0, 0, cw, ch, S(8), on and C.Bord or C.Carte, 255)
            H.Boite(S(10), (ch - S(16)) / 2, S(16), S(16), S(4), on and C.Or or C.Marine, 255)
            if on then H.Icone("check", S(18), ch / 2, S(11), C.Marine, 255) end
            H.Texte(IsValid(e) and (H.NomVisible and H.NomVisible(e) or e:Nick()) or "?", P.Texte, S(36), (ch - L.Texte) / 2, C.Ivoire, 255)
            return true
        end
        function c:DoClick()
            if choisis[e] then choisis[e] = nil
            else
                local n = 0
                for _ in pairs(choisis) do n = n + 1 end
                if n < d.eq - 1 then choisis[e] = true end
            end
            surface.PlaySound("ui/buttonclick.wav")
        end
        y = y + hLigne + S(6)
    end
    -- boutons
    local bw = (w - S(48) - S(10)) / 2
    local lancer = bouton(p, "Poser la mise · " .. argent(d.m), true, function()
        local l = {}
        for e in pairs(choisis) do if IsValid(e) then l[#l + 1] = e end end
        net.Start("LPGoFast.Lancer")
        net.WriteUInt(math.min(#l, 7), 3)
        for i = 1, math.min(#l, 7) do net.WriteEntity(l[i]) end
        net.SendToServer()
        fermer()
    end)
    lancer:SetPos(S(24), h - S(56))
    lancer:SetSize(bw, S(38))
    lancer:SetEnabled(d.ok == 1)
    local autre = d.chef == 1
        and bouton(p, "Abandonner le contrat", false, function() net.Start("LPGoFast.Abandonner") net.SendToServer() fermer() end)
        or bouton(p, "Pas maintenant", false, fermer)
    autre:SetPos(S(24) + bw + S(10), h - S(56))
    autre:SetSize(bw, S(38))
end

net.Receive("LPGoFast.Fenetre", function()
    local d = util.JSONToTable(net.ReadString() or "") or {}
    ouvrir(d)
end)

---------------------------------------------------------------- invitation
local invitation
net.Receive("LPGoFast.Invitation", function()
    local chef, fin = net.ReadString(), net.ReadFloat()
    if IsValid(invitation) then invitation:Remove() end
    local w, h = S(360), S(150)
    local p = vgui.Create("EditablePanel")
    invitation = p
    p:SetSize(w, h)
    p:SetPos(ScrW() - w - S(24), ScrH() * 0.35)
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.t0 = RealTime()
    surface.PlaySound("buttons/button17.wav")
    local function repondre(oui)
        net.Start("LPGoFast.Repondre")
        net.WriteBool(oui)
        net.SendToServer()
        if IsValid(p) then p:Remove() end
    end
    function p:Think()
        if CurTime() > fin then self:Remove() end
    end
    function p:Paint(pw, ph)
        local a = 255 * sortie((RealTime() - self.t0) / 0.2)
        H.BoiteBord(0, 0, pw, ph, S(16), C.Marine, C.Bord, 245 * a / 255)
        H.Icone("box", S(30), S(30), S(16), C.Or, a)
        H.Texte("Go-fast", P.Gras, S(50), S(20), C.Ivoire, a)
        H.Texte(H.Couper(chef .. " te propose un coup.", P.Texte, pw - S(70)), P.Texte, S(50), S(20) + L.Gras + S(2), C.Gris, a)
        local reste = math.max(0, fin - CurTime())
        H.Texte("Réponds dans " .. math.ceil(reste) .. " s", P.Petit, S(50), S(20) + L.Gras + L.Texte + S(6), C.Doux, a)
    end
    local bw = (w - S(40) - S(10)) / 2
    local oui = bouton(p, "Accepter", true, function() repondre(true) end)
    oui:SetPos(S(20), h - S(52)) oui:SetSize(bw, S(36))
    local non = bouton(p, "Refuser", false, function() repondre(false) end)
    non:SetPos(S(20) + bw + S(10), h - S(52)) non:SetSize(bw, S(36))
end)

