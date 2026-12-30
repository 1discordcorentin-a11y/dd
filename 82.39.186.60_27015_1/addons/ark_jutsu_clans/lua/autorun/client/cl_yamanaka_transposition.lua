-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_yamanaka_transposition.lua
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

-- Transposition Yamanaka — mise en scene client.
--
-- Deux roles opposes a servir depuis le meme fichier :
--   LANCEUR : sa vue quitte son corps et suit le corps possede. C'est ce qui
--             donne le sentiment d'etre passe de l'autre cote.
--   CIBLE   : sa vue reste sur son propre corps, qu'elle voit agir sans elle.
--
-- Aucune logique de jeu ici : le serveur reste seul juge de qui possede qui.
-- Ce fichier ne fait que regarder deux variables reseau et dessiner.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local possessing = false     -- je suis le lanceur
local possessed  = false     -- je suis le corps
local other      = NULL      -- l'autre entite du lien
local debutMessage = nil     -- reception du message de debut (filet de fin)

-- Etat du QTE de liberation. Declare ICI et non a cote de son rendu : le
-- receveur d'etat ci-dessous doit pouvoir le remettre a zero, et une declaration
-- plus basse lui aurait fait capturer un global inexistant (reset silencieusement
-- mort).
local qte = {
    seq      = {},
    progress = 0,
    event    = 0,     -- 1 = sequence reussie, 2 = erreur
    eventAt  = 0,     -- horloge du dernier evenement, pour les flashs
    shownAt  = 0,     -- apparition de la sequence courante (fondu d'entree)
}

-- Teinte mentale du clan.
local TINT = Color(150, 90, 190)

-- Police dediee. On n'emprunte pas celle d'un autre addon : si ark_hud change ou
-- se charge apres nous, un nom de police inconnu fait tomber tout le HUDPaint.
local FONT = "ArkYamanaka_Msg"
surface.CreateFont(FONT, {
    font      = "Chinese Rocks Rg",
    extended  = true,
    size      = math.max(16, ScrH() / 1080 * 22),
    weight    = 600,
    antialias = true,
})

net.Receive("ARK_Yamanaka_State", function()
    local active = net.ReadBool()
    local ent    = net.ReadEntity()

    if not active then
        possessing, possessed, other = false, false, NULL
        debutMessage = nil
        -- Le combat mental est termine : rien ne doit en rester a l'ecran, et
        -- surtout pas une vieille sequence au debut de la possession suivante.
        if qte then qte.seq, qte.progress, qte.event = {}, 0, 0 end
        return
    end

    -- LE MESSAGE FAIT FOI, ROLE COMPRIS. On le deduisait des variables reseau,
    -- qui arrivent APRES le message : a la fin, leur valeur perimee rallumait
    -- la vue de possession, et le lanceur restait dans les yeux du corps
    -- pendant que la cible, libre, le frappait (report du 03/11/2026).
    local lanceur = net.ReadBool()
    other        = ent
    possessing   = lanceur
    possessed    = not lanceur
    debutMessage = CurTime()
end)

-- FILET SEULEMENT : il ETEINT, il ne rallume jamais. Le message ci-dessus fait
-- foi (il est fiable et arrive avant les variables reseau). On n'eteint d'apres
-- les variables que si elles disent « fini » depuis plus de 3 s apres le debut :
-- message de fin perdu, ou mort du joueur.
timer.Create("ARK_Yamanaka_ResyncCl", 0.25, 0, function()
    if not (possessing or possessed) then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local fini = not lp:Alive()
        or (debutMessage and CurTime() - debutMessage > 3
            and not lp:GetNWBool("Ark_Yam_Possessing", false)
            and not lp:GetNWBool("Ark_Yam_Possessed", false))
    if fini then
        possessing, possessed, other, debutMessage = false, false, NULL, nil
        if qte then qte.seq, qte.progress, qte.event = {}, 0, 0 end
        return
    end

    -- L'autre entite pouvait arriver invalide avec le message (pas encore connue
    -- du client) : on la complete, sans jamais rallumer la possession.
    if not IsValid(other) then
        other = lp:GetNWEntity(possessing and "Ark_Yam_Body" or "Ark_Yam_Caster", NULL)
    end
end)

-- ───────────────────────────────────────────────────────────────
-- Vue
-- ───────────────────────────────────────────────────────────────
-- On n'utilise PAS SetViewEntity : il courtcircuiterait toute la pile camera du
-- projet (ArkCam_CalcView s'arrete des que la vue n'est plus celle du joueur
-- local), et le HUD suivrait mal. Une vue calculee reste sous notre controle.
local VIEW_BACK = 70
local VIEW_UP   = 12

