-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_web_2.lua

KvnMairie = KvnMairie or {} KvnMairie.Web = KvnMairie.Web or {} KvnMairie.Web[2] = [==[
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" alt="Kaven">
			<div class="pile">
				<span class="marque-titre">Mairie</span>
				<span class="marque-sous">de Kaven</span>
			</div>
		</div>

		<div class="maire">
			<div id="portrait" class="portrait"><span id="initiales"></span></div>
			<div class="pile maire-texte">
				<span id="maire-nom" class="maire-nom"></span>
				<span id="puce-regime" class="puce-regime"></span>
			</div>
		</div>

		<div id="onglets" class="onglets"></div>

		<div class="ressort"></div>
		<div class="bas-barre">
			<button id="demission" class="demission" type="button">Démissionner</button>
			<span class="aide-echap">Échap pour se lever</span>
		</div>
	</nav>

	<main id="principal">
		<header class="entete">
			<div class="pile titres">
				<span id="titre" class="titre"></span>
				<span id="sous-titre" class="sous-titre"></span>
			</div>
			<div class="ressort"></div>
			<span id="mandat" class="mandat"></span>
			<span id="horloge" class="horloge"></span>
		</header>

		<div id="toast" class="toast" role="status" aria-live="polite"><span class="toast-puce"></span><span id="toast-texte"></span></div>

		
		<section id="v-accueil" class="vue vue-accueil">
			<div class="grille-3">
				<div class="carte g6">
					<span class="surtitre">COFFRE DE LA MAIRIE</span>
					<span id="a-coffre" class="gros or"></span>
					<div class="jauge m6"><div id="a-coffre-jauge" class="jauge-plein or-fond"></div></div>
					<span id="a-coffre-note" class="note"></span>
				</div>
				<div class="carte g6">
					<span class="surtitre">PROCHAIN VERSEMENT</span>
					<span id="a-versement" class="gros"></span>
					<span id="a-versement-note" class="note m6"></span>
				</div>
				<div class="carte g6">
					<span class="surtitre">RECETTES DE L'HEURE</span>
					<span id="a-recettes" class="gros"></span>
					<div id="a-barres" class="barres"></div>
					<span id="a-recettes-note" class="note m6">Impôts prélevés sur la dernière heure</span>
				</div>
			</div>
			<div class="grille-5 remplit">
				<div class="carte g12 span-3">
					<span class="surtitre">CE QUI RAPPORTE</span>
					<div id="a-rapporte" class="pile g12"></div>
				</div>
				<div class="carte g14 span-2">
					<span class="surtitre">EN VILLE</span>
					<div class="ligne-info"><span>Couvre-feu</span><span id="a-couvre-feu" class="fort"></span></div>
					<div class="ligne-info"><span>Lois en vigueur</span><span id="a-lois" class="fort"></span></div>
					<div class="ligne-info"><span>Gendarmes en service</span><span id="a-policiers" class="fort"></span></div>
					<div class="filet"></div>
					<span class="note-60">Tes gardes</span>
					<div id="a-gardes" class="pile g14"></div>
				</div>
			</div>
		</section>

		
		<section id="v-impots" class="vue vue-impots">
			<div class="bandeau">
				<svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="6.6" r="2.1" fill="#7FE8DC"/><path d="M12 11v7.2" stroke="#7FE8DC" stroke-width="3.2" stroke-linecap="round"/></svg>
				<span id="i-note" class="bandeau-texte"></span>
				<span class="note-60 t14">Recettes estimées</span>
				<span id="i-total" class="bandeau-total"></span>
			</div>
			<div id="i-liste" class="defile i-liste"></div>
		</section>

		
		<section id="v-arretes" class="vue vue-arretes">
			<div class="carte g10 span-3">
				<div class="ligne-titre"><span class="surtitre ressort">LOIS DE LA VILLE</span><span id="l-compte" class="note-50"></span></div>
				<div id="l-liste" class="defile l-liste"></div>
				<div class="l-ajout">
					<label for="nouvelle-loi" class="cache">Nouvelle loi</label>
					<input id="nouvelle-loi" class="champ" type="text" maxlength="120" placeholder="Écris une nouvelle loi…" autocomplete="off" spellcheck="false">
					<button id="l-ajouter" class="bouton sarcelle" type="button">Ajouter</button>
				</div>
			</div>

			<div class="pile g16 span-2">
				<div class="carte g10">
					<div class="ligne-titre g12">
						<span class="surtitre ressort">COUVRE-FEU</span>
						<button id="cf-bouton" class="interrupteur" type="button" aria-label="Couvre-feu" aria-pressed="false"><span></span></button>
					</div>
					<span id="cf-texte" class="texte-70"></span>
				</div>
				<div class="carte g10">
					<label for="annonce" class="surtitre">ANNONCE À LA VILLE</label>
					<textarea id="annonce" class="champ zone" maxlength="200" placeholder="Ce que tout le monde doit savoir, en une phrase." spellcheck="false"></textarea>
					<button id="an-diffuser" class="bouton doux fin-droite" type="button">Diffuser</button>
				</div>
				<div class="carte loterie">
					<div class="pile g2 ressort">
						<span class="surtitre">LOTERIE</span>
						<span class="note-60 t14 lot-ligne">Ticket à<span class="lot-prix">
								<button id="lot-moins" class="lot-fleche" type="button" aria-label="Ticket moins cher"><svg width="10" height="10" viewBox="0 0 10 10" aria-hidden="true"><path d="M6.5 1.5 3 5l3.5 3.5" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg></button>
								<span id="lot-montant"></span>
								<button id="lot-plus" class="lot-fleche" type="button" aria-label="Ticket plus cher"><svg width="10" height="10" viewBox="0 0 10 10" aria-hidden="true"><path d="M3.5 1.5 7 5 3.5 8.5" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg></button>
							</span>, un gagnant tiré au sort</span>
					</div>
					<button id="lot-lancer" class="bouton or-bouton" type="button">Lancer</button>
				</div>
			</div>
		</section>

		
		<section id="v-securite" class="vue vue-securite">
			<div class="carte g12 min0">
				<span class="surtitre">AVIS DE RECHERCHE</span>
				<label for="cherche" class="cache">Chercher un joueur</label>
				<input id="cherche" class="champ h44" type="text" placeholder="Chercher un joueur…" autocomplete="off" spellcheck="false">
				<div id="s-joueurs" class="defile s-joueurs"></div>
				<label for="motif" class="cache">Motif</label>
				<input id="motif" class="champ h44" type="text" maxlength="60" placeholder="Motif : braquage de la supérette" autocomplete="off" spellcheck="false">
				<button id="s-avis" class="bouton corail h46" type="button"></button>
			</div>
			<div class="pile g16">
				<div class="carte g12">
					<span class="surtitre">PRIME À LA POLICE</span>
					<div class="prime-haut"><span id="p-montant" class="prime-montant"></span><span class="note-60 t14">pris dans le coffre</span></div>
					<input id="p-curseur" type="range" min="1000" max="60000" step="1000" value="30000" aria-label="Montant de la prime">
					<span id="p-detail" class="texte-70 t15"></span>
					<button id="p-verser" class="bouton or-bouton debut h42" type="button">Verser la prime</button>
				</div>
				<div class="carte g12">
					<span id="g-titre" class="surtitre"></span>
					<div id="g-liste" class="pile g12"></div>
				</div>
			</div>
		</section>

		
		<section id="v-regime" class="vue vue-regime">
			<div class="grille-2 remplit g18">
				<div id="r-demo" class="carte-regime">
					<div class="ligne-titre g12">
						<span class="regime-nom ressort">Démocratie</span>
						<span id="r-demo-badge" class="badge sarcelle-fond">En vigueur</span>
					</div>
					<span class="regime-accroche">La ville te laisse tranquille tant que tu restes raisonnable.</span>
					<div id="r-demo-points" class="pile g12 m6"></div>
					<div class="ressort"></div>
					<div class="regime-pied">
						<span class="surtitre">RECETTES AU MAXIMUM</span>
						<span id="r-demo-recettes" class="regime-recettes"></span>
						<span id="r-demo-tenue" class="note-60 t15"></span>
					</div>
				</div>
				<div id="r-dicta" class="carte-regime">
					<div class="ligne-titre g12">
						<span class="regime-nom ressort">Dictature</span>
						<span id="r-dicta-badge" class="badge corail-fond">En vigueur</span>
					</div>
					<span class="regime-accroche">Ça rapporte beaucoup plus. Et tout le monde veut ta place.</span>
					<div id="r-dicta-points" class="pile g12 m6"></div>
					<div class="ressort"></div>
					<div class="regime-pied">
						<span class="surtitre">RECETTES AU MAXIMUM</span>
						<span id="r-dicta-recettes" class="regime-recettes"></span>
						<span id="r-dicta-tenue" class="note-60 t15"></span>
					</div>
				</div>
			</div>
			<div class="regime-bas">
				<span id="r-note" class="note-60 t15 ressort"></span>
				<button id="r-bouton" class="bouton-regime" type="button"></button>
			</div>
		</section>
	</main>
</div>

<script>

'use strict';


const E = {
	pret: false,
	decalage: 0,               
	regime: 1,                 
	plafond: 20,
	maire: { nom: '' },
	mandatDepuis: null,
	changementRegimeA: 0,
	dictaturePossibleA: 0,     
	impots: {},
	metiers: [],               
	categories: [],            
	paie: 160,
	tresor: { enAttente: 0, coffre: 0, coffreMax: 2000000, prochainVersement: 0, ouvrableA: 0, recettesHeure: 0, historique: null },
	lois: [],                  
	loisMax: 12,
	couvreFeu: false,
	joueurs: [],               
	policiers: 0,
	gardes: [],                
	primePossibleA: 0,
	gele: false,
	recettesEstimees: null,    
	loterie: { min: 30, max: 250 },
	config: {
		dotation: 20000, bonus: 1.5, delaiOuverture: 3600, delaiRegime: 600,
		plafondDemo: 20, plafondDicta: 100, gardesDemo: 2, gardesDicta: 4,
		armeDemo: "d'un USP-S", armeDicta: "d'une M4A1-S", giletDemo: 50, giletDicta: 100,
		rayonEscorte: 700, primeMin: 1000, primeMax: 100000,
		loiMax: 120, annonceMax: 200, motifMax: 60, uniteMetre: 0.01905,
		tenueDemo: 'costume noir', tenueDicta: "tenue d'intervention"
	}
};

const NBSP = ' ';

function $(sel, racine) { return (racine || document).querySelector(sel); }
function $$(sel, racine) { return Array.prototype.slice.call((racine || document).querySelectorAll(sel)); }

function h(t) {
	return String(t == null ? '' : t).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
}


function liste(v) {
	if (Array.isArray(v)) return v;
	if (v && typeof v === 'object') return Object.keys(v).sort((a, b) => Number(a) - Number(b)).map(k => v[k]);
	return [];
}

function nombre(v, defaut) {
	const n = Number(v);
	return isFinite(n) ? n : (defaut || 0);
}

function action(nom, obj) {
	try {
		if (window.gmod && typeof gmod.action === 'function') gmod.action(nom, JSON.stringify(obj || {}));
	} catch (e) {   }
}

function son(nom) {
	try {
		if (window.gmod && typeof gmod.son === 'function') gmod.son(nom);
	} catch (e) {   }
}

function milliers(n) {
	return String(Math.abs(Math.round(nombre(n)))).replace(/\B(?=(\d{3})+(?!\d))/g, NBSP);
}

function euros(n) {
	return (nombre(n) < 0 ? '-' : '') + milliers(n) + NBSP + '$';   
}


function maintenant() { return Date.now() / 1000 + E.decalage; }
function reste(t) { return Math.max(0, Math.ceil(nombre(t) - maintenant())); }

function pad(n) { return (n < 10 ? '0' : '') + n; }


function duree(s, haut) {
	s = Math.max(0, Math.round(s));
	if (s < 60) return s + NBSP + 's';
	const m = haut ? Math.ceil(s / 60) : Math.floor(s / 60);
	if (m < 60) return m + NBSP + 'min';
	const hh = Math.floor(m / 60), mm = m % 60;
	return mm ? hh + NBSP + 'h' + NBSP + pad(mm) : hh + NBSP + 'h';
}


function chrono(s) {
	s = Math.max(0, Math.round(s));
	const hh = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60), sec = s % 60;
	return hh ? hh + ':' + pad(m) + ':' + pad(sec) : pad(m) + ':' + pad(sec);
}

function metres(u) {
	const m = Math.max(0, nombre(u)) * E.config.uniteMetre;
	if (m >= 1000) return (Math.round(m / 100) / 10).toString().replace('.', ',') + NBSP + 'km';
	return Math.round(m) + NBSP + 'm';
}


function plat(t) {
	return String(t || '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
}


function longueur(t) { return Array.from(String(t || '')).length; }

function dicta() { return E.regime === 2; }


const COULEURS_CAT = {
	'service public': '#4EA8F0', 'police': '#8CC8FF', 'légal': '#22C9BE', 'legal': '#22C9BE',
	'farm légal': '#9BE15D', 'farm legal': '#9BE15D', 'farm illégal': '#FF9F43', 'farm illegal': '#FF9F43',
	'criminels': '#F06A5A', 'gouvernement': '#FFD166'
};
const TEINTES_RESERVE = ['#B79CFF', '#7FE8DC', '#FF8FB1', '#C8E86B', '#6FD3FF', '#FFB86B'];
function couleurCategorie(nom) {
	const cle = String(nom || '').toLowerCase().trim();
	if (COULEURS_CAT[cle]) return COULEURS_CAT[cle];
	const c = E.categories.filter(x => x.nom === nom)[0];
	if (c && c.couleur) return c.couleur;
	let s = 0;
	for (let i = 0; i < cle.length; i++) s = (s * 31 + cle.charCodeAt(i)) >>> 0;
	return TEINTES_RESERVE[s % TEINTES_RESERVE.length];
}


function parHeure(m, taux) {
	const paies = 3600 / Math.max(1, nombre(E.paie, 160));
	return nombre(m.effectif) * nombre(m.salaire) * paies * nombre(taux) / 100;
}


function tauxDe(commande) { return Impots.taux(commande); }


let minuterieToast = null;
function toast(texte, erreur) {
	const t = $('#toast');
	$('#toast-texte').textContent = texte;
	t.classList.toggle('erreur', !!erreur);
	t.classList.add('visible');
	clearTimeout(minuterieToast);
	minuterieToast = setTimeout(() => t.classList.remove('visible'), erreur ? 4200 : 2600);
	son(erreur ? 'erreur' : 'ok');
}




const Attente = {
	liste: {},
	poser(cle, info) {
		this.liste[cle] = { t: Date.now(), info: info || {} };
		rendreTout();
	},
	a(cle) { return !!this.liste[cle]; },
	lever(cle) {
		const x = this.liste[cle];
		delete this.liste[cle];
		return x;
	},
	
	leverAction(nomAction) {
		const levees = [];
		Object.keys(this.liste).forEach(k => {
			if (k === nomAction || k.indexOf(nomAction + ':') === 0) { levees.push(this.liste[k]); delete this.liste[k]; }
		});
		return levees;
	},
	purger() {
		let change = false;
		Object.keys(this.liste).forEach(k => {
			if (Date.now() - this.liste[k].t > 5000) {
				delete this.liste[k];
				change = true;
				if (k === 'loi_ajouter') Arretes.rendreTexte(k);
			}
		});
		return change;
	}
};


function envoyer(nom, donnees, cleAttente, info) {
	action(nom, donnees || {});
	son('clic');
	if (cleAttente) Attente.poser(cleAttente, info);
}

</script>
<script>


const ICONES = {
	accueil: 'M4 11.5L12 5l8 6.5M6.5 10v9h11v-9',
	impots: 'M6 4.5h12v15l-3-2-3 2-3-2-3 2zM9 9h6M9 12.5h6',
	arretes: 'M7 4.5h8l3 3v12H7zM15 4.5v3h3M10 12h5M10 15.5h5',
	securite: 'M12 3.8l6.8 2.6v5c0 4.4-2.9 7.6-6.8 9-3.9-1.4-6.8-4.6-6.8-9v-5z',
	regime: 'M5 10.5h14M6.5 10.5V18M10 10.5V18M14 10.5V18M17.5 10.5V18M4.5 19.5h15M12 4.2l7.5 4H4.5z'
};
const ONGLETS = [
	['accueil', 'Tableau de bord', 'Ce que la ville te rapporte, en direct'],
	['impots', 'Impôts', 'Un taux par métier, prélevé sur chaque paie'],
	['arretes', 'Arrêtés', 'Lois, couvre-feu, annonces et loterie'],
	['securite', 'Sécurité', 'Avis de recherche, police et gardes'],
	['regime', 'Régime', 'Comment tu tiens la ville']
];

let ongletActif = 'accueil';

const Cadre = {
	construire() {
		$('#onglets').innerHTML = ONGLETS.map(o =>
			'<button class="onglet" type="button" data-onglet="' + o[0] + '">' +
			'<svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true"><path d="' + ICONES[o[0]] + '" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/></svg>' +
			'<span>' + h(o[1]) + '</span></button>').join('');
		$('#onglets').addEventListener('click', e => {
			const b = e.target.closest('[data-onglet]');
			if (b) Cadre.ouvrir(b.getAttribute('data-onglet'));
		});
		$('#demission').addEventListener('click', () => Cadre.demission());
		
		document.addEventListener('click', e => {
			const l = e.target.closest('[data-aller]');
			if (l) Cadre.ouvrir(l.getAttribute('data-aller'));
		});
		Cadre.ouvrir('accueil', true);
	},

	ouvrir(id, silencieux) {
		if (!ONGLETS.some(o => o[0] === id)) return;
		ongletActif = id;
		$$('.onglet').forEach(b => b.classList.toggle('actif', b.getAttribute('data-onglet') === id));
		$$('.vue').forEach(v => v.classList.toggle('active', v.id === 'v-' + id));
		const o = ONGLETS.filter(x => x[0] === id)[0];
		$('#titre').textContent = o[1];
		$('#sous-titre').textContent = o[2];
		if (!silencieux) son('onglet');
		rendreTout();
	},

	rendre() {
		const nom = E.maire && E.maire.nom ? E.maire.nom : '';
		$('#maire-nom').textContent = nom;
		const lettres = nom.replace(/[_\-.]+/g, ' ').trim().split(/\s+/).filter(Boolean);
		$('#initiales').textContent = ((lettres[0] || '?')[0] + (lettres[1] ? lettres[1][0] : '')).toUpperCase();
		const p = $('#puce-regime');
		p.textContent = dicta() ? 'Dictature' : 'Démocratie';
		p.classList.toggle('dicta', dicta());
		Cadre.horloge();
	},

	
	horloge() {
		const d = new Date(maintenant() * 1000);
		$('#horloge').textContent = pad(d.getHours()) + ':' + pad(d.getMinutes());
		const debut = nombre(E.mandatDepuis);
		$('#mandat').textContent = debut > 0 ? 'Mandat depuis ' + duree(Math.max(60, maintenant() - debut)) : '';
	},

	portrait(dataURL) {
		const p = $('#portrait');
		if (!dataURL) return;
		p.style.backgroundImage = 'url("' + dataURL + '")';
		p.classList.add('photo');
	},

	
	demission() {
		const b = $('#demission');
		if (b.classList.contains('arme')) {
			clearTimeout(Cadre.minuterieDemission);
			b.classList.remove('arme');
			b.textContent = 'Démissionner';
			envoyer('demission', {}, 'demission');
			return;
		}
		b.classList.add('arme');
		b.textContent = 'Sûr ? Clique encore pour partir';
		son('clic');
		Cadre.minuterieDemission = setTimeout(() => {
			b.classList.remove('arme');
			b.textContent = 'Démissionner';
		}, 4000);
	}
};


function taille(largeur, hauteur, zoom) {
	document.documentElement.style.zoom = zoom || 1;
	const o = $('#ordi');
	o.style.width = Math.round(largeur || 1600) + 'px';
	o.style.height = Math.round(hauteur || 900) + 'px';
}

</script>
<script>



function majHTML(el, html) {
	if (el.__html === html) return;
	el.__html = html;
	el.innerHTML = html;
}
function majTexte(el, t) { if (el.textContent !== t) el.textContent = t; }

function gardeLoin(g) { return g.distance == null || nombre(g.distance) > nombre(E.config.rayonEscorte, 700); }
function distanceGarde(g) { return g.distance == null ? 'hors de vue' : 'à ' + metres(g.distance); }

const Accueil = {
	rendre() {
		const T = E.tresor || {};
		
		majTexte($('#a-coffre'), euros(T.coffre));
		const r = reste(T.ouvrableA);
		const total = Math.max(1, nombre(E.config.delaiOuverture, 3600));
		$('#a-coffre-jauge').style.width = Math.round(100 * Math.min(1, Math.max(0, 1 - r / total))) + '%';
		let note = r > 0 ? 'Ouvrable dans ' + duree(r, true) : (dicta() ? 'Ouvrable maintenant : il sort en sac de billets' : 'Ouvrable maintenant, tout part dans ta poche');
		if (nombre(T.coffreMax) > 0 && nombre(T.coffre) >= nombre(T.coffreMax)) note = 'Plein. ' + note;
		majTexte($('#a-coffre-note'), note);

		
		majTexte($('#a-versement'), chrono(reste(T.prochainVersement)));
		const attendu = (nombre(T.enAttente) + nombre(E.config.dotation)) * (dicta() ? nombre(E.config.bonus, 1) : 1);
		majHTML($('#a-versement-note'), '<b>+' + h(euros(attendu)) + '</b> attendus : ' +
			(dicta() ? 'impôts et dotation, bonus compris' : "impôts et dotation de l'État"));

		
		majTexte($('#a-recettes'), euros(T.recettesHeure));
		const barres = $('#a-barres');
		barres.style.display = T.historique == null ? 'none' : '';
		$('#a-recettes-note').style.display = T.historique == null ? '' : 'none';
		const hist = liste(T.historique).map(x => Math.max(0, nombre(x))).slice(-12);
		while (hist.length < 12) hist.unshift(0);
		const max = Math.max.apply(null, hist) || 1;
		majHTML(barres, hist.map((v, i) =>
			'<div class="' + (i === 11 ? 'derniere' : '') + '" style="height:' + Math.max(4, Math.round(30 * v / max)) + 'px"></div>').join(''));

		Accueil.rapporte();

		
		majTexte($('#a-couvre-feu'), E.couvreFeu ? 'Oui' : 'Non');
		majTexte($('#a-lois'), String(E.lois.length));
		majTexte($('#a-policiers'), String(nombre(E.policiers)));
		const gardes = E.gardes.slice(0, 4);
		majHTML($('#a-gardes'), gardes.length ? gardes.map(g =>
			'<div class="garde"><span class="garde-point' + (gardeLoin(g) ? ' loin' : '') + '"></span>' +
			'<span class="garde-nom">' + h(g.nom) + '</span><span class="garde-dist">' + h(distanceGarde(g)) + '</span></div>').join('')
			: '<span class="sans">Personne ne te protège pour l\'instant.</span>');
	},

	
	rapporte() {
		const lignes = E.metiers.map(m => {
			const taux = tauxDe(m.commande);
			return { m, taux, h: parHeure(m, taux) };
		}).filter(l => l.h > 0).sort((a, b) => b.h - a.h).slice(0, 5);
		if (!lignes.length) {
			const aucun = E.metiers.every(m => tauxDe(m.commande) === 0);
			majHTML($('#a-rapporte'), '<div class="vide"><span>' +
				(aucun ? "Aucun impôt pour l'instant. Tant que les taux restent à 0 %, le coffre ne vit que de la dotation."
					: 'Les métiers taxés sont vides en ce moment. Rien ne rentre tant que personne ne les prend.') +
				'</span><button class="lien" type="button" data-aller="impots">Régler les impôts</button></div>');
			return;
		}
		const max = lignes[0].h;
		majHTML($('#a-rapporte'), lignes.map(l => {
			const c = couleurCategorie(l.m.categorie);
			return '<div class="rap"><span class="puce" style="background:' + c + '"></span>' +
				'<span class="rap-nom">' + h(l.m.nom) + '</span>' +
				'<span class="rap-eff">' + h(effectif(l.m.effectif)) + '</span>' +
				'<span class="rap-taux">' + l.taux + NBSP + '%</span>' +
				'<div class="rap-piste"><div style="background:' + c + ';width:' + Math.max(2, Math.round(100 * l.h / max)) + '%"></div></div>' +
				'<span class="rap-h">' + h(euros(l.h)) + '/h</span></div>';
		}).join(''));
	}
};

function effectif(n) {
	n = nombre(n);
	return n > 0 ? n + ' en service' : 'personne';
}

</script>
<script>


const Impots = {
	
	forces: {},
	glisse: null,          

	construire() {
		const l = $('#i-liste');
		l.addEventListener('input', e => {
			const c = e.target.closest('input[type=range]');
			if (!c) return;
			Impots.glisse = c.getAttribute('data-metier');
			Impots.apercu(c);
		});
		l.addEventListener('change', e => {
			const c = e.target.closest('input[type=range]');
			if (!c) return;
			const commande = c.getAttribute('data-metier');
			const taux = Math.max(0, Math.min(E.plafond, Math.round(Number(c.value))));
			Impots.glisse = null;
			$('#i-liste').__html = null;          
			if (taux === tauxDe(commande)) { rendreTout(); return; }
			Impots.forces[commande] = { taux, t: Date.now() };
			envoyer('impot', { metier: commande, taux }, 'impot:' + commande);
		});
		l.addEventListener('click', e => {
			const b = e.target.closest('[data-cat]');
			if (!b) return;
			const cat = b.getAttribute('data-cat');
			const taux = Math.max(0, Math.min(E.plafond, Math.round(Number(b.getAttribute('data-taux')))));
			E.metiers.filter(m => m.categorie === cat).forEach(m => { Impots.forces[m.commande] = { taux, t: Date.now() }; });
			envoyer('impots_categorie', { categorie: cat, taux }, 'impots_categorie:' + cat);
		});
		document.addEventListener('mouseup', () => {
			if (Impots.glisse) { Impots.glisse = null; $('#i-liste').__html = null; rendreTout(); }
		});
	},

	
	taux(commande) {
		const f = Impots.forces[commande];
		if (f) {
			const serveur = Math.round(nombre(E.impots[commande]));
			if (serveur === f.taux || Date.now() - f.t > 5000) delete Impots.forces[commande];
			else return Math.min(E.plafond, f.taux);
		}
		return Math.max(0, Math.min(E.plafond, Math.round(nombre(E.impots[commande]))));
	},

	
	apercu(curseur) {
		const ligne = curseur.closest('.metier');
		const commande = curseur.getAttribute('data-metier');
		const m = E.metiers.filter(x => x.commande === commande)[0];
		if (!m || !ligne) return;
		const taux = Number(curseur.value);
		$('.metier-taux', ligne).textContent = taux + NBSP + '%';
		$('.metier-h', ligne).textContent = euros(parHeure(m, taux)) + '/h';
		let total = 0;
		E.metiers.forEach(x => { total += parHeure(x, x.commande === commande ? taux : tauxDe(x.commande)); });
		$('#i-total').textContent = euros(total) + NBSP + '/' + NBSP + 'h';
	},

	raccourcis() {
		return dicta() ? [0, 10, 25, E.plafond] : [0, 5, 10, E.plafond];
	},

	rendre() {
		majTexte($('#i-note'), dicta()
			? 'Dictature : ' + E.plafond + NBSP + '% au plus par métier. Les joueurs voient leur taux à chaque paie.'
			: 'Démocratie : ' + E.plafond + NBSP + '% au plus par métier. Chaque joueur reçoit un reçu à la paie.');
		let total = 0;
		E.metiers.forEach(m => { total += parHeure(m, tauxDe(m.commande)); });
		if (!Impots.glisse) majTexte($('#i-total'), euros(total) + NBSP + '/' + NBSP + 'h');
		if (Impots.glisse) return;              

		
		const ordre = E.categories.map(c => c.nom);
		E.metiers.forEach(m => { if (ordre.indexOf(m.categorie) < 0) ordre.push(m.categorie); });
		const pastilles = Impots.raccourcis().filter((v, i, t) => t.indexOf(v) === i);
		const html = ordre.map(cat => {
			const metiers = E.metiers.filter(m => m.categorie === cat);
			if (!metiers.length) return '';
			const tous = metiers.map(m => tauxDe(m.commande));
			const uniforme = tous.every(t => t === tous[0]) ? tous[0] : -1;
			const attenteCat = Attente.a('impots_categorie:' + cat);
			return '<div class="cat"><div class="cat-tete">' +
				'<span class="puce" style="background:' + couleurCategorie(cat) + '"></span>' +
				'<span class="cat-nom">' + h(cat) + '</span>' +
				'<span class="cat-aide">Toute la catégorie à</span>' +
				pastilles.map(v => '<button class="pastille' + (v === uniforme ? ' actif' : '') + '" type="button" data-cat="' + h(cat) +
					'" data-taux="' + v + '"' + (attenteCat ? ' disabled' : '') + '>' + v + NBSP + '%</button>').join('') +
				'</div>' +
				metiers.map(m => {
					const taux = tauxDe(m.commande);
					const attente = Attente.a('impot:' + m.commande) || attenteCat;
					return '<div class="metier' + (attente ? ' attente' : '') + '">' +
						'<span class="metier-nom">' + h(m.nom) + '</span>' +
						'<span class="metier-eff">' + h(effectif(m.effectif)) + '</span>' +
						'<input type="range" min="0" max="' + E.plafond + '" step="1" value="' + taux + '" data-metier="' + h(m.commande) +
						'" aria-label="Impôt ' + h(m.nom) + '">' +
						'<span class="metier-taux">' + taux + NBSP + '%</span>' +
						'<span class="metier-h">' + h(euros(parHeure(m, taux))) + '/h</span></div>';
				}).join('') + '</div>';
		}).join('');
		majHTML($('#i-liste'), html || '<div class="l-vide">Aucun métier à taxer pour le moment.</div>');
	}
};

</script>
<script>


const Arretes = {
	envoyes: {},            
	couvreFeuVoulu: null,   
	prixLoterie: null,

	construire() {
		const champ = $('#nouvelle-loi');
		$('#l-ajouter').addEventListener('click', () => Arretes.ajouterLoi());
		champ.addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); Arretes.ajouterLoi(); } });
		champ.addEventListener('input', () => champ.classList.remove('faux'));
		$('#l-liste').addEventListener('click', e => {
			const b = e.target.closest('[data-retirer]');
			if (!b || b.disabled) return;
			const i = Number(b.getAttribute('data-retirer'));
			const loi = E.lois[i - 1];
			if (!loi || loi.fixe) return;
			envoyer('loi_retirer', { index: i }, 'loi_retirer:' + loi.texte);
		});

		$('#cf-bouton').addEventListener('click', () => {
			if (Attente.a('couvre_feu')) return;
			const actif = !Arretes.couvreFeu();
			Arretes.couvreFeuVoulu = { actif, t: Date.now() };
			son('bascule');
			envoyer('couvre_feu', { actif }, 'couvre_feu');
		});

		const annonce = $('#annonce');
		$('#an-diffuser').addEventListener('click', () => Arretes.diffuser());
		annonce.addEventListener('keydown', e => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); Arretes.diffuser(); } });
		annonce.addEventListener('input', () => annonce.classList.remove('faux'));

		$('#lot-moins').addEventListener('click', () => Arretes.pasLoterie(-1));
		$('#lot-plus').addEventListener('click', () => Arretes.pasLoterie(1));
		$('#lot-lancer').addEventListener('click', () => {
			const prix = Arretes.prix();
			if (prix < nombre(E.loterie.min) || prix > nombre(E.loterie.max)) return;
			envoyer('loterie', { prix }, 'loterie');
		});
	},

	couvreFeu() {
		const v = Arretes.couvreFeuVoulu;
		if (v) {
			if (v.actif === !!E.couvreFeu || Date.now() - v.t > 5000) Arretes.couvreFeuVoulu = null;
			else return v.actif;
		}
		return !!E.couvreFeu;
	},

	ajouterLoi() {
		const champ = $('#nouvelle-loi');
		const texte = champ.value.replace(/\s+/g, ' ').trim();
		const max = nombre(E.config.loiMax, 120);
		let erreur = null;
		if (longueur(texte) < 3) erreur = 'Une loi, c\'est au moins 3 lettres.';
		else if (longueur(texte) > max) erreur = 'Trop long : ' + max + ' caractères au plus.';
		else if (E.lois.length >= nombre(E.loisMax, 12)) erreur = 'Le tableau des lois est plein. Retires-en une d\'abord.';
		if (erreur) { champ.classList.add('faux'); toast(erreur, true); return; }
		Arretes.envoyes.loi_ajouter = texte;
		champ.value = '';
		envoyer('loi_ajouter', { texte }, 'loi_ajouter');
	},

	diffuser() {
		const zone = $('#annonce');
		const texte = zone.value.replace(/\s+/g, ' ').trim();
		const max = nombre(E.config.annonceMax, 200);
		let erreur = null;
		if (longueur(texte) < 3) erreur = 'Écris ton annonce avant de la diffuser.';
		else if (longueur(texte) > max) erreur = 'Trop long : ' + max + ' caractères au plus.';
		if (erreur) { zone.classList.add('faux'); toast(erreur, true); return; }
		Arretes.envoyes.annonce = texte;
		zone.value = '';
		envoyer('annonce', { texte }, 'annonce');
	},

	
	rendreTexte(nomAction) {
		const t = Arretes.envoyes[nomAction];
		delete Arretes.envoyes[nomAction];
		if (!t) return;
		const champ = nomAction === 'annonce' ? $('#annonce') : $('#nouvelle-loi');
		if (!champ.value) champ.value = t;
	},

	
	paliers() {
		const min = nombre(E.loterie.min, 30), max = Math.max(min, nombre(E.loterie.max, 250));
		const ronds = [50, 100, 250, 500, 1000, 2500, 5000, 10000, 25000, 50000, 100000, 250000];
		const p = [min];
		ronds.forEach(v => { if (v > min && v < max) p.push(v); });
		if (max > min) p.push(max);
		return p;
	},
	prix() {
		const p = Arretes.paliers();
		if (Arretes.prixLoterie == null || p.indexOf(Arretes.prixLoterie) < 0) {
			const defaut = nombre(E.loterie.prix, 0);
			Arretes.prixLoterie = p.indexOf(defaut) >= 0 ? defaut : p[Math.floor((p.length - 1) / 2)];
		}
		return Arretes.prixLoterie;
	},
	pasLoterie(sens) {
		const p = Arretes.paliers();
		const i = Math.max(0, Math.min(p.length - 1, p.indexOf(Arretes.prix()) + sens));
		Arretes.prixLoterie = p[i];
		son('clic');
		Arretes.rendre();
	},

	rendre() {
		const max = nombre(E.loisMax, 12);
		majTexte($('#l-compte'), E.lois.length + ' sur ' + max);
		const croix = '<svg width="16" height="16" viewBox="0 0 24 24" aria-hidden="true"><path d="M7.5 7.5l9 9M16.5 7.5l-9 9" fill="none" stroke="rgba(244,247,243,.6)" stroke-width="3" stroke-linecap="round"/></svg>';
		majHTML($('#l-liste'), E.lois.length ? E.lois.map((l, i) => {
			const part = Attente.a('loi_retirer:' + l.texte);
			return '<div class="loi' + (part ? ' partante' : '') + '"><span class="loi-n">' + (i + 1) + '</span>' +
				'<span class="loi-texte">' + h(l.texte) + '</span>' +
				(l.fixe ? '<span class="loi-fixe">Loi de base</span>'
					: '<button class="retirer' + (part ? ' attente' : '') + '" type="button" data-retirer="' + (i + 1) + '" aria-label="Retirer la loi ' + (i + 1) + '"' + (part ? ' disabled' : '') + '>' + croix + '</button>') +
				'</div>';
		}).join('') : '<div class="l-vide">Aucune loi en vigueur. La ville fait ce qu\'elle veut.</div>');
		const plein = E.lois.length >= max;
		$('#l-ajouter').disabled = plein || Attente.a('loi_ajouter');
		$('#l-ajouter').classList.toggle('attente', Attente.a('loi_ajouter'));
		$('#nouvelle-loi').placeholder = plein ? 'Tableau plein : retire une loi pour en écrire une autre' : 'Écris une nouvelle loi…';
		$('#nouvelle-loi').maxLength = nombre(E.config.loiMax, 120);

		const cf = Arretes.couvreFeu();
		const b = $('#cf-bouton');
		b.classList.toggle('actif', cf);
		b.classList.toggle('attente', Attente.a('couvre_feu'));
		b.setAttribute('aria-pressed', cf ? 'true' : 'false');
		majTexte($('#cf-texte'), cf
			? 'En cours. Tout le monde doit être chez soi, la police peut arrêter qui traîne dehors.'
			: 'Tout le monde rentre chez soi. La police peut arrêter qui traîne dehors.');

		$('#annonce').maxLength = nombre(E.config.annonceMax, 200);
		$('#an-diffuser').disabled = Attente.a('annonce');

		const p = Arretes.paliers(), prix = Arretes.prix();
		majTexte($('#lot-montant'), euros(prix));
		$('#lot-moins').disabled = p.indexOf(prix) <= 0;
		$('#lot-plus').disabled = p.indexOf(prix) >= p.length - 1;
		$('#lot-lancer').disabled = Attente.a('loterie');
	}
};

