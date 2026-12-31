-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_chat_options.lua
-- Préférences locales et outils de rédaction du salon.
local H = LPHud
local S, C = H.S, H.Config.Couleurs
local O = {}
H.ChatOptions = O

local prefixe = "lp_hud_chat_"
local options = {
    { "heure", "Heure", false, "Heure locale de réception" },
    { "secondes", "Secondes", false, "Afficher HH:MM:SS avec l’heure" },
    { "son", "Son", true, "Son de réception du chat" },
    { "couleurs", "Couleurs", true, "Afficher les teintes des joueurs" },
    { "emojis", "Emojis", true, "Afficher les images à la place des codes" },
    { "hud", "Chat fermé", true, "Afficher les messages récents en jeu" },
}
for _, opt in ipairs(options) do
    O[opt[1]] = cookie.GetNumber(prefixe .. opt[1], opt[3] and 1 or 0) == 1
end

local palette = H.Config.Chat.Palette
local teinte = cookie.GetNumber(prefixe .. "teinte", 0)
if not palette[teinte] then teinte = 0 end
local function synchroniser()
    RunConsoleCommand("lp_hud_chat_teinte", tostring(teinte))
end
hook.Add("InitPostEntity", "LPHud.ChatTeinte", synchroniser)

function O.Teinte(ply)
    local id = ply == LocalPlayer() and teinte or ply:GetNWInt("LPHud.ChatTeinte", 0)
    local c = palette[id]
    if c then return { c[2], c[3], c[4] } end
end

-- Les icônes fournies par le jeu évitent les glyphes manquants de Manrope.
local emojis = {
    { "sourire", "emoticon_smile", "🙂" }, { "rire", "emoticon_grin", "😁" },
    { "clin", "emoticon_wink", "😉" }, { "langue", "emoticon_tongue", "😛" },
    { "surpris", "emoticon_surprised", "😮" }, { "triste", "emoticon_unhappy", "🙁" },
    { "diable", "emoticon_evilgrin", "😈" }, { "heureux", "emoticon_happy", "😊" },
    { "coeur", "heart", "❤" }, { "brise", "heart_delete", "💔" },
    { "ok", "thumb_up", "👍" }, { "non", "thumb_down", "👎" },
    { "etoile", "star", "⭐" }, { "idee", "lightbulb", "💡" },
    { "cafe", "cup", "☕" }, { "gateau", "cake", "🎂" },
    { "photo", "camera", "📷" }, { "argent", "money", "💵" },
    { "voiture", "car", "🚗" }, { "tel", "telephone", "☎" },
    { "maison", "house", "🏠" }, { "temps", "clock", "🕒" },
    { "alerte", "error", "⚠" }, { "valide", "tick", "✅" },
}
local images = {}
for _, item in ipairs(emojis) do
    item.code = ":" .. item[1] .. ":"
    local mat = Material("icon16/" .. item[2] .. ".png", "smooth")
    if not mat:IsError() then
        item.mat = mat
        images[item.code] = mat
    end
end

function O.Normaliser(t)
    if not t:find("[\226-\244]") then return t end
    for _, item in ipairs(emojis) do
        t = t:gsub(item[3] .. "️", item.code):gsub(item[3], item.code)
    end
    return t
end

function O.Image(mat, x, y, taille, a)
    surface.SetMaterial(mat)
    surface.SetDrawColor(255, 255, 255, a)
    surface.DrawTexturedRect(x, y, taille, taille)
end

