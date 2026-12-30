-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/client/cl_duo.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- ── ANIMATIONS EN DUO, CLIENT ────────────────────────────────────────────────
--
--  Lecture des séances (sh_duo.lua) et demande à l'écran. Les deux moitiés passent par le canal de fondus des emotes ;
--  leur avancement est reposé à chaque image depuis l'heure de la séance, pour que les mains se touchent au même
--  instant chez tout le monde. Rien ne tourne quand personne n'est en duo : les écouteurs sont posés avec la première
--  séance et retirés avec la dernière.
--
--  Le corps tient sa place pendant que le joueur regarde où il veut : sa caméra n'est jamais touchée.

local D = ARK_DUO
if not D or not ARK_FONDU then return end

local F = ARK_FONDU
local CANAL = F.Canal("emote", GESTURE_SLOT_CUSTOM, GESTURE_SLOT_SWIM)   -- celui de cl_emote_gesture.lua

-- lu par le serveur (GetInfoNum) : refuser toutes les demandes
local cvRefus = CreateClientConVar("ark_duo_refus", "0", true, true, "1 = refuser toutes les demandes d'animation en duo", 0, 1)

local CurTime, IsValid, pairs = CurTime, IsValid, pairs
local Lisse = D.Lisse
local ROLES = { "a", "b" }

-- ── lecture ───────────────────────────────────────────────────────────────
local opt = {}                       -- options de lecture, réemployées
local retours = {}                   -- [joueur] = { cap, w, t } : corps qui se réaligne sur le regard après une coupure
local RETOUR = 0.25
local angCorps = Angle()

local function Tourner(p, cap, w)
    local regard = p:EyeAngles().y
    angCorps:SetUnpacked(0, regard + math.AngleDifference(cap, regard) * w, 0)
    p:SetRenderAngles(angCorps)
end

local function JouerPhase(s, r, p, ph, x, duree)
    local seq = D.Seq(p, s.d[ph][ROLES[r]])
    if not seq then
        s.voix[r] = nil
        return
    end
    local boucle = ph == "boucle"
    local tout = s.d[ph].tout or duree
    local vraie = p:SequenceDuration(seq)
    if not vraie or vraie <= 0 then vraie = tout end
    opt.boucle = boucle
    opt.vitesse = vraie / tout
    opt.cycle = boucle and (x / duree) % 1 or math.min(x / tout, F.TENUE)
    opt.arret = duree / tout
    -- l'entrée tient sa dernière image jusqu'à la boucle : elle ne doit pas commencer à s'effacer avant
    opt.duree = boucle and 0 or duree - x + (ph == "debut" and 1 or 0)
    opt.immediat = s.dormait[r] or false
    local avant = CANAL:SlotPrincipal(p)
    local v = CANAL:Jouer(p, seq, opt)
    if avant and s.joue[r] and v.slot < avant then
        -- enchaînement de deux phases : la nouvelle, sous l'ancienne, est pleine tout de suite. L'ancienne la couvre
        -- puis s'efface ; la pose d'attente ne transparaît jamais entre les deux.
        v.w0, v.tb = 1, v.ta
        p:AnimSetGestureWeight(v.slot, 1)
    end
    s.voix[r] = v
end

local function Moitie(s, r, p, t, ph, x, duree)
    if p ~= LocalPlayer() and p:IsDormant() then
        if s.joue[r] then
            CANAL:Vider(p)
            s.joue[r], s.voix[r] = nil, nil
        end
        s.dormait[r] = true
        return
    end

    local jeu = ph ~= "place" and ph or nil
    if s.joue[r] ~= jeu then
        if jeu then
            JouerPhase(s, r, p, jeu, x, duree)
        elseif s.joue[r] == "boucle" then
            CANAL:Arreter(p, D.SORTIE)       -- pas d'animation de sortie
        end
        s.joue[r], s.dormait[r] = jeu, nil
    end

    if jeu then
        local v = s.voix[r]
        if v and CANAL:SlotPrincipal(p) == v.slot then
            if v.boucle then
                p:SetLayerCycle(v.slot, (x / duree) % 1)
            elseif not v.tenu then
                local c = x / (s.d[jeu].tout or duree)
                if c < v.arret then
                    p:SetLayerCycle(v.slot, c)
                    v.cyc = c
                end
            end
        end
        -- la main à l'oreille du chat vocal ne se mêle pas au duo
        p:AnimSetGestureWeight(GESTURE_SLOT_VCD, 0)
    end

    local w = D.PoidsCap(s, t)
    if w > 0 then Tourner(p, s.cap[r], w) end