</script>
<script>


const Securite = {
	choisi: null,         
	prime: null,          
	envoyeAvis: null,

	construire() {
		const cherche = $('#cherche');
		cherche.addEventListener('input', () => Securite.rendreJoueurs());
		$('#s-joueurs').addEventListener('click', e => {
			const b = e.target.closest('[data-joueur]');
			if (!b) return;
			const id = b.getAttribute('data-joueur');
			Securite.choisi = String(Securite.choisi) === id ? null : id;
			son('clic');
			Securite.rendre();
		});
		const motif = $('#motif');
		motif.addEventListener('input', () => { motif.classList.remove('faux'); Securite.rendreBouton(); });
		motif.addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); Securite.lancerAvis(); } });
		$('#s-avis').addEventListener('click', () => Securite.lancerAvis());

		const curseur = $('#p-curseur');
		curseur.addEventListener('input', () => { Securite.prime = Number(curseur.value); Securite.rendrePrime(true); });
		$('#p-verser').addEventListener('click', () => {
			const b = Securite.bornesPrime();
			const montant = Securite.montantPrime();
			if (!b.possible || montant < b.min || montant > b.max) return;
			envoyer('prime_police', { montant }, 'prime_police');
		});
	},

	joueur(id) { return E.joueurs.filter(j => String(j.id) === String(id))[0]; },

	lancerAvis() {
		const j = Securite.joueur(Securite.choisi);
		const motif = $('#motif');
		const texte = motif.value.replace(/\s+/g, ' ').trim();
		const max = nombre(E.config.motifMax, 60);
		if (!j || j.recherche || Attente.a('avis')) return;
		if (longueur(texte) < 3) { motif.classList.add('faux'); toast('Donne un motif à la police.', true); return; }
		if (longueur(texte) > max) { motif.classList.add('faux'); toast('Motif trop long : ' + max + ' caractères au plus.', true); return; }
		Securite.envoyeAvis = { motif: texte, nom: j.nom };
		envoyer('avis', { cible: j.id, motif: texte }, 'avis', { nom: j.nom });
	},

	rendreJoueurs() {
		const q = plat($('#cherche').value.trim());
		const tous = E.joueurs.slice().sort((a, b) => plat(a.nom) < plat(b.nom) ? -1 : 1);
		const vus = q ? tous.filter(j => plat(j.nom).indexOf(q) >= 0 || plat(j.metier).indexOf(q) >= 0) : tous;
		majHTML($('#s-joueurs'), vus.length ? vus.map(j =>
			'<button class="joueur' + (String(j.id) === String(Securite.choisi) ? ' choisi' : '') + '" type="button" data-joueur="' + h(j.id) + '">' +
			'<span class="joueur-nom">' + h(j.nom) + '</span>' +
			(j.recherche ? '<span class="joueur-recherche">Déjà recherché</span>' : '<span class="joueur-metier">' + h(j.metier) + '</span>') +
			'</button>').join('')
			: '<div class="l-vide">' + (tous.length ? 'Personne sous ce nom.' : 'Personne d\'autre en ville.') + '</div>');
	},

	rendreBouton() {
		const b = $('#s-avis');
		const j = Securite.joueur(Securite.choisi);
		if (Securite.choisi != null && !j) Securite.choisi = null;
		if (!j) { b.textContent = 'Choisis quelqu\'un dans la liste'; b.disabled = true; }
		else if (j.recherche) { b.textContent = j.nom + ' est déjà recherché'; b.disabled = true; }
		else { b.textContent = 'Lancer l\'avis sur ' + j.nom; b.disabled = Attente.a('avis'); }
		b.classList.toggle('attente', Attente.a('avis'));
	},

	
	bornesPrime() {
		const min = nombre(E.config.primeMin, 1000);
		const max = Math.min(nombre(E.config.primeMax, 100000), Math.floor(nombre(E.tresor.coffre) / 1000) * 1000);
		const attente = reste(E.primePossibleA);
		const policiers = nombre(E.policiers);
		let raison = null;
		if (E.gele) raison = 'Les comptes de la ville sont gelés pour le moment.';
		else if (policiers <= 0) raison = 'Aucun gendarme en service : personne à payer.';
		else if (max < min) raison = 'Le coffre n\'a pas de quoi payer (' + euros(min) + ' au moins).';
		else if (attente > 0) raison = 'Prochaine prime possible dans ' + duree(attente, true) + '.';
		return { min, max: Math.max(min, max), possible: !raison, raison, policiers };
	},
	montantPrime() {
		const b = Securite.bornesPrime();
		const v = Securite.prime == null ? Math.min(b.max, Math.max(b.min, 30000)) : Securite.prime;
		return Math.max(b.min, Math.min(b.max, Math.round(v / 1000) * 1000));
	},

	rendrePrime(enGlissement) {
		const b = Securite.bornesPrime();
		const montant = Securite.montantPrime();
		const c = $('#p-curseur');
		if (!enGlissement) {
			c.min = b.min; c.max = b.max; c.step = 1000;
			if (Number(c.value) !== montant) c.value = montant;
		}
		c.disabled = !b.possible;
		majTexte($('#p-montant'), euros(montant));
		majTexte($('#p-detail'), b.raison || ('Réparti entre ' + b.policiers + (b.policiers > 1 ? ' gendarmes' : ' gendarme') +
			' en service : ' + euros(Math.floor(montant / b.policiers)) + ' chacun'));
		$('#p-verser').disabled = !b.possible || Attente.a('prime_police');
		$('#p-verser').classList.toggle('attente', Attente.a('prime_police'));
	},

	rendreGardes() {
		const max = dicta() ? nombre(E.config.gardesDicta, 4) : nombre(E.config.gardesDemo, 2);
		majTexte($('#g-titre'), 'TES GARDES · ' + E.gardes.length + ' SUR ' + max);
		majHTML($('#g-liste'), E.gardes.length ? E.gardes.map(g => {
			const details = [g.arme, g.gilet != null ? 'gilet ' + Math.round(nombre(g.gilet)) : null].filter(Boolean).join(' · ');
			return '<div class="gl"><span class="gl-nom">' + h(g.nom) + '</span><span class="gl-arme">' + h(details) + '</span>' +
				'<span class="gl-dist' + (gardeLoin(g) ? ' loin' : '') + '">' + h(distanceGarde(g)) + '</span></div>';
		}).join('') : '<span class="sans">Aucun garde. Le métier est ouvert à ' + max + ' personnes, ils touchent une prime quand ils restent près de toi.</span>');
	},

	rendre() {
		Securite.rendreJoueurs();
		Securite.rendreBouton();
		$('#motif').maxLength = nombre(E.config.motifMax, 60);
		Securite.rendrePrime(false);
		Securite.rendreGardes();
	}
};

