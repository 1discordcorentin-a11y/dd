-- oink.industries
-- lua source: addons/kvn_tpe/lua/kvn_tpe/cl_tpe.lua






local T = KvnTPE
local C = T.Config
local S = T.Style
local E = S.E
local ETAT = C.Etat

T.Saisie = T.Saisie or { montant = 0, libelle = "" }
T.Ecran = T.Ecran or { etat = ETAT.PRET, montant = 0, client = "", fin = 0, phrase = "", depuis = 0 }
T.Histo = T.Histo or nil


local DUREE_RESULTAT = 4



net.Receive("kvn_tpe_etat", function()
	local e = T.Ecran
	e.etat = net.ReadUInt(4)
	e.montant = net.ReadUInt(32)
	e.client = net.ReadString()
	local reste = net.ReadUInt(8)
	e.phrase = net.ReadString()
	e.fin = RealTime() + reste
	e.depuis = RealTime()
	if e.etat == ETAT.ATTENTE then
		S.Son("tendre")
	elseif e.etat == ETAT.ACCEPTE then
		S.Son("paye")
	elseif e.etat ~= ETAT.PRET then
		S.Son("refus")
	end
end)

net.Receive("kvn_tpe_demande", function()
	local d = {}
	d.id = net.ReadUInt(32)
	d.vendeur = net.ReadString()
	d.metier = net.ReadString()
	d.montant = net.ReadUInt(32)
	d.libelle = net.ReadString()
	local duree = net.ReadUInt(8)
	d.debut = RealTime()
	d.fin = RealTime() + duree
	d.duree = math.max(duree, 1)
	T.Recue = d
	S.Son("demande")
	if T.OuvrirDemande then T.OuvrirDemande(d) end
end)

net.Receive("kvn_tpe_fin", function()
	local id = net.ReadUInt(32)
	local etat = net.ReadUInt(4)
	local d = T.Recue
	if not d or d.id ~= id then return end
	T.Recue = nil
	if T.FermerDemande then T.FermerDemande() end
	if etat == ETAT.ACCEPTE then S.Son("paye") elseif etat ~= ETAT.REFUSE then S.Son("refus") end
end)

net.Receive("kvn_tpe_histo", function()
	local n = net.ReadUInt(5)
	local lignes = {}
	for i = 1, n do
		lignes[i] = { ts = net.ReadUInt(32), nom = net.ReadString(), montant = net.ReadUInt(32), libelle = net.ReadString() }
	end
	T.Histo = lignes
	if T.MontrerHisto then T.MontrerHisto() end
end)



local prochain = {}
local function permis(cle, delai)
	if (prochain[cle] or 0) > RealTime() then return false end
	prochain[cle] = RealTime() + delai
	return true
end

function T.EnAttente()
	local e = T.Ecran
	return e.etat == ETAT.ATTENTE and e.fin > RealTime()
end


function T.Tendre()
	if T.EnAttente() then return end
	if not T.Montant(T.Saisie.montant) then
		if T.OuvrirSaisie then T.OuvrirSaisie() end
		return
	end
	if not permis("tendre", 0.5) then return end
	net.Start("kvn_tpe_demander")
	net.WriteUInt(T.Saisie.montant, 32)
	net.WriteString(T.Libelle(T.Saisie.libelle))
	net.SendToServer()
end


function T.ClicDroit()
	if T.EnAttente() then
		if permis("annuler", 0.5) then
			net.Start("kvn_tpe_annuler")
			net.SendToServer()
		end
		return
	end
	if T.OuvrirSaisie then T.OuvrirSaisie() end
end


function T.Repondre(accepte)
	local d = T.Recue
	if not d or d.repondu then return end
	d.repondu = true
	net.Start("kvn_tpe_repondre")
	net.WriteUInt(d.id, 32)
	net.WriteBool(accepte == true)
	net.SendToServer()
end

function T.DemanderHisto()
	if not permis("histo", C.DelaiHisto) then return false end
	net.Start("kvn_tpe_histo")
	net.SendToServer()
	return true
end



local vise = { t = 0, nom = nil }
local function viser()
	if vise.t > RealTime() then return vise.nom end
	vise.t = RealTime() + 0.2
	local ply = LocalPlayer()
	local depart, dir, ici = ply:EyePos(), ply:GetAimVector(), ply:GetPos()
	local limite = C.Distance * C.Distance
	local meilleur, score

	for _, p in player.Iterator() do
		if p ~= ply and not p:IsBot() and p:Alive() and p:GetPos():DistToSqr(ici) <= limite then
			local v = p:EyePos() - depart
			local d = v:Length()
			local c = d > 0 and v:Dot(dir) / d or 1
			if c > 0.8 and (not score or c > score) then meilleur, score = p, c end
		end
	end
	vise.nom = meilleur and meilleur:Nick() or nil
	return vise.nom
end




