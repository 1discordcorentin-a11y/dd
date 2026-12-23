-- oink.industries
-- lua source: addons/kvn_casino/lua/kvn_casino/sh_textes.lua







KvnCasino.Textes = {
	Chat = {
		NoMoney = "T'as pas assez sur toi pour cette mise.",
		Payout = "Gagné : %s.",
		RouletteFail = "Rien sur ce tour.",
		PayoutJackpot = "JACKPOT !",
		AlreadyPlaced = "T'as déjà misé sur ce tour.",
		BetPlaced = "Mise posée, la partie démarre bientôt.",
		HandBust = "Plus de 21, t'as sauté.",
		DealerHandBust = "Le croupier saute, t'as gagné.",
		HandDraw = "Égalité : ta mise t'est rendue.",
		HandLose = "Le croupier a mieux, c'est perdu.",
		HandWin = "Tu bats le croupier.",
		SlotWheelSpin = "La roue s'arrête sur %s.",
		UsedFreeSpin = "Tour offert.",
		UsedPaidSpin = "Tour payé %s.",
		BetLimit = "T'es à la limite de mise pour ce tour.",
		WillReachBetLimit = "Ça dépasse la limite du tour : encore %s au plus.",
		LimitMachineUse = "Une machine à la fois : attends un peu avant d'en changer.",
		LimitMachineUsedByOther = "Quelqu'un joue déjà sur cette machine.",
	},
	UI = {
		JackPot = "Jackpot : %s",
		Number = "Numéro : %i",
		Start = "Départ dans %i s",
		PlaceBet = "Miser",
		Waiting = "En attente",
		DoubleDown = "Doubler",
		Split = "Séparer",
		Hit = "Carte",
		Stand = "Rester",
		Blackjack = "%i (Blackjack)",
		Bust = "%i (sauté)",
		CurrentHandTotalValue = "Total : %s",
		CurrentHand = "Main : %s",
		SpinThatWheel = "Lance la roue !",
		ReadyToPlay = "À toi de jouer",
		PurchaseASpin = "Un tour ?",
		FreeSpin = "Tour offert !",
		FreeSpinCount = "Tours offerts : %s",
		Play = "Mise : %s",
		LeaveSeat = "Maintiens E pour te lever",
		BetLimit = "Limite : %s",
	},
}

function KvnCasino.Franciser()
	if not PerfectCasino or not PerfectCasino.Translation then return end
	for groupe, textes in pairs(KvnCasino.Textes) do
		local cible = PerfectCasino.Translation[groupe]
		if cible then
			for cle, texte in pairs(textes) do cible[cle] = texte end
		end
	end

	if CLIENT and PerfectCasino.UI then
		PerfectCasino.UI.NumberSuffix = function(i) return i == 1 and "1re" or (i .. "e") end
	end
end

hook.Add("Initialize", "KvnCasino_Textes", function() KvnCasino.Franciser() end)

