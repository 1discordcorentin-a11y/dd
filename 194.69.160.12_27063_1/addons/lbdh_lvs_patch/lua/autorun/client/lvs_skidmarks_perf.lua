-- oink.industries
-- lua source: addons/lbdh_lvs_patch/lua/autorun/client/lvs_skidmarks_perf.lua
-- Traces de pneus LVS : meme dessin, sans parcourir toutes les entites a chaque passe.
-- Fichier separe du Workshop : jamais ecrase par les mises a jour de LVS.
--
-- LE COUT (mesure en prod, 20-29 joueurs, 10 jours)
-- ------------------------------------------------
-- PreDrawTranslucentRenderables [!!!!lvs_skidmarks] = 0,22 ms par image en
-- moyenne, 0,07 ms avec un seul joueur connecte, et 83 micro-gels ou il est le
-- plus lent. Le hook d'origine (LVS, lvs_wheeldrive_wheel/cl_skidmarks.lua) :
--
--     for _, wheel in ipairs( ents.FindByClass("lvs_wheeldrive_wheel") ) do
--         wheel:RenderSkidMarks()
--     end
--
-- ents.FindByClass parcourt TOUTES les entites du client (2 000 a 4 000 en jeu :
-- props, joueurs, effets Lua, modeles clientside) en comparant leur classe, et
-- alloue une table, a chaque passe de rendu translucide (vue principale, plus
-- les reflets d'eau et les rendus en texture). Ensuite chaque roue est appelee
-- meme quand elle n'a aucune trace.
--
-- LE CORRECTIF
-- ------------
-- Meme identifiant de hook (on remplace celui de LVS, on n'en ajoute pas un
-- second) :
--   * les roues sont notees a leur arrivee chez le client (NetworkEntityCreated)
--     et resynchronisees toutes les 5 s (filet de securite) ;
--   * une roue dont la liste de traces est vide n'est plus appelee :
--     RenderSkidMarks ne dessinait rien de toute facon.
-- Rendu identique : c'est toujours ENT:RenderSkidMarks de LVS qui dessine, avec
-- ses materiaux, sa duree de vie et son fondu. Les traces sont des quads noirs
-- translucides : l'ordre entre deux roues ne change pas le resultat.
--
-- Si LVS change un jour le nom de son hook, on n'installe rien (sinon les traces
-- seraient dessinees deux fois).
--
-- CLIENT SEULEMENT.

if SERVER then return end

LBDH_LVS_Skid = LBDH_LVS_Skid or { wheels = {} }
local M = LBDH_LVS_Skid

local CLASS   = "lvs_wheeldrive_wheel"
local HOOK_ID = "!!!!lvs_skidmarks"

local function Track(ent)
	if IsValid(ent) and ent:GetClass() == CLASS then
		M.wheels[ent] = true
	end
end

local function Resync()
	for _, ent in ipairs(ents.FindByClass(CLASS)) do
		M.wheels[ent] = true
	end
end

local function RenderAll(bDepth, bSkybox)
	if bSkybox then return end

	local wheels = M.wheels

	for wheel in pairs(wheels) do
		if not IsValid(wheel) then
			wheels[wheel] = nil
		else
			-- Pas une table : roue jamais passee par RenderSkidMarks, ou champ renomme
			-- par une future version de LVS -> on appelle, exactement comme avant
			-- (meme test que ENT:GetSkidMarks). Table vide : aucune trace,
			-- RenderSkidMarks ne dessinerait rien.
			local marks = wheel:GetTable()._activeSkidMarks
			if not istable(marks) or next(marks) ~= nil then
				wheel:RenderSkidMarks()
			end
		end
	end
end

local function Install()
	local stored = scripted_ents.GetStored(CLASS)
	if not stored or not stored.t or not isfunction(stored.t.RenderSkidMarks) then return false end

	local events = hook.GetTable().PreDrawTranslucentRenderables
	if not events or not events[HOOK_ID] then return false end

	hook.Add("PreDrawTranslucentRenderables", HOOK_ID, RenderAll)
	hook.Add("NetworkEntityCreated", "lbdh_lvs_skidmarks_track", Track)
	timer.Create("lbdh_lvs_skidmarks_resync", 5, 0, Resync)
	Resync()

	return true
end

-- Le hook de LVS est pose au chargement des entites, APRES les autorun : on
-- remplace au premier tick, et on reessaie quelques fois (ordre de chargement).
local function TryInstall(attempt)
	if Install() then return end

	if attempt < 15 then
		timer.Simple(1, function() TryInstall(attempt + 1) end)
	end
end

hook.Add("InitPostEntity", "lbdh_lvs_skidmarks_perf", function() TryInstall(1) end)
timer.Simple(0, function() TryInstall(1) end)

