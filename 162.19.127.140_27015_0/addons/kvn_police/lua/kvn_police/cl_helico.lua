-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_helico.lua












if SERVER then return end

local K = KvnPolice
local function C() return K.Config and K.Config.Helico or {} end



K.HelicoEtat = K.HelicoEtat or { etat = "libre" }
K.Recevoir = K.Recevoir or {}
K.Recevoir[K.OP.HELICO_ETAT] = function(t)
	if not istable(t) then return end
	t.recu = RealTime()
	K.HelicoEtat = t
	hook.Run("KvnPolice_HelicoEtat", t)
end


function K.HelicoDemander(action)
	if K.Envoyer and K.OP.HELICO then K.Envoyer(K.OP.HELICO, { action = action }) end
end



local appareil
local function trouver()
	if IsValid(appareil) then return appareil end
	appareil = nil
	for _, e in ipairs(ents.FindByClass(C().classe or "kvn_gign_helico")) do
		if IsValid(e) then appareil = e break end
	end
	return appareil
end
K.HelicoAppareil = trouver

local function enService()
	local m = K.Moi
	return istable(m) and m.service ~= nil and m.service ~= false
end





local function soiree()
	local o, p = GetGlobal2Float("kvn_ciel_origine", -1), GetGlobal2Float("kvn_ciel_periode", 0)
	if o < 0 or p <= 0 then return 0 end
	local t = (CurTime() - o) / p
	local m = (t - math.floor(t)) * 120
	if m < 84 then return 0 end
	if m < 90 then return (m - 84) / 6 * 0.25 end
	if m < 98 then return 0.25 + (m - 90) / 8 * 0.75 end
	if m < 114 then return 1 end
	return 1 - (m - 114) / 6
end


function K.HelicoSombre(pos)
	local s = soiree()
	if pos then
		local l = render.GetLightColor(pos)
		local lum = l and (l.x * 0.2126 + l.y * 0.7152 + l.z * 0.0722) or 1

		local coin = math.Clamp((0.10 - lum) / 0.07, 0, 1)
		if coin > s then s = coin end
	end
	return s
end



local lumiere
local dirLisse
local sombre, sombreT = 0, 0
local COUL = Color(255, 246, 228)
local COUL_FAISCEAU = Color(255, 246, 228, 0)
local COUL_LUEUR = Color(255, 250, 235, 0)
local MAT_FAISCEAU = Material("kaven/helico/faisceau")
local MAT_LUEUR = Material("sprites/light_glow02_add")
local POINTS = { Vector(), Vector(), Vector(), Vector() }

local function eteindre()
	if IsValid(lumiere) then lumiere:Remove() end
	lumiere = nil
end


local etatLampe = { allume = false }
K.HelicoLampe = etatLampe

local function suivre()
	local e = trouver()
	etatLampe.allume = false
	if not (IsValid(e) and e.GetProjecteur and e:GetProjecteur()) then return eteindre() end
	local cible = e:PositionSuivie()
	if not cible then return eteindre() end
	local cfg = C().projecteur or {}
	local origine = e:LocalToWorld(e.PosProjecteur)
	local v = cible - origine
	local dist = v:Length()
	if dist < 1 then return eteindre() end
	v:Div(dist)
	if not dirLisse then dirLisse = Vector(v.x, v.y, v.z) end

	local k = math.min(1, FrameTime() * 4)
	dirLisse:SetUnpacked(dirLisse.x + (v.x - dirLisse.x) * k, dirLisse.y + (v.y - dirLisse.y) * k, dirLisse.z + (v.z - dirLisse.z) * k)
	dirLisse:Normalize()

	if RealTime() > sombreT then
		sombreT = RealTime() + 0.5
		sombre = K.HelicoSombre(cible)
	end
	if sombre < 0.2 or dist > (cfg.portee or 9000) then return eteindre() end
	etatLampe.allume, etatLampe.origine, etatLampe.dir, etatLampe.dist, etatLampe.force = true, origine, dirLisse, dist, sombre

	local moi = LocalPlayer()
	if not IsValid(moi) or moi:GetPos():DistToSqr(cible) > 6000 * 6000 then return eteindre() end
	if not IsValid(lumiere) then
		lumiere = ProjectedTexture()
		if not IsValid(lumiere) then return end
		lumiere:SetTexture("effects/flashlight001")
		lumiere:SetEnableShadows(false)
		lumiere:SetNearZ(48)
		lumiere:SetFOV(cfg.fov or 26)
		lumiere:SetColor(cfg.couleur or COUL)
	end
	lumiere:SetFarZ(math.min(cfg.portee or 9000, dist + 900))
	lumiere:SetBrightness(Lerp(sombre, cfg.lumiere or 3, cfg.lumiereNuit or 7))
	lumiere:SetPos(origine)
	lumiere:SetAngles(dirLisse:Angle())
	lumiere:Update()
end

hook.Add("Think", "KvnPolice_HelicoProjecteur", function()
	if not IsValid(appareil) and not IsValid(lumiere) and (K.HelicoProchaineRecherche or 0) > RealTime() then return end
	if not IsValid(appareil) then
		K.HelicoProchaineRecherche = RealTime() + 1
		if not trouver() then return eteindre() end
	end
	suivre()
end)


