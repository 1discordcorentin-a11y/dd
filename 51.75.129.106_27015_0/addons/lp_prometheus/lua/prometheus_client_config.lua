-- oink.industries
-- lua source: addons/lp_prometheus/lua/prometheus_client_config.lua
-- Réglages visuels du client Liberty Paris.
Prometheus.WebsiteUrl = "https://boutique.libertyparis-rp.fr/"
Prometheus.Menu.Header = "Liberty Paris RP"
Prometheus.Notify.Header = "Boutique"
Prometheus.Notify.ShowTime = 5

-- Pack Workshop Liberty Paris - Polices. Utiliser Roboto sans le pack.
Prometheus.Theme = {
    font = "Manrope",
    background = Color(11, 20, 40),
    header = Color(19, 30, 54),
    noticeBG = Color(11, 20, 40),
    noticeBorder = Color(34, 48, 77),
    skyline = Color(87, 78, 64),
    panel = Color(19, 30, 54),
    hover = Color(27, 41, 66),
    border = Color(34, 48, 77),
    goldBG = Color(55, 47, 35),
    errorBG = Color(62, 33, 43),
    text = Color(243, 239, 227),
    muted = Color(155, 164, 185),
    gold = Color(198, 163, 94),
    lightGold = Color(238, 207, 142),
    active = Color(121, 224, 179),
    activeBG = Color(25, 57, 51),
    inactiveBG = Color(45, 51, 65),
    error = Color(255, 143, 143)
}

local L = Prometheus.Lang
L.Packages = "Mes achats"
L.Donate = "Boutique"
L.Admin = "Journal"
L.Package = "Pack"
L.ExpireDate = "Expiration"
L.State = "État"
L.StateActive = "Actif"
L.StateInactive = "Inactif"
L.ExpiresNever = "Permanent"
L.Text = "Message"
L.Time = "Date et heure"
L.Loading = "Chargement de vos achats…"
L.Empty = "Vous n’avez encore aucun achat."
L.NoLogs = "Aucun événement à afficher."
L.Filters = {"Tous", "Actifs", "Inactifs"}
L.LogFilters = {"Tous", "Infos", "Erreurs"}
L.NoResults = "Aucun résultat pour ce filtre."
L.OnCooldown = "Patientez quelques secondes avant de réessayer."
L.DBFailed = "Boutique indisponible. Contactez un administrateur."
L[1] = "[Boutique] Patientez un instant avant de vérifier à nouveau votre grade."
L[2] = "[Boutique] Aucun grade à récupérer pour le moment. Votre grade actuel reste inchangé."
L[3] = "[Boutique] Vous avez récupéré votre dernier grade."

