-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_entrave_izuna.lua
-- ═══════════════════════════════════════════════════════════════
--  L'ENTRAVE D'IZUNA — l'ecran de la victime (sub_entrave_izuna)
-- ═══════════════════════════════════════════════════════════════
--
-- Un message du serveur, a la victime seule : la duree du flou (tout le
-- silence), celle des mots, et une graine. A la reception, tout est tire et
-- place UNE fois (phrases, positions, decalages), puis deux hooks sont poses :
-- RenderScreenspaceEffects (le flou) et HUDPaint (voile sombre et mots). Ils
-- sont retires a l'echeance, ou sur une preuve locale : joueur mort, ou plus
-- sous silence (purifie) une fois les mots passes. Aucun hook permanent.
--
-- Chemin de dessin sans allocation : couleurs, vecteurs et matrices des
-- phrases sont crees au chargement et mutes en place.

if not CLIENT then return end

ARK_ENTRAVE = ARK_ENTRAVE or {}
local NET = ARK_ENTRAVE.NET or "ARK_EntraveIzuna"
local NOM_HOOK = "ARK_EntraveIzuna"

local function Interne()
    return (ARK_ENTRAVE.Interne and ARK_ENTRAVE.Interne()) or {}
end

-- ── Ressources hoistees ──────────────────────────────────────────────────
local matFlou = Material("pp/blurscreen")
local POLICE = "ArkUI_Display"
local MAX_PHRASES = 12

-- Un emplacement par phrase, prealloue : texte, place, entree, couleurs et
-- matrice de rendu propres a lui (jamais partagees).
local emplacements = {}
for i = 1, MAX_PHRASES do
    emplacements[i] = {
        texte = "", x = 0, y = 0, delai = 0, echelle = 1, phase = 0,
        couleur = Color(255, 255, 255, 0), ombre = Color(0, 0, 0, 0),
        mtx = Matrix(), pos = Vector(), taille = Vector(1, 1, 1),
    }
end
local voile = Color(0, 0, 0, 0)

-- L'etat de l'effet en cours, ou nil.
local S = nil
local nbActifs = 0

-- ── Tirage depuis la graine (sans toucher au generateur global) ──────────
local graine = 0
local function Tirer()
    graine = (graine * 1103515245 + 12345) % 2147483648
    return graine / 2147483648
end

local function easeOutBack(t)
    local c1, c3 = 1.70158, 2.70158
    local u = t - 1
    return 1 + c3 * u * u * u + c1 * u * u
end

--- L'intensite du trouble a l'instant `now` : monte, tient, retombe en douceur.
local function Intensite(now, I)
    if not S then return 0 end
    local ecoule, reste = now - S.debut, S.fin - now
    if reste <= 0 then return 0 end
    local montee = math.max(0.01, tonumber(I.flou_montee) or 0.35)
    local retombee = math.max(0.01, tonumber(I.flou_retombee) or 0.6)
    local k = 1
    if ecoule < montee then k = ecoule / montee end
    if reste < retombee then k = math.min(k, reste / retombee) end
    return math.Clamp(k, 0, 1)
end

-- ── Fermeture ────────────────────────────────────────────────────────────
local function Fermer()
    S = nil
    nbActifs = 0
    hook.Remove("RenderScreenspaceEffects", NOM_HOOK)
    hook.Remove("HUDPaint", NOM_HOOK)
end
ARK_ENTRAVE.Fermer = Fermer

--- L'effet doit-il s'arreter ? Echeance passee, joueur mort, ou silence
--- retire (purification) une fois les mots passes.
local function DoitFermer(now)
    if not S or now >= S.fin then return true end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return true end
    if now > S.finMots and ARK_CC and ARK_CC.Has and not ARK_CC.Has(lp, "silence") then return true end
    return false
end

-- ── Le flou ──────────────────────────────────────────────────────────────
local function Flou()
    local now = CurTime()
    if DoitFermer(now) then Fermer() return end
    local I = Interne()
    local k = Intensite(now, I)
    if k <= 0 then return end
    local passes = math.max(1, math.floor(tonumber(I.flou_passes) or 3))
    local maxi = tonumber(I.flou_max) or 6
    render.SetMaterial(matFlou)
    for i = 1, passes do
        matFlou:SetFloat("$blur", (i / passes) * maxi * k)
        matFlou:Recompute()
        render.UpdateScreenEffectTexture()
        render.DrawScreenQuad()
    end
end

