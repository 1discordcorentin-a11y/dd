-- oink.industries
-- lua source: addons/ark_ermite_limace/lua/ark_ermite/techniques/summonslug.lua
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
local C = "summonslug"
local PCF = "arkaia_ermite_summonslug"
local U = 0.525
local MODELE = "models/slayn/arkaia/arkaia_ermite_01/summonslug/katsuyu.mdl"

local FX = {
    fumee     = PCF .. "_summoning_a",
    boucle    = PCF .. "_loop",
    soin      = PCF .. "_slug_buff",
    affaibli  = PCF .. "_debuff_a",
}

FX.fumee = "arkaia_invocation_fumee"
game.AddParticles("particles/arkaia_invocation_fumee.pcf")

local CERCLE = "arkaia_invocation_cercle"
game.AddParticles("particles/arkaia_invocation_cercle.pcf")
local COUPS = { "coup_1.wav", "coup_2.wav", "coup_3.wav", "coup_4.wav", "coup_5.wav" }
local APPEAR = { "summonslug_appear_1.wav", "summonslug_appear_2.wav" }
local RUSTLING = { "katsuyu_rustling_1.wav", "katsuyu_rustling_2.wav", "katsuyu_rustling_3.wav" }
local sons = { "invocation.wav", "coup_final.wav", "medicalninjutsu_hit.wav", "common_influence_debuff_short.wav" }
for _, l in ipairs({ COUPS, APPEAR, RUSTLING }) do for _, s in ipairs(l) do sons[#sons + 1] = s end end

E.LIMACE_FX = E.LIMACE_FX or {}
E.LIMACE_FX[C .. "_soin"] = { systeme = FX.soin, haut = 38, boucle = false, os = { 24 } }
E.LIMACE_FX[C .. "_affaibli"] = { systeme = FX.affaibli, haut = 40, boucle = true }

-- DEUX .WAV PORTENT DES MARQUEURS DE BOUCLE (cue + smpl) : summonslug_appear_2 et
-- common_influence_debuff_short. Lances en EmitSound ponctuel, ils tournaient sans fin, sur la
-- limace ou sur le joueur touche (25/10/2026, « un son reste en boucle »). On les coupe a la fin
-- de leur lecture normale (4,59 s et 3,12 s).
local COUPER_APRES = { ["summonslug_appear_2.wav"] = 4.7, ["common_influence_debuff_short.wav"] = 3.2 }

local function SonEnt(ent, f, niveau)
    if not IsValid(ent) then return end
    local chemin = E.CheminSon(C, f)
    ent:EmitSound(chemin, niveau or 80, 100, 1, CHAN_AUTO)
    hook.Run(E.PREFIXE .. "_Son", ent, chemin, "jouer")
    local d = COUPER_APRES[f]
    if d then
        timer.Simple(d, function() if IsValid(ent) then ent:StopSound(chemin) end end)
    end
end
local function SonPos(pos, f)
    local chemin = E.CheminSon(C, f)
    sound.Play(chemin, pos, 85, 100, 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

E.Definir(C, {
    nom = "Invocation : Limace",
    pcf = PCF,
    systemes = { CERCLE, FX.fumee, FX.boucle, FX.soin, FX.affaibli },
    sons = sons,
    modeles = { MODELE },
    au_sol = true,
    duree_max = 3,
    commun = {
        anim = "arkaia_m_ni_atk_ninjutsu_summoning", anim_duree = 1.4,
        t_apparition = 0.7,
        avant = 300 * U, hauteur = 80 * U,
        -- Katsuyu se pose sur le cote du lanceur, jamais devant lui
        cote = 80, cote_avant = 30, ralenti_lanceur = 0.7,
        arrivee_rayon = 400 * U, arrivee_haut = 200 * U,
        arrivee_degats = 90, arrivee_silence = 1.5,
        pv = 300, vie = 40,
        rayon = 400 * U, hauteur_zone = 400 * U, periode = 0.5,
        soin = 160,
        affaibli_duree = 10, attaque_mult = 0.5, defense_mult = 0.5,
        t_rustling = { 1.061, 4.415, 8.687 },
        duree_fx_soin = 1.5,
        fumee_echelle = 1.15,
        -- ZONE DE SOIN EN TICK (26/10, Slayn) : un allie dans la zone est soigne toutes les `tic`
        -- secondes tant que Katsuyu est la, de `part_tic` x `soin` a chaque fois.
        tic = 1, part_tic = 0.15,
    },

    niveaux = {
        [1] = { chakra = 90, recharge = 50, vie = 12, soin = 200, arrivee_degats = 0, ennemis = false },
    },

    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        ctx:Anim(cfg.anim, false, 1)
        ctx:Verrouiller(cfg.anim_duree)
        ctx:Ralentir(cfg.ralenti_lanceur, cfg.anim_duree)

        -- le point est choisi une fois, au cercle : le lanceur marche pendant le geste, Katsuyu sort
        -- la ou le cercle est apparu
        local function Point(c)
            if c.sol then return c.sol end
            c.sol = E.PlaceCote(ply, cfg.cote, cfg.cote_avant, 16)
            if not c.sol then
                local av = E.AvantPlat(ply)
                local d0 = ply:GetPos() + av * cfg.avant + Vector(0, 0, cfg.hauteur + 40)
                local t0 = util.TraceLine({ start = d0, endpos = d0 - Vector(0, 0, 400), filter = ply, mask = MASK_SOLID_BRUSHONLY })
                c.sol = t0.Hit and t0.HitPos or (ply:GetPos() + av * cfg.avant)
            end
            return c.sol
        end

        ctx:Apres(math.max(cfg.t_apparition - 0.43, 0), function(c)
            c:Fx(CERCLE, { pos = Point(c), duree = 1.0, libre = true, cp1 = cfg.fumee_echelle })
        end)

        ctx:Apres(cfg.t_apparition, function(c)
            local sol = Point(c)

            E.FxLibre(FX.fumee, sol, angle_zero, 2, cfg.fumee_echelle)
            SonPos(sol, "invocation.wav")

            local k = ents.Create("ark_ermite_katsuyu")
            if not IsValid(k) then return end
            k:SetPos(sol)
            k:SetAngles(Angle(0, ply:EyeAngles().y, 0))
            -- le scan tombe juste sur chaque tic de soin (une fraction entiere de `tic`, au plus `periode`)
            local tic = math.max(cfg.tic or 1, 0.2)
            local periode = tic / math.ceil(tic / math.max(cfg.periode or 0.5, 0.1))
            k.Cfg = { pv = cfg.pv, vie = cfg.vie, rayon = cfg.rayon, hauteur = cfg.hauteur_zone, periode = periode, t_rustling = cfg.t_rustling,
                      ennemis = cfg.ennemis }
            k.Lanceur = ply
            k.Jid = c.jid
            k:SetOwner(ply)
            k:Spawn()
            k:Activate()
            -- la barre de duree suit la vie de Katsuyu (le geste du lanceur, lui, finit a 1,4 s) ;
            -- elle est retiree par ENT:OnRemove, quelle que soit la facon dont Katsuyu disparait
            if ARK_StartDuration then ARK_StartDuration(ply, c.jid, c.nom or C, cfg.vie, Color(120, 200, 90)) end
            SonEnt(k, APPEAR[math.random(#APPEAR)])

            local idFx = 65000 + k:EntIndex() % 500
            k.IdFx = idFx
            timer.Simple(0.05, function()
                if not IsValid(k) then return end
                local rf = RecipientFilter() rf:AddPVS(k:GetPos())
                net.Start(E.NET_FX)
                    net.WriteUInt(1, 2) net.WriteUInt(idFx, 16) net.WriteString(FX.boucle)
                    net.WriteUInt(k:EntIndex(), 16) net.WriteString("") net.WriteVector(vector_origin) net.WriteAngle(angle_zero)
                    net.WriteFloat(1) net.WriteFloat(0)
                net.Send(rf)
            end)

            local centre = sol + Vector(0, 0, cfg.arrivee_haut * 0.5)
            for _, e in ipairs((cfg.arrivee_degats or 0) > 0 and c:Cibles(centre, cfg.arrivee_rayon, function(x) return not E.LimaceAllie(ply, x) end) or {}) do
                if c:Toucher(e, { degats = cfg.arrivee_degats, cle = "arrivee", recul = 0, haut = 0, depuis = sol }) then
                    local mort = e:IsPlayer() and not e:Alive()
                    SonEnt(e, mort and "coup_final.wav" or COUPS[math.random(#COUPS)])
                    if e:IsPlayer() and cfg.arrivee_silence > 0 and ARK_CC and ARK_CC.Add then ARK_CC.Add(e, "silence", c.jid, cfg.arrivee_silence, ply) end
                end
            end

            k.SurRustling = function(ent) SonEnt(ent, RUSTLING[math.random(#RUSTLING)], 70) end
            -- L'entite retient chaque allie deja soigne (ent.Vus) : on le libere au bout d'un tic,
            -- et son scan suivant le soigne a nouveau s'il est encore dans la zone.
            k.Soignes = {}
            k.SurAllie = function(ent, e)
                local premier = not ent.Soignes[e]
                ent.Soignes[e] = true
                E.LimaceRetirerMalus(e)
                E.LimaceSoin(e, math.max(1, math.floor((cfg.soin or 0) * (cfg.part_tic or 1) + 0.5)), ply)
                E.LimaceFxCible(e, C .. "_soin", cfg.duree_fx_soin)
                if premier then SonEnt(e, "medicalninjutsu_hit.wav", 75) end
                timer.Simple(math.max(tic - 0.1, 0.1), function()
                    if IsValid(ent) and ent.Vus then ent.Vus[e] = nil end
                end)
            end
            k.SurEnnemi = function(ent, e)
                E.LimaceBuff(e, C .. "_affaibli", {
                    duree = cfg.affaibli_duree, attaque_mult = cfg.attaque_mult, defense_mult = cfg.defense_mult,
                    fx = C .. "_affaibli", malus = true, code = C, source = ply,
                })
                SonEnt(e, "common_influence_debuff_short.wav", 75)
            end
            k.SurFin = function(ent, motif)
                E.FxLibre(FX.fumee, ent:GetPos(), angle_zero, 2, cfg.fumee_echelle)
                SonPos(ent:GetPos(), "invocation.wav")
                ent:Remove()
            end
        end)

        ctx:Apres(cfg.anim_duree, function(c) c:Fin("fin de l'anim", true) end)
    end,
})

E.LIMACE_FX[C .. "_soin"].rdl = E.RDL_Aura and E.RDL_Aura(Vector(0.19, 1.0, 0.65), Vector(0.16, 1.0, 0.54))
if E.LIMACE_FX[C .. "_soin"].rdl then
    local r = E.LIMACE_FX[C .. "_soin"].rdl
    r.rim.boost, r.bruit.alpha, r.lueur.intensite, r.lueur.coque = 2.6, 0.12, 1.0, 0.45
end

