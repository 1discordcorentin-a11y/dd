-- oink.industries
-- lua source: addons/ark_creator/lua/ark_creator/sh_creator_corps_marques.lua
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

--  LES CICATRICES DU CORPS : ce qui se range en base et ce qui se dessine.
--
--  Le visage peint ses cicatrices dans la texture de la tête. Le corps ne peut pas : sur les 873 tenues, la peau est un
--  aplat de couleur, et le bras gauche partage les mêmes pixels que le droit dans 80 % des cas (mesuré le 29/12/2026).
--  Une cicatrice du corps est donc un petit maillage : les vrais triangles de peau de la tenue portée, avec le dessin
--  projeté dessus (cl_creator_corps_marques.lua). Rien n'est modifié dans la tenue ni dans sa matière.
--
--  La place d'une cicatrice est écrite par rapport AU CORPS (le long de l'os, autour de l'os), jamais par rapport à une
--  tenue : elle reste au même endroit quand le joueur se change.
-- ───────────────────────────────────────────────────────────────

ARK_MARQUES_CORPS = ARK_MARQUES_CORPS or {}
local CM = ARK_MARQUES_CORPS

CM.NB_MAX     = 8       -- cicatrices par personnage
CM.TAILLE_MIN = 15      -- longueur, en dixièmes d'unité (1 unité = 2,5 cm)
CM.FORCE_MIN  = 30      -- en dessous, on ne la voit plus
CM.FORCE_DEF  = 85
CM.TEXTE_MAX  = 400     -- huit cicatrices en tiennent 230 : au-delà, ce n'est pas notre texte

-- Coupe-circuit : « ark_cicatrices_corps 0 » dans la console du serveur. En cinq secondes, plus rien n'est dessiné ni préparé
-- chez les joueurs, sans redémarrer ; les écrans de réglage continuent. Une convar répliquée se crée des DEUX côtés.
CM.cvDessin = CreateConVar("ark_cicatrices_corps", "1", FCVAR_REPLICATED, "Cicatrices du corps chez les joueurs (0 = coupees)", 0, 1)

