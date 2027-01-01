-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_notifs.lua
--[[-------------------------------------------------------------------------
    LP HUD : notifications (haut-droite), même style que la capsule.
    Remplace notification.AddLegacy, utilisé par DarkRP (DarkRP.notify) et par
    les astuces du jeu. Une notification identique déjà affichée est prolongée
    (×2) au lieu d'être dupliquée.
    API : LPHud.Notifier(texte, type, duree)   type : NOTIFY_GENERIC, NOTIFY_ERROR,
          NOTIFY_UNDO, NOTIFY_HINT, NOTIFY_CLEANUP (ou 0 à 4)
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local C   = cfg.Couleurs
local S   = H.S
local floor, max, min = math.floor, math.max, math.min

local P, L = {}, {}
local function polices()
    P.Texte = H.Police("NotifTexte", 600, 13)
    L.Texte = H.Hauteur(P.Texte)
end
polices()
hook.Add("LPHud_Echelle", "LPHud.Notifs", polices)

local COULEURS = {
    [0] = C.Armure,     -- NOTIFY_GENERIC : information
    [1] = C.Rouge,      -- NOTIFY_ERROR
    [2] = C.TexteGris,  -- NOTIFY_UNDO
    [3] = C.Faim,       -- NOTIFY_HINT : astuce
    [4] = C.Vert,       -- NOTIFY_CLEANUP
}

local liste = {}

function H.Notifier(texte, typ, duree)
    texte = string.Trim(tostring(texte or ""))
    if LPConn and LPConn.Anonymiser then texte = LPConn.Anonymiser(texte) end
    if texte == "" then return end
    texte = string.sub(texte, 1, 300)
    typ = tonumber(typ) or 0
    duree = math.Clamp(tonumber(duree) or cfg.Notifications.Duree, 1, 30)
    for _, n in ipairs(liste) do
        if n.texte == texte and not n.sortie then
            n.fois = n.fois + 1
            n.fin = RealTime() + duree
            return
        end
    end
    table.insert(liste, 1, { texte = texte, couleur = COULEURS[typ] or C.Armure, fin = RealTime() + duree, t = 0, y = nil, fois = 1 })
    while #liste > (cfg.Notifications.Max or 5) * 2 do table.remove(liste) end
end

-- DarkRP et le jeu passent par notification.AddLegacy
local function brancher()
    notification.AddLegacy = function(texte, typ, duree) H.Notifier(texte, typ, duree) end
end
brancher()
hook.Add("InitPostEntity", "LPHud.Notifs", brancher)

hook.Add("HUDPaint", "LPHud.Notifs", function()
    local D = H.Disposition
    if #liste == 0 and not D.Edition() then return end
    local maintenant = RealTime()
    local largeur = S(cfg.Notifications.Largeur)
    local pad = S(14)
    local maxTexte = largeur - pad * 2 - S(7) - S(10)
    local x0 = ScrW() - S(28)
    local y = S(28) + (H.DecalageNotifs and H.DecalageNotifs() or 0)   -- sous les cartes de tickets du staff (lp_moderation)
    if H.HauteurAlerteAFK then y = y + H.HauteurAlerteAFK() end
    if #liste == 0 then
        local x, h = x0 - largeur, S(40)
        D.Debut("notifs", x, y, largeur, h, 1, 0)
        H.BoiteBord(x, y, largeur, h, S(12), C.Fond, C.Bord)
        H.Texte("Notifications", P.Texte, x + pad, y + (h - L.Texte)/2, C.Texte)
        D.Fin()
        return
    end
    local haut, bas = y, y
    local vus = 0
    for i = #liste, 1, -1 do
        local n = liste[i]
        if maintenant > n.fin then n.sortie = true end
    end
    for i, n in ipairs(liste) do
        vus = vus + 1
        local cache = vus > (cfg.Notifications.Max or 5)
        if cache then n.sortie = true end
        n.t = H.Lisser(n.t, n.sortie and 0 or 1, n.sortie and 12 or 10)
        if n.sortie and n.t < 0.01 then n.mort = true end

        local texte = n.fois > 1 and (n.texte .. "  ×" .. n.fois) or n.texte
        if n.cle ~= texte then n.cle = texte n.lignes = H.Lignes(texte, P.Texte, maxTexte, 3) end
        local hl = #n.lignes * L.Texte + (#n.lignes - 1) * S(3)
        local h = max(S(40), hl + S(24))
        n.y = n.y and H.Lisser(n.y, y, 12) or y
        n.h, n.hl = h, hl
        bas = max(bas, n.y + h)
        y = y + (h + S(8)) * n.t
    end
    D.Debut("notifs", x0 - largeur, haut, largeur, bas - haut, 1, 0)
    for _, n in ipairs(liste) do
        local h, hl = n.h, n.hl
        local a = 255 * n.t
        local x = x0 - largeur + (1 - n.t) * S(24)
        H.BoiteBord(x, n.y, largeur, h, S(12), C.Fond, C.Bord, a)
        H.Rond(x + pad + S(3.5), n.y + h / 2, S(3.5), n.couleur, a)
        local ty = n.y + (h - hl) / 2
        for _, l in ipairs(n.lignes) do
            H.Texte(l, P.Texte, x + pad + S(7) + S(10), ty, C.Texte, a)
            ty = ty + L.Texte + S(3)
        end
    end
    D.Fin()
    for i = #liste, 1, -1 do if liste[i].mort then table.remove(liste, i) end end
end)

concommand.Add("lp_hud_notif_test", function()
    H.Notifier("Tu as reçu ton salaire de 45 €.", 0)
    H.Notifier("Tu ne peux pas faire ça maintenant.", 1)
    H.Notifier("Astuce : maintiens C pour ouvrir le menu contextuel.", 3)
end)

