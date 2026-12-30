-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/sorts/a.lua
-- a.lua (25/11/2026) : Katon rang A « Tsunami de flammes » (choisi par Toshi) : souffle qui gonfle en une vague geante, la crete deferle et emporte tout. 26/11 : DA finale = elements du Katon de reference (K05 / K07) aux couleurs et a la lumiere UE5 (cl_fbx_a.lua).
local S = ARK_KATON_KT
local function SonR(e, nom, niv, pitch, vol) local N = ARK_NV2 S.Son(e, nom, (N and N.NiveauSon) and N.NiveauSon("katon/a", niv or 85) or niv, pitch, vol) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang (ark_nv2/sh_portee_sons.lua)
local D = { duree = 6.8, retard = 0.1 }
S.SORTS.a = D
local sin, cos, sqrt, floor, max, min, exp, pi, abs = math.sin, math.cos, math.sqrt, math.floor, math.max, math.min, math.exp, math.pi, math.abs
local Z = Vector(0, 0, 1)
local T_B, D_B, V, PORT = 0.70, 1.55, 860, 2150                      -- souffle, duree du souffle, vitesse de la vague, portee
local function Base(e)
    local f = e:GetCap():Forward()
    return f, Vector(f.y, -f.x, 0)
end
local function Front(t) local a = max(t - T_B, 0) return min(60 + V * a * (1 - 0.10 * min(a / 2.5, 1)), PORT) end
local function Larg(d) return 70 + 0.46 * d end
-- 27/11 GOKA MEKKYAKU (Storm, Toshi : A = « Tsunami de flammes » de Madara, brule tout puis feu au sol) : gameplay du Tsunami GARDE
-- (vague 860 u/s jusqu'a 2150 u, zone en cone, emporte puis jette ; lanceur libre de bouger) + BRULURE : degats de feu au 1er contact
-- de la vague, puis FEU AU SOL sur toute la zone balayee (degats par tic). Valeurs PROVISOIRES. D.MEKKYAKU = nil : sans degats (avant).
D.MEKKYAKU = { DMG_VAGUE = 45, T_SOL = 3.2, DMG_TIC = 5, TIC = 0.5 }
D.FRONT, D.LARG, D.T_B, D.PORT, D.V = Front, Larg, T_B, PORT, V
D.TFIN = T_B + 2.75
-- =================================================================================================================================
-- 28/11 A V2 = GRAND SOUFFLE DE FEU de la reference (Toshi : « La rang A reprend le grand souffle de feux de la reference ») : Katon_09
-- « Embrasement supreme » DEJA PORTE (ark_natures, D:\gmod_addons_parking\addons_parking_vfx\ark_natures\lua\ark_nt\natures\Katon.lua,
-- l. 1062-1446, LECTURE SEULE) rejoue ici : meme forme, meme duree, meme trajet, meme gameplay ; seule la DA change (systemes d'origine
-- recopies dans particles\arkaia_katon_zk_da.pcf, textures remappees sur le feu Katon valide D / C / B :
-- outil local convertir_souffle_da.py ; rendu : cl_feu_storm.lua S.DessinerASouffle).
--   La reference : anim GiantFlameBombs Start, Wait(0,9) -> Start_Final (bouffee), S_Final (le souffle, suit le tangage de la visee et le lacet
--   du perso), Effect_Final (autour du lanceur) ; souffle TENU jusqu'a Duration = 5 s ; HitBox en ligne (demi-tailles 1400 x 150 x 150 cm,
--   de la bouche vers l'avant) : DamagePerTick 5 toutes les 200 ms + brulure Katon (3 s, 5 / s) + PROJECTION (avant de la visee x 3500 +
--   haut 800, une fois / 3 s par cible) ; apres 1 s, grande boite (demi 1800 x 2600 x 800 cm) au bout de la ligne : degats + brulure seuls.
--   Unites du portage : cm d'Unreal x 0,453 (sh_ark_nt_config.lua), GetLocation = pieds + 88 cm.
-- Ecarts (regle de Toshi « sans entrave ») : PAS de Canalisation : le lanceur marche, saute et tourne pendant le souffle ; le souffle suit
-- sa visee en temps reel (lacet ET tangage) ; geste GiantFlameBombs joue sur le haut du corps (ark_mudras_local, mode auto). Souffle tenu
-- 5 s (pas de touche relachee dans le kit). Immunites du lanceur non rejouees.
-- INTERRUPTEUR : convar serveur ark_katon_a = souffle (defaut, ce souffle) | tsunami (V1 Storm Goka Mekkyaku / rendu d'avant selon
-- ark_katon_a_rendu).
-- Arkaia (natures V2) : plus de convars ark_katon_a ni ark_katon_a_forme ; leurs valeurs par defaut sont figees (souffle de la reference,
-- forme d'origine). Le tsunami, la forme barrage et leurs rendus ne sont plus atteints (assets non livres).
local A_MODE, A_FORME = "souffle", "origine"
local U = 0.453
D.ZK = {
    T_SOUF = 0.9, DUREE = 5.0,                                   -- Wait(0.9) ; Duration
    BOUCHE = Vector(60 * U, 0, (88 + 30) * U),                   -- S_Final : GetLocation + avant 60 + haut 30 (cm)
    DEPART = Vector(80 * U, 0, (88 + 30) * U), EFFET = Vector(20 * U, 0, (88 + 30) * U),
    LIGNE_L = 2800 * U, LIGNE_L_BAR = 2150, LIGNE_R = 150 * U,   -- V10 : ligne de la reference (forme origine) ; 2 150 u (forme barrage)                          -- V8 : le jet va jusqu'au barrage (reference : 2800 cm)
                          -- ligne : 50 -> 2850 cm devant, demi-largeur / hauteur 150 cm
    BOITE_C = 4650 * U, BOITE = Vector(1800 * U, 2600 * U, 800 * U), T_BOITE = 1.0,
    BAR_D = 2150, BAR_EP = 600, BAR_W = 2100,   -- V9 : mur epais (naissances -450 / +350 u)
    BAR_T0 = 0.68, BAR_TW = 1.0, BAR_H = 700,   -- V8 : BARRAGE en bande (dessin de Toshi) a la pointe du jet
    DMG = 5, TIC = 0.2, BRULE_T = 3, BRULE_DMG = 5, PROJ_H = 3500 * U, PROJ_V = 800 * U, CD_PROJ = 3, RECUL = false,   -- V6 : RECUL = false
}
D.duree = 6.8
-- Arkaia : total du kit (souffle de la reference) pour une cible restee dans le souffle : 25 touches de 5 (une / 0,2 s pendant 5 s)
-- + 8 tics de brulure de 5 (5 pendant, 3 apres) ; le `damage` de l'arbre le remplace (S.Montant).
D.MAX_KIT = 165
function D.ModeZK(e) return e and e.GetC4 and e:GetC4().x == 1 end
-- programme de lancer (ark_mudras_local, haut du corps en mode auto) : GiantFlameBombs Start (sortie a 1,20 s = le souffle part), Loop
-- tenu pendant les 5 s, End ; avance = lancer() -> souffle (T0 = lancer() + 0,1 ; Wait 0,9)
local TECH_ZK = { avance = 1.00, segs = { { a = "gfb_start" }, { a = "gfb_loop", tau = 1.00, gel = { 0.18, 4.66 } }, { a = "gfb_end", tau = 6.00 } } }
local function AppliquerTech()
    local M = ARK_MUDRAS_NV2
    if not (M and M.TECH and M.TECH.katon and M.LANCERS and M.LANCERS.gfb_start) then return end
    D.TECH_AVANT = D.TECH_AVANT or M.TECH.katon.A
    M.TECH.katon.A = (A_MODE == "souffle") and TECH_ZK or D.TECH_AVANT
end
D.AppliquerTech = AppliquerTech
hook.Add("InitPostEntity", "ArkKatonKT_A_Tech", AppliquerTech)
timer.Simple(0, AppliquerTech)
-- Arkaia : plus de rappel sur la convar ark_katon_a (retiree, A_MODE fige).
-- Arkaia (06/12/2026, Slayn : « Pendant toute la duree du souffle, ralentir les deplacements du lanceur, maintenir sa posture de
-- souffle et ralentir la rotation de sa visee [...] reculer la camera pour que le joueur voie jusqu'ou il porte ») : fenetre du
-- souffle posee sur le lanceur (NW ArkKatonSouffleDe / ArkKatonSouffleA, CurTime), lue par les deux royaumes (mouvement predit).
--   VITESSE : vitesse max x ; SENSI : sensibilite de la souris x (visee qui tourne lentement) ; RECUL : camera reculee (u, a plat).
D.SOUFFLE = { VITESSE = 0.35, SENSI = 0.3, RECUL = 560 }
local function Souffle(p)
    if not IsValid(p) then return false end
    local now = CurTime()
    return p:GetNWFloat("ArkKatonSouffleA", 0) > now and p:GetNWFloat("ArkKatonSouffleDe", 0) <= now
end
D.Souffle = Souffle
hook.Add("SetupMove", "ArkKatonKT_SouffleA", function(p, mv)
    if not Souffle(p) then return end
    local k = D.SOUFFLE.VITESSE
    mv:SetMaxSpeed(mv:GetMaxSpeed() * k)
    mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * k)
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP + IN_DUCK)))     -- posture tenue : ni saut ni accroupi pendant le souffle
end)
if CLIENT then
    hook.Add("AdjustMouseSensitivity", "ArkKatonKT_SouffleA", function()
        if Souffle(LocalPlayer()) then return D.SOUFFLE.SENSI end
    end)
    ARK_CAM_RECUL = ARK_CAM_RECUL or {}
    ARK_CAM_RECUL.katon_embrasement = function(ply) return Souffle(ply) and D.SOUFFLE.RECUL or 0 end
