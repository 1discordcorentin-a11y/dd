-- oink.industries
-- lua source: addons/ark_duel/lua/autorun/client/cl_ark_duel.lua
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

-- ============================================================================
--  ARK_DUEL — CÔTÉ ÉCRAN. Une piste au-dessus des slots, et rien d'autre.
--
--  AUCUN PANNEAU. Pas de `vgui.Create`, pas de `MakePopup`, pas de curseur de
--  souris. Le joueur garde sa visée et continue de tourner pendant qu'il se
--  débat — c'est toute la différence avec `ARK_QTE`, fait pour le RP.
--
--  LA TOUCHE SE LIT SUR LE CLAVIER, PAS DANS LA COMMANDE DE MOUVEMENT.
--  `ark_core/stun/cl_stun.lua:25` retire `IN_JUMP` de la commande dès qu'un
--  joueur est étourdi — et une prison aqueuse étourdit. L'ordre des crochets
--  `CreateMove` n'étant pas garanti, le saut avait déjà disparu quand on le
--  lisait : marteler dans la bulle ne faisait rien du tout. On lit donc à la
--  source, avec `input.IsButtonDown`, hors de toute commande. Personne ne peut
--  nous la retirer.
--
--  C'est quand même un BIND et pas une touche en dur : on résout `+jump` une
--  fois par duel, donc celui qui a remappé son saut se débat avec sa touche.
--
--  ON PEINT AVEC NOTRE PROPRE HORLOGE. Le curseur avance ici sans rien
--  demander : il doit être fluide à l'image près. Le serveur, lui, refait le
--  même calcul quand l'appui lui arrive, corrigé de la latence — c'est LUI qui
--  juge. Les deux ne peuvent pas diverger : la position du curseur et celle de
--  la zone sont deux fonctions pures du temps et de la graine, partagées.
-- ============================================================================

if not CLIENT then return end

ARK_DUEL = ARK_DUEL or {}

local D = nil          -- le duel en cours, ou nil

-- ── Réception ───────────────────────────────────────────────────────────────

net.Receive("ARK_Duel_Ouvrir", function()
    D = {
        habit  = net.ReadString(),
        verbe  = net.ReadString(),
        fin    = RealTime() + net.ReadFloat(),
        graine = net.ReadUInt(20),
        total  = net.ReadUInt(4),

        etape     = 0,
        debutCran = RealTime(),
        muetJusqua = 0,
        flash     = 0,        -- +1 vient de réussir, -1 vient de rater
        eclat     = 0,        -- retombe tout seul
        sortie    = nil,
    }
end)

net.Receive("ARK_Duel_Cran", function()
    if not D then return end

    D.etape   = net.ReadUInt(4)
    local v   = net.ReadInt(3)

    -- ON RECALE NOTRE HORLOGE SUR L'ANNONCE. Le serveur a fait repartir le cran
    -- à l'instant où il a jugé ; nous, on le fait repartir quand on l'apprend.
    -- L'écart est d'une demi-latence — exactement ce que le serveur retranche
    -- ensuite pour juger notre prochain appui. Les deux erreurs s'annulent.
    D.debutCran = RealTime()
    D.flash     = v
    D.eclat     = 1

    if v < 0 then D.muetJusqua = RealTime() + ARK_DUEL.PENALITE end
end)

net.Receive("ARK_Duel_Fermer", function()
    if not D then return end
    local reussi = net.ReadBool()

    -- ON NE COUPE PAS SEC. La piste reste un tiers de seconde : sans ça le
    -- joueur ne sait pas si son dernier appui a servi, il voit juste quelque
    -- chose disparaître.
    D.sortie = { reussi = reussi, fin = RealTime() + 0.35 }
    if reussi then D.etape = D.total end
end)

-- ── L'appui ─────────────────────────────────────────────────────────────────

--- Le code de la touche liée au saut, résolu UNE fois par duel :
--- `input.LookupBinding` fouille la table des binds, ce n'est pas gratuit par
--- image (OPTIMISATION.md §2).
local function CodeTouche()
    if D.code then return D.code end

    local nom = input.LookupBinding("+jump")
    D.code = nom and input.GetKeyCode(nom) or KEY_SPACE
    if not D.code or D.code <= 0 then D.code = KEY_SPACE end
    D.nom = nom and string.upper(nom) or "ESPACE"
    return D.code
end