-- Découpage effectué seulement à la création du cache de lignes.
function O.Segments(m)
    local liste = {}
    for _, r in ipairs(m.runs) do
        if not r.corps then
            liste[#liste + 1] = r
        else
            local c = O.couleurs and r.teinte or r.c
            local t = O.emojis and O.Normaliser(r.t) or r.t
            local debut = 1
            if O.emojis then
                for i, code, j in t:gmatch("()(:[a-z]+:)()") do
                    local mat = images[code]
                    if mat then
                        if i > debut then liste[#liste + 1] = { t = t:sub(debut, i - 1), c = c } end
                        liste[#liste + 1] = { mat = mat, t = code }
                        debut = j
                    end
                end
            end
            if debut <= #t then liste[#liste + 1] = { t = t:sub(debut), c = c } end
        end
    end
    return liste
end

function O.Attacher(p, e, barre, pad, P, L)
    local outils = vgui.Create("EditablePanel", p)
    local w = p:GetWide() - 2 * pad
    local h = S(30)
    local actif, pages = nil, {}
    local raccourcis = {}
    function p:AfficherRaccourcis(visible)
        for _, b in ipairs(raccourcis) do b:SetVisible(visible) end
    end
    local function bouton(parent, x, y, bw, bh, aide, action, dessin)
        local b = vgui.Create("DButton", parent)
        b:SetText("")
        b:SetPos(x, y)
        b:SetSize(bw, bh)
        b:SetTooltip(aide)
        if parent == barre then raccourcis[#raccourcis+1] = b end
        b.Paint = function(self, large, haut)
            if self:IsHovered() then H.Boite(0, 0, large, haut, S(7), C.Survol) end
            dessin(large, haut, self:IsHovered())
        end
        b.DoClick = function()
            action()
            e:RequestFocus()
        end
    end
    local function afficher(i)
        actif = i
        for n, page in ipairs(pages) do page:SetVisible(i == n) end
        p.outilsH = i and pages[i]:GetTall() + S(8) or 0
        outils:SetVisible(i ~= nil)
        if i then outils:SetSize(w, pages[i]:GetTall()) end
    end
    function p:FermerOutils()
        if not actif then return false end
        afficher(nil)
        return true
    end
    for i, titre in ipairs({ "Emojis", "Couleur", "Réglages" }) do
        local page = vgui.Create("EditablePanel", outils)
        pages[i] = page
        page:SetPos(0, 0)
        page:SetSize(w, i == 2 and S(34) or S(60))
        page.Paint = function(_, bw, bh) H.Boite(0, 0, bw, bh, S(9), C.Carte) end
        local entete = i == 3
        local taille = entete and S(26) or h
        local bx = entete and (p:GetWide() - pad - taille) or w - S(i == 1 and 70 or 102)
        local by = entete and pad or (barre:GetTall() - taille) / 2
        bouton(entete and p or barre, bx, by, taille, taille, titre, function()
            if actif == i then afficher(nil) else afficher(i) end
        end, function(bw, bh, survol)
            if actif == i then H.Boite(0, 0, bw, bh, S(7), C.Actif) end
            local col = (survol or actif == i) and C.Texte or C.TexteGris
            local cx, cy = math.floor(bw / 2), math.floor(bh / 2)
            if i == 1 then
                -- Sourire monochrome, sans dépendance à une police emoji.
                local encre = C.Champ
                H.Rond(cx, cy, S(9), col)
                for j = -1, 1, 2 do
                    H.Rond(cx + j * S(3), cy - S(2), S(1), encre)
                end
                H.Rect(cx - S(3), cy + S(4), S(6), S(1), encre)
                for j = -1, 1, 2 do
                    H.Rect(cx + j * S(3), cy + S(2), S(1), S(2), encre)
                end
            elseif i == 2 then
                H.Texte("A", P.Gras, cx, cy - L.Gras / 2 - S(2), col, 255, 1)
                H.Boite(cx - S(7), cy + S(6), S(14), S(3), S(1), O.Teinte(LocalPlayer()) or C.Texte)
            else
                for j = -1, 1 do
                    H.Rect(cx - S(6), cy + j * S(4), S(12), 1, col)
                    H.Rond(cx + (j == 0 and S(3) or -S(3)), cy + j * S(4), S(2), col)
                end
            end
        end)
    end
    for i, item in ipairs(emojis) do
        local x, y = (i - 1) % 12, math.floor((i - 1) / 12)
        bouton(pages[1], x * w / 12, y * S(30), w / 12, S(30), item.code, function()
            -- Le curseur compte les caractères depuis zéro. Dans GMod,
            -- utf8.offset échoue sur un champ vide et avance de n caractères.
            local t, cible = e:GetValue(), e:GetCaretPos()
            local octet, pos = #t + 1, 0
            for debut in t:gmatch("()" .. utf8.charpattern) do
                if pos >= cible then octet = debut break end
                pos = pos + 1
            end
            e:SetText(t:sub(1, octet - 1) .. item.code .. t:sub(octet))
            e:SetCaretPos(pos + #item.code)
        end, function(bw, bh)
            if item.mat then
                O.Image(item.mat, (bw - S(18)) / 2, (bh - S(18)) / 2, S(18), 255)
            else
                H.Texte(item[1], P.Petit, bw / 2, (bh - L.Petit) / 2, C.Texte, 255, 1)
            end
        end)
    end
    local pas = w / (#palette + 1)
    for id = 0, #palette do
        local c = palette[id] or { "Par défaut", 235, 237, 242 }
        local rgb = { c[2], c[3], c[4] }
        bouton(pages[2], id * pas, 0, pas, S(34), c[1], function()
            teinte = id
            cookie.Set(prefixe .. "teinte", tostring(id))
            synchroniser()
            afficher(nil)
        end, function(bw, bh)
            if teinte == id then H.Boite((bw - S(26)) / 2, (bh - S(26)) / 2, S(26), S(26), S(13), C.ActifBord) end
            H.Boite((bw - S(18)) / 2, (bh - S(18)) / 2, S(18), S(18), S(9), rgb)
            if id == 0 then H.Texte("A", P.Mode, bw / 2, (bh - L.Mode) / 2, C.Fond, 255, 1) end
        end)
    end
    for i, opt in ipairs(options) do
        local k = opt[1]
        bouton(pages[3], (i - 1) % 3 * w / 3, math.floor((i - 1) / 3) * S(30), w / 3, S(30), opt[4], function()
            O[k] = not O[k]
            if k == "secondes" and O[k] then
                O.heure = true
                cookie.Set(prefixe .. "heure", "1")
            end
            cookie.Set(prefixe .. k, O[k] and "1" or "0")
            for _, m in ipairs(H.Chat.messages) do m.cache = nil end
            H.Chat.ActualiserStaff()
            H.Chat.ActualiserMP()
        end, function(bw, bh)
            local on = O[k] and (k ~= "secondes" or O.heure)
            H.Texte(opt[2], P.Titre, S(9), (bh - L.Titre) / 2, on and C.Texte or C.TexteGris)
            H.Boite(bw - S(36), (bh - S(14)) / 2, S(26), S(14), S(7), on and C.Accent or C.ActifBord)
            H.Boite(bw - S(on and 22 or 34), (bh - S(10)) / 2, S(10), S(10), S(5), C.Texte)
        end)
    end
    afficher(nil)
    outils.Think = function(self) self:SetPos(pad, barre:GetY() - p.outilsH) end
end

