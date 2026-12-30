-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/ark_ermite/techniques/aburame_essaim.lua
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

-- CLAN ABURAME, rang A : ESSAIM VIVANT (Shino devient l'essaim).
-- Le corps de Shino se defait en une immense nuee tournoyante qui se deplace avec lui (plus vite qu'a pied). Tant
-- qu'il est la nuee, plus aucun coup ne le touche. Tout adversaire pris dans la nuee est mordu, empoisonne et
-- ralenti ; a intervalles, un fouet d'insectes jaillit vers la proie la plus proche hors de la nuee. Utiliser : la
-- nuee et lui fondent sur l'adversaire vise (une ruee, pas une teleportation) et le devorent a l'arrivee. A la
-- fin, la nuee converge et Shino se reforme.
local E = ARK_ERMITE
local C = "aburame_essaim"
local SONS = "aburame_commun"
local B = "arkaia_insect_a_p0011_v00_c00_"
local ANIM = B .. "atkawake01_cut"
local HAUT = Vector(0, 0, 1)
local DEMI = Vector(0, 0, 36)
local MINS, MAXS = Vector(-16, -16, -16), Vector(16, 16, 16)
local COUCHE = "aburame_essaim"

ARK_ABURAME = ARK_ABURAME or {}
local vivants = {}               -- [ply] = { cfg, fin, ctx, prochaine, prev, ruee = { cible, but, fin } }

local function SonPos(f, pos, niveau, ton)
    local chemin = E.CheminSon(SONS, f)
    sound.Play(chemin, pos, niveau or 85, ton or 100, 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

--- vitesse de la nuee : une couche du core (ses ralentissements et immunites restent justes), repli au labo
local function Vitesse(ply, mult)
    local rt = ply.Ark_Runtime
    if rt and rt.SpeedLayers and ARK_RecalculateFinalSpeed then
        rt.SpeedLayers[COUCHE] = mult
        ARK_RecalculateFinalSpeed(ply)
        return true
    end
end

if SERVER then

-- la nuee ne se blesse pas : aucun coup ne touche Shino tant qu'il est l'essaim (les deux chemins de degats
-- passent par ce point)
hook.Add("ARK_PreDamageAbsorb", "ArkAburame_Essaim", function(cible)
    local v = vivants[cible]
    if v and CurTime() <= v.fin then return true end
end)
-- ni le vol de chakra (bulles d'eau du Suiton...) : ce n'est pas un degat, il passait a cote (report 18/11/2026)
hook.Add("ARK_PreChakraSteal", "ArkAburame_Essaim", function(cible)
    local v = vivants[cible]
    if v and CurTime() <= v.fin then return true end
end)

local function Impact(ply, v, cible)
    local AB, cfg = ARK_ABURAME, v.cfg
    SonPos("rafale_3.wav", ply:GetPos(), 88, 110)
    if not IsValid(cible) or not cible:Alive() or not AB.Adversaire(ply, cible) or AB.Intouchable(cible) then return end
    AB.Degats(ply, cible, cfg.degats_ruee, v.ctx and v.ctx.jid)
    AB.Ronger(ply, cible, cfg.chakra_fouet)
    if ARK_ApplySlow then ARK_ApplySlow(cible, COUCHE, cfg.ralenti, cfg.ralenti_duree, ply) end
    AB.Effet(10, ply) net.WriteEntity(cible) net.WriteFloat(1.4) net.WriteBool(true) AB.Envoyer(cible:GetPos())
    SonPos("morsure.wav", cible:GetPos(), 85)
    util.ScreenShake(cible:GetPos(), 6, 16, 0.5, 400)
end

local function Ruee(ply, v)
    local AB, cfg = ARK_ABURAME, v.cfg
    local cible = v.ctx and v.ctx:CibleVisee(cfg.ruee_cone, cfg.ruee_portee)
    if cible and (not AB.Adversaire(ply, cible) or AB.Intouchable(cible)) then cible = nil end
    local but
    if cible then
        but = cible:WorldSpaceCenter()
    else
        -- personne dans la mire : la nuee file droit devant, jusqu'au premier obstacle
        local o = ply:GetShootPos()
        but = util.TraceHull({ start = o, endpos = o + ply:GetAimVector() * cfg.ruee_libre, mins = MINS, maxs = MAXS,
            filter = ply, mask = MASK_PLAYERSOLID }).HitPos
    end
    local temps = math.min(cfg.ruee_max, ply:WorldSpaceCenter():Distance(but) / cfg.ruee_vitesse + 0.15)
    v.ruee = { cible = cible, but = but, fin = CurTime() + temps }
    v.prochaine = CurTime() + cfg.ruee_recharge
    if cible then AB.Effet(8, ply) net.WriteEntity(cible) net.WriteFloat(temps) AB.Envoyer(ply:GetPos()) end
    SonPos("rafale_1.wav", ply:GetPos(), 90, 105)
end

-- Utiliser (front montant) : la ruee ; la touche ne sert a rien d'autre pendant la technique (portes, etc.)
hook.Add("StartCommand", "ArkAburame_Essaim", function(ply, cmd)
    local v = vivants[ply]
    if not v then return end
    local bas = cmd:KeyDown(IN_USE)
    if bas and not v.prev and not v.ruee and CurTime() >= v.prochaine and CurTime() <= v.fin then Ruee(ply, v) end
    v.prev = bas
    cmd:RemoveKey(IN_USE)
end)

-- le porteur de la nuee (ent_ark_aburame_nuee) suit le lanceur a chaque tic : les clients l'interpolent
hook.Add("Think", "ArkAburame_Essaim", function()
    if next(vivants) == nil then return end
    for ply, v in pairs(vivants) do
        if IsValid(ply) and IsValid(v.nuee) then v.nuee:SetPos(ply:GetPos()) end
    end
end)

-- la ruee : vitesse imposee vers la cible (qui peut bouger), arret a son contact ou au bout du temps
hook.Add("SetupMove", "ArkAburame_Essaim", function(ply, mv)
    local v = vivants[ply]
    local r = v and v.ruee
    if not r then return end
    local but = IsValid(r.cible) and r.cible:WorldSpaceCenter() or r.but
    local d = but - (mv:GetOrigin() + DEMI)
    local dist = d:Length()
    if dist <= v.cfg.ruee_atteinte or CurTime() >= r.fin then
        v.ruee = nil
        mv:SetVelocity(mv:GetVelocity() * 0.15)
        local cible = r.cible
        timer.Simple(0, function() if IsValid(ply) and vivants[ply] == v then Impact(ply, v, cible) end end)
        return
    end
    mv:SetForwardSpeed(0) mv:SetSideSpeed(0)
    mv:SetVelocity(d * (v.cfg.ruee_vitesse / dist))
end)

end

E.Definir(C, {
    nom = "Essaim Vivant",
    systemes = {},
    gel = true,
    duree_max = 14,
    commun = { t_dissolution = 0.6, rayon = 240, tic = 0.5, fouet = 1.6, fouet_portee = 560, fouet_temps = 0.3,
        vitesse = 1.3, ralenti = 0.55, ralenti_duree = 1.2, poison_duree = 4,
        ruee_vitesse = 1500, ruee_portee = 1400, ruee_cone = 12, ruee_libre = 700, ruee_max = 1.2, ruee_atteinte = 70,
        ruee_recharge = 2.5 },
    niveaux = {
        [1] = { duration = 8, degats_tic = 10, poison_tic = 4, degats_fouet = 35, chakra_fouet = 12, degats_ruee = 60, chakra = 120, recharge = 60 },
        [2] = { duration = 9, degats_tic = 12, poison_tic = 5, degats_fouet = 42, chakra_fouet = 14, degats_ruee = 75, chakra = 125, recharge = 58 },
        [3] = { duration = 10, degats_tic = 14, poison_tic = 6, degats_fouet = 50, chakra_fouet = 16, degats_ruee = 90, chakra = 130, recharge = 55 },
    },

    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local AB = ARK_ABURAME
        ctx:Anim(ANIM, false, 1.4)
        ctx:Verrouiller(cfg.t_dissolution + 0.1)
        SonPos("essaim_3.wav", ply:GetPos(), 92)
        ctx:Apres(cfg.t_dissolution, function(c)
            c:Geler(false)
            c:StopAnim(0.1)
            vivants[ply] = { cfg = cfg, fin = CurTime() + cfg.duration, ctx = c, prochaine = 0 }
            -- on n'enferme pas une nuee : insaisissable (prison aqueuse, etourdissements, saisies ; lu par
            -- ARK_IsCCImmune). Report du 18/11/2026 : une bulle d'eau la gelait et cassait la technique.
            ply:SetNWBool("Ark_AburameEssaim", true)
            if not Vitesse(ply, cfg.vitesse) then
                c.vitesses = { ply:GetWalkSpeed(), ply:GetRunSpeed() }
                ply:SetWalkSpeed(c.vitesses[1] * cfg.vitesse)
                ply:SetRunSpeed(c.vitesses[2] * cfg.vitesse)
            end
            ply:SetNoDraw(true)
            -- la nuee : un porteur invisible qui suit Shino ; chaque client y fait naitre la nuee quand il le recoit
            local nuee = ents.Create("ent_ark_aburame_nuee")
            if IsValid(nuee) then
                nuee:SetPos(ply:GetPos())
                nuee:SetOwner(ply)
                nuee:Spawn()
                nuee:SetDebut(CurTime())
                nuee:SetFin(CurTime() + cfg.duration)
                nuee:SetRayon(cfg.rayon)
                vivants[ply].nuee = nuee
            end
            SonPos("rafale_2.wav", ply:GetPos(), 95, 80)
            util.ScreenShake(ply:GetPos(), 5, 14, 0.8, 800)
            -- la nuee mord, empoisonne et ralentit tout adversaire en son sein
            local poisons = {}
            c:Repeter(cfg.tic, function(cc)
                for _, e in ipairs(cc:Cibles(ply:GetPos() + HAUT * 40, cfg.rayon)) do
                    if AB.Adversaire(ply, e) and not AB.Intouchable(e) then
                        AB.Degats(ply, e, cfg.degats_tic, cc.jid)
                        if ARK_ApplySlow then ARK_ApplySlow(e, COUCHE, cfg.ralenti, cfg.ralenti_duree, ply) end
                        poisons[e] = CurTime() + cfg.poison_duree
                        AB.Effet(10, ply) net.WriteEntity(e) net.WriteFloat(cfg.tic + 0.5) net.WriteBool(true) AB.Envoyer(e:GetPos())
                    end
                end
                for e, fin in pairs(poisons) do
                    if not IsValid(e) or CurTime() > fin then poisons[e] = nil
                    else AB.Degats(ply, e, cfg.poison_tic, cc.jid) end
                end
            end)
            -- fouet : la proie la plus proche hors de la nuee
            c:Repeter(cfg.fouet, function(cc)
                local v = vivants[ply]
                if v and v.ruee then return end
                local best, bd
                for _, e in ipairs(cc:Cibles(ply:GetPos() + HAUT * 40, cfg.fouet_portee)) do
                    local d = e:GetPos():DistToSqr(ply:GetPos())
                    if d > (cfg.rayon * 0.8) ^ 2 and AB.Adversaire(ply, e) and not AB.Intouchable(e) and (not bd or d < bd) then best, bd = e, d end
                end
                if not best then return end
                AB.Effet(8, ply) net.WriteEntity(best) net.WriteFloat(cfg.fouet_temps) AB.Envoyer(ply:GetPos())
                SonPos("rafale_1.wav", ply:GetPos(), 82, 125)
                local cible, jid = best, cc.jid
                timer.Simple(cfg.fouet_temps, function()
                    if not IsValid(ply) or not IsValid(cible) or not vivants[ply] then return end
                    AB.Degats(ply, cible, cfg.degats_fouet, jid)
                    AB.Ronger(ply, cible, cfg.chakra_fouet)
                    SonPos("morsure.wav", cible:GetPos(), 80)
                end)
            end)
            c:Apres(cfg.duration, function(cc) cc:Fin("fin", false) end)
        end)
    end,

    Nettoyer = function(ctx)
        local ply = ctx.ply
        local v = vivants[ply]
        vivants[ply] = nil
        -- son retrait chez les clients reforme Shino (cl_effets : ARK_ABURAME_NUEE.Fin)
        if v and IsValid(v.nuee) then v.nuee:Remove() end
        if not IsValid(ply) then return end
        ply:SetNWBool("Ark_AburameEssaim", false)
        if ctx.vitesses then
            ply:SetWalkSpeed(ctx.vitesses[1])
            ply:SetRunSpeed(ctx.vitesses[2])
        else
            Vitesse(ply, nil)
        end
        ply:SetNoDraw(false)
        SonPos("ailes_2.wav", ply:GetPos(), 85)
    end,
})

