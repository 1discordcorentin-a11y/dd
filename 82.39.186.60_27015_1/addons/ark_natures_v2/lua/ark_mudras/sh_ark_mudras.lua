-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_mudras/sh_ark_mudras.lua
-- RACCORDEMENT ARKAIA (natures V2, 04/12/2026). Kit commun des signes de Toshi (ark_mudras_local), utilise par Katon, Futon et les
-- Hiden Katon, Suiton et Doton. Il n'est plus dans autorun/ : le socle (autorun/!sh_ark_natures_v2.lua) le charge en modes 1 et 2,
-- avant les kits. Retouches, toutes marquees « Arkaia » :
--   · la globale ARK_MUDRAS est renommee ARK_MUDRAS_NV2 partout (ici et dans les kits) : ARK_MUDRAS est deja la liste des 12 signes
--     des parchemins (ark_jutsu_subs/lua/subjutsu/sh_scroll_config.lua), que le kit ecrasait ;
--   · commandes d'essai coupees (M.COMMANDES_BANC) ; rattrapage « tous les joueurs » borne a 1 fois / 2 s par client.
-- Le rendu (poses, sons, proxy) n'est pas touche.
--
-- ark_mudras_local (26/11/2026) : MUDRAS (signes des mains) joues AVANT les techniques des kits locaux.
-- Demande de Toshi : « pour chaque technique, de rang D a rang S, Hiden aussi, il y a des nombres de mudras a faire avant de mettre la technique ».
--
-- Recette = portage d'octobre (addon retire ark_natures, lua/ark_nt/sh_ark_nt_mudras.lua ; D:\nanos_vfx\natures\rapports\mudras.md),
-- lui-meme pris a la lettre sur l'exemple de la reference (natures/Katon.lua) :
--   signe i a i x 0,2 s : pose du signe TENUE (anim quasi figee, fondu d'entree 0,1 s) + son « un_mudra » volume 0,4 ;
--   a (n + 1) x 0,2 s : son « son_mudra_reussi », fin des signes (fondu de sortie 0,2 s = ResetAnim de la reference), lancement de la technique.
--   Deplacement libre pendant les signes (reference ne le bloque pas) : en mouvement, les jambes suivent le joueur (cl_proxy.lua, mode auto).
--   Signes interrompus (technique NON lancee) si le lanceur meurt, est KO, etourdi / controle, ou par ARK_MUDRAS_NV2.Annuler.
-- Sequences : BaseSkill:SetMudras des jutsus de nature de la reference (ark_natures/lua/ark_nt/natures/<Nature>.lua, 54 jutsus) :
--   <Nature>_01/02 = rang D (2 signes), 03/04 = C (3), 05/06 = B (4), 07/08 = A (5), 09/10 = S (6), 11 = S+ / Hiden (7).
-- Poses : modele d'anims SEPARE models/ark_mudras/mudras_zk.mdl (= ark_nt_mudras.mdl d'octobre, nom interne seul change ; 11 sequences
--   ark_nt_mudra_<signe>), joue chez les clients par un proxy d'animation (lua/ark_mudras/cl_proxy.lua, copie du proxy du kit Saiken).
--
-- API serveur : ARK_MUDRAS_NV2.Faire(ply, nature, rang, lancer[, o]) -> true, "mudras" (signes en cours, lancer() appele apres) ;
--   sans sequence / interrupteur coupe : lancer() tout de suite (son resultat est rendu). o = { variante = 1|2, signes = {...} }.
--   ARK_MUDRAS_NV2.Annuler(ply, motif), ARK_MUDRAS_NV2.EnCours(ply).
-- Partage : ARK_MUDRAS_NV2.Sequence(nature, rang[, variante]), ARK_MUDRAS_NV2.Delai(nature, rang[, variante]) (s entre l'appui et le lancement).
-- 26/11 ANIMS DE LANCER (ark_mudras/sh_lancers.lua) : apres le dernier signe, l'anim de lancer / Storm de la technique (meme proxy,
--   fondu 0,12 s) ; lancer() est appele au moment ou l'anim sort le jutsu. ARK_MUDRAS_NV2.LancerEnCours(ply) (le kit ne joue alors pas
--   ses gestes GMod), ARK_MUDRAS_NV2.JouerAnim(ply, cle, dans) (2e temps d'une technique : sortie de l'anim dans « dans » s).
-- Kits branches (chacun lance DIRECTEMENT si cet addon est absent) : ark_katon_kt (S.RANGS), ark_futon_yu (S.RANGS),
-- ark_saiken_local (lua/autorun/sh_ark_saiken_mudras.lua). Interrupteur serveur : ark_mudras 0|1.
AddCSLuaFile()
ARK_MUDRAS_NV2 = ARK_MUDRAS_NV2 or {}
local M = ARK_MUDRAS_NV2

