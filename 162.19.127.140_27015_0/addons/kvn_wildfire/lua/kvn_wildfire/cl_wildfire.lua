-- oink.industries
-- lua source: addons/kvn_wildfire/lua/kvn_wildfire/cl_wildfire.lua




local W = KvnWildfire
local C = W.Config

W.Ecrans = W.Ecrans or {}
W.Fil = W.Fil or {}
W.Top = W.Top or {}
W.NbClasses = W.NbClasses or 0
W.Annonce = nil
W.MaMort = nil
W.Res = nil

local function ecran(nom, ...)
	local f = W.Ecrans[nom]
	if f then return f(...) end
end

net.Receive(W.Net.annonce, function()
	local id, d = net.ReadString(), net.ReadTable()
	W.Annonce = { id = id, d = d, t = CurTime() }
	if id == "regles" then W.Regles = CurTime() end
	ecran("annonce", id, d)
	hook.Run("KvnWildfireAnnonce", id, d)
end)

net.Receive(W.Net.kill, function()
	local l = { tueur = net.ReadString(), victime = net.ReadString(), arme = net.ReadString(), skin = net.ReadString(),
		palier = net.ReadString(), feu = net.ReadBool(), t = CurTime() }
	l.classe = net.ReadString()
	table.insert(W.Fil, 1, l)
	while #W.Fil > 6 do table.remove(W.Fil) end
	ecran("kill", l)
end)

net.Receive(W.Net.mort, function()
	W.MaMort = { tueur = net.ReadString(), arme = net.ReadString(), skin = net.ReadString(), palier = net.ReadString(),
		offre = net.ReadString(), prix = net.ReadUInt(20), finale = net.ReadBool(), t = CurTime() }
	W.MaMort.classe, W.MaMort.offreClasse = net.ReadString(), net.ReadString()
	ecran("mort", W.MaMort)
end)

