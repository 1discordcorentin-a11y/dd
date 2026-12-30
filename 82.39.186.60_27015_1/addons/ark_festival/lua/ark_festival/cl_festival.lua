-- oink.industries
-- lua source: addons/ark_festival/lua/ark_festival/cl_festival.lua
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


-- Le festival chez le joueur : l'état reçu, ses droits, les polices, l'invite de la touche E.
--
-- Éteint : rien ne tourne (ni minuterie, ni crochet). Allumé : une minuterie cinq fois par seconde
-- cherche si une touche E est utile tout près ; le crochet d'affichage n'existe que dans ce cas.

if not CLIENT then return end

local F = ARK_FESTIVAL

F.Etat = F.Etat or { actif = false, stands = {} }
F.Moi  = F.Moi or { masque = 0, mj = false, staff = false, billet = 0, file = 0, rang = 0 }

local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end
F.S = S

F.COL = {
    OR    = Color(232, 168, 72), GLACE = Color(143, 208, 255), TEXTE = Color(232, 238, 246),
    MUET  = Color(146, 160, 181), BLANC = Color(255, 255, 255), NOIR = Color(0, 0, 0),
    NUIT  = Color(10, 20, 36), ROUGE = Color(226, 84, 84), VERT = Color(116, 204, 148),
}
local COL = F.COL

-- Une taille de police GMod est la hauteur de la cellule, pas celle du texte : facteur par famille.
local CELLULE = { ["Poppins"] = 1.762, ["Chakra Petch"] = 1.814, ["Chinese Rocks Rg"] = 1.2 }
local POLICES = {
    Sur     = { "Poppins", 12, 700 }, Titre  = { "Poppins", 22, 600 }, Corps  = { "Poppins", 15, 500 },
    CorpsB  = { "Poppins", 15, 700 }, Petit  = { "Poppins", 13, 500 }, PetitB = { "Poppins", 13, 700 },
    Touche  = { "Chakra Petch", 16, 600 }, Nombre = { "Chakra Petch", 22, 600 },
    Chrono  = { "Chakra Petch", 34, 600 }, Grand = { "Chakra Petch", 56, 600 }, Geant = { "Chakra Petch", 120, 600 },
}
local function Polices()
    for nom, d in pairs(POLICES) do
        surface.CreateFont("ARK_Fest_" .. nom, { font = d[1], size = S(d[2] * CELLULE[d[1]]), weight = d[3],
            antialias = true, extended = true })
    end
end
Polices()
hook.Add("OnScreenSizeChanged", "ARK_Fest_Polices", Polices)

-- ── Briques de dessin (aucune allocation) ───────────────────────────────────

local ombre, sc = Color(0, 0, 0, 200), Color(0, 0, 0)
--- Texte avec une ombre douce : lisible sur le jeu sans bloc derrière.
function F.Texte(txt, police, x, y, col, ax, ay, alpha)
    alpha = alpha or 255
    ombre.a = 190 * alpha / 255
    draw.SimpleText(txt, police, x + 1, y + 2, ombre, ax, ay)
    sc.r, sc.g, sc.b, sc.a = col.r, col.g, col.b, (col.a or 255) * alpha / 255
    return draw.SimpleText(txt, police, x, y, sc, ax, ay)
end

function F.LargeurTouche(txt, h)
    surface.SetFont("ARK_Fest_Touche")
    return math.max(h * 1.1, surface.GetTextSize(txt) + S(16))
end

