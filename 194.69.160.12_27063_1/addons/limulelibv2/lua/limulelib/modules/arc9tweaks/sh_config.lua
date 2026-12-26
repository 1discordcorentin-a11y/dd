-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/arc9tweaks/sh_config.lua
--[[ Reglages ARC9 exposes dans le menu (LimuleLib.ServerConfig).

     Le schema suffit : l'editeur d'UI se genere tout seul, la persistance JSON,
     la sanitisation, la permission et la synchro aux clients sont deja gerees
     par sh_serverconfig.lua.

     POINT CLE : onApply est appele sur les DEUX realms — serveur au Register et a
     chaque sauvegarde, client a chaque reception de la synchro. Un seul callback
     couvre donc les stats de surchauffe (qui doivent exister des deux cotes : le
     serveur accumule la chaleur, le client affiche la jauge) et le masquage du
     reticule (client uniquement, c'est la que le dessin se decide). ]]

if not LimuleLib or not LimuleLib.ServerConfig then return end

--[[ Valeurs proposees par defaut dans le menu. Deux contraintes dictent ces
     chiffres, et les ignorer rend la surchauffe litteralement inatteignable :

     1. Arme a bande : la capacite doit etre INFERIEURE a la taille de bande,
        sinon on recharge avant d'avoir chauffe.
     2. Arme a chargeur : la chaleur doit survivre au rechargement. Dissipation x
        duree_de_rechargement doit rester bien en dessous de ce qu'un chargeur
        apporte, sinon on refroidit plus vite qu'on ne chauffe.

     Le commentaire de fin de ligne donne le tir continu avant surchauffe, calcule
     depuis la cadence reelle lue en jeu. Ce sont des points de depart, pas un
     equilibrage : ils n'ont pas ete joues. ]]
local OVERHEAT_DEFAULTS = {
    -- 150 coups / 500 RPM. Canon lourd refroidi par air : ~60 % d'une bande.
    { class = "arc9_doi_m1919",   capacity = 90,  dissipation = 8 },  -- ~11 s
    -- 100 coups / 1300 RPM. La cadence en fait le plus rapide a chauffer du lot.
    { class = "arc9_doi_mg42",    capacity = 75,  dissipation = 8 },  -- ~3.5 s
    -- 50 coups / 1000 RPM. Une bande complete ne suffit pas, deux d'affilee oui.
    { class = "arc9_doi_mg34",    capacity = 60,  dissipation = 7 },  -- ~3.6 s
    -- 20 coups / 600 RPM. Dissipation basse, sinon le rechargement efface plus de
    -- chaleur que le chargeur n'en apporte.
    { class = "arc9_doi_bar",     capacity = 40,  dissipation = 3 },  -- ~4 chargeurs
    -- 30 coups / 500 RPM, canon a changement rapide.
    { class = "arc9_doi_bren",    capacity = 55,  dissipation = 4 },  -- ~3 chargeurs
    -- 47 coups / 600 RPM, radiateur autour du canon.
    { class = "arc9_doi_lewis",   capacity = 80,  dissipation = 5 },  -- ~3 camemberts
    -- 250 coups / 500 RPM, refroidie par EAU : encaisse une bande entiere.
    { class = "arc9_doi_vickers", capacity = 400, dissipation = 20 }, -- ~48 s
}

--[[ Armes enrayables par defaut. `shots` est le nombre MOYEN de coups entre deux
     enrayages : 120 veut dire une chance sur 120 a chaque balle, soit environ un
     incident tous les quatre chargeurs de Sten.

     Choix assume : uniquement des armes qui n'ont PAS la surchauffe. Sur une arme
     a surchauffe, ThinkHeat rappelle FixHeat des que le canon refroidit et
     debloque tout seul (sh_jamming.lua), ce qui viderait l'enrayage de son sens.

     Les chiffres suivent la reputation des modeles plus qu'une mesure : ce sont
     des points de depart, ils n'ont pas ete joues. ]]
local MALFUNCTION_DEFAULTS = {
    -- Le Sten, la reference de l'arme qui coince — chargeur lateral, tolerances
    -- larges, fabrique pour couter trois francs six sous.
    { class = "arc9_doi_sten",     shots = 120, wait = 0.5 },
    -- Mk. 5 : meme mecanisme, meilleure finition.
    { class = "arc9_doi_sten_mk5", shots = 150, wait = 0.5 },
    -- FG 42 : mecanisme complexe et cher, sensible a la salete.
    { class = "arc9_doi_fg42",     shots = 200, wait = 0.5 },
    -- G 43 : systeme a gaz qui s'encrasse.
    { class = "arc9_doi_g43",      shots = 220, wait = 0.5 },
    -- StG 44 : production de guerre, qualite variable.
    { class = "arc9_doi_stg44",    shots = 250, wait = 0.5 },
    -- M3 : rustique mais ca tient.
    { class = "arc9_doi_m3",       shots = 300, wait = 0.5 },
    -- MP 40 : fiable, sauf le chargeur.
    { class = "arc9_doi_mp40",     shots = 400, wait = 0.5 },
}

--[[ Liste des armes ARC9 pour les menus deroulants. Calculee a l'ouverture du
     menu plutot que figee : les packs montes changent d'un serveur a l'autre.
     Le type "choice" avec plus de dix entrees passe automatiquement sur la liste
     deroulante avec recherche. ]]
local function arc9ClassOptions()
    -- Convention maison : { value = identifiant, label = nom lisible }. On
    -- affiche le nom du spawnmenu (PrintName) et on stocke la classe ;
    -- le deroulant cherche dans les deux.
    local out = {}

    for _, swep in ipairs(weapons.GetList()) do
        local class = swep.ClassName
        if class and weapons.IsBasedOn(class, "arc9_base") then
            out[#out + 1] = {
                value = class,
                label = swep.PrintName and swep.PrintName ~= "" and swep.PrintName or class,
            }
        end
    end

    table.sort(out, function(a, b) return a.label < b.label end)
    return out
end

--[[ Applique la config aux tables d'armes. Les applicateurs sont resolus ICI, a
     l'appel, et pas captures au chargement : leurs fichiers ne sont peut-etre pas
     encore passes quand celui-ci s'execute. ]]
local function applyAll(cfg)
    if not cfg then return end

    local T = LimuleLib.ARC9Tweaks
    if not T then return end

    --[[ La surchauffe passe en premier : sur une arme qui aurait les deux, son
         repli d'animation "fix" gagne, et un changement de canon est plus juste
         qu'un claquement a vide pour un canon rouge. ]]
    local nHeat = T.ApplyOverheat and T.ApplyOverheat(cfg.Overheat) or 0
    local nJam = T.ApplyMalfunction and T.ApplyMalfunction(cfg.Malfunction) or 0

    if CLIENT and T.ApplyCrosshair then
        T.ApplyCrosshair(cfg.HideCrosshair == true)
    end

    --[[ GMod copie la table de l'arme au spawn : sans cette repropagation, la
         config se sauvegarde correctement et le jeu ne change pas tant que le
         joueur n'a pas rechange d'arme. Serveur uniquement, et seulement si
         quelqu'un est connecte — au demarrage personne n'a encore d'arme. ]]
    if SERVER and T.ReapplyToPlayers and #player.GetAll() > 0 then
        T.ReapplyToPlayers()
    end

    if SERVER then
        MsgC(Color(210, 160, 50), "[LimuleLib] Reglages ARC9 appliques ("
            .. nHeat .. " en surchauffe, " .. nJam .. " enrayable(s)).\n")
    end
end

--[[ L'identifiant DOIT etre celui du module (le nom du dossier), sinon le menu
     affiche deux entrees : le module d'un cote avec un panneau vide, la config de
     l'autre. cl_settings_menu.lua relie les deux en comparant les id — une config
     dont l'id correspond a un module est retiree de la section "Configuration
     serveur" et devient un bouton "Configurer" dans le panneau du module. ]]
local CONFIG_ID = "arc9tweaks"

LimuleLib.ServerConfig.Register({
    id = CONFIG_ID,
    name = "Armes ARC9",

    fields = {
        {
            key = "HideCrosshair",
            name = "Masquer le réticule de hanche",
            type = "bool",
            default = false,
        },
        {
            key = "Overheat",
            name = "Surchauffe",
            type = "list",
            default = OVERHEAT_DEFAULTS,
            --[[ Pas de saut de ligne dans les aides : WordWrap ne decoupe que sur
                 les espaces, un \n se retrouve colle a un mot et fausse la mesure
                 de largeur. Un seul paragraphe, ca tient largement. ]]
            help = "Le canon prend un point de chaleur par coup tiré. Arrivée à la capacité, "
                .. "l'arme se bloque et refuse de tirer tant qu'elle n'est pas redescendue à zéro, "
                .. "avec une jauge dans le HUD pendant ce temps. "
                .. "Les armes absentes de cette liste ne surchauffent jamais.",
            entry = {
                { key = "class", name = "Arme", type = "choice", width = 240, options = arc9ClassOptions,
                  help = "L'arme concernée. La liste ne propose que les armes ARC9 montées sur ce serveur." },
                { key = "capacity", name = "Capacité", type = "int", width = 160, default = 100, min = 1, max = 2000,
                  help = "Nombre de coups tirés d'affilée avant que le canon lâche. "
                      .. "Doit rester SOUS la taille du chargeur ou de la bande : au-dessus, on recharge "
                      .. "avant d'avoir chauffé et la surchauffe n'arrive jamais. Le M1919 est à 90 pour "
                      .. "une bande de 150." },
                { key = "dissipation", name = "Refroidissement", type = "int", width = 190, default = 10, min = 1, max = 200,
                  help = "Chaleur évacuée par seconde, une fois passée une seconde sans tirer. "
                      .. "À comparer à la durée d'un rechargement : si l'arme refroidit plus pendant qu'on "
                      .. "recharge qu'un chargeur n'apporte de chaleur, elle ne surchauffera jamais. D'où le "
                      .. "BAR à 3 avec ses chargeurs de 20, contre la Vickers à 20 avec sa bande de 250." },
            },
        },
        {
            key = "Malfunction",
            name = "Enrayage",
            type = "list",
            default = MALFUNCTION_DEFAULTS,
            help = "À chaque tir, l'arme peut se bloquer. Elle claque alors à vide jusqu'à ce que le "
                .. "joueur appuie sur la touche de rechargement, qui dégage l'arme au lieu de recharger. "
                .. "À éviter sur une arme qui a aussi la surchauffe : celle-ci la débloque toute seule "
                .. "en refroidissant. Les armes absentes de cette liste ne s'enraient jamais.",
            entry = {
                { key = "class", name = "Arme", type = "choice", width = 240, options = arc9ClassOptions,
                  help = "L'arme concernée. La liste ne propose que les armes ARC9 montées sur ce serveur." },
                { key = "shots", name = "Coups / panne", type = "int", width = 170, default = 300, min = 10, max = 5000,
                  help = "Nombre MOYEN de coups entre deux enrayages : la chance par balle vaut 1 divisé "
                      .. "par cette valeur. 120 donne une chance sur 120 à chaque tir, soit un incident "
                      .. "tous les quatre chargeurs de Sten environ. Plus la valeur est haute, plus l'arme "
                      .. "est fiable. C'est un tirage au sort à chaque balle et pas un compteur : deux "
                      .. "enrayages peuvent très bien tomber coup sur coup." },
                { key = "wait", name = "Blocage", type = "float", width = 150, default = 0.5, min = 0, max = 5,
                  help = "Temps mort, en secondes, entre l'enrayage et le moment où le joueur peut dégager "
                      .. "l'arme. À 0 on enchaîne immédiatement et l'incident passe presque inaperçu ; "
                      .. "au-delà d'une seconde ça devient punitif." },
            },
        },
    },

    onApply = function(cfg) applyAll(cfg) end,
})

--[[ ServerConfig.Register applique IMMEDIATEMENT, mais rien ne garantit que
     sh_overheat.lua et cl_crosshair.lua soient deja charges a ce moment : le
     chargeur de modules parcourt le dossier sans ordre impose. Et meme s'ils
     l'etaient, les armes ARC9 ne sont pas forcement enregistrees.

     On rejoue donc quand la partie est montee. C'est ce passage-la qui compte
     vraiment ; celui du Register ne fait qu'amorcer. ]]
hook.Add("InitPostEntity", "LimuleLib.ARC9Tweaks.Apply", function()
    applyAll(LimuleLib.ServerConfig.Get(CONFIG_ID))
end)

-- Rechargement a chaud du module : la partie tourne deja, InitPostEntity ne
-- repassera pas.
if _G.ARC9 and weapons.GetStored("arc9_base") then
    applyAll(LimuleLib.ServerConfig.Get(CONFIG_ID))
end

