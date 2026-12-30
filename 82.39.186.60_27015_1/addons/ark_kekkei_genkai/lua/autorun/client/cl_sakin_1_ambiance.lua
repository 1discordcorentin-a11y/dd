-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_1_ambiance.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN : LES SONS ET LES EFFETS D'ECRAN.
--
-- Sons : de vrais enregistrements coupes et superposes, mono, dans l'article Workshop 9
-- (sound/slayn/arkaia/arkaia_sakin/). Chaque technique a les siens : le sable du Cercueil, la pierre et le
-- bronze de la Phalange, le verre du Sablier. Personne ne les entend d'un bout a l'autre de la map : passe
-- la portee, rien n'est joue, et le volume baisse sur le dernier tiers.
--
-- Ecran : le moteur commun ARK_FX (un seul rendu, fondu, extinction toute seule). Seulement pour celui qui
-- subit la technique ou se tient tout pres ; rien dans les modes FPS.

if SERVER then return end
local OR = SAKIN_OR
if not OR then return end

local CurTime, EyePos, Rand, random = CurTime, EyePos, math.Rand, math.random
local DOSSIER = "slayn/arkaia/arkaia_sakin/"

-- nom = { niveau (dB), portee (u), volume, variantes }
local SONS = {
    cercueil_depart = { 75, 2000, 0.8 }, cercueil_prise = { 80, 2500, 0.9 }, cercueil_lien = { 75, 1800, 0.7, 2 },
    cercueil_leve = { 78, 2300, 0.8 }, cercueil_ferme = { 82, 2800, 0.9 }, cercueil_serre = { 82, 2800, 1 },
    cercueil_eclat = { 88, 4000, 1 }, cercueil_defait = { 75, 2000, 0.8 }, cercueil_refus = { 78, 2200, 0.8 },
    phalange_leve = { 80, 2600, 0.9 }, phalange_pas = { 72, 1700, 0.6, 3 }, phalange_plante = { 82, 2800, 0.9 },
    phalange_pare = { 78, 2300, 0.8, 3 }, phalange_tombe = { 76, 2000, 0.8, 2 }, phalange_fin = { 80, 2500, 0.9 },
    main_sort = { 78, 2300, 0.9 }, main_saisie = { 80, 2500, 1 }, main_lance = { 80, 2600, 0.9 }, main_tombe = { 74, 1800, 0.8 },
    sablier_leve = { 80, 2500, 0.9 }, sablier_tinte = { 76, 2000, 0.8 }, sablier_coule = { 66, 1100, 0.7 },
    sablier_coup = { 74, 1700, 0.7, 2 }, sablier_vague = { 84, 3000, 1 }, sablier_fin = { 76, 2000, 0.8 }, sablier_brise = { 84, 3000, 1 },
    pyramide_gronde = { 88, 4500, 1 }, pyramide_blocs = { 86, 4000, 0.9 }, pyramide_pose = { 88, 4500, 1 },
    pyramide_bras = { 80, 2600, 0.9 }, pyramide_vise = { 78, 2300, 0.8 }, pyramide_frappe = { 84, 3000, 1 },
    pyramide_attrape = { 82, 2800, 1 }, pyramide_enseveli = { 76, 2000, 0.8 }, pyramide_chute = { 86, 4000, 0.9 },
    pyramide_avalanche = { 90, 5000, 1 },
    eveil = { 70, 1200, 0.6 }, memoire_lit = { 68, 1000, 0.8 }, memoire_trouve = { 68, 1000, 0.7 },
    combo_signe = { 84, 3000, 0.8 }, combo_tombeau = { 90, 4500, 1 }, combo_catapulte_vol = { 82, 2800, 0.9 },
    combo_catapulte_impact = { 88, 4000, 1 }, combo_garde = { 86, 3500, 1 }, combo_dette = { 88, 4000, 1 },
}
for nom, s in pairs(SONS) do
    s.f = {}
    for i = 1, s[4] or 1 do s.f[i] = DOSSIER .. nom .. (s[4] and "_" .. i or "") .. ".wav" end
    s.dernier, s.quand = 0, 0
end

-- Plusieurs lanceurs a la fois : au plus 9 sons du kit par quart de seconde, et le meme son pas deux fois en 60 ms.
local fenetre, joues = 0, 0
--- Joue un son du kit a cet endroit. `haut` : hauteur (100 = telle quelle), variee de quelques points.
function OR.Son(nom, pos, haut, vol)
    local s = SONS[nom]
    if not s then return end
    local now, d = CurTime(), pos:Distance(EyePos())
    if d > s[2] or now - s.quand < 0.06 and now >= s.quand then return end
    if now - fenetre > 0.25 or now < fenetre then fenetre, joues = now, 0 end
    if joues >= 9 and s[1] < 84 then return end
    joues, s.quand = joues + 1, now
    local i = 1
    if s[4] then
        i = random(1, s[4] - (s.dernier > 0 and 1 or 0))
        if s.dernier > 0 and i >= s.dernier then i = i + 1 end      -- jamais deux fois de suite la meme variante
        s.dernier = i
    end
    local bout = math.Clamp((1 - d / s[2]) * 3, 0, 1)
    sound.Play(s.f[i], pos, s[1], (haut or 100) + Rand(-3, 3), s[3] * (vol or 1) * bout)
