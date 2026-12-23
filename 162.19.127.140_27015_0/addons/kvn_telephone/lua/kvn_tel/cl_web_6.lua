-- oink.industries
-- lua source: addons/kvn_telephone/lua/kvn_tel/cl_web_6.lua

KvnTel = KvnTel or {} KvnTel.Web = KvnTel.Web or {} KvnTel.Web[6] = [=[
.cb-pari-ligne { display: flex; align-items: center; justify-content: space-between; gap: 10px; padding: 13px 16px; border-bottom: 1px solid rgba(150, 200, 198, .11); }
.cb-pari-ligne:last-child { border-bottom: 0; }
.cb-pari-corps { display: flex; flex-direction: column; min-width: 0; }
.cb-pari-corps b { font-size: 14.5px; font-weight: 600; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.cb-pari-corps span { font-size: 12.5px; color: #8FA6AB; }
.cb-pari-net { flex-shrink: 0; font-family: 'Titan One', sans-serif; font-size: 18px; white-space: nowrap; color: #8FA6AB; }
.cb-pari-net.vert { color: #9BE15D; }
.cb-pari-net.sombre { color: #5A7278; }
.cb-prevenir { margin-top: 19px; width: 100%; height: 52px; padding: 0 16px; border: 0; border-radius: 18px; background: #0F1F25; color: #EEF5F4; display: flex; align-items: center; justify-content: space-between; font-size: 14.5px; font-weight: 600; text-align: left; }
.cb-interrupteur { position: relative; display: block; width: 51px; height: 31px; border-radius: 16px; background: rgba(120, 170, 172, .22); flex-shrink: 0; transition: background .25s; }
.cb-interrupteur i { position: absolute; top: 2px; left: 2px; width: 27px; height: 27px; border-radius: 14px; background: #fff; box-shadow: 0 2px 5px rgba(0, 0, 0, .25); transition: transform .3s cubic-bezier(.3, 1.4, .4, 1); }
.cb-interrupteur.on { background: var(--accent); }
.cb-interrupteur.on i { transform: translateX(20px); }
.cb-bas { margin: 20px 6px 0; }
.cb-mention { margin: 10px 6px 0; font-size: 11.5px; color: #5A7278; }

#v-presse { background: #0A1F26; color: #F4F7F3; font-family: 'Fredoka', sans-serif; }
.pz-haut { position: absolute; top: 0; left: 0; right: 0; display: flex; align-items: baseline; justify-content: space-between; padding: 62px 20px 14px; }
.pz-titre { font-family: 'Titan One', sans-serif; font-size: 32px; line-height: 1; }
.pz-nb { font-weight: 600; font-size: 14px; color: #7FE8DC; white-space: nowrap; }
.pz-defile {
position: absolute; top: 108px; left: 0; right: 0; bottom: 30px; padding: 4px 16px 24px;
-webkit-mask-image: linear-gradient(to bottom, transparent 0, #000 6px, #000 calc(100% - 20px), transparent 100%);
}
.pz-article { display: flex; flex-direction: column; gap: 7px; width: 100%; box-sizing: border-box; text-align: left; margin: 0; padding: 14px 16px 15px; border-radius: 18px; background: #0F2A33; border: 2px solid rgba(127, 232, 220, .14); box-shadow: 0 4px 0 #06181F; color: #F4F7F3; font-family: 'Fredoka', sans-serif; cursor: pointer; }
.pz-article + .pz-article { margin-top: 12px; }
.pz-article.non-lu { border-color: rgba(34, 201, 190, .55); }
.pz-a-haut { display: flex; align-items: center; gap: 8px; min-width: 0; }
.pz-point { flex: none; width: 9px; height: 9px; border-radius: 50%; background: #22C9BE; }
.pz-a-meta { min-width: 0; font-weight: 500; font-size: 13px; color: #7FE8DC; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.pz-a-titre { font-weight: 700; font-size: 19px; line-height: 1.25; overflow-wrap: anywhere; }
.pz-a-debut { font-weight: 500; font-size: 15px; line-height: 1.4; color: rgba(244, 247, 243, .68); overflow-wrap: anywhere; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
.pz-vide { position: absolute; top: 190px; left: 0; right: 0; padding: 0 28px; text-align: center; font-weight: 500; font-size: 15px; line-height: 1.45; color: rgba(244, 247, 243, .68); }
.pz-vide b { display: block; margin-bottom: 6px; font-weight: 700; font-size: 20px; color: #F4F7F3; }
.pz-retour { position: absolute; top: 58px; left: 16px; z-index: 2; display: inline-flex; align-items: center; gap: 6px; height: 44px; padding: 0 6px; border: 0; background: none; color: #7FE8DC; font-family: 'Fredoka', sans-serif; font-weight: 600; font-size: 17px; }
.pz-retour:active { opacity: .6; }
.pz-fiche {
position: absolute; top: 110px; left: 0; right: 0; bottom: 30px; display: flex; flex-direction: column; gap: 14px; padding: 4px 22px 28px; box-sizing: border-box;
-webkit-mask-image: linear-gradient(to bottom, #000 calc(100% - 24px), transparent 100%);
}
.pz-f-titre { flex: none; font-weight: 700; font-size: 27px; line-height: 1.2; overflow-wrap: anywhere; }
.pz-f-meta { flex: none; font-weight: 500; font-size: 14px; color: #7FE8DC; }
.pz-f-trait { flex: none; height: 2px; border-radius: 1px; background: rgba(127, 232, 220, .16); }
.pz-f-texte { flex: none; font-weight: 500; font-size: 17px; line-height: 1.55; white-space: pre-line; overflow-wrap: anywhere; color: rgba(244, 247, 243, .92); }
.pz-f-cale { flex: 1 0 8px; }
.pz-suppr { flex: none; align-self: flex-start; height: 44px; padding: 0 16px; border-radius: 12px; border: 2px solid rgba(240, 106, 90, .45); background: transparent; color: #F8907F; font-family: 'Fredoka', sans-serif; font-size: 15px; font-weight: 600; cursor: pointer; }
.pz-suppr.confirmer { background: #F06A5A; border-color: #F06A5A; color: #2B0B06; }
.pz-suppr:disabled { opacity: .5; }

.pz-toutlu { flex: none; align-self: center; display: inline-flex; align-items: center; gap: 6px; height: 32px; padding: 0 13px; border-radius: 16px; border: 2px solid rgba(127, 232, 220, .35); background: rgba(127, 232, 220, .08); color: #7FE8DC; font-family: 'Fredoka', sans-serif; font-weight: 600; font-size: 14px; white-space: nowrap; cursor: pointer; }
.pz-a-votes { flex: none; margin-left: auto; display: inline-flex; align-items: center; gap: 4px; font-weight: 600; font-size: 13px; color: rgba(244, 247, 243, .55); }
.pz-a-votes svg { display: block; }
.pz-a-votes .pz-n + svg { margin-left: 7px; }
.pz-votes { flex: none; display: flex; align-items: center; gap: 10px; }
.pz-vote { display: inline-flex; align-items: center; gap: 8px; height: 44px; padding: 0 16px; border-radius: 22px; border: 2px solid rgba(127, 232, 220, .22); background: #0F2A33; box-shadow: 0 3px 0 #06181F; color: #F4F7F3; font-family: 'Fredoka', sans-serif; font-weight: 700; font-size: 16px; cursor: pointer; }
.pz-vote svg { display: block; }
.pz-vote.pour.actif { background: #22C9BE; border-color: #22C9BE; color: #0A1F26; }
.pz-vote.contre.actif { background: #F06A5A; border-color: #F06A5A; color: #2B0B06; }
.pz-vote:disabled { cursor: default; opacity: .6; box-shadow: none; }
.pz-votes-note { font-weight: 500; font-size: 13px; color: rgba(244, 247, 243, .5); }
</style>
</head>
<body>
<svg class="definitions" width="0" height="0" aria-hidden="true" focusable="false">
<defs>
<linearGradient id="g-msg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4DEBD9"/><stop offset="1" stop-color="#0E9E90"/></linearGradient>
<linearGradient id="g-ct" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFE7A6"/><stop offset="1" stop-color="#FFBF45"/></linearGradient>
<linearGradient id="g-plans" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#F2FBF8"/><stop offset="1" stop-color="#D3EEE8"/></linearGradient>
<linearGradient id="g-pr" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FAF5EC"/><stop offset="1" stop-color="#E6DBC7"/></linearGradient>
<linearGradient id="g-rg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#27525E"/><stop offset="1" stop-color="#0C2229"/></linearGradient>
<linearGradient id="g-sys" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#16414A"/><stop offset="1" stop-color="#071116"/></linearGradient>
<linearGradient id="g-blanc" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#DDF6F2"/></linearGradient>
<linearGradient id="g-roue" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#A6F2E9"/><stop offset="1" stop-color="#1DD3C0"/></linearGradient>
<linearGradient id="g-badge" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#76ECDE"/><stop offset="1" stop-color="#26C6B8"/></linearGradient>
<radialGradient id="g-reflet" cx=".3" cy=".08" r=".75"><stop offset="0" stop-color="#fff" stop-opacity=".55"/><stop offset=".55" stop-color="#fff" stop-opacity=".08"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>
<linearGradient id="g-ur" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#6A86F5"/><stop offset="1" stop-color="#2B3FA6"/></linearGradient>
<linearGradient id="g-po" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7DB7FF"/><stop offset="1" stop-color="#3D8BFF"/></linearGradient>
<linearGradient id="g-cp" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFD08A"/><stop offset="1" stop-color="#FFA42E"/></linearGradient>
<linearGradient id="g-ri" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2E4A57"/><stop offset="1" stop-color="#0C1B22"/></linearGradient>
<linearGradient id="g-pz" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFB3A6"/><stop offset="1" stop-color="#E8604E"/></linearGradient>
<linearGradient id="g-tel" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8CEBA6"/><stop offset="1" stop-color="#2FB65A"/></linearGradient>
<filter id="ur-encre" x="-8%" y="-20%" width="116%" height="140%"><feTurbulence type="fractalNoise" baseFrequency="1.1" numOctaves="2" seed="4" result="grain"/><feColorMatrix in="grain" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 -2.4 1.45" result="trous"/><feComposite in="SourceGraphic" in2="trous" operator="in" result="tache"/><feTurbulence type="fractalNoise" baseFrequency="0.04" numOctaves="2" seed="9" result="bord"/><feDisplacementMap in="tache" in2="bord" scale="3" xChannelSelector="R" yChannelSelector="G"/></filter>
</defs>
</svg>
<div id="ecran" data-theme="fond" data-fond="nuit" data-teinte="sarcelle">
<div id="fond" class="fond"></div>
<section id="v-verrou" class="vue">
<div class="verrou-haut">
<div id="cadenas" class="cadenas"><svg width="16" height="21" viewBox="0 0 16 21" aria-hidden="true"><path class="anse" d="M4 9.2V6a4 4 0 0 1 8 0v3.2" stroke="#fff" stroke-width="2.1" fill="none" stroke-linecap="round"/><rect x="1" y="8.6" width="14" height="11.4" rx="3" fill="#fff"/></svg></div>
<div id="verrou-date" class="verrou-date"></div>
<div id="verrou-heure" class="verrou-heure"></div>
</div>
<div id="fond-avant" class="fond-avant"></div>
<div id="verrou-pastilles" class="verrou-pastilles"></div>
<div id="verrou-bas" class="verrou-bas">
<div id="verrou-activites" class="verrou-activites"></div>
<div id="verrou-notifs" class="verrou-notifs"></div>
</div>
<div id="verrou-aide" class="verrou-aide">Touche l'écran pour ouvrir</div>
</section>
<section id="v-accueil" class="vue">
<div class="widgets">
<div id="w-portefeuille" class="widget verre"></div>
<div id="w-plans" class="widget widget-plans appui" data-a="ouvrir" data-v="plans"></div>
<div id="w-messages" class="widget widget-large verre appui" data-a="ouvrir" data-v="messages"></div>
<div id="w-date" class="widget widget-date verre"></div>
<div id="accueil-icones" class="icones"></div>
<div id="accueil-rangee" class="rangee"></div>
</div>
<button id="chercher" class="chercher verre appui" data-a="recherche">
<svg width="13" height="13" viewBox="0 0 12 12" aria-hidden="true"><circle cx="5.2" cy="5.2" r="3.8" stroke="#fff" stroke-width="1.7" fill="none"/><path d="m8 8 2.6 2.6" stroke="#fff" stroke-width="1.7" stroke-linecap="round"/></svg>
<span>Rechercher</span>
</button>
<div id="dock" class="dock verre"></div>
</section>
<section id="v-recherche" class="vue">
<div class="rech-haut">
<label class="rech-champ">
<svg width="16" height="16" viewBox="0 0 12 12" aria-hidden="true"><circle cx="5.2" cy="5.2" r="3.8" stroke="rgba(255,255,255,.75)" stroke-width="1.4" fill="none"/><path d="m8 8 2.6 2.6" stroke="rgba(255,255,255,.75)" stroke-width="1.4" stroke-linecap="round"/></svg>
<input id="rech-saisie" type="text" placeholder="Applis, contacts, lieux" autocomplete="off" spellcheck="false" maxlength="40">
</label>
<button class="rech-annuler" data-a="accueil">Annuler</button>
</div>
<div id="rech-resultats" class="rech-resultats defile"></div>
</section>
<section id="v-plans" class="vue appli">
<div id="carte" class="carte">
<div id="carte-plan" class="carte-plan"></div>
<svg id="carte-trace" class="carte-trace" width="390" height="844" aria-hidden="true"><line id="carte-ligne-fond" class="ligne-fond" x1="0" y1="0" x2="0" y2="0"/><line id="carte-ligne" x1="0" y1="0" x2="0" y2="0"/></svg>
<div id="carte-calque" class="carte-calque"></div>
</div>
<div class="carte-degrade"></div>
<div id="trajet" class="trajet verre-vrai"></div>
<div id="carte-boutons" class="carte-boutons">
<div class="cb-groupe">
<button class="appui" data-a="zoom" data-v="1" aria-label="Zoomer"><svg width="16" height="16" viewBox="0 0 18 18"><path d="M9 3v12M3 9h12" stroke="#EEF5F4" stroke-width="2" stroke-linecap="round"/></svg></button>
<button class="appui" data-a="zoom" data-v="-1" aria-label="Dézoomer"><svg width="16" height="16" viewBox="0 0 18 18"><path d="M3 9h12" stroke="#EEF5F4" stroke-width="2" stroke-linecap="round"/></svg></button>
</div>
<button id="recentrer" class="cb-seul appui" data-a="recentrer" aria-label="Me recentrer"></button>
</div>
<div id="plans-feuille" class="plans-feuille verre-vrai" data-etat="reduit">
<div class="poignee" data-a="plans-poignee"></div>
<div id="pf-liste" class="pf-liste">
<label class="pf-champ">
<svg width="16" height="16" viewBox="0 0 12 12" aria-hidden="true"><circle cx="5.2" cy="5.2" r="3.8" stroke="#8FA6AB" stroke-width="1.5" fill="none"/><path d="m8 8 2.6 2.6" stroke="#8FA6AB" stroke-width="1.5" stroke-linecap="round"/></svg>
<input id="pf-saisie" type="text" placeholder="Où va-t-on ?" autocomplete="off" spellcheck="false" maxlength="40">
</label>
<div id="pf-puces" class="pf-puces"></div>
<div id="pf-lieux" class="pf-lieux defile"></div>
</div>
<div id="pf-fiche" class="pf-fiche"></div>
</div>
</section>
<section id="v-messages" class="vue appli">
<div id="msg-liste" class="page">
<div class="entete-liste">
<button class="rond appui" data-a="msg-nouveau" aria-label="Nouveau message"><svg width="19" height="19" viewBox="0 0 18 18" aria-hidden="true"><path d="M8 3H5a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2v-3" stroke="#EEF5F4" stroke-width="1.8" fill="none" stroke-linecap="round"/><path d="m8 10 .4-2.4 5.8-5.8a1.4 1.4 0 0 1 2 2l-5.8 5.8z" stroke="#EEF5F4" stroke-width="1.6" fill="none" stroke-linejoin="round"/></svg></button>
</div>
<div class="defile page-defile">
<h1 class="grand-titre">Messages</h1>
<label class="champ-recherche">
<svg width="15" height="15" viewBox="0 0 12 12" aria-hidden="true"><circle cx="5.2" cy="5.2" r="3.8" stroke="#8FA6AB" stroke-width="1.5" fill="none"/><path d="m8 8 2.6 2.6" stroke="#8FA6AB" stroke-width="1.5" stroke-linecap="round"/></svg>
<input id="msg-filtre" type="text" placeholder="Rechercher" autocomplete="off" spellcheck="false" maxlength="30">
</label>
<div id="msg-convs" class="convs"></div>
</div>
<div class="onglets verre-vrai"></div>
</div>
<div id="msg-fil" class="page">
<div id="fil-bulles" class="fil-bulles defile"></div>
<div class="fil-fond-haut"></div>
<div id="fil-entete" class="fil-entete"></div>
<div id="fil-suggestions" class="fil-suggestions defile"></div>
<div class="fil-saisie">
<button class="fil-position appui" data-a="partager-position" aria-label="Partager ma position"><svg width="17" height="17" viewBox="0 0 16 16" aria-hidden="true"><path d="M2 8.2 14 2.5 9.3 14.2 7.9 9.1z" fill="#EEF5F4"/></svg></button>
<label class="fil-champ">
<input id="fil-texte" type="text" placeholder="Message" autocomplete="off" spellcheck="false" maxlength="280">
<button id="fil-envoyer" class="fil-envoyer" data-a="envoyer" aria-label="Envoyer"><svg width="14" height="14" viewBox="0 0 14 14" aria-hidden="true"><path d="M7 12V2m0 0L2.8 6.2M7 2l4.2 4.2" stroke="currentColor" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg></button>
</label>
</div>
</div>
</section>
<section id="v-contacts" class="vue appli">
<div id="ct-liste" class="page">
<div class="entete-liste">
<button class="rond appui" data-a="contact-nouveau" aria-label="Ajouter un contact"><svg width="18" height="18" viewBox="0 0 18 18" aria-hidden="true"><path d="M9 3v12M3 9h12" stroke="#EEF5F4" stroke-width="2" stroke-linecap="round"/></svg></button>
</div>
<div id="ct-defile" class="defile page-defile">
<h1 class="grand-titre">Contacts</h1>
<label class="champ-recherche">
<svg width="15" height="15" viewBox="0 0 12 12" aria-hidden="true"><circle cx="5.2" cy="5.2" r="3.8" stroke="#8FA6AB" stroke-width="1.5" fill="none"/><path d="m8 8 2.6 2.6" stroke="#8FA6AB" stroke-width="1.5" stroke-linecap="round"/></svg>
<input id="ct-filtre" type="text" placeholder="Rechercher" autocomplete="off" spellcheck="false" maxlength="30">
</label>
<div id="ct-corps"></div>
</div>
<div id="ct-index" class="ct-index"></div>
<div class="onglets verre-vrai"></div>
</div>
<div id="ct-fiche" class="page"></div>
</section>
<section id="v-pressing" class="vue appli"></section>
<section id="v-urssaf" class="vue appli"></section>
<section id="v-police" class="vue appli"></section>
<section id="v-primes" class="vue appli"></section>
<section id="v-combat" class="vue appli"></section>
<section id="v-presse" class="vue appli"></section>
<section id="v-reglages" class="vue appli"></section>
<section id="v-telephone" class="vue appli"></section>
<div id="appel" class="appel"></div>
<div id="barre-etat" class="barre-etat">
<span id="be-gauche" class="be-gauche"></span>
<div class="be-icones">
<svg width="19" height="12" viewBox="0 0 19 12" aria-hidden="true"><rect x="0" y="8" width="3.4" height="4" rx="1"/><rect x="5.2" y="5.6" width="3.4" height="6.4" rx="1"/><rect x="10.4" y="3" width="3.4" height="9" rx="1"/><rect x="15.6" y="0" width="3.4" height="12" rx="1" fill-opacity=".32"/></svg>
<span class="be-reseau">5G</span>
<svg width="28" height="13" viewBox="0 0 28 13" aria-hidden="true"><rect class="trait" x=".5" y=".5" width="24" height="12" rx="4" fill="none" stroke-opacity=".4"/><rect x="2.2" y="2.2" width="16.6" height="8.6" rx="2.4"/><path d="M26 4.4v4.2c.9-.3 1.5-1.1 1.5-2.1s-.6-1.8-1.5-2.1z" fill-opacity=".4"/></svg>
</div>
</div>
<div id="ile" class="ile"><div id="ile-g" class="ile-g"></div><div id="ile-d" class="ile-d"></div></div>
<div id="ile-bulle" class="ile-bulle"></div>
<div id="banniere" class="banniere verre-vrai"></div>
<div id="feuille" class="feuille">
<div class="feuille-fond" data-a="feuille-fermer"></div>
<div id="feuille-carte" class="feuille-carte"></div>
</div>
<button id="barre-accueil" class="barre-accueil" data-a="accueil" aria-label="Accueil"><span></span></button>
<div id="demarrage" class="demarrage"></div>
<div id="luminosite" class="luminosite"></div>
</div>
<script>
'use strict';
const E = {
moi: { numero: '' },
contacts: [],
conversations: [],
lieux: [],
carte: null,
joueur: { nom: '', argent: 0, banque: null, metier: '', heure: '', date: '' },
gps: null,
pressing: null,
urssaf: null,
police: null,
primes: null,
combat: null,
reglages: { couleur: 'orange', sons: true, luminosite: 1, fond: 'nuit', teinte: 'sarcelle' },
images: { fond: null, carte: null, carteL: 0, carteH: 0 },
notifs: [],
propositions: [],
ouvert: true,
decalage: 0
};
const ECRAN = document.getElementById('ecran');
const NBSP = ' ';
const UNITE_M = 0.01905;
const ENCRE = '#0F2A33';
function $(sel, racine) { return (racine || document).querySelector(sel); }
function $$(sel, racine) { return Array.prototype.slice.call((racine || document).querySelectorAll(sel)); }
function h(t) {
return String(t == null ? '' : t).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
}
function liste(v) {
if (Array.isArray(v)) return v;
if (v && typeof v === 'object') return Object.keys(v).map(k => v[k]);
return [];
}
function action(nom, obj) {
try {
if (window.gmod && typeof gmod.action === 'function') gmod.action(nom, JSON.stringify(obj || {}));
} catch (e) {   }
}
function son(nom) {
if (!E.reglages.sons) return;
try {
if (window.gmod && typeof gmod.son === 'function') gmod.son(nom);
} catch (e) {   }
}
function pad(n) { return (n < 10 ? '0' : '') + n; }
function milliers(n) {
return String(Math.abs(Math.round(Number(n) || 0))).replace(/\B(?=(\d{3})+(?!\d))/g, NBSP);
}
function euros(n) {
return ((Number(n) || 0) < 0 ? '-' : '') + milliers(n) + NBSP + '$';
}
function chiffres(t) { return String(t == null ? '' : t).replace(/\D/g, ''); }
function numeroAffiche(n) {
const d = chiffres(n);
if (d.length !== 10) return String(n || '');
return d.replace(/(\d\d)(?=\d)/g, '$1' + NBSP);
}
function normaliserNumero(t) {
let d = chiffres(t);
if (d.length === 11 && d.indexOf('33') === 0) d = '0' + d.slice(2);
return /^0[67]\d{8}$/.test(d) ? d : null;
}
function maintenant() { return Date.now() / 1000 + E.decalage; }
const JOURS = ['dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi'];
const JOURS_COURTS = ['dim.', 'lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.'];
const MOIS = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];
const MOIS_COURTS = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];
function hm(t) {
const d = new Date(t * 1000);
return pad(d.getHours()) + ':' + pad(d.getMinutes());
}
function memeJour(a, b) {
return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
}
function jourRelatif(t) {
const d = new Date(t * 1000);
const auj = new Date(maintenant() * 1000);
if (memeJour(d, auj)) return 'Aujourd\'hui';
const hier = new Date(auj.getTime() - 86400000);
if (memeJour(d, hier)) return 'Hier';
return JOURS_COURTS[d.getDay()] + ' ' + d.getDate() + ' ' + MOIS_COURTS[d.getMonth()];
}
function heureListe(t) {
const j = jourRelatif(t);
if (j === 'Aujourd\'hui') return hm(t);
return j === 'Hier' ? 'hier' : j;
}
function ilYa(t) {
const s = maintenant() - t;
if (s < 60) return 'maintenant';
if (s < 3600) return 'il y a ' + Math.floor(s / 60) + ' min';
if (s < 6 * 3600) return 'il y a ' + Math.floor(s / 3600) + ' h';
return heureListe(t);
}
function metres(unites) {
const m = Math.max(0, Number(unites) || 0) * UNITE_M;
if (m < 1000) return Math.max(10, Math.round(m / 10) * 10) + NBSP + 'm';
return (m / 1000).toFixed(m < 10000 ? 1 : 0).replace('.', ',') + NBSP + 'km';
}
function distance(ax, ay, bx, by) {
const dx = ax - bx, dy = ay - by;
return Math.sqrt(dx * dx + dy * dy);
}
function position() {
return E.gps && typeof E.gps.x === 'number' ? E.gps : null;
}
function distanceA(x, y) {
const p = position();
return p ? distance(p.x, p.y, x, y) : null;
}
function dateEnMorceaux(t) {
const m = String(t || '').trim().split(/\s+/);
return { jour: m[0] || '', num: m[1] || '', mois: m.slice(2).join(' ') };
}
const DEGRADES = [
['#6FEBDD', '#149E91'], ['#FF9C8C', '#DC5646'], ['#FFDB8C', '#E4A232'], ['#8EC6F7', '#4682D0'],
['#C9A8F5', '#855DD2'], ['#F5A8CF', '#CC5D97'], ['#A2E0AA', '#469E57'], ['#A9C1C7', '#5A727B']
];
function contactDe(numero) {
const d = chiffres(numero);
for (let i = 0; i < E.contacts.length; i++) if (chiffres(E.contacts[i].numero) === d) return E.contacts[i];
return null;
}
function nomDe(numero) {
const c = contactDe(numero);
return c && c.nom ? c.nom : numeroAffiche(numero);
}
function initiales(nom) {
const mots = String(nom || '').replace(/[«»"()]/g, ' ').split(/\s+/).filter(m => /^[A-Za-zÀ-ÿ]/.test(m));
if (!mots.length) return '';
const a = mots[0].charAt(0), b = mots.length > 1 ? mots[mots.length - 1].charAt(0) : '';
return (a + b).toUpperCase();
}
function couleursDe(numero) {
const d = chiffres(numero);
let s = 2166136261;
for (let i = 0; i < d.length; i++) { s ^= d.charCodeAt(i); s = Math.imul(s, 16777619) >>> 0; }
return DEGRADES[(s >>> 3) % DEGRADES.length];
}
function degradeDe(numero) {
const g = couleursDe(numero);
return 'linear-gradient(160deg,' + g[0] + ',' + g[1] + ')';
}
function avatar(numero, taille, classe) {
const c = contactDe(numero);
const ini = c ? initiales(c.nom) : '';
const t = taille || 38;
const style = 'width:' + t + 'px;height:' + t + 'px;border-radius:' + (t / 2) + 'px;font-size:' + Math.round(t * 0.39) + 'px;';
if (!ini) {
return '<div class="avatar inconnu ' + (classe || '') + '" style="' + style + '">' +
'<svg width="' + Math.round(t * 0.62) + '" height="' + Math.round(t * 0.62) + '" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="9" r="4" fill="#E4EEEF"/><path d="M4.5 20c.8-3.8 3.9-6 7.5-6s6.7 2.2 7.5 6z" fill="#E4EEEF"/></svg></div>';
}
return '<div class="avatar ' + (classe || '') + '" style="' + style + 'background:' + degradeDe(numero) + '">' + h(ini) + '</div>';
}
const CATEGORIES = [
{ motif: /police|s[ée]curit|gendarm|pompier|urgence/, couleur: '#5AC8FA', ico: 'bouclier' },
{ motif: /sant|h[ôo]pital|m[ée]dec|clinique|pharma/, couleur: '#F28B82', ico: 'croix' },
{ motif: /public|mairie|admin|poste|gouv|banque/, couleur: '#7FA6F5', ico: 'batiment' },
{ motif: /commerce|magasin|boutique|shop|march/, couleur: '#F2C46B', ico: 'sac' },
{ motif: /loisir|bar|casino|club|sport|parc|restau/, couleur: '#C79BF2', ico: 'etoile' },
{ motif: /travail|emploi|entreprise|usine|bureau/, couleur: '#8FD694', ico: 'mallette' },
{ motif: /transport|gare|garage|parking|auto|station/, couleur: '#AFC3CF', ico: 'voiture' },
{ motif: /logement|appart|maison|h[ôo]tel|r[ée]sidence/, couleur: '#F4A58A', ico: 'maison' }
];
const CATEGORIES_ID = {
securite: { nom: 'Sécurité', couleur: '#5AC8FA', ico: 'bouclier' },
sante: { nom: 'Santé', couleur: '#F28B82', ico: 'croix' },
administration: { nom: 'Services publics', couleur: '#7FA6F5', ico: 'batiment' },
finance: { nom: 'Banques', couleur: '#6FD3B4', ico: 'euro' },
transport: { nom: 'Transports', couleur: '#AFC3CF', ico: 'voiture' },
commerce: { nom: 'Commerces', couleur: '#F2C46B', ico: 'sac' },
loisirs: { nom: 'Loisirs', couleur: '#C79BF2', ico: 'etoile' },
industrie: { nom: 'Travail', couleur: '#8FD694', ico: 'mallette' },
nature: { nom: 'Nature', couleur: '#7CC47F', ico: 'arbre' }
};
function styleCategorie(nom) {
const n = String(nom || '').toLowerCase();
if (CATEGORIES_ID[n]) return CATEGORIES_ID[n];
for (let i = 0; i < CATEGORIES.length; i++) if (CATEGORIES[i].motif.test(n)) return CATEGORIES[i];
return { couleur: '#9BB0BC', ico: 'repere' };
}
function nomCategorie(c) {
const s = CATEGORIES_ID[String(c || '').toLowerCase()];
if (s) return s.nom;
const t = String(c || '');
return t ? t.charAt(0).toUpperCase() + t.slice(1) : 'Lieu';
}
const GLYPHES = {
batiment: '<path d="M2.5 13.5h11M3.5 13.5V6.8L8 4l4.5 2.8v6.7M6.3 13.5v-3.6h3.4v3.6" stroke="#fff" stroke-width="1.5" fill="none" stroke-linejoin="round" stroke-linecap="round"/>',
sac: '<path d="M3.6 5.6h8.8l-.6 8H4.2z" fill="#fff"/><path d="M6 5.6V4.7a2 2 0 0 1 4 0v.9" stroke="#fff" stroke-width="1.4" fill="none"/>',
etoile: '<path d="M8 2.3l1.7 3.6 3.9.5-2.9 2.7.8 3.9L8 11.1l-3.5 1.9.8-3.9-2.9-2.7 3.9-.5z" fill="#fff"/>',
mallette: '<rect x="2.3" y="5.6" width="11.4" height="7.8" rx="1.6" fill="#fff"/><path d="M6 5.6V4.3h4v1.3" stroke="#fff" stroke-width="1.4" fill="none"/>',
croix: '<path d="M6.6 2.8h2.8v3.8h3.8v2.8H9.4v3.8H6.6V9.4H2.8V6.6h3.8z" fill="#fff"/>',
bouclier: '<path d="M8 2.2l4.8 1.9v3.7c0 2.9-2 5-4.8 5.9-2.8-.9-4.8-3-4.8-5.9V4.1z" fill="#fff"/>',
voiture: '<path d="M3 10.2l1.1-3.3A1.6 1.6 0 0 1 5.6 5.8h4.8a1.6 1.6 0 0 1 1.5 1.1l1.1 3.3v2.6h-1.8v-1.3H4.8v1.3H3z" fill="#fff"/>',
maison: '<path d="M2.6 8.1 8 3.3l5.4 4.8M4.2 7v6.2h7.6V7" stroke="#fff" stroke-width="1.5" fill="none" stroke-linejoin="round" stroke-linecap="round"/>',
euro: '<path d="M11.6 4.6A4.2 4.2 0 0 0 5 8a4.2 4.2 0 0 0 6.6 3.4M3.4 7h5.4M3.4 9h5" stroke="#fff" stroke-width="1.5" fill="none" stroke-linecap="round"/>',
arbre: '<path d="M8 2.4c2.3 0 3.9 1.9 3.9 4 0 2.3-1.8 3.9-3.9 3.9S4.1 8.7 4.1 6.4c0-2.1 1.6-4 3.9-4z" fill="#fff"/><path d="M8 9.5v4.2" stroke="#fff" stroke-width="1.6" stroke-linecap="round"/>',
repere: '<circle cx="8" cy="8" r="3.2" fill="#fff"/>'
};
function glyphe(ico, t) {
return '<svg width="' + t + '" height="' + t + '" viewBox="0 0 16 16" aria-hidden="true">' + (GLYPHES[ico] || GLYPHES.repere) + '</svg>';
}
function lieuProche(x, y, max) {
let best = null, bd = max || Infinity;
E.lieux.forEach(l => {
const d = distance(l.x, l.y, x, y);
if (d < bd) { bd = d; best = l; }
});
return best;
}
function pointsEclat(cx, cy, r1, r2, n, rot) {
const p = [];
for (let i = 0; i < n * 2; i++) {
const a = rot + Math.PI * i / n, r = i % 2 ? r2 : r1;
p.push((cx + r * Math.cos(a)).toFixed(2) + ',' + (cy + r * Math.sin(a)).toFixed(2));
}
return p.join(' ');
}
function etoile(cx, cy, r, couleur, trait) {
return '<polygon points="' + pointsEclat(cx, cy, r, r * 0.52, 8, -Math.PI / 2 + 0.2) + '" fill="' + (couleur || '#FFD166') + '" stroke="' + ENCRE + '" stroke-width="' + (trait || 1.6) + '" stroke-linejoin="round"/>';
}
function roue(cx, cy, r1, r2, dents) {
let d = '';
const n = dents * 4;
for (let i = 0; i < n; i++) {
const a = (i / n) * Math.PI * 2 - Math.PI / (dents * 2);
const r = (i % 4 === 0 || i % 4 === 1) ? r1 : r2;
d += (i ? 'L' : 'M') + (cx + r * Math.cos(a)).toFixed(2) + ' ' + (cy + r * Math.sin(a)).toFixed(2);
}
return d + 'Z';
}
function badgeK(t) {
const R = 46.5, c = 50, cy = 48.6, rot = (-9 + 15) * Math.PI / 180;
return '<svg width="' + t + '" height="' + t + '" viewBox="0 0 100 100" aria-hidden="true">' +
'<polygon points="' + pointsEclat(c - .5, cy + 2.6, R, R * .775, 12, rot) + '" fill="#081A1F" opacity=".9"/>' +
'<polygon points="' + pointsEclat(c, cy, R, R * .775, 12, rot) + '" fill="' + ENCRE + '" stroke="' + ENCRE + '" stroke-width="1.5" stroke-linejoin="round"/>' +
'<polygon points="' + pointsEclat(c, cy, R * .905, R * .712, 12, rot) + '" fill="url(#g-badge)"/>' +
'<polygon points="' + pointsEclat(c, cy, R * .6, R * .455, 12, -9 * Math.PI / 180) + '" fill="#B2F4EB"/>' +
'<g transform="rotate(8 48 54)" font-family="Titan One" font-size="58" text-anchor="middle">' +
'<text x="49.4" y="76.5" fill="' + ENCRE + '" stroke="' + ENCRE + '" stroke-width="8" stroke-linejoin="round">K</text>' +
'<text x="48" y="73.5" fill="#F4F7F3" stroke="' + ENCRE + '" stroke-width="7.5" stroke-linejoin="round" paint-order="stroke">K</text></g>' +
etoile(71.4, 25.8, 13.6, '#FFD166', 2.6) + '</svg>';
}
const ICO = {
cintre: (t, c, e) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 26 26" aria-hidden="true"><path d="M13 6.2a2.3 2.3 0 1 1 2.3 2.3c-1.2 0-2.3.8-2.3 2v.8m0 0L3.5 17.6c-.9.6-.5 2 .6 2h17.8c1.1 0 1.5-1.4.6-2z" stroke="' + c + '" stroke-width="' + e + '" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>',
bulle: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 22 22" aria-hidden="true"><path d="M11 3.5c-4.7 0-8.5 3-8.5 6.8 0 2.2 1.3 4.1 3.3 5.4l-.8 3 3.4-1.7c.8.2 1.7.3 2.6.3 4.7 0 8.5-3 8.5-6.9S15.7 3.5 11 3.5z" fill="' + c + '"/></svg>',
bulleVide: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 22 22" aria-hidden="true"><path d="M11 3.5c-4.7 0-8.5 3-8.5 6.8 0 2.2 1.3 4.1 3.3 5.4l-.8 3 3.4-1.7c.8.2 1.7.3 2.6.3 4.7 0 8.5-3 8.5-6.9S15.7 3.5 11 3.5z" fill="none" stroke="' + c + '" stroke-width="1.6"/></svg>',
personne: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="9" r="4" fill="' + c + '"/><path d="M4.5 20c.8-3.8 3.9-6 7.5-6s6.7 2.2 7.5 6z" fill="' + c + '"/></svg>',
personneVide: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8.8" r="3.6" fill="none" stroke="' + c + '" stroke-width="1.6"/><path d="M5 19.6c.9-3.5 3.8-5.4 7-5.4s6.1 1.9 7 5.4z" fill="none" stroke="' + c + '" stroke-width="1.6" stroke-linejoin="round"/></svg>',
fleche: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 16 16" aria-hidden="true"><path d="M2 8.2 14 2.5 9.3 14.2 7.9 9.1z" fill="' + c + '"/></svg>',
flecheVide: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 16 16" aria-hidden="true"><path d="M2.6 8.1 13.3 3 9.2 13.4 8 9z" fill="none" stroke="' + c + '" stroke-width="1.5" stroke-linejoin="round"/></svg>',
portefeuille: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 16 16" aria-hidden="true"><rect x="1.5" y="3.5" width="13" height="10" rx="2.5" stroke="' + (c || '#fff') + '" stroke-width="1.6" fill="none"/><path d="M1.5 6.5h13" stroke="' + (c || '#fff') + '" stroke-width="1.6"/><circle cx="11" cy="10" r="1.2" fill="' + (c || '#fff') + '"/></svg>',
banque: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 16 16" aria-hidden="true"><path d="M2 6.2 8 2.8l6 3.4M3.4 7.4v4.6M6.4 7.4v4.6M9.6 7.4v4.6M12.6 7.4v4.6M2 13.4h12" stroke="' + (c || '#fff') + '" stroke-width="1.5" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>',
chevronG: (c) => '<svg width="12" height="20" viewBox="0 0 12 20" aria-hidden="true"><path d="M10 2 2 10l8 8" stroke="' + c + '" stroke-width="2.4" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>',
chevronD: (c) => '<svg width="7" height="11" viewBox="0 0 7 11" aria-hidden="true"><path d="m1.5 1.5 4 4-4 4" stroke="' + c + '" stroke-width="1.6" fill="none" stroke-linecap="round"/></svg>',
croix: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 14 14" aria-hidden="true"><path d="m3.5 3.5 7 7m0-7-7 7" stroke="' + c + '" stroke-width="2" stroke-linecap="round"/></svg>',
coche: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 12 12" aria-hidden="true"><path d="m2.5 6.2 2.3 2.3 4.7-5" stroke="' + c + '" stroke-width="1.8" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>',
crayon: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 18 18" aria-hidden="true"><path d="m3.5 14.5.6-3.2 7.8-7.8a1.6 1.6 0 0 1 2.3 2.3l-7.8 7.8z" stroke="' + c + '" stroke-width="1.7" fill="none" stroke-linejoin="round"/></svg>',
poubelle: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 18 18" aria-hidden="true"><path d="M3 5h12M7 5V3.5h4V5M4.5 5l.7 9.2c.1.8.7 1.3 1.5 1.3h4.6c.8 0 1.4-.5 1.5-1.3L13.5 5" stroke="' + c + '" stroke-width="1.7" fill="none" stroke-linecap="round" stroke-linejoin="round"/></svg>',
partager: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 18 18" aria-hidden="true"><path d="M9 12V3m0 0L5.5 6.5M9 3l3.5 3.5" stroke="' + c + '" stroke-width="1.9" fill="none" stroke-linecap="round" stroke-linejoin="round"/><path d="M3.5 11v2.5A1.5 1.5 0 0 0 5 15h8a1.5 1.5 0 0 0 1.5-1.5V11" stroke="' + c + '" stroke-width="1.9" fill="none" stroke-linecap="round"/></svg>',
hautParleur: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 18 18" aria-hidden="true"><path d="M3 7h2.6L9.4 4v10L5.6 11H3z" fill="' + c + '"/><path d="M12 6.3a4 4 0 0 1 0 5.4M14 4.4a6.6 6.6 0 0 1 0 9.2" stroke="' + c + '" stroke-width="1.6" fill="none" stroke-linecap="round"/></svg>',
soleil: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 20 20" aria-hidden="true"><circle cx="10" cy="10" r="3.6" fill="' + c + '"/><path d="M10 1.8v2.2M10 16v2.2M1.8 10H4M16 10h2.2M4.2 4.2l1.6 1.6M14.2 14.2l1.6 1.6M4.2 15.8l1.6-1.6M14.2 5.8l1.6-1.6" stroke="' + c + '" stroke-width="1.6" stroke-linecap="round"/></svg>',
info: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 18 18" aria-hidden="true"><circle cx="9" cy="9" r="6.6" stroke="' + c + '" stroke-width="1.6" fill="none"/><path d="M9 8v4.4" stroke="' + c + '" stroke-width="1.8" stroke-linecap="round"/><circle cx="9" cy="5.5" r="1.1" fill="' + c + '"/></svg>',
image: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 18 18" aria-hidden="true"><rect x="2.5" y="3.5" width="13" height="11" rx="2.4" stroke="' + c + '" stroke-width="1.6" fill="none"/><path d="m3.5 13 3.6-3.8 2.6 2.6 1.8-1.8 3 3" stroke="' + c + '" stroke-width="1.6" fill="none" stroke-linejoin="round"/><circle cx="12" cy="6.8" r="1.3" fill="' + c + '"/></svg>',
telephone: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 18 18" aria-hidden="true"><rect x="5" y="1.8" width="8" height="14.4" rx="2.2" stroke="' + c + '" stroke-width="1.6" fill="none"/><path d="M7.6 4h2.8" stroke="' + c + '" stroke-width="1.6" stroke-linecap="round"/></svg>',
pinceau: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 18 18" aria-hidden="true"><path d="M14.6 2.6c-2.4 1.2-5.6 4.4-7 6.6l1.2 1.2c2.2-1.4 5.4-4.6 6.6-7z" fill="' + c + '"/><path d="M6.4 10.4c-1.6.1-2.6 1.1-2.6 2.6 0 .9-.4 1.6-1.3 2 2.6.6 5.3-.2 5.3-2.6z" fill="' + c + '"/></svg>'
};
const DESSINS = {
messages: '<path d="M32 15.5c-11 0-19.6 7-19.6 15.8 0 5.2 3 9.8 7.8 12.7l-1.9 6.6 7.8-3.9c1.9.5 3.8.7 5.9.7 11 0 19.6-7 19.6-16.1S43 15.5 32 15.5z" fill="' + ENCRE + '" opacity=".28" transform="translate(0 3)"/>' +
'<path d="M32 15.5c-11 0-19.6 7-19.6 15.8 0 5.2 3 9.8 7.8 12.7l-1.9 6.6 7.8-3.9c1.9.5 3.8.7 5.9.7 11 0 19.6-7 19.6-16.1S43 15.5 32 15.5z" fill="url(#g-blanc)" stroke="' + ENCRE + '" stroke-width="2.6" stroke-linejoin="round"/>' +
'<circle cx="24.5" cy="31.6" r="2.6" fill="' + ENCRE + '"/><circle cx="32.4" cy="31.6" r="2.6" fill="' + ENCRE + '"/><circle cx="40.3" cy="31.6" r="2.6" fill="' + ENCRE + '"/>' +
etoile(48.6, 16.4, 7.4, '#FFD166', 1.8),
contacts: '<g opacity=".28" transform="translate(0 3)" fill="' + ENCRE + '"><circle cx="32" cy="24.5" r="9"/><path d="M14.5 50.5c1.4-9.4 8.6-14.6 17.5-14.6s16.1 5.2 17.5 14.6z"/></g>' +
'<path d="M14.5 50.5c1.4-9.4 8.6-14.6 17.5-14.6s16.1 5.2 17.5 14.6z" fill="#F06A5A" stroke="' + ENCRE + '" stroke-width="2.6" stroke-linejoin="round"/>' +
'<circle cx="32" cy="24.5" r="9" fill="url(#g-blanc)" stroke="' + ENCRE + '" stroke-width="2.6"/>' +
'<path d="M26.4 42.2c1.6 1.4 3.4 2.1 5.6 2.1s4-.7 5.6-2.1" stroke="' + ENCRE + '" stroke-width="2" fill="none" stroke-linecap="round" opacity=".45"/>',
plans: '<path d="M-2 50 20 38l14 30H-2z" fill="#BCEBD6"/><path d="M44 -2h22v24l-14 5z" fill="#BCEBD6"/>' +
'<path d="M-4 47 68 19" stroke="#fff" stroke-width="9"/><path d="M22 -4 33 68" stroke="#fff" stroke-width="6.5"/><path d="M-4 20 68 30" stroke="#fff" stroke-width="4"/>' +
'<path d="M51 68c-1.6-11-9-14.5-17.6-24" stroke="#1DD3C0" stroke-width="5" fill="none" stroke-linecap="round"/>' +
'<ellipse cx="32.5" cy="41.5" rx="6" ry="2" fill="' + ENCRE + '" opacity=".25"/>' +
'<path d="M32.5 9.5c-6.4 0-11 4.7-11 10.7 0 7.8 11 18.3 11 18.3s11-10.5 11-18.3c0-6-4.6-10.7-11-10.7z" fill="#F06A5A" stroke="' + ENCRE + '" stroke-width="2.5" stroke-linejoin="round"/>' +
'<circle cx="32.5" cy="20.4" r="4" fill="#fff" stroke="' + ENCRE + '" stroke-width="1.6"/>',
pressing: '<g transform="translate(3.6 5.2) scale(2.2)"><path d="M13 6.2a2.3 2.3 0 1 1 2.3 2.3c-1.2 0-2.3.8-2.3 2v.8m0 0L3.5 17.6c-.9.6-.5 2 .6 2h17.8c1.1 0 1.5-1.4.6-2z" stroke="#A8432C" stroke-width="1.3" fill="none" stroke-linecap="round" stroke-linejoin="round"/></g>' +
'<path d="M17 53.5h30" stroke="#A8432C" stroke-width="1.4" stroke-linecap="round" opacity=".5"/>',
reglages: '<path d="' + roue(32, 35, 21, 16.5, 9) + '" fill="' + ENCRE + '" opacity=".35"/>' +
'<path d="' + roue(32, 32, 21, 16.5, 9) + '" fill="url(#g-roue)" stroke="' + ENCRE + '" stroke-width="2.4" stroke-linejoin="round"/>' +
'<circle cx="32" cy="32" r="8.4" fill="' + ENCRE + '"/><circle cx="32" cy="32" r="4.2" fill="#1B4852"/>' +
etoile(49.5, 49.5, 6.2, '#FFD166', 1.6),
urssaf: '<g transform="rotate(-8 30 31)"><rect x="14.5" y="12" width="30" height="39" rx="4.5" fill="' + ENCRE + '" opacity=".28" transform="translate(0 3)"/>' +
'<rect x="14.5" y="12" width="30" height="39" rx="4.5" fill="url(#g-blanc)" stroke="' + ENCRE + '" stroke-width="2.6" stroke-linejoin="round"/>' +
'<path d="M20.5 20.5h13M20.5 26.5h17M20.5 32.5h9" stroke="' + ENCRE + '" stroke-width="2.4" stroke-linecap="round" opacity=".38"/></g>' +
'<circle cx="42" cy="43" r="11.5" fill="' + ENCRE + '" opacity=".28" transform="translate(0 2.5)"/>' +
'<circle cx="42" cy="43" r="11.5" fill="#F06A5A" stroke="' + ENCRE + '" stroke-width="2.5"/>' +
'<path d="M46.4 38.9a5.9 5.9 0 1 0 0 8.2M36.4 41.6h6.6M36.4 44.6h6" stroke="#fff" stroke-width="2.3" fill="none" stroke-linecap="round"/>' +
etoile(48.5, 13.5, 6.8, '#FFD166', 1.8),
police: '<g transform="rotate(-7 32 33)" font-family="Titan One" font-size="35" text-anchor="middle">' +
'<text x="31.5" y="48" fill="' + ENCRE + '" opacity=".28" stroke="' + ENCRE + '" stroke-width="5.2" stroke-linejoin="round">17</text>' +
'<text x="31.5" y="45" fill="url(#g-blanc)" stroke="' + ENCRE + '" stroke-width="5.2" stroke-linejoin="round" paint-order="stroke">17</text></g>' +
etoile(51.5, 13, 6.6, '#FFD166', 1.8),
combat: '<path d="M-2 21.5Q32 25 66 21.5M-2 31.5Q32 35 66 31.5M-2 41.5Q32 45 66 41.5" stroke="#F4F7F3" stroke-opacity=".16" stroke-width="2.2" fill="none"/>' +
'<g transform="rotate(-16 32 32) translate(32 31) scale(1.16) translate(-33 -33)"><g transform="translate(0 2.6)" fill="' + ENCRE + '" opacity=".3"><path d="M20 30C19 18 27 10 37 10C47 10 53 18 52 28C51 36 46 41 40 42L25 42C21 41 20 36 20 30Z"/><path d="M23.5 41H41.5L42.5 50.5Q42.5 53.5 39.5 53.5H26.5Q23.5 53.5 23.5 50.5Z"/></g>' +
'<path d="M23.5 41H41.5L42.5 50.5Q42.5 53.5 39.5 53.5H26.5Q23.5 53.5 23.5 50.5Z" fill="#D9503F" stroke="' + ENCRE + '" stroke-width="2.6" stroke-linejoin="round"/>' +
'<path d="M23.9 45.2H42.2V49H23.9Z" fill="#F4F1E8" stroke="' + ENCRE + '" stroke-width="1.8" stroke-linejoin="round"/>' +
'<path d="M20 30C19 18 27 10 37 10C47 10 53 18 52 28C51 36 46 41 40 42L25 42C21 41 20 36 20 30Z" fill="#F06A5A" stroke="' + ENCRE + '" stroke-width="2.6" stroke-linejoin="round"/>' +
'<path d="M29.5 18.5C35.5 15.5 43.5 17 47.5 23.5" stroke="' + ENCRE + '" stroke-width="2" fill="none" stroke-linecap="round" opacity=".42"/>' +
'<path d="M22.5 26.5C16.5 25.5 13.2 30.5 15.2 35C17.2 39.2 23.5 39.4 27.4 36.2C29.6 34.4 29 30.8 26.4 29.8" fill="#FF8A73" stroke="' + ENCRE + '" stroke-width="2.4" stroke-linejoin="round" stroke-linecap="round"/>' +
'<ellipse cx="36" cy="16.5" rx="6.5" ry="2.6" fill="#fff" opacity=".55" transform="rotate(-12 36 16.5)"/></g>' +
'<polygon points="52.81,6.03 53.42,9.65 57.00,8.85 54.87,11.84 57.97,13.81 54.35,14.42 55.15,18.00 52.16,15.87 50.19,18.97 49.58,15.35 46.00,16.15 48.13,13.16 45.03,11.19 48.65,10.58 47.85,7.00 50.84,9.13" fill="#FFD166" stroke="' + ENCRE + '" stroke-width="1.8" stroke-linejoin="round"/>',
presse: '<g transform="rotate(-8 31 33)"><rect x="11.5" y="15" width="39" height="32" rx="4.5" fill="' + ENCRE + '" opacity=".28" transform="translate(0 3)"/>' +
'<rect x="11.5" y="15" width="39" height="32" rx="4.5" fill="url(#g-blanc)" stroke="' + ENCRE + '" stroke-width="2.6" stroke-linejoin="round"/>' +
'<path d="M17.5 22.5h27" stroke="' + ENCRE + '" stroke-width="3.6" stroke-linecap="round"/>' +
'<rect x="17.5" y="28.5" width="11" height="12" rx="2" fill="#F06A5A" stroke="' + ENCRE + '" stroke-width="2"/>' +
'<path d="M33 30h11.5M33 35h11.5M33 40h7.5" stroke="' + ENCRE + '" stroke-width="2.3" stroke-linecap="round" opacity=".38"/></g>' +
etoile(50.5, 13.5, 6.6, '#FFD166', 1.8),
primes: '<g fill="none" stroke="#2B1600" stroke-width="4.4" stroke-linecap="round" opacity=".22" transform="translate(0 3)"><circle cx="32" cy="32" r="12.1"/><path d="M32 10.9v10.2M32 42.9v10.2M10.9 32h10.2M42.9 32h10.2"/></g>' +
'<g fill="none" stroke="#2B1600" stroke-width="4.4" stroke-linecap="round"><circle cx="32" cy="32" r="12.1"/><path d="M32 10.9v10.2M32 42.9v10.2M10.9 32h10.2M42.9 32h10.2"/></g>' +
'<circle cx="32" cy="32" r="3.7" fill="#2B1600"/>'
};
const APPLIS = {
messages: { nom: 'Messages', fond: 'g-msg' },
contacts: { nom: 'Contacts', fond: 'g-ct' },
plans: { nom: 'Plans', fond: 'g-plans' },
pressing: { nom: 'Pressing', fond: 'g-pr' },
reglages: { nom: 'Réglages', fond: 'g-rg' },
urssaf: { nom: 'URSSAF', fond: 'g-ur' },
police: { nom: 'Police', fond: 'g-po', mots: '17 secours urgence' },
primes: { nom: 'Primes', fond: 'g-cp', mots: 'chasseur avis recherche prime' },
combat: { nom: 'Le Ring', fond: 'g-ri', mots: 'combat ring boxe paris pari', visible: () => !!E.combat && !E.combat.indisponible },
presse: { nom: 'La Presse', fond: 'g-pz', mots: 'journal presse article articles infos nouvelles journaliste' },
systeme: { nom: 'Kaven', fond: 'g-sys' }
};

const COMBINE = 'M6.6 10.8c1.4 2.8 3.8 5.1 6.6 6.6l2.2-2.2c.3-.3.7-.4 1-.2 1.1.4 2.3.6 3.6.6.6 0 1 .4 1 1V20c0 .6-.4 1-1 1C10.6 21 3 13.4 3 4c0-.6.4-1 1-1h3.5c.6 0 1 .4 1 1 0 1.3.2 2.5.6 3.6.1.4 0 .7-.3 1z';
APPLIS.telephone = { nom: 'Téléphone', fond: 'g-tel', mots: 'appel appeler appels numero clavier journal' };
DESSINS.telephone = '<g transform="translate(9 12) scale(1.92)"><path d="' + COMBINE + '" fill="' + ENCRE + '" opacity=".28"/></g>' +
'<g transform="translate(9 9) scale(1.92)"><path d="' + COMBINE + '" fill="url(#g-blanc)" stroke="' + ENCRE + '" stroke-width="1.35" stroke-linejoin="round"/></g>';
ICO.combine = (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 24 24" aria-hidden="true"><path d="' + COMBINE + '" fill="' + c + '"/></svg>';

function badgeAppels() {
try { return Appel.manques(); } catch (e) { return 0; }
}
function primesVisible() { return !!(E.primes && E.primes.visible === true); }
function dessinIcone(app, taille) {
const a = APPLIS[app] ? app : 'systeme';
const interieur = a === 'systeme'
? '<g transform="translate(6 6) scale(.52)">' + badgeK(100).replace(/^<svg[^>]*>/, '').replace(/<\/svg>$/, '') + '</g>'
: DESSINS[a];
return '<svg width="' + taille + '" height="' + taille + '" viewBox="0 0 64 64" aria-hidden="true">' +
'<rect width="64" height="64" fill="url(#' + APPLIS[a].fond + ')"/>' + interieur +
'<rect width="64" height="64" fill="url(#g-reflet)"/>' +
'<rect x=".5" y=".5" width="63" height="63" rx="14" fill="none" stroke="#fff" stroke-opacity=".28"/></svg>';
}
function tuile(app, taille) {
const r = (taille * 0.225).toFixed(1);
return '<div class="tuile" style="width:' + taille + 'px;height:' + taille + 'px;border-radius:' + r + 'px;box-shadow:0 ' + Math.round(taille / 14) + 'px ' + Math.round(taille / 5) + 'px rgba(0,8,12,.3)">' + dessinIcone(app, taille) + '</div>';
}






let clavierActif = false;
let champVoulu = null;
function estChamp(n) { return !!n && (n.tagName === 'INPUT' || n.tagName === 'TEXTAREA'); }
function demanderClavier(champ) {
champVoulu = champ || null;
clavierActif = true;
action('clavier', { actif: true });
}
function rendreClavier() {
if (!clavierActif) return;
clavierActif = false;
champVoulu = null;
action('clavier', { actif: false });
}

function viser(champ) {
if (!champ) return;
demanderClavier(champ);
champ.focus();
}
function champSous(n) {
if (estChamp(n)) return n;

const l = n && n.closest ? n.closest('label') : null;
return l ? (l.control || l.querySelector('input, textarea')) : null;
}
document.addEventListener('mousedown', e => {
const c = champSous(e.target);
if (c) demanderClavier(c);
}, true);
document.addEventListener('focusin', e => {
if (estChamp(e.target)) demanderClavier(e.target);
});
document.addEventListener('focusout', () => {
setTimeout(() => { if (!estChamp(document.activeElement)) rendreClavier(); }, 0);
});


let verifClavier = 0;
new MutationObserver(() => {
if (!clavierActif || verifClavier) return;
verifClavier = setTimeout(() => {
verifClavier = 0;
if (!estChamp(document.activeElement)) rendreClavier();
}, 150);
}).observe(document.body, { childList: true, subtree: true });
const ACTIONS = {};
ECRAN.addEventListener('click', e => {
let n = e.target;
while (n && n !== ECRAN) {
if (n.dataset && n.dataset.a && ACTIONS[n.dataset.a]) {
if (n.disabled) return;
ACTIONS[n.dataset.a](n, e);
return;
}
n = n.parentNode;
}
});




const Appui = {
actif: false,
t: 0,
attente: {},
en() {
if (this.actif && Date.now() - this.t > 1500) this.relacher();
return this.actif;
},
retenir(cle, f) {
if (!this.en()) return false;
this.attente[cle] = f;
return true;
},
relacher() {
this.actif = false;
const a = this.attente;
this.attente = {};
const cles = Object.keys(a);
if (cles.length) setTimeout(() => cles.forEach(k => { try { a[k](); } catch (e) { if (window.console) console.error('Appui ' + k, e); } }), 0);
}
};


ECRAN.addEventListener('mousedown', () => { Appui.actif = true; Appui.t = Date.now(); setTimeout(() => Appui.en(), 1600); }, true);
window.addEventListener('mouseup', () => { if (Appui.actif) Appui.relacher(); }, true);
const Memoire = {
lire(cle) { try { return window.localStorage ? localStorage.getItem('kvn_tel_' + cle) : null; } catch (e) { return null; } },
ecrire(cle, v) { try { if (window.localStorage) localStorage.setItem('kvn_tel_' + cle, String(v)); } catch (e) {   } }
};
const FONDS = [
{ id: 'nuit', nom: 'Nuit sarcelle' },
{ id: 'aube', nom: 'Aube' },
{ id: 'minuit', nom: 'Minuit' }
];
const Verre = {
pret: false,
jeton: 0,
source() {
const bg = getComputedStyle($('#fond')).backgroundImage || '';
const m = bg.match(/url\(["']?(.*?)["']?\)$/);
return m ? m[1] : null;
},
generer() {
const src = this.source();
if (!src) return;
const jeton = ++this.jeton;
const img = new Image();
img.onload = () => {
if (jeton !== this.jeton) return;
try {
const L = 195, H = 422, m = 26;
const sw = img.naturalWidth, sh = img.naturalHeight;
const a = document.createElement('canvas');
a.width = L + 2 * m; a.height = H + 2 * m;
const x = a.getContext('2d');
x.drawImage(img, m, m, L, H);
x.drawImage(img, 0, 0, 2, sh, 0, m, m, H);
x.drawImage(img, sw - 2, 0, 2, sh, m + L, m, m, H);
x.drawImage(img, 0, 0, sw, 2, m, 0, L, m);
x.drawImage(img, 0, sh - 2, sw, 2, m, m + H, L, m);
x.drawImage(img, 0, 0, 2, 2, 0, 0, m, m);
x.drawImage(img, sw - 2, 0, 2, 2, m + L, 0, m, m);
x.drawImage(img, 0, sh - 2, 2, 2, 0, m + H, m, m);
x.drawImage(img, sw - 2, sh - 2, 2, 2, m + L, m + H, m, m);
const c = document.createElement('canvas');
c.width = L; c.height = H;
const y = c.getContext('2d');
y.filter = 'blur(11px) saturate(1.45) brightness(1.04)';
y.drawImage(a, -m, -m);
ECRAN.style.setProperty('--flou', 'url(' + c.toDataURL('image/jpeg', 0.86) + ')');
this.pret = true;
this.aligner();
} catch (e) {   }
};
img.src = src;
},
aligner(racine) {
$$('.verre', racine || ECRAN).forEach(el => {
if (!el.offsetParent) return;
let x = 0, y = 0, n = el;
while (n && n !== ECRAN) {
x += n.offsetLeft; y += n.offsetTop;
n = n.offsetParent;
}
el.style.setProperty('--vx', (-x) + 'px');
el.style.setProperty('--vy', (-y) + 'px');
});
}
};
function poserFond(url) {
E.images.fond = url;
choisirFond('perso');
}
function choisirFond(id) {
const f = $('#fond');
if (id === 'perso' && E.images.fond) {
f.style.backgroundImage = 'url(' + E.images.fond + ')';
f.classList.add('perso');
ECRAN.classList.add('sans-avant');
} else {
if (!FONDS.some(x => x.id === id)) id = 'nuit';
f.style.backgroundImage = '';
f.classList.remove('perso');
ECRAN.classList.remove('sans-avant');
ECRAN.setAttribute('data-fond', id);
}
E.reglages.fond = id;
Verre.generer();
}
function choisirTeinte(id) {
if (!TEINTES_OS.some(t => t.id === id)) id = 'sarcelle';
E.reglages.teinte = id;
ECRAN.setAttribute('data-teinte', id);
}
const TEINTES_OS = [
{ id: 'sarcelle', nom: 'Sarcelle', c1: '#5AE6D8', c2: '#1DD3C0' },
{ id: 'menthe', nom: 'Menthe', c1: '#C2F6F0', c2: '#7FE8DC' },
{ id: 'corail', nom: 'Corail', c1: '#FF9A8C', c2: '#F06A5A' },
{ id: 'jaune', nom: 'Soleil', c1: '#FFE6A8', c2: '#FFD166' }
];
const VUES = {};
let vueActive = null;
let finAnimation = 0;
const animations = [];
function vue(id, def) {
def.id = id;
def.el = document.getElementById('v-' + id);
VUES[id] = def;
return def;
}
function rectDe(el) {
if (!el || !el.offsetParent) return null;
let x = 0, y = 0, n = el;
while (n && n !== ECRAN) {
x += n.offsetLeft; y += n.offsetTop;
n = n.offsetParent;
}
return { x: x, y: y, l: el.offsetWidth, h: el.offsetHeight };
}
function centreDe(el) {
const r = rectDe(el);
return r ? { x: r.x + r.l / 2, y: r.y + r.h / 2 } : null;
}
function origineDe(el, app) {
if (!el) return null;
const t = el.querySelector && el.querySelector('.tuile');
const r = rectDe(t || el);
if (!r) return null;
r.icone = !!t;
r.rayon = t ? r.l * 0.225 : 24;
r.app = app;
return r;
}
function themeActif() {
const v = VUES[vueActive];
if (!v) return 'fond';
return typeof v.theme === 'function' ? v.theme() : (v.theme || 'sombre');
}
function appliquerTheme() {
ECRAN.setAttribute('data-theme', themeActif());
majBarreEtat();
}
function majBarreEtat() {
ECRAN.classList.toggle('vue-verrou', vueActive === 'verrou');
$('#be-gauche').textContent = vueActive === 'verrou' ? 'KAVEN' : (E.joueur.heure || '');
Ile.maj();
}
const origines = {};




function erreurVue(ou, e) { if (window.console) console.error('vue ' + ou, e); }
function aller(id, opts) {
opts = opts || {};
const cible = VUES[id];
if (!cible) return;
if (vueActive === id) {
if (cible.entrer) { try { cible.entrer(opts); } catch (e) { erreurVue('entrer ' + id, e); } }
return;
}
const avant = VUES[vueActive] || null;
vueActive = id;
Feuille.fermer();
if (document.activeElement && document.activeElement.blur) document.activeElement.blur();
if (avant && avant.sortir) { try { avant.sortir(); } catch (e) { erreurVue('sortir ' + avant.id, e); } }
cible.el.classList.add('visible');
if (cible.entrer) { try { cible.entrer(opts); } catch (e) { erreurVue('entrer ' + id, e); } }
try { appliquerTheme(); } catch (e) { erreurVue('theme ' + id, e); }
animer(avant, cible, opts);
action('appli', { id: id });
Verre.aligner(cible.el);
}
function morphe(el, o, sens) {
if (!el.animate || !o) return false;
const s = o.l / 390;
const hv = o.h / s;
const haut = 422 - hv / 2, bas = 844 - 422 - hv / 2;
const rayon = (o.rayon / s).toFixed(1);
const petit = { transform: 'translate(' + o.x.toFixed(1) + 'px,' + (o.y - haut * s).toFixed(1) + 'px) scale(' + s.toFixed(4) + ')', clipPath: 'inset(' + haut.toFixed(1) + 'px 0px ' + bas.toFixed(1) + 'px 0px round ' + rayon + 'px)' };
const grand = { transform: 'translate(0px,0px) scale(1)', clipPath: 'inset(0px 0px 0px 0px round 47px)' };
el.style.transformOrigin = '0 0';
let voile = null;
if (o.icone && o.app) {
voile = document.createElement('div');
voile.className = 'icone-volante';
voile.style.cssText = 'left:0;top:' + (422 - 195) + 'px;width:390px;height:390px';
voile.innerHTML = dessinIcone(o.app, 390);
el.appendChild(voile);
}
const ouvre = sens > 0;
const a = el.animate(ouvre ? [petit, grand] : [grand, petit], {
duration: ouvre ? 520 : 440,
easing: ouvre ? 'cubic-bezier(.2,.92,.2,1)' : 'cubic-bezier(.35,.1,.25,1)',
fill: 'both'
});
const b = voile ? voile.animate(ouvre
? [{ opacity: 1 }, { opacity: 1, offset: .08 }, { opacity: 0, offset: .42 }, { opacity: 0 }]
: [{ opacity: 0 }, { opacity: 0, offset: .45 }, { opacity: 1, offset: .9 }, { opacity: 1 }], { duration: ouvre ? 520 : 440, fill: 'both' }) : null;
animations.push(a);
if (b) animations.push(b);
a.onfinish = () => {
if (!ouvre) el.classList.remove('visible');
a.cancel();
if (b) b.cancel();
if (voile && voile.parentNode) voile.parentNode.removeChild(voile);
el.style.transformOrigin = '';
};
return true;
}
function animer(avant, cible, opts) {
const a = avant ? avant.id : null, b = cible.id;
const els = [];
let duree = 0;
const poser = (v, classe) => { v.el.classList.add(classe); els.push([v.el, classe]); };
clearTimeout(finAnimation);
while (animations.length) { const x = animations.pop(); try { if (x.playState !== 'idle') x.finish(); } catch (e) {   } }
$$('.vue').forEach(v => v.classList.remove('anim-deverrou', 'anim-arrivee', 'anim-recule', 'anim-revient', 'anim-fondu', 'anim-fondu-sort', 'devant'));
if (!a || b === 'verrou') {
duree = 0;
} else if (a === 'verrou') {
poser(avant, 'anim-deverrou'); poser(cible, 'anim-arrivee'); duree = 480;
} else if (b === 'recherche') {
poser(cible, 'anim-fondu'); duree = 240;
} else if (a === 'recherche' && b === 'accueil') {
poser(avant, 'anim-fondu-sort'); duree = 200;
} else if ((a === 'accueil' || a === 'recherche') && cible.appli) {
const o = opts.origine || origines[b] || { x: 195 - 31, y: 760, l: 62, h: 62, rayon: 14, icone: true, app: b };
origines[b] = o;
VUES.accueil.el.style.transformOrigin = (o.x + o.l / 2) + 'px ' + (o.y + o.h / 2) + 'px';
if (!morphe(cible.el, o, 1)) poser(cible, 'anim-fondu');
poser(VUES.accueil, 'anim-recule');
if (a === 'recherche') poser(avant, 'anim-fondu-sort');
duree = 520;
} else if (avant.appli && b === 'accueil') {
const o = origines[a] || { x: 195 - 31, y: 760, l: 62, h: 62, rayon: 14, icone: true, app: a };
VUES.accueil.el.style.transformOrigin = (o.x + o.l / 2) + 'px ' + (o.y + o.h / 2) + 'px';
avant.el.classList.add('devant');
els.push([avant.el, 'devant']);
if (!morphe(avant.el, o, -1)) poser(avant, 'anim-fondu-sort');
poser(cible, 'anim-revient'); duree = 460;
} else {
poser(cible, 'anim-fondu'); poser(cible, 'devant'); duree = 220;
}
const finir = () => {
els.forEach(p => p[0].classList.remove(p[1]));
const garder = {};
garder[vueActive] = true;
if (vueActive === 'recherche') garder.accueil = true;
$$('.vue').forEach(v => {
if (!garder[v.id.slice(2)]) v.classList.remove('visible');
});
VUES.accueil.el.style.transformOrigin = '';
Verre.aligner();
};
if (duree) finAnimation = setTimeout(finir, duree + 30);
else finir();
}
ACTIONS.ouvrir = el => {
son('ouvrir');
aller(el.dataset.v, { origine: origineDe(el, el.dataset.v) });
};
ACTIONS.accueil = () => {
if (vueActive === 'verrou') Verrou.deverrouiller();
else if (vueActive !== 'accueil') aller('accueil');
else action('fermer', {});
};
ACTIONS.recherche = () => aller('recherche');
function changerPage(de, vers, sens) {
vers.parentNode.pageCourante = vers;
if (de === vers) { vers.classList.add('active'); return; }
vers.classList.add('active');
if (!de) return;
if (!sens) { de.classList.remove('active'); return; }
const c = sens > 0 ? ['p-entre', 'p-recule'] : ['p-revient', 'p-sort'];
vers.classList.add(c[0]); de.classList.add(c[1]);
setTimeout(() => {
vers.classList.remove(c[0]);
de.classList.remove(c[1]);
if (de.parentNode.pageCourante !== de) de.classList.remove('active');
Verre.aligner(vers);
}, 430);
}
function ongletsHTML(actif) {
const nl = totalNonLus();
const on = 'var(--accent)', off = '#EEF5F4';
return '<button class="onglet' + (actif === 'contacts' ? ' actif' : '') + '" data-a="onglet" data-v="contacts">' +
(actif === 'contacts' ? ICO.personne(26, on) : ICO.personneVide(26, off)) + 'Contacts' +
(E.propositions.length && actif !== 'contacts' ? '<span class="pastille-nl">' + E.propositions.length + '</span>' : '') + '</button>' +
'<button class="onglet' + (actif === 'messages' ? ' actif' : '') + '" data-a="onglet" data-v="messages">' +
(actif === 'messages' ? ICO.bulle(26, on) : ICO.bulleVide(26, off)) + 'Messages' +
(nl && actif !== 'messages' ? '<span class="pastille-nl">' + (nl > 99 ? '99+' : nl) + '</span>' : '') + '</button>';
}
ACTIONS.onglet = el => aller(el.dataset.v);
const Ile = {
minuteur: 0,
etat: '',
combat: null,
appel: null,
couverture() {
return typeof Pressing !== 'undefined' ? Pressing.couverture() : null;
},
resteCouverture(cv) {
const r = Math.max(0, Math.round(Number(cv.fin) - maintenant()));
return pad(Math.floor(r / 60)) + ':' + pad(r % 60);
},
flecheTrajet(t) {
const d = E.gps && E.gps.dest, p = position();
let rot = 0;
if (d && p) rot = -(Math.atan2(d.y - p.y, d.x - p.x) * 180 / Math.PI - (Number(p.yaw) || 0));
return '<svg width="' + t + '" height="' + t + '" viewBox="0 0 20 20" style="transform:rotate(' + rot.toFixed(0) + 'deg)" aria-hidden="true"><path d="M10 2.5 16 16.5l-6-3.2-6 3.2z" fill="currentColor"/></svg>';
},
maj() {
const ile = $('#ile'), bulle = $('#ile-bulle');
const cv = this.couverture();
const cb = !cv && this.combat ? this.combat() : null;
const dest = E.gps && E.gps.dest;
const verrou = vueActive === 'verrou';
let g = '', d = '', classeD = '', b = '';
const ap = this.appel ? this.appel() : null;
if (ap) {
g = ap.icone;
d = '<span class="compte-appel">' + h(ap.texte) + '</span>';
classeD = ' vert';
} else if (!verrou && cv) {
g = '<span class="ile-rond" style="background:#3A1E17">' + ICO.cintre(16, '#FF8A73', 2) + '</span>';
d = '<span class="compte-couverture">' + this.resteCouverture(cv) + '</span>';
classeD = ' corail';
if (dest) b = '<span class="ile-rond" style="color:var(--accent)">' + this.flecheTrajet(15) + '</span>';
} else if (!verrou && cb) {
g = '<span class="ile-rond" style="background:#3A1E17">' + cb.icone + '</span>';
d = '<span class="compte-combat">' + h(cb.texte) + '</span>';
classeD = ' corail';
if (dest) b = '<span class="ile-rond" style="color:var(--accent)">' + this.flecheTrajet(15) + '</span>';
} else if (!verrou && dest) {
g = '<span class="ile-rond" style="background:var(--accent);color:var(--accent-encre)">' + this.flecheTrajet(13) + '</span>';
const frais = E.gps && E.gps.recu && Date.now() - E.gps.recu < 4000;
const dist = frais ? distanceA(dest.x, dest.y) : null;
d = h(dist != null ? metres(dist) : (dest.nom || 'Trajet'));
}
ile.classList.toggle('active', !!g);
$('#ile-g').innerHTML = g;
const cd = $('#ile-d');
cd.innerHTML = d;
cd.className = 'ile-d' + classeD;
bulle.innerHTML = b;
bulle.classList.toggle('active', !!b);
ECRAN.classList.toggle('ile-deux', !!b);
clearInterval(this.minuteur);
this.minuteur = 0;
if (cv || (cb && !verrou)) this.minuteur = setInterval(() => this.tic(), 1000);
},
tic() {
const cv = this.couverture();
if (!cv && this.combat) {
const cb = this.combat();
const el = $('.compte-combat');
if (!cb || !el) { this.maj(); return; }
if (el.textContent !== cb.texte) el.textContent = cb.texte;
return;
}
if (!cv) { this.maj(); return; }
const t = this.resteCouverture(cv);
$$('.compte-couverture').forEach(el => { el.textContent = t; });
if (Number(cv.fin) - maintenant() < -2) this.maj();
}
};
const Banniere = {
minuteur: 0,
app: null,
montrer(n) {
const b = $('#banniere');
this.app = n.app;
b.innerHTML = tuile(n.app, 40) +
'<div class="bn-corps"><div class="bn-haut"><span class="bn-titre">' + h(n.titre) + '</span><span class="bn-quand">maintenant</span></div>' +
'<div class="bn-texte">' + h(n.texte) + '</div></div>';
b.classList.remove('visible');
void b.offsetWidth;
b.classList.add('visible');
clearTimeout(this.minuteur);
this.minuteur = setTimeout(() => this.cacher(), 4500);
},
cacher() {
clearTimeout(this.minuteur);
$('#banniere').classList.remove('visible');
}
};
$('#banniere').addEventListener('click', () => {
const app = Banniere.app;
Banniere.cacher();
if (VUES[app]) aller(app);
});
const Feuille = {
ouverte: false,
ouvrir(html, opts) {
opts = opts || {};
const c = $('#feuille-carte');
c.innerHTML = html;
c.className = 'feuille-carte' + (opts.clair ? ' clair' : '');
ECRAN.classList.add('feuille-ouverte');
this.ouverte = true;
if (opts.focus) setTimeout(() => { viser($(opts.focus, c)); }, 300);
},
fermer() {
if (!this.ouverte) return;
this.ouverte = false;
ECRAN.classList.remove('feuille-ouverte');
const a = document.activeElement;
if (a && $('#feuille-carte').contains(a)) a.blur();
}
};
ACTIONS['feuille-fermer'] = () => Feuille.fermer();
document.addEventListener('keydown', e => {
if (e.key !== 'Escape') return;
const a = document.activeElement;
if (a && (a.tagName === 'INPUT' || a.tagName === 'TEXTAREA')) {
a.blur();
e.preventDefault();
} else if (Feuille.ouverte) {
Feuille.fermer();
}
});
const Recherche = vue('recherche', {
theme: 'fond',
entrer() {
const i = $('#rech-saisie');
i.value = '';
this.rendre();
setTimeout(() => viser(i), 80);
},
resultats: [],
rendre() {
const q = $('#rech-saisie').value.trim().toLowerCase();
const r = [];
let html = '';
const applis = ['telephone', 'messages', 'contacts', 'plans', 'pressing', 'urssaf', 'police', 'primes', 'combat', 'presse', 'reglages']
.filter(id => (id !== 'primes' || primesVisible()) && (!APPLIS[id].visible || APPLIS[id].visible()))
.filter(id => !q || (APPLIS[id].nom + ' ' + (APPLIS[id].mots || '')).toLowerCase().indexOf(q) >= 0);
if (applis.length) {
html += '<div class="rech-titre">' + (q ? 'Applis' : 'Suggestions') + '</div><div class="rech-applis">' + applis.map(id => {
r.push({ a: 'ouvrir', v: id });
return '<button class="rech-appli icone" data-a="ouvrir" data-v="' + id + '">' + tuile(id, 60) + '<span>' + APPLIS[id].nom + '</span></button>';
}).join('') + '</div>';
}
if (q) {
const qc = chiffres(q);
const cts = E.contacts.filter(c => String(c.nom || '').toLowerCase().indexOf(q) >= 0 || (qc.length >= 2 && chiffres(c.numero).indexOf(qc) >= 0)).slice(0, 6);
if (cts.length) {
html += '<div class="rech-titre">Contacts</div><div class="rech-groupe">' + cts.map(c => {
r.push({ a: 'ouvrir-fil', v: c.numero });
return '<button class="rech-ligne" data-a="ouvrir-fil" data-v="' + h(c.numero) + '">' + avatar(c.numero, 36) +
'<span class="rl-nom">' + h(c.nom) + '</span><span class="rl-info mono">' + numeroAffiche(c.numero) + '</span></button>';
}).join('') + '</div>';
}
const lx = E.lieux.filter(l => String(l.nom || '').toLowerCase().indexOf(q) >= 0)
.map(l => ({ l: l, d: distanceA(l.x, l.y) }))
.sort((a, b) => (a.d == null ? 1e12 : a.d) - (b.d == null ? 1e12 : b.d)).slice(0, 6);
if (lx.length) {
html += '<div class="rech-titre">Lieux</div><div class="rech-groupe">' + lx.map(o => {
const st = styleCategorie(o.l.categorie);
r.push({ a: 'ouvrir-lieu', v: o.l.id });
return '<button class="rech-ligne" data-a="ouvrir-lieu" data-v="' + h(o.l.id) + '"><span class="pastille-cat" style="background:' + st.couleur + '">' + glyphe(st.ico, 16) + '</span>' +
'<span class="rl-nom">' + h(o.l.nom) + '</span><span class="rl-info">' + (o.d != null ? metres(o.d) : h(nomCategorie(o.l.categorie))) + '</span></button>';
}).join('') + '</div>';
}
if (!html) html = '<div class="rech-vide">Rien trouvé pour « ' + h(q) + ' ».</div>';
}
this.resultats = r;
$('#rech-resultats').innerHTML = html;
}
});
$('#rech-saisie').addEventListener('input', () => Recherche.rendre());
$('#rech-saisie').addEventListener('keydown', e => {
if (e.key === 'Enter' && Recherche.resultats.length) {
const p = Recherche.resultats[0];
const faux = document.createElement('span');
faux.dataset.v = p.v;
ACTIONS[p.a](faux);
}
});
const Verrou = vue('verrou', {
theme: 'fond',
entrer() {
$('#cadenas').classList.remove('ouvert');
this.rendre();
},
rendre() {
if (Appui.retenir('verrou', () => this.rendre())) return;   
const j = E.joueur;
$('#verrou-date').textContent = j.date ? j.date.charAt(0).toUpperCase() + j.date.slice(1) : '';
$('#verrou-heure').textContent = j.heure || '';
let p = '<div class="pastille verre">' + ICO.portefeuille(16) + '<span>' + euros(j.argent) + '</span></div>';
if (j.banque != null) p += '<div class="pastille verre">' + ICO.banque(16) + '<span>' + euros(j.banque) + '</span></div>';
$('#verrou-pastilles').innerHTML = p;
$('#verrou-activites').innerHTML = this.activites();
const groupes = [], index = {};
E.notifs.forEach(n => {
if (!(n.app in index)) { index[n.app] = groupes.length; groupes.push([]); }
groupes[index[n.app]].push(n);
});
let html = '';
if (E.notifs.length) {
html += '<div class="vn-compte">' + (E.notifs.length > 1 ? E.notifs.length + ' notifications' : '1 notification') + '</div>';
groupes.slice(0, 3).forEach(g => {
const x = g[0];
const plaques = Math.min(2, g.length - 1);
html += '<div class="vn-groupe" style="padding-bottom:' + (plaques * 8) + 'px" data-app="' + h(x.app) + '">' +
'<div class="vn-carte verre' + (x.neuve ? ' neuve' : '') + '">' + tuile(x.app, 38) +
'<div class="vn-corps"><div class="vn-haut"><span class="vn-titre">' + h(x.titre) + '</span><span class="vn-quand">' + ilYa(x.t) + '</span></div>' +
'<div class="vn-texte">' + h(x.texte) + '</div></div></div>' +
(plaques >= 1 ? '<div class="vn-plaque verre" style="bottom:' + (plaques === 2 ? 8 : 0) + 'px"></div>' : '') +
(plaques >= 2 ? '<div class="vn-plaque p2 verre" style="bottom:0"></div>' : '') + '</div>';
g.forEach(n => { n.neuve = false; });
});
}
$('#verrou-notifs').innerHTML = html;
ECRAN.classList.toggle('avec-notifs', !!(E.notifs.length || $('#verrou-activites').innerHTML));
if (vueActive === 'verrou') Verre.aligner(this.el);
},
activites() {
let html = '';
const cv = Ile.couverture();
if (cv) {
html += '<div class="activite verre"><span class="ac-icone" style="background:#F3EDE2">' + ICO.cintre(26, '#A8432C', 1.6) + '</span>' +
'<div class="ac-corps"><div class="ac-titre">Pressing Delorme</div><div class="ac-nom">Votre retouche</div></div>' +
'<span class="ac-valeur corail compte-couverture">' + Ile.resteCouverture(cv) + '</span></div>';
}
const dest = E.gps && E.gps.dest;
if (dest) {
const d = distanceA(dest.x, dest.y);
const dist = d != null ? d : dest.distance;
html += '<div class="activite verre"><span class="ac-icone" style="background:linear-gradient(180deg,var(--accent-haut),var(--accent));color:var(--accent-encre)">' + Ile.flecheTrajet(20) + '</span>' +
'<div class="ac-corps"><div class="ac-titre">Plans · trajet</div><div class="ac-nom">' + h(dest.nom || 'Destination') + '</div></div>' +
(dist != null ? '<span class="ac-valeur">' + metres(dist) + '</span>' : '') + '</div>';
}
return html;
},
deverrouiller(app) {
if (vueActive !== 'verrou') return;
son('verrou');
$('#cadenas').classList.add('ouvert');
setTimeout(() => {
aller(app && VUES[app] ? app : 'accueil');
setTimeout(() => {
E.notifs = [];
this.rendre();
}, 520);
}, 140);
}
});
Verrou.el.addEventListener('click', e => {
let n = e.target, app = null;
while (n && n !== Verrou.el) {
if (n.dataset && n.dataset.app) { app = n.dataset.app; break; }
n = n.parentNode;
}
Verrou.deverrouiller(app);
});
const Demarrage = {
fait: false,
lancer(duree) {
const d = $('#demarrage');
d.innerHTML = badgeK(118) + '<div class="dm-mot">KAVEN</div>';
d.classList.remove('sort');
d.classList.add('visible');
setTimeout(() => {
d.classList.add('sort');
setTimeout(() => { d.classList.remove('visible', 'sort'); d.innerHTML = ''; }, 460);
}, duree || 1500);
}
};
const RUES_DECOR = '<svg width="160" height="160" viewBox="0 0 160 160" aria-hidden="true"><rect width="160" height="160" fill="#172A2E"/><path d="M-10 118 170 62" stroke="#29403F" stroke-width="16"/><path d="M44 -10 70 170" stroke="#29403F" stroke-width="12"/><path d="M118 -10 104 170" stroke="#233836" stroke-width="9"/><path d="M-10 30 170 44" stroke="#233836" stroke-width="7"/><rect x="80" y="84" width="16" height="22" fill="#1F3436"/><path d="M-10 142 60 170" stroke="#1B4A55" stroke-width="18"/></svg>';
const Accueil = vue('accueil', {
theme: 'fond',
entrer() { this.rendre(); },
rendre() {
this.rendrePortefeuille();
this.rendrePlans();
this.rendreMessages();
this.rendreDate();
this.rendreIcones();
if (vueActive === 'accueil' || vueActive === 'recherche') Verre.aligner(this.el);
},
rendrePortefeuille() {
const j = E.joueur;
$('#w-portefeuille').innerHTML =
'<div class="w-entete"><span class="w-ico" style="background:linear-gradient(180deg,#5AE6D8,#1DD3C0)">' + ICO.portefeuille(14, ENCRE) + '</span>Portefeuille</div>' +
'<span class="w-argent" style="font-size:' + taillePortefeuille(euros(j.argent)) + 'px">' + euros(j.argent) + '</span>' +
(j.banque != null ? '<span class="w-banque">Banque ' + euros(j.banque) + '</span>' : '') +
(j.metier ? '<div class="w-metier"><span class="point"></span><span>' + h(j.metier) + '</span></div>' : '');
},
rendrePlans() {
const p = position();
const dest = E.gps && E.gps.dest;
let fond = RUES_DECOR, traces = '';
if (p) {
let cx = p.x, cy = p.y, z = 160 / 2600;
if (dest) {
cx = (p.x + dest.x) / 2; cy = (p.y + dest.y) / 2;
z = Math.min(z, 104 / Math.max(Math.abs(p.x - dest.x), 1), 60 / Math.max(Math.abs(p.y - dest.y), 1));
}
const oy = 62;
fond = '<div class="mini-carte" style="width:160px;height:160px;' + styleMiniCarte(cx, cy - (80 - oy) / z, z, 160, 160) + '"></div>';
const P = (x, y) => [80 + (x - cx) * z, oy - (y - cy) * z];
const a = P(p.x, p.y);
traces = '<svg width="160" height="160" viewBox="0 0 160 160" class="w-traces" aria-hidden="true">';
if (dest) {
const b = P(dest.x, dest.y);
const ligne = 'M' + a[0].toFixed(1) + ' ' + a[1].toFixed(1) + 'L' + b[0].toFixed(1) + ' ' + b[1].toFixed(1);
traces += '<path d="' + ligne + '" stroke="rgba(7,17,22,.55)" stroke-width="7" stroke-linecap="round" stroke-dasharray="0.1 9"/>' +
'<path d="' + ligne + '" stroke="var(--accent)" stroke-width="4" stroke-linecap="round" stroke-dasharray="0.1 9"/>' +
'<g transform="translate(' + (b[0] - 9).toFixed(1) + ' ' + (b[1] - 24).toFixed(1) + ')"><path d="M9 1C4.4 1 1 4.4 1 8.8 1 14.4 9 23 9 23s8-8.6 8-14.2C17 4.4 13.6 1 9 1z" fill="#F06A5A" stroke="#fff" stroke-width="1.8"/><circle cx="9" cy="8.8" r="2.8" fill="#fff"/></g>';
}
traces += '<circle cx="' + a[0].toFixed(1) + '" cy="' + a[1].toFixed(1) + '" r="12" fill="var(--accent)" opacity=".22"/><circle cx="' + a[0].toFixed(1) + '" cy="' + a[1].toFixed(1) + '" r="7.5" fill="#fff"/><circle cx="' + a[0].toFixed(1) + '" cy="' + a[1].toFixed(1) + '" r="5" fill="var(--accent)"/></svg>';
}
let titre = 'Plans', sous = 'Où va-t-on ?';
if (dest) {
const d = distanceA(dest.x, dest.y);
titre = dest.nom || 'Destination';
const l = E.lieux.filter(x => x.nom === dest.nom)[0];
sous = (d != null || dest.distance != null ? metres(d != null ? d : dest.distance) : 'En route') + (l && l.categorie ? ' · ' + nomCategorie(l.categorie) : '');
} else if (p) {
const l = lieuProche(p.x, p.y, 2500);
if (l) sous = 'Près de ' + l.nom;
}
$('#w-plans').innerHTML = fond + traces +
'<span class="w-plans-ico">' + ICO.fleche(13, '#7FE8DC') + '</span>' +
'<div class="w-plans-legende"><div class="wpl-titre">' + h(titre) + '</div><div class="wpl-sous">' + h(sous) + '</div></div>';
},
rendreMessages() {
const convs = conversationsTriees().slice(0, 2);
const nl = totalNonLus();
let html = '<div class="w-entete"><span class="w-ico" style="background:linear-gradient(180deg,#4DEBD9,#0E9E90)">' + ICO.bulle(14, '#fff') + '</span>Messages' +
(nl ? '<span style="margin-left:auto;font-family:Geist,sans-serif;font-size:12.5px;font-weight:600;color:rgba(255,255,255,.7)">' + nl + ' non lu' + (nl > 1 ? 's' : '') + '</span>' : '') + '</div>';
if (!convs.length) {
html += '<div class="w-vide">Rien pour l\'instant. Tes conversations s\'afficheront ici.</div>';
}
convs.forEach(c => {
const m = dernierMessage(c);
html += '<div class="w-conv">' + (c.non_lus ? '<span class="nl"></span>' : '') + avatar(c.numero, 38) +
'<div class="w-conv-corps"><div class="w-conv-haut"><span>' + h(nomDe(c.numero)) + '</span><span class="w-conv-heure">' + (m ? heureListe(m.t) : '') + '</span></div>' +
'<div class="w-conv-texte">' + h(apercuMessage(m)) + '</div></div></div>';
});
$('#w-messages').innerHTML = html;
},
rendreDate() {
const d = dateEnMorceaux(E.joueur.date);
$('#w-date').innerHTML = '<div class="wd-haut"><div><div class="wd-jour">' + h(d.jour || 'Kaven') + '</div>' +
'<div class="wd-num">' + h(d.num || '·') + '</div></div>' + badgeK(34) + '</div>' +
'<div class="wd-mois"><span>' + h(d.mois ? d.mois.charAt(0).toUpperCase() + d.mois.slice(1) : '') + '</span><span>' + h(E.joueur.heure || '') + '</span></div>';
},
rendreIcones() {
if (Appui.retenir('icones', () => this.rendreIcones())) return;   
const icone = (id, badge) => '<button class="icone" data-a="ouvrir" data-v="' + id + '">' + tuile(id, 62) +
(badge ? '<span class="badge">' + badge + '</span>' : '') + '<span class="icone-nom">' + APPLIS[id].nom + '</span></button>';
$('#accueil-icones').innerHTML = icone('pressing', badgePressing()) + icone('urssaf', badgeUrssaf()) + icone('police') + icone('reglages');
$('#accueil-rangee').innerHTML = RANGEE.filter(a => !APPLIS[a.id].visible || APPLIS[a.id].visible())
.slice(0, 4).map(a => icone(a.id, a.badge ? a.badge() : 0)).join('');
const nl = totalNonLus();
const np = badgePrimes();
const na = badgeAppels();

const td = primesVisible() ? 56 : 62;
$('#dock').innerHTML =
'<button class="icone-dock" data-a="ouvrir" data-v="telephone">' + tuile('telephone', td) + (na ? '<span class="badge">' + (na > 99 ? '99+' : na) + '</span>' : '') + '</button>' +
'<button class="icone-dock" data-a="ouvrir" data-v="messages">' + tuile('messages', td) + (nl ? '<span class="badge">' + (nl > 99 ? '99+' : nl) + '</span>' : '') + '</button>' +
'<button class="icone-dock" data-a="ouvrir" data-v="contacts">' + tuile('contacts', td) + (E.propositions.length ? '<span class="badge">' + E.propositions.length + '</span>' : '') + '</button>' +
'<button class="icone-dock" data-a="ouvrir" data-v="plans">' + tuile('plans', td) + '</button>' +
(primesVisible() ? '<button class="icone-dock" data-a="ouvrir" data-v="primes">' + tuile('primes', td) + (np ? '<span class="badge">' + np + '</span>' : '') + '</button>' : '');
}
});
function badgePrimes() {
const p = E.primes;
if (!p || p.visible !== true) return 0;
return liste(p.contrats).filter(c => c && c.statut === 'ouvert').length;
}
const RANGEE = [
{ id: 'presse', badge: () => badgePresse() },
{ id: 'combat', badge: () => badgeCombat() }
];

function badgePresse() {
try { return Presse.nonLus(); } catch (e) { return 0; }
}
function badgeCombat() {
const d = E.combat;
if (!d || d.indisponible) return 0;
if (d.invitation && typeof d.invitation === 'object' && !d.invitationEchue) return 1;
const c = d.combat;
return c && c.etat === 'paris' && !d.monPari && !d.jeSuisOrga && !d.monCoin ? 1 : 0;
}
function badgePressing() {
const p = E.pressing;
if (!p || !p.faussaire || !p.atelier) return 0;
return liste(p.atelier.commandes).filter(c => c.etat === 'envoyee').length;
}
function badgeUrssaf() {
const u = E.urssaf;
if (!u || u.indisponible) return 0;
const n = liste(u.scelles).length;
return n || (Number(u.reste) > 0 ? 1 : 0);
}
function taillePortefeuille(t) {
return t.length > 12 ? 22 : t.length > 10 ? 25 : t.length > 8 ? 28 : 31;
}
function bornesCarte() {
const c = E.carte;
if (c && c.maxx > c.minx && c.maxy > c.miny) return c;
if (E.lieux.length) {
const b = { minx: Infinity, miny: Infinity, maxx: -Infinity, maxy: -Infinity };
E.lieux.forEach(l => {
b.minx = Math.min(b.minx, l.x); b.maxx = Math.max(b.maxx, l.x);
b.miny = Math.min(b.miny, l.y); b.maxy = Math.max(b.maxy, l.y);
});
b.minx -= 3000; b.miny -= 3000; b.maxx += 3000; b.maxy += 3000;
return b;
}
return { minx: -10000, miny: -10000, maxx: 10000, maxy: 10000 };
}
function styleMiniCarte(cx, cy, z, L, H) {
const b = bornesCarte();
const w = (b.maxx - b.minx) * z, hh = (b.maxy - b.miny) * z;
const x = L / 2 - (cx - b.minx) * z, y = H / 2 - (b.maxy - cy) * z;
if (E.images.carte) {
return 'background-image:var(--img-carte);background-repeat:no-repeat;background-size:' + w.toFixed(1) + 'px ' + hh.toFixed(1) + 'px;background-position:' + x.toFixed(1) + 'px ' + y.toFixed(1) + 'px;';
}
return 'background-position:' + x.toFixed(1) + 'px ' + y.toFixed(1) + 'px;';
}
function poserCarte(url) {
const img = new Image();
img.onload = () => {
E.images.carte = url;
E.images.carteL = img.naturalWidth;
E.images.carteH = img.naturalHeight;
ECRAN.style.setProperty('--img-carte', 'url(' + url + ')');
ECRAN.classList.add('avec-carte');
Plans.preparerPlan();
Accueil.rendrePlans();
if (vueActive === 'messages') Messages.rendreFil();
};
img.src = url;
}
const CONE = '<svg class="moi-cone" width="140" height="140" viewBox="0 0 140 140" aria-hidden="true"><defs><radialGradient id="grad-cone" cx="70" cy="70" r="66" gradientUnits="userSpaceOnUse"><stop offset="0" style="stop-color:var(--accent)" stop-opacity=".6"/><stop offset="1" style="stop-color:var(--accent)" stop-opacity="0"/></radialGradient></defs><path d="M70 70 37 12.8A66 66 0 0 1 103 12.8z" fill="url(#grad-cone)"/></svg>';
const PIN = '<svg width="34" height="44" viewBox="0 0 34 44" aria-hidden="true"><path d="M17 2C8.6 2 2.5 8.3 2.5 16.3 2.5 26.6 17 41 17 41s14.5-14.4 14.5-24.7C31.5 8.3 25.4 2 17 2z" fill="#F06A5A" stroke="#fff" stroke-width="2.4"/><circle cx="17" cy="16.3" r="5.4" fill="#fff"/><polygon points="' + pointsEclat(17, 16.3, 4.2, 2.1, 8, -1.37) + '" fill="#F06A5A"/></svg>';
const Plans = vue('plans', {
appli: true,
theme: 'sombre',
z: null, cx: 0, cy: 0, suivre: true,
aff: null, depart: null, cible: null, t0: 0,
vueDep: null, vueCib: null, tv0: 0,
raf: 0,
filtre: null,
fiche: null,
etat: 'reduit',
reperes: [],
listeMaj: 0,
entrer(opts) {
if (!this.reperes.length && E.lieux.length) this.construireReperes();
this.preparerPlan();
if (this.z == null) this.z = this.zoomDefaut();
if (opts && opts.lieu) this.ouvrirFiche(opts.lieu);
else if (this.etat === 'fiche') this.fermerFiche();
if (this.suivre && this.aff) { this.cx = this.aff.x; this.cy = this.aff.y; }
else if (!this.aff && !opts.lieu) { const b = bornesCarte(); this.cx = (b.minx + b.maxx) / 2; this.cy = (b.miny + b.maxy) / 2; }
this.poserFeuille();
this.rendreListe();
this.rendrePuces();
this.majTrajet();
this.majBoutons();
this.dessiner();
},
sortir() {
if (this.raf) cancelAnimationFrame(this.raf);
this.raf = 0;
$('#pf-saisie').blur();
},
limites() {
const b = bornesCarte();
const W = b.maxx - b.minx, H = b.maxy - b.miny;
return { min: Math.min(390 / W, 700 / H) * 0.9, max: 390 / 650 };
},
zoomDefaut() {
const l = this.limites();
return Math.max(l.min, Math.min(l.max, 390 / 5200));
},
ancre() {
return { x: 195, y: this.etat === 'fiche' ? 300 : (this.etat === 'deploye' ? 160 : 372) };
},
ecranDe(x, y) {
const a = this.ancre();
return [a.x + (x - this.cx) * this.z, a.y - (y - this.cy) * this.z];
},
mondeDe(sx, sy) {
const a = this.ancre();
return [this.cx + (sx - a.x) / this.z, this.cy - (sy - a.y) / this.z];
},
preparerPlan() {
const p = $('#carte-plan');
if (E.images.carte) {
p.style.width = E.images.carteL + 'px';
p.style.height = E.images.carteH + 'px';
} else {
p.style.width = '1000px';
p.style.height = '1000px';
}
},
construireReperes() {
let html = '';
E.lieux.forEach(l => {
const st = styleCategorie(l.categorie);
html += '<div class="repere" data-id="' + h(l.id) + '"><div class="rp-rond" style="background:' + st.couleur + '">' + glyphe(st.ico, 14) + '</div><div class="rp-nom">' + h(l.nom) + '</div></div>';
});
html += '<div id="rp-dest" class="repere-dest">' + PIN + '</div>';
html += '<div id="rp-trace" class="repere-trace" style="display:none"><div class="rt-halo"></div><div class="rt-point"></div><div class="rt-nom">Trace</div></div>';
html += '<div id="rp-moi" class="pos-moi"><div class="moi-pivot">' + CONE + '</div><div class="moi-halo"></div><div class="moi-point"></div></div>';
$('#carte-calque').innerHTML = html;
this.reperes = $$('.repere', $('#carte-calque')).map(el => ({ el: el, lieu: E.lieux.filter(l => String(l.id) === el.dataset.id)[0] }));
},
dessiner() {
const b = bornesCarte();
const z = this.z;
const a = this.ancre();
const tx = a.x + (b.minx - this.cx) * z, ty = a.y - (b.maxy - this.cy) * z;
const L = E.images.carte ? E.images.carteL : 1000, Hh = E.images.carte ? E.images.carteH : 1000;
$('#carte-plan').style.transform = 'translate3d(' + tx.toFixed(2) + 'px,' + ty.toFixed(2) + 'px,0) scale(' + ((b.maxx - b.minx) * z / L).toFixed(5) + ',' + ((b.maxy - b.miny) * z / Hh).toFixed(5) + ')';
const calque = $('#carte-calque');
calque.classList.toggle('noms', z >= 390 / 2600);
const choisi = this.fiche ? String(this.fiche.id) : null;
const d = E.gps && E.gps.dest;
this.reperes.forEach(r => {
if (!r.lieu) return;
const s = this.ecranDe(r.lieu.x, r.lieu.y);
const dehors = s[0] < -60 || s[0] > 450 || s[1] < -40 || s[1] > 884;
const sousDest = d && Math.abs(d.x - r.lieu.x) < 2 && Math.abs(d.y - r.lieu.y) < 2;
r.el.style.visibility = dehors || sousDest ? 'hidden' : '';
if (!dehors) r.el.style.transform = 'translate3d(' + s[0].toFixed(1) + 'px,' + s[1].toFixed(1) + 'px,0)';
r.el.classList.toggle('choisi', choisi === String(r.lieu.id));
});
const moi = $('#rp-moi'), dest = $('#rp-dest'), ligne = $('#carte-ligne'), fondLigne = $('#carte-ligne-fond');
if (moi) {
if (this.aff) {
const s = this.ecranDe(this.aff.x, this.aff.y);
moi.style.display = '';
moi.style.transform = 'translate3d(' + s[0].toFixed(1) + 'px,' + s[1].toFixed(1) + 'px,0)';
moi.firstChild.style.transform = 'rotate(' + (90 - this.aff.yaw).toFixed(1) + 'deg)';
if (d) {
const t = this.ecranDe(d.x, d.y);
[ligne, fondLigne].forEach(l => {
l.setAttribute('x1', s[0].toFixed(1)); l.setAttribute('y1', s[1].toFixed(1));
l.setAttribute('x2', t[0].toFixed(1)); l.setAttribute('y2', t[1].toFixed(1));
});
}
} else moi.style.display = 'none';
}
ligne.style.display = fondLigne.style.display = d && this.aff ? '' : 'none';
if (dest) {
if (d) {
const t = this.ecranDe(d.x, d.y);
dest.style.display = '';
dest.style.transform = 'translate3d(' + t[0].toFixed(1) + 'px,' + t[1].toFixed(1) + 'px,0)';
} else dest.style.display = 'none';
}
this.dessinerTrace();
},
dessinerTrace() {
const el = $('#rp-trace');
if (!el) return;
const tr = this.tr;
if (!tr) { el.style.display = 'none'; return; }
const s = this.ecranDe(tr.x, tr.y);
el.style.display = '';
el.style.transform = 'translate3d(' + s[0].toFixed(1) + 'px,' + s[1].toFixed(1) + 'px,0)';
},
trace(d) {
if (!this.styleTrace) {
this.styleTrace = true;
document.head.insertAdjacentHTML('beforeend', '<style>.repere-trace{position:absolute;left:0;top:0;pointer-events:none;z-index:6}.repere-trace .rt-point{position:absolute;left:-7px;top:-7px;width:14px;height:14px;border-radius:50%;background:#F06A5A;box-shadow:0 0 0 3px #07111B}.repere-trace .rt-halo{position:absolute;left:-22px;top:-22px;width:44px;height:44px;border-radius:50%;background:rgba(240,106,90,.35);animation:rtPouls 1.2s ease-out infinite}.repere-trace .rt-nom{position:absolute;left:13px;top:-30px;padding:3px 9px;border-radius:10px;background:#07111B;color:#FF9F8F;font-size:12px;font-weight:600;white-space:nowrap}@keyframes rtPouls{0%{transform:scale(.4);opacity:1}100%{transform:scale(1.4);opacity:0}}</style>');
}
this.tr = d && d.actif ? { x: Number(d.x), y: Number(d.y) } : null;
if (vueActive === 'plans') this.dessiner();
},
demander() {
if (!this.raf && vueActive === 'plans') this.raf = requestAnimationFrame(t => this.boucle(t));
},
boucle(t) {
this.raf = 0;
if (vueActive !== 'plans') return;
let encore = false;
t = performance.now();
if (this.cible) {
const k = Math.min(1, (t - this.t0) / 260);
const a = this.depart, c = this.cible;
this.aff = { x: a.x + (c.x - a.x) * k, y: a.y + (c.y - a.y) * k, yaw: a.yaw + (c.yaw - a.yaw) * k };
if (k < 1) encore = true;
}
if (this.vueCib) {
const k = Math.min(1, (t - this.tv0) / 380), e = 1 - Math.pow(1 - k, 3);
const a = this.vueDep, c = this.vueCib;
if (this.suivre && this.aff) { c.cx = this.aff.x; c.cy = this.aff.y; }
this.cx = a.cx + (c.cx - a.cx) * e;
this.cy = a.cy + (c.cy - a.cy) * e;
this.z = a.z * Math.pow(c.z / a.z, e);
if (k < 1) encore = true; else this.vueCib = null;
} else if (this.suivre && this.aff) {
this.cx = this.aff.x; this.cy = this.aff.y;
}
this.dessiner();
if (encore) this.demander();
},
animerVue(cx, cy, z) {
this.vueDep = { cx: this.cx, cy: this.cy, z: this.z };
this.vueCib = { cx: cx, cy: cy, z: z };
this.tv0 = performance.now();
this.demander();
},
recevoirGps(g) {
if (typeof g.x !== 'number') return;
const nouv = { x: g.x, y: g.y, yaw: Number(g.yaw) || 0 };
if (!this.aff) {
this.aff = { x: nouv.x, y: nouv.y, yaw: nouv.yaw };
if (this.suivre) { this.cx = nouv.x; this.cy = nouv.y; }
}
while (nouv.yaw - this.aff.yaw > 180) nouv.yaw -= 360;
while (nouv.yaw - this.aff.yaw < -180) nouv.yaw += 360;
this.depart = { x: this.aff.x, y: this.aff.y, yaw: this.aff.yaw };
this.cible = nouv;
this.t0 = performance.now();
if (vueActive === 'plans') {
this.demander();

if (Appui.retenir('plans', () => { if (vueActive === 'plans') { this.majTrajet(); if (this.etat === 'fiche' && this.fiche) this.rendreFiche(); } })) return;
this.majTrajet();
if (this.etat === 'deploye' && Date.now() - this.listeMaj > 2500) this.rendreListe();
if (this.etat === 'fiche' && this.fiche) this.rendreFiche();
}
},
lieux() {
this.construireReperes();
this.rendrePuces();
this.rendreListe();
if (vueActive === 'plans') this.dessiner();
},
majTrajet() {
const d = E.gps && E.gps.dest;
const t = $('#trajet');
ECRAN.classList.toggle('en-trajet', !!d);
Ile.maj();
if (!d) { t.innerHTML = ''; return; }
const p = position();
const dist = p ? distance(p.x, p.y, d.x, d.y) : d.distance;
let rot = 0;
if (p) {
const cap = Math.atan2(d.y - p.y, d.x - p.x) * 180 / Math.PI;
rot = -(cap - (Number(p.yaw) || 0));
}
const html = '<div class="tj-fleche"><svg width="22" height="22" viewBox="0 0 20 20" style="transform:rotate(' + rot.toFixed(0) + 'deg)" aria-hidden="true"><path d="M10 2.5 16 16.5l-6-3.2-6 3.2z" fill="currentColor"/></svg></div>' +
'<div class="tj-corps"><div class="tj-nom">' + h(d.nom || 'Destination') + '</div><div class="tj-info">' + (dist != null ? '<b>' + metres(dist) + '</b> · ' : '') + 'à vol d\'oiseau</div></div>' +
'<button class="tj-arreter" data-a="plans-arreter">Arrêter</button>';
t.innerHTML = html;
},
aller(cible) {
son('clic');
action('gps_destination', cible.id != null ? { id: cible.id } : { x: cible.x, y: cible.y, nom: cible.nom });
E.gps = E.gps || {};
E.gps.dest = { nom: cible.nom, x: cible.x, y: cible.y };
this.majTrajet();
this.dessiner();
},
arreter() {
action('gps_arreter', {});
if (E.gps) E.gps.dest = null;
this.majTrajet();
if (this.etat === 'fiche') this.rendreFiche();
this.dessiner();
},
poserFeuille() {
const f = $('#plans-feuille');
f.setAttribute('data-etat', this.etat);
let y = 550;
if (this.etat === 'deploye') y = 0;
if (this.etat === 'fiche') y = 700 - Math.max(220, $('#pf-fiche').offsetHeight + 6);
f.style.transform = 'translate3d(0,' + y + 'px,0)';
},
changerEtat(etat) {
if (this.etat === etat) return;
const avant = this.ancre();
this.etat = etat;
if (etat !== 'fiche') this.fiche = null;
this.poserFeuille();
const apres = this.ancre();
if (this.suivre) this.dessiner();
else {
const dy = (apres.y - avant.y) / this.z;
this.animerVue(this.cx, this.cy + dy, this.z);
}
},
rendrePuces() {
const cats = [];
E.lieux.forEach(l => { if (l.categorie && cats.indexOf(l.categorie) < 0) cats.push(l.categorie); });
cats.sort((a, b) => nomCategorie(a).localeCompare(nomCategorie(b), 'fr'));
let html = '<button class="puce' + (!this.filtre ? ' active' : '') + '" data-a="plans-filtre" data-v="">Tout</button>';
cats.forEach(c => {
html += '<button class="puce' + (this.filtre === c ? ' active' : '') + '" data-a="plans-filtre" data-v="' + h(c) + '"><span class="puce-point" style="background:' + styleCategorie(c).couleur + '"></span>' + h(nomCategorie(c)) + '</button>';
});
$('#pf-puces').innerHTML = html;
},
rendreListe() {
this.listeMaj = Date.now();
const q = $('#pf-saisie').value.trim().toLowerCase();
let items = E.lieux.map(l => ({ l: l, d: distanceA(l.x, l.y) }));
if (this.filtre) items = items.filter(o => o.l.categorie === this.filtre);
if (q) items = items.filter(o => String(o.l.nom || '').toLowerCase().indexOf(q) >= 0 || nomCategorie(o.l.categorie).toLowerCase().indexOf(q) >= 0);
items.sort((a, b) => (a.d == null ? 1e12 : a.d) - (b.d == null ? 1e12 : b.d) || String(a.l.nom).localeCompare(String(b.l.nom), 'fr'));
items = items.slice(0, 100);
const ligne = o => {
const st = styleCategorie(o.l.categorie);
return '<button class="pf-lieu" data-a="plans-lieu" data-v="' + h(o.l.id) + '"><span class="pastille-cat" style="background:' + st.couleur + '">' + glyphe(st.ico, 16) + '</span>' +
'<span class="pfl-corps"><span class="pfl-nom">' + h(o.l.nom) + '</span><span class="pfl-info">' + h(nomCategorie(o.l.categorie)) + (o.d != null ? ' · ' + metres(o.d) : '') + '</span></span></button>';
};
let html = '';
if (!E.lieux.length) html = '<div class="pf-vide">Aucun lieu n\'est encore enregistré sur cette carte.</div>';
else if (!items.length) html = '<div class="pf-vide">Rien trouvé.</div>';
else if (!q && !this.filtre) {
const groupes = [], index = {};
items.forEach(o => {
const c = nomCategorie(o.l.categorie);
if (!(c in index)) { index[c] = groupes.length; groupes.push({ nom: c, items: [] }); }
groupes[index[c]].items.push(o);
});
groupes.forEach(g => {
html += '<div class="pf-section">' + h(g.nom) + '</div><div class="pf-groupe">' + g.items.map(ligne).join('') + '</div>';
});
} else {
html = '<div class="pf-groupe">' + items.map(ligne).join('') + '</div>';
}
$('#pf-lieux').innerHTML = html;
},
ouvrirFiche(lieu) {
if (!lieu) return;
this.fiche = lieu;
this.suivre = false;
this.majBoutons();
$('#pf-saisie').blur();
this.rendreFiche();
const avantEtat = this.etat;
this.etat = 'fiche';
this.poserFeuille();
const z = Math.max(this.z, 390 / 3000);
this.animerVue(lieu.x, lieu.y, avantEtat === 'fiche' ? this.z : z);
},
rendreFiche() {
const l = this.fiche;
if (!l) return;
const st = styleCategorie(l.categorie);
const d = distanceA(l.x, l.y);
const dest = E.gps && E.gps.dest;
const enCours = dest && dest.nom === l.nom && Math.abs(dest.x - l.x) < 1 && Math.abs(dest.y - l.y) < 1;
$('#pf-fiche').innerHTML =
'<div class="pff-haut"><span class="pastille-cat grande" style="background:' + st.couleur + '">' + glyphe(st.ico, 22) + '</span>' +
'<button class="pff-fermer appui" data-a="plans-fiche-fermer" aria-label="Fermer">' + ICO.croix(14, '#C4D6D8') + '</button></div>' +
'<div class="pff-nom">' + h(l.nom) + '</div>' +
'<div class="pff-info">' + h(nomCategorie(l.categorie)) + (d != null ? ' · ' + metres(d) + ' d\'ici' : '') + '</div>' +
(enCours
? '<button class="bouton-secondaire" data-a="plans-arreter">Arrêter le trajet</button>'
: '<button class="bouton-principal" data-a="plans-aller">' + ICO.fleche(17, 'currentColor') + 'Y aller</button>');
},
fermerFiche() {
this.fiche = null;
this.changerEtat('reduit');
this.dessiner();
},
majBoutons() {
$('#recentrer').innerHTML = this.suivre ? ICO.fleche(18, 'var(--accent)') : ICO.flecheVide(18, '#EEF5F4');
$('#recentrer').classList.toggle('actif', this.suivre);
},
zoomer(f, sx, sy, anime) {
const l = this.limites();
const z1 = Math.max(l.min, Math.min(l.max, this.z * f));
let cx = this.cx, cy = this.cy;
if (!this.suivre && sx != null) {
const w = this.mondeDe(sx, sy);
const a = this.ancre();
cx = w[0] - (sx - a.x) / z1;
cy = w[1] + (sy - a.y) / z1;
}
if (anime) this.animerVue(cx, cy, z1);
else {
this.vueCib = null;
this.cx = cx; this.cy = cy; this.z = z1;
this.dessiner();
}
}
});
ACTIONS.zoom = el => Plans.zoomer(el.dataset.v === '1' ? 1.8 : 1 / 1.8, null, null, true);
ACTIONS.recentrer = () => {
Plans.suivre = true;
Plans.majBoutons();
if (Plans.etat === 'fiche') Plans.fermerFiche();
if (Plans.aff) Plans.animerVue(Plans.aff.x, Plans.aff.y, Plans.z);
};
ACTIONS['plans-arreter'] = () => Plans.arreter();
ACTIONS['plans-aller'] = () => { if (Plans.fiche) Plans.aller(Plans.fiche); };
ACTIONS['plans-lieu'] = el => Plans.ouvrirFiche(E.lieux.filter(l => String(l.id) === el.dataset.v)[0]);
ACTIONS['plans-fiche-fermer'] = () => Plans.fermerFiche();
ACTIONS['plans-filtre'] = el => {
Plans.filtre = el.dataset.v || null;
Plans.rendrePuces();
Plans.rendreListe();
Plans.changerEtat('deploye');
};
ACTIONS['plans-poignee'] = () => {
if (Plans.etat === 'fiche') Plans.fermerFiche();
else Plans.changerEtat(Plans.etat === 'deploye' ? 'reduit' : 'deploye');
};
ACTIONS['ouvrir-lieu'] = el => {
const l = E.lieux.filter(x => String(x.id) === el.dataset.v)[0];
if (l) aller('plans', { lieu: l });
};
$('#pf-puces').addEventListener('wheel', e => {
if (Math.abs(e.deltaY) > Math.abs(e.deltaX)) { $('#pf-puces').scrollLeft += e.deltaY; e.preventDefault(); }
}, { passive: false });
$('#pf-saisie').addEventListener('focus', () => Plans.changerEtat('deploye'));
$('#pf-saisie').addEventListener('input', () => Plans.rendreListe());
$('#pf-saisie').addEventListener('keydown', e => {
if (e.key === 'Enter') {
const b = $('#pf-lieux .pf-lieu');
if (b) ACTIONS['plans-lieu'](b);
}
});
(function () {
const carte = $('#carte');
let g = null;
const echelle = () => (ECRAN.getBoundingClientRect().width / 390) || 1;
const local = e => {
const r = ECRAN.getBoundingClientRect(), k = echelle();
return [(e.clientX - r.left) / k, (e.clientY - r.top) / k];
};
carte.addEventListener('mousedown', e => {
if (e.button !== 0) return;
g = { x: e.clientX, y: e.clientY, cx: Plans.cx, cy: Plans.cy, bouge: false, cible: e.target };
});
window.addEventListener('mousemove', e => {
if (!g) return;
const k = echelle();
const dx = (e.clientX - g.x) / k, dy = (e.clientY - g.y) / k;
if (!g.bouge && dx * dx + dy * dy > 16) {
g.bouge = true;
Plans.suivre = false;
Plans.vueCib = null;
Plans.majBoutons();
carte.classList.add('glisse');
}
if (g.bouge) {
Plans.cx = g.cx - dx / Plans.z;
Plans.cy = g.cy + dy / Plans.z;
Plans.dessiner();
}
});
window.addEventListener('mouseup', () => {
if (!g) return;
const fin = g;
g = null;
carte.classList.remove('glisse');
if (fin.bouge) return;
let n = fin.cible;
while (n && n !== carte) {
if (n.classList && n.classList.contains('repere')) {
ACTIONS['plans-lieu']({ dataset: { v: n.dataset.id } });
return;
}
n = n.parentNode;
}
if (Plans.etat === 'deploye') { $('#pf-saisie').blur(); Plans.changerEtat('reduit'); }
});
carte.addEventListener('wheel', e => {
e.preventDefault();
const p = local(e);
Plans.zoomer(Math.exp(-e.deltaY * 0.0016), p[0], p[1], false);
}, { passive: false });
})();
function conversation(numero, creer) {
const d = chiffres(numero);
for (let i = 0; i < E.conversations.length; i++) if (chiffres(E.conversations[i].numero) === d) return E.conversations[i];
if (!creer) return null;
const c = { numero: d, messages: [], non_lus: 0 };
E.conversations.push(c);
return c;
}
function dernierMessage(c) {
const m = c ? liste(c.messages) : [];
return m.length ? m[m.length - 1] : null;
}
function conversationsTriees() {
return E.conversations.filter(c => liste(c.messages).length)
.sort((a, b) => ((dernierMessage(b) || {}).t || 0) - ((dernierMessage(a) || {}).t || 0));
}
function apercuMessage(m) {
if (!m) return '';
if (m.genre === 'position') return m.moi ? 'Tu as partagé ta position' : 'Position partagée';
return m.texte || '';
}
function totalNonLus(sauf) {
let n = 0;
E.conversations.forEach(c => { if (!sauf || chiffres(c.numero) !== chiffres(sauf)) n += Number(c.non_lus) || 0; });
return n;
}
let compteurAttente = 0;
const Messages = vue('messages', {
appli: true,
theme: 'sombre',
numero: null,
nouveau: false,
attente: [],
entrer(opts) {
$('#msg-liste .onglets').innerHTML = ongletsHTML('messages');
const courante = this.el.pageCourante;
if (opts && opts.numero) this.ouvrirFil(opts.numero, 0);
else if (opts && opts.nouveau) this.nouveauMessage(0);
else if (courante === $('#msg-fil') && (this.numero || this.nouveau)) {
changerPage(null, $('#msg-fil'), 0);
this.rendreFil();
this.marquerLu();
} else this.montrerListe(0);
},
sortir() {
$('#fil-texte').blur();
},
montrerListe(sens) {
this.rendreListe();
changerPage(this.el.pageCourante || null, $('#msg-liste'), sens);
$('#msg-liste .onglets').innerHTML = ongletsHTML('messages');
},
rendreListe() {
const q = $('#msg-filtre').value.trim().toLowerCase();
let convs = conversationsTriees();
if (q) convs = convs.filter(c => nomDe(c.numero).toLowerCase().indexOf(q) >= 0 || chiffres(c.numero).indexOf(chiffres(q) || '~') >= 0);
let html = '';
if (!convs.length) {
html = q ? '<div class="vide">Aucune conversation ne correspond.</div>'
: '<div class="vide">' + ICO.bulleVide(54, '#3A5359') + '<b>Pas encore de conversation</b>Touche le crayon en haut pour écrire à quelqu\'un.</div>';
}
convs.slice(0, 100).forEach(c => {
const m = dernierMessage(c);
html += '<button class="conv' + (c.non_lus ? ' non-lu' : '') + '" data-a="ouvrir-fil" data-v="' + h(c.numero) + '">' +
'<span class="conv-point"></span>' + avatar(c.numero, 50) +
'<span class="conv-corps"><span class="conv-haut"><span class="conv-nom">' + h(nomDe(c.numero)) + '</span>' +
'<span class="conv-heure">' + (m ? heureListe(m.t) : '') + ICO.chevronD('#4E666C') + '</span></span>' +
'<span class="conv-texte">' + h(apercuMessage(m)) + '</span></span></button>';
});
$('#msg-convs').innerHTML = html;
},
ouvrirFil(numero, sens) {
this.numero = chiffres(numero);
this.nouveau = false;
this.rendreEntete();
this.rendreFil();
changerPage(this.el.pageCourante || null, $('#msg-fil'), sens);
this.majEnvoyer();
this.marquerLu();
},
nouveauMessage(sens) {
this.numero = null;
this.nouveau = true;
this.rendreEntete();
this.rendreFil();
changerPage(this.el.pageCourante || null, $('#msg-fil'), sens);
this.majEnvoyer();
setTimeout(() => { viser($('#fil-dest')); }, sens ? 360 : 60);
},
marquerLu() {
const c = this.numero && conversation(this.numero);
if (c && c.non_lus) {
c.non_lus = 0;
action('conversation_lue', { numero: c.numero });
Accueil.rendreIcones();
}
},
rendreEntete() {
const e = $('#fil-entete');
const autres = totalNonLus(this.numero);
const retour = '<button class="fil-retour appui" data-a="fil-retour" aria-label="Retour aux messages">' + ICO.chevronG('#EEF5F4') +
(this.nouveau ? '<span>Annuler</span>' : (autres ? '<span class="compte">' + (autres > 99 ? '99+' : autres) + '</span>' : '')) + '</button>';
if (this.nouveau) {
e.innerHTML = retour +
'<div class="fil-titre-nouveau">Nouveau message</div><div class="fil-cale"></div>' +
'<label class="fil-a"><span>À :</span><input id="fil-dest" type="text" placeholder="Nom ou numéro" autocomplete="off" spellcheck="false" maxlength="32"></label>';
const i = $('#fil-dest');
i.addEventListener('input', () => this.rendreSuggestions());
i.addEventListener('keydown', ev => {
if (ev.key === 'Enter' || ev.keyCode === 13) {
const n = this.resoudreDest();
if (n) this.choisirDest(n); else this.erreurDest();
}
});
this.rendreSuggestions();
} else {
e.innerHTML = retour +
'<button class="fil-qui appui" data-a="fil-contact">' + avatar(this.numero, 54) +
'<span class="fil-nom">' + h(nomDe(this.numero)) + ICO.chevronD('#8FA6AB') + '</span></button>' +
'<button class="rond appui" data-a="fil-appeler" aria-label="Appeler">' + ICO.combine(20, '#EEF5F4') + '</button>';
$('#fil-suggestions').innerHTML = '';
}
ECRAN.classList.toggle('fil-nouveau', this.nouveau);
},
rendreSuggestions() {
const i = $('#fil-dest');
if (!i) return;
const q = i.value.trim().toLowerCase(), qc = chiffres(q);
let cts = E.contacts.slice();
if (q) cts = cts.filter(c => String(c.nom || '').toLowerCase().indexOf(q) >= 0 || (qc.length >= 2 && chiffres(c.numero).indexOf(qc) >= 0));
cts.sort((a, b) => String(a.nom).localeCompare(String(b.nom), 'fr'));
let html = '';
const n = normaliserNumero(q);
if (n && !contactDe(n)) {
html += '<button class="sugg" data-a="fil-choisir" data-v="' + n + '">' + avatar(n, 38) + '<span class="sugg-nom">Écrire au ' + numeroAffiche(n) + '</span></button>';
}
cts.slice(0, 30).forEach(c => {
html += '<button class="sugg" data-a="fil-choisir" data-v="' + h(c.numero) + '">' + avatar(c.numero, 38) +
'<span class="sugg-nom">' + h(c.nom) + '</span><span class="sugg-num">' + numeroAffiche(c.numero) + '</span></button>';
});
if (!html && q) html = '<div class="sugg-aide">Un numéro commence par 06 ou 07 et compte 10 chiffres.</div>';
$('#fil-suggestions').innerHTML = html;
},
resoudreDest() {
const i = $('#fil-dest');
if (!i) return this.numero;
const q = i.value.trim();
const n = normaliserNumero(q);
if (n) return n;
const c = E.contacts.filter(x => String(x.nom || '').toLowerCase() === q.toLowerCase())[0];
if (c) return chiffres(c.numero);
const approx = E.contacts.filter(x => q && String(x.nom || '').toLowerCase().indexOf(q.toLowerCase()) >= 0);
return approx.length === 1 ? chiffres(approx[0].numero) : null;
},
erreurDest() {
const l = $('.fil-a');
if (!l) return;
l.classList.remove('erreur');
void l.offsetWidth;
l.classList.add('erreur');
},
choisirDest(numero) {
this.numero = chiffres(numero);
this.nouveau = false;
this.rendreEntete();
this.rendreFil();
this.majEnvoyer();
this.marquerLu();
setTimeout(() => viser($('#fil-texte')), 30);
},
rendreFil() {
const b = $('#fil-bulles');
if (this.nouveau) { b.innerHTML = ''; return; }
const c = conversation(this.numero);
const msgs = c ? liste(c.messages) : [];
const el = [];
let prec = null;
msgs.forEach(m => {
let sep = false;
if (!prec || m.t - prec.t > 1200) {
const j = jourRelatif(m.t);
el.push({ html: '<div class="fil-date"><b>' + j + '</b> ' + hm(m.t) + '</div>' });
sep = true;
}
el.push({ bulle: true, moi: !!m.moi, pos: m.genre === 'position', espace: !sep && prec && prec.moi !== m.moi, m: m });
prec = m;
});
this.attente.filter(a => a.numero === this.numero).forEach(a => {
el.push({ bulle: true, moi: true, espace: prec && !prec.moi, a: a });
if (a.echec) el.push({ html: '<div class="fil-echec">' + (a.raison ? h(a.raison) : 'Non distribué. Touche le message pour réessayer.') + '</div>' });
prec = { moi: true };
});
let html = '';
el.forEach((x, i) => {
if (!x.bulle) { html += x.html; return; }
const suiv = el[i + 1];
const queue = !x.pos && !(suiv && suiv.bulle && suiv.moi === x.moi) ? ' queue' : '';
const espace = x.espace ? ' espace' : '';
if (x.a) {
html += '<div class="bulle moi attente' + espace + queue + (x.a.echec ? ' echec' : '') + '"' + (x.a.echec ? ' data-a="renvoyer" data-v="' + x.a.id + '"' : '') + '>' + h(x.a.texte) + '</div>';
} else if (x.pos) {
html += this.bullePosition(x.m, espace);
} else {
html += '<div class="bulle ' + (x.moi ? 'moi' : 'lui') + espace + queue + '">' + h(x.m.texte) + '</div>';
}
});
const dernier = el[el.length - 1];
if (dernier && dernier.bulle && dernier.moi && !dernier.a) html += '<div class="fil-etat">Distribué</div>';
if (!html) html = '<div class="fil-vide">Aucun message avec ' + h(nomDe(this.numero)) + ' pour l\'instant.</div>';
b.innerHTML = html;
b.scrollTop = b.scrollHeight;
},
bullePosition(m, espace) {
const z = 240 / 1800;
const l = lieuProche(m.x, m.y, 2600);
const nom = m.moi ? 'Ma position' : 'Position de ' + nomDe(this.numero);
return '<div class="bulle-pos appui ' + (m.moi ? 'moi' : 'lui') + espace + '" data-a="ouvrir-position" data-x="' + Number(m.x) + '" data-y="' + Number(m.y) + '" data-nom="' + h(nom) + '">' +
'<div class="mini-carte" style="width:240px;height:120px;' + styleMiniCarte(m.x, m.y, z, 240, 120) + '"><span class="bp-halo"></span><span class="bp-point"></span></div>' +
'<div class="bp-texte"><div style="min-width:0"><div class="bp-titre">' + (m.moi ? 'Ma position' : 'Sa position') + '</div>' +
'<div class="bp-sous">' + (l ? 'Près de ' + h(l.nom) : 'Ouvrir dans Plans') + '</div></div>' + ICO.chevronD('currentColor') + '</div></div>';
},
majEnvoyer() {
$('#fil-envoyer').classList.toggle('pret', $('#fil-texte').value.trim().length > 0);
},
destinataire() {
if (!this.nouveau) return this.numero;
const n = this.resoudreDest();
if (!n) { this.erreurDest(); return null; }
this.choisirDest(n);
return n;
},
envoyer() {
const i = $('#fil-texte');
const t = i.value.trim().slice(0, 280);
if (!t) return;
const numero = this.destinataire();
if (!numero) return;
this.expedier(numero, t);
i.value = '';
this.majEnvoyer();
},
expedier(numero, texte) {
const a = { id: ++compteurAttente, numero: numero, texte: texte, echec: false };

action('msg_envoyer', { a: numero, texte: texte, cle: a.id });
son('envoi');
this.attente.push(a);
setTimeout(() => {
if (this.attente.indexOf(a) >= 0) {
a.echec = true;
if (vueActive === 'messages') this.rendreFil();
}
}, 10000);
this.rendreFil();
},


refus(d) {
const a = this.attente.filter(x => x.id === Number(d.cle))[0];
if (!a) return;
a.echec = true;
a.raison = typeof d.raison === 'string' ? d.raison.slice(0, 120) : '';
if (vueActive === 'messages') this.rendreFil();
},
recevoir(numero, m) {
const c = conversation(numero, true);
c.messages = liste(c.messages);
if (m.id != null && c.messages.some(x => x.id === m.id)) return;
c.messages.push(m);
if (c.messages.length > 100) c.messages.splice(0, c.messages.length - 100);
const d = chiffres(numero);
if (m.moi && m.genre !== 'position') {
let k = -1;
if (m.cle != null) for (let i = 0; i < this.attente.length; i++) if (this.attente[i].id === Number(m.cle)) { k = i; break; }
if (k < 0) for (let i = 0; i < this.attente.length; i++) if (this.attente[i].numero === d && this.attente[i].texte === m.texte) { k = i; break; }
if (k >= 0) this.attente.splice(k, 1);
}
const visible = vueActive === 'messages' && this.el.pageCourante === $('#msg-fil') && this.numero === d && !this.nouveau;
if (!m.moi) {
if (visible && E.ouvert) {
action('conversation_lue', { numero: d });
son('recu');
} else c.non_lus = (Number(c.non_lus) || 0) + 1;
}
if (vueActive === 'messages') {
if (visible) this.rendreFil();
else if (this.el.pageCourante === $('#msg-liste')) this.rendreListe();
else this.rendreEntete();
}
Accueil.rendreMessages();
Accueil.rendreIcones();
}
});
ACTIONS['msg-nouveau'] = () => Messages.nouveauMessage(1);
ACTIONS['fil-retour'] = () => {
$('#fil-texte').blur();
Messages.numero = null;
Messages.nouveau = false;
Messages.montrerListe(-1);
};
ACTIONS['fil-choisir'] = el => Messages.choisirDest(el.dataset.v);
ACTIONS['ouvrir-fil'] = el => {
if (vueActive === 'messages') Messages.ouvrirFil(el.dataset.v, 1);
else aller('messages', { numero: el.dataset.v, origine: origineDe(el, 'messages') });
};
ACTIONS.envoyer = () => Messages.envoyer();
ACTIONS.renvoyer = el => {
const a = Messages.attente.filter(x => String(x.id) === el.dataset.v)[0];
if (!a) return;
Messages.attente.splice(Messages.attente.indexOf(a), 1);
Messages.expedier(a.numero, a.texte);
};
ACTIONS['partager-position'] = () => {
const n = Messages.destinataire();
if (!n) return;
action('partager_position', { a: n });
son('envoi');
};
ACTIONS['ouvrir-position'] = el => {
const x = Number(el.dataset.x), y = Number(el.dataset.y);
Plans.aller({ x: x, y: y, nom: el.dataset.nom });
aller('plans');
};
ACTIONS['fil-contact'] = () => {
if (!Messages.numero) return;
if (contactDe(Messages.numero)) aller('contacts', { numero: Messages.numero });
else Contacts.formulaire(Messages.numero);
};
$('#fil-texte').addEventListener('input', () => Messages.majEnvoyer());
$('#fil-texte').addEventListener('keydown', e => {
if (e.key === 'Enter' || e.keyCode === 13) { e.preventDefault(); Messages.envoyer(); }
});



$('#fil-envoyer').addEventListener('mousedown', e => e.preventDefault());
$('#fil-texte').addEventListener('keyup', () => Messages.majEnvoyer());
$('#msg-filtre').addEventListener('input', () => Messages.rendreListe());
function lettreDe(nom) {
const c = String(nom || '').trim().charAt(0).toUpperCase();
const sans = c.normalize ? c.normalize('NFD').replace(/[̀-ͯ]/g, '') : c;
return /[A-Z]/.test(sans) ? sans : '#';
}
const Contacts = vue('contacts', {
appli: true,
theme: 'sombre',
numero: null,
donneMinuteur: 0,
entrer(opts) {
$('#ct-liste .onglets').innerHTML = ongletsHTML('contacts');
if (opts && opts.numero && contactDe(opts.numero)) this.ouvrirFiche(opts.numero, 0);
else if (this.el.pageCourante === $('#ct-fiche') && this.numero && contactDe(this.numero)) {
this.rendreFiche();
changerPage(null, $('#ct-fiche'), 0);
} else {
this.numero = null;
this.rendreListe();
changerPage(this.el.pageCourante || null, $('#ct-liste'), 0);
}
},
sortir() { $('#ct-filtre').blur(); },
rendreListe() {
const q = $('#ct-filtre').value.trim().toLowerCase(), qc = chiffres(q);
let html = '';
if (!q) {
const moi = E.joueur.nom || 'Moi';
html += '<div class="ma-fiche"><div class="avatar moi" style="width:56px;height:56px;border-radius:28px;font-size:20px">' + h(initiales(moi) || '?') + '</div>' +
'<div class="mf-corps"><div class="mf-etiquette">Ma fiche</div><div class="mf-nom">' + h(moi) + '</div><div class="mf-num mono">' + (E.moi.numero ? numeroAffiche(E.moi.numero) : 'Numéro en attente') + '</div></div>' +
'<svg class="mf-etoile" width="30" height="30" viewBox="0 0 30 30" aria-hidden="true">' + etoile(15, 15, 11, '#FFD166', 1.6) + '</svg></div>' +
'<button id="donner" class="bouton-principal donner" data-a="donner-numero">' + ICO.partager(18, 'currentColor') + '<span>Donner mon numéro</span></button>' +
'<div class="donner-aide">à la personne que tu regardes, à moins de 3 mètres</div>';
E.propositions.forEach(p => { html += this.carteProposition(p); });
}
let cts = E.contacts.slice().sort((a, b) => String(a.nom || '').localeCompare(String(b.nom || ''), 'fr', { sensitivity: 'base' }));
if (q) cts = cts.filter(c => String(c.nom || '').toLowerCase().indexOf(q) >= 0 || (qc.length >= 2 && chiffres(c.numero).indexOf(qc) >= 0));
let lettre = null;
cts.slice(0, 100).forEach(c => {
const l = lettreDe(c.nom);
if (l !== lettre) {
if (lettre !== null) html += '</div>';
html += '<div class="ct-lettre">' + l + '</div><div class="ct-groupe">';
lettre = l;
}
html += '<button class="contact" data-a="contact-fiche" data-v="' + h(c.numero) + '">' + avatar(c.numero, 38) +
'<span class="ct-nom">' + h(c.nom) + '</span><span class="ct-num mono">' + numeroAffiche(c.numero) + '</span></button>';
});
if (lettre !== null) html += '</div>';
if (!cts.length) {
html += q ? '<div class="vide">Personne ne correspond.</div>'
: '<div class="vide"><b>Pas encore de contacts.</b>Donne ton numéro à quelqu\'un ou ajoute-le avec le bouton +.</div>';
}
$('#ct-corps').innerHTML = html;
},
carteProposition(p) {
return '<div class="proposition"><div class="prop-texte"><b>' + h(p.nom || 'Quelqu\'un') + '</b> veut te donner son numéro' +
'<div class="prop-num mono">' + numeroAffiche(p.numero) + '</div></div>' +
'<div class="prop-boutons"><button class="bouton-gris" data-a="prop-repondre" data-v="' + h(p.de) + '" data-ok="0">Refuser</button>' +
'<button class="bouton-principal" data-a="prop-repondre" data-v="' + h(p.de) + '" data-ok="1">Accepter</button></div></div>';
},
ouvrirFiche(numero, sens) {
this.numero = chiffres(numero);
this.rendreFiche();
changerPage(this.el.pageCourante || null, $('#ct-fiche'), sens);
},
rendreFiche() {
const c = contactDe(this.numero);
if (!c) return;
const conv = conversation(this.numero);
const m = dernierMessage(conv);
const g = couleursDe(c.numero);
$('#ct-fiche').innerHTML =
'<div class="fiche-poster" style="background:linear-gradient(172deg,' + g[0] + ' 0%,' + g[1] + ' 58%,#0B1D23 100%)">' +
'<div class="fp-rayons"></div><div class="fp-trame"></div></div>' +
'<div class="fiche-haut"><button class="rond appui" data-a="fiche-retour" aria-label="Retour aux contacts">' + ICO.chevronG('#fff') + '</button>' +
'<button class="fiche-modifier appui" data-a="fiche-renommer">Modifier</button></div>' +
'<div class="fiche-id">' + avatar(c.numero, 104) + '<div class="fiche-nom">' + h(c.nom) + '</div><div class="fiche-num mono">' + numeroAffiche(c.numero) + '</div></div>' +
'<div class="fiche-actions" style="grid-template-columns:repeat(4,minmax(0,1fr))">' +
'<button class="appui" data-a="fiche-appeler">' + ICO.combine(22, '#fff') + '<span>Appeler</span></button>' +
'<button class="appui" data-a="fiche-message">' + ICO.bulle(24, '#fff') + '<span>Message</span></button>' +
'<button class="appui" data-a="fiche-position">' + ICO.fleche(21, '#fff') + '<span>Ma position</span></button>' +
'<button class="appui" data-a="fiche-renommer">' + ICO.crayon(22, '#fff') + '<span>Modifier</span></button></div>' +
'<div class="fiche-bloc"><div class="fb-ligne"><span class="fb-label">mobile</span><span class="fb-val mono">' + numeroAffiche(c.numero) + '</span></div>' +
(m ? '<div class="fb-ligne"><span class="fb-label">dernier message</span><span class="fb-val">' + h(apercuMessage(m)) + '</span><span class="fb-quand">' + h(ilYa(m.t)) + '</span></div>' : '') + '</div>' +
'<div id="fiche-envoye" class="fiche-envoye"></div>' +
'<button class="fiche-supprimer" data-a="fiche-supprimer">Supprimer le contact</button>';
},
formulaire(numero) {
const c = numero ? contactDe(numero) : null;
Feuille.ouvrir(
'<div class="ff-titre">' + (c ? 'Modifier le contact' : 'Nouveau contact') + '</div>' +
'<label class="ff-champ"><span>Nom</span><input id="ff-nom" type="text" maxlength="32" autocomplete="off" spellcheck="false" value="' + h(c ? c.nom : '') + '" placeholder="Prénom Nom"></label>' +
'<label class="ff-champ"><span>Numéro</span><input id="ff-num" type="text" maxlength="14" autocomplete="off" spellcheck="false" value="' + (numero ? numeroAffiche(numero) : '') + '" placeholder="06 00 00 00 00"' + (c ? ' readonly' : '') + '></label>' +
'<div id="ff-erreur" class="ff-erreur"></div>' +
'<div class="ff-boutons"><button class="bouton-gris" data-a="feuille-fermer">Annuler</button><button class="bouton-principal" data-a="ff-enregistrer">Enregistrer</button></div>',
{ focus: '#ff-nom' }
);
$$('#ff-nom, #ff-num').forEach(i => i.addEventListener('keydown', e => { if (e.key === 'Enter') ACTIONS['ff-enregistrer'](); }));
},
enregistrer() {
const nom = $('#ff-nom').value.trim().slice(0, 32);
const numero = normaliserNumero($('#ff-num').value);
const err = $('#ff-erreur');
if (!nom) { err.textContent = 'Donne un nom à ce contact.'; return; }
if (!numero) { err.textContent = 'Un numéro commence par 06 ou 07 et compte 10 chiffres.'; return; }
if (numero === chiffres(E.moi.numero)) { err.textContent = 'C\'est ton propre numéro.'; return; }
action('contact_ajouter', { numero: numero, nom: nom });
son('clic');
const c = contactDe(numero);
if (c) c.nom = nom; else E.contacts.push({ numero: numero, nom: nom });
Feuille.fermer();
this.majPartout();
},
confirmerSuppression() {
const c = contactDe(this.numero);
if (!c) return;
Feuille.ouvrir(
'<div class="ff-titre">Supprimer ' + h(c.nom) + ' ?</div>' +
'<div class="ff-texte">Le numéro disparaît de tes contacts. Tes conversations restent dans Messages.</div>' +
'<div class="ff-boutons"><button class="bouton-gris" data-a="feuille-fermer">Annuler</button><button class="bouton-danger" data-a="ff-supprimer">Supprimer</button></div>'
);
},
supprimer() {
const n = this.numero;
action('contact_supprimer', { numero: n });
E.contacts = E.contacts.filter(c => chiffres(c.numero) !== n);
Feuille.fermer();
this.numero = null;
this.rendreListe();
changerPage($('#ct-fiche'), $('#ct-liste'), -1);
this.majPartout();
},
proposer(p) {
E.propositions = E.propositions.filter(x => String(x.de) !== String(p.de));
E.propositions.unshift(p);
if (vueActive === 'contacts') this.rendreListe();
Accueil.rendreIcones();
if (vueActive !== 'verrou' && E.ouvert) {
son('recu');
Feuille.ouvrir(
'<div class="prop-feuille">' + avatar(p.numero, 72) + '</div>' +
'<div class="ff-titre centre">' + h(p.nom || 'Quelqu\'un') + ' veut te donner son numéro</div>' +
'<div class="prop-num mono centre">' + numeroAffiche(p.numero) + '</div>' +
'<div class="ff-boutons"><button class="bouton-gris" data-a="prop-repondre" data-v="' + h(p.de) + '" data-ok="0">Refuser</button>' +
'<button class="bouton-principal" data-a="prop-repondre" data-v="' + h(p.de) + '" data-ok="1">Accepter</button></div>'
);
}
},
repondre(de, ok) {
const p = E.propositions.filter(x => String(x.de) === String(de))[0];
E.propositions = E.propositions.filter(x => String(x.de) !== String(de));
action('repondre_numero', { de: p ? p.de : Number(de), accepte: ok });
son('clic');
if (ok && p && p.numero && !contactDe(p.numero)) E.contacts.push({ numero: chiffres(p.numero), nom: p.nom || numeroAffiche(p.numero) });
Feuille.fermer();
this.majPartout();
},
majPartout() {
if (Appui.retenir('contacts', () => this.majPartout())) return;   
if (vueActive === 'contacts') {
if (this.el.pageCourante === $('#ct-fiche') && this.numero) this.rendreFiche();
else this.rendreListe();
}
if (vueActive === 'messages') { Messages.rendreListe(); if (Messages.numero) Messages.rendreEntete(); }
Accueil.rendreMessages();
Accueil.rendreIcones();
}
});
ACTIONS['contact-nouveau'] = () => Contacts.formulaire(null);
ACTIONS['contact-fiche'] = el => Contacts.ouvrirFiche(el.dataset.v, 1);
ACTIONS['fiche-retour'] = () => {
Contacts.numero = null;
Contacts.rendreListe();
changerPage($('#ct-fiche'), $('#ct-liste'), -1);
};
ACTIONS['fiche-message'] = () => aller('messages', { numero: Contacts.numero });
ACTIONS['fiche-renommer'] = () => Contacts.formulaire(Contacts.numero);
ACTIONS['fiche-supprimer'] = () => Contacts.confirmerSuppression();
ACTIONS['fiche-position'] = () => {
if (!Contacts.numero) return;
action('partager_position', { a: Contacts.numero });
son('envoi');
const e = $('#fiche-envoye');
if (e) {
e.textContent = 'Position envoyée à ' + nomDe(Contacts.numero) + '.';
e.classList.remove('visible');
void e.offsetWidth;
e.classList.add('visible');
}
};
ACTIONS['ff-enregistrer'] = () => Contacts.enregistrer();
ACTIONS['ff-supprimer'] = () => Contacts.supprimer();
ACTIONS['prop-repondre'] = el => Contacts.repondre(el.dataset.v, el.dataset.ok === '1');
ACTIONS['donner-numero'] = el => {
action('donner_numero', {});
son('clic');
el.classList.add('fait');
el.querySelector('span').textContent = 'Proposé à la personne en face';
clearTimeout(Contacts.donneMinuteur);
Contacts.donneMinuteur = setTimeout(() => {
const b = $('#donner');
if (b) { b.classList.remove('fait'); b.querySelector('span').textContent = 'Donner mon numéro'; }
}, 2600);
};
$('#ct-filtre').addEventListener('input', () => Contacts.rendreListe());
const FORMULES = [
{ nom: 'Retouche', texte: 'Nom et carte. Vous gardez vos vêtements.' },
{ nom: 'Sur-mesure', texte: 'Nom, carte et une tenue choisie à l’atelier.' },
{ nom: 'Grande maison', texte: 'Tout le travail, carte holographique comprise.' }
];
const QUAND = [[0, 'Tout de suite', 'tout de suite'], [10, 'Dans 10 min', 'dans 10 min'], [20, 'Dans 20 min', 'dans 20 min']];
const ETATS_ACTIFS = { envoyee: 1, acceptee: 1, fabrication: 1, prete: 1 };
function dureeCourte(min) {
min = Number(min) || 0;
if (min >= 60) return Math.floor(min / 60) + ' h' + (min % 60 ? ' ' + pad(min % 60) : '');
return min + ' min';
}
function dureeLongue(min) {
min = Number(min) || 0;
if (min === 60) return '1 heure';
if (min > 60 && min % 60 === 0) return (min / 60) + ' heures';
return min + ' minutes';
}
function nomFormule(f) {
const i = Number(f);
if (i >= 1 && i <= 3) return FORMULES[i - 1].nom;
const s = String(f || '').toLowerCase();
if (s.indexOf('retouche') >= 0) return 'Retouche';
if (s.indexOf('mesure') >= 0) return 'Sur-mesure';
if (s.indexOf('maison') >= 0) return 'Grande maison';
return f ? String(f).charAt(0).toUpperCase() + String(f).slice(1) : '';
}
function quandTexte(q) {
for (let i = 0; i < QUAND.length; i++) if (QUAND[i][0] === Number(q)) return QUAND[i][2];
return 'dans ' + q + ' min';
}
function lieuRdv(nom) {
if (!nom) return '';
if (/^position /i.test(nom)) return ', à la ' + h(nom.charAt(0).toLowerCase() + nom.slice(1));
return ', près de ' + h(nom);
}
function heureDe(v) {
return typeof v === 'number' ? hm(v) : String(v || '');
}
const Pressing = vue('pressing', {
appli: true,
onglet: null,
choix: 1,
note: '',
quand: 0,
envoi: 0,
tarifs: null,
glisse: null,
minuteur: 0,
annulerArme: 0,
theme() { return this.couverture() ? 'marine' : 'clair'; },
couverture() {
const c = E.pressing && E.pressing.couverture;
return c && c.active !== false && c.fin ? c : null;
},
commandeActive() {
const c = E.pressing && E.pressing.commande;
return c && ETATS_ACTIFS[c.etat] ? c : null;
},
entrer() {
action('pressing_demande', {});
if (!this.onglet) this.onglet = this.commandeActive() ? 'suivi' : 'commander';
this.rendre();
this.lancerMinuteur();
},
sortir() {
clearInterval(this.minuteur);
this.minuteur = 0;
const n = $('#pr-note');
if (n) n.blur();
},
recevoir(p) {
const avant = this.commandeActive();
E.pressing = p;
this.envoi = 0;
const apres = this.commandeActive();
if (!avant && apres) this.onglet = 'suivi';
if (!this.glisse) this.tarifs = null;
if (vueActive === 'pressing') {
this.rendre();
appliquerTheme();
this.lancerMinuteur();
}
Accueil.rendreIcones();
},
lancerMinuteur() {
clearInterval(this.minuteur);
this.minuteur = 0;
if (vueActive === 'pressing' && (this.couverture() || this.commandeActive())) {
this.minuteur = setInterval(() => this.tic(), 1000);
}
},
rendre() {
const el = this.el;
const actif = document.activeElement;
const garderNote = actif && actif.id === 'pr-note' ? [actif.selectionStart, actif.selectionEnd] : null;
const defile = $('.pr-page', el);
const haut = defile ? defile.scrollTop : 0;
const p = E.pressing;
let html;
if (!p) html = '<div class="pr-page">' + this.entete('Pressing Delorme', 'RETOUCHES · NETTOYAGE · <span class="insecable">SUR-MESURE</span>', '') + '<div class="pr-vide">Un instant, on ouvre le registre.</div></div>';
else if (this.couverture()) html = this.htmlCouverture(this.couverture());
else if (p.faussaire) html = this.htmlAtelier(p);
else html = this.htmlClient(p);
el.innerHTML = html;
const d2 = $('.pr-page', el);
if (d2) d2.scrollTop = haut;
const note = $('#pr-note');
if (note) {
note.addEventListener('input', () => { this.note = note.value; });
note.addEventListener('keydown', e => { if (e.key === 'Enter') note.blur(); });
if (garderNote) { viser(note); note.setSelectionRange(garderNote[0], garderNote[1]); }
}
$$('.curseur', el).forEach(c => this.brancherCurseur(c));
this.tic();
},
entete(titre, sous, badge, marine) {
return '<div class="pr-entete"><div class="pr-marque">' + ICO.cintre(30, marine ? '#E08A6F' : '#A8432C', 1.6) +
'<div><div class="pr-nom">' + titre + '</div><div class="pr-sous">' + sous + '</div></div></div>' + (badge || '') + '</div>';
},
htmlClient(p) {
const badge = p.ouvert ? '<div class="pr-badge ouvert"><span></span>Ouvert</div>' : '<div class="pr-badge ferme"><span></span>Fermé</div>';
let html = '<div class="pr-page defile avec-pied">' + this.entete('Pressing Delorme', 'RETOUCHES · NETTOYAGE · <span class="insecable">SUR-MESURE</span>', badge) +
'<div class="segment"><button class="' + (this.onglet === 'commander' ? 'actif' : '') + '" data-a="pr-onglet" data-v="commander">Commander</button>' +
'<button class="' + (this.onglet === 'suivi' ? 'actif' : '') + '" data-a="pr-onglet" data-v="suivi">Suivi' + (this.commandeActive() && this.onglet !== 'suivi' ? '<span class="seg-point"></span>' : '') + '</button></div>';
html += this.onglet === 'suivi' ? this.htmlSuivi(p) : this.htmlCommander(p);
html += '</div>';
if (this.onglet !== 'suivi') html += this.htmlPied(p);
return html;
},
htmlCommander(p) {
let html = '<h1 class="pr-titre">Ressortez <em>comme neuf.</em></h1>' +
'<p class="pr-intro">Un nom propre, des papiers en règle, une tenue qu\'on ne vous a jamais vue. Vos avis de recherche restent au vestiaire.</p>';
if (!p.ouvert) {
return html + '<div class="pr-ferme"><div class="prf-titre">Fermé.</div><div>Personne à l\'atelier en ce moment. Les formules et les prix s\'affichent dès que la boutique ouvre.</div></div>';
}
const tarifs = liste(p.tarifs), durees = liste(p.durees);
html += '<div class="formules">';
FORMULES.forEach((f, i) => {
const on = this.choix === i;
html += '<button class="formule' + (on ? ' choisie' : '') + '" data-a="pr-formule" data-v="' + i + '">' +
'<span class="fm-radio"><span></span></span><span class="fm-corps"><span class="fm-haut"><span><span class="fm-nom">' + f.nom + '</span>' +
'<span class="fm-duree">' + dureeCourte(durees[i] || [20, 40, 60][i]) + '</span></span><span class="fm-prix">' + (tarifs[i] != null ? euros(tarifs[i]) : '') + '</span></span>' +
'<span class="fm-texte">' + f.texte + '</span></span></button>';
});
html += '</div><label class="pr-label" for="pr-note">UN MOT POUR L\'ATELIER</label>' +
'<input id="pr-note" class="pr-champ" type="text" maxlength="120" autocomplete="off" spellcheck="false" placeholder="Facultatif : une origine, un prénom, une envie" value="' + h(this.note) + '">' +
'<div class="pr-quand">' + QUAND.map(q => '<button class="' + (this.quand === q[0] ? 'actif' : '') + '" data-a="pr-quand" data-v="' + q[0] + '">' + q[1] + '</button>').join('') + '</div>';
return html;
},
htmlPied(p) {
const enCours = this.commandeActive();
const tarifs = liste(p.tarifs);
let bouton, aide = 'Paiement à la remise. L\'atelier choisit le lieu du rendez-vous.';
if (enCours) {
bouton = '<button class="pr-reserver" disabled>Commande en cours</button>';
aide = 'Suivez-la dans l\'onglet Suivi.';
} else if (!p.ouvert) {
bouton = '<button class="pr-reserver" disabled>Réserver</button>';
aide = 'Revenez quand l\'atelier est ouvert.';
} else if (this.envoi) {
bouton = '<button class="pr-reserver" disabled>Envoi…</button>';
} else {
bouton = '<button class="pr-reserver" data-a="pr-reserver">Réserver' + (tarifs[this.choix] != null ? ' · ' + euros(tarifs[this.choix]) : '') + '</button>';
}
return '<div class="pr-pied">' + bouton + '<div class="pr-aide">' + aide + '</div></div>';
},
htmlSuivi(p) {
const c = p.commande;
if (!c) {
return '<div class="pr-vide"><div class="prv-titre">Aucune commande</div>Réservez depuis l\'onglet Commander. Chaque étape s\'affiche ici, et on vous prévient par notification.</div>';
}
const durees = liste(p.durees);
const f = Number(c.formule) || 1;
let html = '<div class="ticket"><div class="tk-haut"><span class="tk-nom">' + nomFormule(f) + '</span><span class="tk-num mono">TICKET ' + String(c.id != null ? c.id : 0).padStart(4, '0') + '</span></div>' +
'<div class="tk-sous">' + dureeLongue(durees[f - 1] || [20, 40, 60][f - 1]) + (c.prix != null ? ' · ' + euros(c.prix) + ' à la remise' : '') + '</div>';
const fin = { refusee: 'L\'atelier n\'a pas pu prendre votre commande. Rien ne vous a été facturé.', annulee: 'Commande annulée. Rien ne vous a été facturé.', expiree: 'Le rendez-vous est passé sans remise, la commande a expiré.' };
if (fin[c.etat]) {
return html + '<div class="tk-fin">' + fin[c.etat] + '</div><button class="pr-bouton-sombre" data-a="pr-onglet" data-v="commander">Commander à nouveau</button></div>';
}
const rang = { envoyee: 1, acceptee: 2, fabrication: 2, prete: 3, remise: 5 }[c.etat] || 1;
const rdv = c.rdv || null;
const etapes = [
{ titre: 'Commande reçue', t: c.t_envoi },
{ titre: 'Acceptée', t: c.t_accept, attente: 'En attente de l\'atelier', texteAttente: 'L\'atelier a reçu votre demande et vous répond dans quelques minutes.' },
{ titre: 'À l\'atelier', texteAttente: c.etat === 'fabrication' ? 'Vos papiers sont sous presse. Encore un peu de patience.' : 'On prépare vos papiers. Venez tel que vous êtes, on s\'occupe du reste.' },
{ titre: 'Prête', texteAttente: 'Votre enveloppe vous attend au rendez-vous.' + (c.prix != null ? ' Prévoyez ' + euros(c.prix) + '.' : '') },
{ titre: 'Remise en main propre' }
];
html += '<div class="etapes">';
etapes.forEach((e, i) => {
const etat = i < rang ? 'fait' : (i === rang ? 'encours' : 'avenir');
const derniere = i === etapes.length - 1;
let corps = '<div class="et-titre">' + (etat === 'encours' && e.attente ? e.attente : e.titre) +
(etat === 'fait' && e.t ? ' <span class="et-heure">' + hm(e.t) + '</span>' : '') + '</div>';
if (etat === 'encours' && e.texteAttente) corps += '<div class="et-texte">' + e.texteAttente + '</div>';
if (i === 1 && etat === 'fait' && rdv) {
const d = rdv.x != null ? distanceA(rdv.x, rdv.y) : null;
corps += '<div class="et-texte">Rendez-vous' + (rdv.heure ? ' vers <b>' + heureDe(rdv.heure) + '</b>' : '') + lieuRdv(rdv.nom) + '.</div>';
if (rdv.x != null) corps += '<button class="pr-bouton-sombre petit" data-a="pr-rdv">' + ICO.fleche(15, '#F3EDE2') + 'Y aller' + (d != null ? ' · ' + metres(d) : '') + '</button>';
}
html += '<div class="etape ' + etat + (derniere ? ' derniere' : '') + '"><div class="et-rail"><span class="et-rond">' + (etat === 'fait' ? ICO.coche(12, '#F3EDE2') : (etat === 'encours' ? '<span></span>' : '')) + '</span>' +
(derniere ? '' : '<span class="et-ligne"></span>') + '</div><div class="et-corps">' + corps + '</div></div>';
});
html += '</div></div>';
if (c.etat === 'envoyee' || c.etat === 'acceptee' || c.etat === 'fabrication') {
html += '<button class="pr-annuler' + (this.annulerArme ? ' arme' : '') + '" data-a="pr-annuler">' + (this.annulerArme ? 'Touchez encore pour annuler' : 'Annuler la commande') + '</button>';
}
return html;
},
htmlCouverture(cv) {
const prenom = String(cv.prenoms || '').split(',')[0].trim();
const nom = (prenom + ' ' + (cv.nom || '')).trim();
let naissance = '';
const m = String(cv.naissance || '').match(/(\d{1,2})\D+(\d{1,2})\D+(\d{4})/);
if (m) naissance = (cv.sexe === 'F' ? 'Née' : 'Né') + ' le ' + Number(m[1]) + ' ' + MOIS[Number(m[2]) - 1] + ' ' + m[3] + (cv.lieu ? ' à ' + h(cv.lieu) : '');
const formule = nomFormule(cv.gamme || cv.formule);
return '<div class="pr-page defile">' + this.entete('Pressing Delorme', 'RETOUCHES · NETTOYAGE · <span class="insecable">SUR-MESURE</span>', '', true) +
'<div class="cv-sur">VOUS ÊTES MAINTENANT</div><div class="cv-nom">' + h(nom) + '</div>' +
(naissance ? '<div class="cv-ne">' + naissance + '</div>' : '') +
'<div class="cv-anneau"><svg width="230" height="230" viewBox="0 0 230 230" aria-hidden="true">' +
'<circle cx="115" cy="115" r="100" stroke="rgba(243,237,226,0.12)" stroke-width="10" fill="none"/>' +
'<circle id="cv-arc" cx="115" cy="115" r="100" stroke="#E08A6F" stroke-width="10" fill="none" stroke-linecap="round" stroke-dasharray="0 628.3" transform="rotate(-90 115 115)"/>' +
'<text id="cv-reste" x="115" y="118" text-anchor="middle" class="cv-chrono">--:--</text>' +
'<text x="115" y="148" text-anchor="middle" class="cv-legende">avant de redevenir vous</text></svg></div>' +
'<div class="cv-table"><div><span>Avis de recherche</span><span>effacé</span></div>' +
'<div><span>Tenue</span><span>' + h(cv.tenue_nom || 'la vôtre') + '</span></div>' +
'<div><span>Formule</span><span>' + h(formule || '') + '</span></div></div>' +
'<p class="cv-note">Vos papiers sont dans vos poches (sélecteur, « Papiers »). Changer de métier met fin à la couverture.</p></div>';
},
tic() {
const cv = this.couverture();
const reste = $('#cv-reste');
if (cv && reste) {
let tot = Number(cv.duree) || 0;
if (tot > 0 && tot <= 180) tot *= 60;
const r = Math.max(0, Math.round(Number(cv.fin) - maintenant()));
if (!tot) tot = Math.max(r, 1);
reste.textContent = pad(Math.floor(r / 60)) + ':' + pad(r % 60);
const c = 2 * Math.PI * 100;
$('#cv-arc').setAttribute('stroke-dasharray', (c * Math.min(1, r / tot)).toFixed(1) + ' ' + c.toFixed(1));
}
},
htmlAtelier(p) {
const a = p.atelier || { ouvert: false, commandes: [] };
const cmds = liste(a.commandes).filter(c => ETATS_ACTIFS[c.etat])
.sort((x, y) => (x.etat === 'envoyee' ? 0 : 1) - (y.etat === 'envoyee' ? 0 : 1) || (Number(y.t) || 0) - (Number(x.t) || 0));
let html = '<div class="pr-page defile">' + this.entete('L\'arrière-boutique', 'RÉSERVÉ AU FAUSSAIRE', '') +
'<div class="at-ouvert"><div><div class="ato-titre">' + (a.ouvert ? 'Boutique ouverte' : 'Boutique fermée') + '</div>' +
'<div class="ato-sous">' + (a.ouvert ? 'Les clients peuvent réserver' : 'Personne ne peut réserver') + '</div></div>' +
'<button class="interrupteur' + (a.ouvert ? ' on' : '') + '" role="switch" aria-checked="' + (a.ouvert ? 'true' : 'false') + '" data-a="pr-ouvrir"><span></span></button></div>' +
'<div class="at-titre"><span>Réservations</span><span class="at-compte">' + (cmds.length ? cmds.length + ' en cours' : '') + '</span></div>';
if (!cmds.length) {
html += '<div class="at-vide">' + (a.ouvert ? 'Aucune réservation pour l\'instant. Tu reçois une notification à chaque demande.' : 'Ouvre la boutique pour recevoir des réservations.') + '</div>';
}
const durees = liste(p.durees);
cmds.slice(0, 30).forEach(c => {
const f = Number(c.formule) || 1;
const base = nomFormule(f) + ' · ' + dureeCourte(durees[f - 1] || [20, 40, 60][f - 1]);
if (c.etat === 'envoyee') {
html += '<div class="resa nouvelle"><div class="rs-haut"><span class="rs-nom">' + h(c.client || 'Client') + '</span><span class="rs-etat corail">NOUVELLE</span></div>' +
'<div class="rs-sous">' + base + ' · ' + quandTexte(c.quand) + '</div>' +
(c.note ? '<div class="rs-note">« ' + h(c.note) + ' »</div>' : '') +
'<div class="rs-boutons"><button class="bouton-creme" data-a="pr-refuser" data-v="' + h(c.id) + '">Refuser</button>' +
'<button class="pr-bouton-sombre" data-a="pr-accepter" data-v="' + h(c.id) + '">Accepter</button></div>' +
'<div class="rs-aide">En acceptant, ta position actuelle devient le lieu du rendez-vous.</div></div>';
} else {
let etiquette = '', classe = 'vert';
if (c.etat === 'acceptee') {
if (c.distance != null) etiquette = 'EN ROUTE · ' + metres(c.distance).toUpperCase();
else { etiquette = 'HORS LIGNE'; classe = 'gris'; }
} else if (c.etat === 'fabrication') { etiquette = 'SOUS PRESSE'; classe = 'corail'; }
else if (c.etat === 'prete') etiquette = 'ENVELOPPE PRÊTE';
const heure = c.rdv && c.rdv.heure ? 'rendez-vous ' + heureDe(c.rdv.heure) : quandTexte(c.quand);
html += '<div class="resa"><div class="rs-haut"><span class="rs-nom">' + h(c.client || 'Client') + '</span><span class="rs-etat ' + classe + '">' + etiquette + '</span></div>' +
'<div class="rs-sous">' + base + ' · ' + heure + '</div>' +
(c.note ? '<div class="rs-note">« ' + h(c.note) + ' »</div>' : '') + '</div>';
}
});
const tarifs = this.tarifs || liste(a.tarifs && liste(a.tarifs).length ? a.tarifs : p.tarifs).slice();
if (!this.tarifs) this.tarifs = tarifs.slice();
const fourchettes = liste(p.fourchettes);
html += '<div class="at-titre tarifs"><span>Tes tarifs</span></div><div class="curseurs">';
FORMULES.forEach((f, i) => {
const b = liste(fourchettes[i]);
const min = Number(b[0]) || 0, max = Number(b[1]) || 1;
const v = Math.max(min, Math.min(max, Number(tarifs[i]) || min));
const part = ((v - min) / Math.max(1, max - min) * 100).toFixed(2) + '%';
html += '<div class="curseur-bloc"><div class="cb-haut"><span>' + f.nom + ' · ' + dureeCourte(liste(p.durees)[i] || [20, 40, 60][i]) + '</span><span class="cb-prix" id="cb-prix-' + i + '">' + euros(v) + '</span></div>' +
'<div class="curseur" data-i="' + i + '" data-min="' + min + '" data-max="' + max + '"><div class="cu-plein" style="width:' + part + '"></div><div class="cu-bouton" style="left:' + part + '"></div></div>' +
'<div class="cb-bornes"><span>' + euros(min) + '</span><span>' + euros(max) + '</span></div></div>';
});
html += '</div></div>';
return html;
},
brancherCurseur(c) {
const i = Number(c.dataset.i), min = Number(c.dataset.min), max = Number(c.dataset.max);
const poser = clientX => {
const r = c.getBoundingClientRect();
let k = (clientX - r.left) / Math.max(1, r.width);
k = Math.max(0, Math.min(1, k));
let v = Math.round((min + k * (max - min)) / 500) * 500;
v = Math.max(min, Math.min(max, v));
this.tarifs[i] = v;
const part = ((v - min) / Math.max(1, max - min) * 100).toFixed(2) + '%';
$('.cu-plein', c).style.width = part;
$('.cu-bouton', c).style.left = part;
$('#cb-prix-' + i).textContent = euros(v);
};
c.addEventListener('mousedown', e => {
if (e.button !== 0) return;
e.preventDefault();
this.glisse = c;
c.classList.add('actif');
poser(e.clientX);
const bouge = ev => poser(ev.clientX);
const fin = () => {
window.removeEventListener('mousemove', bouge);
window.removeEventListener('mouseup', fin);
c.classList.remove('actif');
this.glisse = null;
action('pressing_tarifs', { prix: this.tarifs.slice(0, 3) });
};
window.addEventListener('mousemove', bouge);
window.addEventListener('mouseup', fin);
});
}
});
ACTIONS['pr-onglet'] = el => { Pressing.onglet = el.dataset.v; Pressing.annulerArme = 0; Pressing.rendre(); };
ACTIONS['pr-formule'] = el => {
Pressing.choix = Number(el.dataset.v);
$$('.formule', Pressing.el).forEach((f, i) => f.classList.toggle('choisie', i === Pressing.choix));
const pied = $('.pr-pied', Pressing.el);
if (pied && E.pressing) pied.outerHTML = Pressing.htmlPied(E.pressing);
};
ACTIONS['pr-quand'] = el => {
Pressing.quand = Number(el.dataset.v);
$$('.pr-quand button', Pressing.el).forEach(b => b.classList.toggle('actif', Number(b.dataset.v) === Pressing.quand));
};
ACTIONS['pr-reserver'] = () => {
son('clic');
action('pressing_commander', { formule: Pressing.choix + 1, note: Pressing.note.trim().slice(0, 120), quand: Pressing.quand });
Pressing.envoi = 1;
Pressing.rendre();
setTimeout(() => { if (Pressing.envoi) { Pressing.envoi = 0; if (vueActive === 'pressing') Pressing.rendre(); } }, 6000);
};
ACTIONS['pr-annuler'] = () => {
if (!Pressing.annulerArme) {
Pressing.annulerArme = setTimeout(() => { Pressing.annulerArme = 0; if (vueActive === 'pressing') Pressing.rendre(); }, 3000);
Pressing.rendre();
return;
}
clearTimeout(Pressing.annulerArme);
Pressing.annulerArme = 0;
action('pressing_annuler', {});
son('clic');
Pressing.rendre();
};
ACTIONS['pr-rdv'] = () => {
const c = E.pressing && E.pressing.commande;
if (!c || !c.rdv) return;
Plans.aller({ x: Number(c.rdv.x), y: Number(c.rdv.y), nom: c.rdv.nom || 'Rendez-vous du pressing' });
aller('plans');
};
ACTIONS['pr-ouvrir'] = () => {
const a = E.pressing && E.pressing.atelier;
const ouvert = !(a && a.ouvert);
action('pressing_atelier', { ouvert: ouvert });
son('clic');
if (a) { a.ouvert = ouvert; Pressing.rendre(); }
};
ACTIONS['pr-accepter'] = el => { action('pressing_accepter', { id: Number(el.dataset.v) }); son('clic'); el.disabled = true; };
ACTIONS['pr-refuser'] = el => { action('pressing_refuser', { id: Number(el.dataset.v) }); son('clic'); el.disabled = true; };
const TEINTES = [
{ id: 'orange', nom: 'Orange cosmique', c1: '#F08A50', c2: '#C4561F' },
{ id: 'bleu', nom: 'Bleu nuit', c1: '#4A5F86', c2: '#243350' },
{ id: 'argent', nom: 'Argent', c1: '#EEF0F2', c2: '#BFC3C8' },
{ id: 'noir', nom: 'Titane noir', c1: '#56565B', c2: '#26262A' }
];
function appliquerLuminosite() {
const v = Math.max(0.3, Math.min(1, Number(E.reglages.luminosite) || 1));
$('#luminosite').style.opacity = ((1 - v) * 0.85).toFixed(3);
}
function vignetteFond(f, choisi) {
const perso = f.id === 'perso';
const img = perso ? 'url(' + E.images.fond + ')' : 'var(--fond-' + f.id + ')';
return '<button class="vignette' + (choisi ? ' choisie' : '') + '" data-a="rg-fond" data-v="' + f.id + '">' +
'<span class="vg-ecran" style="background-image:' + img + (perso ? ';background-size:cover;background-position:center' : '') + '">' +
'<i></i><span class="vg-date">' + h(E.joueur.date ? E.joueur.date.charAt(0).toUpperCase() + E.joueur.date.slice(1) : 'Kaven') + '</span>' +
'<span class="vg-heure">' + h(E.joueur.heure || '21:47') + '</span>' +
(perso ? '' : '<span class="vg-avant" style="background-image:var(--avant-' + f.id + ')"></span>') +
(choisi ? '<span class="vg-coche">' + ICO.coche(12, 'var(--accent-encre)') + '</span>' : '') + '</span>' +
'<span>' + h(f.nom) + '</span></button>';
}
function ligneReglage(icone, fond, texte, droite) {
return '<div class="rg-ligne"><span class="rg-ico" style="background:' + fond + '">' + icone + '</span><span>' + texte + '</span>' + (droite || '') + '</div>';
}
const Reglages = vue('reglages', {
appli: true,
theme: 'sombre',
entrer() { this.rendre(); },
rendre() {
const r = E.reglages;
const t = TEINTES.filter(x => x.id === r.couleur)[0] || TEINTES[0];
const lum = Math.max(0.3, Math.min(1, Number(r.luminosite) || 1));
const part = ((lum - 0.3) / 0.7 * 100).toFixed(1) + '%';
const fonds = FONDS.slice();
if (E.images.fond) fonds.push({ id: 'perso', nom: 'Du serveur' });
const fondActif = E.images.fond && r.fond === 'perso' ? 'perso' : r.fond;
const defile = $('.rg-page', this.el);
const haut = defile ? defile.scrollTop : 0;
this.el.innerHTML = '<div class="defile page-defile rg-page">' +
'<h1 class="grand-titre">Réglages</h1>' +
'<div class="rg-carte"><div class="rg-tel" style="background:linear-gradient(160deg,' + t.c1 + ',' + t.c2 + ')"><span class="rg-tel-bloc"><i></i><i></i><i></i></span></div>' +
'<div class="rg-carte-corps"><div class="rg-modele">iPhone 17</div><div class="rg-sous">' + t.nom + '</div>' +
'<div class="rg-sous mono">' + (E.moi.numero ? numeroAffiche(E.moi.numero) : 'Numéro en attente') + '</div></div>' + badgeK(40) + '</div>' +
'<div class="rg-section">Fond d\'écran</div>' +
'<div class="rg-groupe rg-fonds' + (fonds.length > 3 ? ' quatre' : '') + '">' + fonds.map(f => vignetteFond(f, f.id === fondActif)).join('') + '</div>' +
'<div class="rg-section">Couleur de Kaven OS</div>' +
'<div class="rg-groupe rg-teintes">' + TEINTES_OS.map(x =>
'<button class="teinte' + (x.id === r.teinte ? ' choisie' : '') + '" data-a="rg-teinte" data-v="' + x.id + '"><span class="tn-rond" style="background:linear-gradient(160deg,' + x.c1 + ',' + x.c2 + ')"></span><span class="tn-nom">' + x.nom + '</span></button>'
).join('') + '</div>' +
'<div class="rg-section">Couleur du téléphone</div>' +
'<div class="rg-groupe rg-teintes">' + TEINTES.map(x =>
'<button class="teinte' + (x.id === t.id ? ' choisie' : '') + '" data-a="rg-couleur" data-v="' + x.id + '"><span class="tn-rond tel" style="background:linear-gradient(160deg,' + x.c1 + ',' + x.c2 + ')"></span><span class="tn-nom">' + x.nom + '</span></button>'
).join('') + '</div>' +
'<div class="rg-section">Sons et affichage</div>' +
'<div class="rg-groupe">' +
ligneReglage(ICO.hautParleur(18, '#fff'), 'linear-gradient(180deg,#FF8E80,#F06A5A)', 'Sons du téléphone',
'<button class="interrupteur sombre' + (r.sons ? ' on' : '') + '" role="switch" aria-checked="' + (r.sons ? 'true' : 'false') + '" aria-label="Sons du téléphone" data-a="rg-sons"><span></span></button>') +
ligneReglage(ICO.combine(17, '#fff'), 'linear-gradient(180deg,#8CEBA6,#2FB65A)', 'Mode silencieux',
'<button class="interrupteur sombre' + (E.silence ? ' on' : '') + '" role="switch" aria-checked="' + (E.silence ? 'true' : 'false') + '" aria-label="Mode silencieux" data-a="rg-silence"><span></span></button>') +
'<div class="rg-ligne rg-lum"><span class="rg-ico" style="background:linear-gradient(180deg,#FFE08F,#F2B83A)">' + ICO.soleil(18, ENCRE) + '</span>' +
'<div id="rg-curseur" class="curseur sombre" role="slider" aria-label="Luminosité" aria-valuemin="30" aria-valuemax="100" aria-valuenow="' + Math.round(lum * 100) + '"><div class="cu-plein" style="width:' + part + '"></div><div class="cu-bouton" style="left:' + part + '"></div></div></div>' +
'</div>' +
'<div class="rg-section">À propos</div>' +
'<div class="rg-groupe"><div class="rg-ligne"><span>Modèle</span><span class="rg-val">iPhone 17</span></div>' +
'<div class="rg-ligne"><span>Logiciel</span><span class="rg-val">Kaven OS 2.0</span></div>' +
'<div class="rg-ligne"><span>Mon numéro</span><span class="rg-val mono">' + (E.moi.numero ? numeroAffiche(E.moi.numero) : 'en attente') + '</span></div></div>' +
'<div class="rg-pied">Kaven OS 2.0<br>Assemblé à Kaven. Évite de l\'oublier au commissariat.</div>' +
'</div>';
const d2 = $('.rg-page', this.el);
if (d2) d2.scrollTop = haut;
this.brancherLuminosite();
},
brancherLuminosite() {
const c = $('#rg-curseur');
const poser = x => {
const r = c.getBoundingClientRect();
const k = Math.max(0, Math.min(1, (x - r.left) / Math.max(1, r.width)));
E.reglages.luminosite = Math.round((0.3 + k * 0.7) * 100) / 100;
$('.cu-plein', c).style.width = (k * 100).toFixed(1) + '%';
$('.cu-bouton', c).style.left = (k * 100).toFixed(1) + '%';
appliquerLuminosite();
};
c.addEventListener('mousedown', e => {
if (e.button !== 0) return;
e.preventDefault();
c.classList.add('actif');
poser(e.clientX);
const bouge = ev => poser(ev.clientX);
const fin = () => {
window.removeEventListener('mousemove', bouge);
window.removeEventListener('mouseup', fin);
c.classList.remove('actif');
action('reglage', { cle: 'luminosite', valeur: E.reglages.luminosite });
};
window.addEventListener('mousemove', bouge);
window.addEventListener('mouseup', fin);
});
}
});
ACTIONS['rg-couleur'] = el => {
E.reglages.couleur = el.dataset.v;
action('reglage', { cle: 'couleur', valeur: el.dataset.v });
son('clic');
Reglages.rendre();
};
ACTIONS['rg-sons'] = () => {
E.reglages.sons = !E.reglages.sons;
action('reglage', { cle: 'sons', valeur: E.reglages.sons });
son('clic');
Reglages.rendre();
};
ACTIONS['rg-fond'] = el => {
const id = el.dataset.v;
son('clic');
choisirFond(id);
action('reglage', { cle: 'fond', valeur: id });
Memoire.ecrire('fond', id);
Reglages.rendre();
};
ACTIONS['rg-teinte'] = el => {
const id = el.dataset.v;
son('clic');
choisirTeinte(id);
action('reglage', { cle: 'teinte', valeur: id });
Memoire.ecrire('teinte', id);
Reglages.rendre();
};
function contactsDepuis(v) {
return liste(v).map(c => ({ numero: chiffres(c.numero), nom: String(c.nom || '') }));
}
function rafraichirVue() {
switch (vueActive) {
case 'verrou': Verrou.rendre(); break;
case 'accueil': Accueil.rendre(); break;
case 'messages':
if (Messages.el.pageCourante === $('#msg-fil')) { Messages.rendreEntete(); Messages.rendreFil(); } else Messages.rendreListe();
break;
case 'contacts': Contacts.majPartout(); break;
case 'plans': Plans.rendreListe(); Plans.majTrajet(); Plans.dessiner(); break;
case 'reglages': Reglages.rendre(); break;
case 'recherche': Recherche.rendre(); break;
}
}
const RECEPTION = {
etat(d) {
if (d.moi) E.moi = { numero: chiffres(d.moi.numero) };
if ('banque' in d) E.joueur.banque = d.banque;
E.contacts = contactsDepuis(d.contacts);
E.conversations = liste(d.conversations).map(c => ({
numero: chiffres(c.numero),
messages: liste(c.messages).slice(-100),
non_lus: Number(c.non_lus) || 0
}));
E.lieux = liste(d.lieux).filter(l => l && typeof l.x === 'number' && typeof l.y === 'number');
E.carte = d.carte || null;
Plans.lieux();
Accueil.rendre();
rafraichirVue();
},
msg(d) {
if (d && d.refus) Messages.refus(d);
else if (d && d.msg) Messages.recevoir(d.numero, d.msg);
},
notif(d) {
const n = { app: d.app || 'systeme', titre: d.titre || '', texte: d.texte || '', t: maintenant(), neuve: true };
const filOuvert = n.app === 'messages' && vueActive === 'messages' && Messages.numero && !Messages.nouveau &&
Messages.el.pageCourante === $('#msg-fil') && (n.titre === nomDe(Messages.numero) || chiffres(n.titre) === Messages.numero);
if (filOuvert) return;
if (vueActive === 'verrou') {
E.notifs.unshift(n);
E.notifs = E.notifs.slice(0, 20);
Verrou.rendre();
} else {
Banniere.montrer(n);
if (E.ouvert) son('recu');
}
if (n.app === 'pressing') action('pressing_demande', {});
},
proposition(d) { Contacts.proposer(d); },
contacts(d) {
E.contacts = contactsDepuis(d && d.contacts ? d.contacts : d);
Contacts.majPartout();
},
pressing(d) {
if (typeof d.maintenant === 'number') E.decalage = d.maintenant - Date.now() / 1000;
Pressing.recevoir(d);
},
joueur(d) {
Object.keys(d).forEach(k => { E.joueur[k] = d[k]; });
majBarreEtat();
Verrou.rendre();
Accueil.rendrePortefeuille();
if (vueActive === 'contacts') Contacts.majPartout();
},
banque(d) {
E.joueur.banque = d && typeof d === 'object' ? d.banque : d;
Accueil.rendrePortefeuille();
},
gps(d) {
E.gps = { x: d.x, y: d.y, yaw: d.yaw, dest: d.dest || null };
Plans.recevoirGps(d);
},
hacker_trace(d) { Plans.trace(d); },
ressources(d) {
if (d.fond) poserFond(d.fond);
if (d.carte) poserCarte(d.carte);
},
ouvert(d) {
E.ouvert = !!d;
if (E.ouvert && !Demarrage.fait) {
Demarrage.fait = true;
Demarrage.lancer(1300);
}
ECRAN.classList.toggle('range', !E.ouvert);
if (!E.ouvert) RECEPTION.clavier(false);
},



clavier(d) {
if (d === true) {
const c = champVoulu;
if (c && document.body.contains(c) && document.activeElement !== c) c.focus();
return;
}
clavierActif = false;
champVoulu = null;
const a = document.activeElement;
if (a && a !== document.body && a.blur) a.blur();
},
verrouiller() {
Feuille.fermer();
Banniere.cacher();
aller('verrou');
},
reglages(d) {
Object.keys(d).forEach(k => { if (k !== 'fond' && k !== 'teinte') E.reglages[k] = d[k]; });
if (d.fond) Memoire.ecrire('fond', d.fond);
if (d.teinte) Memoire.ecrire('teinte', d.teinte);
if (d.fond && d.fond !== E.reglages.fond) choisirFond(d.fond);
if (d.teinte) choisirTeinte(d.teinte);
appliquerLuminosite();
if (vueActive === 'reglages') Reglages.rendre();
}
};
window.KT = {
recevoir(type, data) {
if (typeof data === 'string') {
try { data = JSON.parse(data); } catch (e) {   }
}
const f = RECEPTION[type];
if (!f) return;
try { f(data == null ? {} : data); } catch (e) { if (window.console) console.error('KT.recevoir ' + type, e); }
}
};
(function demarrer() {
appliquerLuminosite();
choisirTeinte(Memoire.lire('teinte') || 'sarcelle');
choisirFond(Memoire.lire('fond') || 'nuit');
Accueil.rendre();
Verrou.rendre();
aller('verrou');
if (document.fonts && document.fonts.ready) document.fonts.ready.then(() => Verre.aligner());
let essais = 0;
const demander = () => {
if (window.gmod && typeof gmod.action === 'function') {
action('demande_etat', {});
action('pressing_demande', {});
} else if (++essais < 80) setTimeout(demander, 250);
};
demander();
})();
const UR_REGLES = { majPas: 600, majParPas: 0.01, majMax: 0.1, scelles: 600, prescription: 86400, part: 0.1, delai: 600 };
function urPct(f, signe) {
const n = Math.round((Number(f) || 0) * 100);
return (signe && n > 0 ? '+' : '') + n + NBSP + '%';
}
function urMmss(s) {
s = Math.max(0, Math.ceil(s));
return Math.floor(s / 60) + ':' + pad(s % 60);
}
function urDuree(s) {
const m = Math.max(0, Math.floor(s / 60));
if (m < 60) return m + NBSP + 'min';
return Math.floor(m / 60) + NBSP + 'h' + (m % 60 ? NBSP + pad(m % 60) : '');
}
function urEnviron(n) {
n = Number(n) || 0;
return '≈' + NBSP + euros(n >= 1000 ? Math.round(n / 100) * 100 : Math.round(n));
}
function urDegradeNom(nom) {
let s = 2166136261;
for (let i = 0; i < nom.length; i++) { s ^= nom.charCodeAt(i); s = Math.imul(s, 16777619) >>> 0; }
const g = DEGRADES[(s >>> 3) % DEGRADES.length];
return 'linear-gradient(160deg,' + g[0] + ',' + g[1] + ')';
}
function urDe(nom) {
return (/^[aeiouàâéèêëîïôûù]/i.test(nom) ? 'd\'' : 'de ') + nom;
}
function urMaintenant() {
const d = new Date();
return pad(d.getDate()) + '.' + pad(d.getMonth() + 1) + ' · ' + (E.joueur.heure || (pad(d.getHours()) + ':' + pad(d.getMinutes())));
}
const UR_ICO = {
compte: '<svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true"><path d="M6 3.5h9l3 3v14H6z" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linejoin="round"/><path d="M9 11h6M9 14.5h6M9 18h3.5" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"/></svg>',
scelles: '<svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true"><path d="M3 9l18-4M3 15l18-4" stroke="currentColor" stroke-width="3" stroke-linecap="round"/><circle cx="12" cy="18.5" r="2.5" fill="none" stroke="currentColor" stroke-width="1.8"/></svg>',
signaler: '<svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true"><path d="M5 20V4.5M5 5h11l-2 4 2 4H5" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linejoin="round" stroke-linecap="round"/></svg>',
bouclier: '<svg width="26" height="26" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3l7 3v5.5c0 4.2-2.9 7.9-7 9.5-4.1-1.6-7-5.3-7-9.5V6z" fill="none" stroke="#7FE8DC" stroke-width="1.9" stroke-linejoin="round"/><path d="M9 12l2.2 2.2L15.5 10" fill="none" stroke="#7FE8DC" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"/></svg>',
coche: '<svg width="28" height="28" viewBox="0 0 24 24" aria-hidden="true"><path d="M5.5 12.5l4.2 4.2L18.5 7.8" fill="none" stroke="var(--accent)" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round"/></svg>',
alerte: '<svg width="18" height="18" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3.5l9.5 16.5h-19z" fill="none" stroke="#FF9486" stroke-width="2.1" stroke-linejoin="round"/><path d="M12 10v4.5M12 17.2v.3" stroke="#FF9486" stroke-width="2.3" stroke-linecap="round"/></svg>',
chevron: '<svg width="8" height="14" viewBox="0 0 8 14" aria-hidden="true"><path d="M1.5 1.5 6.5 7l-5 5.5" fill="none" stroke="#5A7278" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>',
loupe: '<svg width="15" height="15" viewBox="0 0 12 12" aria-hidden="true"><circle cx="5.2" cy="5.2" r="3.8" stroke="#8FA6AB" stroke-width="1.5" fill="none"/><path d="m8 8 2.6 2.6" stroke="#8FA6AB" stroke-width="1.5" stroke-linecap="round"/></svg>'
};
const Urssaf = vue('urssaf', {
appli: true,
theme: 'sombre',
onglet: 'compte',
recu: 0,
montantAffiche: null,
anim: 0,
confirme: null,          
envoi: null,             
envoiMontant: 0,
envoiMinuteur: 0,
erreur: null,            
verse: null,             
frapper: false,          
signal: null,            
joueurs: null,
joueursA: 0,
filtre: '',
minuteur: 0,
demandeA: 0,
pasDemande: -1,
entrer() {
this.demander();
if (this.onglet === 'signaler') this.demanderJoueurs();
this.montantAffiche = E.urssaf ? Number(E.urssaf.cache) || 0 : null;
this.rendre();
this.lancerMinuteur();
},
sortir() {
clearInterval(this.minuteur);
this.minuteur = 0;
cancelAnimationFrame(this.anim);
this.anim = 0;
if (!this.envoi) this.confirme = null;
const f = $('#ur-filtre');
if (f) f.blur();
},
regles() {
const r = (E.urssaf && E.urssaf.regles) || {};
const o = {};
Object.keys(UR_REGLES).forEach(k => { o[k] = Number(r[k]) > 0 ? Number(r[k]) : UR_REGLES[k]; });
return o;
},
ecoule() { return (Date.now() - this.recu) / 1000; },
restantDe(s) { return Math.max(0, (Number(s) || 0) - this.ecoule()); },
ageActuel() {
const u = E.urssaf;
return u && u.age != null && Number(u.cache) > 0 ? Number(u.age) + this.ecoule() : null;
},
delaiRestant() { return E.urssaf ? this.restantDe(E.urssaf.delation) : 0; },
demander() {
if (Date.now() - this.demandeA < 1000) return;
this.demandeA = Date.now();
action('urssaf_etat', {});
},
demanderJoueurs() {
if (Date.now() - this.joueursA < 3000) return;
this.joueursA = Date.now();
action('urssaf_joueurs', {});
},
recevoir(d) {
const avant = E.urssaf;
E.urssaf = d || null;
this.recu = Date.now();
this.pasDemande = -1;
const u = E.urssaf;
const cache = u && !u.indisponible ? Number(u.cache) || 0 : null;
if (this.confirme === 'declarer' && !(cache > 0)) this.confirme = null;
if (this.confirme === 'payer' && !(u && Number(u.reste) > 0)) this.confirme = null;
if (cache > 0) this.verse = null;
if (vueActive === 'urssaf') {
if (avant && Number(avant.cache) > 0 && cache === 0) this.frapper = true;
if (this.onglet === 'signaler' && u && !u.indisponible && avant && !avant.indisponible && !avant.moiControleur === !u.moiControleur) this.majOnglets();
else this.rendre();
if (cache != null) this.animerMontant(cache);
this.lancerMinuteur();
} else {
this.montantAffiche = cache;
}
Accueil.rendreIcones();
},
recevoirJoueurs(d) {
this.joueurs = liste(d && d.liste).filter(j => j && j.id != null);
if (vueActive === 'urssaf' && this.onglet === 'signaler') this.rendreJoueurs();
},
retour(d) {
const a = d.action;
if (a === 'declarer' || a === 'payer') {
if (this.envoi !== a) return;
clearTimeout(this.envoiMinuteur);
this.envoi = null;
this.confirme = null;
if (d.ok) {
son('envoi');
this.erreur = null;
if (a === 'declarer') this.verse = this.envoiMontant;
else this.onglet = 'compte';
} else {
this.montrerErreur(d.texte || 'Le paiement n\'est pas passé.', a === 'payer' ? 'scelles' : 'compte');
}
} else if (a === 'signaler') {
if (!this.signal || this.signal.etape !== 'envoi') return;
clearTimeout(this.signal.minuteur);
this.signal.etape = d.ok ? 'fait' : 'refus';
this.signal.texte = String(d.texte || '');
if (d.ok) this.signal.delai = Date.now();
this.rendreFeuille();
}
if (vueActive === 'urssaf') this.rendre();
},
rendre() {
if (this.appui && Date.now() - this.appuiT < 800) {
if (!this.rendreEnAttente) {
this.rendreEnAttente = true;
setTimeout(() => this.rendreDiffere(), 850);
}
return;
}
this.rendreEnAttente = false;
const el = this.el;
const actif = document.activeElement;
const garder = actif && actif.id === 'ur-filtre' ? [actif.selectionStart, actif.selectionEnd] : null;
const defile = $('.ur-page', el);
const haut = defile ? defile.scrollTop : 0;
const u = E.urssaf;
let corps;
if (!u || u.indisponible) {
corps = '<div class="ur-titre"><div><h1 class="grand-titre">URSSAF</h1><span class="ur-sous">Ton compte cotisant</span></div></div>' +
'<div class="vide">' + (u ? 'Le service ne répond pas. Réessaie dans un moment.' : 'On sort ton dossier.') + '</div>';
} else if (this.onglet === 'scelles') corps = this.htmlScelles(u);
else if (this.onglet === 'signaler') corps = this.htmlSignaler(u);
else corps = this.htmlCompte(u);
el.innerHTML = '<div class="defile page-defile ur-page ur-' + this.onglet + '"><div class="ur-pile">' + corps + '</div></div>' +
'<div class="onglets verre-vrai">' + this.htmlOnglets() + '</div>';
const d2 = $('.ur-page', el);
if (d2) d2.scrollTop = haut;
const f = $('#ur-filtre');
if (f) {
f.addEventListener('input', () => { this.filtre = f.value; this.rendreJoueurs(); });
f.addEventListener('keydown', e => { if (e.key === 'Enter') f.blur(); });
if (garder) { viser(f); f.setSelectionRange(garder[0], garder[1]); }
}
this.frapper = false;
this.tic();      
},
rendreDiffere() {
if (!this.rendreEnAttente) return;
this.appui = false;
if (vueActive === 'urssaf') this.rendre();
else this.rendreEnAttente = false;
},
majOnglets() {
const o = $('.onglets', this.el);
if (o && badgeUrssaf() !== this.badgeAffiche) o.innerHTML = this.htmlOnglets();
this.tic();
},
htmlOnglets() {
const n = badgeUrssaf();
this.badgeAffiche = n;
const b = (id, nom, pastille) => '<button class="onglet' + (this.onglet === id ? ' actif' : '') + '" data-a="ur-onglet" data-v="' + id + '">' +
UR_ICO[id] + nom + (pastille ? '<span class="pastille-nl">' + pastille + '</span>' : '') + '</button>';
return b('compte', 'Compte') + b('scelles', 'Scellés', n) + b('signaler', 'Signaler');
},
htmlCompte(u) {
const cache = Number(u.cache) || 0;
const taux = Number(u.taux) || 0.1;
const ajour = cache <= 0;
let html = '<div class="ur-titre"><div><h1 class="grand-titre">URSSAF</h1><span class="ur-sous">Ton compte cotisant</span></div>' +
'<span class="ur-taux mono">' + (u.dictature ? 'dictature · ' : '') + 'taux ' + urPct(taux) + '</span></div>';
if (u.controleur && !u.moiControleur) html += '<div class="ur-bandeau"><span class="ur-point"></span>Un contrôleur est en service en ville</div>';
const montant = this.montantAffiche != null ? this.montantAffiche : cache;
html += '<div class="ur-ticket"><div class="ur-ticket-haut"><span class="ur-etiquette">' + (ajour ? 'COMPTE À JOUR' : 'NON DÉCLARÉ') + '</span>' +
'<span class="ur-date mono">' + h(urMaintenant()) + '</span></div>' +
'<div id="ur-montant" class="ur-montant mono">' + euros(montant) + '</div>';
if (ajour) {
html += '<div class="ur-ticket-corps"><span class="ur-ajour-texte">' + (this.verse ? euros(this.verse) + ' versés à la mairie. ' : '') +
'Rien à craindre du prochain contrôle, tant que tu déclares ce qui arrive ensuite.</span></div>' +
'<div class="ur-tampon' + (this.frapper ? ' tampe' : '') + '">À JOUR</div></div>';
} else {
const r = this.regles();
const maj = Number(u.majRetard) || 0;
const part = Math.min(100, maj / r.majMax * 100);
html += '<div class="ur-ticket-corps">' +
'<div class="ur-rangee"><span class="ur-doux">Majoration de retard</span><span id="ur-maj" class="ur-maj mono">' + urPct(maj, true) + '</span></div>' +
'<div class="ur-barre"><b style="width:' + part.toFixed(1) + '%"></b><i id="ur-barre-part" style="left:' + part.toFixed(1) + '%;width:' + this.largeurTranche(maj, r) + '%"></i></div>' +
'<div class="ur-pointilles"></div>' +
'<div class="ur-rangee"><span class="ur-fort">Déclarer maintenant</span><span class="ur-cotis mono">' + euros(u.cotisation) + '</span></div>' +
(Number(u.estimation) > 0 ? '<div class="ur-rangee"><span class="ur-doux">Si un contrôleur trouve tout</span><span class="ur-risque mono">' + urEnviron(u.estimation) + '</span></div>' : '') +
'</div></div>';
html += this.htmlErreur('compte') + this.htmlAction(u, 'declarer');
}
html += '<span class="ur-devise">On ne demande pas d\'où vient l\'argent.<br>On demande notre part.</span>';
const lignes = liste(u.lignes).slice(0, 10);
if (lignes.length) {
html += '<div class="ur-liste"><span class="ur-liste-titre">Ventes pas encore déclarées</span>' + lignes.map(l =>
'<div class="ur-vente"><span class="ur-vente-heure mono">' + h(l.heure || '') + '</span><span class="ur-vente-secteur">' + h(l.secteur || 'Activité') + '</span>' +
'<span class="ur-vente-montant mono">+' + euros(l.montant) + '</span></div>').join('') + '</div>';
}
return html;
},
largeurTranche(maj, r) {
const age = this.ageActuel();
if (age == null || maj >= r.majMax - 1e-9) return '0';
return Math.min(100 - maj / r.majMax * 100, (age % r.majPas) / r.majPas * r.majParPas / r.majMax * 100).toFixed(2);
},
htmlAction(u, quoi) {
const montant = quoi === 'declarer' ? Number(u.cotisation) || 0 : Number(u.reste) || 0;
if (montant <= 0) return '';
let html;
if (this.confirme === quoi || this.envoi === quoi) {
const texte = quoi === 'declarer'
? euros(montant) + ' partent à la mairie et ton compte repart à zéro. On y va ?'
: euros(montant) + ' réglés d\'un coup, ' + (liste(u.scelles).length ? 'et tes machines repartent.' : 'et plus personne ne touche à tes machines.') + ' On y va ?';
const envoi = this.envoi === quoi;
html = '<div class="ur-confirme"><span>' + texte + '</span><div class="ur-confirme-boutons">' +
'<button class="bouton-principal" data-a="ur-confirmer" data-v="' + quoi + '"' + (envoi ? ' disabled' : '') + '>' + (envoi ? 'Paiement…' : 'Confirmer') + '</button>' +
'<button class="bouton-gris" data-a="ur-annuler"' + (envoi ? ' disabled' : '') + '>Annuler</button></div></div>';
} else {
const libelle = quoi === 'declarer' ? 'Déclarer et payer ' + euros(montant)
: 'Payer ' + euros(montant) + (liste(u.scelles).length ? ' et lever les scellés' : '');
html = '<button class="bouton-principal ur-payer" data-a="ur-demander" data-v="' + quoi + '">' + libelle + '</button>';
}
const argent = Number(E.joueur.argent);
if (isFinite(argent) && argent < montant && !this.envoi) html += '<span class="ur-aide manque">Il te manque ' + euros(montant - argent) + ' en poche.</span>';
return html;
},
montrerErreur(texte, onglet) {
this.erreur = { texte: String(texte), onglet: onglet };
clearTimeout(this.erreurMinuteur);
this.erreurMinuteur = setTimeout(() => { this.erreur = null; if (vueActive === 'urssaf') this.rendre(); }, 10000);
},
htmlErreur(onglet) {
const e = this.erreur;
if (!e || e.onglet !== onglet) return '';
return '<div class="ur-erreur">' + UR_ICO.alerte + '<span>' + h(e.texte) + '</span></div>';
},
htmlScelles(u) {
const reste = Number(u.reste) || 0;
const sc = liste(u.scelles);
const o = u.origine || null;
const sous = !reste && !sc.length ? 'Aucune machine bloquée'
: (o && o.controleur ? 'Après le contrôle ' + urDe(h(o.controleur)) + (o.heure ? ', ' + h(o.heure) : '') : 'Après ton dernier contrôle');
let html = '<div class="ur-titre"><div><h1 class="grand-titre">Scellés</h1><span class="ur-sous">' + sous + '</span></div></div>';
if (!reste && !sc.length) {
return html + '<div class="vide"><b>Tes machines tournent.</b>Pourvu que ça dure.</div>';
}
if (reste > 0) {
html += '<div class="ur-reste"><span class="ur-reste-titre">Reste dû</span><span class="ur-reste-montant mono">' + euros(reste) + '</span>' +
'<span class="ur-reste-texte">' + (sc.length
? 'Tant que ce n\'est pas payé, tes machines restent bloquées. Sans paiement, les scellés tombent tout seuls dans <span id="ur-tombent">' + urMmss(this.finScelles()) + '</span>.'
: 'Tant que ce n\'est pas payé, un contrôleur peut mettre tes machines sous scellés.') + '</span></div>';
}
if (sc.length) {
html += '<div class="ur-liste"><span class="ur-liste-titre">' + sc.length + (sc.length > 1 ? ' machines bloquées' : ' machine bloquée') + '</span>' +
sc.map((s, i) => '<div class="ur-machine"><span class="ur-ruban"></span><span class="ur-machine-corps"><span class="ur-machine-nom">' + h(s.nom || 'Machine') + '</span>' +
(s.lieu ? '<span class="ur-machine-lieu">près de : ' + h(s.lieu) + '</span>' : '') + '</span>' +
'<span class="ur-machine-reste mono" data-i="' + i + '">' + urMmss(this.restantDe(s.reste)) + '</span></div>').join('') + '</div>';
}
if (reste > 0) {
html += this.htmlErreur('scelles') + this.htmlAction(u, 'payer') +
'<span class="ur-aide">Si tu laisses filer, la part non payée reste dans ton compte : un prochain contrôle pourra la retrouver.</span>';
}
return html;
},
finScelles() {
let fin = 0;
liste(E.urssaf && E.urssaf.scelles).forEach(s => { fin = Math.max(fin, this.restantDe(s.reste)); });
return fin;
},
htmlSignaler(u) {
const r = this.regles();
const html = '<div class="ur-titre"><div><h1 class="grand-titre">Signaler</h1><span class="ur-sous">Anonyme, toujours.</span></div></div>' +
'<div class="ur-regle">' + UR_ICO.bouclier + '<span>Personne ne saura que c\'est toi. Si l\'URSSAF récupère quelque chose grâce à ton signalement, tu touches ' +
urPct(r.part) + '. Un signalement toutes les ' + Math.round(r.delai / 60) + NBSP + 'minutes.</span></div>';
if (u.moiControleur) return html + '<div class="vide">Un contrôleur ne dénonce pas : il contrôle.</div>';
return html + '<span id="ur-delai" class="ur-delai mono"></span>' +
'<label class="champ-recherche ur-champ">' + UR_ICO.loupe + '<input id="ur-filtre" type="text" aria-label="Rechercher un joueur" placeholder="Rechercher un joueur" autocomplete="off" spellcheck="false" maxlength="30" value="' + h(this.filtre) + '"></label>' +
'<div class="ur-liste"><span class="ur-liste-titre">En ville en ce moment</span><div id="ur-joueurs"></div></div>';
},
rendreJoueurs() {
const c = $('#ur-joueurs');
if (!c) return;
if (!this.joueurs) { c.innerHTML = '<div class="ur-vide-liste">On consulte le registre.</div>'; return; }
const q = this.filtre.trim().toLowerCase();
let l = this.joueurs;
if (q) l = l.filter(j => String(j.nom || '').toLowerCase().indexOf(q) >= 0);
if (!l.length) {
c.innerHTML = '<div class="ur-vide-liste">' + (q ? 'Personne ne correspond.' : 'Personne d\'autre en ville pour l\'instant.') + '</div>';
return;
}
const bloque = this.delaiRestant() > 0;
c.innerHTML = l.slice(0, 100).map(j => {
const nom = String(j.nom || '');
return '<button class="ur-joueur" data-a="ur-signaler" data-v="' + h(j.id) + '"' + (bloque ? ' disabled' : '') + '>' +
'<span class="ur-avatar" style="background:' + urDegradeNom(nom) + '">' + h(initiales(nom) || '?') + '</span>' +
'<span class="ur-joueur-corps"><span class="ur-joueur-nom">' + h(nom) + '</span>' + (j.metier ? '<span class="ur-joueur-metier">' + h(j.metier) + '</span>' : '') + '</span>' +
UR_ICO.chevron + '</button>';
}).join('');
},
rendreFeuille() {
const s = this.signal;
if (!s) return;
let html;
if (s.etape === 'fait') {
html = '<div class="ur-feuille centre"><div class="ur-rond-ok">' + UR_ICO.coche + '</div><span class="ur-feuille-titre">C\'est noté</span>' +
'<span class="ur-feuille-texte">On ne te dira pas ce qu\'on trouve. Si ça paie, tu le verras arriver sur ton compte.</span>' +
'<span id="ur-f-delai" class="ur-f-delai mono"></span>' +
'<button class="bouton-gris" data-a="feuille-fermer">Fermer</button></div>';
} else if (s.etape === 'refus') {
html = '<div class="ur-feuille centre"><span class="ur-feuille-titre">Pas cette fois</span>' +
'<span class="ur-feuille-texte">' + h(s.texte || 'Signalement impossible pour le moment.') + '</span>' +
'<button class="bouton-gris" data-a="feuille-fermer">Fermer</button></div>';
} else {
const envoi = s.etape === 'envoi';
html = '<div class="ur-feuille"><span class="ur-feuille-titre">Signaler ' + h(s.nom) + ' ?</span>' +
'<span class="ur-feuille-texte">Il ne saura jamais que c\'est toi. S\'il est en règle, il ne se passera rien, et on ne te dira rien non plus.</span>' +
'<button class="bouton-principal" data-a="ur-envoyer"' + (envoi ? ' disabled' : '') + '>' + (envoi ? 'Envoi…' : 'Envoyer le signalement') + '</button>' +
'<button class="bouton-gris" data-a="feuille-fermer"' + (envoi ? ' disabled' : '') + '>Annuler</button></div>';
}
if (Feuille.ouverte && $('#feuille-carte .ur-feuille')) $('#feuille-carte').innerHTML = html;
else if (vueActive === 'urssaf') Feuille.ouvrir(html);
else return;      
this.tic();
},
lancerMinuteur() {
clearInterval(this.minuteur);
this.minuteur = 0;
if (vueActive === 'urssaf') this.minuteur = setInterval(() => this.tic(), 1000);
},
tic() {
const u = E.urssaf;
if (!u || u.indisponible) return;
const r = this.regles();
const age = this.ageActuel();
const maj = $('#ur-maj');
if (maj) {
const m = Number(u.majRetard) || 0;
maj.textContent = urPct(m, true) + (age != null ? ' · ' + urDuree(age) : '');
const part = $('#ur-barre-part');
if (part && age != null && m < r.majMax - 1e-9) {
part.style.width = this.largeurTranche(m, r) + '%';
const pas = Math.floor(age / r.majPas);
if (pas > Math.floor((Number(u.age) || 0) / r.majPas) && this.pasDemande !== pas) {
this.pasDemande = pas;
this.demander();      
}
}
}
let fini = false;
liste(u.scelles).forEach((s, i) => {
const reste = this.restantDe(s.reste);
if (reste <= 0) fini = true;
const t = $('.ur-machine-reste[data-i="' + i + '"]', this.el);
if (t) t.textContent = urMmss(reste);
});
const tombent = $('#ur-tombent');
if (tombent) tombent.textContent = urMmss(this.finScelles());
if (fini) this.demander();
const reste = this.delaiRestant();
const delai = $('#ur-delai');
if (delai) {
const attente = reste > 0;
delai.textContent = attente ? 'Prochain signalement dans ' + urMmss(reste) : '';
if (delai.dataset.attente !== String(attente)) {
delai.dataset.attente = String(attente);
this.rendreJoueurs();
}
}
const fd = $('#ur-f-delai');
if (fd && this.signal) {
const r2 = reste > 0 ? reste : (this.signal.delai ? r.delai - (Date.now() - this.signal.delai) / 1000 : 0);
fd.textContent = r2 > 0 ? 'Prochain signalement dans ' + urMmss(r2) : '';
}
},
animerMontant(vers) {
const de = this.montantAffiche == null ? vers : this.montantAffiche;
cancelAnimationFrame(this.anim);
this.anim = 0;
if (de === vers) { this.montantAffiche = vers; return; }
const t0 = performance.now();
const el0 = $('#ur-montant');
if (el0) { el0.classList.remove('bouge'); void el0.offsetWidth; el0.classList.add(vers > de ? 'bouge' : 'baisse'); }
const pas = () => {
const k = Math.min(1, (performance.now() - t0) / 750), e = 1 - Math.pow(1 - k, 3);
this.montantAffiche = Math.round(de + (vers - de) * e);
const el = $('#ur-montant');
if (el) el.textContent = euros(this.montantAffiche);
this.anim = k < 1 ? requestAnimationFrame(pas) : 0;
};
this.anim = requestAnimationFrame(pas);
},
demanderPaiement(quoi) {
const u = E.urssaf;
if (this.envoi || !u || u.indisponible) return;
son('clic');
this.confirme = quoi;
this.erreur = null;
this.rendre();
},
confirmer(quoi) {
const u = E.urssaf;
if (this.envoi || this.confirme !== quoi || !u) return;
const montant = quoi === 'declarer' ? Number(u.cotisation) || 0 : Number(u.reste) || 0;
if (montant <= 0) return;
son('clic');
this.envoi = quoi;
this.envoiMontant = montant;
action(quoi === 'declarer' ? 'urssaf_declarer' : 'urssaf_payer', { montant: montant });
clearTimeout(this.envoiMinuteur);
this.envoiMinuteur = setTimeout(() => {
if (this.envoi !== quoi) return;
this.envoi = null;
this.confirme = null;
this.montrerErreur('Pas de réponse du service. Réessaie.', quoi === 'payer' ? 'scelles' : 'compte');
if (vueActive === 'urssaf') this.rendre();
}, 8000);
this.rendre();
},
annuler() {
if (this.envoi) return;
this.confirme = null;
this.rendre();
},
choisirJoueur(id) {
const j = (this.joueurs || []).filter(x => Number(x.id) === id)[0];
if (!j || this.delaiRestant() > 0) return;
son('clic');
this.signal = { id: Number(j.id), nom: String(j.nom || ''), etape: 'confirme' };
this.rendreFeuille();
},
envoyerSignalement() {
const s = this.signal;
if (!s || s.etape !== 'confirme') return;
s.etape = 'envoi';
action('urssaf_signaler', { id: s.id });
son('envoi');
s.minuteur = setTimeout(() => {
if (this.signal !== s || s.etape !== 'envoi') return;
s.etape = 'refus';
s.texte = 'Pas de réponse du service. Réessaie.';
this.rendreFeuille();
}, 8000);
this.rendreFeuille();
},
changerOnglet(id) {
if (id === this.onglet || ['compte', 'scelles', 'signaler'].indexOf(id) < 0) return;
if (!this.envoi) this.confirme = null;
this.onglet = id;
const f = $('#ur-filtre');
if (f) f.blur();
if (id === 'signaler' && !(E.urssaf && E.urssaf.moiControleur)) this.demanderJoueurs();
this.rendre();
const d = $('.ur-page', this.el);
if (d) d.scrollTop = 0;
}
});
Urssaf.el.addEventListener('mousedown', () => { Urssaf.appui = true; Urssaf.appuiT = Date.now(); }, true);
window.addEventListener('mouseup', () => {
if (!Urssaf.appui) return;
Urssaf.appui = false;
if (Urssaf.rendreEnAttente) setTimeout(() => Urssaf.rendreDiffere(), 0);
}, true);
ACTIONS['ur-onglet'] = el => Urssaf.changerOnglet(el.dataset.v);
ACTIONS['ur-demander'] = el => Urssaf.demanderPaiement(el.dataset.v);
ACTIONS['ur-confirmer'] = el => Urssaf.confirmer(el.dataset.v);
ACTIONS['ur-annuler'] = () => Urssaf.annuler();
ACTIONS['ur-signaler'] = el => Urssaf.choisirJoueur(Number(el.dataset.v));
ACTIONS['ur-envoyer'] = () => Urssaf.envoyerSignalement();
(function () {
const ouvert = RECEPTION.ouvert, etat = RECEPTION.etat, joueur = RECEPTION.joueur;
RECEPTION.ouvert = d => { ouvert(d); if (d && vueActive === 'urssaf') Urssaf.demander(); };
RECEPTION.etat = d => { etat(d); if (vueActive === 'urssaf') Urssaf.rendre(); };
RECEPTION.joueur = d => { joueur(d); if (vueActive === 'urssaf' && Urssaf.onglet !== 'signaler') Urssaf.rendre(); };
RECEPTION.urssaf = d => Urssaf.recevoir(d);
RECEPTION.urssaf_joueurs = d => Urssaf.recevoirJoueurs(d);
RECEPTION.urssaf_retour = d => Urssaf.retour(d || {});
let essais = 0;
const demander = () => {
if (window.gmod && typeof gmod.action === 'function') Urssaf.demander();
else if (++essais < 80) setTimeout(demander, 250);
};
demander();
})();
const PO_MIN = 6, PO_MAX = 140;
const PO_NBSP = ' ';
const PO_PERSONNE = 'Aucun policier en service pour l\'instant.';
const PO_IMAGE = /^data:image\/(jpeg|png|webp);base64,[A-Za-z0-9+\/=]+$/;
const PO_PUCES = [
{ id: 'vol', nom: 'Vol', phrase: 'Vol en cours' },
{ id: 'agression', nom: 'Agression', phrase: 'Agression en cours' },
{ id: 'arme', nom: 'Arme', phrase: 'Arme sortie' },
{ id: 'braquage', nom: 'Braquage', phrase: 'Braquage en cours' },
{ id: 'accident', nom: 'Accident', phrase: 'Accident de la route' }
];
const PO_ICO = {
repere: (t, c) => '<svg width="' + t + '" height="' + t + '" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 22s7-7.2 7-12.2A7 7 0 0 0 5 9.8C5 14.8 12 22 12 22z" fill="none" stroke="' + c + '" stroke-width="2"/><circle cx="12" cy="10" r="2.6" fill="' + c + '"/></svg>',
coche: c => '<svg width="54" height="54" viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12.5l4.5 4.5L19 7.5" fill="none" stroke="' + c + '" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></svg>',
horloge: c => '<svg width="54" height="54" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="8.2" fill="none" stroke="' + c + '" stroke-width="2.4"/><path d="M12 7.6V12l2.9 1.9" fill="none" stroke="' + c + '" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></svg>',
croix: c => '<svg width="54" height="54" viewBox="0 0 24 24" aria-hidden="true"><path d="M7.5 7.5l9 9m0-9-9 9" fill="none" stroke="' + c + '" stroke-width="3" stroke-linecap="round"/></svg>'
};
const PO_FINS = {
arrive: ['vert', PO_ICO.coche('#9BE15D'), 'L\'agent est là'],
clos: ['bleu', PO_ICO.coche('#8CC8FF'), 'Appel clos'],
expire: ['jaune', PO_ICO.horloge('#FFD166'), 'Personne n\'a répondu'],
annule: ['corail', PO_ICO.croix('#FF9486'), 'Appel annulé']
};
function poDuree(s) {
s = Math.max(0, Math.ceil(s));
if (s < 60) return s + PO_NBSP + 's';
const m = Math.floor(s / 60), r = s % 60;
return m + PO_NBSP + 'min' + (r ? PO_NBSP + pad(r) : '');
}
function poMetres(m) {
m = Math.max(0, Number(m) || 0);
if (m < 1000) return Math.max(10, Math.round(m / 10) * 10) + ' m';
return (m / 1000).toFixed(m < 10000 ? 1 : 0).replace('.', ',') + ' km';
}
function poAgent(a) {
const n = a ? [a.grade, a.nom].map(x => String(x == null ? '' : x).trim()).filter(x => x).join(' ') : '';
return n || 'L\'agent';
}
function poNettoyer(t) {
return String(t || '').replace(/[\u0000-\u001f\u007f]+/g, ' ').replace(/ {2,}/g, ' ').trim();
}
function poLongueur(t) { return Array.from(t).length; }
function poPrefixe(p) { return new RegExp('^' + p.nom + '\\s*:\\s*', 'i'); }
function poPuceDe(t) {
const bas = String(t || '').toLowerCase();
for (let i = 0; i < PO_PUCES.length; i++) {
const p = PO_PUCES[i];
if (poPrefixe(p).test(t) || bas.indexOf(p.phrase.toLowerCase()) === 0) return p;
}
return null;
}
function poSansPuce(t, p) {
const m = String(t).match(poPrefixe(p));
return (m ? t.slice(m[0].length) : t.slice(p.phrase.length)).replace(/^\s+/, '');
}
function poEmbleme(t) {
return '<svg class="po-embleme" width="' + t + '" height="' + t + '" viewBox="0 0 64 64" aria-hidden="true">' +
'<circle cx="32" cy="32" r="32" fill="url(#g-po)"/>' + DESSINS.police +
'<circle cx="32" cy="32" r="32" fill="url(#g-reflet)"/><circle cx="32" cy="32" r="31.5" fill="none" stroke="#fff" stroke-opacity=".28"/></svg>';
}
const Police = vue('police', {
appli: true,
theme: 'sombre',
d: null,                
recu: 0,                
ecran: 'ecrire',        
rendu: '',              
fin: null,              
texte: '',              
dernier: '',            
note: null,             
envoi: 0,               
annulation: 0,          
portraits: {},          
distMax: 0,             
minuteur: 0,
demandeA: 0,
entrer() {
this.demander();
if (this.ecran === 'fin' && this.fin && Date.now() - this.fin.t > 120000) this.quitterFin();
this.rendre();
clearInterval(this.minuteur);
this.minuteur = setInterval(() => this.tic(), 1000);
},
sortir() {
clearInterval(this.minuteur);
this.minuteur = 0;
const z = $('#po-texte');
if (z) z.blur();
},
demander() {
if (Date.now() - this.demandeA < 1000) return;
this.demandeA = Date.now();
action('police_etat', {});
},
attenteRestante() {
const a = this.d ? Number(this.d.attente) || 0 : 0;
return Math.max(0, a - (Date.now() - this.recu) / 1000);
},
policiers() {
return this.d && typeof this.d.policiers === 'number' ? this.d.policiers : null;
},
agent() {
const a = this.d && this.d.agent;
return a && typeof a === 'object' ? a : null;
},
portrait(a) {
const p = a && this.portraits[String(a.nom || '')];
return p && PO_IMAGE.test(p) ? p : '';
},
raison() {
if (this.envoi) return 'envoi';
if (poLongueur(poNettoyer(this.texte)) < PO_MIN) return 'court';
if (this.attenteRestante() > 0) return 'delai';
if (this.policiers() === 0) return 'personne';
return '';
},
recevoir(d) {
d = d && typeof d === 'object' ? d : {};
const avant = this.d;
const s = String(d.statut || 'libre');
if (avant && (s === 'pris' || s === 'attente') && (avant.statut === 'pris' || avant.statut === 'attente')) {
if (s === 'pris' && !d.agent && avant.statut === 'pris') d.agent = avant.agent;
if (!d.texte && avant.texte) d.texte = avant.texte;
}
const suivi = this.ecran === 'attente' || this.ecran === 'pris';
this.d = d;
E.police = d;
this.recu = Date.now();
const a = this.agent();
if (a && a.nom && typeof a.portrait === 'string' && a.portrait) this.portraits[String(a.nom)] = a.portrait.replace(/\s+/g, '');
if (s === 'attente' || s === 'pris') {
if (this.envoi) { this.texte = ''; this.finEnvoi(); }
const agentAvant = avant && avant.statut === 'pris' ? poAgent(avant.agent) : null;
if (s === 'pris' && agentAvant !== poAgent(a)) this.distMax = 0;
if (d.texte) this.dernier = String(d.texte);
this.ecran = s;
this.fin = null;
this.note = null;
} else if (s === 'refus') {
if (this.envoi) this.finEnvoi();
if (!suivi) {
this.note = d.erreur ? { genre: 'erreur', texte: String(d.erreur), t: Date.now() } : null;
if (this.ecran !== 'fin') this.ecran = 'ecrire';
}
} else if (PO_FINS[s]) {
if (suivi) {
if (s === 'annule' && this.annulation && !d.erreur) {
this.ecran = 'ecrire';
if (!this.texte) this.texte = this.dernier;
this.note = { genre: 'info', texte: 'Appel annulé.', t: Date.now() };
} else {
this.ecran = 'fin';
this.fin = { statut: s, agent: a || (avant && avant.agent) || null, erreur: d.erreur ? String(d.erreur) : '', t: Date.now() };
}
}
this.finAnnulation();
} else if (suivi) {
this.ecran = 'ecrire';
this.finAnnulation();
}
if (this.ecran !== 'attente' && this.ecran !== 'pris' && Feuille.ouverte && $('#feuille-carte .po-feuille')) Feuille.fermer();
if (vueActive === 'police') this.afficher();
},
recevoirPortrait(d) {
const nom = String(d && d.nom || '');
const url = String(d && d.portrait || '').replace(/\s+/g, '');
if (!nom || !PO_IMAGE.test(url)) return;
this.portraits[nom] = url;
if (vueActive === 'police') this.afficher();
},
finEnvoi() {
clearTimeout(this.envoiMinuteur);
this.envoi = 0;
},
finAnnulation() {
clearTimeout(this.annulationMinuteur);
this.annulation = 0;
},
cle() {
if (this.ecran === 'pris') {
const a = this.agent();
return 'pris|' + poAgent(a) + '|' + this.portrait(a).length;
}
if (this.ecran === 'fin' && this.fin) return 'fin|' + this.fin.statut;
return this.ecran === 'attente' ? 'attente' : 'ecrire';
},
afficher() {
if (this.cle() !== this.rendu) this.rendre();
else this.maj();
},
rendre() {
if (this.ecran === 'fin' && !this.fin) this.ecran = 'ecrire';
const cle = this.cle();
let html;
if (this.ecran === 'attente') html = this.htmlAttente();
else if (this.ecran === 'pris') html = this.htmlPris(this.agent());
else if (this.ecran === 'fin') html = this.htmlFin(this.fin);
else html = this.htmlEcrire();
this.el.innerHTML = html;
this.rendu = cle;
if (this.ecran === 'ecrire') this.brancherSaisie();
this.maj();
},
htmlEcrire() {
return '<div class="po-ecrire">' +
'<div class="po-haut">' + tuile('police', 46) + '<div><div class="po-titre">Police</div><div class="po-sous">secours · 24' + PO_NBSP + 'h sur 24</div></div></div>' +
'<div class="po-cellule po-saisie"><label class="po-question" for="po-texte">Qu\'est-ce qui se passe' + PO_NBSP + '?</label>' +
'<textarea id="po-texte" maxlength="' + PO_MAX + '" spellcheck="false" autocomplete="off" placeholder="Décris ce que tu vois."></textarea>' +
'<div id="po-compte" class="po-compte mono"></div></div>' +
'<div class="po-puces">' + PO_PUCES.map(p => '<button class="po-puce" data-a="po-puce" data-v="' + p.id + '">' + h(p.nom) + '</button>').join('') + '</div>' +
'<div class="po-position">' + PO_ICO.repere(16, '#8FA6AB') + 'Ta position part avec le message.</div></div>' +
'<div id="po-note" class="po-note"></div>' +
'<button id="po-appeler" class="po-principal" data-a="po-appeler">Appeler la police</button>';
},
brancherSaisie() {
const z = $('#po-texte');
if (!z) return;
z.value = this.texte;
z.addEventListener('input', () => {
if (/[\r\n]/.test(z.value)) {
const pos = z.selectionStart;
z.value = z.value.replace(/\r?\n|\r/g, ' ');
z.setSelectionRange(pos, pos);
}
this.texte = z.value;
this.maj();
});
z.addEventListener('keydown', e => {
if (e.key === 'Enter') { e.preventDefault(); z.blur(); }
});
},
htmlAttente() {
return '<div class="po-recherche"><div class="po-ondes"><i></i><i></i><i class="po-onde"></i>' + poEmbleme(70) + '</div>' +
'<div class="po-grand">On cherche un agent…</div><div id="po-prevenus" class="po-sous po-centre"></div></div>' +
'<div id="po-citation" class="po-cellule po-citation"></div>' +
'<button class="po-gris" data-a="po-annuler">Annuler l\'appel</button>';
},
htmlPris(a) {
const photo = this.portrait(a);
const visage = photo ? '<img class="po-photo" src="' + h(photo) + '" alt="">'
: '<div class="po-photo po-initiales">' + h(initiales(a && a.nom) || '17') + '</div>';
return '<div class="po-pile"><div class="po-etiquette">Ton appel est pris</div>' +
'<div class="po-cellule po-agent">' + visage + '<div class="po-nom">' + h(poAgent(a)) + '</div><div class="po-sous">arrive vers toi</div>' +
'<div id="po-distance" class="po-distance"></div><div class="po-barre"><b id="po-barre" style="width:' + this.largeurBarre() + '"></b></div></div>' +
'<div class="po-cellule po-conseil">' + PO_ICO.repere(22, '#8CC8FF') + '<span>Reste dans le coin, il a ta position en' + PO_NBSP + 'direct.</span></div></div>' +
'<button class="po-gris" data-a="po-annuler">Annuler l\'appel</button>';
},
htmlFin(f) {
const t = PO_FINS[f.statut] || PO_FINS.annule;
return '<div class="po-fin"><div class="po-rond ' + t[0] + '">' + t[1] + '</div><div class="po-grand">' + t[2] + '</div>' +
'<div id="po-fin-texte" class="po-sous po-centre"></div></div>' +
'<button class="po-gris" data-a="po-fermer">Fermer</button>';
},
texteFin(f) {
const nom = poAgent(f.agent);
if (f.statut === 'arrive') return nom + ' est à côté de toi.\nL\'appel est clos.';
if (f.statut === 'clos') return f.agent ? nom + ' a clos ton appel.' : 'La police a clos ton appel.';
if (f.statut === 'expire') {
const r = this.attenteRestante();
return 'Aucun agent n\'a pu prendre ton appel.\n' + (r > 0 ? 'Tu pourras rappeler dans ' + poDuree(r) + '.' : 'Tu peux rappeler.');
}
return f.erreur || 'Ton appel a été annulé.';
},
maj() {
const d = this.d || {};
if (this.rendu === 'ecrire') {
const n = poLongueur(poNettoyer(this.texte));
const c = $('#po-compte');
if (c) {
c.textContent = n + ' / ' + PO_MAX;
c.classList.toggle('court', n > 0 && n < PO_MIN);
}
const actif = poPuceDe(this.texte);
$$('.po-puce', this.el).forEach(b => b.classList.toggle('actif', !!actif && b.dataset.v === actif.id));
this.majNote();
const b = $('#po-appeler');
if (b) {
b.disabled = !!this.raison();
const l = this.envoi ? 'Appel en cours…' : 'Appeler la police';
if (b.textContent !== l) b.textContent = l;
}
} else if (this.rendu === 'attente') {
const n = Number(d.notifies);
const p = $('#po-prevenus');
if (p) p.textContent = n > 0 ? n + (n > 1 ? ' policiers en service ont reçu ton appel.' : ' policier en service a reçu ton appel.')
: 'Les policiers en service ont reçu ton appel.';
const q = $('#po-citation');
if (q) {
const t = String(d.texte || this.dernier || '');
q.textContent = t ? '«' + PO_NBSP + t + PO_NBSP + '»' : '';
q.style.display = t ? '' : 'none';
}
} else if (this.rendu.indexOf('pris') === 0) {
const el = $('#po-distance');
if (el) el.textContent = typeof d.distance === 'number' ? poMetres(d.distance) : '';
const barre = $('#po-barre');
if (barre) barre.style.width = this.largeurBarre();
} else if (this.rendu.indexOf('fin') === 0 && this.fin) {
const t = $('#po-fin-texte');
const x = this.texteFin(this.fin);
if (t && t.textContent !== x) t.textContent = x;
}
const g = $('.po-gris[data-a="po-annuler"]', this.el);
if (g) {
g.disabled = !!this.annulation;
const l = this.annulation ? 'Annulation…' : 'Annuler l\'appel';
if (g.textContent !== l) g.textContent = l;
}
},
largeurBarre() {
const dist = this.d && typeof this.d.distance === 'number' ? this.d.distance : null;
if (dist != null) this.distMax = Math.max(this.distMax, dist);
return (dist != null && this.distMax > 0 ? Math.max(4, (1 - dist / this.distMax) * 100) : 4).toFixed(1) + '%';
},
majNote() {
const el = $('#po-note');
if (!el) return;
const parts = [];
let ton = 'bleu';
const note = this.note && Date.now() - this.note.t < 8000 ? this.note : null;
if (note) {
parts.push(note.texte);
if (note.genre === 'erreur') ton = 'corail';
}
if (!this.envoi) {
const r = this.attenteRestante();
if (r > 0) parts.push(('Tu pourras rappeler dans ' + poDuree(r) + '.').replace(/ /g, PO_NBSP));
else if (this.policiers() === 0 && parts.indexOf(PO_PERSONNE) < 0) {
parts.push(PO_PERSONNE);
if (ton !== 'corail') ton = 'jaune';
}
}
const texte = parts.join(' ');
if (el.textContent !== texte) el.textContent = texte;
el.className = 'po-note ' + ton;
},
tic() {
if (vueActive !== 'police') {
clearInterval(this.minuteur);
this.minuteur = 0;
return;
}
if (E.ouvert && Date.now() - this.demandeA > 15000) this.demander();
this.maj();
},
puce(id) {
const p = PO_PUCES.filter(x => x.id === id)[0];
if (!p) return;
son('clic');
let t = this.texte;
const actif = poPuceDe(t);
if (actif) t = poSansPuce(t, actif);
if (!actif || actif.id !== id) t = t.trim() ? p.nom + PO_NBSP + ': ' + t.trim() : p.phrase;
this.texte = Array.from(t).slice(0, PO_MAX).join('');
const z = $('#po-texte');
if (z) z.value = this.texte;
this.maj();
},
appeler() {
if (this.raison()) return;
const t = poNettoyer(this.texte);
son('envoi');
this.envoi = Date.now();
this.note = null;
this.dernier = t;
action('police_appeler', { texte: t });
clearTimeout(this.envoiMinuteur);
this.envoiMinuteur = setTimeout(() => {
if (!this.envoi) return;
this.envoi = 0;
this.note = { genre: 'erreur', texte: 'Pas de réponse. Réessaie dans un moment.', t: Date.now() };
if (vueActive === 'police') this.maj();
}, 8000);
const z = $('#po-texte');
if (z) z.blur();
this.maj();
},
demanderAnnulation() {
if (this.annulation || (this.ecran !== 'attente' && this.ecran !== 'pris')) return;
son('clic');
Feuille.ouvrir('<div class="po-feuille"><span class="po-feuille-titre">Annuler ton appel' + PO_NBSP + '?</span>' +
'<span class="po-feuille-texte">' + (this.ecran === 'pris' ? 'L\'agent qui arrive fera demi-tour.' : 'Les policiers ne le verront plus.') + '</span>' +
'<button class="bouton-danger" data-a="po-annuler-oui">Annuler l\'appel</button>' +
'<button class="bouton-gris" data-a="feuille-fermer">Garder l\'appel</button></div>');
},
annuler() {
Feuille.fermer();
if (this.annulation || (this.ecran !== 'attente' && this.ecran !== 'pris')) return;
son('clic');
this.annulation = Date.now();
action('police_annuler', {});
clearTimeout(this.annulationMinuteur);
this.annulationMinuteur = setTimeout(() => {
if (!this.annulation) return;
this.annulation = 0;
this.demandeA = 0;
this.demander();
if (vueActive === 'police') this.maj();
}, 8000);
this.maj();
},
fermer() {
son('clic');
this.quitterFin();
this.rendre();
},
quitterFin() {
const f = this.fin;
if (f && (f.statut === 'expire' || f.statut === 'annule') && !this.texte) this.texte = this.dernier;
this.fin = null;
this.ecran = 'ecrire';
}
});
ACTIONS['po-puce'] = el => Police.puce(el.dataset.v);
ACTIONS['po-appeler'] = () => Police.appeler();
ACTIONS['po-annuler'] = () => Police.demanderAnnulation();
ACTIONS['po-annuler-oui'] = () => Police.annuler();
ACTIONS['po-fermer'] = () => Police.fermer();
(function () {
const ouvert = RECEPTION.ouvert;
RECEPTION.ouvert = d => { ouvert(d); if (d && vueActive === 'police') Police.demander(); };
RECEPTION.police = d => Police.recevoir(d);
RECEPTION.police_portrait = d => Police.recevoirPortrait(d);
})();
const CP_NBSP = ' ';
const CP_IMAGE = /^data:image\/(jpeg|png|webp);base64,[A-Za-z0-9+\/=]+$/;
const CP_M = 0.01905;
const CP_SONDE = 5000;          
const CP_FRAIS = 2500;          
const CP_FIN_VIEILLE = 120000;  
const CP_PORTRAITS_MAX = 30;    
const CP_ETATS = { menotte: 'menotté', prison: 'en cellule', mort: 'à terre' };
const CP_ICO = {
repere: '<svg width="12" height="12" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 22s7-7.2 7-12.2A7 7 0 0 0 5 9.8C5 14.8 12 22 12 22z" fill="#96D6CE"/><circle cx="12" cy="10" r="2.6" fill="#0F1F25"/></svg>',
gps: '<svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 22s7-7.2 7-12.2A7 7 0 0 0 5 9.8C5 14.8 12 22 12 22z" fill="none" stroke="#FFB547" stroke-width="2"/><circle cx="12" cy="10" r="2.6" fill="#FFB547"/></svg>',
menottes: '<svg width="24" height="18" viewBox="0 0 26 18" aria-hidden="true"><circle cx="7" cy="10" r="4.6" fill="none" stroke="#FFB547" stroke-width="2.4"/><circle cx="19" cy="10" r="4.6" fill="none" stroke="#FFB547" stroke-width="2.4"/><path d="M11.5 9h3" stroke="#FFB547" stroke-width="2.2"/></svg>',
epingle: '<svg class="cp-epingle" width="30" height="38" viewBox="0 0 34 44" aria-hidden="true"><path d="M17 2C8.6 2 2.5 8.3 2.5 16.3 2.5 26.6 17 41 17 41s14.5-14.4 14.5-24.7C31.5 8.3 25.4 2 17 2z" fill="#FFB547" stroke="#fff" stroke-width="2.4"/><circle cx="17" cy="16.3" r="5.4" fill="#2B1600"/></svg>'
};
const CP_PASTILLES = {
bouclier: ['#3D8BFF', '<path d="M20 10l7 2.6v5.3c0 4.4-3 7.9-7 9.6-4-1.7-7-5.2-7-9.6v-5.3z" fill="#EEF5F4"/>'],
menottes: ['#FFB547', '<circle cx="14" cy="20.5" r="4.4" fill="none" stroke="#2B1600" stroke-width="2.4"/><circle cx="26" cy="20.5" r="4.4" fill="none" stroke="#2B1600" stroke-width="2.4"/><path d="M18.4 19.6h3.2" stroke="#2B1600" stroke-width="2.2"/>'],
viseur: ['#F06A5A', '<circle cx="20" cy="20" r="5.6" fill="none" stroke="#fff" stroke-width="2.4"/><path d="M20 10.5v5M20 24.5v5M10.5 20h5M24.5 20h5" stroke="#fff" stroke-width="2.4" stroke-linecap="round"/>'],
coche: ['#9BE15D', '<path d="M13.5 20.5l4.3 4.3 8.7-9.1" fill="none" stroke="#12260A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>'],
]=]