M.PAS = 0.2                                        -- s par signe (reference : Wait(_ * 0.2))
M.FONDU_SIGNE = 0.1                                -- fondu d'entree de chaque signe (reference : nBlendIn = 0.1)
M.FONDU_FIN = 0.2                                  -- fondu de sortie apres le dernier signe (ResetAnim de reference)
M.MODELE = "models/ark_mudras/mudras_zk.mdl"
M.SON_SIGNE = "ark_mudras/un_mudra.wav"
M.SON_REUSSI = "ark_mudras/son_mudra_reussi.wav"
M.NET_ETAT = "ArkMudras_Etat"
M.NET_REPRISE = "ArkMudras_Reprise"

-- 06/12/2026 SLAYN : « notre tete qui se decroche un petit peu de notre corps », « quand on se deplace en meme temps qu'on fait des
-- mudras, on a un corps vraiment bizarre », « remets les mudras qui etaient avant sur les autres spells, en fluidifiant, en faisant
-- en sorte qu'on puisse bouger en meme temps ». Plus AUCUN corps proxy pour les sorts des natures V2 : le proxy cache le joueur,
-- dessine une copie de son corps sur le squelette du modele d'anims (autres proportions) et y re-accroche la tete Arkaia, d'ou la
-- tete decalee ; en marche (mode « auto »), il recolle os par os les jambes du joueur sous le haut du corps du proxy, d'ou le corps
-- tordu. A la place : les mudras des autres techniques (ARK_ANIM « ark_jutsus_mudras » + ark_fast_mudras.wav), un geste sur le VRAI
-- modele avec les fondus d'ARK_ANIM, jambes libres ; le sort part a la meme echeance qu'avant (signes x 0,2 s), sans anim de lancer.
-- ark_nv2_anims_proxy 1 = retour aux proxys de Toshi (signes, anims de lancer, gestes des kits Raiton / Doton / Suiton).
-- Le Fuinjutsu (anim de lanceur a lui, o.lancer table) garde son proxy.
M.CV_PROXY = M.CV_PROXY or CreateConVar("ark_nv2_anims_proxy", "0", { FCVAR_REPLICATED },
    "Natures V2 : corps proxy des signes et des gestes (1) ou mudras des autres techniques sur le vrai modele, sans proxy (0)", 0, 1)
function M.ProxyActifs() return M.CV_PROXY:GetBool() end
M.ANIM_V1 = "ark_jutsus_mudras"
M.SON_V1 = "ark_sound/ark_fast_mudras.wav"

