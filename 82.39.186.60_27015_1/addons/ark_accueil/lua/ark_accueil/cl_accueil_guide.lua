-- oink.industries
-- lua source: addons/ark_accueil/lua/ark_accueil/cl_accueil_guide.lua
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

-- ============================================================================
--  L'ACCUEIL, COTE ANCIEN ET COTE MERCI.
--
--  1. L'INVITATION. Un ancien qui regarde de pres un nouveau de son village
--     (le cercle jaune) voit « [E] L'accueillir » : E le lance (serveur). Le regard
--     est lu 4 fois par seconde (une trace deja faite par le moteur) ; le
--     HUDPaint n'existe que pendant qu'on regarde un nouveau, ou qu'un appel
--     est a portee.
--     L'APPEL : au-dessus d'un TOUT NOUVEAU sans guide (liste du serveur),
--     un E or qui clignote, vu de loin (PorteeAppel) par les anciens de son
--     village qui ont encore de la place pour un eleve. La liste est triee
--     4 fois par seconde avec le regard ; l'image ne fait que projeter.
--  2. LE SUIVI DU FORMATEUR, en bas a droite, au meme endroit et dans le meme
--     style que la liste du nouveau (Slayn, 26/12 : « le formateur sait où il
--     doit aller avec chacun […] C'est noté en bas à droite de l'écran »), puis
--     18:27 : « il y a trop d'infos à l'écran […] beaucoup plus simple ».
--     Une ligne par eleve, sans fond ni titre : son nom cale a droite, puis son
--     prochain lieu 22 px plus loin, ou « E pour terminer » quand il n'en reste
--     plus ; Poppins Medium a ombre douce (A.TexteDoux). Loin de lui, la ligne
--     passe en demi-teinte (le serveur donne la distance : un joueur hors de vue du moteur
--     n'a pas de position fraiche ici). Au-dela de quatre, les plus proches
--     puis « +N ». Le temps ensemble et les lieux vus restent au choix E
--     (cl_accueil_formateur.lua). Le nom du nouveau seulement s'il s'est
--     presente (le serveur ne l'envoie que si sa plaque le montre), sinon
--     « Nouveau 1 », « Nouveau 2 »… Les textes sont faits a chaque nouvelle du
--     serveur : rien n'est construit a l'image.
--  3. LE MERCI, a la fin du parcours : « Qui t'a aide ? », les guides avec
--     leur avatar Steam, le temps passe ensemble, et la recompense.
-- ============================================================================

if not CLIENT then return end

local A = ARK_ACCUEIL
local R = A.Reglages
local S = A.S
local COL = A.COL
local ETAPES = A.ETAPES
local PHASE = A.PHASE

local NOM_INVITE, NOM_GUIDE = "ARK_Accueil_Invite", "ARK_Accueil_Guide"

-- ── 1. L'invitation et l'appel ──────────────────────────────────────────────

local GL = {}                         -- mes eleves (etat du serveur), premier accueilli d'abord
local regarde = nil                   -- le nouveau regarde, ou nil
local toucheE = "E"
local invitePosee = false
local INVITE = "L'accueillir"
local PORTEE_E = 250                  -- u : comme le serveur

local appelIdx = {}                   -- les tout nouveaux sans guide (numeros d'entite)
local appelVus = {}                   -- ceux a portee
local nAppel = 0
local _a = Vector()
local encre = Color(26, 18, 6)

--- Au-dessus du crane, a l'echelle du personnage (regle commune : ARK_HautDeTete,
--- ark_core, charge apres cet addon : lu a l'image). `out` est un Vector a nous.
local function DessusTete(p, out, marge)
    local s = p:GetModelScale() or 1
    if ARK_HautDeTete then
        ARK_HautDeTete(p, out)
    else
        local pos = p:GetPos()
        out.x, out.y, out.z = pos.x, pos.y, pos.z + 72 * s
    end
    out.z = out.z + marge * s
    return out
end

local function EstNouveau(p)
    return IsValid(p) and p:IsPlayer() and p:GetNWFloat("Ark_NewbieUntil", 0) > CurTime()
end

local function MonEleve(p)
    for i = 1, #GL do if GL[i].nouveau == p then return true end end
    return false
end

--- Mes eleves encore en route (celui qui attend son merci ne compte plus).
local function NbEnRoute()
    local n = 0
    for i = 1, #GL do if GL[i].phase < PHASE.FIN then n = n + 1 end end
    return n
end

--- Le E or au-dessus de chaque tout nouveau a portee. Il clignote sans
--- jamais s'eteindre tout a fait ; un liseré sombre le detache du ciel.
local function PeindreAppels()
    local UI = ARK_UI
    local h = S(24)
    local w = A.LargeurTouche(toucheE, h, "ARK_Accueil_Touche")
    local k = 0.3 + 0.7 * (0.5 + 0.5 * math.sin(RealTime() * 7))
    for i = 1, nAppel do
        local p = appelVus[i]
        if IsValid(p) then
            local s = DessusTete(p, _a, 8):ToScreen()
            if s.visible then
                local x, y = math.floor(s.x - w / 2), math.floor(s.y - h)
                if UI then
                    UI.Draw(S(6), x, y, w, h, UI.C(COL.OR, 240 * k))
                    UI.Out(S(6), x, y, w, h, UI.C(COL.NOIR, 110 * k), 1)
                    UI.Draw(0, x + S(4), y + h - S(2), w - S(8), S(2), UI.C(COL.ENCRE, 110 * k))
                end
                encre.a = 255 * k
                draw.SimpleText(toucheE, "ARK_Accueil_Touche", x + w / 2, y + h / 2 - 1, encre,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end
end

local function PeindreInvite()
    local sw, sh = ScrW(), ScrH()
    local x, y = sw * 0.5, sh * 0.5 + S(64)
    surface.SetFont("ARK_Accueil_Corps")
    local tw = surface.GetTextSize(INVITE)
    local kw = A.LargeurTouche(toucheE, S(30), "ARK_Accueil_Touche")
    local x0 = x - (kw + S(10) + tw) / 2
    A.Touche(toucheE, x0, y, S(30), "ARK_Accueil_Touche")
    A.Texte(INVITE, "ARK_Accueil_Corps", x0 + kw + S(10), y + S(15), COL.TEXTE,
        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

-- un seul ecouteur (son nom est deja dans les listes de l'ecran vide et de la luge)
local function Peindre()
    if vgui.CursorVisible() or not IsValid(LocalPlayer()) then return end
    if nAppel > 0 then PeindreAppels() end
    if IsValid(regarde) then PeindreInvite() end
end

local function Regarder()
    local lp = LocalPlayer()
    local vu = nil
    nAppel = 0
    if IsValid(lp) and lp:Alive() and not EstNouveau(lp) then
        local fac = lp:GetNWString("CharacterFaction", "")
        local ici = lp:GetPos()
        local tr = lp:GetEyeTrace()
        local e = tr and tr.Entity
        if EstNouveau(e) and e:Alive()
            and e:GetNWString("CharacterFaction", "") == fac
            and ici:DistToSqr(e:GetPos()) <= PORTEE_E * PORTEE_E
            and not MonEleve(e) then
            vu = e
        end
        -- l'appel, seulement s'il me reste de la place pour un eleve ; un joueur
        -- hors de vue du moteur (dormant) n'a pas de position fraiche : rien
        if #appelIdx > 0 and NbEnRoute() < R.ElevesMax then
            local portee = R.PorteeAppel * R.PorteeAppel
            for i = 1, #appelIdx do
                local p = Entity(appelIdx[i])
                if IsValid(p) and p:IsPlayer() and p ~= lp and p:Alive() and not p:IsDormant()
                    and p:GetNWString("CharacterFaction", "") == fac
                    and ici:DistToSqr(p:GetPos()) <= portee and not MonEleve(p) then
                    nAppel = nAppel + 1
                    appelVus[nAppel] = p
                end
            end
        end
    end
    for i = nAppel + 1, #appelVus do appelVus[i] = nil end
    regarde = vu
    local besoin = vu ~= nil or nAppel > 0
    if besoin and not invitePosee then
        invitePosee = true
        toucheE = string.upper(input.LookupBinding("+use") or "E")
        hook.Add("HUDPaint", NOM_INVITE, Peindre)
    elseif not besoin and invitePosee then
        invitePosee = false
        hook.Remove("HUDPaint", NOM_INVITE)
    end
end

timer.Create("ARK_Accueil_Regard", 0.25, 0, Regarder)

net.Receive(A.NET.APPEL, function()
    local n = net.ReadUInt(5)
    for i = #appelIdx, 1, -1 do appelIdx[i] = nil end
    for i = 1, n do appelIdx[i] = net.ReadUInt(8) end
    Regarder()
end)

-- ── 2. Le suivi du formateur, en bas a droite ───────────────────────────────

local guidePose = false
local _p = Vector()
local losange = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local MAX_LIGNES = 4                  -- eleves montres, les plus proches ; au-dela « +N »
local COL_NOM = 120                   -- px a 1080p : le nom le plus large avant d'etre coupe
local COL_LIEU = 220                  -- px a 1080p : le lieu le plus large avant d'etre coupe
local PAS_ELEVE = 26                  -- px a 1080p : la ligne d'un eleve
local ECART = 22                      -- px a 1080p : entre le nom (cale a droite) et le lieu (a gauche)
local ALPHA_LOIN = 128                -- loin ou en pause : la ligne en blanc a moitie transparent
local COL_LIEU_T = Color(218, 224, 232)   -- le lieu, gris tres clair a cote du nom blanc
local POUCE_EN_M = 0.0254
local vis, plus = {}, ""              -- les lignes montrees (les plus proches), « +N »
local largeLieu = 0                   -- le lieu le plus large des lignes montrees : sa colonne

--- Les textes d'un eleve, refaits a chaque nouvelle du serveur (jamais par image).
--- `i` : sa place dans la liste (le premier accueilli en haut, ordre du serveur).
local function MajTextes(g, i)
    -- vide = le formateur ne le connait pas encore : un numero, le meme partout
    g.nomVu = g.nom ~= "" and g.nom or ("Nouveau " .. i)
    -- le prochain lieu : le premier qui reste, rangé comme sa liste (son
    -- village d'abord, puis le facultatif) ; plus de lieu : le formateur termine
    local prochain = nil
    for passe = 1, 2 do
        for _, et in ipairs(ETAPES) do
            local b = A.Bit(et)
            if not prochain and A.EstLieu(et) and (bit.band(g.requis, b) == 0) == (passe == 2)
                and bit.band(g.faites, b) == 0 then
                prochain = A.NomEtape(et)
            end
        end
    end
    g.agir = false
    if g.phase >= PHASE.FIN then
        g.ligne = "a fini"
    elseif prochain then
        g.ligne = prochain
    else
        g.ligne, g.agir = "E pour terminer", true
    end
    -- loin (au tic de presence du serveur), mort ou AFK : la ligne palit ; le
    -- detail (pause, distance) reste au choix E
    local m = g.dist or 0
    g.pause = not g.ensemble and g.phase < PHASE.FIN
    g.pauseTxt = g.pause and (m * (1 / POUCE_EN_M) > R.Proche and ("en pause · " .. m .. " m") or "en pause") or nil
    -- son nom et son lieu tiennent chacun dans leur colonne, sinon coupes ; la
    -- largeur du lieu cale la colonne des lieux (Ranger)
    g.nomAff = A.Clip(g.nomVu, "ARK_Accueil_Ligne", S(COL_NOM))
    g.ligne = A.Clip(g.ligne, "ARK_Accueil_Ligne", S(COL_LIEU))
    surface.SetFont("ARK_Accueil_Ligne")
    g.wLigne = surface.GetTextSize(g.ligne)
    g.secAff = nil
end

--- Les lignes montrees : les eleves les plus proches de lui (distance du
--- serveur, a egalite l'ordre d'arrivee), au plus MAX_LIGNES, puis « +N ».
local function Ranger()
    for i = #vis, 1, -1 do vis[i] = nil end
    for i = 1, #GL do vis[i] = GL[i] end
    table.sort(vis, function(a, b)
        if a.dist ~= b.dist then return a.dist < b.dist end
        return a.rang < b.rang
    end)
    local n = #vis
    for i = n, MAX_LIGNES + 1, -1 do vis[i] = nil end
    plus = n > MAX_LIGNES and ("+" .. (n - MAX_LIGNES)) or ""
    largeLieu = 0
    for i = 1, #vis do largeLieu = math.max(largeLieu, vis[i].wLigne) end
end

--- Le temps ensemble, compte ici entre deux nouvelles du serveur ; les textes
--- ne changent qu'a la seconde.
local function Temps(g)
    local sec = g.secondes + (g.ensemble and (CurTime() - g.recu) or 0)
    local s = math.floor(sec)
    if s ~= g.secAff then
        g.secAff = s
        g.temps = A.TempsSur(s, R.PresenceMin)
    end
    return sec
end

--- Loin de lui : un petit losange jaune au-dessus du nouveau.
local function Losange(lp, n)
    if not (IsValid(n) and n:Alive()) or n:IsDormant()
        or lp:GetPos():DistToSqr(n:GetPos()) <= R.Proche * R.Proche then return end
    local e = DessusTete(n, _p, 14):ToScreen()
    if not e.visible then return end
    local r = S(6)
    draw.NoTexture()
    surface.SetDrawColor(COL.JAUNE.r, COL.JAUNE.g, COL.JAUNE.b, 230)
    losange[1].x, losange[1].y = e.x, e.y - r
    losange[2].x, losange[2].y = e.x + r, e.y
    losange[3].x, losange[3].y = e.x, e.y + r
    surface.DrawPoly(losange)
    losange[1].x, losange[1].y = e.x, e.y + r
    losange[2].x, losange[2].y = e.x - r, e.y
    losange[3].x, losange[3].y = e.x, e.y - r
    surface.DrawPoly(losange)
end

--- Une ligne par eleve, sans fond ni titre : son nom cale a droite, puis son
--- prochain lieu cale a gauche, 22 px plus loin (« E pour terminer » en or quand
--- il n'en reste plus). Loin de lui, la ligne passe en demi-teinte, sans texte
--- en plus. Meme forme pour un ou huit.
local function PeindreGuide()
    local n = #vis
    if n == 0 then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local x1, yb = A.Coin()
    local xl = x1 - largeLieu             -- la colonne des lieux finit au bord du coin
    local xn = xl - S(ECART)              -- les noms finissent 22 px avant
    local pas = S(PAS_ELEVE)
    local y = yb - (n + (plus ~= "" and 1 or 0)) * pas
    A.PoserPile(y)
    for i = 1, n do
        local g = vis[i]
        local yc = y + (i - 1) * pas + pas / 2
        local a = g.pause and ALPHA_LOIN or 255
        A.TexteDoux(g.nomAff, xn, yc, COL.TEXTE, TEXT_ALIGN_RIGHT, a)
        A.TexteDoux(g.ligne, xl, yc, (g.agir and not g.pause) and COL.OR or COL_LIEU_T, TEXT_ALIGN_LEFT, a)
    end
    if plus ~= "" then
        A.TexteDoux(plus, xn, y + n * pas + pas / 2, COL.TEXTE, TEXT_ALIGN_RIGHT, ALPHA_LOIN)
    end
    for i = 1, #GL do Losange(lp, GL[i].nouveau) end
end

net.Receive(A.NET.GUIDE, function()
    local n = net.ReadUInt(A.BITS_ELEVES)
    for i = #GL, 1, -1 do GL[i] = nil end
    for i = 1, n do
        local g = {
            nouveau = net.ReadEntity(), nom = net.ReadString(), phase = net.ReadUInt(A.BITS_PHASE),
            faites = net.ReadUInt(16), requis = net.ReadUInt(16), vus = net.ReadUInt(16),
            secondes = net.ReadUInt(16), etapes = net.ReadUInt(4), ensemble = net.ReadBool(),
            dist = net.ReadUInt(A.BITS_DIST), recu = CurTime(), rang = i,
        }
        MajTextes(g, i)
        GL[i] = g
    end
    Ranger()
    if n > 0 and not guidePose then
        guidePose = true
        hook.Add("HUDPaint", NOM_GUIDE, PeindreGuide)
    elseif n == 0 and guidePose then
        guidePose = false
        hook.Remove("HUDPaint", NOM_GUIDE)
    end
    -- un nouvel eleve n'a plus d'invitation ; plein, les appels s'effacent
    Regarder()
    -- le choix du formateur, s'il est ouvert
    if A.MajChoix then A.MajChoix() end
end)

--- Mes eleves (le choix du formateur les lit) ; le temps ensemble a jour.
A.MesEleves = function() return GL end
A.TempsEleve = function(g) return Temps(g) end

-- ── 3. Le merci ─────────────────────────────────────────────────────────────

local merci = nil                     -- le panneau
local NUIT = Color(10, 20, 36)        -- le verre bleu nuit

function A.FermerMerci()
    if IsValid(merci) then merci:Remove() end
    merci = nil
end

local function Duree(s) return A.Duree(s) end

--- Le bouton : « MERCI, PRENOM », ou « MERCI » si le nom n'est pas connu.
local function Remercier(g)
    if g.nom == "" then return "MERCI" end
    return "MERCI, " .. string.upper((A.Couper(g.nom)))
end

local function OuvrirMerci(d)
    local UI = ARK_UI
    if not UI then
        A.Action(A.ACT.MERCI, 0, 3)
        return
    end
    A.FermerMerci()
    local choix = #d.guides > 0 and 1 or 0

    local W = S(520)
    local carteH, gap = S(92), S(10)
    local n = #d.guides
    local corps = n > 0 and (S(102) + n * carteH + (n - 1) * gap) or S(122)
    local H = corps + S(20) + S(38) + S(24)

    merci = vgui.Create("DPanel")
    merci.Accent = UI.GOLD
    merci:SetSize(ScrW(), ScrH())
    merci:SetPos(0, 0)
    merci:MakePopup()
    merci:SetKeyboardInputEnabled(false)
    merci.Born = SysTime()
    local px, py = (ScrW() - W) / 2, (ScrH() - H) / 2 - S(40)

    merci.Paint = function(self, w, h)
        local k = UI.EaseOut(math.Clamp((SysTime() - self.Born) / 0.3, 0, 1))
        -- un ecran qui s'affiche seul : le jeu reste visible, un panneau de verre
        -- bleu nuit teinte de glace (charte, exception du 12/12)
        surface.SetDrawColor(5, 7, 11, 61 * k)
        surface.DrawRect(0, 0, w, h)
        local r = S(14)
        UI.Shadow(r, px, py, W, H, UI.C(COL.NOIR, 110 * k), S(24), S(34))
        UI.Blur(px, py, W, H, nil, r, r, r, r)
        UI.Draw(r, px, py, W, H, UI.C(NUIT, 150 * k))
        UI.Draw(r, px, py, W, H, UI.C(COL.GLACE, 8 * k))
        UI.Out(r, px, py, W, H, UI.C(COL.GLACE, 52 * k), 1)
        local a = 255 * k
        A.Texte("ACCUEIL TERMINÉ", "ARK_Accueil_Sur", px + S(28), py + S(26), COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, a)
        A.Texte(#d.guides > 0 and "Qui t'a aidé ?" or "Bravo, tu connais ton village",
            "ARK_Accueil_Bulle", px + S(28), py + S(46), COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, a)
        if #d.guides == 0 then
            A.Texte("Personne ne t'a accompagné cette fois.", "ARK_Accueil_Corps", px + S(28), py + S(92),
                COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, a)
        end
        -- la recompense, sous le panneau
        if d.ryos > 0 then
            A.Texte("TA RÉCOMPENSE", "ARK_Accueil_Sur", w / 2, py + H + S(46), COL.GLACE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, a)
            A.Texte(d.ryosTxt, "ARK_Accueil_Gros", w / 2, py + H + S(66), COL.BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, a)
        end
    end

    -- les guides, une carte chacun (toute la carte se clique)
    for i, g in ipairs(d.guides) do
        local c = vgui.Create("DButton", merci)
        c:SetText("")
        c:SetPos(px + S(28), py + S(102) + (i - 1) * (carteH + gap))
        c:SetSize(W - S(56), carteH)
        c.Hover = 0
        local prenom, nom = A.Couper(g.nom)
        -- un formateur dont il ne connait pas le nom : ni nom, ni avatar
        if g.nom == "" then prenom = "Ton formateur" end
        local tx = g.sid ~= "" and S(96) or S(18)
        local detail = Duree(g.secondes) .. " ensemble · " .. g.etapes .. (g.etapes > 1 and " lieux" or " lieu")
        c.Paint = function(self, w, h)
            self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
            local on = choix == i
            UI.Draw(S(12), 0, 0, w, h, on and UI.C(COL.OR, 22) or UI.C(COL.GLACE, 12 + 10 * self.Hover))
            UI.Out(S(12), 0, 0, w, h, on and COL.OR or UI.C(COL.GLACE, 22 + 30 * self.Hover), 1)
            A.Nom(prenom, nom, "ARK_Accueil_Nom", "ARK_Accueil_NomB", tx, S(18), COL.TEXTE, TEXT_ALIGN_LEFT)
            A.Texte(detail, "ARK_Accueil_Petit", tx, S(52), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
        c.DoClick = function()
            choix = i
            surface.PlaySound("ui/buttonclickrelease.wav")
            if merci.Valider then merci.Valider.Label = Remercier(g) end
        end
        if g.sid ~= "" then
            local av = vgui.Create("AvatarImage", c)
            av:SetPos(S(14), (carteH - S(64)) / 2)
            av:SetSize(S(64), S(64))
            av:SetSteamID(g.sid, 64)
            av:SetMouseInputEnabled(false)
        end
    end

    local valider = UI.Button(merci, d.guides[1] and Remercier(d.guides[1]) or "TERMINER",
        { style = "primary", h = 38, w = 200, onClick = function()
            A.Action(A.ACT.MERCI, choix, 3)
            A.FermerMerci()
        end })
    merci.Valider = valider
    valider:SetPos(px + W - S(28) - valider:GetWide(), py + H - S(24) - valider:GetTall())
    if #d.guides > 0 then
        local personne = UI.Button(merci, "PERSONNE", { style = "ghost", h = 38, w = 130, onClick = function()
            A.Action(A.ACT.MERCI, 0, 3)
            A.FermerMerci()
        end })
        personne:SetPos(px + W - S(28) - valider:GetWide() - S(10) - personne:GetWide(), py + H - S(24) - personne:GetTall())
    end
end

net.Receive(A.NET.FIN, function()
    local d = { ryos = net.ReadUInt(20), guides = {} }
    local n = net.ReadUInt(3)
    for i = 1, n do
        d.guides[i] = { nom = net.ReadString(), sid = net.ReadString(),
                        secondes = net.ReadUInt(16), etapes = net.ReadUInt(4) }
    end
    d.ryosTxt = (string.Comma(d.ryos):gsub(",", " ")) .. " ryos"
    A.QuandLibre(function() OuvrirMerci(d) end)
end)

hook.Add("ShutDown", "ARK_Accueil_Guide_Arret", function()
    timer.Remove("ARK_Accueil_Regard")
    hook.Remove("HUDPaint", NOM_INVITE)
    hook.Remove("HUDPaint", NOM_GUIDE)
end)

