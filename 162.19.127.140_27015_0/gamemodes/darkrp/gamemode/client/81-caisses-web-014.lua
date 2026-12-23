-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses-web-014.lua

KAVEN = KAVEN or {}
KAVEN.CaissesWeb = KAVEN.CaissesWeb or {}
KAVEN.CaissesWeb[14] = [==[
		} else if (type === 'fil') {
			d.moi = d.moi || (!!d.sid && d.sid === S.cfg.sid);
			if (!d.ts) d.ts = Date.now() / 1000 - (S.horloge || 0);
			S.fil.unshift(d); S.fil = S.fil.slice(0, 24);
			if (d.p === 'S' && !d.moi && !S.phase && !K.dort && !S.spect) { Son.feu(); K.toast(d.qui + ' vient de sortir ' + nomComplet(d.ref) + (d.num ? ' Nº ' + d.num : ''), 'feu'); }
			if (!S.phase && S.vue === 'liste') rendre();
		} else if (type === 'contrat') {
			S.attente = false; S.contrat.choix = [];
			var cc = caisse(caisseId(d.caisse)), lc = sansStatTrak([d.objet])[0];
			lc.contrat = true; S.lots = [lc];
			eclair(); Son.tremble(0.4);
			plus(380, function () { revele(cc, lc); });
		} else if (type === 'marche') {
			var m = S.marche;
			m.liste = d.page === 0 ? sansStatTrak(d.liste || []) : m.liste.concat(sansStatTrak(d.liste || []));
			m.suite = !!d.suite; m.charge = false;
			if (!S.phase && S.vue === 'marche') {
				var garde = $('#mRecherche'), focus = garde && document.activeElement === garde, pos = garde ? garde.selectionStart : 0;
				rendre();
				if (focus) { var g = $('#mRecherche'); if (g) { g.focus(); g.setSelectionRange(pos, pos); } }
			}
		} else if (type === 'marche_maj') {
			if (S.vue === 'marche') chargerMarche(true);
		} else if (type === 'toast') {
			K.toast(d.texte, d.ton);
		} else if (type === 'aller') {
			aller(d.vue, d.extra);
		} else if (type === 'classement') {
			
			clRecuListe(d);
		} else if (type === 'classementMoi') {
			clRecuMoi(d);
		} else if (type === 'collection') {
			clRecuColl(d);
		} else if (type === 'borne') {
			
			var avant = !!S.borne;
			S.borne = d.active ? { autour: Math.max(0, +d.autour || 0) } : null;
			if (!S.borne) { S.villeAttente = false; S.villeJeton = (S.villeJeton || 0) + 1; }
			if (S.phase) return;
			var autour = $('#vue .borne-autour');
			if (avant && S.borne && autour) { autour.textContent = autourTxt(); return; }
			if (!avant && S.borne && S.vue !== 'caisse' && S.vue !== 'liste') { aller('liste'); return; }
			if (S.vue === 'liste' || S.vue === 'caisse') rafraichir();
		} else if (type === 'ville') {
			
			S.villeAttente = false; S.villeJeton = (S.villeJeton || 0) + 1;
			if (d.etat === 'file') {
				var rg = +d.rang || 1;
				K.toast(rg <= 1 ? "Tu passes juste après · regarde l'écran" : 'Tu passes dans ' + rg + " · regarde l'écran", 'or');
				var jv = S.villeJeton;
				setTimeout(function () { if (S.villeJeton === jv && !K.dort) envoyer('fermer', {}); }, 2200);
			} else envoyer('fermer', {});
			if (!S.phase && S.vue === 'caisse') rendre();
		} else if (type === 'unclic') {
			
			S.unclic = d || null;
			majPaiement();
		} else if (type === 'unclicResultat') {
			resultatUnClic(d);
		} else if (type === 'vue3d') {
			
			var g3 = document.getElementById('scene3d');
			if (g3) g3.classList.toggle('en3d', !!d.ok);
			S.vue3d = !!d.ok;
		} else if (type === 'credits') {
			
			var k = d && !d.indisponible ? { solde: Math.max(0, Math.floor(+d.solde || 0)), belgique: !!d.belgique } : null, k0 = S.credits;
			S.credits = k;
			entete();
			if (k0 && k && k.solde > k0.solde) bump('.pil.kristaux');
			if (!k0 !== !k || (k && (k0.solde !== k.solde || k0.belgique !== k.belgique))) majPaiement();
		} else if (type === 'creditsResultat') {
			resultatCredits(d);
		} else if (type === 'spectRepos') {
			
			spectRepos(d);
		} else if (type === 'spectOuvre') {
			spectOuvre(d);
		} else if (type === 'spectSon') {
			
			Son.reglage(d.on !== false, Math.max(0, Math.min(1, +d.volume || 0)));
		}
	};
	
	var VUS = {}, vusFile = [], vusT = null;
	function vu(q) {
		if (VUS[q] || S.spect) return;
		VUS[q] = 1; vusFile.push(q);
		if (!vusT) vusT = setTimeout(function part() { var x = vusFile.shift(); vusT = null; if (x) { envoyer('vu', { q: x }); vusT = setTimeout(part, 700); } }, 200);
	}
	
	function essaiAuto() {
		var a = S.auto;
		if (!a || S.attente || S.phase || K.dort || nbCles(a.i) < a.m) return;
		S.auto = null; S.sel = a.i; S.mult = a.m; S.vue = 'caisse'; S.voir = null; S.panneau = null;
		rendre(true);
		K.ouvrir();
	}
	
	function resultatUnClic(d) {
		var en = S.unclicEnCours, i = caisseId(d.caisse);
		S.unclicEnCours = null;
		if (i < 0) i = en ? en.i : S.sel;
		var n = +d.nombre || (en ? en.nombre : 1);
		if (d.etat === 'paye') {
			Son.piece();
			if (caisse(i).evenement) Son.feu(true);
			if (en && en.auto && (!S.phase || S.phase === 'revele' || S.phase === 'bilan')) {
				S.oublier = false; S.erreurUc = null;
				if (S.modale) modale(null);
				if (S.phase) quitterPhase();
				var au = S.auto = { i: i, m: n };
				S.sel = i; S.mult = n; S.vue = 'caisse'; S.voir = null; S.panneau = null;
				rendre(true);
				essaiAuto();
				
				setTimeout(function () { if (S.auto === au) { S.auto = null; K.toast('Payé : tes clés arrivent, ouvre-les dès qu\'elles sont là', 'or'); if (!S.phase) rendre(); } }, 20000);
				return;
			}
			if (S.phase && S.phase !== 'revele' && S.phase !== 'bilan') { K.toast('Payé : +' + cleTxt(n) + ' ' + caisse(i).nom, 'or'); return; }
			
			var cles0 = en ? en.cles : Math.max(0, nbCles(i) - n), m = en && en.lieu === 'offre' ? S.mult : 1;
			if (S.borne && MULTS_BORNE.indexOf(m) < 0) m = 1;
			if (cles0 + n < m) m = 1;
			S.oublier = false; S.erreurUc = null;
			S.modale = { genre: 'paye', i: i, mult: m, paye: { n: n, montant: d.montant, carte: d.parCredits ? null : d.carte || (S.unclic && S.unclic.carte), parCredits: !!d.parCredits, credits: d.credits || 0, reste: d.reste || 0,
				cles0: cles0, total0: en ? en.total : Math.max(0, totalCles() - n) } };
			mPaye();
			var ok = $('#modale .paye-ok');
			if (ok) { var r = ok.getBoundingClientRect(), z = K.zoom || 1; Fx.eclat((r.left + r.width / 2 - (K.ox || 0)) / z, (r.top + r.height / 2 - (K.oy || 0)) / z, ['#22C9BE', '#7FE8DC', '#FFD166', '#F4F7F3'], 30, 0.7); }
			if (!S.phase) rendre();
		} else if (d.etat === 'valider') {
			Son.clic();
			S.modale = { genre: 'valider' };
			mValider({ caisse: caisse(i).id, nombre: n, montant: d.montant, carte: d.carte || (S.unclic && S.unclic.carte) });
		} else if (d.etat === 'page' || d.etat === 'aucune') {
			
			if (d.etat === 'aucune' && S.unclic) S.unclic.carte = null;
			if (S.modale && S.modale.genre === 'offre') modale(null);
			envoyer('payer', { caisse: caisse(i).id, nombre: n, majeur: true });
			majPaiement();
		} else {
			S.erreurUc = d.etat === 'belgique' ? "Les caisses payantes sont interdites en Belgique : rien n'a été débité."
				: d.etat === 'refuse' ? (d.raison || 'Paiement refusé.')
				: (d.raison || "Le paiement n'a pas abouti. Réessaie dans un instant.");
			Son.erreur();
			K.toast(S.erreurUc, 'rouge');
			majPaiement();
		}
	}
	
	
	function resultatCredits(d) {
		var en = S.unclicEnCours, q = /^(\w+):(\d+)$/.exec(d.quoi || '');
		if (S.credits && d.solde != null) S.credits.solde = Math.max(0, Math.floor(+d.solde || 0));
		if (d.etat === 'paye') {
			resultatUnClic({ etat: 'paye', caisse: q ? q[1] : en && en.caisse, nombre: q ? +q[2] : en && en.nombre, parCredits: true, credits: +d.cout || 0, reste: +d.solde || 0 });
			return;
		}
		S.unclicEnCours = null;
		S.erreurUc = d.etat === 'manque' ? 'Il te manque ' + creditsTxt(Math.max(1, (+d.cout || 0) - (+d.solde || 0))) + ' pour ce pack : rien n\'a été pris.'
			: (d.raison || 'L\'achat n\'est pas passé : rien n\'a été pris.');
		Son.erreur();
		K.toast(S.erreurUc, 'rouge');
		majPaiement();
	}
	function prechargement() {
		S.cat.caisses.forEach(function (c) { precharger(imgCaisse(c.id)); if (noel(c) && moment(c) !== 'apres') ['affiche', 'scene', 'nuit'].forEach(function (q) { new Image().src = imgNoel(q); }); else if (c.evenement && !noel(c)) { new Image().src = imgCaisse(c.id + '_feu'); new Image().src = imgCaisse(c.id + '_phenix'); } });
		Object.keys(S.cat.skins).filter(seMontre).forEach(function (id) { new Image().src = imgSkin(id); });
	}

	 
	function ajuster() {
		
		var SW = S.spect ? SP.W : 1920, SH = S.spect ? SP.H : 1080;
		var W = window.innerWidth, H = window.innerHeight, z = Math.min(W / SW, H / SH);
		var ox = Math.round((W - SW * z) / 2), oy = Math.round((H - SH * z) / 2);
		var sc = $('#scene');
		sc.style.transform = 'translate(' + ox + 'px,' + oy + 'px) scale(' + z + ')';
		K.zoom = z; K.ox = ox; K.oy = oy;
		Fx.taille(z, ox, oy);
		if (S.cat) maj3D();
	}
	window.addEventListener('resize', ajuster);
	window.addEventListener('error', function (e) { envoyer('journal', 'erreur : ' + e.message + ' (ligne ' + e.lineno + ')'); });
	K.journal = function (t) { envoyer('journal', String(t)); };
	document.addEventListener('DOMContentLoaded', function () {
		$('#marque').innerHTML = SCEAU + '<b>Caisses</b>';
		$('#icoCles').innerHTML = ico('cle', 18);
		$('#icoArgent').innerHTML = ico('pieces', 18);
		$('#fermer').innerHTML = ico('croix', 16, 2.8);
		peindre(document);
		Fx.init($('#fx'));
		ajuster();
		if (window.KavenCaissesPret) window.KavenCaissesPret();
	});
})();
</script>
<script></script>
</body>
</html>
]==]