local ecran = {}
local ETATS = {
	[ETAT.PRET] = { "Prêt", "Craie66" },
	[ETAT.ATTENTE] = { "En attente du client", "Attente" },
	[ETAT.ACCEPTE] = { "Paiement accepté", "Valide" },
	[ETAT.REFUSE] = { "Refusé", "Corail" },
	[ETAT.EXPIRE] = { "Sans réponse", "Corail" },
	[ETAT.ANNULE] = { "Annulé", "Corail" },
	[ETAT.ECHEC] = { "Refusé", "Corail" },
}


local function etatMontre()
	local e = T.Ecran
	if e.etat == ETAT.ATTENTE then
		if e.fin > RealTime() then return ETAT.ATTENTE end
		return ETAT.PRET
	end
	if e.etat ~= ETAT.PRET and RealTime() - e.depuis < DUREE_RESULTAT then return e.etat end
	return ETAT.PRET
end


function T.LignesEcran()
	local e = T.Ecran
	local etat = etatMontre()
	local reste = etat == ETAT.ATTENTE and math.max(0, math.ceil(e.fin - RealTime())) or 0
	local nom = etat == ETAT.PRET and viser() or nil
	local s = T.Saisie
	if ecran.e == etat and ecran.r == reste and ecran.sm == s.montant and ecran.sl == s.libelle and ecran.d == e.depuis
		and ecran.n == nom then return ecran end
	ecran.e, ecran.r, ecran.sm, ecran.sl, ecran.d, ecran.n = etat, reste, s.montant, s.libelle, e.depuis, nom
	local def = ETATS[etat] or ETATS[ETAT.PRET]
	ecran.etat = def[1] .. (etat == ETAT.ATTENTE and (" · " .. reste .. " s") or "")
	ecran.couleur = S[def[2]]
	ecran.etatCode = etat
	if etat == ETAT.PRET then
		local m = T.Montant(T.Saisie.montant)
		ecran.montant = m and T.Argent(m) or "0 $"
		ecran.montantVide = m == nil
		if not m then
			ecran.bas = "Saisis un montant"
		elseif nom then
			ecran.bas = "Client : " .. nom
		else
			ecran.bas = T.Saisie.libelle ~= "" and T.Saisie.libelle or "Vise un client à moins de 2 m"
		end
		ecran.basCouleur = (m and nom) and S.Craie or S.Craie66
	else
		ecran.montant = T.Argent(e.montant > 0 and e.montant or (T.Saisie.montant or 0))
		ecran.montantVide = false
		if etat == ETAT.ATTENTE then
			ecran.bas = e.client ~= "" and (e.client .. " lit la demande") or "Le client lit la demande"
		elseif e.phrase ~= "" then
			ecran.bas = e.phrase
		elseif etat == ETAT.ACCEPTE then
			ecran.bas = "Versé sur ton compte en banque"
		else
			ecran.bas = e.client
		end
		ecran.basCouleur = etat == ETAT.ACCEPTE and S.Craie or S.Craie66
	end
	return ecran
end



local hud = { cle = nil }

function T.DessinerHUD()
	local L = T.LignesEcran()
	local attente = L.etatCode == ETAT.ATTENTE
	local l, h = E(380), E(118)
	local x, y = math.floor((ScrW() - l) / 2), ScrH() - E(250) - h
	S.Carte(E(12), x, y, l, h, S.EncreVerre)
	local m = E(16)
	S.Texte(L.etat, "KvnTPE.Fort", x + m, y + E(12), L.couleur)
	S.Texte(L.montant, "KvnTPE.Montant", x + m, y + E(34), L.montantVide and S.Craie46 or S.Or)
	if hud.bas ~= L.bas or hud.l ~= l then
		hud.bas, hud.l = L.bas, l
		hud.basCourt = S.Tronquer(L.bas, "KvnTPE.Texte", l - m * 2)
	end
	S.Texte(hud.basCourt, "KvnTPE.Texte", x + m, y + h - E(28), L.basCouleur)

	if attente then
		local part = math.Clamp((T.Ecran.fin - RealTime()) / C.Duree, 0, 1)
		S.Boite(E(2), x + m, y + h - E(6), math.max(E(4), (l - m * 2) * part), E(3), S.Attente)
	end


	local cle = attente and 1 or 0
	if hud.cle ~= cle then
		hud.cle = cle
		if attente then
			hud.touches = { { S.NomTouche("+attack2", "Clic D"), "Annuler" } }
		else
			hud.touches = { { S.NomTouche("+attack", "Clic G"), "Tendre au client" }, { S.NomTouche("+attack2", "Clic D"), "Montant" },
				{ S.NomTouche("+reload", "R"), "Historique" } }
		end
		hud.largeur = nil
	end
	local th = E(22)
	if not hud.largeur then
		local total = 0
		for _, t in ipairs(hud.touches) do
			total = total + math.max(th, S.Largeur(t[1], "KvnTPE.Touche") + E(12)) + E(6) + S.Largeur(t[2], "KvnTPE.Texte") + E(16)
		end
		hud.largeur = total - E(16)
	end
	local tx, ty = math.floor((ScrW() - hud.largeur) / 2), y + h + E(10)
	for _, t in ipairs(hud.touches) do
		tx = tx + S.Touche(t[1], tx, ty, th) + E(6)
		tx = tx + S.TexteOmbre(t[2], "KvnTPE.Texte", tx, ty + (th - S.Hauteur("KvnTPE.Texte")) / 2, S.Craie) + E(16)
	end
