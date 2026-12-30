-- oink.industries
-- lua source: addons/ark_ermite_limace/lua/ark_kuchi/techniques/katsuyu.lua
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

local E = ARK_KUCHI
local C = "katsuyu"
local PCF = "arkaia_kuchi_" .. C
local U = 0.4548

if SERVER then AddCSLuaFile("ark_kuchi/katsuyu/echelles.lua") end
include("ark_kuchi/katsuyu/echelles.lua")

local MDL = "models/slayn/arkaia/arkaia_kuchi/katsuyu_modele/katsuyu.mdl"
local A = { tsunade = "arkaia_kuchi_katsuyu_tsunade", sakura = "arkaia_kuchi_katsuyu_sakura" }
local FX = {
    charge  = PCF .. "_charge",
    sceau   = PCF .. "_sceau",
    fumee   = PCF .. "_fumee",
    goutte  = PCF .. "_acide_goutte",
    impact  = PCF .. "_acide_impact",
    flaque  = PCF .. "_acide_flaque",
    corps   = PCF .. "_acide_corps",
}

FX.fumee = "arkaia_invocation_fumee"
game.AddParticles("particles/arkaia_invocation_fumee.pcf")

FX.sceau = "arkaia_invocation_cercle"
game.AddParticles("particles/arkaia_invocation_cercle.pcf")
local VICTIME = "arkaia_kuchi_katsuyu_victime"

local OS_ACIDE = {
    { "ValveBiped.Bip01_Head1", 0.5 }, { "ValveBiped.Bip01_Spine4", 1 }, { "ValveBiped.Bip01_R_UpperArm", 1 },
    { "ValveBiped.Bip01_L_UpperArm", 1 }, { "ValveBiped.Bip01_R_Forearm", 1 }, { "ValveBiped.Bip01_L_Forearm", 1 },
    { "ValveBiped.Bip01_Spine2", 1 }, { "ValveBiped.Bip01_Pelvis", 1 }, { "ValveBiped.Bip01_R_Thigh", 1 },
    { "ValveBiped.Bip01_L_Thigh", 1 }, { "ValveBiped.Bip01_R_Calf", 1 }, { "ValveBiped.Bip01_L_Calf", 1 },
}

local BRULURE = "arkaia_kuchi_katsuyu_brulure"

local DOULEUR_WOS = "toshi_arkaia_hitreact_poisoned"
local function GesteNatif(ply, seq, boucle)
    net.Start(E.NET_ANIM)
        net.WriteEntity(ply) net.WriteString(seq or "") net.WriteBool(boucle and true or false) net.WriteFloat(1)
    net.SendPVS(ply:GetPos())
end
local T_STAGGER = 32 / 30
local S = { change = "s_change.wav", goukakyu = "s_goukakyu.wav", waterhit = "s_waterhit.wav", marking = "s_marking.wav" }


-- Globe 1 : au centre ; les suivants par paires, un de chaque cote, `ecart_globes` degres plus loin a chaque paire.
local function Tir(i, ecart)
    if i == 1 then return 0, 20 end
    return math.floor(i / 2) * (i % 2 == 0 and ecart or -ecart), 22
end

-- Pose du lanceur selon son modele (la convar archivee de la copie de travail donnait le meme resultat
-- en « auto » et restait ecrite dans la config serveur).
local function Pose(ply)
    return string.find(string.lower(ply:GetModel() or ""), "sakura", 1, true) and "sakura" or "tsunade"
end

local function Sol(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 40), endpos = pos - Vector(0, 0, 120), mask = MASK_SOLID_BRUSHONLY })
    return tr.Hit and tr.HitPos or pos, tr.HitNormal
end

