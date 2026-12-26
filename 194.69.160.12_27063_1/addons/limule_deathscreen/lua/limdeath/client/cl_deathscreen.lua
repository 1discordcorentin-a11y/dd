-- oink.industries
-- lua source: addons/limule_deathscreen/lua/limdeath/client/cl_deathscreen.lua
--[[ limule_deathscreen — l'écran de mort. CLIENT.

     Refait le 10/11 avec les primitives de LimuleLib v3 seulement, pour tout ce qui est écrit : textes en UI.TextMid
     avec UI.Font, citation coupée par UI.Wrap, jauge du maintien en UI.RoundRect, tailles en UI.S (repère 1080p),
     rouge de l'éclair lu dans UI.Colors.Bad au moment de dessiner. Avant : polices et échelle de l'ancienne lib (v2),
     une police italique créée ici, capitales espacées dessinées lettre par lettre.

     La mise en scène validée ne change pas : agonie à la première personne, le noir tombe, puis le titre, la phrase
     de la cause, le décompte (ou le maintien de la touche avec sa jauge qui grandit depuis le centre) et la citation
     en pied d'écran, chacun à sa place et à son moment. Les textes sont écrits en casse normale (plus de capitales
     espacées) : le titre garde sa taille, les lignes en dessous sont à la taille de lecture.
     Les textes sont posés sur le noir de l'écran, pas sur une surface du thème : blanc plus ou moins estompé, et
     non UI.Colors.Text (qui devient sombre avec le thème clair).

     Le noir, la vignette, l'éclair rouge et le voile blanc restent des aplats du moteur : ce sont des effets
     d'écran, pas de l'interface. Dessiné en PostRenderVGUI, comme avant, pour passer au-dessus des panneaux.
     Avec cl_drawhud 0, plus aucun texte ni jauge ; le noir reste (il cache le champ de bataille au mort).
     Sans la lib v3 : les mêmes textes en police du jeu, sans erreur.

     Plus aucun appel à l'ancienne lib : les deux messages réseau gardent leur nom et passent par net.* . ]]--

local C = LimDeath.Config

-- Limule.UI avec ce dont l'écran a besoin (couleurs lues dans UI.Colors au moment de dessiner, jamais copiées ici).
local function UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Bad and UI.RoundRect and UI.Font and UI.S and UI.TextMid and UI.TextW
        and UI.Wrap and UI.LineH and UI.Alpha and UI.Mix) then
        return nil
    end
    return UI
end
LimDeath.UIv3 = UIv3

-- Version anglaise (lbdh_langue) : traduit un texte avant de le couper en lignes ou de l'assembler.
local function T(texte)
    local L = LBDH_Langue
    if L and L.T then return L.T(texte) end
    return texte
end

local cvHud = GetConVar("cl_drawhud")