end

-- ── sons de contact ───────────────────────────────────────────────────────
local PORTEE_SON = 900
local posSon = Vector()
local function Sons(s, t)
    local sons = s.d.sons
    if not sons then return end
    for k = 1, #sons do
        if not s.sonne[k] then
            local e = sons[k]
            local d = s.d
            local base = s.t1
            if e.ph == "fin" then base = s.tFin
            elseif e.ph == "boucle" then base = s.t1 + (d.debut and d.debut.duree or 0) end
            if t >= base + e.t then
                s.sonne[k] = true
                if t - base - e.t < 0.15 then
                    local a, b = s.p1[1], s.p1[2]
                    posSon:SetUnpacked((a[1] + b[1]) * 0.5, (a[2] + b[2]) * 0.5, (a[3] + b[3]) * 0.5 + 45)
                    if EyePos():DistToSqr(posSon) < PORTEE_SON * PORTEE_SON then
                        sound.Play(e.son, posSon, 65, e.pitch or 100, e.vol or 1)
                    end
                end
            end
        end
    end
end

-- ── chaque image, tant qu'il y a une séance ───────────────────────────────
local function Fin(s)
    if D.Detacher then D.Detacher(s) end
    D.Retirer(s)
end

local function Image()
    local t = CurTime()
    for _, s in pairs(D.seances) do
        if t >= s.fin + 0.5 then
            Fin(s)
        elseif t < s.fin then
            local ph, x, duree = D.Phase(s, t)
            for r = 1, 2 do
                local p = s.j[r]
                if not IsValid(p) then
                    -- pas encore connu de ce client quand la séance est arrivée
                    p = Entity(s.n[r])
                    if IsValid(p) and p:IsPlayer() then
                        s.j[r] = p
                        D.parJoueur[p] = s
                    else
                        p = nil
                    end
                end
                if p then Moitie(s, r, p, t, ph, x, duree) end
            end
            if D.Raccords then D.Raccords(s, ph, x, duree) end
            Sons(s, t)
        end
    end
    for p, e in pairs(retours) do
        local w = e.w * (1 - Lisse((t - e.t) / RETOUR))
        if w <= 0 or not IsValid(p) or D.parJoueur[p] then
            retours[p] = nil
        else
            Tourner(p, e.cap, w)
        end
    end
    if next(D.seances) == nil and next(retours) == nil then hook.Remove("PreRender", "ARK_Duo_Image") end
end

net.Receive("ARK_Duo_Seance", function()
    local id, i, k, na, nb = net.ReadUInt(16), net.ReadUInt(8), net.ReadUInt(4), net.ReadUInt(8), net.ReadUInt(8)
    local t0, tg, t1, tFin = net.ReadDouble(), net.ReadDouble(), net.ReadDouble(), net.ReadDouble()
    local p0, p1, p2, cap = { {}, {} }, { {}, {} }, { {}, {} }, {}
    for r = 1, 2 do
        for c = 1, 3 do p0[r][c] = net.ReadFloat() end
        for c = 1, 5 do
            p1[r][c] = net.ReadFloat()
            p2[r][c] = net.ReadFloat()
        end
        cap[r] = net.ReadFloat()
    end
    local d = D.Liste[i] and D.Issue(D.Liste[i], k)
    if not d then return end

    local s = D.seances[id]
    if s and s.t0 == t0 then
        -- même séance : l'un des deux a demandé l'arrêt, seule la sortie a bougé
        s.tFin = tFin
        D.Caler(s)
        return
    end
    if s then Fin(s) end
    s = {
        id = id, i = i, d = d, n = { na, nb }, j = { Entity(na), Entity(nb) },
        p0 = p0, p1 = p1, p2 = p2, cap = cap, t0 = t0, tg = tg, t1 = t1, tFin = tFin,
        joue = {}, voix = {}, dormait = {}, sonne = {},
    }
    D.Caler(s)
    if CurTime() >= s.fin then return end
    -- arrivé en route : la pose est prise tout de suite, sans fondu depuis l'attente
    if CurTime() > t1 + 0.5 then s.dormait[1], s.dormait[2] = true, true end
    D.Inscrire(s)
    hook.Add("PreRender", "ARK_Duo_Image", Image)
end)

