-- oink.industries
-- lua source: addons/lbdh_guitare/lua/lbdh_guitare/sh_morceaux.lua
-- Catalogue des morceaux de la guitare : le seul fichier a toucher pour ajouter,
-- retirer ou renommer un air. Le reste du code ne connait que des identifiants.
--
-- Une entree :
--   id      jeton court ; c'est LUI qui passe par le reseau, jamais un chemin
--   titre   ce que le joueur lit dans le menu
--   detail  ligne grise sous le titre (origine, auteur) ; facultatif
--   fichier chemin sous sound/
--   duree   en secondes, MESUREE sur le mp3 (le moteur ne sait pas la donner :
--           c'est elle qui arrete l'animation des mains au bon moment)
--   tempo   allers-retours de la main droite par seconde (defaut 2.2)
--   groupe  en-tete sous lequel le menu range l'air
--
-- Un morceau dont le fichier n'est pas monte (pack pas encore publie, joueur qui
-- n'a pas fini son telechargement) est simplement absent du menu : le Lua peut
-- donc partir avant le contenu.

LBDH_Guitare = LBDH_Guitare or {}
local G = LBDH_Guitare

local CATALOGUE = {}

-- -------------------------------------------------------------------------
-- Morceaux du serveur : de vrais enregistrements, libres pour un usage
-- commercial (CC0 ou CC BY). Fichiers livres par le pack Workshop
-- « Military Stuff 1 » (3751994347), sous sound/lbdh/guitare/.
--
-- « detail » n'est pas decoratif : pour un morceau en CC BY, c'est le credit
-- qui rend l'usage legal. Le menu l'affiche sous le titre. Ne jamais retirer
-- le nom de l'auteur d'une entree.
--
-- Ce tableau est produit par guitare-airs/preparer_pack.py (durees et tempos
-- mesures sur les fichiers).
-- -------------------------------------------------------------------------

local AIRS = {
	-- guitare seule
	{ id = "castles", titre = "Castles", detail = "Dan Falvey — CC BY",
	  fichier = "lbdh/guitare/castles.mp3", duree = 180.9, tempo = 2.05 },
	{ id = "journey", titre = "The Journey", detail = "Dan Falvey — CC BY",
	  fichier = "lbdh/guitare/the_journey.mp3", duree = 224.5, tempo = 2.10 },
	{ id = "canal", titre = "Canal", detail = "Dan Falvey — CC BY",
	  fichier = "lbdh/guitare/canal.mp3", duree = 136.2, tempo = 1.72 },
	{ id = "limb", titre = "Out on a limb", detail = "Dan Falvey — CC BY",
	  fichier = "lbdh/guitare/out_on_a_limb.mp3", duree = 159.6, tempo = 1.87 },
	{ id = "ballade", titre = "Ballade", detail = "Adragante — CC BY",
	  fichier = "lbdh/guitare/ballade.mp3", duree = 162.6, tempo = 2.27 },
	{ id = "indigo", titre = "Inidigo City Blues", detail = "Saint Anyway — CC BY",
	  fichier = "lbdh/guitare/inidigo_city_blues.mp3", duree = 255.0, tempo = 2.69 },

	-- France
	{ id = "romance", titre = "Romance anónimo", detail = "Jim Greeninger (Musopen) — CC0",
	  fichier = "lbdh/guitare/romance_anonimo_jeux_interdits.mp3", duree = 167.2, tempo = 2.61,
	  groupe = "France" },
	{ id = "gymnopedie", titre = "Satie — Gymnopédie n° 1", detail = "tubbers — CC0",
	  fichier = "lbdh/guitare/satie_gymnopedie_n_1.mp3", duree = 97.6, tempo = 2.33,
	  groupe = "France" },
	{ id = "calatayud", titre = "Calatayud — Valse", detail = "tubbers — CC0",
	  fichier = "lbdh/guitare/calatayud_valse.mp3", duree = 75.7, tempo = 2.15,
	  groupe = "France" },

	-- Allemagne
	{ id = "bourree", titre = "Bach — Bourrée BWV 996", detail = "Guilherme Facchetti — CC BY",
	  fichier = "lbdh/guitare/bach_bourree_bwv_996.mp3", duree = 86.8, tempo = 1.20,
	  groupe = "Allemagne" },
	{ id = "daphne", titre = "Schubert — Daphne am Bach", detail = "Bert Alink — CC BY",
	  fichier = "lbdh/guitare/schubert_daphne_am_bach.mp3", duree = 97.0, tempo = 1.72,
	  groupe = "Allemagne" },
	{ id = "brahms", titre = "Brahms — Valse en la bémol", detail = "Mark Bodino — CC BY",
	  fichier = "lbdh/guitare/brahms_valse_en_la_bemol.mp3", duree = 159.8, tempo = 2.05,
	  groupe = "Allemagne" },
}

