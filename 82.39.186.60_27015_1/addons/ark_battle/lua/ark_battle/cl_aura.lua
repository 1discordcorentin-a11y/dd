-- oink.industries
-- lua source: addons/ark_battle/lua/ark_battle/cl_aura.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- L'AURA D'UN NIVEAU OU D'UNE CARTE (le serveur l'envoie : sv_aura.lua). Le chakra monte autour du corps pendant
-- 2,5 s : deux anneaux qui montent des pieds à la tête et six filets qui s'élèvent, de la couleur de la rareté
-- (niveau blanc, rare bleu, épique violet, légendaire or).
--
-- Dessiné à la main, sans système de particules : aucun ne s'arrête seul ET ne se teinte, et une particule posée sans
-- fin resterait là. Les textures sont celles de HL2 (anneau d'onde, traînée de fumée), présentes chez tout le monde.
--
-- Coût : rien ne tourne hors d'une aura. Le hook de dessin n'existe que tant qu'une aura vit ; au-delà de 2 000 u,
-- elle n'est pas dessinée. Aucune table, couleur ni vecteur créés pendant le dessin. Pour moi-même, en première
-- personne, un bref voile de la couleur au bord de l'écran (0,4 s) remplace l'aura que je ne verrais pas.

if not CLIENT then return end

local BN = ARK_BATTLE
local NET_AURA = "ARK_Battle_Aura"

local DUREE, VOILE = 2.5, 0.4
local PORTEE2 = 2000 * 2000
local FILETS, ANNEAUX = 6, 2

local MAT_ANNEAU = Material("particle/particle_ring_wave_additive")
local MAT_FILET = Material("trails/smoke")
local MAT_BORD = { Material("vgui/gradient-l"), Material("vgui/gradient-r"), Material("vgui/gradient-u"), Material("vgui/gradient-d") }

local auras, nb = {}, 0       -- [joueur] = { debut, r, g, b }
local voile = { fin = 0, r = 255, g = 255, b = 255 }

-- réutilisés à chaque dessin
local col = Color(255, 255, 255, 255)
local vA, vB, HAUT, BAS = Vector(), Vector(), Vector(0, 0, 1), Vector(0, 0, -1)
local COS, SIN = {}, {}
for i = 1, FILETS do
    local a = (i - 1) / FILETS * math.pi * 2
    COS[i], SIN[i] = math.cos(a), math.sin(a)
end

local function Teinte(r)
    if r == 0 then return BN.COULEUR and BN.COULEUR.texte or color_white end
    return BN.RARE and BN.RARE[r] or color_white
end

local function Dessiner(bDepth, bSkybox)
    if bDepth or bSkybox then return end
    local now = RealTime()
    local oeil = EyePos()
    local moi = LocalPlayer()
    for p, a in pairs(auras) do
        local t = (now - a[1]) / DUREE
        if t >= 1 or not IsValid(p) or not p:Alive() then
            auras[p], nb = nil, nb - 1
        elseif not p:IsDormant() and not (p == moi and not p:ShouldDrawLocalPlayer()) then
            local pos = p:GetPos()
            if pos:DistToSqr(oeil) < PORTEE2 then
                -- monte vite, tient, puis s'éteint sur la seconde moitié
                local fort = math.min(1, t / 0.12) * (1 - math.max(0, (t - 0.5) / 0.5))
                col.r, col.g, col.b = a[2], a[3], a[4]

                render.SetMaterial(MAT_ANNEAU)
                for i = 1, ANNEAUX do
                    local u = math.Clamp(t * 1.5 - (i - 1) * 0.3, 0, 1)
                    if u > 0 and u < 1 then
                        col.a = 150 * fort * (1 - u)
                        vA.x, vA.y, vA.z = pos.x, pos.y, pos.z + 4 + u * 70
                        local d = 70 - u * 20
                        render.DrawQuadEasy(vA, HAUT, d, d, col, 0)
                        render.DrawQuadEasy(vA, BAS, d, d, col, 0)
                    end
                end

                render.SetMaterial(MAT_FILET)
                local tour = now * 0.8
                local c, s = math.cos(tour), math.sin(tour)
                col.a = 110 * fort
                for i = 1, FILETS do
                    local u = (t * 1.8 + i * 0.37) % 1           -- chaque filet repart du sol à son tour
                    local x, y = COS[i] * c - SIN[i] * s, SIN[i] * c + COS[i] * s
                    local r0, r1 = 20, 13
                    vA.x, vA.y, vA.z = pos.x + x * r0, pos.y + y * r0, pos.z + u * 50
                    vB.x, vB.y, vB.z = pos.x + x * r1, pos.y + y * r1, pos.z + u * 50 + 30
                    render.DrawBeam(vA, vB, 7 * (1 - u * 0.5), 0, 1, col)
                end
            end
        end
    end
    if nb <= 0 then
        nb = 0
        hook.Remove("PostDrawTranslucentRenderables", "ARK_Battle_Aura")
    end
end

local function DessinerVoile()
    local reste = voile.fin - RealTime()
    if reste <= 0 then
        hook.Remove("HUDPaint", "ARK_Battle_Aura")
        return
    end
    local w, h = ScrW(), ScrH()
    local e = math.floor(h * 0.09)
    surface.SetDrawColor(voile.r, voile.g, voile.b, 70 * reste / VOILE)
    surface.SetMaterial(MAT_BORD[1]) surface.DrawTexturedRect(0, 0, e, h)
    surface.SetMaterial(MAT_BORD[2]) surface.DrawTexturedRect(w - e, 0, e, h)
    surface.SetMaterial(MAT_BORD[3]) surface.DrawTexturedRect(0, 0, w, e)
    surface.SetMaterial(MAT_BORD[4]) surface.DrawTexturedRect(0, h - e, w, e)
end

net.Receive(NET_AURA, function()
    local p, r = net.ReadEntity(), net.ReadUInt(3)
    if not IsValid(p) or not p:IsPlayer() then return end
    local c = Teinte(r)
    local a = auras[p]
    if not a then
        a = {}
        auras[p], nb = a, nb + 1
    end
    a[1], a[2], a[3], a[4] = RealTime(), c.r, c.g, c.b
    hook.Add("PostDrawTranslucentRenderables", "ARK_Battle_Aura", Dessiner)

    if p == LocalPlayer() then
        voile.fin, voile.r, voile.g, voile.b = RealTime() + VOILE, c.r, c.g, c.b
        hook.Add("HUDPaint", "ARK_Battle_Aura", DessinerVoile)
    end
end)