net.Receive("ARK_Duo_Coupe", function()
    local s = D.seances[net.ReadUInt(16)]
    if not s then return end
    local t = CurTime()
    local w = D.PoidsCap(s, t)
    for r = 1, 2 do
        local p = s.j[r]
        if IsValid(p) then
            if s.joue[r] then CANAL:Arreter(p, RETOUR) end
            if w > 0 and not p:IsDormant() then retours[p] = { cap = s.cap[r], w = w, t = t } end
        end
    end
    Fin(s)
end)

-- ── proposer ──────────────────────────────────────────────────────────────
local function Avertir(code)
    if ARK_SendNotification then ARK_SendNotification("Duo", D.RAISONS[code][1], "error", 3) end
    surface.PlaySound("common/wpn_denyselect.wav")
end

--- Propose l'animation i à la personne devant soi (ou à `cible`). Rend vrai si la demande est partie.
function D.Demander(i, cible)
    local lp = LocalPlayer()
    local code = D.Empeche(lp)
    if code then Avertir(code) return false end
    cible = IsValid(cible) and cible or D.CibleDevant(lp)
    if not cible then Avertir("personne") return false end
    net.Start("ARK_Duo_Proposer")
        net.WriteUInt(cible:EntIndex(), 8)
        net.WriteUInt(i, 8)
    net.SendToServer()
    return true
end

function D.Refuse() return cvRefus:GetBool() end
function D.RefuserTout(oui) cvRefus:SetBool(oui) end

--- Nom tel que ce joueur le connaît, coupé en prénom et nom ; « Quelqu'un » pour un inconnu ou un masque.
function D.Nom(p)
    local nom = KL_DisplayName and KL_DisplayName(LocalPlayer(), p) or "???"
    if nom == "???" or nom == "" then return "Quelqu'un", "" end
    local prenom, reste = string.match(nom, "^(%S+)%s+(.+)$")
    if not prenom then return nom, "" end
    return prenom .. " ", string.upper(reste)
end