for _, m in ipairs(AIRS) do
	m.groupe = m.groupe or "Guitare"
	CATALOGUE[#CATALOGUE + 1] = m
end

-- -------------------------------------------------------------------------
-- Les 16 morceaux de l'item Workshop 375416144 (guitare Metro 2033 /
-- S.T.A.L.K.E.R.). Pas de titres connus : on les numerote. Durees mesurees sur
-- les mp3, celles du kit d'origine dataient d'une ancienne version.
-- Passer MONTRER_AIRS_WORKSHOP a false quand les airs d'epoque suffiront.
-- -------------------------------------------------------------------------

local MONTRER_AIRS_WORKSHOP = true

local DUREES_ITEM = {
	[1] = 132.0, [2] = 66.2, [3] = 130.1, [4] = 163.5,
	[5] = 46.7, [6] = 50.2, [7] = 56.3, [8] = 51.5,
	[9] = 29.1, [10] = 46.2, [11] = 31.2, [12] = 49.4,
	[13] = 22.6, [14] = 31.5, [15] = 32.8, [16] = 63.3,
}

local ROMAINS = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII",
	"IX", "X", "XI", "XII", "XIII", "XIV", "XV", "XVI" }

if MONTRER_AIRS_WORKSHOP then
	for n = 1, 16 do
		CATALOGUE[#CATALOGUE + 1] = {
			id = "ws" .. n,
			titre = "Air à la guitare " .. ROMAINS[n],
			court = ROMAINS[n],       -- affiche seul quand la roue est chargee
			fichier = "weapons/guitar/guitar_" .. n .. ".mp3",
			duree = DUREES_ITEM[n],
			groupe = "Autres airs",
		}
	end
end

-- -------------------------------------------------------------------------
-- Acces : table par id (le reseau) et liste ordonnee (le menu).
-- -------------------------------------------------------------------------

G.Morceaux = {}
G.Catalogue = CATALOGUE

-- Un addon pose a cote peut ajouter ses propres airs (copie solo).
function G.Ajouter(m)
	if not m or not m.id or G.Morceaux[m.id] then return end
	m.tempo = m.tempo or 2.2
	CATALOGUE[#CATALOGUE + 1] = m
	G.Morceaux[m.id] = m
end

for _, m in ipairs(CATALOGUE) do
	m.tempo = m.tempo or 2.2
	G.Morceaux[m.id] = m
end

-- Fichier reellement monte de ce cote-ci (serveur ou client).
function G.Disponible(m)
	if not m then return false end
	if m.presence == nil then m.presence = file.Exists("sound/" .. m.fichier, "GAME") end
	return m.presence
end

-- Un air personnalise (champ « proprietaire » = SteamID64, voir sh_morceaux_perso.lua)
-- n'est propose et jouable que par son proprietaire ; les autres l'entendent.
function G.Autorise(m, ply)
	if not m or not m.proprietaire then return true end
	return IsValid(ply) and ply:SteamID64() == m.proprietaire
end

-- Instrument d'un air (champ « instrument », guitare par defaut) : la trompette a son propre catalogue
-- (sh_morceaux_trompette.lua), la roue et le serveur ne proposent que les airs de l'instrument tenu.
function G.Instrument(m)
	return m and m.instrument or "guitare"
end

-- Morceaux jouables par ply (le joueur local cote client) sur cet instrument, dans l'ordre du catalogue.
function G.Jouables(ply, instrument)
	if ply == nil and CLIENT then ply = LocalPlayer() end
	instrument = instrument or "guitare"
	local t = {}
	for _, m in ipairs(CATALOGUE) do
		if G.Instrument(m) == instrument and G.Disponible(m) and G.Autorise(m, ply) then t[#t + 1] = m end
	end
	return t
end

