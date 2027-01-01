-- oink.industries
-- lua source: addons/lp_reddition/lua/lp_reddition/cl_reddition.lua
--[[-------------------------------------------------------------------------
    lp_reddition : client
    - touche de la lampe (F) : mettre en joue la personne visée (sinon la lampe marche normalement)
    - E sur une personne à genoux / attachée : petit menu d'interaction
    - Ctrl + Maj + E : se rendre
    - bandeau pour la personne à genoux (se relever) ou attachée (temps restant)
    - indications discrètes au centre de l'écran (F : mettre en joue · E : interagir)
    Le serveur revérifie tout : ce fichier n'est que l'affichage et les demandes.
---------------------------------------------------------------------------]]
local R = LPReddition
local cfg = R.Config
local H = LPHud
if not H then
    ErrorNoHalt("[lp_reddition] lp_hud est introuvable : l'interface ne sera pas affichée.\n")
    return
end
local S = H.S
local HC = H.Config and H.Config.Couleurs or {}

-- couleurs du logo (comme le F4 et le sélecteur d'armes) : bleu nuit, ivoire, or
local C = {
    Marine = HC.Marine or { 11, 20, 40 },
    Carte  = HC.MarineCarte or { 19, 30, 54 },
    Bord   = HC.MarineBord or { 34, 48, 77 },
    Ivoire = HC.Ivoire or { 243, 239, 227 },
    Or     = HC.Or or { 198, 163, 94 },
    Gris   = HC.TexteMarine or { 155, 164, 185 },
    Doux   = HC.DouxMarine or { 155, 164, 185 },
    Rouge  = { 217, 71, 77 },
}

---------------------------------------------------------------- polices
local P, L = {}, {}
local function polices()
    P.Titre  = H.Police("RedTitre", 800, 16)
    P.Nom    = H.Police("RedNom", 600, 13)
    P.Texte  = H.Police("RedTexte", 500, 13)
    P.Bouton = H.Police("RedBouton", 700, 13)
    P.Gras   = H.Police("RedGras", 700, 14)
    P.Petit  = H.Police("RedPetit", 600, 12)
    P.Touche = H.Police("RedTouche", 800, 11)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPReddition", polices)

local function approche(cur, cible, v) return Lerp(math.min(1, FrameTime() * (v or 12)), cur, cible) end
local function sortie(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end

---------------------------------------------------------------- qui vise-t-on ?
local function joueurVise(dist)
    local moi = LocalPlayer()
    local tr = util.TraceHull({
        start = moi:EyePos(), endpos = moi:EyePos() + moi:GetAimVector() * dist,
        filter = moi, mins = Vector(-3, -3, -3), maxs = Vector(3, 3, 3), mask = MASK_SHOT,
    })
    local e = tr.Entity
    if IsValid(e) and e:IsPlayer() then return e end
end

---------------------------------------------------------------- se relever (touche saut), lu dans StartCommand
local relever = 0
function R.CommandeClient(ply, saut)
    if ply ~= LocalPlayer() then return end
    if saut then
        if relever == 0 then relever = CurTime() end
    else
        relever = 0
    end
end

---------------------------------------------------------------- menu E
local menu
local ACTIONS = R.Actions or { Attacher = 1, Detacher = 2, Armes = 3, Laisser = 4 }

local function envoyerAction(cible, action)
    if not IsValid(cible) then return end
    net.Start("LPReddition.Action")
    net.WriteEntity(cible)
    net.WriteUInt(action, 3)
    net.SendToServer()
end

local function fermerMenu()
    if IsValid(menu) then menu:Remove() end
    menu = nil
end

local function boutonsPour(etat)
    if etat == R.GENOUX then
        return {
            { "Attacher au sol", ACTIONS.Attacher, true, "lock" },
            { "Prendre ses armes", ACTIONS.Armes, false, "bag" },
            { "Le laisser partir", ACTIONS.Laisser, false, "hand" },
        }
    end
    return {
        { "Retirer les liens", ACTIONS.Detacher, true, "unlock" },
        { "Prendre ses armes", ACTIONS.Armes, false, "bag" },
    }
end

local function ouvrirMenu(cible)
    fermerMenu()
    local etat = R.Etat(cible)
    if etat ~= R.GENOUX and etat ~= R.ATTACHE then return end
    local w = S(300)
    local texte = etat == R.GENOUX
        and "Cette personne se rend. Tu peux l'attacher au sol pour l'empêcher de bouger (" .. math.floor(cfg.DureeAttache / 60) .. " min au plus) ou prendre les armes qu'elle porte."
        or "Cette personne est attachée au sol. Tu peux retirer ses liens pour la laisser repartir, ou prendre les armes qu'elle porte."
    local lignes = H.Lignes(texte, P.Texte, w - S(40), 5)
    local boutons = boutonsPour(etat)
    local bh, bg = S(38), S(8)
    local hEntete = S(64)
    local h = hEntete + #lignes * (L.Texte + S(3)) + S(18) + #boutons * (bh + bg) + S(30)

    local p = vgui.Create("EditablePanel")
    menu = p
    p:SetSize(w, h)
    p:SetPos(ScrW() / 2 + S(70), ScrH() / 2 - h / 2)
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.cible, p.etat, p.t0 = cible, etat, RealTime()

    function p:Think()
        local c = self.cible
        local moi = LocalPlayer()
        if not IsValid(c) or R.Etat(c) ~= self.etat or not IsValid(moi) or not moi:Alive() or R.Entrave(moi)
            or moi:GetPos():DistToSqr(c:GetPos()) > (cfg.DistanceInteraction * 1.6) ^ 2 then
            fermerMenu()
            return
        end
        if input.IsKeyDown(KEY_ESCAPE) then fermerMenu() gui.HideGameUI() end
    end

    function p:Paint(pw, ph)
        local k = sortie((RealTime() - self.t0) / 0.18)
        local a = 255 * k
        local dx = math.floor((1 - k) * S(14))
        H.BoiteBord(dx, 0, pw, ph, S(16), C.Marine, C.Bord, 245 * k)
        H.Rect(dx + S(20), S(56), pw - S(40), 1, C.Bord, a)
        -- en-tête : pastille or + titre + nom visible
        H.Rond(dx + S(34), S(30), S(14), C.Carte, a)
        H.Icone(self.etat == R.GENOUX and "hand" or "lock", dx + S(34), S(30), S(15), C.Or, a)
        H.Texte(self.etat == R.GENOUX and "Se rend" or "Attaché au sol", P.Titre, dx + S(56), S(13), C.Ivoire, a)
        H.Texte(H.Couper(H.NomVisible(self.cible), P.Nom, pw - S(80)), P.Nom, dx + S(56), S(13) + L.Titre + S(1), C.Gris, a)
        local y = hEntete + S(4)
        for _, l in ipairs(lignes) do
            H.Texte(l, P.Texte, dx + S(20), y, C.Doux, a)
            y = y + L.Texte + S(3)
        end
    end

    local y = hEntete + #lignes * (L.Texte + S(3)) + S(18)
    for i, b in ipairs(boutons) do
        local btn = vgui.Create("DButton", p)
        btn:SetText("")
        btn:SetPos(S(20), y)
        btn:SetSize(w - S(40), bh)
        btn.survol, btn.delai = 0, 0.04 * i
        function btn:Paint(bw, bhh)
            local k = sortie((RealTime() - p.t0 - self.delai) / 0.2)
            local a = 255 * k
            self.survol = approche(self.survol, self:IsHovered() and 1 or 0, 14)
            local principal = b[3]
            local fond = principal and H.Melange(C.Or, C.Ivoire, self.survol * 0.35) or H.Melange(C.Carte, C.Bord, self.survol)
            local txt = principal and C.Marine or C.Ivoire
            H.Boite(0, 0, bw, bhh, S(10), fond, a)
            if not principal then H.BoiteBord(0, 0, bw, bhh, S(10), fond, C.Bord, a) end
            H.Icone(b[4], S(20), bhh / 2, S(14), principal and C.Marine or C.Or, a)
            H.Texte(b[1], P.Bouton, S(38), (bhh - L.Bouton) / 2, txt, a)
            return true
        end
        function btn:DoClick()
            surface.PlaySound("ui/buttonclick.wav")
            envoyerAction(p.cible, b[2])
            fermerMenu()
        end
        y = y + bh + bg
    end

    local fermer = vgui.Create("DButton", p)
    fermer:SetText("")
    fermer:SetSize(w - S(40), S(22))
    fermer:SetPos(S(20), h - S(30))
    function fermer:Paint(bw, bhh)
        H.Texte("Fermer", P.Petit, bw / 2, (bhh - L.Petit) / 2, self:IsHovered() and C.Ivoire or C.Doux, 255, 1)
        return true
    end
    fermer.DoClick = fermerMenu
end

---------------------------------------------------------------- touches
hook.Add("PlayerBindPress", "LPReddition", function(ply, bind, presse)
    if not presse then return end
    if bind == "impulse 100" then
        -- lampe : mettre en joue si on vise quelqu'un avec une arme en main, sinon la lampe marche
        if not R.ArmeEnMain(ply) then return end
        local cible = joueurVise(cfg.Distance)
        if not IsValid(cible) then return end
        local etat = R.Etat(cible)
        if etat == R.LIBRE then
            local ok, raison = R.PeutSommer(ply, cible)
            if not ok then
                if raison and H.Notifier then H.Notifier(raison, 1, 3) end
                return
            end
        elseif etat ~= R.GENOUX then
            return
        end
        net.Start("LPReddition.Sommer")
        net.WriteEntity(cible)
        net.SendToServer()
        return true
    end
    if bind == "+use" or string.find(bind, "+use", 1, true) then
        -- Ctrl + Maj + E : se rendre
        if cfg.SeRendre and R.Etat(ply) == R.LIBRE and (input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL))
            and (input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)) then
            net.Start("LPReddition.SeRendre")
            net.SendToServer()
            return true
        end
        if IsValid(menu) then fermerMenu() return true end
        if R.Entrave(ply) then return end
        local cible = joueurVise(cfg.DistanceInteraction)
        local ec = IsValid(cible) and R.Etat(cible)
        if ec == R.GENOUX or ec == R.ATTACHE then
            ouvrirMenu(cible)
            return true
        end
    end
end)