--- Une touche de clavier, avec un anneau qui se remplit (`plein` de 0 à 1) pour une touche maintenue.
function F.Touche(txt, x, y, h, alpha, plein)
    local UI = ARK_UI
    local w = F.LargeurTouche(txt, h)
    if UI then
        UI.Draw(S(6), x, y, w, h, UI.C(COL.NUIT, 150 * alpha / 255))      -- lisible aussi devant la neige
        if plein and plein > 0 then UI.Draw(S(6), x, y + h * (1 - plein), w, h * plein, UI.C(COL.OR, 190 * alpha / 255)) end
        UI.Out(S(6), x, y, w, h, UI.C(COL.BLANC, 76 * alpha / 255), 1)
    end
    F.Texte(txt, "ARK_Fest_Touche", x + w / 2, y + h / 2 - 1, COL.BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
    return w
end

local halo
--- Voile flou à bords fondus derrière un texte du HUD, jamais un bloc.
function F.Voile(cx, cy, w, h, alpha)
    if halo == nil then
        local m = Material("ark_peche/ui/halo.png", "smooth")
        halo = (m and not m:IsError()) and m or false
    end
    if not halo then return end
    surface.SetMaterial(halo)
    surface.SetDrawColor(5, 8, 12, alpha)
    surface.DrawTexturedRect(cx - w / 2, cy - h / 2, w, h)
end

-- ── L'état reçu ─────────────────────────────────────────────────────────────

function F.Stand(rang) return F.Etat.stands[rang] end

function F.Gere(rang) return bit.band(F.Moi.masque, bit.lshift(1, rang)) ~= 0 end

--- « Iyashi Kuro » -> « Iyashi K. » si le nom déborde du tableau.
local function Court(nom)
    if utf8.len(nom) and utf8.len(nom) <= 15 then return nom end
    local p, n = string.match(nom, "^(%S+)%s+(%S+)")
    if p then nom = p .. " " .. utf8.sub(n, 1, 1) .. "." end
    if (utf8.len(nom) or 0) > 15 then nom = utf8.sub(nom, 1, 14) .. "." end
    return nom
end

F.LireStand = F.LireStand or {}      -- [id] = lecture du complément d'un stand

net.Receive(F.NET.ETAT, function()
    local E = { actif = net.ReadBool(), stands = {} }
    if E.actif then
        for _ = 1, net.ReadUInt(4) do
            local st = { rang = net.ReadUInt(4), ouvert = net.ReadBool(), prix = net.ReadUInt(13),
                         porte = net.ReadEntity(), centre = net.ReadVector(), cap = net.ReadFloat(),
                         large = net.ReadUInt(10), meilleurs = {} }
            if net.ReadBool() then
                st.bandeau = { pos = net.ReadVector(), cap = net.ReadFloat(), large = net.ReadUInt(10), haut = net.ReadUInt(8) }
            end
            st.comptoirG = net.ReadVector()
            if net.ReadBool() then st.passage = { net.ReadVector(), net.ReadVector() } end
            st.gerant = net.ReadString()
            st.id = F.ORDRE[st.rang]
            st.nom = F.DEF[st.id].nom
            st.titre = string.upper(st.nom)
            st.prixTxt = F.Ryos(st.prix) .. " ryos"
            for i = 1, net.ReadUInt(3) do
                local nom, t = net.ReadString(), net.ReadFloat()
                st.meilleurs[i] = { nom = nom, court = Court(nom), t = t, temps = F.Valeur(st.id, t) }
            end
            if F.LireStand[st.id] then F.LireStand[st.id](st) end
            local a = Angle(0, st.cap, 0)
            st.n, st.cote = a:Forward(), Vector(-a:Forward().y, a:Forward().x, 0)
            E.stands[st.rang] = st
        end
    end
    local avant = F.Etat
    F.Etat = E
    if E.actif and not avant.actif then F.Reveiller() elseif not E.actif and avant.actif then F.Endormir() end
    hook.Run("ARK_Fest_EtatRecu")
end)

net.Receive(F.NET.MOI, function()
    local m = F.Moi
    m.masque, m.mj, m.staff = net.ReadUInt(16), net.ReadBool(), net.ReadBool()
    m.billet, m.file, m.rang = net.ReadUInt(4), net.ReadUInt(4), net.ReadUInt(6)
end)

--- Envoie une intention. `ecrire` ajoute ses données (jamais un prix ni un droit).
function F.Agir(act, rang, ecrire)
    net.Start(F.NET.ACTION)
    net.WriteUInt(act, 5)
    net.WriteUInt(rang or 0, 4)
    if ecrire then ecrire() end
    net.SendToServer()
end

-- ── L'invite de la touche E ─────────────────────────────────────────────────

local Invite = nil                   -- { texte, detail }
local apparue = 0

--- Même règle que le serveur (sv_entree.lua) : il reste seul juge, ceci ne fait qu'afficher.
local function Vise(lp, pos, portee)
    local d = pos - lp:EyePos()
    d.z = d.z * 0.35
    local dist = d:Length()
    if dist > portee then return false end
    if dist < 40 then return true end
    d:Normalize()
    return d:Dot(lp:GetAimVector()) > 0.55
end
F.Vise = Vise

F.Invites = F.Invites or {}          -- [id] = function(st, lp) -> texte, détail

local function InvitePorte(st, lp)
    if not IsValid(st.porte) then return end
    local pos = lp:GetPos()
    local d = pos - st.centre
    local e, l = d.x * st.n.x + d.y * st.n.y, d.x * st.cote.x + d.y * st.cote.y
    if math.abs(e) > 84 or math.abs(l) > st.large / 2 + 24 or math.abs(d.z) > 60 then return end
    local v = lp:GetAimVector()
    if (v.x * st.n.x + v.y * st.n.y) * (e > 0 and -1 or 1) < 0.35 then return end
    if st.porte:GetOuvert() then return end
    if e < 0 then return "Sortir" end
    if F.Gere(st.rang) then return "Passer" end
    if not st.ouvert then return nil, st.nom .. " fermé" end
    if F.Moi.file == st.rang then return nil, "Dans la file : " .. F.Moi.rang .. (F.Moi.rang == 1 and "er" or "e") end
    return "Entrer", st.prix > 0 and st.prixTxt or nil
end

-- même règle que TouchePassage (sv_entree.lua)
local function InvitePassage(st, lp)
    if not st.passage then return end
    local vers = F.AuPassage(st.passage, st.comptoirG, lp:GetPos(), lp:GetAimVector())
    if vers == 1 then return "Passer devant" end
    if vers == 2 and F.Gere(st.rang) then return "Passer derrière" end
end

local function Chercher()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return nil end
    if vgui.CursorVisible() or _G.ARK_CINEMA_ACTIVE then return nil end
    local pos = lp:GetPos()
    for _, st in pairs(F.Etat.stands) do
        if st.centre:DistToSqr(pos) < 3000 * 3000 then
            local passe = InvitePassage(st, lp)
            if passe then return passe, st.nom end
            if F.Gere(st.rang) and Vise(lp, st.comptoirG + Vector(0, 0, 40), 110) then return "Gérer le stand", st.nom end
            local t, d = InvitePorte(st, lp)
            if not t and not d and F.Invites[st.id] then t, d = F.Invites[st.id](st, lp) end
            if t or d then return t, d end
        end
    end
end

local function PeindreInvite()
    if not Invite or not ARK_UI then return end
    local a = 255 * math.Clamp((SysTime() - apparue) / 0.18, 0, 1)
    local cx, y, h = ScrW() / 2, ScrH() * 0.72, S(34)
    surface.SetFont("ARK_Fest_CorpsB")
    local wt = Invite.texte and surface.GetTextSize(Invite.texte) or 0
    surface.SetFont("ARK_Fest_Corps")
    local wd = Invite.detail and surface.GetTextSize(Invite.detail) or 0
    local kw = Invite.texte and F.LargeurTouche(Invite.touche, h) or 0
    local g = S(11)
    local total = kw + (kw > 0 and g or 0) + wt + ((wt > 0 and wd > 0) and g or 0) + wd
    local x = cx - total / 2
    F.Voile(cx, y + h / 2, total + S(300), S(150), 255 * a / 255)
    F.Voile(cx, y + h / 2, total + S(120), S(80), 130 * a / 255)
    if Invite.texte then
        F.Touche(Invite.touche, x, y, h, a)
        x = x + kw + g
        F.Texte(Invite.texte, "ARK_Fest_CorpsB", x, y + h / 2, COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)
        x = x + wt + g
    end
    if Invite.detail then
        F.Texte(Invite.detail, "ARK_Fest_Corps", x, y + h / 2, COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)
    end
end

local function Guetter()
    local t, d = Chercher()
    if not t and not d then
        if Invite then Invite = nil hook.Remove("HUDPaint", "ARK_Fest_Invite") end
        return
    end
    if Invite and Invite.texte == t and Invite.detail == d then return end
    if not Invite then
        apparue = SysTime()
        hook.Add("HUDPaint", "ARK_Fest_Invite", PeindreInvite)
    end
    Invite = { texte = t, detail = d, touche = string.upper(input.LookupBinding("+use") or "E") }
end

function F.Reveiller()
    timer.Create("ARK_Fest_Guet", 0.2, 0, Guetter)
end

function F.Endormir()
    timer.Remove("ARK_Fest_Guet")
    hook.Remove("HUDPaint", "ARK_Fest_Invite")
    Invite = nil
    if F.FermerFenetre then F.FermerFenetre() end
    hook.Run("ARK_Fest_Eteint")
end

-- Une fois en jeu, on demande l'état : le serveur ne répond que si le festival est allumé.
hook.Add("InitPostEntity", "ARK_Fest_Bonjour", function()
    timer.Simple(4, function() F.Agir(F.ACT.PANNEAU, 15) end)
end)