</script>
<script>


const Regime = {
	arme: false,

	construire() {
		$('#r-bouton').addEventListener('click', () => {
			if (reste(E.changementRegimeA) > 0 || Attente.a('regime')) return;
			if (!Regime.arme) {
				Regime.arme = true;
				son('clic');
				clearTimeout(Regime.minuterie);
				Regime.minuterie = setTimeout(() => { Regime.arme = false; Regime.rendre(); }, 4000);
				Regime.rendre();
				return;
			}
			clearTimeout(Regime.minuterie);
			Regime.arme = false;
			envoyer('regime', { regime: dicta() ? 1 : 2 }, 'regime');
		});
	},

	points(liste) {
		return liste.map(t => '<div class="point"><b>·</b><span>' + h(t) + '</span></div>').join('');
	},

	rendre() {
		const C = E.config;
		const bonus = nombre(C.bonus, 1.5);
		const bonusTexte = bonus === 1.5 ? 'une fois et demie' : bonus === 2 ? 'double' : '×' + String(bonus).replace('.', ',');
		majHTML($('#r-demo-points'), Regime.points([
			'Impôts plafonnés à ' + nombre(C.plafondDemo, 20) + NBSP + '% par métier',
			'Le coffre se vide direct dans ton portefeuille',
			nombre(C.gardesDemo, 2) + ' gardes, armés ' + C.armeDemo
		]));
		majHTML($('#r-dicta-points'), Regime.points([
			nombre(C.plafondDicta, 100) >= 100 ? 'Impôts sans limite' : 'Impôts jusqu\'à ' + nombre(C.plafondDicta) + NBSP + '% par métier',
			'Tout ce qui entre au coffre compte ' + bonusTexte,
			'Le coffre sort en sac de billets, à porter toi-même à la banque. Un sac, ça se vole.',
			nombre(C.gardesDicta, 4) + ' gardes, armés ' + C.armeDicta
		]));
		$('#r-demo').classList.toggle('actif', !dicta());
		$('#r-dicta').classList.toggle('actif', dicta());

		
		
		let demo, dict;
		const re = E.recettesEstimees;
		if (re && isFinite(Number(re.democratie)) && isFinite(Number(re.dictature))) { demo = Number(re.democratie); dict = Number(re.dictature); }
		else {
			const plafondDemo = nombre(C.plafondDemo, 20), plafondDicta = nombre(C.plafondDicta, 50);
			const dotation = nombre(C.dotation) * 3600 / 900;
			let impDemo = 0, impDicta = 0;
			E.metiers.forEach(m => {
				if (m.exonere) return;
				impDemo += parHeure(m, plafondDemo);
				impDicta += parHeure(m, plafondDicta);
			});
			demo = impDemo + dotation;
			dict = (impDicta + dotation) * bonus;
		}
		
		const environ = '<svg class="environ" width="26" height="22" viewBox="0 0 26 22" aria-label="environ"><path d="M3 8.5c3.3-3 6.7-3 10 0s6.7 3 10 0M3 15.5c3.3-3 6.7-3 10 0s6.7 3 10 0" fill="none" stroke="currentColor" stroke-width="3.4" stroke-linecap="round"/></svg>';
		majHTML($('#r-demo-recettes'), environ + '<span>' + h(euros(demo)) + NBSP + '/' + NBSP + 'h</span>');
		majHTML($('#r-dicta-recettes'), environ + '<span>' + h(euros(dict)) + NBSP + '/' + NBSP + 'h</span>');
		majTexte($('#r-demo-tenue'), 'Tes gardes : ' + C.tenueDemo);
		majTexte($('#r-dicta-tenue'), 'Tes gardes : ' + C.tenueDicta);

		const r = reste(E.changementRegimeA);
		
		
		const rd = dicta() ? 0 : reste(E.dictaturePossibleA);
		majTexte($('#r-note'), 'Toute la ville est prévenue à chaque changement. ' +
			(rd > 0 && rd >= r ? 'Dictature possible dans ' + duree(rd, true) + ' : il faut d\'abord ' + duree(nombre(E.config.dictatureApres, 1200), true) + ' de mandat.'
				: r > 0 ? 'Prochain changement possible dans ' + duree(r, true) + '.' : 'Tu peux changer maintenant.'));
		if (r > 0) Regime.arme = false;
		const b = $('#r-bouton');
		b.classList.toggle('retour', dicta());
		b.classList.toggle('arme', Regime.arme);
		b.disabled = r > 0 || Attente.a('regime');
		majTexte(b, Regime.arme ? (dicta() ? 'Sûr ? Clique encore pour rendre le pouvoir' : 'Sûr ? Clique encore, la ville sera prévenue')
			: (dicta() ? 'Rendre le pouvoir au peuple' : 'Instaurer la dictature'));
	}
};

