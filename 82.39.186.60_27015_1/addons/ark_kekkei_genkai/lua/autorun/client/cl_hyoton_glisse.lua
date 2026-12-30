-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_hyoton_glisse.lua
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

-- ═══════════════════════════════════════════════════════════════
--  HYOTON : COURSE DE GLACE — ce que tout le monde voit (22/10/2026)
-- ═══════════════════════════════════════════════════════════════
--
-- Report (Kanban #882) : « on voit juste de la glace derriere, il faudrait que
-- le sol soit glace en dessous de nous ». Le lanceur gele le sol a chaque
-- foulee : des plaques de givre se posent sous ses pieds, epousent la pente,
-- puis fondent derriere lui. La brume de glace le suit, chaque foulee souleve
-- de la poudre de givre et des paillettes, le sol craque comme une vitre, une
-- bouffee de froid au depart et a la fin.
--
-- Etat : `Hyoton_GlisseFin`, l'echeance posee par le serveur. Le client la
-- relit seul : rien ne peut rester colle (OPTIMISATION.md §6).
-- Cout : rien quand personne ne glisse (Active Set ARK_FxScan, sortie
-- immediate des hooks). Au-dela de 2500 u ni plaque ni fumee, au-dela de
-- 1500 u ni poudre ni paillettes.

if SERVER then return end

HYOTON_GLISSE = HYOTON_GLISSE or {}
local G = HYOTON_GLISSE

local NW_FIN       = "Hyoton_GlisseFin"
local CULL_SQR     = 2500 * 2500
local PROCHE_SQR   = 1500 * 1500
local PAS_SQR      = 22 * 22      -- une plaque toutes les 22 u : le chemin de glace est continu
local SAUT_SQR     = 260 * 260    -- plus loin d'une frame a l'autre : teleporte, pas de trainee entre deux
local NAISSANCE    = 0.14         -- la plaque s'etend
local VIE          = 2.6          -- puis tient
local FONTE        = 1.1          -- puis fond
local PAR_PORTEUR  = 64           -- anneau de plaques par lanceur
local DECOLLE      = 1.2          -- au-dessus du sol : pas de scintillement
local NORMALE_MIN  = 0.55         -- plus raide : un mur, pas un sol
local TRAINEE      = "arkaia_4_ice_slide"   -- la brume de glace (celle de la patinoire)
local RECUL        = 0            -- elle nait sous les pieds
local CUBE         = "models/slayn/arkaia/arkaia_cube025x025x025/arkaia_cube025x025x025.mdl"
-- Les materiaux des particules Lua sont CREES ICI, pas pris par leur nom.
-- GMod remplace `particle/particle_glow_04_additive` par un SpriteCard (shader
-- des .pcf) : dans un emetteur Lua il dessine des plans geants a rayures (vu
-- au labo, une image sur dix). Un UnlitGeneric a nous ne depend de personne.
local MAT_POUDRE = CreateMaterial("ArkHyotonGlissePoudre", "UnlitGeneric", {
    ["$basetexture"] = "particle/smokesprites0001",
    ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
})
local MAT_PAILLETTE = CreateMaterial("ArkHyotonGlissePaillette", "UnlitGeneric", {
    ["$basetexture"] = "particle/particle_glow_04",
    ["$additive"] = "1", ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
})
local PAS_SONS     = {
    "physics/glass/glass_sheet_step1.wav", "physics/glass/glass_sheet_step2.wav",
    "physics/glass/glass_sheet_step3.wav", "physics/glass/glass_sheet_step4.wav",
}
local SONDE_HAUT = Vector(0, 0, 40)
local SONDE_BAS  = Vector(0, 0, 30)
local GRAVITE_PAILLETTE = Vector(0, 0, -260)

-- Le givre : la tache de neige du jeu (sa forme, son alpha), deja publiee.
local matGivre = CreateMaterial("ArkHyotonGlisseGivre", "UnlitGeneric", {
    ["$basetexture"] = "slayn/arkaia/arkaia_overlays/snow_patch",
    ["$translucent"] = "1",
    ["$vertexcolor"] = "1",
    ["$vertexalpha"] = "1",
})
G.Materiau = matGivre

local TEINTE = { r = 214, g = 238, b = 255, a = 235 }
local couleur = Color(255, 255, 255, 255)    -- scratch du seul site de dessin

local porteurs = {}   -- [ply] = etat, pendant la course
local traines  = {}   -- [etat] = true, tant qu'une plaque reste a l'ecran
G.Porteurs, G.Traines = porteurs, traines

local function NouvelEtat(porteur)
    local st = { porteur = porteur, plaques = {}, tete = 0, jusqua = 0, actif = true,
                 loin = false, proche = true, dernier = Vector(), aDernier = false }
    for i = 1, PAR_PORTEUR do
        st.plaques[i] = { pos = Vector(), normale = Vector(0, 0, 1), w = 0, h = 0, rot = 0, ne = -1, lum = 1 }
    end
    return st
end

-- ── Particules en Lua : poudre, paillettes, bouffees ─────────────────────

local function Emetteur(st, pos)
    local em = st.emetteur
    if not em then
        em = ParticleEmitter(pos)
        st.emetteur = em
    end
    if em then em:SetPos(pos) end
    return em
end

local function Poudre(em, pos, dx, dy, lum, n, force)
    for _ = 1, n do
        local q = em:Add(MAT_POUDRE, pos)
        if q then
            q:SetVelocity(Vector(-dx * math.Rand(40, 90) * force + math.Rand(-25, 25) * force,
                                 -dy * math.Rand(40, 90) * force + math.Rand(-25, 25) * force,
                                 math.Rand(18, 45) * force))
            q:SetAirResistance(120)
            q:SetDieTime(math.Rand(0.5, 0.8) * force)
            q:SetStartAlpha(80 * lum) q:SetEndAlpha(0)
            q:SetStartSize(math.Rand(5, 8) * force) q:SetEndSize(math.Rand(16, 24) * force)
            q:SetRoll(math.Rand(0, 360)) q:SetRollDelta(math.Rand(-1, 1))
            q:SetColor(225 * lum, 242 * lum, 255 * lum)
        end
    end
end

local function Paillettes(em, pos, dx, dy, n)
    for _ = 1, n do
        local q = em:Add(MAT_PAILLETTE, pos)
        if q then
            q:SetVelocity(Vector(math.Rand(-35, 35) - dx * 30, math.Rand(-35, 35) - dy * 30, math.Rand(40, 110)))
            q:SetGravity(GRAVITE_PAILLETTE)
            q:SetDieTime(math.Rand(0.35, 0.7))
            q:SetStartAlpha(255) q:SetEndAlpha(0)
            q:SetStartSize(math.Rand(1.2, 2.4)) q:SetEndSize(0)
            q:SetColor(190, 235, 255)
        end
    end
end

--- Une bouffee de froid qui s'etale au sol (depart, fin).
local function Bouffee(pos)
    local em = ParticleEmitter(pos)
    if not em then return end
    for i = 1, 12 do
        local a = (i / 12) * math.pi * 2 + math.Rand(-0.2, 0.2)
        local q = em:Add(MAT_POUDRE, pos + Vector(0, 0, 6))
        if q then
            local v = math.Rand(160, 260)
            q:SetVelocity(Vector(math.cos(a) * v, math.sin(a) * v, math.Rand(10, 40)))
            q:SetAirResistance(260)
            q:SetDieTime(math.Rand(0.9, 1.4))
            q:SetStartAlpha(130) q:SetEndAlpha(0)
            q:SetStartSize(math.Rand(14, 22)) q:SetEndSize(math.Rand(48, 70))
            q:SetRoll(math.Rand(0, 360)) q:SetRollDelta(math.Rand(-0.8, 0.8))
            q:SetColor(215, 238, 255)
        end
    end
    Paillettes(em, pos + Vector(0, 0, 4), 0, 0, 14)
    em:Finish()
end
G.Bouffee = Bouffee

-- ── Le givre au sol ────────────────────────────────────────────────────

local trSol = { mask = bit.bor(MASK_SOLID, CONTENTS_WATER), output = {} }
local resSol = trSol.output

--- Pose une plaque de givre sous `pos`, allongee dans le sens de `dir`.
local function Poser(st, pos, dir, now)
    trSol.start  = pos + SONDE_HAUT
    trSol.endpos = pos - SONDE_BAS
    trSol.filter = st.porteur
    util.TraceLine(trSol)
    if not resSol.Hit or resSol.StartSolid or resSol.HitNormal.z < NORMALE_MIN then return end

    st.tete = st.tete % PAR_PORTEUR + 1
    local p = st.plaques[st.tete]
    local h, n = resSol.HitPos, resSol.HitNormal
    p.pos.x, p.pos.y, p.pos.z = h.x + n.x * DECOLLE, h.y + n.y * DECOLLE, h.z + n.z * DECOLLE
    p.normale:Set(n)
    p.rot = -math.deg(math.atan2(dir.y, dir.x)) + math.Rand(-8, 8)
    p.w = math.Rand(74, 92)          -- dans le sens de la course
    p.h = math.Rand(46, 58)
    p.ne = now
    -- Le givre ne brille pas dans le noir : la lumiere du lieu, lue une fois.
    local lc = render.GetLightColor(p.pos)
    p.lum = math.Clamp((lc.x * 0.3 + lc.y * 0.59 + lc.z * 0.11) * 2.4, 0.3, 1)
    st.jusqua = now + VIE + FONTE

    if st.proche then
        local em = Emetteur(st, p.pos)
        if em then
            local dx, dy = dir.x, dir.y
            local l = math.sqrt(dx * dx + dy * dy)
            if l > 0.001 then dx, dy = dx / l, dy / l else dx, dy = 0, 0 end
            if st.proprio then
                Poudre(em, p.pos, dx, dy, p.lum, 3, 1.5)
            else
                Poudre(em, p.pos, dx, dy, p.lum, 2, 1)
            end
            Paillettes(em, p.pos, dx, dy, 3)
        end
    end
end
G.Poser = Poser

-- ── La brume qui suit ────────────────────────────────────────────────

local function RetirerFumee(st)
    if IsValid(st.fumee) then
        st.fumee:StopParticles()
        st.fumee:Remove()
    end
    st.fumee = nil
end

local function PlacerFumee(d, pos, vx, vy, yawRepli)
    local yaw = (vx * vx + vy * vy > 25) and math.deg(math.atan2(vy, vx)) or yawRepli
    local r = math.rad(yaw)
    d:SetPos(Vector(pos.x - math.cos(r) * RECUL, pos.y - math.sin(r) * RECUL, pos.z))
    d:SetAngles(Angle(0, yaw - 90, 0))
end

local function CreerFumee(st, pos, vx, vy, yawRepli)
    if IsValid(st.fumee) then return end
    local d = ClientsideModel(CUBE)
    if not IsValid(d) then return end
    d:SetNoDraw(true)
    PlacerFumee(d, pos, vx, vy, yawRepli)
    ParticleEffectAttach(TRAINEE, PATTACH_ABSORIGIN_FOLLOW, d, 0)
    st.fumee = d
end

local function Liberer(st)
    RetirerFumee(st)
    if st.emetteur then st.emetteur:Finish() end
    st.emetteur = nil
end

--- Fait avancer un lanceur : `pos` ses pieds, (`vx`, `vy`) sa vitesse au sol,
--- `yaw` son regard (repli a l'arret), `auSol` s'il touche terre.
local function Avancer(st, pos, vx, vy, yaw, auSol, now)
    -- LA BRUME N'EST PAS POUR LE COUREUR. Elle forme un mur de givre le long
    -- du trajet : de dos, en 3e personne, la camera est dedans et l'ecran
    -- devient blanc (mesure au labo, 90 % de l'image). Les autres la voient ;
    -- lui garde le sol gele et une poudre de givre plus fournie.
    if st.proprio then
        if IsValid(st.fumee) then RetirerFumee(st) end
    elseif not st.loin then
        if not IsValid(st.fumee) then CreerFumee(st, pos, vx, vy, yaw)
        else PlacerFumee(st.fumee, pos, vx, vy, yaw) end
    end
    if not auSol then return end
    if not st.aDernier then
        st.dernier:Set(pos)
        st.aDernier = true
        Poser(st, pos, vector_up, now)
        return
    end
    local d2 = pos:DistToSqr(st.dernier)
    if d2 > SAUT_SQR then
        st.dernier:Set(pos)
    elseif d2 >= PAS_SQR then
        Poser(st, pos, pos - st.dernier, now)
        st.dernier:Set(pos)
    end
end

-- ── Debut / fin, par l'Active Set ──────────────────────────────────────

local function Debut(ply, forcerProche)
    if not IsValid(ply) or porteurs[ply] then return end
    local st = NouvelEtat(ply)
    st.proprio = ply == LocalPlayer()
    porteurs[ply] = st
    traines[st] = true
    st.jusqua = CurTime() + VIE + FONTE
    local pos = ply:GetPos()
    local d2 = forcerProche and 0 or EyePos():DistToSqr(pos)
    st.loin, st.proche = d2 > CULL_SQR, d2 < PROCHE_SQR
    if st.proche then Bouffee(pos) end
    return st
end

-- `ply` peut deja etre NULL (deconnexion) : tout l'etat vit ici, pas sur lui.
local function Fin(ply)
    local st = porteurs[ply]
    porteurs[ply] = nil
    if not st then return end
    st.actif = false
    Liberer(st)
    if IsValid(ply) and st.proche and (not ply.Alive or ply:Alive()) then Bouffee(ply:GetPos()) end
end
G.Debut, G.Fin, G.Avancer = Debut, Fin, Avancer

local actifs = {}
ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
if ARK_FxScan.RegisterFloatEnd then
    ARK_FxScan.RegisterFloatEnd(NW_FIN, actifs, Debut, Fin)
else
    ARK_FxScan._pending[#ARK_FxScan._pending + 1] = {
        kind = "floatEnd", nw = NW_FIN, set = actifs, onAdd = Debut, onRemove = Fin,
    }
end

-- ── Par frame : seulement si quelqu'un glisse ─────────────────────────

local prochainCull = 0
hook.Add("Think", "Hyoton_Glisse_Think", function()
    if not next(porteurs) then return end
    local now = CurTime()
    local eye
    if now >= prochainCull then
        prochainCull = now + 0.2
        eye = EyePos()
    end
    for ply, st in pairs(porteurs) do
        if IsValid(ply) and not st.simule then
            local pos = ply:GetPos()
            if eye then
                local d2 = eye:DistToSqr(pos)
                st.loin, st.proche = d2 > CULL_SQR, d2 < PROCHE_SQR
                if st.loin then RetirerFumee(st) end
                if not st.proche and st.emetteur then st.emetteur:Finish() st.emetteur = nil end
            end
            if ply:Alive() then
                if not st.loin then
                    local v = ply:GetVelocity()
                    Avancer(st, pos, v.x, v.y, ply:EyeAngles().y, ply:OnGround() or ply:WaterLevel() >= 1, now)
                end
            elseif IsValid(st.fumee) then
                RetirerFumee(st)
            end
        end
    end
end)

hook.Add("PostDrawTranslucentRenderables", "Hyoton_Glisse_Givre", function(bDepth, bSky)
    if bDepth or bSky then return end
    if not next(traines) then return end
    local now = CurTime()
    render.SetMaterial(matGivre)
    for st in pairs(traines) do
        if not st.actif and now > st.jusqua then
            traines[st] = nil
        elseif not st.loin then
            for i = 1, PAR_PORTEUR do
                local p = st.plaques[i]
                local age = now - p.ne
                if p.ne >= 0 and age < VIE + FONTE then
                    local a, s = 1, 1
                    if age < NAISSANCE then
                        local k = age / NAISSANCE
                        a, s = k, 0.55 + 0.45 * k * (2 - k)
                    elseif age > VIE then
                        local k = (age - VIE) / FONTE
                        a, s = 1 - k * k, 1 + 0.05 * k
                    end
                    couleur.r = TEINTE.r * p.lum
                    couleur.g = TEINTE.g * p.lum
                    couleur.b = TEINTE.b * p.lum
                    couleur.a = TEINTE.a * a
                    render.DrawQuadEasy(p.pos, p.normale, p.w * s, p.h * s, couleur, p.rot)
                end
            end
        end
    end
end)

-- Le sol craque comme une vitre. Le serveur coupe le pas normal de son cote.
hook.Add("PlayerFootstep", "Hyoton_Glisse_Pas", function(ply, pos, pied, son, volume)
    if not porteurs[ply] then return end
    ply:EmitSound(PAS_SONS[math.random(#PAS_SONS)], 62, math.random(104, 124), math.min(1, (volume or 0.5) * 1.2))
    return true
end)

-- Le labo (et rien d'autre) fait courir une entite qui n'est pas un joueur.
function G.Simuler(ent, proprio)
    local st = Debut(ent, true)
    if st then st.simule, st.proprio = true, proprio and true or false end
    return st
end

