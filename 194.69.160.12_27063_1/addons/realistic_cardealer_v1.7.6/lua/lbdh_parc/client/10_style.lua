-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/client/10_style.lua
--[[----------------------------------------------------------------------------
    LBDH : raccourcis du parc automobile (menu du concessionnaire et outil du staff) sur LimuleLib v3.

    Refait le 11/11 (« les menus doivent être refaits avec les composants de la lib v3 ») : plus de polices
    créées ici, plus de palette recopiée, plus de maillages, de flou ni de dégradés GMod, plus de bulles maison.
      - P.UI() : Limule.UI si la lib et ses composants sont prêts, sinon nil (les menus préviennent alors dans
        le chat) ;
      - tailles en UI.S, polices en UI.Font (13, 14, 20, 24 seulement), couleurs lues dans UI.Colors au moment
        de dessiner, icônes Phosphor par UI.DrawIcon (14, 16 ou 18) ;
      - sons : UI.Sound de la lib (préférences du joueur), et les sons du parc choisis le 29/10 (sound/lbdh/parc,
        sinon ceux de l'armoire) enregistrés dans son catalogue par UI.RegisterSound ;
      - messages : P.Notifier passe par Limule.Notify (pilules de la lib, en haut à droite).
    Restent ici, inchangées : les familles de postes et les raisons lisibles (« Réservé à l'arme blindée »).
------------------------------------------------------------------------------]]

RCD.Parc = RCD.Parc or {}
local P = RCD.Parc

-- Composants de la lib dont les deux menus ont besoin.
local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll", "LimuleUISurface",
    "LimuleUIGrid", "LimuleUISlider", "LimuleUIText", "LimuleUINumber" }

-- Limule.UI complète, ou nil (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
function P.UI()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.RoundRect and UI.Font and UI.DrawIcon and UI.S
        and UI.Text and UI.TextMid and UI.TextW and UI.Ellipsis and UI.Wrap and UI.LineH and UI.Mix and UI.Alpha
        and UI.Pill and UI.Sound and UI.HGradient) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    return UI
end

-- Partage entre les fichiers d'un menu (le parc : P.I, la gestion : P.IG ; 11/11, découpage en fichiers de moins de
-- 48 Ko). I.Nom = fonction posée une fois au chargement ; l'état qui change (menu ouvert…) passe par I.Lier, qui
-- tient à jour la variable locale de chaque fichier, et I.Poser, qui la change partout.
function P.Partage()
    local I = { liens = {} }
    function I.Lier(nom, poser)
        local t = I.liens[nom] or {}
        I.liens[nom] = t
        t[#t + 1] = poser
        if I[nom] ~= nil then poser(I[nom]) end
    end
    function I.Poser(nom, v)
        I[nom] = v
        for _, poser in ipairs(I.liens[nom] or {}) do poser(v) end
    end
    return I
end

-- Taille pensée pour 1080p (UI.S de la lib, réglage d'échelle du joueur compris).
function P.S(v)
    local UI = Limule and Limule.UI
    if UI and UI.S then return UI.S(v) end
    return math.max(1, math.Round(v * math.max(ScrH() / 1080, 0.8)))
end

-- Sans la lib : le joueur est prévenu dans le chat (aucun menu ne s'ouvre à moitié).
function P.SansLib()
    chat.AddText(Color(210, 160, 50), "[Parc] ", color_white, "Interface indisponible : LimuleLib v3 n'est pas chargée.")
end

-- Ce que le jeu affiche d'un texte que le moteur dessine lui-même (texte d'attente d'un champ) : la version
-- anglaise (lbdh_langue) ne le voit pas passer, il est traduit ici.
function P.Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

--------------------------------------------------------------------------------
-- Icônes Phosphor (noms du parc -> noms de la lib)
--------------------------------------------------------------------------------
P.PHOSPHOR = {
    antenne = "broadcast", bache = "tent", bidon = "gas-can", blindage = "shield", cadenas = "lock", caisse = "package",
    chevron_d = "caret-right", chevron_g = "caret-left", cle = "key", coche = "check", corbeille = "trash", croix = "x",
    drapeau = "flag", equipage = "users-three", etoile = "star", garage = "garage", info = "info", interdit = "prohibit",
    lettre = "text-t", moteur = "engine", oeil = "eye", outil = "wrench", pinceau = "paint-brush", porte = "door",
    retour = "arrow-left", roue = "tire", trappe = "door-open", viseur = "crosshair", vitesse = "gauge", vitre = "frame-corners",
    plus = "plus", souris = "mouse", haut = "arrow-up", bas = "arrow-down", deplacer = "arrows-out-cardinal",
    pnj = "user", sortie = "sign-out", engrenage = "gear",
}
function P.Ph(nom) return P.PHOSPHOR[nom] or nom end

-- Icône centrée sur (cx, cy) ; taille 14, 16 ou 18 (mesurées en jeu)
function P.Icone(nom, cx, cy, taille, col)
    local UI = Limule.UI
    UI.DrawIcon(P.Ph(nom), math.Round(cx), math.Round(cy), taille or 16, col or UI.Colors.Text, "bold")
end

--------------------------------------------------------------------------------
-- Sons : ceux de la lib, plus les gestes du parc (sound/lbdh/parc, MS1 ; ses choix du 29/10 : page carnet,
-- pièce housse, retour clés, enregistrer tampon, sortie du véhicule), sinon ceux de l'armoire, sinon la lib.
--------------------------------------------------------------------------------
local LIB = { clic = "click", ouvrir = "open", fermer = "close", survol = "hover" }
local GESTES = { page = "page", piece = "pick", retour = "remove", enregistrer = "success", tenue = "success" }
local enregistres = {}
local function Geste(nom)
    local deja = enregistres[nom]
    if deja ~= nil then return deja end
    local UI = Limule.UI
    local chemin
    for _, dossier in ipairs({ "lbdh/parc/", "lbdh/armoire/" }) do
        if file.Exists("sound/" .. dossier .. nom .. ".wav", "GAME") then chemin = dossier .. nom .. ".wav" break end
    end
    local son = GESTES[nom] or "click"
    if chemin and UI.RegisterSound then
        son = "lbdh_parc." .. nom
        -- libellé des préférences de la lib (Tous les sons), dans les deux langues du serveur
        UI.RegisterSound(son, { chemin }, nil, { label = { fr = "Parc automobile : " .. nom, en = "Motor pool: " .. nom } })
    end
    enregistres[nom] = son
    return son
end
function P.Son(nom)
    local UI = P.UI()
    if not UI then return end
    UI.Sound(LIB[nom] or Geste(nom))
end

--------------------------------------------------------------------------------
-- Messages : pilules de la lib (Limule.Notify), type deviné d'après le texte (refus en erreur, réussite en vert)
--------------------------------------------------------------------------------
local REFUS = { "Plafond", "Réservé", "Indisponible", "Trop loin", "invalide", "Pas de ", "Rien à", "Impossible",
    "trop complexe", "Clique d'abord", "Déjà" }
local REUSSITES = { "prévenu", "ajouté", "enregistré", "libérée" }
function P.TypeMessage(msg)
    local N = Limule and Limule.NOTIFY
    if not N then return nil end
    for _, m in ipairs(REFUS) do if string.find(msg, m, 1, true) then return N.ERROR end end
    for _, m in ipairs(REUSSITES) do if string.find(msg, m, 1, true) then return N.SUCCESS end end
    return N.INFO
end
function P.Notifier(msg, duree, type)
    msg = tostring(msg or "")
    if msg == "" then return end
    local L = Limule
    if L and L.Booted and not L.BootError and L.Notify and L.Notify.Show then
        L.Notify.Show(msg, type or P.TypeMessage(msg), tonumber(duree))
        return
    end
    notification.AddLegacy(msg, NOTIFY_GENERIC, tonumber(duree) or 5)
end

--------------------------------------------------------------------------------
-- Dessin
--------------------------------------------------------------------------------
-- Cadre bordé (bord de 1 px, fond dedans), comme UI.Box mais rayon choisi
function P.Cadre(x, y, w, h, r, fond, bord)
    local UI = Limule.UI
    if w <= 0 or h <= 0 then return end
    if bord then
        UI.RoundRect(x, y, w, h, r, bord)
        UI.RoundRect(x + 1, y + 1, w - 2, h - 2, math.max(r - 1, 0), fond)
    else
        UI.RoundRect(x, y, w, h, r, fond)
    end
end

-- Disque plein centré sur (cx, cy)
function P.Disque(cx, cy, r, col)
    Limule.UI.RoundRect(cx - r, cy - r, r * 2, r * 2, r, col)
end

-- Trait lissé d'épaisseur e (coordonnées écran) : un quadrilatère tourné, texturé par le cercle de la lib pris
-- sur sa colonne du milieu (bords adoucis dans l'épaisseur). Sert au seul segment oblique des fils des repères
-- posés sur le véhicule : la lib n'a pas de trait tourné (le segment droit est un UI.RoundRect).
local matCercle
local quad = { { x = 0, y = 0, u = 0.5, v = 0 }, { x = 0, y = 0, u = 0.5, v = 0 }, { x = 0, y = 0, u = 0.5, v = 1 }, { x = 0, y = 0, u = 0.5, v = 1 } }
function P.Trait(x1, y1, x2, y2, e, col)
    local dx, dy = x2 - x1, y2 - y1
    local l = math.sqrt(dx * dx + dy * dy)
    if l < 0.5 then return end
    if matCercle == nil then
        matCercle = Material("limule/circle.png", "smooth mips")
        if not matCercle or matCercle:IsError() then matCercle = false end
    end
    local h = (e + 2) / 2 -- un pixel de frange de chaque côté
    local nx, ny = -dy / l * h, dx / l * h
    quad[1].x, quad[1].y = x1 + nx, y1 + ny
    quad[2].x, quad[2].y = x2 + nx, y2 + ny
    quad[3].x, quad[3].y = x2 - nx, y2 - ny
    quad[4].x, quad[4].y = x1 - nx, y1 - ny
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    if matCercle then surface.SetMaterial(matCercle) else draw.NoTexture() end
    surface.DrawPoly(quad)
end

-- Bouton rond de fermeture (Surface2, Surface3 au survol, croix au centre) : LimuleUIIconButton de la lib
function P.BoutonFermer(parent, x, y, taille, clic)
    local UI = Limule.UI
    local b = vgui.Create("LimuleUIIconButton", parent)
    b:SetPos(x, y)
    b:SetSize(taille, taille)
    b:SetIcon("x", 18, "bold")
    b.noBg = true
    b.noClickSound = true
    local peindre = b.Paint
    b.Paint = function(s, w, h)
        local C = UI.Colors
        UI.RoundRect(0, 0, w, h, math.floor(h / 2), s:IsHovered() and C.Surface3 or C.Surface2)
        return peindre(s, w, h)
    end
    b.DoClick = clic
    return b
end

-- Paragraphe d'aide (LimuleUIText de la lib) posé en (x, y), largeur w ; rend le bas du paragraphe
function P.Paragraphe(parent, x, y, w, texte, col)
    local UI = Limule.UI
    local t = vgui.Create("LimuleUIText", parent)
    t:SetPos(x, y)
    t:SetWide(w)
    t:SetFontSpec(13, 500)
    t:SetText(texte)
    if col then t:SetColor(col) end
    -- hauteur tout de suite (la mise en page suivante viendrait trop tard pour placer ce qui suit)
    local lignes = UI.Wrap(texte, t:Font(), w)
    t:SetTall(math.max(#lignes, 1) * (UI.LineH(t:Font()) + UI.S(3)) - UI.S(3))
    t.noSeparator = true
    return y + t:GetTall()
end

--------------------------------------------------------------------------------
-- Familles de postes, d'après les noms des jobs (✪ US, ✠ ALL, « · Armored », « · Panzer »…) :
-- raisons lisibles pour les joueurs (« Réservé à l'arme blindée ») et cases par famille dans l'outil du staff.
--------------------------------------------------------------------------------
P.Familles = {
    { nom = "Arme blindée US", motif = "· Armored", dit = "l'arme blindée" },
    { nom = "Panzer ALL", motif = "· Panzer", dit = "l'arme blindée" },
    { nom = "Aviation US", motif = "· USAAF", dit = "l'aviation" },
    { nom = "Luftwaffe ALL", motif = "· Luftwaffe", dit = "l'aviation" },
    { nom = "DCA", motifs = { "Anti-Air", "Flakartillerist", "Brevet DCA" }, dit = "la DCA" },
    { nom = "Artillerie US", motif = "Artillery", dit = "l'artillerie" },
    { nom = "Artillerie ALL", motif = "Artillerie", dit = "l'artillerie" },
    { nom = "Police militaire US", motif = "Military Police", dit = "la police militaire" },
    { nom = "Feldgendarmerie ALL", motif = "Feldgendarmerie", dit = "la police militaire" },
    { nom = "Génie US", motif = "Engineer", dit = "le génie" },
    { nom = "Génie ALL", motif = "Pionnier", dit = "le génie" },
    { nom = "Santé US", motifs = { "Medic", "Doctor", "Litter Bearer" }, dit = "le service de santé" },
    { nom = "Santé ALL", motifs = { "Kranken", "Doktor" }, dit = "le service de santé" },
    { nom = "Spécialités US", motif = "Specialite US", dit = "les spécialistes" },
    { nom = "Spécialités ALL", motif = "Specialite ALL", dit = "les spécialistes" },
    { nom = "Infanterie US", motif = "✪", dit = "l'infanterie" },
    { nom = "Infanterie ALL", motif = "✠", dit = "l'infanterie" },
    { nom = "Autres", dit = "certains postes" },
}
function P.Famille(job)
    job = tostring(job or "")
    for _, f in ipairs(P.Familles) do
        for _, m in ipairs(f.motifs or { f.motif }) do
            if m and string.find(job, m, 1, true) then return f end
        end
    end
    return P.Familles[#P.Familles]
end
-- Nom d'un job sans le symbole du camp ni le niveau
-- (pas de classe [✪✠] : un motif Lua lit octet par octet, ces symboles en font 3)
function P.NomPoste(job)
    local s = tostring(job or "")
    for _, pre in ipairs({ "✪", "✠" }) do if string.sub(s, 1, #pre) == pre then s = string.sub(s, #pre + 1) end end
    return (string.gsub(string.Trim(s), "%s*·%s*Niveau%s*[%d%-]+$", ""))
end
-- « Réservé à l'arme blindée », « Réservé à la DCA et à l'artillerie », sinon le premier poste
function P.RaisonPostes(postes)
    local dits, vus = {}, {}
    for _, j in ipairs(postes) do
        local d = P.Famille(j).dit
        if not vus[d] then vus[d] = true dits[#dits + 1] = d end
    end
    if #dits == 1 and dits[1] ~= "certains postes" then return "Réservé à " .. dits[1] end
    if #dits == 2 and not vus["certains postes"] then return "Réservé à " .. dits[1] .. " et à " .. dits[2] end
    if #postes == 1 then return "Réservé : " .. P.NomPoste(postes[1]) end
    return "Réservé à d'autres postes"
end