concommand.Add("lp_reddition_serendre", function()
    net.Start("LPReddition.SeRendre")
    net.SendToServer()
end)

---------------------------------------------------------------- écran
local function touche(bind, defaut)
    local t = input.LookupBinding(bind)
    return string.upper(t or defaut)
end

-- bandeau en bas de l'écran (même place que celui des serflex)
local function bandeau(titre, sous, couleur, y, a, jauge)
    local w = math.max(H.Largeur(titre, P.Gras), sous and H.Largeur(sous, P.Petit) or 0, jauge and S(260) or 0) + S(58)
    local h = (sous and S(54) or S(40)) + (jauge and S(14) or 0)
    local x = (ScrW() - w) / 2
    H.BoiteBord(x, y, w, h, S(20), C.Marine, C.Bord, 240 * a / 255)
    H.Rond(x + S(22), y + S(26), S(5), couleur, a)
    H.Texte(titre, P.Gras, x + S(38), y + S(9), C.Ivoire, a)
    if sous then H.Texte(sous, P.Petit, x + S(38), y + S(9) + L.Gras + S(2), C.Gris, a) end
    if jauge then
        local jx, jy, jw = x + S(38), y + h - S(18), w - S(58)
        H.Boite(jx, jy, jw, S(6), S(3), C.Carte, a)
        if jauge > 0 then H.Boite(jx, jy, math.max(S(6), jw * math.Clamp(jauge, 0, 1)), S(6), S(3), C.Or, a) end
    end
