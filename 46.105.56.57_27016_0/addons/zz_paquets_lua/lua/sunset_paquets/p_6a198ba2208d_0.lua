-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_6a198ba2208d.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_armes/lua/","tfa/modules/cl_ins2_holosights.lua",[=[
-- TFA INS2 Holosights - OPTIMIZED for 100 players
-- Added distance check, cached materials

TFA.INS2 = TFA.INS2 or {}

local useStencils = true
local RENDER_DISTANCE_SQR = 2500 * 2500  -- Don't render holosights beyond this distance

-- Pre-cached stencil reference
local STENCIL_REF = 54

local function defineCanvas(ref)
	render.UpdateScreenEffectTexture()
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_REPLACE)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(ref or STENCIL_REF)
end

local function drawOn()
	render.SetStencilCompareFunction(STENCIL_EQUAL)
end

local function stopCanvas()
	render.SetStencilEnable(false)
end

-- Material cache
local CachedMaterials = {}

function TFA.INS2.DrawHoloSight(wep, texture, parent, p, a, s)
	-- OPTIMIZATION: Skip if weapon owner is too far
	if IsValid(wep) and IsValid(wep.Owner) then
		local ply = LocalPlayer()
		if IsValid(ply) and wep.Owner ~= ply then
			local distSqr = ply:GetPos():DistToSqr(wep.Owner:GetPos())
			if distSqr > RENDER_DISTANCE_SQR then
				return
			end
		end
	end

	-- Cache material
	if not CachedMaterials[texture] then
		CachedMaterials[texture] = Material(texture, "noclamp nocull smooth")
	end

	if wep.VMRedraw then return end
	wep.VMRedraw = true

	local ViewModelElements = wep:GetStatRawL("ViewModelElements") or {}

	local model
	if isstring(parent) and ViewModelElements[parent] and ViewModelElements[parent].curmodel then
		model = ViewModelElements[parent].curmodel
	end

	if useStencils and IsValid(model) then
		defineCanvas()
		render.SetBlend(0)
		model:DrawModel()
		render.SetBlend(1)
		drawOn()
	end

	render.OverrideDepthEnable(true, true)
	render.SetMaterial(CachedMaterials[texture])
	
	a = Angle(a)
	a:RotateAroundAxis(a:Right(), 90)
	render.DrawQuadEasy(p, a:Forward(), s * 2, s * 2, color_white, a.r + 90)

	render.OverrideDepthEnable(false, false)

	if useStencils and IsValid(model) then
		stopCanvas()
	end

	wep.VMRedraw = false
end

local sights = {}

function TFA.INS2.GetHoloSightReticle(sighttype, rel)
	if isstring(sighttype) and sights[sighttype] then
		local data = table.Copy(sights[sighttype])
		data.rel = rel or sighttype
		data.yuri = true
		return data
	end
	return nil
end

function TFA.INS2.AddHoloSightType(name, material, dist, size, bone)
	assert(name and material and dist and size)

	local tbl = sights[name] or {}
	tbl.type = "Quad"
	tbl.bone = bone or tbl.bone or "A_RenderReticle"
	tbl.pos = Vector(dist, 0, 0)
	tbl.angle = Angle(90, 0, 0)
	tbl.size = size
	tbl.draw_func_outer = function(wep, p, a, s) TFA.INS2.DrawHoloSight(wep, material, name, p, a, s) end
	tbl.active = false

	sights[name] = tbl
end

hook.Add("TFAAttachmentsLoaded", "!TFA_INS2_HoloSights", function()
	sights["debug"] = { 
		type = "Quad", 
		bone = "A_RenderReticle", 
		pos = Vector(0, 0, 0), 
		angle = Angle(90, 0, 0), 
		size = 0.5, 
		draw_func_outer = function(wep, p, a, s) 
			TFA.INS2.DrawHoloSight(wep, "models/weapons/tfa_ins2/optics/mk4_crosshair", nil, p, a, s) 
		end, 
		active = true
	}

	if not render.SupportsPixelShaders_1_4() or not render.SupportsPixelShaders_2_0() or not render.SupportsVertexShaders_2_0() then
		print("[TFA INS2] Your GPU does not support stencils - falling back to flat sights.")
		useStencils = false

		TFA.INS2.AddHoloSightType("sight_kobra", "models/weapons/tfa_ins2/optics/kobra_dot", 0, 0.075, "A_RenderReticle")
		TFA.INS2.AddHoloSightType("sight_eotech", "models/weapons/tfa_ins2/optics/eotech_reticule_holo", 0, 0.15, "A_RenderReticle")
		TFA.INS2.AddHoloSightType("sight_rds", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 0, .025, "A_RenderReticle")
		return
	end

	TFA.INS2.AddHoloSightType("sight_kobra", "models/weapons/tfa_ins2/optics/kobra_dot", 4, 0.15, "A_RenderReticle")
	TFA.INS2.AddHoloSightType("sight_eotech", "models/weapons/tfa_ins2/optics/eotech_reticule_holo", 7, 0.28, "A_RenderReticle")
	TFA.INS2.AddHoloSightType("sight_rds", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 5, .05, "A_RenderReticle")
end)
]=])
A("addons/sunseteasy_armes/lua/","tfa/modules/cl_ins2_holosights_bv.lua",[=[
-- TFA INS2 Holosights BV - OPTIMIZED for 100 players
-- Added distance check, cached materials

TFA.INS2 = TFA.INS2 or {}

local useStencils = true
local RENDER_DISTANCE_SQR = 2500 * 2500

local STENCIL_REF = 54

local function defineCanvas(ref)
	render.UpdateScreenEffectTexture()
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_REPLACE)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(ref or STENCIL_REF)
end

local function drawOn()
	render.SetStencilCompareFunction(STENCIL_EQUAL)
end

local function stopCanvas()
	render.SetStencilEnable(false)
end

local CachedMaterials = {}

function TFA.INS2.DrawHoloSight(wep, texture, parent, p, a, s)
	-- Distance check for other players' weapons
	if IsValid(wep) and IsValid(wep.Owner) then
		local ply = LocalPlayer()
		if IsValid(ply) and wep.Owner ~= ply then
			local distSqr = ply:GetPos():DistToSqr(wep.Owner:GetPos())
			if distSqr > RENDER_DISTANCE_SQR then
				return
			end
		end
	end

	if not CachedMaterials[texture] then
		CachedMaterials[texture] = Material(texture, "noclamp nocull smooth")
	end

	if wep.VMRedraw then return end
	wep.VMRedraw = true

	local model
	if isstring(parent) and wep.VElements and wep.VElements[parent] and wep.VElements[parent].curmodel then
		model = wep.VElements[parent].curmodel
	end

	if useStencils and IsValid(model) then
		defineCanvas()
		render.SetBlend(0)
		model:DrawModel()
		render.SetBlend(1)
		drawOn()
	end

	render.OverrideDepthEnable(true, true)
	render.SetMaterial(CachedMaterials[texture])
	
	a = Angle(a)
	a:RotateAroundAxis(a:Right(), 90)
	render.DrawQuadEasy(p, a:Forward(), s * 2, s * 2, color_white, a.r + 90)

	render.OverrideDepthEnable(false, false)

	if useStencils and IsValid(model) then
		stopCanvas()
	end

	wep.VMRedraw = false
end

local sights = {}

function TFA.INS2.GetHoloSightReticle(sighttype, rel)
	if isstring(sighttype) and sights[sighttype] then
		local data = table.Copy(sights[sighttype])
		data.rel = rel or sighttype
		data.yuri = true
		return data
	end
	return nil
end

function TFA.INS2.AddHoloSightType(name, material, dist, size, bone)
	assert(name and material and dist and size)

	local tbl = sights[name] or {}
	tbl.type = "Quad"
	tbl.bone = bone or tbl.bone or "A_RenderReticle"
	tbl.pos = Vector(dist, 0, 0)
	tbl.angle = Angle(90, 0, 0)
	tbl.size = size
	tbl.draw_func_outer = function(wep, p, a, s) TFA.INS2.DrawHoloSight(wep, material, name, p, a, s) end
	tbl.active = false

	sights[name] = tbl
end

hook.Add("TFAAttachmentsLoaded", "!TFA_INS2_HoloSights", function()
	sights["debug"] = { 
		type = "Quad", 
		bone = "A_RenderReticle", 
		pos = Vector(0, 0, 0), 
		angle = Angle(90, 0, 0), 
		size = 0.5, 
		draw_func_outer = function(wep, p, a, s) 
			TFA.INS2.DrawHoloSight(wep, "models/weapons/tfa_ins2/optics/mk4_crosshair", nil, p, a, s) 
		end, 
		active = true
	}

	if not render.SupportsPixelShaders_1_4() or not render.SupportsPixelShaders_2_0() or not render.SupportsVertexShaders_2_0() then
		print("[TFA INS2] Your GPU does not support stencils - falling back to flat sights.")
		useStencils = false

		TFA.INS2.AddHoloSightType("sight_kobra", "models/weapons/tfa_ins2/optics/kobra_dot", 0, 0.075, "A_RenderReticle")
		TFA.INS2.AddHoloSightType("sight_eotech", "models/weapons/tfa_ins2/optics/eotech_reticule_holo", 0, 0.15, "A_RenderReticle")
		TFA.INS2.AddHoloSightType("sight_rds", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 0, .025, "A_RenderReticle")
		TFA.INS2.AddHoloSightType("sight_rmr", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 0, 0.035, "A_RenderReticle")
		TFA.INS2.AddHoloSightType("sight_microaimpoint", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 0, 0.035, "A_RenderReticle")
		return
	end

	TFA.INS2.AddHoloSightType("sight_kobra", "models/weapons/tfa_ins2/optics/kobra_dot", 4, 0.15, "A_RenderReticle")
	TFA.INS2.AddHoloSightType("sight_eotech", "models/weapons/tfa_ins2/optics/eotech_reticule_holo", 7, 0.28, "A_RenderReticle")
	TFA.INS2.AddHoloSightType("sight_rds", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 5, .05, "A_RenderReticle")
	TFA.INS2.AddHoloSightType("sight_rmr", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 5, 0.1, "A_RenderReticle")
	TFA.INS2.AddHoloSightType("sight_microaimpoint", "models/weapons/tfa_ins2/optics/aimpoint_reticule_holo", 5, 0.2, "A_RenderReticle")
end)
]=])
A("addons/sunseteasy_ban/lua/","sunset_ban/client/cl_screen.lua",[=[
--[[
    SunsetEasyRP - Ban System
    Ecran de ban fullscreen en DHTML (meme pattern que le menu echap :
    payload JSON injecte dans le HTML, bridge JS -> Lua via AddFunction).

    Points importants :
    - Fond noir OPAQUE (la map n'est pas visible derriere).
    - Le panel n'a PAS le focus clavier : Echap part a l'engine ->
      OnPauseMenuShow -> le menu echap (opti_sunset_echapmenu) s'ouvre
      AU-DESSUS de l'ecran de ban (son popup est cree apres le notre).
      Ne JAMAIS remettre de handler OnPauseMenuShow ici : l'ancien pattern
      "cacher puis re-MakePopup" repassait par-dessus le menu echap.
    - Le decompte tourne en JS (vitesse x2), resynchronise par le Lua a
      chaque changement de la NWVar (~3s).
]]--

local screenPanel = nil

-- Sons UI joues depuis le JS (whitelist, le JS n'envoie qu'une cle)
local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav"
}

-- URLs ouvrables depuis le JS (whitelist, le JS n'envoie qu'une cle)
local function URLFromKey(sKey)
    if sKey == "discord" then return SBan.Config.DiscordURL end
    if sKey == "shop" then return SBan.Config.UnbanShopURL end
end

-- ============================================================================
-- PAYLOAD Lua -> JS
-- ============================================================================

local function BuildPayload(ply)
    return {
        perma = ply:SBan_IsPerma(),
        timeLeft = ply:SBan_TimeLeft(),
        money = ply:SBan_Money(),
        moneyPerMin = SBan.Config.MoneyPerMinute,
        multiplier = SBan.Config.TimeMultiplier or 2,
        reason = ply:SBan_Reason(),
        staff = ply:SBan_Staff(),
        discordUrl = SBan.Config.DiscordURL,
        -- Logo serveur recupere du menu F4 / menu echap si presents
        logo = (SF4 and SF4.Config and SF4.Config.LogoImgur)
            or (SEchap and SEchap.Config and SEchap.Config.Logo) or ""
    }
end

-- ============================================================================
-- TEMPLATE HTML
-- ============================================================================

local sBanHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#04050c; --bg1:#0f1326;
    --card:rgba(255,255,255,.035); --card2:rgba(255,255,255,.07);
    --stroke:rgba(255,255,255,.08); --stroke2:rgba(255,255,255,.16);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --gradGold:linear-gradient(135deg,#ffd964,#ffb13b 55%,#ff8a2b);
    --green:#2ee6a8; --red:#ff5d6c; --gold:#ffc24b;
    --blurple:#5865f2;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 60, 100vw / 100))}
/* Fond noir COMPLET : on ne doit pas voir la map derriere */
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:var(--bg0)}
svg{width:1.05rem;height:1.05rem;flex-shrink:0}
button{font-family:inherit}

/* Halos decoratifs sur le fond noir */
#bgfx{position:absolute;inset:0;pointer-events:none;overflow:hidden}
#bgfx:before{content:'';position:absolute;width:60rem;height:60rem;left:50%;top:-38rem;transform:translateX(-50%);background:radial-gradient(circle,rgba(255,122,72,.10),transparent 62%)}
#bgfx:after{content:'';position:absolute;width:52rem;height:52rem;left:50%;bottom:-36rem;transform:translateX(-50%);background:radial-gradient(circle,rgba(255,77,109,.07),transparent 62%)}

/* ---------- Carte centree ---------- */
#window{position:absolute;left:50%;top:50%;width:46rem;transform:translate(-50%,-50%);display:flex;flex-direction:column;border-radius:1.3rem;overflow:hidden;background:linear-gradient(165deg,#161c3a 0%,#0e1126 55%,#140f24 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.75);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#window:before{content:'';position:absolute;width:26rem;height:26rem;left:-10rem;top:-12rem;background:radial-gradient(circle,rgba(255,122,72,.14),transparent 65%);pointer-events:none}
#window:after{content:'';position:absolute;width:28rem;height:28rem;right:-12rem;bottom:-14rem;background:radial-gradient(circle,rgba(120,80,255,.11),transparent 65%);pointer-events:none}

/* ---------- Header (banniere degrade) ---------- */
#head{position:relative;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.15rem;padding:1.5rem 1.3rem 1.35rem;background:var(--grad);z-index:1}
#head h1{font-size:1.9rem;font-weight:800;letter-spacing:.06em;color:#fff;text-shadow:0 .15rem .6rem rgba(0,0,0,.25)}
#head p{font-size:.8rem;color:rgba(255,255,255,.85);font-weight:600}
#head .logo{position:absolute;left:1.1rem;top:50%;transform:translateY(-50%);width:7.5rem;height:2.6rem;overflow:hidden;display:flex;align-items:center}
#head .logo img{width:100%;height:100%;object-fit:cover}

/* ---------- Compteur ---------- */
#timerZone{display:flex;flex-direction:column;align-items:center;gap:.3rem;padding:1.35rem 1.3rem 1.1rem;position:relative;z-index:1}
#timerZone .lbl{font-size:.68rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2)}
#time{font-size:2.7rem;font-weight:800;letter-spacing:.02em;color:var(--red);text-shadow:0 0 1.6rem rgba(255,93,108,.35);font-variant-numeric:tabular-nums}
#time.soon{animation:pulse 1s ease-in-out infinite}
@keyframes pulse{0%,100%{transform:scale(1)}50%{transform:scale(1.05)}}

/* ---------- Infos raison / staff ---------- */
#grid{display:grid;grid-template-columns:1fr 1fr;gap:.7rem;padding:0 1.3rem;position:relative;z-index:1}
.box{display:flex;flex-direction:column;align-items:center;gap:.3rem;padding:.85rem .9rem;border-radius:.85rem;background:var(--card);border:1px solid var(--stroke);text-align:center}
.box .k{font-size:.62rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2)}
.box .v{font-size:.95rem;font-weight:700;color:var(--txt);max-width:100%;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}

/* ---------- Chips avantages ---------- */
#chips{display:grid;grid-template-columns:1fr 1fr;gap:.7rem;padding:.7rem 1.3rem 0;position:relative;z-index:1}
.chip{display:flex;flex-direction:column;align-items:center;gap:.25rem;padding:.85rem .9rem;border-radius:.85rem;text-align:center}
.chip .t{font-size:.95rem;font-weight:800}
.chip .d{font-size:.74rem;color:var(--muted);font-weight:500;line-height:1.45}
.chip.gold{background:rgba(255,194,75,.09);border:1px solid rgba(255,194,75,.28)}
.chip.gold .t{color:var(--gold)}
.chip.green{background:rgba(46,230,168,.08);border:1px solid rgba(46,230,168,.26)}
.chip.green .t{color:var(--green)}
.chip.red{grid-column:1/-1;background:rgba(255,93,108,.09);border:1px solid rgba(255,93,108,.3)}
.chip.red .t{color:var(--red)}
#moneyVal{color:var(--green);font-weight:800;display:inline-block}
#moneyVal.bump{animation:bump .4s ease}
@keyframes bump{0%{transform:scale(1)}40%{transform:scale(1.25)}100%{transform:scale(1)}}

/* ---------- Discord ---------- */
#discordBox{margin:.85rem 1.3rem 0;padding:1rem 1.1rem .95rem;border-radius:.9rem;background:var(--card);border:1px solid var(--stroke);text-align:center;position:relative;z-index:1}
#discordBox .t{font-size:.95rem;font-weight:800}
#discordBox .d{font-size:.76rem;color:var(--muted);font-weight:500;margin-top:.15rem}
#discordBox .url{font-size:.85rem;font-weight:800;color:var(--gold);margin-top:.3rem}
#discordBox .row{display:grid;grid-template-columns:1fr 1fr;gap:.7rem;margin-top:.8rem}
.btn{display:flex;align-items:center;justify-content:center;gap:.55rem;padding:.78rem .9rem;border-radius:.8rem;border:none;font-weight:800;font-size:.85rem;letter-spacing:.03em;cursor:pointer;transition:all .15s ease}
.btn:active{transform:scale(.97)}
.btn.grad{background:var(--grad);color:#fff;box-shadow:0 .4rem 1.3rem rgba(255,99,79,.32)}
.btn.grad:hover{filter:brightness(1.12);transform:translateY(-1px)}
.btn.ghost{background:var(--card2);color:var(--muted);border:1px solid var(--stroke)}
.btn.ghost:hover{color:var(--txt);border-color:var(--stroke2);transform:translateY(-1px)}
.btn.gold{background:var(--gradGold);color:#3a2300;box-shadow:0 .4rem 1.3rem rgba(255,170,50,.3)}
.btn.gold:hover{filter:brightness(1.08);transform:translateY(-1px)}

/* ---------- Payer un deban ---------- */
#payBox{display:flex;align-items:center;gap:1rem;margin:.7rem 1.3rem 0;padding:.85rem 1rem;border-radius:.9rem;background:rgba(255,194,75,.07);border:1px solid rgba(255,194,75,.25);position:relative;z-index:1}
#payBox .txt{flex:1;min-width:0;text-align:left}
#payBox .t{font-size:.92rem;font-weight:800;color:var(--gold)}
#payBox .d{font-size:.74rem;color:var(--muted);font-weight:500;margin-top:.12rem}
#payBox .btn{flex-shrink:0;padding:.78rem 1.3rem}

/* ---------- Footer ---------- */
#foot{padding:1rem 1.3rem 1.2rem;text-align:center;position:relative;z-index:1}
#foot p{font-size:.72rem;color:var(--muted2);font-weight:500;line-height:1.6}

/* ---------- Toast ---------- */
#toast{position:absolute;bottom:1.4rem;left:50%;transform:translateX(-50%) translateY(1rem);opacity:0;transition:all .25s ease;background:rgba(18,22,46,.97);border:1px solid var(--stroke2);padding:.7rem 1.3rem;border-radius:.7rem;font-size:.85rem;font-weight:700;z-index:50;pointer-events:none;white-space:nowrap;box-shadow:0 .6rem 2rem rgba(0,0,0,.5)}
#toast.show{opacity:1;transform:translateX(-50%) translateY(0)}
</style>
</head>
<body>
<div id="bgfx"></div>
<div id="window">
    <header id="head">
        <div class="logo"><img id="logoImg" alt=""></div>
        <h1>VOUS ÊTES BANNI</h1>
        <p>SunsetEasyRP — Système de sanction</p>
    </header>

    <section id="timerZone">
        <div class="lbl" id="timeLbl">Temps restant avant votre déban</div>
        <div id="time">--</div>
    </section>

    <section id="grid">
        <div class="box"><div class="k">Raison</div><div class="v" id="reason"></div></div>
        <div class="box"><div class="k">Banni par</div><div class="v" id="staff"></div></div>
    </section>

    <section id="chips"></section>

    <section id="discordBox">
        <div class="t">Vous pensez que ce ban est injustifié ?</div>
        <div class="d">Faites une demande de déban sur notre Discord :</div>
        <div class="url" id="discordUrl"></div>
        <div class="row">
            <button class="btn grad" id="btnDiscord"></button>
            <button class="btn ghost" id="btnCopy"></button>
        </div>
    </section>

    <section id="payBox">
        <div class="txt">
            <div class="t">Vous voulez réparer vos erreurs ?</div>
            <div class="d">Vous pouvez payer un déban sur la boutique pour revenir jouer immédiatement.</div>
        </div>
        <button class="btn gold" id="btnPay"></button>
    </section>

    <footer id="foot"><p id="footTxt"></p></footer>
    <div id="toast"></div>
</div>
<script>
var DATA = __PAYLOAD__;

var ICONS = {
    msg:'<path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z"/>',
    copy:'<rect x="9" y="9" width="13" height="13" rx="2"/><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/>',
    cart:'<circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>'
};
function I(n){return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+ICONS[n]+'</svg>';}

function snd(){try{gmod.PlaySound('click');}catch(e){}}
var toastTimer;
function toast(msg){
    var t=document.getElementById('toast');
    t.textContent=msg;t.classList.add('show');
    clearTimeout(toastTimer);
    toastTimer=setTimeout(function(){t.classList.remove('show');},1800);
}

function fmtMoney(n){return String(Math.max(0,Math.floor(n))).replace(/\B(?=(\d{3})+(?!\d))/g,' ');}
function fmtTime(s){
    s=Math.max(0,Math.ceil(s));
    var j=Math.floor(s/86400),h=Math.floor(s%86400/3600),m=Math.floor(s%3600/60),sec=s%60;
    function p(n){return (n<10?'0':'')+n;}
    if(j>0)return j+'j '+p(h)+'h '+p(m)+'m '+p(sec)+'s';
    if(h>0)return h+'h '+p(m)+'m '+p(sec)+'s';
    if(m>0)return m+'m '+p(sec)+'s';
    return sec+'s';
}

/* ---------- Etat ---------- */
var t=DATA.timeLeft||0;
var money=DATA.money||0;

function renderTime(){
    var el=document.getElementById('time');
    if(DATA.perma){el.textContent='PERMANENT';return;}
    el.textContent=fmtTime(t);
    el.classList.toggle('soon',t<=60);
}
function renderMoney(){
    var el=document.getElementById('moneyVal');
    if(el)el.textContent=fmtMoney(money)+' $';
}

/* Resync depuis le Lua (a chaque changement de NWVar) */
window.SBanSync=function(nt,nm){
    t=nt;
    if(nm!==money){
        money=nm;
        renderMoney();
        var el=document.getElementById('moneyVal');
        if(el){el.classList.remove('bump');void el.offsetWidth;el.classList.add('bump');}
    }
    renderTime();
};

/* Decompte local a vitesse x2 entre deux resyncs */
setInterval(function(){
    if(DATA.perma)return;
    t-=0.25*(DATA.multiplier||2);
    renderTime();
},250);

/* ---------- Init ---------- */
function init(){
    if(DATA.logo){
        var im=document.getElementById('logoImg');
        im.src=DATA.logo;
        im.onerror=function(){im.style.display='none';};
    }

    document.getElementById('reason').textContent=DATA.reason||'Aucune raison';
    document.getElementById('staff').textContent=DATA.staff||'Console';
    document.getElementById('discordUrl').textContent=DATA.discordUrl||'';

    if(DATA.perma){
        document.getElementById('timeLbl').textContent='Durée du ban';
        document.getElementById('chips').innerHTML=
            '<div class="chip red"><div class="t">BAN PERMANENT</div>'+
            '<div class="d">Seule une demande de déban acceptée sur notre Discord peut lever cette sanction.</div></div>';
        document.getElementById('footTxt').innerHTML='Vous pouvez quitter le jeu à tout moment (touche Échap).';
    }else{
        var mult=DATA.multiplier||2;
        document.getElementById('chips').innerHTML=
            '<div class="chip gold"><div class="t">TEMPS x'+mult+'</div>'+
            '<div class="d">En restant connecté ici, votre temps<br>s\'écoule '+mult+'x plus vite !</div></div>'+
            '<div class="chip green"><div class="t">+'+fmtMoney(DATA.moneyPerMin||0)+' $ / MINUTE</div>'+
            '<div class="d">Gagnés en attendant :<br><span id="moneyVal"></span></div></div>';
        document.getElementById('footTxt').innerHTML=
            'Vous serez automatiquement déban à la fin du temps.<br>'+
            'Si vous vous déconnectez, le temps continue à vitesse normale (x1).';
        renderMoney();
    }

    var bd=document.getElementById('btnDiscord');
    bd.innerHTML=I('msg')+'<span>OUVRIR LE DISCORD</span>';
    bd.onclick=function(){snd();try{gmod.OpenURL('discord');}catch(e){}};
    bd.onmouseenter=function(){try{gmod.PlaySound('hover');}catch(e){}};

    var bc=document.getElementById('btnCopy');
    bc.innerHTML=I('copy')+'<span>COPIER LE LIEN</span>';
    bc.onclick=function(){snd();try{gmod.CopyDiscord();}catch(e){}toast('Lien Discord copié !');};
    bc.onmouseenter=function(){try{gmod.PlaySound('hover');}catch(e){}};

    var bp=document.getElementById('btnPay');
    bp.innerHTML=I('cart')+'<span>PAYER UN DÉBAN</span>';
    bp.onclick=function(){snd();try{gmod.OpenURL('shop');}catch(e){}};
    bp.onmouseenter=function(){try{gmod.PlaySound('hover');}catch(e){}};

    renderTime();
}
init();
</script>
</body>
</html>]==]

-- ============================================================================
-- ECRAN - VERSION LUA (clients 32 bits, kit SunsetUI)
--
-- En 32 bits, le Chromium du DHTML plein ecran epuise la memoire et fait
-- crasher le jeu : l'ecran de ban est alors dessine en VGUI avec le kit
-- SunsetUI (choisi par OpenBanScreen quand SunsetUI.UseLua()). Meme contenu
-- (BuildPayload), memes actions (OpenURL discord / shop, copie du lien),
-- meme decompte local a vitesse x multiplicateur resynchronise par les
-- NWVars (equivalent de SBanSync).
--
-- Ce n'est PAS un SUI.Menu : il ne doit pas etre dans SunsetUI.tOpen (Echap
-- le fermerait au lieu d'ouvrir le menu echap par-dessus). Simple DPanel
-- plein ecran, clavier laisse a l'engine, comme la version DHTML.
--
-- Le rem de la page vaut min(vh/60, vw/100), celui du kit min(vh/52,
-- vw/82) : K convertit les tailles du CSS vers le kit.
-- ============================================================================

local K = 52 / 60
local TAU = math.pi * 2

-- Couleurs propres a l'ecran (creees une fois, pre-melangees sur la fenetre)
local cBanBg      = Color(4, 5, 12)           -- --bg0 : fond noir opaque
local cHeadSub    = Color(255, 255, 255, 217) -- rgba(255,255,255,.85)
local cTitleShad  = Color(0, 0, 0, 64)        -- text-shadow du titre
local cGoldBg     = Color(38, 37, 48)         -- rgba(255,194,75,.09)
local cGoldLine   = Color(84, 69, 53)         -- rgba(255,194,75,.28)
local cGreenBg    = Color(19, 38, 55)         -- rgba(46,230,168,.08)
local cGreenLine  = Color(25, 75, 77)         -- rgba(46,230,168,.26)
local cRedBg      = Color(38, 27, 51)         -- rgba(255,93,108,.09)
local cRedLine    = Color(88, 43, 64)         -- rgba(255,93,108,.3)
local cPayBg      = Color(34, 33, 47)         -- rgba(255,194,75,.07)
local cPayLine    = Color(77, 64, 53)         -- rgba(255,194,75,.25)
local cPayA       = Color(255, 217, 100)      -- --gradGold #ffd964
local cPayMid     = Color(255, 177, 59)       -- #ffb13b
local cPayB       = Color(255, 138, 43)       -- #ff8a2b
local cPayTxt     = Color(58, 35, 0)          -- #3a2300
local cHaloPurple = Color(120, 80, 255)       -- halo bas droite de la fenetre

-- Polices (peu de couples poids / taille, partages avec le reste du kit)
local tBFontDefs = {
    h1    = { "Bold", 1.9 },
    head  = { "SemiBold", 0.8 },
    lbl   = { "Bold", 0.65 },     -- intitules en majuscules espacees
    time  = { "Bold", 2.7 },
    val   = { "Bold", 0.95 },     -- valeurs, titres des encarts
    desc  = { "Medium", 0.75 },   -- descriptions, pied de page
    money = { "Bold", 0.75 },
    url   = { "Bold", 0.85 },
}
local tBFontCache = {}

local function BF(sKey)
    local sFont = tBFontCache[sKey]
    if sFont then return sFont end
    local t = tBFontDefs[sKey]
    sFont = SunsetUI.Font(t[1], t[2] * K)
    tBFontCache[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "SBan:LuaFonts", function()
    tBFontCache = {}
end)

-- rem du CSS -> pixels ecran
local function E(n) return SunsetUI.R(n * K) end

-- Hauteur de ligne : une police GMod fait ~1.22 fois sa taille
local function LH(sFont, f) return math.Round(draw.GetFontHeight(sFont) * f) end

local function EaseOut(p)
    local q = 1 - p
    return 1 - q * q * q
end

-- Sons (meme whitelist que le pont JS)
local function PlayBanSound(sKey)
    local sSound = tUISounds[sKey]
    if sSound then surface.PlaySound(sSound) end
end

-- Glyphes hors Latin-1 (tirets longs, apostrophe courbe...) -> ASCII
local tLatin1 = {
    ["\226\128\147"] = "-", ["\226\128\148"] = "-",
    ["\226\128\153"] = "'", ["\226\128\166"] = "...",
}
local function Latin1(s)
    return (string.gsub(tostring(s or ""), "\226\128[\147\148\153\166]", tLatin1))
end

-- fmtTime() du JS
local function FormatBanTime(s)
    s = math.max(0, math.ceil(s))
    local j = math.floor(s / 86400)
    local h = math.floor(s % 86400 / 3600)
    local m = math.floor(s % 3600 / 60)
    local sec = s % 60
    if j > 0 then return ("%dj %02dh %02dm %02ds"):format(j, h, m, sec) end
    if h > 0 then return ("%dh %02dm %02ds"):format(h, m, sec) end
    if m > 0 then return ("%dm %02ds"):format(m, sec) end
    return ("%ds"):format(sec)
end

-- fmtMoney() du JS : milliers separes par un espace
local function FormatBanMoney(n)
    local s = tostring(math.floor(math.max(0, tonumber(n) or 0)))
    local sOut = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return (sOut:gsub("^ ", ""))
end

-- ---- Dessin sans allocation ----
local mGradL = Material("vgui/gradient-l") -- opaque a gauche -> transparent a droite
local mGradR = Material("vgui/gradient-r") -- opaque a droite -> transparent a gauche
local mGradU = Material("vgui/gradient-u") -- opaque en haut  -> transparent en bas

-- Stencil sans fonction anonyme. Pendant le rendu un pixel hors masque reste
-- hors masque (FailOperation KEEP) : plusieurs couches de degrade possibles.
local function StencilBegin()
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
end

local function StencilApply()
    render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
end

local function StencilEnd()
    render.SetStencilEnable(false)
    render.ClearStencil()
end

-- Disque de rayon quelconque (polygone reutilise)
local CIRCLE_SEG = 48
local tCirCos, tCirSin, tCirPoly = {}, {}, {}
for i = 1, CIRCLE_SEG do
    local a = (i - 1) / CIRCLE_SEG * TAU
    tCirCos[i], tCirSin[i] = math.cos(a), math.sin(a)
    tCirPoly[i] = { x = 0, y = 0 }
end

local function FillCircle(cx, cy, r, c)
    for i = 1, CIRCLE_SEG do
        local p = tCirPoly[i]
        p.x, p.y = cx + tCirCos[i] * r, cy + tCirSin[i] * r
    end
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tCirPoly)
end

-- Rectangle arrondi plein en polygone : masque de stencil exact (les coins
-- textures de draw.RoundedBox ecrivent aussi leurs pixels vides)
local RR_SEG = 6
local tRRCos, tRRSin, tRRPoly = {}, {}, {}
for k = 0, RR_SEG do
    local a = k / RR_SEG * math.pi / 2
    tRRCos[k], tRRSin[k] = math.cos(a), math.sin(a)
end
for i = 1, (RR_SEG + 1) * 4 do tRRPoly[i] = { x = 0, y = 0 } end

local function FillRoundRect(x, y, w, h, r, c)
    r = math.max(0, math.min(r, w / 2, h / 2))
    local n = 0
    local cx, cy = x + r, y + r
    for k = 0, RR_SEG do -- haut gauche : gauche -> haut
        n = n + 1
        tRRPoly[n].x, tRRPoly[n].y = cx - tRRCos[k] * r, cy - tRRSin[k] * r
    end
    cx = x + w - r
    for k = 0, RR_SEG do -- haut droit : haut -> droite
        n = n + 1
        tRRPoly[n].x, tRRPoly[n].y = cx + tRRSin[k] * r, cy - tRRCos[k] * r
    end
    cy = y + h - r
    for k = 0, RR_SEG do -- bas droit : droite -> bas
        n = n + 1
        tRRPoly[n].x, tRRPoly[n].y = cx + tRRCos[k] * r, cy + tRRSin[k] * r
    end
    cx = x + r
    for k = 0, RR_SEG do -- bas gauche : bas -> gauche
        n = n + 1
        tRRPoly[n].x, tRRPoly[n].y = cx - tRRSin[k] * r, cy + tRRCos[k] * r
    end
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tRRPoly)
end