-- Position lissee de la camera, conservee entre les frames.
local smoothPos = nil

hook.Add("CalcView", "ARK_Yamanaka_View", function(ply, pos, ang, fov)
    if not possessing then return end
    if not IsValid(other) then
        smoothPos = nil
        return
    end

    -- ANGLES LOCAUX, ET SURTOUT PAS other:EyeAngles().
    -- Le corps possede est une entite DISTANTE : ses angles sont ceux que le
    -- serveur a renvoyes, donc en retard d'un aller-retour reseau complet. Les
    -- utiliser pour la camera faisait passer chaque mouvement de souris par le
    -- serveur avant d'etre visible — c'est exactement la latence ressentie.
    -- Nos propres angles de vue sont locaux et instantanes, et ce sont EUX que
    -- le serveur applique ensuite au corps : la camera et le corps visent donc
    -- la meme chose, sans attendre la reponse.
    local aim = ply:EyeAngles()

    -- La POSITION, elle, reste celle du corps et ne peut pas etre devinee : elle
    -- arrive interpolee, avec le retard du reseau. On la compense en projetant le
    -- corps le long de sa vitesse courante, du montant exact de ce retard. Le
    -- resultat colle a l'endroit ou le corps se trouve REELLEMENT a l'instant t.
    local lag = math.Clamp((ply:Ping() or 0) / 1000, 0, 0.25)
    local eye = other:EyePos() + other:GetVelocity() * lag

    -- Lissage court : absorbe les a-coups d'interpolation sans ajouter de retard
    -- perceptible. Reinitialise sur un saut de position (teleport, respawn) pour
    -- ne pas traverser la carte en glissant.
    if smoothPos and smoothPos:DistToSqr(eye) < 250000 then
        smoothPos = LerpVector(math.Clamp(FrameTime() * 25, 0, 1), smoothPos, eye)
    else
        smoothPos = eye
    end

    local want = smoothPos - aim:Forward() * VIEW_BACK + aim:Up() * VIEW_UP

    -- Anti-encastrement : si le recul traverse un mur, on se recolle au corps.
    local tr = util.TraceHull({
        start  = smoothPos,
        endpos = want,
        mins   = Vector(-8, -8, -8),
        maxs   = Vector(8, 8, 8),
        filter = { other, ply },
        mask   = MASK_SOLID,
    })

    return {
        origin       = tr.Hit and tr.HitPos or want,
        angles       = aim,
        fov          = (ARK_CamFov and ARK_CamFov(fov) or fov),
        drawviewer   = true,
    }
end)

-- PARITE DE PREDICTION cote lanceur.
-- Le serveur vide deja la commande du lanceur (son corps est inerte), mais son
-- client, lui, continue de predire un deplacement normal. Le desaccord provoque
-- une correction a chaque tick, et ces corrections sont ressenties comme des
-- saccades. En vidant aussi la commande localement, client et serveur disent la
-- meme chose et il n'y a plus rien a corriger.
-- NE JAMAIS VIDER LA COMMANDE DU LANCEUR ICI.
--
-- CreateMove tourne cote CLIENT, AVANT l'envoi de la commande au serveur. Vider
-- les touches a cet endroit ne "met pas le corps du lanceur au repos" : ca
-- supprime l'entree A LA SOURCE. Le serveur ne recevait donc plus rien a
-- relayer, et le corps possede ne pouvait plus ni se deplacer, ni sauter, ni
-- declencher quoi que ce soit.
--
-- Le corps du lanceur est deja neutralise cote serveur (Ark_CombatFrozen, plus
-- le nettoyage de sa commande dans StartCommand APRES lecture de ses touches).
-- Il n'y a rien a faire de plus ici, et surtout rien a retirer.
hook.Remove("CreateMove", "ARK_Yamanaka_CasterParity")

-- Le lanceur doit voir le corps qu'il pilote, et la cible doit se voir agir.
hook.Add("ShouldDrawLocalPlayer", "ARK_Yamanaka_DrawSelf", function()
    if possessing or possessed then return true end
end)

-- Le corps du lanceur ne marche pas : ses pas ne doivent pas resonner.
hook.Add("PlayerFootstep", "ARK_Yamanaka_MuteCaster", function(ply)
    if possessing and ply == LocalPlayer() then return true end
end)

