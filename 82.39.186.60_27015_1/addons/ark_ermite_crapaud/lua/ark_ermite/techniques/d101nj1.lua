-- oink.industries
-- lua source: addons/ark_ermite_crapaud/lua/ark_ermite/techniques/d101nj1.lua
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
local C = "d101nj1"
local PCF = "arkaia_ermite_d101nj1"
local U = 0.525
local NET = "ArkErm_D101NJ1"

local FX = {
    fumee_crapaud = PCF .. "_fumee_crapaud",

    fumee_invocation = PCF .. "_fumee_invocation",
    souffle_huile = PCF .. "_souffle_huile",
    souffle_vent  = PCF .. "_souffle_vent",
    souffle_feu   = PCF .. "_souffle_feu",
    vague_debut   = PCF .. "_vague_debut",
    vague         = PCF .. "_vague",
    vague_sol     = PCF .. "_vague_sol",
    vague_eau     = PCF .. "_vague_eau",
    vague_fin     = PCF .. "_vague_fin",
    zone_feu      = PCF .. "_zone_feu",
    zone_touche   = PCF .. "_zone_touche",
    decal_huile   = PCF .. "_decal_huile",
    decal_lueur   = PCF .. "_decal_lueur",
}

local FX_BOULE = {
    vol    = PCF .. "_boule_vol",
    impact = PCF .. "_boule_impact",
}

FX.jet_huile = PCF .. "_jet_huile"
local JETS_HUILE = true
local BOULE_DEPART = 60

local ZONE_ECHELLE = 2
E.D101NJ1_ZONE_CP1 = ZONE_ECHELLE
E.D101NJ1_FX = FX

game.AddParticles("particles/arkaia_ermite_d101nj1_brulure.pcf")
E.PrecacheSysteme("arkaia_ermite_d101nj1_vapeur_corps")

local S = {
    souffle = "d101nj1_firebreath.wav",
    crapauds = "crapauds_apparition.wav",
    touche = { "water_splash_1.wav", "water_splash_2.wav", "water_splash_3.wav" },
    touche_forte = "eau_impact.wav",
    explosion = { "explosion_1.wav", "explosion_2.wav", "explosion_3.wav" },
}
local SONS_ZONE = { "zone_boucle_1.wav", "zone_boucle_2.wav", "zone_boucle_3.wav" }

local ANIM_SOL = "arkaia_ermite_" .. C .. "_start"
local ANIM_AIR = "arkaia_ermite_" .. C .. "_air_start"

