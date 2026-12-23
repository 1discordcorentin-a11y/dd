-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_tab_v3/cl_controller.lua











































if SERVER then return end
KAVEN = KAVEN or {}
if KAVEN.Tab and KAVEN.Tab.Destroy then KAVEN.Tab.Destroy() end
for _, evenement in ipairs({ 'ScoreboardShow', 'ScoreboardHide', 'ShutDown' }) do hook.Remove(evenement, 'kaven_tab') end
hook.Remove('InitPostEntity', 'kaven_tab_fadmin')

local VERSION = '20261124-1'
local DISCORD = 'discord.gg/kavenrp'
local M = { Version = VERSION, Visible = false, Ready = false, Players = {}, Samples = {}, Avatars = {} }



local function fantome(p)
	local s = p:SteamID()
	return p:IsBot() or s == "NULL" or s == ""
end



M.FlouFond = { 7, 4 }
M.FlouVerre = { 14, 4 }
KAVEN.Tab = M



local FAMILLES = {
	['police'] = 'gov', ['gouvernement'] = 'gov',
	['criminels'] = 'crim', ['farm illégal'] = 'crim', ['illégal'] = 'crim', ['gangsters'] = 'crim',
	['farm légal'] = 'com', ['service public'] = 'com',
	['légal'] = 'cit', ['citizens'] = 'cit',
}



local PUCES = {


	{ 'Gendarme', 'Gendarmes', { 'Gendarme', 'GIGN', 'Commissaire',
		KvnPolice and KvnPolice.Config and KvnPolice.Config.NomsMetiers.commissaire or 'Commissaire',
		KvnPolice and KvnPolice.Config and KvnPolice.Config.NomsMetiers.colonel or 'Colonel du GIGN' }, '#8CC8FF', policiers = true },
	{ 'Maire', 'Maires', { 'Maire' }, '#8CC8FF' },
	{ 'Médecin', 'Médecins', { 'Médecin' }, '#FFE29A' },
	{ "Vendeur d'armes", "Vendeurs d'armes", { "Vendeur d'armes" }, '#FFE29A' },
}





