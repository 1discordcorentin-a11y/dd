-- oink.industries
-- lua source: addons/lbdh_echap/lua/lbdh_echap/cl_menu.lua
--[[ LBDH Échap — le menu. CLIENT.

     Disposition validée le 07/11 (ébauche B « L'affiche + fiche », MENU-ECHAP-V3-EBAUCHES.html), inchangée :
       - un plan cinématique plein écran, tiré au hasard dans ceux du camp du joueur
         (materials/lbdh_echap/fonds/us_N.jpg pour les Alliés, ax_N.jpg pour l'Axe,
         les deux pour les autres), avec un lent zoom ;
       - à gauche : logo, phrase de contexte, lignes icône + texte ;
       - en haut à droite : barre d'état (carte, joueurs par camp, ping, volume réglable, heure) ;
       - en bas à droite : fiche du joueur (nom RP, régiment, temps de jeu, points, gains).

     Refait le 10/11 avec les composants de LimuleLib v3 (sa demande : « il faut les refaire avec la lib v3,
     pas simplement les convertir ») :
       - les lignes sont de vrais boutons rangés dans un LimuleUIScroll (la liste défile si l'échelle de
         l'interface la fait dépasser de l'écran), survol par UI.Anim ;
       - le volume est un LimuleUISlider (piste, bouton rond, valeur en % et son par la lib) ;
       - la fiche du joueur est un LimuleUISurface, ses cases un LimuleUIGrid ;
       - la barre d'état, les fonds de ligne et les cases sont dessinés par UI.RoundRect, UI.Rect, UI.Dot,
         UI.DrawIcon, UI.TextMid et UI.TextMidFit ; couleurs lues dans UI.Colors au dessin, tailles en UI.S,
         polices en UI.Font aux tailles sûres (13, 14, 20, 24), icônes en 18 ;
       - sons de la lib : UI.Sound("open"), ("close"), ("click").
     Avant : polices créées ici (surface.CreateFont), boutons et curseur de volume gérés à la main (position
     de la souris), voile par un matériau et un maillage faits ici, couleurs de camp en dur, sons de lbdh_accueil.
     Le voile est maintenant une suite de bandes UI.Rect aux couleurs du thème ; les seules images sont celles
     de l'addon (plans du camp, logo).

     Les données et les actions viennent de lbdh_accueil. Sans lui ou sans LimuleLib v3, Échap garde le menu de
     Garry's Mod. Mesures en repère 1920×1080 (UI.S) : le menu suit l'échelle d'interface de la lib. ]]

local M = LBDH_Echap

local Round, Clamp, max, min, floor, ceil = math.Round, math.Clamp, math.max, math.min, math.floor, math.ceil

local FONDU = 0.22
local ZOOM, ZOOM_DUREE = 0.045, 14
local TAGLINE = "Été 1944 — bocage normand"
local NBSP = "\194\160"
local URL_BOUTIQUE = "https://la-bataille-des-haies.tebex.io"
local NB_FONDS = { US = 6, ALL = 6 }
local PREFIXE_FONDS = { US = "us", ALL = "ax" }

CreateClientConVar("lbdh_echap_menu", "1", true, false, "Menu Échap du serveur (0 = menu de Garry's Mod)")

--[[---------------------------------------------------------------------------
    Dépendances (lues au moment de s'en servir)
-----------------------------------------------------------------------------]]

-- Limule.UI complète, composants compris (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
local COMPOSANTS = { "LimuleUIScroll", "LimuleUISlider", "LimuleUISurface", "LimuleUIGrid" }
local function UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Bg and UI.S and UI.Font and UI.RoundRect and UI.Rect
        and UI.Dot and UI.DrawIcon and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Mix and UI.Alpha
        and UI.Anim and UI.LerpColor and UI.PC and UI.Sound) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    return UI
end

local function Outils()
    local A = LBDH_Accueil
    if not (A and A.Cfg and A.Camp) then return nil end
    local UI = UIv3()
    if not UI then return nil end
    return A, UI
end

function M.Pret()
    return Outils() ~= nil
end

--[[---------------------------------------------------------------------------
    Ce que le menu sait du joueur et du serveur
-----------------------------------------------------------------------------]]

local function TempsDeJeu(ply)
    if not ply.sam_get_play_time then return nil end
    local sec = tonumber(ply:sam_get_play_time())
    if not sec or sec < 0 then return nil end
    local h, m = floor(sec / 3600), floor((sec % 3600) / 60)
    if h > 0 then return h .. NBSP .. "h" .. NBSP .. string.format("%02d", m) end
    return m .. NBSP .. "min"
end

-- « Cavigny » depuis « rp_cavigny_v1_5 » (majuscule à l'initiale d'un nom propre) ; le nom brut si la forme est inconnue.
local function NomCarte()
    local nom = game.GetMap() or ""
    local coeur = string.match(nom, "^%a+_([^_]+)") or nom
    if coeur == "" then return nom end
    return string.upper(string.sub(coeur, 1, 1)) .. string.sub(coeur, 2)
end

local function Comptes(A)
    local total, us, all = 0, 0, 0
    for _, p in ipairs(player.GetAll()) do
        total = total + 1
        local camp = A.Camp(p)
        if camp == "US" then us = us + 1 elseif camp == "ALL" then all = all + 1 end
    end
    return { total = total, us = us, all = all }
end

local function Joueur(A)
    local ply = LocalPlayer()
    local job = A.Job and A.Job(ply) or nil
    local camp = A.CampDeJob and A.CampDeJob(job) or nil
    local F4 = LBDH and LBDH.F4
    local regiment = job and job.regiment
    if regiment and F4 and F4.RegimentDisplayName then regiment = F4.RegimentDisplayName(regiment) end
    if not isstring(regiment) or regiment == "" then regiment = job and job.name or team.GetName(ply:Team()) end
    local moi = LBDH_Caisses and LBDH_Caisses.Moi
    return {
        nom = ply:Nick(),
        regiment = tostring(regiment or ""),
        camp = camp,
        nomCamp = camp and A.NOM_CAMP and A.NOM_CAMP[camp] or nil,
        temps = TempsDeJeu(ply),
        points = (moi and moi.recu) and (moi.points or 0) or nil,
        gains = (LBDH_Caisses and LBDH_Caisses.NbGains) and LBDH_Caisses.NbGains() or 0,
    }
end

--[[---------------------------------------------------------------------------
    Fonds : un plan du camp, jamais deux fois de suite le même
-----------------------------------------------------------------------------]]

local materiaux = {}
local function Materiau(chemin)
    local m = materiaux[chemin]
    if m == nil then
        m = Material(chemin, "smooth")
        if not m or m:IsError() then m = false end
        materiaux[chemin] = m
    end
    return m or nil
end

local dernierFond
local function ChoisirFond(camp)
    local choix = {}
    for c, n in pairs(NB_FONDS) do
        if not camp or camp == c then
            for i = 1, n do choix[#choix + 1] = "lbdh_echap/fonds/" .. PREFIXE_FONDS[c] .. "_" .. i .. ".jpg" end
        end
    end
    if #choix > 1 then
        for i = #choix, 1, -1 do if choix[i] == dernierFond then table.remove(choix, i) end end
    end
    local chemin = choix[math.random(#choix)]
    dernierFond = chemin
    return Materiau(chemin)
end

--[[---------------------------------------------------------------------------
    Les actions
-----------------------------------------------------------------------------]]

local function Dire(cmd)
    RunConsoleCommand("say", cmd)
end

--[[ aide : le texte gris qui apparaît à droite au survol. Une fonction peut rendre deux valeurs, le mot et le
     nombre qui le précède : ils sont dessinés à part, la version anglaise retrouve ainsi le mot seul
     (« gains à réclamer », « points ») dans son dictionnaire. ]]
local ACTIONS = {
    { id = "reprendre", txt = "Reprendre", ico = "play", premiere = true },
    { id = "guide", txt = "Guide & règlement", ico = "book-open", aide = "premiers pas, le front, les touches",
      dispo = function(A) return A.OuvrirGuide ~= nil end,
      faire = function(A) A.OuvrirGuide() end },
    { id = "caisses", txt = "Caisses", ico = "package",
      aide = function(j)
          if j.gains > 0 then return j.gains > 1 and "gains à réclamer" or "gain à réclamer", j.gains end
          if j.points then return j.points > 1 and "points" or "point", j.points end
          return "skins d'armes et de chars"
      end,
      dispo = function() return LBDH_Caisses ~= nil end,
      faire = function()
          if LBDH_Caisses.OuvrirMenu then LBDH_Caisses.OuvrirMenu() else Dire("!caisses") end
      end },
    { id = "boutique", txt = "Boutique", ico = "storefront", aide = "grades Essential et Premium",
      faire = function()
          if LBDH_BOUTIQUE and LBDH_BOUTIQUE.OpenMenu then
              LBDH_BOUTIQUE.OpenMenu()
              return
          end
          local url = LBDH_Caisses and LBDH_Caisses.Config and LBDH_Caisses.Config.URLBoutique
          gui.OpenURL(isstring(url) and url ~= "" and url or URL_BOUTIQUE)
      end },
    { id = "discord", txt = "Discord", ico = "discord-logo", aide = "s'ouvre dans Steam",
      dispo = function(A) return isstring(A.Cfg().DiscordURL) end,
      faire = function(A) gui.OpenURL(A.Cfg().DiscordURL) end },
    { id = "collection", txt = "Collection Workshop", ico = "steam-logo", aide = "pour ne plus avoir d'ERROR",
      dispo = function(A) return isstring(A.Cfg().CollectionURL) end,
      faire = function(A) gui.OpenURL(A.Cfg().CollectionURL) end },
    { id = "ticket", txt = "Signaler au staff", ico = "flag", aide = "un joueur, un bug, un blocage",
      faire = function() Dire("!ticket") end },
    -- Langue : libellé dans la langue CIBLE (un anglophone doit pouvoir le lire
    -- depuis le menu français, et inversement) ; lbdh_langue garde le choix.
    { id = "langue", ico = "translate",
      txt = function() return (LBDH_Langue and LBDH_Langue.Anglais()) and "Version française" or "English version" end,
      aide = function() return (LBDH_Langue and LBDH_Langue.Anglais()) and "menus et textes du serveur en français" or "server menus and texts in English" end,
      dispo = function() return LBDH_Langue ~= nil end,
      faire = function() if LBDH_Langue and LBDH_Langue.Choisir then LBDH_Langue.Choisir("basculer") end end },
    { filet = true },
    -- Le Lua client ne peut pas choisir la page du menu de Garry's Mod
    -- (gamemenucommand bloqué) : il rouvre la dernière vue, souvent la liste des
    -- serveurs. Une seule ligne donc, qui dit ce qu'elle ouvre.
    { id = "menujeu", txt = "Menu de Garry's Mod", ico = "gear-six", aide = "options, serveurs, sans quitter",
      faire = function() M.MenuDuJeu() end },
}

function M.MenuDuJeu()
    M.laisserPasser = RealTime() + 1
    gui.ActivateGameUI()
end

--[[---------------------------------------------------------------------------
    Fond et voile
-----------------------------------------------------------------------------]]

-- Image « cover » plein écran avec un zoom lent (1 → 1,045 en 14 s), sur le fond du thème.
local function DessinerFond(UI, mat, t, W, H)
    UI.Rect(0, 0, W, H, UI.Colors.Bg)
    if not mat then return end
    local z = 1 + ZOOM * Clamp(t / ZOOM_DUREE, 0, 1)
    local ar = W / H
    local uw, vh = 1, 1
    if ar > 16 / 9 then vh = (16 / 9) / ar else uw = ar / (16 / 9) end
    uw, vh = uw / z, vh / z
    local u0, v0 = (1 - uw) / 2, (1 - vh) / 2
    surface.SetMaterial(mat)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRectUV(0, 0, W, H, u0, v0, u0 + uw, v0 + vh)
end

-- Opacité (0-1) du voile à la fraction u de la largeur : 0,94 → 0,82 (30 %) → 0,20 (62 %) → 0,10.
local function OpaciteH(u)
    local function lisse(t) return t * t * (3 - 2 * t) end
    if u <= 0.30 then return 0.94 - 0.12 * lisse(u / 0.30) end
    if u <= 0.62 then return 0.82 - 0.62 * lisse((u - 0.30) / 0.32) end
    return 0.20 - 0.10 * lisse((u - 0.62) / 0.38)
end

--[[ Voile : sombre à gauche (sous la colonne), presque rien à droite, et un assombrissement en bas.
     Des bandes fines d'opacité constante qui suivent la courbe lissée : une ou deux marches d'opacité d'une
     bande à l'autre, invisibles sur la photo (les longs morceaux en dégradé du 05/10 laissaient des traits).
     Calculées une fois par taille d'écran ; les bandes voisines de même opacité sont réunies. ]]
local bandes
local function Bandes(UI, W, H)
    local pas = max(4, UI.S(8))
    if bandes and bandes.W == W and bandes.H == H and bandes.pas == pas then return bandes end
    local b = { W = W, H = H, pas = pas, colonnes = {}, rangs = {} }
    local n = ceil(W / pas)
    local debut, alpha = 0, Round(255 * OpaciteH(0.5 * pas / W))
    for i = 1, n do
        local a = i < n and Round(255 * OpaciteH(min((i + 0.5) * pas / W, 1))) or -1
        if a ~= alpha then
            b.colonnes[#b.colonnes + 1] = { debut, min(i * pas, W) - debut, alpha }
            debut, alpha = i * pas, a
        end
    end
    -- bas : rien jusqu'à 65 % de la hauteur, puis jusqu'à 0,5 au bord
    local y0 = floor(H * 0.65)
    local pasV = max(3, UI.S(6))
    local nv = ceil((H - y0) / pasV)
    for i = 0, nv - 1 do
        local t = (i + 0.5) / nv
        local a = Round(255 * 0.5 * t * t * (3 - 2 * t))
        local y = y0 + i * pasV
        if a > 0 and y < H then b.rangs[#b.rangs + 1] = { y, min(pasV, H - y), a } end
    end
    bandes = b
    return b
end

local function DessinerVoile(UI, W, H)
    local col = UI.Colors.Bg
    local b = Bandes(UI, W, H)
    for _, c in ipairs(b.colonnes) do UI.Rect(c[1], 0, c[2], H, UI.Alpha(col, c[3])) end
    for _, r in ipairs(b.rangs) do UI.Rect(0, r[1], W, r[2], UI.Alpha(col, r[3])) end
end

--[[---------------------------------------------------------------------------
    Volume (convar « volume » du jeu), réglé en direct par le curseur
-----------------------------------------------------------------------------]]

local function Volume()
    local cv = GetConVar("volume")
    return cv and Clamp(cv:GetFloat(), 0, 1) or 1
end

-- 09/11 : GetConVar("volume"):SetFloat() est refusé par le jeu (« attempted to modify ConVar not created by Lua »,
-- erreur en boucle à chaque mouvement du curseur) et RunConsoleCommand("volume") est bloqué par Nova. On essaie donc une
-- seule fois, en protégé, avec la valeur actuelle ; si le jeu refuse, le curseur n'est pas affiché (icône seule).
local function PeutRegler()
    if M.volumeReglable == nil then
        local cv = GetConVar("volume")
        M.volumeReglable = cv ~= nil and (pcall(cv.SetFloat, cv, cv:GetFloat())) or false
    end
    return M.volumeReglable
end

local dernierEnvoi = 0
local function RegleVolume(v, force)
    if not PeutRegler() then return end
    v = Clamp(v, 0, 1)
    M.volumeLocal = v
    if force or RealTime() - dernierEnvoi > 0.05 then
        dernierEnvoi = RealTime()
        M.volumeEnAttente = nil
        local cv = GetConVar("volume")
        if cv and not pcall(cv.SetFloat, cv, Round(v, 2)) then M.volumeReglable = false end
    else
        M.volumeEnAttente = true -- envoyé au relâchement du curseur ou à la fermeture
    end
end

local function IconeVolume(v)
    return v <= 0.001 and "speaker-x" or (v < 0.4 and "speaker-low" or "speaker-high")
end

--[[---------------------------------------------------------------------------
    Une ligne de la colonne : icône + texte ; fond arrondi au survol, aide à droite ;
    « Reprendre » surligné en or.
-----------------------------------------------------------------------------]]

local function CreerLigne(UI, liste, menu, a, aide, nombre)
    local S = UI.S
    local b = vgui.Create("DButton", liste)
    b:SetText("")
    b:Dock(TOP)
    b:SetTall(S(a.premiere and 66 or 56))
    b.Paint = function(s, w, h)
        local C = UI.Colors
        local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
        if a.premiere then
            UI.RoundRect(0, 0, w, h, S(10), UI.Alpha(C.Accent, 22 + 16 * hov))
        elseif hov > 0.004 then
            UI.RoundRect(0, 0, w, h, S(10), UI.Alpha(C.Text, 13 * hov))
        end
        local cy = h / 2
        -- 08/11 : la ligne « langue » a un libellé calculé ; une ligne sans icône reçoit celle de la langue
        UI.DrawIcon(a.ico or "translate", S(30), cy, 18,
            a.premiere and C.Accent or UI.LerpColor(UI.PC(s, "ico"), hov, C.Text3, C.Accent))
        local txt = a.txt
        if isfunction(txt) then txt = txt() end
        local aideW = 0
        if aide and hov > 0.004 then
            local police = UI.Font(14, 500)
            local col = UI.Alpha(C.Text2, 255 * hov)
            aideW = UI.TextW(aide, police)
            UI.TextMid(aide, police, w - S(18), cy, col, TEXT_ALIGN_RIGHT)
            if nombre then
                local n = tostring(nombre)
                UI.TextMid(n, police, w - S(18) - aideW - S(5), cy, col, TEXT_ALIGN_RIGHT)
                aideW = aideW + S(5) + UI.TextW(n, police)
            end
            aideW = aideW + S(16)
        end
        UI.TextMidFit(s, tostring(txt or ""), UI.Font(24, a.premiere and 700 or 600), S(58), cy,
            w - S(58) - S(18) - aideW,
            a.premiere and C.Text or UI.LerpColor(UI.PC(s, "txt"), hov, UI.Mix(C.Text2, C.Text, 0.75), C.Text))
        return true
    end
    b.DoClick = function() menu:Choisir(a) end
    return b
end

local function CreerFilet(UI, liste)
    local S = UI.S
    local p = vgui.Create("Panel", liste)
    p:Dock(TOP)
    p:SetTall(S(37))
    p:SetMouseInputEnabled(false)
    p.Paint = function(_, w)
        UI.Rect(S(18), S(18), w - S(18) * 2, max(1, S(1)), UI.Alpha(UI.Colors.Text, 31))
    end
    return p
end

--[[---------------------------------------------------------------------------
    Barre d'état en pilule, en haut à droite : carte, joueurs par camp, ping, volume, heure.
    Sa largeur suit son contenu : recomposée toutes les deux secondes (comptes, ping, heure).
-----------------------------------------------------------------------------]]

local function CreerBarre(UI, menu, A)
    local S = UI.S
    local H = S(46)
    local padX, ecart, ico, icoEcart = S(26), S(22), S(18), S(8)
    local curseurW = S(200) -- piste de 120 + la valeur en % à droite (LimuleUISlider)
    local barre = vgui.Create("Panel", menu)
    local morceaux = {}
    local prochain = 0

    -- en pour cent, écrit comme le curseur de volume des Préférences de la lib (« 65 % »)
    local curseur
    if PeutRegler() then
        curseur = vgui.Create("LimuleUISlider", barre)
        curseur:SetMinMax(0, 100)
        curseur:SetDecimals(0)
        curseur:SetFormat(function(v) return v .. " %" end)
        curseur:SetValue(Round((M.volumeLocal or Volume()) * 100))
        curseur:SetSize(curseurW, S(34))
        curseur.OnChange = function(_, v)
            local avant = IconeVolume(M.volumeLocal or v / 100)
            RegleVolume(v / 100)
            if IconeVolume(v / 100) ~= avant then prochain = 0 end -- l'icône du haut-parleur suit le niveau
        end
        curseur.OnRelease = function(_, v) RegleVolume(v / 100, true) end
    end

    local function Composer()
        local c = Comptes(A)
        local ply = LocalPlayer()
        local gras, moyen = UI.Font(14, 700), UI.Font(14, 500)
        morceaux = {}
        local function texte(t, police, col, clair)
            morceaux[#morceaux + 1] = { k = "t", t = t, g = police == gras, col = col, clair = clair, w = UI.TextW(t, police) }
        end
        local function icone(n) morceaux[#morceaux + 1] = { k = "i", n = n, w = ico + icoEcart } end
        local function espace(w) morceaux[#morceaux + 1] = { k = "e", w = w } end
        local function sep() espace(ecart) morceaux[#morceaux + 1] = { k = "s", w = 1 } espace(ecart) end
        local function pastille(col, n)
            espace(S(10))
            morceaux[#morceaux + 1] = { k = "d", col = col, w = S(7) + S(5) }
            texte(tostring(n), gras, col, true)
        end

        icone("map-trifold") texte(NomCarte(), gras, "Text")
        sep()
        -- le nombre et le mot sont dessinés à part : la version anglaise retrouve « joueurs » dans son dictionnaire
        icone("users-three") texte(tostring(c.total), gras, "Text") espace(S(5))
        texte(c.total > 1 and "joueurs" or "joueur", moyen, "Text2")
        pastille("Info", c.us) pastille("Bad", c.all) -- bleu des Alliés, rouge de l'Axe : les couleurs d'état du thème
        sep()
        icone("cell-signal-high") texte(tostring(IsValid(ply) and ply:Ping() or 0), gras, "Text") espace(S(5))
        texte("ms", moyen, "Text2")
        sep()
        local avecCurseur = IsValid(curseur) and PeutRegler()
        icone(IconeVolume(M.volumeLocal or Volume()))
        if avecCurseur then morceaux[#morceaux + 1] = { k = "c", w = curseurW } end
        sep()
        texte(os.date("%H:%M"), gras, "Text")

        local w, xCurseur = padX * 2, nil
        for _, mo in ipairs(morceaux) do
            if mo.k == "c" then xCurseur = w - padX end
            w = w + mo.w
        end
        barre:SetSize(w, H)
        barre:SetPos(ScrW() - S(48) - w, S(32))
        if IsValid(curseur) then
            curseur:SetVisible(avecCurseur)
            if xCurseur then curseur:SetPos(xCurseur, floor((H - curseur:GetTall()) / 2)) end
        end
    end

    barre.Think = function()
        if RealTime() < prochain then return end
        prochain = RealTime() + 2
        Composer()
    end

    barre.Paint = function(_, w, h)
        local C = UI.Colors
        UI.RoundRect(0, 0, w, h, h / 2, C.Line)
        UI.RoundRect(1, 1, w - 2, h - 2, h / 2 - 1, C.Surface1)
        local x, cy = padX, h / 2
        for _, mo in ipairs(morceaux) do
            local k = mo.k
            if k == "t" then
                local col = C[mo.col]
                if mo.clair then col = UI.Mix(col, C.Text, 0.65) end
                UI.TextMid(mo.t, UI.Font(14, mo.g and 700 or 500), x, cy, col)
            elseif k == "i" then
                UI.DrawIcon(mo.n, x + ico / 2, cy, 18, C.Text3)
            elseif k == "s" then
                UI.Rect(x, cy - S(9), 1, S(18), C.Line2)
            elseif k == "d" then
                UI.Dot(x + S(7) / 2, cy, S(7), C[mo.col])
            end
            x = x + mo.w
        end
    end

    Composer()
    prochain = RealTime() + 2
    return barre
end

--[[---------------------------------------------------------------------------
    Fiche du joueur, en bas à droite : un LimuleUISurface (nom, régiment et camp), puis une rangée de
    cases dans un LimuleUIGrid (temps de jeu, points, gains à réclamer) quand il y en a.
-----------------------------------------------------------------------------]]

local function CreerFiche(UI, menu, j)
    local S = UI.S
    local cases = {}
    if j.temps then cases[#cases + 1] = { j.temps, "de jeu" } end
    if j.points then cases[#cases + 1] = { tostring(j.points), j.points > 1 and "points" or "point" } end
    if j.gains > 0 then cases[#cases + 1] = { tostring(j.gains), j.gains > 1 and "gains" or "gain", accent = true } end

    local w, pad = S(430), S(24)
    local fiche = vgui.Create("LimuleUISurface", menu)
    fiche:SetWide(w)

    local tete = vgui.Create("Panel", fiche)
    tete:Dock(TOP)
    tete:SetTall(S(80) + (#cases > 0 and 0 or S(20)))
    tete.noSeparator = true -- pas de trait de la surface entre le nom et les cases
    tete.Paint = function(s, tw)
        local C = UI.Colors
        local cy = S(38)
        local tx = pad
        if j.camp then
            local col = j.camp == "US" and C.Info or C.Bad
            UI.Dot(tx + S(5), cy, S(16), UI.Alpha(col, 64))
            UI.Dot(tx + S(5), cy, S(10), col)
            tx = tx + S(22)
        end
        -- le nom en 24, en 20 s'il ne tient pas, coupé au-delà (le nom entier passe alors en info-bulle)
        local place = tw - pad - tx
        local police = UI.Font(24, 700)
        if UI.TextW(j.nom, police) > place then police = UI.Font(20, 700) end
        UI.TextMidFit(s, j.nom, police, tx, cy, place, C.Text)

        -- régiment · camp : le camp est dessiné à part, la version anglaise le retrouve dans son dictionnaire
        local petite = UI.Font(14, 500)
        local x, y2 = pad, S(68)
        local campW = j.nomCamp and UI.TextW(j.nomCamp, petite) or 0
        if j.regiment ~= "" then
            local dispo = tw - pad * 2 - (j.nomCamp and (campW + S(24)) or 0)
            UI.TextMidFit(s, j.regiment, petite, x, y2, dispo, C.Text2)
            x = x + min(UI.TextW(j.regiment, petite), dispo)
            if j.nomCamp then
                UI.TextMid("·", petite, x + S(12), y2, C.Text2, TEXT_ALIGN_CENTER)
                x = x + S(24)
            end
        end
        if j.nomCamp then UI.TextMid(j.nomCamp, petite, x, y2, C.Text2) end
    end

    local h = tete:GetTall()
    if #cases > 0 then
        local grille = vgui.Create("LimuleUIGrid", fiche)
        grille.gap = S(10)
        grille:SetColumns(#cases)
        grille:Dock(TOP)
        grille:DockMargin(pad, S(16), pad, S(20))
        grille:SetTall(S(62))
        for _, c in ipairs(cases) do
            local case = vgui.Create("Panel", grille)
            case:SetTall(S(62))
            case.Paint = function(_, cw, ch)
                local C = UI.Colors
                UI.RoundRect(0, 0, cw, ch, S(10), C.Surface2)
                UI.TextMid(c[1], UI.Font(20, 700), S(14), S(23), c.accent and C.Accent or C.Text)
                UI.TextMid(c[2], UI.Font(13, 500), S(14), S(46), C.Text3)
            end
        end
        h = h + S(16) + S(62) + S(20)
    end

    -- la surface prend la hauteur de son contenu ; la même est posée ici pour la caler en bas dès la première image
    fiche:SetTall(h)
    fiche:SetPos(ScrW() - S(56) - w, ScrH() - S(52) - h)
    return fiche
end

--[[---------------------------------------------------------------------------
    Le panneau : plein écran, fond + voile + logo ; les lignes, la barre et la fiche sont ses enfants
-----------------------------------------------------------------------------]]

local LOGO_W, LOGO_H = 300, 131

local PANNEAU = {}

function PANNEAU:Init()
    self:SetPos(0, 0)
    self:SetSize(ScrW(), ScrH())
    self.debut = RealTime()
    self.echap = true -- la touche qui vient d'ouvrir le menu est encore enfoncée
    M.volumeLocal = Volume()
end

function PANNEAU:Construire(A, UI)
    local S = UI.S
    local W, H = ScrW(), ScrH()
    local j = self.joueur
    self.UI = UI

    -- la colonne : logo, phrase, puis les lignes ; centrée en hauteur
    local visibles, hLignes = {}, 0
    for _, a in ipairs(ACTIONS) do
        if a.filet then
            visibles[#visibles + 1] = a
            hLignes = hLignes + S(37)
        elseif not a.dispo or a.dispo(A) then
            visibles[#visibles + 1] = a
            hLignes = hLignes + S(a.premiere and 66 or 56)
        end
    end
    local x, marge = S(110), S(24)
    local hTete = S(LOGO_H) + S(26) + S(22) + S(40)
    -- à une grande échelle d'interface la colonne dépasse l'écran : la liste défile, le logo reste en place
    local hListe = max(min(hLignes, H - marge * 2 - hTete), S(66))
    local y = max(marge, floor((H - hTete - hListe) / 2))
    self.mise = { x = x, logoY = y, logoW = S(LOGO_W), logoH = S(LOGO_H), tagY = y + S(LOGO_H) + S(26) + S(11) }

    local liste = vgui.Create("LimuleUIScroll", self)
    liste:SetPos(x - S(18), y + hTete)
    liste:SetSize(S(600) + S(18) * 2 + (hListe < hLignes and S(12) or 0), hListe)
    for _, a in ipairs(visibles) do
        if a.filet then
            CreerFilet(UI, liste)
        else
            local aide, nombre = a.aide, nil
            if isfunction(aide) then aide, nombre = aide(j) end
            CreerLigne(UI, liste, self, a, aide, nombre)
        end
    end
    self.liste = liste

    self.barre = CreerBarre(UI, self, A)
    self.fiche = CreerFiche(UI, self, j)
end

function PANNEAU:Fermer()
    if self.fermeture then return end
    self.fermeture = RealTime()
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    if M.volumeEnAttente then RegleVolume(M.volumeLocal, true) end
    local UI = UIv3()
    if UI then UI.Sound("close") end
    -- fondu de sortie depuis l'opacité du moment (menu refermé pendant son ouverture)
    if self.Stop then self:Stop() end
    self:AlphaTo(0, max(0.02, FONDU * self:GetAlpha() / 255), 0, function()
        if IsValid(self) then self:Remove() end
    end)
end

function PANNEAU:Choisir(a)
    if self.fermeture or not a then return end
    local A, UI = Outils()
    if not A then self:Fermer() return end
    UI.Sound("click")
    self:Fermer()
    if a.faire then a.faire(A) end
end

--[[ Échap pendant que le menu est ouvert. Le hook OnPauseMenuShow (bas du fichier) ferme déjà le menu ; ceci est
     le filet du 05/10 : tant que la touche est tenue, le menu de Garry's Mod est recaché, et un appui que le
     hook n'aurait pas vu ferme quand même. ]]
function PANNEAU:Think()
    if input.IsKeyDown(KEY_ESCAPE) then
        gui.HideGameUI()
        if not self.echap then self:Fermer() end
        self.echap = true
    else
        self.echap = false
    end
end

function PANNEAU:OnKeyCodePressed(code)
    if self.fermeture then return end
    if code == KEY_ESCAPE then self:Fermer() end
end

function PANNEAU:OnRemove()
    if M.Panneau == self then M.Panneau = nil end
end

local MAT_LOGO
function PANNEAU:Paint(w, h)
    local UI = self.UI
    local m = self.mise
    if not (UI and m) then return end
    local S, C = UI.S, UI.Colors

    DessinerFond(UI, self.fond, RealTime() - self.debut, w, h)
    DessinerVoile(UI, w, h)

    -- logo + phrase
    MAT_LOGO = MAT_LOGO or Materiau("lbdh_echap/logo.png")
    if MAT_LOGO then
        surface.SetMaterial(MAT_LOGO)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(m.x, m.logoY, m.logoW, m.logoH)
    end
    UI.Rect(m.x, m.tagY - max(1, S(1)), S(44), max(2, S(2)), C.Accent)
    UI.TextMid(TAGLINE, UI.Font(14, 500), m.x + S(44) + S(18), m.tagY, C.Text2)
end

vgui.Register("LBDH_EchapMenu", PANNEAU, "EditablePanel")

--[[---------------------------------------------------------------------------
    Ouverture, fermeture, Échap
-----------------------------------------------------------------------------]]

function M.Ouvert()
    return IsValid(M.Panneau) and not M.Panneau.fermeture
end

function M.Fermer()
    local p = M.Panneau
    if IsValid(p) then p:Fermer() end
end

-- refaire = true : le menu ouvert est reconstruit sur place (échelle ou écran changés), même plan, sans son ni fondu.
function M.Ouvrir(refaire)
    local A, UI = Outils()
    if not A then return nil end
    local ancien = M.Panneau
    local garde = refaire == true and IsValid(ancien) and not ancien.fermeture and ancien or nil
    local p = vgui.Create("LBDH_EchapMenu")
    p.joueur = Joueur(A)
    if garde then
        p.fond, p.debut = garde.fond, garde.debut
    else
        p.fond = ChoisirFond(p.joueur.camp)
    end
    if IsValid(ancien) then ancien:Remove() end
    M.Panneau = p
    p:Construire(A, UI)
    p:MakePopup()
    if not garde then
        p:SetAlpha(0)
        p:AlphaTo(255, FONDU, 0)
        UI.Sound("open")
    end
    return p
end

--[[ Ce hook ne renvoie JAMAIS false : chaque blocage est compté par le jeu,
     et au 4e Garry's Mod fait clignoter « maintenez Maj pour forcer
     l'ouverture » (vu en jeu le 05/10). On laisse le menu du jeu s'activer et
     on le cache dans la même image depuis le Think qui suit.
     C'est l'exception à la règle des fenêtres LBDH (un hook qui renvoie false le temps que la fenêtre est
     ouverte, puis retiré) : ici Échap OUVRE aussi le menu, le hook reste donc en place et chaque appui serait
     un blocage, à l'ouverture comme à la fermeture. ]]
hook.Add("OnPauseMenuShow", "LBDH_Echap", function()
    if M.laisserPasser then
        local ok = RealTime() < M.laisserPasser
        M.laisserPasser = nil
        if ok then return end
    end
    if M.Ouvert() then
        M.Fermer()
        M.cacherUI = true
        return
    end
    if not M.Pret() then return end
    local cv = GetConVar("lbdh_echap_menu")
    if cv and not cv:GetBool() then return end
    if LBDH_Guitare and LBDH_Guitare.Roue then return end
    if gui.IsGameUIVisible() or vgui.CursorVisible() then return end
    M.Ouvrir()
    M.cacherUI = true
end)

hook.Add("Think", "LBDH_Echap_CacherUI", function()
    if M.cacherUI then
        M.cacherUI = nil
        gui.HideGameUI()
    end
end)

-- L'écran ou l'échelle de l'interface change : le menu ouvert est refait à la bonne taille (une fois par image).
local function Refaire()
    if M.aRefaire or not M.Ouvert() then return end
    M.aRefaire = true
    timer.Simple(0, function()
        M.aRefaire = nil
        if M.Ouvert() then M.Ouvrir(true) end
    end)
end
hook.Add("OnScreenSizeChanged", "LBDH_Echap", Refaire)
hook.Add("Limule.UI.ScaleChanged", "LBDH_Echap", Refaire)

-- Aperçu sans passer par Échap : lbdh_echap_apercu (console)
concommand.Add("lbdh_echap_apercu", function()
    if M.Ouvert() then
        M.Fermer()
        return
    end
    if M.Ouvrir() then return end
    if UIv3() then
        print("[LBDH Échap] lbdh_accueil absent : le menu ne peut pas s'ouvrir.")
    else
        chat.AddText(Color(210, 160, 50), "[Échap] ", color_white, "Le menu demande LimuleLib v3.")
    end
end)

