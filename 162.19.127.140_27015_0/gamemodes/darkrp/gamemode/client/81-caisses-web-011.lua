-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses-web-011.lua

KAVEN = KAVEN or {}
KAVEN.CaissesWeb = KAVEN.CaissesWeb or {}
KAVEN.CaissesWeb[11] = [==[
lass="emplacement plein' + (nouveau ? ' nouveau' : '') + '" data-a="cRetirer" data-id="' + o.id + '" style="border-color:rgba(' + P.rgb + ',.6)"><img src="' + imgSkin(o.ref) + '"></button>'
			: '<span class="emplacement">' + (i + 1) + '</span>';
	}
	
	
	function majContrat(nouveau) {
		var k = S.contrat, P = PAL[k.palier], z = $('#vue .contrat-emplacements');
		if (!z) { rendre(); return; }
		var choix = k.choix.map(function (id) { return S.objets.filter(function (o) { return o.id === id; })[0]; });
		[].slice.call(z.querySelectorAll('.emplacement')).forEach(function (e, i) {
			var o = choix[i], deja = e.getAttribute('data-id');
			if ((o ? String(o.id) : null) === deja) return;
			e.outerHTML = caseContrat(o, i, P, o && o.id === nouveau);
		});
		[].slice.call($('#vue .contrat-grille').querySelectorAll('.tuile-c')).forEach(function (b) {
			var pris = k.choix.indexOf(+b.getAttribute('data-id')) >= 0, ok = b.querySelector('.ok');
			b.classList.toggle('pris', pris);
			if (pris && !ok) b.insertAdjacentHTML('beforeend', '<span class="ok">' + ico('ok', 12, 3.6) + '</span>');
			if (!pris && ok) ok.parentNode.removeChild(ok);
		});
		var sg = $('#vue .signer'), pret = k.choix.length === 10;
		if (sg) {
			sg.querySelector('small').textContent = k.choix.length + ' / 10';
			if (pret) { sg.removeAttribute('disabled'); sg.removeAttribute('style'); }
			else { sg.setAttribute('disabled', ''); sg.setAttribute('style', 'opacity:.45;cursor:default'); }
		}
	}
	function vueContrat() {
		var k = S.contrat, liste = eligibles(k.palier), P = PAL[k.palier], Q = PAL[SUIVANT[k.palier]];
		k.choix = k.choix.filter(function (id) { return liste.some(function (o) { return o.id === id; }); });
		var choix = k.choix.map(function (id) { return S.objets.filter(function (o) { return o.id === id; })[0]; });
		var cases = '';
		for (var i = 0; i < 10; i++) cases += caseContrat(choix[i], i, P);
		var onglets = ['C', 'R', 'E'].map(function (p) {
			var n = eligibles(p).length;
			return '<button data-a="cPalier" data-p="' + p + '" class="' + (k.palier === p ? 'on' : '') + '"><span style="color:' + (k.palier === p ? '#06302E' : PAL[p].c) + '">10 ' + PAL[p].nom + 's</span> → <span style="color:' + (k.palier === p ? '#06302E' : PAL[SUIVANT[p]].c) + '">1 ' + PAL[SUIVANT[p]].nom + '</span><i>' + n + '</i></button>';
		}).join('');
		var grille = liste.map(function (o) {
			var pris = k.choix.indexOf(o.id) >= 0, s = skin(o.ref);
			return '<button class="tuile-c' + (pris ? ' pris' : '') + '" data-a="cChoisir" data-id="' + o.id + '" style="background: radial-gradient(110% 80% at 50% 120%, rgba(' + P.rgb + ',.22), transparent 65%), #12313B">' +
				'<img src="' + imgSkin(o.ref) + '"><span class="a">' + esc(quoi(o.ref).toUpperCase()) + '</span><span class="s">' + esc(s.nom) + '</span>' +
				'<span class="coin-c">' + (o.equipe ? '<span class="eq">Équipé</span>' : '') + (o.st ? '<span class="st-c">StatTrak</span>' : '') + '</span>' + (pris ? '<span class="ok">' + ico('ok', 12, 3.6) + '</span>' : '') + '</button>';
		}).join('') || '<div class="contrat-vide">Tu n\'as pas de skin ' + P.nom + ' pour l\'instant. Ouvre des caisses : les doublons servent ici.</div>';
		var pret = k.choix.length === 10;
		return '<div class="vue">' +
			'<div class="contrat-tete"><button class="retour-plat" data-a="onglet" data-v="arsenal">' + ico('gauche', 16, 2.8) + 'Arsenal</button>' +
			'<span class="c"><b>Contrat 10 → 1</b><span>Dix skins de la même rareté contre un skin plus rare, tiré dans la caisse d\'un des dix. Les dix partent.</span></span></div>' +
			'<div class="segments contrat-paliers">' + onglets + '</div>' +
			'<div class="contrat-emplacements">' + cases + '<span class="fleche-c">' + ico('droite', 22, 3) + '</span><span class="resultat-c" style="border-color:' + Q.c + ';color:' + Q.c + ';background:rgba(' + Q.rgb + ',.12)">' + etoile(28, Q.c) + '<b>1 ' + Q.nom + '</b></span></div>' +
			'<div class="contrat-grille">' + grille + '</div>' +
			'<div class="contrat-bas"><button class="bplat" data-a="cRemplir"' + (liste.length < 10 ? ' disabled style="opacity:.5"' : '') + '>Remplir avec les moins chers</button>' +
			'<button class="b3d or signer" data-a="cSigner"' + (pret ? '' : ' disabled style="opacity:.45;cursor:default"') + '><b>SIGNER LE CONTRAT</b><small>' + k.choix.length + ' / 10</small></button></div></div>';
	}

	 
	function chargerMarche(depuisDebut) {
		var m = S.marche;
		if (depuisDebut) { m.page = 0; }
		m.charge = true;
		envoyer('marcheVoir', { page: m.page, tri: m.tri, palier: m.palier, texte: m.texte, miennes: m.miennes });
	}
	function vueMarche() {
		var m = S.marche;
		var paliers = [['', 'Tout']].concat(ORDRE.filter(function (p) { return p !== 'S' || bonus('S'); }).map(function (p) { return [p, PAL[p].nom]; }));
		var tris = [[1, 'Récents'], [2, 'Moins chers'], [3, 'Plus chers']];
		var cartes = m.liste.map(function (a) {
			var s = skin(a.ref), P = pal(a.p), rare = a.p === 'M' || a.p === 'S';
			var serie = a.num ? '<span class="chip" style="color:' + (a.p === 'S' ? '#FFB0A4;background:rgba(255,59,59,.16)' : '#FFE29A;background:rgba(255,209,102,.1)') + '">Nº ' + a.num + ' sur ' + (S.cat.series[a.ref] || '?') + '</span>' : '';
			var action = a.moi ? '<button class="bplat petit" data-a="mRetirer" data-id="' + a.id + '">Retirer</button>'
				: '<button class="b3d turq petit" data-a="mAcheter" data-id="' + a.id + '">Acheter</button>';
			return '<div class="annonce' + (a.moi ? ' a-moi' : '') + '" style="' + fondP(a.p, 50, 36) + 'border-color:rgba(' + P.rgb + ',' + (rare ? '.6' : '.12') + ')">' +
				'<img src="' + imgSkin(a.ref) + '"><span class="a">' + esc(quoi(a.ref).toUpperCase()) + (a.st && !portable(a.ref) ? ' <em>· STATTRAK</em>' : '') + '</span>' +
				'<span class="s" style="color:' + P.titre + '">' + esc(s.nom) + '</span>' + (serie ? '<span class="chips">' + serie + '</span>' : '') +
				'<span class="bas"><b>' + argent(a.prix) + '</b>' + action + '</span><span class="qui">' + (a.moi ? 'Ton annonce' : 'par ' + esc(a.qui)) + '</span>' +
				'<span class="trait" style="background:' + P.c + '"></span></div>';
		}).join('');
		var vide = !m.liste.length ? '<div class="marche-vide">' + etoile(56) + '<b>' + (m.charge ? 'Chargement…' : m.miennes ? 'Tu n\'as rien en vente' : 'Rien ici pour l\'instant') + '</b>' +
			(m.charge ? '' : m.miennes ? 'Mets un skin en vente depuis ton arsenal : les autres joueurs te le paient en $.' : 'Essaie un autre filtre, ou mets un de tes skins en vente depuis ton arsenal.') + '</div>' : '';
		return '<div class="vue"><div class="marche-barre">' +
			'<label class="recherche">' + ico('oeil', 16) + '<input id="mRecherche" type="text" maxlength="32" placeholder="Une arme, des gants, un skin…" value="' + esc(m.texte) + '"></label>' +
			'<div class="segments">' + paliers.map(function (p) { return '<button data-a="mPalier" data-p="' + p[0] + '" class="' + (m.palier === p[0] ? 'on' : '') + '"' + (p[0] ? ' style="color:' + (m.palier === p[0] ? '#06302E' : PAL[p[0]].c) + '"' : '') + '>' + p[1] + '</button>'; }).join('') + '</div>' +
			'<div class="segments">' + tris.map(function (t) { return '<button data-a="mTri" data-t="' + t[0] + '" class="' + (m.tri === t[0] ? 'on' : '') + '">' + t[1] + '</button>'; }).join('') + '</div>' +
			'<button class="bplat' + (m.miennes ? ' on' : '') + '" data-a="mMiennes">Mes annonces</button></div>' +
			'<div class="marche-grille" id="mGrille">' + cartes + (m.suite ? '<button class="bplat plus" data-a="mPlus">Voir plus</button>' : '') + '</div>' + vide +
			'<span class="marche-note">Entre joueurs, en $ de la ville · le vendeur touche ' + Math.round((1 - S.cat.marche.taxe) * 100) + ' % (la taxe de ' + Math.round(S.cat.marche.taxe * 100) + ' % disparaît) · un skin acheté se revend après 7 jours</span></div>';
	}
	
	function bornesVente(o) {
		var mk = S.cat.marche, p = o.p || palierDe(o.ref), v = o.estime || 1000, r = mk.regles[p] || mk.regles.C;
		
		var plafond = estCosm(o.ref) && mk.coteCosm && mk.coteCosm[p] ? Math.floor(mk.coteCosm[p] * r.max / 1000) * 1000 : r.plafond;
		var maxi = Math.min(Math.floor(v * r.max / 1000) * 1000, plafond, mk.plafond);
		return { mini: Math.max(1000, Math.floor(v * r.min / 1000) * 1000), maxi: maxi, conseil: Math.min(v, maxi) };
	}
	function lireMontant(t) { var n = parseInt(String(t || '').replace(/[^0-9]/g, ''), 10); return isNaN(n) ? 0 : n; }
	
	
	
	function modale(html, cls, dehors) {
		var m = $('#modale');
		if (!html) { m.className = ''; m.innerHTML = ''; m.removeAttribute('data-genre'); S.modale = null; S.oublier = false; S.erreurUc = null; lacher(); maj3D(); return; }
		var genre = S.modale ? S.modale.genre : '', net = m.className === 'on' && m.getAttribute('data-genre') === genre;
		m.innerHTML = '<div class="carte-modale' + (cls ? ' ' + cls : '') + (net ? ' net' : '') + '">' + html + '</div>' + (dehors || ''); m.className = 'on';
		m.setAttribute('data-genre', genre);
		maj3D();
	}
	function ouvrirVente(o) {
		if (!o) return;
		if (o.niveau) { Son.erreur(); K.toast('Récompense du niveau ' + o.niveau + ' : elle reste à toi', 'rouge'); return; }
		var s = skin(o.ref), P = PAL[palierObjet(o)], b = bornesVente(o);
		if (o.lie) { Son.erreur(); K.toast('Ton premier skin reste à toi : il ne se vend pas', 'rouge'); return; }
		if (o.verrou && o.verrou * 1000 > Date.now()) { Son.erreur(); K.toast('Acheté au marché : revendable dans ' + Math.ceil((o.verrou * 1000 - Date.now()) / 86400000) + ' j', 'rouge'); return; }
		S.modale = { genre: 'vente', id: o.id, b: b };
		modale('<span class="k">METTRE AU MARCHÉ</span><div class="apercu" style="' + fondP(P === PAL.M ? 'M' : P === PAL.L ? 'L' : P === PAL.E ? 'E' : P === PAL.R ? 'R' : P === PAL.S ? 'S' : 'C', 28, 50) + '"><img src="' + imgSkin(o.ref) + '"><span><span class="a">' + esc(quoi(o.ref).toUpperCase()) + '</span><b style="color:' + P.titre + '">' + esc(s.nom) + '</b>' + ligneCopie(o) + '</span></div>' + autresCopies(o) +
			'<label class="champ"><span>Ton prix</span><input id="mPrix" type="text" inputmode="numeric" value="' + argent(b.conseil).replace(/\s?\$$/, '') + '"><i>$</i></label>' +
			'<div class="rapides"><button class="bplat" data-a="mPrixVal" data-v="' + b.conseil + '">Conseillé</button><button class="bplat" data-a="mPrixVal" data-v="' + Math.min(b.maxi, Math.round(b.conseil * 1.5 / 1000) * 1000) + '">+50 %</button><button class="bplat" data-a="mPrixVal" data-v="' + Math.min(b.maxi, b.conseil * 2) + '">×2</button></div>' +
			'<span class="aide-m" id="mAide"></span>' +
			'<div class="rangee-m"><button class="bplat" data-a="mFermer">Annuler</button><button class="b3d or" data-a="mVendre"><b>Mettre en vente</b></button></div>');
		majVente();
		var i = $('#mPrix'); if (i) { i.focus(); i.select(); }
	}
	
	
	function prixRapide(o) { return Math.floor((o.estime || 0) * ((S.cat.marche && S.cat.marche.rapide) || 0.25)); }
	function ouvrirRapide(o) {
		if (!o) return;
		if (o.niveau) { Son.erreur(); K.toast('Récompense du niveau ' + o.niveau + ' : elle reste à toi', 'rouge'); return; }
		if (o.verrou && o.verrou * 1000 > Date.now()) { Son.erreur(); K.toast('Acheté au marché : revendable dans ' + Math.ceil((o.verrou * 1000 - Date.now()) / 86400000) + ' j', 'rouge'); return; }
		var s = skin(o.ref), P = PAL[palierObjet(o)], prix = prixRapide(o);
		S.modale = { genre: 'rapide', id: o.id, prix: prix };
		modale('<span class="k">VENTE RAPIDE</span><div class="apercu" style="' + fondP(P === PAL.M ? 'M' : P === PAL.L ? 'L' : P === PAL.E ? 'E' : P === PAL.R ? 'R' : P === PAL.S ? 'S' : 'C', 28, 50) + '"><img src="' + imgSkin(o.ref) + '"><span><span class="a">' + esc(quoi(o.ref).toUpperCase()) + '</span><b style="color:' + P.titre + '">' + esc(s.nom) + '</b>' + ligneCopie(o) + '</span></div>' + autresCopies(o) +
			'<div class="prix-m">+' + argent(prix) + '</div>' +
			'<span class="aide-m">La ville le reprend tout de suite. Au marché, il vaut ~ <b>' + argent(o.estime) + '</b></span>' +
			'<div class="rangee-m"><button class="bplat" data-a="mFermer">Annuler</button><button class="b3d or" data-a="rConfirmer"><b>Vendre</b></button></div>');
	}
	function majVente() {
		var md = S.modale; if (!md || md.genre !== 'vente') return;
		var v = lireMontant(($('#mPrix') || {}).value), b = md.b, aide = $('#mAide');
		var ok = v >= b.mini && v <= b.maxi;
		if (aide) {
			aide.className = 'aide-m' + (ok ? '' : ' faux');
			aide.innerHTML = ok ? 'Tu toucheras <b>' + argent(Math.floor(v * (1 - S.cat.marche.taxe))) + '</b> à la vente' : 'Entre ' + argent(b.mini) + ' et ' + argent(b.maxi);
		}
		return ok ? v : 0;
	}
	function ouvrirAchat(a) {
		var s = skin(a.ref), P = pal(a.p), reste = S.argent - a.prix;
		S.modale = { genre: 'achat', id: a.id, prix: a.prix };
		modale('<span class="k">ACHETER</span><div class="apercu" style="' + fondP(P === PAL.M ? 'M' : P === PAL.L ? 'L' : P === PAL.E ? 'E' : P === PAL.R ? 'R' : P === PAL.S ? 'S' : 'C', 28, 50) + '"><img src="' + imgSkin(a.ref) + '"><span><span class="a">' + esc(quoi(a.ref).toUpperCase()) + (a.st && !portable(a.ref) ? ' · STATTRAK' : '') + '</span><b style="color:' + P.titre + '">' + esc(s.nom) + '</b><span class="a">vendu par ' + esc(a.qui) + '</span></span></div>' +
			'<div class="prix-m">' + argent(a.prix) + '</div><span class="aide-m' + (reste < 0 ? ' faux' : '') + '">' + (reste < 0 ? 'Il te manque ' + argent(-reste) : 'Il te restera ' + argent(reste)) + '</span>' +
			'<div class="rangee-m"><button class="bplat" data-a="mFermer">Annuler</button>' + (reste < 0 ? '<button class="b3d or" disabled style="opacity:.5"><b>Acheter</b></button>' : '<button class="b3d turq" data-a="mConfirmer"><b>Acheter</b></button>') + '</div>');
	}

	 
	
	
	
	
	var DEFILANTS = ['.k2-autres', '.contrat-grille', '.grille-skins', '.marche-grille', '.kc-liste', '.kc-grille', '.liste-defil'];
	
	var defilListe = 0;
	function rendre(net) {
		majAffiche();
		entete();
		if (S.phase) return;
		
		if (S.actif && !K.dort && S.vue === 'caisse') vu(caisse(S.sel).id);
		var v = $('#vue'), meme = S.vueRendue === S.vue && v.firstElementChild, defil = {};
		if (meme) DEFILANTS.forEach(function (s) { var e = v.querySelector(s); if (e) defil[s] = e.scrollTop; });
		var ex0 = meme && v.querySelector('.exemplaires .liste'), exG = ex0 ? ex0.scrollLeft : 0;
		var deCaisse = S.vueRendue === 'caisse', ld = S.vueRendue === 'liste' && v.querySelector('.liste-defil');
		if (ld) defilListe = ld.scrollTop;
		var html = S.vue === 'caisse' ? vueCaisse() : S.vue === 'arsenal' ? vueArsenal() : S.vue === 'marche' ? vueMarche() : S.vue === 'contrat' ? vueContrat() : S.vue === 'classement' ? vueClassement() : vueListe();
		v.innerHTML = html;
		S.vueRendue = S.vue;
		if ((net || meme) && v.firstElementChild) v.firstElementChild.classList.add('net');
		if (meme) for (var s in defil) { var e = v.querySelector(s); if (e) e.scrollTop = defil[s]; }
		if (!meme && S.vue === 'liste') { ld = v.querySelector('.liste-defil'); if (ld && deCaisse) ld.scrollTop = defilListe; }
		if (exG) { var ex1 = v.querySelector('.exemplaires .liste'); if (ex1) ex1.scrollLeft = exG; }
		peindre(v);
		survolClip = null;
		if (v.querySelector('video.clip')) setTimeout(jouerClips, 40);
	}
	function aller(vue, extra) {
		if (S.phase === 'roule' || S.phase === 'voies' || S.phase === 'etoile' || S.phase === 'dix' || S.phase === 'eclate' || S.phase === 'arret') return;
		quitterPhase();
		lacher();
		
		if (vue === 'cles') { vue = extra && extra.selCle != null ? 'caisse' : 'liste'; if (vue === 'caisse') extra = { sel: extra.selCle, pack: extra.pack || 0, panneau: 'acheter', voir: null }; }
		if (vue !== S.vue) { S.erreurUc = null; S.oublier = false; }
		S.vue = vue;
		if (extra) for (var k in extra) S[k] = extra[k];
		rendre();
		demander(vue);
	}
	
	
	function demander(vue) {
		if (vue === 'classement') clChargerListe();
		else if (vue === 'caisse') envoyer('creditsEtat', {});
	}
	
	function rafraichir() {
		if (tenue) { S.majApres = true; return; }
		rendre();
	}
	function quitterPhase() {
		S.vueRendue = null;
		S.suiteSecret = null;
		arreterTout();
		S.phase = null; S.lots = [];
		fete(false);
	}
	function fete(on, genre) {
		S.fete = on;
		var sec = on && genre === 'S';
		
		
		
		$('#fen').classList.toggle('or', on && !sec);
		$('#fen').classList.toggle('secret', sec);
		
		var nN = sec && S.cat && noel(caisse(S.sel)) ? ' noel' : '';
		$('#fen').classList.toggle('secret-n', !!nN);
		$('#lueurFen').className = on ? (sec ? 'on secret' + nN : 'on') : '';
		$('#fondFen').className = on ? (sec ? 'on secret' + nN : 'on') : '';
		if (!on) Fx.vider();
	}
	
	
	function secouer(el) {
		el = el || document.querySelector('#vue > :last-child .rv-objet .im');
		if (el && el.animate) el.animate([{ transform: 'scale(1.12)' }, { transform: 'scale(.97)', offset: .55 }, { transform: 'scale(1)' }], { duration: 380, easing: 'ease-out' });
	}
	function eclair(couleur) { var e = $('#eclair'); e.style.background = couleur || ''; if (e.animate) e.animate([{ opacity: 0 }, { opacity: 0.85, offset: 0.15 }, { opacity: 0 }], { duration: 380, easing: 'ease-out' }); }

	
	
	var reveilN = 0;
	function reveil() {
		if (document.hidden || K.dort) return;
		var cibles = [];
		if (S.phase === 'revele' || S.phase === 'bilan') cibles = [document.querySelector('#vue > :last-child .principal')];
		else if (S.phase) return;
		else if (S.vue === 'liste') cibles = [].slice.call(document.querySelectorAll('.carte'));
		else if (S.vue === 'caisse') cibles = [document.querySelector('.scene-caisse'), document.querySelector('.k2-panneau')];
				cibles = cibles.filter(Boolean);
		if (!cibles.length) return;
		var el = !S.phase && S.vue === 'liste' ? cibles[reveilN++ % cibles.length] : cibles;
		
		
		var hero = !S.phase && S.vue === 'liste' ? document.querySelector('.hero-evt') : null;
		[].concat(el).concat(hero ? [hero] : []).forEach(function (e) { e.classList.remove('reveil'); void e.offsetWidth; e.classList.add('reveil'); setTimeout(function () { e.classList.remove('reveil'); }, 2600); });
		
		if (hero && hero.classList.contains('pendant') && !(hero.parentNode.scrollTop > 120)) braisesDe(hero.querySelector('.boite'), 9);
	}
	
	function braisesDe(el, n) {
		if (!el) return;
		var r = el.getBoundingClientRect(), z = K.zoom || 1;
		Fx.braises(n, { x: (r.left - K.ox) / z, y: (r.top - K.oy) / z - 30, l: r.width / z, h: r.height / z * 0.8 });
	}
	

	var momentsVus = null;
	function battre() {
		if (K.dort || document.hidden || !S.cat || S.spect) return;
		var sig = S.cat.caisses.map(function (c) { return c.evenement ? c.id + ':' + moment(c) : ''; }).join('|');
		if (momentsVus !== null && sig !== momentsVus) {
			var avant = momentsVus;
			momentsVus = sig;
			S.cat.caisses.forEach(function (c) {
				var m = moment(c);
				if (m === 'pendant' && avant.indexOf(c.id + ':avant') >= 0) { Son.reveiller(); Son.feu(true); eclair('#FFD9A8'); K.toast(c.nom + ' : c\'est ouvert !', 'feu'); }
				else if (m === 'apres' && avant.indexOf(c.id + ':pendant') >= 0) K.toast(c.nom + ' : c\'est terminé', 'feu');
			});
			
			if (S.modale && S.modale.genre === 'offre') { if (enVente(caisse(S.modale.i))) offre(); else modale(null); }
			
			if (!S.phase && S.vue !== 'classement') rendre();
			return;
		}
		momentsVus = sig;
		var l = document.querySelectorAll('[data-rebours]');
		for (var i = 0; i < l.length; i++) {
			var r = majRebours(l[i]);
			
			if (r.total > 0 && r.total <= 10 && l[i].getAttribute('data-forme') === 'cases') Son.tic(true);
		}
	}
	setInterval(battre, 1000);
	setInterval(reveil, 7000);

	var toastId = 0;
	K.toast = function (texte, ton) {
		var t = $('#toast');
		t.textContent = texte; t.className = 'on' + (ton ? ' ' + ton : '');
		var id = ++toastId;
		setTimeout(function () { if (id === toastId) t.className = ton || ''; }, 2600);
	};

	 
	
	
	
	
	
	var alea = Math.random;
	var DECOR = { M: 1.6, L: 6.5, E: 14, R: 24, C: 53.9 };
	var DECOR_FIN = { M: 6, L: 15, E: 21, R: 24, C: 34 };
	
	
	var DECOR_S = 0.7, DECOR_FIN_S = 2.4;
	function aSecret(c) { var s = secretDe(c); return !!s && (S.restants[s.id] == null || S.restants[s.id] > 0); }
	function decor(c, fin, sec) {
		var table = fin ? DECOR_FIN : DECOR, x = alea() * 100, p = 'C';
		if (sec && (x -= fin ? DECOR_FIN_S : DECOR_S) < 0) return decorDe(c, 'S');
		for (var k in table) { if ((x -= table[k]) < 0) { p = k; break; } }
		return decorDe(c, p);
	}
	function decorDe(c, p) {
		var l = c.objets.filter(function (o) { return o.p === p; });
		if (!l.length) l = c.objets.filter(function (o) { return o.p === 'C'; });
		
		
		if (!l.length) {
			var bas = c.objets.reduce(function (m, o) { return pal(o.p).rang > pal(m.p).rang ? o : m; }, c.objets[0]);
			l = c.objets.filter(function (o) { return o.p === bas.p; });
		}
		var o = l[Math.floor(alea() * l.length)];
		return { ref: o.id, p: o.p };
	}

	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	function scenario(c, lot, n, gagne, demi, sansS) {
		var cases = [], i, genre = 'rien', sec = aSecret(c) && !sansS && lot.p !== 'S';
		for (i = 0; i < n; i++) cases.push(i === gagne ? lot : decor(c, i >= gagne - 9 && i <= gagne + 3, sec));
		var cote = alea() < 0.5 ? 1 : -1;
		var bord = cote * (demi - 8 - Math.round(Math.pow(alea(), 1.6) * demi * 0.42));
		if (lot.p === 'M' || lot.p === 'S') {
			
			[gagne - 1, gagne + 1].forEach(function (k) { if (cases[k].p === 'S') cases[k] = decorDe(c, 'E'); });
			if (alea() < 0.5) cases[gagne + cote] = decorDe(c, lot.p === 'S' ? 'M' : 'L');
			return { cases: cases, decal: Math.round((alea() - 0.5) * demi * 0.8), genre: lot.p === 'S' ? 'secret' : 'mythique' };
		}
		
		[gagne - 1, gagne + 1].forEach(function (k) { if (cases[k].p === 'M' || cases[k].p === 'S') cases[k] = decorDe(c, 'E'); });
		var poids = lot.p === 'L' ? { frole: 19, deux: 13, passage: 13 } : { frole: 13, legendaire: 18, deux: 10, passage: 11 };
		var x = alea() * 100;
		for (var g in poids) { if ((x -= poids[g]) < 0) { genre = g; break; } }
		var decal = Math.round((alea() - 0.5) * demi * 1.3);
		var haut = sec && alea() < 0.25 ? 'S' : 'M';
		if (genre === 'frole') {
			cases[gagne + cote] = decorDe(c, haut);
			decal = bord;
		} else if (genre === 'legendaire') {
			cases[gagne + cote] = decorDe(c, 'L');
			decal = bord;
		} else if (genre === 'deux') {
			cases[gagne + 2 * cote] = decorDe(c, haut);
			decal = cote * Math.round(demi * (0.35 + alea() * 0.4));
		} else if (genre === 'passage') {
			cases[gagne - 2 - Math.floor(alea() * 2)] = decorDe(c, haut);
		}
		return { cases: cases, decal: decal, genre: genre };
	}

	function caseHtml(t, left, w) {
		var P = pal(t.p);
		
		if (t.p === 'S') return '<div class="case secret" style="left:' + left + 'px"><span class="ombre-c"></span><img src="' + imgSkin(t.ref) + '"><span class="coin">' + rubis(w > 150 ? 24 : 15) + '</span><span class="trait" style="background:#FF3B3B"></span></div>';
		
		
		if (t.p === 'M') return '<div class="case myst" style="left:' + left + 'px"><span class="ombre-c"></span><img src="' + imgSkin(t.ref) + '"><span class="coin">' + etoile(w > 150 ? 22 : 14, '#3A2600') + '</span><span class="trait" style="background:#FFD166"></span></div>';
		return '<div class="case" style="left:' + left + 'px;' + fondP(t.p, 50, 44) + 'border-color:rgba(' + P.rgb + ',.5)"><span class="ombre-c"></span><img src="' + imgSkin(t.ref) + '"><span class="trait" style="background:' + P.c + '"></span></div>';
	}
	var POINTES = '<svg class="pointe h" width="28" height="18" viewBox="0 0 28 18"><path d="M2 2h24L14 16z" fill="#FFD166" stroke="#0A1F26" stroke-width="2.5" stroke-linejoin="round"/></svg>' +
		'<svg class="pointe b" width="28" height="18" viewBox="0 0 28 18"><path d="M2 16h24L14 2z" fill="#FFD166" stroke="#0A1F26" stroke-width="2.5" stroke-linejoin="round"/></svg>';
	var ANNONCE_OR = '<div class="annonce-or"><span>ÉTOILE D\'OR</span><b>Un Mythique arrive…</b></div>';
	function enteteOuverture(c, sous) {
		
		
		if (S.spect) return '<div class="tete"><span class="vign" style="background: radial-gradient(closest-side, rgba(' + c.amb + ',.4), transparent), rgba(5,15,20,.35)"><img src="' + imgCaisse(c.id) + '"></span>' +
			'<span class="col"><span class="qui">' + esc(S.spect.qui) + '</span><b style="color:' + c.accent + '">' + esc(c.nom) + '</b><span class="sous">' + sous + '</span></span></div>';
		return '<div class="tete"><span class="vign" style="background: radial-gradient(closest-side, rgba(' + c.amb + ',.4), transparent), rgba(5,15,20,.35)"><img src="' + imgCaisse(c.id) + '"></span>' +
			'<span style="display:flex;flex-direction:column;gap:6px"><b style="color:' + c.accent + '">' + esc(c.nom) + '</b><span class="sous">' + sous + '</span></span>' +
			'<button class="passer" data-a="passer">Passer<span class="kbd">ESPACE</span></button></div>';
	}
	
	
	function precharger(src) {
		var im = new Image();
		im.src = src;
		if (im.decode) im.decode().catch(function () {});
		return im;
	}
	
	function ajuste(W, H, ar) { return W / H > ar ? { w: H * ar, h: H } : { w: W, h: W / ar }; }
	
	function eclairerCase(spot, x0, largeur, a) {
		if (!spot) return;
		var g = x0 - 8, d = x0 + largeur + 8, s = 'rgba(5,15,20,' + a + ')';
		spot.style.background = 'linear-gradient(90deg, ' + s + ' ' + g + 'px, transparent ' + g + 'px, transparent ' + d + 'px, ' + s + ' ' + d + 'px)';
	}

	
	function courbe(u) { return 1 - Math.pow(1 - u, 4.6); }
	function adoucir(u) { return u < 0.5 ? 4 * u * u * u : 1 - Math.pow(-2 * u + 2, 3) / 2; }

	
	
	
	
	
	function animerRail(rail, fin, duree, retour, pas, centre, surTic, fini) {
		var depasse = fin + retour, total = duree + (retour ? 0.32 : 0), cles = [], i;
		for (i = 0; i <= 48; i++) cles.push({ transform: 'translateX(' + (-depasse * courbe(i / 48)).toFixed(1) + 'px)', offset: i / 48 * duree / total });
		if (retour) for (i = 1; i <= 8; i++) cles.push({ transform: 'translateX(' + (-(depasse - retour * adoucir(i / 8))).toFixed(1) + 'px)', offset: (duree + 0.32 * i / 8) / total });
		rail.style.transform = 'translateX(' + (-fin) + 'px)';
		if (rail.animate) anims.push(rail.animate(cles, { duration: total * 1000, easing: 'linear' }));
		var debut = null, dernier = -1, arrive = false;
		function img(t) {
			if (debut === null) debut = t;
			var e = (t - debut) / 1000, x;
			if (e < duree) x = depasse * courbe(e / duree);
			else if (retour && e < total) x = depasse - retour * adoucir((e - duree) / 0.32);
			else { x = fin; arrive = true; }
			var idx = Math.floor((x + centre) / pas);
			if (idx !== dernier) { if (dernier >= 0 && surTic) surTic(e / duree, idx); dernier = idx; }
			if (!arrive) rafs.push(requestAnimationFrame(img));
			else if (fini) fini();
		}
		rafs.push(requestAnimationFrame(img));
	}
	function tic(aig) {
		Son.tic();
		if (aig && aig.animate) aig.animate([{ transform: 'scaleX(2.2)', opacity: 1 }, { transform: 'scaleX(1)', opacity: 1 }], { duration: 120, easing: 'ease-out' });
	}

	
	
	
	
	
	function remplacer(html, plusTard) {
		S.vueRendue = null;
		var v = $('#vue');
		v.insertAdjacentHTML('beforeend', html);
		var r = v.lastElementChild;
		peindre(r);
		if (plusTard) r.classList.add('attend');
		else montrer(r);
		return r;
	}
	function montrer(r, net) {
		[].slice.call($('#vue').children).forEach(function (e) {
			if (e === r || e.classList.contains('attend')) return;
			if (net) { e.parentNode.removeChild(e); return; }
			if (e.classList.contains('partant')) return;
			e.classList.add('partant');
			setTimeout(function () { if (e.parentNode) e.parentNode.removeChild(e); }, 360);
		});
		r.classList.remove('attend');
		if (net) r.classList.add('net');
	}
	
	function decoder(racine, max) {
		[].slice.call(racine.querySelectorAll('img')).slice(0, max || 40).forEach(function (im) { if (im.decode) im.decode().catch(function () {}); });
	}

	
	
	
	K.ouvrir = function (direct) {
		if (S.attente || (S.phase && !direct) || (!direct && S.vue !== 'caisse')) return;
		var n = S.mult;
		if (nbCles(S.sel) < n) { manque(); return; }
		if (!direct && S.voir) { S.voir = null; rendre(true); }
		S.attente = true; S.depart = direct ? 0 : Date.now();
		Son.reveiller(); Son.cle();
		var b = document.querySelector('.ouvrir'); if (b) b.style.transform = 'translateY(4px)';
		
		var sc = direct ? null : document.querySelector('.scene-caisse, .borne-visuel');
		if (sc) {
			sc.classList.add('eclate');
			setTimeout(function () { Son.lancer(); }, 330);
		}
		envoyer('ouvrir', { caisse: caisse(S.sel).id, nombre: n });
		plus(5000, function () { if (S.attente) { S.attente = false; if (S.phase === 'eclate') S.phase = null; K.toast("L'ouverture n'a pas répondu, rien n'a été pris.", 'rouge'); rendre(); } });
	};
	
	
	
	
	
	function manque(pack) {
		var c = caisse(S.sel), lp = packsDe(c), i0 = 0;
		
		if (!enVente(c)) { Son.erreur(); K.toast(moment(c) === 'avant' ? c.nom + ' : en vente ' + quand(c.evenement.debut) : c.nom + ' n\'est plus en vente', 'rouge'); return; }
		Son.clic();
		lp.forEach(function (q, i) { if (S.mult > 1 && q.n === S.mult) i0 = i; });
		
		if (pack != null && lp[pack]) i0 = pack;
		S.modale = { genre: 'offre', i: S.sel, pack: i0, nd: Math.max(1, S.mult || 1) };
		offre();
		envoyer('creditsEtat', {});
	}
	
	
	function caseMajeur() {
		return '<button class="majeur' + (S.cfg.majeur ? ' on' : '') + '" data-a="majeur"><span class="coche-m">' + ico('ok', 13, 3.6) + '</span>J\'ai 18 ans ou plus · ce que je gagne reste dans le jeu</button>';
	}
	function trembleMajeur() {
		Son.erreur();
		var el = document.querySelector('.majeur');
		if (el) { el.classList.remove('tremble'); void el.offsetWidth; el.classList.add('tremble'); }
		K.toast('Coche « J\'ai 18 ans ou plus » pour payer', 'rouge');
	}
	
	
	
	function acheterOuRecharger(i, q) {
		if (!enVente(caisse(i))) return false;
		if (!S.cfg.majeur) { trembleMajeur(); return false; }
		if (parCredits(q.k)) { if (!S.unclicEnCours) { Son.erreur(); K.toast('Garde le bouton appuyé une seconde pour payer', 'or'); } return false; }
		if (S.credits && S.credits.belgique) { Son.erreur(); K.toast("Les clés ne se paient pas avec des Kristaux d'une carte belge.", 'rouge'); return false; }
		vu('court:' + caisse(i).id);
		Son.clic();
		envoyer('recharger', { caisse: caisse(i).id, nombre: q.n });
		return true;
	}
	
	]==]

