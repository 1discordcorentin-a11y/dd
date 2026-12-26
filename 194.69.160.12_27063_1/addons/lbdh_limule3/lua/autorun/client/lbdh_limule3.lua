-- oink.industries
-- lua source: addons/lbdh_limule3/lua/autorun/client/lbdh_limule3.lua
--[[ LBDH : réglages de LimuleLib v3 (addon « limule ») SANS toucher à ses fichiers.
     Les fichiers de Limule restent tels qu'il les publie : chaque nouvelle version remplace son dossier.
     Tout ce qui est propre à LBDH passe par ici, après le chargement de la lib :
       - l'or du serveur (celui de la v2) à la place du vert menthe, vitrine et pingouin compris ;
       - thème sombre seul (le clair « expérimental » de la lib n'est pas suivi par les menus LBDH) ;
       - polices Manrope : les tailles en pixels que GMod rend mal (16, 17, 18, 22) sont évitées ;
       - limule_menu ouvre le menu v3 (la v2 déclare la même commande, la 3.0.4 ne la déclare plus : « limule menu »),
         Préférences pour un joueur ;
       - pas de vitrine « Boutique » de Limule sur l'accueil ;
       - notifications : la pile v2 passe sous la pile v3, et l'option v3 ne casse plus celles de la v2 ;
       - tant que des addons sont encore sur la v2 : son menu de réglages reste sur limule_menu_v2,
         et un bouton « Réglages v2 » dans le rail du menu v3 (staff seulement).
     Sans LimuleLib v3 installée, ce fichier ne fait rien. Chaque surcharge garde la fonction d'origine dans M
     (rechargement à chaud : on ne s'enveloppe jamais soi-même). ]]--

LBDH_Limule3 = LBDH_Limule3 or {}
local M = LBDH_Limule3

-- Or de LimuleLib v2 (Accent 210,160,50), texte sombre dessus comme OnWarn de la v3.
-- Thème sombre seulement : le clair est coupé plus bas (forcerSombre).
M.Or = {
    dark = {
        Accent      = Color(210, 160, 50),
        AccentHover = Color(224, 178, 72),
        AccentText  = Color(210, 160, 50),
        OnAccent    = Color(42, 31, 5),
    },
}

-- === Polices : tailles Manrope interdites (même règle que l'armoire, PxSain de closetter/cl_style.lua) ===
--[[ UI.Font(size) crée size x 1,366 x échelle px. En 1080p, 12 -> 16 px et 13 -> 18 px : les deux tailles les plus
     courantes de la lib. Sur la taille FINALE : 18 -> 19 (toutes graisses), 16/17 -> 15 (sous le Bold : espaces
     perdus), 22 Medium -> 21. Les autres tailles passent par la fonction d'origine, sans changement. ]]--
local function pxSain(px, g)
    if px == 18 then return 19 end
    if (px == 16 or px == 17) and g < 700 then return 15 end
    if px == 22 and g == 500 then return 21 end
    return px
end

local GRAISSES = { 400, 500, 600, 700 }
local function graisseLivree(weight)
    local g, ecart
    for _, w in ipairs(GRAISSES) do
        local d = math.abs(w - weight)
        if not ecart or d < ecart then g, ecart = w, d end
    end
    return g
end

local function corrigerPolices()
    local UI = Limule.UI
    if not (UI.Font and UI.FontPx and UI.Families and UI.Families.text) then return end
    if UI.Font ~= M.fontFn then M.fontOrig = UI.Font end
    if UI._ResetFonts and UI._ResetFonts ~= M.resetFn then M.resetOrig = UI._ResetFonts end
    local orig = M.fontOrig

    -- devant[italique][graisse][taille] = nom, vidé au changement d'échelle ; creees : polices déjà faites
    -- (leur nom contient la taille finale, rien à refaire d'une échelle à l'autre).
    local devant, creees = {}, {}
    M.fontFn = function(size, weight, opts)
        if opts and opts.mono then return orig(size, weight, opts) end
        weight = weight or 400
        local it = opts and opts.italic and 2 or 1
        local parI = devant[it]
        if not parI then parI = {} devant[it] = parI end
        local parG = parI[weight]
        if not parG then parG = {} parI[weight] = parG end
        local nom = parG[size]
        if nom then return nom end

        local g = graisseLivree(weight)
        local px = UI.FontPx(size)
        local sain = pxSain(px, g)
        if sain == px then
            nom = orig(size, weight, opts)
        else
            nom = string.format("LBDH.Limule.text%s.%d@%d", it == 2 and "I" or "", g, sain)
            if not creees[nom] then
                surface.CreateFont(nom, {
                    font = UI.Families.text[g], size = sain, weight = g, italic = it == 2,
                    extended = true, antialias = true,
                })
                creees[nom] = true
            end
        end
        parG[size] = nom
        return nom
    end
    UI.Font = M.fontFn

    if M.resetOrig then
        local resetOrig = M.resetOrig
        M.resetFn = function(...)
            devant = {}
            return resetOrig(...)
        end
        UI._ResetFonts = M.resetFn
    end
end

-- === Texte : le « j » de Manrope, pour TOUS les menus (10/11) ===
--[[ Au milieu d'un mot, GMod (GDI) place le « j » de Manrope trop à gauche (« rej oindre », « aj outer »), à toutes
     les tailles ; en tête de texte il tombe juste (banc en jeu du 09/11). Le remède était écrit dans le seul menu
     des escouades (WW2Squads.Texte). La lib et les menus LBDH dessinent leurs textes par draw.SimpleText : on
     l'enveloppe une fois ici : dans un texte en Manrope, chaque « j » est dessiné à part, à sa place. Les autres
     polices et les textes sans « j » passent tels quels.
     Mesuré en jeu le 10/11 (banc de 80 tailles et graisses, « n » rouge et « j » vert ; le point du « j » comparé à
     sa place dans le fichier de police) : dessiné à part, le « j » tombe juste à 1 px près de 16 à 30 px ; jusqu'à
     15 px, GMod le pose 2 px trop à DROITE, il mord sur la lettre suivante (« ad joint », « a jouter ») : ce sont
     les petits textes de la lib (UI.Font 11 et 12, petits boutons, légendes). D'où la table par taille ci-dessous.
     (Ne pas repérer le « j » par le bout de sa queue : sa longueur change avec le lissage, la mesure ment à 18 px.)
     Ne couvre pas les DLabel (texte dessiné par le moteur) : à éviter dans un menu v3. ]]--
M.Manrope = M.Manrope or {}         -- [nom de police] = vrai / faux
M.TailleManrope = M.TailleManrope or {} -- [nom de police] = taille finale en pixels (polices créées après ce fichier)
M.PoidsManrope = M.PoidsManrope or {}   -- [nom de police] = graisse
M.DecalJ = M.DecalJ or {}           -- [nom de police] = { décalage du « j », décalage de la suite du texte } en pixels
-- Corrections mesurées (px finaux) : { décalage du « j », décalage de ce qui suit }. Une ligne sans graisse vaut
-- pour les quatre. Les tailles absentes n'ont pas de correction (le « j » dessiné à part y tombe juste).
local CAL_J = {
    [11] = { -1, 0 },
    [12] = { [400] = { -2, 0 }, [500] = { -2, 0 }, [600] = { -2, 0 }, [700] = { -2, -1 } },
    [13] = { -2, -1 },
    [14] = { -2, -1 },
    [15] = { [400] = { -2, -1 }, [500] = { -2, 0 }, [600] = { -2, 0 }, [700] = { -2, 0 } },
}
local SANS_DECALAGE = { 0, 0 }
local function estManrope(nom)
    local v = M.Manrope[nom]
    if v == nil then
        -- polices de la lib (Limule.text…) et celles que ce fichier recrée (LBDH.Limule.text…) ; pas la mono
        v = string.sub(nom, 1, 11) == "Limule.text" or string.sub(nom, 1, 16) == "LBDH.Limule.text"
        M.Manrope[nom] = v
    end
    return v
end
local function decalageJ(nom)
    local d = M.DecalJ[nom]
    if d == nil then
        -- taille finale et graisse : relevées à la création, sinon lues dans le nom des polices de la lib
        -- (« Limule.text.13.500@18 », « LBDH.Limule.text.500@19 »)
        local px = M.TailleManrope[nom] or tonumber(string.match(nom, "@(%d+)$"))
        local g = M.PoidsManrope[nom] or tonumber(string.match(nom, "%.(%d+)@%d+$")) or 500
        g = g >= 650 and 700 or (g >= 550 and 600 or (g >= 450 and 500 or 400))
        local c = px and CAL_J[px < 11 and 11 or px]
        d = c and (c[g] or (c[1] and c)) or SANS_DECALAGE
        M.DecalJ[nom] = d
    end
    return d[1], d[2]
end

local function corrigerJ()
    -- polices des menus LBDH créées à la main sur Manrope (armoire, concessionnaire, caisses…) : relevées à la création
    if surface.CreateFont ~= M.createFn then M.createOrig = surface.CreateFont end
    local creer = M.createOrig
    M.createFn = function(nom, donnees, ...)
        if isstring(nom) and istable(donnees) and isstring(donnees.font) then
            M.Manrope[nom] = string.find(string.lower(donnees.font), "manrope", 1, true) ~= nil
            M.TailleManrope[nom] = tonumber(donnees.size)
            -- « Manrope Medium » et « Manrope SemiBold » sont des familles à part ; « Manrope » suit la graisse demandée
            local fam = string.lower(donnees.font)
            M.PoidsManrope[nom] = string.find(fam, "semibold", 1, true) and 600 or (string.find(fam, "medium", 1, true) and 500
                or ((tonumber(donnees.weight) or 400) >= 600 and 700 or 400))
            M.DecalJ[nom] = nil
        end
        return creer(nom, donnees, ...)
    end
    surface.CreateFont = M.createFn

    if draw.SimpleText ~= M.simpleFn then M.simpleOrig = draw.SimpleText end
    local orig = M.simpleOrig
    local find, sub = string.find, string.sub
    M.simpleFn = function(text, font, x, y, col, ax, ay)
        if not isstring(font) or not estManrope(font) then return orig(text, font, x, y, col, ax, ay) end
        text = tostring(text)
        -- version anglaise : elle traduit par le texte français ENTIER au moment du dessin ; découpé en morceaux,
        -- il ne serait plus reconnu (relevé le 10/11 par la relecture des PNJ). On traduit donc avant de découper.
        local T = LBDH_Langue and LBDH_Langue.T
        if T then text = T(text) end
        local dj, dr = decalageJ(font)
        -- un « j » en tête de texte n'a besoin d'être repris que s'il faut le décaler
        local a = find(text, "j", dj ~= 0 and 1 or 2, true)
        if not a then return orig(text, font, x, y, col, ax, ay) end
        x = x or 0
        surface.SetFont(font)
        local w, h = surface.GetTextSize(text)
        local wj = surface.GetTextSize("j")
        if ax == TEXT_ALIGN_CENTER then x = x - w / 2 elseif ax == TEXT_ALIGN_RIGHT then x = x - w end
        x = math.ceil(x)
        local i = 1
        while true do
            if a > i then
                local seg = sub(text, i, a - 1)
                orig(seg, font, x, y, col, TEXT_ALIGN_LEFT, ay)
                surface.SetFont(font)
                x = x + surface.GetTextSize(seg)
            end
            orig("j", font, x + dj, y, col, TEXT_ALIGN_LEFT, ay)
            x = x + wj + dr
            i = a + 1
            a = find(text, "j", i, true)
            if not a then
                if i <= #text then orig(sub(text, i), font, x, y, col, TEXT_ALIGN_LEFT, ay) end
                break
            end
        end
        return w, h
    end
    draw.SimpleText = M.simpleFn
end

-- === Icônes : centrage au pixel (10/11) ===
--[[ Mesuré en jeu le 09/11 : UI.DrawIcon centre exactement une icône de taille paire posée sur une position entière ;
     une taille impaire glisse d'un demi-pixel, une position non entière d'un pixel à droite. La position est arrondie
     et une taille impaire ramenée à la taille paire voisine (vers 14 : 13 -> 14, 15 -> 14, 17 -> 16), pour tous les
     menus. (Les très petites, 10 à 12 px, et les grandes, 20 px et plus, gardent un léger décalage vertical : s'en
     tenir à 14, 16 ou 18 dans un menu.) ]]--
local function centrerIcones()
    local UI = Limule.UI
    if not UI.DrawIcon then return end
    if UI.DrawIcon ~= M.iconFn then M.iconOrig = UI.DrawIcon end
    local orig = M.iconOrig
    local round, floor = math.Round, math.floor
    M.iconFn = function(name, x, y, size, color, style, alignX, alignY)
        if isnumber(size) then
            size = floor(size)
            if size % 2 ~= 0 then size = size < 14 and size + 1 or size - 1 end
        end
        -- Dans un bouton de la lib, icône remontée au niveau du texte (voir boutonsIconeAligne).
        if M.decalBouton and isnumber(y) then y = y - M.decalBouton end
        return orig(name, round(x or 0), round(y or 0), size, color, style, alignX, alignY)
    end
    UI.DrawIcon = M.iconFn
end

--[[ Icône des boutons alignée sur le texte (10/11, son retour : « le choisir est pas aligné avec l'icône »).
     LimuleUIButton centre icône et libellé sur h / 2, mais UI.TextMid centre la hauteur de LIGNE de la police : les
     lettres sans jambage (« Choisir ») sortent 1,5 px plus haut que le milieu du bouton, à 1080p. Mesuré en jeu sur
     l'armurerie : encre du texte 326,5, encre de l'icône 329, écart 2,5 px. On enveloppe le Paint du bouton (la lib
     n'est pas modifiée) pour que ses icônes soient dessinées 1,5 px plus haut, à l'échelle de l'interface. ]]--
local function boutonsIconeAligne()
    local BTN = vgui.GetControlTable and vgui.GetControlTable("LimuleUIButton")
    if not (BTN and BTN.Paint) then return end
    if BTN.Paint ~= M.btnPaint then M.btnPaintOrig = BTN.Paint end
    local orig = M.btnPaintOrig
    M.btnPaint = function(self, w, h)
        local UI = Limule.UI
        M.decalBouton = (UI and UI.S) and UI.S(1.5) or 1.5
        local ok, res = pcall(orig, self, w, h)
        M.decalBouton = nil
        if not ok then error(res, 0) end
        return res
    end
    BTN.Paint = M.btnPaint
end

-- === Couleurs : or, thème sombre seul, vitrine sans menthe ===
--[[ La vitrine « verte » de l'accueil (staff « Tout va bien », joueur « Salut {nom} ») est écrite en dur dans la lib
     (fonds vert sombre). Graphite neutre avec l'or : distincte de la vitrine jaune « points à regarder ». ]]--
local function vitrineOr()
    local UI = Limule.UI
    if not (UI.Hero and UI.GM) then return end
    local gm, C = UI.GM, UI.Colors
    UI.Hero.green = {
        bg = gm(26, 29, 33), grad = gm(34, 38, 43), border = gm(47, 53, 59),
        tag = C.Text2, text = Color(196, 202, 208), dot = C.Text,
        tint = C.Accent, btn = C.Accent, onBtn = C.OnAccent,
    }
end

--[[ Thème clair : interrupteur de la lib ouvert à tous (Préférences > Développeur), mais les menus LBDH qui ont
     recopié la palette restent sombres -> tableaux à moitié clairs. On force le sombre : reapply() de la lib appelle
     UI.ApplyTheme par la table, donc l'enveloppe vaut aussi aux changements de convar (le thème ne change plus,
     le menu ne se rouvre pas). ]]--
local function forcerSombre()
    local UI = Limule.UI
    if not UI.ApplyTheme then return end
    if UI.ApplyTheme ~= M.applyFn then M.applyOrig = UI.ApplyTheme end
    local orig = M.applyOrig
    M.applyFn = function()
        orig("dark")
        vitrineOr()
    end
    UI.ApplyTheme = M.applyFn
end

local function appliquerCouleurs()
    local UI = Limule and Limule.UI
    if not (UI and UI.Themes and UI.ApplyTheme) then return false end
    for nom, couleurs in pairs(M.Or) do
        local theme = UI.Themes[nom]
        if theme then
            for cle, c in pairs(couleurs) do theme[cle] = c end
        end
    end
    forcerSombre()
    -- ApplyTheme recopie la palette dans UI.Colors (même table, remplie sur place) et recalcule les vitrines.
    UI.ApplyTheme("dark")
    return true
end

-- Pingouin sur disque or (materials/lbdh_limule3/logo_or.png, à livrer par le pack). Absent chez le joueur : celui de la lib.
M.matLogo = M.matLogo or Material("lbdh_limule3/logo_or.png", "smooth mips")
local function logoOr()
    local UI = Limule.UI
    if not UI.DrawLogo then return end
    if UI.DrawLogo ~= M.logoFn then M.logoOrig = UI.DrawLogo end
    local orig = M.logoOrig
    M.logoFn = function(cx, cy, w, h, ang, alpha)
        local mat = M.matLogo
        if not mat or mat:IsError() then return orig(cx, cy, w, h, ang, alpha) end
        h = h or w
        surface.SetDrawColor(255, 255, 255, alpha or 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRectRotated(cx, cy, w, h, -(ang or 0))
    end
    UI.DrawLogo = M.logoFn
end

-- === Accueil : pas de vitrine « Boutique » de Limule (ajoutée pour le staff même avec ShowNews coupé) ===
-- Même mécanisme que le × de la vitrine (root.heroHidden).
local function sansBoutique()
    local UI = Limule.UI
    local home = UI.Pages and UI.Pages.home
    if not (home and home.Build) then return end
    if home.Build ~= M.homeFn then M.homeOrig = home.Build end
    local orig = M.homeOrig
    M.homeFn = function(page, root, ...)
        if root then
            root.heroHidden = root.heroHidden or {}
            root.heroHidden.store = true
        end
        return orig(page, root, ...)
    end
    home.Build = M.homeFn
end

-- === Notifications ===
--[[ Deux piles dans le coin haut droit : la v2 (notifications DarkRP, panneaux VGUI) et la v3 (pilules dessinées
     dans DrawOverlay, à S(16) du haut). La pile v2 descend sous la pile v3 ; le décalage déjà demandé (menu Caisses :
     LimuleLib.NotificationOffsetY) est gardé. Lu à chaque image par la v2, par la table : calculé une fois par image
     et lissé, pour que les panneaux v2 glissent au lieu de sauter. ]]--
local function hauteurPileV3()
    local N, S = Limule.Notify, Limule.UI.S
    if not (N and N._Items and S) then return 0 end
    local h, caches = 0, 0
    for _, it in ipairs(N._Items()) do
        if it.shown and it.pillH then
            h = h + Lerp(it.ex or 0, it.pillH, it.cardH or it.pillH) + S(8)
        elseif it.shown == false then -- nil : arrivée pas encore dessinée
            caches = caches + 1
        end
    end
    if caches > 0 then h = h + S(26) + S(8) end -- pilule « +N »
    return h
end

local function decalerNotifsV2()
    if not (LimuleLib and LimuleLib.GetNotificationOffsetY) then return end
    if LimuleLib.GetNotificationOffsetY ~= M.offFn then M.offOrig = LimuleLib.GetNotificationOffsetY end
    local orig = M.offOrig
    local lisse, image = 0, -1
    M.offFn = function()
        local y = orig()
        if not (Limule and Limule.UI and Limule.UI.S) then return y end
        local n = FrameNumber()
        if n ~= image then
            image = n
            local cible = hauteurPileV3()
            lisse = Lerp(math.min(FrameTime() * 12, 1), lisse, cible)
            if math.abs(lisse - cible) < 0.5 then lisse = cible end
        end
        return y + math.Round(lisse)
    end
    LimuleLib.GetNotificationOffsetY = M.offFn
end

--[[ L'option v3 « notifications GMod au style LimuleLib » retient l'AddLegacy « d'origine » dans un ordre indéterminé
     face à la v2 : la décocher pouvait rendre à DarkRP l'AddLegacy de GMod (fin du style LBDH jusqu'à la reconnexion).
     Option décochée : on remet celui de la v2, si le joueur l'a gardé dans la v2. Depuis la 3.0.4, l'option est la
     préférence « notify.legacy » (Limule.Prefs), plus la convar limule_notify_legacy. ]]--
local function legacyV3()
    local P = Limule and Limule.Prefs
    if P and P.Get then return P.Get("notify.legacy", false) == true end
    local cv = GetConVar("limule_notify_legacy") -- lib 3.0.3 et avant
    return cv and cv:GetBool() or false
end

local function remettreNotifsV2()
    if not (LimuleLib and LimuleLib.SetNotifyOverride) then return end
    if legacyV3() then return end
    local veut = true
    if LimuleLib.Settings and LimuleLib.Settings.Get then
        local v = LimuleLib.Settings.Get("interface", "notif_override")
        if v ~= nil then veut = v and true or false end
    end
    if veut then LimuleLib.SetNotifyOverride(true) end
end

-- === Commandes ===
local function ouvrirV2()
    if not (LimuleLib and LimuleLib.UI and LimuleLib.UI.OpenSettings) then return false end
    if not LocalPlayer():IsSuperAdmin() then
        if LimuleLib.Notify then LimuleLib.Notify(LocalPlayer(), "Réservé aux superadmins.", LIMULE_NOTIFY_ERROR, 4) end
        return true
    end
    LimuleLib.UI.OpenSettings()
    return true
end

local function estStaff()
    local P = Limule and Limule.Perm
    return P and P.Has and P.Has(LocalPlayer(), "limule.admin") or false
end

-- Même comportement que la commande de la v3 (cl_menu.lua), par ses fonctions publiques. Aucun addon LBDH n'est
-- inscrit sur l'accueil (page vide pour un joueur) : un joueur arrive sur ses Préférences.
local function commandeMenuV3(_, _, args)
    local UI = Limule and Limule.UI
    if not (UI and UI.OpenMenu) then return end
    if IsValid(UI.Menu) and not UI.Menu.closing and not args[1] then return UI.CloseMenu() end
    UI.OpenMenu(args[1] or (estStaff() and "home" or "prefs"))
end

local function brancherCommandes()
    if not (Limule and Limule.UI and Limule.UI.OpenMenu) then return end
    concommand.Add("limule_menu", commandeMenuV3)
    concommand.Add("limule_menu_v2", function() ouvrirV2() end)
end

-- Bouton du rail (après Préférences, ordre 5) : ouvre l'ancien menu de réglages des addons pas encore portés.
-- Même présentation que Préférences : une section, une surface, une rangée (titre, description, bouton à droite).
local function ajouterPageV2()
    local UI = Limule and Limule.UI
    if not (UI and UI.Pages and Limule.Lang) then return end

    Limule.Lang("limule", "fr", {
        ["ui.nav.lbdh_v2"] = "Réglages v2",
        ["ui.lbdh_v2.sub"] = "Addons LBDH pas encore passés sur la v3",
        ["ui.lbdh_v2.section"] = "Ancien menu",
        ["ui.lbdh_v2.row"] = "Réglages des addons encore sur LimuleLib v2",
        ["ui.lbdh_v2.row_desc"] = "Ils restent dans l'ancien menu. Commande : limule_menu_v2",
        ["ui.lbdh_v2.open"] = "Ouvrir",
    })
    Limule.Lang("limule", "en", {
        ["ui.nav.lbdh_v2"] = "v2 settings",
        ["ui.lbdh_v2.sub"] = "LBDH addons not yet moved to v3",
        ["ui.lbdh_v2.section"] = "Old menu",
        ["ui.lbdh_v2.row"] = "Settings of addons still on LimuleLib v2",
        ["ui.lbdh_v2.row_desc"] = "They stay in the old menu. Command: limule_menu_v2",
        ["ui.lbdh_v2.open"] = "Open",
    })

    UI.Pages.lbdh_v2 = {
        order = 6, icon = "archive", staff = true,
        Build = function(page, root)
            UI.PageTop(page, root, { title = UI.T("nav.lbdh_v2"), sub = UI.T("lbdh_v2.sub") })
            local body = UI.PageBody(page)

            local sec = UI.Section(body, UI.T("lbdh_v2.section"))
            local surf = vgui.Create("LimuleUISurface", sec)
            surf:Dock(TOP)

            local b = vgui.Create("LimuleUIButton")
            b:SetVariant("primary")
            b:SetIcon("arrow-square-out")
            b:SetLabel(UI.T("lbdh_v2.open"))
            b.DoClick = function()
                if not (LimuleLib and LimuleLib.UI and LimuleLib.UI.OpenSettings) then return end
                UI.CloseMenu(true)
                ouvrirV2()
            end
            UI.Row(surf, UI.T("lbdh_v2.row"), UI.T("lbdh_v2.row_desc"), b)
        end,
    }
end

local function toutBrancher()
    if not (Limule and Limule.UI) then return end
    -- Polices d'abord : les panneaux gardent souvent le nom de leur police à la création.
    corrigerPolices()
    corrigerJ()
    centrerIcones()
    boutonsIconeAligne()
    appliquerCouleurs()
    logoOr()
    sansBoutique()
    decalerNotifsV2()
    brancherCommandes()
    ajouterPageV2()
end

-- La v3 démarre dans son autorun partagé (avant autorun/client) ; la v2 aussi, et sa commande limule_menu
-- écrase celle de la v3. On rebranche maintenant, au tick suivant et à l'entrée en jeu (fichier rechargé à chaud compris).
toutBrancher()
timer.Simple(0, toutBrancher)
hook.Add("InitPostEntity", "lbdh_limule3", function()
    toutBrancher()
    timer.Simple(0, remettreNotifsV2)
end)

-- Notifications : après la bascule de l'option v3, et après son application à l'entrée en jeu (Limule.GameReady,
-- qui peut passer après InitPostEntity).
if Limule and Limule.Prefs and Limule.Prefs.OnChange then
    Limule.Prefs.OnChange("notify.legacy", "lbdh_limule3", function() timer.Simple(0, remettreNotifsV2) end)
else
    cvars.AddChangeCallback("limule_notify_legacy", function() timer.Simple(0, remettreNotifsV2) end, "lbdh_limule3")
end
if Limule and Limule.OnGameReady then
    Limule.OnGameReady(function() timer.Simple(0, remettreNotifsV2) end)
end

