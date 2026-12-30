-- oink.industries
-- lua source: addons/ark_ermite_crapaud/lua/ark_ermite/techniques/kuchiyose.lua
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

local E = ARK_ERMITE
local C = "kuchiyose"
local PCF = "arkaia_ermite_kuchiyose"
local MODELE = "models/slayn/arkaia/arkaia_ermite_01/kuchiyose/gamachu.mdl"
local FX = {
    fumee = PCF .. "_fumee", cercle = PCF .. "_cercle", frappe = PCF .. "_frappe",
    balle = PCF .. "_balle", balle_impact = PCF .. "_balle_impact", trempe = PCF .. "_trempe",
}

FX.fumee = "arkaia_invocation_fumee"
game.AddParticles("particles/arkaia_invocation_fumee.pcf")

local CERCLE = "arkaia_invocation_cercle"
game.AddParticles("particles/arkaia_invocation_cercle.pcf")
local MOUVEMENTS = { "gamachu_mouvement_1.wav", "gamachu_mouvement_2.wav", "gamachu_mouvement_3.wav",
                     "gamachu_mouvement_4.wav", "gamachu_mouvement_5.wav", "gamachu_mouvement_6.wav" }
local COUPS = { "coup_1.wav", "coup_2.wav", "coup_3.wav", "coup_4.wav", "coup_5.wav" }

local sons = { "invocation.wav", "gamachu_pied.wav", "gamachu_competence.wav", "gamachu_geste.wav", "gamachu_chute.wav",
               "eau_tir.wav", "eau_vol.wav", "eau_sol.wav", "eau_impact.wav", "coup_final.wav" }