-- Degrade horizontal a 3 teintes (a dessiner sous stencil) : approche les
-- linear-gradient(135deg) du CSS
local function HGrad3(x, y, w, h, cMid, cLeft, cRight)
    surface.SetDrawColor(cMid)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mGradL)
    surface.SetDrawColor(cLeft)
    surface.DrawTexturedRect(x, y, w, h)
    surface.SetMaterial(mGradR)
    surface.SetDrawColor(cRight)
    surface.DrawTexturedRect(x, y, w, h)
end

local function GradBox(r, x, y, w, h, cMid, cLeft, cRight)
    StencilBegin()
    FillRoundRect(x, y, w, h, r, color_white)
    StencilApply()
    HGrad3(x, y, w, h, cMid, cLeft, cRight)
    StencilEnd()
end

local function GradBoxV(r, x, y, w, h, cTop, cBot)
    StencilBegin()
    FillRoundRect(x, y, w, h, r, color_white)
    StencilApply()
    surface.SetDrawColor(cBot)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mGradU)
    surface.SetDrawColor(cTop)
    surface.DrawTexturedRect(x, y, w, h)
    StencilEnd()
end

-- Halo radial (radial-gradient) : disques concentriques tres transparents
local HALO_STEPS = 8
local function DrawHalo(cx, cy, r, c, fAlpha)
    do return end -- halos/lueurs retires (empilement de boites = bandes visibles en jeu)
    local cStep = SunsetUI.Alpha(c, 255 * fAlpha / HALO_STEPS * 1.1)
    for i = 0, HALO_STEPS - 1 do
        FillCircle(cx, cy, r * (1 - i / HALO_STEPS), cStep)
    end
end

