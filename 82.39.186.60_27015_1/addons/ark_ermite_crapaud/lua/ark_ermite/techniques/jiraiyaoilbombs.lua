-- oink.industries
-- lua source: addons/ark_ermite_crapaud/lua/ark_ermite/techniques/jiraiyaoilbombs.lua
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
local C = "jiraiyaoilbombs"
local PCF = "arkaia_ermite_jiraiyaoilbombs"
local FX = {
    muzzle  = PCF .. "_muzzle",
    vol     = PCF .. "_vol",
    impact  = PCF .. "_impact",
    victime = PCF .. "_huile_victime",
}

local FUMEE = "arkaia_invocation_fumee"
game.AddParticles("particles/arkaia_invocation_fumee.pcf")

local CERCLE = "arkaia_invocation_cercle"
game.AddParticles("particles/arkaia_invocation_cercle.pcf")
local FUMEE_GAMACHU = 1.6
local CRAPAUD ="models/slayn/arkaia/arkaia_ermite_01/kuchiyose/gamachu.mdl"
local TISSU = { "tissu_course_1.wav", "tissu_course_2.wav", "tissu_course_3.wav", "tissu_course_4.wav" }
local ATTERRISSAGE = { "tissu_atterrissage_1.wav", "tissu_atterrissage_2.wav", "tissu_atterrissage_3.wav", "tissu_atterrissage_4.wav" }

local function Cracher(c, pos)
    local ply, cfg = c.ply, c.cfg
    local cible = c:CibleVisee(cfg.guidage_cone, cfg.vitesse * cfg.vie)

    local tr = util.TraceLine({ start = ply:GetShootPos(), endpos = ply:GetShootPos() + ply:GetAimVector() * 3000, filter = ply })
    local vise = IsValid(cible) and cible:WorldSpaceCenter() or tr.HitPos
    local dir = vise - pos
    if dir:LengthSqr() < 1 then dir = ply:GetAimVector() end
    dir:Normalize()
    local proj = E.Projectile({
        lanceur = ply,
        pos = pos, dir = dir,
        vitesse = cfg.vitesse, duree = cfg.vie, rayon = cfg.rayon, proximite = cfg.proximite,
        guidage = cible and { cible = cible, debut = cfg.guidage_debut, fin = cfg.guidage_fin, rot = cfg.guidage_rot } or nil,
        son_boucle = E.CheminSon(C, "vol.wav"), fondu_son = 0.5,
        SurImpact = function(ent, ip, normale, touchee)
            if not c:Actif() then return end
            c:Journal("impact a %.0f u du lanceur, cible %s", ip:Distance(ply:GetPos()), tostring(touchee))
            c:Fx(FX.impact, { pos = ip, ang = normale:Angle(), duree = 2.5, libre = true })
            c:SonPos(math.random(2) == 1 and "impact_1.wav" or "impact_2.wav", ip)

            for _, e in ipairs(c:Cibles(ip, cfg.rayon_degats)) do
                if c:Toucher(e, { degats = cfg.degats, cle = "huile", recul = cfg.recul, depuis = ip, reaction = "BellyStagger",
                                  ralenti = { cfg.ralenti, cfg.ralenti_duree } }) then
                    c:Fx(FX.victime, { ent = e, duree = cfg.huile_duree, libre = true })
                    if e:IsPlayer() and cfg.sceau > 0 and ARK_CC and ARK_CC.Add then
                        ARK_CC.Add(e, "silence", c.jid, cfg.sceau, ply)
                    end
                end
            end
            c:Apres(0.2, function(cc) cc:Fin("explose", true) end)
        end,
    })
    c:Posseder(proj)
    c.projectile = proj

    if IsValid(proj) then c:Fx(FX.vol, { ent = proj, cp1 = cfg.echelle_vol }) end
    return proj
end

local function Renvoyer(g, cfg)
    if not IsValid(g) or g.Parti then return end
    g.Parti = true
    E.FxLibre(FUMEE, g:GetPos(), angle_zero, 1.5, FUMEE_GAMACHU * cfg.crapaud_echelle)
    sound.Play(E.CheminSon(C, "invocation.wav"), g:GetPos(), 80, 100, 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), E.CheminSon(C, "invocation.wav"), "jouer")
    g:Remove()
end