E.Definir(C, {
    nom = "Katsuyu : crachat d'acide",
    pcf = PCF,
    systemes = { FX.sceau, FX.fumee, FX.goutte, FX.impact, FX.flaque, FX.corps, PCF .. "_acide_ombre" },
    sons = { S.change, S.goukakyu, S.waterhit, S.marking, "s_kekkai_on.wav" },
    modeles = { MDL, "models/slayn/arkaia/arkaia_kuchi/anims/arkaia_kuchi_katsuyu.mdl" },
    au_sol = true,
    duree_max = 12,
    commun = {
        chakra = 45, recharge = 14,
        echelle = 45.48 / 49.85,
        apparition = 57.5 * U,
        -- Katsuyu se pose sur le cote du lanceur (son corps fait ~200 u de long sur ~40 de large)
        cote = 60, cote_avant = 10, ralenti_lanceur = 0.7,
        arrow = 10 * 30 * U, crawler = 1 * 30 * U,
        img_tir = 31, img_fin = 50, img_fumee = 9, img_visible = 11,
        tir_avant = 277.1 * U, tir_haut = 132.5 * U, tir_cote = { tsunade = 23.2 * U, sakura = -10.9 * U },
        vitesses = { 45 * 30 * U, 43 * 30 * U, 40 * 30 * U }, gravite = 1 * 900 * U, retombee = 30 * 30 * U,
        globes = 3, ecart_globes = 20, vitesse_mult_globes = 1,
        induction = 0.1, cone_guidage = 75, globe_vie = 30 / 30,

        induction_vol = 0.05, cone_vol = 90,
        rayon = 50, degats = 30, immobilisation = 0.4,

        acide_duree = 3.5, acide_periode = 0.5, acide_degats = 4, acide_total = 28,
        portee_cible = 800, portee_point = 560, flaque_duree = 90 / 30 + 0.2, impact_duree = 30 / 30 + 0.3,
        fumee_duree = 15 / 30 + 0.8,
        fumee_echelle = 1.35,

        -- APPARITION PLUS VIVE (26/10, Slayn : « elle prend trop de temps a apparaitre ») : on
        -- saute les premieres images de Katsuyu, ou elle est encore invisible, et le geste du
        -- lanceur est joue plus vite pour rester cale sur la fumee.
        avance = 8, vitesse_geste = 1.35,
        -- VISEE (26/10, « il faut etre pile en face pour qu'elle crache dessus ») : cible prise
        -- dans un cone plus large, reprise au crachat si elle manque, Katsuyu tournee vers elle,
        -- et le globe du centre guide fort jusqu'a elle. Les deux globes lateraux gardent leur
        -- guidage d'origine : ils encadrent la cible sans tripler les degats.
        cone_cible = 40,
        centre_induction = 0.3, centre_cone_guidage = 120, centre_induction_vol = 0.2, centre_cone_vol = 150, centre_vie = 1.5,
    },
    niveaux = { [1] = {} },

    Lancer = function(c)
        local cfg, ply = c.cfg, c.ply
        c.pose = Pose(ply)
        c.yaw = ply:EyeAngles().y
        c.def.Invoquer(c)
    end,

    Invoquer = function(c)
        local cfg, ply = c.cfg, c.ply
        local duree = c:Anim(A[c.pose] or A.tsunade, false, cfg.vitesse_geste or 1, { fin = 0.1, souple = true })
        c:Ralentir(cfg.ralenti_lanceur, duree)
        local yaw = Angle(0, c.yaw, 0)

        local pos = E.PlaceCote(ply, cfg.cote, cfg.cote_avant, 16)
        if not pos then
            -- aucun cote libre (couloir) : devant, ramene au mur
            local voulu = ply:GetPos() + yaw:Forward() * cfg.apparition
            local tr = util.TraceHull({ start = ply:GetPos() + Vector(0, 0, 20), endpos = voulu + Vector(0, 0, 20),
                mins = Vector(-8, -8, 0), maxs = Vector(8, 8, 8), mask = MASK_SOLID_BRUSHONLY })
            pos = Sol(tr.HitPos - Vector(0, 0, 20))
        end
        c:Fx(FX.sceau, { pos = pos, duree = 1.0, cp1 = cfg.fumee_echelle })

        c.cible = c:CibleVisee(cfg.cone_cible or 25, cfg.portee_cible)
        c.point = c.def.PointVise(c)
        local av = cfg.avance or 0
        local k = ents.Create("ark_kuchi_katsuyu")
        if IsValid(k) then
            k:SetPos(pos)
            k:SetAngles(Angle(0, c.yaw, 0))
            k.Opts = { ctx = c, cfg = cfg, cible = c.cible, point = c.point }
            k:Spawn()
            k:Activate()
            -- l'entite compte ses images depuis Debut : la reculer saute le debut invisible
            if av > 0 and k.SetDebut then k:SetDebut(CurTime() - av / 30) end
            c:Posseder(k)
            c.katsuyu = k
        end
        c:Apres(math.max(cfg.img_fumee - av, 0) / 30, function(cc) cc.def.Fumee(cc) end)
        c:Apres((cfg.img_tir - av) / 30, function(cc) cc.def.Cracher(cc) end)
        c:Apres((cfg.img_fin - av) / 30, function(cc)
            cc.def.Fumee(cc)

            local k = cc.katsuyu
            timer.Simple(0.15, function() if IsValid(k) then k:Remove() end end)
        end)

        -- la fin nettoie les globes en vol : elle attend le plus long d'entre eux
        local vie = math.max(cfg.globe_vie or 1, cfg.centre_vie or 0)
        c:Apres((cfg.img_tir - av) / 30 + vie + 0.15, function(cc) cc:Fin("fin", true) end)
    end,

    PointVise = function(c)
        local ply = c.ply
        local trv = util.TraceLine({ start = ply:GetShootPos(), endpos = ply:GetShootPos() + ply:GetAimVector() * c.cfg.portee_point,
            filter = ply, mask = MASK_SOLID_BRUSHONLY })
        return trv.HitPos
    end,

    Fumee = function(c)
        local k = c.katsuyu
        if not IsValid(k) then return end
        E.FxLibre(FX.fumee, k:GetPos(), angle_zero, c.cfg.fumee_duree, c.cfg.fumee_echelle)
        sound.Play(E.CheminSon(C, S.change), k:GetPos(), 80, 100, 1)
        hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), E.CheminSon(C, S.change), "jouer")
    end,

    Tuee = function(c)
        if c.crache or not IsValid(c.katsuyu) then return end
        c.def.Fumee(c)
        local k = c.katsuyu
        c.katsuyu = nil
        timer.Simple(0.15, function() if IsValid(k) then k:Remove() end end)
    end,

    Cracher = function(c)
        local cfg, k = c.cfg, c.katsuyu
        if not IsValid(k) then return end
        c.crache = true

        -- La cible se reprend au crachat si elle a ete perdue (ou jamais trouvee) : le lanceur a
        -- pu se tourner vers elle pendant l'apparition. Katsuyu crache alors face a elle.
        local vivante = IsValid(c.cible) and (not c.cible:IsPlayer() or c.cible:Alive())
        if not vivante then c.cible = c:CibleVisee(cfg.cone_cible or 25, cfg.portee_cible) end
        c.point = c.def.PointVise(c)
        local ka = Angle(0, k:GetAngles().y, 0)
        if IsValid(c.cible) then
            local d = c.cible:GetPos() - k:GetPos()
            d.z = 0
            if d:LengthSqr() > 1 then
                ka = Angle(0, d:Angle().y, 0)
                k:SetAngles(ka)
            end
        end

        local avant = cfg.tir_avant
        if IsValid(c.cible) then
            local d = (c.cible:GetPos() - k:GetPos()):Dot(ka:Forward())
            if d < cfg.tir_avant + 30 then avant = math.Clamp(d - 30, 40, cfg.tir_avant) end
        end
        local depart = k:GetPos() + ka:Forward() * avant + ka:Right() * -(cfg.tir_cote[c.pose] or 0) + Vector(0, 0, cfg.tir_haut)
        sound.Play(E.CheminSon(C, S.goukakyu), depart, 80, 100, 1)
        hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), E.CheminSon(C, S.goukakyu), "jouer")
        c.premier = {}
        -- le globe du centre (le premier) lit son propre guidage ; le globe ne lit que sa table cfg
        local cfgCentre = table.Copy(cfg)
        cfgCentre.induction, cfgCentre.cone_guidage = cfg.centre_induction, cfg.centre_cone_guidage
        cfgCentre.induction_vol, cfgCentre.cone_vol = cfg.centre_induction_vol, cfg.centre_cone_vol
        cfgCentre.globe_vie = cfg.centre_vie
        for i = 1, math.Clamp(math.floor(cfg.globes or 3), 1, 9) do
            local lacet, tangage = Tir(i, cfg.ecart_globes or 20)
            local a = Angle(-tangage, ka.y + lacet, 0)
            local g = ents.Create("ark_kuchi_katsuyu_globe")
            if IsValid(g) then
                g:SetPos(depart)
                g:SetAngles(a)
                g:SetOwner(c.ply)
                g.Opts = { ctx = c, cfg = i == 1 and cfgCentre or cfg, dir = a:Forward(), cible = c.cible, point = c.point, k = i, katsuyu = k }
                g:Spawn()
                g:Activate()
                c:Posseder(g, true)
                g.ArkFx = c:Fx(FX.goutte, { ent = g, boucle = true })
            end
        end
    end,

    Touche = function(c, g, cible, pos)
        local cfg = c.cfg
        E.FxLibre(FX.impact, pos, Angle(0, g:GetAngles().y, 0), cfg.impact_duree, c.echelle)
        sound.Play(E.CheminSon(C, S.waterhit), pos, 80, 100, 1)
        sound.Play(E.CheminSon(C, S.marking), pos, 75, 100, 1)
        hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), E.CheminSon(C, S.waterhit), "jouer")
        hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), E.CheminSon(C, S.marking), "jouer")
        if c:Toucher(cible, { degats = cfg.degats, cle = "globe" .. g.Opts.k }) then
            if not c.premier[cible] then
                c.premier[cible] = true
                E.Immobiliser(cible, cfg.immobilisation, c.jid, c.ply)
            end

            if cible:IsPlayer() then
                E.EtatAnim(cible, { seq = VICTIME, t0 = CurTime(), vitesse = 1, boucle = false, fin = 0.05, fout = 0.2, haut = false })
            end
            c.def.Acide(c, cible)
        end
    end,

    Acide = function(c, cible)
        local cfg = c.cfg
        E._KatsuyuAcide = E._KatsuyuAcide or {}
        local a = E._KatsuyuAcide[cible]
        local now = CurTime()
        if a and a.fin > now then
            a.fin = now + cfg.acide_duree
        else
            -- somme : acide deja verse a cette victime par cette pose ; borne par acide_total (C-L03) :
            -- chaque globe rafraichit la duree, sans borne le total dependait du rythme des globes.
            a = { fin = now + cfg.acide_duree, att = c.ply, jid = c.jid, somme = 0, total = cfg.acide_total or 28 }
            E._KatsuyuAcide[cible] = a
            for _, o in ipairs(OS_ACIDE) do
                c:Fx(FX.corps, { ent = cible, attache = "osp:" .. o[1], pos = Vector(0, 0, 0), duree = cfg.acide_duree, libre = true,
                    cp1 = c.echelle * o[2] })
            end
            if cible:IsPlayer() then
                timer.Simple(T_STAGGER - 0.1, function()
                    local b = E._KatsuyuAcide and E._KatsuyuAcide[cible]
                    if IsValid(cible) and cible:Alive() and b and b.fin > CurTime() + 0.2 then
                        local sid = cible:LookupSequence(DOULEUR_WOS)
                        if sid and sid >= 0 then

                            E.EtatAnim(cible, nil, 0.15)
                            local d = math.max(cible:SequenceDuration(sid), 0.3)
                            b.wos = true
                            local function Relance()
                                local b2 = E._KatsuyuAcide and E._KatsuyuAcide[cible]
                                if not (IsValid(cible) and cible:Alive() and b2 and b2.fin > CurTime() + 0.1) then return end
                                GesteNatif(cible, DOULEUR_WOS, false)
                                timer.Create("ArkKuchi_KatsuyuDouleur_" .. cible:EntIndex(), d * 0.98, 1, Relance)
                            end
                            Relance()
                        else
                            E.EtatAnim(cible, { seq = BRULURE, t0 = CurTime(), vitesse = 1, boucle = true, fin = 0.15, fout = 0.3, haut = true })
                            b.brule = true
                        end
                    end
                end)
            end
            local nom = "ArkKuchi_KatsuyuAcide_" .. cible:EntIndex()
            timer.Create(nom, math.max(cfg.acide_periode, 0.05), 0, function()
                local b = E._KatsuyuAcide[cible]
                -- le lanceur parti (deconnexion), l'acide s'arrete : sinon le monde devenait l'attaquant
                if not IsValid(cible) or not b or CurTime() > b.fin + 0.01 or (cible:IsPlayer() and not cible:Alive())
                    or not IsValid(b.att) then
                    timer.Remove(nom)
                    if E._KatsuyuAcide then E._KatsuyuAcide[cible] = nil end

                    if IsValid(cible) and cible:IsPlayer() and b and b.wos then
                        timer.Remove("ArkKuchi_KatsuyuDouleur_" .. cible:EntIndex())
                        GesteNatif(cible, "", false)
                    end
                    if IsValid(cible) and cible:IsPlayer() and b and b.brule then
                        local st = cible[E.PREFIXE .. "_Etat"]
                        if st and st.anim and st.anim.seq == BRULURE then E.EtatAnim(cible, nil, 0.3) end
                    end
                    return
                end
                local dmg = math.min(cfg.acide_degats, (b.total or 28) - (b.somme or 0))
                if dmg <= 0 then return end
                b.somme = (b.somme or 0) + dmg
                local v0 = cible:GetVelocity()
                if cible:IsPlayer() and CombatDamage and CombatDamage.Apply then
                    -- par le core : type et attribution du panel (jutsu_id), comme les globes
                    CombatDamage:Apply(cible, dmg, "jutsu", b.att, nil, nil, { jutsu_id = b.jid })
                else
                    local di = DamageInfo()
                    di:SetDamage(dmg)
                    di:SetAttacker(b.att)
                    di:SetInflictor(b.att)
                    di:SetDamageType(bit.bor(DMG_ACID, DMG_PREVENT_PHYSICS_FORCE))
                    di:SetDamageForce(vector_origin)
                    di:SetDamagePosition(cible:WorldSpaceCenter())
                    cible:TakeDamageInfo(di)
                end
                if IsValid(cible) and (cible:IsPlayer() or cible:IsNPC()) then cible:SetVelocity(v0 - cible:GetVelocity()) end
                hook.Run(E.PREFIXE .. "_Degats", b.att, cible, dmg, C, "acide")
            end)
        end
    end,

    Sol = function(c, g, pos, normale)
        local cfg = c.cfg
        local ang = normale:Angle()
        ang:RotateAroundAxis(ang:Right(), -90)
        if normale.z > 0.99 then ang = Angle(0, g:GetAngles().y, 0) end
        E.FxLibre(FX.flaque, pos, ang, cfg.flaque_duree, c.echelle)
        sound.Play(E.CheminSon(C, S.waterhit), pos, 80, 100, 1)
        sound.Play(E.CheminSon(C, S.marking), pos, 75, 100, 1)
        hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), E.CheminSon(C, S.waterhit), "jouer")
        hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), E.CheminSon(C, S.marking), "jouer")
    end,

    Nettoyer = function(c)
        for _, g in ipairs(ents.FindByClass("ark_kuchi_katsuyu_globe")) do
            if g.Opts and g.Opts.ctx == c then g:Remove() end
        end
    end,
})

