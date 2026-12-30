-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/techniques/machoires.lua
-- Doton : Machoires de schiste - kit Doton, rang A, PROTOTYPE LOCAL (rien n'est pousse). Audit de provenance : D:\ss_doton\_travail\AUDIT_COPIE_A.md.
-- Atlas : « des murs sortent du sol de chaque cote et se referment sur les ennemis ». REPRIS sur la base de la reference, demande de l'user du 07/11 (« tu peux reprendre la base de la reference ya une tech doton qui ecrase l'adversaire ») : Doton_07, Rang_A_Rock_Fracture : 2 murs, poussiere, gravats, hit, sons.
-- Geste 5jrbskl2_s du jeu, Jirobo, garde. Mudras du Doton_07. Ecart Lua signale : deplacement du point de controle des murs (entities\ark_doton_machoire.lua), secousse par util.ScreenShake.
-- *** PROVISOIRE *** : degats, zone (grille A), chakra, recharge, niveaux, portee. Projection de Doton_07 (ProjectionUp 1 500, ProjectionForce 1 000 cm/s, soit 680 et 453 u/s) reduite a 340 et 90 u/s (HAUT, RECUL plus bas) : la victime partait a plus de 1 000 u. Ecart decide par la session de construction.

local E = ARK_DOTON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PCF = "arkaia_doton_machoires_fx"
local D_ = E.MACHOIRES
local IMG_GESTE = 70
local PORTEE, PORTEE_MIN, PORTEE_VIDE = 2700, 906, 906      -- Doton_07 : minimum 2 000 cm, x 0,453 ; plus pres, le lanceur serait dans les machoires
local SEQ_SIGNES = { serpent = "arkaia_doton_machoires_s_serpent", rat = "arkaia_doton_machoires_s_rat", cochon = "arkaia_doton_machoires_s_cochon", chien = "arkaia_doton_machoires_s_chien", dragon = "arkaia_doton_machoires_s_dragon" }

-- Phase des signes propre au rang A, meme recette que le rang B ; les fichiers des autres rangs ne sont pas modifies
if SERVER and not E._MudrasJouerA then
    E._MudrasJouerA = E.Mudras.Jouer
    local CLE = E.PREFIXE .. "_Mudra"
    local function Bloque(ply)
        if not ply:Alive() or ply:GetNWBool("Ark_KO", false) then return true end
        if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "jutsu") then return true end
        return ply:InVehicle() or ply:GetMoveType() == MOVETYPE_NOCLIP
    end
    E.Mudras.Jouer = function(ply, code, niveau, gratuit, signes)
        if code ~= "machoires" then return E._MudrasJouerA(ply, code, niveau, gratuit, signes) end
        -- 06/12 soir : sans corps proxy, ses poses de signes (*_s_<signe>) ne se voient plus : mudras V1 du kit (sv_mudras.lua)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.ProxyActifs and not ARK_MUDRAS_NV2.ProxyActifs() then return E._MudrasJouerA(ply, code, niveau, gratuit, signes) end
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

local FX = { mur_g = PCF .. "_mur_g", mur_d = PCF .. "_mur_d", hit = PCF .. "_hit" }
-- 27/11 RETOUCHES DISCRETES (ark_doton/cl_retouches.lua, interrupteur ark_doton_retouches, defini dans garde.lua ; 0 = v35 exacte) : les
-- sous-systemes de « tout » sont lances seuls par ark_doton_machoire.lua, sauf les nuages d'air (souffle dense et net en Lua, au contact)
local function RTA() return E.RT_Actif and E.RT_Actif() or false end
E.MACHOIRES_ENFANTS = E.MACHOIRES_ENFANTS or {}
if #E.MACHOIRES_ENFANTS == 0 then
    for p = 0, 2 do
        for i = 0, 2 do table.insert(E.MACHOIRES_ENFANTS, string.format("%s_p%d_onde%d", PCF, p, i)) table.insert(E.MACHOIRES_ENFANTS, string.format("%s_p%d_ondes%d", PCF, p, i)) end
        for i = 0, 4 do table.insert(E.MACHOIRES_ENFANTS, string.format("%s_p%d_e%d_cr", PCF, p, i)) end
        -- 5e film : morceaux (p*_mur*, m*_ecl) et graviers (p*_e*_grv) du PCF retires : noir pur dans les bancs actuels ; remplaces en Lua
        for _, c in ipairs({ "g", "d" }) do
            for i = 0, 2 do table.insert(E.MACHOIRES_ENFANTS, string.format("%s_m%d%s_%d_sol", PCF, p, c, i)) end
        end
    end