-- ── la demande à l'écran ──────────────────────────────────────────────────
--  Quelques mots posés sur le jeu, sans cadre ni souris : qui, quoi, E ou R, et un filet qui se vide.
local function Polices()
    local k = ScrH() / 1080
    surface.CreateFont("ArkDuo_Prenom",  { font = "Poppins", size = math.Round(24 * k), weight = 400, antialias = true, extended = true })
    surface.CreateFont("ArkDuo_NomB",    { font = "Poppins SemiBold", size = math.Round(24 * k), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkDuo_Texte",   { font = "Poppins Medium", size = math.Round(21 * k), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkDuo_Touche",  { font = "Poppins SemiBold", size = math.Round(18 * k), weight = 600, antialias = true, extended = true })
end
Polices()
hook.Add("OnScreenSizeChanged", "ARK_Duo_Polices", Polices)

local recue, envoyee                  -- { id, i, fin, t, prenom, nom, quoi }

-- ombre tout autour des lettres : le texte n'a pas de cadre et doit se lire sur la neige comme de nuit
local OMBRE = { -1, 0, 1, 0, 0, -1, 0, 2, -1, 1, 1, 1, -1, -1, 1, -1, -2, 0, 2, 0, 0, 3 }

local function Texte(txt, police, x, y, r, g, b, a)
    surface.SetFont(police)
    surface.SetTextColor(12, 12, 14, a * 0.3)
    for i = 1, #OMBRE, 2 do
        surface.SetTextPos(x + OMBRE[i], y + OMBRE[i + 1])
        surface.DrawText(txt)
    end
    surface.SetTextColor(r, g, b, a)
    surface.SetTextPos(x, y)
    surface.DrawText(txt)
end

local function Large(txt, police)
    surface.SetFont(police)
    return surface.GetTextSize(txt)
end

local function Filet(cx, y, w, part, r, g, b, a, k)
    local h = math.max(2, math.Round(2 * k))
    local x = math.Round(cx - w * 0.5)
    surface.SetDrawColor(12, 12, 14, a * 0.7)
    surface.DrawRect(x - 1, y - 1, w + 2, h + 2)
    surface.SetDrawColor(r, g, b, a)
    surface.DrawRect(x, y, math.Round(w * part), h)
end

local function Touche(lettre, mot, x, y, k, a)
    local c = math.Round(26 * k)
    surface.SetDrawColor(12, 12, 14, a * 0.82)
    surface.DrawRect(x, y, c, c)
    surface.SetDrawColor(236, 233, 226, a * 0.7)
    surface.DrawOutlinedRect(x, y, c, c, 1)
    local lw, lh = Large(lettre, "ArkDuo_Touche")
    surface.SetTextColor(236, 233, 226, a)
    surface.SetTextPos(x + math.Round((c - lw) * 0.5), y + math.Round((c - lh) * 0.5))
    surface.DrawText(lettre)
    local _, mh = Large(mot, "ArkDuo_Texte")
    Texte(mot, "ArkDuo_Texte", x + c + math.Round(8 * k), y + math.Round((c - mh) * 0.5), 236, 233, 226, a)
end

local function DessinerDemande()
    local t = CurTime()
    if recue and t >= recue.fin then recue = nil end
    if envoyee and t >= envoyee.fin then envoyee = nil end
    local q = recue or envoyee
    if not q then
        hook.Remove("HUDPaint", "ARK_Duo_Demande")
        return
    end
    -- la demande de portage se répond avec les mêmes touches : elle passe d'abord
    if IsValid(ArkCarryPopup) or ARK_ECRAN_VIDE then return end

    local k = ScrH() / 1080
    local a = 255 * Lisse((t - q.t) / 0.2) * Lisse((q.fin - t) / 0.3)
    -- à droite du perso : au centre, le texte se perdait sur ses vêtements
    local cx, y = math.Round(ScrW() * 0.5 + 250 * k), math.Round(ScrH() * 0.57)
    local part = math.Clamp((q.fin - t) / D.ATTENTE, 0, 1)

    local wp, hp = Large(q.prenom, "ArkDuo_Prenom")
    local wn = Large(q.nom, "ArkDuo_NomB")
    local x = math.Round(cx - (wp + wn) * 0.5)
    Texte(q.prenom, "ArkDuo_Prenom", x, y, 236, 233, 226, a)
    Texte(q.nom, "ArkDuo_NomB", x + wp, y, 236, 233, 226, a)
    y = y + hp + math.Round(2 * k)

    local wq, hq = Large(q.quoi, "ArkDuo_Texte")
    Texte(q.quoi, "ArkDuo_Texte", math.Round(cx - wq * 0.5), y, 222, 184, 108, a)
    y = y + hq + math.Round(10 * k)

    if q == recue then
        local c, vide, ecart = math.Round(26 * k), math.Round(8 * k), math.Round(26 * k)
        local w1 = c + vide + Large("Accepter", "ArkDuo_Texte")
        local w2 = c + vide + Large("Refuser", "ArkDuo_Texte")
        local x0 = math.Round(cx - (w1 + ecart + w2) * 0.5)
        Touche("E", "Accepter", x0, y, k, a)
        Touche("R", "Refuser", x0 + w1 + ecart, y, k, a)
        y = y + c + math.Round(12 * k)
    end
    Filet(cx, y, math.Round(220 * k), part, 222, 184, 108, a, k)
end

net.Receive("ARK_Duo_Demande", function()
    local genre, id = net.ReadUInt(2), net.ReadUInt(16)
    if genre == 0 then
        if recue and recue.id == id then recue = nil end
        if envoyee and envoyee.id == id then envoyee = nil end
        return
    end
    local n, i, fin = net.ReadUInt(8), net.ReadUInt(8), net.ReadDouble()
    local p, d = Entity(n), D.Liste[i]
    if not d or not IsValid(p) then return end
    local q = { id = id, i = i, fin = fin, t = CurTime(), quoi = genre == 1 and d.nom or (d.nom .. " : en attente") }
    q.prenom, q.nom = D.Nom(p)
    if genre == 1 then
        recue = q
        surface.PlaySound("ui/buttonclick.wav")
    else
        envoyee = q
    end
    hook.Add("HUDPaint", "ARK_Duo_Demande", DessinerDemande)
end)

hook.Add("PlayerButtonDown", "ARK_Duo_Repondre", function(ply, touche)
    if not recue or (touche ~= KEY_E and touche ~= KEY_R) then return end
    if ply ~= LocalPlayer() or ply:IsTyping() or vgui.CursorVisible() or IsValid(ArkCarryPopup) then return end
    if ARK_ECRAN_VIDE then return end      -- écran vide (F6) : on ne répond pas à une demande qu'on ne voit pas
    -- Alt + E demande à monter sur le dos
    if touche == KEY_E and (input.IsKeyDown(KEY_LALT) or input.IsKeyDown(KEY_RALT)) then return end
    net.Start("ARK_Duo_Repondre")
        net.WriteUInt(recue.id, 16)
        net.WriteBool(touche == KEY_E)
    net.SendToServer()
    recue = nil
end)