-- ── LES ZONES ──
--
-- L'identifiant est STOCKÉ : on ajoute à la fin, on ne réordonne jamais.
--   membre       le repère : l'os de départ et celui d'arrivée (CM.MEMBRES)
--   s0, s1       la plage le long du membre (0 = os de départ, 1 = os d'arrivée)
--   centre, tour l'angle du milieu et l'ouverture, en degrés : 0 = devant, 90 = vers l'extérieur du corps
--   cote         vrai si la zone existe à gauche et à droite
--   max          la plus grande longueur, en dixièmes d'unité
-- PAS D'EMPLACEMENT INTIME : ni bassin, ni haut de cuisse, ni poitrine d'une femme (voir CM.Permis).
CM.ZONES = {
    { nom = "Bras",       membre = "bras",   s0 = .24, s1 = .98, centre =  90, tour = 360, cote = true, max = 120, t = 60 },
    { nom = "Avant-bras", membre = "avant",  s0 = .04, s1 = .92, centre =  90, tour = 360, cote = true, max = 120, t = 60 },
    { nom = "Épaule",     membre = "bras",   s0 = .02, s1 = .34, centre =  90, tour = 240, cote = true, max = 100, t = 50 },
    { nom = "Torse",      membre = "tronc",  s0 = .52, s1 = .90, centre =   0, tour = 130, max = 160, t = 90,
      femme = { s0 = .82, s1 = .92 } },
    { nom = "Ventre",     membre = "tronc",  s0 = .18, s1 = .48, centre =   0, tour = 150, max = 140, t = 70 },
    { nom = "Dos",        membre = "tronc",  s0 = .20, s1 = .92, centre = 180, tour = 140, max = 200, t = 120 },
    { nom = "Cuisse",     membre = "cuisse", s0 = .24, s1 = .92, centre =  45, tour = 360, cote = true, max = 140, t = 80 },
    { nom = "Mollet",     membre = "mollet", s0 = .06, s1 = .88, centre =  60, tour = 360, cote = true, max = 120, t = 60 },
}

-- Les tenues de l'écran de réglage, quand celle du personnage cache la zone. Toujours habillé : pour une femme, la poitrine
-- est couverte. Relevé sur les 1 642 tenues et formes (outils/tenues_visibles.py). Une par zone, dans l'ordre de CM.ZONES.
do
    local D = "models/slayn/arkaia/"
    local TORSE  = D .. "arkaia_outfit_top_naked/arkaia_outfit_top_naked.mdl"
    local COURTE = D .. "arkaia_tenue_573ab80d1b/arkaia_tenue_573ab80d1b.mdl"
    local DOS    = D .. "arkaia_woman_leg_sable/arkaia_woman_leg_sable.mdl"
    CM.APERCU = {
        homme = { TORSE, TORSE, TORSE, TORSE, TORSE, TORSE, COURTE, COURTE },
        femme = { COURTE, COURTE, COURTE, DOS, COURTE, DOS, COURTE, COURTE },
    }
end

CM.MEMBRES = {
    bras   = { a = "UpperArm", b = "Forearm" },
    avant  = { a = "Forearm",  b = "Hand" },
    cuisse = { a = "Thigh",    b = "Calf" },
    mollet = { a = "Calf",     b = "Foot" },
    tronc  = { a = "Pelvis",   b = "Neck1" },
}

-- ── LES TEINTES ──
-- La part de lumière RETIRÉE à la peau, par canal : la cicatrice suit donc la carnation, l'ombre et la nuit.
-- `clair` : une vieille cicatrice blanche, qui en ajoute au lieu d'en retirer.
CM.TEINTES = {
    { nom = "Rosée",    r = .44, g = .80, b = .62 },
    { nom = "Brune",    r = .64, g = .80, b = .82 },
    { nom = "Violacée", r = .62, g = .86, b = .64 },
    { nom = "Blanche",  r = .40, g = .70, b = 1.0, clair = true },
}

-- ── LES DESSINS ──
-- Tous tracés par nous (Createur_Personnage/cicatrices/outils/dessiner.py). L'indice est STOCKÉ : on ajoute à la fin.
--   t           la longueur naturelle, en dixièmes d'unité ; x, y, w, h : la case dans l'atlas de 2048
CM.ATLAS   = "ark_creator/ark_cr_corps"
CM.ATLAS_T = 2048
CM.FAMILLES = { "Balafres", "Entailles", "Griffures", "Marques", "Sutures" }
CM.DESSINS = {
    { nom = "Longue balafre", famille = 1, t = 90, x = 1864, y = 0, w = 144, h = 592 },  -- 1
    { nom = "Balafre branchue", famille = 1, t = 90, x = 1672, y = 0, w = 192, h = 592 },  -- 2
    { nom = "Balafre courbe", famille = 1, t = 70, x = 392, y = 592, w = 248, h = 496 },  -- 3
    { nom = "Balafre brisée", famille = 1, t = 70, x = 640, y = 592, w = 192, h = 496 },  -- 4
    { nom = "Entaille fine", famille = 2, t = 50, x = 1712, y = 1480, w = 96, h = 392 },  -- 5
    { nom = "Entaille large", famille = 2, t = 50, x = 1568, y = 1480, w = 144, h = 392 },  -- 6
    { nom = "Entailles parallèles", famille = 2, t = 60, x = 1272, y = 592, w = 392, h = 392 },  -- 7
    { nom = "Entailles croisées", famille = 2, t = 60, x = 0, y = 1088, w = 392, h = 392 },  -- 8
    { nom = "Griffures", famille = 3, t = 60, x = 392, y = 1088, w = 392, h = 392 },  -- 9
    { nom = "Griffures longues", famille = 3, t = 90, x = 1328, y = 0, w = 344, h = 592 },  -- 10
    { nom = "Griffes larges", famille = 3, t = 60, x = 784, y = 1088, w = 392, h = 392 },  -- 11
    { nom = "Éraflures", famille = 3, t = 50, x = 1176, y = 1088, w = 392, h = 392 },  -- 12
    { nom = "Éclats", famille = 4, t = 60, x = 1568, y = 1088, w = 392, h = 392 },  -- 13
    { nom = "Suture droite", famille = 5, t = 50, x = 1128, y = 592, w = 144, h = 448 },  -- 14
    { nom = "Suture courbe", famille = 5, t = 60, x = 832, y = 592, w = 296, h = 448 },  -- 15
    { nom = "Suture en Y", famille = 5, t = 70, x = 0, y = 592, w = 392, h = 496 },  -- 16
    { nom = "Brûlure", famille = 4, t = 50, x = 0, y = 1480, w = 392, h = 392 },  -- 17
    { nom = "Brûlure étendue", famille = 4, t = 100, x = 544, y = 0, w = 392, h = 592 },  -- 18
    { nom = "Impact", famille = 4, t = 20, x = 1808, y = 1480, w = 192, h = 192 },  -- 19
    { nom = "Trois impacts", famille = 4, t = 60, x = 392, y = 1480, w = 392, h = 392 },  -- 20
    { nom = "Morsure", famille = 4, t = 40, x = 784, y = 1480, w = 392, h = 392 },  -- 21
    { nom = "Marque de foudre", famille = 4, t = 100, x = 936, y = 0, w = 392, h = 592 },  -- 22
    { nom = "Lacération en étoile", famille = 2, t = 50, x = 1176, y = 1480, w = 392, h = 392 },  -- 23
    { nom = "Coups de fouet", famille = 1, t = 140, x = 0, y = 0, w = 544, h = 592 },  -- 24
}

-- ── LE CORPS DE RÉFÉRENCE ──
-- La distance de la peau à l'axe du membre, relevée sur 292 tenues (homme et femme) : 15 hauteurs x 24 directions, deux
-- chiffres par case, en dixièmes d'unité. Sert à dérouler la peau : une cicatrice garde ses proportions autour d'un bras.
CM.CORPS_NS, CM.CORPS_NT = 15, 24
CM.CORPS_S0 = { bras = -.5 }     -- le relevé du bras commence au-dessus de l'épaule ; les autres à 0
CM.CORPS = {
    ["homme/bras"] = "212117131010110907050506081318232628313334332923222122191718191712080708101418222528313435343126242120171616161512100910131620232730343739383429272320171514141211111213151822252932353840403631292623201716141312121314151821242629313335363532292623211816151312121313151619212324262931333331282522201715141212111112131517192122242629313129262421181614131111101011121316182021232628292928252320171514121110101011111315171921232527282827252219171513121110101010111214161820222426272726242219171413121010101010101113151719212325262626242119161413111009090910101113151718212224252625232118151312110909090909101112141618202223252524222017151211100908090909091012141618202123242423211917141211100908080909101112141618202122232423",
    ["homme/avant"] = "211917151311111009090910101113151718202122232322211917151312111009091010111213151719202122232322211917161412111110091010111213151719202222232222201917161412111110091010111213151718202122222221201817151412111110090910111213151718192122222121191716141311101010090910111213151618192021212120181615141311111010090910111213151617181920202019171514131211101009090910111213151617181920201918161514121110090909090910111213141616171819191817161413111009090809090910111213141516161718181717151312111009080809090910111213141415151617171716141211100908080808080910111213131414151516161615131210090908070707080910111213131313141415151515131109080808070707080911121213131212131314151514121109080808070707091011121212121212121314151414",
    ["homme/cuisse"] = "343433323232313029282828282828282929293031323334343433323232313029282828282828292929293031323334353433323231313029282828282828292929303031323334353433323231302929292828282828282929303031323435353433323131302929292928282828282929303031323435353432313131313029282827272728282829293031323335353433323131313129282727272727272828292930313334343433323232333331292828282727272728282829303234323231303030313029282828282827272727272828303132302929282829302929292928282827272726262627272930282827272728292929292929282827272625252425262728272626262627272828282828282727262525242424252626252524242425262626272727272625252423232323232425242423232323242526262727262524242322222122222323232322222222232425262626262524232221212020212222",
    ["homme/mollet"] = "202020202020212224252626262524222120191818181919191919191920212224252626252423222019181817181818181818192021222324252626252423222019181717171718181818192021232425262726262523222019181717171717181819202122232426272727262523222019181817171818181819192021222425262726262523222019191817171718181818181819212224242525252423222120191818171818181717171818202121222323232322212020191818181818181717171718181920202121212120201918181818181818181717171717171718191919191919191818181818181818181817161515151616171717171717181818181818181919191816161514141414141414141516161617171818191919201817151514131312121213131314141516171819202121211917151413121212111111121213131415161819212222232118161514131211111111111112131415161820222324",
    ["homme/tronc"] = "545558606060606060605959595960606060606060585654535558606059575554525252525252545658606060585553525357616157524641373535353537414653586060585453535558616157504235312928282931354250565960585554545558606058514336312827272931364350565859575554555657596058524437322927272932374451565858575655565758606058534638332927272933384552565859585756565659606159554841353129293135414854586060595756555759616261585244373331313338455257616161595756555759626363605447403532323540475460636362595755545659636566645749413633333642495764666562595654505256626973706151423634343742516270736962565250444650586975736250413532323541506373756858504644363842505966655645373229293237465665665950423836293134394448494539332926262933394650504539343129",
    ["femme/bras"] = "232318131010100805040506091319242730323435332924232222191718181410070808101419232729323434333126242120171616161411091011131620242629313334353329272320171515141211111213151822252729313335363532292622191715141312121314161821242627293133353533292623201816141312121213151719222425272931333332272522191715141211111112131517202223252729313130262320181514121110101011121316182022242629302928252219171513121110101011111315171921232527282827242219171513121110101010111214161820222426272726242219161413121010101010101113151719212325262625232118161413111009090909101113151719212224252525232018151312110909090909101112141618202223252524221917141211100909090909091012141618202223242423211916141211100909080909101012141618202123242423",
    ["femme/avant"] = "201917151311111009090910101113151718202222232322201917151312111009091010111213151719202222232322201917151312111110091010111213151719202223232222201917151412111110091010111213151718202122222221191816151412111110100910111213151718192122222120181715141311111010090910111213151718192021212020171615141311111010090910111213151617182020202019171514131211101010090910101213151617181920201918161513121110100909090910111213141616171819191817151412111009090909090909111213141516161718181717151312111009080809090910111213141415161617171716141211100908080808080910111213131414151516161615131110090908070707080910111213131313141415161514131109080808070707080911121213131213131414151514121109080808070707091011121213121212121314151514",
    ["femme/cuisse"] = "282931333539434444444444423935322826242425262627282931333539434444444444423935322826242425262627282931333539434443444444423935322826242425262727293031333538414242424242403835312926242425262728313232333435373737383838373533312927262526272930313232323333343535363636353432302927262627282930303031323232333435353635343331302826252525262729282930313232313335353534333130282725242323242627282929293030303132323232313029272625242424252627292828282929293030303030292927262625252525262728282727272728282929292928282727262524242424252627262625252626272728282827272626252424242323242526252524242424252626272727262625242323232323232425242424232323242526262726262524232322222222222323232222212121222425252626262524232221212020212122",
    ["femme/mollet"] = "191919191919202123252626262523222120191818181919181918181919202223252626252423222019181817171818181818181920212324252626252423222019181717171718181818192021222425262626262523222019181717171717181819202021222425262726252523222019191817181818181818192020222324262626252523222120191817171818181818181819202223242525242423222220191918181818181817171818202021222222222222212120191918181818181817171718191919202020202020201919181818181818181717171717181818181818191919181818181819191818181817161616161616161616161717171718181819191919191816151514141414141414141515161617171819192019201816151414131212121212131314141516171819202121211917151413121211111111121213131415161819212222232118161413121211111111111112121315161820222424",
    ["femme/tronc"] = "535558616262626161616060605959595959585857555352535558606160585655545252515252535456575858565352525457585855504542383534343538414550545757565452515355555451453934302726262730343945515455555352515253545249443833292625252629333844495253535251535454545350453933292725252729333945495253545453565656565452484235312826262831354147515355565656596060595855514639333028283034394551555759606059636565636159555043373230303237435055596163656564686968666462595346393532323540475459626366686968687069676666635648423633333642505764666667697068626465677072706150423734343743516170737067656462505357627075726250413532323541506273757062575350384145526066645645373229293237455664666052454138303235394448494538332926262933394549484440353230",
}

-- ── LES ENDROITS INTERDITS ──
-- La force du dessin en ce point de peau, de 0 (rien) à 1. Vaut pour chaque point, pas seulement pour la place choisie :
-- une longue balafre posée sur le ventre s'efface d'elle-même. s = place le long du membre, d = degrés depuis l'avant.
local function Rampe(x, a, b) return math.Clamp((x - a) / (b - a), 0, 1) end
function CM.Permis(membre, s, d, femme)
    if membre == "cuisse" then return Rampe(s, .10, .18) end
    if membre ~= "tronc" then return 1 end
    local f = Rampe(s, .06, .13)                                                          -- le bassin, devant comme derrière
    if femme and s > .44 then                                                             -- la poitrine
        f = math.min(f, math.max(Rampe(s, .78, .84), Rampe(-s, -.49, -.44), Rampe(d, 80, 95)))
    end
    return f
end

-- ── LES TENUES SANS MASQUE ──
-- 121 tenues n'ont pas d'alpha : rien n'y dit où est la peau, et leur blanc est aussi bien un manteau qu'un bras. Elles ne
-- portent pas de cicatrice, sauf ces textures regardées une par une le 29/12/2026 (tout leur blanc est de la peau).
CM.SANS_MASQUE = {
    ["slayn/arkaia/arkaia_tenues/t_dbe860210006f1028947"] = true,
    ["slayn/arkaia/arkaia_tenues/t_c3c2970aa8331b3468ba"] = true,
    ["slayn/arkaia/arkaia_tenues/t_4f739cfe4764dce4472e"] = true,
    ["slayn/arkaia/arkaia_outfit_hana_member_2/texture_skin"] = true,
}

-- L'inverse : du tissu marqué comme de la peau (une ceinture, une écharpe, une robe). Le jeu le teinte en couleur peau.
CM.PAS_PEAU = {
    ["arkaia/slayn/553/texture_main"] = true,
    ["models/slayn/arkaia/arkaia_woman_dress_12/arkaia_woman_dress_12/t_chr_woman_dress_12_bc"] = true,
    ["slayn/arkaia/arkaia_tenues/t_f3755839e2d8082dcc8a"] = true,
}

-- ── LE FORMAT ──
--
-- Neuf entiers par cicatrice, séparés par des virgules ; les cicatrices par des points-virgules :
--   zone, côté, dessin, place le long (0-100), place autour (0-359), taille, angle (0-359), teinte, force (30-100)
-- côté : 0 pour le tronc, 1 à gauche, 2 à droite.
-- Le client propose, ces fonctions disposent : c'est la seule porte d'entrée, au serveur comme au client.
local floor, Clamp = math.floor, math.Clamp

-- Des chiffres et rien d'autre : « nan », « inf », « 0x1F » ou « 1e9 » ne passent pas.
local function Entier(v)
    if isnumber(v) then
        if v ~= v or v < 0 or v > 100000 then return nil end
        return floor(v + .5)
    end
    if not isstring(v) or #v > 6 or not string.find(v, "^%d+$") then return nil end
    return tonumber(v)
end

function CM.TailleMax(zone)
    local z = CM.ZONES[zone]
    return z and z.max or CM.TAILLE_MIN
end

function CM.Nettoyer(m)
    if not istable(m) then return nil end
    local z, id = Entier(m.zone), Entier(m.id)
    local Z = z and CM.ZONES[z]
    if not Z or not id or not CM.DESSINS[id] then return nil end
    local cote = 0
    if Z.cote then cote = Entier(m.cote) == 2 and 2 or 1 end
    return {
        zone   = z,
        cote   = cote,
        id     = id,
        s      = Clamp(Entier(m.s) or 50, 0, 100),
        a      = (Entier(m.a) or 180) % 360,
        taille = Clamp(Entier(m.taille) or Z.t, CM.TAILLE_MIN, Z.max),
        angle  = (Entier(m.angle) or 0) % 360,
        teinte = Clamp(Entier(m.teinte) or 1, 1, #CM.TEINTES),
        force  = Clamp(Entier(m.force) or CM.FORCE_DEF, CM.FORCE_MIN, 100),
    }
end

-- Une liste propre d'au plus NB_MAX cicatrices, sans trou.
function CM.NettoyerListe(liste)
    local out = {}
    if not istable(liste) then return out end
    for i = 1, CM.NB_MAX do
        local m = CM.Nettoyer(liste[i])
        if m then out[#out + 1] = m end
    end
    return out
end

-- Le texte d'une cicatrice DÉJÀ nettoyée.
function CM.Texte(m)
    return string.format("%d,%d,%d,%d,%d,%d,%d,%d,%d",
        m.zone, m.cote, m.id, m.s, m.a, m.taille, m.angle, m.teinte, m.force)
end

-- Ce qui part en base et sur le réseau. Chaîne vide = aucune cicatrice, le cas de presque tout le monde.
function CM.Encoder(liste)
    local propre, p = CM.NettoyerListe(liste), {}
    for i = 1, #propre do p[i] = CM.Texte(propre[i]) end
    return table.concat(p, ";")
end

function CM.Decoder(texte)
    local out = {}
    if not isstring(texte) or texte == "" or #texte > CM.TEXTE_MAX then return out end
    for bloc in string.gmatch(texte, "[^;]+") do
        if #out >= CM.NB_MAX then break end
        local v = string.Explode(",", bloc)
        if #v == 9 then
            local m = CM.Nettoyer({ zone = v[1], cote = v[2], id = v[3], s = v[4], a = v[5],
                                    taille = v[6], angle = v[7], teinte = v[8], force = v[9] })
            if m then out[#out + 1] = m end
        end
    end
    return out
end

-- Le serveur ne garde que ce passage : ce qui entre d'un client ressort borné, ou vide.
function CM.Propre(texte)
    if not isstring(texte) or texte == "" then return "" end
    return CM.Encoder(CM.Decoder(texte))
end

-- Une cicatrice neuve, au milieu de sa zone.
function CM.Neuve(zone, cote, id)
    local d = CM.DESSINS[id]
    return CM.Nettoyer({ zone = zone, cote = cote, id = id, s = 50, a = 180, taille = d and d.t, angle = 0,
                         teinte = 1, force = CM.FORCE_DEF })
end

