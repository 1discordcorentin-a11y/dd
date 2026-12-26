-- oink.industries
-- lua source: addons/lbdh_accueil/lua/lbdh_accueil/cl_f4.lua
--[[ LBDH Accueil — le F4 montre où cliquer. CLIENT.

     Tant qu'un nouveau n'a pas de camp, le menu F4 le mène en trois écrans : une consigne dans un encart
     (« 1 / 3 · Choisis ton camp »…) et un liseré de la couleur d'accent autour de ce qu'il faut cliquer.

     Refait le 10/11 avec les primitives de LimuleLib v3 seulement : encart et étiquette en UI.RoundRect, liseré
     en UI.Rect, textes en UI.TextMid avec UI.Font aux tailles sûres (13, 14, 20), phrases coupées par UI.Wrap,
     couleurs lues dans UI.Colors au dessin, tailles en UI.S, sans capitales.
     Avant : polices Windows en double, capitales espacées, lueur du liseré et ombres en maillage (matériau
     maison), couleurs et échelle lues dans l'ancienne lib (v2). Plus aucun appel à l'ancienne lib ici : les
     deux mesures recopiées du F4 (hauteur de son titre, marges de ses lignes) sont refaites avec les mêmes
     fractions d'écran que lui (repère 2560x1440), voir F4H et F4W.
     La disposition validée ne change pas : mêmes trois écrans, mêmes cibles, mêmes phrases.

     mojito_f4 ne connaît pas ce fichier, il lance seulement deux hooks :
       LBDH.F4.Ecran (fenêtre, écran, classe, options)   à chaque changement d'écran
       LBDH.F4.Liste (écran des postes)                  liste d'un régiment reconstruite
     Le dessin passe par le PaintOver de la fenêtre : il vient après les enfants et ne prend pas la souris. Les
     cibles sont relues à chaque image, car les écrans glissent 0,22 s et les listes se reconstruisent.

     Règle : ne jamais gêner le F4. Un champ lu ici peut disparaître à la prochaine version du menu : tout est
     vérifié, tout appel est protégé (hook.Run et les Paint du F4 ne protègent rien), et aucun abonné ne renvoie
     de valeur. Sans la lib v3 : le F4 n'est pas guidé, rien n'est dessiné. ]]

local A = LBDH_Accueil

-- État gardé d'un rechargement à chaud à l'autre (mesure déjà envoyée…).
local F = A.F4Guide or {}
A.F4Guide = F

local CAMPS = { "US", "ALL" }
local LES = { US = "les Alliés", ALL = "l'Axe" }

-- Espace insécable : « », « : » et « ‹ Retour » ne restent pas seuls en bout de ligne quand une consigne se
-- coupe en deux.
local INS = "\194\160"

-- Posé sur le décor du F4, pas sur une surface du thème : blanc cassé fixe.
local TEXTE_CAMP = Color(235, 230, 216)

-- Mêmes fractions d'écran que la mise en page du F4 (mojito_f4, repère 2560x1440).
local function F4H(v) return v * ScrH() / 1440 end
local function F4W(v) return v * ScrW() / 2560 end

-- Menu F4 v4 (addon lbdh_f4, sur LimuleLib v3) : ses écrans sont mis en page en px 1080p de la lib (UI.S), plus en
-- fractions d'écran. Les cibles gardent leurs noms (buttons, cards, lines, actionMain, backButton) ; seules trois
-- mesures changent, signalées « menu v4 » plus bas. F4.AnimTime n'existe que dans ce menu-là.
local function MenuV4()
    local F4 = LBDH and LBDH.F4
    return F4 ~= nil and isfunction(F4.AnimTime)
end

--[[---------------------------------------------------------------------------
    Garde-fous
-----------------------------------------------------------------------------]]

local derniereErreur = -100