</script>
<script>


function rendreTout() {
	if (!E.pret) return;
	Cadre.rendre();
	switch (ongletActif) {
		case 'accueil': Accueil.rendre(); break;
		case 'impots': Impots.rendre(); break;
		case 'arretes': Arretes.rendre(); break;
		case 'securite': Securite.rendre(); break;
		case 'regime': Regime.rendre(); break;
	}
}


const SUCCES = {
	regime: () => dicta() ? 'Dictature instaurée' : 'Démocratie rétablie',
	loi_ajouter: () => 'Loi ajoutée',
	loi_retirer: () => 'Loi retirée',
	annonce: () => 'Annonce diffusée',
	avis: info => 'Avis lancé' + (info && info.nom ? ' sur ' + info.nom : ''),
	prime_police: () => 'Prime versée à la police',
	loterie: () => 'Loterie lancée'
};

function succes(nomAction, levees, message) {
	const f = SUCCES[nomAction];
	if (message) toast(message, false);
	else if (f) toast(f(levees && levees[0] && levees[0].info), false);
	if (nomAction === 'loi_ajouter' || nomAction === 'annonce') delete Arretes.envoyes[nomAction];
}




const CONSTATEES = { loi_ajouter: 1, loi_retirer: 1, couvre_feu: 1, avis: 1, regime: 1, loterie: 1 };

