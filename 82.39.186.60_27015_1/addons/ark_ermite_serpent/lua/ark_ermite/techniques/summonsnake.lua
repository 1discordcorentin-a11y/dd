-- oink.industries
-- lua source: addons/ark_ermite_serpent/lua/ark_ermite/techniques/summonsnake.lua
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

local E = ARK_ERMITE
local C = "summonsnake"
local PCF = "arkaia_ermite_summonsnake"
local MODELE = "models/slayn/arkaia/arkaia_ermite_01/summonsnake/aoda.mdl"
local FX = {
    fumee = PCF .. "_fumee", muzzle = PCF .. "_muzzle", terre = PCF .. "_attaque_terre",
    eau = PCF .. "_attaque_eau", touche = PCF .. "_touche", cercle = PCF .. "_cercle",
}

FX.fumee = "arkaia_invocation_fumee"
game.AddParticles("particles/arkaia_invocation_fumee.pcf")

local CERCLE = "arkaia_invocation_cercle"
game.AddParticles("particles/arkaia_invocation_cercle.pcf")
local GROUPES = {
    crawl = { "aoda_crawl_1.wav", "aoda_crawl_2.wav", "aoda_crawl_3.wav", "aoda_crawl_4.wav", "aoda_crawl_5.wav" },
    move = { "aoda_move_1.wav", "aoda_move_2.wav", "aoda_move_3.wav", "aoda_move_4.wav", "aoda_move_5.wav" },
    rattle = { "aoda_rattle_1.wav", "aoda_rattle_2.wav", "aoda_rattle_3.wav" },
    growl = { "aoda_growl_1.wav", "aoda_growl_2.wav", "aoda_growl_3.wav" },
    land = { "aoda_land.wav" },
    eau = { "eau_tir.wav" },
}
local COUPS = { "coup_1.wav", "coup_2.wav", "coup_3.wav", "coup_4.wav", "coup_5.wav" }

local sons = { "invocation.wav", "coup_final.wav" }
for _, g in pairs(GROUPES) do for _, s in ipairs(g) do sons[#sons + 1] = s end end
for _, s in ipairs(COUPS) do sons[#sons + 1] = s end

local function DetruireFx(id)
    if not id then return end
    net.Start(E.NET_FX)
        net.WriteUInt(3, 2)
        net.WriteUInt(id, 16)
    net.Broadcast()
end

-- CIBLE CHOISIE (report du 02/11/2026, « il focus l'ennemi le plus proche ou un allie ») : Aoda
-- attaque ce que son invocateur REGARDE (cone etroit), au lancer puis chaque fois qu'il en
-- designe un autre du regard ; a defaut, l'ennemi le plus proche. Jamais un membre de
-- l'escouade (ni cible, ni touche), jamais un invisible ou un joueur a terre comme cible.
local CONE_DESIGNATION = math.cos(math.rad(10))
local function Allie(ply, e)
    if not e:IsPlayer() then return false end
    local find = ARK_FindPlayerSquad
    if not find then return false end
    local a, b = find(e), find(ply)
    return a and b and a == b or false
end
local function Visable(ply, e)
    if Allie(ply, e) then return false end
    if not e:IsPlayer() then return true end
    if e:GetNWBool("Ark_KO", false) then return false end
    return not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(e))
end
local function Regard(ply, portee)
    local src, dir = ply:GetShootPos(), ply:GetAimVector()
    local best, bd = nil, CONE_DESIGNATION
    for _, e in ipairs(ents.FindInSphere(src, portee)) do
        if e ~= ply and IsValid(e) and ((e:IsPlayer() and e:Alive()) or ((e:IsNPC() or e:IsNextBot()) and e:Health() > 0))
           and Visable(ply, e) then
            local v = e:WorldSpaceCenter() - src
            local l = v:Length()
            if l > 1 and v:Dot(dir) / l > bd then
                local tr = util.TraceLine({ start = src, endpos = e:WorldSpaceCenter(), mask = MASK_SOLID_BRUSHONLY })
                if not tr.Hit then best, bd = e, v:Dot(dir) / l end
            end
        end
    end
    return best
end

local function SurEau(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 20), endpos = pos - Vector(0, 0, 60), mask = MASK_WATER + MASK_SOLID_BRUSHONLY })
    return tr.Hit and bit.band(tr.Contents or 0, CONTENTS_WATER) ~= 0
