-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/sorts/b.lua
-- b.lua (25/11/2026) : Katon rang B « Eruption en chaine » (choisi par Toshi) en FEU UNI (matiere Genshin) : signes, paume au sol, le sol se fend en ligne de feu,
-- les geysers jaillissent un par un, le dernier est geant. 26/11 : dessin FIRE BALL (textures du pack Fab, cl_fb.lua).
-- 26/11 (13 h) : TOUT le feu passe par la bibliotheque Fire Ball (cl_fireball.lua) + primitives cl_fbx_b.lua ; gameplay et minutages inchanges
-- (version d'avant : _travail_v/avant_fb_tout/b.lua).
-- 19/12/2026 : l'ancien B (eruption en chaine, joue seulement si D.ENDAN valait nil) est retire, avec ses geysers
-- et la bibliotheque cl_fbx_b.lua : D.ENDAN est toujours pose, seul l'Endan reste, dessine par cl_feu_storm.lua.
local S = ARK_KATON_KT
local function SonR(e, nom, niv, pitch, vol) local N = ARK_NV2 S.Son(e, nom, (N and N.NiveauSon) and N.NiveauSon("katon/b", niv or 85) or niv, pitch, vol) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang (ark_nv2/sh_portee_sons.lua)
local D = { duree = 6.6, retard = 0.1 }
S.SORTS.b = D
local Z = Vector(0, 0, 1)
-- 27/11 ENDAN (Toshi : « Balle de Jiraiya (Endan) : une grosse balle de feu, puis explosion et feu au sol. ok ») : nouveau gameplay du B
-- (rendu Storm, cl_feu_storm.lua) : grosse balle de feu crachee vers le point vise, explosion de zone a l'impact, FEU AU SOL qui brule
-- (degats par tic). Valeurs PROVISOIRES.
D.ENDAN = { T_TIR = 0.35, V = 850,                     -- V2 : 1150 -> 850 u/s (Toshi : « on reconnais meme pas la boule »)
     PORTEE = 1700, R_EXP = 230, DMG_EXP = 30, R_SOL = 190, DUREE_SOL = 3.3, DMG_TIC = 4, TIC = 0.5 }
-- Arkaia 06/12 (ARKA : « endan les degas ne change pas sur le panel ») : `damage` de l'arbre etait le TOTAL explosion + feu au
-- sol (S.Montant, MAX_KIT 54) ; or l'explosion projette la cible HORS du feu au sol : elle ne prenait que 30/54 du chiffre du
-- panel. Desormais `damage` = degats de l'explosion (ce que prend la cible touchee) et `degats_sol` = degats d'un tic du feu
-- au sol (un tic / 0,5 s pendant 3,3 s), reglables a part au panel. Sans raccord (commandes de banc) : montants du kit.
local function DegatsExplosion(e) return S.Valeur(e, "damage", nil) or D.ENDAN.DMG_EXP end
local function DegatsSol(e) return S.Valeur(e, "degats_sol", nil) or D.ENDAN.DMG_TIC end
-- 08/12 (Toshi : vitesse de la boule et rayon de l'explosion au panel) : vitesse lue au depart (vitesse_boule), portee par C2.y
-- jusqu'au client (meme instant d'explosion des deux cotes) ; 0 = entite d'avant : vitesse du kit
local function TempsEndan(e)
    local c2 = e:GetC2()
    local d, v = c2.x, c2.y
    if not v or v <= 0 then v = D.ENDAN.V end
    local ti = D.ENDAN.T_TIR + d / v
    return d, ti
end
D.TempsEndan = TempsEndan
if SERVER then
    -- 26/11 anims de lancer (ark_mudras_local, sh_lancers.lua) : pendant l'anim de lancer du lanceur, pas de geste GMod ;
    -- sans cet addon (ou mudras coupes) : gestes d'avant
    local function Geste(p, act, d)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.LancerEnCours and ARK_MUDRAS_NV2.LancerEnCours(p) then return end
        S.Geste(p, act, d)
    end
    -- Arkaia : chemin commun des degats (S.Degats, jutsu_id nv2_katon_endan), montants de l'arbre (DegatsExplosion,
    -- DegatsSol) ; `sol` = feu au sol, compte comme un tick de DoT.
    local function Brule(e, b, dg_, pos, sol)
        S.Degats(e:GetLanceur(), e, b, dg_, e:GetSort(), pos, sol)
    end
    local function PreparerEndan(e, p)
        local N = D.ENDAN
        local o, f = p:EyePos(), p:GetAimVector()
        local tr = util.TraceHull({ start = o, endpos = o + f * N.PORTEE, filter = p, mins = Vector(-20, -20, -20), maxs = Vector(20, 20, 20), mask = MASK_SHOT })
        local fin = tr.HitPos
        if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC()) then fin = tr.Entity:WorldSpaceCenter() end
        e:SetC1(fin)
        e:SetC2(Vector(math.max((fin - o):Length(), 60), math.max(S.Valeur(e, "vitesse_boule", N.V), 50), 0))
        local y = fin - p:GetPos()
        e:SetCap(Angle(0, math.deg(math.atan2(y.y, y.x)), 0))
        local d, ti = TempsEndan(e)
        -- 06/12 soir : geste GMod seulement sans le crachat du lanceur (il le recouvrait : Endan sans anim)
        Geste(p, ACT_GMOD_GESTURE_ITEM_THROW or ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE, 0.5)
        timer.Simple(N.T_TIR, function() if IsValid(p) then SonR(p, "fireball_1.wav", 95, 80, 1) SonR(p, "brulure_a.wav", 90, 100, 0.8) end end)
        timer.Simple(ti, function() if IsValid(e) then SonR(e, "explosion_0.wav", 112, 80, 1) SonR(e, "explosion_2.wav", 104, 92, 1) SonR(e, "brulure_b.wav", 98, 92, 1) end end)
    end
    local function PenserEndan(e, t)
        local N = D.ENDAN
        local d, ti = TempsEndan(e)
        local c = e:GetC1()
        if t >= ti and not e.Boum then                                  -- explosion de zone : degats + projection
            e.Boum = true
            local rExp = S.Valeur(e, "rayon_explosion", N.R_EXP)
            local function DansExplosion(b) return (b:WorldSpaceCenter() - c):Length() < rExp end   -- 19/12
            for _, b in ipairs(S.Victimes(e:GetLanceur(), DansExplosion)) do
                local v = b:WorldSpaceCenter() - c
                if v:Length() < rExp then          -- 08/12 : rayon au panel
                    v.z = 0
                    v:Normalize()
                    -- Arkaia : degats d'abord (le chemin commun peut toucher a la vitesse), puis projection soumise a ARK_CC.
                    Brule(e, b, DegatsExplosion(e), c)
                    S.Lever(e, b, v * 300 + Z * 420)
                end
            end
        end
        if e.Boum and t < ti + N.DUREE_SOL and t >= (e.ProchainTic or ti + N.TIC) then   -- feu au sol : degats par tic
            e.ProchainTic = t + N.TIC
            local tr = util.TraceLine({ start = c + Z * 8, endpos = c - Z * 400, mask = MASK_SOLID_BRUSHONLY })
            local sol = tr.Hit and tr.HitPos or c
            local function DansSol(b)                                       -- 19/12 : zone du feu au sol
                local v = b:GetPos() - sol
                return Vector(v.x, v.y, 0):Length() < N.R_SOL and math.abs(v.z) < 90
            end
            for _, b in ipairs(S.Victimes(e:GetLanceur(), DansSol)) do
                local v = b:GetPos() - sol
                if Vector(v.x, v.y, 0):Length() < N.R_SOL and math.abs(v.z) < 90 then Brule(e, b, DegatsSol(e), sol, true) end
            end
        end
    end
    function D.Preparer(e, p) return PreparerEndan(e, p) end
    function D.Penser(e, t) return PenserEndan(e, t) end
    return
end
-- Le B se dessine dans cl_feu_storm.lua (S.DessinerBStorm).
function D.Dessiner(e, t, cam)
    if S.DessinerBStorm then return S.DessinerBStorm(e, t, cam) end
end