function K.HelicoDessinerFaisceau(e)
	local L = etatLampe
	if not L.allume or e ~= appareil then return end
	local cfg = C().projecteur or {}
	local f = L.force

	COUL_LUEUR.a = math.floor(140 + 115 * f)
	render.SetMaterial(MAT_LUEUR)
	render.DrawSprite(L.origine, 120 + 160 * f, 120 + 160 * f, COUL_LUEUR)

	local long = math.min(L.dist, cfg.portee or 9000)
	local demi = math.tan(math.rad((cfg.fov or 26) / 2))
	render.SetMaterial(MAT_FAISCEAU)
	render.StartBeam(4)
	local o, dir = L.origine, L.dir
	for i = 0, 3 do
		local u = i / 3
		local d = long * u
		COUL_FAISCEAU.a = math.floor((1 - u) ^ 1.4 * (18 + 46 * f))
		POINTS[i + 1]:SetUnpacked(o.x + dir.x * d, o.y + dir.y * d, o.z + dir.z * d)
		render.AddBeam(POINTS[i + 1], 24 + 2 * d * demi * 0.8, u, COUL_FAISCEAU)
	end
	render.EndBeam()
end






local JS = [[
(function () {
if (window.KvnHelico || typeof Plans === 'undefined' || typeof RECEPTION === 'undefined') return;
var st = document.createElement('style');
st.textContent = '.repere-helico{position:absolute;left:0;top:0;z-index:5;pointer-events:none}'
 + '.repere-helico .rh-rond{position:absolute;left:-16px;top:-16px;width:32px;height:32px;border-radius:50%;background:#1C2F63;box-shadow:0 0 0 3px #07111B,0 0 0 5px rgba(233,238,248,.9)}'
 + '.repere-helico svg{position:absolute;left:-11px;top:-11px}'
 + '.repere-helico .rh-nom{position:absolute;left:22px;top:-13px;padding:3px 9px;border-radius:10px;background:#07111B;color:#E9EEF8;font-size:12px;font-weight:600;white-space:nowrap}';
document.head.appendChild(st);
var SVG = '<svg width="22" height="22" viewBox="-11 -11 22 22"><circle r="9.5" fill="none" stroke="rgba(233,238,248,.55)" stroke-width="1.2"/>'
 + '<ellipse cx="0" cy="-2" rx="3.1" ry="4.8" fill="#E9EEF8"/><rect x="-0.9" y="2" width="1.8" height="7.2" rx=".9" fill="#E9EEF8"/>'
 + '<rect x="-3" y="7.4" width="6" height="1.6" rx=".8" fill="#E9EEF8"/></svg>';
window.KvnHelico = { d: null };
function poser(P) {
 var calque = document.getElementById('carte-calque');
 if (!calque) return;
 var el = document.getElementById('rp-helico');
 var d = window.KvnHelico.d;
 if (!d) { if (el) el.style.display = 'none'; return; }
 if (!el) {
  el = document.createElement('div'); el.id = 'rp-helico'; el.className = 'repere-helico';
  el.innerHTML = '<div class="rh-rond"></div>' + SVG + '<div class="rh-nom"></div>';
  calque.appendChild(el);
 }
 var s = P.ecranDe(d.x, d.y);
 var dehors = s[0] < -60 || s[0] > 450 || s[1] < -40 || s[1] > 884;
 el.style.display = dehors ? 'none' : '';
 if (dehors) return;
 el.style.transform = 'translate3d(' + s[0].toFixed(1) + 'px,' + s[1].toFixed(1) + 'px,0)';
 el.querySelector('svg').style.transform = 'rotate(' + (90 - d.yaw).toFixed(1) + 'deg)';
 el.querySelector('.rh-nom').textContent = d.nom || 'Hélicoptère';
}
var avant = Plans.dessiner;
Plans.dessiner = function () { avant.apply(this, arguments); try { poser(this); } catch (e) {} };
RECEPTION.kvn_helico = function (d) {
 window.KvnHelico.d = d && d.actif ? d : null;
 if (vueActive === 'plans') Plans.dessiner();
};
})();
]]

local function injecter()
	local Tel = KvnTel
	local E = Tel and Tel.Etat
	if not (E and E.pret and IsValid(E.html)) then return false end
	E.html:RunJavascript(JS)
	return true
end

local dernier = { actif = false, x = 0, y = 0, yaw = 0 }

hook.Add("KvnTel_PagePrete", "KvnPolice_Helico", function() injecter() dernier.actif = false end)
injecter()
local NOM_REPERE = "Hélico · " .. (C().immat or "F-MJDV")
timer.Create("KvnPolice_HelicoCarte", 1, 0, function()
	local Tel = KvnTel
	if not (Tel and Tel.VersPageSeul) then return end
	local e = enService() and trouver() or nil
	if IsValid(e) then
		local p, yaw = e:GetPos(), e:GetAngles().y
		if dernier.actif and math.abs(p.x - dernier.x) < 24 and math.abs(p.y - dernier.y) < 24 and math.abs(yaw - dernier.yaw) < 4 then return end
		dernier.actif, dernier.x, dernier.y, dernier.yaw = true, p.x, p.y, yaw
		Tel.VersPageSeul("kvn_helico", { actif = true, x = math.Round(p.x), y = math.Round(p.y), yaw = math.Round(yaw), nom = NOM_REPERE })
	elseif dernier.actif then
		dernier.actif = false
		Tel.VersPageSeul("kvn_helico", { actif = false })
	end
end)

