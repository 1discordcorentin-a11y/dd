-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/ark_suiko/cl_fx.lua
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

-- CLAN SUIKO (client) : reception des effets (net ArkSuiko_Fx), petales et auras.
--
-- Tout est local et borne dans le temps : chaque effet porte sa fin (rien ne survit a un message perdu). Un seul hook
-- Think pour les auras de tout le clan, qui sort tout de suite quand rien n'est actif. Aucune
-- allocation par frame dans le dessin (vecteurs et couleurs de travail par site). Rien au-dela de LOIN unites.
--   aura   : pendant un soin, quelques petales clairs tournent autour de l'allie ; pendant le venin, des
--            volutes violettes montent de l'ennemi.

ARK_SUIKO = ARK_SUIKO or {}
local S = ARK_SUIKO
local FX = S.FX or {}
S.FX = FX

local LOIN2 = 3500 * 3500
local HAUT = Vector(0, 0, 1)

local function Mat(chemin, repli)
    local m = Material(chemin, "smooth")
    if m:IsError() then m = Material(repli) end
    return m
end
local MAT_PETALE = Mat("slayn/arkaia/arkaia_suiko/petale", "sprites/light_glow02_add")
local MAT_GLOW = Material("sprites/light_glow02_add")
local MAT_FUMEE = Material("particle/particle_smokegrenade")
local MAT_TERRE = Material("effects/fleck_cement1")
FX.MAT_PETALE, FX.MAT_GLOW, FX.MAT_FUMEE = MAT_PETALE, MAT_GLOW, MAT_FUMEE

-- teintes (r, g, b)
FX.T = {
    GLYCINE = { 176, 132, 230 }, CLAIR = { 236, 222, 255 }, BLANC = { 255, 250, 255 }, OR = { 255, 226, 160 },
    SOMBRE = { 92, 48, 120 }, VENIN = { 120, 60, 150 }, VERT_VENIN = { 96, 120, 60 },
}

-- ── main du lanceur (attache mise en cache par modele : jamais de recherche par nom a chaque frame) ─────────────────
local attaches = setmetatable({}, { __mode = "k" })
local MAIN = Vector()
function FX.Main(ent)
    if not IsValid(ent) then return nil end
    local mdl = ent:GetModel()
    local c = attaches[ent]
    if not c or c.mdl ~= mdl then
        c = { mdl = mdl, id = ent:LookupAttachment("anim_attachment_RH") or 0 }
        attaches[ent] = c
    end
    if c.id > 0 then
        local a = ent:GetAttachment(c.id)
        if a then return a.Pos end
    end
    MAIN:Set(ent:EyePos())
    MAIN.z = MAIN.z - 14
    return MAIN
end

-- ── particules (un emetteur par effet, rendu au moteur a la fin) ────────────────────────────────────────────────────
local VEL, GRAV = Vector(), Vector()
--- un petale ; t = teinte, v = vitesse (x, y, z), g = gravite z, vie, taille
function FX.Petale(em, pos, t, vx, vy, vz, g, vie, taille, alpha)
    local p = em:Add(MAT_PETALE, pos)
    if not p then return end
    VEL:SetUnpacked(vx, vy, vz)
    GRAV:SetUnpacked(0, 0, g)
    p:SetVelocity(VEL)
    p:SetGravity(GRAV)
    p:SetAirResistance(70)
    p:SetDieTime(vie)
    p:SetStartAlpha(alpha or 230)
    p:SetEndAlpha(0)
    p:SetStartSize(taille)
    p:SetEndSize(taille * 0.7)
    p:SetRoll(math.Rand(0, 6.28))
    p:SetRollDelta(math.Rand(-5, 5))
    p:SetColor(t[1], t[2], t[3])
    p:SetLighting(false)
    return p
end

function FX.Eclat(em, pos, t, taille, vie)
    local p = em:Add(MAT_GLOW, pos)
    if not p then return end
    VEL:SetUnpacked(math.Rand(-14, 14), math.Rand(-14, 14), math.Rand(10, 40))
    p:SetVelocity(VEL)
    p:SetDieTime(vie)
    p:SetStartAlpha(255)
    p:SetEndAlpha(0)
    p:SetStartSize(taille)
    p:SetEndSize(0)
    p:SetColor(t[1], t[2], t[3])
    return p
end

