-- oink.industries
-- lua source: addons/lp_redemarrage/lua/lp_redemarrage/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_redemarrage : configuration (partagée)
---------------------------------------------------------------------------]]
LPReboot = LPReboot or {}
LPReboot.Config = {
    -- heures de Paris (heure d'été gérée), format "HH:MM"
    Horaires = { "06:00", "19:00" },
    -- un redémarrage automatique n'a jamais lieu moins de N minutes après le démarrage du serveur
    -- (serveur relancé à 13 h 50 après un crash → pas de redémarrage à 14 h, le suivant est à 6 h)
    MinApresDemarrage = 60,

    -- préavis (secondes avant le redémarrage) : bandeau + chat + son
    Avis = { 1800, 1200, 900, 600, 300, 120, 60, 30 },
    CompteARebours = 10,         -- grand compte à rebours au centre de l'écran les N dernières secondes

    -- activités longues refusées N secondes avant (braquages PAYDAY / banque / bijouterie, go-fast, convoyeur)
    BlocageActivites = 1200,

    -- fin : les joueurs sont déconnectés avec ce message (leurs données sont sauvegardées comme à une déconnexion
    -- normale), puis le serveur attend N secondes (fin des requêtes MySQL) avant de redémarrer
    MessageDeconnexion = "Liberty Paris redémarre. Dans 1 min 30, tape « retry » dans la console pour revenir.",
    AttenteSauvegarde = 5,
    -- "_restart" (le moteur redémarre seul) ou "quit" (le panneau Axohost doit relancer le serveur)
    Methode = "_restart",

    -- fréquentation : nombre de joueurs relevé toutes les 10 min (pour choisir les heures creuses)
    Frequentation = true,
}

function LPReboot.FormatDuree(s)
    s = math.max(0, math.floor(s))
    local minutes, secondes = math.floor(s / 60), s % 60
    if minutes == 0 then return secondes .. (secondes == 1 and " seconde" or " secondes") end
    if secondes == 0 then return minutes .. (minutes == 1 and " minute" or " minutes") end
    return string.format("%d min %02d s", minutes, secondes)
end