end
local SYST_A = { PCF .. "_tout", PCF .. "_mur_g", PCF .. "_mur_d" }
for _, n in ipairs(E.MACHOIRES_ENFANTS) do SYST_A[#SYST_A + 1] = n end

local SONS = {}
for _, l in ipairs({ D_.sons_sortie, D_.sons_flash, D_.sons_frappe, D_.sons_passes }) do
    for _, s in ipairs(l) do SONS[#SONS + 1] = s.son end
end

ARK_DOTON_RANGS = ARK_DOTON_RANGS or {}
ARK_DOTON_RANGS["machoires"] = {
    name = "Doton : Machoires de schiste", kit = "doton", rank = "A", prereq_grade = "tkj", max_level = 5, skill_point_cost = 1, category = "Doton",
    provisoire = true,                                   -- PROVISOIRE : grille A des autres kits
    puissance = { degats = 300, zone = 400, duree = 3.0 },
    levels = {
        [1] = { chakra_cost = 125, cooldown = 80, chakra = 125, recharge = 80, degats = 300 },
        [2] = { chakra_cost = 131, cooldown = 76, chakra = 131, recharge = 76, degats = 320 },
        [3] = { chakra_cost = 137, cooldown = 72, chakra = 137, recharge = 72, degats = 340 },
        [4] = { chakra_cost = 143, cooldown = 69, chakra = 143, recharge = 69, degats = 360 },
        [5] = { chakra_cost = 150, cooldown = 65, chakra = 150, recharge = 65, degats = 380 },
    },
}

-- 08/12 (joueur : « ne suit pas les murs ») : sol en TraceHull (point le plus haut de l'empreinte, comme un joueur), rien si
-- la trace part dans le solide ; l'ancien rayon partait des pieds du lanceur + 48 : en montee, centre enterre dans la pente.
local SOL_MIN, SOL_MAX = Vector(-8, -8, 0), Vector(8, 8, 8)
local function SolSous(pos, haut)
    local tr = util.TraceHull({ start = pos + Vector(0, 0, haut or 48), endpos = pos - Vector(0, 0, 600), mins = SOL_MIN, maxs = SOL_MAX, mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit and not tr.StartSolid then return tr.HitPos end
end

-- 08/12 : point porte au sol depuis le lanceur, pas a pas : monte pentes et marches (32 u au-dessus du sol pour un pas de 24 u :
-- 45 degres avec le bord avant de l'empreinte), descend jusqu'a 600 u, s'arrete au premier mur ou au bord du vide.
-- Plus jamais de machoires derriere un mur.
local PAS_SOL, MONTEE = 24, 32
local function SuivreSol(ply, plat, dist)
    local p = SolSous(ply:GetPos(), PAS_SOL) or ply:GetPos()
    local fait = 0
    while fait < dist do
        local pas = math.min(PAS_SOL, dist - fait)
        local h = p + Vector(0, 0, MONTEE)
        local tr = util.TraceHull({ start = h, endpos = h + plat * pas, mins = SOL_MIN, maxs = SOL_MAX, mask = MASK_SOLID_BRUSHONLY })
        if tr.StartSolid or tr.Hit then break end
        local s = SolSous(tr.HitPos, 0)
        if not s then break end
        p, fait = s, fait + pas
    end
    return p
end

-- point vise au sol, borne en distance ; regard sans impact (a l'horizontale, dans le vide) : distance par defaut. PROVISOIRE
-- 08/12 : impact vise assez loin : sol sous l'impact (sa hauteur, pas celle du lanceur) ; trop pres, ou dans le vide : SuivreSol
local function PointVise(ply)
    local o, dir = ply:EyePos(), ply:GetAimVector()
    local tr = util.TraceLine({ start = o, endpos = o + dir * PORTEE, filter = ply, mask = MASK_SHOT })
    local plat = Angle(0, ply:EyeAngles().y, 0):Forward()
    local dist = tr.Hit and (tr.HitPos - ply:GetPos()):Dot(plat) or PORTEE      -- 08/12 : regard dans le vide : au bout de la portee (avant : PORTEE_VIDE)
    if tr.Hit and dist >= PORTEE_MIN then
        local s = SolSous(tr.HitPos + tr.HitNormal * 16, 0)
        if s then return s end
    end
    return SuivreSol(ply, plat, math.Clamp(dist, PORTEE_MIN, PORTEE))
end

-- 08/12 (joueur : « les degats ne tombent qu'a la fin ») : chaque claquement porte sa part de cfg.degats (total inchange).
-- Le dernier, qui ecrase et projette, en porte la moitie ; les autres se partagent l'autre moitie : 1/4, 1/4, 1/2.
local function PartDegats(c, i_p)
    local total, n = tonumber(c.cfg and c.cfg.degats) or 0, #D_.claquements
    local part = n > 1 and math.floor(total / 2 / (n - 1)) or 0
    if i_p < n then return part end
    return total - part * (n - 1)
end

-- 08/12 (Toshi : « faut que le corps qui se fait ecraser suive les murs ») : les murs visibles (ark_doton_machoire.lua, client)
-- d'une paire sont a centre +/- droite(yaw + p.rot) x e ; e passe lineairement de p.ecart a mur.ecart_min entre mur.depart et
-- mur.depart + mur.fermeture (u = temps depuis la sortie - p.t) ; face interieure a e - epaisseur. Une victime prise que la face
-- atteint est poussee avec elle vers le centre, son rayon contre la face : le creux la serre, puis le dernier claquement projette.
local EPAIS, V_SUIVI, MARCHE = D_.epaisseur or 50, 1600, 18
local function FaceMurs(p, u)
    local m = D_.mur
    if u < m.depart or u > m.depart + m.fermeture + m.impact then return end
    return Lerp(math.Clamp((u - m.depart) / m.fermeture, 0, 1), p.ecart, m.ecart_min) - EPAIS
end
-- position que la face impose a une victime en pos, de rayon R, sur l'axe dr ; nil si la face ne la touche pas
local function Creux(centre, dr, face, pos, R)
    local l = (pos - centre):Dot(dr)
    local lim = math.max(face - R, 0)
    if math.abs(l) <= lim then return end
    return pos + dr * ((l > 0 and lim or -lim) - l)
end
-- trajet de la victime : hull leve d'une marche (pentes, marches), arret au premier obstacle, puis reposee au sol ; nil si coincee
local function Balayer(v, de, vers)
    local mn, mx = v:OBBMins(), v:OBBMaxs()
    local h = Vector(0, 0, MARCHE)
    local tr = util.TraceHull({ start = de + h, endpos = vers + h, mins = mn, maxs = Vector(mx.x, mx.y, math.max(mx.z - MARCHE, mn.z + 1)), mask = MASK_PLAYERSOLID_BRUSHONLY, filter = v })
    if tr.StartSolid then return end
    local bas = util.TraceHull({ start = tr.HitPos, endpos = tr.HitPos - Vector(0, 0, MARCHE + 48), mins = mn, maxs = Vector(mx.x, mx.y, math.max(mx.z - MARCHE, mn.z + 1)), mask = MASK_PLAYERSOLID_BRUSHONLY, filter = v })
    if bas.StartSolid then return end
    return bas.Hit and bas.HitPos or (tr.HitPos - h)
end
-- joueurs suivis : position voulue a ce tick, rejointe en vitesse par SetupMove (le moteur garde murs, pentes et marches)
local Suivis = {}
if SERVER then
    hook.Add("SetupMove", E.PREFIXE .. "_MachoiresSuivi", function(ply, mv)
        local s = Suivis[ply]
        if not s then return end
        if s.fin < CurTime() or not ply:Alive() or s.cc.a_terre[ply] then Suivis[ply] = nil return end
        local d = s.pos - mv:GetOrigin()
        d.z = 0
        local vit = d:Length() / engine.TickInterval()
        if vit < 1 then return end
        d:Normalize()
        vit = math.min(vit, V_SUIVI)
        mv:SetVelocity(Vector(d.x * vit, d.y * vit, mv:GetVelocity().z))
    end)
end

-- Arkaia (06/12/2026, Slayn : « Donner a la technique une zone de capture. A la fermeture, les machoires doivent saisir toutes
-- les cibles presentes dans la zone ») : zone = rayon `zone` du panel (a defaut, celui de l'ecrasement), pour la capture comme
-- pour les claquements.
local function RayonZone(c) return tonumber(c.cfg and c.cfg.zone) or D_.rayon_ecrase end
-- 08/12 (Toshi : « que le sort touche dans la zone des murs ») : zone = carre interieur aux murs a leur sortie, face interieure
-- comprise (ecart - epaisseur = 630 u de part et d'autre du centre, sur l'axe de la visee et sur l'axe lateral), au lieu du
-- disque de 400 u. Derriere un mur des machoires : hors zone. Hauteur : +/- le rayon du panel (l'ancienne portee verticale).
-- Vue depuis le centre gardee (Ctx:Cibles). Sert a la capture, au suivi des murs, aux claquements et a la zone finale.
local COTE_MURS = math.huge
for _, p in ipairs(D_.claquements) do COTE_MURS = math.min(COTE_MURS, p.ecart - EPAIS) end
local function CiblesMurs(c, centre, yaw)
    local rep = Angle(0, yaw, 0)
    local av, dr, h = rep:Forward(), rep:Right(), RayonZone(c)
    return c:Cibles(centre + Vector(0, 0, 40), COTE_MURS * 1.415, function(e)
        local d = e:GetPos() - centre
        return math.abs(d:Dot(av)) <= COTE_MURS and math.abs(d:Dot(dr)) <= COTE_MURS and math.abs(d.z) <= h
    end)
end

-- capture relachee si le cast est coupe : seulement la prise posee par CE lancer (meme echeance), pas celle d'une autre technique
local function RelacherCaptures(c)
    for v, fin in pairs(c.pris or {}) do
        local cc_ = IsValid(v) and v._CC and v._CC.root
        if fin ~= true and cc_ and cc_["nv2_doton"] and math.abs(cc_["nv2_doton"] - fin) < 0.01 and ARK_CC and ARK_CC.Remove then
            ARK_CC.Remove(v, "root", "nv2_doton")
        end
    end
end

-- 06/12 soir (Slayn : « celle des victimes prises dans les machoires ») : cible retenue = boucle « ligotee » sur le vrai modele
-- (repli wOS de ark_mudras/sh_lancers.lua), jusqu'a la fin de sa prise ou la chute du dernier claquement. Pas avec les corps proxy.
local SEQ_PRIS = "arkaia_doton_machoires_pris"
local function Prise(v, duree)
    local MN = ARK_MUDRAS_NV2
    if not (MN and MN.ProxyActifs and not MN.ProxyActifs()) then return end
    local ea = v[E.PREFIXE .. "_Etat"]
    if ea and ea.anim and ea.anim.seq ~= SEQ_PRIS then return end         -- une autre anim tient deja la cible
    local anim = { seq = SEQ_PRIS, t0 = CurTime(), vitesse = 1, boucle = true, fin = 0.15, fout = 0.2, haut = false }
    E.EtatAnim(v, anim)
    timer.Simple(duree, function()
        local s = IsValid(v) and v[E.PREFIXE .. "_Etat"]
        if s and s.anim == anim then E.EtatAnim(v, nil, 0.2) end
    end)
end
-- fin de la prise : coupee (cast interrompu), ou effacee juste avant la chute (E.Reaction ignore une cible tenue par une autre anim)
local function FinPrise(v, couper)
    local s = IsValid(v) and v[E.PREFIXE .. "_Etat"]
    if not (s and s.anim and s.anim.seq == SEQ_PRIS) then return end
    if couper then E.EtatAnim(v, nil, 0.2) else s.anim = nil end
end

local function JouerSon(s, pos)
    local chemin = E.CheminSon("machoires", s.son)
    SonNV2("doton/machoires", chemin, pos, 85, s.hauteur or 100, s.vol or 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

E.Definir("machoires", {
    nom = "Doton : Machoires de schiste",
    pcf = PCF,
    systemes = SYST_A,
    sons = SONS,
    modeles = { "models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_machoires.mdl" },
    mudras = { "serpent", "rat", "cochon", "chien", "dragon" },   -- SetMudras du Doton_07 de la reference
    gel = false,
    lanceur_libre = true,      -- 08/12 (Toshi) : le lanceur relance d'autres techniques pendant que les machoires agissent (sv_moteur.lua)
    au_sol = true,
    duree_max = 10,
    commun = { chakra = 125, recharge = 80, degats = 300, zone = 400, echelle = 1 },    -- PROVISOIRE
    niveaux = {                                          -- PROVISOIRE : grille A des autres kits
        [1] = { degats = 300 }, [2] = { degats = 320, chakra = 131, recharge = 76 }, [3] = { degats = 340, chakra = 137, recharge = 72 },
        [4] = { degats = 360, chakra = 143, recharge = 69 }, [5] = { degats = 380, chakra = 150, recharge = 65 },
    },

    Lancer = function(c)
        local ply = c.ply
        c:Geler(true)
        c:Anim("arkaia_doton_machoires_jet", false, 1, { fin = 0.02, fout = 0.25, sans_sons = true })
        local yaw = ply:EyeAngles().y
        local centre = PointVise(ply)
        local rep = Angle(0, yaw, 0)
        local av, dr = rep:Forward(), rep:Right()
        local sortie = D_.img_sortie / 30
        c:Apres(sortie, function(cc)
            for _, s in ipairs(D_.sons_sortie) do JouerSon(s, centre) end
            for _, s in ipairs(D_.sons_frappe) do JouerSon(s, ply:GetPos()) end
            cc.murs = E.Machoire({ centre = centre, yaw = yaw, lanceur = ply })
            cc.ignore_cc = true      -- 08/12 : murs sortis, un controle sur le lanceur ne les annule plus (ils vont seuls jusqu'au bout)
            if IsValid(cc.murs) then cc:Posseder(cc.murs, true) end      -- porte la racine de particules ;      -- QA v15 : retiree a la fin du cast, elle emportait gravats et poussiere ; retrait par son propre minuteur, 7 s, ou Nettoyer si le cast est coupe
        end)
        -- touche au contact du mur, comme les boites de la reference ; jamais avant : la victime ne reagit pas tant que le mur ne l'a pas atteinte
        c.a_terre = {}
        -- Arkaia (06/12/2026) : ZONE DE CAPTURE. Des la sortie des murs et jusqu'a la fermeture finale, toute cible (joueur) qui
        -- est dans la zone y est retenue (ARK_CC « root » : tenacite, immunites) jusqu'a la fermeture ; une demande par cible et
        -- par lancer (une prise raccourcie par la tenacite n'est pas redemandee). La saisie elle-meme est au dernier claquement.
        local t0 = CurTime()
        local ferme = sortie + D_.claquements[#D_.claquements].t + D_.mur.depart + D_.mur.fermeture + D_.mur.impact
        c.pris = {}
        c:Repeter(0.1, function(cc)
            local u = CurTime() - t0
            if u < sortie or u >= ferme then return end
            for _, v in ipairs(CiblesMurs(cc, centre, yaw)) do
                if v:IsPlayer() and not cc.pris[v] then
                    cc.pris[v] = true
                    local accordee = E.Controle and E.Controle(v, "root", ferme - u + 0.05, ply)
                    if accordee then cc.pris[v] = CurTime() + accordee Prise(v, accordee) end
                end
            end
        end)
        -- 08/12 : la victime prise suit la face des murs qui se referment (FaceMurs) ; joueur sans prise accordee (immunite) : rien
        c:Repeter(0, function(cc)
            local u0 = CurTime() - t0 - sortie
            for _, p in ipairs(D_.claquements) do
                local face = FaceMurs(p, u0 - p.t)
                if face then
                    local dr = Angle(0, yaw + p.rot, 0):Right()
                    for _, v in ipairs(CiblesMurs(cc, centre, yaw)) do
                        if not cc.a_terre[v] and (not v:IsPlayer() or (tonumber(cc.pris[v]) or 0) > CurTime()) then
                            local de = v:GetPos()
                            local vers = Creux(centre, dr, face, de, v:OBBMaxs().x)
                            local pos = vers and Balayer(v, de, vers)
                            if v:IsPlayer() then Suivis[v] = pos and { pos = pos, fin = CurTime() + 0.1, cc = cc } or nil
                            elseif pos then v:SetPos(pos) end
                        end
                    end
                end
            end
        end)
        -- 2e serie, demande de l'user : 3 passes d'eruptions ; chaque eruption touche autour d'elle ; une seule touche par cible et par cast
        -- demande de l'user, 20 h 17 : une paire de murs sort, se referme, explose ; 3 fois. Une seule touche : au 3e claquement ; aux 2 premiers, la victime recule, sans degats
        -- 08/12 : les 2 premiers claquements font aussi leur part de degats (PartDegats, une cle par claquement) ; le 3e saisit et projette
        for i_p, p in ipairs(D_.claquements) do
            c:Apres(sortie + p.t + D_.mur.depart + D_.mur.fermeture + D_.mur.impact, function(cc)
                if RTA() then cc:Fx("arkaia_doton_rt_claque_a", { pos = centre, ang = Angle(0, yaw + p.rot, 0), cp1 = 1, duree = 4.0, libre = true }) end
                JouerSon(D_.sons_passes[i_p], centre)
                util.ScreenShake(centre, 18 + 2 * i_p, 40, 0.25, 6000)      -- 22 h 14 : sec
                for _, v in ipairs(CiblesMurs(cc, centre, yaw)) do
                    if i_p == #D_.claquements then
                        cc.def.Toucher(cc, v, nil)
                    elseif not cc.a_terre[v] then
                        cc:Toucher(v, { degats = PartDegats(cc, i_p), cle = "machoires_" .. i_p })      -- 08/12 : sa part a chaque claquement
                        if v:IsPlayer() then
                            v[E.PREFIXE .. "_ReacFin"] = nil
                            E.Reaction(cc, v, "touche")
                        end
                    end
                end
            end)
        end
        -- regle de l'user : degats en zone a l'impact ; zone PROVISOIRE
        c:Apres(sortie + D_.fin, function(cc)
            for _, v in ipairs(CiblesMurs(cc, centre, yaw)) do cc.def.Toucher(cc, v, nil) end
        end)
        -- 08/12 : geste fini (one-shot efface seul) : la fin des machoires ne coupe plus l'anim d'une technique lancee depuis
        c:Apres(IMG_GESTE / 30, function(cc) cc:Geler(false) cc.animEnCours = false end)
        c:Apres(sortie + D_.fin + 0.1, function(cc) cc:Fin("fin", true) end)      -- les claquements continuent apres le geste
    end,

    -- cast interrompu : les murs disparaissent ; fin normale : poussiere et gravats terminent seuls
    Nettoyer = function(c, motif)
        if motif ~= "fin" and IsValid(c.murs) then c.murs:Remove() end
        if motif ~= "fin" then RelacherCaptures(c) end
        if motif ~= "fin" then for v in pairs(c.pris or {}) do FinPrise(v, true) end end
        for v, s in pairs(Suivis) do if s.cc == c then Suivis[v] = nil end end      -- 08/12 : suivi des murs arrete avec le cast
    end,

    -- fermeture : une seule touche par cible et par cast, la derniere part des degats (les claquements 1 et 2 ont deja porte la leur)
    Toucher = function(c, e, depuis)
        if c.a_terre[e] then return end
        -- banc a16 : valeurs de Doton_07 : hors de la dalle ; PROVISOIRE
        local HAUT, RECUL = 340, 90      -- PROVISOIRE ; QA v10 : ~1,75 s en l'air a l'image a 420
        local VOL = 2 * HAUT / 600
        if not c:Toucher(e, { degats = PartDegats(c, #D_.claquements), cle = "machoires", recul = depuis and RECUL or 0, haut = HAUT, recul_entier = true, depuis = depuis }) then return end
        c.a_terre[e] = true
        e[E.PREFIXE .. "_ReacFin"] = nil      -- les claquements 1 et 2 l'ont fait reculer : la chute doit partir
        FinPrise(e)
        E.Reaction(c, e, "chute")
        local tenue = VOL + 0.6        -- LandStunDuration 1 de Doton_07, reduite : film <= 6 s avec murs et passes ; PROVISOIRE
        local P_ = E.PREFIXE
        local ea = e[P_ .. "_Etat"]
        if ea and ea.anim and string.find(tostring(ea.anim.seq), "dwn0", 1, true) then
            local seq = ea.anim.seq
            -- chute entiere et rapide, tenue, releve ; PHASE / VITE + 0,02, x VITE sous la longueur de dwn0 (1,57 s) : 1 image de pose reelle sinon (Raiton C v4)
            local VITE, PHASE, GEL = 2.4, 1.5, 0.01
            -- t0 different de celui d'E.Reaction : le client ignore un etat de meme sequence et de meme t0 (cl_proxy_anim.lua)
            E.EtatAnim(e, { seq = seq, t0 = CurTime() - 0.02, vitesse = VITE, boucle = false, fin = 0.14, fout = 0, haut = false })      -- QA v24 : redressee en 2 images
            local jeton = (e[P_ .. "_ReacJeton"] or 0) + 1
            e[P_ .. "_ReacJeton"] = jeton           -- annule la releve prevue par E.Reaction
            e[P_ .. "_ReacFin"] = CurTime() + tenue + 1.0
            e[P_ .. "_Immo"] = nil                  -- E.Reaction l'immobilise : il couperait le vol
            timer.Simple(VOL, function()
                if IsValid(e) and e:Alive() and e[P_ .. "_ReacJeton"] == jeton then E.Immobiliser(e, tenue - VOL + 1.0) end
            end)
            timer.Simple(PHASE / VITE, function()
                if IsValid(e) and e:Alive() and e[P_ .. "_ReacJeton"] == jeton then
                    E.EtatAnim(e, { seq = seq, t0 = CurTime() - PHASE / GEL, vitesse = GEL, boucle = false, fin = 0, fout = 0, haut = false })
                end
            end)
            timer.Simple(tenue, function()
                if IsValid(e) and e:Alive() and e[P_ .. "_ReacJeton"] == jeton then
                    E.EtatAnim(e, { seq = (string.gsub(seq, "dwn0", "dxn0")), t0 = CurTime(), vitesse = 0.5333, boucle = false, fin = 0.45, fout = 0.3, haut = false })
                end
            end)
            timer.Simple(tenue + 1.0, function()
                if not IsValid(e) then return end
                e[P_ .. "_ReacFin"] = nil
                if e[P_ .. "_ReacJeton"] == jeton then E.EtatAnim(e, nil, 0.3) end
            end)
        end
    end,
})