function FX.Volute(em, pos, t, taille, vie, alpha)
    local p = em:Add(MAT_FUMEE, pos)
    if not p then return end
    VEL:SetUnpacked(math.Rand(-10, 10), math.Rand(-10, 10), math.Rand(12, 30))
    p:SetVelocity(VEL)
    p:SetAirResistance(40)
    p:SetDieTime(vie)
    p:SetStartAlpha(alpha or 70)
    p:SetEndAlpha(0)
    p:SetStartSize(taille * 0.4)
    p:SetEndSize(taille)
    p:SetRoll(math.Rand(0, 6.28))
    p:SetRollDelta(math.Rand(-0.6, 0.6))
    p:SetColor(t[1], t[2], t[3])
    return p
end

local function Proche(pos) return EyePos():DistToSqr(pos) <= LOIN2 end
FX.Proche = Proche
--- coupe-circuit ark_suiko_fx : a 0, ni trainees ni auras (le reste est ponctuel et lisible)
local function Plein() return not S.CV_FX or S.CV_FX:GetBool() end
FX.Plein = Plein

-- ── eclosions ──────────────────────────────────────────────────────────────────────────────────────────────────────
-- Tailles relevees au banc du 09/12 : a 2 u de rayon, un petale ne se voyait plus a 10 m (pétale, pollen, ronces,
-- bourgeon). Un petale lisible fait 3 a 4,5 u de rayon (6 a 9 u de large, la taille d'une main).
local T = FX.T
local function EclosionSoin(pos)
    local em = ParticleEmitter(pos, false)
    if not em then return end
    for i = 1, 18 do
        local a = i / 18 * 6.28
        local t = (i % 3 == 0) and T.BLANC or T.CLAIR
        FX.Petale(em, pos, t, math.cos(a) * 70, math.sin(a) * 70, math.Rand(50, 110), -20, math.Rand(1.0, 1.5), math.Rand(3.2, 4.6))
    end
    for _ = 1, 8 do FX.Eclat(em, pos + VectorRand() * 10, T.OR, math.Rand(9, 14), math.Rand(0.5, 0.9)) end
    em:Finish()
end

local function EclosionVenin(pos)
    local em = ParticleEmitter(pos, false)
    if not em then return end
    for i = 1, 14 do
        local a = i / 14 * 6.28
        FX.Petale(em, pos, (i % 2 == 0) and T.SOMBRE or T.VENIN, math.cos(a) * 80, math.sin(a) * 80, math.Rand(10, 40), -160,
            math.Rand(0.9, 1.3), math.Rand(3.2, 4.4))
    end
    for _ = 1, 8 do FX.Volute(em, pos + VectorRand() * 12, (math.random() < 0.3) and T.VERT_VENIN or T.VENIN, math.Rand(22, 34), math.Rand(0.9, 1.5), 120) end
    em:Finish()
end

local function Fane(pos)
    local em = ParticleEmitter(pos, false)
    if not em then return end
    for _ = 1, 6 do
        FX.Petale(em, pos, T.GLYCINE, math.Rand(-25, 25), math.Rand(-25, 25), math.Rand(-5, 20), -60, math.Rand(0.8, 1.3), math.Rand(2.6, 3.6), 170)
    end
    em:Finish()
end
FX.EclosionSoin, FX.EclosionVenin, FX.Fane = EclosionSoin, EclosionVenin, Fane

function FX.EclatRonces(pos)
    if not Proche(pos) then return end
    local em = ParticleEmitter(pos, false)
    if not em then return end
    for _ = 1, 10 do
        local p = em:Add(MAT_TERRE, pos + VectorRand() * 8)
        if p then
            VEL:SetUnpacked(math.Rand(-80, 80), math.Rand(-80, 80), math.Rand(120, 220))
            GRAV:SetUnpacked(0, 0, -600)
            p:SetVelocity(VEL)
            p:SetGravity(GRAV)
            p:SetDieTime(math.Rand(0.6, 0.9))
            p:SetStartAlpha(255)
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(1.5, 3))
            p:SetEndSize(1)
            p:SetRoll(math.Rand(0, 6.28))
            p:SetColor(70, 56, 44)
            p:SetCollide(true)
            p:SetBounce(0.2)
        end
    end
    for i = 1, 10 do
        local a = i / 10 * 6.28
        FX.Petale(em, pos + HAUT * 6, (i % 2 == 0) and T.SOMBRE or T.GLYCINE, math.cos(a) * 50, math.sin(a) * 50, math.Rand(60, 120), -200,
            math.Rand(0.7, 1.1), math.Rand(2.8, 4))
    end
    for _ = 1, 4 do FX.Volute(em, pos + HAUT * 10, T.VENIN, math.Rand(18, 26), math.Rand(0.8, 1.2), 55) end
    em:Finish()
end

