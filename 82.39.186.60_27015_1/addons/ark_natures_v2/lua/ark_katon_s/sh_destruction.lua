-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_s/sh_destruction.lua
-- sh_destruction.lua : géométrie et rythme du mur (serveur et client), puis jeu côté serveur.
-- Arkaia (natures V2, 12/12/2026), retouches marquees « Arkaia », geometrie et rendu non touches :
--   · degats par le chemin commun (CombatDamage:Apply, identifiant S.ID_JUTSU), valeurs du niveau du lanceur (S.Valeurs : arbre
--     et panel) ; feu au sol et brulure en tics de DoT, comme le kit Katon du 03/12 ; cibles filtrees par S.CibleValide ;
--   · signes V2 (ARK_MUDRAS_NV2) avec chakra et recharge de la barre (S.Payer : verifies avant les signes, payes au depart) ;
--   · chute des victimes sur le vrai modele (aucun proxy) ;
--   · tick serveur sans allocation par joueur (repere garde par sort, produits scalaires a la main).
local S = ARK_KATON_S
local GM = {
    T_FRONT = 1.3, D0 = 120, DMAX = 3000,      -- le front part de la bouche et traverse toute la zone en 1,3 s
    W0 = 210, KW = 0.40,                                  -- demi-largeur a la distance x (3 000 u -> 1 410 u)
    BANDE_AV = 70, BANDE_AR = 320,
    T_SOL = 4.0,                                          -- le sol balaye brule apres le passage, puis trace roussie
    DMG_FRONT = 45, DMG_SOL = 6, TIC_SOL = 0.5, BRULE_T = 4.3, BRULE_DMG = 5,
    HIT_MDL = "models/slayn/arkaia/arkaia_storm/anims/arkaia_storm_hits_communs.mdl",
    HIT_SEQ = "arkaia_storm_hits_communs_dwn0", HIT_T = 1.5667, HIT_V = 1.45, HIT_GEL = { 1.50, 2.75 },      -- chute 1,45 x plus vive : au sol 1 s apres le passage
    LEVE_SEQ = "arkaia_storm_hits_communs_dxn0", LEVE_T = 0.5333,
    PLAN = { avance = 0.10, segs = { { a = "destroyer_end" } } },
}
S.DM = GM
local function Avance(u)
    if u <= 0 then return 0 end
    if u > 1 then local v = math.min(u - 1, 1.02) return 1 + 0.32 * v - 0.157 * v * v end      -- bout de course : il avance encore en s'ecrasant
    return 0.45 * u + 0.55 * (1 - (1 - u) ^ 1.9)
end
GM.Avance = Avance
function GM.Front(t) return GM.D0 + (GM.DMAX - GM.D0) * Avance(t / GM.T_FRONT), t / GM.T_FRONT end
function GM.Queue(t) return 30 + (GM.DMAX - 30) * Avance((t - 0.50) / 1.15) end      -- la queue reste a la bouche 0,5 s, puis court derriere le front
local INV = {}
for i = 0, 128 do                                         -- instant de passage (table calculee au chargement)
    local a, b, c = 0, 1, i / 128
    for _ = 1, 30 do local m = (a + b) / 2 if Avance(m) < c then a = m else b = m end end
    INV[i] = a * GM.T_FRONT
end
INV[129] = INV[128]
function GM.TPasse(x)
    local k = (x - GM.D0) / (GM.DMAX - GM.D0) * 128
    k = k < 0 and 0 or k > 128 and 128 or k
    local i = math.floor(k)
    return INV[i] + (INV[i + 1] - INV[i]) * (k - i)
end
function GM.Larg(x) return GM.W0 + GM.KW * math.max(x, 0) end
function GM.Haut(x) return 250 + 500 * math.Clamp(x / 1300, 0, 1) ^ 0.8 end            -- 750 u au plus (~10 personnages)
function GM.Arc(s) return 0.55 * (1 - math.sqrt(1 - math.min(s * s * 0.956, 0.956))) end   -- ailes en retrait (ellipse de la couronne), en demi-largeurs
function GM.Repere(e)
    local f = e:GetCap():Forward()
    f.z = 0
    f:Normalize()
    return e:GetDepart(), f, Vector(f.y, -f.x, 0)
end
GM.T_FIN = GM.T_FRONT + 8.0

local cvActif = GetConVar("ark_katon_s_actif")             -- Arkaia : lue a chaque tick du sort, gardee une fois
function S.Actif() return cvActif:GetBool() end