-- ── STYLES DE SIGNES (07/12/2026) ─────────────────────────────────────────────────────────────────────────────────────
-- Slayn : « mettre les plusieurs styles de mudra… je pense qu'on pourrait trouver d'autres animations differentes pour differentes
-- techniques… Pas toujours avoir les memes ». Un style = la facon de jouer une phase de signes. Champs d'un style :
--   nom                     libelle (panel, journal)
--   geste, son              GESTE UNIQUE : cle ARK_ANIM rejouee sur toute la phase, et son joue au depart (style des mudras V1)
--   entree, prefixe, sortie CHAINE DE SIGNES : sequences du modele (prefixe .. <signe> pour chaque signe) ; le style est pret quand
--                           le modele du joueur porte `entree`, sinon on joue son `repli`
--   duree_entree, duree_signe, pose, duree_sortie   fiche de la chaine (s, a vitesse 1 ; repli si le modele ne donne pas la duree)
--   son_signe, vol_signe, hauteur_signe   son a la pose de chaque signe (hauteur 100 = normale) ; sons_signes = { tigre = chemin… }
--                           pour un son propre a un signe
--   son_entree, son_fin (+ vol_, hauteur_)   facultatifs : au debut de la phase, a la fin des signes (avant la sortie)
--   repli                   style joue si celui-ci n'est pas sur le modele (defaut "v1")
-- Panel : chaque technique a <cle>_mudra_style ((auto) ou un id ci-dessous). (auto) = M.StyleParDefaut : nature, puis groupe
-- (clan, KG, categorie), puis rang, puis famille de la technique, puis M.STYLE_DEFAUT. L'Atelier d'animations fournit les
-- sequences (article 6) ; tant que le modele ne les porte pas, chaque style se replie sur « classique », puis sur « v1 ».
M.STYLES = M.STYLES or {}
M.STYLES_ORDRE = M.STYLES_ORDRE or {}
function M.DeclarerStyle(id, def)
    if not (isstring(id) and istable(def)) then return end
    def.id = id
    if not M.STYLES[id] then M.STYLES_ORDRE[#M.STYLES_ORDRE + 1] = id end
    M.STYLES[id] = def
    -- options de <cle>_mudra_style : ARK_EQ.STYLES_SIGNES (sh_equilibrage.lua) est cette table ; ce fichier peut se charger
    -- avant lui (autorun « ! »), d'ou la globale partagee
    ARK_SIGNES_STYLES_IDS = ARK_SIGNES_STYLES_IDS or { "(auto)" }
    local opts = ARK_SIGNES_STYLES_IDS
    if not table.HasValue(opts, id) then opts[#opts + 1] = id end
    if SERVER and util and util.PrecacheSound then
        for _, k in ipairs({ "son", "son_signe", "son_entree", "son_fin" }) do
            if isstring(def[k]) then util.PrecacheSound(def[k]) end
        end
        for _, chemin in pairs(istable(def.sons_signes) and def.sons_signes or {}) do
            if isstring(chemin) then util.PrecacheSound(chemin) end
        end
    end
end
M.DeclarerStyle("v1", { nom = "Geste unique (mudras V1)", geste = M.ANIM_V1, son = M.SON_V1 })
-- 06/12 soir : signes de l'Atelier d'animations (models/player/wiltos/anim_extension_ahl.mdl, article 6 ; fiche
-- D:\arkaia_atelier_anim\addon_local\fiche_mudras.json) : entree, un signe par sequence, sortie ; haut du corps (jambes libres),
-- 30 i/s, sans fondu propre. 06/12 18 h 56 : signes tenus avec une legere pression (0,60 s, entree 0,40 s) ; la chaine est etiree a
-- la phase (vitesse 0,33 a 2,5). Durees relues sur le modele au jeu, ces valeurs-ci en repli.
M.DeclarerStyle("classique", {
    nom = "Classique (signes de l'Atelier)",
    entree = "arkaia_atelier_mudra_entree", sortie = "arkaia_atelier_mudra_sortie", prefixe = "arkaia_atelier_mudra_",
    duree_entree = 0.40, duree_signe = 0.60, pose = 0.1667, duree_sortie = 0.30,
    son_signe = M.SON_SIGNE, vol_signe = 0.4, repli = "v1",
})
M.ATELIER = M.STYLES.classique                                             -- nom d'avant (tests, kits)
-- 07/12 : styles de l'Atelier (fiche D:\arkaia_atelier_anim\addon_local\fiche_mudras_styles.json ; sequences
-- arkaia_atelier_mudra_<style>_<signe|entree|sortie>, memes 11 signes). duree_signe calee pour une lecture proche de x1 au rang ou le
-- style sert (vif E/D, ample A/S/SS, natures B) ; pose = instant du son dans le signe, poses_signes = signe dont la pose tombe plus
-- tard (cochon : la main tourne). son_signe livre dans l'article 6 avec les sequences ; son_fin = sons deja en ligne, joues a la fin
-- des signes (aucun son de reussite par-dessus sur ce chemin). Absent du modele : repli sur le classique (son un_mudra).
local SON_SIGNE_ATELIER = "slayn/arkaia/arkaia_mudras/%s_signe.wav"
local function StyleAtelier(id, nom, duree_signe, pose, son_fin, vol_fin, poses_signes)
    M.DeclarerStyle(id, {
        nom = nom, prefixe = "arkaia_atelier_mudra_" .. id .. "_",
        entree = "arkaia_atelier_mudra_" .. id .. "_entree", sortie = "arkaia_atelier_mudra_" .. id .. "_sortie",
        duree_entree = 0.40, duree_signe = duree_signe, pose = pose, poses_signes = poses_signes, duree_sortie = 0.30,
        son_signe = string.format(SON_SIGNE_ATELIER, id), vol_signe = 0.4, hauteur_signe = 100,
        son_fin = son_fin, vol_fin = vol_fin, hauteur_fin = son_fin and 100 or nil, repli = "classique",
    })
end
StyleAtelier("vif", "Vif (sobre et rapide)", 0.60, 0.1333, nil, nil, { cochon = 0.1667 })
StyleAtelier("ample", "Ample (appuye, mains au visage)", 0.45, 0.2667,
    "slayn/arkaia/arkaia_tigre_zenith/arkaia_tigre_zenith_chakra.wav", 0.5)
StyleAtelier("katon", "Katon (signes vers la bouche, souffle)", 0.50, 0.1667,
    "slayn/arkaia/arkaia_matatabi/souris/s_fire_doux.wav", 0.5)
StyleAtelier("suiton", "Suiton (fluide, en vague)", 0.50, 0.2333,
    "slayn/arkaia/arkaia_ermite_01/d101nj1/water_splash_1.wav", 0.45)
StyleAtelier("futon", "Futon (tranchant, mains devant)", 0.50, 0.20,
    "slayn/arkaia/arkaia_futon/yu/s_whoosh.wav", 0.5)
StyleAtelier("raiton", "Raiton (vif, tremblement)", 0.50, 0.1333,
    "slayn/arkaia/arkaia_jutsu_raiton/raiton7.wav", 0.4, { cochon = 0.1667 })
StyleAtelier("doton", "Doton (lourd, mains basses)", 0.50, 0.2333,
    "slayn/arkaia/arkaia_doton/tombes/s_pl_se_crumble_rock_00.wav", 0.45)
StyleAtelier("une_main", "Une main (main droite seule)", 0.50, 0.1667)        -- bras gauche libre ; jamais par defaut (panel)
-- Style par defaut d'une technique (Slayn : « pas toujours avoir les memes ») : sa nature d'abord, puis son clan / KG / categorie,
-- puis son rang (petites techniques sobres, grandes techniques appuyees), puis sa famille. Cles en minuscules.
M.STYLE_DEFAUT = "classique"
M.STYLE_PAR_NATURE = M.STYLE_PAR_NATURE or { katon = "katon", suiton = "suiton", futon = "futon", raiton = "raiton", doton = "doton" }
M.STYLE_PAR_GROUPE = M.STYLE_PAR_GROUPE or {}
M.STYLE_PAR_RANG = M.STYLE_PAR_RANG or { E = "vif", D = "vif", A = "ample", S = "ample", SS = "ample" }
M.STYLE_PAR_FAMILLE = M.STYLE_PAR_FAMILLE or {}

function M.StylePret(ply, s)
    if not istable(s) then return false end
    if not s.entree then return s.geste ~= nil end
    if not (IsValid(ply) and ply.LookupSequence) then return false end
    local id = ply:LookupSequence(s.entree)
    return id ~= nil and id >= 0
end
function M.AtelierPret(ply) return M.StylePret(ply, M.STYLES.classique) end

-- ── Reglages par technique (panel) ────────────────────────────────────────────────────────────────────────────────────

-- cle de la technique dont on joue les signes : donnee, sinon celle qui part a ce tick (DeclencherTechnique pose Ark_LastCastJutsu
-- juste avant le handler ; les kits jouent leurs signes dans le handler)
function M.CleIci(ply, cle)
    if isstring(cle) and cle ~= "" then return cle end
    if IsValid(ply) and isstring(ply.Ark_LastCastJutsu) and ply.Ark_LastCastTime == CurTime() then return ply.Ark_LastCastJutsu end
    return nil
end
-- valeur du panel pour le champ `champ` de la technique `cle` (<cle>_mudra_actif, _mudra_vitesse, _mudra_style) ; nil = (auto),
-- 0 ou absente
function M.ReglageTech(cle, champ)
    if not (isstring(cle) and ARK_E) then return nil end
    local v = ARK_E(cle .. "_" .. champ)
    if v == nil or v == "(auto)" or v == "" then return nil end
    if isnumber(v) and v <= 0 then return nil end
    return v
end
-- "oui", "non" ou nil (regle commune)
function M.SignesTech(cle)
    local v = M.ReglageTech(cle, "mudra_actif")
    return (v == "oui" or v == "non") and v or nil
end
-- signes coupes au panel pour la technique qui part ici
function M.SignesCoupes(ply, cle)
    return M.SignesTech(M.CleIci(ply, cle)) == "non"
end
-- multiplicateur de vitesse de la technique (1 = duree du rang ; 2 = phase deux fois plus courte)
function M.VitesseTech(cle)
    local v = tonumber(M.ReglageTech(cle, "mudra_vitesse"))
    return (v and v > 0) and v or 1
end

M.RANG_NORME = { E = "E", D = "D", C = "C", B = "B", A = "A", S = "S", SS = "SS", ["S+"] = "SS", X = "SS", HIDEN = "SS",
    SSS = "SS", ["SSS+"] = "SS", WL = "SS" }                             -- au-dela de SS : duree du rang SS (la plus lente)
M.RANG_DE_SIGNES = { [1] = "D", [2] = "D", [3] = "C", [4] = "B", [5] = "A", [6] = "S" }  -- 7 et plus : SS
function M.RangNorme(r)
    if not isstring(r) then return nil end
    return M.RANG_NORME[string.upper((string.gsub(r, "%s", "")))]
end
function M.RangDeSignes(n)
    n = math.floor(tonumber(n) or 0)
    if n <= 0 then return nil end
    return M.RANG_DE_SIGNES[n] or "SS"
end
-- rang EN VIGUEUR de la technique : celui de son arbre, que le panel regle (<cle>_rank, applique a l'arbre par ARK_EQ)
function M.RangTech(cle)
    local e = isstring(cle) and M.EntreeTechnique and M.EntreeTechnique(cle)
    return e and istable(e.d) and e.d.rank or nil
end
-- duree de la phase pour le rang `r` (panel mudras_rang_*), nil si inconnue ou 0
function M.DureeRang(r)
    local k = M.RangNorme(r)
    local v = k and ARK_E and tonumber(ARK_E("mudras_rang_" .. string.lower(k)))
    return (v and v > 0) and v or nil
end

function M.StyleParDefaut(cle, nature, rang)
    local nat = isstring(nature) and string.lower(nature) or nil
    if nat and not M.STYLE_PAR_NATURE[nat] then nat = nil end               -- « technique » : cle passee a la place du rang
    local e = isstring(cle) and M.EntreeTechnique and M.EntreeTechnique(cle)
    local groupe = e and isstring(e.groupe) and string.lower(e.groupe) or nil
    if not nat and e and e.famille == "nature" then nat = groupe end
    local r = M.RangNorme(M.RangTech(cle)) or M.RangNorme(rang)
    return (nat and M.STYLE_PAR_NATURE[nat]) or (groupe and M.STYLE_PAR_GROUPE[groupe]) or (r and M.STYLE_PAR_RANG[r])
        or (e and M.STYLE_PAR_FAMILLE[e.famille]) or M.STYLE_DEFAUT
end

-- style joue pour cette phase : reglage de la technique, sinon son style par defaut ; repli tant que le modele ne le porte pas.
-- Rend id, definition.
function M.StyleDe(ply, cle, nature, rang)
    cle = M.CleIci(ply, cle)
    local id = M.ReglageTech(cle, "mudra_style")
    if not (isstring(id) and M.STYLES[id]) then id = M.StyleParDefaut(cle, nature, rang) end
    local vus = {}
    while isstring(id) and M.STYLES[id] and not vus[id] do
        vus[id] = true
        local s = M.STYLES[id]
        if M.StylePret(ply, s) then return id, s end
        id = s.repli or "v1"
    end
    return "v1", M.STYLES.v1
end
-- 06/12 partie 3 (Slayn : « signes plus lents et visibles assez longtemps pour etre reconnus, pour ralentir le rythme des
-- combats ») puis 18 h 42 (« les moodras sont encore un petit peu trop rapides… plutot 2 secondes a ajouter ») : phase des
-- signes = (n + 1) x pas + ajout, etalee sur les signes (pas de pose figee a la fin). 07/12 : cette regle ne sert plus que quand la
-- duree du rang est a 0 au panel (M.DureePhase). Panel : combat_signes_pas (0,4 s) et combat_signes_ajout (0).
function M.PasSignes()
    local v = ARK_E and tonumber(ARK_E("combat_signes_pas"))
    return (v and v > 0) and v or nil
end
function M.AjoutSignes()
    local v = ARK_E and tonumber(ARK_E("combat_signes_ajout"))
    return (v and v > 0) and v or 0
end
-- vitesse de signes du lanceur, appliquee a toute la phase (> 1 : plus lent) : pupille Izuno, equipement et malus (ARK_GetCastTime),
-- Ark_JutsuMudraSpeedMult (les memes que pour les mudras et les incantations V1)
function M.FacteurSignes(ply)
    local f = 1
    if not IsValid(ply) then return f end
    local iz = tonumber(ply.Ark_IzunoMudraMul)
    if iz and iz > 0 then f = f * math.Clamp(iz, 0.5, 1.5) end
    -- 14/12 (collier d'incantation) : collier, malus de mutilation (Ark_CastTimeMul) et signes ralentis par couches (lac de la
    -- Ryusetsuka...) = ARK_GetCastTime (ark_core/speed, serveur), le calcul des incantations. Sans lui (client) : le collier seul.
    local c = ARK_GetCastTime and tonumber(ARK_GetCastTime(ply, 1))
    if c and c > 0 and c == c then
        f = f * c
    else
        local eq = tonumber(ply.Ark_EquipCastSpeedPct)
        if eq and eq > 0 then f = f / (1 + eq / 100) end
        if ARK_CastSlowMul then f = f * ARK_CastSlowMul(ply) end
    end
    local sp = ply.GetNWFloat and tonumber(ply:GetNWFloat("Ark_JutsuMudraSpeedMult", 1))
    if sp and sp > 1 then f = f / sp end
    return f
end
-- Duree de toute la phase de n signes, avant le facteur du lanceur. 07/12 (Slayn : « pouvoir modifier la vitesse a laquelle
-- s'envoie un mudra. Et de base, faire en sorte qu'une rang S, le mudra est plus lent que les rangs genin ») :
--   1. duree de son rang (mudras_rang_* : rang en vigueur de l'arbre, sinon celui donne par le kit, sinon deduit du nombre de
--      signes : 2 D, 3 C, 4 B, 5 A, 6 S, 7 SS) ; rang a 0 : ancienne regle (n + 1) x combat_signes_pas + combat_signes_ajout ;
--   2. divisee par la vitesse de la technique au panel (<cle>_mudra_vitesse, 1 = le rang) : un nouveau reglage du rang suit donc
--      aussi les techniques reglees une a une.
function M.DureePhase(ply, n, cle, rang)
    n = tonumber(n) or 0
    cle = M.CleIci(ply, cle)
    local d = M.DureeRang(M.RangTech(cle)) or M.DureeRang(rang) or M.DureeRang(M.RangDeSignes(n))
    if not d then d = (n + 1) * (M.PasSignes() or M.PAS) + M.AjoutSignes() end
    return d / M.VitesseTech(cle)
end
-- (debut du 1er signe, pas entre deux signes) pour une phase de n signes ; la technique part a d0 + n x pas. La phase est
-- repartie sur l'entree et chaque signe (jamais de pose figee a la fin) : a parts egales pour un geste unique, dans les
-- proportions de sa fiche pour un style en chaine (sa chaine est etiree a la phase, M.JouerSignesAtelier). `nature` : style par
-- defaut (katon, futon…). Les facteurs du lanceur (Izuno, equipement, Ark_JutsuMudraSpeedMult) s'appliquent a toute la phase.
function M.Cadence(ply, n, cle, rang, nature)
    if M.ProxyActifs() then return M.PAS, M.PAS end
    local f = M.FacteurSignes(ply)
    n = tonumber(n) or 0
    if n <= 0 then local pas = M.PasSignes() or M.PAS return pas * f, pas * f end
    local total = M.DureePhase(ply, n, cle, rang)
    local _, s = M.StyleDe(ply, cle, nature, rang or M.RangDeSignes(n))
    if s and s.entree and (tonumber(s.duree_entree) or 0) > 0 and (tonumber(s.duree_signe) or 0) > 0 then
        local u = total / (s.duree_entree + n * s.duree_signe)
        return s.duree_entree * u * f, s.duree_signe * u * f
    end
    local p = total / (n + 1)
    return p * f, p * f
end
function M.DureeSignes(ply, n, cle, rang, nature)
    local d0, pas = M.Cadence(ply, n, cle, rang, nature)
    return d0 + (tonumber(n) or 0) * pas
end

-- Signes (GM.Modules.Mudra.Config de la reference : cheval -> Mudra_Cheval_loop, les autres -> Mudra_<Signe>) : sequence du modele,
-- duree (s, 25 i/s d'origine) et POSE jouee = position 3 s d'une boucle figee (nStart 3, nRate 0,00001) : 3 - floor(3 / L) x L
-- (travail/mudras/mudras_table.json d'octobre, « pose_s »).
M.SIGNES = {
    cheval  = { seq = "ark_nt_mudra_cheval_loop", duree = 0.24, pose = 0.12, nom = "Cheval" },
    chevre  = { seq = "ark_nt_mudra_chevre",      duree = 0.56, pose = 0.20, nom = "Chevre" },
    chien   = { seq = "ark_nt_mudra_chien",       duree = 0.76, pose = 0.72, nom = "Chien" },
    cochon  = { seq = "ark_nt_mudra_cochon",      duree = 0.68, pose = 0.28, nom = "Cochon" },
    coq     = { seq = "ark_nt_mudra_coq",         duree = 1.00, pose = 0.00, nom = "Coq" },
    dragon  = { seq = "ark_nt_mudra_dragon",      duree = 0.76, pose = 0.72, nom = "Dragon" },
    lievre  = { seq = "ark_nt_mudra_lievre",      duree = 0.80, pose = 0.60, nom = "Lievre" },
    rat     = { seq = "ark_nt_mudra_rat",         duree = 0.68, pose = 0.28, nom = "Rat" },
    serpent = { seq = "ark_nt_mudra_serpent",     duree = 0.24, pose = 0.12, nom = "Serpent" },
    singe   = { seq = "ark_nt_mudra_singe",       duree = 0.68, pose = 0.28, nom = "Singe" },
    tigre   = { seq = "ark_nt_mudra_tigre",       duree = 0.12, pose = 0.00, nom = "Tigre" },
}
-- sequence du modele -> { mdl, duree } (proxy client)
M.ANIMS = M.ANIMS or {}
for _, s in pairs(M.SIGNES) do M.ANIMS[s.seq] = { mdl = M.MODELE, duree = s.duree } end

-- Sequences de reference (SetMudras, dans l'ordre <Nature>_01 .. _11), recopiees de ark_natures/lua/ark_nt/natures/*.lua
M.SEQUENCES = {
    katon = {
        { "tigre", "serpent" },                                            -- Katon_01 (D)
        { "rat", "tigre" },                                                -- Katon_02 (D)
        { "tigre", "chevre", "singe" },                                    -- Katon_03 (C)
        { "dragon", "rat", "tigre" },                                      -- Katon_04 (C)
        { "tigre", "chien", "lievre", "rat" },                             -- Katon_05 (B)
        { "serpent", "tigre", "cheval", "cochon" },                        -- Katon_06 (B)
        { "tigre", "dragon", "rat", "singe", "cheval" },                   -- Katon_07 (A)
        { "chevre", "serpent", "cochon", "tigre", "chien" },               -- Katon_08 (A)
        { "tigre", "rat", "dragon", "chevre", "singe", "cochon" },         -- Katon_09 (S)
        { "lievre", "serpent", "cheval", "tigre", "chien", "coq" },        -- Katon_10 (S)
        { "serpent", "lievre", "coq", "chevre", "tigre", "rat", "dragon" }, -- Katon_11 (S+)
    },
    futon = {
        { "coq", "singe" },
        { "lievre", "coq" },
        { "coq", "rat", "chevre" },
        { "cochon", "coq", "dragon" },
        { "coq", "rat", "cheval", "singe" },
        { "cochon", "lievre", "coq", "dragon" },
        { "coq", "rat", "singe", "cheval", "lievre" },
        { "cochon", "dragon", "coq", "chevre", "chien" },
        { "coq", "cochon", "rat", "singe", "chien", "cheval" },
        { "dragon", "lievre", "coq", "tigre", "serpent", "chevre" },
        { "singe", "cochon", "dragon", "chevre", "coq", "rat", "chien" },
    },
    suiton = {
        { "chien", "rat" },
        { "singe", "chien" },
        { "chien", "dragon", "cochon" },
        { "cheval", "chien", "lievre" },
        { "chien", "serpent", "rat", "chevre" },
        { "tigre", "singe", "chien", "coq" },
        { "chien", "dragon", "rat", "cheval", "lievre" },
        { "cochon", "serpent", "chien", "singe", "chevre" },
        { "chien", "rat", "singe", "dragon", "tigre", "cheval" },
        { "coq", "chevre", "serpent", "lievre", "cochon", "chien" },
        { "chien", "rat", "dragon", "singe", "cheval", "lievre", "serpent" },
    },
    raiton = {
        { "serpent", "lievre" },
        { "dragon", "serpent" },
        { "serpent", "rat", "chien" },
        { "singe", "cheval", "serpent" },
        { "serpent", "chevre", "coq", "cochon" },
        { "tigre", "dragon", "singe", "serpent" },
        { "serpent", "lievre", "rat", "chien", "cheval" },
        { "dragon", "coq", "cochon", "tigre", "serpent" },
        { "serpent", "dragon", "rat", "chevre", "singe", "cheval" },
        { "coq", "cochon", "chien", "lievre", "tigre", "serpent" },
        { "serpent", "rat", "dragon", "chevre", "singe", "cheval", "chien" },
    },
    doton = {                                                              -- La reference : pas de Doton_11
        { "serpent", "chevre" },
        { "rat", "serpent" },
        { "serpent", "cochon", "chien" },
        { "tigre", "rat", "serpent" },
        { "serpent", "dragon", "cheval", "chevre" },
        { "singe", "coq", "lievre", "serpent" },
        { "serpent", "rat", "cochon", "chien", "dragon" },
        { "chevre", "cheval", "tigre", "singe", "serpent" },
        { "serpent", "rat", "dragon", "coq", "chevre", "singe" },
        { "cochon", "cheval", "chien", "lievre", "tigre", "serpent" },
    },
}
-- rang -> jutsus de reference de ce rang (variante 1 = le premier : _01, _03, _05, _07, _09, _11)
M.RANGS = {
    D = { 1, 2 }, C = { 3, 4 }, B = { 5, 6 }, A = { 7, 8 }, S = { 9, 10 },
    ["S+"] = { 11 }, HIDEN = { 11 }, X = { 11 },
}

function M.Sequence(nature, rang, variante)
    local t = M.SEQUENCES[string.lower(tostring(nature or ""))]
    local r = M.RANGS[string.upper(tostring(rang or ""))]
    if not t or not r then return nil end
    local i = r[math.Clamp(math.floor(tonumber(variante) or 1), 1, #r)]
    return t[i] or t[#t]                                                    -- Doton S+ : pas de _11 -> le dernier (_10)
end

-- delai (s) entre l'appui et le lancement de la technique : (n + 1) x 0,2 s ; 0 sans sequence
-- 26/11 anims de lancer (ark_mudras/sh_lancers.lua) : + l'avance de l'anim de lancer (lancer() part au moment ou l'anim sort le jutsu)
function M.Delai(nature, rang, variante, ply)
    local s = M.Sequence(nature, rang, variante)
    if not s or #s == 0 then return 0 end
    local signes = ply and M.DureeSignes(ply, #s, nil, rang, nature) or (#s + 1) * M.PAS  -- ply donne : sa cadence et son style
    return signes + (M.AvanceLancer and M.AvanceLancer(nature, rang) or 0)
end

-- 26/11 : anims de LANCER / Storm jouees apres les signes (tables partagees)
AddCSLuaFile("ark_mudras/sh_lancers.lua")
include("ark_mudras/sh_lancers.lua")

if SERVER then
    AddCSLuaFile("ark_mudras/cl_proxy.lua")
    util.AddNetworkString(M.NET_ETAT)
    util.AddNetworkString(M.NET_REPRISE)
    util.PrecacheModel(M.MODELE)
    util.PrecacheModel(M.MODELE_LANCERS)
    util.PrecacheSound(M.SON_SIGNE)
    util.PrecacheSound(M.SON_REUSSI)
    include("ark_mudras/sv_mudras.lua")
    include("ark_mudras/sv_signes_partout.lua")                           -- 06/12 partie 3 : signes de toutes les techniques
else
    include("ark_mudras/cl_proxy.lua")
end

