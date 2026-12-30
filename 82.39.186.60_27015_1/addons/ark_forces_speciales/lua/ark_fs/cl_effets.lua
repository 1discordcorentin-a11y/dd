-- oink.industries
-- lua source: addons/ark_forces_speciales/lua/ark_fs/cl_effets.lua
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

-- Forces spéciales : effets côté client. Apparition / disparition à l'encre, silhouettes dans l'ombre, écran de l'ombre.
-- Tous les hooks de rendu sortent tout de suite quand rien n'est actif (aucun effet, personne dans l'ombre).
local P = ARK_FS

local MAT = {
    encre = {},
    tache = Material(P.Mat.tache),
    braise = Material(P.Mat.braise),
    sceau = Material(P.Mat.sceau),
    halo = Material(P.Mat.halo),
    fumee = Material("particle/smokesprites_0001"),
    ombreEcran = Material(P.Mat.ombreEcran, "smooth"),
}
for i, m in ipairs(P.Mat.encre) do MAT.encre[i] = Material(m) end
P.MAT = MAT
local BLANC_UNI = Material("models/debug/debugwhite")

local HAUT = Vector(0, 0, 1)
local COL = Color(255, 255, 255)        -- couleur de travail (jamais de Color() dans le rendu)
local function rgba(r, g, b, a) COL.r, COL.g, COL.b, COL.a = r, g, b, a return COL end
P.Rgba = rgba

local function lisse(a, b, x) local t = math.Clamp((x - a) / (b - a), 0, 1) return t * t * (3 - 2 * t) end
P.Lisse = lisse

-- ── traits d'encre ──────────────────────────────────────────────────────
-- une rafale de traits noirs horizontaux autour du corps, qui jaillissent, glissent et se résorbent
local actifs = {}
P.EffetsActifs = actifs

