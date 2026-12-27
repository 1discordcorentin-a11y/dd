-- oink.industries
-- lua source: addons/ch_bitminers/lua/ch_bitminers_2/shared/sh_zz_militaryrp.lua
-- Military RP : pont entre Bitminers 2 (Crap-Head) et le gamemode militaryrp (sans DarkRP).
-- Chargé après les autres fichiers shared (ordre alphabétique de l'initialiseur).

-- Military RP : quand l'addon Cryptocurrencies est installé (IntegrateCryptoCurrencies), le Bitminer
-- mine les cryptos de cet addon (E-OR compris, voir ch_cryptocurrencies_config_cryptos.lua) et ce
-- système de ressources ne sert plus que de repli si l'addon est absent.
-- Ressources minables. Chaque étagère ou ordinateur mine une seule ressource, choisie avec le bouton
-- « pièce » de son écran. Le cours de chaque ressource suit son prix réel en euros :
-- cours = arrondi(prix <Symbol>/EUR × Factor).
-- Reference est le cours de calibrage : les quantités minées sont réglées pour qu'une heure de minage
-- vaille la même somme pour toutes les ressources quand le cours est à sa référence. Le gain réel
-- monte ou baisse ensuite avec le cours au moment du retrait (le bitcoin bouge plus que l'or).
-- Icon : pictogramme affiché (image = fichier Image dans materials/, btc = image de l'addon,
-- eth et ingot = dessinés en Lua).
-- L'index 1 est la ressource par défaut (étagères et ordinateurs déjà posés, valeur 0 du réseau).
CH_Bitminers.Config.Resources = {
	-- e-Marianne Or : 1 once d'or au cours réel. Reference reste 6800 pour garder la valeur minée par heure.
	{ Symbol = "XAU", Name = "e-Marianne Or", Unit = "once", Factor = 1, Reference = 6800, Color = Color( 230, 185, 60 ), Icon = "image", Image = "marnal/minage/e_marianne_or.png" },
	{ Symbol = "BTC", Name = "Bitcoin", Unit = "BTC", Factor = 1, Reference = 44000, Color = Color( 247, 147, 26 ), Icon = "btc" },
	{ Symbol = "ETH", Name = "Ethereum", Unit = "ETH", Factor = 1, Reference = 1460, Color = Color( 130, 140, 230 ), Icon = "eth" },
}

CH_Bitminers.Config.ResourceApi = {
	Url = "https://api.gold-api.com/price/%s/EUR", -- API publique sans clé (réponse JSON, champ « price »)
	Interval = 1200, -- secondes entre deux lectures des cours (20 min)
	CacheFile = "craphead_scripts/ch_bitminers_2/cours_ressources.json",
	LegacyGoldCache = "craphead_scripts/ch_bitminers_2/cours_or.json", -- ancien cache de l'or seul
}

-- Compatibilité : l'ancien réglage de l'or reste lisible par les autres fichiers.
CH_Bitminers.Config.Gold = { Reference = CH_Bitminers.Config.Resources[1].Reference }
CH_Bitminers.Config.UnitName = CH_Bitminers.Config.Resources[1].Unit

-- BitcoinRate garde le cours de l'or (ressource 1) pour le code d'origine de l'addon.
CH_Bitminers.Config.MinBitcoinRate = 1000
CH_Bitminers.Config.MaxBitcoinRate = 100000
CH_Bitminers.Config.BitcoinRate = CH_Bitminers.Config.Resources[1].Reference

-- Cours actuels, par index de ressource (valeur de référence tant qu'aucun cours n'est connu).
CH_Bitminers.ResourceRates = CH_Bitminers.ResourceRates or {}
for index, resource in ipairs( CH_Bitminers.Config.Resources ) do
	CH_Bitminers.ResourceRates[ index ] = CH_Bitminers.ResourceRates[ index ] or resource.Reference
end

-- Bornes d'un cours : de 1/20 à 20 fois la référence.
function CH_Bitminers.ClampResourceRate( index, rate )
	local resource = CH_Bitminers.Config.Resources[ index ]
	if not resource then return 0 end

	return math.Clamp( math.Round( tonumber( rate ) or resource.Reference ), math.max( 1, math.floor( resource.Reference / 20 ) ), resource.Reference * 20 )
end

-- Index de la ressource minée par une étagère ou un ordinateur (1 si inconnu).
function CH_Bitminers.ResourceIndex( ent )
	local index = IsValid( ent ) and ent.GetCryptoIntegrationIndex and ent:GetCryptoIntegrationIndex() or 1
	if CH_Bitminers.Config.Resources[ index ] then return index end

	return 1
end

function CH_Bitminers.ResourceOf( ent )
	return CH_Bitminers.Config.Resources[ CH_Bitminers.ResourceIndex( ent ) ]
end

-- Cours actuel de la ressource minée par l'entité.
function CH_Bitminers.RateOf( ent )
	local index = CH_Bitminers.ResourceIndex( ent )

	return CH_Bitminers.ResourceRates[ index ] or CH_Bitminers.Config.Resources[ index ].Reference
end

-- Quantités de l'addon (minage par cycle, plafonds) exprimées en or : facteur pour une autre ressource,
-- à valeur égale au cours de référence.
function CH_Bitminers.ResourceScale( index )
	local resources = CH_Bitminers.Config.Resources
	local resource = resources[ index ] or resources[1]

	return resources[1].Reference / resource.Reference
end

-- Facteur des quantités de l'addon (exprimées en or) pour le mineur : selon la crypto choisie
-- (valeur égale au cours de l'E-OR de référence) si l'addon Cryptocurrencies est intégré, sinon selon la ressource.
function CH_Bitminers.MinerScale( ent )
	if CH_Bitminers.Config.IntegrateCryptoCurrencies and CH_CryptoCurrencies then
		local cryptos = SERVER and CH_CryptoCurrencies.Cryptos or CH_CryptoCurrencies.CryptosCL
		local crypto = cryptos and IsValid( ent ) and cryptos[ ent:GetCryptoIntegrationIndex() ]
		local price = crypto and tonumber( crypto.Price )
		if price and price > 0 then return CH_Bitminers.Config.Resources[1].Reference / price end

		return 1
	end

	return CH_Bitminers.ResourceScale( CH_Bitminers.ResourceIndex( ent ) )
end

-- Affichage d'une quantité minée selon son ordre de grandeur.
function CH_Bitminers.FormatAmount( amount )
	amount = tonumber( amount ) or 0
	if amount >= 100 then return tostring( math.floor( amount ) ) end
	if amount >= 1 then return tostring( math.Round( amount, 2 ) ) end

	return tostring( math.Round( amount, 4 ) )
end

-- Prix d'achat d'une entité, lu dans le catalogue de la Boutique aPhone (remplace DarkRPEntities).
function CH_Bitminers.CatalogPrice(class)
	local items = aphone and aphone.Boutique and aphone.Boutique.Items
	if not items then return end

	for _, item in ipairs(items) do
		if item.class == class then return item.price end
	end
end

-- Formatage de l'argent dans la monnaie de la faction (remplace DarkRP.formatMoney).
function CH_Bitminers.FormatMoney(amount, ply)
	local value = math.floor(tonumber(amount) or 0)

	if ParadoxMRP and ParadoxMRP.FormatMoney then
		return ParadoxMRP.FormatMoney(value, ply or (CLIENT and LocalPlayer() or nil))
	end

	return tostring(value)
end

-- Les cours changent à chaque lecture : pas d'annonce dans le chat à chaque variation.
CH_Bitminers.Config.NotifyPlayersChatRateUpdate = false

