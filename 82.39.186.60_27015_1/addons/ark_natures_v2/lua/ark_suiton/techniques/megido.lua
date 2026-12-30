-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_suiton/techniques/megido.lua
-- Suiton : MEGIDO, rang S - kit Suiton, PROTOTYPE LOCAL s4 (23/11/2026). Rendu : entities/ark_suiton_megido.lua (DA pc8).
-- s4, a partir de s3c. Toshi (mots exacts) : « ce qui est à retoucher, c'est au début de la technique, comment ça se forme. … faut
-- directement que les boules se forment automatiquement au-dessus. … plein de partout. Que ça soit un peu plus spectaculaire, avec un peu plus
-- de puissance sur les tirs, que ça en envoie plein d'un coup … ça en envoie de partout sans s'arrêter. Faut pas que ce soit des salves, mais
-- … mitraillette. … et que ce soit vraiment grand la zone. … Améliorer aussi les bruits. »  (s3c : _sauvegardes_s4\megido.lua.avant_s4)
-- GAMEPLAY *** PROVISOIRE *** (D:\ss_suiton\MANQUANT_SUITON_S.md, section s4) :
--   - zone = point VISE au sol (portee 3 600 u), rayon 1 700 u ; cibles presentes a 1,45 s (30 au plus) ; pas d'auto-lock global ;
--   - mitraillette 1,8 -> 5,4 s : 4 traits par cible (60 degats chacun, sans recul : la cible tressaute puis s'effondre) + 260 traits qui
--     criblent le sol (aucun degat) ; un plafond au-dessus de la sphere coupe le trait (pas de degats) ;
--   - chakra 160, recharge 120 s (grille S) ; 6 signes ; lanceur fige jusqu'au debut du tir.
-- SONS (vraies prises du projet, verifiees a l'ecoute earshot : realness 0.93-0.99, voir MANQUANT) : formation = bulles + pluie de gouttes ;
-- tirs = sifflements d'eau sous pression (2 prises, rafale continue) ; impacts = claquements d'eau (3 prises) ; grondement = eau qui deferle.

local E = ARK_SUITON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PORTEE = 3600
local Z = Vector(0, 0, 1)
local S_BULLES, S_PLUIE, S_GROND = "m_formation_bulles.wav", "m_formation_pluie.wav", "m_grondement.wav"
-- s5 (coordinateur : « tirs distincts », plus de tapis de pluie) : tirs = 5 coupes SECHES (0,25 s, attaque nette) de 2 prises, a 3 hauteurs ;
-- impacts = 2 claquements secs (0,3 s) ; fond de rafale plus bas (-8 dB) ; cadence irreguliere, plus espacee (avant : s4 _sauvegardes_s5)
local S_TIRS = { "m_tir_a.wav", "m_tir_b.wav", "m_tir_c.wav", "m_tir_d.wav", "m_tir_e.wav" }
local S_IMPACTS = { "m_clac_b.wav", "m_clac_c.wav" }
local S_FOND = "m_fond_rafale.wav"
-- s6 (« tirent à balle … vraiment beaucoup ») : fond de MITRAILLE = memes coupes a -14 dB (« loin »), tres denses (~25/s), sous les tirs
-- proches distincts (8-12/s) et les claquements (4-6/s)
local S_LOIN = { "m_tir_a_loin.wav", "m_tir_b_loin.wav", "m_tir_c_loin.wav", "m_tir_d_loin.wav", "m_tir_e_loin.wav" }

ARK_SUITON_RANGS = ARK_SUITON_RANGS or {}
ARK_SUITON_RANGS["megido"] = {
    name = "Suiton : Megido", kit = "suiton", rank = "S", prereq_grade = "jonin", max_level = 5, skill_point_cost = 1,
    category = "Suiton", provisoire = true,
    puissance = { degats = 240, zone = 1700, portee = PORTEE, cibles = 30 },
    levels = {
        [1] = { chakra_cost = 160, cooldown = 120, chakra = 160, recharge = 120, degats = 240 },
        [2] = { chakra_cost = 167, cooldown = 115, chakra = 167, recharge = 115, degats = 256 },
        [3] = { chakra_cost = 175, cooldown = 110, chakra = 175, recharge = 110, degats = 272 },
        [4] = { chakra_cost = 182, cooldown = 105, chakra = 182, recharge = 105, degats = 288 },
        [5] = { chakra_cost = 190, cooldown = 100, chakra = 190, recharge = 100, degats = 304 },
    },
}

if SERVER then
    for _, f in ipairs({ S_BULLES, S_PLUIE, S_FOND, S_TIRS[1], S_TIRS[2], S_TIRS[3], S_TIRS[4], S_TIRS[5], S_IMPACTS[1], S_IMPACTS[2],
                         S_LOIN[1], S_LOIN[2], S_LOIN[3], S_LOIN[4], S_LOIN[5] }) do
        util.PrecacheSound(E.CheminSon("megido", f))
    end
end

local function JouerSon(f, pos, vol, niveau, hauteur)
    local chemin = E.CheminSon("megido", f)
    SonNV2("suiton/megido", chemin, pos, niveau or 85, hauteur or 100, vol or 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

local function Geste(ply)
    -- 06/12 soir (Mudras V2) : geste de reference sur le vrai modele (bras leves puis rabattus vers le sol), sinon le geste d'avant
    local MN = ARK_MUDRAS_NV2
    local w = MN and MN.GesteWos and MN.GesteWos(ply, "d41nj2")
    if w then return w end
    local nom
    for _, act in ipairs({ ACT_GMOD_GESTURE_ITEM_THROW, ACT_SIGNAL_FORWARD, ACT_HL2MP_GESTURE_RANGE_ATTACK_GRENADE }) do
        local sid = act and ply:SelectWeightedSequence(act)
        if sid and sid >= 0 then nom = ply:GetSequenceName(sid) break end
    end
    if not nom then return nil end
    net.Start(E.NET_ANIM)
        net.WriteEntity(ply)
        net.WriteString(nom)
        net.WriteBool(false)
        net.WriteFloat(1)
    net.SendPVS(ply:GetPos())
    return nom
end

E.Definir("megido", {
    nom = "Suiton : Megido",
    systemes = {},
    sons = {},
    modeles = { "models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_garde.mdl" },
    mudras = { "chien", "dragon", "rat", "cheval", "lievre", "tigre" },     -- PROVISOIRE : 6 signes (rang S)
    gel = true,
    duree_max = 8.5,
    commun = { chakra = 160, recharge = 120, degats = 60 },                  -- PROVISOIRE : par trait (4 par cible)
    niveaux = {
        [1] = {}, [2] = { chakra = 167, recharge = 115, degats = 64 }, [3] = { chakra = 175, recharge = 110, degats = 68 },
        [4] = { chakra = 182, recharge = 105, degats = 72 }, [5] = { chakra = 190, recharge = 100, degats = 76 },
    },

    Lancer = function(c)
        local ply = c.ply
        local MG = E.MEGIDO
        local oeil, aim = ply:EyePos(), ply:GetAimVector()
        local tr = util.TraceLine({ start = oeil, endpos = oeil + aim * PORTEE, mask = MASK_SOLID_BRUSHONLY })
        local p = tr.Hit and tr.HitPos or (oeil + aim * PORTEE)
        local tr2 = util.TraceLine({ start = p + Z * 40, endpos = p - Z * 3000, mask = MASK_SOLID_BRUSHONLY })
        local sol = tr2.Hit and tr2.HitPos or Vector(p.x, p.y, ply:GetPos().z)
        local ent = E.Megido({ lanceur = ply, sol = sol, depart = ply:GetPos(), graine = math.random(1, 99999) })
        if not IsValid(ent) then c:Fin("erreur") return end
        c.ent = ent
        c:Posseder(ent, true)
        local P = ent:Plan()
        local pied = ply:GetPos()
        c:Journal("megido s6 : zone %s (a %d u du lanceur, rayon %d), %d lentilles, %d boules, %d tirs de la nappe", tostring(sol),
            math.floor(Vector(sol.x - pied.x, sol.y - pied.y, 0):Length()), MG.R, #P.lentilles, #P.boules, #P.tirs_e)
        Geste(ply)
        -- formation : bulles et gouttes partout (glougloutements, gouttes)
        JouerSon(S_PLUIE, sol + Z * 1500, 0.8, 90, 100)
        for i = 0, 5 do c:Apres(0.1 + 0.2 * i, function() JouerSon(S_BULLES, sol + Z * 1500, 0.6, 85, 92 + 9 * i) end) end
        local deg = c.cfg.degats or 60
        local cibles, tirs, fait = {}, {}, 0
        -- 08/12 (joueur : « les ticks se terminent trop tot ») : zone des degats = bord de la nappe d'eau affichee (MG.R x 1,08, voir
        -- DessinerSol) ; cibles reprises toutes les 0,25 s jusqu'a la fin de la rafale (avant : une seule fois a 1,45 s) ; une fois ses
        -- traits qui blessent passes, un trait d'impact blesse de nouveau toutes les >= PERIODE s jusqu'a T_FEU1 (avant : plus rien
        -- apres 2,43 s pour la 1re cible). Degats par trait inchanges.
        local RV = MG.R * 1.08
        local PERIODE = (MG.T_FEU1 - MG.T_FEU0 - 0.5) / MG.TIRS_CIBLE      -- cadence moyenne des traits qui blessent (0,775 s)
        local deja, reste, dern, acquis = {}, {}, {}, false
        local function Acquerir(c2)
            local tau = CurTime() - ent:GetT0()
            local L = {}
            for _, e in ipairs(c2:Cibles(sol + Z * 60, RV + 150)) do
                local ep = e:GetPos()
                local d = math.sqrt((ep.x - sol.x) ^ 2 + (ep.y - sol.y) ^ 2)
                if not deja[e] and d <= RV and math.abs(ep.z - sol.z) < 600 then L[#L + 1] = { e = e, cle = Vector(ep.x - pied.x, ep.y - pied.y, 0):Length() } end
            end
            table.sort(L, function(a, b) return a.cle < b.cle end)
            local tete = table.remove(L, 1)
            table.sort(L, function(a, b) return (a.e:EntIndex() * 7919 + P.graine) % 101 < (b.e:EntIndex() * 7919 + P.graine) % 101 end)
            if tete then table.insert(L, 1, tete) end
            local n0 = #cibles
            local n = math.min(#L, MG.max_cibles - n0)
            if n <= 0 then return 0 end
            for i = 1, n do
                local k = n0 + i
                cibles[k] = L[i].e
                deja[L[i].e] = true
                reste[k] = 0
                local Lt, cote = E.MegidoTirsCible(P, k, n0 + n)
                for _, t_ in ipairs(Lt) do
                    if t_.ts > tau then                                   -- arrivee en cours de rafale : seulement les traits a venir
                        tirs[#tirs + 1] = { ts = t_.ts, k = k, cote = cote, degats = t_.degats }
                        if t_.degats then reste[k] = reste[k] + 1 end
                    end
                end
            end
            table.sort(tirs, function(a, b) return a.ts < b.ts end)
            ent:PoserCibles(cibles)
            return n
        end
        c:Apres(1.45, function(c2)
            local n = Acquerir(c2)
            acquis = true
            c2:Journal("megido s4 : %d cible(s) dans la zone, %d traits sur elles", n, #tirs)
        end)
        c:Apres(MG.T_FEU0 - 0.05, function(c2)
            c2:Geler(false)
            JouerSon(S_FOND, sol + Z * 300, 0.3, 95, 85)                -- fond de rafale (s5b : encore plus bas, une seule fois)
        end)
        local morts, abris, n_tir, n_imp = {}, 0, 0, 0
        local t_son_tir, t_son_imp = 0, 0
        c:Repeter(0.02, function(c2)
            local tau = CurTime() - ent:GetT0()
            -- rafale sonore continue : sifflements (toutes les 0,05 s) et claquements (toutes les 0,085 s) pendant la mitraillette
            if tau >= MG.T_FEU0 and tau < MG.T_FEU1 then
                if tau >= t_son_tir then
                    n_tir = n_tir + 1
                    t_son_tir = tau + 0.08 + 0.045 * ((n_tir * 0.618) % 1)         -- s6 : 8-12 tirs proches/s (s5b : 5-9)
                    local a = n_tir * 2.39996
                    JouerSon(S_TIRS[1 + (n_tir * 3) % 5], sol + Vector(math.cos(a) * 800, math.sin(a) * 800, 200), 0.7, 80, 100)
                end
                if tau >= t_son_imp then
                    n_imp = n_imp + 1
                    t_son_imp = tau + 0.16 + 0.09 * ((n_imp * 0.382) % 1)          -- s6 : 4-6 claquements/s (s5b : 3-5)
                    local a = n_imp * 1.7
                    JouerSon(S_IMPACTS[1 + n_imp % 2], sol + Vector(math.cos(a) * 900, math.sin(a) * 900, 0), 0.7, 80, 100)
                end
            end
            if tau >= MG.T_FEU0 and tau < MG.T_FEU1 and tau >= (c2.t_loin or 0) then
                c2.n_loin = (c2.n_loin or 0) + 1
                c2.t_loin = tau + 0.045 + 0.03 * ((c2.n_loin * 0.7548) % 1)        -- s6b : fond de mitraille ~17/s (s6 : 25) : tirs proches plus detaches
                local a = c2.n_loin * 2.1
                JouerSon(S_LOIN[1 + (c2.n_loin * 2) % 5], sol + Vector(math.cos(a) * 1500, math.sin(a) * 1500, 300), 0.35, 75, 100)
            end
            if acquis and tau < MG.T_FEU1 - 0.1 and tau >= (c2.t_scan or 0) and #cibles < MG.max_cibles then
                c2.t_scan = tau + 0.25
                local nv = Acquerir(c2)
                if nv > 0 then c2:Journal("megido : %d cible(s) entree(s) dans la zone a %.2f s", nv, tau) end
            end
            while fait < #tirs and tirs[fait + 1].ts <= tau do
                fait = fait + 1
                local j = tirs[fait]
                local e = cibles[j.k]
                local blesse = j.degats or (reste[j.k] == 0 and (not dern[j.k] or j.ts - dern[j.k] >= PERIODE))
                if j.degats then reste[j.k] = reste[j.k] - 1 end
                if blesse then dern[j.k] = j.ts end
                if IsValid(e) and ((e:IsPlayer() and e:Alive()) or (not e:IsPlayer() and e:Health() > 0)) then
                    local h = E.MegidoTete(e) or e:EyePos()
                    local S = E.MegidoSphere(e, h, j.cote)
                    local ciel = util.TraceLine({ start = S, endpos = S + Z * 1200, mask = MASK_SOLID_BRUSHONLY })
                    if ciel.Hit then
                        if blesse then abris = abris + 1 end
                    elseif not blesse then
                        E.Reaction(c2, e, "touche")                        -- 06/12 : trait d'impact sans degats : tressaut seulement
                    elseif c2:Toucher(e, { degats = deg, cle = "megido_" .. j.k .. "_" .. fait }) then
                        local vivant = (e:IsPlayer() and e:Alive()) or (not e:IsPlayer() and e:Health() > 0)
                        if vivant then E.Reaction(c2, e, "touche")     -- tressaute
                        else morts[#morts + 1] = e:IsPlayer() and e:Nick() or e:GetClass() end
                    end
                end
            end
            if tau >= MG.T_FEU1 and not c2.feu_fini then
                c2.feu_fini = true
                c2:Journal("megido s4 : fin de la mitraillette a %.2f s ; %d mort(s), %d trait(s) coupe(s) par un abri", tau, #morts, abris)
            end
            if tau >= MG.T_DISSOUT and not c2.dissout then
                c2.dissout = true
                JouerSon(S_PLUIE, sol + Z * 1200, 0.6, 85, 90)
            end
            if tau >= MG.FIN then
                c2:Journal("megido s4 : fin a %.2f s ; morts : %s", tau, table.concat(morts, ", "))
                c2:Fin("touche", true)
                return false
            end
        end)
    end,

    Nettoyer = function(c, motif)
        if motif == "touche" then return end
        if IsValid(c.ent) then SafeRemoveEntity(c.ent) end
    end,
})

