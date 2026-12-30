-- oink.industries
-- lua source: addons/ark_saiken/lua/autorun/sh_ark_saiken_gueule.lua
-- sh_ark_saiken_gueule.lua (26/11/2026) : Saiken rang A « Gueule de Saiken » (idee S8, choisie par Toshi le 25/11) :
-- « La tête géante de Saiken sort du sol derrière toi et souffle un nuage corrosif qui rampe et explose. »
-- Deroule (temps depuis le lancement, apres les mudras Suiton A branches par sh_ark_saiken_mudras.lua) :
--   0,00 le sol se gonfle de bave derriere le lanceur (dome de bave qui tremble, grondement s_grave)
--   0,50 la TETE de la forme complete (vrai modele arkaia_saiken_saiken.mdl, echelle 6 ; queues, bras et jambes reduits a rien,
--        tout ce qui est sous le sol coupe par un plan) jaillit et se dresse (sequences spe_charge puis spe_charge_l)
--   1,85 elle plonge et ouvre la gueule (spe_1, gueule ouverte tenue au ralenti) : nuage corrosif bas, vert-jaune, qui rampe au sol
--        devant le lanceur (rendu du gaz de la forme complete : volutes sk_gaz, flaques d'acide), fils de bave entre les machoires
--   4,05 4 deflagrations acides en chaine le long du nuage (le nuage est consume), victimes a terre (chute dwn0 puis releve dxn0)
--   4,40 la tete replonge (sequence fin) dans sa flaque de bave
-- 27/11 V2 (Toshi, mots exacts : « saiken ajoute les main qui sortent du sol sur la rang A et les main ce pose sur le sol et il crache
-- le venein ») : les MAINS de la forme (bras agrandis x2,2, chaine refaite par cinematique inverse dans BuildBonePositions) sortent du
-- sol de chaque cote de la tete puis se plaquent au sol (appui de bete) ; la gueule CRACHE un jet de venin acide visible qui balaie
-- jusqu'aux victimes, le nuage nait la ou il tombe.
-- 27/11 V3 (Toshi : « les main c trop laisse tombée mais dcp le bas du corp es pas bon normalement il es plus gros nan ? ») :
-- mains abandonnees (G.MAINS = false, code V2 garde mais coupe) ; le bas du corps n'est plus enfonce (G.DESC = 0) : le gros corps
-- de limace du vrai modele (ventre large a la base, qui s'affine vers la tete) sort du sol avec la tete ; queues, bras et jambes
-- sont reduits a leur point d'attache sur le corps (plus de sommets du ventre tires sous terre).
-- Le cou reste fixe au trou (os « neck » recale dans BuildBonePositions) ; la hauteur suit une courbe propre + 35 % du mouvement
-- vertical de l'anim ; bassin et dos gardent la pose droite du repos, enfonces sous le cou (le corps de limace ne sort jamais). Degats et durees PROVISOIRES (entre la Bulle-prison C et la forme complete S).
ARK_SAIKEN = ARK_SAIKEN or {}
ARK_SAIKEN.GUEULE = ARK_SAIKEN.GUEULE or {}
local G = ARK_SAIKEN.GUEULE
local DOS = "slayn/arkaia/arkaia_saiken/saiken/"
G.MODELE = "models/slayn/arkaia/arkaia_saiken/saiken/arkaia_saiken_saiken.mdl"
G.ECHELLE = 6               -- forme complete (S) : 8
G.RECUL = 640               -- trou derriere le lanceur (gueule ouverte juste au-dessus de lui)
G.DESC = 0                  -- V3 : bas du corps (bassin, dos) droit sous le cou, a sa place : le gros ventre sort du sol (V1-V2 : 300, cou seul)
G.MAINS = false             -- V3 : mains de la V2 abandonnees (Toshi : « trop laisse tombée »)
G.HAUT = 450                -- hauteur visee de l'os de la tete au-dessus du sol (hors part de l'anim)
G.KZ = 0.35                 -- part du mouvement vertical de l'anim gardee
G.X0 = 170                  -- debut du nuage devant le lanceur
G.LEN, G.VIT = 1350, 1000   -- front du nuage : x = LEN (1 - exp(-u VIT / LEN))
G.W0, G.W1 = 150, 390       -- demi-largeur du nuage au debut / a 1 000 u
G.T = { sort = 0.50, dresse = 1.20, plonge = 1.85, souffle = 2.25, ferme = 3.95, ferme2 = 4.30, replonge = 4.40, fin = 5.45, fx = 7.8,
         mains = 0.62, appui = 1.00, posees = 1.32, plonge_mains = 4.65, sous = 5.30 }
-- V2 : bras de la forme (os l/r upperarm, forearm, hand) agrandis, mains posees de chaque cote de la tete
G.BRAS_K = 2.2              -- les mains du modele font ~7 u de large a l'echelle 1 : x 6 x 2,2 = ~90 u
G.BRAS = { lat = 360, av = 300, epaule_lat = 240, epaule_av = 140, epaule_z = -40 }   -- coude ~127 u au-dessus du sol en appui (essai_bras_skg.lua)
G.BOUMS = { { 4.05, 0.14, 30 }, { 4.31, 0.40, -55 }, { 4.57, 0.66, 45 }, { 4.83, 0.92, -25 } }   -- instant, fraction du nuage, decalage lateral
G.R_BOUM = 300
G.DEGATS = { gaz = 4, boum = 40, boum_min = 18 }           -- PROVISOIRES

function G.Front(u)
    if u <= 0 then return 0 end
    return G.LEN * (1 - math.exp(-u * G.VIT / G.LEN))
end
function G.TFront(x)                -- s apres le debut du souffle ou le front atteint x
    local k = x / G.LEN
    if k >= 0.999 then return 99 end
    return -G.LEN / G.VIT * math.log(1 - k)
end
function G.Larg(x) return G.W0 + (G.W1 - G.W0) * math.Clamp(x / 1000, 0, 1) ^ 0.8 end
function G.DansNuage(o, f, r, p, t)
    local u = t - G.T.souffle
    if u <= 0 then return false end
    local v = p - o
    local x, y = v:Dot(f) - G.X0, math.abs(v:Dot(r))
    if x < -140 or x > G.Front(u) + 60 then return false end
    return y < G.Larg(math.max(x, 0)) + 30 and math.abs(v.z) < 260
end
function G.Boums(o, f, r)
    local xf = G.Front(G.BOUMS[1][1] - G.T.souffle)
    local L = {}
    for i, b in ipairs(G.BOUMS) do L[i] = { t = b[1], p = o + f * (G.X0 + b[2] * xf) + r * b[3] } end
    return L
end
-- point d'impact du venin au sol, u s apres le debut du crachat (balaie vers les victimes puis va-et-vient)
function G.ImpactVenin(o, f, r, u)
    local k = math.Clamp(u / 1.0, 0, 1)
    local x = G.X0 + 40 + 560 * (1 - (1 - k) ^ 2) + 50 * math.sin(u * 3.0) * k
    local y = 110 * math.sin(u * 2.4) * math.Clamp(u / 0.6, 0, 1)
    return o + f * x + r * y
end
-- pose d'un bras (sig = 1 gauche, -1 droite) a l'instant t : epaule S (sous le sol), coude E, poignet W, direction des doigts D
function G.BrasPose(e, t, sig)
    local T, B = G.T, G.BRAS
    local sc = G.ECHELLE * G.BRAS_K
    local Zv = Vector(0, 0, 1)
    local side = e.r * -sig
    local dirF = e.f * 0.75 + side * 0.65
    dirF:Normalize()
    local H = e.mains[sig]
    local S = e.trou + side * B.epaule_lat + e.f * B.epaule_av + Zv * B.epaule_z
    local Wg = H - dirF * (2.6 * sc) + Zv * (2.3 * sc)
    local W, D
    if t < T.mains then
        W, D = H - Zv * 450, Zv
    elseif t < T.appui then                                    -- la main jaillit du sol, doigts en l'air
        local k = (t - T.mains) / (T.appui - T.mains)
        k = 1 - (1 - k) ^ 3
        W = H - dirF * 30 + Zv * (-330 + 530 * k)
        D = Zv + dirF * 0.25
    elseif t < T.posees then                                   -- elle s'abat et se plaque au sol
        local k = (t - T.appui) / (T.posees - T.appui)
        k = k * k
        local W0 = H - dirF * 30 + Zv * 200
        W = W0 + (Wg - W0) * k + Zv * (70 * math.sin(math.pi * k))
        D = Zv * (1 - k) + dirF * k
    elseif t < T.replonge then                                 -- appui
        W, D = Wg + Zv * (4 * math.sin(t * 2.1 + sig)), dirF
    elseif t < T.plonge_mains then                             -- se decolle
        local k = math.Clamp((t - T.replonge) / (T.plonge_mains - T.replonge), 0, 1)
        k = k * k * (3 - 2 * k)
        W, D = Wg + Zv * (90 * k), dirF + Zv * (0.5 * k)
    else                                                       -- replonge dans la bave
        local k = math.Clamp((t - T.plonge_mains) / (T.sous - T.plonge_mains), 0, 1) ^ 1.5
        W, D = Wg + Zv * (90 - 560 * k) - dirF * (60 * k), dirF * (1 - k) - Zv * k
    end
    D:Normalize()
    local L1, L2 = 14.93 * sc, 12.21 * sc
    local v = W - S
    local dd = v:Length()
    local u = v / math.max(dd, 1)
    dd = math.Clamp(dd, math.abs(L1 - L2) + 1, (L1 + L2) * 0.999)
    local a = (L1 * L1 - L2 * L2 + dd * dd) / (2 * dd)
    local h = math.sqrt(math.max(L1 * L1 - a * a, 0))
    local pole = Zv + side * 0.6
    local n = pole - u * pole:Dot(u)
    if n:LengthSqr() < 1e-4 then n = side - u * side:Dot(u) end
    n:Normalize()
    return S, S + u * a + n * h, S + u * dd, D, side, sc
end
local function Sol(p)
    local tr = util.TraceLine({ start = p + Vector(0, 0, 200), endpos = p - Vector(0, 0, 2000), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or p
end

-- anim de lancer apres les signes (ark_mudras_local, sh_lancers.lua) : paumes frappees au sol (UchihaFlameForm) ; la technique part
-- quand les mains touchent le sol. Pose seulement si le kit des mudras n'a rien prevu pour Suiton A.
local function AnimLancer()
    local M = ARK_MUDRAS_NV2
    if not (M and M.TECH and M.LANCERS and M.LANCERS.uchihaflame) then return end
    M.TECH.suiton = M.TECH.suiton or {}
    if not M.TECH.suiton.A then M.TECH.suiton.A = { avance = 0.0, segs = { { a = "uchihaflame" } } } end
end
AnimLancer()
hook.Add("Initialize", "ArkSaiken_Gueule_Lancer", AnimLancer)

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("ArkSaiken_Gueule")
    util.PrecacheModel(G.MODELE)
    G.EN = G.EN or {}
    local EN = G.EN
    local Z = Vector(0, 0, 1)
    local SEQ_STA, SEQ_DWN, SEQ_DXN, DWN, DXN = "arkaia_doton_garde_sta0", "arkaia_doton_garde_dwn0", "arkaia_doton_garde_dxn0", 1.5667, 0.5333
    local function Dbg(s) hook.Run("ArkErm_Debug", "gueule " .. s) end
    local function Nom(c) return c:IsPlayer() and c:Nick() or tostring(c) end
    local function Evt(nom, ply, p1, p2, v)
        net.Start("ArkSaiken_Gueule")
        net.WriteString(nom)
        net.WriteEntity(ply)
        net.WriteVector(p1 or Vector())
        net.WriteVector(p2 or Vector())
        net.WriteFloat(v or 0)
        net.Broadcast()
    end
    -- TOUT son passe aussi par ArkErm_Son (releve par les films du banc). Volumes : les deflagrations dominent (k5, earshot :
    -- au meme volume, les sons d'eau faisaient un fond continu) ; memes gains dans le montage du film (outils/montage_skg.py)
    local VOL_SONS = { ["s_boum.wav"] = 1.0, ["s_hit.wav"] = 0.85, ["s_eau_choc.wav"] = 0.75, ["s_souffle.wav"] = 0.5, ["s_grave.wav"] = 0.55,
                       ["s_swing_grand.wav"] = 0.5, ["s_eau.wav"] = 0.32 }
    local function Son(ply, f, p, niv, pit, vol)
        sound.Play(DOS .. f, p, niv or 90, pit or 100, vol or VOL_SONS[f] or 1)
        hook.Run("ArkErm_Son", IsValid(ply) and ply or game.GetWorld(), DOS .. f, "jouer", 0)
    end
    local function PFX(nom, pos, rayon, o) if ARK_POSTFX and ARK_POSTFX.Declencher then pcall(ARK_POSTFX.Declencher, nom, pos, rayon, nil, o) end end
    local function Anim(c, seq, v, fin, fout)
        if not (ARK_SAIKEN.EtatAnim and ARK_SAIKEN.ANIMS_PROXY and ARK_SAIKEN.ANIMS_PROXY[seq]) then return false end
        ARK_SAIKEN.EtatAnim(c, { seq = seq, t0 = CurTime(), vitesse = v or 1, boucle = false, fin = fin or 0.12, fout = fout or 0, haut = false })
        return true
    end
    -- 1re bouffee de gaz : touche (1cmnsta0) un peu ralentie
    local function Touche(c)
        if not c:IsPlayer() or not c:Alive() then return end
        local jeton = (c.ArkSkReac or 0) + 1
        c.ArkSkReac = jeton
        if not Anim(c, SEQ_STA, 0.85, 0.12) then return end
        timer.Simple(1.4 / 0.85 + 0.05, function() if IsValid(c) and c.ArkSkReac == jeton then ARK_SAIKEN.EtatAnim(c, nil, 0.25) end end)
    end
    -- deflagration : a terre (1cmndwn0) puis releve (1cmndxn0), comme l'eclatement de la Bulle-prison
    local function Chute(c)
        if not c:IsPlayer() or not c:Alive() then return end
        local jeton = (c.ArkSkReac or 0) + 1
        c.ArkSkReac = jeton
        if not Anim(c, SEQ_DWN, 1, 0.1) then return end
        timer.Simple(DWN - 0.05, function()
            if IsValid(c) and c.ArkSkReac == jeton and c:Alive() then Anim(c, SEQ_DXN, 1, 0.25, 0.3) end
        end)
        timer.Simple(DWN + DXN + 0.05, function()
            if IsValid(c) and c.ArkSkReac == jeton then ARK_SAIKEN.EtatAnim(c, nil, 0.3) end
        end)
    end
    -- 18/12/2026 : ni deflagration ni gaz a travers un mur (ARK_SAIKEN.VoitCible, sv_arkaia.lua). Deflagration : vue depuis
    -- son point, 40 u au-dessus du sol. Gaz : vue depuis l'axe du nuage au droit de la victime, a la meme hauteur.
    local function Voit(depart, c)
        local V = ARK_SAIKEN.VoitCible
        return not V or V(depart, c)
    end
    -- Arkaia : cibles du serveur (ARK_SAIKEN.CibleValide, sv_arkaia.lua), sinon la regle du kit ; depart (option) : il faut
    -- voir la victime depuis ce point
    local function Victimes(e, centre, R, depart)
        local L = {}
        local V = ARK_SAIKEN.CibleValide
        for _, c in ipairs(ents.FindInSphere(centre, R)) do
            if V then
                if V(e.ply, c) and (not depart or Voit(depart, c)) then L[#L + 1] = c end
            elseif c ~= e.ply and (c:IsPlayer() or c:IsNPC()) and (not c:IsPlayer() or c:Alive()) then L[#L + 1] = c end
        end
        return L
    end
    local function GazVoit(e, c, t)
        local x = math.Clamp((c:GetPos() - e.o):Dot(e.f) - G.X0, 0, G.Front(t - G.T.souffle))
        return Voit(e.o + e.f * (G.X0 + x) + Z * 40, c)
    end
    -- Arkaia : degats par le chemin commun (ARK_SAIKEN.Degats : CombatDamage, identifiant de la technique)
    local function Degats(ply, c, dmg)
        if ARK_SAIKEN.Degats then return ARK_SAIKEN.Degats(ply, c, dmg, "gueule") end
        local dg = DamageInfo()
        dg:SetAttacker(IsValid(ply) and ply or c)
        dg:SetInflictor(IsValid(ply) and ply or c)
        dg:SetDamage(dmg)
        dg:SetDamageType(DMG_ACID)
        c:TakeDamageInfo(dg)
    end
    local function Val(e, cle, defaut) local v = e.cfg and tonumber(e.cfg[cle]) return v or defaut end
    -- sons (instant, fichier, lieu, niveau, hauteur)
    local SONS = {
        { 0.00, "s_grave.wav", "trou", 92, 78 }, { 0.06, "s_eau.wav", "trou", 85, 70 },
        { 0.50, "s_eau_choc.wav", "trou", 98, 74 }, { 0.64, "s_swing_grand.wav", "trou", 90, 80 },
        { 1.25, "s_grave.wav", "tete", 95, 70 },
        { 1.85, "s_swing_grand.wav", "tete", 90, 70 },
        { 2.25, "s_souffle.wav", "tete", 95, 78 }, { 2.35, "s_eau.wav", "nuage", 85, 70 },   -- V2 : crachat de venin
        { 5.05, "s_eau_choc.wav", "trou", 95, 62 }, { 5.12, "s_eau.wav", "trou", 88, 58 },
    }
    -- k3 (earshot : fond continu, LRA 0,9 LU) : s_boum (3,5 s) reserve a la 1re deflagration, plus rien de long avant elle
    local SONS_BOUM = { "s_boum.wav", "s_hit.wav", "s_eau_choc.wav", "s_hit.wav" }
    if G.MAINS then SONS[#SONS + 1] = { 1.32, "s_eau_choc.wav", "trou", 95, 92 } end        -- V2 : les mains se plaquent au sol
    -- cfg (Arkaia) : valeurs du niveau (panel) : degats_gaz, degats_boum, degats_boum_min ; sans cfg : celles du kit
    function G.Lancer(ply, cfg)
        if not IsValid(ply) or not ply:Alive() then return false end
        if EN[ply] then return false end
        local y = Angle(0, ply:EyeAngles().y, 0)
        local f, r = y:Forward(), y:Right()
        local o = Sol(ply:GetPos())
        local trou = Sol(o - f * G.RECUL)
        local e = { ply = ply, t0 = CurTime(), o = o, f = f, r = r, trou = trou, vus = {}, a_terre = {}, n = 0, cfg = istable(cfg) and cfg or nil }
        EN[ply] = e
        Evt("debut", ply, o, trou, y.y)
        Dbg(string.format("debut %s o %s trou %s", Nom(ply), tostring(o), tostring(trou)))
        local lieux = { trou = trou + Z * 60, tete = o - f * 200 + Z * 380, nuage = o + f * 500 + Z * 60 }
        for _, s in ipairs(SONS) do
            timer.Simple(s[1], function() if EN[ply] == e then Son(ply, s[2], lieux[s[3]], s[4], s[5]) end end)
        end
        timer.Simple(G.T.sort, function() if EN[ply] == e then PFX("atterrissage_geant", trou, 3200, { force = 0.45, couleur = Color(206, 196, 255) }) end end)
        -- deflagrations en chaine
        for i, b in ipairs(G.Boums(o, f, r)) do
            timer.Simple(b.t, function()
                if EN[ply] ~= e then return end
                local p = Sol(b.p)
                Evt("boum", ply, p, Vector(), i)
                -- k1 (earshot) : 8 sons en 0,8 s noyes dans le souffle -> un seul son par deflagration (deux pour la premiere)
                Son(ply, SONS_BOUM[i] or "s_eau_choc.wav", p + Z * 40, 100, 88 + 6 * i)
                if i == 1 then Son(ply, "s_eau_choc.wav", p + Z * 40, 95, 84) end
                if i == 1 then PFX("coup_geant", p, 3200, { force = 0.5 }) end
                local R = G.R_BOUM
                for _, c in ipairs(Victimes(e, p + Z * 40, R, p + Z * 40)) do
                    local v = c:GetPos() - p
                    v.z = 0
                    local dist = v:Length()
                    v = dist > 1 and v / dist or f
                    local bmax, bmin = Val(e, "degats_boum", G.DEGATS.boum), Val(e, "degats_boum_min", G.DEGATS.boum_min)
                    Degats(ply, c, math.Round(bmax - (bmax - bmin) * math.Clamp(dist / R, 0, 1)))
                    if not IsValid(c) or (c:IsPlayer() and not c:Alive()) then continue end
                    local pv = v * 380 + Z * 330
                    if c:IsPlayer() then c:SetVelocity(pv - c:GetVelocity()) c.ArkSkGueuleVol = CurTime() else c:SetVelocity(pv) end
                    if not e.a_terre[c] then e.a_terre[c] = true Chute(c) end
                    Dbg(string.format("boum %d touche %s (%.0f u)", i, Nom(c), dist))
                end
            end)
        end
        return true
    end
    -- le gaz ronge (et ralentit : NW ArkSaikenGaz, hook ArkSaiken_Gaz de la forme complete) jusqu'a la 1re deflagration
    hook.Add("Think", "ArkSaiken_Gueule", function()
        local now = CurTime()
        for ply, e in pairs(EN) do
            local t = now - e.t0
            if t > G.T.fx then
                EN[ply] = nil
            elseif t >= G.T.souffle and t < G.BOUMS[1][1] and now >= (e.prochain or 0) then
                e.prochain = now + 0.3
                e.n = e.n + 1
                for _, c in ipairs(Victimes(e, e.o + e.f * (G.X0 + 600), 1500)) do
                    if G.DansNuage(e.o, e.f, e.r, c:GetPos(), t) and GazVoit(e, c, t) then
                        if not e.vus[c] then
                            e.vus[c] = true
                            Touche(c)
                            Dbg(string.format("gaz touche %s a %.2f s", Nom(c), t))
                        end
                        Degats(ply, c, Val(e, "degats_gaz", G.DEGATS.gaz))
                        if not IsValid(c) then continue end
                        if c.SetNWFloat then c:SetNWFloat("ArkSaikenGaz", now + 0.5) end
                        if ARK_SAIKEN.Ralentir then ARK_SAIKEN.Ralentir(c, "saiken_gaz", 0.45, 0.5) end   -- Arkaia
                        if ARK_SAIKEN.SkEvt and e.n % 2 == 1 then pcall(ARK_SAIKEN.SkEvt, "ronge", c, c:GetPos(), Z, 1) end
                    end
                end
            end
        end
    end)
    hook.Add("GetFallDamage", "ArkSaiken_Gueule", function(p)
        if (p.ArkSkGueuleVol or 0) > CurTime() - 3 then return 0 end
    end)
    hook.Add("PlayerDeath", "ArkSaiken_Gueule", function(p) EN[p] = nil end)
    function G.Arreter(p) EN[p] = nil end                                   -- Arkaia : changement de perso (sv_arkaia.lua)
    concommand.Add("ark_saiken_gueule", function(ply)
        if not ARK_SAIKEN.COMMANDES_BANC then return end                    -- Arkaia : essai du banc seulement
        if IsValid(ply) and not ply:IsSuperAdmin() and not game.SinglePlayer() then return end
        G.Lancer(IsValid(ply) and ply or player.GetHumans()[1])
    end)
    return
end

-- ================================================================== CLIENT
local K = ARK_SAIKEN.K
if not K then return end
local L, H = K.L, K.H
local sin, cos, exp, min, max, sqrt, pi, floor, abs = math.sin, math.cos, math.exp, math.min, math.max, math.sqrt, math.pi, math.floor, math.abs
local Z = Vector(0, 0, 1)
local S = G.ECHELLE
local BL = { { 250, 250, 255 }, { 196, 198, 216 } }
local GAZ_BAS, GAZ_HAUT, ALLUME = { 200, 230, 118 }, { 236, 234, 248 }, { 248, 255, 200 }
local function Mel(a, b, k) return { a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k } end
local T = G.T
local ACT = {}
G.ACT = ACT                 -- casts en cours (client), lu par l'apercu hors jeu outils/mock_skg.lua

-- ---------------------------------------------------------------- pose de la tete (sequence, cycle, hauteur, gelee)
local NF = { spe_charge = 10, spe_charge_l = 25, spe_1 = 38, fin = 20 }
local function Cy(seq, fr) return fr / (NF[seq] - 1) end
local function Pose(t)
    if t < T.sort then return "spe_charge", 0 end
    if t < T.dresse then return "spe_charge", Cy("spe_charge", 9 * L(T.sort, T.dresse, t)) end
    if t < T.plonge then return "spe_charge_l", ((t - T.dresse) / 0.8333) % 1 end
    if t < T.souffle then return "spe_1", Cy("spe_1", 12 * (t - T.plonge) / (T.souffle - T.plonge)) end
    if t < T.ferme then return "spe_1", Cy("spe_1", 12 + 16 * (t - T.souffle) / (T.ferme - T.souffle)) end
    if t < T.ferme2 then return "spe_1", Cy("spe_1", 28 + 9 * (t - T.ferme) / (T.ferme2 - T.ferme)) end
    return "fin", Cy("fin", 14 * min((t - T.ferme2) / (T.fin - T.ferme2), 1))
end
local FONDU = { spe_charge_l = 0.10, spe_1 = 0.12, fin = 0.18 }
local function Haut(t)
    if t < T.sort then return -700 end
    if t < T.replonge then
        local k = min((t - T.sort) / 0.55, 1)
        local h = -620 + (G.HAUT + 620) * (1 - (1 - k) ^ 3)
        local tp = t - T.sort - 0.40
        if tp > 0 then h = h + 55 * exp(-tp * 4.5) * sin(tp * 11) end            -- rebond gelatineux
        return h
    end
    local k = min((t - T.replonge) / (T.fin - T.replonge), 1)
    return G.HAUT - (G.HAUT + 700) * k ^ 1.7
end
local GEL = { { T.sort + 0.22, 0.20, 4.0, 12 }, { T.plonge + 0.28, -0.12, 5.0, 14 }, { T.ferme2, 0.08, 4.0, 12 } }
local function Gel(t)
    local s = 0
    for _, q in ipairs(GEL) do
        local u = t - q[1]
        if u > 0 then s = s + q[2] * exp(-u * q[3]) * sin(u * q[4]) end
    end
    return math.Clamp(s, -0.3, 0.3)
end

-- ---------------------------------------------------------------- fondu de pose (repris de _forme_pilotable.lua)
local function MatEnt(cs)
    local M = Matrix()
    M:SetTranslation(cs:GetPos())
    M:SetAngles(cs:GetAngles())
    return M
end
local function Quat(M, sc)
    local m00, m01, m02 = M:GetField(1, 1) / sc, M:GetField(1, 2) / sc, M:GetField(1, 3) / sc
    local m10, m11, m12 = M:GetField(2, 1) / sc, M:GetField(2, 2) / sc, M:GetField(2, 3) / sc
    local m20, m21, m22 = M:GetField(3, 1) / sc, M:GetField(3, 2) / sc, M:GetField(3, 3) / sc
    local tr = m00 + m11 + m22
    if tr > 0 then
        local s = sqrt(tr + 1) * 2
        return 0.25 * s, (m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s
    elseif m00 > m11 and m00 > m22 then
        local s = sqrt(1 + m00 - m11 - m22) * 2
        return (m21 - m12) / s, 0.25 * s, (m01 + m10) / s, (m02 + m20) / s
    elseif m11 > m22 then
        local s = sqrt(1 + m11 - m00 - m22) * 2
        return (m02 - m20) / s, (m01 + m10) / s, 0.25 * s, (m12 + m21) / s
    end
    local s = sqrt(1 + m22 - m00 - m11) * 2
    return (m10 - m01) / s, (m02 + m20) / s, (m12 + m21) / s, 0.25 * s
end
local MF = Matrix()
local function Melanger(A, B, a)
    local sa, sb = A:GetForward():Length(), B:GetForward():Length()
    if sa < 1e-4 or sb < 1e-4 then return B end
    local w1, x1, y1, z1 = Quat(A, sa)
    local w2, x2, y2, z2 = Quat(B, sb)
    if w1 * w2 + x1 * x2 + y1 * y2 + z1 * z2 < 0 then w2, x2, y2, z2 = -w2, -x2, -y2, -z2 end
    local w, x, y, z = Lerp(a, w1, w2), Lerp(a, x1, x2), Lerp(a, y1, y2), Lerp(a, z1, z2)
    local n = sqrt(w * w + x * x + y * y + z * z)
    w, x, y, z = w / n, x / n, y / n, z / n
    local sc = Lerp(a, sa, sb)
    MF:SetField(1, 1, (1 - 2 * (y * y + z * z)) * sc) MF:SetField(1, 2, (2 * (x * y - z * w)) * sc) MF:SetField(1, 3, (2 * (x * z + y * w)) * sc)
    MF:SetField(2, 1, (2 * (x * y + z * w)) * sc) MF:SetField(2, 2, (1 - 2 * (x * x + z * z)) * sc) MF:SetField(2, 3, (2 * (y * z - x * w)) * sc)
    MF:SetField(3, 1, (2 * (x * z - y * w)) * sc) MF:SetField(3, 2, (2 * (y * z + x * w)) * sc) MF:SetField(3, 3, (1 - 2 * (x * x + y * y)) * sc)
    MF:SetTranslation(LerpVector(a, A:GetTranslation(), B:GetTranslation()))
    return MF
end

-- os de la forme complete jamais vus (queues, bras, jambes) et bas du corps tenu droit sous le cou
local OS_CACHES = { "r thigh", "r calf", "r foot", "l thigh", "l calf", "l foot" }
local OS_BRAS = { [1] = { "l upperarm", "l forearm", "l hand" }, [-1] = { "r upperarm", "r forearm", "r hand" } }   -- V2 : montres
for _, c in ipairs({ "l tail0", "l tail1", "l tail02", "r tail2", "r tail1", "r tail0" }) do for k = 1, 4 do OS_CACHES[#OS_CACHES + 1] = c .. k end end
local OS_CORPS = { "3skn00t0", "spine", "spine1", "body", "eff" }
local function Classer(n)
    n = string.lower(n or "")
    if n == "3skn00t0" or n == "spine" or n == "spine1" or n == "body" or n == "eff" then return "corps" end
    if n:find("arm", 1, true) or n:find("hand", 1, true) then return G.MAINS and "bras" or "cache" end
    if n:find("tail", 1, true) or n:find("thigh", 1, true) or n:find("calf", 1, true) or n:find("foot", 1, true) then return "cache" end
end

-- repere d'un os de bras : Z = sig * direction du membre (axe du SMD), Y = sig * « haut » (ou vers la tete quand le membre est
-- vertical) -> paume vers le sol quand la main est a plat ; X = Y x Z (repere direct, verifie sur la pose de reference du SMD)
local function CadreBras(o, dir, side, sig, sc)
    local w = L(0.95, 0.6, abs(dir.z))
    local ref = Z * w - side * (1 - w)
    local Y = ref - dir * ref:Dot(dir)
    if Y:LengthSqr() < 1e-6 then Y = -side - dir * (-side):Dot(dir) end
    Y:Normalize()
    Y = Y * sig
    local Zc = dir * sig
    local X = Y:Cross(Zc)
    local M = Matrix()
    M:SetField(1, 1, X.x * sc) M:SetField(2, 1, X.y * sc) M:SetField(3, 1, X.z * sc)
    M:SetField(1, 2, Y.x * sc) M:SetField(2, 2, Y.y * sc) M:SetField(3, 2, Y.z * sc)
    M:SetField(1, 3, Zc.x * sc) M:SetField(2, 3, Zc.y * sc) M:SetField(3, 3, Zc.z * sc)
    M:SetTranslation(o)
    return M
end

G._CadreBras = CadreBras        -- pour l'essai hors jeu (outils/mock_skg.lua)

-- point d'un os (coordonnees locales du SMD, echelle 1) -> monde
local function PtOs(cs, id, v)
    local M = id and cs:GetBoneMatrix(id)
    if not M then return nil end
    return (LocalToWorld(v * S, angle_zero, M:GetTranslation(), M:GetAngles()))
end

-- BuildBonePositions : fondu de pose, bas du corps droit sous le cou, os caches, puis cou recale au trou (x, y), hauteur de la tete,
-- gelee (etirement / ecrasement au trou). k2 : dans ce rappel, GetBoneMatrix rend toujours la matrice d'ORIGINE meme apres un
-- SetBoneMatrix -> tout est calcule dans une table, et chaque os n'est ecrit qu'une fois, a la fin.
local function Construire(cs, nb)
    local e = cs.ArkSkG
    if not e or not e.os or not e.os.neck or not e.os.head then return end
    if not e.classe and nb > 0 then                       -- une fois : complete les listes d'os par leur nom
        e.classe = true
        for i = 0, nb - 1 do
            local c = Classer(cs:GetBoneName(i))
            if c == "cache" then e.cache[i] = true elseif c == "corps" then e.corps[i] = true end
        end
        local nc, nk = 0, 0
        for _ in pairs(e.cache) do nc = nc + 1 end
        for _ in pairs(e.corps) do nk = nk + 1 end
        print(string.format("[skg] os : %d en tout, %d caches, %d du bas du corps", nb, nc, nk))
    end
    local ME = MatEnt(cs)
    local inv = ME:GetInverseTR()
    local fd, a = e.fondu, 1
    if fd then
        a = (CurTime() - fd.t0) / fd.d
        if a >= 1 then e.fondu, fd = nil, nil else a = a * a * (3 - 2 * a) end
    end
    local Mf, brut = {}, {}
    for i = 0, nb - 1 do
        local M = cs:GetBoneMatrix(i)
        if M then
            if not e.cache[i] then
                if fd and fd.snap[i] then M = Melanger(ME * fd.snap[i], M, a) * Matrix() end     -- copie (Melanger rend une matrice partagee)
                brut[i] = inv * M
            end
            Mf[i] = M
        end
    end
    e.brut = brut
    if not Mf[e.os.neck] or not Mf[e.os.head] then return end
    -- bas du corps : pose droite du repos (1re construction, spe_charge image 0), place sous le cou et enfonce de G.DESC
    if not e.refcorps and brut[e.os.neck] then
        e.refcorps = {}
        for id in pairs(e.corps) do if brut[id] then e.refcorps[id] = brut[id] end end      -- matrices neuves (inv * M), jamais modifiees
        e.refcou = brut[e.os.neck]
        -- V3 : pour chaque os cache, racine de sa chaine (1er ancetre cache sous un os visible) et sa pose de reference
        e.racine, e.refRac = {}, {}
        for id in pairs(e.cache) do
            local r, par = id, cs:GetBoneParent(id)
            while par and par >= 0 and e.cache[par] do r, par = par, cs:GetBoneParent(par) end
            e.racine[id] = r
            if not e.refRac[r] and Mf[r] then e.refRac[r] = inv * Mf[r] end
        end
    end
    if e.refcorps then
        local off = Mf[e.os.neck]:GetTranslation() - (ME * e.refcou):GetTranslation() - Z * G.DESC
        for id, R in pairs(e.refcorps) do
            local M = ME * R
            M:SetTranslation(M:GetTranslation() + off)
            Mf[id] = M
        end
    end
    -- queues, bras, jambes : reduits a un point loin sous le sol (aucun sommet de la tete ou du cou n'a de poids sur ces os,
    -- verifie sur le SMD ; ceux du corps qui en ont partent sous terre)
    local MZ = Matrix()
    MZ:SetTranslation(e.trou - Z * 900)
    MZ:Scale(Vector(0.001, 0.001, 0.001))
    local offc = e.refcou and (Mf[e.os.neck]:GetTranslation() - (ME * e.refcou):GetTranslation() - Z * G.DESC)
    for id in pairs(e.cache) do
        local R = e.racine and e.refRac[e.racine[id] or -1]
        if R and offc then
            local Mr = Matrix()
            Mr:SetTranslation((ME * R):GetTranslation() + offc)
            Mr:Scale(Vector(0.001, 0.001, 0.001))
            Mf[id] = Mr
        else
            Mf[id] = MZ
        end
    end
    -- sens du modele : la machoire doit regarder vers l'avant du lanceur (correction au quart de tour pres, mesuree une fois)
    if e.yawfix == nil and e.os.kup and Mf[e.os.kup] then
        local Mu = Mf[e.os.kup]
        local p1 = LocalToWorld(Vector(0, -48, 0) * S, angle_zero, Mu:GetTranslation(), Mu:GetAngles())
        local p0 = LocalToWorld(Vector(0, -10, 0) * S, angle_zero, Mu:GetTranslation(), Mu:GetAngles())
        local d = p1 - p0
        local ay = math.deg(math.atan2(d.y, d.x)) - (cs:GetAngles().y)
        e.yawfix = -math.Round(math.NormalizeAngle(ay) / 90) * 90
        print(string.format("[skg] sens du modele : machoire a %.0f deg de l'avant -> correction %d", math.NormalizeAngle(ay), e.yawfix))
    end
    local pn, ph, pe = Mf[e.os.neck]:GetTranslation(), Mf[e.os.head]:GetTranslation(), cs:GetPos()
    local cz = e.trou.z + e.Hh + G.KZ * (ph.z - pe.z - 125 * S)
    local d = Vector(e.trou.x - pn.x, e.trou.y - pn.y, cz - ph.z)
    local s = e.gel or 0
    local A = Matrix()
    A:Translate(e.trou)
    A:Scale(Vector(1 - 0.5 * s, 1 - 0.5 * s, 1 + s))
    A:Translate(d - e.trou)
    local estBras = {}
    for _, ids in pairs(e.bras) do for _, id in pairs(ids) do estBras[id] = true end end
    for i, M in pairs(Mf) do if not estBras[i] then cs:SetBoneMatrix(i, A * M) end end
    -- V2 : bras et mains (positions deja en monde, pas de recalage)
    local t = CurTime() - e.t0
    for sig, ids in pairs(e.bras) do
        if ids[1] and ids[2] and ids[3] then
            local Sp, Ep, Wp, D, side, sc = G.BrasPose(e, t, sig)
            local d1, d2 = Ep - Sp, Wp - Ep
            d1:Normalize()
            d2:Normalize()
            cs:SetBoneMatrix(ids[1], CadreBras(Sp, d1, side, sig, sc))
            cs:SetBoneMatrix(ids[2], CadreBras(Ep, d2, side, sig, sc))
            cs:SetBoneMatrix(ids[3], CadreBras(Wp, D, side, sig, sc))
        end
    end
end
-- rendu : rien avant la sortie ; tout ce qui est sous le sol coupe
local function Dessin(cs, flags)
    local e = cs.ArkSkG
    if not e or CurTime() - e.t0 < T.sort - 0.04 then return end
    local av = render.EnableClipping(true)
    render.PushCustomClipPlane(Z, e.trou.z - 2)
    cs:DrawModel(flags)
    render.PopCustomClipPlane()
    render.EnableClipping(av)
end

-- bouche : centre, direction, levre haute, levre basse, ouverture (u)
local function Bouche(e)
    local cs = e.cs
    if not IsValid(cs) or not e.os.kup or not e.os.kdn then return end
    local u1, d1 = PtOs(cs, e.os.kup, Vector(0, -44, -5)), PtOs(cs, e.os.kdn, Vector(0, -44, 6))
    local u0, d0 = PtOs(cs, e.os.kup, Vector(0, -12, -5)), PtOs(cs, e.os.kdn, Vector(0, -12, 4))
    if not (u1 and d1 and u0 and d0) then return end
    local dir = (u1 - u0) + (d1 - d0)
    dir:Normalize()
    return (u1 + d1) * 0.5, dir, u1, d1, (u1 - d1):Length()
end

-- ---------------------------------------------------------------- nuage
-- 08/12 : pas (facultatif) = coroutine.yield, appele entre les paquets de traces au sol pour etaler la preparation sur
-- plusieurs images (voir Prep plus bas) ; les donnees obtenues sont les memes qu'en une fois
local function PrepNuage(e, pas)
    local g = e.g + 2.9
    local N = 180
    local P = {}
    local xm = G.Front(G.BOUMS[#G.BOUMS][1] - T.souffle)
    e.xm = xm
    for k = 1, N do
        local q = ((k - 0.5) / N) ^ 0.9
        local x = xm * q * (0.94 + 0.08 * H(g, k))
        local y = (H(g, k + 200) * 2 - 1) * G.Larg(x) * 0.85
        local p = e.o + e.f * (G.X0 + x) + e.r * y
        P[k] = { x = x, y = y, p = p, b = T.souffle + G.TFront(x) + 0.12 * H(g, k + 400), h = 10 + H(g, k + 800) ^ 1.8 * (70 + 130 * q),
                 s = (85 + 120 * q) * (0.65 + 0.7 * H(g, k + 1000)), h2 = H(g, k + 1200), m = 0.35 + 0.65 * H(g, k + 1300) }
        P[k].sol = (k % 5 == 1) and K.SolZ(p.x, p.y, p.z) or (P[k - 1] and P[k - 1].sol) or e.o.z
        if pas and k % 45 == 0 then pas() end
    end
    e.B = G.Boums(e.o, e.f, e.r)
    for _, q in ipairs(P) do
        local best, bd
        for i, b in ipairs(e.B) do
            local dx, dy = q.p.x - b.p.x, q.p.y - b.p.y
            local d = sqrt(dx * dx + dy * dy)
            if d < G.R_BOUM * 1.2 and (not bd or d < bd) then best, bd = i, d end
        end
        q.tb = best and e.B[best].t or (T.fx - 1.6)
    end
    e.P = P
    e.FL = {}
    for k = 1, 7 do
        local x = xm * (k - 0.5) / 7
        local c = e.o + e.f * (G.X0 + x) + e.r * ((H(g, k + 2000) - 0.5) * G.Larg(x))
        c.z = K.SolZ(c.x, c.y, c.z)
        e.FL[k] = { G = K.DisquePrep(c, 120 + 130 * k / 7, 6), b = T.souffle + G.TFront(x) + 0.1, rot = k * 1.7 }
        if pas then pas() end
    end
end

-- 08/12 : ~480 traces au sol (nuage + flaques des mains) sortent de l'image du lancement : une coroutine les fait par
-- paquets (<= 50 traces) a chaque Think, et ce qui reste est fini d'un coup au premier usage (nuage au souffle, flaques
-- des mains a T.posees). K.CUR est remis comme au lancement pendant chaque paquet : memes sols qu'avant.
local function PrepPas(e)
    local av = K.CUR
    K.CUR = e.cur
    local ok, err = coroutine.resume(e.NJ)
    K.CUR = av
    if not ok or coroutine.status(e.NJ) == "dead" then
        e.NJ = nil
        if not ok then
            print("[ark_saiken] gueule prep " .. tostring(err))
            e.P, e.FL, e.xm, e.MAIN = e.P or {}, e.FL or {}, e.xm or 1, {}
        end
    end
end
local function PrepFinir(e) while e.NJ do PrepPas(e) end end

local function Nuage(e, t, cam, V)
    if e.NJ then
        if t < T.souffle then return end       -- avant le souffle le nuage ne dessine rien (tout attend t > T.souffle)
        PrepFinir(e)
    end
    local g = e.g + 2.9
    local f, r = e.f, e.r
    -- sol ronge sous le nuage
    for k, q in ipairs(e.FL) do
        local tt = t - q.b
        if tt > 0 then K.Disque(q.G, 0.4 + 0.6 * L(0, 0.6, tt), q.rot, { 235, 245, 215 }, 0.75 * L(0, 0.2, tt) * (1 - L(T.fx - 2.0, T.fx - 0.6, t)), "sk_flaque", 2 + 0.1 * k) end
    end
    -- la masse qui rampe
    for k, q in ipairs(e.P) do
        local age = t - q.b
        if age > 0 then
            local ac = 1 - L(q.tb - 0.02, q.tb + 0.22, t)
            if ac > 0.01 then
                local ig = L(q.tb - 0.35, q.tb, t)
                local u = min(age / 3.5, 1)
                local gon = 0.45 + 0.55 * L(0, 0.35, age) + 0.45 * u + 0.25 * ig
                local av = 150 * (1 - exp(-age * 2.0))
                local ht = q.h * (0.5 + 0.5 * L(0, 0.5, age)) + 16 * age
                local m = min(max((ht - 15) / 200, 0), 1)
                local col = Mel(GAZ_BAS, GAZ_HAUT, (0.10 + 0.6 * m) * q.m)
                if ig > 0 then col = Mel(col, ALLUME, ig * 0.8) end
                V[#V + 1] = { q.p.x + f.x * av + r.x * q.y * 0.15 * u, q.p.y + f.y * av + r.y * q.y * 0.15 * u, q.sol + q.s * 0.40 * gon + ht * 0.75, q.s * gon,
                              (q.h2 - 0.5) * 1.2 + age * (q.h2 - 0.5) * 0.5, col, 0.72 * L(0, 0.22, age) * ac * (1 - L(T.fx - 1.6, T.fx - 0.3, t)), 1 + 6 * u, mir = k % 2 == 0 }
            end
        end
    end
    -- le front : gros rouleaux
    local u = t - T.souffle
    local ft = G.Front(u)
    if u > 0 and t < G.BOUMS[#G.BOUMS][1] + 0.1 then
        local w = G.Larg(ft)
        for q = 1, 16 do
            local y = (q / 16 * 2 - 1.06) * w
            local p = e.o + f * (G.X0 + ft + 30 - 0.0004 * y * y + 24 * sin(q * 2 + t * 9)) + r * y
            local ac = 1 - L(G.BOUMS[#G.BOUMS][1] - 0.1, G.BOUMS[#G.BOUMS][1] + 0.1, t)
            V[#V + 1] = { p.x, p.y, e.o.z + 55 + 50 * H(g, q + 4000) + 30 * sin(t * 11 + q), (95 + 60 * ft / e.xm) * (0.8 + 0.5 * H(g, q + 4100)), 0.5 * sin(t * 5 + q),
                          Mel(GAZ_BAS, GAZ_HAUT, 0.30 + 0.35 * H(g, q + 4200)), 0.70 * L(0, 0.12, u) * ac, 2 + 2 * H(g, q), mir = q % 2 == 0 }
        end
    end
    -- filets de souffle au-dessus du nuage
    if u > 0 and u < 2.0 then
        for q = 1, 12 do
            local y = (H(g, q + 5000) * 2 - 1)
            local lg = 360 + 260 * H(g, q + 5100)
            local xt = ft * (0.75 + 0.3 * H(g, q + 5200))
            local pts = {}
            for i = 0, 14 do
                local s = i / 14
                local x = xt - lg * (1 - s)
                if x > 0 then
                    local p = e.o + f * (G.X0 + x) + r * (y * G.Larg(x) * 0.8 + 22 * sin(s * 6 - t * 8 + q))
                    pts[#pts + 1] = { p.x, p.y, e.o.z + 50 + 130 * H(g, q + 5300) + 18 * sin(s * 5 + q), 9 * max(sin(pi * s), 0.02) ^ 0.8, L(0, 0.3, s) * L(1, 0.85, s) }
                end
            end
            K.Tube(pts, cam, { c = { { 255, 255, 255 }, { 214, 236, 170 } }, a = 0.5 * (1 - L(1.3, 2.0, u)) * L(0, 0.2, u), ns = 6, mat = "sk_voile", ou = -t * 3 })
        end
    end
end

-- jet de la gueule jusqu'au sol devant le lanceur
local function Jet(e, t, cam, V)
    if t < T.souffle - 0.06 or t > T.ferme + 0.25 then return end
    local b, d = Bouche(e)
    if not b then return end
    local g = e.g + 6.1
    local J = G.ImpactVenin(e.o, e.f, e.r, max(t - T.souffle, 0)) + Z * 40          -- V2 : la vapeur suit le venin
    local P1 = b + d * 230
    local a0 = L(T.souffle - 0.06, T.souffle + 0.08, t) * (1 - L(T.ferme - 0.15, T.ferme + 0.2, t))
    for q = 1, 36 do
        local u = 0.35 + 0.65 * ((t * 2.3 + H(g, q)) % 1)                -- V2 : le debut du filet de venin reste net
        local s1 = 1 - u
        local p = b * (s1 * s1) + P1 * (2 * s1 * u) + J * (u * u)
        local dv = 70 * u
        V[#V + 1] = { p.x + (H(g, q + 3100) - 0.5) * dv * 3, p.y + (H(g, q + 3200) - 0.5) * dv * 3, p.z + (H(g, q + 3300) - 0.5) * dv + 30 * u, 30 + 90 * u, 0.6 * sin(q + t * 3),
                      Mel(GAZ_BAS, GAZ_HAUT, 0.35 + 0.5 * H(g, q)), 0.42 * a0 * L(0, 0.06, u) * L(1, 0.8, u), 1 + 3 * u, mir = q % 2 == 0 }
    end
    -- trainees du souffle
    for q = 1, 5 do
        local ph = (t * 1.6 + q * 0.37) % 1
        local pts = {}
        for i = 0, 12 do
            local u = min(max(ph * 1.4 - 0.4 + 0.4 * i / 12, 0), 1)
            local s1 = 1 - u
            local p = b * (s1 * s1) + P1 * (2 * s1 * u) + J * (u * u) + e.r * (30 * (H(g, q + 50) - 0.5) * u * 4)
            pts[#pts + 1] = { p.x, p.y, p.z, 7 * max(sin(pi * i / 12), 0.03) ^ 0.8 * (0.6 + u), L(0, 0.1, u) * L(1, 0.85, u) }
        end
        K.Tube(pts, cam, { c = { { 255, 255, 255 }, { 220, 240, 180 } }, a = 0.55 * a0, ns = 6, mat = "sk_voile", ou = -t * 4 })
    end
    K.Lueur(b + d * 40, 260, { 210, 240, 140 }, 0.55 * a0)
end

-- V2 : CRACHAT DE VENIN : filet epais d'acide, de la gueule au sol, qui balaie jusqu'aux victimes ; eclaboussures a l'impact
local VENIN = { { 214, 248, 92 }, { 92, 146, 28 } }          -- V2 (k6 : filet K.ACIDE trop pale, confondu avec le gaz)
local function Venin(e, t, cam)
    if t < T.souffle - 0.05 or t > T.ferme + 0.2 then return end
    local b, d = Bouche(e)
    if not b then return end
    local g = e.g + 8.3
    local u = max(t - T.souffle, 0)
    local a0 = L(T.souffle - 0.05, T.souffle + 0.06, t) * (1 - L(T.ferme - 0.1, T.ferme + 0.2, t))
    local I = G.ImpactVenin(e.o, e.f, e.r, u)
    I.z = K.SolZ(I.x, I.y, e.o.z) + 4
    local P1 = b + d * (b:Distance(I) * 0.45) + Z * 50
    -- arrivee progressive du filet au debut (il sort de la gueule)
    local smax = L(0, 0.22, u)
    local pts, coeur = {}, {}
    for i = 0, 18 do
        local s = i / 18 * smax
        local s1 = 1 - s
        local p = b * (s1 * s1) + P1 * (2 * s1 * s) + I * (s * s)
        local r = (46 * (1 - s) + 24 * s + 14 * L(0.85, 1, s)) * (0.85 + 0.15 * sin(t * 31 + i * 1.3))
        local ox, oy = 6 * sin(t * 19 + i * 0.8) * s, 6 * cos(t * 17 + i * 0.7) * s
        pts[#pts + 1] = { p.x + ox, p.y + oy, p.z, r, 1 }
        coeur[#coeur + 1] = { p.x + ox, p.y + oy, p.z, r * 0.45, 1 }
    end
    K.Tube(pts, cam, { c = VENIN, a = a0, ns = 12, ou = -t * 5, eu = 160, mat = "sk_bave" })
    K.Tube(coeur, cam, { c = { { 255, 255, 190 }, { 214, 246, 96 } }, a = 0.85 * a0, ns = 8, ou = -t * 7, eu = 120, mat = "sk_bave" })
    -- paquets de venin le long du filet
    local li = {}
    for q = 1, 22 do
        local ph = (t * 2.8 + H(g, q)) % 1
        if ph < smax then
            local s1 = 1 - ph
            local p = b * (s1 * s1) + P1 * (2 * s1 * ph) + I * (ph * ph)
            local j = 26 * ph
            li[#li + 1] = { p.x + (H(g, q + 30) - 0.5) * j * 2, p.y + (H(g, q + 50) - 0.5) * j * 2, p.z + (H(g, q + 70) - 0.5) * j, 16 + 22 * H(g, q + 90), 0, 196, 238, 80, 245 * a0 }
        end
    end
    -- gouttes qui jaillissent du point d'impact
    if smax >= 1 then
        for q = 1, 18 do
            local ph = (t * 2.6 + H(g, q + 200)) % 1
            local an = H(g, q + 220 + floor(t * 2.6 + H(g, q + 200)) * 7) * 6.283
            local v = 140 + 160 * H(g, q + 240)
            li[#li + 1] = { I.x + cos(an) * v * ph, I.y + sin(an) * v * ph, I.z + 300 * ph - 560 * ph * ph, 10 + 12 * H(g, q + 260), 0, 206, 242, 96, 235 * a0 * (1 - ph) }
        end
        K.Couronne(I, I.z - 2, 40, 125, 75 + 25 * sin(t * 17), K.ACIDE, 0.85 * a0, t, g, 7)
        K.Lueur(I + Z * 30, 160, { 200, 240, 110 }, 0.45 * a0)
    end
    K.Sprites(li, "sk_goutte")
end

-- fils de bave entre les machoires
local FILS = { { -13, -34 }, { 9, -40 }, { -2, -45 }, { 16, -28 }, { -20, -24 } }
local function Fils(e, t, cam)
    if t < T.plonge + 0.22 or t > T.ferme + 0.3 then return end
    local cs = e.cs
    local a0 = L(T.plonge + 0.22, T.plonge + 0.40, t) * (1 - L(T.ferme + 0.02, T.ferme + 0.28, t))
    for i, q in ipairs(FILS) do
        local a, b = PtOs(cs, e.os.kup, Vector(q[1], q[2], -6)), PtOs(cs, e.os.kdn, Vector(q[1] * 0.9, q[2] - 2, 5))
        if a and b then
            local dl = a:Distance(b)
            if dl > 25 then
                local sag = 0.16 * dl + 10 * sin(t * 3 + i)
                local w0 = 11 + 5 * H(e.g, i)
                local pts = {}
                for j = 0, 12 do
                    local u = j / 12
                    local p = a + (b - a) * u - Z * (sag * sin(pi * u)) + e.r * (8 * sin(t * 2.3 + i * 1.7) * sin(pi * u))
                    pts[#pts + 1] = { p.x, p.y, p.z, w0 * (1 - 0.68 * sin(pi * u)) + 0.6, 1 }
                end
                K.Tube(pts, cam, { c = BL, a = 0.92 * a0, ns = 8, ou = -t * 0.6 + i, eu = 120 })
            end
        end
    end
end

-- gouttes de bave qui tombent de la tete
local function Gouttes(e, t, cam)
    local cs = e.cs
    if IsValid(cs) and t > T.sort + 0.08 and t < T.fin - 0.3 and t > e.dpro then
        e.dpro = t + ((t < T.sort + 0.7) and 0.018 or 0.055)
        e.nd = e.nd + 1
        local n = e.nd
        local w, p = H(n, 1)
        local sb = (n % 2 == 0) and 1 or -1
        local ib = e.bras and e.bras[sb] and e.bras[sb][3]
        if w < 0.25 and ib and t > T.appui and t < T.plonge_mains then                    -- V2 : mains
            local M = cs:GetBoneMatrix(ib)
            if M then p = M:GetTranslation() + Vector((H(n, 2) - 0.5) * 90, (H(n, 3) - 0.5) * 90, 50 + 60 * H(n, 4)) end
        elseif w < 0.55 then p = PtOs(cs, e.os.kdn, Vector((H(n, 2) - 0.5) * 40, -20 - 26 * H(n, 3), -8))
        elseif w < 0.8 then p = PtOs(cs, e.os.head, Vector((H(n, 2) - 0.5) * 48, -20 + 45 * H(n, 3), -2 + 12 * H(n, 4)))
        else
            local an = H(n, 2) * 6.283
            p = PtOs(cs, e.os.neck, Vector(cos(an) * 26, sin(an) * 26, 26 * H(n, 3)))
        end
        if p and p.z > e.trou.z + 20 then
            e.D[#e.D + 1] = { p = p, t = t, s = (5 + 11 * H(n, 5) ^ 2) * 1.6 }
            if #e.D > 90 then table.remove(e.D, 1) end
        end
    end
    local li = {}
    for i = #e.D, 1, -1 do
        local q = e.D[i]
        local age = t - q.t
        local z = q.p.z - 0.5 * 1100 * age * age
        if z < e.trou.z + 3 or age > 2.5 then table.remove(e.D, i)
        else
            li[#li + 1] = { q.p.x, q.p.y, z, q.s, 0, 240, 240, 248, 240 * L(0, 0.05, age) }
            li[#li + 1] = { q.p.x, q.p.y, z + q.s * (0.9 + 1.6 * age), q.s * 0.55, 0, 240, 240, 248, 200 * L(0, 0.05, age) }
        end
    end
    K.Sprites(li, "sk_goutte")
end

-- inspiration avant le souffle : filets qui convergent vers la gueule
local function Aspire(e, t, cam)
    if t < T.dresse or t > T.plonge + 0.15 then return end
    local b = Bouche(e)
    if not b then return end
    local g = 5.3
    local a = L(T.dresse, T.dresse + 0.15, t) * (1 - L(T.plonge - 0.05, T.plonge + 0.12, t))
    for q = 1, 18 do
        local ph = (t * 1.9 + H(g, q)) % 1
        local an, el = q * 2.4, (H(g, q + 20) - 0.3) * 1.4
        local d = Vector(cos(an) * cos(el), sin(an) * cos(el), sin(el)) + e.f * 0.6
        d:Normalize()
        local r1 = 320 + 360 * H(g, q + 40)
        local pts = {}
        for i = 0, 10 do
            local u = min(max(ph * 1.35 - 0.35 * (1 - i / 10), 0), 1)
            local rr = r1 * (1 - u) ^ 1.2
            local p = b + d * rr + Vector(cos(an + u * 3), sin(an + u * 3), 0) * (60 * u * (1 - u))
            pts[#pts + 1] = { p.x, p.y, p.z, 8 * max(sin(pi * i / 10), 0.02) ^ 0.8, L(0, 0.1, u) * L(1, 0.9, u) }
        end
        K.Tube(pts, cam, { c = { { 250, 250, 255 }, { 214, 236, 170 } }, a = 0.55 * a, ns = 6, mat = "sk_voile", ou = -t * 2 })
    end
    K.Lueur(b, 150 + 140 * L(T.dresse, T.plonge, t), { 190, 225, 120 }, 0.45 * a)
end

-- ---------------------------------------------------------------- scene principale
local function Scene(e, t, cam)
    local tr, g = e.trou, e.g
    -- flaque de bave autour du trou
    K.Disque(e.GR, 0.25 + 0.75 * L(0.05, 0.6, t) ^ 0.6, e.rot, { 255, 255, 255 }, 0.85 * L(0.02, 0.2, t) * (1 - L(T.fx - 1.4, T.fx, t)), "sk_flaque_b", 2)
    -- le sol se gonfle : dome de bave qui tremble, creve quand la tete sort
    if t < T.sort + 0.10 then
        local k = L(0, T.sort, t)
        local R = 80 + 420 * k ^ 0.7                                   -- V3 : le gros corps va sortir
        local hz = R * (0.35 + 0.45 * k)
        local c = tr - Z * (R - hz)
        local a = (1 - L(T.sort, T.sort + 0.10, t)) * L(0, 0.08, t)
        local tremb = 0.025 + 0.06 * k
        local function fn(x, y, z) return 1 + tremb * (sin(x * 5 + t * 15 + g) * cos(y * 4 - t * 12) + 0.6 * sin(z * 6 + t * 19)) end
        K.Sphere(c, R, cam, { mat = "sk_bave", col = { 236, 236, 244 }, a0 = 0.85, a1 = 1, eu = 2, ev = 1, ou = t * 0.4, fn = fn, a = a, zmin = tr.z + 1.5, nt = 16, np = 34 })
        K.Sphere(c, R * 1.012, cam, { mat = "sk_blanc", col = { 252, 251, 255 }, a0 = 0, a1 = 0.75, p = 4.5, fn = fn, a = a * 0.8, zmin = tr.z + 1.5, nt = 16, np = 34, face = true })
        local li = {}
        for q = 1, 14 do
            local u = (t * (1.4 + 0.6 * H(g, q)) + H(g, q + 20)) % 1
            local an, rr = H(g, q + 40) * 6.283, R * 0.85 * sqrt(H(g, q + 60))
            local zz = tr.z + max(hz * (1 - (rr / R) ^ 2), 0) + 3
            li[#li + 1] = { tr.x + cos(an) * rr, tr.y + sin(an) * rr, zz, (6 + 16 * H(g, q + 80)) * L(0, 0.8, u), 0, 244, 244, 252, 230 * a * L(1, 0.9, u) }
        end
        K.Sprites(li, "sk_goutte")
    end
    -- la tete creve le sol : couronnes de bave, gerbe, vapeur
    local ts = t - T.sort
    if ts > 0 and ts < 1.7 then
        for q = 1, 2 do
            local u = L(0.02 * q, 0.7 + 0.15 * q, ts) ^ 0.7
            K.Couronne(tr, tr.z + 2, 360 + (260 + 110 * q) * u, 420 + (330 + 130 * q) * u, (q == 1 and 420 or 240) * sin(pi * min(ts / (0.8 + 0.15 * q), 1)), BL, 0.95 * (1 - L(0.5, 0.95 + 0.1 * q, ts)), ts, q * 3 + g, 10 + 4 * q)
        end
        K.Gouttes(e.GO, ts, cam, { 244, 245, 252 }, 1 - L(1.0, 1.6, ts), 1300)
        e.NU(ts, cam)
    end
    -- collerette de bave autour du cou
    if ts > 0.05 and t < T.fin - 0.12 then
        local a = L(0.05, 0.3, ts) * (1 - L(T.fin - 0.5, T.fin - 0.12, t))
        K.Couronne(tr, tr.z + 2, 520, 360, 90 + 22 * sin(t * 5.3), BL, 0.92 * a, t * 0.6, g + 7, 13)
    end
    -- la tete replonge : la flaque se referme
    local tf = t - (T.fin - 0.35)
    if tf > 0 and tf < 1.6 then
        for q = 1, 2 do
            local u = L(0.02 * q, 0.6 + 0.15 * q, tf) ^ 0.7
            K.Couronne(tr, tr.z + 2, 330 + (200 + 90 * q) * u, 380 + (260 + 100 * q) * u, (q == 1 and 180 or 110) * sin(pi * min(tf / (0.7 + 0.15 * q), 1)), BL, 0.9 * (1 - L(0.45, 0.9 + 0.1 * q, tf)), tf, q * 5 + g, 7 + 3 * q)
        end
        K.Gouttes(e.GO2, tf, cam, { 244, 245, 252 }, 1 - L(0.9, 1.5, tf), 1200)
    end
    -- V2 : les mains sortent du sol (gerbe), se plaquent (eclaboussure plate) et laissent une flaque de bave
    for sig, M in pairs(e.MAIN or {}) do
        local Hm = e.mains[sig]
        local tm = t - T.mains
        if tm > 0 and tm < 1.2 then
            local k = L(0, 0.5, tm) ^ 0.7
            K.Couronne(Hm, Hm.z + 2, 50 + 130 * k, 90 + 180 * k, 110 * sin(pi * min(tm / 0.6, 1)), BL, 0.9 * (1 - L(0.4, 0.8, tm)), tm, g + sig, 7)
            K.Gouttes(M.GO1, tm, cam, { 244, 245, 252 }, 1 - L(0.7, 1.2, tm), 1100)
        end
        local tp = t - T.posees
        if tp > -0.05 then
            if e.NJ then PrepFinir(e) end
            K.Disque(M.G, 0.35 + 0.65 * L(0, 0.25, tp) ^ 0.6, sig * 1.3, { 255, 255, 255 }, 0.85 * L(0, 0.08, tp) * (1 - L(T.fx - 1.6 - T.posees, T.fx - 0.3 - T.posees, tp)), "sk_flaque_b", 2.5)
            if tp < 1.0 then
                local k = L(0, 0.35, tp) ^ 0.6
                K.Couronne(Hm, Hm.z + 2, 90 + 200 * k, 130 + 240 * k, 90 * sin(pi * min(tp / 0.45, 1)), BL, 0.9 * (1 - L(0.3, 0.7, tp)), tp, g + sig * 2, 11)
                K.Gouttes(M.GO2, tp, cam, { 244, 245, 252 }, 1 - L(0.6, 1.0, tp), 1100)
            end
        end
    end
    if not e.vu_posees and t >= T.posees then e.vu_posees = true K.Secouer(6, 0.35) end
    if IsValid(e.cs) then
        Gouttes(e, t, cam)
        Aspire(e, t, cam)
        Fils(e, t, cam)
    end
    local V = {}
    Nuage(e, t, cam, V)
    if IsValid(e.cs) then Jet(e, t, cam, V) end
    K.Volutes(V, cam)
    if IsValid(e.cs) then Venin(e, t, cam) end                 -- V2 : par-dessus le gaz
    -- reperes ponctuels (secousses, post-process)
    if not e.vu_sort and t >= T.sort then
        e.vu_sort = true
        K.Secouer(9, 0.6)
        if K.PPEvt then K.PPEvt("tete", tr, 0) end
    end
    if not e.vu_plonge and t >= T.plonge + 0.3 then e.vu_plonge = true K.Secouer(4, 0.3) end
    if not e.vu_souffle and t >= T.souffle then
        e.vu_souffle = true
        if K.PPEvt then K.PPEvt("gaz", e.o + e.f * 600, 0) end
    end
    if not e.vu_fin and t >= T.fin - 0.35 then e.vu_fin = true K.Secouer(5, 0.4) end
end

-- ---------------------------------------------------------------- deflagration acide
local function Boum(p, i)
    local g = 11 + i * 7.3
    local R = G.R_BOUM
    local fort = (i == 1 or i == #G.BOUMS)
    local GO = K.GouttesPrep(p + Z * 50, 50, g, { v = 950, el = 1.15, r = 14, sol = p.z, R = R * 0.2 })
    local NU = K.Nuee(p, 26, g, { r0 = 20, dr = R * 0.35, v = R * 1.25, s = 150, dur = 1.3, h = 30, mz = 150, a = 0.8, c1 = { 246, 255, 196 }, c2 = { 190, 226, 100 } })
    local NU2 = K.Nuee(p, 14, g + 3, { r0 = 60, dr = R * 0.5, v = R * 0.4, s = 190, dur = 2.2, h = 80, mz = 260, a = 0.22, c1 = { 236, 234, 246 }, c2 = { 206, 226, 160 } })
    K.Secouer(fort and 10 or 6, 0.45)
    if K.PPEvt then K.PPEvt("onde", p, R) end
    K.Ajouter({ dur = 3.2, dessin = function(t, cam)
        K.Lueur(p + Z * 100, R * 2.3, { 200, 240, 110 }, 0.9 * (1 - L(0, 0.35, t)))
        K.Lueur(p + Z * 80, R * 0.9, { 255, 255, 230 }, 0.85 * (1 - L(0, 0.12, t)))
        -- boule d'acide qui s'embrase : enveloppe a bord doux qui gonfle et s'efface
        if t < 0.36 then
            local RD = R * (0.25 + 0.95 * L(0, 0.22, t) ^ 0.5)
            local af = 1 - L(0.08, 0.34, t)
            K.Sphere(p + Z * (R * 0.12), RD, cam, { mat = "sk_blanc", col = { 226, 255, 150 }, a0 = 0.0, a1 = 0.75, p = 2.4, a = 0.7 * af, zmin = p.z + 1, nt = 14, np = 28, face = true })
            K.Sphere(p + Z * (R * 0.12), RD * 0.7, cam, { mat = "sk_blanc", col = { 255, 255, 228 }, a0 = 0.35, a1 = 0.9, p = 1.4, a = 0.7 * (1 - L(0.0, 0.16, t)), zmin = p.z + 1, nt = 12, np = 24, face = true })
        end
        NU(t, cam)
        if t > 0.08 then NU2(t - 0.08, cam) end
        -- langues d'acide
        if t < 0.6 then
            for q = 1, 6 do
                local an, ph = q * 2.39996 + g, 0.45 + 0.75 * H(g, q)
                local d = Vector(cos(an) * cos(ph), sin(an) * cos(ph), sin(ph))
                local o = R * (0.2 + 1.05 * L(0, 0.25, t) ^ 0.55)
                local P = {}
                for j = 0, 8 do
                    local u = j / 8
                    local x = p + Z * 40 + d * (o * (0.12 + 0.88 * u))
                    P[#P + 1] = { x.x, x.y, max(x.z - 900 * t * t * u, p.z + 2), 34 * max(sin(pi * u ^ 1.4), 0.03) ^ 0.8 * (1 - L(0.2, 0.55, t)) + 0.2, 1 }
                end
                K.Tube(P, cam, { c = K.ACIDE, a = 1 - L(0.3, 0.6, t), ns = 8, ou = -t, eu = 120 })
            end
        end
        -- onde d'acide au sol
        for q = 1, 2 do
            local u = L(0.03 * q, 0.55 + 0.15 * q, t) ^ 0.65
            K.Couronne(p, p.z + 2, R * 0.25 + R * (0.8 + 0.3 * q) * u, R * 0.35 + R * (1.0 + 0.35 * q) * u, (q == 1 and 130 or 80) * sin(pi * min(t / (0.55 + 0.15 * q), 1)),
                       K.ACIDE, 0.85 * (1 - L(0.4, 0.8 + 0.1 * q, t)), t, g + q, 6 + 2 * q)
        end
        K.Gouttes(GO, t, cam, { 226, 246, 150 }, 1 - L(1.0, 1.8, t), 1000)
    end })
    if K.EVT and K.EVT.flaque then pcall(K.EVT.flaque, nil, p, Z, R * 0.7) end
end

-- ---------------------------------------------------------------- lancement
local function Debut(ply, o, trou, yaw)
    local ya = Angle(0, yaw, 0)
    local e = { ply = ply, o = o, trou = trou, yaw = yaw, f = ya:Forward(), r = ya:Right(), t0 = CurTime(), Hh = -700, gel = 0, D = {}, nd = 0, dpro = 0,
                g = (trou.x * 0.37 + trou.y * 0.11) % 53, rot = 0.7 }
    e.GR = K.DisquePrep(trou, 650, 12)
    e.GO = K.GouttesPrep(trou + Z * 40, 70, e.g, { v = 1100, el = 1.2, r = 18, sol = trou.z, R = 160 })
    e.GO2 = K.GouttesPrep(trou + Z * 30, 46, e.g + 9, { v = 900, el = 1.2, r = 15, sol = trou.z, R = 140 })
    e.NU = K.Nuee(trou, 22, e.g, { r0 = 160, dr = 200, v = 360, s = 130, dur = 1.4, h = 30, a = 0.42, c1 = { 240, 240, 246 }, c2 = { 204, 204, 214 } })
    -- V2 : points d'appui des mains (au sol, de chaque cote de la tete) et leurs effets
    e.mains, e.MAIN = {}, {}
    for _, sig in ipairs(G.MAINS and { 1, -1 } or {}) do
        local Hm = trou + e.r * (-sig * G.BRAS.lat) + e.f * G.BRAS.av
        Hm.z = K.SolZ(Hm.x, Hm.y, trou.z)
        e.mains[sig] = Hm
        e.MAIN[sig] = { GO1 = K.GouttesPrep(Hm + Z * 20, 34, e.g + sig * 3, { v = 700, el = 1.25, r = 13, sol = Hm.z, R = 50 }),     -- G : PrepPas
                        GO2 = K.GouttesPrep(Hm + Z * 10, 30, e.g + sig * 5, { v = 560, el = 0.7, r = 12, sol = Hm.z, R = 80 }) }
    end
    -- 08/12 : nuage et flaques des mains prepares par paquets (PrepPas, a chaque Think)
    e.cur = K.CUR
    e.NJ = coroutine.create(function()
        PrepNuage(e, coroutine.yield)
        for _, sig in ipairs(G.MAINS and { 1, -1 } or {}) do
            e.MAIN[sig].G = K.DisquePrep(e.mains[sig], 230, 6)
            coroutine.yield()
        end
    end)
    PrepPas(e)                                   -- 1er paquet tout de suite (9 traces)
    local cs = ClientsideModel(G.MODELE, RENDERGROUP_OPAQUE)
    if IsValid(cs) then
        cs:SetModelScale(S, 0)
        cs:SetPos(trou + Z * 260)              -- origine AU-DESSUS du sol (eclairage) ; les os sont recales dans Construire
        cs:SetAngles(Angle(0, yaw, 0))
        cs:DrawShadow(false)
        cs:SetRenderBounds(Vector(-1500, -1500, -1100), Vector(1500, 1500, 1300))
        e.cs = cs
        e.os = { neck = cs:LookupBone("neck"), head = cs:LookupBone("head"), kup = cs:LookupBone("kuti_up"), kdn = cs:LookupBone("kuti_down") }
        -- k3 : GetBoneCount() vaut 0 juste apres ClientsideModel -> rien n'etait cache ; os pris par leur nom (LookupBone), et
        -- complete dans Construire si besoin
        e.cache, e.corps, e.bras = {}, {}, {}
        for _, n in ipairs(OS_CACHES) do local id = cs:LookupBone(n) if id then e.cache[id] = true end end
        for sig, ns in pairs(OS_BRAS) do
            if G.MAINS then e.bras[sig] = { cs:LookupBone(ns[1]), cs:LookupBone(ns[2]), cs:LookupBone(ns[3]) }
            else for _, n in ipairs(ns) do local id = cs:LookupBone(n) if id then e.cache[id] = true end end end
        end
        for _, n in ipairs(OS_CORPS) do local id = cs:LookupBone(n) if id then e.corps[id] = true end end
        cs.ArkSkG = e
        cs:AddCallback("BuildBonePositions", Construire)
        cs.RenderOverride = Dessin
    end
    ACT[#ACT + 1] = e
    K.Ajouter({ dur = T.fx, t0 = e.t0, dessin = function(t, cam) Scene(e, t, cam) end })
end

-- pose suivie a chaque image + mesures pour le journal du banc
local REP = { 1.05, 1.60, 2.70, 3.60, 4.70 }
hook.Add("Think", "ArkSaiken_Gueule", function()
    local now = CurTime()
    for i = #ACT, 1, -1 do
        local e = ACT[i]
        local t = now - e.t0
        if t > T.fin + 0.3 or not IsValid(e.cs) then
            if IsValid(e.cs) then e.cs:Remove() end
            table.remove(ACT, i)
        else
            if e.NJ then PrepPas(e) end          -- 08/12 : un paquet de traces au sol par image
            local cs = e.cs
            local seq, cyc = Pose(t)
            if seq ~= e.seq then
                if e.seq and e.brut and FONDU[seq] then e.fondu = { t0 = now, d = FONDU[seq], snap = e.brut } end
                local id = cs:LookupSequence(seq)
                if id and id >= 0 then cs:ResetSequence(id) cs:SetPlaybackRate(0) end
                e.seq = seq
            end
            cs:SetCycle(cyc)
            e.Hh = Haut(t)
            e.gel = Gel(t)
            cs:SetAngles(Angle(0, e.yaw + (e.yawfix or 0), 0))
            if t < T.sort then cs:SetupBones() end
            e.rep = e.rep or 1
            if REP[e.rep] and t >= REP[e.rep] then
                e.rep = e.rep + 1
                local function Rel(p) if not p then return "?" end local v = p - e.o return string.format("(av %.0f, dr %.0f, h %.0f)", v:Dot(e.f), v:Dot(e.r), p.z - e.o.z) end
                local b, d, _, _, ouv = Bouche(e)
                local Mh, Mn = e.os.head and cs:GetBoneMatrix(e.os.head), e.os.neck and cs:GetBoneMatrix(e.os.neck)
                print(string.format("[skg] t %.2f %s cyc %.2f | cou %s tete %s bouche %s ouverture %.0f dir %s", t, seq, cyc, Rel(Mn and Mn:GetTranslation()),
                    Rel(Mh and Mh:GetTranslation()), Rel(b), ouv or -1, d and string.format("(%.2f %.2f %.2f)", d:Dot(e.f), d:Dot(e.r), d.z) or "?"))
            end
        end
    end
end)

net.Receive("ArkSaiken_Gueule", function()
    local nom, ply, p1, p2, v = net.ReadString(), net.ReadEntity(), net.ReadVector(), net.ReadVector(), net.ReadFloat()
    K.TECH = "saiken:gueule"                        -- 08/12 : effets etiquetes pour la surveillance FPS (cl_sk.lua)
    if nom == "debut" then
        local ok, err = pcall(Debut, ply, p1, p2, v)
        if not ok then print("[ark_saiken] gueule " .. tostring(err)) end
    elseif nom == "boum" then
        local ok, err = pcall(Boum, p1, math.floor(v + 0.5))
        if not ok then print("[ark_saiken] gueule boum " .. tostring(err)) end
    end
    K.TECH = nil
end)