-- Une erreur du guide ne doit jamais remonter dans le F4 : elle couperait SetScreen ou un Paint du menu.
-- Signalée au plus une fois toutes les 10 s.
local function Proteger(quoi, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok and RealTime() - derniereErreur > 10 then
        derniereErreur = RealTime()
        MsgC(Color(235, 120, 90), "[LBDH Accueil] F4 guidé (" .. quoi .. ") : " .. tostring(err) .. "\n")
    end
end

-- Le F4 guide-t-il ? Nouveau qui suit le guide, réglage « F4 guidé », lib prête, et pas encore de camp :
-- étape « camp » pas faite ET métier sans camp (Spawn).
local function Actif()
    if not A.Guide() or A.Cfg().GuideF4 == false then return false end
    if A.EtapeFaite("camp") or not A.UIv3() then return false end
    local ply = LocalPlayer()
    return IsValid(ply) and A.Camp(ply) == nil
end

--[[---------------------------------------------------------------------------
    Postes, régiments, effectifs
-----------------------------------------------------------------------------]]

-- Poste de recrue d'un camp, relu toutes les 2 s : A.JobRecrueDuCamp parcourt tous les métiers, pas à chaque image.
local recrues, recruesAt = {}, -100

local function Recrue(side)
    if side ~= "US" and side ~= "ALL" then return nil end
    if RealTime() - recruesAt > 2 then recrues, recruesAt = {}, RealTime() end
    local job = recrues[side]
    if job == nil then
        job = A.JobRecrueDuCamp(side) or false
        recrues[side] = job
    end
    return job or nil
end

-- Le grade qui suit la recrue : même régiment, homme du rang, pas recrue, le premier dans l'ordre du F4
-- (sortOrder). Enlisted Man / Mannschaft aujourd'hui.
local function GradeSuivant(recrue)
    if not istable(RPExtraTeams) then return nil end
    local meilleur, rang = nil, math.huge
    for _, job in pairs(RPExtraTeams) do
        if istable(job) and job.regiment == recrue.regiment and job.side == recrue.side
            and isstring(job.rankTier) and string.lower(job.rankTier) == "enlisted"
            and not A.EstJobRecrue(job) then
            local o = tonumber(job.sortOrder) or math.huge
            if meilleur == nil or o < rang or (o == rang and tostring(job.name) < tostring(meilleur.name)) then
                meilleur, rang = job, o
            end
        end
    end
    return meilleur
end

-- Nom du poste tel que le F4 l'affiche (« Recruit », « Anwärter (Recrue) ») et sa forme courte pour une
-- phrase (« Anwärter »).
local function NomPoste(job)
    local F4 = LBDH and LBDH.F4
    local complet = (F4 and isfunction(F4.ShortJobName)) and F4.ShortJobName(job.name) or tostring(job.name or "")
    local court = string.Trim((string.gsub(complet, "%s*%b()", "")))
    if court == "" then court = complet end
    return court, complet
end

local function NomRegiment(nom)
    local F4 = LBDH and LBDH.F4
    if F4 and isfunction(F4.RegimentDisplayName) then return F4.RegimentDisplayName(nom) end
    return tostring(nom or "")
end

-- Joueurs dont le métier a ce camp : le compte du F4 lui-même (rafraîchi une fois par seconde), celui de ses
-- cartes « N en ligne ».
local function Effectif(side)
    local F4 = LBDH and LBDH.F4
    local data = F4 and isfunction(F4.GetSideData) and F4.GetSideData(side)
    return istable(data) and tonumber(data.playerCount) or 0
end

-- Le réglage « Compteurs de joueurs » du F4 vaut aussi pour le guide.
local function CompteursVisibles()
    local F4 = LBDH and LBDH.F4
    return not (F4 and F4.Config and F4.Config.ShowPlayerCounts == false)
end

-- Camp fermé par le verrou d'équilibre de lbdh_activite, même règle que A.RefusEquilibre côté serveur.
-- Renvoie le camp complet et l'écart, ou nil.
local function Verrou()
    local AC = LBDH_Activite
    if not (AC and isfunction(AC.Cfg)) then return nil end
    local c = AC.Cfg() or {}
    if not c.VerrouEquilibre then return nil end
    local phase = istable(AC.Client) and AC.Client.phase
    if not (c.VerrouToujours or phase == "prepa" or phase == "hostilite") then return nil end
    local ecart = tonumber(c.EcartMax) or 3
    local nUS, nALL = Effectif("US"), Effectif("ALL")
    if nUS - nALL >= ecart then return "US", nUS - nALL end
    if nALL - nUS >= ecart then return "ALL", nALL - nUS end
    return nil
end

local function AutreCamp(side)
    return side == "US" and "ALL" or "US"
end

-- Consigne des écrans qui suivent quand le camp choisi est complet : le serveur refuserait la recrue au
-- dernier clic.
local function PhraseComplet(side)
    return "Camp complet pour l'instant" .. INS .. ": reviens en arrière et rejoins " .. LES[AutreCamp(side)] .. "."
end

--[[---------------------------------------------------------------------------
    Position des cibles
-----------------------------------------------------------------------------]]

-- Rectangle d'un panneau dans le repère de la fenêtre F4 (nil s'il manque ou s'il est caché).
local function Rect(frame, pnl)
    if not IsValid(pnl) or not pnl:IsVisible() then return nil end
    local x, y = frame:ScreenToLocal(pnl:LocalToScreen(0, 0))
    local w, h = pnl:GetSize()
    return x, y, w, h
end

-- La ligne est-elle entière dans la partie visible de la liste qui défile ?
local function DansLaListe(frame, y, h, liste)
    local _, ly, _, lh = Rect(frame, liste)
    if not ly then return true end
    return y >= ly - 1 and y + h <= ly + lh + 1
end

-- Centre vertical du titre « Sélection … » (cl_regiments.lua du F4 : 64 px du repère 1440p).
local function TitreRegiments()
    -- menu v4 : nom du camp en haut au milieu, haut à 56 px, corps 40 (65_regiments.lua)
    local UI = MenuV4() and A.UIv3()
    if UI then return UI.S(82) end
    return F4H(64)
end

local function LargeurEncart(UI, largeurEcran)
    return math.min(UI.S(1100), largeurEcran - UI.S(120))
end

--[[---------------------------------------------------------------------------
    Dessin
-----------------------------------------------------------------------------]]

local function Cadre(UI, x, y, w, h, e, col)
    UI.Rect(x, y, w, e, col)
    UI.Rect(x, y + h - e, w, e, col)
    UI.Rect(x, y + e, e, h - 2 * e, col)
    UI.Rect(x + w - e, y + e, e, h - 2 * e, col)
end

-- Liseré de la couleur d'accent : trait net de 2 px et deux filets plus pâles autour, qui respirent à peine,
-- pour que l'œil le trouve sans qu'il clignote.
local function Lisere(UI, x, y, w, h)
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    local e = math.max(2, UI.S(2))
    if w <= 2 * e or h <= 2 * e then return end
    local C = UI.Colors
    local souffle = 0.75 + 0.25 * math.sin(RealTime() * 2.4)
    Cadre(UI, x - 2 * e, y - 2 * e, w + 4 * e, h + 4 * e, e, UI.Alpha(C.Accent, 36 * souffle))
    Cadre(UI, x - e, y - e, w + 2 * e, h + 2 * e, e, UI.Alpha(C.Accent, 96 * souffle))
    Cadre(UI, x, y, w, h, e, C.Accent)
end

-- Mesures d'une consigne, gardées tant que le texte, l'écran, l'échelle et la langue ne changent pas.
local mesures, nbMesures = {}, 0

local function Mesure(UI, num, titre, paragraphes, largeurMax)
    local S = UI.S
    largeurMax = math.max(largeurMax, S(240))
    local anglais = LBDH_Langue and LBDH_Langue.Anglais and LBDH_Langue.Anglais()
    local cle = table.concat({ num, titre, table.concat(paragraphes, "|"), math.floor(largeurMax), ScrH(), S(1000),
        tostring(anglais) }, "|")
    local m = mesures[cle]
    if m then return m end
    if nbMesures >= 64 then mesures, nbMesures = {}, 0 end

    local pSur, pTxt = UI.Font(13, 700), UI.Font(20, 600)
    -- chaque phrase est traduite en entier, puis coupée à la largeur
    local lignes, wTxt = {}, 0
    for _, p in ipairs(paragraphes) do
        for _, l in ipairs(UI.Wrap(A.T(p), pTxt, largeurMax)) do
            lignes[#lignes + 1] = l
            wTxt = math.max(wTxt, UI.TextW(l, pTxt))
        end
    end

    local ecart = S(8)
    local wNum, wPoint = UI.TextW(num, pSur), UI.TextW("·", pSur)
    local wSur = wNum + ecart + wPoint + ecart + UI.TextW(titre, pSur)
    local lh = S(28)
    m = {
        num = num, titre = titre, lignes = lignes, pSur = pSur, pTxt = pTxt, lh = lh,
        wNum = wNum, wPoint = wPoint, ecart = ecart, wSur = wSur,
        w = math.ceil(math.max(wSur, wTxt) + 2 * S(28)),
        h = S(12) + S(20) + S(4) + #lignes * lh + S(12),
    }
    mesures[cle] = m
    nbMesures = nbMesures + 1
    return m
end

-- Consigne : surtitre d'accent « 1 / 3 · Choisis ton camp », phrase dessous, dans un encart du thème.
local function DessinerEncart(UI, m, cx, haut)
    local S, C = UI.S, UI.Colors
    local x, y = math.Round(cx - m.w / 2), math.Round(haut)
    UI.RoundRect(x, y, m.w, m.h, S(10), C.Line)
    UI.RoundRect(x + 1, y + 1, m.w - 2, m.h - 2, S(10) - 1, C.Surface1)

    local sx, cy = math.Round(cx - m.wSur / 2), y + S(12) + S(10)
    UI.TextMid(m.num, m.pSur, sx, cy, C.Accent)
    sx = sx + m.wNum + m.ecart
    UI.TextMid("·", m.pSur, sx, cy, UI.Alpha(C.Accent, 140))
    UI.TextMid(m.titre, m.pSur, sx + m.wPoint + m.ecart, cy, C.Accent)

    local ly = y + S(12) + S(20) + S(4)
    for _, l in ipairs(m.lignes) do
        UI.TextMid(l, m.pTxt, cx, ly + m.lh / 2, C.Text, TEXT_ALIGN_CENTER)
        ly = ly + m.lh
    end
end

-- Étiquette d'accent « Conseillé pour débuter » posée à cheval sur le haut de la carte.
local function Etiquette(UI, texte, x, y)
    local S, C = UI.S, UI.Colors
    local police = UI.Font(13, 700)
    local w, h = math.ceil(UI.TextW(texte, police) + 2 * S(12)), S(24)
    x, y = math.Round(x), math.Round(y)
    UI.RoundRect(x, y, w, h, S(6), C.Accent)
    UI.TextMid(texte, police, x + S(12), y + h / 2, C.OnAccent)
end

-- « Américains · 12 en ligne », centrée sous le filet doré du camp ; sans compteur (n = nil), le peuple seul.
-- Trois morceaux : la version anglaise connaît le peuple et « %d en ligne » séparément.
local function LigneEffectif(UI, cx, cy, peuple, n)
    local police = UI.Font(14, 600)
    if not n then
        A.TexteOmbre(UI, peuple, police, cx, cy, TEXTE_CAMP, TEXT_ALIGN_CENTER)
        return
    end
    local suite = n .. " en ligne"
    local w1, wp, w2 = UI.TextW(peuple, police), UI.TextW("·", police), UI.TextW(suite, police)
    local marge = UI.S(6)
    local x = math.Round(cx - (w1 + marge + wp + marge + w2) / 2)
    A.TexteOmbre(UI, peuple, police, x, cy, TEXTE_CAMP)
    A.TexteOmbre(UI, "·", police, x + w1 + marge, cy, UI.Alpha(TEXTE_CAMP, 140))
    A.TexteOmbre(UI, suite, police, x + w1 + marge + wp + marge, cy, TEXTE_CAMP)
end

-- Liseré autour de « ‹ Retour » (bandeau du haut), quand il faut revenir.
local function LisereRetour(UI, frame)
    local x, y, w, h = Rect(frame, frame.backButton)
    if x then
        local e = UI.S(4)
        Lisere(UI, x - e, y - e, w + 2 * e, h + 2 * e)
    end
end

--[[---------------------------------------------------------------------------
    Préparation des écrans (mise en page, lignes)
-----------------------------------------------------------------------------]]

-- Consigne de l'écran des régiments ; sert aussi à placer les cartes.
-- Renvoie num, titre, paragraphes, poste de recrue, camp complet.
local function ConsigneRegiments(ecran)
    local side = ecran.sideID
    local recrue = Recrue(side)
    if not recrue then return nil end
    if Verrou() == side then
        return "1 / 3", "Choisis ton camp", { PhraseComplet(side) }, recrue, true
    end
    return "2 / 3", "Choisis ton régiment",
        { "Pour débuter" .. INS .. ": le " .. NomRegiment(recrue.regiment) .. ", l'infanterie." }, recrue, false
end

-- Écran des régiments : la consigne se glisse entre le titre et les cartes ; sinon elle couvrirait le haut des
-- deux premières. La grille garde sa largeur et descend en se tassant d'autant. Rien ne bouge pour un joueur
-- que le guide ne suit pas.
function F.DecalerCartes(ecran, w)
    ecran.LBDH_Accueil_H = nil
    if not Actif() then return end
    local UI = A.UIv3()
    local num, titre, para = ConsigneRegiments(ecran)
    if not (UI and num) then return end
    local S = UI.S
    local m = Mesure(UI, num, titre, para, LargeurEncart(UI, w))
    ecran.LBDH_Accueil_H = m.h

    local cartes = istable(ecran.cards) and ecran.cards or {}
    local haut, bas = math.huge, -math.huge
    for _, c in ipairs(cartes) do
        if IsValid(c) then
            local _, cy = c:GetPos()
            haut, bas = math.min(haut, cy), math.max(bas, cy + c:GetTall())
        end
    end

    -- S(26) sous l'encart : la place de l'étiquette qui dépasse de la carte
    local cible = TitreRegiments() + S(30) + m.h + S(26)
    if haut >= cible or bas <= cible then return end
    local k = (bas - cible) / (bas - haut)
    if k < 0.6 then return end -- trop tassé : mieux vaut la grille d'origine

    for _, c in ipairs(cartes) do
        if IsValid(c) then
            local cx, cy = c:GetPos()
            c:SetPos(cx, math.Round(cible + (cy - haut) * k))
            c:SetTall(math.floor(c:GetTall() * k))
        end
    end
end

-- La mise en page d'origine passe d'abord, le décalage ensuite.
local function PreparerRegiments(ecran, toutDeSuite)
    if ecran.LBDH_Accueil_Decale then return end
    local base = ecran.PerformLayout
    if not isfunction(base) then return end
    ecran.LBDH_Accueil_Decale = true
    ecran.PerformLayout = function(pnl, w, h)
        base(pnl, w, h)
        if F.DecalerCartes then Proteger("cartes", F.DecalerCartes, pnl, w, h) end
    end
    ecran:InvalidateLayout(toutDeSuite == true)
end

-- « après ta formation » à droite du nom du grade suivant, dans le PaintOver de sa ligne : la mention défile et
-- se coupe avec la liste. Même géométrie que LINE:Paint (cl_jobline.lua du F4) ; si la place manque, rien.
function F.Mention(ligne, w, h)
    if not Actif() then return end
    local UI = A.UIv3()
    local F4 = LBDH and LBDH.F4
    local Theme = F4 and F4.Theme
    local entry = ligne.entry
    if not (UI and Theme and isfunction(Theme.Font) and isfunction(F4.FitOrTruncate) and istable(entry)) then return end

    local pad = F4W(14)
    local textX = pad + F4W(4) + h * 0.52 + F4W(14)
    local dispo = not isfunction(F4.GetJobAvailability) or F4.GetJobAvailability(entry.job)
    local maxTextW = w - textX - (dispo and F4W(56) or F4W(96))
    local polices = ligne.compact
        and { Theme.Font("Small"), Theme.Font("Tiny"), Theme.Font("Micro") }
        or { Theme.Font("Label"), Theme.Font("Small"), Theme.Font("Tiny"), Theme.Font("Micro") }
    local police, titre = F4.FitOrTruncate(ligne.title or "", polices, maxTextW)
    local x = textX + UI.TextW(titre, police) + UI.S(12)

    -- ne pas toucher l'effectif « 3/∞ » aligné à droite
    local droite = w - pad
    if F4.Config and F4.Config.ShowPlayerCounts then
        droite = droite - UI.TextW((entry.playerCount or 0) .. "/" .. tostring(ligne.maxLabel or ""), Theme.Font("Small")) - UI.S(10)
    end

    local texte, pMention = "après ta formation", UI.Font(13, 500)
    if x + UI.TextW(texte, pMention) > droite then return end
    local cy = (isstring(ligne.subtitle) and ligne.subtitle ~= "") and h * 0.37 or h * 0.5
    UI.TextMid(texte, pMention, x, cy, UI.Colors.Text3)
end

local function AccrocherMention(ligne)
    if ligne.LBDH_Accueil_Mention then return end
    ligne.LBDH_Accueil_Mention = true
    local avant = ligne.PaintOver
    ligne.PaintOver = function(pnl, w, h)
        if isfunction(avant) then avant(pnl, w, h) end
        if F.Mention then Proteger("mention", F.Mention, pnl, w, h) end
    end
end

-- Repère la ligne de la recrue (liseré quand elle n'est pas choisie) et pose la mention sur le grade suivant.
-- Relancé à chaque reconstruction de la liste.
local function PreparerListe(ecran)
    if not IsValid(ecran) or ecran.mode ~= "regiment" or not Actif() then return end
    ecran.LBDH_Accueil_Lignes = ecran.lines
    ecran.LBDH_Accueil_LigneRecrue = nil
    local recrue = Recrue(ecran.sideID)
    if not recrue or ecran.regimentName ~= recrue.regiment or not istable(ecran.lines) then return end

    local suivant = GradeSuivant(recrue)
    for _, ligne in ipairs(ecran.lines) do
        local entry = IsValid(ligne) and ligne.entry
        local job = istable(entry) and entry.job
        if istable(job) then
            if job.command == recrue.command then
                ecran.LBDH_Accueil_LigneRecrue = ligne
            elseif suivant and job.command == suivant.command then
                AccrocherMention(ligne)
            end
        end
    end
end

--[[---------------------------------------------------------------------------
    Les trois écrans
-----------------------------------------------------------------------------]]

-- 1 / 3 — les camps.
local function Camps(UI, frame, ecran)
    local boutons = ecran.buttons
    if not istable(boutons) then return end
    local sx, sy, sw = Rect(frame, ecran)
    if not sx then return end
    local S, C = UI.S, UI.Colors

    local verrou, ecart = Verrou()
    local phrase = "Clique sur Alliés ou sur Axe. Tu pourras en changer plus tard."
    if verrou then
        phrase = "Clique sur " .. A.NOM_CAMP[AutreCamp(verrou)] .. ". Tu pourras en changer plus tard."
    end
    local m = Mesure(UI, "1 / 3", "Choisis ton camp", { phrase }, LargeurEncart(UI, sw))
    local haut = sy + S(14)
    -- le liseré commence juste sous la consigne (le grand titre « CHOISIS TON CAMP » du menu v4 n'existe plus depuis
    -- le 05/12 : plus de place à lui réserver)
    local hautLisere = haut + m.h + S(12)
    local v4 = MenuV4()
    -- Depuis le 07/11 l'écran des camps descend sous le dock du F4 : sa composition (insigne, nom, filet, devise)
    -- est calée sur la hauteur AU-DESSUS du dock (F4.DockReserve, cl_sides.lua). Même calage ici.
    local F4 = LBDH and LBDH.F4
    local dock = F4 and tonumber(F4.DockReserve) or 0

    for _, side in ipairs(CAMPS) do
        local x, y, w, h = Rect(frame, boutons[side])
        if x then
            local hh = h - dock
            -- liseré en retrait de S(18), sous la consigne, au-dessus de la devise ; éteint sur le camp que le
            -- verrou d'équilibre ferme
            if side ~= verrou then
                local marge = S(18)
                local haute = math.max(y + marge, hautLisere)
                local basse = y + hh - S(60)
                if basse - haute > S(80) then Lisere(UI, x + marge, haute, w - 2 * marge, basse - haute) end
            end

            -- sous le nom du camp : cl_sides pose son filet doré à 58,5 % de la hauteur
            local cx = x + w / 2
            local ey = math.Round(y + hh * 0.585 + S(32))
            -- menu v4 : le camp écrit déjà « n joueurs en ligne » sous son nom, le peuple seul suffit
            LigneEffectif(UI, cx, ey, A.PEUPLE_CAMP[side] or side, (not v4 and CompteursVisibles()) and Effectif(side) or nil)

            if verrou then
                local texte, col
                if side == verrou then
                    texte = string.format("Complet pour l'instant" .. INS .. ": %s %d joueur%s de plus",
                        side == "US" and "les Alliés ont" or "l'Axe a", ecart, ecart > 1 and "s" or "")
                    col = C.Warn
                else
                    texte = "Rejoins plutôt " .. LES[side]
                    col = C.Accent
                end
                A.TexteOmbre(UI, texte, UI.Font(14, 700), cx, ey + S(26), col, TEXT_ALIGN_CENTER)
            end
        end
    end

    DessinerEncart(UI, m, sx + sw / 2, haut)
end

-- 2 / 3 — les régiments.
local function Regiments(UI, frame, ecran)
    local num, titre, para, recrue, complet = ConsigneRegiments(ecran)
    if not num then return end
    local sx, sy, sw = Rect(frame, ecran)
    if not sx then return end
    local S = UI.S

    local m = Mesure(UI, num, titre, para, LargeurEncart(UI, sw))
    -- cartes décalées sous la consigne, à refaire si sa hauteur a changé
    PreparerRegiments(ecran, false)
    if ecran.LBDH_Accueil_H ~= m.h then ecran:InvalidateLayout() end

    if complet then
        LisereRetour(UI, frame)
    else
        for _, carte in ipairs(istable(ecran.cards) and ecran.cards or {}) do
            local reg = IsValid(carte) and carte.regiment
            if istable(reg) and reg.name == recrue.regiment then
                local x, y, w, h = Rect(frame, carte)
                if x then
                    local e = S(6)
                    Lisere(UI, x - e, y - e, w + 2 * e, h + 2 * e)
                    Etiquette(UI, "Conseillé pour débuter", x + S(20), y - S(18))
                end
                break
            end
        end
    end

    DessinerEncart(UI, m, sx + sw / 2, sy + TitreRegiments() + S(30))
end

-- 3 / 3 — les postes du régiment.
local function Postes(UI, frame, ecran)
    if ecran.mode ~= "regiment" then return end
    local side = ecran.sideID
    local recrue = Recrue(side)
    if not recrue then return end
    if ecran.LBDH_Accueil_Lignes ~= ecran.lines then PreparerListe(ecran) end

    local sx, sy, sw = Rect(frame, ecran)
    if not sx then return end
    local S = UI.S
    -- consigne en haut de la scène du personnage, dans sa largeur
    local cx, haut, largeur = sx + sw * 0.48, sy + S(24), sw * 0.40
    -- 10/11 : plus de mesure sur ecran.model (panneau plein écran depuis le décor 3D : la consigne s'étalait
    -- sur tout l'écran)
    largeur = largeur - 2 * S(28) - S(16)

    local num, titre, para
    if Verrou() == side then
        LisereRetour(UI, frame)
        num, titre, para = "1 / 3", "Choisis ton camp", { PhraseComplet(side) }
    elseif ecran.regimentName ~= recrue.regiment then
        LisereRetour(UI, frame)
        num, titre = "2 / 3", "Choisis ton régiment"
        para = { "Pour débuter, reviens en arrière (‹" .. INS .. "Retour) et prends le " .. NomRegiment(recrue.regiment) .. "." }
    else
        local court, complet = NomPoste(recrue)
        local nom = (string.gsub(complet, " ", INS))
        local choix = ecran.selected
        num, titre = "3 / 3", "Prends le poste de recrue"
        if istable(choix) and istable(choix.job) and choix.job.command == recrue.command then
            local x, y, w, h = Rect(frame, ecran.actionMain)
            if x then
                local e = S(6)
                Lisere(UI, x - e, y - e, w + 2 * e, h + 2 * e)
            end
            if MenuV4() then
                -- menu v4 : le bouton s'appelle « Prendre ce poste » et demande un appui long
                para = {
                    court .. " est déjà choisi" .. INS .. ": garde le clic sur «" .. INS .. "Prendre ce poste" .. INS .. "».",
                    "Les autres postes s'obtiennent en jeu.",
                }
            else
                para = {
                    court .. " est déjà choisi" .. INS .. ": clique sur «" .. INS .. "Devenir" .. INS .. nom .. INS .. "».",
                    "Les autres postes s'obtiennent en jeu.",
                }
            end
        else
            local x, y, w, h = Rect(frame, ecran.LBDH_Accueil_LigneRecrue)
            if x and DansLaListe(frame, y, h, ecran.list) then
                local e = S(3)
                Lisere(UI, x - e, y - e, w + 2 * e, h + 2 * e)
            end
            para = {
                "Clique sur «" .. INS .. nom .. INS .. "» dans la liste.",
                "Les autres postes s'obtiennent en jeu.",
            }
        end
    end

    DessinerEncart(UI, Mesure(UI, num, titre, para, largeur), cx, haut)
end

-- am = opacité de la fenêtre (posée par le moteur) ; l'écran dessiné y ajoute son propre fondu.
local function DessinerEcran(UI, frame, ecran, am)
    local k = ecran:GetAlpha() / 255
    if k <= 0.02 then return end
    surface.SetAlphaMultiplier(am * k)
    local classe = ecran.LBDH_Accueil_Classe
    if classe == "LBDH_F4Sides" then
        Camps(UI, frame, ecran)
    elseif classe == "LBDH_F4Regiments" then
        Regiments(UI, frame, ecran)
    elseif classe == "LBDH_F4Jobs" then
        Postes(UI, frame, ecran)
    end
end

-- PaintOver de la fenêtre. L'écran qu'on quitte garde son guide le temps de son fondu, le nouveau apparaît
-- avec le sien.
function F.Dessiner(frame)
    if not Actif() then return end
    local UI = A.UIv3()
    if not UI then return end
    local am = surface.GetAlphaMultiplier()
    local ancien = frame.LBDH_Accueil_Ancien
    if IsValid(ancien) and ancien ~= frame.screen then DessinerEcran(UI, frame, ancien, am) end
    if IsValid(frame.screen) then DessinerEcran(UI, frame, frame.screen, am) end
end

-- Chaîne le PaintOver de la fenêtre (une seule fois par fenêtre). F.Dessiner est relu à chaque image : un
-- rechargement à chaud prend effet tout de suite. L'opacité de la fenêtre est rendue telle quelle après le
-- dessin, même s'il a planté.
local function Installer(frame)
    if frame.LBDH_Accueil_PaintOver then return end
    frame.LBDH_Accueil_PaintOver = true
    local avant = frame.PaintOver
    frame.PaintOver = function(pnl, w, h)
        if isfunction(avant) then avant(pnl, w, h) end
        if F.Dessiner then
            local am = surface.GetAlphaMultiplier()
            Proteger("dessin", F.Dessiner, pnl, w, h)
            surface.SetAlphaMultiplier(am)
        end
    end
end

--[[---------------------------------------------------------------------------
    Mesure : 1re ouverture du F4 de la session (journal « f4 +12s »)
-----------------------------------------------------------------------------]]

-- Seulement pour un joueur que le serveur suit (nouveau). L'état peut arriver après l'ouverture (2 s après
-- InitPostEntity) : on l'attend.
local function Mesurer()
    if F.f4Fait then return end
    if not A.Etat.recu then
        F.f4Attente = true
        return
    end
    F.f4Fait, F.f4Attente = true, nil
    if A.Etat.nouveau then A.Action(A.ACTION.F4_OUVERT, 0) end
end

hook.Add("LBDH_Accueil_Etat", "LBDH_Accueil_F4_Mesure", function()
    if F.f4Attente then Proteger("mesure", Mesurer) end
end)

--[[---------------------------------------------------------------------------
    Hooks du F4 (mojito_f4 : cl_frame.lua SetScreen, cl_jobs.lua RebuildList)
-----------------------------------------------------------------------------]]

function F.Ecran(frame, ecran, classe)
    Mesurer()
    if not (IsValid(frame) and IsValid(ecran)) then return end
    ecran.LBDH_Accueil_Classe = classe
    local courant = frame.LBDH_Accueil_Courant
    frame.LBDH_Accueil_Ancien = (IsValid(courant) and courant ~= ecran) and courant or nil
    frame.LBDH_Accueil_Courant = ecran
    Installer(frame)
    -- avant la 1re image de l'écran, pour que les cartes n'aient pas à sauter
    if classe == "LBDH_F4Regiments" and Actif() then PreparerRegiments(ecran, true) end
end

hook.Add("LBDH.F4.Ecran", "LBDH_Accueil_F4", function(frame, ecran, classe)
    if F.Ecran then Proteger("écran", F.Ecran, frame, ecran, classe) end
end)

hook.Add("LBDH.F4.Liste", "LBDH_Accueil_F4", function(ecran)
    Proteger("liste", PreparerListe, ecran)
end)

