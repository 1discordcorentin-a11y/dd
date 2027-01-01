-- oink.industries
-- lua source: addons/lp_blueatm/lua/autorun/sh_batm.lua
--Id's used via net message to identify the message type
BATM_NET_COMMANDS = {
	--Client to server
	selectAccount = 1,
	deposit       = 2,
	withdraw      = 3,
	transfer      = 4,
	kickUser      = 5,
	addUser       = 6,

	--Server to client
	receiveAccountInfo = 50,
}

-- Liberty Paris : terminal de paiement « Chip 'n' Pin » retiré (décision du 17/10).