-- Teinte violette discrete, des deux cotes : l'esprit n'est pas a sa place.
hook.Add("RenderScreenspaceEffects", "ARK_Yamanaka_Tint", function()
    if not (possessing or possessed) then return end

    DrawColorModify({
        ["$pp_colour_addr"]        = 0.04,
        ["$pp_colour_addg"]        = 0,
        ["$pp_colour_addb"]        = 0.07,
        ["$pp_colour_brightness"]  = 0,
        ["$pp_colour_contrast"]    = 1.03,
        ["$pp_colour_colour"]      = 0.75,
        ["$pp_colour_mulr"]        = 0,
        ["$pp_colour_mulg"]        = 0,
        ["$pp_colour_mulb"]        = 0,
    })
end)

-- ───────────────────────────────────────────────────────────────
-- QTE de liberation (ecran du possede)
-- ───────────────────────────────────────────────────────────────
-- Le combat mental de la cible : reproduire les sequences de directions que le
-- serveur lui impose. Tout ici est de l'AFFICHAGE — la sequence, la progression
-- et les points viennent du serveur, ce panneau ne fait que les mettre en scene.

net.Receive("ARK_Yamanaka_QTE", function()
    local event = net.ReadUInt(2)
    local len   = net.ReadUInt(4)

    local seq = {}
    for i = 1, len do seq[i] = net.ReadUInt(3) end
    local progress = net.ReadUInt(4)

    -- Une sequence neuve (reussite, ou premiere) merite son fondu d'entree.
    if event == 1 or #qte.seq == 0 then qte.shownAt = RealTime() end

    qte.seq      = seq
    qte.progress = progress
    if event ~= 0 then
        qte.event   = event
        qte.eventAt = RealTime()
    end

    -- Retour sonore : leger, local, different selon l'issue.
    if event == 1 then
        surface.PlaySound("buttons/button14.wav")
    elseif event == 2 then
        surface.PlaySound("buttons/button10.wav")
    end
end)

-- Fleche directionnelle pleine, dessinee en polygone : nette a toute resolution,
-- aucun materiau a livrer. dir : 1 = haut, 2 = bas, 3 = gauche, 4 = droite.
local function DrawArrow(cx, cy, s, dir, col)
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    draw.NoTexture()

    local pts
    if dir == 1 then
        pts = { { x = cx, y = cy - s }, { x = cx + s * 0.8, y = cy + s * 0.6 }, { x = cx - s * 0.8, y = cy + s * 0.6 } }
    elseif dir == 2 then
        pts = { { x = cx - s * 0.8, y = cy - s * 0.6 }, { x = cx + s * 0.8, y = cy - s * 0.6 }, { x = cx, y = cy + s } }
    elseif dir == 3 then
        pts = { { x = cx - s, y = cy }, { x = cx + s * 0.6, y = cy - s * 0.8 }, { x = cx + s * 0.6, y = cy + s * 0.8 } }
    else
        pts = { { x = cx + s, y = cy }, { x = cx - s * 0.6, y = cy + s * 0.8 }, { x = cx - s * 0.6, y = cy - s * 0.8 } }
    end

    surface.DrawPoly(pts)
end

local COL_DONE    = Color(196, 140, 255)   -- pas valides : violet lumineux
local COL_CURRENT = Color(240, 226, 255)   -- pas attendu : blanc violace, pulse
local COL_NEXT    = Color(110, 96, 130)    -- pas a venir : en retrait
local COL_FAIL    = Color(235, 80, 80)