local PAS_POLICIERS = { ['Brinks'] = true, ['Agent de sécurité'] = true, ['Chasseur de primes'] = true }
local function nomsPoliciers(secours)
	local N = KvnPolice and KvnPolice.Config and KvnPolice.Config.NomsMetiers
	local bac = N and N.bac or 'BAC'
	local t = {}
	for _, j in pairs(RPExtraTeams or {}) do
		if j.category == 'Police' and not PAS_POLICIERS[j.name] and j.name ~= bac then t[#t + 1] = j.name end
	end
	if #t == 0 then return secours end

	table.sort(t, function(a, b) if a == 'Gendarme' then return b ~= 'Gendarme' end if b == 'Gendarme' then return false end return a < b end)
	return t
end
local NOUVEAU = 2 * 3600




local COULEURS_METIERS = {
	['Légal'] = '#22C9BE', ['Farm légal'] = '#FFD166', ['Farm illégal'] = '#F8907F', ['Criminels'] = '#F06A5A',
	['Service public'] = '#4EA8F0', ['Gouvernement'] = '#B78CF2', ['Police'] = '#8CC8FF',
}
local function couleurMetier(metier) return metier and COULEURS_METIERS[metier.category or ''] or '#22C9BE' end
local function metierParNom(nom)
	for _, j in pairs(RPExtraTeams or {}) do if j.name == nom then return j end end
end


local TRI = CreateClientConVar('kaven_tab_tri', 'grade', true, false)
local SENS = CreateClientConVar('kaven_tab_sens', '1', true, false)
local TRIS = { grade = true, nom = true, niv = true, km = true, ping = true }
local ANCIENS_TRIS = { rang = 'grade', pseudo = 'nom', metier = 'grade' }


local COULEURS_TAB = { user = '#9DB7BD' }
local GRADE_DEFAUT = { id = 'user', nom = 'Membre', ordre = 11, couleur = Color(181, 195, 200), badge = 'kaven/grades/12-membre.png', genre = 'joueur' }

local function js(code) if IsValid(M.Panel) then M.Panel:QueueJavascript(code) end end
local function cle(p) return tostring(p:UserID()) end
local function propre(v)
	if KAVEN.Interface and KAVEN.Interface.Propre then return KAVEN.Interface.Propre(tostring(v or '')) end
	return (tostring(v or ''):gsub('[%c]', ' '))
end
local function hex(c) return string.format('#%02X%02X%02X', math.Clamp(c.r or 127, 0, 255), math.Clamp(c.g or 232, 0, 255), math.Clamp(c.b or 220, 0, 255)) end
local function estStaff(p) local R = KAVEN.Roles return R and R.Grade(p).genre == 'staff' or false end




local function volAuV(p)
	local S = KvnStaff
	if S and isfunction(S.EnService) and S.EnService(p) then return true end
	if not (p.HasPermission and p:HasPermission('can_noclip')) then return false end
	return not (S and isfunction(S.VolInterdit) and S.VolInterdit(p))
end
local function vipActif(p) return KAVEN.VIP and KAVEN.VIP.Actif and KAVEN.VIP.Actif(p) or false end

local function dieu(p) return p:IsFlagSet(FL_GODMODE) end





local function cadre(p)
	local vu = p:GetNWInt('kvn_niv_cadre_vu', -1)
	if vu >= 0 then return math.min(math.floor(vu), 4) end
	local NV = KAVEN.Niveaux
	if not NV or not isfunction(NV.Cadre) then return 0 end
	local ok, n = pcall(NV.Cadre, p)
	n = ok and tonumber(n) or 0
	return math.Clamp(math.floor(n), 0, 4)
end







local TITRE_MAX, TITRE_GRIS = 48, '#9DB7BD'
local EFFETS = { reflet = true }
local erreurTitre
local function couperTitre(s)
	if #s <= TITRE_MAX then return s end
	local n = TITRE_MAX
	while n > 0 do
		local b = string.byte(s, n + 1)
		if not b or b < 0x80 or b >= 0xC0 then break end
		n = n - 1
	end
	return string.sub(s, 1, n)
end
local function titre(p)
	local ok, t, c, e = pcall(hook.Run, 'KvnTab_Titre', p)
	if not ok then
		if erreurTitre ~= t then erreurTitre = t MsgN('[Kaven TAB] titre : ' .. tostring(t)) end
		return nil
	end
	if t == nil then return nil end
	t = couperTitre((string.gsub(string.gsub(propre(t), '^%s+', ''), '%s+$', '')))
	if t == '' then return nil end
	if istable(c) and c.r then c = hex(c) elseif not (isstring(c) and string.match(c, '^#%x%x%x%x%x%x$')) then c = TITRE_GRIS end
	return t, c, EFFETS[e] and e or nil
end

local function etatSoi(p)
	return { noclip = p:GetMoveType() == MOVETYPE_NOCLIP, cloak = (p.sam_get_nwvar and p:sam_get_nwvar('cloaked')) and true or false, god = dieu(p) }
end







local function metierVu(p)
	local A = KAVEN.AFK
	if A and A.MetierVu then return A.MetierVu(p) end
	return p.getJobTable and p:getJobTable() or nil
end

local function famille(p)
	local metier = metierVu(p)
	local categorie = metier and metier.category
	return categorie and FAMILLES[string.lower(categorie)] or 'cit'
end

function M.Payload()
	local debut = SysTime()
	local R, moi = KAVEN.Roles, LocalPlayer()
	local joueurs, parNom, liste = {}, {}, {}


	local vueStaff = estStaff(moi)
	for _, p in ipairs(player.GetAll()) do


		if IsValid(p) and not fantome(p) then
			local g = R and R.Grade(p) or GRADE_DEFAUT

			if p:IsBot() and R and R.Grades and R.Grades.bot and not vipActif(p) then g = R.Grades.bot end






			local soi = p == moi
			local voit = soi or vueStaff



			local bac = vueStaff and KAVEN.BACStaff ~= nil and KAVEN.BACStaff.EstBAC ~= nil and KAVEN.BACStaff.EstBAC(p)
			local cat = bac and 'gov' or (voit and famille(p) or 'cit')
			local metier = voit and metierVu(p) or nil
			local equipe = team.GetName(p:Team()) or ''
			parNom[equipe] = (parNom[equipe] or 0) + 1
			local total = p.sam_get_play_time and p:sam_get_play_time() or 0
			local sess = p.sam_get_session_time and p:sam_get_session_time() or 0
			local id = cle(p)
			liste[id] = p
			local titreT, titreC, titreE = titre(p)
			joueurs[#joueurs + 1] = {
				key = id, name = propre(p:Nick()), job = bac and 'BAC' or (voit and propre(R and R.Metier(p) or equipe) or nil), cat = cat,
				jobC = bac and COULEURS_METIERS['Police'] or (voit and couleurMetier(metier) or nil),
				role = propre(g.nom), roleC = COULEURS_TAB[g.id] or hex(g.couleur), badge = string.StripExtension(string.GetFileFromFilename(g.badge or '12-membre.png')),
				ord = g.ordre, staff = g.genre == 'staff', vip = g.palier ~= nil, palier = g.palier, me = p == moi, isNew = not p:IsBot() and total < NOUVEAU,
				lvl = tonumber(p.getDarkRPVar and p:getDarkRPVar('level')) or 0, cadre = cadre(p), k = p:Frags(), d = p:Deaths(),
				ping = p:Ping(), bot = p:IsBot(), money = tonumber(p.getDarkRPVar and p:getDarkRPVar('money')) or -1,
				steam = p:IsBot() and '' or p:SteamID(), session = math.max(0, math.floor(sess)), muted = p:IsMuted(),
				frozen = p.sam_get_nwvar and p:sam_get_nwvar('frozen') or false, chatMuted = p:GetNWBool('kvn_muet_chat', false),
				voiceMuted = p:GetNWBool('kvn_muet_voix', false),
				soi = p == moi and etatSoi(p) or nil,
				titre = titreT, titreC = titreC, titreE = titreE,
			}
		end
	end
	M.Players = liste
	local puces = {}
	for _, pc in ipairs(PUCES) do
		local n = 0
		local noms = pc.policiers and nomsPoliciers(pc[3]) or pc[3]
		for _, nom in ipairs(noms) do n = n + (parNom[nom] or 0) end
		local metier = metierParNom(noms[1])
		puces[#puces + 1] = { n = n, label = n > 1 and pc[2] or pc[1], c = metier and couleurMetier(metier) or pc[4] }
	end
	local peut = function(cmd) return not moi.HasPermission or moi:HasPermission(cmd) end
	local donnees = {
		players = joueurs, max = game.MaxPlayers(), jobs = puces, cur = '$', discord = DISCORD, sort = M.Tri, dir = M.Sens,
		map = game.GetMap(),
		clock = KAVEN.Temps and KAVEN.Temps.Lisible and KAVEN.Temps.Lisible(nil, '%H:%M') or os.date('%H:%M'),
		viewerStaff = vueStaff,
		perms = { bring = peut('bring'), ['goto'] = peut('goto'), ['return'] = peut('return'), freeze = peut('freeze'), mutechat = peut('mute'),
			gag = peut('gag') and peut('ungag'), respawn = peut('respawn'), warn = (KvnCasier ~= nil and KvnCasier.PeutSanctionnerLocal ~= nil and KvnCasier.PeutSanctionnerLocal()) or (peut('awarn_view') and AWarn ~= nil), journal = KAVEN.Journal ~= nil and KAVEN.Journal.OuvrirSur ~= nil,
			noclip = volAuV(moi) or peut('noclip'), cloak = peut('cloak') and peut('uncloak'), god = peut('god') and peut('ungod'),

			annonce = KAVEN.AnnoncesAdmin ~= nil and KAVEN.AnnoncesAdmin.Peut ~= nil and KAVEN.AnnoncesAdmin.Peut(moi),


			rembourser = moi.HasPermission ~= nil and moi:HasPermission('kaven_rembourser') == true },
	}
	M.Samples[#M.Samples + 1] = (SysTime() - debut) * 1000
	if #M.Samples > 240 then table.remove(M.Samples, 1) end
	return donnees
end

function M.Push(force)
	if not M.BrowserReady then return end
	local brut = util.TableToJSON(M.Payload())
	if force or brut ~= M.LastPayload then M.LastPayload = brut js('KavenTab.receive(' .. brut .. ');') end
	M.NextUpdate = RealTime() + .5
end

M.Tri = ANCIENS_TRIS[TRI:GetString()] or (TRIS[TRI:GetString()] and TRI:GetString()) or 'grade'
M.Sens = SENS:GetInt() < 0 and -1 or 1



function M.Sort(cle, sens)
	if not TRIS[cle] then return end
	M.Tri, M.Sens = cle, tonumber(sens) == -1 and -1 or 1
	RunConsoleCommand('kaven_tab_tri', M.Tri)
	RunConsoleCommand('kaven_tab_sens', tostring(M.Sens))
end





function M.Resize()
	M.ScreenW, M.ScreenH = ScrW(), ScrH()
	local s = math.min(ScrW() / 1920, ScrH() / 1080)
	local ox, oy = (ScrW() - 1920 * s) / 2, (ScrH() - 1080 * s) / 2
	M.Scale = s
	M.Board = { x = ox + 440 * s, y = oy + 210 * s, w = 1040 * s, h = 660 * s, r = 34 * s }
	M.X, M.Y = math.floor(ox + 330 * s), math.floor(oy + 140 * s)
	M.W, M.H = math.ceil(1260 * s), math.ceil(880 * s)
	M.Rond = nil
	if IsValid(M.Host) then M.Host:SetSize(ScrW(), ScrH()) M.Host:SetPos(0, 0) end
	if IsValid(M.Panel) then
		M.Panel:SetSize(M.W, M.H)
		if M.Panel:GetParent() == M.Host then M.Panel:SetPos(M.X, M.Y) end
		if M.BrowserReady then js('KavenTab.resize(' .. s .. ');') end
	end
end

local flou = Material('pp/blurscreen')
local function flouter(force, passes)
	surface.SetMaterial(flou)
	surface.SetDrawColor(255, 255, 255, 255)
	for i = 1, passes do
		flou:SetFloat('$blur', force * i / passes)
		flou:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
	end
end

local function rond(b)
	local p, n = {}, 8
	local coins = { { b.x + b.w - b.r, b.y + b.r, -90 }, { b.x + b.w - b.r, b.y + b.h - b.r, 0 }, { b.x + b.r, b.y + b.h - b.r, 90 }, { b.x + b.r, b.y + b.r, 180 } }
	for _, c in ipairs(coins) do
		for i = 0, n do
			local a = math.rad(c[3] + 90 * i / n)
			p[#p + 1] = { x = c[1] + math.cos(a) * b.r, y = c[2] + math.sin(a) * b.r }
		end
	end
	return p
end













function M.Fond(w, h)
	M.FondPeint(w, h)
end

function M.FondPeint(w, h)
	flouter(M.FlouFond[1], M.FlouFond[2])
	draw.NoTexture()
	surface.SetDrawColor(10, 26, 30, 200)
	surface.DrawRect(0, 0, w, h)
	local b = M.Board
	if not b then return end
	M.Rond = M.Rond or rond(b)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255) render.SetStencilTestMask(255) render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS) render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP) render.SetStencilZFailOperation(STENCIL_KEEP)
	render.OverrideColorWriteEnable(true, false)
	draw.NoTexture() surface.SetDrawColor(255, 255, 255, 255) surface.DrawPoly(M.Rond)
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilCompareFunction(STENCIL_EQUAL) render.SetStencilPassOperation(STENCIL_KEEP)
	flouter(M.FlouVerre[1], M.FlouVerre[2])
	render.SetStencilEnable(false)
end








local function creerAvatar(p)
	local support = vgui.Create('Panel', M.Host)
	support:SetZPos(5) support:SetMouseInputEnabled(false) support:SetKeyboardInputEnabled(false)
	local av = vgui.Create('AvatarImage', support)
	av:SetPlayer(p, (M.Scale or 1) > 1.5 and 128 or 64) av:SetPaintedManually(true) av:SetMouseInputEnabled(false)
	support.Paint = function(self, w, h)
		if not M.Visible then return end
		av:SetSize(w, h)
		if self.Diametre ~= w then
			self.Diametre, self.Cercle = w, {}
			for i = 0, 48 do
				local a = i / 48 * math.pi * 2
				self.Cercle[#self.Cercle + 1] = { x = w / 2 + math.cos(a) * w / 2, y = h / 2 + math.sin(a) * h / 2 }
			end
		end

		local c = M.Clip
		if c then render.SetScissorRect(c[1], c[2], c[3], c[4], true) end
		render.ClearStencil() render.SetStencilEnable(true)
		render.SetStencilWriteMask(255) render.SetStencilTestMask(255) render.SetStencilReferenceValue(1)
		render.SetStencilCompareFunction(STENCIL_ALWAYS) render.SetStencilPassOperation(STENCIL_REPLACE)
		render.SetStencilFailOperation(STENCIL_KEEP) render.SetStencilZFailOperation(STENCIL_KEEP)
		draw.NoTexture() surface.SetDrawColor(255, 255, 255, 255) surface.DrawPoly(self.Cercle)
		render.SetStencilCompareFunction(STENCIL_EQUAL) render.SetStencilPassOperation(STENCIL_KEEP)
		local ok, err = pcall(av.PaintManual, av)
		render.SetStencilEnable(false)
		if c then render.SetScissorRect(0, 0, 0, 0, false) end
		if not ok then self:SetVisible(false) ErrorNoHalt('[Kaven TAB avatar] ' .. tostring(err) .. '\n') end
	end
	return support
end

function M.Layout(brut)
	if not isstring(brut) or #brut > 12000 or not IsValid(M.Host) then return end
	local d = util.JSONToTable(brut)
	if not istable(d) then return end
	local c = d.clip
	if istable(c) and tonumber(c.x) and tonumber(c.w) then
		M.Clip = { math.floor(M.X + c.x), math.floor(M.Y + c.y), math.ceil(M.X + c.x + c.w), math.ceil(M.Y + c.y + c.h) }
	end
	local vus = {}
	for i, z in ipairs(istable(d.avatars) and d.avatars or {}) do
		if i > 24 then break end
		local p = M.Find(z.key)
		local w = tonumber(z.w)
		if IsValid(p) and not fantome(p) and tonumber(z.x) and tonumber(z.y) and w and w > 0 and w < 400 then
			local id = tostring(z.key)

			local anneau = w * 2 / 36
			local a = M.Avatars[id]
			if not IsValid(a) then a = creerAvatar(p) M.Avatars[id] = a end
			local t = math.Round(w - anneau * 2)
			a:SetPos(math.Round(M.X + z.x + anneau), math.Round(M.Y + z.y + anneau))
			a:SetSize(t, t)
			a:SetVisible(M.Visible)
			vus[id] = true
		end
	end



	local n = 0
	for id, a in pairs(M.Avatars) do
		if not vus[id] then
			n = n + 1
			if IsValid(a) and IsValid(M.Find(id)) and n <= 64 then a:SetVisible(false)
			else
				if IsValid(a) then a:Remove() end
				M.Avatars[id] = nil
			end
		end
	end
end














local presents = {}
local function menageAvatars()
	if not M.Ready or M.Visible or not IsValid(M.Host) then return end
	for k in pairs(presents) do presents[k] = nil end
	for _, p in ipairs(player.GetAll()) do if IsValid(p) then presents[cle(p)] = p end end
	for id, a in pairs(M.Avatars) do
		if not presents[id] or not IsValid(a) or M.PhotosPage[id] then
			if IsValid(a) then a:Remove() end
			M.Avatars[id] = nil
		end
	end
end
timer.Create('KavenTab.Photos', 1, 0, function()
	local ok, err = pcall(menageAvatars)
	if not ok then timer.Remove('KavenTab.Photos') MsgN('[Kaven TAB] menage des avatars coupe : ' .. tostring(err)) end
end)

















M.PhotosPage = M.PhotosPage or {}

local function adresseSure(url)
	return isstring(url) and string.match(url, '^https://avatars[%w%.%-]*%.steamstatic%.com/[%w_%-]+%.jpg$') ~= nil
end
local function envoyerPhoto(id, url)
	js('KavenTab.photo&&KavenTab.photo(' .. util.TableToJSON({ id }):sub(2, -2) .. ',' .. util.TableToJSON({ url }):sub(2, -2) .. ');')
end

local ici = {}
local function photosPage()
	if not M.BrowserReady then return end
	for id in pairs(ici) do ici[id] = nil end
	for _, p in ipairs(player.GetAll()) do
		if IsValid(p) and not fantome(p) then
			local id = cle(p)
			ici[id] = true
			local url = p:GetNWString('kvn_avatar', '')
			if url ~= '' and url ~= M.PhotosPage[id] and adresseSure(url) then
				M.PhotosPage[id] = url
				envoyerPhoto(id, url)
			end
		end
	end
	for id in pairs(M.PhotosPage) do if not ici[id] then M.PhotosPage[id] = nil end end
end
timer.Create('KavenTab.PhotosPage', 1, 0, function()
	local ok, err = pcall(photosPage)
	if not ok then timer.Remove('KavenTab.PhotosPage') MsgN('[Kaven TAB] photos de la page coupees : ' .. tostring(err)) end
end)

hook.Remove('PostRenderVGUI', 'KavenTab.PhotoPage')



function M.Keyboard(value)
	value = (value == true or value == 'true' or value == 1) and M.Visible
	local avant = M.Typing
	M.Typing = value

	if value then M.Latched = true end
	if IsValid(M.Host) then M.Host:SetKeyboardInputEnabled(value) end
	if not IsValid(M.Panel) then return end
	M.Panel:SetKeyboardInputEnabled(value)


	if value and not avant then
		M.Panel:RequestFocus()
		js('KavenTab.refocus && KavenTab.refocus();')
	elseif avant and not value then
		M.FinSaisie = RealTime()
	end
end




function M.Tab()
	if not M.Visible then return end
	if not M.HoldReleased and M.HoldKey and input.IsKeyDown(M.HoldKey) then return end
	M.Close()
end

function M.Close()
	M.Pending = false M.Visible = false M.Latched = false M.WaitHeld = false M.BlockAttack = true
	M.Keyboard(false)
	if M.BrowserReady then js('KavenTab.setVisible(false);') end
	if IsValid(M.Host) then M.Host:SetVisible(false) M.Host:SetMouseInputEnabled(false) end
end

function M.Open(latched)
	if not IsValid(LocalPlayer()) or gui.IsGameUIVisible() then return false end
	if not M.Ready then M.Pending = true M.Latched = latched == true M.Prepare() return false end
	if KAVEN.MenuC and KAVEN.MenuC.Visible and KAVEN.MenuC.Close then KAVEN.MenuC.Close() end
	if KAVEN.Columns and KAVEN.Columns.Cancel then KAVEN.Columns.Cancel(true) end
	if KAVEN.F4 and IsValid(KAVEN.F4.Panel) and KAVEN.F4.Panel:IsVisible() then return false end
	M.Latched = latched == true M.Visible = true M.Pending = false M.Typing = false
	M.Resize() M.Push(true)
	M.Host:SetVisible(true) M.Host:MakePopup() M.Host:SetKeyboardInputEnabled(false)
	M.Panel:SetVisible(true) M.Panel:SetMouseInputEnabled(true) M.Panel:SetKeyboardInputEnabled(false)
	js('KavenTab.setVisible(true);')
	local touche = input.LookupBinding('+showscores', true)
	M.HoldKey = touche and input.GetKeyCode(touche) or KEY_TAB
	M.WaitHeld = input.IsKeyDown(M.HoldKey)
	M.HoldReleased = not M.WaitHeld
	M.Slash = input.IsKeyDown(KEY_SLASH) or input.IsKeyDown(KEY_PAD_DIVIDE)
	M.OpenedAt = RealTime()
	return true
end



function M.Find(id)
	local p = M.Players[tostring(id)]
	if not IsValid(p) or cle(p) ~= tostring(id) then return end
	return p
end


local function cibleSam(p) return p:IsBot() and ('#' .. p:EntIndex()) or p:SteamID() end


local function raison(e) return string.Trim((tostring(e.raison or '')):gsub('[%c";]', ' ')):sub(1, 120) end






local function ouvrirAWarn(p)

	if KvnCasier and isfunction(KvnCasier.Ouvrir) then
		M.Close()
		KvnCasier.Ouvrir('warn', p:SteamID64())
		return
	end
	if not (AWarn and AWarn.OpenMenu) then return end
	M.Close()
	AWarn:OpenMenu()
	local id = AWarn.SteamID64 and AWarn:SteamID64(p) or p:SteamID64()
	timer.Create('kaven_tab_awarn', .1, 20, function()
		local vue = IsValid(AWarn.menu) and AWarn.menu.adminWarningsView
		local liste = IsValid(vue) and vue.PlayerListPanel
		if not IsValid(liste) then return end
		for _, b in ipairs(liste:GetCanvas():GetChildren()) do
			if b.playerid == id and b.OnMousePressed then
				timer.Remove('kaven_tab_awarn')
				b:OnMousePressed(MOUSE_LEFT)
				return
			end
		end
	end)
end

function M.Action(action, id, extra)
	if not M.Visible or RealTime() < (M.NextAction or 0) then return end
	M.NextAction = RealTime() + .15
	if action == 'discord' then M.Close() gui.OpenURL('https://' .. DISCORD) return end
	local p = M.Find(id)
	if not IsValid(p) then M.Push(true) return end
	local e = util.JSONToTable(extra or '') or {}
	local moi = LocalPlayer()
	if action == 'copy' then
		if not p:IsBot() then SetClipboardText(p:SteamID()) surface.PlaySound('buttons/button15.wav') end
	elseif action == 'profile' then
		if not p:IsBot() then M.Close() p:ShowProfile() end
	elseif action == 'mute' then
		if p ~= moi and not p:IsBot() then p:SetMuted(not p:IsMuted()) end
	elseif action == 'report' then
		local r = raison(e)
		if r ~= '' and p ~= moi then RunConsoleCommand('sam', 'asay', string.format('[Signalement] %s (%s) : %s', p:Nick(), p:SteamID(), r)) end
	elseif string.sub(action, 1, 4) == 'moi:' and p == moi and estStaff(moi) then



		local a, t = string.sub(action, 5), moi:SteamID()
		if a == 'noclip' then
			if volAuV(moi) then RunConsoleCommand('kaven_noclip_soi') else RunConsoleCommand('sam', 'noclip', t) end
		elseif a == 'cloak' then
			RunConsoleCommand('sam', etatSoi(moi).cloak and 'uncloak' or 'cloak', t)
		elseif a == 'god' then
			RunConsoleCommand('sam', dieu(moi) and 'ungod' or 'god', t)
		elseif a == 'return' then
			RunConsoleCommand('sam', 'return', t)
		elseif a == 'annonce' then

			M.Close() RunConsoleCommand('kaven_annonce')
		end
	elseif string.sub(action, 1, 6) == 'staff:' and estStaff(moi) and p ~= moi then
		local a, t = string.sub(action, 7), cibleSam(p)
		if a == 'bring' or a == 'goto' or a == 'return' then
			RunConsoleCommand('sam', a, t)
		elseif a == 'spectate' then
			M.Close() RunConsoleCommand('FSpectate', tostring(p:UserID()))
		elseif a == 'freeze' then
			RunConsoleCommand('sam', (p.sam_get_nwvar and p:sam_get_nwvar('frozen')) and 'unfreeze' or 'freeze', t)
		elseif a == 'mutechat' then
			RunConsoleCommand('sam', p:GetNWBool('kvn_muet_chat', false) and 'unmute' or 'mute', t)
		elseif a == 'gag' then
			RunConsoleCommand('sam', p:GetNWBool('kvn_muet_voix', false) and 'ungag' or 'gag', t)
		elseif a == 'respawn' then
			RunConsoleCommand('sam', 'respawn', t)
		elseif a == 'journal' then
			if KAVEN.Journal and KAVEN.Journal.OuvrirSur then M.Close() KAVEN.Journal.OuvrirSur(p:SteamID64()) end
		elseif a == 'warn' then
			if not p:IsBot() then ouvrirAWarn(p) end
		elseif a == 'rembourser' then

			if not p:IsBot() then M.Close() RunConsoleCommand('kaven_rembourser', p:SteamID64()) end
		end
	end
	timer.Simple(.35, function() if M.Visible then M.Push(true) end end)
end



function M.Prepare()
	if KAVEN.Tab ~= M then return end
	if IsValid(M.Panel) or M.Failed or not KAVEN.TabWeb or #KAVEN.TabWeb == 0 then return end
	local hote = vgui.Create('EditablePanel')
	M.Host = hote
	hote:SetVisible(false)
	hote.Paint = function(_, w, h) if M.Visible then M.Fond(w, h) end end
	hote.OnKeyCodePressed = function(_, code) if code == KEY_ESCAPE then M.Close() end end
	local html = vgui.Create('DHTML')
	M.Panel = html M.WarmPaints = 0 M.WarmDeadline = RealTime() + 40 M.BrowserReady = false M.LastPayload = nil
	html:SetMouseInputEnabled(false) html:SetKeyboardInputEnabled(false) html:SetAllowLua(false) html:SetZPos(-40) html:SetPaintedManually(true)
	M.Resize()
	function html:OnDocumentReady()
		self:AddFunction('kavenboard', 'ready', function(version)
			if KAVEN.Tab ~= M or version ~= M.Version then return end
			M.BrowserReady = true M.Resize() M.Push(true)
			js('KavenTab.setVisible(false);')

			for id, url in pairs(M.PhotosPage) do envoyerPhoto(id, url) end
		end)
		self:AddFunction('kavenboard', 'action', M.Action)
		self:AddFunction('kavenboard', 'layout', M.Layout)
		self:AddFunction('kavenboard', 'sort', M.Sort)
		self:AddFunction('kavenboard', 'keyboard', M.Keyboard)
		self:AddFunction('kavenboard', 'tab', M.Tab)
		self:AddFunction('kavenboard', 'close', M.Close)
		self:QueueJavascript('window.KavenTab && KavenTab.ready();')
	end
	function html:ConsoleMessage(message)
		M.LastConsole = tostring(message)
		if M.LastConsole:find('Error', 1, true) then ErrorNoHalt('[Kaven TAB] ' .. M.LastConsole .. '\n') end
	end

	html:SetHTML(KAVEN.PolicesWeb and KAVEN.PolicesWeb.Page and KAVEN.PolicesWeb.Page(KAVEN.TabWeb) or table.concat(KAVEN.TabWeb))



	hook.Add('PostRenderVGUI', 'KavenTab.Warmup', function()
		if not IsValid(html) then hook.Remove('PostRenderVGUI', 'KavenTab.Warmup') return end
		if not system.HasFocus() then M.WarmDeadline = RealTime() + 40 end
		if RealTime() > M.WarmDeadline then
			M.DisposePanels() M.Failed = true



			MsgN('[Kaven TAB] Le navigateur ne repond pas. kaven_tab_retry pour reessayer.')
			return
		end
		html:Think() html:UpdateHTMLTexture()
		local rt = GetRenderTargetEx('kaven_tab_warm_v3', 1, 1, RT_SIZE_FULL_FRAME_BUFFER, MATERIAL_RT_DEPTH_SEPARATE, 256, 0, IMAGE_FORMAT_BGRA8888)
		render.PushRenderTarget(rt, 0, 0, ScrW(), ScrH()) render.Clear(0, 0, 0, 0, true, true)
		cam.Start2D() local ok, err = pcall(html.PaintManual, html) cam.End2D()
		render.PopRenderTarget()
		if not ok then M.DisposePanels() M.Failed = true ErrorNoHalt(tostring(err) .. '\n') return end
		if M.BrowserReady and html:GetHTMLMaterial() then
			M.WarmPaints = M.WarmPaints + 1
			if M.WarmPaints >= 5 then
				M.Ready = true
				html:SetParent(M.Host) html:SetPaintedManually(false) html:SetZPos(1) html:SetPos(M.X, M.Y)
				hook.Remove('PostRenderVGUI', 'KavenTab.Warmup')
				if M.Pending then M.Open(M.Latched) end
			end
		end
	end)
end

function M.DisposePanels()
	M.Close()
	hook.Remove('PostRenderVGUI', 'KavenTab.Warmup')
	for _, a in pairs(M.Avatars) do if IsValid(a) then a:Remove() end end
	M.Avatars = {}
	if IsValid(M.Panel) then M.Panel:Remove() end
	if IsValid(M.Host) then M.Host:Remove() end
	M.Ready = false M.BrowserReady = false
end

function M.Destroy()
	M.DisposePanels()
	for evenement, id in pairs({ ScoreboardShow = 'Show', ScoreboardHide = 'Hide', Think = 'State', CreateMove = 'Clicks', PlayerBindPress = 'Keys', OnPauseMenuShow = 'Echap', InitPostEntity = 'Init', PostRenderVGUI = 'Warmup', ShutDown = 'Shutdown' }) do
		hook.Remove(evenement, 'KavenTab.' .. id)
	end
	timer.Remove('KavenTab.Prepare')
	timer.Remove('KavenTab.Photos')
	timer.Remove('KavenTab.PhotosPage')
	hook.Remove('PostRenderVGUI', 'KavenTab.PhotoPage')
end






local function retirerAnciens()
	for _, evenement in ipairs({ 'ScoreboardShow', 'ScoreboardHide' }) do hook.Remove(evenement, 'FAdmin_scoreboard') hook.Remove(evenement, 'kaven_tab') end
end
retirerAnciens()
hook.Add('ScoreboardShow', 'KavenTab.Show', function() if M.Visible then M.Close() else M.Open(false) end return true end)
hook.Add('ScoreboardHide', 'KavenTab.Hide', function() if not M.Latched then M.Close() end return true end)
hook.Add('CreateMove', 'KavenTab.Clicks', function(cmd)
	if M.Visible or M.BlockAttack then
		if not cmd:KeyDown(IN_ATTACK) and not cmd:KeyDown(IN_ATTACK2) then M.BlockAttack = false end
		cmd:RemoveKey(IN_ATTACK) cmd:RemoveKey(IN_ATTACK2)
	end
end)



hook.Add('OnPauseMenuShow', 'KavenTab.Echap', function()
	if not M.Visible then return end



	if M.Typing or RealTime() - (M.FinSaisie or 0) < 0.3 then js('KavenTab.escape();') else M.Close() end
	return false
end)
hook.Add('PlayerBindPress', 'KavenTab.Keys', function(_, bind, pressed)
	if M.Visible and pressed and (bind == 'invnext' or bind == 'invprev' or bind:match('^slot%d')) then return true end
end)
hook.Add('Think', 'KavenTab.State', function()
	if not M.Visible then return end
	if gui.IsGameUIVisible() or not system.HasFocus() then M.Close() return end
	if M.WaitHeld and not M.HoldReleased and not input.IsKeyDown(M.HoldKey) then
		if not M.Latched then M.Close() return end
		M.HoldReleased = true
	end


	local slash = input.IsKeyDown(KEY_SLASH) or input.IsKeyDown(KEY_PAD_DIVIDE)
	if slash and not M.Slash and not M.Typing then M.Keyboard(true) js('KavenTab.search();') end
	M.Slash = slash
	if M.ScreenW ~= ScrW() or M.ScreenH ~= ScrH() then M.Resize() end
	if RealTime() >= (M.NextUpdate or 0) then M.Push() end
end)

hook.Add('InitPostEntity', 'KavenTab.Init', function() retirerAnciens() timer.Simple(1, function() if KAVEN.Tab == M then (KvnAccueil and KvnAccueil.ApresArrivee or function(_, f) f() end)('TAB', function() if KAVEN.Tab == M then M.Prepare() end end) end end) end)
hook.Add('ShutDown', 'KavenTab.Shutdown', function() M.Destroy() end)
timer.Create('KavenTab.Prepare', 1, 1, function() if IsValid(LocalPlayer()) then (KvnAccueil and KvnAccueil.ApresArrivee or function(_, f) f() end)('TAB', M.Prepare) end end)

concommand.Add('kaven_tab', function() if M.Visible then M.Close() else M.Open(true) end end)
concommand.Add('kaven_tab_version', function() MsgN('[Kaven TAB] ' .. M.Version .. ' ready=' .. tostring(M.Ready)) end)
concommand.Add('kaven_tab_retry', function() if not M.Ready then M.Failed = false M.Prepare() end end)
concommand.Add('kaven_tab_perf', function()
	if #M.Samples == 0 then MsgN('[Kaven TAB] Ouvre le tableau pour mesurer.') return end
	local s = table.Copy(M.Samples) table.sort(s)
	local somme = 0 for _, v in ipairs(s) do somme = somme + v end
	MsgN(string.format('[Kaven TAB] Donnees (2/s ouvert, rien ferme) : moyenne %.3f ms / p95 %.3f ms / max %.3f ms ; %d joueurs.',
		somme / #s, s[math.max(1, math.ceil(#s * .95))], s[#s], table.Count(M.Players)))
end)