-- Rechargement à chaud : la police italique de l'ancien fichier suivait la famille de l'ancienne lib, et le voile
-- blanc avait son propre crochet (il est maintenant dessiné à la suite de l'écran, dans le même).
hook.Remove("LimuleLib.FontFamilyChanged", "LimDeath_QuoteFont")
hook.Remove("PostRenderVGUI", "LimDeath_Flash")

local S = {
    shown     = false,
    anim      = 0,
    start     = 0,
    readyAt   = 0,
    data      = nil,
    quote     = nil,
    cause     = nil,
    lastSec   = -1,
    readyDone = false,
    textDone  = false,
    hold      = 0,
    armed     = false,
    requested = false,
    white     = 0,
}

--[[ Helpers de dessin ]]--

local function ease(x)
    return 1 - math.pow(1 - math.Clamp(x, 0, 1), 3)
end

local function stage(t, at, dur)
    return math.Clamp((t - at) / (dur or 0.45), 0, 1)
end

-- Blanc des textes sur le noir : plein (titre, action), estompé (citation), discret (étiquette, auteur).
local PLEIN, ESTOMPE, DISCRET = 230, 160, 125

--[[ Rôle d'un texte -> taille et graisse de UI.Font, puis police du jeu pour le repli sans la lib.
     Tous les textes sont aux tailles mesurées en jeu (13, 14, 20, 24), sauf deux, et seulement tant que le réglage
     BigTitle est vrai (sh_config.lua) : le titre (56) et les chiffres du décompte (40), pour garder le grand titre
     validé. En 1080p cela fait 76 et 55 pixels. Le banc en jeu du 06/11 a trouvé Manrope propre de 24 à 38 pixels ;
     au-delà rien n'a été mesuré : exception à contrôler en jeu et à faire accepter. Avec BigTitle à false, titre et
     chiffres passent en 24 et plus aucune taille ne sort de la liste. ]]
local ITALIQUE = { italic = true }
local ROLES = {
    cause    = { 20, 600, "Trebuchet24" },
    action   = { 20, 600, "Trebuchet24" },
    libelle  = { 14, 600, "Trebuchet18" },
    nombre   = { 40, 700, "DermaLarge" },
    nombre24 = { 24, 700, "DermaLarge" },
    citation = { 14, 500, "Trebuchet18", ITALIQUE },
    auteur   = { 13, 600, "DermaDefault" },
}
-- Le titre prend la plus grande taille où il tient dans l'écran (un titre réglé plus long, ou sa traduction).
local TAILLES_TITRE = { 56, 48, 40, 32, 24 }
local TAILLES_MESUREES = { 24 }
local TITRE_REPLI = "DermaLarge"

local function GrandTitre()
    return C.BigTitle ~= false
end

local function Police(UI, role)
    local r = ROLES[role]
    if not UI then return r[3] end
    return UI.Font(r[1], r[2], r[4])
end

local function PoliceTitre(UI, txt, largeur)
    if not UI then return TITRE_REPLI end
    local police
    for _, taille in ipairs(GrandTitre() and TAILLES_TITRE or TAILLES_MESUREES) do
        police = UI.Font(taille, 700)
        if UI.TextW(txt, police) <= largeur then break end
    end
    return police
end

-- Sans la lib seulement : coupe entre les mots, comme UI.Wrap.
local function CouperMots(texte, police, largeur)
    local lignes, ligne = {}, ""

    surface.SetFont(police)
    for mot in string.gmatch(texte, "%S+") do
        local essai = ligne == "" and mot or (ligne .. " " .. mot)
        if ligne ~= "" and surface.GetTextSize(essai) > largeur then
            lignes[#lignes + 1] = ligne
            ligne = mot
        else
            ligne = essai
        end
    end
    lignes[#lignes + 1] = ligne
    return lignes
end

-- Pixels écran d'une valeur pensée pour 1080p.
local function Px(UI, px)
    if UI then return UI.S(px) end
    return math.Round(px * ScrH() / 1080)
end

-- Texte centré sur x, centré à l'œil sur cy, en blanc à l'opacité `alpha` (0 à 255).
local BLANC_REPLI = Color(255, 255, 255)
local function Ecrire(UI, txt, police, x, cy, alpha)
    if UI then
        UI.TextMid(txt, police, x, cy, UI.Alpha(color_white, alpha), TEXT_ALIGN_CENTER)
    else
        BLANC_REPLI.a = math.Clamp(alpha, 0, 255)
        draw.SimpleText(txt, police, x, cy, BLANC_REPLI, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- Vignette sur les 4 bords. `spread` referme le tunnel pendant l'agonie.
local function vignette(a, spread)
    local W, H = ScrW(), ScrH()
    local steps = 22
    local bh, bw = H * 0.34 * spread, W * 0.24 * spread

    for i = 0, steps - 1 do
        local f = (1 - i / steps) ^ 2
        surface.SetDrawColor(0, 0, 0, a * f)

        -- Bornes entieres : sinon les bandes se chevauchent d'un pixel.
        local v0, v1 = math.floor(bh * i / steps), math.floor(bh * (i + 1) / steps)
        local hv = math.max(v1 - v0, 1)
        surface.DrawRect(0, v0, W, hv)
        surface.DrawRect(0, H - v1, W, hv)

        local u0, u1 = math.floor(bw * i / steps), math.floor(bw * (i + 1) / steps)
        local hu = math.max(u1 - u0, 1)
        surface.DrawRect(u0, 0, hu, H)
        surface.DrawRect(W - u1, 0, hu, H)
    end
end

--[[ Ouverture / fermeture ]]--

function LimDeath.Open(data)
    S.data      = data
    S.shown     = true
    S.start     = RealTime()
    S.readyAt   = RealTime() + (data.manage and (data.delay or 0) or 0)
    S.lastSec   = -1
    S.readyDone = not data.manage
    S.textDone  = false
    S.hold      = 0
    S.armed     = false
    S.requested = false

    -- Tirees une fois, sinon elles changeraient a chaque frame.
    local q = C.Quotes
    S.quote = (istable(q) and #q > 0) and q[math.random(#q)] or nil

    local list = (C.Causes or {})[data.cause] or (C.Causes or {}).unknown
    if istable(list) then
        S.cause = #list > 0 and list[math.random(#list)] or ""
    else
        S.cause = list or ""
    end

    LimDeath.PlaySound("Death")
end

function LimDeath.Close()
    if not S.shown then return end

    S.shown = false
    S.data = nil
    S.hold = 0

    LimDeath.StopAmbient()
end

-- Mêmes noms de messages qu'avant (déclarés par le serveur, sv_death.lua).
net.Receive("LimDeath.Died", function()
    local d = {}
    d.cause  = net.ReadString()
    d.manage = net.ReadBool()
    d.delay  = net.ReadUInt(8)

    LimDeath.Open(d)
end)

--[[ Cascade et maintien ]]--

-- Espace en dur : LookupBinding ne rend qu'un seul bind, donc avec le saut sur plusieurs touches on surveillait parfois la mauvaise.
local RESPAWN_KEY = KEY_SPACE
local RESPAWN_KEY_LABEL = "Espace"

local function holdFraction()
    return math.Clamp(S.hold / math.max(C.HoldTime, 0.05), 0, 1)
end

-- Apparitions, en secondes apres le noir complet. Le titre est a 0.
local AT_CAUSE     = 1.40
local AT_COUNTDOWN = 1.70
local AT_QUOTE     = 2.05

local function causeAt()
    return C.BlackoutDelay + C.BlackoutTime + AT_CAUSE
end

hook.Add("Think", "LimDeath_Hold", function()
    if not S.shown or not S.data then return end

    local d = S.data
    local ready = d.manage and RealTime() >= S.readyAt

    if d.manage then
        if ready then
            if not S.readyDone then
                S.readyDone = true
                LimDeath.PlaySound("Ready")
            end
        else
            local sec = math.ceil(S.readyAt - RealTime())
            if sec <= 5 and sec ~= S.lastSec then
                S.lastSec = sec
                LimDeath.PlaySound("Tick")
            end
        end
    end

    -- Son des textes cale sur la ligne "tue par", l'ambiance prend sa suite.
    if not S.textDone then
        local at = tonumber(C.SoundTextDelay) or 0
        if at <= 0 then at = causeAt() end

        if RealTime() - S.start >= at then
            S.textDone = true
            LimDeath.PlaySound("Text")
            LimDeath.StartAmbient(LimDeath.SoundLength("Text"))
        end
    end

    if S.requested then return end

    if not ready or not C.HoldToRespawn then
        S.hold = math.max(S.hold - FrameTime() * 3, 0)
        return
    end

    local down = input.IsKeyDown(RESPAWN_KEY)

    -- Appui neuf exige : sinon un joueur qui saute en mourant repart aussitot.
    if not down then S.armed = true end
    if not S.armed then return end

    if down then
        S.hold = S.hold + FrameTime()
        if S.hold >= C.HoldTime then
            -- Une seule demande par mort (S.requested) ; le serveur revalide le délai et borne la cadence.
            S.requested = true
            LimDeath.PlaySound("Respawn")

            net.Start("LimDeath.Respawn")
            net.SendToServer()
        end
    else
        S.hold = math.max(S.hold - FrameTime() * 2.5, 0)
    end
end)

--[[ Blocs de contenu. `y` = haut du bloc, `a` = opacité de 0 à 1. ]]--

-- Une seule phrase, la cause. Jamais de nom : mourir sous une balle de joueur se raconte comme mourir sous un obus.
local function drawCause(UI, cx, y, a)
    Ecrire(UI, T(S.cause or ""), Police(UI, "cause"), cx, y, PLEIN * a)
end

-- La citation remonte quand elle prend plusieurs lignes : l'auteur reste à sa place en pied d'écran.
local function drawQuote(UI, cx, y, a, q)
    local police = Police(UI, "citation")
    local texte = "« " .. T(q.text) .. " »"
    local lignes, hl

    if UI then
        lignes = UI.Wrap(texte, police, math.min(ScrW() - UI.S(160), UI.S(760)))
        hl = UI.LineH(police)
    else
        lignes = CouperMots(texte, police, math.min(ScrW() - Px(nil, 160), Px(nil, 760)))
        hl = draw.GetFontHeight(police)
    end

    local n = #lignes
    for i = 1, n do
        Ecrire(UI, lignes[i], police, cx, y + hl / 2 - (n - i) * hl, ESTOMPE * a)
    end

    if q.author and q.author ~= "" then
        Ecrire(UI, "— " .. T(q.author), Police(UI, "auteur"), cx, y + hl + Px(UI, 18), DISCRET * a)
    end
end

local function drawCountdown(UI, cx, y, a, d)
    local left = math.max(S.readyAt - RealTime(), 0)

    if d.manage and left > 0 then
        Ecrire(UI, T("Retour au front dans"), Police(UI, "libelle"), cx, y + Px(UI, 8), DISCRET * a)
        Ecrire(UI, string.format("%02d", math.ceil(left)), Police(UI, GrandTitre() and "nombre" or "nombre24"),
            cx, y + Px(UI, 50), PLEIN * a)
        return
    end

    local touche = T(RESPAWN_KEY_LABEL)

    if d.manage and C.HoldToRespawn then
        local verbe = S.requested and T("Retour au combat") or string.format(T("Maintenez [ %s ]"), touche)
        Ecrire(UI, verbe, Police(UI, "action"), cx, y + Px(UI, 32), PLEIN * a)

        -- Jauge sans rail : elle grandit depuis le centre, et recule si on relache.
        local hf = holdFraction()
        if hf > 0 then
            local bh = Px(UI, 6)
            local w = math.max(Px(UI, 316) * hf, bh)
            if UI then
                UI.RoundRect(cx - w / 2, y + Px(UI, 66), w, bh, bh, UI.Alpha(color_white, PLEIN * a))
            else
                -- sans la lib : la même jauge, à bouts droits
                surface.SetDrawColor(255, 255, 255, PLEIN * a)
                surface.DrawRect(math.Round(cx - w / 2), y + Px(UI, 66), math.Round(w), bh)
            end
        end
        return
    end

    Ecrire(UI, string.format(T("Appuyez sur [ %s ] pour repartir au combat"), touche), Police(UI, "action"),
        cx, y + Px(UI, 32), PLEIN * a)
end

--[[ Rendu ]]--

-- Rouge de l'éclair à l'instant de la mort : celui du thème, assombri (sans la lib, le rouge d'avant).
local SANG_REPLI = Color(158, 42, 34)

local function drawScreen()
    local ply = LocalPlayer()

    -- Le serveur n'envoie rien au respawn : on ferme des que le joueur revit.
    if S.shown and IsValid(ply) and ply:Alive() and RealTime() - S.start > 0.5 then
        LimDeath.Close()
    end

    S.anim = math.Approach(S.anim, S.shown and 1 or 0, FrameTime() * (S.shown and 1.2 or 2.5))
    if S.anim <= 0.001 then return end

    local UI = UIv3()
    local a = S.anim
    local d = S.data
    local W, H = ScrW(), ScrH()
    local t = RealTime() - S.start

    -- Agonie dans le jeu, puis le noir tombe et l'ecran se construit dessus.
    local dying = math.Clamp(t / math.max(C.BlackoutDelay, 0.01), 0, 1)
    local black = ease(math.Clamp((t - C.BlackoutDelay) / math.max(C.BlackoutTime, 0.01), 0, 1))

    local flash = 1 - math.Clamp(t / 0.55, 0, 1)
    if flash > 0 then
        local sang = UI and UI.Mix(color_black, UI.Colors.Bad, 0.66) or SANG_REPLI
        surface.SetDrawColor(sang.r, sang.g, sang.b, 130 * flash * a)
        surface.DrawRect(0, 0, W, H)
    end

    -- Inutile une fois le noir opaque : elle serait recouverte.
    if black < 1 then vignette((110 + 60 * dying) * a, 0.5 + 0.5 * dying) end

    surface.SetDrawColor(0, 0, 0, 255 * black * a)
    surface.DrawRect(0, 0, W, H)

    if black <= 0 then return end
    if not d then return end

    -- Affichage coupé par le joueur : le noir reste, plus rien n'est écrit dessus.
    cvHud = cvHud or GetConVar("cl_drawhud")
    if cvHud and not cvHud:GetBool() then return end

    t = t - (C.BlackoutDelay + C.BlackoutTime)
    if t < 0 then return end

    local cx = W / 2
    local titleY = H * 0.34

    local tt = ease(stage(t, 0, 0.5))
    if tt > 0 then
        local titre = T(C.Title or "")
        Ecrire(UI, titre, PoliceTitre(UI, titre, W - Px(UI, 80)), cx, titleY + Px(UI, 38), 255 * tt * a)
    end

    if C.ShowCause then
        local bt = ease(stage(t, AT_CAUSE))
        if bt > 0 then drawCause(UI, cx, titleY + Px(UI, 124), bt * a) end
    end

    local dt = ease(stage(t, AT_COUNTDOWN))
    if dt > 0 then drawCountdown(UI, cx, H * 0.68, dt * a, d) end

    if C.ShowQuote and S.quote then
        local qt = ease(stage(t, AT_QUOTE))
        if qt > 0 then drawQuote(UI, cx, H * 0.865, qt * a, S.quote) end
    end
end

--[[ Voile blanc. Dessiné après l'écran, dans le même crochet : il passe au-dessus et continue de tourner alors que
     l'écran est déjà fermé, ce qui est nécessaire au fondu de sortie. ]]--
local WHITE_HOLD = 0.9
local WHITE_FADE = 1.6

local function drawWhite()
    local hf = holdFraction()
    local active = S.shown and C.Glow

    -- Puissance 4 : imperceptible longtemps, puis ca sature d'un coup.
    local target = active and (hf * hf * hf * hf) or 0

    if active then
        S.white = math.Approach(S.white, target, FrameTime() * (target > S.white and 6 or 3))
        S.fadeAt, S.fadeFrom = nil, nil

    elseif S.white > 0 then
        S.fadeAt = S.fadeAt or (RealTime() + WHITE_HOLD)
        S.fadeFrom = S.fadeFrom or S.white

        local t = (RealTime() - S.fadeAt) / WHITE_FADE
        if t > 0 then
            S.white = S.fadeFrom * (1 - ease(math.Clamp(t, 0, 1)))
        end
    end

    if S.white <= 0.002 then
        S.white = 0
        S.fadeAt, S.fadeFrom = nil, nil
        return
    end

    surface.SetDrawColor(255, 255, 255, 255 * S.white)
    surface.DrawRect(0, 0, ScrW(), ScrH())
end

hook.Add("PostRenderVGUI", "LimDeath_Draw", function()
    drawScreen()
    drawWhite()
end)

--[[ Vue a la premiere personne : la camera se cale sur l'os de la tete du
     ragdoll et tombe avec le corps. Les angles restent ceux du dernier instant
     vivant, ceux des os ValveBiped etant imprevisibles d'un modele a l'autre. ]]--
local viewTbl = {}

hook.Add("CalcView", "LimDeath_View", function(ply, pos, ang, fov)
    if not IsValid(ply) then return end

    if ply:Alive() then
        S.lastPos = Vector(pos)
        S.lastAng = Angle(ang.p, ang.y, ang.r)
        S.lastFov = fov
        return
    end

    if not S.shown or not C.FirstPerson or not S.lastPos then return end

    local origin = S.lastPos
    local rag = ply:GetRagdollEntity()

    if IsValid(rag) then
        local bone = rag:LookupBone("ValveBiped.Bip01_Head1")
        local m = bone and rag:GetBoneMatrix(bone)
        if m then origin = m:GetTranslation() + Vector(0, 0, 2) end
    end

    viewTbl.origin = origin
    viewTbl.angles = Angle(S.lastAng.p, S.lastAng.y,
        S.lastAng.r + math.min((RealTime() - S.start) * 7, 16))
    viewTbl.fov = S.lastFov or fov
    viewTbl.drawviewer = true
    return viewTbl
end)

local hidden = {
    CHudHealth = true, CHudBattery = true, CHudAmmo = true, CHudSecondaryAmmo = true,
    CHudCrosshair = true, CHudDamageIndicator = true,
    DarkRP_HUD = true, DarkRP_EntityDisplay = true, DarkRP_LocalPlayerHUD = true,
    DarkRP_Hungermod = true, DarkRP_Agenda = true,
}

hook.Add("HUDShouldDraw", "LimDeath_HideHUD", function(name)
    if S.anim > 0.05 and hidden[name] then return false end
end)

-- Agonie : l'image du jeu perd ses couleurs et file (réglages Desaturate et Blur). Effets du moteur sur la vue,
-- pas un fond de fenêtre : ils ne durent que le temps où le jeu se voit encore.
local ppColour = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

hook.Add("RenderScreenspaceEffects", "LimDeath_FX", function()
    if S.anim <= 0.01 then return end

    if C.Desaturate then
        ppColour["$pp_colour_colour"] = 1 - 0.88 * S.anim
        ppColour["$pp_colour_contrast"] = 1 + 0.18 * S.anim
        ppColour["$pp_colour_brightness"] = -0.04 * S.anim
        DrawColorModify(ppColour)
    end

    if C.Blur then DrawMotionBlur(0.35, 0.55 * S.anim, 0.02) end
end)