-- Lettres espacees (letter-spacing du CSS) : positions calculees une fois
local function BuildSpaced(sText, sFont, iSpacing)
    surface.SetFont(sFont)
    local t = { sFont = sFont }
    local x = 0
    for _, iCode in utf8.codes(sText) do
        local sChar = utf8.char(iCode)
        t[#t + 1] = { sChar, x }
        x = x + surface.GetTextSize(sChar) + iSpacing
    end
    t.iWide = math.max(0, x - iSpacing)
    return t
end

local function DrawSpaced(t, x, y, cColor)
    local sFont = t.sFont
    for i = 1, #t do
        local tL = t[i]
        draw.SimpleText(tL[1], sFont, x + tL[2], y, cColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
end

-- Texte agrandi autour du point (x, y) du panel (pulse / bump du CSS) :
-- matrice et vecteurs reutilises, aucune allocation
local mScale, vScaleS, vScaleT = Matrix(), Vector(1, 1, 1), Vector(0, 0, 0)

local function PushScale(vPanel, x, y, fScale)
    local sx, sy = vPanel:LocalToScreen(x, y)
    vScaleS:SetUnpacked(fScale, fScale, 1)
    vScaleT:SetUnpacked(sx * (1 - fScale), sy * (1 - fScale), 0)
    mScale:Identity()
    mScale:SetTranslation(vScaleT)
    mScale:SetScale(vScaleS)
    render.PushFilterMag(TEXFILTER.LINEAR)
    render.PushFilterMin(TEXFILTER.LINEAR)
    cam.PushModelMatrix(mScale, true)
end

local function PopScale()
    cam.PopModelMatrix()
    render.PopFilterMin()
    render.PopFilterMag()
end

local function OpenBanScreenLua(ply)
    local SUI = SunsetUI
    local C = SUI.Col
    local tP = BuildPayload(ply)

    local bPerma = tP.perma == true
    local fMult = tonumber(tP.multiplier) or 2      -- DATA.multiplier||2
    local sMult = tostring(tP.multiplier or 2)
    local fTime = tonumber(tP.timeLeft) or 0        -- decompte local (t du JS)
    local iMoney = tonumber(tP.money) or 0
    local sReason = (isstring(tP.reason) and tP.reason ~= "") and Latin1(tP.reason) or "Aucune raison"
    local sStaff = (isstring(tP.staff) and tP.staff ~= "") and Latin1(tP.staff) or "Console"

    -- Ouvre un lien de la whitelist (pont JS gmod.OpenURL)
    local function OpenKey(sKey)
        local sURL = URLFromKey(sKey)
        if sURL then gui.OpenURL(sURL) end
    end

    -- ---- Fond plein ecran (opaque) ----
    local vFrame = vgui.Create("DPanel")
    screenPanel = vFrame
    -- Avertissement "menu 32 bits" (kit SunsetUI)
    if SunsetUI and SunsetUI.Notice32 then SunsetUI.Notice32(vFrame) end
    vFrame.bSUI = true
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()

    -- Le clavier reste a l'engine : Echap declenche OnPauseMenuShow, donc le
    -- menu echap s'ouvre au-dessus. La souris reste a nous (boutons).
    vFrame:SetKeyboardInputEnabled(false)

    local iBgHaloA, iBgHaloAY = E(26.3), E(8)
    local iBgHaloB, iBgHaloBY = E(22.8), E(10)
    function vFrame:Paint(w, h)
        surface.SetDrawColor(cBanBg)
        surface.DrawRect(0, 0, w, h)
        -- Halos decoratifs (#bgfx)
        DrawHalo(w / 2, -iBgHaloAY, iBgHaloA, C.Acc2, 0.10)
        DrawHalo(w / 2, h + iBgHaloBY, iBgHaloB, C.Acc3, 0.07)
    end

    -- ---- Fenetre centree ----
    local iW = math.min(E(46), ScrW() - SUI.R(2))
    local iR = E(1.3)
    local iPadX = E(1.3)
    local iInner = iW - iPadX * 2
    local iBoxR = E(0.85)
    local iCardR = E(0.9)

    local sFH1, sFHead, sFLbl, sFTime = BF("h1"), BF("head"), BF("lbl"), BF("time")
    local sFVal, sFDesc, sFMoney, sFUrl = BF("val"), BF("desc"), BF("money"), BF("url")
    local iLblH, iValH, iDescH = LH(sFLbl, 1), LH(sFVal, 1), LH(sFDesc, 1)
    local iLblSp = math.Round(E(0.65) * 0.16)

    local vWin = vFrame:Add("DPanel")
    vWin:SetWide(iW)
    vWin:DockPadding(1, 1, 1, 1)

    -- ---- En-tete degrade : logo, titre, sous-titre ----
    local tTitle = BuildSpaced("VOUS ÊTES BANNI", sFH1, math.Round(E(1.9) * 0.06))
    local sHeadSub = "SunsetEasyRP - Système de sanction"
    local iHeadPadT = E(1.5)
    local iH1H = LH(sFH1, 1)
    local iSubY = iHeadPadT + iH1H + E(0.15)
    local iHeadH = iSubY + LH(sFHead, 1) + E(1.35)
    local iShadowOff = math.max(1, E(0.12))

    local vHead = vWin:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(iHeadH)
    function vHead:Paint(w)
        local x = math.Round((w - tTitle.iWide) / 2)
        DrawSpaced(tTitle, x, iHeadPadT + iShadowOff, cTitleShad)
        DrawSpaced(tTitle, x, iHeadPadT, C.White)
        draw.SimpleText(sHeadSub, sFHead, w / 2, iSubY, cHeadSub, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- Logo serveur (F4 / menu echap), masque s'il ne charge pas
    if isstring(tP.logo) and tP.logo ~= "" then
        local iLogoW, iLogoH = E(7.5), E(2.6)
        local vLogo = vHead:Add("SUI.Image")
        vLogo:SetSize(iLogoW, iLogoH)
        vLogo:SetPos(E(1.1), math.Round((iHeadH - iLogoH) / 2))
        vLogo:SetURL(tP.logo, "cover")
    end

    -- ---- Decompte ----
    local tLbl = BuildSpaced(SUI.Upper(bPerma and "Durée du ban" or "Temps restant avant votre déban"), sFLbl, iLblSp)
    local iTimerPadT = E(1.35)
    local iTimeLH = LH(sFTime, 1)
    local iTimeCY = iTimerPadT + iLblH + E(0.3) + math.Round(iTimeLH / 2)
    local iTimerH = iTimerPadT + iLblH + E(0.3) + iTimeLH + E(1.1)
    local iTimeGlow = E(0.8)
    local tTimeGlow = { SUI.Alpha(C.Red, 16), SUI.Alpha(C.Red, 10), SUI.Alpha(C.Red, 6) }

    -- Texte du compteur reconstruit seulement quand la seconde affichee change
    local sTime, iTimeW, iShownSec = "", 0, nil
    local function RefreshTime()
        if bPerma then
            if sTime ~= "PERMANENT" then
                sTime = "PERMANENT"
                iTimeW = SUI.TextSize(sTime, sFTime)
            end
            return
        end
        local iSec = math.max(0, math.ceil(fTime))
        if iSec == iShownSec then return end
        iShownSec = iSec
        sTime = FormatBanTime(iSec)
        iTimeW = SUI.TextSize(sTime, sFTime)
    end
    RefreshTime()

    local vTimer = vWin:Add("DPanel")
    vTimer:Dock(TOP)
    vTimer:SetTall(iTimerH)
    function vTimer:Paint(w)
        DrawSpaced(tLbl, math.Round((w - tLbl.iWide) / 2), iTimerPadT, C.Muted2)

        -- Lueur rouge derriere le temps (text-shadow 0 0 1.6rem)
        local cx = w / 2
        for i = 3, 1, -1 do
            local e = iTimeGlow * i / 3
            local bh = iTimeLH * 0.6 + e * 2
            draw.RoundedBox(math.floor(bh / 2), cx - iTimeW / 2 - e, iTimeCY - bh / 2, iTimeW + e * 2, bh, tTimeGlow[i])
        end

        -- Moins d'une minute : pulsation (animation "pulse" : x1.05, 1 s)
        if not bPerma and fTime <= 60 then
            local f = (1 - math.cos((RealTime() % 1) * TAU)) / 2
            PushScale(self, cx, iTimeCY, 1 + 0.05 * f)
            draw.SimpleText(sTime, sFTime, cx, iTimeCY, C.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            PopScale()
        else
            draw.SimpleText(sTime, sFTime, cx, iTimeCY, C.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- ---- Raison / Banni par ----
    local tKReason = BuildSpaced("RAISON", sFLbl, iLblSp)
    local tKStaff = BuildSpaced("BANNI PAR", sFLbl, iLblSp)
    local iBoxPadY, iBoxPadX, iBoxGap = E(0.85), E(0.9), E(0.7)
    local iBoxValY = iBoxPadY + iLblH + E(0.3)
    local iBoxH = iBoxValY + iValH + iBoxPadY

    local function DrawInfoBox(x, w, h, tKey, sVal)
        SUI.BoxStroke(iBoxR, x, 0, w, h, C.CardO, C.StrokeO)
        DrawSpaced(tKey, x + math.Round((w - tKey.iWide) / 2), iBoxPadY, C.Muted2)
        draw.SimpleText(sVal, sFVal, x + w / 2, iBoxValY, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    local vGrid = vWin:Add("DPanel")
    vGrid:Dock(TOP)
    vGrid:DockMargin(iPadX - 1, 0, iPadX - 1, 0)
    vGrid:SetTall(iBoxH)
    function vGrid:PerformLayout(w)
        -- textes trop longs coupes avec "..." (text-overflow:ellipsis)
        self.iBw = math.floor((w - iBoxGap) / 2)
        self.sReasonD = SUI.Ellipsis(sReason, sFVal, self.iBw - iBoxPadX * 2)
        self.sStaffD = SUI.Ellipsis(sStaff, sFVal, w - self.iBw - iBoxGap - iBoxPadX * 2)
    end
    function vGrid:Paint(w, h)
        local bw = self.iBw or math.floor((w - iBoxGap) / 2)
        DrawInfoBox(0, bw, h, tKReason, self.sReasonD or sReason)
        DrawInfoBox(bw + iBoxGap, w - bw - iBoxGap, h, tKStaff, self.sStaffD or sStaff)
    end

    -- ---- Pastilles avantages (ou ban permanent) ----
    local iChipPadY, iChipPadX, iChipGap = E(0.85), E(0.9), E(0.7)
    local iDescLH = LH(sFDesc, 1.19) -- line-height 1.45
    local iChipTxtY = iChipPadY + iValH + E(0.25)
    local sGoldT = "TEMPS x" .. sMult
    local sGoldD1, sGoldD2 = "En restant connecté ici, votre temps", "s'écoule " .. sMult .. "x plus vite !"
    local sGreenT = "+" .. FormatBanMoney(tP.moneyPerMin or 0) .. " $ / MINUTE"
    local sGreenD1 = "Gagnés en attendant :"
    local tRedLines, iChipH
    if bPerma then
        tRedLines = SUI.Wrap("Seule une demande de déban acceptée sur notre Discord peut lever cette sanction.", sFDesc, iInner - iChipPadX * 2)
        iChipH = iChipTxtY + #tRedLines * iDescLH + iChipPadY
    else
        iChipH = iChipTxtY + iDescLH * 2 + iChipPadY
    end

    -- Argent gagne : texte refait seulement quand il change, "bump" a chaque gain
    local sMoney = FormatBanMoney(iMoney) .. " $"
    local fBump

    local vChips = vWin:Add("DPanel")
    vChips:Dock(TOP)
    vChips:DockMargin(iPadX - 1, E(0.7), iPadX - 1, 0)
    vChips:SetTall(iChipH)
    function vChips:Paint(w, h)
        if bPerma then
            SUI.BoxStroke(iBoxR, 0, 0, w, h, cRedBg, cRedLine)
            draw.SimpleText("BAN PERMANENT", sFVal, w / 2, iChipPadY, C.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            for i = 1, #tRedLines do
                draw.SimpleText(tRedLines[i], sFDesc, w / 2, iChipTxtY + (i - 0.5) * iDescLH, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            return
        end

        local bw = math.floor((w - iChipGap) / 2)
        local x2, bw2 = bw + iChipGap, w - bw - iChipGap
        local y1, y2 = iChipTxtY + iDescLH / 2, iChipTxtY + iDescLH * 1.5

        -- TEMPS xN
        SUI.BoxStroke(iBoxR, 0, 0, bw, h, cGoldBg, cGoldLine)
        draw.SimpleText(sGoldT, sFVal, bw / 2, iChipPadY, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(sGoldD1, sFDesc, bw / 2, y1, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(sGoldD2, sFDesc, bw / 2, y2, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- +N $ / MINUTE
        local cx2 = x2 + bw2 / 2
        SUI.BoxStroke(iBoxR, x2, 0, bw2, h, cGreenBg, cGreenLine)
        draw.SimpleText(sGreenT, sFVal, cx2, iChipPadY, C.Green, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(sGreenD1, sFDesc, cx2, y1, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- Animation "bump" (x1.25 puis retour, .4 s)
        local fScale = 1
        if fBump then
            local p = (RealTime() - fBump) / 0.4
            if p >= 1 then
                fBump = nil
            elseif p < 0.4 then
                fScale = 1 + 0.25 * p / 0.4
            else
                fScale = 1 + 0.25 * (1 - (p - 0.4) / 0.6)
            end
        end
        if fScale ~= 1 then
            PushScale(self, cx2, y2, fScale)
            draw.SimpleText(sMoney, sFMoney, cx2, y2, C.Green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            PopScale()
        else
            draw.SimpleText(sMoney, sFMoney, cx2, y2, C.Green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- ---- Boutons (sons de la whitelist, comme le JS : clic + survol) ----
    local iBtnH, iBtnR = E(2.6), E(0.8)
    local function MakeBanButton(vParent, sStyle, sLabel, sIcon, fnClick)
        local v = vParent:Add("SUI.Button")
        v:SetStyle(sStyle)
        v:SetLabel(sLabel)
        v:SetIcon(sIcon)
        v:SetFontSize(0.85 * K)
        v:SetRadius(iBtnR)
        v:SetClickSound(false)
        function v:OnCursorEntered() PlayBanSound("hover") end
        function v:DoClick()
            PlayBanSound("click")
            fnClick()
        end
        return v
    end

    -- ---- Discord ----
    local iDiscPadT, iDiscPadB, iDiscPadX = E(1), E(0.95), E(1.1)
    local iDiscDescY = iDiscPadT + iValH + E(0.15)
    local iDiscUrlY = iDiscDescY + iDescH + E(0.3)
    local iDiscH = iDiscUrlY + LH(sFUrl, 1) + E(0.8) + iBtnH + iDiscPadB
    local sDiscordUrl = Latin1(tP.discordUrl)

    local vDisc = vWin:Add("DPanel")
    vDisc:Dock(TOP)
    vDisc:DockMargin(iPadX - 1, E(0.85), iPadX - 1, 0)
    vDisc:SetTall(iDiscH)
    function vDisc:Paint(w, h)
        SUI.BoxStroke(iCardR, 0, 0, w, h, C.CardO, C.StrokeO)
        draw.SimpleText("Vous pensez que ce ban est injustifié ?", sFVal, w / 2, iDiscPadT, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("Faites une demande de déban sur notre Discord :", sFDesc, w / 2, iDiscDescY, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(sDiscordUrl, sFUrl, w / 2, iDiscUrlY, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    local vOpen = MakeBanButton(vDisc, "accent", "OUVRIR LE DISCORD", "msg", function()
        OpenKey("discord")
    end)
    local vCopy = MakeBanButton(vDisc, "ghost", "COPIER LE LIEN", "copy", function()
        SetClipboardText(SBan.Config.DiscordURL)
        SUI.Toast(vWin, "Lien Discord copié !", 1.8)
    end)
    function vDisc:PerformLayout(w, h)
        local iGap = E(0.7)
        local iRowW = w - iDiscPadX * 2
        local bw = math.floor((iRowW - iGap) / 2)
        local y = h - iDiscPadB - iBtnH
        vOpen:SetPos(iDiscPadX, y)
        vOpen:SetSize(bw, iBtnH)
        vCopy:SetPos(iDiscPadX + bw + iGap, y)
        vCopy:SetSize(iRowW - bw - iGap, iBtnH)
    end

    -- ---- Payer un deban ----
    local vPay = vWin:Add("DPanel")
    vPay:Dock(TOP)
    vPay:DockMargin(iPadX - 1, E(0.7), iPadX - 1, 0)

    local vPayBtn = MakeBanButton(vPay, "gold", "PAYER UN DÉBAN", "cart", function()
        OpenKey("shop")
    end)
    vPayBtn.cTextOverride = cPayTxt

    -- Style "gold" inconnu du kit : le kit ne peint que le contenu, on peint
    -- le fond en degrade or (--gradGold) avant
    local fnBtnPaint = vPayBtn.Paint
    function vPayBtn:Paint(w, h)
        GradBox(iBtnR, 0, 0, w, h, cPayMid, cPayA, cPayB)
        if self.fHover > 0 then draw.RoundedBox(iBtnR, 0, 0, w, h, SUI.Alpha(C.White, 22 * self.fHover)) end
        return fnBtnPaint(self, w, h)
    end

    local iPayPadX, iPayPadY = E(1), E(0.85)
    local iPayBtnW = vPayBtn:GetContentWide() - SUI.R(1.1) * 2 + E(1.3) * 2
    local iPayTxtW = iInner - iPayPadX * 2 - iPayBtnW - E(1)
    local tPayLines = SUI.Wrap("Vous pouvez payer un déban sur la boutique pour revenir jouer immédiatement.", sFDesc, iPayTxtW)
    local iPayTxtH = iValH + E(0.12) + #tPayLines * iDescH
    local iPayH = iPayPadY * 2 + math.max(iPayTxtH, iBtnH)
    vPay:SetTall(iPayH)

    function vPay:PerformLayout(w, h)
        vPayBtn:SetSize(iPayBtnW, iBtnH)
        vPayBtn:SetPos(w - iPayPadX - iPayBtnW, math.Round((h - iBtnH) / 2))
    end
    function vPay:Paint(w, h)
        SUI.BoxStroke(iCardR, 0, 0, w, h, cPayBg, cPayLine)
        local y = math.Round((h - iPayTxtH) / 2)
        draw.SimpleText("Vous voulez réparer vos erreurs ?", sFVal, iPayPadX, y, C.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        y = y + iValH + E(0.12)
        for i = 1, #tPayLines do
            draw.SimpleText(tPayLines[i], sFDesc, iPayPadX, y + (i - 1) * iDescH, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    -- ---- Pied de page ----
    local sFoot = bPerma and "Vous pouvez quitter le jeu à tout moment (touche Échap)."
        or "Vous serez automatiquement déban à la fin du temps.\nSi vous vous déconnectez, le temps continue à vitesse normale (x1)."
    local tFoot = SUI.Wrap(sFoot, sFDesc, iInner)
    local iFootPadT = E(1)
    local iFootLH = LH(sFDesc, 1.31) -- line-height 1.6
    local iFootH = iFootPadT + #tFoot * iFootLH + E(1.2)

    local vFoot = vWin:Add("DPanel")
    vFoot:Dock(TOP)
    vFoot:SetTall(iFootH)
    function vFoot:Paint(w)
        for i = 1, #tFoot do
            draw.SimpleText(tFoot[i], sFDesc, w / 2, iFootPadT + (i - 0.5) * iFootLH, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- ---- Taille / position de la fenetre ----
    local iWinH = 2 + iHeadH + iTimerH + iBoxH + E(0.7) + iChipH + E(0.85) + iDiscH + E(0.7) + iPayH + iFootH
    local iWinX = math.Round((ScrW() - iW) / 2)
    local iWinY = math.max(0, math.Round((ScrH() - iWinH) / 2))
    vWin:SetTall(iWinH)
    vWin:SetPos(iWinX, iWinY)

    -- Fond : degrade + lisere, halos de coin, bandeau d'en-tete en degrade
    local iWHaloA, iWHaloAX, iWHaloAY = E(11.95), E(3), E(1)
    local iWHaloB, iWHaloBX = E(12.87), E(2)
    function vWin:Paint(w, h)
        draw.RoundedBox(iR, 0, 0, w, h, C.StrokeO)
        GradBoxV(iR - 1, 1, 1, w - 2, h - 2, C.WinTop, C.WinBot)
        StencilBegin()
        FillRoundRect(1, 1, w - 2, h - 2, iR - 1, color_white)
        StencilApply()
        DrawHalo(iWHaloAX, iWHaloAY, iWHaloA, C.Acc2, 0.14)
        DrawHalo(w - iWHaloBX, h, iWHaloB, cHaloPurple, 0.11)
        HGrad3(1, 1, w - 2, iHeadH, C.Acc2, C.Acc1, C.Acc3)
        StencilEnd()
    end

    -- Entree (popIn) : fondu + legere montee
    local fPopStart = RealTime()
    local iPopOff = math.Round(iWinH * 0.02)
    vWin:SetAlpha(0)
    vWin:AlphaTo(255, 0.3)
    vWin:SetPos(iWinX, iWinY + iPopOff)

    -- ---- Sync + fermeture ----
    local iLastTime = ply:SBan_TimeLeft()
    local iLastMoney = ply:SBan_Money()

    -- Equivalent de window.SBanSync (resync depuis les NWVars)
    local function SBanSync(iNewTime, iNewMoney)
        fTime = iNewTime
        if iNewMoney ~= iMoney then
            iMoney = iNewMoney
            sMoney = FormatBanMoney(iMoney) .. " $"
            fBump = RealTime()
        end
        RefreshTime()
    end

    function vFrame:Think()
        local p = LocalPlayer()

        -- Deban (fin du temps, unban staff, paiement) : retour en jeu immediat
        if not IsValid(p) or not p:SBan_IsBanned() then
            screenPanel = nil
            self:Remove()
            return
        end

        local iTime, iM = p:SBan_TimeLeft(), p:SBan_Money()
        if iTime ~= iLastTime or iM ~= iLastMoney then
            iLastTime, iLastMoney = iTime, iM
            SBanSync(iTime, iM)
        end

        -- Decompte local a vitesse x multiplicateur entre deux resyncs
        if not bPerma then
            fTime = fTime - RealFrameTime() * fMult
            RefreshTime()
        end

        if fPopStart then
            local q = math.min((RealTime() - fPopStart) / 0.35, 1)
            vWin:SetPos(iWinX, iWinY + math.Round((1 - EaseOut(q)) * iPopOff))
            if q >= 1 then fPopStart = nil end
        end
    end
end

-- ============================================================================
-- ECRAN (Lua)
-- ============================================================================

local function OpenBanScreen()
    if IsValid(screenPanel) then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- Client 32 bits : version Lua (le DHTML plein ecran epuise la memoire)
    if SunsetUI and SunsetUI.UseLua() then return OpenBanScreenLua(ply) end

    local vFrame = vgui.Create("DPanel")
    screenPanel = vFrame
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()

    -- Le clavier reste a l'engine : Echap declenche OnPauseMenuShow, donc le
    -- menu echap s'ouvre au-dessus (il est cree apres nous = popup superieur)
    -- et le joueur peut se deconnecter. La souris reste a nous (boutons HTML).
    vFrame:SetKeyboardInputEnabled(false)

    -- Fond noir opaque sous le HTML (couvre le chargement de la page)
    vFrame.Paint = function(s, w, h)
        surface.SetDrawColor(4, 5, 12, 255)
        surface.DrawRect(0, 0, w, h)
    end

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetKeyboardInputEnabled(false)
    vFrame.vHTML = vHTML

    -- ---- Bridge JS -> Lua ----
    vHTML:AddFunction("gmod", "OpenURL", function(sKey)
        local sURL = URLFromKey(tostring(sKey))
        if sURL then gui.OpenURL(sURL) end
    end)

    vHTML:AddFunction("gmod", "CopyDiscord", function()
        SetClipboardText(SBan.Config.DiscordURL)
    end)

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sSound = tUISounds[sKey]
        if sSound then surface.PlaySound(sSound) end
    end)

    -- ---- Injection du payload ("</" echappe pour proteger la balise script) ----
    local sJson = util.TableToJSON(BuildPayload(ply)) or "{}"
    sJson = sJson:gsub("</", "<\\/")
    vHTML:SetHTML(sBanHTML:gsub("__PAYLOAD__", function() return sJson end, 1))

    -- ---- Sync + fermeture ----
    local iLastTime = ply:SBan_TimeLeft()
    local iLastMoney = ply:SBan_Money()

    vFrame.Think = function()
        local p = LocalPlayer()

        -- Deban (fin du temps, unban staff, paiement) : retour en jeu immediat
        if not IsValid(p) or not p:SBan_IsBanned() then
            screenPanel = nil
            vFrame:Remove()
            return
        end

        local iTime, iMoney = p:SBan_TimeLeft(), p:SBan_Money()
        if iTime ~= iLastTime or iMoney ~= iLastMoney then
            iLastTime, iLastMoney = iTime, iMoney
            if IsValid(vHTML) then
                vHTML:QueueJavascript(("window.SBanSync&&SBanSync(%d,%d)"):format(iTime, iMoney))
            end
        end
    end
end

-- ============================================================================
-- OUVERTURE / FERMETURE AUTOMATIQUE
-- ============================================================================

net.Receive("SBan:OpenScreen", function()
    OpenBanScreen()
end)

net.Receive("SBan:MoneyGenerated", function()
    net.ReadUInt(32)
    surface.PlaySound("garrysmod/save_load1.wav")
end)

-- Le clavier reste a l'engine (pour Echap) : on bloque donc les binds (F4, F1,
-- spawnmenu...) pendant le ban pour qu'aucun menu ne s'ouvre par-dessus.
-- Le chat reste autorise (prefixes @ et /report acceptes cote serveur).
hook.Add("PlayerBindPress", "SBan:BlockBinds", function(ply, sBind, bPressed)
    if not IsValid(screenPanel) then return end
    if sBind:lower():find("messagemode", 1, true) then return end
    return true
end)

-- Raison / staff / perma lus a l'ouverture de l'ecran. Les NWString peuvent
-- arriver APRES la NWBool SBan:Banned (l'ecran affichait alors "Aucune
-- raison"), et un re-ban change la raison : on reconstruit l'ecran.
local sShownSig

local function BanSignature(ply)
    return ply:SBan_Reason() .. "\1" .. ply:SBan_Staff() .. "\1" .. tostring(ply:SBan_IsPerma())
end

-- Filet de securite : ouvre/ferme l'ecran selon la NWVar (reconnexion, resync)
hook.Add("Think", "SBan:AutoOpenScreen", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if ply:SBan_IsBanned() then
        local sSig = BanSignature(ply)
        if IsValid(screenPanel) and sSig ~= sShownSig then
            screenPanel:Remove()
            screenPanel = nil
        end
        if not IsValid(screenPanel) then
            sShownSig = sSig
            OpenBanScreen()
        end
    elseif IsValid(screenPanel) then
        screenPanel:Remove()
        screenPanel = nil
    end
end)
]=])
A("addons/sunseteasy_ban/lua/","sunset_ban/sh_config.lua",[=[
--[[
    SunsetEasyRP - Ban System (sunseteasy_ban)
    Configuration partagee

    Principe : quand un joueur est ban via SAM, il n'est PLUS kick du serveur.
    Il est retenu dans une "salle de ban" (hors map) avec un ecran fullscreen
    qui lui affiche sa sanction. S'il reste connecte, son temps de ban s'ecoule
    2x plus vite et il gagne de l'argent (comme la jail).
]]--

SBan = SBan or {}
SBan.Config = SBan.Config or {}

-- Mode debug : active les prints verbeux (a laisser sur false en production)
SBan.Config.Debug = false

-- Position de la salle de ban (hors map, meme salle que la jail)
SBan.Config.BanPos = Vector(-19947, 2123, -6327)

-- Argent gagne par minute en restant connecte pendant le ban (comme la jail).
-- Les bans PERMANENTS ne generent pas d'argent (aucun interet, evite le farm AFK).
SBan.Config.MoneyPerMinute = 500
SBan.Config.MoneyInterval = 60

-- Multiplicateur de temps quand le joueur reste connecte.
-- 2 = chaque seconde reelle passee sur le serveur retire 2 secondes de ban.
-- (Implemente en retirant (multiplicateur - 1) seconde supplementaire par seconde.)
SBan.Config.TimeMultiplier = 2

-- Lien Discord affiche pour les demandes de deban
SBan.Config.DiscordURL = "https://discord.gg/mPabjxarMP"

-- Lien boutique pour payer un deban (bouton "PAYER UN DEBAN")
SBan.Config.UnbanShopURL = "https://sunsetgames.fr/boutique-easyrp/produit/unban"

-- Prefixes de chat encore autorises pendant le ban.
-- "/unownalldoors" est necessaire : execute automatiquement a l'application du ban.
SBan.Config.ChatMuteWhitelist = { "/report", "@", "!ticket", "/unownalldoors" }

-- true = les bans PERMANENTS gardent le comportement classique (connexion refusee).
-- false = les permas sont aussi retenus sur l'ecran de ban (sans compteur).
SBan.Config.KickPermaBans = false

-- Grades EXEMPTES du blocage reseau/concommands pendant un ban.
-- Ils restent sur l'ecran de ban (restrictions chat/props conservees) mais
-- gardent leurs commandes : un superadmin (owner) qui se ban pour tester peut
-- ainsi se deban depuis sa propre console ("sam unban STEAM_...").
SBan.Config.NetblockExemptRanks = {
    ["superadmin"] = true
}
]=])
A("addons/sunseteasy_ban/lua/","sunset_ban/shared/sh_functions.lua",[=[
--[[
    SunsetEasyRP - Ban System
    Fonctions partagees
]]--

-- Print conditionnel : n'affiche que si le mode debug est actif.
function SBan:DebugPrint(...)
    if SBan.Config and SBan.Config.Debug then
        print(...)
    end
end

-- Formate une duree en secondes -> "2j 03h 12m 05s" (les bans peuvent etre longs)
function SBan:FormatTime(seconds)
    seconds = math.max(0, math.floor(tonumber(seconds) or 0))

    local days = math.floor(seconds / 86400)
    local hours = math.floor((seconds % 86400) / 3600)
    local mins = math.floor((seconds % 3600) / 60)
    local secs = seconds % 60

    if days > 0 then
        return string.format("%dj %02dh %02dm %02ds", days, hours, mins, secs)
    elseif hours > 0 then
        return string.format("%dh %02dm %02ds", hours, mins, secs)
    elseif mins > 0 then
        return string.format("%dm %02ds", mins, secs)
    else
        return string.format("%ds", secs)
    end
end
]=])
A("addons/sunseteasy_ban/lua/","sunset_ban/shared/sh_meta.lua",[=[
--[[
    SunsetEasyRP - Ban System
    Meta functions partagees (lecture des NWVars)
]]--

local PLAYER = FindMetaTable("Player")

function PLAYER:SBan_IsBanned()
    return self:GetNWBool("SBan:Banned", false)
end

function PLAYER:SBan_IsPerma()
    return self:GetNWBool("SBan:Perma", false)
end

-- Temps restant en secondes (0 si perma)
function PLAYER:SBan_TimeLeft()
    return self:GetNWInt("SBan:TimeLeft", 0)
end

function PLAYER:SBan_Reason()
    return self:GetNWString("SBan:Reason", "Aucune raison")
end

function PLAYER:SBan_Staff()
    return self:GetNWString("SBan:Staff", "Console")
end

function PLAYER:SBan_Money()
    return self:GetNWInt("SBan:Money", 0)
end
]=])
A("addons/sunseteasy_caisse_couteaux/lua/","sunseteasy_caisse_couteaux/cl_caisse_couteaux.lua",[=[
--[[
    Caisse Couteaux CS : client.
    Branché par le menu F1 (gms_ashop, wasied/cl_menu.lua) :
      - SunsetCouteaux.InfosMenu()        dans le payload de la page (champ « couteaux ») ;
      - SunsetCouteaux.BrancherPage(vHTML) quand la page est créée : gmod.CouteauxOuvrir() et gmod.CouteauxSon(k).
    La réponse du serveur arrive à la page par window.CouteauxResultat({ ok, message, classe, rarete }).
    Les couteaux possédés, la page les lit dans les armes perm. (SBuy) qu'elle a déjà.
]]--

local K = SunsetCouteaux
local C = K.Config

-- Ce que la page doit savoir (rien de secret : pas de chances)
function K.InfosMenu()
    local liste, raretes = {}, {}
    for _, d in ipairs(C.Couteaux) do
        liste[#liste + 1] = { c = d[1], f = d[2], s = d[3], r = d[4] }
    end
    for i, r in ipairs(C.Raretes) do raretes[i] = { n = r.nom, c = r.couleur } end
    return {
        nom = C.Nom, prix = C.Prix, img = C.Images, annonce = C.AnnonceRareteMin,
        duree = C.DureeAnimation, raretes = raretes, liste = liste,
    }
end

-- JSON vers une fonction de la page, en morceaux (RunJavascript a une limite de taille)
local function PageJS(vHTML, fn, json)
    if not IsValid(vHTML) then return end
    vHTML:QueueJavascript("window.__coutbuf = '';")
    local i, n = 1, #json
    while i <= n do
        local j = math.min(i + 3999, n)
        while j < n and j > i and bit.band(string.byte(json, j + 1), 0xC0) == 0x80 do j = j - 1 end
        local part = string.gsub(string.gsub(string.sub(json, i, j), "\\", "\\\\"), "'", "\\'")
        vHTML:QueueJavascript("window.__coutbuf += '" .. part .. "';")
        i = j + 1
    end
    vHTML:QueueJavascript("window." .. fn .. " && " .. fn .. "(JSON.parse(window.__coutbuf));")
end

local SONS = {
    tic = "garrysmod/ui_hover.wav",
    fin = "garrysmod/content_downloaded.wav",
    rare = "buttons/bell1.wav",
}

function K.BrancherPage(vHTML)
    if not IsValid(vHTML) then return end

    vHTML:AddFunction("gmod", "CouteauxOuvrir", function()
        if (K.prochain or 0) > CurTime() then return end
        K.prochain = CurTime() + 1
        K.pageAttend = vHTML
        net.Start("SunsetCouteaux.Ouvrir")
        net.SendToServer()
    end)

    vHTML:AddFunction("gmod", "CouteauxSon", function(k)
        local s = SONS[k]
        if s then surface.PlaySound(s) end
    end)
end

net.Receive("SunsetCouteaux.Resultat", function()
    local t = {
        ok = net.ReadBool(),
        message = net.ReadString(),
        classe = net.ReadString(),
        rarete = net.ReadUInt(4),
    }

    local p = K.pageAttend
    K.pageAttend = nil
    if IsValid(p) then
        PageJS(p, "CouteauxResultat", util.TableToJSON(t) or "{}")
        return
    end

    -- Menu fermé pendant l'ouverture : on le dit quand même au joueur
    if t.ok then
        local r = K.Rarete(t.rarete)
        chat.AddText(Color(255, 77, 109), "[" .. C.Nom .. "] ", color_white, "Tu as gagné ", Color(255, 210, 120), K.Nom(t.classe),
            color_white, " (" .. r.nom .. ") ! Il est dans tes armes perm. (F1).")
    elseif t.message ~= "" then
        chat.AddText(Color(255, 77, 109), "[" .. C.Nom .. "] ", color_white, t.message)
    end
end)
]=])
A("addons/sunseteasy_caisse_couteaux/lua/","sunseteasy_caisse_couteaux/sh_config.lua",[=[
--[[
    Caisse Couteaux CS : réglages partagés (envoyés aux joueurs : rien de secret ici).
    Les chances sont dans sv_config.lua, qui reste sur le serveur.
]]--

local C = {}
SunsetCouteaux.Config = C

C.Nom = "Caisse Couteaux CS"
C.Prix = 500 -- Suncoins

-- Images des couteaux (fond transparent, détourées par ChatGPT le 12/12/2026) : <classe sans « csgo_ »>.webp
-- Sources : Dev EasyRP/maquettes/caisse-couteaux/couteaux ; en ligne dans /var/www/boutique-assets/couteaux/ sur le VPS
C.Images = "https://sunsetgames.fr/boutique-assets/couteaux/"

-- Raretés, de la plus courante à la plus rare (mêmes couleurs que le Reroll)
C.Raretes = {
    { nom = "Commun",     couleur = "#c9d4ef" },
    { nom = "Peu commun", couleur = "#2ee6a8" },
    { nom = "Rare",       couleur = "#4da3ff" },
    { nom = "Épique",     couleur = "#b066ff" },
    { nom = "Légendaire", couleur = "#ffb155" },
    { nom = "Mythique",   couleur = "#ff4d6d" },
}

-- À partir de cette rareté, le couteau gagné est annoncé à tout le serveur (4 = Épique, comme le Reroll)
C.AnnonceRareteMin = 4
C.Annonce = { texte = "a ouvert une Caisse Couteaux CS", bas = "Quelle chance !" }

-- Durée de la roulette dans la page (secondes) : l'annonce part juste après
C.DureeAnimation = 6

-- Les 36 couteaux : classe, couteau, skin, rareté (1 = Commun ... 6 = Mythique).
-- Classement validé par le gérant le 12/12/2026 : note du couteau (Karambit 6, Butterfly 5, M9 4, Flip 3,
-- Falchion 2, Shadow Daggers 1) + note du skin (Fade, Marble Fade, Lore 3 ; Tiger Tooth, Crimson Webs,
-- Case Hardened 2 ; Night, Ultraviolet 1) : 9 = Mythique, 8 = Légendaire, 7 = Épique, 6 = Rare, 4-5 = Peu commun, 2-3 = Commun.
C.Couteaux = {
    { "csgo_karambit_fade",         "Karambit",       "Fade",          6 },
    { "csgo_karambit_lore",         "Karambit",       "Lore",          6 },
    { "csgo_karambit_marblefade",   "Karambit",       "Marble Fade",   6 },
    { "csgo_karambit_case",         "Karambit",       "Case Hardened", 5 },
    { "csgo_karambit_crimsonwebs",  "Karambit",       "Crimson Webs",  5 },
    { "csgo_karambit_ultraviolet",  "Karambit",       "Ultraviolet",   4 },

    { "csgo_butterfly_fade",        "Butterfly",      "Fade",          5 },
    { "csgo_butterfly_marblefade",  "Butterfly",      "Marble Fade",   5 },
    { "csgo_butterfly_case",        "Butterfly",      "Case Hardened", 4 },
    { "csgo_butterfly_crimsonwebs", "Butterfly",      "Crimson Webs",  4 },
    { "csgo_butterfly_night",       "Butterfly",      "Night",         3 },
    { "csgo_butterfly_ultraviolet", "Butterfly",      "Ultraviolet",   3 },

    { "csgo_m9_fade",               "M9 Bayonet",     "Fade",          4 },
    { "csgo_m9_lore",               "M9 Bayonet",     "Lore",          4 },
    { "csgo_m9_marblefade",         "M9 Bayonet",     "Marble Fade",   4 },
    { "csgo_m9_case",               "M9 Bayonet",     "Case Hardened", 3 },
    { "csgo_m9_crimsonwebs",        "M9 Bayonet",     "Crimson Webs",  3 },
    { "csgo_m9_ultraviolet",        "M9 Bayonet",     "Ultraviolet",   2 },

    { "csgo_flip_fade",             "Flip",           "Fade",          3 },
    { "csgo_flip_lore",             "Flip",           "Lore",          3 },
    { "csgo_flip_marblefade",       "Flip",           "Marble Fade",   3 },
    { "csgo_flip_case",             "Flip",           "Case Hardened", 2 },
    { "csgo_flip_crimsonwebs",      "Flip",           "Crimson Webs",  2 },
    { "csgo_flip_ultraviolet",      "Flip",           "Ultraviolet",   2 },

    { "csgo_falchion_fade",         "Falchion",       "Fade",          2 },
    { "csgo_falchion_marblefade",   "Falchion",       "Marble Fade",   2 },
    { "csgo_falchion_case",         "Falchion",       "Case Hardened", 2 },
    { "csgo_falchion_crimsonwebs",  "Falchion",       "Crimson Webs",  2 },
    { "csgo_falchion_tiger",        "Falchion",       "Tiger Tooth",   2 },
    { "csgo_falchion_ultraviolet",  "Falchion",       "Ultraviolet",   1 },

    { "csgo_daggers_fade",          "Shadow Daggers", "Fade",          2 },
    { "csgo_daggers_marblefade",    "Shadow Daggers", "Marble Fade",   2 },
    { "csgo_daggers_case",          "Shadow Daggers", "Case Hardened", 1 },
    { "csgo_daggers_tiger",         "Shadow Daggers", "Tiger Tooth",   1 },
    { "csgo_daggers_webs",          "Shadow Daggers", "Crimson Webs",  1 },
    { "csgo_daggers_ultraviolet",   "Shadow Daggers", "Ultraviolet",   1 },
}

-- Recherche rapide : classe -> { classe, couteau, skin, rareté }
SunsetCouteaux.Par = {}
for _, d in ipairs(C.Couteaux) do SunsetCouteaux.Par[d[1]] = d end

function SunsetCouteaux.Nom(classe)
    local d = SunsetCouteaux.Par[classe]
    return d and (d[2] .. " | " .. d[3]) or tostring(classe)
end

function SunsetCouteaux.Rarete(i)
    return C.Raretes[i] or C.Raretes[1]
end
]=])
A("addons/sunseteasy_cartepolice/lua/","sunseteasy_cartepolice/cl_carte.lua",[=[
--[[
    SunsetEasyRP - Carte de police
    Client : la carte (arme "weapon_sunseteasy_carte_police")

    Meme construction que la carte du permis de port d'arme (sunseteasy_ppa/cl_carte.lua) :
      - SunsetCartePolice:DessinerCarte(p, bDos) : carte en 2D (600 x 378), dans un
        cam.Start3D2D. Theme Sunset : fond bleu nuit, guilloche autour de la cocarde,
        photo de profil Steam ronde, nom RP, grade + echelon (points), unite, matricule ;
      - en main pour les AUTRES joueurs : carte tendue devant la main droite, toujours
        verticale, recto vers ceux qui sont devant, verso derriere ;
      - en vue subjective : a la place de la trousse du viewmodel du medkit, cf. l'arme.
    Un cam.Start3D2D se voit des DEUX cotes et n'ecrit pas la profondeur : on ne
    dessine qu'une face, celle qui est tournee vers la camera.
]]--

SunsetCartePolice = SunsetCartePolice or {}
local C = SunsetCartePolice.Config

local W, H = 600, 378

-- ---------------------------------------------------------------------------
-- Donnees du titulaire
-- ---------------------------------------------------------------------------
local function NomRP(p)
    -- sans le prefixe de grade que opti_gms_police_rank ajoute a Nick()
    local s = p.getDarkRPVar and p:getDarkRPVar("rpname")
    if not s or s == "" then s = p.SteamName and p:SteamName() or p:Nick() end
    return s
end

-- Grade (opti_gms_police_rank) : nom, rang, rang maximum de la table du metier
local function Grade(p)
    local iRang = p:GetNWInt("jobrank", 1)
    local tTable = JobRanks and JobRanksConfig and JobRanksConfig.JobsRankTables
        and JobRanks[JobRanksConfig.JobsRankTables[p:Team()]]
    if not tTable then return nil, iRang, 0 end
    return tTable.NameRanks[iRang], iRang, tTable.MaxJobRank or 0
end

-- Unite d'apres le skin porte (penderie police), sinon d'apres le metier
local tUniteModele
local function Unite(p)
    if not tUniteModele then
        local tHabits = MKPoliceS and MKPoliceS.Config and MKPoliceS.Config.ClothesConfig
        if istable(tHabits) then
            tUniteModele = {}
            for _, v in ipairs(tHabits) do
                if isstring(v.sModelPlayer) and isstring(v.sRankName) then
                    tUniteModele[string.lower(v.sModelPlayer)] = v.sRankName
                end
            end
        end
    end
    local s = tUniteModele and tUniteModele[string.lower(p:GetModel() or "")]
    if s then return C.Unites[s] or s end
    local sMetier = SunsetCartePolice:Metier(p:Team())
    return (sMetier and C.UniteParMetier[sMetier]) or C.UniteDefaut
end

local function Matricule(p)
    local iId = p.AccountID and p:AccountID() or 0
    return ("PN-%06d"):format((iId * 37 + 1789) % 1000000)
end

-- ---------------------------------------------------------------------------
-- Photo de profil Steam (AvatarImage peint a la main, detoure en rond au stencil)
-- ---------------------------------------------------------------------------
local tAvatars = {}
local function Avatar(p)
    local v = tAvatars[p]
    if not IsValid(v) then
        v = vgui.Create("AvatarImage")
        if not IsValid(v) then return nil end
        v:SetSize(116, 116)
        v:SetPlayer(p, 184)
        v:SetPaintedManually(true)
        tAvatars[p] = v
    end
    return v
end

timer.Create("SunsetCartePolice:Avatars", 30, 0, function()
    for p, v in pairs(tAvatars) do
        if not IsValid(p) then
            if IsValid(v) then v:Remove() end
            tAvatars[p] = nil
        end
    end
end)

-- SUNSET PERF 28/10/2026 : sommets reutilises (48 tables neuves par carte et par image avant ;
-- surface.DrawPoly les lit tout de suite)
local tDisque = {}
local function DisqueMasque(x, y, r)
    for i = 1, 48 do
        local a = math.rad(i / 48 * 360)
        local pt = tDisque[i]
        if not pt then pt = {} tDisque[i] = pt end
        pt.x, pt.y = x + math.cos(a) * r, y + math.sin(a) * r
    end
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawPoly(tDisque)
end

local function PhotoRonde(p, x, y, r)
    local v = Avatar(p)
    if not v then return false end
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
    DisqueMasque(x, y, r)
    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(1)
    v:SetPos(x - r, y - r)
    v:SetSize(r * 2, r * 2)
    v:PaintManual()
    render.SetStencilEnable(false)
    render.ClearStencil()
    return true
end

-- ---------------------------------------------------------------------------
-- Dessin de la carte
-- ---------------------------------------------------------------------------
local tPolices = {}
local function Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local s
    if Sunset and Sunset.Font3D2D then s = Sunset:Font3D2D(sGraisse, iTaille) end
    if not s then
        s = "SunsetCartePolice_" .. sCle
        surface.CreateFont(s, { font = "Montserrat " .. sGraisse, size = iTaille, weight = 600, extended = true })
    end
    tPolices[sCle] = s
    return s
end

-- Plus grande taille de police (dans tTailles) ou le texte tient dans iMax,
-- puis coupe avec "…" si meme la plus petite ne suffit pas
local function TexteAjuste(s, sGraisse, tTailles, iMax)
    local sPolice
    for _, n in ipairs(tTailles) do
        sPolice = Police(sGraisse, n)
        surface.SetFont(sPolice)
        if surface.GetTextSize(s) <= iMax then return s, sPolice end
    end
    while #s > 1 and surface.GetTextSize(s .. "…") > iMax do s = s:sub(1, -2) end
    return s .. "…", sPolice
end

local cFond = Color(17, 21, 44)
local cFond2 = Color(24, 29, 58)
local cTexte = Color(238, 240, 255)
local cGris = Color(154, 160, 195)
local cGris2 = Color(98, 104, 138)
local cOrange = Color(255, 122, 72)
local cRose = Color(255, 77, 109)
local cJaune = Color(255, 177, 85)
local cVide = Color(255, 255, 255, 10)
local cPoint = Color(255, 255, 255, 28)
local cBleuFR = Color(0, 85, 164)
local cRougeFR = Color(239, 65, 53)
local tHolo = { Color(255, 177, 85), Color(255, 77, 109), Color(122, 92, 255), Color(46, 230, 168), Color(255, 194, 75) }

local function Initiales(s)
    local t = {}
    for mot in string.gmatch(s, "[^%s%-_]+") do
        t[#t + 1] = mot:sub(1, 1)
        if #t == 2 then break end
    end
    return string.upper(table.concat(t))
end

local function Rond(x, y, r, c)
    draw.RoundedBox(r, x - r, y - r, r * 2, r * 2, c)
end

-- Anneau holographique : segments de couleurs qui tournent lentement
-- SUNSET PERF 28/10/2026 : un seul polygone reutilise (120 tables neuves par carte et par image avant)
local tSegment = { {}, {}, {}, {} }
local function AnneauHolo(x, y, r)
    local t = CurTime() * 0.6
    draw.NoTexture()
    local p1, p2, p3, p4 = tSegment[1], tSegment[2], tSegment[3], tSegment[4]
    for i = 1, 24 do
        local a0 = t + (i - 1) / 24 * math.pi * 2
        local a1 = t + i / 24 * math.pi * 2
        local c = tHolo[(i % #tHolo) + 1]
        surface.SetDrawColor(c.r, c.g, c.b, 150)
        p1.x, p1.y = x + math.cos(a0) * r, y + math.sin(a0) * r
        p2.x, p2.y = x + math.cos(a1) * r, y + math.sin(a1) * r
        p3.x, p3.y = x + math.cos(a1) * (r - 4), y + math.sin(a1) * (r - 4)
        p4.x, p4.y = x + math.cos(a0) * (r - 4), y + math.sin(a0) * (r - 4)
        surface.DrawPoly(tSegment)
    end
end

-- Cocarde tricolore dans son anneau holographique
local function Cocarde(x, y, r)
    AnneauHolo(x, y, r + 10)
    Rond(x, y, r, cBleuFR)
    Rond(x, y, math.Round(r * 0.66), color_white)
    Rond(x, y, math.Round(r * 0.33), cRougeFR)
end

-- Ecusson (polygone convexe, sens horaire a l'ecran)
local function Ecusson(x, y, s, c)
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly({
        { x = x - s * 0.5, y = y - s * 0.55 },
        { x = x + s * 0.5, y = y - s * 0.55 },
        { x = x + s * 0.5, y = y + s * 0.05 },
        { x = x, y = y + s * 0.6 },
        { x = x - s * 0.5, y = y + s * 0.05 },
    })
end

-- Guilloche : cercles concentriques tres fins, coupes aux bords de la carte
local function Guilloche(x, y, rMin, rMax, n)
    surface.SetDrawColor(255, 255, 255, 10)
    local m = 10
    for i = 0, n do
        local r = Lerp(i / n, rMin, rMax)
        local px, py
        for k = 0, 48 do
            local a = k / 48 * math.pi * 2
            local qx, qy = x + math.cos(a) * r, y + math.sin(a) * r
            local bDedans = qx > m and qx < W - m and qy > m and qy < H - m
            if px and bDedans then surface.DrawLine(px, py, qx, qy) end
            if bDedans then px, py = qx, qy else px = nil end
        end
    end
end

-- Fond FIXE (cadre + guilloche) : dessine une fois dans une render target
local function FondFixe(bDos)
    draw.RoundedBox(28, 0, 0, W, H, cFond)
    draw.RoundedBox(22, 6, 6, W - 12, H - 12, cFond2)
    draw.RoundedBox(20, 8, 8, W - 16, H - 16, cFond)
    if bDos then
        Guilloche(W / 2, H / 2 - 40, 70, 330, 16)
    else
        Guilloche(W - 64, 64, 50, 420, 18) -- ondes autour de la cocarde
    end
end

-- Une render target par face, remplie au 1er affichage puis rafraichie toutes
-- les 10 s tant que la carte est affichee (filet si le pilote perd son contenu)
local tFondRT = {}
local function FondRT(bDos)
    local sCle = bDos and "verso" or "recto"
    local t = tFondRT[sCle]
    local fNow = RealTime()
    if t and fNow < t.fProchain then return t.mat end

    if not t then
        local rt = GetRenderTargetEx("sunsetcartepolice_" .. sCle .. "_v1", W, H,
            RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_RGBA8888)
        if not rt then return nil end
        local mat = CreateMaterial("sunsetcartepolice_" .. sCle .. "_v1", "UnlitGeneric", {
            ["$basetexture"] = rt:GetName(),
            ["$translucent"] = "1",
            ["$vertexalpha"] = "1",
            ["$vertexcolor"] = "1",
        })
        t = { rt = rt, mat = mat }
        tFondRT[sCle] = t
    end
    t.fProchain = fNow + 10

    render.PushRenderTarget(t.rt)
    render.Clear(cFond.r, cFond.g, cFond.b, 0, true, true)
    render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD,
        BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
    cam.Start2D()
        FondFixe(bDos)
    cam.End2D()
    render.OverrideBlend(false)
    render.PopRenderTarget()
    return t.mat
end

function SunsetCartePolice:DessinerCarte(p, bDos, mFond)
    if mFond then
        surface.SetMaterial(mFond)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, W, H)
    else
        FondFixe(bDos)
    end

    if bDos then
        Cocarde(W / 2, H / 2 - 40, 50)
        draw.SimpleText("POLICE", Police("Bold", 56), W / 2, H / 2 + 52, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Sunset EasyRP  ·  carte professionnelle", Police("Medium", 20), W / 2, H / 2 + 96, cGris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end

    -- en-tete
    draw.SimpleText("POLICE NATIONALE  ·  SUNSET EASYRP", Police("SemiBold", 22), 36, 40, cGris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Carte de police", Police("Bold", 36), 34, 78, cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    Cocarde(W - 64, 64, 28)

    -- photo de profil Steam dans un anneau orange (initiales si l'avatar n'est pas disponible)
    local sNom = NomRP(p)
    local mx, my, mr = 96, 190, 58
    Rond(mx, my, mr, cOrange)
    Rond(mx, my, mr - 5, cFond)
    Rond(mx, my, mr - 10, cRose)
    if not PhotoRonde(p, mx, my, mr - 10) then
        draw.SimpleText(Initiales(sNom), Police("Bold", 50), mx, my, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- identite
    local tx = 182
    local iLarg = W - tx - 36
    draw.SimpleText("TITULAIRE", Police("SemiBold", 20), tx, 146, cGris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local sN, fN = TexteAjuste(sNom, "Bold", { 38, 32, 28 }, iLarg)
    draw.SimpleText(sN, fN, tx, 178, cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- grade + echelon (un point par grade de la table, allumes jusqu'au grade actuel)
    local sGrade, iRang, iMax = Grade(p)
    local fLabel = Police("SemiBold", 20)
    draw.SimpleText("GRADE", fLabel, tx, 218, cGris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if iMax > 0 then
        surface.SetFont(fLabel)
        local px = tx + surface.GetTextSize("GRADE") + 18
        for i = 1, iMax do
            Rond(px + (i - 1) * 17, 218, 5, i <= iRang and cJaune or cPoint)
        end
    end
    local sG, fG = TexteAjuste(sGrade or "Sans grade", "Bold", { 30, 26, 22 }, iLarg)
    draw.SimpleText(sG, fG, tx, 248, cJaune, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- bas : unite (pastille orange) et matricule
    local py, ph = 292, 58
    local pw = 290
    draw.RoundedBox(ph / 2, 36, py, pw, ph, cOrange)
    Ecusson(36 + 34, py + ph / 2, 30, cTexte)
    Ecusson(36 + 34, py + ph / 2 - 1, 18, cOrange)
    local sU, fU = TexteAjuste(string.upper(Unite(p)), "Bold", { 28, 24, 20 }, pw - 80)
    draw.SimpleText(sU, fU, 36 + 58, py + ph / 2, cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local mx2 = 36 + pw + 16
    local pw2 = W - 36 - mx2
    draw.RoundedBox(ph / 2, mx2, py, pw2, ph, cVide)
    draw.SimpleText("N°", Police("SemiBold", 18), mx2 + 22, py + ph / 2, cGris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(Matricule(p), Police("Bold", 24), mx2 + pw2 - 22, py + ph / 2, cTexte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

-- Pose la carte dans l'espace : centre, normale du RECTO, axe "droite" du recto,
-- largeur en unites. Recto si la camera est du cote de la normale, sinon verso.
function SunsetCartePolice:CarteDansLEspace(p, vCentre, vNormale, vDroite, fLargeur)
    local bDos = (EyePos() - vCentre):Dot(vNormale) < 0
    if bDos then vDroite, vNormale = -vDroite, -vNormale end
    local fEch = fLargeur / W
    local vBas = vDroite:Cross(vNormale)
    local vOrigine = vCentre - vDroite * (W / 2 * fEch) - vBas * (H / 2 * fEch)
    local mFond = FondRT(bDos) -- prepare AVANT le cam.Start3D2D
    cam.Start3D2D(vOrigine, vDroite:AngleEx(vNormale), fEch)
        self:DessinerCarte(p, bDos, mFond)
    cam.End3D2D()
end

-- ---------------------------------------------------------------------------
-- La carte dans la main des autres joueurs (et de soi en vue a la 3e personne)
-- ---------------------------------------------------------------------------
local CLASSE = "weapon_sunseteasy_carte_police"
local cvDecalage = CreateClientConVar("cartepolice_main", "4.5 -4 3.4", true, false,
    "Position de la carte de police dans la main des joueurs : avant droite haut (unites)")
local sDecalage, fDecA, fDecD, fDecH

local function CarteEnMain(p)
    local iOs = p:LookupBone("ValveBiped.Bip01_R_Hand")
    if not iOs then return end
    local vMain = p:GetBonePosition(iOs)
    if not vMain then return end

    -- tournee dans le sens du regard du joueur, toujours verticale, lisible par
    -- celui qui est en face : la "droite" du dessin est la gauche du porteur
    local aVue = Angle(0, p:EyeAngles().y, 0)
    local vAvant, vDroiteJ, vHaut = aVue:Forward(), aVue:Right(), aVue:Up()
    -- SUNSET PERF 28/10/2026 : reglage relu seulement s'il change (string.Explode = une table par image)
    local s = cvDecalage:GetString()
    if s ~= sDecalage then
        local t = string.Explode(" ", s)
        sDecalage, fDecA, fDecD, fDecH = s, tonumber(t[1]) or 4.5, tonumber(t[2]) or -4, tonumber(t[3]) or 3.4
    end
    local fA, fD, fH = fDecA, fDecD, fDecH
    local vCentre = vMain + vAvant * fA + vDroiteJ * fD + vHaut * fH
    SunsetCartePolice:CarteDansLEspace(p, vCentre, vAvant, -vDroiteJ, 7.2)
end

-- Apres toute la scene : un 3D2D n'ecrit pas la profondeur, les accessoires
-- dessines apres le joueur passeraient devant la carte
-- SUNSET PERF 28/10/2026 : 202 Ko/s de dechets a la capture joueur du 28/10 alors que personne
-- ne sortait sa carte : player.GetAll() (une table) et GetPos() (un Vector) pour chaque joueur
-- proche, a chaque image. Meme test, dans un autre ordre (tous sans effet de bord) : l'arme en
-- main d'abord, la distance en dernier, et player.Iterator() (liste gardee par GMod, meme ordre).
-- SUNSET PERF 21/12/2026 : capture client du 21/12 (114 joueurs) : 0,21 ms par image pour ce tour des
-- joueurs. Les porteurs viennent de la liste commune SunsetPorteurs (zz_fix_darkrp_perf, 5 tours par
-- seconde pour tous les addons) ; tout le reste est toujours verifie a chaque image.
hook.Add("PostDrawTranslucentRenderables", "SunsetCartePolice:Carte", function(bProfondeur, bCiel)
    if bProfondeur or bCiel then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local vMoi
    for _, p in ipairs(SunsetPorteurs and SunsetPorteurs.De(CLASSE) or player.GetAll()) do
        local w = IsValid(p) and p:GetActiveWeapon()
        if IsValid(w) and w:GetClass() == CLASSE
            and p:Alive() and not p:GetNoDraw() and not p:IsDormant()
            and (p ~= ply or ply:ShouldDrawLocalPlayer()) then
            vMoi = vMoi or ply:GetPos()
            if p:GetPos():DistToSqr(vMoi) < 600 * 600 then CarteEnMain(p) end
        end
    end
end)

-- Vue subjective : appele par l'arme (PostDrawViewModel) avec la matrice de l'os
-- de la trousse du medkit, masquee
local cvVM = CreateClientConVar("cartepolice_vm", "0 0 0 8", true, false,
    "Carte de police en vue subjective : decalage x y z (repere de l'os) et largeur")
local sVM, tVM

function SunsetCartePolice:CarteVueSubjective(p, mOs)
    local vPos = mOs:GetTranslation()
    local aOs = mOs:GetAngles()
    local s = cvVM:GetString()
    if s ~= sVM then
        local t = string.Explode(" ", s)
        sVM, tVM = s, { tonumber(t[1]) or 0, tonumber(t[2]) or 0, tonumber(t[3]) or 0, tonumber(t[4]) or 8 }
    end
    local dx, dy, dz, fL = tVM[1], tVM[2], tVM[3], tVM[4]
    local vCentre = LocalToWorld(Vector(-0.71 + dx, 0.25 + dy, dz), angle_zero, vPos, aOs)
    local vN = aOs:Up()
    local vOeil = EyePos()
    if vN:Dot(vOeil - vCentre) < 0 then vN = -vN end
    local vDroiteEcran = EyeAngles():Right()
    local vD = vDroiteEcran - vN * vDroiteEcran:Dot(vN)
    if vD:LengthSqr() < 0.01 then vD = aOs:Forward() end
    vD:Normalize()
    self:CarteDansLEspace(p, vCentre + vN * 2.2, vN, vD, fL)
end
]=])
A("addons/sunseteasy_cartepolice/lua/","sunseteasy_cartepolice/sh_config.lua",[=[
--[[
    SunsetEasyRP - Carte de police
    Configuration
]]--

SunsetCartePolice = SunsetCartePolice or {}
SunsetCartePolice.Config = SunsetCartePolice.Config or {}
local C = SunsetCartePolice.Config

-- Metiers qui recoivent la carte (noms des variables TEAM_ de jobs.lua)
C.Metiers = { "TEAM_POLICE", "TEAM_CHIEF" }

-- Unite affichee sur la carte, d'apres le skin porte : sRankName du skin dans la
-- penderie police (opti_sunseteasy_policesystem, MKPoliceS.Config.ClothesConfig)
C.Unites = {
    Policier = "Police secours",
    CRS = "CRS",
    BAC = "BAC",
    RAID = "RAID",
    BRI = "BRI",
}
-- Skin hors penderie (modele du metier...) : unite par metier, sinon C.UniteDefaut
C.UniteParMetier = {
    TEAM_CHIEF = "Commandement",
}
C.UniteDefaut = "Police secours"

-- Metiers resolus en numeros d'equipe (les TEAM_ n'existent qu'apres DarkRP)
function SunsetCartePolice:Metier(iTeam)
    for _, s in ipairs(C.Metiers) do
        if _G[s] == iTeam then return s end
    end
    return nil
end
]=])
A("addons/sunseteasy_conteneur/lua/","sunseteasy_conteneur/cl_conteneur.lua",[=[
--[[
    SunsetEasyRP - Braquage de conteneur
    Client : HUD, GPS, invites, camera de decoupe, disqueuse, etincelles, sons

      - rappel en bas de l'ecran tant qu'un conteneur est en ville, dans le
        style "Epure" du HUD depuis le 13/12/2026 (plus de capsule : un trait
        de couleur, l'icone et du texte sans fond) : "Conteneur en ville",
        [F2] GPS, distance ; il ne passe en version longue ("CONTENEUR
        BRAQUABLE EN VILLE", "Attention, votre vie peut etre en danger") que
        quelques secondes quand le joueur appuie sur F2 ;
      - GPS (F2) : repere au-dessus du conteneur, colle au bord de l'ecran avec
        une fleche quand il est hors champ ;
      - "Maintenir E" en visant le cadenas / la mallette, barre de progression ;
      - pendant la decoupe : vue a la 3e personne, disqueuse dans la main droite
        (modele fait maison, disque qui tourne), arme cachee, gerbe d'etincelles,
        lumiere orange, son de disqueuse ; tout s'arrete si le joueur meurt.
]]--

local C = SunsetConteneur.Config
local S = SunsetConteneur
local K = C.Couleurs
local P = S.P
local FERME, OUVERTURE, OUVERT, PILLE = S.FERME, S.OUVERTURE, S.OUVERT, S.PILLE
local A_ARRIVEE, A_BRAQUAGE, A_PILLE, A_PARTI = 1, 2, 3, 4

local matIcone = Material("sunseteasy_conteneur/icone.png", "smooth mips")
local matSpark = "effects/spark"

-- ---------------------------------------------------------------------------
-- Polices Montserrat du HUD (lib Sunset si presente, sinon equivalent local)
-- ---------------------------------------------------------------------------
local tPolices = {}
local function Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "SunsetConteneur_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tPolices[sCle] = sNom
    return sNom
end
-- SUNSET PERF 21/12/2026 : taille des textes gardee par police (le HUD en remesurait une dizaine par image)
local tLargeurs, tHauteurs = {}, {}
local function TailleTexte(sTexte, sP)
    local tL = tLargeurs[sP]
    if not tL then
        tL = {}
        tLargeurs[sP], tHauteurs[sP] = tL, {}
    end
    local w = tL[sTexte]
    if w then return w, tHauteurs[sP][sTexte] end
    surface.SetFont(sP)
    local h
    w, h = surface.GetTextSize(sTexte)
    tL[sTexte], tHauteurs[sP][sTexte] = w, h
    return w, h
end
hook.Add("OnScreenSizeChanged", "SunsetConteneur:Polices", function() tPolices, tLargeurs, tHauteurs = {}, {}, {} end)
local function X(v) return math.Round(v / 1920 * ScrW()) end
S.Police, S.X = Police, X

local function Metres(f) return math.floor(f * 0.01905 + 0.5) end

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : SunsetConteneur:HUD 152 Ko/s de dechets (~1,2 Ko
-- par image), surtout 5 a 7 Color() neuves par image (capsule, touche, halo, melange). Les couleurs fixes
-- sont creees une fois ; les couleurs calculees sont ecrites dans des couleurs reutilisees, avec le meme
-- plafond a 255 que Color(). Toutes sont lues tout de suite par le dessin (rien ne les garde) : meme rendu.
local function Teinte(col, r, g, b, a)
    col.r, col.g, col.b, col.a = math.min(tonumber(r), 255), math.min(tonumber(g), 255), math.min(tonumber(b), 255), math.min(tonumber(a or 255), 255)
    return col
end
local cMelange = Color(0, 0, 0)
local cToucheOmbre, cToucheBord, cBleu = Color(0, 0, 0, 120), Color(255, 255, 255, 30), Color(32, 37, 66)

-- = Color(Lerp(...)) dans cMelange (le resultat est lu tout de suite)
local function Melange(a, b, t)
    return Teinte(cMelange, Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), Lerp(t, a.a or 255, b.a or 255))
end
local sNomTouche
local function NomTouche()
    if not sNomTouche then sNomTouche = string.upper(input.GetKeyName(C.ToucheGPS) or "F2") end
    return sNomTouche
end

-- ---------------------------------------------------------------------------
-- Etat connu du client (annonces du serveur + entite toujours transmise)
-- ---------------------------------------------------------------------------
local tInfo = nil        -- { pos, lieu, recu, deplie, braquage }
local bGPS = false

local function Conteneur()
    return S:Actif()
end

-- 21/12/2026 : l'annonce d'arrivee bloquait l'image 31 ms chez les joueurs (son lu sur le disque + mise en page du message
-- dans la meme image). Le son est ouvert au chargement, le message part a l'image suivante.
util.PrecacheSound("sunseteasy_conteneur/arrivee.wav")

net.Receive("SunsetConteneur:Annonce", function()
    local iType = net.ReadUInt(3)
    local fNow = CurTime()
    if iType == A_ARRIVEE then
        local v, sLieu = net.ReadVector(), net.ReadString()
        -- 12/12/2026 : capsule directement repliee ; elle ne se deplie que si le joueur appuie sur F2
        tInfo = { pos = v, lieu = sLieu, recu = fNow, deplie = 0 }
        bGPS = false
        surface.PlaySound("sunseteasy_conteneur/arrivee.wav")
        timer.Simple(0, function()
            chat.AddText(K.Ambre, "[Conteneur] ", color_white, "Un conteneur est arrivé en ville" ..
                (sLieu ~= "" and (" (" .. sLieu .. ")") or "") .. " ! Braquez-le pour gagner son contenu. ",
                K.Gris, "(" .. NomTouche() .. " : GPS)")
        end)
    elseif iType == A_BRAQUAGE then
        local v = net.ReadVector()
        tInfo = tInfo or { pos = v, lieu = "", recu = fNow }
        tInfo.pos, tInfo.braquage = v, fNow
        chat.AddText(K.Rouge, "[Conteneur] ", color_white, "Braquage en cours : le cadenas du conteneur est attaqué !")
    elseif iType == A_PILLE then
        -- qui a gagne et son gain
        local i, sNom, sArgent, iSC = net.ReadUInt(4), net.ReadString(), net.ReadString(), net.ReadUInt(16)
        local R = S:Rarete(i)
        if R then
            -- apres l'ouverture de la mallette (pas de rarete devoilee avant le pop-up du gagnant)
            timer.Simple(C.DelaiPopup or 1.4, function()
                chat.AddText(K.Ambre, "[Conteneur] ", color_white, sNom .. " a braqué le conteneur : lot ", R.couleur, S.Maj(R.nom),
                    color_white, ", + " .. sArgent .. (iSC > 0 and (" et + " .. iSC .. " Suncoins") or "") .. (i >= 3 and " !" or "."))
            end)
        end
        tInfo, bGPS = nil, false
    elseif iType == A_PARTI then
        local sRaison = net.ReadString()
        if sRaison == "reparti" then
            chat.AddText(K.Ambre, "[Conteneur] ", color_white, "Le conteneur est reparti : personne ne l'a braqué à temps.")
        elseif sRaison == "retire" then
            chat.AddText(K.Ambre, "[Conteneur] ", color_white, "Le conteneur a été retiré.")
        end
        tInfo, bGPS = nil, false
    end
end)

-- F2 : GPS vers le conteneur
hook.Add("PlayerButtonDown", "SunsetConteneur:GPS", function(p, iTouche)
    if iTouche ~= C.ToucheGPS or p ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    if not S:Concerne(p) then return end
    local ent = Conteneur()
    if not ent and not tInfo then return end
    bGPS = not bGPS
    surface.PlaySound(bGPS and "buttons/button24.wav" or "buttons/button16.wav")
    if tInfo then tInfo.deplie = math.max(tInfo.deplie or 0, CurTime() + 4) end
end)

-- ---------------------------------------------------------------------------
-- Dessin : outils. Style « Épuré » (13/12/2026), le même que le HUD et les
-- notifications : plus de capsule ni de fond. Du texte avec un fin contour
-- sombre et l'ombre du HUD, un petit trait de couleur debout, des rectangles.
-- Seules les touches gardent leur petit fond (comme le rappel F1 / F4 / F6).
-- ---------------------------------------------------------------------------

-- Texte sans fond : contour fin (4 passes), ombre, puis le texte. Renvoie sa largeur.
-- ay : centre par defaut (TEXT_ALIGN_TOP / TEXT_ALIGN_BOTTOM sinon).
local function TexteE(sTexte, sP, x, y, c, ax, ay)
    local tw, th = TailleTexte(sTexte, sP)
    surface.SetFont(sP)
    if ax == TEXT_ALIGN_CENTER then x = x - tw / 2 elseif ax == TEXT_ALIGN_RIGHT then x = x - tw end
    if ay == TEXT_ALIGN_BOTTOM then y = y - th elseif ay ~= TEXT_ALIGN_TOP then y = y - th / 2 end
    x, y = math.ceil(x), math.ceil(y)
    local o1, o2 = math.max(1, X(1)), math.max(1, X(2))
    surface.SetTextColor(0, 0, 0, 160)
    surface.SetTextPos(x - o1, y) surface.DrawText(sTexte)
    surface.SetTextPos(x + o1, y) surface.DrawText(sTexte)
    surface.SetTextPos(x, y - o1) surface.DrawText(sTexte)
    surface.SetTextPos(x, y + o1) surface.DrawText(sTexte)
    surface.SetTextColor(0, 0, 0, 215)
    surface.SetTextPos(x + o1, y + o2) surface.DrawText(sTexte)
    surface.SetTextColor(c.r, c.g, c.b, c.a or 255)
    surface.SetTextPos(x, y) surface.DrawText(sTexte)
    return tw
end

-- Gris des textes secondaires : plus clair que K.Gris, qui se perd sans fond derriere lui
local cGrisClair = Color(204, 209, 232)

local function LargeurTexte(sTexte, sP)
    return (TailleTexte(sTexte, sP))
end

-- Trait de couleur debout (piste sombre dessous) ; renvoie sa largeur
local function Trait(x, y, h, c, iAlpha)
    local w = math.max(3, X(3))
    surface.SetDrawColor(0, 0, 0, 150)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(c.r, c.g, c.b, iAlpha or 255)
    surface.DrawRect(x, y, w, h)
    return w
end

-- Icone du conteneur avec son ombre, coin haut gauche en (x, y)
local function Icone(x, y, iT)
    x, y = math.Round(x), math.Round(y)
    surface.SetMaterial(matIcone)
    surface.SetDrawColor(0, 0, 0, 150)
    surface.DrawTexturedRect(x + math.max(1, X(1)), y + math.max(1, X(2)), iT, iT)
    surface.SetDrawColor(255, 255, 255)
    surface.DrawTexturedRect(x, y, iT, iT)
end

-- Touche dessinee comme une touche de clavier ; renvoie la largeur
local function LargeurTouche(sTexte)
    return math.max(LargeurTexte(sTexte, Police("Bold", 15)) + X(14), X(28))
end

local function Touche(x, y, sTexte)
    local sP = Police("Bold", 15)
    local w, h = LargeurTouche(sTexte), X(26)
    x = math.Round(x)
    draw.RoundedBox(X(6), x, y - h / 2 + X(2), w, h, cToucheOmbre)
    draw.RoundedBox(X(6), x, y - h / 2, w, h, cToucheBord)
    draw.RoundedBox(X(5), x + 1, y - h / 2 + 1, w - 2, h - 3, cBleu)
    draw.SimpleText(sTexte, sP, x + w / 2, y - X(1), K.Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return w
end

-- ---------------------------------------------------------------------------
-- Repere GPS (au-dessus du conteneur, au bord de l'ecran s'il est hors champ)
-- ---------------------------------------------------------------------------
local tFleche = { {}, {}, {} }
local cFlecheOmbre = Color(0, 0, 0, 170)
local function Pt(t, x, y, cs, sn, fx, fy) t.x, t.y = x + fx * cs - fy * sn, y + fx * sn + fy * cs end
local function Fleche(x, y, fAng, fT, c)
    local cs, sn = math.cos(fAng), math.sin(fAng)
    Pt(tFleche[1], x, y, cs, sn, fT, 0)
    Pt(tFleche[2], x, y, cs, sn, -fT * 0.6, fT * 0.75)
    Pt(tFleche[3], x, y, cs, sn, -fT * 0.6, -fT * 0.75)
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly(tFleche)
end

local vLeve = Vector(0, 0, 118)
-- SUNSET PERF 30/10/2026 : vPos + vLeve et vCible - EyePos() calcules dans 2 Vector reutilises (memes
-- additions composante par composante ; ToScreen, Dot ne gardent pas le Vector) : 2 Vector de moins par image.
local vCible, vRel = Vector(0, 0, 0), Vector(0, 0, 0)
local function DessinerGPS(vPos, sDist, cAccent, fNow)
    local w, h = ScrW(), ScrH()
    vCible:Set(vPos)
    vCible:Add(vLeve)
    vRel:Set(vCible)
    vRel:Sub(EyePos())
    local aOeil = EyeAngles()
    local sc = vCible:ToScreen()
    local x, y = sc.x, sc.y
    local iMarge = X(80)
    local fAng
    if vRel:Dot(aOeil:Forward()) <= 0 or x < iMarge or x > w - iMarge or y < iMarge or y > h - iMarge then
        local dx, dy = vRel:Dot(aOeil:Right()), -vRel:Dot(aOeil:Up())
        local l = math.sqrt(dx * dx + dy * dy)
        if l < 0.001 then dx, dy, l = 0, 1, 1 end
        dx, dy = dx / l, dy / l
        local cx, cy = w / 2, h / 2
        local k = math.min((cx - iMarge) / math.max(math.abs(dx), 0.0001), (cy - iMarge) / math.max(math.abs(dy), 0.0001))
        x, y = cx + dx * k, cy + dy * k
        fAng = math.atan2(dy, dx)
    end
    -- l'icone seule (plus de disque sombre ni de halo), soulignee d'un trait de couleur qui pulse ;
    -- la fleche si le conteneur est hors champ
    local r = X(24)
    Icone(x - r, y - r, r * 2)
    local wS, hS = X(30), math.max(3, X(3))
    local xS, yS = math.Round(x - wS / 2), math.Round(y + r - X(4))
    surface.SetDrawColor(0, 0, 0, 150)
    surface.DrawRect(xS, yS, wS, hS)
    surface.SetDrawColor(cAccent.r, cAccent.g, cAccent.b, 130 + 125 * math.abs(math.sin(fNow * 3)))
    surface.DrawRect(xS, yS, wS, hS)
    if fAng then
        local fx, fy = x + math.cos(fAng) * (r + X(14)), y + math.sin(fAng) * (r + X(14))
        Fleche(fx + math.max(1, X(1)), fy + math.max(1, X(2)), fAng, X(10), cFlecheOmbre)
        Fleche(fx, fy, fAng, X(10), cAccent)
    end
    local iTy = y > h - X(140) and (y - r - X(42)) or (y + r + X(5))
    local sP = Police("Bold", 16)
    TexteE("Conteneur", sP, x, iTy, K.Texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    TexteE(sDist, sP, x, iTy + X(19), cAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- ---------------------------------------------------------------------------
-- Rappel du bas de l'ecran (ligne courte ; version longue apres F2)
-- ---------------------------------------------------------------------------
local fDeplie = 0      -- animation 0 (courte) -> 1 (longue)

local function DessinerCapsule(ent, fNow, sDist)
    local sw, sh = ScrW(), ScrH()
    -- place en bas au centre, partagée avec le grade et le braquage des PNJ (lib Sunset)
    local Pile = Sunset and Sunset.Epure and Sunset.Epure.Pile
    local iEtat = IsValid(ent) and ent:GetEtat() or FERME
    local bBraquage = IsValid(ent) and IsValid(ent:GetDecoupeur())
    local bOuvert = iEtat == OUVERTURE or iEtat == OUVERT
    local bVeutDeplier = tInfo and (tInfo.deplie or 0) > fNow
    fDeplie = math.Approach(fDeplie, bVeutDeplier and 1 or 0, FrameTime() * 4)
    local e = fDeplie * fDeplie * (3 - 2 * fDeplie)

    local cAccent = (bBraquage or bOuvert) and K.Rouge or K.Ambre
    local sTouche = NomTouche()
    local kw = LargeurTouche(sTouche)
    local wTrait = math.max(3, X(3))
    -- le trait pulse pendant un braquage (il remplace le halo de l'ancienne capsule)
    local iTrait = bBraquage and (105 + 150 * math.abs(math.sin(fNow * 7))) or 255

    if e > 0.5 then
        -- version longue : trois lignes a droite de l'icone
        local sTitre = bBraquage and "BRAQUAGE EN COURS" or (bOuvert and "CONTENEUR FORCÉ : LA MALLETTE EST À PRENDRE" or "CONTENEUR BRAQUABLE EN VILLE")
        local sLigne = (bGPS and "Retirer le GPS" or "Mettre un GPS vers le conteneur") .. "   ·   " .. sDist
        local sDanger = "Attention, votre vie peut être en danger"
        local fTitre, fLigne, fPetit = Police("Bold", 20), Police("Bold", 16), Police("Bold", 15)
        local iIco, hBloc = X(46), X(74)
        local wBloc = math.max(LargeurTexte(sTitre, fTitre), kw + X(9) + LargeurTexte(sLigne, fLigne), LargeurTexte(sDanger, fPetit))
        local x = math.Round(sw / 2 - (wTrait + X(12) + iIco + X(12) + wBloc) / 2)
        local y = Pile and Pile("bc", "conteneur", 2, hBloc) or (sh - X(26) - hBloc)
        surface.SetAlphaMultiplier((e - 0.5) * 2)
        Trait(x, y, hBloc, cAccent, iTrait)
        Icone(x + wTrait + X(12), y + (hBloc - iIco) / 2, iIco)
        local tx = x + wTrait + X(12) + iIco + X(12)
        TexteE(sTitre, fTitre, tx, y + X(11), cAccent)
        Touche(tx, y + X(38), sTouche)
        TexteE(sLigne, fLigne, tx + kw + X(9), y + X(38), K.Texte)
        TexteE(sDanger, fPetit, tx, y + X(63), Melange(K.Rouge, K.Texte, 0.35))
        surface.SetAlphaMultiplier(1)
    else
        -- ligne courte : trait, icone, « Conteneur en ville », [F2] GPS, distance
        local sP = Police("Bold", 17)
        local sTxt = bBraquage and "Braquage en cours" or (bOuvert and "Conteneur forcé" or "Conteneur en ville")
        local sGPS = bGPS and "GPS actif" or "GPS"
        local iIco, hLigne = X(28), X(28)
        local twTxt, twGPS = LargeurTexte(sTxt, sP), LargeurTexte(sGPS, sP)
        local w = wTrait + X(10) + iIco + X(10) + twTxt + X(14) + kw + X(8) + twGPS + X(16) + LargeurTexte(sDist, sP)
        local x = math.Round(sw / 2 - w / 2)
        local cy = Pile and (Pile("bc", "conteneur", 2, hLigne) + hLigne / 2) or (sh - X(49))
        surface.SetAlphaMultiplier(1 - e * 2)
        Trait(x, cy - hLigne / 2, hLigne, cAccent, iTrait)
        x = x + wTrait + X(10)
        Icone(x, cy - iIco / 2, iIco)
        x = x + iIco + X(10)
        TexteE(sTxt, sP, x, cy, (bBraquage or bOuvert) and K.Rouge or K.Texte)
        x = x + twTxt + X(14)
        Touche(x, cy, sTouche)
        x = x + kw + X(8)
        TexteE(sGPS, sP, x, cy, bGPS and K.Vert or cGrisClair)
        TexteE(sDist, sP, x + twGPS + X(16), cy, K.Ambre)
        surface.SetAlphaMultiplier(1)
    end
end

-- ---------------------------------------------------------------------------
-- Invite "Maintenir E" et barre de progression de celui qui agit
-- ---------------------------------------------------------------------------
local function DessinerAction(ent, lp, fNow)
    local sw, sh = ScrW(), ScrH()
    local bDecoupe = ent:GetDecoupeur() == lp
    local bMallette = ent:GetOuvreur() == lp
    if bDecoupe or bMallette then
        -- une barre fine a la place de l'anneau (rien que des rectangles)
        local f = math.Clamp(bDecoupe and S:Progression(ent) or S:ProgressionMallette(ent), 0, 1)
        local cx, cy = sw / 2, math.Round(sh * 0.64)
        local wB, hB = X(240), math.max(4, X(5))
        local xB = math.Round(cx - wB / 2)
        TexteE(bDecoupe and "DÉCOUPE DU CADENAS" or "OUVERTURE DE LA MALLETTE", Police("Bold", 20), cx, cy - X(20), K.Texte, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(0, 0, 0, 170)
        surface.DrawRect(xB - 1, cy - 1, wB + 2, hB + 2)
        surface.SetDrawColor(Melange(K.Ambre, K.Orange, f))
        surface.DrawRect(xB, cy, math.Round(wB * f), hB)
        TexteE(math.floor(f * 100) .. " %", Police("Bold", 18), xB + wB + X(12), cy + hB / 2, K.Texte)
        TexteE("Garde E enfoncé", Police("Bold", 15), cx, cy + hB + X(16), cGrisClair, TEXT_ALIGN_CENTER)
        return
    end

    local sQuoi = S:Vise(lp, ent)
    if not sQuoi then return end
    local cx, cy = sw / 2, math.Round(sh * 0.58)
    local sTexte, cTexte = nil, K.Texte
    if S:MetierInterdit(lp) then
        sTexte, cTexte = "Ton métier ne peut pas braquer ce conteneur", cGrisClair
    elseif sQuoi == "cadenas" then
        local q = ent:GetDecoupeur()
        if IsValid(q) then
            sTexte, cTexte = "Quelqu'un découpe déjà le cadenas", cGrisClair
        else
            local fA = ent:GetAcquis()
            sTexte = "Maintenir pour découper le cadenas" .. (fA > 0 and (" (" .. math.floor(fA * 100) .. " %)") or "")
        end
    elseif sQuoi == "mallette" then
        sTexte = IsValid(ent:GetOuvreur()) and "Quelqu'un force déjà la mallette" or "Maintenir pour forcer la mallette"
        if IsValid(ent:GetOuvreur()) then cTexte = cGrisClair end
    end
    if not sTexte then return end
    -- la touche E puis le texte, sans capsule
    local sP = Police("Bold", 19)
    local bTouche = cTexte == K.Texte
    local kw = bTouche and (LargeurTouche("E") + X(10)) or 0
    local x = math.Round(cx - (kw + LargeurTexte(sTexte, sP)) / 2)
    if bTouche then Touche(x, cy, "E") end
    TexteE(sTexte, sP, x + kw, cy, cTexte)
end

-- SUNSET PERF 21/12/2026 : metier concerne, position du conteneur et distance relus 5 fois par seconde (avant : a chaque image)
local fReleve, entReleve, bConcerne = 0, nil, false
local vReleve, fDistance, sDistance = nil, 0, ""
-- SUNSET PERF 22/12/2026 : au-dela, pas de visee a calculer (le cadenas se vise a moins de 95, la mallette a moins de 110)
local ACTION_MAX = 600

hook.Add("HUDPaint", "SunsetConteneur:HUD", function()
    if not tInfo and next(S.Liste) == nil then return end
    local ent = Conteneur()
    if not ent then
        -- plus de conteneur actif (pille, parti) : on oublie l'annonce ; delai de grace
        -- si l'annonce d'arrivee est passee avant l'entite
        if tInfo and CurTime() - (tInfo.recu or 0) > 4 then tInfo, bGPS = nil, false end
        if not tInfo then return end
    end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local fNow = CurTime()

    -- metiers non concernes (Mairie, Police & Pompier, Services Publics, Fun, Legal sauf Citoyen) :
    -- ni capsule ni GPS ; seulement "ton metier ne peut pas braquer" s'ils visent le cadenas
    if fNow >= fReleve or fNow < fReleve - 1 or ent ~= entReleve then
        fReleve, entReleve = fNow + 0.2, ent
        bConcerne = S:Concerne(lp)
        vReleve = ent and ent:GetPos() or tInfo.pos
        fDistance = lp:GetPos():Distance(vReleve)
        sDistance = Metres(fDistance) .. " m"
    end
    if not bConcerne then
        bGPS = false
        if IsValid(ent) and fDistance < ACTION_MAX and lp:Alive() then DessinerAction(ent, lp, fNow) end
        return
    end

    if ent and not tInfo then
        tInfo = { pos = ent:GetPos(), lieu = ent:GetLieu(), recu = 0, deplie = 0 }   -- arrive apres l'annonce
    end
    if lp:Alive() then
        if bGPS and fDistance > C.GPSCacheDistance then
            local bRouge = IsValid(ent) and (IsValid(ent:GetDecoupeur()) or ent:GetEtat() ~= FERME)
            DessinerGPS(vReleve, sDistance, bRouge and K.Rouge or K.Ambre, fNow)
        end
        if IsValid(ent) and fDistance < ACTION_MAX then DessinerAction(ent, lp, fNow) end
    end
    DessinerCapsule(ent, fNow, sDistance)
end)

-- ---------------------------------------------------------------------------
-- Camera de decoupe (3e personne, par-dessus l'epaule droite)
-- ---------------------------------------------------------------------------
local fCam, entCam = 0, nil
local tTraceCam = { mask = MASK_SOLID_BRUSHONLY, mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4) }

hook.Add("CalcView", "SunsetConteneur:Camera", function(p, vOrigine, aAngles, fFov)
    if not C.CameraDecoupe then return end
    local ent = next(S.Liste) and S:EstDecoupeur(p)
    local ft = FrameTime()
    if ent then
        entCam = ent
        fCam = math.min(1, fCam + ft * 2.5)
    else
        fCam = math.max(0, fCam - ft * 3)
    end
    if fCam <= 0 or not IsValid(entCam) then return end
    local e = fCam * fCam * (3 - 2 * fCam)
    local fT = RealTime()
    local vVise = entCam:LocalToWorld(Vector(62, 12, 42))
    local vLocal = Vector(104, 58 + 6 * math.sin(fT * 0.35), 64 + 3 * math.sin(fT * 0.5))
    local vCam = entCam:LocalToWorld(vLocal)
    tTraceCam.start, tTraceCam.endpos = vVise, vCam
    local tr = util.TraceHull(tTraceCam)
    if tr.Hit then vCam = tr.HitPos end
    local aCam = (vVise - vCam):Angle()
    return {
        origin = LerpVector(e, vOrigine, vCam),
        angles = LerpAngle(e, aAngles, aCam),
        fov = fFov,
        drawviewer = e > 0.15,
    }
end)

-- le regard reste pointe sur le cadenas (la pose des bras suit la visee)
hook.Add("CreateMove", "SunsetConteneur:Visee", function(cmd)
    if next(S.Liste) == nil then return end
    local lp = LocalPlayer()
    local ent = S:EstDecoupeur(lp)
    if not ent then return end
    cmd:SetViewAngles((ent:LocalToWorld(P.CadenasVisee) - lp:EyePos()):Angle())
end)

-- ---------------------------------------------------------------------------
-- Disqueuse dans la main droite (vue par tout le monde), arme cachee
-- ---------------------------------------------------------------------------
local cvDisqueuse = CreateClientConVar("conteneur_disqueuse", "0 0 0 0 0 0", true, false,
    "Recalage de la disqueuse dans la main : x y z pitch yaw roll (repere de la main)")
local vDecal, aDecal = Vector(), Angle()
local function LireDecalage()
    local t = string.Explode(" ", string.Trim(cvDisqueuse:GetString()))
    vDecal = Vector(tonumber(t[1]) or 0, tonumber(t[2]) or 0, tonumber(t[3]) or 0)
    aDecal = Angle(tonumber(t[4]) or 0, tonumber(t[5]) or 0, tonumber(t[6]) or 0)
end
LireDecalage()
cvars.AddChangeCallback("conteneur_disqueuse", LireDecalage, "SunsetConteneur")

local tDisqueuses = {}   -- [joueur] = modele client
local tPointCoupe = {}   -- [joueur] = position du point de contact du disque (image courante)
local tArmesCachees = {} -- [arme] = ancien RenderOverride (false si aucun)
local function RienDessiner() end

hook.Add("PostPlayerDraw", "SunsetConteneur:Disqueuse", function(p)
    if next(S.Liste) == nil or not S:QuelquunDecoupe() then return end
    if not S:EstDecoupeur(p) then return end
    local m = tDisqueuses[p]
    if not IsValid(m) then
        m = ClientsideModel(C.ModeleDisqueuse, RENDERGROUP_OPAQUE)
        if not IsValid(m) then return end
        m:SetNoDraw(true)
        tDisqueuses[p] = m
    end
    local iMain = p:LookupBone("ValveBiped.Bip01_R_Hand")
    local mat = iMain and p:GetBoneMatrix(iMain)
    if not mat then return end
    local vPos, aAng = LocalToWorld(vDecal, aDecal, mat:GetTranslation(), mat:GetAngles())
    m:SetPos(vPos)
    m:SetAngles(aAng)
    local iDisque = m.iDisque or m:LookupBone("disque")
    m.iDisque = iDisque
    if iDisque then m:ManipulateBoneAngles(iDisque, Angle((RealTime() * 1500) % 360, 0, 0)) end
    m:SetupBones()
    m:DrawModel()
    local iAtt = m.iCoupe or m:LookupAttachment("coupe")
    m.iCoupe = iAtt
    local att = iAtt and iAtt > 0 and m:GetAttachment(iAtt)
    tPointCoupe[p] = att and att.Pos or nil
end)

local function CacherArme(p, bCacher)
    local w = p:GetActiveWeapon()
    if bCacher and IsValid(w) and tArmesCachees[w] == nil then
        tArmesCachees[w] = w.RenderOverride or false
        w.RenderOverride = RienDessiner
    end
end

-- ---------------------------------------------------------------------------
-- Etincelles, lumiere, sons de la disqueuse
-- ---------------------------------------------------------------------------
local emetteur
local fReliquat = 0
local tSons = {}         -- [conteneur] = { boucle, pDecoupeur, fProchain }

local function Etincelles(ent, vPoint, fNombre)
    if not emetteur then emetteur = ParticleEmitter(vPoint, false) end
    if not emetteur then return end
    emetteur:SetPos(vPoint)
    local vAvant, vDroite, vHaut = ent:GetForward(), ent:GetRight(), ent:GetUp()
    fReliquat = fReliquat + fNombre
    while fReliquat >= 1 do
        fReliquat = fReliquat - 1
        local pr = emetteur:Add(matSpark, vPoint + VectorRand() * 0.4)
        if pr then
            local vDir = vAvant * math.Rand(0.3, 1.1) + vDroite * math.Rand(-0.7, 0.4) - vHaut * math.Rand(0.2, 1.0)
            pr:SetVelocity(vDir * math.Rand(90, 260))
            pr:SetDieTime(math.Rand(0.25, 0.8))
            pr:SetStartAlpha(255)
            pr:SetEndAlpha(0)
            pr:SetStartSize(math.Rand(0.5, 1.1))
            pr:SetEndSize(0)
            pr:SetStartLength(math.Rand(3, 9))
            pr:SetEndLength(0)
            pr:SetGravity(Vector(0, 0, -520))
            pr:SetAirResistance(18)
            pr:SetCollide(true)
            pr:SetBounce(0.35)
            pr:SetColor(255, math.random(150, 215), math.random(60, 110))
        end
    end
end

local function ArreterSon(ent, t)
    if t.boucle then t.boucle:Stop() end
    if IsValid(ent) then
        sound.Play("vehicles/digger_grinder_stop1.wav", ent:LocalToWorld(P.Coupe), 75, 135, 0.7)
    end
    tSons[ent] = nil
end

hook.Add("Think", "SunsetConteneur:Disqueuse", function()
    -- armes cachees : on rend celles dont le porteur ne decoupe plus
    for w, ancien in pairs(tArmesCachees) do
        local o = IsValid(w) and w:GetOwner()
        if not IsValid(w) or not IsValid(o) or not S:EstDecoupeur(o) or o:GetActiveWeapon() ~= w then
            if IsValid(w) then w.RenderOverride = ancien or nil end
            tArmesCachees[w] = nil
        end
    end
    for p, m in pairs(tDisqueuses) do
        if not IsValid(p) or not S:EstDecoupeur(p) then
            if IsValid(m) then m:Remove() end
            tDisqueuses[p], tPointCoupe[p] = nil, nil
        end
    end
    for ent, t in pairs(tSons) do
        if not IsValid(ent) or not IsValid(ent:GetDecoupeur()) or ent:GetDecoupeur() ~= t.p then ArreterSon(ent, t) end
    end
    if next(S.Liste) == nil then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local fNow = CurTime()
    local ft = FrameTime()
    for ent in pairs(S.Liste) do
        local p = IsValid(ent) and ent:GetEtat() == FERME and ent:GetDecoupeur()
        if IsValid(p) then
            CacherArme(p, true)
            local vCoupe = ent:LocalToWorld(P.Coupe)
            local bPres = lp:GetPos():DistToSqr(vCoupe) < 1600 * 1600
            if bPres then
                local vDisque = tPointCoupe[p]
                if vDisque and vDisque:DistToSqr(vCoupe) < 30 * 30 then
                    Etincelles(ent, vDisque, ft * 70)
                end
                Etincelles(ent, vCoupe, ft * 45)
                local d = DynamicLight(ent:EntIndex() + 4096)
                if d then
                    d.pos = vCoupe + ent:GetForward() * 6
                    d.r, d.g, d.b = 255, 150, 60
                    d.brightness = math.Rand(1.2, 2.6)
                    d.decay = 2000
                    d.size = math.Rand(70, 110)
                    d.dietime = fNow + 0.1
                end
            end
            local t = tSons[ent]
            if not t then
                local b = CreateSound(p, "vehicles/digger_grinder_loop1.wav")
                t = { boucle = b, p = p, fProchain = fNow + 0.4 }
                tSons[ent] = t
                if b then
                    b:SetSoundLevel(80)
                    b:PlayEx(0.2, 80)
                    b:ChangeVolume(0.75, 0.4)
                    b:ChangePitch(135, 0.5)
                end
            end
            if bPres and fNow >= t.fProchain then
                t.fProchain = fNow + math.Rand(0.22, 0.55)
                sound.Play("npc/manhack/grind" .. math.random(1, 5) .. ".wav", vCoupe, 74, math.random(122, 145), 0.55)
            end
        end
    end
end)

function S.OnConteneurRetire(ent)
    local t = tSons[ent]
    if t then ArreterSon(ent, t) end
end

-- Le HUD d'armes / viseur disparait pendant la decoupe (vue a la 3e personne)
hook.Add("HUDShouldDraw", "SunsetConteneur:Viseur", function(sNom)
    if sNom ~= "CHudCrosshair" or next(S.Liste) == nil then return end
    local lp = LocalPlayer()
    if IsValid(lp) and S:EstDecoupeur(lp) then return false end
end)
]=])
A("addons/sunseteasy_conteneur/lua/","sunseteasy_conteneur/cl_gain.lua",[=[
--[[
    SunsetEasyRP - Braquage de conteneur
    Client : pop-up du gain (DHTML, theme Sunset F4) + effets natifs

    Demande du user : "un beau HUD en DHTML style pop up, en mode il a gagne ca, wow
    incroyable". Retours en jeu du 25/09/2026 : 5 secondes maximum ; l'ancienne version
    (page plein ecran, canvas de confettis, rayons en CSS) faisait chuter les FPS ; la roue
    des raretes est retiree : on attend que la mallette soit grande ouverte dans le monde
    (Config.DelaiPopup), puis le pop-up s'ouvre directement sur le lot.
      - le panneau DHTML n'a que la taille de la carte : rarete, exclamation, montant qui
        monte, Suncoins pour le legendaire, chance du lot ;
      - les rayons (derriere la carte, HUDPaint) et les confettis / pieces d'or (devant,
        PostRenderVGUI) sont dessines en Lua : quelques dizaines de rectangles par image ;
      - le panneau est retire au bout de Config.DureePopup (5 s), quoi qu'il arrive ; il ne
        prend ni la souris ni le clavier.
    L'argent est deja credite par le serveur : le pop-up n'est qu'un affichage.
]]--

local C = SunsetConteneur.Config
local S = SunsetConteneur
local DUREE = C.DureePopup or 5

local vPopup
local tEffet            -- effets natifs en cours (rayons + confettis)

local function FermerPopup()
    if IsValid(vPopup) then vPopup:Remove() end
    vPopup = nil
end

local function Hex(c)
    return string.format("#%02x%02x%02x", c.r, c.g, c.b)
end

local sHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@600;700;800&display=swap" rel="stylesheet">
<style>
:root{--txt:#eef0ff;--muted:#9aa0c3;--stroke:rgba(255,255,255,.1);--card:rgba(255,255,255,.035);
  --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);--rar:#ffffff}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(100vw / 40)}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent}
#card{position:absolute;inset:0;border-radius:1.4rem;padding:1.3rem 1.8rem;text-align:center;overflow:hidden;
  display:flex;flex-direction:column;justify-content:center;align-items:center;
  background:linear-gradient(160deg,#141a36 0%,#0d1024 60%,#120f22 100%);border:1px solid var(--rar);
  box-shadow:inset 0 0 2.6rem -1.2rem var(--rar);
  opacity:0;transform:scale(.9);transition:opacity .2s ease,transform .32s cubic-bezier(.2,.85,.3,1.2)}
body.on #card{opacity:1;transform:none}
body.fin #card{opacity:0;transform:scale(.96)}
#sur{font-size:.9rem;font-weight:700;letter-spacing:.3em;color:var(--muted);text-transform:uppercase}
#sur b{background:var(--grad);-webkit-background-clip:text;background-clip:text;color:transparent}
#manif{margin-top:.25rem;font-size:.72rem;font-weight:600;letter-spacing:.16em;color:#6e7494}
#badge{margin-top:1.1rem;height:4.8rem;width:27rem;border-radius:1rem;background:var(--card);border:1px solid var(--rar);
  display:flex;align-items:center;justify-content:center}
#rarete{font-size:2.6rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;color:var(--rar)}
body.on #rarete{animation:frappe .5s .12s cubic-bezier(.2,.9,.3,1.4) both}
@keyframes frappe{0%{transform:scale(1.6);opacity:0}100%{transform:scale(1);opacity:1}}
#cri{margin-top:1rem;height:2.9rem;font-size:2.3rem;font-weight:800;opacity:0;transform:translateY(.6rem);transition:opacity .3s .25s,transform .35s .25s}
body.on #cri{opacity:1;transform:none}
body.leg #cri{color:#ffc24b}
#gains{margin-top:.5rem;opacity:0;transition:opacity .3s .35s}
body.on #gains{opacity:1}
.gain{font-size:3rem;font-weight:800;line-height:1.15;background:var(--grad);-webkit-background-clip:text;background-clip:text;color:transparent}
#sc{display:none;align-items:center;justify-content:center;gap:.6rem;font-size:1.8rem;font-weight:800;color:#ffc24b;margin-top:.15rem}
body.leg #sc{display:flex}
#sc svg{width:2.1rem;height:2.1rem}
#chance{margin-top:.8rem;font-size:.85rem;font-weight:600;color:var(--muted);opacity:0;transition:opacity .3s .5s}
body.on #chance{opacity:1}
#chance span{color:var(--rar)}
</style>
</head>
<body>
<div id="card">
  <div id="sur">Braquage de <b>conteneur</b></div>
  <div id="manif">MALLETTE N° 0427-SE · SUNSET EASYRP</div>
  <div id="badge"><span id="rarete"></span></div>
  <div id="cri"></div>
  <div id="gains">
    <div class="gain" id="argent">+ 0</div>
    <div id="sc"><svg viewBox="0 0 64 64"><circle cx="32" cy="32" r="29" fill="#e8a93a"/><circle cx="32" cy="32" r="23" fill="none" stroke="#b27416" stroke-width="3"/>
      <path d="M17 37a15 15 0 0 1 30 0z" fill="#9a6412"/><rect x="15" y="39" width="34" height="3" rx="1.5" fill="#9a6412"/><rect x="19" y="44" width="26" height="3" rx="1.5" fill="#9a6412"/></svg>
      <span id="suncoins">+ 0 Suncoins</span></div>
  </div>
  <div id="chance"></div>
</div>
<script>
var D = __DONNEES__;
var G = D.lot;
document.documentElement.style.setProperty('--rar', G.couleur);
if (G.id === 'legendaire') document.body.classList.add('leg');
function appel(f){ try{ gmod[f](); }catch(e){} }
function grouper(n){ return String(Math.round(n)).replace(/\B(?=(\d{3})+(?!\d))/g, ' '); }
var CRIS = { commun: 'Joli coup !', rare: 'Beau butin !', epique: 'ÉNORME !', legendaire: 'INCROYABLE !!!' };
document.getElementById('rarete').textContent = G.nom;
document.getElementById('cri').textContent = CRIS[G.id] || 'Bravo !';
document.getElementById('chance').innerHTML = 'Lot <span>' + G.nom + '</span> · ' + G.chance + ' de chances';

function compter(el, fin, pre, suf, ms){
  var t0 = null;
  function pas(t){
    if (t0 === null) t0 = t;
    var f = Math.min(1, (t - t0) / ms);
    el.textContent = pre + grouper(fin * (1 - Math.pow(1 - f, 3))) + suf;
    if (f < 1) requestAnimationFrame(pas);
  }
  requestAnimationFrame(pas);
}
function lancer(){
  document.body.classList.add('on');
  appel('ouvert');
  var a = document.getElementById('argent');
  setTimeout(function(){ compter(a, D.argent, '+ ' + D.prefixe, D.suffixe, 800); }, 300);
  setTimeout(function(){ a.textContent = '+ ' + D.argentTexte; }, 1150);
  if (D.suncoins > 0) {
    var s = document.getElementById('suncoins');
    setTimeout(function(){ compter(s, D.suncoins, '+ ', ' Suncoins', 900); }, 450);
    setTimeout(function(){ s.textContent = '+ ' + D.suncoins + ' Suncoins'; }, 1400);
  }
  setTimeout(function(){ document.body.classList.add('fin'); }, D.total - 380);
}
window.addEventListener('load', lancer);
</script>
</body>
</html>]==]

-- ---------------------------------------------------------------------------
-- Effets natifs : rayons derriere la carte, confettis et pieces d'or devant
-- ---------------------------------------------------------------------------
local tDoreS = { Color(255, 224, 138), Color(255, 194, 75), Color(255, 159, 46), Color(255, 246, 214), Color(232, 169, 58) }
local matPiece = Material("sunseteasy_conteneur/piece.png", "smooth mips")
local cOrangeS = { Color(255, 177, 85), Color(255, 122, 72), Color(255, 77, 109), Color(255, 255, 255) }

local function LancerEffets(i, cx, cy, fFin)
    local R = C.Raretes[i]
    if not R then return end
    local X = S.X
    local bLeg = R.id == "legendaire"
    local fNow = RealTime()
    local t = { debut = fNow, fin = fFin, couleur = R.couleur, leg = bLeg, cx = cx, cy = cy, parts = {} }
    local n = ({ 36, 56, 80, 110 })[i] or 40
    for k = 1, n do
        local a = math.Rand(0, math.pi * 2)
        local v = X(math.Rand(260, bLeg and 980 or 820))
        local col = bLeg and tDoreS[k % #tDoreS + 1] or (k % 3 == 0 and R.couleur or cOrangeS[k % #cOrangeS + 1])
        t.parts[#t.parts + 1] = { x = cx, y = cy, vx = math.cos(a) * v, vy = math.sin(a) * v - X(260), r = math.Rand(0, 360),
            vr = math.Rand(-540, 540), w = X(math.Rand(7, 13)), h = X(math.Rand(4, 7)), col = col,
            piece = bLeg and k % 4 == 0, vie = math.Rand(1.6, 2.6), t0 = fNow }
    end
    if bLeg then   -- pluie de pieces d'or depuis le haut de l'ecran
        for k = 1, 34 do
            t.parts[#t.parts + 1] = { x = math.Rand(0, ScrW()), y = -X(20), vx = X(math.Rand(-30, 30)), vy = X(math.Rand(120, 260)),
                r = 0, vr = 0, w = X(math.Rand(10, 15)), h = 0, col = tDoreS[2], piece = true, vie = 3, t0 = fNow + k * 0.045 }
        end
    end
    tEffet = t
end

-- rayons qui tournent derriere la carte (HUDPaint est dessine sous le panneau)
local tRayon = { {}, {}, {} }
hook.Add("HUDPaint", "SunsetConteneur:GainRayons", function()
    local t = tEffet
    if not t then return end
    local fNow = RealTime()
    local a = math.Clamp((fNow - t.debut) / 0.3, 0, 1) * math.Clamp((t.fin - fNow) / 0.4, 0, 1)
    if a <= 0 then return end
    local c = t.couleur
    local fR = S.X(560)
    local n = 14
    draw.NoTexture()
    surface.SetDrawColor(c.r, c.g, c.b, (t.leg and 95 or 65) * a)
    local fRot = fNow * 0.35
    for k = 0, n - 1 do
        local a0 = fRot + k * (math.pi * 2 / n)
        local a1 = a0 + math.pi / n * 0.55
        tRayon[1].x, tRayon[1].y = t.cx, t.cy
        tRayon[2].x, tRayon[2].y = t.cx + math.cos(a0) * fR, t.cy + math.sin(a0) * fR
        tRayon[3].x, tRayon[3].y = t.cx + math.cos(a1) * fR, t.cy + math.sin(a1) * fR
        surface.DrawPoly(tRayon)
    end
end)

-- confettis et pieces par-dessus le pop-up (PostRenderVGUI est dessine apres les panneaux)
hook.Add("PostRenderVGUI", "SunsetConteneur:GainConfettis", function()
    local t = tEffet
    if not t then return end
    local fNow = RealTime()
    if fNow > t.fin + 0.5 then
        tEffet = nil
        return
    end
    local dt = math.min(RealFrameTime(), 0.05)
    local fG, fBas = S.X(1300), ScrH() + 40
    draw.NoTexture()
    for k = #t.parts, 1, -1 do
        local p = t.parts[k]
        if fNow >= p.t0 then
            p.vx = p.vx * (1 - 1.6 * dt)
            p.vy = p.vy + fG * dt * (p.piece and 0.55 or 0.8) - p.vy * 1.2 * dt
            p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
            p.r = p.r + p.vr * dt
            local fAge = fNow - p.t0
            local fA = math.Clamp((p.vie - fAge) / 0.5, 0, 1) * math.Clamp((t.fin - fNow) / 0.35, 0, 1)
            if fA <= 0 or p.y > fBas then
                table.remove(t.parts, k)
            elseif p.piece then
                local fL = math.max(0.12, math.abs(math.cos(fNow * 5 + k)))   -- piece qui tourne sur elle-meme
                surface.SetMaterial(matPiece)
                surface.SetDrawColor(255, 255, 255, 255 * fA)
                surface.DrawTexturedRectRotated(p.x, p.y, p.w * fL, p.w, 0)
                draw.NoTexture()
            else
                surface.SetDrawColor(p.col.r, p.col.g, p.col.b, 255 * fA)
                surface.DrawTexturedRectRotated(p.x, p.y, p.w, p.h, p.r)
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Pop-up en Lua (clients 32 bits, SunsetUI) : même carte, sans DHTML.
-- Unité u = largeur / 40 (le rem de la page HTML).
-- ---------------------------------------------------------------------------
local CRIS = { commun = "Joli coup !", rare = "Beau butin !", epique = "ÉNORME !", legendaire = "INCROYABLE !!!" }
local cManif = Color(110, 116, 148)
local mPiece

local function Grouper(n)
    local s = tostring(math.Round(n))
    return (s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", ""))
end

local function OuvrirPopupLua(G, w, h, x, y, iArgent, iSC, sArgent, sPrefixe, sSuffixe, sChance)
    local SUI = SunsetUI
    local Col = SUI.Col
    local u = w / 40
    local function UF(sGraisse, n) return SUI.Font(sGraisse, n * u / SUI.R(1)) end

    local v = vgui.Create("DPanel")
    v:SetPos(x, y)
    v:SetSize(w, h)
    v:SetMouseInputEnabled(false)
    v:SetKeyboardInputEnabled(false)
    v.fDebut = RealTime()

    local cRar = G.couleur
    local bLeg = G.id == "legendaire"
    local sRarete = SUI.Upper(G.nom or "")
    local sCri = CRIS[G.id] or "Bravo !"
    local fTotal = DUREE - 0.25
    if bLeg and not mPiece then mPiece = Material("sunseteasy_conteneur/piece.png", "smooth mips") end

    function v:Paint(pw, ph)
        local fT = RealTime() - self.fDebut
        local fA = math.Clamp(fT / 0.2, 0, 1)
        if fT > fTotal - 0.38 then fA = math.Clamp((fTotal - fT) / 0.3, 0, 1) end
        if fA <= 0 then return end
        local iA = 255 * fA

        local r = math.Round(1.4 * u)
        draw.RoundedBox(r, 0, 0, pw, ph, SUI.Alpha(cRar, iA))
        SUI.GradientV(r - 1, 1, 1, pw - 2, ph - 2, SUI.Alpha(Col.WinTop, iA), SUI.Alpha(Col.WinBot, iA))
        SUI.Outline(r - 1, 1, 1, pw - 2, ph - 2, SUI.Alpha(cRar, 40 * fA), math.Round(0.5 * u))

        local fSur, fManif = UF("Bold", 0.9), UF("SemiBold", 0.72)
        local fRar, fCri, fGain = UF("Bold", 2.6), UF("Bold", 2.3), UF("Bold", 3)
        local fSC, fChance = UF("Bold", 1.8), UF("SemiBold", 0.85)

        -- Hauteur du bloc pour le centrer verticalement
        local iBlock = draw.GetFontHeight(fSur) + 0.25 * u + draw.GetFontHeight(fManif) + 1.1 * u + 4.8 * u
            + 1 * u + 2.9 * u + 0.5 * u + draw.GetFontHeight(fGain) + (bLeg and (0.15 * u + draw.GetFontHeight(fSC)) or 0)
            + 0.8 * u + draw.GetFontHeight(fChance)
        local cx = pw / 2
        local yy = (ph - iBlock) / 2

        local sA, sB = "BRAQUAGE DE ", "CONTENEUR"
        local wA, wB = SUI.TextSize(sA, fSur), SUI.TextSize(sB, fSur)
        draw.SimpleText(sA, fSur, cx - (wA + wB) / 2, yy, SUI.Alpha(Col.Muted, iA))
        draw.SimpleText(sB, fSur, cx - (wA + wB) / 2 + wA, yy, SUI.Alpha(Col.Acc2, iA))
        yy = yy + draw.GetFontHeight(fSur) + 0.25 * u
        draw.SimpleText("MALLETTE N° 0427-SE · SUNSET EASYRP", fManif, cx, yy, SUI.Alpha(cManif, iA), TEXT_ALIGN_CENTER)
        yy = yy + draw.GetFontHeight(fManif) + 1.1 * u

        -- Badge de rareté (apparition décalée)
        local bw, bh = 27 * u, 4.8 * u
        SUI.BoxStroke(math.Round(u), cx - bw / 2, yy, bw, bh, SUI.Alpha(Col.CardO, iA), SUI.Alpha(cRar, iA))
        local fFrappe = math.Clamp((fT - 0.12) / 0.3, 0, 1)
        draw.SimpleText(sRarete, fRar, cx, yy + bh / 2, SUI.Alpha(cRar, iA * fFrappe), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        yy = yy + bh + 1 * u

        local fCriA = math.Clamp((fT - 0.25) / 0.3, 0, 1)
        draw.SimpleText(sCri, fCri, cx, yy + 2.9 * u / 2 + (1 - fCriA) * 0.6 * u, SUI.Alpha(bLeg and Col.Gold or Col.Txt, iA * fCriA), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        yy = yy + 2.9 * u + 0.5 * u

        -- Montant qui monte (ease-out cubique, 0,8 s après 0,3 s)
        local fGainA = math.Clamp((fT - 0.35) / 0.3, 0, 1)
        local sGain
        if fT >= 1.15 then
            sGain = "+ " .. sArgent
        else
            local f = math.Clamp((fT - 0.3) / 0.8, 0, 1)
            sGain = "+ " .. sPrefixe .. Grouper(iArgent * (1 - (1 - f) ^ 3)) .. sSuffixe
        end
        draw.SimpleText(sGain, fGain, cx, yy, SUI.Alpha(Col.Acc2, iA * fGainA), TEXT_ALIGN_CENTER)
        yy = yy + draw.GetFontHeight(fGain)

        if bLeg then
            yy = yy + 0.15 * u
            local iN = iSC
            if fT < 1.4 then
                local f = math.Clamp((fT - 0.45) / 0.9, 0, 1)
                iN = math.Round(iSC * (1 - (1 - f) ^ 3))
            end
            local sSC = "+ " .. iN .. " Suncoins"
            local iCoin = 2.1 * u
            local wSC = SUI.TextSize(sSC, fSC) + iCoin + 0.6 * u
            local sx = cx - wSC / 2
            if mPiece and not mPiece:IsError() then
                surface.SetMaterial(mPiece)
                surface.SetDrawColor(255, 255, 255, iA * fGainA)
                surface.DrawTexturedRect(sx, yy + (draw.GetFontHeight(fSC) - iCoin) / 2, iCoin, iCoin)
            end
            draw.SimpleText(sSC, fSC, sx + iCoin + 0.6 * u, yy, SUI.Alpha(Col.Gold, iA * fGainA))
            yy = yy + draw.GetFontHeight(fSC)
        end

        yy = yy + 0.8 * u
        local fChA = math.Clamp((fT - 0.5) / 0.3, 0, 1)
        local s1, s2, s3 = "Lot ", G.nom or "", " · " .. sChance .. " de chances"
        local w1, w2, w3 = SUI.TextSize(s1, fChance), SUI.TextSize(s2, fChance), SUI.TextSize(s3, fChance)
        local lx = cx - (w1 + w2 + w3) / 2
        draw.SimpleText(s1, fChance, lx, yy, SUI.Alpha(Col.Muted, iA * fChA))
        draw.SimpleText(s2, fChance, lx + w1, yy, SUI.Alpha(cRar, iA * fChA))
        draw.SimpleText(s3, fChance, lx + w1 + w2, yy, SUI.Alpha(Col.Muted, iA * fChA))
    end

    return v
end

-- ---------------------------------------------------------------------------
-- Pop-up
-- ---------------------------------------------------------------------------
local function OuvrirPopup(i, iArgent, iSC, sArgent)
    local G = S:Rarete(i)
    if not G then return end
    FermerPopup()
    tEffet = nil

    local fTotal = 0
    for _, R in ipairs(C.Raretes) do fTotal = fTotal + R.poids end
    local fPct = G.poids / fTotal * 100
    local sZero = DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(0) or "0 $"
    local iPos = string.find(sZero, "0", 1, true) or 1
    local tDonnees = {
        lot = { id = G.id, nom = G.nom, couleur = Hex(G.couleur),
                chance = (fPct < 1 and string.format("%.1f", fPct) or tostring(math.Round(fPct))):gsub("%.", ",") .. " %" },
        argent = iArgent, argentTexte = sArgent, suncoins = iSC,
        prefixe = string.sub(sZero, 1, iPos - 1), suffixe = string.sub(sZero, iPos + 1),
        total = math.floor(DUREE * 1000) - 250,   -- la page met un instant a charger : le fondu finit avant 5 s
    }
    local sJson = util.TableToJSON(tDonnees) or "{}"
    sJson = string.gsub(sJson, "<", "\\u003c")

    local X = S.X
    local w, h = X(700), X(420)
    local x, y = math.Round(ScrW() / 2 - w / 2), math.Round(ScrH() * 0.43 - h / 2)

    -- Client 32 bits : carte en Lua, effets et son lancés tout de suite
    if SunsetUI and SunsetUI.UseLua() then
        local fFin = RealTime() + DUREE
        local v = OuvrirPopupLua(G, w, h, x, y, iArgent, iSC, sArgent, tDonnees.prefixe, tDonnees.suffixe, tDonnees.lot.chance)
        vPopup = v
        surface.PlaySound("sunseteasy_conteneur/gain_" .. G.id .. ".wav")
        LancerEffets(i, x + w / 2, y + h * 0.45, fFin)
        timer.Simple(DUREE, function() if vPopup == v then FermerPopup() end end)
        return
    end

    local v = vgui.Create("DHTML")
    v:SetPos(x, y)
    v:SetSize(w, h)
    v:SetMouseInputEnabled(false)
    v:SetKeyboardInputEnabled(false)
    v:SetAllowLua(false)
    local fFin = RealTime() + DUREE
    v:AddFunction("gmod", "ouvert", function()
        surface.PlaySound("sunseteasy_conteneur/gain_" .. G.id .. ".wav")
        LancerEffets(i, x + w / 2, y + h * 0.45, fFin)
    end)
    v:SetHTML((string.gsub(sHTML, "__DONNEES__", function() return sJson end)))
    vPopup = v
    -- 5 s maximum, quoi qu'il arrive (page lente, erreur JavaScript...)
    timer.Simple(DUREE, function() if vPopup == v then FermerPopup() end end)
end

-- Le serveur envoie le gain a l'ouverture de la mallette : on laisse le couvercle se lever
-- (grand ouvert a ~1,25 s) avant d'afficher le pop-up
function S.AfficherGain(i, iArgent, iSC, sArgent)
    timer.Simple(C.DelaiPopup or 1.4, function() OuvrirPopup(i, iArgent, iSC, sArgent) end)
end

net.Receive("SunsetConteneur:Gain", function()
    S.AfficherGain(net.ReadUInt(4), net.ReadUInt(32), net.ReadUInt(16), net.ReadString())
end)

-- Apercu du pop-up sans braquer (staff, rien n'est credite) : conteneur_test_gain 1..4
concommand.Add("conteneur_test_gain", function(_, _, args)
    local lp = LocalPlayer()
    if not IsValid(lp) or not S:PeutEditer(lp) then return end
    local i = math.Clamp(tonumber(args[1] or "") or 3, 1, #C.Raretes)
    local R = C.Raretes[i]
    local iArgent = R.argent and math.floor((R.argent[1] + R.argent[2]) / 2 / 500) * 500 or 0
    local sArgent = DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(iArgent) or tostring(iArgent)
    OuvrirPopup(i, iArgent, R.suncoins or 0, sArgent)
end)
]=])
A("addons/sunseteasy_conteneur/lua/","sunseteasy_conteneur/cl_points.lua",[=[
--[[
    SunsetEasyRP - Braquage de conteneur
    Client : points d'apparition dessines tant qu'on tient l'outil
    "Conteneur : points d'apparition" (contour du conteneur, fleche vers les
    portes, numero et nom du lieu). La liste vient du serveur (staff seulement).
]]--

local S = SunsetConteneur
local tPoints = {}
local fDemande = 0

net.Receive("SunsetConteneur:Points", function()
    tPoints = {}
    for i = 1, net.ReadUInt(8) do
        tPoints[i] = { pos = net.ReadVector(), yaw = net.ReadFloat(), nom = net.ReadString() }
    end
end)

local function OutilEnMain()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    local w = lp:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == "gmod_tool" and GetConVarString("gmod_toolmode") == "sunseteasy_conteneur"
end

local cBoite, cAvant = Color(255, 177, 85), Color(255, 77, 109)
hook.Add("PostDrawTranslucentRenderables", "SunsetConteneur:Points", function(bProfondeur, bCiel)
    if bCiel or not OutilEnMain() then return end
    if CurTime() > fDemande then
        fDemande = CurTime() + 20
        net.Start("SunsetConteneur:PointsDemande")
        net.SendToServer()
    end
    for _, q in ipairs(tPoints) do
        local a = Angle(0, q.yaw, 0)
        render.DrawWireframeBox(q.pos, a, S.MINS, S.MAXS, cBoite, true)
        local vAv = q.pos + a:Forward() * 50 + Vector(0, 0, 4)
        render.DrawLine(q.pos + Vector(0, 0, 4), vAv + a:Forward() * 34, cAvant, true)
        render.DrawLine(vAv + a:Forward() * 34, vAv + a:Forward() * 24 + a:Right() * 8, cAvant, true)
        render.DrawLine(vAv + a:Forward() * 34, vAv + a:Forward() * 24 - a:Right() * 8, cAvant, true)
    end
end)

hook.Add("HUDPaint", "SunsetConteneur:PointsTexte", function()
    if #tPoints == 0 or not OutilEnMain() then return end
    local vOeil = EyePos()
    for i, q in ipairs(tPoints) do
        local v = q.pos + Vector(0, 0, 104)
        if v:DistToSqr(vOeil) < 4000 * 4000 then
            local sc = v:ToScreen()
            if sc.visible then
                draw.SimpleTextOutlined("Conteneur n°" .. i, "DermaDefaultBold", sc.x, sc.y, cBoite, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
                if q.nom ~= "" then
                    draw.SimpleTextOutlined(q.nom, "DermaDefault", sc.x, sc.y + 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
                end
            end
        end
    end
end)
]=])

