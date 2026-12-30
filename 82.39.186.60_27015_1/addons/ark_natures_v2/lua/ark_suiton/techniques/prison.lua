-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_suiton/techniques/prison.lua
-- Suiton : Prison aqueuse (Water Prison Jutsu) - kit Suiton, rang C, PROTOTYPE LOCAL pc1 (21/11/2026, user : « Allez part sur la rang c »).
-- Source : Shinobi Striker, Zabuza D25NJ2 (SPEC_SUITON.md 3.2 ; inventaire D:\ss_suiton\inventaire\C_prison_aqueuse.txt).
-- Gameplay (SPEC 3.2 + decisions de Core du 21/11) : signes Suiton_04 {cheval, chien, lievre} -> une POUSSEE D'EAU part vers le point
-- vise (le lanceur reste sur place ; vitesse de la charge du jeu 1 155 u/s, rayon de touche 42 u, 1,3 s au plus) -> a la touche (joueur,
-- decor ou fin de course), UNE BULLE PAR JOUEUR dans 250 u du point de touche (entite ark_suiton_prison) : l'eau se referme (0,6 s),
-- la victime flotte immobile dedans, VISIBLE, 3 s (PROVISOIRE), puis la bulle eclate en gerbe d'ecume + gouttes et la victime retombe.
-- ADAPTATIONS (nommees) :
--   - charge au corps a corps du jeu REMPLACEE par une poussee d'eau (le lanceur reste sur place) ; PAS de clone d'eau de Zabuza ;
--   - geste : 3 mudras puis un geste de bras tendu (geste de base GMod ACT_SIGNAL_FORWARD) ;
--   - DA = famille de la Bruine D validee (bd19, facon Kama RP) : poussee = jet de la Bruine (plus gros) ; bulle = filet d'ecume ouvert,
--     eau translucide (textures_prison.py) ; maillages / Cascade SS non extraits (MANQUANT, D:\ss_suiton\MANQUANT_SUITON_C.md) ;
--   - victime : anim de touche du kit au ralenti (les anims CustomMan_*D25NJ2* ne sont pas dans le kit local) ;
--   - son : S_waterHit de la Bruine (Wwise Play_Ninjutsu_D25NJ2_Start / _End non convertis : MANQUANT).
-- pc4 (user : « faut que sa touche que 1 seule personne ») : UNE SEULE CIBLE : le 1er joueur touche par la poussee, sinon le joueur
-- vise s'il est a moins de 120 u du point d'arrivee ; plus de zone de 250 u. Socle d'eau au sol et sphere 3D : ark_suiton_prison.
-- *** PROVISOIRE *** : degats (une touche par victime, a la capture), zone, duree de prison, chakra, recharge, niveaux, portee.