local function DrawQTE()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local now   = RealTime()
    local count = #qte.seq
    if count == 0 then return end

    local cell, gap = 52, 14
    local panelW = count * cell + (count - 1) * gap + 60
    local panelH = 150
    local cx     = ScrW() * 0.5
    local py     = ScrH() * 0.70

    -- Secousse sur erreur : amortie, courte — l'emprise qui se resserre.
    local shake = 0
    if qte.event == 2 then
        local t = now - qte.eventAt
        if t < 0.35 then
            shake = math.sin(t * 55) * (1 - t / 0.35) * 9
        end
    end
    local px = cx - panelW * 0.5 + shake

    -- Fondu d'entree de la sequence.
    local appear = math.Clamp((now - qte.shownAt) / 0.25, 0, 1)

    -- Panneau : verre sombre, liseret violet.
    draw.RoundedBox(10, px, py, panelW, panelH, Color(12, 8, 18, 195 * appear))
    surface.SetDrawColor(TINT.r, TINT.g, TINT.b, 130 * appear)
    surface.DrawOutlinedRect(px, py, panelW, panelH, 2)

    draw.SimpleText("ESPRIT ENVAHI", FONT, cx + shake, py + 20,
        Color(226, 205, 250, 255 * appear), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("Reproduisez la séquence (Z Q S D) pour briser l'emprise",
        FONT, cx + shake, py + 42,
        Color(168, 150, 190, 220 * appear), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Les cases de la sequence.
    local y0 = py + 62
    for i = 1, count do
        local x0 = px + 30 + (i - 1) * (cell + gap)
        local mid_x, mid_y = x0 + cell * 0.5, y0 + cell * 0.5

        local done    = i <= qte.progress
        local current = i == qte.progress + 1

        local boxCol, arrCol
        if done then
            boxCol = Color(52, 30, 78, 235)
            arrCol = COL_DONE
        elseif current then
            -- Pulsation du pas attendu : impossible de se tromper de case.
            local pulse = 0.5 + 0.5 * math.sin(now * 7)
            boxCol = Color(34 + 26 * pulse, 22 + 18 * pulse, 52 + 34 * pulse, 235)
            arrCol = Color(COL_CURRENT.r, COL_CURRENT.g, COL_CURRENT.b, 170 + 85 * pulse)
        else
            boxCol = Color(20, 16, 30, 200)
            arrCol = COL_NEXT
        end

        -- Flash d'erreur : toute la sequence s'embrase en rouge.
        if qte.event == 2 and (now - qte.eventAt) < 0.35 then
            arrCol = COL_FAIL
        end

        boxCol.a = boxCol.a * appear
        draw.RoundedBox(8, x0, y0, cell, cell, boxCol)

        if current then
            surface.SetDrawColor(arrCol.r, arrCol.g, arrCol.b, 200 * appear)
            surface.DrawOutlinedRect(x0 - 2, y0 - 2, cell + 4, cell + 4, 2)
        end

        DrawArrow(mid_x, mid_y, cell * 0.28,
            qte.seq[i], Color(arrCol.r, arrCol.g, arrCol.b, (arrCol.a or 255) * appear))
    end

    -- Onde de reussite : un anneau qui traverse le panneau.
    if qte.event == 1 then
        local t = now - qte.eventAt
        if t < 0.45 then
            local a = 200 * (1 - t / 0.45)
            surface.SetDrawColor(220, 190, 255, a)
            surface.DrawOutlinedRect(px - t * 90, py - t * 60,
                panelW + t * 180, panelH + t * 120, 2)
        end
    end

    -- Jauge de volonte.
    local frac = math.Clamp(lp:GetNWFloat("Ark_Yam_Resist", 0), 0, 1)
    local gw, gh = panelW - 60, 9
    local gx, gy = px + 30, py + panelH - 24

    draw.RoundedBox(4, gx, gy, gw, gh, Color(28, 20, 40, 230 * appear))
    if frac > 0 then
        draw.RoundedBox(4, gx, gy, math.max(6, gw * frac), gh,
            Color(TINT.r + 40 * frac, TINT.g, TINT.b, 245 * appear))
    end

    -- La jauge suit la progression DANS la sequence, et terminer celle-ci libere :
    -- le libelle doit donc annoncer une progression, pas une "volonte" qui
    -- laisserait croire a une jauge a remplir sur plusieurs sequences.
    draw.SimpleText(string.format("Libération  %d / %d", qte.progress, count),
        FONT, cx + shake, gy - 12,
        Color(205, 185, 235, 210 * appear), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "ARK_Yamanaka_HUD", function()
    if possessed then DrawQTE() end
end)

-- CE QTE SE DECLARE AU MOTEUR ARK_QTE.
--
-- Il est dessine ici, dans le HUD, et pas par le panneau d'ark_qte : sans cette
-- declaration, ARK_QTE.IsActive() repondait faux pendant le combat mental, et
-- les effets d'ecran qui savent s'effacer devant un QTE (boue Deiton, encre
-- Inkuton, voiles ARK_FX...) continuaient de se dessiner par-dessus la
-- sequence. Il compte comme ouvert des qu'une sequence est a l'ecran du possede.
-- ark_qte peut se charger apres ce fichier : on cree sa table au besoin, il la
-- garde telle quelle.
ARK_QTE = ARK_QTE or {}
ARK_QTE.Externes = ARK_QTE.Externes or {}
ARK_QTE.Externes.yamanaka_transposition = function()
    return possessed and #qte.seq > 0
end

-- Le lanceur ne doit pas croire que son corps est en securite : il est immobile
-- et prend des degats amplifies pendant toute la technique.
hook.Add("HUDPaint", "ARK_Yamanaka_CasterWarn", function()
    if not possessing then return end

    draw.SimpleText("Votre corps est sans défense",
        FONT, ScrW() * 0.5, ScrH() * 0.82,
        Color(230, 170, 170, 230), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

