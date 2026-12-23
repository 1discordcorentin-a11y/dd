-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/42-f4-retouches.lua




















local SANS_BOUCLES = '[style*="kvBeat"]{animation:none!important;opacity:1!important}'
	.. '[style*="kvTurn"]{animation:none!important}'
	.. '[style*="kvShine"]{animation:none!important;opacity:0!important}'

local VIDE = "Aucun élément disponible dans cette section."
local MESSAGE = "Ton métier n'achète rien ici. Choisis-en un dans l'onglet Métiers : "
	.. "chacun débloque ses machines, ses labos et ses outils."




local SCRIPT = [[
(function(){
  if (window.kavenRetouches) return; window.kavenRetouches = true;
  var VIDE = %s, MESSAGE = %s, prevu = false;
  var style = document.createElement('style'); style.id = 'kaven-sans-boucles'; style.textContent = %s;
  document.head.appendChild(style);
  function section(){ var e = document.querySelector('[data-kaven-section]'); return e ? e.getAttribute('data-kaven-section') : ''; }
  function corriger(){
    prevu = false;
    var ici = section() === 'entites';
    var w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT), n;
    while ((n = w.nextNode())) {
      if (ici && n.nodeValue === VIDE) n.nodeValue = MESSAGE;
      else if (!ici && n.nodeValue === MESSAGE) n.nodeValue = VIDE;
    }
  }
  function prevoir(){ if (!prevu) { prevu = true; requestAnimationFrame(corriger); } }
  new MutationObserver(prevoir).observe(document.body, {childList:true, subtree:true, characterData:true, attributes:true, attributeFilter:['data-kaven-section']});
  prevoir();
})();
]]

local function js(texte)
	return util.TableToJSON({ texte }):sub(2, -2)
end



hook.Add("Think", "kaven_f4_retouches", function()
	local F4 = KAVEN.F4
	local cadre = F4 and (F4.CachedPanel or F4.Panel)
	if not IsValid(cadre) or not cadre.BrowserReady or cadre.KavenRetouche then return end
	local html = cadre.HTML
	if not IsValid(html) then return end
	cadre.KavenRetouche = true
	html:QueueJavascript(string.format(SCRIPT, js(VIDE), js(MESSAGE), js(SANS_BOUCLES)))
end)