end
OR.BOUCLE_CERCUEIL = DOSSIER .. "cercueil_boucle.wav"

-- Charges d'avance, par tranches, avec les grandes formes (OR.Fabriquer).
OR.Forme("sons", function()
    for _, s in pairs(SONS) do
        for i = 1, #s.f do util.PrecacheSound(s.f[i]) OR.Souffler() end
    end
    util.PrecacheSound(OR.BOUCLE_CERCUEIL)
end)

-- ── L'ECRAN ─────────────────────────────────────────────────────────────────────────────────────
ARK_FX = ARK_FX or {}
ARK_FX.Presets = ARK_FX.Presets or {}
local P = ARK_FX.Presets
-- pris dans le Cercueil : le sable passe devant les yeux, le monde perd ses couleurs
P.sakin_pris = { fadeIn = 0.5, hold = 1, fadeOut = 0.35, courbe = 2,
    teinte = { colour = 0.6, contrast = 0.94, addr = 0.035, addg = 0.018 }, voile = { 150, 104, 40, 46 } }
-- l'avalanche passe tout pres, ou le sable recouvre
P.sakin_poussiere = { fadeIn = 0.15, hold = 0.35, fadeOut = 0.9, courbe = 2,
    teinte = { colour = 0.75, contrast = 0.92, addr = 0.03, addg = 0.018 }, voile = { 176, 128, 58, 38 } }
-- le Sablier retient un coup : le temps pese un instant
P.sakin_temps = { fadeIn = 0.04, hold = 0.08, fadeOut = 0.4, courbe = 3,
    teinte = { colour = 0.55, contrast = 1.08, addr = 0.015, addg = 0.01 }, recul = -2 }

-- La teinte est dessinee ici et non par ARK_FX (cle `couleur`) : lui ne donne pas les trois
-- multiplicateurs, ils valent alors 1 au lieu de 0 et l'or vire a l'orange vif au lieu de ternir.
local TEINTES = { "sakin_pris", "sakin_poussiere", "sakin_temps" }
local COULEUR = { ["$pp_colour_brightness"] = 0, ["$pp_colour_inv"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
local teinteMontee = false
local function Teinte()
    local sat, con, r, g, vu = 1, 1, 0, 0, false
    for i = 1, #TEINTES do
        local w = ARK_FX.PoidsDe(TEINTES[i])
        if w > 0 then
            local t = P[TEINTES[i]].teinte
            sat, con = sat * (1 + (t.colour - 1) * w), con * (1 + (t.contrast - 1) * w)
            r, g, vu = r + t.addr * w, g + t.addg * w, true
        end
    end
    if not vu or ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    COULEUR["$pp_colour_colour"], COULEUR["$pp_colour_contrast"] = sat, con
    COULEUR["$pp_colour_addr"], COULEUR["$pp_colour_addg"] = r, g
    DrawColorModify(COULEUR)
end
local function MonterTeinte(oui)
    if oui == teinteMontee then return end
    teinteMontee = oui
    if oui then hook.Add("RenderScreenspaceEffects", "Ark_SakinTeinte", Teinte)
    else hook.Remove("RenderScreenspaceEffects", "Ark_SakinTeinte") end
end

local allege = false
local function LireMode()
    local c = ARK_FPS and ARK_FPS.Choix and ARK_FPS.Choix()
    allege = c == "boost" or c == "ultra"
end
hook.Add("InitPostEntity", "Ark_SakinModeFps", LireMode)
hook.Add("ARK_FPS_Change", "Ark_SakinModeFps", LireMode)
timer.Simple(1, LireMode)
--- Vrai si le joueur a choisi un mode FPS : aucun effet d'ecran du kit.
function OR.Allege() return allege end

local ENCOURS = {}
--- Effet d'ecran du kit pour le joueur local. `duree` : duree totale, au plus 12 s.
function OR.Ecran(nom, force, duree)
    if allege or not ARK_FX.JouerLocal or not ARK_FX.PoidsDe or not LocalPlayer():Alive() then return end
    ARK_FX.JouerLocal(nom, force or 1, duree and math.min(duree, 12))
    ENCOURS[nom] = CurTime() + (duree and math.min(duree, 12) or 1.6)
    MonterTeinte(true)
    OR.Reveiller()
end
function OR.EcranFin(nom)
    if not ENCOURS[nom] then return end
    ENCOURS[nom] = CurTime() + 1
    if ARK_FX.CouperLocal then ARK_FX.CouperLocal(nom) end
end
-- mort : l'ecran redevient net tout de suite
OR.Module("ecran", { maj = function(now)
    if not next(ENCOURS) then MonterTeinte(false) return false end
    local vit = LocalPlayer():Alive()
    for nom, fin in pairs(ENCOURS) do
        if not vit then ARK_FX.CouperLocal(nom, true) end
        if not vit or now > fin then ENCOURS[nom] = nil end
    end
    return true
end })