function traiterRetour(r) {
	if (!r || !r.action) return;
	const nomAction = String(r.action);
	if (r.ok !== false && CONSTATEES[nomAction]) {
		if (nomAction === 'loterie') Attente.leverAction('loterie');   
		return;
	}
	const levees = Attente.leverAction(nomAction);
	if (r.ok === false) {
		toast(r.message ? String(r.message) : 'Ça n\'a pas marché, réessaie.', true);
		if (nomAction === 'loi_ajouter' || nomAction === 'annonce') Arretes.rendreTexte(nomAction);
		if (nomAction === 'impot' || nomAction === 'impots_categorie') { Impots.forces = {}; $('#i-liste').__html = null; }
		if (nomAction === 'couvre_feu') Arretes.couvreFeuVoulu = null;
	} else if (levees.length || r.message) {
		succes(nomAction, levees, r.message ? String(r.message) : null);
	}
}


function constaterEffets(avant) {
	const textes = E.lois.map(l => l.texte);
	Object.keys(Attente.liste).forEach(k => {
		if (k.indexOf('loi_retirer:') === 0 && textes.indexOf(k.slice(12)) < 0) { Attente.lever(k); succes('loi_retirer'); }
	});
	const envoyee = Arretes.envoyes.loi_ajouter;
	if (Attente.a('loi_ajouter') && envoyee && textes.indexOf(envoyee) >= 0) { Attente.lever('loi_ajouter'); succes('loi_ajouter'); }
	if (Attente.a('regime') && avant.regime !== E.regime) { Attente.lever('regime'); succes('regime'); }
	if (Attente.a('couvre_feu') && avant.couvreFeu !== E.couvreFeu) Attente.lever('couvre_feu');
	if (Attente.a('avis')) {
		const x = Attente.liste.avis;
		const j = E.joueurs.filter(p => p.nom === (x.info && x.info.nom))[0];
		if (j && j.recherche) { Attente.lever('avis'); succes('avis', [x]); $('#motif').value = ''; }
	}
	Object.keys(Attente.liste).forEach(k => {
		if (k.indexOf('impot:') === 0 && !Impots.forces[k.slice(6)]) Attente.lever(k);
		if (k.indexOf('impots_categorie:') === 0) {
			const cat = k.slice(17);
			if (!E.metiers.some(m => m.categorie === cat && Impots.forces[m.commande])) Attente.lever(k);
		}
	});
}

