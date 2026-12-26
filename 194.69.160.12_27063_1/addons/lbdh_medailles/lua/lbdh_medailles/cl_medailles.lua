-- oink.industries
-- lua source: addons/lbdh_medailles/lua/lbdh_medailles/cl_medailles.lua
--[[
    LBDH - Medailles : CLIENT (donnees + rendu)
    - enregistre chaque PNG comme emoji echat (pour l'affichage chat)
    - recoit la synchro des attributions (pour le tab + le menu)
    - expose l'API de dessin utilisee par le scoreboard

    10/11 : les fenetres (cl_mamedaille.lua, cl_medailles_menu.lua, cl_medailles_form.lua) sont refaites avec
    les composants de LimuleLib v3. Ce fichier porte ce qu'elles partagent (bas du fichier, « OUTILS DES
    FENETRES ») : controle de la lib, traduction explicite, notification, image d'une medaille dans une case,
    pastille de filtre. La pastille de secours du Tab (PNG absent) est dessinee par la lib quand elle est la.
    Plus aucun appel a LimuleLib (v2), plus de police creee ici.
]]

LBDH_Medailles.Awards = LBDH_Medailles.Awards or {}  -- [sid64] = { "id1", ... }
LBDH_Medailles.Mats   = LBDH_Medailles.Mats or {}    -- [id]   = IMaterial (cache)

--------------------------------------------------------------------------------
--                          MATERIAUX / EMOJIS ECHAT                           --
--------------------------------------------------------------------------------
function LBDH_Medailles.GetMaterial(id)
    -- On ne garde en cache QUE les materiaux valides : si le PNG n'etait pas encore
    -- monte (workshop en cours de montage au boot), on reessaye au lieu de figer
    -- l'erreur pour toute la session.
    local m = LBDH_Medailles.Mats[id]
    if m and not m:IsError() then return m end

    local entry = LBDH_Medailles.ById[id]
    if not entry then return nil end

    -- "mips" est INDISPENSABLE ici : les PNG sont dessines a 20-60 px. Sans
    -- mipmaps, le moteur echantillonne la texture pleine resolution -> scintillement
    -- et bouillie de pixels, ce qui se lit comme une "image compressee". Contrepartie :
    -- la texture est arrondie en puissance de 2, d'ou RealSize ci-dessous et des PNG
    -- deja en puissance de 2 (tools/normaliser_medailles.py).
    m = Material(LBDH_Medailles.MatPath(entry), "smooth mips")
    if not m:IsError() then
        LBDH_Medailles.Mats[id] = m
    end
    return m
end

