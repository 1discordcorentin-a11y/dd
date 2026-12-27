-- oink.industries
-- lua source: addons/ch_atm/lua/ch_atm/shared/currencies/paradox.lua
--[[
	Military RP (phase 2) : monnaie « paradox ».
	Lecture seule du portefeuille du personnage actif (paradox_character.money).
	L'addon ne crédite ni ne débite jamais : AddMoney/TakeMoney refusent et journalisent.
	Tous les mouvements passent par le gamemode (MoveCash, TransferBank, UpgradeBank).
--]]
local function character( ply )
	return IsValid( ply ) and ply.GetChar and ply:GetChar() or nil
end

local function refuse( ply, amount )
	ErrorNoHalt( "[CH ATM] Mouvement direct refusé (" .. tostring( amount ) .. ") pour "
		.. ( IsValid( ply ) and ply:SteamID() or "?" ) .. " : utiliser la banque MilitaryRP.\n" )
end

CH_ATM.Currencies[ "paradox" ] = {
	Name = "Military RP",

	AddMoney = refuse,

	TakeMoney = refuse,

	GetMoney = function( ply )
		local char = character( ply )
		return char and char:GetMoney() or 0
	end,

	CanAfford = function( ply, amount )
		local char = character( ply )
		return char ~= nil and char:GetMoney() >= amount
	end,

	FormatMoney = function( amount )
		if ParadoxMRP and ParadoxMRP.FormatMoney then
			return ParadoxMRP.FormatMoney( amount, CLIENT and LocalPlayer() or nil )
		end
		return tostring( math.floor( tonumber( amount ) or 0 ) )
	end,

	CurrencyAbbreviation = function()
		return ""
	end,
}

if CLIENT then
	-- Un virement vise un personnage de la même faction (même monnaie). Le serveur revérifie.
	function CH_ATM.ParadoxCanReceive( target )
		local me = LocalPlayer()
		if not IsValid( target ) or target == me or not target:IsPlayer() or target:IsBot() then return false end
		if not target.GetCharID or target:GetCharID() <= 0 then return false end
		local jobs = Paradox and Paradox.JobsByTeam
		local mine, theirs = jobs and jobs[ me:Team() ], jobs and jobs[ target:Team() ]
		return mine ~= nil and theirs ~= nil and mine.faction == theirs.faction
	end

	-- Nom RP selon les règles d'identité MilitaryRP, suivi du numéro de compte.
	function CH_ATM.ParadoxName( target )
		if not IsValid( target ) then return CH_ATM.LangString( "Disconnected Player" ) end
		local identity = ParadoxMRP and ParadoxMRP.Identity
		local name = identity and identity.GetDisplayName and identity.GetDisplayName( target, LocalPlayer() ) or target:Nick()
		return name .. " n°" .. target:GetCharID()
	end

	CH_ATM.ParadoxActionLabels = {
		deposit = "Dépôt", withdraw = "Retrait", transfer_in = "Virement reçu", transfer_out = "Virement émis",
		salary = "Solde", bonus = "Prime", transfer = "Virement régiment", interest = "Intérêts",
		upgrade = "Niveau du compte", faction = "Versement faction", staff_in = "Ajustement", staff_out = "Ajustement",
	}
	CH_ATM.ParadoxIncoming = {
		deposit = true, transfer_in = true, salary = true, bonus = true, transfer = true, interest = true, staff_in = true,
	}
end