-- ── auras ───────────────────────────────────────────────────────────────────────────────────────────────────────────
local auras = {}
FX.auras = auras

function FX.Aura(cible, genre, duree)
    if not IsValid(cible) or duree <= 0 then return end
    local a = auras[cible]
    local fin = CurTime() + duree
    if a and a.genre == genre then a.fin = math.max(a.fin, fin) return end
    if a and a.em then a.em:Finish() end
    auras[cible] = { genre = genre, fin = fin, prochain = 0, em = nil, debut = CurTime() }
end

local CENTRE = Vector()
hook.Add("Think", "ArkSuiko_Fx", function()
    if not next(auras) then return end
    local now = CurTime()
    local plein = Plein()
    for cible, a in pairs(auras) do
        -- un dormeur reveille plus tot (un coup, le poing d'un equipier) : sa spirale s'arrete
        if a.genre == S.GENRE.SOMMEIL and now > a.debut + 0.3 and IsValid(cible) and cible:IsPlayer() and ARK_CC and ARK_CC.Has
            and not ARK_CC.Has(cible, "sleep") then a.fin = now end
        if now >= a.fin or not IsValid(cible) or (cible.Alive and not cible:Alive()) then
            if a.em then a.em:Finish() end
            auras[cible] = nil
        elseif now >= a.prochain then
            CENTRE:Set(cible:GetPos())
            -- jamais sur un porteur devenu invisible (l'aura trahirait sa position), ni sans les effets pleins
            if plein and Proche(CENTRE) and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(cible)) then
                if not a.em then a.em = ParticleEmitter(CENTRE, false) end
                if a.em then
                    a.em:SetPos(CENTRE)
                    if a.genre == S.GENRE.SOIN then
                        -- une spirale de petales qui monte autour du soigne, une lueur douce de temps en temps
                        a.prochain = now + 0.14
                        local ang = now * 2.4
                        CENTRE.x, CENTRE.y, CENTRE.z = CENTRE.x + math.cos(ang) * 24, CENTRE.y + math.sin(ang) * 24, CENTRE.z + math.Rand(8, 60)
                        FX.Petale(a.em, CENTRE, (math.random() < 0.3) and T.BLANC or T.CLAIR, -math.sin(ang) * 30, math.cos(ang) * 30, 26, -4,
                            1.2, math.Rand(2.8, 3.6), 210)
                        if math.random() < 0.35 then FX.Eclat(a.em, CENTRE, T.OR, math.Rand(5, 8), 0.7) end
                    elseif a.genre == S.GENRE.SOMMEIL then
                        -- sommeil : une spirale lente de pollen dore et de lueurs violettes autour de la tete
                        a.prochain = now + 0.16
                        local ang = now * 2.2
                        local r = 16 + 4 * math.sin(now * 1.3)
                        CENTRE.x, CENTRE.y, CENTRE.z = CENTRE.x + math.cos(ang) * r, CENTRE.y + math.sin(ang) * r, CENTRE.z + 68 + math.Rand(-4, 10)
                        FX.Eclat(a.em, CENTRE, (math.random() < 0.5) and T.GLYCINE or T.OR, math.Rand(5, 8), 0.9)
                        if math.random() < 0.4 then
                            FX.Petale(a.em, CENTRE, T.CLAIR, -math.sin(ang) * 18, math.cos(ang) * 18, 8, -6, 1.1, math.Rand(2.4, 3), 200)
                        end
                    else
                        -- venin : une brume violette qui suinte du corps (verdatre une fois sur trois) et des petales
                        -- sombres qui tombent. A alpha 60, la brume ne se voyait pas de jour (banc r2, 09/12).
                        a.prochain = now + 0.18
                        local ang = math.Rand(0, 6.28)
                        CENTRE.x, CENTRE.y, CENTRE.z = CENTRE.x + math.cos(ang) * 14, CENTRE.y + math.sin(ang) * 14, CENTRE.z + math.Rand(18, 62)
                        FX.Volute(a.em, CENTRE, (math.random() < 0.3) and T.VERT_VENIN or T.VENIN, math.Rand(22, 32), 1.2, 110)
                        if math.random() < 0.5 then
                            FX.Petale(a.em, CENTRE, T.SOMBRE, math.cos(ang) * 18, math.sin(ang) * 18, 10, -140, 1.0, math.Rand(2.6, 3.4), 230)
                        end
                    end
                end
            else
                a.prochain = now + 0.5
            end
        end
    end
end)

-- ── reception ──────────────────────────────────────────────────────────────────────────────────────────────────────
local RECOIT = {}
RECOIT[S.OP.RONCES_SAISIE] = function()
    local proie, pos, entrave = net.ReadEntity(), net.ReadVector(), net.ReadFloat()
    if S.RONCES and S.RONCES.Saisie then S.RONCES.Saisie(proie, pos, entrave) end
end
RECOIT[S.OP.POLLEN_SOUFFLE] = function()
    local lanceur, pos = net.ReadEntity(), net.ReadVector()
    if S.POLLEN and S.POLLEN.Souffle then S.POLLEN.Souffle(lanceur, pos) end
end
-- la jauge de sommeil, a la seule victime : jauge (centiemes), temps de remplissage (dixiemes de s), sommeil (centiemes)
RECOIT[S.OP.POLLEN_JAUGE] = function()
    local g, t, dort = net.ReadUInt(7), net.ReadUInt(7), net.ReadUInt(10)
    if S.POLLEN and S.POLLEN.Jauge then S.POLLEN.Jauge(g / 100, t / 10, dort / 100) end
end
-- un dormeur, aux voisins : sa spirale le temps de son sommeil
RECOIT[S.OP.POLLEN_SOMMEIL] = function()
    local dormeur, cs = net.ReadEntity(), net.ReadUInt(10)
    FX.Aura(dormeur, S.GENRE.SOMMEIL, cs / 100)
end
-- la tempete du jardin : les soignes et les empoisonnes (31 au plus de chaque), et la duree du poison
local SOIGNES, VENINS = {}, {}
RECOIT[S.OP.JARDIN] = function()
    local jardin, duree = net.ReadEntity(), net.ReadFloat()
    for i = #SOIGNES, 1, -1 do SOIGNES[i] = nil end
    for i = #VENINS, 1, -1 do VENINS[i] = nil end
    for i = 1, net.ReadUInt(5) do SOIGNES[i] = Entity(net.ReadUInt(13)) end
    for i = 1, net.ReadUInt(5) do VENINS[i] = Entity(net.ReadUInt(13)) end
    if S.JARDIN_FX and S.JARDIN_FX.Tick then S.JARDIN_FX.Tick(jardin, SOIGNES, VENINS, duree) end
end
FX.RECOIT = RECOIT

net.Receive("ArkSuiko_Fx", function()
    local f = RECOIT[net.ReadUInt(4)]
    if f then f() end
end)

-- ── Prechauffe commune (1er usage = gel, savoir commun) ────────────────────────────────────────────────────────────
-- Chaque fichier du clan inscrit ses etapes au chargement (maillages, modele de l'arbre...). 8 s apres l'entree en jeu,
-- UNE etape par image, dans l'ordre d'inscription : une etape rend true quand elle a fini, sinon elle est rappelee a
-- l'image suivante. Rien n'attend le premier usage, qui tombe en combat.
local etapes = {}
function FX.Prechauffer(fn) etapes[#etapes + 1] = fn end

--- Ce joueur voit-il le clan ? En mode dev : le meme droit que le serveur (S.EstDev), soit staff OU personnage
--- d'equilibrage (Ark_PersoEquilibrage, pose par l'equilibreur au choix du personnage).
function FX.VoitClan()
    if S.MODE ~= 1 then return true end
    local lp = LocalPlayer()
    return IsValid(lp) and (lp:IsAdmin() or lp:GetNWBool("Ark_PersoEquilibrage", false))
end

local function Demarrer()
    local i = 1
    hook.Add("PostDrawOpaqueRenderables", "ArkSuiko_Prechauffe", function(profondeur, ciel, ciel3d)
        if profondeur or ciel3d or (ciel and render.GetRenderTarget()) then return end
        local fn = etapes[i]
        if not fn then
            hook.Remove("PostDrawOpaqueRenderables", "ArkSuiko_Prechauffe")
            return
        end
        -- (une etape en erreur passe la main : jamais la meme erreur a chaque image)
        local ok, fini = pcall(fn)
        if not ok or fini then i = i + 1 end
    end)
end

-- En mode dev, le personnage d'equilibrage n'est connu qu'apres le choix du personnage : on regarde toutes les 5 s
-- jusqu'a ce que le joueur voie le clan (un test de booleen ; rien d'autre ne tourne pour qui ne le voit pas).
hook.Add("InitPostEntity", "ArkSuiko_Prechauffe", function()
    timer.Simple(8, function()
        if FX.VoitClan() then Demarrer() return end
        timer.Create("ArkSuiko_Prechauffe", 5, 0, function()
            if not FX.VoitClan() then return end
            timer.Remove("ArkSuiko_Prechauffe")
            Demarrer()
        end)
    end)
end)

