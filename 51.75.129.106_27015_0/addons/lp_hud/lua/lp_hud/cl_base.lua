-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_base.lua
--[[-------------------------------------------------------------------------
    LP HUD : base client — échelle, polices, couleurs, dessin, texte.
    Formes : draw.RoundedBox uniquement (coins lissés fournis par le jeu).
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local floor, max, min = math.floor, math.max, math.min

---------------------------------------------------------------- échelle
local echelle = 1
local function calculer() echelle = max(0.6, ScrH() / 1080 * (cfg.Echelle or 1)) end
calculer()
function H.S(v) return floor(v * echelle + 0.5) end

---------------------------------------------------------------- polices
local defs = {}
local function creer(nom)
    local d = defs[nom]
    surface.CreateFont("LPHud." .. nom, {
        font = cfg.Polices[d[1]] or "Roboto", size = H.S(d[2]), weight = d[1], extended = true, antialias = true,
    })
end
-- H.Police("Valeur", 700, 14) → "LPHud.Valeur" (recréée au changement de résolution)
function H.Police(nom, poids, taille)
    defs[nom] = { poids, taille }
    creer(nom)
    return "LPHud." .. nom
end

local icones = {}
local function policeIcone(taille)
    taille = max(6, floor(taille + 0.5))
    if not icones[taille] then
        surface.CreateFont("LPHud.Ico" .. taille, { font = cfg.PoliceIcones, size = taille, weight = 400, extended = true, antialias = true })
        icones[taille] = "LPHud.Ico" .. taille
    end
    return icones[taille]
end

hook.Add("OnScreenSizeChanged", "LPHud.Echelle", function()
    calculer()
    for nom in pairs(defs) do creer(nom) end
    hook.Run("LPHud_Echelle")
end)

---------------------------------------------------------------- couleurs
local col = Color(255, 255, 255, 255)
-- couleur temporaire (ne pas la garder : réutilisée à chaque appel)
function H.Col(c, a)
    col.r, col.g, col.b, col.a = c[1], c[2], c[3], a or 255
    return col
end
function H.Melange(a, b, t)
    return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t }
end

---------------------------------------------------------------- formes
function H.Boite(x, y, w, h, r, c, a)
    if w <= 0 or h <= 0 then return end
    draw.RoundedBox(min(floor(r + 0.5), floor(w / 2), floor(h / 2)), floor(x + 0.5), floor(y + 0.5), floor(w + 0.5), floor(h + 0.5), H.Col(c, a))
end
-- boîte opaque avec contour 1 px : contour dessous, fond 1 px en retrait
function H.BoiteBord(x, y, w, h, r, fond, bord, a)
    H.Boite(x, y, w, h, r, bord, a)
    H.Boite(x + 1, y + 1, w - 2, h - 2, max(0, r - 1), fond, a)
end
function H.Rond(cx, cy, rayon, c, a)
    local d = max(2, floor(rayon * 2 + 0.5))
    H.Boite(cx - d / 2, cy - d / 2, d, d, d / 2, c, a)
end
function H.Rect(x, y, w, h, c, a)
    surface.SetDrawColor(c[1], c[2], c[3], a or 255)
    surface.DrawRect(floor(x + 0.5), floor(y + 0.5), floor(w + 0.5), floor(h + 0.5))
end

-- découpe (stencil) : seul l'intérieur du polygone est dessinable jusqu'à H.FinMasque()
local poly = {}
local function polyArrondi(x, y, w, h, r)
    local n = 0
    local seg = max(3, min(12, math.ceil(r / 2)))
    local pi = math.pi
    local coins = { { x + w - r, y + r, -pi / 2 }, { x + w - r, y + h - r, 0 }, { x + r, y + h - r, pi / 2 }, { x + r, y + r, pi } }
    for c = 1, 4 do
        local cx, cy, a0 = coins[c][1], coins[c][2], coins[c][3]
        for i = 0, seg do
            local a = a0 + (pi / 2) * (i / seg)
            n = n + 1
            local v = poly[n] or {}
            v.x, v.y = cx + math.cos(a) * r, cy + math.sin(a) * r
            poly[n] = v
        end
    end
    for i = n + 1, #poly do poly[i] = nil end
    return poly
end
function H.Masque(x, y, w, h, r)
    r = min(r, w / 2, h / 2)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.OverrideColorWriteEnable(true, false)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawPoly(polyArrondi(x, y, w, h, r))
    render.OverrideColorWriteEnable(false, false)
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
end
function H.FinMasque() render.SetStencilEnable(false) end

---------------------------------------------------------------- texte
function H.Largeur(t, police) surface.SetFont(police) return (surface.GetTextSize(t)) end
function H.Hauteur(police) surface.SetFont(police) local _, h = surface.GetTextSize("Ag") return h end

-- aligne : nil = gauche, 1 = centre, 2 = droite. Renvoie la largeur.
function H.Texte(t, police, x, y, c, a, aligne)
    surface.SetFont(police)
    local w = surface.GetTextSize(t)
    if (a or 255) <= 0 then return w end
    local px = aligne == 1 and (x - w / 2) or (aligne == 2 and (x - w) or x)
    surface.SetTextColor(c[1], c[2], c[3], a or 255)
    surface.SetTextPos(floor(px + 0.5), floor(y + 0.5))
    surface.DrawText(t)
    return w
end

local UTF8 = "[%z\1-\127\194-\244][\128-\191]*"
function H.Couper(t, police, maxW)
    surface.SetFont(police)
    if surface.GetTextSize(t) <= maxW then return t end
    local car = {}
    for ch in string.gmatch(t, UTF8) do car[#car + 1] = ch end
    for n = #car - 1, 0, -1 do
        local s = table.concat(car, "", 1, n) .. "…"
        if surface.GetTextSize(s) <= maxW then return s end
    end
    return "…"
end

-- découpe en lignes (au plus maxLignes, la dernière terminée par « … »)
function H.Lignes(t, police, maxW, maxLignes)
    local out, cur = {}, ""
    surface.SetFont(police)
    for mot in string.gmatch(tostring(t or ""), "%S+") do
        local essai = cur == "" and mot or (cur .. " " .. mot)
        if surface.GetTextSize(essai) <= maxW or cur == "" then cur = essai
        else out[#out + 1] = cur cur = mot end
    end
    if cur ~= "" then out[#out + 1] = cur end
    if maxLignes and #out > maxLignes then
        local reste = table.concat(out, " ", maxLignes)
        for i = #out, maxLignes, -1 do out[i] = nil end
        out[maxLignes] = H.Couper(reste, police, maxW)
    end
    for i, l in ipairs(out) do out[i] = H.Couper(l, police, maxW) end
    return out
end

---------------------------------------------------------------- icônes (police LP Icones : Lucide, licence ISC)
local GLYPHES = {
    heart = 57586, armor = 57688, hunger = 58102, job = 57442, money = 57426, mic = 57624,
    clock = 57479, users = 57764, siren = 58095, warning = 57747, lock = 57611, check = 57452,
    cross = 57778, info = 57593, search = 57681, box = 57641, bag = 57691, file = 57548,
    chat = 57622, target = 57516, cube = 57441, left = 57454, right = 57455, user = 57759, bell = 57433,
    unlock = 57612, card = 58903, arrow = 57417, back = 58017, freeze = 57701, mute = 57772, camera = 57444,
    shirt = 57802, admin = 58813, hand = 58808, eye = 57530, plus = 57661, timer = 57824, health = 58222,
    police = 57855, wallet = 57860,
    star = 57718, bot = 57787, pin = 57945, skull = 57889, micoff = 57625, notes = 58774, copy = 57502,
    chevronbas = 57453, chevronhaut = 57456, meteo = 57878, settings = 57684,
}
local car = {}
for k, v in pairs(GLYPHES) do car[k] = utf8.char(v) end

-- icône centrée sur (cx, cy)
function H.AIcone(nom) return car[nom] ~= nil end
function H.Icone(nom, cx, cy, taille, c, a)
    local g = car[nom]
    if not g then return end
    local p = policeIcone(taille)
    surface.SetFont(p)
    local w, h = surface.GetTextSize(g)
    surface.SetTextColor(c[1], c[2], c[3], a or 255)
    surface.SetTextPos(floor(cx - w / 2 + 0.5), floor(cy - h / 2 + 0.5))
    surface.DrawText(g)
end

---------------------------------------------------------------- argent
function H.Argent(n, signe)
    n = floor(tonumber(n) or 0)
    local s = tostring(math.abs(n))
    s = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
    s = string.Trim(s) .. " €"
    if n < 0 then return "-" .. s end
    if signe then return "+" .. s end
    return s
end

function H.Lisser(cur, cible, vitesse) return Lerp(min(1, FrameTime() * (vitesse or 8)), cur, cible) end

function H.DV(ply, cle, defaut)
    if ply.getDarkRPVar then
        local v = ply:getDarkRPVar(cle)
        if v ~= nil then return v end
    end
    return defaut
end

---------------------------------------------------------------- temps de jeu (UTime si installé, sinon suivi du serveur)
function H.TempsJeu(ply)
    if ply.GetUTimeTotalTime then return ply:GetUTimeTotalTime() end
    return ply:GetNWFloat("LPHud.TempsBase", 0) + math.max(0, CurTime() - ply:GetNWFloat("LPHud.Arrivee", CurTime()))
end
function H.Duree(s)
    s = math.floor(s or 0)
    return math.floor(s / 3600) .. " h " .. string.format("%02d", math.floor((s % 3600) / 60))
end

-- nom affiché d'un joueur (lp_reconnaissance : « Inconnu #1042 » tant qu'il ne s'est pas présenté)
-- Filtre commun au TAB, à la carte et au panneau staff.
function H.JoueurVisible(p)
    if not IsValid(p) or not p:IsPlayer() then return false end
    local id = p:UserID()
    -- Un SteamID BOT peut être fourni même si IsBot() renvoie false.
    -- Ne jamais réutiliser le marquage d'une connexion précédente.
    if id > 0 and p:GetNWInt("LPHud.BotTestID", -1) == id then return true end
    if p:SteamID() == "BOT" then return false end
    return id <= 0 or p:GetNWInt("LPHud.BotMasqueID", -1) ~= id
end

-- Les emplacements des joueurs ne sont pas forcément contigus.
function H.JoueursVisibles()
    local liste = {}
    for slot = 1, game.MaxPlayers() do
        local p = Entity(slot)
        if H.JoueurVisible(p) then liste[#liste + 1] = p end
    end
    return liste
end

concommand.Add("lp_tab_diag", function()
    local humains, dormants, caches = 0, 0, 0
    local liste = H.JoueursVisibles()
    for _, p in ipairs(liste) do
        if not p:IsBot() then
            humains = humains + 1
            if p:IsDormant() then dormants = dormants + 1 end
            if p:GetNoDraw() then caches = caches + 1 end
        end
    end
    print(("[LP TAB] Humains serveur %d, client %d, dont dormants %d et NoDraw %d. Lignes TAB %d.")
        :format(GetGlobalInt("LPHud.Humains", -1), humains, dormants, caches, #liste))
end)

function H.NomVisible(ply)
    if LPConn and LPConn.Nom then return LPConn.Nom(ply) end
    return IsValid(ply) and ply:Nick() or ""
end


---------------------------------------------------------------- 2.3.11 (14/11) : file des bandeaux en haut au centre
-- Chaque addon qui affiche un bandeau en haut au centre demande sa position à chaque image :
--   local y = LPHud.HautY("mon_id", hauteur, priorite)
-- Les bandeaux de priorité plus petite (plus importants) sont au-dessus ; les autres se décalent en dessous,
-- sans jamais se recouvrir. Positions calculées avec l'image précédente (aucun ordre de dessin à respecter).
-- Priorités : 10 redémarrage · 20 Vigipirate · 30 mairie · 40 vendeur d'armes · 50 activités (livraison, course, bus…).
H.HautPile = H.HautPile or {}
local ECART = 8
function H.HautY(id, hauteur, priorite)
    local f = FrameNumber()
    local y = H.S(14)
    local pile = H.HautPile
    for k, e in pairs(pile) do
        if k ~= id and f - e.f <= 2 and e.h > 0 and (e.p < priorite or (e.p == priorite and k < id)) then
            y = y + e.h + H.S(ECART)
        end
    end
    local D = H.Disposition
    if D and D.Deplace(id) then hauteur = 0
    elseif D and hauteur then hauteur = hauteur * D.Taille(id) end
    if hauteur and hauteur > 0 then pile[id] = { h = hauteur, p = priorite, f = f } else pile[id] = nil end
    return y
end

-- 2.3.12 : file commune en bas au centre, au-dessus de la capsule (et de la barre d'objets : LPHud.DecalageAlerte).
-- Même principe que HautY, mais on empile vers le haut. Renvoie le y du HAUT de l'élément.
-- Priorités : 10 alerte de la capsule (micro, menotté…), 20 aides des véhicules (portes du bus, DIR).
H.BasPile = H.BasPile or {}
function H.BasY(id, hauteur, priorite)
    local f = FrameNumber()
    local y = ScrH() - H.S((H.Config and H.Config.Capsule and H.Config.Capsule.Marge) or 28) - H.S(44) - H.S(12) - (H.DecalageAlerte or 0)
    for k, e in pairs(H.BasPile) do
        if k ~= id and f - e.f <= 2 and e.h > 0 and (e.p < priorite or (e.p == priorite and k < id)) then
            y = y - e.h - H.S(ECART)
        end
    end
    if hauteur and hauteur > 0 then H.BasPile[id] = { h = hauteur, p = priorite, f = f } else H.BasPile[id] = nil end
    return y - (hauteur or 0)
end

-- Les extensions signalent les actions de modération avec staff = true.
H.VioletStaff = { 217, 191, 255 }
function H.SeparerActions(items)
    local rp, staff = {}, {}
    for _, it in ipairs(items) do
        local groupe = it.staff and staff or rp
        groupe[#groupe + 1] = it
    end
    return rp, staff
end

function H.OngletsStaff(parent, x, y, largeur, police, changer)
    local C, S = H.Config.Couleurs, H.S
    local actif = false
    local w = floor((largeur - S(6)) / 2)
    for i = 0, 1 do
        local staff = i == 1
        local b = vgui.Create("DButton", parent)
        b:SetText("")
        b:SetPos(x + i * (w + S(6)), y)
        b:SetSize(w, S(30))
        b.Paint = function(self, bw, bh)
            local choix = actif == staff
            local couleur = staff and H.VioletStaff or C.Texte
            local fond = choix and (staff and { 86, 51, 128 } or C.Actif) or (self:IsHovered() and C.Survol or C.Champ)
            H.BoiteBord(0, 0, bw, bh, S(8), fond, choix and couleur or C.Bord)
            H.Texte(staff and "STAFF" or "JOUEUR", police, bw / 2, (bh - H.Hauteur(police)) / 2, couleur, 255, 1)
        end
        b.DoClick = function()
            if actif == staff then return end
            actif = staff
            changer(staff)
        end
    end
end

