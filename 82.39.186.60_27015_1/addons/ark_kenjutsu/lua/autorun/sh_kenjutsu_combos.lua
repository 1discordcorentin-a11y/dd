-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/sh_kenjutsu_combos.lua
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

--[[
    Combos produits par le banc de montage (ark_animtool).

    Colle ici le bloc "3. Table complete" de l'export, TEL QUEL. Rien a editer.

    Le runtime ne lit que ce qui concerne l'animation : seq, layer, start, dur,
    rate, cycleIn, cycleOut, weight, cancelAt. Les champs dmgMult et events sont
    ignores ici - les degats se reglent ailleurs. Les laisser ne coute rien et
    evite d'avoir a retoucher l'export a chaque fois.

    Les durees viennent de SequenceDuration : ne les reecris jamais a la main.
]]

if SERVER then AddCSLuaFile() end

ARK_COMBOS = ARK_COMBOS or {}

ARK_COMBOS["kenjutsu_test"] = {
    duration = 3.962,
    clips = {
        { anim = "ark_kenjutsu_test_1", seq = "toshi_arkaia_chudan_attack_upslash_attacker", layer = 1, start = 0.000, dur = 1.191, rate = 1.00, cycleIn = 0.000, cycleOut = 0.700, weight = 1.00, cancelAt = 0.70, dmgMult = 1.00 },
        { anim = "ark_kenjutsu_test_2", seq = "toshi_arkaia_chudan_attack_downslash_attacker", layer = 1, start = 0.833, dur = 1.194, rate = 1.00, cycleIn = 0.000, cycleOut = 0.703, weight = 1.00, cancelAt = 0.70, dmgMult = 1.00 },
        { anim = "ark_kenjutsu_test_3", seq = "toshi_arkaia_chudan_attack_dragonsweep_attacker", layer = 1, start = 1.670, dur = 1.721, rate = 1.00, cycleIn = 0.000, cycleOut = 0.567, weight = 1.00, cancelAt = 0.70, dmgMult = 1.00 },
        { anim = "ark_kenjutsu_test_4", seq = "toshi_arkaia_chudan_attack_pushkick_attacker", layer = 1, start = 2.874, dur = 1.087, rate = 1.00, cycleIn = 0.000, cycleOut = 0.510, weight = 1.00, cancelAt = 0.70, dmgMult = 1.00 },
    },
    events = {
        { t = 0.481, clip = 1, atFrac = 0.404, kind = "hit", dmgMult = 1.00 },
        { t = 1.280, clip = 2, atFrac = 0.374, kind = "hit", dmgMult = 1.00 },
        { t = 2.141, clip = 3, atFrac = 0.274, kind = "hit", dmgMult = 1.00 },
        { t = 3.441, clip = 4, atFrac = 0.521, kind = "hit", dmgMult = 1.00 },
    },
}

-- ════════════════════════════════════════════════════════════════════════════
--  L'EXPORT DECLARE SES PROPRES CLES D'ANIMATION
-- ════════════════════════════════════════════════════════════════════════════
--
--  Chaque clip porte deja son nom de cle (`anim`) et son nom de sequence
--  (`seq`). Les recopier a la main dans `sh_anim.lua` serait une deuxieme
--  verite, qui divergerait au premier remontage — et une cle oubliee la-bas
--  echoue EN SILENCE : l'animation ne se joue pas, rien ne le dit.
--
--  On les enregistre donc ici, une fois, depuis l'export lui-meme. Coller un
--  nouveau bloc suffit : il apporte ses cles avec lui.
--
--  ON N'ECRASE JAMAIS UNE CLE EXISTANTE. Si un montage reutilisait par
--  megarde le nom d'une animation du jeu, il la remplacerait pour tout le
--  monde. On refuse, et on le dit.

