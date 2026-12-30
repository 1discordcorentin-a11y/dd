-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/kusarigama/sh_kusarigama.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LES FAUCILLES DE LA SALAMANDRE (山椒魚の鎖鎌, Sanshouo no Kusarigama), arme personnalisee, 19/12/2026. PARTAGE.
-- Deux faucilles noires aux veines violettes, une salamandre sculptee sur chaque lame, reliees par une longue chaine.
--   M1 : quatre coups a moyenne et longue portee, la faucille au bout de sa chaine (balayage droit, balayage gauche,
--        projection, retour des deux faucilles). Chaque coup qui touche pose un cumul de venin ;
--   Moudoku (passif, venin persistant) : 10 cumuls au plus, chacun fait un petit tick par seconde ; un cumul neuf remet
--        la duree a `venin_duree` ; ensuite, sans nouveau coup, la cible perd un cumul toutes les `venin_baisse` s ;
--   Gorenougi (E, le seul coup special) : cinq coups en eventail devant le porteur (arc de 120 degres), chacun une part
--        d'un M1, et quelques cumuls de venin au total par ennemi touche.
-- Ce fichier : ce que le serveur et les clients lisent pareil (coups, gestes, venin, reglages).
-- Modele : construit pour Arkaia (Labo_GMod/kusarigama_lab/modele). Tous les nombres sont au panel (onglet de l'arme).
ARK_KUSARIGAMA = ARK_KUSARIGAMA or {}
local KS = ARK_KUSARIGAMA

KS.CLASSE = "ark_swep_kusarigama_salamandre"
KS.OBJET = "kusarigama_salamandre"
KS.NOM = "Les faucilles de la salamandre"
KS.MODELE = "models/slayn/arkaia/arkaia_kusarigama/arkaia_kusarigama_faucille.mdl"
KS.MODELE_PAIRE = "models/slayn/arkaia/arkaia_kusarigama/arkaia_kusarigama_paire.mdl"
KS.MAT = "slayn/arkaia/arkaia_kusarigama/"
KS.SON = "slayn/arkaia/arkaia_kusarigama/"
-- cle des degats du venin (jamais celle d'un jutsu : la nature du coup ne se devine pas)
KS.CLE_VENIN = "kusarigama_venin"

function KS.Num(t, k, d) return tonumber(t and t[k]) or d end
local Num = KS.Num
function KS.Cfg() return ARK_SWORD_CONFIG and ARK_SWORD_CONFIG.GetConfig and ARK_SWORD_CONFIG:GetConfig(KS.CLASSE) end
function KS.Capacite()
    local c = KS.Cfg()
    return c and c.ability or {}
end

-- l'arme des faucilles tenue (sortie) par ce joueur, ou nil. Chez un client, l'entite existe une image ou deux avant que
-- sa table d'arme soit liee : on attend ses methodes (meme piege que les dagues, banc 29/11).
function KS.Arme(ply)
    if not IsValid(ply) then return nil end
    local w = ply:GetActiveWeapon()
    if IsValid(w) and w:GetClass() == KS.CLASSE and w.EventailEnCours ~= nil and w.GetEvDebut ~= nil then return w end
    return nil
end

-- ── M1 : quatre coups, en secondes a la cadence de base (attackDelay 0.5 au panel) ────────────────────────────────
-- duree du geste, instant du contact, a partir de quand le coup suivant peut partir ; portee et demi-angle de la zone
-- (depuis le torse, a plat) ; `main` = la faucille qui part (1 droite, 2 gauche, 0 les deux) ; `reaction` = recul
-- classique de la cible.
KS.COUPS = {
    { nom = "Balayage droit",  duree = 0.62, contact = 0.27, suite = 0.38, portee = 260, cle = "portee_balayage", cone = 75, main = 1,
      reaction = "right" },
    { nom = "Balayage gauche", duree = 0.62, contact = 0.27, suite = 0.38, portee = 260, cle = "portee_balayage", cone = 75, main = 2,
      reaction = "left" },
    { nom = "Projection",      duree = 0.80, contact = 0.38, suite = 0.48, portee = 380, cle = "portee_projection", cone = 12, main = 0,
      reaction = "front" },
    { nom = "Retour des faucilles", duree = 0.78, contact = 0.30, suite = 0.62, portee = 380, cle = "portee_projection", cone = 16, main = 0,
      reaction = "heavy", finisseur = true, attire = 160 },
}
KS.RESET = 0.9

-- portee d'un coup du M1 : la cle du panel (portee_balayage, portee_projection), sinon celle de KS.COUPS
function KS.Portee(k)
    local c = KS.COUPS[k]
    if not c then return 0 end
    return math.Clamp(Num(KS.Cfg(), c.cle, c.portee), 50, 1500)
end

function KS.Cadence()
    local c = KS.Cfg()
    return math.Clamp((tonumber(c and c.attackDelay) or 0.5) / 0.5, 0.5, 2)
end

-- le coup qui part maintenant, apres le coup k lance a `debut` (0 = aucun)
function KS.Prochain(k, debut, now)
    local c = KS.COUPS[k]
    if not c or k >= #KS.COUPS then return 1 end
    if now > debut + c.duree * KS.Cadence() + KS.RESET then return 1 end
    return k + 1
end

-- ── Gorenougi : les instants des cinq coups, lus pareil des deux cotes ─────────────────────────────────────────────
function KS.NbEventail()
    return math.Clamp(math.floor(Num(KS.Capacite(), "coups", 5) + 0.5), 1, 8)
end

-- instant (s apres le debut) du coup j de l'eventail
function KS.InstantEventail(j)
    local ab = KS.Capacite()
    return Num(ab, "premier", 0.18) + (j - 1) * Num(ab, "intervalle", 0.17)
end

-- duree totale : dernier coup + le retour de la faucille
function KS.DureeEventail()
    return KS.InstantEventail(KS.NbEventail()) + Num(KS.Capacite(), "fin", 0.3)
end

-- ── venin (Moudoku) : le nombre de cumuls d'une cible, lu par le rendu (gouttes vertes sur elle) ──────────────────
function KS.Cumuls(e)
    return IsValid(e) and e:GetNW2Int("ArkKusa_Venin", 0) or 0
end

-- ── gestes du porteur (montages ARK_COMBO, couche du corps ; cl_movement_anims laisse passer « arkaia_kusarigama_ ») ─
-- M1 : les gestes de la faucille a chaine (chainsickle), deja choisis pour les Dagues Maudites (Slayn, 19/12 : « on
-- peut reutiliser tout ce qui est animation »). Gorenougi : le moulinet de la faucille a chaine (windmill), joue en
-- `dur` secondes ; `repli` = geste joue si le modele du joueur n'a pas la sequence.
KS.GESTES = {
    [1] = { seqs = { "arkaia_m_attack_chainsickle_rightslash" }, dur = 0.62, c0 = 0.0, c1 = 0.62 },
    [2] = { seqs = { "arkaia_m_attack_chainsickle_doubleslash" }, dur = 0.62, c0 = 0.05, c1 = 0.62 },
    [3] = { seqs = { "arkaia_m_attack_chainsickle_wrapexplosion" }, dur = 0.80, c0 = 0.0, c1 = 0.75 },
    [4] = { seqs = { "arkaia_m_attack_chainsickle_attract" }, dur = 0.78, c0 = 0.45, c1 = 0.85 },
    eventail = { seqs = { "arkaia_m_ni_sht_attack_aerial_chainsickle_windmill" }, dur = 1.05, c0 = 0.0, c1 = 1.0,
        repli = { seq = "arkaia_m_attack_chainsickle_doubleslash", dur = 1.0, c0 = 0.0, c1 = 1.0 } },
}
function KS.Geste(k) return "arkaia_kusarigama_" .. tostring(k) end
ARK_COMBOS = ARK_COMBOS or {}
local function Clip(seq, dur, c0, c1)
    return { duration = dur, events = {}, clips = {
        { seq = seq, layer = 1, start = 0, dur = dur, cycleIn = c0, cycleOut = c1, blendIn = 0.08, cancelAt = 1 } } }
end
function KS.MonterGestes()
    for k, g in pairs(KS.GESTES) do
        ARK_COMBOS[KS.Geste(k)] = Clip(g.seqs[1], g.dur, g.c0, g.c1)
        local r = g.repli
        if r then ARK_COMBOS[KS.Geste(k) .. "_repli"] = Clip(r.seq, r.dur, r.c0, r.c1) end
    end
end
KS.MonterGestes()

--- joue un geste (serveur) : la sequence, sinon son repli si le modele du joueur ne l'a pas
function KS.JouerGeste(ply, k)
    if not (ARK_COMBO and ARK_COMBO.Play) then return end
    local g = KS.GESTES[k]
    if not g then return end
    if g.repli and ARK_ANIM_SeqID and ARK_ANIM_SeqID(ply, g.seqs[1]) < 0 then
        return ARK_COMBO.Play(ply, KS.Geste(k) .. "_repli")
    end
    return ARK_COMBO.Play(ply, KS.Geste(k))
end

-- ── le porteur ne bouge pas pendant l'eventail (predit des deux cotes : ArkKusa_Fige sur le joueur) ────────────────
hook.Add("SetupMove", "ArkKusarigama_Fige", function(ply, mv)
    if not ply:GetNW2Bool("ArkKusa_Fige", false) then return end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK, IN_SPEED))))
    local v = mv:GetVelocity()
    v.x, v.y = 0, 0
    if v.z > 0 then v.z = 0 end
    mv:SetVelocity(v)
end)