local E = ARK_SUITON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PCF = "arkaia_storm_suiton_prison"
local FX_POUSSE, FX_TOUCHE = PCF .. "_pousse", PCF .. "_touche"
local ZONE = 250                -- u autour du point de touche (decision de Core, PROVISOIRE)
local PORTEE = 1200             -- PROVISOIRE : visee sans cible
local ECH_POUSSE = 1.7          -- CP1 : jet de la Bruine x 1,7 (poussee d'eau)
local S_WATERHIT = "s_waterhit.wav"

ARK_SUITON_RANGS = ARK_SUITON_RANGS or {}
ARK_SUITON_RANGS["prison"] = {
    name = "Suiton : Prison aqueuse", kit = "suiton", rank = "C", prereq_grade = "genin", max_level = 5, skill_point_cost = 2, category = "Suiton",
    provisoire = true,                                   -- PROVISOIRE : grille C des autres kits ; une touche par victime
    puissance = { degats = 50, zone = ZONE, portee = PORTEE, prison = 3.0 },
    levels = {
        [1] = { chakra_cost = 50, cooldown = 30, chakra = 50, recharge = 30, degats = 50 },
        [2] = { chakra_cost = 53, cooldown = 28, chakra = 53, recharge = 28, degats = 54 },
        [3] = { chakra_cost = 56, cooldown = 27, chakra = 56, recharge = 27, degats = 58 },
        [4] = { chakra_cost = 58, cooldown = 25, chakra = 58, recharge = 25, degats = 62 },
        [5] = { chakra_cost = 60, cooldown = 23, chakra = 60, recharge = 23, degats = 66 },
    },
}

local function JouerSon(nom, pos, vol)
    local chemin = E.CheminSon("bruine", nom)
    SonNV2("suiton/prison", chemin, pos, 80, 100, vol or 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

-- geste de bras tendu vers l'avant (sequence de base du modele joueur), joue chez les clients dans le slot de geste du kit
local function GestePoussee(ply)
    -- 06/12 soir (Slayn : gestes GMod a remplacer) : geste de reference sur le vrai modele (paume poussee vers la cible), sinon le geste d'avant
    local MN = ARK_MUDRAS_NV2
    local w = MN and MN.GesteWos and MN.GesteWos(ply, "airpalm")
    if w then return w end
    local nom
    for _, act in ipairs({ ACT_SIGNAL_FORWARD, ACT_GMOD_GESTURE_ITEM_THROW, ACT_HL2MP_GESTURE_RANGE_ATTACK_GRENADE }) do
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

E.Definir("prison", {
    nom = "Suiton : Prison aqueuse",
    pcf = PCF,
    systemes = { FX_POUSSE, FX_POUSSE .. "_fx", FX_TOUCHE, PCF .. "_forme", PCF .. "_gouttes", PCF .. "_eclat" },
    sons = { S_WATERHIT },
    dossier_sons = "bruine",
    modeles = { "models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_garde.mdl",
                "models/slayn/arkaia/arkaia_storm/suiton_bruine/arkaia_storm_suiton_bruine_bulle3d.mdl",
                "models/slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_sphere.mdl" },     -- pc4 : sphere fine
    mudras = { "cheval", "chien", "lievre" },              -- SetMudras du Suiton_04 de la reference (rang C = 3 signes)
    gel = false,
    duree_max = 3,
    commun = { chakra = 50, recharge = 30, degats = 50, zone = ZONE, prison = 3.0 },     -- PROVISOIRE
    niveaux = {
        [1] = { degats = 50 }, [2] = { degats = 54, chakra = 53, recharge = 28 }, [3] = { degats = 58, chakra = 56, recharge = 27 },
        [4] = { degats = 62, chakra = 58, recharge = 25 }, [5] = { degats = 66, chakra = 60, recharge = 23 },
    },

    Lancer = function(c)
        local ply = c.ply
        c:Journal("geste %s", tostring(GestePoussee(ply)))
        local a = Angle(0, ply:EyeAngles().y, 0)
        local aim, oeil = ply:GetAimVector(), ply:EyePos()
        local cible = c:CibleVisee(20, PORTEE)
        local but
        if IsValid(cible) then
            but = cible:WorldSpaceCenter()
        else
            local tr = util.TraceLine({ start = oeil, endpos = oeil + aim * PORTEE, filter = ply, mask = MASK_SOLID_BRUSHONLY })
            but = tr.Hit and tr.HitPos or (oeil + aim * PORTEE)
        end
        -- depart : devant la main (bras tendu), a hauteur de poitrine
        local depart = ply:GetPos() + a:Forward() * 34 + Vector(0, 0, 50)
        local dir = (but - depart):GetNormalized()
        local fait = false

        local function Capturer(cc, pos, dir_, victime)
            if fait then return end
            fait = true
            if IsValid(victime) then E.FxLibre(FX_TOUCHE, pos, (dir_ or dir):Angle(), 1.2, 1.3) end
            JouerSon(S_WATERHIT, pos, 1)
            -- pc4 : UNE SEULE victime (le joueur touche, sinon le joueur vise s'il est tout pres du point d'arrivee)
            local liste = {}
            if IsValid(victime) then liste[1] = victime
            elseif IsValid(cible) and cible:GetPos():Distance(pos) <= 120 then liste[1] = cible end
            local noms = {}
            for _, e in ipairs(liste) do
                if cc:Toucher(e, { degats = cc.cfg.degats or 50, cle = "prison" }) then
                    E.PrisonEau({ victime = e, lanceur = ply, duree = cc.cfg.prison or 3.0 })
                    noms[#noms + 1] = e:IsPlayer() and e:Nick() or e:GetClass()
                end
            end
            cc:Journal("prison (cible unique) : %d victime : %s", #noms, table.concat(noms, ", "))
            cc:Apres(0.1, function(c3) c3:Fin("touche", true) end)
        end

        JouerSon(S_WATERHIT, depart, 0.8)
        local g = E.Pousse({
            depart = depart, vel = dir * E.POUSSE.vitesse, lanceur = ply, cible = cible,
            guide = IsValid(cible), assure = IsValid(cible), ech = ECH_POUSSE,
            SurImpact = function(ent, pos, d, victime, sol) Capturer(c, pos, d, victime) end,
            SurFin = function(ent, pos) Capturer(c, pos or ent:GetPos(), dir, nil) end,
        })
        c:Posseder(g, true)
    end,
})

