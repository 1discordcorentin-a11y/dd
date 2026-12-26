-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/cl_hud.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · affichages en jeu : annonces, sous-titres, indices de visée
    ---------------------------------------------------------------------------
    Refait le 10/11 avec les primitives de LimuleLib v3 seulement : cadres en
    UI.RoundRect, textes en UI.Text / UI.TextMid avec UI.Font aux tailles sûres
    (13, 14, 20, 24), icône Phosphor, couleurs lues dans UI.Colors au dessin,
    tailles en UI.S. Plus de capitales : les titres arrivent du serveur en casse
    normale (« Messe », « Bénédiction »).
    Avant : polices Segoe / Bahnschrift / Georgia, palette de l'ancienne lib
    (v2), filets dorés, titres en capitales.

    Même disposition : la bannière en haut au centre, les sous-titres en bas
    (en-tête et orateur, le latin puis le français), l'indice sous le réticule.
    Tout est dessiné dans HUDPaint : rien avec cl_drawhud 0.
    Sans la lib v3 : les mêmes textes, en police du jeu, sans cadre.
-----------------------------------------------------------------------------]]

local L = LBDH_Clerge
local K = L.UI

-- Couleurs des lignes de chat (le chat n'est pas une surface de la lib : valeurs fixes).
local CHAT_OR, CHAT_TEXTE = Color(210, 160, 50), Color(230, 230, 230)
local CHAT_DIM, CHAT_LATIN = Color(150, 150, 150), Color(235, 208, 150)

--[[---------------------------------------------------------------------------
    BANNIÈRE (messe annoncée…)
-----------------------------------------------------------------------------]]

local banniere

net.Receive("lbdh_clerge_annonce", function()
    local titre = net.ReadString()
    local texte = net.ReadString()
    local duree = net.ReadUInt(6)
    local son = net.ReadString()

    banniere = { titre = titre, texte = texte, debut = RealTime(), fin = RealTime() + duree }

    if son == "cloche" and L.Sons then
        -- Une cloche lointaine, non spatialisée : l'annonce s'entend partout.
        L.Sons.Jouer("cloche", nil, 0.35, 1)
    end
    -- Trace dans le chat : l'annonce reste lisible après la bannière.
    chat.AddText(CHAT_OR, "✝ " .. titre .. " — ", CHAT_TEXTE, texte)
end)

local function dessinerBanniere(UI)
    if not banniere then return end
    local now = RealTime()
    if now > banniere.fin then banniere = nil return end

    local a = math.min(1, (now - banniere.debut) * 3, (banniere.fin - now) * 1.5)

    if not UI then
        local blanc, noir = Color(255, 255, 255, 255 * a), Color(0, 0, 0, 255 * a)
        draw.SimpleTextOutlined(banniere.titre, "Trebuchet24", ScrW() / 2, 96, blanc,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, noir)
        draw.SimpleTextOutlined(banniere.texte, "Trebuchet18", ScrW() / 2, 124, blanc,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, noir)
        return
    end

    local S, Co = UI.S, UI.Colors
    local policeTitre, policeTexte = UI.Font(20, 700), UI.Font(14, 500)

    -- Le cadre suit la longueur du texte (une annonce cite la paroisse entière).
    local w = math.Clamp(UI.TextW(banniere.texte, policeTexte) + S(80), S(520), ScrW() * 0.9)
    local h = S(84)
    local x, y = math.floor(ScrW() / 2 - w / 2), S(90)
    local cx = ScrW() / 2

    UI.RoundRect(x, y, w, h, S(12), UI.Alpha(Co.Line, 235 * a))
    UI.RoundRect(x + 1, y + 1, w - 2, h - 2, S(12) - 1, UI.Alpha(Co.Surface1, 235 * a))

    -- icône et titre centrés ensemble
    local tw = UI.TextW(banniere.titre, policeTitre)
    local gx = math.floor(cx - (S(26) + tw) / 2)
    UI.DrawIcon("church", gx + S(9), y + S(27), 18, UI.Alpha(Co.Accent, 255 * a))
    UI.TextMid(banniere.titre, policeTitre, gx + S(26), y + S(27), UI.Alpha(Co.Accent, 255 * a))
    UI.TextMidFit(nil, banniere.texte, policeTexte, cx, y + S(58), w - S(40), UI.Alpha(Co.Text, 255 * a), TEXT_ALIGN_CENTER)
end

--[[---------------------------------------------------------------------------
    SOUS-TITRES (lecture, prière, messe, onction)
    ---------------------------------------------------------------------------
    Une file de lignes affichées l'une après l'autre ; chaque ligne reste le
    temps de la lire (3 s + 1 s par 16 caractères, bornée). Un nouveau bloc
    remplace le précédent : c'est ce qu'on entend à cet instant.
-----------------------------------------------------------------------------]]

local st -- { entete, orateur, reference, lignes = {}, index, debutLigne, finLigne }

-- Une ligne dite par la voix enregistrée dure le temps de la voix ; sinon le
-- temps de la lire.
local function dureeLigne(l)
    local voix = l.voix and L.VoixDuree(l.voix)
    if voix and st.source and L.Sons.Reels() then return math.max(voix + 0.45, 2.5) end
    local n = #(l.la or "") + #(l.fr or "")
    return math.Clamp(3 + n / 16, 4, 14)
end

-- `debut` : la fin exacte de la ligne précédente (pas l'image où on s'en aperçoit),
-- pour garder le rythme même si des images manquent.
local function lancerLigne(i, debut)
    local l = st.lignes[i]
    st.index = i
    st.debutLigne = debut or RealTime()
    st.finLigne = st.debutLigne + dureeLigne(l)
    st.cache = nil
    if st.source and l.voix then
        L.Sons.Voix(st.source, l.voix, st.lieu)
    end
end

net.Receive("lbdh_clerge_soustitres", function()
    local entete    = net.ReadString()
    local orateur   = net.ReadString()
    local reference = net.ReadString()
    local journal   = net.ReadBool()
    local n         = net.ReadUInt(6)
    local avecVoix  = net.ReadBool()
    local source, lieu
    if avecVoix then
        source = net.ReadEntity()
        lieu = net.ReadBool() and "eglise" or "sec"
    end

    local lignes = {}
    for i = 1, n do
        local la, fr = net.ReadString(), net.ReadString()
        local voix = avecVoix and net.ReadString() or ""
        if la ~= "" or fr ~= "" then
            lignes[#lignes + 1] = { la = la, fr = fr, voix = voix ~= "" and voix or nil }
        end
    end
    if #lignes == 0 then return end

    -- Un nouveau bloc coupe la voix encore en cours du même orateur.
    if st and IsValid(st.source) then L.Sons.TaireVoix(st.source) end

    st = { entete = entete, orateur = orateur, reference = reference, lignes = lignes,
        source = IsValid(source) and source or nil, lieu = lieu }
    lancerLigne(1)

    -- Trace dans le chat : ce qui a été lu reste lisible après les sous-titres.
    if journal then
        local morceaux = {}
        for _, l in ipairs(lignes) do morceaux[#morceaux + 1] = (l.fr ~= "" and l.fr) or l.la end
        local texte = L.Couper(table.concat(morceaux, " "), 420)
        chat.AddText(CHAT_OR, "✝ ", CHAT_TEXTE, orateur, CHAT_DIM, " lit ",
            CHAT_OR, reference ~= "" and reference or entete, CHAT_DIM, " : ", CHAT_LATIN, "« " .. texte .. " »")
    end
end)

-- En-tête d'un bloc : « Messe · Kyrie  (3/16) », « Évangile  ·  Jean 15, 12-14  (1/3) ».
-- Ses deux parties sont traduites avant d'être assemblées : la version anglaise ne reconnaîtrait pas l'ensemble.
local function enteteDe()
    local entete = K.Tr(st.entete)
    if st.reference ~= "" then entete = entete .. "  ·  " .. K.Tr(st.reference) end
    if #st.lignes > 1 then entete = entete .. "  (" .. st.index .. "/" .. #st.lignes .. ")" end
    return entete
end

local function dessinerSousTitres(UI)
    if not st then return end
    local now = RealTime()

    while now > st.finLigne do
        if st.index < #st.lignes then
            lancerLigne(st.index + 1, st.finLigne)
        else
            st = nil
            return
        end
    end

    local l = st.lignes[st.index]
    local a = math.min(1, (now - st.debutLigne) * 4, (st.finLigne - now) * 2)

    if not UI then
        local blanc, noir = Color(255, 255, 255, 255 * a), Color(0, 0, 0, 255 * a)
        local y = ScrH() - 300
        draw.SimpleTextOutlined(enteteDe(), "Trebuchet18", ScrW() / 2, y, blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, noir)
        if l.la ~= "" then
            draw.SimpleTextOutlined(l.la, "Trebuchet24", ScrW() / 2, y + 24, blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, noir)
        end
        if l.fr ~= "" then
            draw.SimpleTextOutlined(l.fr, "Trebuchet18", ScrW() / 2, y + 52, blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, noir)
        end
        return
    end

    local S, Co = UI.S, UI.Colors
    local policeLa, policeFr, policeEntete = UI.Font(24, 600), UI.Font(20, 500), UI.Font(13, 700)
    local largeur = math.min(S(900), ScrW() * 0.8)

    -- Mise en page calculée une fois par ligne (le français est traduit avant d'être coupé).
    if not st.cache or st.cache.echelle ~= UI.Scale then
        st.cache = {
            echelle = UI.Scale,
            la = l.la ~= "" and UI.Wrap(l.la, policeLa, largeur - S(48)) or {},
            fr = l.fr ~= "" and UI.Wrap(K.Tr(l.fr), policeFr, largeur - S(48)) or {},
        }
    end

    local hLa, hFr, hEntete = UI.LineH(policeLa), UI.LineH(policeFr), S(34)
    local h = hEntete + #st.cache.la * hLa + #st.cache.fr * hFr + S(16)
    local x = math.floor(ScrW() / 2 - largeur / 2)
    local cx = ScrW() / 2
    -- Au-dessus du HUD du bas : marge en fraction d'écran (elle ne grandit pas avec l'échelle de la lib). Un bloc
    -- haut (texte long, grande échelle) descend plutôt que de monter sur l'indice de visée, sous le réticule.
    local y = ScrH() - math.Round(ScrH() * 230 / 1080) - h
    local sousIndice = math.floor(ScrH() / 2) + S(64) + S(36) + S(10)
    if y < sousIndice then y = math.max(y, math.min(sousIndice, ScrH() - S(24) - h)) end

    UI.RoundRect(x, y, largeur, h, S(12), UI.Alpha(Co.Surface1, 215 * a))

    -- en-tête à gauche, orateur à droite (l'en-tête s'arrête avant lui)
    local fin = x + largeur - S(20)
    if st.orateur ~= "" then
        local ow = UI.TextMid(st.orateur, UI.Font(13, 500), fin, y + S(18), UI.Alpha(Co.Text3, 255 * a), TEXT_ALIGN_RIGHT)
        fin = fin - ow - S(16)
    end
    UI.TextMidFit(nil, enteteDe(), policeEntete, x + S(20), y + S(18), fin - x - S(20), UI.Alpha(Co.Accent, 255 * a))

    -- le latin (teinté par l'accent), puis le français
    local cy = y + hEntete
    local latin = UI.Alpha(UI.Mix(Co.Text, Co.Accent, 0.4), 255 * a)
    for _, t in ipairs(st.cache.la) do
        UI.Text(t, policeLa, cx, cy, latin, TEXT_ALIGN_CENTER)
        cy = cy + hLa
    end
    local texte = UI.Alpha(Co.Text, 255 * a)
    for _, t in ipairs(st.cache.fr) do
        UI.Text(t, policeFr, cx, cy, texte, TEXT_ALIGN_CENTER)
        cy = cy + hFr
    end
end

--[[---------------------------------------------------------------------------
    INDICES DE VISÉE : chaque entité du clergé dit ce que fait la touche E
    (ENT:LBDH_Indice), à sa portée (ENT.LBDH_PorteeIndice).
-----------------------------------------------------------------------------]]

local function dessinerIndice()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or vgui.CursorVisible() then return end

    local tr = ply:GetEyeTrace()
    local ent = tr.Entity
    if not IsValid(ent) or not ent.LBDH_Indice then return end

    local portee = ent.LBDH_PorteeIndice or 110
    if tr.StartPos:DistToSqr(tr.HitPos) > portee * portee then return end

    local texte = ent:LBDH_Indice(ply)
    if texte then K.Indice(texte, "E") end
end

local cvHUD = GetConVar("cl_drawhud")

hook.Add("HUDPaint", "LBDH_Clerge_HUD", function()
    if cvHUD and not cvHUD:GetBool() then return end
    local UI = K.v3()
    dessinerBanniere(UI)
    dessinerSousTitres(UI)
    dessinerIndice()
end)

