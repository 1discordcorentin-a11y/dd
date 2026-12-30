-- oink.industries
-- lua source: addons/ark_escouade/lua/ark_escouade/cl_escouade_ping.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

--
-- PING D'ESCOUADE — cote client : declenchement et rendu.
--
-- POURQUOI LE RENDU EST A L'ECRAN ET NON DANS LE MONDE
--   Un marqueur doit se voir MEME quand on ne regarde pas dans sa direction et
--   meme a l'autre bout de la carte : c'est tout son interet. Dessine en 3D il
--   disparaitrait derriere le decor, deviendrait un point d'un pixel au loin, et
--   sortirait du champ des qu'on tourne la tete. Projete a l'ecran, il reste
--   lisible a toute distance, traverse les murs, et se colle au bord de l'ecran
--   avec une fleche quand il est derriere soi — on sait alors ou tourner.
--
-- POURQUOI ON SONDE LA SOURIS AU LIEU D'UNE TOUCHE
--   Le clic molette n'est pas une commande de jeu (IN_*) : le moteur ne le
--   transmet pas aux hooks d'entree habituels. On le lit donc directement, avec
--   detection de front — sinon maintenir le bouton enverrait un marqueur par
--   frame.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local PING = ARK_SQUAD_PING

-- Marqueurs actifs. Liste indexee, la plus ancienne en tete.
local pings = {}

-- ─────────────────────────── polices ────────────────────────────

local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

local policeH = -1
local function MajPolices()
    local h = ScrH()
    if policeH == h then return end
    policeH = h
    surface.CreateFont("ArkPing_Nom", {
        font = "Chinese Rocks Rg", size = S(24), weight = 600,
        antialias = true, extended = true,
    })
    surface.CreateFont("ArkPing_Dist", {
        font = "Chinese Rocks Rg", size = S(21), weight = 500,
        antialias = true, extended = true,
    })
end

