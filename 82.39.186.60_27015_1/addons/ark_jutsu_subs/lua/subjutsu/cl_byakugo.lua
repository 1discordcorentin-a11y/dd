-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_byakugo.lua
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

-- ============================================================================
--  SCEAU DE LA CENTAINE (client) — qui a le sceau, et depuis quand
--
--  Le serveur rediffuse l'état de chaque porteur chaque seconde ; sans nouvelles
--  pendant 3 s, l'état s'oublie (joueur parti, message perdu). Le rendu est fait
--  par ARK_BYAKUGO_FX (cl_byakugo_fx.lua), joueur par joueur visible.
-- ============================================================================

if SERVER then return end

local F = ARK_BYAKUGO_FX
local B = ARK_BYAKUGO
local TTL = 3

local etats = {}      -- [index du joueur] = { op, t0, tFin, total, regen, vu }
local particulesJusqua = 0

net.Receive("ArkByakugo", function()
    local op = net.ReadUInt(2)
    local idx = net.ReadUInt(13)
    local ecoule = net.ReadFloat()
    local total = net.ReadFloat()
    local regen = net.ReadBool()
    local now = CurTime()
    if op == B.OP_RIEN then etats[idx] = nil return end
    local s = etats[idx]
    if not s then s = {} etats[idx] = s end
    local debut = now - ecoule
    if op == B.OP_ACTIF then
        -- une rediffusion ne relance pas l'animation : on ne recale qu'un vrai écart
        if s.op ~= op or not s.t0 or math.abs(s.t0 - debut) > 0.6 then s.t0 = debut end
        s.tFin = nil
    else
        if s.op ~= op or not s.tFin or math.abs(s.tFin - debut) > 0.6 then
            s.tFin = debut
            s.t0 = s.t0 or (debut - 99)       -- arrivé pendant l'épuisement : le sceau était déjà déployé
        end
    end
    s.op, s.total, s.regen, s.vu = op, total, regen, now
end)

--- Le joueur à dessiner pour cet état, et sa tête (ou nil si elle est masquée).
local function Cible(idx, s, now)
    if now - s.vu > TTL then etats[idx] = nil return end
    local ply = Entity(idx)
    if not IsValid(ply) or not ply:IsPlayer() or ply:IsDormant() or not ply:Alive() or ply:GetNoDraw() then return end
    -- invisibilités par transparence (relu deux fois par seconde : GetColor crée une table)
    if now > (s.verifAlpha or 0) then
        s.verifAlpha = now + 0.5
        s.transparent = ply:GetColor().a < 60
    end
    if s.transparent then return end
    -- a la premiere personne (corps dessine ou non), le sceau du front serait au ras de l'objectif
    if ply == LocalPlayer() and (not ply:ShouldDrawLocalPlayer() or (ARK_CORPS_PP and ARK_CORPS_PP.Actif())) then return end
    local tete = ply.ARKHead
    if not IsValid(tete) or tete:GetNoDraw() then tete = nil end
    return ply, tete
end

local function Etat(s, now)
    local ta = now - (s.t0 or now)
    local tf = s.tFin and (now - s.tFin) or nil
    return F.Etat(ta, tf, s.op == B.OP_EPUISE and s.total or nil)
end

hook.Add("PostDrawOpaqueRenderables", "ArkByakugo_Sceau", function(dd, sky, ciel3d)
    if dd or ciel3d or (sky and render.GetRenderTarget()) or next(etats) == nil then return end
    local now = CurTime()
    local eye = EyePos()
    for idx, s in pairs(etats) do
        local ply, tete = Cible(idx, s, now)
        if ply then F.DessinerOpaque(ply, tete, Etat(s, now), eye:DistToSqr(ply:GetPos())) end
    end
end)

hook.Add("PostDrawTranslucentRenderables", "ArkByakugo_Aura", function(dd, sky)
    if dd or sky then return end
    local now = CurTime()
    local t, dt = CurTime(), FrameTime()
    if next(etats) ~= nil then
        local eye = EyePos()
        for idx, s in pairs(etats) do
            local ply, tete = Cible(idx, s, now)
            if ply then
                F.DessinerTranslucide(ply, tete, Etat(s, now), t, dt, s.regen and 1 or 0, nil, eye:DistToSqr(ply:GetPos()))
                particulesJusqua = now + 2
            end
        end
    end
    -- les particules finissent leur vie après le dernier porteur (2 s au plus)
    if now < particulesJusqua then F.DessinerParticules(t, dt) end
end)

