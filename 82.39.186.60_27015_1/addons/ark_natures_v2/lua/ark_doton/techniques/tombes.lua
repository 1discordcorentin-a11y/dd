-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/techniques/tombes.lua
-- Doton : Motte de terre - le jeu, Jirobo eveille (5jrb), Earth Style: Sphere of Graves. Kit Doton, rang B, PROTOTYPE LOCAL (rien n'est pousse).
-- Atlas : « Une masse de terre frappe la zone visee. »
-- Regles (user, Core 06/11) : mudras a la place de l'attente (serpent, dragon, cheval, chevre = Doton_05, 4 signes) puis anim Storm 5jrbawsskl1_s, corps Arkaia garde, aucune transformation, aura bleue d'eveil retiree ;
-- maillage Storm + texture de pierre de la reference ; projectile du XML avec guidage et rayon d'origine ; zone a l'impact, une touche par cible et par cast ; pierres au sol, aucune suspendue.
-- Deroule d'origine : bloc au point attach_fire00 de l'Anm a partir de l'image 19, lance a l'image 43 ; vol ; impact : rock_end00 + rock_hitworld01_gd00. Audit de provenance : D:\ss_doton\_travail\AUDIT_COPIE_B.md.
-- AJOUT (decision de Core, 06/11, demande de l'user) : sortie du sol derriere le lanceur, images 6 a 19 : ni les donnees ni le clip ne la montrent.
-- MANQUANT : eclats rock_ge_w00 cites par aucun XML : places selon le clip (outils\construire_tombes.py). Retires : debris rock02 et stn03 en l'air, grains part09b, anneau ring00, deformation nor_dst03 (regle « pierres au sol »). Secousse de camera du XML : amplitudes moteur, valeurs a l'oeil.
-- *** PROVISOIRE *** : degats, zone (grille B), chakra, recharge, niveaux. Sans recul.

local E = ARK_DOTON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PCF = "arkaia_doton_tombes_fx"
local IMG_SORTIE, IMG_LANCER, IMG_GESTE = E.TOMBES.img_sortie, E.TOMBES.img_lancer, 45
local K = E.TOMBES.accel                 -- demande de l'user, 07/11 : tout le geste et le bloc plus vite ; les signes gardent 0,2 s
local RETARD_GESTE = 0.12 / K
local PORTEE_VISE = 1800                 -- 08/12 : portee max du point vise (au-dela, la vitesse bornee n y arrive plus a plat)
local SEQ_SIGNES = { serpent = "arkaia_doton_tombes_s_serpent", dragon = "arkaia_doton_tombes_s_dragon", cheval = "arkaia_doton_tombes_s_cheval", chevre = "arkaia_doton_tombes_s_chevre" }

-- Phase des signes propre au rang B (meme recette que le rang C ; sv_mudras.lua et pilon.lua ne sont pas modifies) : signes dans le modele du geste, pas de pose de reference au depart
if SERVER and not E._MudrasJouerB then
    E._MudrasJouerB = E.Mudras.Jouer
    local CLE = E.PREFIXE .. "_Mudra"
    local function Bloque(ply)
        if not ply:Alive() or ply:GetNWBool("Ark_KO", false) then return true end
        if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "jutsu") then return true end
        return ply:InVehicle() or ply:GetMoveType() == MOVETYPE_NOCLIP
    end
    E.Mudras.Jouer = function(ply, code, niveau, gratuit, signes)
        if code ~= "tombes" then return E._MudrasJouerB(ply, code, niveau, gratuit, signes) end
        -- 06/12 soir : sans corps proxy, ses poses de signes (*_s_<signe>) ne se voient plus : mudras V1 du kit (sv_mudras.lua)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.ProxyActifs and not ARK_MUDRAS_NV2.ProxyActifs() then return E._MudrasJouerB(ply, code, niveau, gratuit, signes) end
        local M = E.Mudras
        local st = {}
        ply[CLE] = st
        local function Valide()
            if not IsValid(ply) or ply[CLE] ~= st then return false end
            if Bloque(ply) then M.Annuler(ply) return false end
            return true
        end
        for i, signe in ipairs(signes) do
            timer.Simple(i * M.PAS, function()
                if not Valide() then return end
                st.seq = SEQ_SIGNES[signe]
                E.EtatAnim(ply, { seq = st.seq, t0 = CurTime(), vitesse = 1, boucle = true, fin = M.FONDU, fout = M.SORTIE, haut = false })
            end)
            timer.Simple(i * M.PAS + M.FONDU, function()
                if not Valide() then return end
                ply:EmitSound(M.SON_SIGNE, 80, 100, M.VOL_SIGNE, CHAN_AUTO)
                hook.Run(E.PREFIXE .. "_Son", ply, M.SON_SIGNE, "jouer")
            end)
        end
        timer.Simple((#signes + 1) * M.PAS, function()
            if not Valide() then return end
            ply[CLE] = nil
            ply:EmitSound(M.SON_REUSSI, 80, 100, 1, CHAN_AUTO)
            hook.Run(E.PREFIXE .. "_Son", ply, M.SON_REUSSI, "jouer")
            local ok = E.Lancer(ply, code, niveau, gratuit, true)    -- le geste enchaine sur la pose du dernier signe
            if not ok then E.EtatAnim(ply, nil, M.SORTIE) end
        end)
        return true
    end
end
local FX = { zk_hit = PCF .. "_zk_hit", touche = PCF .. "_touche", naissance = PCF .. "_naissance", chute = PCF .. "_chute", vol = PCF .. "_vol", impact = PCF .. "_impact", sol = PCF .. "_sol" }
-- 27/11 RETOUCHES DISCRETES (ark_doton/cl_retouches.lua, interrupteur ark_doton_retouches, defini dans garde.lua ; 0 = rendu valide exact) :
-- les sous-systemes valides gardes sont lances seuls ; poussieres et debris du PCF remplaces (poussiere dense et nette, roches du D qui
-- culbutent et retombent a l'ecart de la victime, terre fendue).
local RT_NAISSANCE, RT_IMPACT = {}, {}
for _, n in ipairs({ "pp_fissure", "pp_couronne", "pp_trou", "pp_s_eclat0", "pp_s_eclat1", "pp_s_eclat2", "pp_s_eclat3", "pp_s_eclat4",
                     "pp_s_dalle0", "pp_s_dalle1", "pp_s_dalle2", "pp_s_dalle3", "pp_s_dalle4" }) do RT_NAISSANCE[#RT_NAISSANCE + 1] = PCF .. "_" .. n end
for _, n in ipairs({ "pp_onde3", "pp_onde2", "pp_onde1", "pp_onde0", "pp_onde_sol2", "pp_onde_sol1", "pp_onde_sol0", "pp_cratere", "impact" }) do RT_IMPACT[#RT_IMPACT + 1] = PCF .. "_" .. n end
local RT_SOL_ANNEAU = PCF .. "_e_anneau_g0"
local function RTA() return E.RT_Actif and E.RT_Actif() or false end
local SYST = { FX.zk_hit, FX.touche, FX.naissance, FX.chute, FX.vol, FX.impact, FX.sol, RT_SOL_ANNEAU }
for _, n in ipairs(RT_NAISSANCE) do SYST[#SYST + 1] = n end
for _, n in ipairs(RT_IMPACT) do SYST[#SYST + 1] = n end

local SONS = {}
for _, s in ipairs(E.TOMBES.sons) do SONS[#SONS + 1] = s.son end
for _, s in ipairs(E.TOMBES.son_vol) do SONS[#SONS + 1] = s end
for _, s in ipairs(E.TOMBES.sons_impact) do SONS[#SONS + 1] = s end
for _, s in ipairs(E.TOMBES.son_touche) do SONS[#SONS + 1] = s end

ARK_DOTON_RANGS = ARK_DOTON_RANGS or {}
ARK_DOTON_RANGS["tombes"] = {
    name = "Doton : Motte de terre", kit = "doton", rank = "B", prereq_grade = "kakunin", max_level = 5, skill_point_cost = 1, category = "Doton",
    provisoire = true,                                   -- PROVISOIRE : grille B des autres kits
    puissance = { degats = 200, zone = 300, duree = 3.0 },
    levels = {
        [1] = { chakra_cost = 90, cooldown = 50, chakra = 90, recharge = 50, degats = 200 },
        [2] = { chakra_cost = 95, cooldown = 48, chakra = 95, recharge = 48, degats = 215 },
        [3] = { chakra_cost = 100, cooldown = 45, chakra = 100, recharge = 45, degats = 230 },
        [4] = { chakra_cost = 105, cooldown = 43, chakra = 105, recharge = 43, degats = 245 },
        [5] = { chakra_cost = 110, cooldown = 40, chakra = 110, recharge = 40, degats = 260 },
    },
}

local function SolSous(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 48), endpos = pos - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit and not tr.StartSolid then return tr.HitPos end
    return pos
end

local function JouerSon(cc, nom, pos, hauteur, vol)
    local chemin = E.CheminSon("tombes", nom)
    SonNV2("doton/tombes", chemin, pos, 85, hauteur or 100, vol or 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

E.Definir("tombes", {
    nom = "Doton : Motte de terre",
    pcf = PCF,
    systemes = SYST,
    sons = SONS,
    modeles = { E.TOMBES.mdl, "models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_tombes.mdl" },
    mudras = { "serpent", "dragon", "cheval", "chevre" },   -- SetMudras du Doton_05 de la reference
    gel = false,
    au_sol = true,
    duree_max = 6,
    commun = { chakra = 90, recharge = 50, degats = 200, zone = 300, echelle = 1 },    -- PROVISOIRE
    niveaux = {                                          -- PROVISOIRE : grille B des autres kits
        [1] = { degats = 200 }, [2] = { degats = 215, chakra = 95, recharge = 48 }, [3] = { degats = 230, chakra = 100, recharge = 45 },
        [4] = { degats = 245, chakra = 105, recharge = 43 }, [5] = { degats = 260, chakra = 110, recharge = 40 },
    },

    Lancer = function(c)
        local ply = c.ply
        c.t_cast = CurTime()
        c:Geler(true)
        -- le geste part 0,12 s apres le debut du cast : au clip les bras s'ecartent au lancer (image 43), ils etaient 0,13 a 0,26 s en avance (QA). Le bloc garde son horloge
        c:Apres(RETARD_GESTE, function(cc) cc:Anim("arkaia_doton_tombes_jet", false, K, { fin = 0.02, fout = 0.25, sans_sons = true }) end)
        local yaw = ply:EyeAngles().y
        local o = ply:GetPos()
        if not ply:IsOnGround() then o = SolSous(o) end      -- 08/12 : lance en l'air, le bloc sort du sol
        -- 08/12 (Toshi : « que la motte aille s'ecraser la ou on regarde, comme les autres ») : point vise a la fin des signes,
        -- PORTEE_VISE au plus ; le bloc part vers lui et sa vitesse est reglee pour y retomber (ark_doton_tombe.lua)
        local vise = ARK_PointVise and ARK_PointVise(ply, PORTEE_VISE)
        if vise then
            local h = Vector(vise.x - o.x, vise.y - o.y, 0)
            if h:LengthSqr() > 1 then yaw = h:Angle().y end
        end
        local rep = Angle(0, yaw, 0)
        for _, s in ipairs(E.TOMBES.sons) do
            c:Apres(s.naissance and 0 or (math.max(s.t / K, 0.01) + RETARD_GESTE), function(cc) JouerSon(cc, s.son, ply:GetPos(), s.hauteur, s.vol) end)
        end
        -- QA v16, bloquant : le sol reagit 0,02 s avant le bloc : la naissance part 0,09 s plus tot, le bloc ne bouge pas : contact inchange
        c:Apres(math.max(IMG_SORTIE / 30 / K - 0.09, 0), function(cc)
            local p_ = SolSous(LocalToWorld(E.TOMBES.sortie, angle_zero, o, rep) + Vector(0, 0, 150))
            if RTA() then
                for _, n in ipairs(RT_NAISSANCE) do cc:Fx(n, { pos = p_, ang = angle_zero, cp1 = 1, duree = 2.0, libre = true }) end
                cc:Fx("arkaia_doton_rt_sortie_b", { pos = p_, ang = rep, cp1 = 1, duree = 2.0, libre = true })
            else
                cc:Fx(FX.naissance, { pos = p_, ang = angle_zero, cp1 = 1, duree = 2.0, libre = true })
            end
            util.ScreenShake(p_, 5, 24, 0.7, 1400)   -- XML : CameraQuake 5/5, 30 images, en vol ; QA v19, plan valide par l'user : secousse legere a la sortie : ecart
        end)
        c:Apres(IMG_SORTIE / 30 / K, function(cc)
            local depart = LocalToWorld(E.TOMBES.suivi[#E.TOMBES.suivi], angle_zero, o, rep)
            local sortie = LocalToWorld(E.TOMBES.sortie, angle_zero, o, rep)
            local montee = (IMG_LANCER - IMG_SORTIE) / 30 / K
            -- guidage du XML : cible la plus proche dans l'angle de vue (30 degres), au depart du bloc. Unite d'Inductivity non lue : 0,3 degre par image, hypothese
            local cible, meilleure = nil, math.huge
            local avant = rep:Forward()
            for _, e in ipairs(cc:Cibles(depart, 2000)) do
                local v = e:WorldSpaceCenter() - depart
                local dist = v:Length()
                if dist < meilleure and avant:Dot(v:GetNormalized()) >= math.cos(math.rad(E.TOMBES.vue_deg)) then cible, meilleure = e, dist end
            end
            local bloc = E.Tombe({
                origine = o, avant = montee, yaw = yaw, lanceur = ply, cible = cible, vise = vise,
                Cibles = function(p, r) return cc:Cibles(p, r) end,
                SurImpact = function(_, p, parCible) cc.def.Impact(cc, p, parCible) end,
            })
            if not IsValid(bloc) then cc:Geler(false) cc:Fin("fin", true) return end
            cc:Posseder(bloc)
            local sol_sortie = SolSous(sortie + Vector(0, 0, 150))
            cc:Fx(FX.chute, { pos = sol_sortie, ang = angle_zero, cp1 = 1, duree = 1.5, libre = true })
            cc:Apres(montee, function(c2)
                if not IsValid(bloc) then return end
                c2:Fx(FX.vol, { ent = bloc, cp1 = 1, boucle = true, libre = true })
            end)
            for i = 0, 0 do      -- XML : un son toutes les 10 images ; QA v19 : les suivants culminent apres le contact, l'impact n'a aucune attaque : ecart, PROVISOIRE
                cc:Apres(montee + i * 10 / 30 / K, function(c2) if IsValid(bloc) then JouerSon(c2, E.TOMBES.son_vol[1], bloc:GetPos(), nil, 0.2) end end)      -- QA v20 : culmine apres le contact ; meme gain dans montage_doton.py
            end
        end)
        c:Apres(IMG_GESTE / 30 / K + RETARD_GESTE, function(cc) cc:Geler(false) end)
    end,

    -- XML rock_e_blt00 : touche d'un personnage = rock_end00 + 1efc_e_hits01 ; monde = rock_end00 + rock_e_hitworld00 (poussiere au sol, anneau)
    Impact = function(c, p, parCible)
        local sol = SolSous(p)
        if RTA() then
            for _, n in ipairs(RT_IMPACT) do c:Fx(n, { pos = sol, ang = angle_zero, cp1 = 1, duree = 4.0, libre = true }) end
            if not parCible then c:Fx(RT_SOL_ANNEAU, { pos = sol, ang = angle_zero, cp1 = 1, duree = 3.0, libre = true }) end
            c:Fx("arkaia_doton_rt_impact_b", { pos = sol, ang = Angle(0, c.ply:EyeAngles().y, 0), cp1 = parCible and 2 or 1, duree = 4.0, libre = true })
        else
        c:Fx(FX.zk_hit, { pos = sol, ang = angle_zero, cp1 = 1, duree = 4.0, libre = true })      -- hit de la reference, Size 0,2 : particules visibles (retours de l'user, 07/11) ; QA v16 : porte aussi FX.impact, une seule racine
        if not parCible then c:Fx(FX.sol, { pos = sol, ang = angle_zero, cp1 = 1, duree = 3.0, libre = true }) end
        end
        for _, nom in ipairs(E.TOMBES.sons_impact) do JouerSon(c, nom, sol) end
        -- QA v20 : hit_ground_02 monte en 0,17 s, +3 dB au contact : attaque du son d'impact du rang S, 0,05 s ; ecart : son du rang S, PROVISOIRE, jamais ecoute
        local S_CHOC = "slayn/arkaia/arkaia_doton/firmament/play_ninjutsu_planetarydevastation_exp.wav"
        for _ = 1, 2 do      -- QA v24 : +3 dB seulement au contact : double ; ecart, PROVISOIRE
            SonNV2("doton/tombes", S_CHOC, sol, 85, 100, 1)
            hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), S_CHOC, "jouer")
        end
        util.ScreenShake(sol, 16, 32, 0.8, 1800)         -- XML : CameraQuake 50, 20 images ; retours de l user, 2e serie : secousse plus forte, ecart
        for _, e in ipairs(c:Cibles(sol + Vector(0, 0, 40), c.cfg.zone)) do
            if c:Toucher(e, { degats = c.cfg.degats, cle = "tombes" }) then
                c:Fx(FX.touche, { pos = e:WorldSpaceCenter(), ang = angle_zero, cp1 = 1, duree = 1.0, libre = true })
                if E.TOMBES.son_touche[1] then JouerSon(c, E.TOMBES.son_touche[1], e:GetPos()) end   -- MANQUANT : S_dmgEff_P absent des sons extraits
                E.Reaction(c, e, "chute")
                -- Clip : a terre ~0,1 s apres l'impact ; l'anim du moteur (dwn0, 1,57 s, chute lente) y arrive ~1 s apres. Meme sequence, debut saute, propre au rang B : sv_moteur.lua n'est pas modifie.
                local ea = e[E.PREFIXE .. "_Etat"]
                if ea and ea.anim and string.find(tostring(ea.anim.seq), "dwn0", 1, true) then
                    -- QA v4 : a terre en 0,84 s, clip ~0,2 s : recette du rang A : chute entiere et rapide, tenue, releve ; PHASE / VITE + 0,02, x VITE sous la longueur de dwn0 (1,57 s)
                    local seq, P_ = ea.anim.seq, E.PREFIXE
                    local VITE, PHASE, GEL, TENUE = 2.2, 1.5, 0.01, 1.9      -- PROVISOIRE : duree au sol
                    local PHASE0 = 0.55      -- QA v8 : debout 0,2 s apres le contact sinon
                    E.EtatAnim(e, { seq = seq, t0 = CurTime() - PHASE0 / VITE, vitesse = VITE, boucle = false, fin = 0.07, fout = 0, haut = false })      -- QA v5 : debut debout de dwn0 saute, chute des le contact
                    local jeton = (e[P_ .. "_ReacJeton"] or 0) + 1
                    e[P_ .. "_ReacJeton"] = jeton           -- annule la releve prevue par E.Reaction
                    e[P_ .. "_ReacFin"] = CurTime() + TENUE + 1.0
                    E.Immobiliser(e, TENUE + 1.0)
                    timer.Simple((PHASE - PHASE0) / VITE, function()      -- meme bug que le rang S, QA v10 : gel apres la fin de dwn0 sinon
                        if IsValid(e) and e:Alive() and e[P_ .. "_ReacJeton"] == jeton then
                            E.EtatAnim(e, { seq = seq, t0 = CurTime() - PHASE / GEL, vitesse = GEL, boucle = false, fin = 0, fout = 0, haut = false })
                        end
                    end)
                    timer.Simple(TENUE, function()
                        if IsValid(e) and e:Alive() and e[P_ .. "_ReacJeton"] == jeton then
                            E.EtatAnim(e, { seq = (string.gsub(seq, "dwn0", "dxn0")), t0 = CurTime(), vitesse = 0.5333, boucle = false, fin = 0.3, fout = 0.3, haut = false })
                        end
                    end)
                    timer.Simple(TENUE + 1.0, function()
                        if not IsValid(e) then return end
                        e[P_ .. "_ReacFin"] = nil
                        if e[P_ .. "_ReacJeton"] == jeton then E.EtatAnim(e, nil, 0.3) end
                    end)
                end
            end
        end
        -- cible proche : le bloc touche avant la fin du geste, qui va a son terme
        local reste = IMG_GESTE / 30 / K + RETARD_GESTE - (CurTime() - c.t_cast)
        c:Apres(math.max(reste, 0.05), function(cc) cc:Geler(false) cc:Fin("fin", true) end)
    end,
})