for _, s in ipairs(MOUVEMENTS) do sons[#sons + 1] = s end
for _, s in ipairs(COUPS) do sons[#sons + 1] = s end

E.Definir(C, {
    nom = "Invocation : Crapaud",
    pcf = PCF,
    systemes = { CERCLE, FX.fumee, FX.cercle, FX.frappe, FX.balle, FX.balle_impact, FX.trempe },
    sons = sons,
    modeles = { MODELE },
    gel = true,
    au_sol = false,
    duree_max = 25,
    commun = {
        t_apparition = 0.7, anim_duree = 1.4,
        avant = 157, hauteur = 52,
        cote = 70,
        echelle_balle = 1,
        fumee_echelle = 1.6,
        arrivee_radius = 210, arrivee_recul = 0, arrivee_haut = 0,
        tir_speed = 1050, tir_vie = 2.0, tir_rayon = 25, tir_proximite = 50,
        guidage_rot = 180, guidage_fin = 1.8, t_tir = 0.371,
        portee_cible = 1500, recul_tir = 0,
    },
    niveaux = {

        [1] = { chakra = 90,  recharge = 50, duration = 13, health = 1000, arrivee_damage = 50, arrivee_silence = 1.5, tir_damage = 50, tir_interval = 2.1 },
        [2] = { chakra = 95,  recharge = 48, duration = 15, health = 1150, arrivee_damage = 55, arrivee_silence = 1.75, tir_damage = 55, tir_interval = 2.0 },
        [3] = { chakra = 100, recharge = 45, duration = 16, health = 1300, arrivee_damage = 60, arrivee_silence = 2.0, tir_damage = 60, tir_interval = 1.85 },
        [4] = { chakra = 105, recharge = 42, duration = 18, health = 1450, arrivee_damage = 65, arrivee_silence = 2.25, tir_damage = 65, tir_interval = 1.7 },
        [5] = { chakra = 110, recharge = 40, duration = 20, health = 1600, arrivee_damage = 70, arrivee_silence = 2.5, tir_damage = 70, tir_interval = 1.6 },
    },

    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local enLAir = not ply:IsOnGround()
        ctx:Anim(enLAir and "arkaia_m_ni_atk_aerial_ninjutsu_summoning" or "arkaia_m_ni_atk_ninjutsu_summoning", false, 1)
        ctx:Verrouiller(cfg.anim_duree)

        ctx:Apres(math.max(cfg.t_apparition - 0.43, 0), function(c)
            local av = E.AvantPlat(ply)
            local dr = Angle(0, ply:EyeAngles().y, 0):Right()
            local d0 = ply:GetPos() + av * cfg.avant + dr * cfg.cote + Vector(0, 0, cfg.hauteur)
            local t0 = util.TraceLine({ start = d0, endpos = d0 - Vector(0, 0, 400), filter = ply, mask = MASK_SOLID_BRUSHONLY })
            c:Fx(CERCLE, { pos = t0.Hit and t0.HitPos or (ply:GetPos() + av * cfg.avant + dr * cfg.cote), duree = 1.0, libre = true, cp1 = cfg.fumee_echelle })
        end)

        ctx:Apres(cfg.t_apparition, function(c)

            local avant = E.AvantPlat(ply)
            local droite = Angle(0, ply:EyeAngles().y, 0):Right()
            local depart = ply:GetPos() + avant * cfg.avant + droite * cfg.cote + Vector(0, 0, cfg.hauteur)
            local tr = util.TraceLine({ start = depart, endpos = depart - Vector(0, 0, 400), filter = ply, mask = MASK_SOLID_BRUSHONLY })
            local sol = tr.Hit and tr.HitPos or (ply:GetPos() + avant * cfg.avant + droite * cfg.cote)

            c:Fx(FX.fumee, { pos = sol, duree = 1.5, libre = true, cp1 = cfg.fumee_echelle })
            c:SonPos("invocation.wav", sol)

            local g = ents.Create("ark_ermite_gamachu")
            if not IsValid(g) then c:Fin("creation impossible") return end
            g:SetPos(sol)
            g:SetAngles(Angle(0, ply:EyeAngles().y, 0))
            g.Cfg = cfg
            g.Ctx = c
            g:SetOwner(ply)
            g:Spawn()
            g:Activate()
            c:Posseder(g)
            c.gamachu = g
            c:Fx(FX.cercle, { ent = g })

            c:Fx(FX.frappe, { pos = sol + Vector(0, 0, 4), duree = 1.5, libre = true })
            c:SonPos("gamachu_chute.wav", sol)
            util.ScreenShake(sol, 4, 10, 0.4, 600)
            for _, e in ipairs(c:Cibles(sol + Vector(0, 0, 40), cfg.arrivee_radius)) do
                if c:Toucher(e, { degats = cfg.arrivee_damage, cle = "arrivee", recul = cfg.arrivee_recul, haut = cfg.arrivee_haut, depuis = sol }) then
                    c:Son(COUPS[math.random(#COUPS)], e)
                    if e:IsPlayer() and ARK_CC and ARK_CC.Add then ARK_CC.Add(e, "silence", c.jid, cfg.arrivee_silence, ply) end
                end
            end

            g.SurTir = function(ent, cible)
                c:Son(MOUVEMENTS[math.random(#MOUVEMENTS)], ent)
                c:Apres(cfg.t_tir, function(cc)
                    if not IsValid(ent) or ent.Mort then return end
                    cc:Son("eau_tir.wav", ent)
                    local pos = ent:PosTir()
                    local dir = IsValid(cible) and (cible:WorldSpaceCenter() - pos):GetNormalized() or ent:GetForward()
                    local proj = E.Projectile({
                        lanceur = ply, pos = pos, dir = dir,
                        vitesse = cfg.tir_speed, duree = cfg.tir_vie, rayon = cfg.tir_rayon, proximite = cfg.tir_proximite,
                        guidage = IsValid(cible) and { cible = cible, debut = 0, fin = cfg.guidage_fin, rot = cfg.guidage_rot } or nil,
                        son_boucle = E.CheminSon(C, "eau_vol.wav"), fondu_son = 0.15,
                        SurImpact = function(p, ip, normale, touchee)
                            if not cc:Actif() then return end
                            cc:Fx(FX.balle_impact, { pos = ip, ang = normale:Angle(), duree = 2, libre = true })
                            local touche = false
                            for _, e in ipairs(cc:Cibles(ip, cfg.tir_proximite + 20)) do

                                if cc:Toucher(e, { degats = cfg.tir_damage, cle = "tir" .. math.floor(CurTime() * 100), recul = cfg.recul_tir, depuis = ip, reaction = "Smash_Back" }) then
                                    touche = true
                                    cc:Son("eau_impact.wav", e)
                                    cc:Fx(FX.trempe, { ent = e, duree = 3, libre = true })
                                end
                            end
                            if not touche then cc:SonPos("eau_sol.wav", ip) end
                        end,
                    })
                    if IsValid(proj) then
                        cc:Posseder(proj)
                        cc:Fx(FX.balle, { ent = proj, cp1 = cfg.echelle_balle })
                    end
                end)
            end

            local function Depart(motif)
                if c.parti then return end
                c.parti = true
                if IsValid(g) then
                    c:Fx(FX.fumee, { pos = g:GetPos(), duree = 1.5, libre = true, cp1 = cfg.fumee_echelle })
                    c:SonPos("invocation.wav", g:GetPos())
                end
                c:Fin(motif, true)
            end
            g.SurMort = function() Depart("crapaud detruit") end
            c:Apres(cfg.duration, function() Depart("fin de l'invocation") end)
        end)

        ctx:Apres(cfg.anim_duree, function(c) c:Geler(false) end)
    end,

    Nettoyer = function(ctx, motif)
        local g = ctx.gamachu
        if IsValid(g) and not ctx.parti then
            ARK_ERMITE.FxLibre(FX.fumee, g:GetPos(), angle_zero, 1.5, (ctx.cfg and ctx.cfg.fumee_echelle) or 1.6)
            sound.Play(ARK_ERMITE.CheminSon(C, "invocation.wav"), g:GetPos(), 85, 100, 1)
        end
    end,
})