function normaliserLoi(l) {
	if (typeof l === 'string') return { texte: l, fixe: false };
	return { texte: String(l && l.texte || ''), fixe: !!(l && l.fixe) };
}

function appliquer(d) {
	if (!d || typeof d !== 'object') return;
	if ('maintenant' in d && nombre(d.maintenant) > 0) E.decalage = nombre(d.maintenant) - Date.now() / 1000;
	const simples = ['mandatDepuis', 'changementRegimeA', 'dictaturePossibleA', 'paie', 'loisMax', 'couvreFeu', 'policiers', 'primePossibleA', 'gele'];
	simples.forEach(k => { if (k in d) E[k] = d[k]; });
	if ('regime' in d) E.regime = nombre(d.regime) === 2 ? 2 : 1;
	if ('plafond' in d) E.plafond = Math.max(0, Math.min(100, Math.round(nombre(d.plafond, 20))));
	if (d.maire && typeof d.maire === 'object') E.maire = { nom: String(d.maire.nom || '') };
	if (d.impots && typeof d.impots === 'object') E.impots = d.impots;
	if ('metiers' in d) E.metiers = liste(d.metiers).map(m => ({
		commande: String(m.commande || ''), nom: String(m.nom || m.commande || ''), categorie: String(m.categorie || 'Autres'),
		effectif: nombre(m.effectif), salaire: nombre(m.salaire)
	})).filter(m => m.commande);
	if ('categories' in d) E.categories = liste(d.categories).map(c => typeof c === 'string' ? { nom: c } : { nom: String(c.nom || ''), couleur: c.couleur || null });
	if (d.tresor && typeof d.tresor === 'object') Object.keys(d.tresor).forEach(k => { E.tresor[k] = d.tresor[k]; });
	if ('lois' in d) E.lois = liste(d.lois).map(normaliserLoi).filter(l => l.texte);
	if ('joueurs' in d) E.joueurs = liste(d.joueurs).map(j => ({
		id: j.id, nom: String(j.nom || ''), metier: String(j.metier || ''), recherche: !!j.recherche
	}));
	if ('gardes' in d) E.gardes = liste(d.gardes).map(g => ({
		id: g.id, nom: String(g.nom || ''), arme: g.arme ? String(g.arme) : '', gilet: g.gilet,
		distance: g.distance == null ? null : nombre(g.distance)
	}));
	if ('recettesEstimees' in d) E.recettesEstimees = d.recettesEstimees && typeof d.recettesEstimees === 'object' ? d.recettesEstimees : null;
	if (d.loterie && typeof d.loterie === 'object') Object.keys(d.loterie).forEach(k => { E.loterie[k] = d.loterie[k]; });
	if (d.config && typeof d.config === 'object') Object.keys(d.config).forEach(k => { E.config[k] = d.config[k]; });
}