hook.Add("Think", "ARK_Duel_Appui", function()
    if not D then return end

    local t = RealTime()

    if D.sortie then
        if t > D.sortie.fin then D = nil end
        return
    end

    D.eclat = math.max(0, D.eclat - FrameTime() * 4)

    -- FRONT MONTANT, pas maintien : garder la touche enfoncée n'appuie qu'une
    -- fois. On vise, on ne s'appuie pas dessus.
    local bas = input.IsButtonDown(CodeTouche())
    if bas and not D.bas and t >= D.muetJusqua then
        -- ON N'ENVOIE QUE « J'AI APPUYÉ ». Pas la position du curseur : elle se
        -- falsifierait en une ligne, et le serveur sait la recalculer.
        net.Start("ARK_Duel_Appui")
        net.SendToServer()

        -- Le temps d'un aller-retour, on se tait : sinon un joueur rapide
        -- envoie trois appuis avant le premier verdict et en perd deux.
        D.muetJusqua = t + 0.12
    end
    D.bas = bas
end)

-- ── Le dessin ───────────────────────────────────────────────────────────────

--- Les slots de jutsu sont à `ScrH() - RSY(1080 - 997)` (ark_hud/cl_hud.lua) :
--- on se pose au-dessus, centré, là où l'œil du joueur passe déjà.
local function S(v) return math.floor(v * (ScrH() / 1080)) end

local COL_OMBRE = Color(0, 0, 0, 210)
local COL_TEXTE = Color(236, 240, 248, 255)
local COL_PALE  = Color(150, 162, 178, 255)

surface.CreateFont("ARK_Duel_Verbe", {
    font = "Chinese Rocks Rg", size = 26, weight = 600, antialias = true, extended = true,
})
surface.CreateFont("ARK_Duel_Touche", {
    font = "Chinese Rocks Rg", size = 22, weight = 800, antialias = true, extended = true,
})

local function Touche()
    CodeTouche()
    return D.nom or "ESPACE"
end

hook.Add("HUDPaint", "ARK_Duel_Piste", function()
    if not D then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local w, h = S(380), S(26)
    local x, y = ScrW() * 0.5 - w * 0.5, ScrH() - S(160)

    local a = 1
    if D.sortie then
        a = math.Clamp((D.sortie.fin - RealTime()) / 0.35, 0, 1)
    end

    -- Le curseur et la zone : les deux fonctions partagées, rien de plus.
    local ecoule  = RealTime() - D.debutCran
    local curseur = ARK_DUEL.Curseur(ecoule, D.etape)
    local zone    = ARK_DUEL.Zone(D.graine, D.etape)

    -- L'HABILLAGE NE FAIT QUE PEINDRE. Il reçoit la boîte et l'état ; il ne
    -- décide de rien, donc il ne peut rien casser.
    local habit = ARK_DUEL.Habits[D.habit] or ARK_DUEL.Habits["generique"]
    if habit and habit.Peindre then
        habit.Peindre(x, y, w, h, {
            curseur = curseur,
            zone    = zone,
            demi    = ARK_DUEL.ZONE_DEMI,
            etape   = D.etape,
            total   = D.total,
            alpha   = a,
            flash   = D.flash or 0,
            eclat   = D.eclat or 0,
            muet    = RealTime() < D.muetJusqua,
            reste   = math.Clamp((D.fin - RealTime()) / 4, 0, 1),
            reussi  = D.sortie and D.sortie.reussi or nil,
        })
    end

    if D.sortie then return end

    -- Le verbe et le compte de crans, communs à tous les habillages : ce sont
    -- eux qui disent QUOI FAIRE, et ça ne doit pas dépendre du dessin.
    local ty = y - S(26)
    local txt = D.verbe .. "   " .. D.etape .. " / " .. D.total
    draw.SimpleText(txt, "ARK_Duel_Verbe", x + w * 0.5 + 1, ty + 1,
        ColorAlpha(COL_OMBRE, 210 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(txt, "ARK_Duel_Verbe", x + w * 0.5, ty,
        ColorAlpha(COL_TEXTE, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- La pastille de touche, à gauche. Elle s'éteint pendant la pénalité :
    -- le joueur VOIT que sa touche est morte, il ne croit pas à un bug.
    local t = Touche()
    surface.SetFont("ARK_Duel_Touche")
    local tw = surface.GetTextSize(t)
    local bw, bh = math.max(tw + S(16), S(34)), S(28)
    local bx, by = x - bw - S(12), y + h * 0.5 - bh * 0.5

    draw.RoundedBox(S(5), bx, by, bw, bh, ColorAlpha(COL_OMBRE, 225 * a))
    draw.SimpleText(t, "ARK_Duel_Touche", bx + bw * 0.5, by + bh * 0.5,
        ColorAlpha(RealTime() < D.muetJusqua and COL_PALE or COL_TEXTE,
            (RealTime() < D.muetJusqua and 120 or 255) * a),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

--- Un changement de carte ne doit pas laisser une piste collée à l'écran.
hook.Add("ShutDown", "ARK_Duel_Fin", function() D = nil end)

