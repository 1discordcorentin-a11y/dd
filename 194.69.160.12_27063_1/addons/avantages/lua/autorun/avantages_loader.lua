-- oink.industries
-- lua source: addons/avantages/lua/autorun/avantages_loader.lua
-- Avantages : une fenêtre de récompenses à la connexion. Rejoindre le Discord, porter le tag, inviter, parrainer,
-- jouer, venir chaque jour... Vérifié par le serveur (bot Discord en REST, API Steam), réclamé d'un clic.

-- Filet si la lib n'est pas encore chargée : l'addon attend qu'elle arrive.
Limule = Limule or {}
if not Limule.Addon then
    Limule.Pending = Limule.Pending or {}
    function Limule.Addon(def) Limule.Pending[#Limule.Pending + 1] = def end
    hook.Add("Initialize", "Limule.Missing", function()
        if not Limule.Version then ErrorNoHalt("This addon requires Limule.\n") end
    end)
end

Limule.Addon({
    id = "avantages",
    name = "avantages.addon_name",
    version = "1.0.0",
    requires = "3.0",
    desc = "avantages.addon_desc",
    author = "Communauté",
    icon = "gift",
})