const RECEPTION = {
	donnees(d) {
		const avant = { regime: E.regime, couvreFeu: E.couvreFeu };
		appliquer(d);
		constaterEffets(avant);
		if (d && d.retour) traiterRetour(d.retour);
		rendreTout();
	},
	retour(r) { traiterRetour(r); rendreTout(); },
	portrait(d) { Cadre.portrait(d && d.dataURL); },
	afficher() { $('#ordi').classList.add('visible'); }
};

window.KO = {
	recevoir(type, data) {
		const f = RECEPTION[type];
		if (!f) return;
		try { f(data); } catch (e) { console.error('KO.recevoir ' + type + ' : ' + (e && e.stack || e)); }
	},
	taille
};

function demarrer() {
	Cadre.construire();
	Impots.construire();
	Arretes.construire();
	Securite.construire();
	Regime.construire();
	E.pret = true;
	rendreTout();

	
	document.addEventListener('keydown', e => {
		if (e.key === 'Escape' || e.keyCode === 27) { e.preventDefault(); action('fermer', {}); }
	});
	document.addEventListener('contextmenu', e => e.preventDefault());
	document.addEventListener('dragstart', e => e.preventDefault());

	setInterval(() => {
		Attente.purger();
		rendreTout();
	}, 1000);
	action('pret', {});
}

if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', demarrer);
else demarrer();

</script>
</body>
</html>
]==]

