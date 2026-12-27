-- oink.industries
-- lua source: addons/ch_atm/lua/ch_atm/client/ch_atm_accounts_network.lua
--[[
	Military RP (phase 2) : le client ne déclenche plus le chargement de son compte
	(suppression de CH_ATM_Net_HUDPaintLoad). Le serveur pousse le compte du personnage
	actif à l'ouverture du distributeur et après chaque opération.
--]]

--[[
	Receive the players bank account and network it to him
	Solde en double (plafonds jusqu'à 10^12), niveau, numéro de compte (identifiant du personnage).
--]]
net.Receive( "CH_ATM_Net_NetworkBankAccount", function( len, ply )
	local bank_account = net.ReadDouble()
	local bank_account_level = net.ReadUInt( 8 )
	local account_number = net.ReadUInt( 32 )
	local player = LocalPlayer()

	player.CH_ATM_BankAccount = bank_account
	player.CH_ATM_BankAccountLevel = bank_account_level
	player.CH_ATM_AccountNumber = account_number

	CH_ATM.DebugPrint( "CLIENTSIDE BANK ACCOUNT FOR: ".. player:Nick() )
	CH_ATM.DebugPrint( player.CH_ATM_BankAccount )
	CH_ATM.DebugPrint( player.CH_ATM_BankAccountLevel )
end )

--[[
	Receive the players bank interest rate and network it to him
--]]
net.Receive( "CH_ATM_Net_NetworkInterestRate", function( len, ply )
	local interest_rate = net.ReadDouble()
	local player = LocalPlayer()

	player.CH_ATM_InterestRate = interest_rate

	CH_ATM.DebugPrint( "CLIENTSIDE BANK INTEREST RATE FOR: ".. player:Nick() )
	CH_ATM.DebugPrint( player.CH_ATM_InterestRate )
end )

--[[
	Receive the players bank transactions and network it to him
--]]
net.Receive( "CH_ATM_Net_NetworkTransactions", function( len, ply )
	local amount_of_entries = net.ReadUInt( 6 )

	-- Create the clientside table if it does not exist
	local ply = LocalPlayer()
	ply.CH_ATM_Transactions = {}

	for i = 1, amount_of_entries do
		local action = net.ReadString()
		local amount = net.ReadDouble()
		local timestamp = net.ReadString()

		ply.CH_ATM_Transactions[ i ] = {
			Action = action,
			Amount = amount,
			TimeStamp = timestamp,
		}
	end

	CH_ATM.DebugPrint( "CLIENTSIDE ATM TRANSACTIONS FOR: ".. ply:Nick() )
	CH_ATM.DebugPrint( ply.CH_ATM_Transactions )
end )