-- ── Voile et phrases ─────────────────────────────────────────────────────
local function Ecran()
    local now = CurTime()
    if DoitFermer(now) then Fermer() return end
    local I = Interne()
    local k = Intensite(now, I)
    local w, h = ScrW(), ScrH()
    local echelleEcran = h / 1080

    local vc = I.voile_couleur
    voile.r, voile.g, voile.b = vc and vc[1] or 0, vc and vc[2] or 0, vc and vc[3] or 0
    voile.a = (tonumber(I.voile_alpha) or 0) * k
    if voile.a > 0 then
        surface.SetDrawColor(voile)
        surface.DrawRect(0, 0, w, h)
    end

    local pop = math.max(0.01, tonumber(I.pop_duree) or 0.35)
    local amp = (tonumber(I.vibration) or 0) * echelleEcran
    local vitesse = tonumber(I.vibration_vitesse) or 30
    local tc, oc = I.texte_couleur, I.ombre_couleur
    -- Les mots s'effacent en fin de leur duree, le flou continue.
    local resteMots = S.finMots - now
    if resteMots <= 0 then return end
    local km = k * math.min(1, resteMots / math.max(0.01, tonumber(I.phrases_retombee) or 0.5))
    -- PAS DE DECOUPE : le texte est dessine centre en (0, 0) puis place par la
    -- matrice ; le decoupage se fait AVANT elle, il coupait la moitie gauche et
    -- haute de chaque phrase (« les mots sont coupes », 10 octobre 2026).
    local avantDecoupe = DisableClipping(true)
    for i = 1, nbActifs do
        local e = emplacements[i]
        local t = now - S.debut - e.delai
        if t > 0 then
            local entree = math.min(1, t / pop)
            local s = e.echelle * easeOutBack(entree)
            local a = 255 * km * math.min(1, entree * 2)
            e.couleur.r, e.couleur.g, e.couleur.b, e.couleur.a = tc and tc[1] or 255, tc and tc[2] or 0, tc and tc[3] or 0, a
            e.ombre.r, e.ombre.g, e.ombre.b, e.ombre.a = oc and oc[1] or 0, oc and oc[2] or 0, oc and oc[3] or 0, a * 0.8
            local vx = math.sin(now * vitesse + e.phase) * amp
            local vy = math.cos(now * vitesse * 1.3 + e.phase) * amp
            e.pos:SetUnpacked(e.x * w + vx, e.y * h + vy, 0)
            e.taille:SetUnpacked(s, s, 1)
            e.mtx:Identity()
            e.mtx:Translate(e.pos)
            e.mtx:Scale(e.taille)
            cam.PushModelMatrix(e.mtx, true)
                draw.SimpleText(e.texte, POLICE, 2, 2, e.ombre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(e.texte, POLICE, 0, 0, e.couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.PopModelMatrix()
        end
    end
    DisableClipping(avantDecoupe)
end

-- ── Ouverture : tout est tire ici, une seule fois ────────────────────────
function ARK_ENTRAVE.Ouvrir(duree, dureeMots, tirage)
    duree = tonumber(duree) or 0
    if duree <= 0 then return end
    dureeMots = math.min(duree, tonumber(dureeMots) or duree)
    local I = Interne()
    local now = CurTime()
    S = S or {}
    S.debut, S.fin, S.finMots = now, now + duree, now + dureeMots

    graine = tonumber(tirage) or 0
    local phrases = I.phrases or {}
    local n = math.min(MAX_PHRASES, #phrases, math.max(0, math.floor(tonumber(I.nb_phrases) or 0)))
    local dmin, dmax = tonumber(I.decalage_min) or 0.05, tonumber(I.decalage_max) or 0.09
    local emin, emax = tonumber(I.echelle_min) or 1, tonumber(I.echelle_max) or 1
    -- Phrases sans doublon : melange partiel des indices.
    local indices = {}
    for i = 1, #phrases do indices[i] = i end
    local delai = 0
    for i = 1, n do
        local j = i + math.floor(Tirer() * (#indices - i + 1))
        indices[i], indices[j] = indices[j], indices[i]
        local e = emplacements[i]
        e.texte = phrases[indices[i]]
        -- Places reparties en bandes, loin des bords et du viseur.
        e.x = 0.18 + Tirer() * 0.64
        e.y = 0.12 + ((i - 1) + Tirer() * 0.8) / math.max(1, n) * 0.76
        e.echelle = emin + Tirer() * (emax - emin)
        e.phase = Tirer() * 6.28
        e.delai = delai
        delai = delai + dmin + Tirer() * (dmax - dmin)
    end
    nbActifs = n

    if I.son_victime then surface.PlaySound(I.son_victime) end
    hook.Add("RenderScreenspaceEffects", NOM_HOOK, Flou)
    hook.Add("HUDPaint", NOM_HOOK, Ecran)
end

net.Receive(NET, function()
    local duree = net.ReadFloat()
    local dureeMots = net.ReadFloat()
    local tirage = net.ReadUInt(16)
    ARK_ENTRAVE.Ouvrir(duree, dureeMots, tirage)
end)

-- Rechargement a chaud : un effet en cours ne survit pas a l'ancien fichier.
Fermer()