end

E.Definir(C, {
    nom = "Invocation : Grand serpent",
    pcf = PCF,
    systemes = { CERCLE, FX.fumee, FX.muzzle, FX.terre, FX.eau, FX.touche, FX.cercle },
    sons = sons,
    modeles = { MODELE },
    gel = true,
    au_sol = false,
    duree_max = 25,
    commun = {
        t_apparition = 0.7, anim_duree = 1.4,
        avant = 168, hauteur = 52,
        duration = 20,
        arrivee_radius = 210,
        portee_cible = 787, portee_designation = 1500,
        rot_t = 0.674, rot_duree = 1.8, rot_cadence = 0.4, rot_rayon = 236,
        vitesse = 700, marge = 24,
        fumee_echelle = 2.0,
    },
    niveaux = {

        [1] = { chakra = 60, recharge = 35, health = 1000, arrivee_damage = 30, rot_damage = 30 },
        [2] = { chakra = 64, recharge = 33, health = 1150, arrivee_damage = 33, rot_damage = 33 },
        [3] = { chakra = 68, recharge = 31, health = 1300, arrivee_damage = 36, rot_damage = 36 },
        [4] = { chakra = 71, recharge = 29, health = 1450, arrivee_damage = 39, rot_damage = 39 },
        [5] = { chakra = 75, recharge = 27, health = 1600, arrivee_damage = 42, rot_damage = 42 },
    },

    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local filtre = function(e) return not Allie(ply, e) end
        -- ce que le lanceur regarde a l'appui
        local designee = Regard(ply, cfg.portee_designation)
        ctx:Anim("arkaia_m_ni_atk_ninjutsu_summoning", false, 1)
        ctx:Verrouiller(cfg.anim_duree)

        ctx:Apres(math.max(cfg.t_apparition - 0.43, 0), function(c)
            local av = E.AvantPlat(ply)
            local d0 = ply:GetPos() + av * cfg.avant + Vector(0, 0, cfg.hauteur)
            local t0 = util.TraceLine({ start = d0, endpos = d0 - Vector(0, 0, 400), filter = ply, mask = MASK_SOLID_BRUSHONLY })
            c:Fx(CERCLE, { pos = (t0.Hit and not t0.StartSolid) and t0.HitPos or ply:GetPos(), duree = 1.0, libre = true, cp1 = cfg.fumee_echelle })
        end)

        ctx:Apres(cfg.t_apparition, function(c)
            local avant = E.AvantPlat(ply)
            local depart = ply:GetPos() + avant * cfg.avant + Vector(0, 0, cfg.hauteur)
            local tr = util.TraceLine({ start = depart, endpos = depart - Vector(0, 0, 400), filter = ply, mask = MASK_SOLID_BRUSHONLY })
            -- depart dans un mur (StartSolid) ou vide sous lui : Aoda sort aux pieds du lanceur
            local sol = (tr.Hit and not tr.StartSolid) and tr.HitPos or ply:GetPos()

            c:Fx(FX.fumee, { pos = sol, duree = 1.5, libre = true, cp1 = cfg.fumee_echelle })
            c:SonPos("invocation.wav", sol)

            local g = ents.Create("ark_ermite_summonsnake_aoda")
            if not IsValid(g) then c:Fin("creation impossible") return end
            g:SetPos(sol)
            g:SetAngles(Angle(0, ply:EyeAngles().y, 0))
            g.Cfg = cfg
            g.Ctx = c
            g.CibleImposee = designee
            g.Designer = function() return Regard(ply, cfg.portee_designation) end
            g.Filtre = function(e) return Visable(ply, e) end
            g:SetOwner(ply)
            g:Spawn()
            g:Activate()
            c:Posseder(g)
            c.aoda = g

            c.cercle = c:Fx(FX.cercle, { ent = g, libre = true })

            g.Notifier = function(nom)
                local l = GROUPES[nom]
                if l and IsValid(g) then c:Son(l[math.random(#l)], g, 75) end
            end

            for _, e in ipairs(c:Cibles(sol + Vector(0, 0, 40), cfg.arrivee_radius, filtre)) do
                if c:Toucher(e, { degats = cfg.arrivee_damage, cle = "arrivee", depuis = sol, reaction = "Smash_Upper" }) then
                    c:Son(COUPS[math.random(#COUPS)], e)
                    c:Fx(FX.touche, { pos = e:WorldSpaceCenter(), duree = 1, libre = true })
                end
            end

            local nAtt = 0
            g.SurAttaque = function(ent, cible)
                nAtt = nAtt + 1
                local n = nAtt
                c:Fx(FX.muzzle, { ent = ent, attache = "oeil_g", duree = 1 })
                c:Fx(FX.muzzle, { ent = ent, attache = "oeil_d", duree = 1 })
                c:Apres(cfg.rot_t, function(cc)
                    if not IsValid(ent) or ent.Mort then return end
                    local base = ent:GetPos()
                    cc:Fx(SurEau(base) and FX.eau or FX.terre, { ent = ent, duree = cfg.rot_duree + 1 })
                    local k = 0
                    local function Frappe(c3)
                        if not IsValid(ent) or ent.Mort then return end
                        k = k + 1
                        local centre = ent:Centre()
                        local touche = false
                        for _, e in ipairs(c3:Cibles(centre, cfg.rot_rayon, filtre)) do
                            if c3:Toucher(e, { degats = cfg.rot_damage, cle = "rot" .. n, depuis = centre, reaction = "Smash_Upper" }) then
                                touche = true
                                c3:Son(COUPS[math.random(#COUPS)], e)
                                c3:Fx(FX.touche, { pos = e:WorldSpaceCenter(), duree = 1, libre = true })
                            end
                        end
                        if touche then util.ScreenShake(centre, 3, 8, 0.3, 500) end
                    end
                    Frappe(cc)
                    for i = 1, math.floor(cfg.rot_duree / cfg.rot_cadence - 1e-3) do
                        cc:Apres(i * cfg.rot_cadence, Frappe)
                    end
                end)
            end

            local function Depart(motif)
                if c.parti then return end
                c.parti = true
                if c.cercle then DetruireFx(c.cercle) c.cercle = nil end
                if IsValid(g) then
                    c:Fx(FX.fumee, { pos = g:GetPos(), duree = 1.5, libre = true, cp1 = cfg.fumee_echelle })
                    c:SonPos("invocation.wav", g:GetPos())
                end
                c:Fin(motif, true)
            end
            g.SurMort = function() c:Apres(0.3, function() Depart("serpent vaincu") end) end
            c:Apres(cfg.duration, function() Depart("fin de l'invocation") end)
        end)

        -- geste fini : Aoda vit seul, son invocateur retrouve ses techniques (report du 04/11)
        ctx:Apres(cfg.anim_duree, function(c)
            c:Geler(false)
            if c.Detacher then c:Detacher() end
        end)
    end,

    Nettoyer = function(ctx, motif)
        if ctx.cercle then DetruireFx(ctx.cercle) ctx.cercle = nil end
        local g = ctx.aoda
        if IsValid(g) and not ctx.parti then
            E.FxLibre(FX.fumee, g:GetPos(), angle_zero, 1.5, (ctx.cfg and ctx.cfg.fumee_echelle) or 2.0)
            sound.Play(E.CheminSon(C, "invocation.wav"), g:GetPos(), 85, 100, 1)
        end
    end,
})

