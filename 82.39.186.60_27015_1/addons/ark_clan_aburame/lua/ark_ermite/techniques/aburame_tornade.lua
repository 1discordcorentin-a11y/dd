-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/ark_ermite/techniques/aburame_tornade.lua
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

-- CLAN ABURAME, rang S (tokubetsu jonin) : TORNADE DE KIKAICHU (idee des joueurs, 18/11/2026 : « une tornade de
-- mouches qui nous protege »).
-- Une tornade d'insectes se leve autour de Shino et le suit. Tant qu'elle tourne :
--   * elle encaisse une part de chaque coup (resistance physique et jutsu, couche nommee du core) ;
--   * l'adversaire qui y entre est rejete dehors, mordu et ralenti (une fois par battement et par adversaire) ;
--   * Shino avance plus lentement en son coeur.
-- Elle se detache apres le geste : Shino garde la main pour ses autres techniques.
local E = ARK_ERMITE
local C = "aburame_tornade"
local SONS = "aburame_commun"
local ANIM = "arkaia_insect_a_p0011_v00_c00_atkawake01_cut"
local COUCHE = "aburame_tornade"

local tornades = {}          -- [ply] = { cfg, fin, ctx, frappes = { [adversaire] = prochaine } }

local function SonPos(f, pos, niveau, ton)
    local chemin = E.CheminSon(SONS, f)
    sound.Play(chemin, pos, niveau or 85, ton or 100, 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

-- (appelees par Lancer / Nettoyer, qui ne tournent que sur le serveur : declarees hors du bloc serveur)
--- la part encaissee par la tornade : une couche de resistance nommee (nil = retiree)
local function Resistance(ply, val)
    if not ply.Ark_Runtime then return end
    if ARK_InitResistanceLayers then ARK_InitResistanceLayers(ply) end
    local rl = ply.Ark_Runtime.ResistanceLayers
    if not rl or not rl.physical or not rl.jutsu then return end
    rl.physical[COUCHE], rl.jutsu[COUCHE] = val, val
    if ARK_RecalculateFinalResistance then ARK_RecalculateFinalResistance(ply) end
end

--- la marche au coeur de la tornade : une couche de vitesse du core (nil = retiree)
local function Vitesse(ply, mult)
    local rt = ply.Ark_Runtime
    if rt and rt.SpeedLayers and ARK_RecalculateFinalSpeed then
        rt.SpeedLayers[COUCHE] = mult
        ARK_RecalculateFinalSpeed(ply)
    end
end

if SERVER then

-- un seul balayage pour toutes les tornades en jeu
-- 19/12/2026 : l'ecart se fait sur place dans D, et la distance passe avant Adversaire et Intouchable (des lectures) :
-- elle ecarte presque tout le monde. Le recul garde un vecteur neuf, l'appele peut le garder.
local D = Vector()
timer.Create("ArkAburame_Tornade", 0.2, 0, function()
    if next(tornades) == nil then return end
    local AB = ARK_ABURAME
    local now = CurTime()
    for ply, t in pairs(tornades) do
        if IsValid(ply) and ply:Alive() and now <= t.fin then
            local cfg, o = t.cfg, ply:GetPos()
            for _, e in ipairs(player.GetAll()) do
                if e ~= ply and e:Alive() and (t.frappes[e] or 0) <= now then
                    D:Set(e:GetPos()) D:Sub(o)
                    local dz = D.z
                    D.z = 0
                    if math.abs(dz) < cfg.hauteur and D:LengthSqr() < cfg.rayon ^ 2
                        and AB.Adversaire(ply, e) and not AB.Intouchable(e) then
                        local d = Vector(D)
                        t.frappes[e] = now + cfg.battement
                        if d:LengthSqr() < 1 then d = ply:GetForward() d.z = 0 end
                        d:Normalize()
                        if ARK_ApplyKnockbackDir then ARK_ApplyKnockbackDir(e, d, cfg.repousse, 140, ply)
                        else e:SetVelocity(d * cfg.repousse + Vector(0, 0, 140)) end
                        AB.Degats(ply, e, cfg.degats, t.ctx.jid)
                        if ARK_ApplySlow then ARK_ApplySlow(e, COUCHE, cfg.ralenti, 1.5, ply) end
                        AB.Effet(7, ply) net.WriteEntity(e) AB.Envoyer(o)
                        SonPos("morsure.wav", e:GetPos(), 80, 95)
                    end
                end
            end
        end
    end
end)

end

E.Definir(C, {
    nom = "Tornade de Kikaichu",
    systemes = {},
    duree_max = 30,
    commun = { t_levee = 0.5, rayon = 190, hauteur = 220, battement = 0.9, repousse = 520, ralenti = 0.6, vitesse = 0.82 },
    niveaux = {
        [1] = { duration = 6, reduction = 0.30, degats = 18, chakra = 120, recharge = 50 },
        [2] = { duration = 7, reduction = 0.33, degats = 22, chakra = 120, recharge = 48 },
        [3] = { duration = 7, reduction = 0.36, degats = 26, chakra = 125, recharge = 46 },
        [4] = { duration = 8, reduction = 0.40, degats = 30, chakra = 125, recharge = 44 },
        [5] = { duration = 9, reduction = 0.45, degats = 35, chakra = 130, recharge = 42 },
    },

    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local AB = ARK_ABURAME
        ctx:Anim(ANIM, false, 1.5)
        ctx:Verrouiller(cfg.t_levee)
        SonPos("essaim_3.wav", ply:GetPos(), 92, 105)
        SonPos("rafale_2.wav", ply:GetPos(), 90, 90)
        util.ScreenShake(ply:GetPos(), 4, 12, 0.8, 700)
        -- la tornade (cl_effets, op 5) : elle suit Shino tout du long
        AB.Effet(5, ply) net.WriteFloat(cfg.duration) net.WriteFloat(cfg.rayon) AB.Envoyer(ply:GetPos())
        tornades[ply] = { cfg = cfg, fin = CurTime() + cfg.duration, ctx = ctx, frappes = {} }
        Resistance(ply, math.Clamp(tonumber(cfg.reduction) or 0, 0, 0.8))
        Vitesse(ply, cfg.vitesse)
        ctx:Apres(cfg.t_levee, function(c) c:Detacher() end)
        ctx:Apres(cfg.duration, function(c) c:Fin("fin", false) end)
    end,

    Nettoyer = function(ctx)
        local ply = ctx.ply
        if tornades[ply] and tornades[ply].ctx == ctx then tornades[ply] = nil end
        if not IsValid(ply) then return end
        Resistance(ply, nil)
        Vitesse(ply, nil)
        ARK_ABURAME.Effet(5, ply) net.WriteFloat(0) net.WriteFloat(0) ARK_ABURAME.Envoyer(ply:GetPos())
        SonPos("ailes_2.wav", ply:GetPos(), 84)
    end,
})