net.Receive(W.Net.classement, function()
	local brut, n = net.ReadString(), net.ReadUInt(10)
	local t = {}
	for ligne in string.gmatch(brut, "[^\n]+") do
		local nom, k = string.match(ligne, "^(.-)\t(%d+)$")
		if nom then t[#t + 1] = { nom = nom, kills = tonumber(k) } end
	end
	W.Top, W.NbClasses = t, n
	ecran("classement", t, n)
end)

net.Receive(W.Net.largage, function() ecran("largage", net.ReadTable()) end)

net.Receive(W.Net.resultats, function()
	W.Res = net.ReadTable()
	W.Res.t = CurTime()
	ecran("resultats", W.Res)
	hook.Run("KvnWildfireResultats", W.Res)
end)

net.Receive(W.Net.regles, function()
	W.Regles = CurTime()
	ecran("regles")
end)

net.Receive(W.Net.gain, function()
	local g = { victime = net.ReadString(), argent = net.ReadUInt(24), kristaux = net.ReadUInt(10), roi = net.ReadBool(), t = CurTime() }
	W.DernierGain = g
	ecran("gain", g)
end)





surface.CreateFont("kvn_wf_titre", { font = "Kaven Titre", size = 46, weight = 400, extended = true })
surface.CreateFont("kvn_wf_gros", { font = "Kaven Texte Fort", size = 30, weight = 700, extended = true })
surface.CreateFont("kvn_wf_texte", { font = "Kaven Texte Fort", size = 21, weight = 600, extended = true })
surface.CreateFont("kvn_wf_petit", { font = "Kaven Texte Moyen", size = 17, weight = 600, extended = true })

local BRAISE = Color(255, 90, 31)
local OR = Color(255, 209, 102)
local ENCRE = Color(39, 27, 24, 232)
local CREME = Color(255, 243, 228)

local TITRES = {
	approche = { "WILDFIRE · 18:00", "80 € à gagner · Le feu arrive sur la ville" },
	preparation = { "PRÉPARATION · 15 MIN", "Équipe-toi. Personne ne peut tuer avant 18 h." },
	feu = { "LE FEU EST LÀ", "Reste dans le cercle. Les 20 meilleurs vont en finale." },
	dix = { "10 MIN AVANT LA FINALE", "Les 20 meilleurs partent en finale." },
	finale = { "LA FINALE", "Mêmes armes pour tous. Une seule vie." },
	stop = { "WILDFIRE ARRÊTÉ", "Tout revient comme avant." },
}

local function panneau(x, y, w, h)
	draw.RoundedBox(10, x, y, w, h, ENCRE)
	surface.SetDrawColor(BRAISE.r, BRAISE.g, BRAISE.b, 160)
	surface.DrawOutlinedRect(x, y, w, h, 2)
end

local function base()
	local p = W.Phase()

	if W.Res and CurTime() - W.Res.t > 60 then W.Res = nil end
	if p == W.RIEN and not W.Res then return end
	local sw, sh = ScrW(), ScrH()
	local me = LocalPlayer()


	local a = W.Annonce
	if a and CurTime() - a.t < 6 then
		local t = TITRES[a.id]
		if a.id == "qualifie" then t = { "QUALIFIÉ · " .. tostring(a.d.rang) .. "e", "Tu pars en finale dans 10 s." } end
		if a.id == "pas_qualifie" then t = { "PAS QUALIFIÉ CETTE FOIS", "Regarde la finale !" } end
		if a.id == "elimine" then t = { a.d.nom .. " éliminé", tostring(a.d.reste) .. " en vie" } end
		if a.id == "largage" then t = { "LARGAGE PHÉNIX", a.d.ou and ("Il tombe " .. a.d.ou) or "Il tombe dans le cercle" } end
		if t then
			draw.SimpleTextOutlined(t[1], "kvn_wf_titre", sw / 2, sh * 0.2, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, ENCRE)
			draw.SimpleTextOutlined(t[2], "kvn_wf_texte", sw / 2, sh * 0.2 + 42, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, ENCRE)
		end
	end


	local x, y = 24, 24
	panneau(x, y, 300, 120)
	local titre, reste = "WILDFIRE", ""
	if p == W.APPROCHE then titre, reste = "WILDFIRE dans", W.MMSS(math.max(0, W.FeuA() - CurTime())) end
	if p == W.PREPARATION then titre, reste = "Le feu dans", W.MMSS(W.Reste()) end
	if p == W.FEU then titre, reste = "LE FEU", W.MMSS(W.Reste()) end
	if p == W.QUALIF then titre, reste = "QUALIFICATION", W.MMSS(W.Reste()) end
	if p == W.FINALE then titre, reste = "FINALE · " .. GetGlobal2Int("kvn_wf_vivants", 0) .. " en vie", "" end
	draw.SimpleText(titre, "kvn_wf_gros", x + 16, y + 10, BRAISE)
	draw.SimpleText(reste, "kvn_wf_gros", x + 284, y + 10, CREME, TEXT_ALIGN_RIGHT)
	if p == W.QUALIF or p == W.FINALE then
		local fin = W.Finaliste(me) and not W.Elimine(me)
		draw.SimpleText(fin and "Tu es en finale : une seule vie" or (W.Finaliste(me) and "Éliminé : tu regardes" or "Tu regardes la finale"), "kvn_wf_texte", x + 16, y + 50, CREME)
		draw.SimpleText("Les 3 derniers debout : 50 € · 20 € · 10 €", "kvn_wf_petit", x + 16, y + 80, OR)
	elseif p >= W.FEU then
		local r = W.Rang(me)
		local hors = W.Hors(me)
		draw.SimpleText(hors and "Hors classement" or (r > 0 and (r .. "e · " .. W.Kills(me) .. " kills") or (W.Kills(me) .. " kill")), "kvn_wf_texte", x + 16, y + 50, hors and Color(200, 190, 180) or CREME)
		draw.SimpleText("Top 20 → finale", "kvn_wf_petit", x + 16, y + 76, Color(220, 200, 190))
		local j, o = GetGlobal2Int("kvn_wf_jauge", 0), math.max(1, GetGlobal2Int("kvn_wf_objectif", 1))
		draw.SimpleText(string.format("LA VILLE · %d / %d kills", j, o), "kvn_wf_petit", x + 16, y + 96, OR)
	end


	if W.Protege(me) then
		local s = me:GetNW2Float("kvn_wf_protege", 0) - CurTime()
		draw.SimpleTextOutlined(string.format("PROTÉGÉ · %d s", math.ceil(s)), "kvn_wf_gros", sw / 2, sh * 0.72, OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, ENCRE)
		draw.SimpleTextOutlined("Personne ne peut te toucher. Tu ne peux pas tirer.", "kvn_wf_petit", sw / 2, sh * 0.72 + 28, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, ENCRE)
	end


	if W.Combat() and me:Alive() then
		local d = W.Profondeur(me:GetPos())
		if d and d > -1500 then
			local texte = d > 0 and "Le feu ! Rentre dans le cercle" or "Le feu approche"
			draw.SimpleTextOutlined(string.format("%s · %d m", texte, math.floor(math.abs(d) * 0.01905)), "kvn_wf_gros", sw / 2, sh * 0.62, BRAISE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, ENCRE)
		end
	end


	local fy = 24
	for _, l in ipairs(W.Fil) do
		if CurTime() - l.t < 8 then
			local texte = (l.tueur ~= "" and (l.tueur .. "  ·  ") or "") .. l.arme .. (l.skin ~= "" and (" " .. l.skin) or "") .. "  ·  " .. l.victime
			draw.SimpleTextOutlined(texte, "kvn_wf_petit", sw - 24, fy, CREME, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1, ENCRE)
			fy = fy + 24
		end
	end


	local r = W.Res
	if r and CurTime() - r.t < 60 then
		panneau(sw / 2 - 320, sh * 0.25, 640, 300)
		draw.SimpleText("WILDFIRE · LES GAGNANTS", "kvn_wf_titre", sw / 2, sh * 0.25 + 20, OR, TEXT_ALIGN_CENTER)
		for i = 1, 3 do
			local x3 = r.podium and r.podium[i]
			if x3 then draw.SimpleText(string.format("%d. %s · %d €", i, x3.nom, x3.euros), "kvn_wf_gros", sw / 2, sh * 0.25 + 70 + i * 40, CREME, TEXT_ALIGN_CENTER) end
		end
		draw.SimpleText(string.format("Ta soirée : %d kills · %s · %d Kristaux", W.Kills(me), W.Argent(me:GetNW2Int("kvn_wf_argent", 0)), me:GetNW2Int("kvn_wf_kristaux", 0)), "kvn_wf_texte", sw / 2, sh * 0.25 + 240, CREME, TEXT_ALIGN_CENTER)
	end
end

hook.Add("HUDPaint", "kvn_wildfire_base", function()
	if W.Ecrans.hud then return end
	base()
end)

