-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/ark_ermite/techniques/aburame_parasite.lua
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

-- CLAN ABURAME : COLONIE PARASITE, la technique active : LE LINCEUL.
-- Une couche epaisse d'insectes coule au sol de Shino jusqu'a l'adversaire vise, grimpe de ses pieds a sa tete et
-- l'enferme : il ne bouge plus et ne lance plus rien, les insectes le piquent tout du long. Plus il porte deja de
-- kikaichu (charges du passif, sv_parasites.lua), plus le linceul tient. A la fin la coque se defait, et une partie
-- des insectes RESTE sur lui (nouvelles charges). Le passif, lui, vit sans lancer : il suffit de connaitre la
-- technique.
local E = ARK_ERMITE
local C = "aburame_parasite"
local SONS = "aburame_commun"
local ANIM = "arkaia_insect_a_p0011_v00_c00_atkthrow01"
local SOURCE_CC = "aburame_linceul"

ARK_ABURAME = ARK_ABURAME or {}

local function SonPos(f, pos, niveau, ton)
    local chemin = E.CheminSon(SONS, f)
    sound.Play(chemin, pos, niveau or 85, ton or 100, 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

--- l'adversaire vise (cone, portee), en vue ; nil sinon
local function Visee(ply, cone, portee)
    local AB = ARK_ABURAME
    local src, dir = ply:GetShootPos(), ply:GetAimVector()
    local cosMax = math.cos(math.rad(cone))
    local best, bestDot
    for _, e in ipairs(player.GetAll()) do
        if e ~= ply and e:Alive() and AB.Adversaire(ply, e) and not AB.Intouchable(e) then
            local v = e:WorldSpaceCenter() - src
            local d = v:Length()
            if d <= portee and d > 1 then
                v:Mul(1 / d)
                local dot = v:Dot(dir)
                if dot >= cosMax and (not bestDot or dot > bestDot) then
                    local tr = util.TraceLine({ start = src, endpos = e:WorldSpaceCenter(), filter = { ply, e }, mask = MASK_SOLID_BRUSHONLY })
                    if not tr.Hit then best, bestDot = e, dot end
                end
            end
        end
    end
    return best
end

local function Envoyer(op, ecrire, pos)
    net.Start("ArkAburame_Parasites")
        net.WriteUInt(op, 4)
        ecrire()
    net.SendPVS(pos)
end

E.Definir(C, {
    nom = "Colonie Parasite",
    systemes = {},
    duree_max = 12,
    commun = { cone = 14, portee = 700, flot_vitesse = 1500, flot_min = 0.35, flot_max = 0.75, montee = 0.9,
        tenue_base = 1.6, tenue_charge = 0.08, tenue_max = 3.6, linceul_tic = 0.5, linceul_charges = 4 },
    niveaux = {
        [1] = { linceul_degats = 14, chakra = 70, recharge = 30 },
        [2] = { linceul_degats = 17, chakra = 70, recharge = 28 },
        [3] = { linceul_degats = 20, chakra = 70, recharge = 26 },
    },

    -- rien a envelopper : on refuse avant de payer
    Verifier = function(ply, cfg)
        if not Visee(ply, cfg.cone, cfg.portee) then return false, "pas de cible" end
        return true
    end,

    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local AB = ARK_ABURAME
        local cible = Visee(ply, cfg.cone, cfg.portee)
        if not cible then ctx:Fin("pas de cible") return end
        ctx:Anim(ANIM, false, 1.2)
        ctx:Verrouiller(0.6)
        SonPos("essaim_1.wav", ply:GetPos(), 88, 110)
        local trajet = math.Clamp(ply:GetPos():Distance(cible:GetPos()) / cfg.flot_vitesse, cfg.flot_min, cfg.flot_max)
        -- op 10 : la coulee part de Shino vers la cible
        ctx:Apres(0.25, function(c)
            if not IsValid(cible) then c:Fin("cible perdue") return end
            Envoyer(10, function() net.WriteEntity(ply) net.WriteEntity(cible) net.WriteFloat(trajet) end, ply:GetPos())
            SonPos("rafale_1.wav", ply:GetPos(), 90, 95)
        end)
        ctx:Apres(0.25 + trajet, function(c)
            if not IsValid(cible) or not cible:Alive() or AB.Intouchable(cible) then c:Fin("cible perdue") return end
            local e = AB.Infestes and AB.Infestes[cible]
            local charges = e and e.n or 0
            local tenue = math.min(cfg.tenue_max, cfg.tenue_base + cfg.tenue_charge * charges)
            local total = cfg.montee + tenue
            -- enferme : ni deplacement ni technique (les immunites et le budget des controles s'appliquent)
            local pris = true
            if ARK_CC and ARK_CC.Add then
                pris = ARK_CC.Add(cible, "stuck", SOURCE_CC, total, ply) ~= false
                ARK_CC.Add(cible, "silence", SOURCE_CC, total, ply)
            end
            -- op 11 : la couche grimpe des pieds a la tete, puis tient (montee, tenue)
            Envoyer(11, function() net.WriteEntity(cible) net.WriteFloat(cfg.montee) net.WriteFloat(pris and tenue or 0.4) end, cible:GetPos())
            SonPos("morsure.wav", cible:GetPos(), 88)
            SonPos("rafale_2.wav", cible:GetPos(), 92, 90)
            util.ScreenShake(cible:GetPos(), 4, 14, 0.5, 300)
            c:Repeter(cfg.linceul_tic, function(cc)
                if not IsValid(cible) or not cible:Alive() then cc:Fin("cible perdue") return end
                AB.Degats(ply, cible, cfg.linceul_degats, cc.jid)
            end)
            c:Apres(pris and total or (cfg.montee + 0.4), function(cc)
                if IsValid(cible) and cible:Alive() then
                    -- op 12 : la coque se defait ; une partie des insectes reste sur lui
                    Envoyer(12, function() net.WriteEntity(cible) end, cible:GetPos())
                    SonPos("rafale_3.wav", cible:GetPos(), 88, 105)
                    local pcfg = AB.ConfigParasite and AB.ConfigParasite(ply)
                    if pcfg and AB.Infester then AB.Infester(cible, ply, pcfg, cfg.linceul_charges) end
                end
                cc:Fin("fin", false)
            end)
        end)
    end,

    Nettoyer = function(ctx)
        -- les controles s'eteignent seuls a leur duree ; rien d'autre n'est tenu
    end,
})