-- animation de chute des victimes, jouée par l'addon des signes des mains s'il est là
-- Arkaia : signes V2 (ARK_MUDRAS_NV2) ; sans proxy (defaut), chute et releve sur le VRAI modele par M.GesteKit : leur repli wOS
-- est la meme chute que celle des gardes Raiton / Doton (memes anims Storm, memes durees 1,5667 s et 0,5333 s).
local function Mudras()
    local M = ARK_MUDRAS_NV2 or ARK_MUDRAS
    if M and M.ANIMS and not M.ANIMS[GM.HIT_SEQ] then M.ANIMS[GM.HIT_SEQ] = { mdl = GM.HIT_MDL, duree = GM.HIT_T } end
    if M and M.ANIMS and not M.ANIMS[GM.LEVE_SEQ] then M.ANIMS[GM.LEVE_SEQ] = { mdl = GM.HIT_MDL, duree = GM.LEVE_T } end
    if M and M.REPLIS then
        M.REPLIS[GM.HIT_SEQ] = M.REPLIS[GM.HIT_SEQ] or { "arkaia_m_beaten_onehitdown_long", dp = GM.HIT_T }
        M.REPLIS[GM.LEVE_SEQ] = M.REPLIS[GM.LEVE_SEQ] or { "arkaia_m_getup", dp = GM.LEVE_T }
    end
    return M
end
Mudras()
-- PIÈGE : une fonction de hook qui RENVOIE une valeur arrête les autres hooks de l'événement -> enveloppes sans retour
timer.Simple(0, function() Mudras() end)
hook.Add("InitPostEntity", "ArkKatonS_Anims", function() Mudras() end)

if not SERVER then return end
util.AddNetworkString("ArkKatonS_Brule")
util.AddNetworkString("ArkKatonS_Geste")

local function Son(e, nom, niv, pitch, vol) e:EmitSound("slayn/arkaia/arkaia_katon_s/" .. nom, niv, pitch, vol, CHAN_AUTO) end

-- Arkaia : points de raccord (ark_nv2/raccords/sv_katon_destruction.lua les remplit) ; replis si le kit tourne seul
S.ID_JUTSU = S.ID_JUTSU or "katon_s_destruction"
S.CibleValide = S.CibleValide or function(lanceur, v) return v ~= lanceur and v:Alive() end
S.Valeurs = S.Valeurs or function() return { degats = GM.DMG_FRONT, degats_sol = GM.DMG_SOL, degats_brulure = GM.BRULE_DMG } end
S.Payer = S.Payer or function() return true end

-- Arkaia : chemin commun des degats (escouade, gemmes de nature, reductions, boucliers) ; `dot` (feu au sol, brulure) = tic de DoT
-- (type « burn », sans renvoi, ARK_RunDoTTick), comme le kit Katon du 03/12. Sans CombatDamage : le DamageInfo du kit (DMG_BURN).
local function Degats(e, b, n, pos, dot)
    n = tonumber(n) or 0
    if n <= 0 or not IsValid(b) then return end
    local lan = e:GetLanceur()
    if CombatDamage and CombatDamage.Apply then
        local o = { jutsu_id = S.ID_JUTSU }
        if dot and ARK_RunDoTTick then
            ARK_RunDoTTick(function() CombatDamage:Apply(b, n, "burn", lan, nil, true, o) end)
        else
            CombatDamage:Apply(b, n, "jutsu", lan, nil, nil, o)
        end
        return
    end
    local dg = DamageInfo()
    dg:SetDamage(n)
    dg:SetDamageType(DMG_BURN)
    if IsValid(lan) then dg:SetAttacker(lan) end
    dg:SetInflictor(e)
    dg:SetDamagePosition(pos)
    b:TakeDamageInfo(dg)
end

local function Bruler(e, b)                                -- brûlure : un tic par seconde, pas de cumul
    b.ArkKatonS_Brule = b.ArkKatonS_Brule or {}
    local st = b.ArkKatonS_Brule
    st.fin, st.e = CurTime() + GM.BRULE_T, e
    if st.actif then return end
    st.actif = true
    local nom = "ArkKatonS_Brule_" .. b:EntIndex()
    timer.Create(nom, 1, 0, function()
        if not IsValid(b) or not b:Alive() or CurTime() > st.fin + 0.05 then st.actif = false timer.Remove(nom) return end
        if IsValid(st.e) and st.e.Valeurs then Degats(st.e, b, st.e.Valeurs.degats_brulure, b:GetPos(), true) end
    end)
end
function S.Eteindre(e)                                     -- arrêt anticipé : plus aucun tic de ce sort
    for b in pairs(e.Touches or {}) do
        local st = IsValid(b) and b.ArkKatonS_Brule
        if st and st.e == e then st.fin = 0 end
    end