end



local modele
local function terminal()
	if IsValid(modele) then return modele end
	modele = ClientsideModel(C.Modele, RENDERGROUP_OPAQUE)
	if not IsValid(modele) then return nil end
	modele:SetNoDraw(true)
	local m = Matrix()
	m:Scale(Vector(C.Echelle, C.Echelle, C.Echelle))
	modele:EnableMatrix("RenderMultiply", m)
	return modele
end



local E3 = C.Echelle
local COIN = Vector(1.32 * E3, -2.55 * E3, 5.0 * E3)
local LARGEUR, HAUTEUR = 5.1 * E3, 3.3 * E3
local PAS = 0.01
local LP, HP = math.floor(LARGEUR / PAS), math.floor(HAUTEUR / PAS)


local function dessinerEcran(pos, ang, montant)
	local p = LocalToWorld(COIN, angle_zero, pos, ang)
	local a = (-ang:Right()):AngleEx(ang:Forward())
	cam.Start3D2D(p, a, PAS)
		S.Boite(18, 0, 0, LP, HP, S.Ecran)
		if montant then
			S.Texte("Paiement", "KvnTPE.EcranTexte", 22, 18, S.Menthe)
			S.Texte(T.Argent(montant), "KvnTPE.EcranGros", 22, 64, S.Or)
		else
			local L = T.LignesEcran()
			S.Texte(L.etat, "KvnTPE.EcranTexte", 22, 18, L.couleur)
			S.Texte(L.montant, "KvnTPE.EcranGros", 22, 64, L.montantVide and S.Craie46 or S.Or)
		end
	cam.End3D2D()
end

local poseVue = CreateClientConVar("kvn_tpe_pose", "0 0 0 0 0 0", false, false, "Décalage du terminal en vue à la 1re personne : x y z tangage lacet roulis")
local pose = {}
local function lirePose()
	local brut = poseVue:GetString()
	if pose.brut ~= brut then
		local n = {}
		for v in string.gmatch(brut, "[-%d%.]+") do n[#n + 1] = tonumber(v) or 0 end
		pose.brut, pose.p, pose.a = brut, Vector(n[1] or 0, n[2] or 0, n[3] or 0), Angle(n[4] or 0, n[5] or 0, n[6] or 0)
	end
	return pose.p, pose.a
end


local avance = 0
local REPOS = Vector(15, -6.5, -6.5)
local TENDU = Vector(21, -2.5, -4.5)
function T.DessinerVue(arme)
	local mdl = terminal()
	if not mdl then return end
	local but = T.EnAttente() and 1 or 0
	avance = math.Approach(avance, but, FrameTime() * 4)
	local k = avance * avance * (3 - 2 * avance)
	local dp, da = lirePose()
	local local_ = LerpVector(k, REPOS, TENDU) + dp
	local yeux, regard = EyePos(), EyeAngles()
	local pos = LocalToWorld(local_, angle_zero, yeux, regard)

	local ang = Angle(regard.p, regard.y, regard.r)
	ang:RotateAroundAxis(ang:Up(), 180 + 14 - 10 * k)
	ang:RotateAroundAxis(ang:Right(), 10)
	ang = ang + da
	mdl:SetPos(pos)
	mdl:SetAngles(ang)
	mdl:SetupBones()
	mdl:DrawModel()
	dessinerEcran(pos, ang)
end


function T.DessinerMonde(arme)
	local ply = arme:GetOwner()
	if not IsValid(ply) then return end
	local b = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local h = b and ply:GetBoneMatrix(b)
	if not h then return end
	local mdl = terminal()
	if not mdl then return end
	local tendu = arme:GetTendu()
	local lacet = ply:GetRenderAngles().y

	local ang = Angle(-15, lacet + (tendu and 0 or 180), 0)
	local pos = h:GetTranslation() + ang:Up() * 3 + Angle(0, lacet, 0):Forward() * 2
	mdl:SetPos(pos)
	mdl:SetAngles(ang)
	mdl:SetupBones()
	mdl:DrawModel()
	if tendu and arme:GetMontant() > 0 and EyePos():DistToSqr(pos) < 200 * 200 then
		dessinerEcran(pos, ang, arme:GetMontant())
	end
end




local function attacher()
	local ic = KvnInv and KvnInv.Config
	if ic and ic.ArmesInterdites then ic.ArmesInterdites[C.Arme] = true end
end
hook.Add("InitPostEntity", "kvn_tpe", function() attacher() end)
attacher()

