-- oink.industries
-- lua source: addons/ark_wos/lua/wos/anim_extension/core/sh_metatable.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2028 Arkaïa
-- Hébergé par arkaia-community.com
-- Tous droits réservés. Toute reproduction, distribution ou
-- modification de ce code est strictement interdite sans une
-- autorisation par Slayn écrite préalable.
-- ───────────────────────────────────────────────────────────────

wOS = wOS or {}
wOS.AnimExtension.HoldTypeMeta = wOS.AnimExtension.HoldTypeMeta or {}

local HOLDTYPE = {}

HOLDTYPE.GetName = function( self )
	return self.Name or nil
end

HOLDTYPE.GetID = function( self )
	return self.HoldType or "wos-custom"
end

HOLDTYPE.GetActivityList = function( self )
	local index = wOS.AnimExtension.ActIndex[ self:GetBaseHoldType() ]
	return {
		[ACT_MP_STAND_IDLE] 				= index,
	    [ACT_MP_WALK] 						= index+1,
		[ACT_MP_RUN] 						= index+2,
		[ACT_MP_CROUCH_IDLE] 				= index+3,
		[ACT_MP_CROUCHWALK] 				= index+4,
		[ACT_MP_ATTACK_STAND_PRIMARYFIRE] 	= index+5,
		[ACT_MP_ATTACK_CROUCH_PRIMARYFIRE] = index+5,
		[ACT_MP_RELOAD_STAND]		 		= index+6,
		[ACT_MP_RELOAD_CROUCH]		 		= index+6,
		[ACT_MP_JUMP] 						= index+7,
		[ACT_RANGE_ATTACK1] 				= index+8,
		[ACT_MP_SWIM] 						= index+9,
	}
end

HOLDTYPE.GetBaseHoldType = function( self )
	return self.BaseHoldType or "normal"
end

HOLDTYPE.SetBaseHoldType = function( self, newtype )
	self.BaseHoldType = newtype
end

//This is a god damn mess mostly because of legacy support, I need to redo this part for sure.
//OR at least make the old hold-types switch over to the new one
-- MEMOISE QUAND LE RESULTAT EST DETERMINISTE. Cette fonction est appelee par
-- joueur en posture de combat, a chaque frame client et a chaque tick serveur
-- (wrapper CalcMainActivity de sh_holdtypes.lua). Pour une translation a une
-- seule sequence — le cas de toutes les postures Arkaia, declarees `{ { ... } }`
-- — elle allouait une table, concatenait une cle et tirait un SharedRandom
-- (qui reseme le flux aleatoire du moteur) pour rendre... toujours base[1].
-- On garde ce resultat par act. Les translations ne sont jamais modifiees apres
-- l'enregistrement (seul le visualiseur d'anims les lit), et les appelants ne
-- mutent pas la table rendue : rendre la meme reference est sans effet visible.
-- Le tirage aleatoire reste vivant pour une liste de plusieurs variantes.
HOLDTYPE.GetActData = function( self, act )

	local cache = self._actCache
	if cache then
		local hit = cache[ act ]
		if hit ~= nil then return hit or nil end
	else
		cache = {}
		self._actCache = cache
	end

	local base = self.Translations[ act ]
	local tbl
	local fixe = true   -- faux des qu'un tirage aleatoire est en jeu

	if base then
		tbl = {}
		if istable( base ) then
			if base.Sequence then
				tbl.Sequence = base.Sequence
				tbl.Weight = base.Weight or 1
			else
				local n = #base
				local key = 1
				if n > 1 then
					fixe = false
					local seed = ( game.SinglePlayer() and math.random( 1, n ) ) or util.SharedRandom( "wOS.AnimExtension." .. self:GetName() .. "[" .. act .. "]", 1, n )
					key = math.Round( seed )
				end
				local innerbase = base[key]
				if istable( innerbase ) then
					tbl = innerbase
				elseif isstring( innerbase ) then
					tbl.Sequence = innerbase
					tbl.Weight = 1
				end
			end
		elseif isstring( base ) then
			tbl.Sequence = base
		end
	end

	if fixe then cache[ act ] = tbl or false end

	return tbl

end

HOLDTYPE.__index = HOLDTYPE

function wOS.AnimExtension.HoldTypeMeta:CreateMetaType( tbl )
	setmetatable( tbl, HOLDTYPE )
end