do
    -- `ARK_ANIM` est cree par `ark_anims`, qui passe avant `ark_kenjutsu` dans
    -- l'ordre alphabetique. Le garde reste : un fichier qui suppose l'ordre de
    -- chargement meurt en silence le jour ou il change (DOSSIER_DEV 01 §3).
    ARK_ANIM = ARK_ANIM or {}
    ARK_ANIM.Sequences = ARK_ANIM.Sequences or {}

    -- `ARK_COMBOS` est une table PARTAGEE : `ark_combo` y depose aussi ses
    -- propres montages (attaques M1, reactions de victime, bancs d'essai), et
    -- il se charge avant nous. Ceux-la ne portent QUE `seq` : leur lecteur
    -- appelle LookupSequence dessus sans jamais passer par ARK_ANIM, ils n'ont
    -- donc aucune cle a enregistrer ici. Les signaler noyait la console de
    -- seize erreurs a chaque chargement, serveur et client.
    --
    -- Le tri porte sur le COMBO ENTIER, pas sur le clip : le banc de montage
    -- emet toujours `anim` sur chacun de ses clips, donc un montage a qui il en
    -- manquerait un se signale toujours.
    local function VientDuBanc(combo)
        for _, clip in ipairs(combo.clips or {}) do
            if type(clip.anim) == "string" and clip.anim ~= "" then return true end
        end
        return false
    end

    for nom, combo in pairs(ARK_COMBOS) do
        for i, clip in ipairs(VientDuBanc(combo) and combo.clips or {}) do
            local cle, seq = clip.anim, clip.seq

            if type(cle) ~= "string" or cle == "" or type(seq) ~= "string" or seq == "" then
                ErrorNoHalt(string.format(
                    "[ark_kenjutsu] combo '%s', clip %d : cle ou sequence manquante.\n", nom, i))
            elseif ARK_ANIM.Sequences[cle] and ARK_ANIM.Sequences[cle] ~= seq then
                ErrorNoHalt(string.format(
                    "[ark_kenjutsu] combo '%s' : la cle '%s' existe deja et pointe ailleurs (%s)."
                    .. " Le montage est ignore pour ce clip.\n",
                    nom, cle, tostring(ARK_ANIM.Sequences[cle])))
            else
                ARK_ANIM.Sequences[cle] = seq
            end
        end
    end
end

-- ════════════════════════════════════════════════════════════════════════════
--  CE QUE LE RUNTIME LIT D'UN CLIP
-- ════════════════════════════════════════════════════════════════════════════

ARK_COMBOS_RT = ARK_COMBOS_RT or {}

--- Le clip numero `n` d'un montage, ou nil.
function ARK_COMBOS_RT.Clip(nom, n)
    local c = nom and ARK_COMBOS[nom]
    return c and c.clips and c.clips[n] or nil
end

--- Combien de coups porte un montage.
function ARK_COMBOS_RT.Longueur(nom)
    local c = nom and ARK_COMBOS[nom]
    return c and c.clips and #c.clips or 0
end

--- LE TEMPS AVANT LE COUP SUIVANT, TEL QUE MONTE.
---
---  C'est l'ecart entre deux departs de clip, pas la duree du clip : le banc de
---  montage les fait se CHEVAUCHER, et ce recouvrement est le fondu. Le clip 2
---  part a 0,833 alors que le 1 dure 1,191 — les trois derniers dixiemes du
---  premier coup se jouent pendant que le deuxieme commence.
---
---  Prendre la duree du clip a la place rallongerait chaque coup et supprimerait
---  tout le fondu : on retomberait sur quatre gestes poses bout a bout.
---
---  Le dernier clip n'a pas de suivant : il rend sa propre duree de lecture.
--- @return number|nil secondes
function ARK_COMBOS_RT.Cadence(nom, n)
    local clip = ARK_COMBOS_RT.Clip(nom, n)
    if not clip then return nil end

    local suivant = ARK_COMBOS_RT.Clip(nom, n + 1)
    if suivant and suivant.start and clip.start then
        local d = suivant.start - clip.start
        if d > 0 then return d end
    end

    return ARK_COMBOS_RT.Lecture(clip)
end

--- LA DUREE REELLE DE LECTURE d'un clip.
---
---  `dur` vient de `SequenceDuration` : c'est la duree a vitesse 1, de bout en
---  bout. Un clip joue a une autre vitesse, ou qui demarre en cours de
---  sequence, dure moins longtemps que ca.
--- @return number secondes
function ARK_COMBOS_RT.Lecture(clip)
    if not clip then return 0 end
    local dur   = tonumber(clip.dur) or 0
    local rate  = tonumber(clip.rate) or 1
    local debut = math.Clamp(tonumber(clip.cycleIn) or 0, 0, 0.999)
    if rate <= 0 then rate = 1 end
    return (dur * (1 - debut)) / rate
end

