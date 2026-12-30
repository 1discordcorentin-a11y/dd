-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_raiton/techniques/filet.lua
-- Raiton : Filet electrique - kit Raiton, rang D, PROTOTYPE LOCAL (rien n'est pousse). Audit de provenance : D:\ss_raiton\_travail\AUDIT_COPIE_D.md.
-- Retours de l'user, 07/11 : « que la rang D soit un pull : ca lui met du raiton autour du gars comme un lasso et ca le ramene ». Effets : DA unique du Raiton (D:\ss_raiton\DA_RAITON.md), masques du jeu.
-- Sons et geste de Lightning Shuriken Net, Shinobi Striker : M_NI_SHT_Ninjutsu_LightningStrike du MDL wOS. Signes : Raiton_02. Vitesse 6 000 cm/s, portee 7 000 cm, 1 cm = 0,525 u.
-- *** PROVISOIRE *** : degats, zone, chakra, recharge, niveaux, prise de cible, traction. Une touche par cible et par cast ; la victime ne reagit pas avant le contact.

local E = ARK_RAITON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PCF = "arkaia_raiton_filet_fx"
local T_TIR = 0.533                      -- anim_filet_bake.py : fin de la poussee de la main gauche, BP_SpawnNinjaSkill du jeu
local T_FIN_ANIM = 2.2
local FOUT = 0.35
local V_ENROULE, V_GESTE, T_MENTON = -0.25, -0.6, 0.37      -- verificateur v12 : main au menton a t 0,37 s de l'anim, tenue jusqu'a la fin ; PROVISOIRE
local _V_ANCIEN = -1.0      -- QA v8 : la cambrure du geste tombe pendant la traction : effort de tirer ; PROVISOIRE
local ENROULE, V_TIRE, ARRET = 0.42, 900, 125      -- PROVISOIRE : le temps de voir le lasso, vitesse de traction, distance d'arret devant le lanceur
local T_TIRE_MAX, V_TIRE_MAX = 2.0, 3400      -- 06/12 : traction bornee a 2 s (dans l'immobilisation ENROULE + 2,0) ; plafond sous sv_maxvelocity 3 500
local VITESSE, PORTEE = 6000 * 0.525, 7000 * 0.525
-- 08/12 (Toshi : « l'aim assist est abuse, fais un truc autour du curseur ; mais inesquivable si tu lock un ennemi ») : le cone
-- de 20 degres (360 u de cote a 1 000 u) devient un rayon autour de la ligne du viseur (RAYON_VISEE, panel : rayon_visee). Un
-- ennemi dans ce rayon au tir est VERROUILLE : la corde le suit jusqu'au contact (perdu s'il passe derriere un mur). Personne :
-- la corde part tout droit vers le point vise, comme avant. Portee max au panel : portee.
local RAYON_VISEE = 60
local REL = "slayn/arkaia/arkaia_raiton/filet/"
local S_START, S_SHOT, S_HIT, S_SPARK = "play_ninjutsu_lightningstrike_start.wav", "play_ninjutsu_lightningstrike_shot.wav", "play_ninjutsu_lightningstrike_hit.wav", "play_ninjutsu_common_influence_spark_a.wav"
local SEQ_SIGNES = { dragon = "arkaia_raiton_filet_s_dragon", serpent = "arkaia_raiton_filet_s_serpent" }
local FX = { muzzle = PCF .. "_muzzle", corde = PCF .. "_corde", lasso = PCF .. "_lasso", hit = PCF .. "_impact" }

-- Phase des signes propre au rang, recette des rangs Doton
if SERVER and not E._MudrasJouerF then
    E._MudrasJouerF = E.Mudras.Jouer
    local CLE = E.PREFIXE .. "_Mudra"
    local function Bloque(ply)
        if not ply:Alive() or ply:GetNWBool("Ark_KO", false) then return true end
        if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "jutsu") then return true end
        return ply:InVehicle() or ply:GetMoveType() == MOVETYPE_NOCLIP
    end
    E.Mudras.Jouer = function(ply, code, niveau, gratuit, signes)
        if code ~= "filet" then return E._MudrasJouerF(ply, code, niveau, gratuit, signes) end
        -- 06/12 soir (Mudras V2) : proxy coupe = signes propres invisibles, on prend les mudras communs (sur le vrai modele)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.ProxyActifs and not ARK_MUDRAS_NV2.ProxyActifs() then return E._MudrasJouerF(ply, code, niveau, gratuit, signes) end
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
                E.EtatAnim(ply, { seq = st.seq, t0 = CurTime(), vitesse = 1, boucle = true, fin = M.FONDU * 1.6, fout = M.SORTIE, haut = false })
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

local function JouerSon(nom, pos, vol)
    local chemin = REL .. nom
    SonNV2("raiton/filet", chemin, pos, 90, 100, vol or 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

-- 06/12 : cible bloquee (obstacle, rebord) ou traction trop longue : posee au point d'arrivee devant le lanceur si un joueur y tient
-- et si aucun mur ne separe le lanceur de ce point ; sinon lachee la ou elle est (comme avant)
local function Poser(ply, e, but)
    if not (IsValid(ply) and IsValid(e) and e:IsPlayer() and e:Alive()) then return end
    local c = ply:WorldSpaceCenter()
    for _, dz in ipairs({ 4, 24 }) do
        local p = but + Vector(0, 0, dz)
        if not util.TraceLine({ start = c, endpos = p + Vector(0, 0, 36), mask = MASK_SOLID_BRUSHONLY }).Hit then
            local tr = util.TraceHull({ start = p, endpos = p, mins = e:OBBMins(), maxs = e:OBBMaxs(), mask = MASK_PLAYERSOLID, filter = { e, ply } })
            if not (tr.Hit or tr.StartSolid) then
                e:SetPos(p)
                e:SetVelocity(-e:GetVelocity())
                return true
            end
        end
    end
end

-- depart : main gauche, geste du jeu au tir (repere du lanceur) ; muzzle : decalage du BP, EFF_Root01 (-8 ; 55 ; 108) cm
local function Repere(ply)
    local y = Angle(0, ply:EyeAngles().y, 0)
    return ply:GetPos(), y:Forward(), y:Right()
end

-- rend la direction de tir et la cible verrouillee (ou nil) : celle dont le corps passe le plus pres de la ligne du viseur,
-- a rayon_visee au plus de cette ligne, devant le lanceur et a portee
local function Direction(c, base, portee)
    local ply = c.ply
    local oeil, aim = ply:EyePos(), ply:GetAimVector()
    local tr = util.TraceLine({ start = oeil, endpos = oeil + aim * portee, filter = ply, mask = MASK_SHOT })
    local rayon = tonumber(c.cfg.rayon_visee) or RAYON_VISEE
    local meilleure, ecart = nil, math.huge
    for _, e in ipairs(c:Cibles(base, portee)) do
        local centre = e:WorldSpaceCenter()
        local le_long = (centre - oeil):Dot(aim)
        if le_long > 0 and le_long <= portee then
            -- distance a la ligne du viseur, mesuree sur le segment pieds-tete (un tir aux pieds ou a la tete compte)
            local bas, haut = e:GetPos(), e.EyePos and e:EyePos() or (e:GetPos() + Vector(0, 0, 64))
            local plus_pres = math.huge
            for k = 0, 4 do
                local p = LerpVector(k / 4, bas, haut)
                local proj = oeil + aim * math.max((p - oeil):Dot(aim), 0)
                plus_pres = math.min(plus_pres, p:Distance(proj))
            end
            if plus_pres <= rayon and plus_pres < ecart then meilleure, ecart = e, plus_pres end
        end
    end
    return ((meilleure and meilleure:WorldSpaceCenter() or tr.HitPos) - base):GetNormalized(), meilleure
end

E.Definir("filet", {
    nom = "Raiton : Filet électrique",
    pcf = PCF,
    systemes = { FX.muzzle, FX.corde, PCF .. "_corde_courte", FX.lasso, PCF .. "_corde_fin", PCF .. "_lasso_fin", FX.hit },      -- v14 : fissure noire retiree (l'user, 08/11)
    sons = { S_START, S_SHOT, S_HIT, S_SPARK },
    modeles = { "models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_raiton/anims/arkaia_raiton_filet.mdl" },
    mudras = { "dragon", "serpent" },      -- SetMudras du Raiton_02 de la reference
    gel = false,
    au_sol = true,
    duree_max = 6,
    commun = { chakra = 35, recharge = 25, degats = 100, zone = 150, echelle = 1 },    -- PROVISOIRE
    niveaux = {                                          -- PROVISOIRE : grille D des autres kits
        [1] = { degats = 100 }, [2] = { degats = 110, chakra = 38, recharge = 23 }, [3] = { degats = 120, chakra = 40, recharge = 22 },
        [4] = { degats = 130, chakra = 42, recharge = 20 }, [5] = { degats = 140, chakra = 45, recharge = 18 },
    },

    Lancer = function(c)
        local ply = c.ply
        c:Geler(true)
        c:Anim("arkaia_raiton_filet_jet", false, 1, { fin = 0.02, fout = FOUT, sans_sons = true })
        c:Apres(T_TIR, function(cc)
            local p, f, r = Repere(ply)
            local base = p + f * 35.6 - r * 4.8 + Vector(0, 0, 45.1)
            JouerSon(S_START, p, 0.7)                                                      -- QA v8 : impact noye : -3 dB, ecart de Wwise
            JouerSon(S_SHOT, p, 0.35)                                                      -- Wwise : -6 dB, puis -3 dB
            cc:Fx(FX.muzzle, { pos = base, ang = angle_zero, cp1 = 1, duree = 0.5, libre = true })
            local PORTEE_CAST = tonumber(cc.cfg.portee) or PORTEE                         -- 08/12 : portee max au panel
            local dir, verrou = Direction(cc, base, PORTEE_CAST)
            local l = ents.Create("ark_raiton_lasso")
            if not IsValid(l) then return end
            -- 06/12 : la pointe s'arrete au premier mur (elle traversait tout : cible saisie derriere un mur, puis collee a lui)
            local portee = math.max(0, PORTEE_CAST * util.TraceLine({ start = base, endpos = base + dir * PORTEE_CAST, mask = MASK_SOLID_BRUSHONLY }).Fraction - 4)
            if verrou then portee = PORTEE_CAST end                                          -- verrou : la ligne suit la cible, le mur est regarde a chaque instant
            l:SetPos(base)
            l:Spawn()
            l:Lancer(base, dir, VITESSE, portee)
            cc:Posseder(l)
            -- la pointe avance ; zone a l'impact (regle de l'user : projectile = zone), une touche par cible et par cast
            local t0 = CurTime()
            local nom = "ArkRaitonFilet" .. l:EntIndex()
            timer.Create(nom, 0, 0, function()
                if not IsValid(l) then timer.Remove(nom) return end
                local d = math.min((CurTime() - t0) * VITESSE, portee)
                -- 08/12 : cible verrouillee : la corde la suit (direction remise a jour, dessinee par le client depuis la main) ;
                -- contact des que la pointe a parcouru la distance qui la separe de la cible. Verrou perdu (mort, mur entre la main
                -- et elle) : la corde continue tout droit et s'arrete au premier mur.
                local touche_verrou = false
                if verrou then
                    local vise = IsValid(verrou) and (not verrou.Alive or verrou:Alive()) and verrou:WorldSpaceCenter()
                    local mur = vise and util.TraceLine({ start = base, endpos = vise, mask = MASK_SOLID_BRUSHONLY }).Hit
                    if vise and not mur then
                        dir = (vise - base):GetNormalized()
                        l:SetNWVector("ArkDir", dir)
                        touche_verrou = d >= base:Distance(vise) - 31.5
                        if touche_verrou then d = math.max(base:Distance(vise) - 31.5, 0) end
                    else
                        verrou = nil
                        portee = math.min(portee, math.max(0, PORTEE_CAST * util.TraceLine({ start = base, endpos = base + dir * PORTEE_CAST, mask = MASK_SOLID_BRUSHONLY }).Fraction - 4))
                        d = math.min(d, portee)
                    end
                end
                local tip = base + dir * d
                local cibles = cc:Cibles(tip, 31.5)                                         -- CollisionRadius du jeu : 60 cm
                if #cibles == 0 and d < portee and not touche_verrou then return end
                timer.Remove(nom)
                cc:Fx(FX.hit, { pos = tip, ang = angle_zero, cp1 = 1, duree = 1.0, libre = true })
                timer.Simple(0.05, function() JouerSon(S_HIT, tip, 0.8) end)                -- Wwise : -6 dB ; QA v8 : accent de l'accrochage, ecart
                -- 06/12 (Slayn : « Toute cible saisie doit etre ramenee jusqu'au lanceur ») : CHAQUE joueur touche par la zone est saisi
                -- et ramene (avant : seul cibles[1], les autres prenaient degats et choc sans corde). La prise passe par ARK_CC AVANT les
                -- degats (E.Immobiliser du raccord, « root ») : refusee (immunite, forme colossale, mode staff) ou non-joueur = touche sans corde.
                local prises = {}
                for _, e in ipairs(cc:Cibles(tip, math.max(cc.cfg.zone or 0, 31.5))) do
                    local saisie = e:IsPlayer() and E.Immobiliser(e, ENROULE + 2.0, "prise")      -- 08/12 : prise, pleine duree malgre la tenacite
                    if cc:Toucher(e, { degats = cc.cfg.degats, cle = "filet" }) then
                        JouerSon(S_SPARK, e:GetPos(), 0.5)                                  -- Wwise : -10 dB ; QA v8 : ecart
                        -- M_Beaten_ElectricShock du MDL wOS, tenu pendant la traction
                        E.EtatAnim(e, { seq = "arkaia_raiton_filet_choc", t0 = CurTime(), vitesse = 0.55, boucle = false, fin = 0.12, fout = 0.25, haut = false })      -- QA v10 : l'anim finissait a la coupure : saut de pose en 3 images ; tenue jusqu'a Fin() ; PROVISOIRE
                        if saisie and e:Alive() then prises[#prises + 1] = e end
                    end
                end
                if #prises == 0 then
                    l:Finir(tip)
                    cc:Apres(0.35, function(c2) c2:Geler(false) c2:Fin("fin", true) end)
                    return
                end
                cc.tractions = #prises
                for i, e in ipairs(prises) do
                    local li = l
                    if i > 1 then                                                           -- une corde par cible saisie
                        li = ents.Create("ark_raiton_lasso")
                        if IsValid(li) then
                            li:SetPos(base)
                            li:Spawn()
                            li:Lancer(base, dir, VITESSE, portee)
                            li:SetNWFloat("ArkT0", t0)
                            cc:Posseder(li)
                        end
                    end
                    if IsValid(li) then cc.def.Tirer(cc, li, e, i, #prises) else cc.tractions = cc.tractions - 1 end
                end
                if cc.tractions <= 0 then
                    l:Finir(tip)
                    cc:Apres(0.35, function(c2) c2:Geler(false) c2:Fin("fin", true) end)
                end
            end)
        end)
    end,

    -- lasso : chaque cible saisie (i sur nb) est enroulee, puis ramenee devant le lanceur ; une cible qui meurt ou un cast coupe : la corde se coupe.
    -- 06/12 : plus de coupure a 1,5 s (au-dela de ~1 000 u la cible etait lachee en route) : vitesse selon la distance (900 u/s jusqu'a
    -- 720 u, comme avant ; ~1,6 s pour la portee entiere) ; cible bloquee ou traction trop longue : posee devant le lanceur (Poser).
    -- L'immobilisation (ARK_CC) est posee a la touche, dans Lancer.
    Tirer = function(c, l, e, i, nb)
        local ply, P_ = c.ply, E.PREFIXE
        i, nb = i or 1, nb or 1
        l:Attraper(e, ply)
        -- QA : le bras retombait en pleine traction, trait decroche de la main : geste ralenti tant que la corde tient
        local ea = ply[P_ .. "_Etat"]
        if i == 1 and ea and ea.anim and ea.anim.seq == "arkaia_raiton_filet_jet" then
            local t_anim = (CurTime() - ea.anim.t0) * (ea.anim.vitesse or 1)
            -- verificateur v12 : statue 0,72 s : le bras revient des l'accroche
            E.EtatAnim(ply, { seq = ea.anim.seq, t0 = CurTime() - t_anim / V_ENROULE, vitesse = V_ENROULE, boucle = false, fin = 0.03, fout = FOUT, haut = false })
            c.geste_lent = { t = t_anim, t0 = CurTime(), v = V_ENROULE }
        end
        local decal = (i - (nb + 1) / 2) * 70          -- plusieurs cibles : cote a cote devant le lanceur, pas l'une dans l'autre
        c:Apres(ENROULE, function(cc)
            local t0 = CurTime()
            local g = cc.geste_lent
            if i == 1 and g and IsValid(ply) then
                local t_a = g.t + (CurTime() - g.t0) * g.v
                E.EtatAnim(ply, { seq = "arkaia_raiton_filet_jet", t0 = CurTime() - t_a / V_GESTE, vitesse = V_GESTE, boucle = false, fin = 0.05, fout = FOUT, haut = false })
                cc.geste_lent = { t = t_a, t0 = CurTime(), v = V_GESTE }
                local reste_ = (t_a - T_MENTON) / -V_GESTE
                if reste_ > 0 then
                    cc:Apres(reste_, function()
                        if IsValid(ply) and not cc.pull_fini then E.EtatAnim(ply, { seq = "arkaia_raiton_filet_jet", t0 = CurTime() - T_MENTON / 0.01, vitesse = 0.01, boucle = false, fin = 0.05, fout = FOUT, haut = false }) end
                    end)
                end
            end
            -- verificateur v12 : traction muette : etincelle reprise tous les 0,22 s ; ecart des volumes de Wwise, non ecoute ; PROVISOIRE
            local fini = false
            local nomS = "ArkRaitonTension" .. l:EntIndex()
            timer.Create(nomS, 0.22, 7, function()
                if not IsValid(l) or fini then timer.Remove(nomS) return end
                JouerSon(S_SPARK, IsValid(e) and e:GetPos() or l:GetPos(), 0.3)
            end)
            local nom = "ArkRaitonTire" .. l:EntIndex()
            local n0, n_vu, t_vu
            local function Fin(but)
                timer.Remove(nom)
                if fini then return end
                fini = true
                if not IsValid(l) then return end
                if IsValid(e) then e[P_ .. "_Recul"] = nil end
                if but then Poser(ply, e, but) end
                l:Finir(IsValid(e) and e:WorldSpaceCenter() or l:GetPos())
                JouerSon(S_HIT, IsValid(e) and e:GetPos() or l:GetPos(), 0.55)      -- verificateur v12 : coupure muette : claquement ; PROVISOIRE
                if IsValid(e) then
                    e[P_ .. "_Immo"] = CurTime() + 0.4      -- PROVISOIRE
                    timer.Simple(0.15, function()
                        local s = IsValid(e) and e[P_ .. "_Etat"]
                        if s and s.anim and s.anim.seq == "arkaia_raiton_filet_choc" then E.EtatAnim(e, nil, 0.3) end
                    end)
                end
                cc.tractions = (cc.tractions or 1) - 1
                if cc.tractions > 0 then return end                     -- la derniere corde rendue finit le cast
                cc.pull_fini = true
                if IsValid(ply) then E.EtatAnim(ply, nil, FOUT) end      -- verificateur v12 : gel de fin 0,37 s
                -- QA v11 : x 1,7 = pivot brusque, debout inerte : pendant la traction le geste se rejoue a l'envers, le bras revient vers le corps ; retour au repos en fondu a la coupure
                cc:Apres(FOUT, function(c2)
                    c2:Geler(false)
                    c2:Fin("fin", true)
                end)
            end
            timer.Create(nom, 0, 0, function()
                if fini or not IsValid(l) then timer.Remove(nom) return end
                if not IsValid(e) or not e:Alive() or not IsValid(ply) or not ply:Alive() then return Fin() end
                local a = Angle(0, ply:EyeAngles().y, 0)
                local but = ply:GetPos() + a:Forward() * ARRET + a:Right() * decal
                local v = but - e:GetPos()
                v.z = 0
                local n = v:Length()
                if n < 4 then return Fin() end
                local t = CurTime() - t0
                n0 = n0 or n
                if not n_vu or n_vu - n > 8 then n_vu, t_vu = n, CurTime() end
                if CurTime() - t_vu > 0.35 or t > T_TIRE_MAX then return Fin(but) end      -- bloquee (obstacle) ou trop longue : posee devant le lanceur
                local vmax = math.Clamp(n0 * 1.25, V_TIRE, V_TIRE_MAX)
                e[P_ .. "_SansPoussee"] = nil
                e[P_ .. "_Recul"] = { fin = CurTime() + 0.06, v = v / n * math.min(100 + t * 2400 * vmax / V_TIRE, n * 10, vmax) }
            end)
        end)
    end,
})