local sons = { S.souffle, S.crapauds, S.touche_forte }
for _, t in ipairs({ S.touche, S.explosion, SONS_ZONE }) do for _, s in ipairs(t) do sons[#sons + 1] = s end end

if SERVER then util.AddNetworkString(NET) end

local function DansBoite(c, v, k)
    local cfg = c.cfg
    local hx, hy, hz = cfg.boite_demi_x * k, cfg.boite_demi_y * k, cfg.boite_demi_z * k
    local centre = v:GetPos() + Vector(0, 0, cfg.boite_haut)
    local ang = Angle(0, v:GetAngles().y, 0)
    local out = {}
    for _, e in ipairs(c:Cibles(centre, math.sqrt(hx * hx + hy * hy + hz * hz) + 64)) do
        local mins, maxs = e:OBBMins(), e:OBBMaxs()
        local rt = math.max(maxs.x - mins.x, maxs.y - mins.y) * 0.5
        local ht = (maxs.z - mins.z) * 0.5
        local l = WorldToLocal(e:WorldSpaceCenter(), angle_zero, centre, ang)
        if math.abs(l.x) <= hx + rt and math.abs(l.y) <= hy + rt and math.abs(l.z) <= hz + ht then out[#out + 1] = e end
    end
    return out
end

E.D101NJ1_Zones = E.D101NJ1_Zones or {}
if SERVER then hook.Add("PlayerDisconnected", "ArkErm_D101NJ1_Zones", function(ply) E.D101NJ1_Zones[ply] = nil end) end
local function PoserZone(c, pos)
    local ply, cfg = c.ply, c.cfg
    local liste = E.D101NJ1_Zones[ply] or {}
    E.D101NJ1_Zones[ply] = liste
    for i = #liste, 1, -1 do if not IsValid(liste[i]) or liste[i].Fini then table.remove(liste, i) end end
    while #liste >= cfg.zone_max do
        local vieille = table.remove(liste, 1)
        if IsValid(vieille) then vieille:Terminer() end
    end

    local sol = util.TraceLine({ start = pos + Vector(0, 0, 60), endpos = pos - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
    if sol.Hit then pos = sol.HitPos + Vector(0, 0, 1) end
    local z = ents.Create("ark_ermite_d101nj1_zone")
    if not IsValid(z) then return end
    z.Cfg = {
        rayon = cfg.zone_rayon, hauteur = cfg.zone_hauteur, vie = cfg.zone_vie, fin = cfg.zone_fin,
        ralenti = cfg.zone_ralenti, degats = cfg.zone_degats, tic = cfg.zone_tic, fondu_son = cfg.zone_son_fondu,
        sons = SONS_ZONE, code = C, jid = c.jid,
    }
    z:SetPos(pos)
    z:SetAngles(angle_zero)
    z:SetOwner(ply)
    z:Spawn()
    z:Activate()
    liste[#liste + 1] = z
    c:Journal("zone %d posee a %.0f u du lanceur", #liste, pos:Distance(ply:GetPos()))
end

local function Souffle(c, quoi)
    local ply, cfg = c.ply, c.cfg
    local rf = RecipientFilter()
    rf:AddPVS(ply:GetPos())
    if not ply:IsBot() then rf:AddPlayer(ply) end
    net.Start(NET)
        net.WriteUInt(1, 2)
        net.WriteEntity(ply)
        net.WriteUInt(quoi, 2)
        net.WriteFloat(cfg.souffle_avance)
        net.WriteFloat(quoi == 1 and 0 or cfg.souffle_crapaud_haut)
        net.WriteFloat(quoi == 1 and 0 or cfg.souffle_crapaud_tangage)
    net.Send(rf)
end

local function RappelerCrapauds(c)
    if not c.crapauds then return end
    c:Crapauds(false, FX.fumee_invocation)
    c:Son(S.crapauds)
end

local function Naissance(c)
    local ply, cfg = c.ply, c.cfg
    local ang = Angle(0, ply:EyeAngles().y, 0)
    local pos = ply:GetPos() + ang:Forward() * cfg.avance_naissance
    local v = ents.Create("ark_ermite_d101nj1_vague")
    if not IsValid(v) then c:Fin("creation impossible") return end
    v.Opts = {
        lanceur = ply,
        delai_mouvement = cfg.delai_mouvement, vie = cfg.vie,
        vitesse_sol = cfg.vitesse_sol, vitesse_air = cfg.vitesse_air, gravite = cfg.gravite,
        avance_naissance = cfg.avance_naissance, sonde_sol = cfg.sonde_sol,
        boite_haut = cfg.boite_haut, zone_sonde = cfg.zone_sonde, zone_ecart = cfg.zone_ecart,
        SurAtterrissage = function(ent, p, eau)
            if not c:Actif() then return end
            c:Fx(eau and FX.vague_eau or FX.vague_sol, { pos = p, ang = ent:GetAngles(), duree = 2, libre = true })
        end,
        SurZone = function(ent, p) if c:Actif() then PoserZone(c, p) end end,
        SurExplosion = function(ent, p, a)
            if not c:Actif() then return end
            c:Journal("explosion a %.0f u du lanceur", p:Distance(ply:GetPos()))

            local pSol = p
            local sol = util.TraceLine({ start = p + Vector(0, 0, 60), endpos = p - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
            if sol.Hit then pSol = sol.HitPos + Vector(0, 0, 1) end
            c:Fx(FX.vague_fin, { pos = pSol, ang = a, duree = 3, libre = true })
            c:SonPos(S.explosion[math.random(#S.explosion)], p)

            c:FxStop(c.fxVague, true)

            for _, e in ipairs(DansBoite(c, ent, cfg.echelle_fin)) do
                if c:Toucher(e, { degats = cfg.degats_fin, cle = "explosion", recul = cfg.recul, haut = cfg.haut, depuis = p, reaction = "Smash_Back" }) then
                    c:Son(S.touche_forte, e)
                end
            end
        end,
        SurFin = function(ent)
            if not c:Actif() then return end

            RappelerCrapauds(c)
            c:Apres(cfg.delai_destruction, function(cc) cc:Fin("vague detruite", true) end)
        end,
    }
    v:SetPos(pos)
    v:SetAngles(ang)
    v:SetOwner(ply)
    v:Spawn()
    v:Activate()
    c:Posseder(v)
    c.vague = v

    local pDebut = pos
    local solD = util.TraceLine({ start = pos + Vector(0, 0, 60), endpos = pos - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
    if solD.Hit then pDebut = solD.HitPos + Vector(0, 0, 1) end
    c:Fx(FX.vague_debut, { pos = pDebut, ang = ang, duree = 2, libre = true })
    c.fxVague = c:Fx(FX.vague, { ent = v })

    local tic = 0
    c:Repeter(cfg.tic, function(cc)
        if not IsValid(v) or v.Etat >= 3 then return end
        tic = tic + 1
        for _, e in ipairs(DansBoite(cc, v, 1)) do
            if cc:Toucher(e, { degats = cfg.degats, cle = "vague" .. tic, recul = cfg.recul, haut = cfg.haut, depuis = v:GetPos(), reaction = "BlastedDown" }) then
                cc:Son(S.touche[math.random(#S.touche)], e)

                if cfg.emport and v.V and e:IsPlayer() then e:SetVelocity(Vector(v.V.x, v.V.y, 0) - e:GetVelocity()) end
            end
        end
    end)
end

local function LancerBoule(c)
    local ply, cfg = c.ply, c.cfg
    local ang = Angle(0, ply:EyeAngles().y, 0)
    local pos = ply:EyePos() - Vector(0, 0, 6) + ang:Forward() * BOULE_DEPART

    local cible = c:CibleVisee(cfg.boule_cone, cfg.boule_vitesse * cfg.boule_vie)
    local tr = util.TraceLine({ start = ply:GetShootPos(), endpos = ply:GetShootPos() + ply:GetAimVector() * cfg.boule_vitesse * cfg.boule_vie, filter = ply })
    local vise = IsValid(cible) and cible:WorldSpaceCenter() or tr.HitPos
    local dir = vise - pos
    if dir:LengthSqr() < 1 then dir = ply:GetAimVector() end
    dir:Normalize()
    local proj = E.Projectile({
        lanceur = ply,
        pos = pos, dir = dir,
        vitesse = cfg.boule_vitesse, gravite = false, duree = cfg.boule_vie, rayon = cfg.boule_rayon,
        proximite = cfg.boule_proximite,
        son_boucle = E.CheminSon("jiraiyaoilbombs", "vol.wav"), fondu_son = 0.5,
        SurImpact = function(ent, ip, normale)
            if not c:Actif() then return end
            c:Journal("boule ecrasee a %.0f u du lanceur", ip:Distance(ply:GetPos()))

            if c.fxBoule then c:FxStop(c.fxBoule, true) c.fxBoule = nil end
            local pSol = ip
            local sol = util.TraceLine({ start = ip + Vector(0, 0, 60), endpos = ip - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
            if sol.Hit then pSol = sol.HitPos + Vector(0, 0, 1) end
            c:Fx(FX_BOULE.impact, { pos = ip, ang = normale:Angle(), duree = 2.5, libre = true, cp1 = cfg.boule_echelle })

            c:SonPos(S.explosion[math.random(#S.explosion)], ip)
            for _, e in ipairs(c:Cibles(ip, cfg.boule_rayon_degats)) do
                if c:Toucher(e, { degats = cfg.degats_fin, cle = "explosion", recul = cfg.recul, haut = cfg.haut, depuis = ip, reaction = "Smash_Back" }) then
                    c:Son(S.touche_forte, e)
                end
            end
            PoserZone(c, pSol)
            RappelerCrapauds(c)
            c:Apres(cfg.delai_destruction, function(cc) cc:Fin("boule ecrasee", true) end)
        end,
    })
    if not IsValid(proj) then c:Fin("creation impossible") return end
    c:Posseder(proj)
    c.projectile = proj
    c.fxBoule = c:Fx(FX_BOULE.vol, { ent = proj, cp1 = cfg.boule_echelle })
end

E.Definir(C, {
    nom = "Senpô : Bain d'huile bouillante",
    pcf = PCF,
    modeles = { "models/slayn/arkaia/arkaia_ermite_01/jiraiyaoilbombs/blob.mdl" },
    systemes = { FX.jet_huile, FX.fumee_crapaud, FX.fumee_invocation, FX.souffle_huile, FX.souffle_vent, FX.souffle_feu, FX.vague_debut, FX.vague, FX.vague_sol,
                 FX.vague_eau, FX.vague_fin, FX.zone_feu, FX.zone_touche, FX.decal_huile, FX.decal_lueur,
                 FX_BOULE.vol, FX_BOULE.impact },
    sons = sons,
    gel = true,
    duree_max = 8,
    commun = {

        anim_duree = 1.7333,
        t_son = 0.301, t_son_air = 0.420,
        t_huile = 0.609, t_huile_air = 0.603,
        t_feu = 0.623, t_vent = 0.625,
        t_vague = 0.767,
        t_action = 0.934, t_action_air = 0.933,
        t_mouvement = 1.099, t_mouvement_air = 1.098,
        t_gravite_air = 0.018,
        souffle_avance = 50 * U,
        souffle_crapaud_haut = 20 * U,
        souffle_crapaud_tangage = 30,

        avance_naissance = 500 * U,
        sonde_sol = 200 * U,
        delai_mouvement = 0.2,
        vitesse_sol = 700 * U, vitesse_air = 1800 * U,
        gravite = 980 * U,
        vie = 5, delai_destruction = 1,
        tic = 0.3,
        boite_demi_x = 500 * U, boite_demi_y = 500 * U, boite_demi_z = 150 * U, boite_haut = 150 * U,
        echelle_fin = 1.3,
        degats = 13, degats_fin = 100,

        recul = 0, haut = 0, emport = false,

        zone_ecart = 1100 * 0.7 * U,
        zone_sonde = 150 * U,
        zone_max = 30,

        zone_rayon = 290, zone_hauteur = 50 * U,
        zone_vie = 10, zone_fin = 1,
        zone_ralenti = 0.5,
        zone_degats = 5, zone_tic = 0.25,
        zone_son_fondu = 0.5,

        mode = "boule",
        boule_vitesse = 1200, boule_vie = 2, boule_rayon = 16, boule_cone = 10,
        boule_echelle = 1,
        boule_rayon_degats = 290,
        boule_proximite = 80,
    },

    niveaux = {

        [1] = { chakra = 60, recharge = 35, degats_fin = 70, zone_degats = 2 },
        [2] = { chakra = 64, recharge = 33, degats_fin = 77, zone_degats = 2 },
        [3] = { chakra = 68, recharge = 31, degats_fin = 84, zone_degats = 3 },
        [4] = { chakra = 71, recharge = 29, degats_fin = 91, zone_degats = 3 },
        [5] = { chakra = 75, recharge = 27, degats_fin = 98, zone_degats = 3 },
    },

    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local enLAir = not ply:IsOnGround()
        ctx:Anim(enLAir and ANIM_AIR or ANIM_SOL, false, 1)
        ctx:Verrouiller(enLAir and cfg.t_action_air or cfg.t_action)

        ctx:Crapauds(true, FX.fumee_invocation)
        ctx:Son(S.crapauds)
        ctx:CrapaudSeq("fukasaku", "souffle_vent", false, 1)
        ctx:CrapaudSeq("shima", "souffle_feu", false, 1)

        if enLAir then
            ctx:Apres(cfg.t_gravite_air, function(c) c.vitesse = Vector(0, 0, 0) end)
        end
        ctx:Apres(enLAir and cfg.t_son_air or cfg.t_son, function(c) c:Son(S.souffle) end)
        ctx:Apres(enLAir and cfg.t_huile_air or cfg.t_huile, function(c) Souffle(c, 1) end)
        ctx:Apres(cfg.t_feu, function(c) Souffle(c, 2) end)
        ctx:Apres(cfg.t_vent, function(c) Souffle(c, 3) end)
        ctx:Apres(cfg.t_vague, cfg.mode == "vague" and Naissance or LancerBoule)

        local tLibre = enLAir and cfg.t_mouvement_air or cfg.t_mouvement
        ctx:Apres(tLibre, function(c)
            c.vitesse = nil
            c:Geler(false)
            local fin = CurTime() + cfg.anim_duree - tLibre
            c:Repeter(0.05, function(cc)
                if not cc.animEnCours or CurTime() >= fin then return end
                if ply:KeyDown(IN_FORWARD) or ply:KeyDown(IN_BACK) or ply:KeyDown(IN_MOVELEFT) or ply:KeyDown(IN_MOVERIGHT) or ply:KeyDown(IN_JUMP) then
                    cc:StopAnim()
                end
            end)
        end)
    end,

    Nettoyer = function(ctx) RappelerCrapauds(ctx) end,
})

if CLIENT then

    local function BoucheLanceur(ply)
        local corps = (E.CorpsVisible and E.CorpsVisible(ply)) or ply
        for _, nom in ipairs({ "mouth", "eyes" }) do
            local id = corps:LookupAttachment(nom)
            if id and id > 0 then
                local a = corps:GetAttachment(id)
                if a then return nom == "eyes" and (a.Pos - Vector(0, 0, 3)) or a.Pos end
            end
        end
        return ply:EyePos() - Vector(0, 0, 3)
    end

    local function BoucheCrapaud(ply, qui)
        local m = E._CrapaudsModeles and E._CrapaudsModeles[ply]
        local cr = m and m[qui]
        if not IsValid(cr) or CurTime() - (cr.ArkErmVu or 0) > 0.5 then return end
        local id = cr:LookupAttachment("bouche")
        if id and id > 0 then
            local a = cr:GetAttachment(id)
            if a then return a.Pos, cr.ArkErmAng end
        end
    end

    net.Receive(NET, function()
        local op = net.ReadUInt(2)
        if op ~= 1 then return end
        local ply = net.ReadEntity()
        local quoi = net.ReadUInt(2)
        local avance, haut, tangage = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
        if not IsValid(ply) or ply:IsDormant() then return end
        local nom, pos, angCr
        if quoi == 1 then
            nom, pos = FX.souffle_huile, BoucheLanceur(ply)
        else
            nom = quoi == 2 and FX.souffle_feu or FX.souffle_vent
            pos, angCr = BoucheCrapaud(ply, quoi == 2 and "shima" or "fukasaku")
        end
        if not pos then return end

        local ang
        if angCr then

            ang = Angle(angCr.p - tangage, angCr.y, angCr.r)
            pos = pos + angCr:Forward() * avance + angCr:Up() * haut
        else

            ang = Angle(math.min(ply:EyeAngles().p, 0) - 7, ply:EyeAngles().y, 0)
            pos = pos + Angle(0, ang.y, 0):Forward() * avance + Vector(0, 0, haut)
        end
        if JETS_HUILE then

            if quoi ~= 1 then return end

            local bouche = (quoi == 1) and BoucheLanceur(ply) or (BoucheCrapaud(ply, quoi == 2 and "shima" or "fukasaku"))
            if not bouche then return end
            local cible = ply:EyePos() - Vector(0, 0, 6) + Angle(0, ply:EyeAngles().y, 0):Forward() * BOULE_DEPART
            local d = cible - bouche
            nom, pos, ang = FX.jet_huile, bouche, (d:LengthSqr() > 1 and d:Angle() or Angle(0, ply:EyeAngles().y, 0))
        end
        local p = CreateParticleSystemNoEntity(nom, pos, ang)
        if p and p:IsValid() then

            p:SetControlPoint(1, Vector(1, 0, 0))
            if E.SuiviCamera then E.SuiviCamera(p) end

            timer.Simple(JETS_HUILE and 0.25 or 1.5, function() if p:IsValid() then p:StopEmission() end end)
        end
    end)
end