-- Marqueur affiche par lbdh_medailles_debug : dit si le client a bien le lua
-- a jour (il reste en cache apres un push tant qu'on ne se reconnecte pas).
LBDH_Medailles.RenderVersion = "contenu-v2"

-- Taille REELLE du PNG. Avec "mips", GMod redimensionne la texture en puissance
-- de 2 et mat:Width()/Height() renvoient la taille de CETTE texture, pas celle du
-- fichier : un insigne de 111x132 devient une texture de 128x256 et se dessinait
-- a moitie de sa largeur (cotes "rognes"), une barrette 3.5:1 en 2:1. La taille du
-- fichier est dans $realwidth / $realheight (wiki "Material Parameters" ; le menu de
-- GMod calcule le ratio de ses fonds d'ecran de la meme facon).
local realSize = setmetatable({}, { __mode = "k" })   -- IMaterial -> { w, h }
function LBDH_Medailles.RealSize(mat)
    local c = realSize[mat]
    if c then return c[1], c[2] end
    local w, h = mat:GetInt("$realwidth"), mat:GetInt("$realheight")
    if not w or not h or w <= 0 or h <= 0 then
        w, h = mat:Width(), mat:Height()   -- materiau non issu d'un PNG : pas de $real*
    end
    realSize[mat] = { w, h }
    return w, h
end

-- Dimensions de dessin d'une medaille : le ratio du PNG est TOUJOURS respecte.
-- La hauteur `size` sert de reference (elle fixe la hauteur de ligne).
--   - ratio <= MaxAspect : hauteur = size, la largeur suit le ratio ;
--   - plus large (barrette, brassard) : la medaille est CONTENUE dans une case
--     de MaxAspect x size de large : largeur bornee, hauteur reduite d'autant.
-- L'ancien math.Clamp(ratio, 0.5, 3) forcait le ratio au lieu de le borner : il
-- ECRASAIT tout ce qui depassait 3:1 (brassard AFRIKA 6.8:1, barrettes 3.66:1)
-- et ETIRAIT les medailles pendantes plus fines que 1:2 (liste d'honneur 0.37:1).
-- Renvoie largeur ET hauteur : l'appelant doit dessiner avec les deux.
function LBDH_Medailles.FitSize(mat, size)
    local mw, mh = LBDH_Medailles.RealSize(mat)
    if not mw or not mh or mw <= 0 or mh <= 0 then return size, size end
    local ratio = mw / mh
    local maxAspect = LBDH_Medailles.Config.MaxAspect or 3
    if ratio <= maxAspect then
        return math.floor(size * ratio + 0.5), size
    end
    local w = size * maxAspect
    return math.floor(w + 0.5), math.max(1, math.floor(w / ratio + 0.5))
end

-- Idem mais CONTENU dans une boite (menu : les cartes ont une largeur fixe, une
-- banniere 1920x524 deborderait sur le texte voisin).
function LBDH_Medailles.FitBox(mat, boxW, boxH)
    local mw, mh = LBDH_Medailles.RealSize(mat)
    if not mw or not mh or mw <= 0 or mh <= 0 then return boxW, boxH end
    local s = math.min(boxW / mw, boxH / mh)
    return math.floor(mw * s + 0.5), math.floor(mh * s + 0.5)
end

-- Enregistre les medailles comme emojis echat : ":med_<id>:" -> Material.
-- echat les rend inline dans le chat ; l'injection ":med_x:" devant le pseudo
-- est faite cote serveur (rank_formats), le client n'a plus qu'a fournir l'image.
local function RegisterEmojis()
    if not (echat and echat.EmojiMaterials) then return false end
    for _, entry in ipairs(LBDH_Medailles.Catalog) do
        local mat = LBDH_Medailles.GetMaterial(entry.id)
        -- On n'enregistre QUE les materiaux valides : sinon on figerait un emoji
        -- "error" que echat garderait meme apres montage du PNG.
        if mat and not mat:IsError() then
            echat.EmojiMaterials[LBDH_Medailles.EmojiName(entry.id)] = mat
        end
    end
    return true
end

-- Detourne echat pour agrandir UNIQUEMENT les medailles (:med_*:), SANS casser
-- l'alignement : echat aligne les items en haut de ligne, donc un emoji plus grand
-- deborderait vers le bas. On passe par un petit panel dont l'EMPREINTE reste a la
-- hauteur du texte (la ligne ne grandit pas) mais qui DESSINE la medaille plus
-- grande et centree verticalement sur la ligne de texte.
local function DetourEmojiSize()
    local tbl = vgui.GetControlTable and vgui.GetControlTable("echat.richtext")
    if not tbl or not tbl.AppendEmoji then return false end
    if tbl.__lbdh_emoji_detour then return true end

    tbl.__lbdh_emoji_detour = true
    local orig = tbl.AppendEmoji
    function tbl:AppendEmoji(name)
        local prefix = LBDH_Medailles.Config.EmojiPrefix
        if isstring(name) and string.sub(name, 1, #prefix) == prefix then
            local emojies = echat.GetEmojiTable and echat:GetEmojiTable()
            local mat = emojies and emojies[name]
            if mat and not mat:IsError() and self.AppendPanel then
                local line = draw.GetFontHeight(self.font)
                local target = math.floor(line * (LBDH_Medailles.Config.ChatIconScale or 1))
                -- Une barrette plus large que MaxAspect revient MOINS haute que
                -- target : on dessine avec la hauteur renvoyee, sinon on la redeformerait.
                local drawW, drawH = LBDH_Medailles.FitSize(mat, target)

                local pnl = vgui.Create("DPanel")
                pnl:SetPaintBackground(false)
                pnl:SetSize(drawW + 2, line) -- empreinte = hauteur du texte -> ligne inchangee
                pnl.Paint = function(_, w, h)
                    surface.SetDrawColor(255, 255, 255, 255)
                    surface.SetMaterial(mat)
                    DisableClipping(true)
                    -- centre verticalement sur la ligne de texte (deborde symetriquement)
                    surface.DrawTexturedRect(1, (h - drawH) * 0.5, drawW, drawH)
                    DisableClipping(false)
                end
                self:AppendPanel(pnl)
                return
            end
        end
        return orig(self, name)
    end
    return true
end
LBDH_Medailles.RefreshChat = function() RegisterEmojis(); DetourEmojiSize() end

hook.Add("esclib_loaded", "lbdh_medailles_register_emojis", function()
    timer.Simple(1, LBDH_Medailles.RefreshChat)
end)

-- Annonce publique d'une decoration, une ligne par medaille :
--   [DÉCORATION] Pseudo reçoit une décoration : <image> Croix de fer, 1re classe
-- L'image passe par l'emoji echat de la medaille ; sans echat ou sans PNG monte,
-- la ligne reste lisible, seulement sans l'image.
local ANN_OR    = Color(210, 160, 50)
local ANN_BLANC = Color(239, 232, 216)
local ANN_GRIS  = Color(200, 195, 182)

local function TexteBrut(s)
    s = tostring(s or "")
    if echat and echat.EscapeParsed then
        local ok, r = pcall(echat.EscapeParsed, echat, s)
        if ok and isstring(r) then return r end
    end
    return s
end

net.Receive("lbdh_medailles_annonce", function()
    local nom = net.ReadString()
    local n = net.ReadUInt(8)
    for _ = 1, n do
        local id = net.ReadString()
        local emoji = ""
        local nomEmoji = LBDH_Medailles.EmojiName(id)
        if echat and echat.EmojiMaterials and echat.EmojiMaterials[nomEmoji] then
            emoji = ":" .. nomEmoji .. ": "
        end
        chat.AddText(
            ANN_OR, "[DÉCORATION] ",
            ANN_BLANC, TexteBrut(nom),
            ANN_GRIS, " reçoit une décoration : ",
            ANN_OR, emoji .. TexteBrut(LBDH_Medailles.LabelOf(id))
        )
    end
end)

-- Filet de securite + self-heal : re-enregistre quelques fois pour rattraper un
-- PNG monte tardivement (workshop) et poser le detour des qu'echat est pret.
hook.Add("InitPostEntity", "lbdh_medailles_register_emojis_late", function()
    local tries = 0
    timer.Create("lbdh_medailles_emoji_retry", 2, 12, function()
        tries = tries + 1
        LBDH_Medailles.RefreshChat()
        if tries >= 12 then timer.Remove("lbdh_medailles_emoji_retry") end
    end)
end)

--------------------------------------------------------------------------------
--                                 SYNCHRO                                     --
--------------------------------------------------------------------------------
net.Receive("lbdh_medailles_full", function()
    local count = net.ReadUInt(16)
    local tbl = {}
    for _ = 1, count do
        local sid = net.ReadString()
        local n = net.ReadUInt(8)
        local list = {}
        for _ = 1, n do table.insert(list, net.ReadString()) end
        tbl[sid] = list
    end
    LBDH_Medailles.Awards = tbl
    hook.Run("lbdh_medailles_changed")
end)

net.Receive("lbdh_medailles_update", function()
    local sid = net.ReadString()
    local n = net.ReadUInt(8)
    local list = {}
    for _ = 1, n do table.insert(list, net.ReadString()) end
    LBDH_Medailles.Awards[sid] = (#list > 0) and list or nil
    hook.Run("lbdh_medailles_changed")
end)

-- Catalogue custom : reconstruit le catalogue effectif + re-enregistre les emojis.
net.Receive("lbdh_medailles_catalog", function()
    local n = net.ReadUInt(8)
    local custom = {}
    for _ = 1, n do
        local id    = net.ReadString()
        local label = net.ReadString()
        local png   = net.ReadString()
        local cat   = net.ReadString()
        table.insert(custom, { id = id, label = label, png = png, cat = cat, custom = true })
    end
    LBDH_Medailles.Custom = custom
    LBDH_Medailles.RebuildCatalog()

    -- Purge le cache materiel des medailles disparues, puis (re)enregistre les emojis.
    for id in pairs(LBDH_Medailles.Mats) do
        if not LBDH_Medailles.IsValidId(id) then LBDH_Medailles.Mats[id] = nil end
    end
    LBDH_Medailles.RefreshChat()
    hook.Run("lbdh_medailles_changed")
end)

-- Journal des attributions (tableau de bord du menu). Envoye par le serveur a
-- l'ouverture du menu et apres chaque changement. Entree [1] = la plus recente.
LBDH_Medailles.LogEntries = LBDH_Medailles.LogEntries or {}

net.Receive("lbdh_medailles_log", function()
    local n = net.ReadUInt(8)
    local out = {}
    for _ = 1, n do
        local e = { t = net.ReadUInt(32), admin = net.ReadString(), target = net.ReadString(), add = {}, rem = {} }
        for _ = 1, net.ReadUInt(8) do table.insert(e.add, net.ReadString()) end
        for _ = 1, net.ReadUInt(8) do table.insert(e.rem, net.ReadString()) end
        out[#out + 1] = e
    end
    LBDH_Medailles.LogEntries = out
    hook.Run("lbdh_medailles_changed")
end)

-- Libelle lisible d'un id, meme si la medaille a disparu du catalogue depuis
-- (le journal doit rester lisible apres une suppression).
function LBDH_Medailles.LabelOf(id)
    local e = LBDH_Medailles.ById[id]
    return e and e.label or id
end

-- Envoi des ordres de catalogue au serveur (utilises par le menu).
function LBDH_Medailles.RequestAdd(id, label, png, cat)
    net.Start("lbdh_medailles_addcat")
        net.WriteString(id)
        net.WriteString(label)
        net.WriteString(png)
        net.WriteString(cat or "")
    net.SendToServer()
end

function LBDH_Medailles.RequestDelete(id)
    net.Start("lbdh_medailles_delcat")
        net.WriteString(id)
    net.SendToServer()
end

--------------------------------------------------------------------------------
--                                   API                                       --
--------------------------------------------------------------------------------
-- Liste des ids de medailles (valides) d'un joueur, dans l'ordre du catalogue.
function LBDH_Medailles.GetByPlayer(ply)
    if not IsValid(ply) then return {} end
    local sid = ply:SteamID64()
    if not sid then return {} end

    local raw = LBDH_Medailles.Awards[sid]
    if not istable(raw) then return {} end

    local out = {}
    for _, id in ipairs(raw) do
        if LBDH_Medailles.IsValidId(id) then table.insert(out, id) end
    end
    return out
end

-- Initiales (1-2 lettres) d'un libelle, pour le fallback quand le PNG manque.
-- La premiere lettre est prise entiere : « Étoile » commence par deux octets, en couper un donnait un carre.
local function Initials(label)
    label = label or "?"
    local s, n = "", 0
    for _, p in ipairs(string.Explode(" ", label)) do
        local lettre = string.match(p, "^[%z\1-\127\194-\244][\128-\191]*")
        if lettre then
            s = s .. string.upper(lettre)
            n = n + 1
        end
        if n >= 2 then break end
    end
    return s ~= "" and s or "?"
end

-- Pastille de secours : medaille attribuee mais PNG pas (encore) servi au client.
-- Meme logique que DrawCoin du scoreboard -> l'attribution reste visible avant
-- l'upload workshop, puis le vrai PNG prend le relais automatiquement.
-- Avec LimuleLib v3 : pastille aux couleurs du theme (lues au dessin), initiales en UI.Font(13) si la place
-- le permet, sinon l'icone « medal » seule (Tab v3 : 16 px). Sans la lib : un carre plein (lisere dore, centre
-- sombre) en surface.DrawRect, sans texte : ni draw.RoundedBox ni police du jeu.
local SECOURS_OR, SECOURS_FOND = Color(210, 160, 50), Color(45, 45, 55)

function LBDH_Medailles.DrawFallback(id, x, cy, size)
    local entry = LBDH_Medailles.ById[id]
    local label = entry and entry.label or id
    local y = cy - size / 2
    local r = size / 2

    local L = Limule
    local UI = L and L.Booted and not L.BootError and L.UI
    if UI and UI.RoundRect and UI.Font and UI.TextMid and UI.DrawIcon and UI.Mix and UI.S
        and UI.Colors and UI.Colors.Accent and UI.Colors.AccentText then
        local C = UI.Colors
        local px, py = math.Round(x), math.Round(y)
        if size >= UI.S(26) then
            UI.RoundRect(px, py, size, size, math.floor(r), C.Accent)
            UI.RoundRect(px + 1, py + 1, size - 2, size - 2, math.floor(r) - 1, UI.Mix(C.Surface1, C.Accent, 0.16))
            UI.TextMid(Initials(label), UI.Font(13, 700), px + r, cy, C.AccentText, TEXT_ALIGN_CENTER)
        else
            UI.DrawIcon("medal", px + r, cy, 14, C.AccentText)
        end
        return
    end

    local px, py = math.Round(x), math.Round(y)
    surface.SetDrawColor(SECOURS_OR)                          -- liseré doré
    surface.DrawRect(px, py, size, size)
    if size > 4 then
        surface.SetDrawColor(SECOURS_FOND)                    -- centre sombre
        surface.DrawRect(px + 2, py + 2, size - 4, size - 4)
    end
end

-- Largeur qu'occupera DrawRow, SANS dessiner. Les medailles n'etant plus carrees,
-- le scoreboard ne peut plus estimer la place avec #ids * (size + gap) : il s'en
-- sert pour clamper la rangee avant la colonne PING.
function LBDH_Medailles.RowWidth(ids, size, gap)
    size = size or LBDH_Medailles.Config.ScoreboardIconSize
    gap = gap or 4
    local used = 0
    for _, id in ipairs(ids) do
        local mat = LBDH_Medailles.GetMaterial(id)
        if mat and not mat:IsError() then
            used = used + LBDH_Medailles.FitSize(mat, size) + gap
        else
            used = used + size + gap
        end
    end
    return used
end

-- Dessine une rangee de medailles centree verticalement sur cy.
-- Renvoie la largeur totale occupee (0 si aucune) -> le scoreboard s'en sert
-- pour decaler le pseudo. Si le PNG manque, on dessine une pastille de secours
-- (au lieu de ne rien afficher).
function LBDH_Medailles.DrawRow(ids, x, cy, size, gap)
    size = size or LBDH_Medailles.Config.ScoreboardIconSize
    gap = gap or 4
    -- Largeur cumulee : chaque medaille a SA propre largeur (ratio du PNG), on ne
    -- peut plus se contenter de compter les icones.
    local used = 0

    for _, id in ipairs(ids) do
        local dx = x + used
        local mat = LBDH_Medailles.GetMaterial(id)
        if mat and not mat:IsError() then
            local w, h = LBDH_Medailles.FitSize(mat, size)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(mat)
            surface.DrawTexturedRect(dx, cy - h / 2, w, h)
            used = used + w + gap
        else
            LBDH_Medailles.DrawFallback(id, dx, cy, size)
            used = used + size + gap
        end
    end

    return used
end

--------------------------------------------------------------------------------
--                            OUTILS DES FENETRES                              --
--   Partages par « Ma médaille », le menu de la direction et son formulaire.  --
--------------------------------------------------------------------------------
-- Limule.UI complete, composants compris (l'or de lbdh_limule3 arrive apres le chargement : les couleurs
-- sont lues au dessin). nil = pas de fenetre, la commande repond dans le chat.
local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll" }
function LBDH_Medailles.UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.AccentText and UI.Colors.Veil and UI.RoundRect
        and UI.Font and UI.DrawIcon and UI.S and UI.Text and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Wrap
        and UI.Ellipsis and UI.Mix and UI.Alpha and UI.Anim and UI.Sound and UI.Confirm) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    return UI
end

-- La version anglaise (lbdh_langue) traduit les textes au moment ou ils sont dessines. Lui echappent, et
-- passent donc par ici : un texte coupe en lignes avant le dessin, le texte d'attente d'un champ (dessine
-- par le moteur), la fenetre d'UI.Confirm, une notification (coupee a la largeur de la pilule).
function LBDH_Medailles.Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

-- Retour d'action cote client : pilule Limule.Notify, sinon la ligne de chat d'avant.
-- genre : 1 info, 2 reussite, 3 avertissement, 4 erreur (ou le nom : "INFO", "SUCCESS", "WARN", "ERROR").
local GENRES = { "INFO", "SUCCESS", "WARN", "ERROR" }
function LBDH_Medailles.Dire(texte, genre)
    if not isstring(texte) or texte == "" then return end
    local L = Limule
    if L and L.Booted and not L.BootError and L.Notify and L.Notify.Show and L.NOTIFY then
        local nom = isnumber(genre) and GENRES[genre] or genre
        L.Notify.Show(LBDH_Medailles.Tr(texte), L.NOTIFY[nom] or L.NOTIFY.INFO, 8)
        return
    end
    chat.AddText(ANN_OR, "[MÉDAILLES] ", ANN_BLANC, texte)
end

-- Image contenue dans une case centree sur cx, cy (ratio du PNG respecte). Renvoie la largeur dessinee.
function LBDH_Medailles.DessinerMat(mat, cx, cy, boxW, boxH, alpha)
    local iw, ih = LBDH_Medailles.FitBox(mat, boxW, boxH)
    surface.SetDrawColor(255, 255, 255, alpha or 255)
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(math.Round(cx - iw / 2), math.Round(cy - ih / 2), iw, ih)
    return iw
end

-- La medaille id dans une case ; PNG pas (encore) livre : un carre du theme avec l'icone « medal ».
function LBDH_Medailles.DessinerDans(UI, id, cx, cy, boxW, boxH, alpha)
    local mat = LBDH_Medailles.GetMaterial(id)
    if mat and not mat:IsError() then
        return LBDH_Medailles.DessinerMat(mat, cx, cy, boxW, boxH, alpha)
    end
    local C = UI.Colors
    local c = math.min(boxW, boxH)
    UI.RoundRect(math.Round(cx - c / 2), math.Round(cy - c / 2), c, c, UI.S(6), C.Surface3)
    UI.DrawIcon("medal", cx, cy, c >= UI.S(30) and 18 or 14, UI.Alpha(C.Text3, alpha or 255))
    return c
end

-- UI.Wrap ne coupe jamais dans un mot : un mot plus large que la place (« Verwundetenabzeichen » dans une carte
-- du catalogue) debordait des deux cotes. Il est coupe ici en morceaux qui tiennent, avec un tiret ; la suite
-- du mot continue sur la ligne d'apres avec le reste du texte.
local function CouperMots(UI, texte, police, largeur)
    return (string.gsub(texte, "%S+", function(mot)
        if UI.TextW(mot, police) <= largeur then return nil end
        local morceaux, courant = {}, ""
        for car in string.gmatch(mot, "[%z\1-\127\194-\244][\128-\191]*") do
            if courant ~= "" and UI.TextW(courant .. car .. "-", police) > largeur then
                morceaux[#morceaux + 1] = courant .. "-"
                courant = car
            else
                courant = courant .. car
            end
        end
        morceaux[#morceaux + 1] = courant
        return table.concat(morceaux, " ")
    end))
end

-- Texte coupe en n lignes au plus. S'il en reste, la derniere ligne finit par « … ».
-- Renvoie les lignes (a ne pas modifier : elles sont gardees en cache), puis true si le texte n'est pas
-- entier : l'appelant met alors le libelle complet en info-bulle (pnl.LimuleTip).
local lignesCache, lignesN = {}, 0
function LBDH_Medailles.Lignes(UI, texte, police, largeur, n)
    texte = tostring(texte or "")
    local cle = police .. "\1" .. largeur .. "\1" .. n .. "\1" .. texte
    local deja = lignesCache[cle]
    if deja then return deja[1], deja[2] end

    local lignes = UI.Wrap(CouperMots(UI, texte, police, largeur), police, largeur)
    local out = {}
    for i = 1, math.min(#lignes, n) do out[i] = lignes[i] end
    local coupe = #lignes > n
    if coupe then
        out[n] = UI.Ellipsis(lignes[n] .. " " .. lignes[n + 1], police, largeur)
    end

    if lignesN >= 400 then lignesCache, lignesN = {}, 0 end
    lignesCache[cle] = { out, coupe }
    lignesN = lignesN + 1
    return out, coupe
end

-- Pastille de filtre ou d'onglet : un LimuleUIButton plein (accent) quand actif() est vrai, gris sinon.
-- Le libelle est traduit ici : avec son compteur « (12) », la version anglaise ne le reconnaitrait pas.
function LBDH_Medailles.Pastille(UI, parent, libelle, compte, actif, clic)
    local b = vgui.Create("LimuleUIButton", parent)
    b:SetLabel(LBDH_Medailles.Tr(libelle) .. (compte and (" (" .. compte .. ")") or ""))
    b:SetTall(UI.S(32))
    b.noClickSound = true
    local peindre = b.Paint
    b.Paint = function(s, w, h)
        s.variant = actif() and "primary" or "secondary"
        return peindre(s, w, h)
    end
    b.DoClick = function()
        if actif() then return end
        UI.Sound("tab")
        clic()
    end
    return b
end

-- Diagnostic client : "lbdh_medailles_debug" dans la console.
concommand.Add("lbdh_medailles_debug", function()
    -- Quel lua le client a-t-il REELLEMENT charge ? (cache client apres un push)
    print("[Medailles] rendu tab   : " .. tostring(LBDHScoreboard and LBDHScoreboard.MedalLayout or "INCONNU (ancien lua en cache)"))
    print("[Medailles] rendu medailles : " .. tostring(LBDH_Medailles.RenderVersion or "ANCIEN (etire/ecrase)") ..
          "  MaxAspect: " .. tostring(LBDH_Medailles.Config.MaxAspect))
    print("[Medailles] chat scale  : " .. tostring(LBDH_Medailles.Config.ChatIconScale) ..
          "  tab size: " .. tostring(LBDH_Medailles.Config.ScoreboardIconSize))
    print("[Medailles] catalogue: " .. #LBDH_Medailles.Catalog .. " medaille(s)")
    print("[Medailles] attributions synchronisees:")
    if table.IsEmpty(LBDH_Medailles.Awards) then
        print("  (aucune)")
    else
        for sid, list in pairs(LBDH_Medailles.Awards) do
            print("  " .. sid .. " -> " .. table.concat(list, ", "))
        end
    end
    print("[Medailles] etat des PNG (client):")
    print("  fichier ABSENT  = pas livre au client (workshop/FastDL)")
    print("  fichier PRESENT + mat ERR = cache moteur : redemarre GMod completement")
    for _, e in ipairs(LBDH_Medailles.Catalog) do
        local path = "materials/" .. LBDH_Medailles.MatPath(e)
        local onDisk = file.Exists(path, "GAME")
        local mat = LBDH_Medailles.GetMaterial(e.id)
        local matOk = mat and not mat:IsError()
        -- png = taille du fichier (celle qui sert au ratio), tex = texture en
        -- puissance de 2 creee par GMod. png different de tex = PNG pas passe dans
        -- tools/normaliser_medailles.py (pack Workshop pas a jour chez ce client).
        local sz = ""
        if matOk then
            local rw, rh = LBDH_Medailles.RealSize(mat)
            sz = string.format("png %dx%d tex %dx%d", rw, rh, mat:Width(), mat:Height())
        end
        print(string.format("  %-22s fichier:%-8s mat:%-4s %-26s (%s)",
            e.id, onDisk and "PRESENT" or "ABSENT", matOk and "OK" or "ERR", sz, path))
    end
end)

-- Force le rechargement des materiaux SANS lua_run_cl (bloque par sv_allowcslua).
-- A utiliser quand un PNG vient d'etre livre mais reste en cache "error" moteur.
concommand.Add("lbdh_medailles_reload", function()
    table.Empty(LBDH_Medailles.Mats)
    table.Empty(realSize)   -- un PNG remplace peut changer de taille
    for _, e in ipairs(LBDH_Medailles.Catalog) do
        local base = string.gsub(e.png, "%.png$", "")
        RunConsoleCommand("mat_reloadmaterial", LBDH_Medailles.Config.MatFolder .. "/" .. base)
    end

    timer.Simple(0.4, function()
        table.Empty(LBDH_Medailles.Mats)
        table.Empty(realSize)
        LBDH_Medailles.RefreshChat()
        print("[Medailles] rechargement force. Nouvel etat :")
        for _, e in ipairs(LBDH_Medailles.Catalog) do
            local path = "materials/" .. LBDH_Medailles.MatPath(e)
            local onDisk = file.Exists(path, "GAME")
            local mat = LBDH_Medailles.GetMaterial(e.id)
            local matOk = mat and not mat:IsError()
            local sz = ""
            if matOk then
                local rw, rh = LBDH_Medailles.RealSize(mat)
                sz = string.format(" png %dx%d tex %dx%d", rw, rh, mat:Width(), mat:Height())
            end
            print(string.format("  %-22s fichier:%-8s mat:%-4s%s",
                e.id, onDisk and "PRESENT" or "ABSENT", matOk and "OK" or "ERR", sz))
        end
    end)
end)