end
if SERVER and not S.LancerAvantZK then
    S.LancerAvantZK = S.Lancer
    function S.Lancer(p, quoi, sans_mudras, niveau)                       -- Arkaia : le niveau du lanceur suit
        if quoi == "a" then AppliquerTech() end
        return S.LancerAvantZK(p, quoi, sans_mudras, niveau)
    end
end
if SERVER then
    -- 26/11 anims de lancer (ark_mudras_local, sh_lancers.lua) : pendant l'anim de lancer du lanceur, pas de geste GMod ;
    -- sans cet addon (ou mudras coupes) : gestes d'avant
    local function Geste(p, act, d)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.LancerEnCours and ARK_MUDRAS_NV2.LancerEnCours(p) then return end
        S.Geste(p, act, d)
    end
    -- Arkaia : chemin commun des degats (S.Degats, jutsu_id nv2_katon_embrasement), montant a l'echelle de l'arbre
    -- (S.Montant) ; `dot` = feu au sol, tick de DoT.
    local function Brule(e, b, dg_, pos, dot)
        S.Degats(e:GetLanceur(), e, b, S.Montant(e, dg_), e:GetSort(), pos, dot)
    end
    -- feu au sol (Mekkyaku) : zone deja balayee par la vague (0 < x < front - 120, |y| < largeur), au sol ; degats par tic
    local function FeuSol(e, t, f, r, o)
        local N = D.MEKKYAKU
        if not N or t < T_B + 0.4 or t > D.TFIN + N.T_SOL then return end
        if t < (e.ProchainTic or 0) then return end
        e.ProchainTic = t + N.TIC
        local d = Front(t) - 120
        for _, b in ipairs(S.Victimes(e:GetLanceur())) do
            local v = b:GetPos() - o
            local x, y = v:Dot(f), abs(v:Dot(r))
            if x > 0 and x < d and y < Larg(x) and abs(v.z) < 140 and b:IsOnGround() then Brule(e, b, N.DMG_TIC, b:GetPos(), true) end
        end
    end
    local function PreparerTsunami(e, p)
        e.Fait, e.Jete, e.Refuse = {}, {}, {}                                -- Arkaia : e.Refuse (controle refuse par ARK_CC)
        Geste(p, ACT_GMOD_GESTURE_ITEM_PLACE, 0.6)
        timer.Simple(T_B + 0.1, function()
            if not IsValid(p) then return end
            SonR(p, "fireball_1.wav", 100, 62, 1)
            SonR(p, "explosion_2.wav", 104, 66, 1)
            SonR(p, "brulure_a.wav", 100, 80, 1)
        end)
        timer.Simple(T_B + 1.0, function() if IsValid(e) then SonR(e, "brulure_b.wav", 104, 72, 1) SonR(e, "explosion_0.wav", 108, 60, 0.9) end end)
        timer.Simple(T_B + 2.3, function() if IsValid(e) then SonR(e, "explosion_1.wav", 110, 62, 1) end end)
    end
    local function PenserTsunami(e, t)
        local f, r = Base(e)
        local o = e:GetDepart()
        local d = Front(t)
        for _, b in ipairs(S.Victimes(e:GetLanceur())) do
            local v = b:GetPos() - o
            local x, y = v:Dot(f), abs(v:Dot(r))
            if t > T_B + 0.1 and y < Larg(d) and v.z < 480 then
                if d < PORT - 20 and x > d - 260 and x < d + 70 then                 -- emporte par la vague
                    -- Arkaia : degats d'abord, puis emporte = controle ARK_CC (S.Lever) ; refuse une fois = ni emporte ni jete.
                    if D.MEKKYAKU and not e.Fait[b] then Brule(e, b, D.MEKKYAKU.DMG_VAGUE, b:GetPos()) end
                    e.Fait[b] = true
                    if not e.Refuse[b] and not S.Lever(e, b, f * (V * 1.02) + Z * (x > d - 60 and 130 or 40)) then e.Refuse[b] = true end
                elseif d >= PORT - 20 and e.Fait[b] and not e.Jete[b] and not e.Refuse[b] then
                    e.Jete[b] = true
                    S.Projeter(b, f * 520 + Z * 620, e:GetLanceur())
                end
            end
        end
        FeuSol(e, t, f, r, o)
    end
    -- ===================== souffle de la reference (Katon_09) : serveur
    local Z9 = D.ZK
    -- bouche et visee du lanceur (S_Final : GetLocation + avant 60 + haut 30 cm, rotation = tangage de la visee, lacet du perso)
    local function Visee(p)
        local a = p:EyeAngles()
        local y = Angle(0, a.y, 0)
        local o = p:GetPos() + y:Forward() * Z9.BOUCHE.x + Vector(0, 0, Z9.BOUCHE.z)
        local ang = Angle(a.p, a.y, 0)
        return o, ang:Forward(), ang:Right(), ang:Up()
    end
    D.ViseeZK = Visee
    -- passif KatonBurn (nanos\passifs\katon_burn.lua du portage) : 1 degat de nDamage par seconde pendant nTime, rafraichi a chaque touche
    local function BruleKaton(e, b, lan)
        local fin = CurTime() + Z9.BRULE_T
        b.ArkKatonBrule = b.ArkKatonBrule or {}
        local st = b.ArkKatonBrule
        st.fin, st.lan, st.e = fin, lan, e
        st.n = S.Montant(e, Z9.BRULE_DMG)                                       -- Arkaia : tic a l'echelle de l'arbre
        if st.actif then return end
        st.actif = true
        local nom = "ArkKatonBrule_" .. b:EntIndex()
        timer.Create(nom, 1, 0, function()
            if not IsValid(b) or not b:Alive() or CurTime() > st.fin + 0.05 then st.actif = false timer.Remove(nom) return end
            -- Arkaia : brulure = tick de DoT par le chemin commun (S.Degats), meme apres la fin de l'entite.
            if IsValid(st.e) or IsValid(st.lan) then
                S.Degats(st.lan, IsValid(st.e) and st.e or st.lan, b, st.n or Z9.BRULE_DMG, "a", b:GetPos(), true)
            end
        end)
    end
    -- SKILL:OnHit(pVictim, bCharge) : degats, brulure, projection (ligne seulement, pas deja projete, une fois / 3 s)
    local function Toucher(e, b, charge, dir)
        Brule(e, b, Z9.DMG, b:WorldSpaceCenter())
        BruleKaton(e, b, e:GetLanceur())
        if Z9.RECUL and charge and (b.ArkKatonZkProj or 0) < CurTime() then        -- V6 (Toshi : « Il faut pas que ca repousse ») : plus de projection
            b.ArkKatonZkProj = CurTime() + Z9.CD_PROJ
            S.Lever(e, b, dir * Z9.PROJ_H + Z * Z9.PROJ_V)                         -- Arkaia : soumise a ARK_CC
        end
    end
    -- fenetre du souffle sur le lanceur (D.Souffle) : posee au lancer, retiree a sa fin, a la mort, a la reapparition, ou si
    -- l'entite part avant (seulement si c'est encore la fenetre de CE lancer)
    local function SouffleFin(p, fin)
        if IsValid(p) and (not fin or math.abs(p:GetNWFloat("ArkKatonSouffleA", 0) - fin) < 0.001) then
            p:SetNWFloat("ArkKatonSouffleA", 0)
            p:SetNWFloat("ArkKatonSouffleDe", 0)
        end
    end
    hook.Add("PlayerDeath", "ArkKatonKT_SouffleA", function(p) SouffleFin(p) end)
    hook.Add("PlayerSpawn", "ArkKatonKT_SouffleA", function(p) SouffleFin(p) end)
    local function PreparerZK(e, p)
        e:SetC4(Vector(1, 0, 0))
        e.Touche = {}
        local de, fin = e:GetT0() + Z9.T_SOUF, e:GetT0() + Z9.T_SOUF + Z9.DUREE
        p:SetNWFloat("ArkKatonSouffleDe", de)
        p:SetNWFloat("ArkKatonSouffleA", fin)
        e:CallOnRemove("ArkKatonKT_SouffleA", function() SouffleFin(p, fin) end)
        timer.Simple(Z9.T_SOUF + 0.1, function()
            if not IsValid(e) then return end
            SonR(e, "zk_souffle_lancement.wav", 110, 100, 1)
            SonR(e, "zk_souffle_boucle5.wav", 120, 100, 1)
        end)
        timer.Simple(Z9.T_SOUF + Z9.DUREE + 0.1, function() if IsValid(e) then SonR(e, "zk_souffle_fin.wav", 105, 100, 1) end end)
    end
    local function PenserZK(e, t)
        local lan = e:GetLanceur()
        if t < Z9.T_SOUF or t > Z9.T_SOUF + Z9.DUREE or not IsValid(lan) or not lan:Alive() then return end
        local o, f, r, u = Visee(lan)
        -- 06/12 (dechets serveur) : v en composantes et produits scalaires a la main (1 Vector par victime au lieu de 4) ;
        -- vh valait v ; fy et ry ne servent qu'a la forme barrage.
        local fy, ry
        if A_FORME == "barrage" then
            fy = Angle(0, lan:EyeAngles().y, 0):Forward()
            ry = Vector(fy.y, -fy.x, 0)
        end
        local ox, oy, oz = o.x, o.y, o.z
        local fX, fY, fZ = f.x, f.y, f.z
        local rX, rY, rZ = r.x, r.y, r.z
        local uX, uY, uZ = u.x, u.y, u.z
        local bw = Z9.BAR_W * math.Clamp((t - Z9.T_SOUF - Z9.BAR_T0) / Z9.BAR_TW, 0, 1)
        -- 09/12 (CPU serveur) : ligne et boite de b (positions seulement) ; la zone est aussi passee a S.Victimes, qui n'evalue
        -- les regles de cible que dans la zone (avant : pour chaque joueur du serveur, a chaque tick du souffle, 5 s).
        local function Zone(b)
            local wc = b:WorldSpaceCenter()
            local vx, vy, vz = wc.x - ox, wc.y - oy, wc.z - oz
            local x, y, z = vx * fX + vy * fY + vz * fZ, vx * rX + vy * rY + vz * rZ, vx * uX + vy * uY + vz * uZ
            local rr = Z9.LIGNE_R + 16
            local barrage = A_FORME == "barrage"                    -- Arkaia : forme figee (origine)
            local ligne = x > -20 and x < (barrage and Z9.LIGNE_L_BAR or Z9.LIGNE_L) and math.abs(y) < rr and math.abs(z) < rr + 20
            -- V8 : zone du bout = BANDE large et peu profonde (barrage), qui s'etire depuis le centre pendant le souffle
            local boite
            if barrage then
                local bx, by = vx * fy.x + vy * fy.y + vz * fy.z, vx * ry.x + vy * ry.y + vz * ry.z
                boite = not ligne and bw > 0 and math.abs(bx - Z9.BAR_D + 50) < Z9.BAR_EP and math.abs(by) < bw and vz > -250 and vz < Z9.BAR_H
            else                                        -- V10 : zone de la reference (masse ronde du bout)
                boite = not ligne and t >= Z9.T_SOUF + Z9.T_BOITE and math.abs(x - Z9.BOITE_C) < Z9.BOITE.x and math.abs(y) < Z9.BOITE.y and math.abs(z) < Z9.BOITE.z
            end
            return ligne, boite
        end
        local function Dedans(b)
            local ligne, boite = Zone(b)
            return ligne or boite
        end
        for _, b in ipairs(S.Victimes(lan, Dedans)) do
            if (e.Touche[b] or 0) <= CurTime() then
                local ligne, boite = Zone(b)
                if ligne or boite then
                    e.Touche[b] = CurTime() + Z9.TIC
                    Toucher(e, b, ligne, f)
                end
            end
        end
    end
    function D.Preparer(e, p)
        if A_MODE == "souffle" then return PreparerZK(e, p) end     -- Arkaia : mode fige (souffle)
        return PreparerTsunami(e, p)
    end
    function D.Penser(e, t)
        if D.ModeZK(e) then return PenserZK(e, t) end
        return PenserTsunami(e, t)
    end
    return
