-- oink.industries
-- lua source: addons/courrier_militaire/lua/courrier_militaire/cl_net.lua
--[[ CLIENT — Réseau : contenu d'une lettre, avis de réception, compteur de la boîte, accusé de lecture.

     10/11 : les avis passent par les notifications de LimuleLib v3 (Limule.Notify.Show), avec repli dans le
     chat sans la lib. Les polices Georgia / Tahoma / Impact et les habillages Derma (StyleField,
     StyleScrollPanel, StyleSectionLabel, TexteTronque, DessinerPapier) sont retirés : les fenêtres sont faites
     avec les composants de la lib (cl_ui.lua). ]]--

local K = COURRIER.UI

-- Nombre de lettres arrivées non lues (affiché sur la boîte aux lettres).
COURRIER.MesNonLues = COURRIER.MesNonLues or 0

------------------------------------------------------------------------
-- CONTENU D'UNE LETTRE (ouverture)
------------------------------------------------------------------------

net.Receive("Courrier.Contenu", function()
	local lettre   = net.ReadTable()
	local contexte = net.ReadUInt(3)
	local extra    = net.ReadInt(32) -- EntIndex de la lettre physique le cas échéant
	COURRIER.OuvrirLecture(lettre, contexte, extra)
end)

------------------------------------------------------------------------
-- AVIS DE RÉCEPTION
-- Une notification (elle joue son propre son), et le détail dans le chat où il reste lisible après coup.
------------------------------------------------------------------------

local COL_TAG, COL_GRIS, COL_NOM = Color(180, 160, 110), Color(220, 220, 220), Color(230, 220, 180)
local COL_SUJET, COL_AIDE = Color(160, 160, 160), Color(180, 200, 150)

net.Receive("Courrier.Notif", function()
	local typ   = net.ReadString()
	local sujet = net.ReadString()
	local de    = net.ReadString()
	local info  = COURRIER.InfosType(typ)

	if not K.Notifier("Du courrier vous attend à la boîte aux lettres", "INFO", 6, "courrier_recu") then
		surface.PlaySound("friends/message.wav")
	end
	chat.AddText(
		COL_TAG, "[Courrier] ",
		info.couleur, info.label,
		COL_GRIS, " de ",
		COL_NOM, de,
		COL_SUJET, " — « " .. sujet .. " » ",
		COL_AIDE, "Relevez votre courrier à la boîte aux lettres."
	)
end)

------------------------------------------------------------------------
-- COMPTEUR DE COURRIER NON LU (pastille de la boîte)
------------------------------------------------------------------------

net.Receive("Courrier.Compteur", function()
	COURRIER.MesNonLues = net.ReadUInt(8)
end)

------------------------------------------------------------------------
-- ACCUSÉ DE LECTURE (ta lettre a été lue par son destinataire)
-- Comme l'avis de réception : une notification courte, le nom du lecteur d'abord (la lib coupe par la fin une
-- ligne trop longue), et la phrase entière avec l'objet de la lettre dans le chat, comme avant.
------------------------------------------------------------------------

net.Receive("Courrier.Accuse", function()
	local lecteur = net.ReadString()
	local sujet   = net.ReadString()
	if sujet == "" then sujet = "(Sans objet)" end

	if not K.Notifier(lecteur .. " a lu votre lettre.", "SUCCESS", 6) then
		surface.PlaySound("buttons/button17.wav")
	end
	chat.AddText(
		COL_TAG, "[Courrier] ",
		COL_GRIS, "Votre lettre « " .. sujet .. " » a été lue par ",
		COL_NOM, lecteur
	)
end)