--- A-t-on quelqu'un a qui marquer une position : une escouade, ou un reseau
--- de telepathie Yamanaka. Les deux sont exclusifs (la telepathie refuse les
--- membres d'escouade), donc l'un OU l'autre.
function ARK_SQUAD_PING.AQuiParler()
    if _G.SquadMembers and #_G.SquadMembers > 0 then return true end
    local tele = _G.ARK_TELEPATHIE_STATE
    return tele ~= nil and tele.active == true
end

-- ────────────────────────── reception ───────────────────────────

net.Receive("ARK_Escouade_Ping", function()
    local pos  = net.ReadVector()
    local sid  = net.ReadString()
    local nom  = net.ReadString()
    if not pos then return end

    -- Plafond par escouade : au-dela, le plus ancien cede sa place. Sans lui la
    -- liste grossit tant que l'escouade marque, et l'ecran devient illisible.
    while #pings >= PING.MAX do
        table.remove(pings, 1)
    end

    pings[#pings + 1] = {
        pos  = pos,
        nom  = nom or "",
        col  = PING.CouleurMembre(sid),
        fin  = CurTime() + PING.DUREE,
        ne   = CurTime(),
    }

    surface.PlaySound("buttons/blip1.wav")
end)

-- ───────────────────────── declenchement ────────────────────────

local moletteEnfoncee = false
local moletteDepuis = nil

-- Un clic COURT de la molette peut appartenir a une technique (Meiyun & Meiyin, Enketsu en main : changer d'enfant,
-- sub_inkuton_enfants). Le hook rend alors vrai, et le ping part quand la molette est TENUE ce temps-la.
local PING_TENU = 0.35

-- LA TOUCHE DU PING SE REGLE dans le menu des touches (action « escouade_ping », molette par defaut ; Slayn,
-- 02/12/2026). « Aucune » = pas de ping. Sans le module des touches : la molette, comme avant.
local function ToucheDuPing()
    if Ark_GetKeyCodeForAction then return Ark_GetKeyCodeForAction("escouade_ping") end
    return MOUSE_MIDDLE
end

-- un systeme qui prend le clavier pour lui (echecs...) suspend aussi le ping (cl_keybinds.lua)
local function Suspendu(lp)
    if not ARK_KEYBINDINGS_SUSPENSION then return false end
    for _, suspend in pairs(ARK_KEYBINDINGS_SUSPENSION) do
        if suspend(lp) then return true end
    end
    return false
end

hook.Add("Think", "ARK_Escouade_PingInput", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local code = ToucheDuPing()
    local enfonce = code ~= nil and input.IsButtonDown(code)

    -- Front descendant -> montant : un seul marqueur par appui.
    if not enfonce then moletteEnfoncee = false moletteDepuis = nil return end
    if moletteEnfoncee then return end
    if code == MOUSE_MIDDLE and hook.Run("ARK_Escouade_MoletteCourtePrise", lp) then
        moletteDepuis = moletteDepuis or CurTime()
        if CurTime() - moletteDepuis < PING_TENU then return end
    end
    moletteEnfoncee = true

    -- Curseur visible = le joueur est dans une interface, son appui ne s'adresse pas au jeu. Une touche du clavier
    -- peut aussi etre choisie : rien pendant qu'il ecrit (chat, console) ni quand un systeme a pris le clavier.
    if vgui.CursorVisible() or gui.IsGameUIVisible() then return end
    if lp:IsTyping() or gui.IsConsoleVisible() or Suspendu(lp) then return end

    -- Rien a marquer si l'on n'est ni en escouade ni relie par telepathie :
    -- inutile d'envoyer au serveur pour qu'il refuse. Le reseau Yamanaka a la
    -- meme radio que l'escouade (Slayn, 12 septembre) ; le serveur choisit
    -- les destinataires, le client ne fait que savoir s'il a quelqu'un a qui
    -- parler.
    if not ARK_SQUAD_PING.AQuiParler() then return end
    if not lp:Alive() then return end

    local finLigne = lp:EyePos() + lp:GetAimVector() * PING.PORTEE

    local tr = util.TraceLine({
        start  = lp:EyePos(),
        endpos = finLigne,
        filter = lp,
    })

    -- Sans impact, on marque le bout de la ligne de visee : viser le ciel doit
    -- quand meme designer une direction, pas ne rien faire.
    --
    -- `tr.endpos` N'EXISTE PAS dans un resultat de trace : c'est un champ
    -- d'ENTREE, pas de sortie. Il valait donc nil des qu'on ne touchait rien —
    -- viser le ciel, precisement le cas que le commentaire ci-dessus dit
    -- vouloir couvrir. `net.WriteVector(nil)` levait alors une erreur APRES le
    -- net.Start, laissant le message a moitie ouvert : le ping suivant se
    -- faisait jeter avec « A net message is already started ». Un joueur qui
    -- visait le ciel cassait donc aussi son ping d'apres.
    -- Releve en jeu le 22/08, 5 erreurs d'affilee sur le meme joueur.
    local pos = tr.HitPos or finLigne
    if not isvector(pos) then return end

    net.Start("ARK_Escouade_Ping")
        net.WriteVector(pos)
    net.SendToServer()
end)

-- ─────────────────────────── rendu ──────────────────────────────

local COL_OMBRE = Color(0, 0, 0, 230)
local sCol   = Color(255, 255, 255, 255)
local sOmbre = Color(0, 0, 0, 230)

local function Teinte(dst, src, a)
    dst.r, dst.g, dst.b = src.r, src.g, src.b
    dst.a = (src.a or 255) * a
    return dst
end

-- 19/12 : les 4 sommets sont reecrits a chaque appel au lieu de 5 tables neuves (2 losanges par marqueur et par image).
local POLY = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

local function Losange(x, y, r, col)
    -- Un losange plutot qu'un cercle : sa pointe basse designe le sol sans
    -- ambiguite, et sa silhouette ne se confond avec aucun element du HUD.
    draw.NoTexture()
    surface.SetDrawColor(col)
    local p1, p2, p3, p4 = POLY[1], POLY[2], POLY[3], POLY[4]
    p1.x, p1.y = x,     y - r
    p2.x, p2.y = x + r, y
    p3.x, p3.y = x,     y + r
    p4.x, p4.y = x - r, y
    surface.DrawPoly(POLY)
end

hook.Add("HUDPaint", "ARK_Escouade_PingDraw", function()
    if #pings == 0 then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    -- Plus d'escouade : les marqueurs designent des positions que l'on n'a plus
    -- a connaitre. On les efface au lieu de les laisser vivre jusqu'a
    -- expiration. C'est teste ici plutot que sur un evenement de sortie : il
    -- n'existe pas de signal client « tu as quitte », et l'etat de l'escouade
    -- est de toute facon relu a chaque frame.
    if not ARK_SQUAD_PING.AQuiParler() then
        pings = {}
        return
    end

    MajPolices()

    local now  = CurTime()
    local eye  = EyePos()
    local sw, sh = ScrW(), ScrH()
    local marge = S(48)

    for i = #pings, 1, -1 do
        local p = pings[i]

        if now >= p.fin then
            table.remove(pings, i)
        else
            -- Fondu de fin, plus une courte apparition : le marqueur se pose au
            -- lieu de surgir.
            local restant = p.fin - now
            local a = math.min(1, restant / PING.FONDU)
            a = a * math.min(1, (now - p.ne) / 0.15)

            local scr = p.pos:ToScreen()
            local dist = eye:Distance(p.pos)

            local x, y = scr.x, scr.y
            local horsChamp = (not scr.visible)
                or x < marge or x > sw - marge or y < marge or y > sh - marge

            if horsChamp then
                -- Derriere soi, ToScreen renvoie des coordonnees MIROIR : le
                -- marqueur se collerait au mauvais bord et enverrait chercher a
                -- l'oppose. On reconstruit donc la direction a la main.
                if not scr.visible then
                    x, y = sw - x, sh - y
                end

                local cx, cy = sw * 0.5, sh * 0.5
                local dx, dy = x - cx, y - cy
                local len = math.sqrt(dx * dx + dy * dy)
                if len < 1 then dx, dy, len = 0, -1, 1 end
                dx, dy = dx / len, dy / len

                -- Projection sur le rectangle utile de l'ecran.
                local ech = math.min((sw * 0.5 - marge) / math.max(math.abs(dx), 0.0001),
                                     (sh * 0.5 - marge) / math.max(math.abs(dy), 0.0001))
                x, y = cx + dx * ech, cy + dy * ech
            end

            local col = Teinte(sCol, p.col, a)

            Losange(x, y, S(9), col)
            Losange(x, y, S(4), Teinte(sOmbre, COL_OMBRE, a))

            local yTexte = y + S(16)
            if p.nom ~= "" then
                draw.SimpleText(p.nom, "ArkPing_Nom", x + 1, yTexte + 1,
                    Teinte(sOmbre, COL_OMBRE, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                draw.SimpleText(p.nom, "ArkPing_Nom", x, yTexte,
                    col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                yTexte = yTexte + S(22)
            end

            local txt = PING.Distance(dist)
            draw.SimpleText(txt, "ArkPing_Dist", x + 1, yTexte + 1,
                Teinte(sOmbre, COL_OMBRE, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText(txt, "ArkPing_Dist", x, yTexte,
                Teinte(sCol, color_white, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end
end)