end

-- Arkaia : chute, pose tenue au sol (gel du kit : la meme sequence a vitesse 0,01, a la phase du gel), puis releve, par M.GesteKit
-- (repli wOS des anims Storm, Mudras()). Chaque etape verifie que le geste joue est encore le sien (un autre sort l'a pu remplacer).
local function SuitChute(v, t1, seq)
    return IsValid(v) and v.ArkKatonS_Chute == t1 and v.ArkMudras_Kit ~= nil and v.ArkMudras_Kit.seq == seq
end
local function ChuteNative(M, v)
    local g, t1 = GM.HIT_GEL, CurTime()
    v.ArkKatonS_Chute = t1
    M.GesteKit(v, { seq = GM.HIT_SEQ, t0 = t1, vitesse = GM.HIT_V })
    timer.Simple(g[1] / GM.HIT_V, function()
        if not SuitChute(v, t1, GM.HIT_SEQ) then return end
        M.GesteKit(v, { seq = GM.HIT_SEQ, t0 = CurTime() - g[1] / 0.01, vitesse = 0.01 })
    end)
    timer.Simple(GM.HIT_T / GM.HIT_V + g[2], function()
        if not SuitChute(v, t1, GM.HIT_SEQ) then return end
        M.GesteKit(v, { seq = GM.LEVE_SEQ, t0 = CurTime(), vitesse = 1 })
        timer.Simple(GM.LEVE_T, function()
            if SuitChute(v, t1, GM.LEVE_SEQ) then M.GesteKit(v, nil) end
        end)
    end)
end

local function Reagir(e, v)                                -- la victime tombe en feu puis se relève, sans être repoussée
    net.Start("ArkKatonS_Brule")
    net.WriteEntity(e)
    net.WriteUInt(v:EntIndex(), 13)
    net.WriteFloat(GM.BRULE_T + 0.4)
    net.Broadcast()
    local M = Mudras()
    if M and M.GesteKit and M.ProxyActifs and not M.ProxyActifs() then      -- Arkaia : sans proxy (defaut), sur le vrai modele
        if v.ArkMudras or (M.LancerEnCours and M.LancerEnCours(v)) then return end
        ChuteNative(M, v)
    elseif M and M.EtatAnim and M.MODE then
        if v.ArkMudras or (M.LancerEnCours and M.LancerEnCours(v)) then return end      -- elle lance une technique : on ne coupe pas son anim
        local g = GM.HIT_GEL
        M.EtatAnim(v, { seq = GM.HIT_SEQ, t0 = CurTime(), pose = -1, fin = 0.08, fout = 0.3, mode = M.MODE.auto, une = true, v = GM.HIT_V,
                        de = 0, ga = g[1], gd = g[2], xf = GM.HIT_T })
        v.ArkKatonS_Chute = CurTime()
        local t1 = v.ArkKatonS_Chute
        timer.Simple(GM.HIT_T / GM.HIT_V + g[2], function()
            if not (IsValid(v) and v.ArkKatonS_Chute == t1 and v.ArkMudras_Anim and v.ArkMudras_Anim.seq == GM.HIT_SEQ) then return end
            M.EtatAnim(v, { seq = GM.LEVE_SEQ, t0 = CurTime(), pose = -1, fin = 0.06, fout = 0.3, mode = M.MODE.auto, une = true, v = 1,
                            de = 0, ga = 0, gd = 0, xf = GM.LEVE_T })
            timer.Simple(GM.LEVE_T, function()
                if IsValid(v) and v.ArkKatonS_Chute == t1 and v.ArkMudras_Anim and v.ArkMudras_Anim.seq == GM.LEVE_SEQ then M.EtatAnim(v, nil, 0.3) end
            end)
        end)
    else
        net.Start("ArkKatonS_Geste")
        net.WriteEntity(v)
        net.Broadcast()
    end
end

function S.Penser(e, t)                                    -- chaque tick serveur
    if not e.s0 then e.s0 = true Son(e, "ks_lancer.wav", 110, 92, 1) end
    if t < 0 then return end
    if t >= 0.05 and not e.s1 then e.s1 = true Son(e, "souffle_lancement.wav", 115, 84, 1) end
    if t >= 0.45 and not e.s2 then e.s2 = true Son(e, "ks_gronde.wav", 120, 96, 1) end
    if t >= GM.T_FRONT - 0.25 and not e.s3 then e.s3 = true Son(e, "ks_explosion_queue.wav", 120, 92, 0.9) end
    if t > GM.T_FRONT + GM.T_SOL then return end
    local lan, n, d = e:GetLanceur(), CurTime(), GM.Front(t)
    -- Arkaia : repere du sort garde (il ne bouge pas) et produits scalaires a la main : plus de vecteurs crees par joueur et par tick
    local rp = e.ArkRepere
    if not rp then
        local p0, f, r = GM.Repere(e)
        rp = { ox = p0.x, oy = p0.y, oz = p0.z, fx = f.x, fy = f.y, rx = r.x, ry = r.y }
        e.ArkRepere = rp
    end
    local val = e.Valeurs or S.Valeurs(1)
    local enCourse = t <= GM.T_FRONT + 0.1
    for _, v in player.Iterator() do
        if v ~= lan and v:Alive() then
            local vp = v:GetPos()
            local qx, qy, qz = vp.x - rp.ox, vp.y - rp.oy, vp.z - rp.oz
            local x, y = qx * rp.fx + qy * rp.fy, qx * rp.rx + qy * rp.ry
            local w = GM.Larg(x) + 40
            x = x + GM.Arc(math.Clamp(y / w, -1, 1)) * w      -- distance « le long de l'arc » : les ailes passent plus tard
            if x >= GM.D0 - 60 and x <= GM.DMAX + 80 then
                -- Arkaia : regles du serveur (allies, K.O., immunites, mondes) evaluees dans la zone seulement
                if enCourse and not e.Touches[v] and x <= d + GM.BANDE_AV and x >= d - GM.BANDE_AR and math.abs(y) <= w and math.abs(qz) < GM.Haut(x)
                    and S.CibleValide(lan, v) then
                    e.Touches[v] = true
                    Degats(e, v, val.degats, v:WorldSpaceCenter())
                    Bruler(e, v)
                    Reagir(e, v)
                end
                if x < d and math.abs(y) <= w * 0.95 and t - GM.TPasse(x) < GM.T_SOL and (e.Sol[v] or 0) <= n then
                    e.Sol[v] = n + GM.TIC_SOL
                    if S.CibleValide(lan, v) then
                        Degats(e, v, val.degats_sol, vp, true)
                        if not e.Touches[v] then e.Touches[v] = true Bruler(e, v) Reagir(e, v) end
                    end
                end
            end
        end
    end
end

local function Creer(p, cfg)
    if not IsValid(p) or not p:Alive() or not S.Actif() then return false end
    local e = ents.Create("ark_katon_s_destruction")
    if not IsValid(e) then return false end
    local y = Angle(0, p:EyeAngles().y, 0)
    e:SetPos(p:GetPos())
    e:SetAngles(y)
    e:SetLanceur(p)
    e:SetDepart(p:GetPos())
    e:SetCap(y)
    e:SetGraine(math.random(1, 9999))
    e:SetT0(CurTime() + 0.1)
    e.Touches, e.Sol = {}, {}
    e.Valeurs = cfg                                        -- Arkaia : valeurs du niveau, gardees pour tout le sort
    e:Spawn()
    return true
end

-- signes du rang S en marchant, puis souffle ; sans les signes V2 : départ immédiat
-- Arkaia : niveau du lanceur et paiement de la barre (S.Payer : verifie avant les signes, paye au vrai depart, rien si les signes
-- sont coupes ou si le lanceur ne peut plus lancer) ; `gratuit` = ni chakra ni recharge.
function S.Lancer(p, niveau, gratuit)
    if not S.Actif() then return false, "ark_katon_s_actif 0" end
    if not IsValid(p) or not p:IsPlayer() or not p:Alive() then return false, "joueur" end
    local cfg = S.Valeurs(niveau)
    if not cfg then return false, "valeurs" end
    local function Depart()
        if not IsValid(p) or not p:Alive() or not S.Actif() then return false, "empeche" end
        if not gratuit then
            local ok, m = S.Payer(p, cfg, niveau, true)
            if not ok then return false, m end
        end
        return Creer(p, cfg)
    end
    local M = ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.Faire and ARK_MUDRAS_NV2 or ARK_MUDRAS
    if not (M and M.Faire) then return Depart() end
    if M.EnCours and M.EnCours(p) then return false, "signes en cours" end
    if not gratuit then
        local ok, m = S.Payer(p, cfg, niveau, false)
        if not ok then return false, m end
    end
    return M.Faire(p, "katon", "S", Depart, { lancer = GM.PLAN })
end

-- Arkaia : commande d'essai `ark_katon_s_lancer` (admin) retiree ; la barre de combat est la seule porte.