E.Definir(C, {
    nom = "Huile du crapaud",
    pcf = PCF,
    systemes = { FX.muzzle, FX.vol, FX.impact, FX.victime, FUMEE, CERCLE },
    sons = { "vol.wav", "impact_1.wav", "impact_2.wav", "invocation.wav", "crachat.wav", TISSU[1], TISSU[2], TISSU[3], TISSU[4],
             ATTERRISSAGE[1], ATTERRISSAGE[2], ATTERRISSAGE[3], ATTERRISSAGE[4] },
    modeles = { "models/slayn/arkaia/arkaia_ermite_01/jiraiyaoilbombs/blob.mdl", CRAPAUD },
    gel = true,
    duree_max = 6,
    commun = {
        anim_duree = 1.033,
        t_lancer = 0.431, t_lancer_air = 0.389,
        vitesse = 1300, vie = 1.5, proximite = 50, rayon_degats = 150, rayon = 12,
        guidage_debut = 0.1, guidage_fin = 1.4, guidage_rot = 180, guidage_cone = 10,
        recul = 0,
        ralenti = 0.7, ralenti_duree = 6,
        sceau = 2.5,
        huile_duree = 6,
        echelle_vol = 3,

        crapaud = true,
        crapaud_echelle = 0.45,
        crapaud_cote = 75, crapaud_avant = 20,
        invoc_vitesse = 1.5,
        t_invoc = 0.7,
        t_crachat = 0.371,
        crapaud_reste = 0.6,
    },
    niveaux = {

        [1] = { degats = 100, chakra = 35, recharge = 25 },
        [2] = { degats = 120, chakra = 40, recharge = 22 },
        [3] = { degats = 140, chakra = 45, recharge = 18 },
    },

    Lancer = function(ctx)
        if ctx.cfg.crapaud then return ctx.def.LancerCrapaud(ctx) end
        local ply, cfg = ctx.ply, ctx.cfg
        local enLAir = not ply:IsOnGround()
        local tLancer = enLAir and cfg.t_lancer_air or cfg.t_lancer
        ctx:Anim(enLAir and "arkaia_m_ni_def_ninjutsu_aerial_jiraiyaoilbombs" or "arkaia_m_ni_def_ninjutsu_jiraiyaoilbombs", false, 1)
        ctx:Verrouiller(cfg.anim_duree)
        if enLAir then ctx:Son(ATTERRISSAGE[math.random(#ATTERRISSAGE)]) else ctx:Apres(0.265, function(c) c:Son(TISSU[math.random(#TISSU)]) end) end
        ctx:Apres(tLancer - 0.03, function() util.ScreenShake(ply:GetPos(), 2, 8, 0.25, 300) end)
        ctx:Apres(0.930, function(c) c:Son(TISSU[math.random(#TISSU)]) end)

        ctx:Apres(tLancer, function(c)
            c:Fx(FX.muzzle, { attache = "anim_attachment_RH", duree = 1.0 })
            Cracher(c, c:DepartMainDroite(30))
        end)

        ctx:Apres(cfg.anim_duree, function(c)
            c:Geler(false)
            if not IsValid(c.projectile) then c:Fin("sans projectile", true) end
        end)
    end,

    LancerCrapaud = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local enLAir = not ply:IsOnGround()
        local v = cfg.invoc_vitesse
        local dureeAnim = ctx:Anim(enLAir and "arkaia_m_ni_atk_aerial_ninjutsu_summoning" or "arkaia_m_ni_atk_ninjutsu_summoning", false, v)
        dureeAnim = (dureeAnim and dureeAnim > 0) and dureeAnim or 1.4 / v
        ctx:Verrouiller(dureeAnim)
        if enLAir then ctx:Son(ATTERRISSAGE[math.random(#ATTERRISSAGE)]) end
        local tInvoc = cfg.t_invoc / v

        ctx:Apres(math.max(tInvoc - 0.43, 0), function(c)
            local a = Angle(0, ply:EyeAngles().y, 0)
            local pos = ply:GetPos() + a:Right() * cfg.crapaud_cote + a:Forward() * cfg.crapaud_avant
            local tr = util.TraceLine({ start = pos + Vector(0, 0, 40), endpos = pos - Vector(0, 0, 120), filter = ply, mask = MASK_SOLID_BRUSHONLY })
            if tr.Hit then pos = tr.HitPos end
            c:Fx(CERCLE, { pos = pos, duree = 1.0, libre = true, cp1 = FUMEE_GAMACHU * cfg.crapaud_echelle })
        end)

        ctx:Apres(tInvoc, function(c)

            local a = Angle(0, ply:EyeAngles().y, 0)
            local pos = ply:GetPos() + a:Right() * cfg.crapaud_cote + a:Forward() * cfg.crapaud_avant
            local tr = util.TraceLine({ start = pos + Vector(0, 0, 40), endpos = pos - Vector(0, 0, 120), filter = ply, mask = MASK_SOLID_BRUSHONLY })
            if tr.Hit then pos = tr.HitPos end

            local trv = util.TraceLine({ start = ply:GetShootPos(), endpos = ply:GetShootPos() + ply:GetAimVector() * 3000, filter = ply })
            local lacet = (trv.HitPos - pos):Angle().y

            c:Fx(FUMEE, { pos = pos, duree = 1.5, libre = true, cp1 = FUMEE_GAMACHU * cfg.crapaud_echelle })
            c:SonPos("invocation.wav", pos)
            util.ScreenShake(pos, 2, 8, 0.25, 300)

            local g = ents.Create("ark_ermite_crapaud_huile")
            if not IsValid(g) then c:Fin("creation impossible") return end
            g.Echelle = cfg.crapaud_echelle
            g:SetPos(pos)
            g:SetAngles(Angle(0, lacet, 0))
            g:SetOwner(ply)
            g:Spawn()
            g:Activate()
            g:Jouer("attaque")
            c.crapaud = g

            c:Apres(cfg.t_crachat, function(cc)
                if not IsValid(g) then cc:Fin("crapaud disparu") return end
                cc:Son("crachat.wav", g)
                cc:Fx(FX.muzzle, { ent = g, attache = "bouche", duree = 1.0 })
                Cracher(cc, g:PosBouche())
                cc.crache = true

                timer.Simple(cfg.crapaud_reste, function() Renvoyer(g, cfg) end)
            end)
        end)

        ctx:Apres(dureeAnim, function(c) c:Geler(false) end)
        ctx:Apres(tInvoc + cfg.t_crachat + 0.05, function(c)
            if not IsValid(c.projectile) then c:Fin("sans projectile", true) end
        end)
    end,

    Nettoyer = function(ctx, motif)
        local g = ctx.crapaud
        if IsValid(g) and not ctx.crache then Renvoyer(g, ctx.cfg) end
    end,
})