end

-- pastille « [F] texte » sous le viseur
local function indication(t, texte, a)
    local tw = math.max(S(20), H.Largeur(t, P.Touche) + S(12))
    local w = tw + S(10) + H.Largeur(texte, P.Petit) + S(18)
    local h = S(28)
    local x, y = (ScrW() - w) / 2, ScrH() / 2 + S(46)
    H.Boite(x, y, w, h, h / 2, C.Marine, 215 * a / 255)
    H.Boite(x + S(5), y + S(5), tw, h - S(10), S(6), C.Or, a)
    H.Texte(t, P.Touche, x + S(5) + tw / 2, y + (h - L.Touche) / 2, C.Marine, a, 1)
    H.Texte(texte, P.Petit, x + S(5) + tw + S(10), y + (h - L.Petit) / 2, C.Ivoire, a)
end

local fondu, menaceT, menace, indicA, indicTexte, indicTouche = 0, 0, false, 0, nil, nil
hook.Add("HUDPaint", "LPReddition", function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local t = CurTime()
    local etat = moi:Alive() and R.Etat(moi) or 0
    if etat ~= R.GENOUX then relever = 0 end

    -- moi : à genoux ou attaché
    fondu = approche(fondu, etat > 0 and 1 or 0, 8)
    if fondu > 0.01 then
        local a = 255 * fondu
        local y = ScrH() - S(186) + (1 - fondu) * S(20)
        if etat == R.TASE then
            local fin, debut = moi:GetNW2Float("LP_RedditionFin", t), moi:GetNW2Float("LP_RedditionDebut", t)
            local reste = math.max(0, fin - t)
            bandeau("Tu es neutralisé", "Tu reprends tes esprits dans " .. math.ceil(reste) .. " s", C.Rouge, y, a,
                1 - reste / math.max(0.1, fin - debut))
        elseif etat == R.ATTACHE then
            local reste = math.max(0, moi:GetNW2Float("LP_RedditionFin", t) - t)
            bandeau("Tu es attaché au sol", string.format("Tu défais tes liens dans %d:%02d · quelqu'un peut te détacher", math.floor(reste / 60), math.floor(reste % 60)), C.Rouge, y, a)
        elseif etat == R.GENOUX then
            if RealTime() > menaceT then menaceT = RealTime() + 0.25 menace = not R.PeutRelever(moi) end
            local sp = touche("+jump", "ESPACE")
            if menace then
                local reste = cfg.DureeGenouxMax - (t - moi:GetNW2Float("LP_RedditionDebut", t))
                bandeau("Tu as les mains en l'air", "Une arme est pointée sur toi · tu pourras te relever dans " .. math.max(0, math.ceil(reste)) .. " s", C.Or, y, a)
            else
                local j = relever > 0 and (t - relever) / cfg.TempsRelever or 0
                bandeau("Tu as les mains en l'air", "Maintiens " .. sp .. " pour te relever", C.Or, y, a, j)
            end
        end
    end

    -- indications pour celui qui vise
    local cibleTexte, cibleTouche
    if etat == 0 and moi:Alive() and not IsValid(menu) then
        local proche = joueurVise(cfg.DistanceInteraction)
        local ep = IsValid(proche) and R.Etat(proche)
        if ep == R.GENOUX or ep == R.ATTACHE then
            cibleTouche, cibleTexte = touche("+use", "E"), "Interagir"
        elseif R.ArmeEnMain(moi) then
            local c = joueurVise(cfg.Distance)
            if IsValid(c) and R.PeutSommer(moi, c) then cibleTouche, cibleTexte = touche("impulse 100", "F"), "Ordonner de lever les mains" end
        end
    end
    if cibleTexte then indicTexte, indicTouche = cibleTexte, cibleTouche end
    indicA = approche(indicA, cibleTexte and 1 or 0, 14)
    if indicA > 0.02 and indicTexte then indication(indicTouche, indicTexte, 255 * indicA) end
end)

---------------------------------------------------------------- aide au réglage de l'animation
-- liste les séquences du modèle porté contenant un des mots (ou toutes) : lp_reddition_sequences [mot]
concommand.Add("lp_reddition_sequences", function(_, _, args)
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local filtre = args[1] and string.lower(args[1])
    local mots = filtre and { filtre } or { "pose", "sit", "kneel", "cower", "duck", "crouch", "surrender", "idle" }
    print("[lp_reddition] séquences de " .. moi:GetModel() .. " :")
    for id, nom in pairs(moi:GetSequenceList() or {}) do
        local n = string.lower(nom)
        for _, m in ipairs(mots) do
            if string.find(n, m, 1, true) then print(string.format("  %4d  %s", id, nom)) break end
        end
    end
end)