function P.LancerEffet(type_, ent, pos, genoux)
    local e = { type = type_, ent = ent, pos = pos, t0 = CurTime(), traits = {}, fumees = {} }
    local n = type_ == "apparition" and 24 or 20
    local hmax = genoux and 50 or 76          -- à genoux, le corps ne fait que 50 u : les traits restent sur lui
    for i = 1, n do
        local h = (i - 0.5) / n * hmax + math.Rand(-2, 2)
        e.traits[i] = {
            h = h, off = math.Rand(-7, 7), w = math.Rand(24, 70) * (1 - math.abs(h - hmax * 0.53) / (hmax * 1.45)),
            th = math.Rand(5, 11), mat = math.random(1, 5), flip = math.random() < 0.5,
            delai = (type_ == "apparition" and math.Rand(0, 0.16) or math.Rand(0, 0.1)),
            vie = math.Rand(0.3, 0.55), dir = math.random() < 0.5 and -1 or 1, glisse = math.Rand(10, 30),
        }
    end
    for i = 1, 8 do
        e.fumees[i] = { a = math.Rand(0, 6.28), r = math.Rand(6, 16), h = math.Rand(2, 20), t = math.Rand(0, 0.15), s = math.Rand(12, 22) }
    end
    actifs[#actifs + 1] = e
    return e
end

net.Receive("ArkFS_Effet", function()
    local t, ent, pos, genoux = net.ReadString(), net.ReadEntity(), net.ReadVector(), net.ReadBool()
    if pos:DistToSqr(EyePos()) > 4000 * 4000 then return end
    P.LancerEffet(t, ent, pos, genoux)
    if t == "apparition" and IsValid(ent) then P.Silhouette(ent) end
end)

local vBase, vVers, vDroite, vCentre, vP = Vector(), Vector(), Vector(), Vector(), Vector()

hook.Add("PostDrawTranslucentRenderables", "ArkFS_Encre", function(_, ciel)
    if ciel or #actifs == 0 then return end
    local oeil = EyePos()
    local maintenant = CurTime()
    for i = #actifs, 1, -1 do
        local e = actifs[i]
        local age = maintenant - e.t0
        if age > 1.8 then table.remove(actifs, i) else
            -- l'effet suit le joueur s'il bouge pendant l'apparition
            vBase:Set((IsValid(e.ent) and e.type == "apparition" and age < 0.6) and e.ent:GetPos() or e.pos)
            vVers:Set(oeil) vVers:Sub(vBase) vVers.z = 0 vVers:Normalize()
            vDroite.x, vDroite.y, vDroite.z = -vVers.y, vVers.x, 0
            -- tache d'encre au sol
            local ka = lisse(0, 0.12, age) * (1 - lisse(0.7, 1.8, age))
            if ka > 0 then
                render.SetMaterial(MAT.tache)
                local taille = 34 + 26 * lisse(0, 0.35, age)
                vP:Set(vBase) vP.z = vP.z + 0.6
                render.DrawQuadEasy(vP, HAUT, taille, taille, rgba(255, 255, 255, 230 * ka), e.t0 * 40 % 360)
            end
            -- fumée sombre, basse
            render.SetMaterial(MAT.fumee)
            for _, f in ipairs(e.fumees) do
                local k = (age - f.t) / 1.1
                if k > 0 and k < 1 then
                    vP.x = vBase.x + math.cos(f.a) * (f.r + k * 18)
                    vP.y = vBase.y + math.sin(f.a) * (f.r + k * 18)
                    vP.z = vBase.z + f.h + k * 8
                    local s = f.s * (0.6 + k)
                    render.DrawSprite(vP, s, s, rgba(24, 24, 28, 70 * (1 - k) * lisse(0, 0.15, k)))
                end
            end
            -- traits d'encre
            for _, t in ipairs(e.traits) do
                local k = (age - t.delai) / t.vie
                if k > 0 and k < 1 then
                    local sortie = lisse(0, 0.18, k)            -- le trait jaillit d'un coup
                    local fin = 1 - lisse(0.55, 1, k)           -- puis se résorbe
                    local w = t.w * (0.35 + 0.65 * sortie) * (0.55 + 0.45 * fin)
                    local th = t.th * (0.4 + 0.6 * fin)
                    local d = t.off + t.dir * t.glisse * k
                    vCentre.x = vBase.x + vDroite.x * d
                    vCentre.y = vBase.y + vDroite.y * d
                    vCentre.z = vBase.z + t.h
                    render.SetMaterial(MAT.encre[t.mat])
                    render.DrawQuadEasy(vCentre, vVers, w, th, rgba(255, 255, 255, 255 * math.min(1, fin * 1.4)), t.flip and 180 or 0)
                end
            end
        end
    end
end)

-- ── silhouette noire qui se colore à l'apparition ───────────────────────
-- 18/12 (FPS, lecture N16) : les deux crochets n'existent que pendant une apparition. Avant, ils tournaient a chaque dessin de
-- chaque joueur (rappels flags 0 compris, ~6 par joueur et par vue), au repos, et lisaient ply.X par le __index de player.lua.
-- Etat dans deux tables locales ; crochets retires des que plus aucune silhouette n'est en cours. Meme couleur, meme duree.
local SIL, MODULE = {}, {}
P.SilEtat = { SIL = SIL, MODULE = MODULE }                -- (essais)
local function SilPre(ply)
    local t = SIL[ply]
    if not t then return end
    local k = (CurTime() - t) / 0.45
    if k > 1 then SIL[ply] = nil return end
    local c = lisse(0.15, 1, k)
    render.SetColorModulation(0.05 + 0.95 * c, 0.05 + 0.95 * c, 0.07 + 0.93 * c)
    MODULE[ply] = true
end
local function SilRetirer()
    if next(SIL) or next(MODULE) then return end
    hook.Remove("PrePlayerDraw", "ArkFS_Silhouette")
    hook.Remove("PostPlayerDraw", "ArkFS_Silhouette")
end
local function SilPost(ply)
    if MODULE[ply] then render.SetColorModulation(1, 1, 1) MODULE[ply] = nil end
    if not next(SIL) then SilRetirer() end
end
-- une silhouette jamais redessinee (joueur sorti de la vue) : retiree 0,5 s apres son debut
local function SilPurger()
    local now = CurTime()
    for p, t in pairs(SIL) do
        if not IsValid(p) or now - t > 0.45 then SIL[p] = nil end
    end
    for p in pairs(MODULE) do
        if not IsValid(p) then MODULE[p] = nil end
    end
    SilRetirer()
end
function P.Silhouette(ply)
    SIL[ply] = CurTime()
    hook.Add("PrePlayerDraw", "ArkFS_Silhouette", SilPre)
    hook.Add("PostPlayerDraw", "ArkFS_Silhouette", SilPost)
    timer.Simple(0.5, SilPurger)
end

-- ── dans l'ombre ────────────────────────────────────────────────────────
-- ensemble tenu à jour par le changement de la variable réseau : aucun parcours des joueurs à chaque image
local ombres = {}
P.Ombres = ombres
hook.Add("EntityNetworkedVarChanged", "ArkFS_Ombre", function(ent, nom, _, nouveau)
    if nom ~= "ArkFS_Ombre" or not ent:IsPlayer() then return end
    ombres[ent] = nouveau and true or nil
end)
hook.Add("EntityRemoved", "ArkFS_Ombre", function(ent) ombres[ent] = nil end)

-- Le Jutsu d'Invisibilité (sub_invisibilite) prend la même encre (Slayn, 18/11/2026) : son porteur a le même
-- écran, et se voit en silhouette en vue extérieure. Variable NW (pas NW2) : lue pour le seul joueur local.
local function invisible(p) return p:GetNWBool("Ark_Invisible", false) end

local function silhouette(p)
    render.MaterialOverride(BLANC_UNI)
    render.SetBlend(0.42 + 0.08 * math.sin(CurTime() * 3 + p:EntIndex()))
    render.SetColorModulation(0.03, 0.03, 0.05)
    p:DrawModel()
    -- report-bug du 16/12 (« j'ai un wall hack » en invisible) : la fin d'un geste de combat ferme l'ecriture a l'ecran au
    -- PrePlayerDraw et la rouvre au PostPlayerDraw (Ark_Toshi_Proxy). Le corps d'un invisible est refuse entre les deux :
    -- le second ne part jamais, et la map n'etait plus dessinee. Rouverte ici, avant de rendre la main.
    render.OverrideColorWriteEnable(false, false)
    render.OverrideDepthEnable(false, false)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    render.MaterialOverride(nil)
end

-- l'agent caché est invisible pour tous ; ses camarades du même village (et lui-même en vue extérieure) voient une
-- silhouette d'encre à peine visible
hook.Add("PostDrawTranslucentRenderables", "ArkFS_Ombres", function(_, ciel)
    if ciel then return end
    local moi = LocalPlayer()
    local soi = IsValid(moi) and moi:Alive() and moi:ShouldDrawLocalPlayer() and invisible(moi)
    if next(ombres) == nil and not soi then return end
    if soi and not ombres[moi] then silhouette(moi) end
    if next(ombres) == nil then return end
    local membre, village = P.EstMembre(moi), P.Village(moi)
    for p in pairs(ombres) do
        if IsValid(p) and p:Alive() and (p == moi and moi:ShouldDrawLocalPlayer() or (p ~= moi and membre and P.Village(p) == village)) then
            silhouette(p)
        end
    end
end)

-- un agent caché ne se trahit pas par son nom
hook.Add("HUDDrawTargetID", "ArkFS_Ombre", function()
    if next(ombres) == nil then return end
    local e = LocalPlayer():GetEyeTrace().Entity
    if ombres[e] then return false end
end)

local ombreK = 0
local OMBRE_CM = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
hook.Add("RenderScreenspaceEffects", "ArkFS_Ombre", function()
    local moi = LocalPlayer()
    local dans = ombres[moi] ~= nil or (IsValid(moi) and invisible(moi))
    if not dans and ombreK < 0.01 then ombreK = 0 return end
    ombreK = Lerp(FrameTime() * 4, ombreK, dans and 1 or 0)
    OMBRE_CM["$pp_colour_addb"] = 0.01 * ombreK
    OMBRE_CM["$pp_colour_brightness"] = -0.04 * ombreK
    OMBRE_CM["$pp_colour_contrast"] = 1 + 0.08 * ombreK
    OMBRE_CM["$pp_colour_colour"] = 1 - 0.65 * ombreK
    DrawColorModify(OMBRE_CM)
end)

hook.Add("HUDPaint", "ArkFS_Ombre", function()
    if ombreK < 0.01 then return end
    local W, H = ScrW(), ScrH()
    surface.SetMaterial(MAT.ombreEcran)
    surface.SetDrawColor(255, 255, 255, 255 * ombreK)
    local respire = 1 + 0.015 * math.sin(CurTime() * 1.6)
    surface.DrawTexturedRect(W / 2 - W * 0.56 * respire, H / 2 - H * 0.62 * respire, W * 1.12 * respire, H * 1.24 * respire)
    if _G.ARK_ECRAN_VIDE then return end   -- écran vide (F6) : l'ombre reste, pas le texte
    local moi = LocalPlayer()
    local titre, sous
    if ombres[moi] then
        titre, sous = "DANS L'OMBRE", "Attaquer ou être touché te révèle"
    elseif invisible(moi) then
        titre, sous = "INVISIBLE", "Être touché te révèle"
    end
    if titre then
        local s = H / 1080
        draw.SimpleText(titre, "ArkUI_BodyB", W / 2, H - 92 * s, rgba(220, 220, 228, 200 * ombreK), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(sous, "ArkUI_Tiny", W / 2, H - 64 * s, rgba(180, 184, 196, 160 * ombreK), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