end
local H, L = S.H, S.L
-- ---------------------------------------------------------------------------------------------------------------------------------
-- 26/11 DA FINALE (Toshi : « reprends seulement les couleurs et la light ») : FORMES et ELEMENTS du Katon de reference (port ark_natures :
-- langues de feu peintes du brasier K05, tourbillons de feu, arcs de l'eventail ; vague facon K07 / K05), COULEURS et LUMIERE de l'UE5.
-- 26/11 soir (« ça fait plat / cheap », « les couleurs ») : tout est dessine DANS LE CHAMP HDR de cl_fireball.lua (emissif, halo, tonemapper
-- d'Unreal : coeur creme tres lumineux, orange sature, bords rouge profond, vrai bloom ; cl_fbx_a.lua A.DansChamp) et la vague a du
-- VOLUME : 3 nappes maillees a 3 profondeurs couvertes de flammes peintes qui defilent (interieur rouge sombre et lent, milieu orange,
-- exterieur clair et rapide : parallaxe), + langues peintes sur la face, tourbillons sur la crete. Plus de comete ni d'impact du pack.
--   souffle     = langues de feu qui jaillissent de la bouche et s'evasent jusqu'a l'arriere de la vague ;
--   vague       = nappes (dos -> crete -> levre, face concave) + langues K05 ; crete = tourbillons + langues qui lechent ;
--   deferlement = la crete s'abat, la nappe s'effondre vers le sol : 7 chocs (gerbe de langues, arcs, tourbillon) ;
--   sillage     = langues basses qui brulent un instant (pas de brulure ni de fumee).
-- Gameplay, minutages, sons, mudras et anim de lancer inchanges (partie serveur ci-dessus). Textures : outils/fbx/gen_tex_zka.py (zkh_*).
local LUM = 4070
local NI, NJ = 34, 22
local PRO_A = { { -1.2, -0.14 }, { -0.65, 0.36 }, { -0.25, 0.79 }, { 0.03, 0.99 }, { 0.26, 0.97 }, { 0.41, 0.80 }, { 0.45, 0.56 } }
local PRO_B = { { 0.32, -0.16 }, { 0.13, 0.25 }, { 0.03, 0.55 }, { 0.06, 0.80 }, { 0.18, 0.94 } }
local function Bouche(e, p, f)
    local lan = e:GetLanceur()
    if IsValid(lan) and lan.LookupBone then
        local b = lan:LookupBone("ValveBiped.Bip01_Head1")
        local m = b and lan.GetBoneMatrix and lan:GetBoneMatrix(b)
        if m then return m:GetTranslation() + f * 9 + Z end
    end
    return p + Z * 62 + f * 16
end
local function Vague(t)
    local a = t - T_B
    local d = Front(t)
    return a, d, Larg(d), (80 + 0.23 * d) * (0.5 + 0.5 * L(0, 0.5, a))    -- vague geante : ~575 u a la fin
end
local TFIN = T_B + 2.75
local function Def(t) return L(TFIN - 0.45, TFIN + 0.35, t) end
local C8, EP = 1 / 8, 0.6 / 1024
local function Case(anim, f, mir)
    local col, lig = f % 8, 2 * anim + floor(f / 8)
    local u0, v0 = col * C8 + EP, lig * C8 + EP
    local u1, v1 = u0 + C8 - 2 * EP, v0 + C8 - 2 * EP
    if mir then u0, u1 = u1, u0 end
    return u0, v0, u1, v1
end
local function Impact(k, gr)
    local v = (k - 4) / 3 * 0.85
    return TFIN - 0.25 + 0.45 * (abs(v) / 0.85) + 0.08 * H(k + gr, 9), v
end
local function Profil(P, n)
    local o = { x = {}, z = {}, s = {} }
    local m = #P
    for j = 0, n do
        local fj = j / n * (m - 1)
        local k = min(floor(fj), m - 2)
        local u = fj - k
        local p0, p1, p2, p3 = P[max(k, 1)], P[k + 1], P[k + 2], P[min(k + 3, m)]
        local u2, u3 = u * u, u * u * u
        local function c(i) return 0.5 * (2 * p1[i] + (p2[i] - p0[i]) * u + (2 * p0[i] - 5 * p1[i] + 4 * p2[i] - p3[i]) * u2 + (3 * p1[i] - p0[i] - 3 * p2[i] + p3[i]) * u3) end
        o.x[j], o.z[j] = c(1), c(2)
        o.s[j] = j == 0 and 0 or o.s[j - 1] + sqrt((o.x[j] - o.x[j - 1]) ^ 2 + (o.z[j] - o.z[j - 1]) ^ 2)
    end
    return o
end
local PA, PB = Profil(PRO_A, NJ), Profil(PRO_B, 10)
local GX, GY, GZ, GU, GV, GA = {}, {}, {}, {}, {}, {}
-- nappe (une couche) : o = { dx, dz (decalage en hauteurs), k (echelle), ts (texture en hauteurs), flux, du, ph, a, f0, f1, levre }
local function Nappe(pro, nj, p, f, r, t, d, la, ht, def, o)
    local W = nj + 1
    for i = 0, NI do
        local u = i / NI * 2 - 1
        local au = abs(u)
        local ed = 0.42 + 0.58 * (1 - au ^ 3)
        local ond = 1 + 0.07 * sin(u * 6.5 + t * 2.2 + o.ph) + 0.05 * sin(u * 13 - t * 3.1 + o.ph)
        local hh = ht * ed * ond * (1 - 0.7 * def) * (o.k or 1)
        local x0 = d - 0.20 * la * u * u
        local y = la * u * (1 + 0.04 * sin(t * 1.7 + u * 3)) * (o.k or 1)
        local alu = L(0, 0.16, 1 - au) * o.a
        local TSw = o.ts * ht
        for j = 0, nj do
            local n = i * W + j + 1
            local s = j / nj
            local ws = L(0.35, 1, s) * (o.levre or 1)
            local x = x0 + (pro.x[j] + o.dx + 0.55 * def * ws) * hh
            local z = max((pro.z[j] + o.dz) * (1 - 0.6 * def * ws), -0.16) * hh      -- sous le sol : coupe par le sol, pas de bord droit
            GX[n], GY[n], GZ[n] = p.x + f.x * x + r.x * y, p.y + f.y * x + r.y * y, p.z + z + 2
            GU[n] = y / TSw + o.du * t
            GV[n] = pro.s[j] * hh / TSw - o.flux * t
            GA[n] = alu * ((o.f0 or 0.08) > 0 and L(0, o.f0 or 0.08, s) or 1) * (1 - L(o.f1 or 0.9, 1, s))
        end
    end
end

function D.Dessiner(e, t, cam)
    if D.ModeZK(e) then return S.DessinerASouffle and S.DessinerASouffle(e, t, cam) end          -- 28/11 A V2 : souffle de la reference en DA Katon
    -- 27/11 rendu « storm » (Goka Mekkyaku de Madara, effets d'origine 4efb_gkm1 : cl_feu_storm.lua) : convar client ark_katon_a_rendu
    local RENDU_A = "storm"                                       -- Arkaia : plus de convar ark_katon_a_rendu, valeur par defaut figee
    if RENDU_A == "storm" and S.DessinerAStorm then return S.DessinerAStorm(e, t, cam) end
    local A = S.FBXA
    if not A or not A.DansChamp or not S.FBX then return end
    local a = t - T_B
    if a <= 0 then return end
    local st = e.KA or {}
    e.KA = st
    local cle = FrameNumber and FrameNumber() or CurTime()
    if st.cle == cle then return end                                              -- une seule fois par image
    st.cle = cle
    local f, r = Base(e)
    local p = e:GetDepart()
    local gr = (e:GetGraine() or 1) % 97
    local _, d, la, ht = Vague(t)
    local def = Def(t)
    local LS = {}
    local function Pose(m, x, y, z, w, h, rot, u0, v0, u1, v1, er, eg, al)
        LS[#LS + 1] = { m, x, y, z, w, h, rot, u0, v0, u1, v1, er, eg, al }
    end
    local function M(x, y, z) return p.x + f.x * x + r.x * y, p.y + f.y * x + r.y * y, p.z + z end
    -- 1. SOUFFLE
    local B = Bouche(e, p, f)
    S.Flux(t, T_B, D_B, 64, 0.45, function(k, age, u)
        local vn = H(k + gr * 3, 11) * 2 - 1
        local tx, ty, tz = M(max(d - 0.85 * ht, 60), la * vn * 0.32, 0.36 * ht)
        local k1 = 1 - (1 - u) * (1 - u)
        local x, y, z = B.x + (tx - B.x) * k1, B.y + (ty - B.y) * k1, B.z + (tz - B.z) * k1 + sin(pi * u) * 22
        local dist = sqrt((x - B.x) ^ 2 + (y - B.y) ^ 2 + (z - B.z) ^ 2)
        local w = 34 + 0.34 * dist
        local rot = A.AngleEcran(x, y, z, tx - B.x, ty - B.y, tz - B.z, cam) + pi / 2
        local u0, v0, u1, v1 = Case(floor(H(k, 12) * 4), min(10, floor(u * 11)), H(k, 13) > 0.5)
        Pose("zkh_jet", x, y, z, w, w, rot, u0, v0, u1, v1, 3.2, 0.012, L(0, 0.06, age))
    end)
    -- 2. VAGUE : langues peintes sur la face (devant : claires ; derriere : sombres et rouges)
    S.Flux(t, T_B + 0.03, 2.75 + 0.35, 150, 0.6, function(k, age, u, tk)
        tk = tk + T_B + 0.03
        local dk = Def(tk)
        if H(k, 20) < 0.85 * dk then return end
        local _, d0, la0, ht0 = Vague(tk)
        local ul = H(k, 21) * 2 - 1
        local hh = ht0 * (0.42 + 0.58 * (1 - abs(ul) ^ 3))
        local q, hz = H(k, 22) ^ 1.4, H(k, 23)
        local x = d0 - 0.20 * la0 * ul * ul + (0.16 - 0.85 * q) * hh + V * 0.9 * age
        local z = (0.10 + 0.80 * hz * (1 - 0.3 * q)) * hh + 0.6 * hh * age * (1 - 0.6 * hz)
        if hz > 0.7 then x = x + 0.5 * hh * age end
        local dt = Def(t)
        x, z = x + 0.45 * hh * dt * hz, z * (1 - 0.6 * dt * hz)
        local w = (0.6 + 0.4 * H(k, 24)) * hh * (0.85 + 0.3 * u)
        local X, Y, Zz = M(x, la0 * ul * 1.02, max(z, 0.3 * w))
        local u0, v0, u1, v1 = Case(floor(H(k, 25) * 4), min(12, floor(u * 13)), H(k, 26) > 0.5)
        local c = L(0.25, 0.85, q)                                                -- 0 devant, 1 derriere
        Pose(H(k, 27) > 0.5 and "zkh_langue" or "zkh_langue2", X, Y, Zz, w, w, (H(k, 28) - 0.5) * 0.5, u0, v0, u1, v1, 2.0 - 1.2 * c, 0.005 - 0.004 * c, L(0, 0.05, age))
    end)
    -- 3. CRETE : tourbillons + langues qui lechent
    S.Flux(t, T_B + 0.12, 2.75, 26, 0.5, function(k, age, u, tk)
        tk = tk + T_B + 0.12
        local dk = Def(tk)
        local _, d0, la0, ht0 = Vague(tk)
        local ul = (H(k, 30) * 2 - 1) * 0.92
        local hh = ht0 * (0.42 + 0.58 * (1 - abs(ul) ^ 3))
        local X, Y, Zz = M(d0 - 0.20 * la0 * ul * ul + 0.15 * hh + V * 1.1 * age + 0.4 * hh * dk, la0 * ul, 0.9 * hh * (1 - 0.6 * dk) - 0.3 * hh * age)
        local w = (0.6 + 0.3 * H(k, 31)) * hh
        local cel = floor(H(k, 32) * 4)
        local u0, v0 = (cel % 2) * 0.5, floor(cel / 2) * 0.5
        Pose("zkh_tourb", X, Y, Zz, w, w, H(k, 33) * 6.28 - 3.2 * age, u0, v0, u0 + 0.5, v0 + 0.5, 3.6, 0.03, 0.8 * sin(pi * u) ^ 0.6)
    end)
    S.Flux(t, T_B + 0.1, 2.75, 60, 0.45, function(k, age, u, tk)
        tk = tk + T_B + 0.1
        if H(k, 40) < Def(tk) then return end
        local _, d0, la0, ht0 = Vague(tk)
        local ul = (H(k, 41) * 2 - 1) * 0.95
        local hh = ht0 * (0.42 + 0.58 * (1 - abs(ul) ^ 3))
        local X, Y, Zz = M(d0 - 0.20 * la0 * ul * ul + 0.05 * hh + V * age, la0 * ul, 0.95 * hh + 0.6 * hh * age)
        local w = (0.38 + 0.2 * H(k, 42)) * hh
        local u0, v0, u1, v1 = Case(floor(H(k, 44) * 4), min(12, floor(u * 13)), H(k, 45) > 0.5)
        Pose("zkh_langue2", X, Y, Zz, w, w, (H(k, 43) - 0.5) * 0.4, u0, v0, u1, v1, 2.6, 0.008, L(0, 0.05, age))
    end)
    -- 4. DEFERLEMENT : 7 chocs de reference en chaine la ou la crete s'abat
    for k = 1, 7 do
        local tk, v = Impact(k, gr)
        local tau = t - tk
        if tau >= 0 and tau < 0.9 then
            local _, d0, la0, ht0 = Vague(tk)
            local hh = ht0 * (0.42 + 0.58 * (1 - abs(v) ^ 3))
            local px, py, pz = M(d0 - 0.20 * la0 * v * v + 0.75 * ht0, la0 * v, 30)
            if not st["i" .. k] then
                st["i" .. k] = true
                if EyePos then local dd = EyePos():Distance(Vector(px, py, pz)) if dd < 1200 then S.Secouer(2 + 6 * (1 - dd / 1200), 0.35) end end
            end
            local g = 1 - (1 - min(tau / 0.7, 1)) ^ 2
            if tau < 0.7 then
                for m = 0, 8 do
                    local ph = (m / 9 + H(k + gr, 50 + m) * 0.1) * pi
                    local dx, dz = cos(ph), sin(ph)
                    local dy = (H(k + gr, 60 + m) * 2 - 1) * 0.8
                    local vx, vy = f.x * dx + r.x * dy, f.y * dx + r.y * dy
                    local x, y, z = px + vx * hh * 0.9 * g, py + vy * hh * 0.9 * g, pz + dz * hh * 0.9 * g
                    local w = hh * (0.3 + 0.5 * g)
                    local u0, v0, u1, v1 = Case(m % 4, min(12, floor(tau / 0.7 * 13)), m % 2 == 0)
                    Pose("zkh_langue", x, y, max(z, 0.35 * w), w, w, A.AngleEcran(x, y, z, vx, vy, dz, cam) - pi / 2, u0, v0, u1, v1, 8, 0.06, 1)
                end
            end
            if tau < 0.45 then
                for m = 0, 1 do
                    local s2 = hh * (0.6 + 2.2 * tau / 0.45) * (1 + 0.3 * m)
                    local cel = (k + m) % 12
                    local u0, v0 = (cel % 4) * 0.25, floor(cel / 4) * 0.25
                    Pose("zkh_arc", px, py, pz + hh * (0.15 + 0.25 * m), s2, s2, m * 0.5, u0, v0, u0 + 0.25, v0 + 0.25, 6, 0.12, 1 - tau / 0.45)
                end
            end
            if tau < 0.5 then
                local cu, cv = (k % 2) * 0.5, floor(k / 2) % 2 * 0.5
                Pose("zkh_tourb", px, py, pz + hh * 0.3, 1.3 * hh, 1.3 * hh, k + 5 * tau, cu, cv, cu + 0.5, cv + 0.5, 12, 0.15, 1 - tau / 0.5)
            end
        end
    end
    -- 5. SILLAGE
    S.Flux(t, T_B + 0.3, 2.3, 40, 0.9, function(k, age, u, tk)
        tk = tk + T_B + 0.3
        local _, d0, la0, ht0 = Vague(tk)
        local ul = (H(k, 70) * 2 - 1) * 0.85
        local w = (0.3 + 0.15 * H(k, 72)) * ht0
        local X, Y, Zz = M(d0 - (0.55 + 0.7 * H(k, 71)) * ht0, la0 * ul, 0.38 * w + 0.15 * ht0 * u)
        local u0, v0, u1, v1 = Case(floor(H(k, 74) * 4), min(12, floor(u * 13)), H(k, 75) > 0.5)
        Pose("zkh_langue2", X, Y, Zz, w, w, (H(k, 73) - 0.5) * 0.4, u0, v0, u1, v1, 2.2, 0.005, L(0, 0.08, age))
    end)
    -- 6. LUMIERE : une lumiere dynamique (le bloom vient du champ HDR)
    local w = L(0, 0.3, a) * (1 - L(TFIN + 0.05, TFIN + 0.35, t))
    if w > 0.01 then
        local X, Y, Zz = M(d, 0, ht * 0.5)
        S.Lumiere(LUM, Vector(X, Y, Zz), 1600, 4 * w)
        if not st.sec then st.sec = true S.Secouer(9, 2.6) end
        if d < PORT and floor(t * 5) ~= st.secT then st.secT = floor(t * 5) S.Secouer(2.6, 0.3) end
    end
    -- dessin dans le champ HDR : nappes du fond vers l'avant, puis les langues triees
    A.DansChamp(function()
        if w > 0.01 then
            -- interieur : rouge sombre, lent, grand motif ; milieu : orange ; exterieur : clair, rapide, petit motif (parallaxe)
            Nappe(PA, NJ, p, f, r, t, d, la, ht, def, { dx = -0.16, dz = -0.07, k = 0.97, ts = 2.2, flux = 0.22, du = 0.03, ph = 1.3, a = w })
            A.ChGrille("zkh_nappe", NI, NJ, GX, GY, GZ, GU, GV, GA, 0.45, 0.0005)
            Nappe(PA, NJ, p, f, r, t, d, la, ht, def, { dx = -0.06, dz = -0.02, k = 1, ts = 1.6, flux = 0.42, du = -0.05, ph = 0.6, a = w })
            A.ChGrille("zkh_nappe", NI, NJ, GX, GY, GZ, GU, GV, GA, 1.1, 0.002)
            Nappe(PB, 10, p, f, r, t, d, la, ht, def, { dx = 0, dz = 0, k = 1, ts = 1.4, flux = 0.5, du = 0.04, ph = 0, a = 0.95 * w, f0 = 0.0, f1 = 0.8, levre = 0.6 })
            A.ChGrille("zkh_nappe", NI, 10, GX, GY, GZ, GU, GV, GA, 1.6, 0.004)
            Nappe(PA, NJ, p, f, r, t, d, la, ht, def, { dx = 0.04, dz = 0.02, k = 1.01, ts = 1.15, flux = 0.75, du = 0.07, ph = 0, a = 0.7 * w })
            A.ChGrille("zkh_nappe", NI, NJ, GX, GY, GZ, GU, GV, GA, 2.0, 0.006)
            A.ChPlein()
        end
        A.ChSprites(LS)
    end)
end

