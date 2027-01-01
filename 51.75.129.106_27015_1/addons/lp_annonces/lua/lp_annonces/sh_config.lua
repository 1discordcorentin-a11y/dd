-- oink.industries
-- lua source: addons/lp_annonces/lua/lp_annonces/sh_config.lua
local A = LPAnnonces
A.Ordre = { "recherche", "fin_recherche", "mandat", "arrestation", "liberation", "deces" }
A.Publics = {
    tous = "Tout le monde", autres = "Tous sauf la personne concernée",
    cible = "Personne concernée", police = "Police en service", les_deux = "Police et personne concernée",
}
A.Couleurs = { Rouge = "Rouge", Vert = "Vert", Faim = "Orange", Armure = "Bleu",
    TexteGris = "Gris", Or = "Or", Texte = "Blanc" }
A.Icones = { search = "Loupe", check = "Validation", file = "Document", lock = "Cadenas",
    unlock = "Cadenas ouvert", skull = "Crâne", siren = "Gyrophare", warning = "Attention",
    police = "Police", bell = "Cloche", info = "Information" }

-- Valeurs de départ. Le menu permet ensuite une surcharge par événement.
A.Defauts = {}
for cle, style in pairs(A.Types) do
    local avecMotif = cle == "recherche" or cle == "mandat"
    A.Defauts[cle] = {
        actif = true, public = "tous", titre = style.titre, message = "{nom}",
        detail = "{motif}", badge = true, duree = avecMotif and 7 or 5,
        console = avecMotif or cle == "fin_recherche",
        couleur = style.couleur, icone = style.icone,
    }
end
A.Config = table.Copy(A.Defauts)

local variables = { nom = true, motif = true, duree = true, secondes = true }
function A.Valider(c)
    if not istable(c) or not isbool(c.actif) or not isbool(c.badge) or not isbool(c.console)
        or not A.Publics[c.public] or not A.Couleurs[c.couleur] or not A.Icones[c.icone] then
        return nil, "Options invalides."
    end
    if not isnumber(c.duree) or not (c.duree >= 2 and c.duree <= 30) then
        return nil, "Choisissez une durée entre 2 et 30 secondes."
    end
    local r = { actif = c.actif, badge = c.badge, console = c.console, public = c.public, couleur = c.couleur,
        icone = c.icone, duree = math.floor(c.duree) }
    for k, limite in pairs({ titre = 60, message = 120, detail = 240 }) do
        local s = c[k]
        if not isstring(s) or #s > limite * 4 or s:find("%c") or not utf8.len(s) or utf8.len(s) > limite then
            return nil, "Champ " .. k .. " invalide (" .. limite .. " caractères maximum)."
        end
        s = string.Trim(s)
        if k ~= "detail" and s == "" then return nil, "Le titre et le message sont obligatoires." end
        local reste = s:gsub("{(%w+)}", function(v) if variables[v] then return "" end end)
        if reste:find("[{}]") then return nil, "Variable inconnue ou accolade manquante." end
        r[k] = s
    end
    return r
end

