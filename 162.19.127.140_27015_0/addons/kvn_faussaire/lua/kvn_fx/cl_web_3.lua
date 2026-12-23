-- oink.industries
-- lua source: addons/kvn_faussaire/lua/kvn_fx/cl_web_3.lua

KvnFx = KvnFx or {} KvnFx.Web = KvnFx.Web or {} KvnFx.Web[3] = [==[
= 'Indique la date de naissance.';
		else if (!/^\d{2} \d{2} \d{4}$/.test(id.naissance)) e.naissance = 'Format attendu : JJ MM AAAA.';
		else {
			var d = P.lireDate(id.naissance);
			if (!d) e.naissance = "Cette date n'existe pas.";
			else if (d.getFullYear() < 1940) e.naissance = 'Année de naissance 1940 au plus tôt.';
			else if ((Date.now() - d.getTime()) / (365.25 * 864e5) < 16) e.naissance = 'Le titulaire doit avoir au moins 16 ans.';
		}
		if (!id.lieu) e.lieu = 'Indique le lieu de naissance.';
		else if (!LETTRES.test(id.lieu)) e.lieu = 'Lettres, espaces et tirets seulement.';
		else if (id.lieu.length > 28) e.lieu = 'Trop long pour la carte.';
		var t = tailleMetres(id.taille);
		if (!id.taille) e.taille = 'Indique la taille.';
		else if (isNaN(t)) e.taille = 'Exemple : 1,78 m.';
		else if (t < 1.4 || t > 2.2) e.taille = 'Entre 1,40 m et 2,20 m.';
		return e;
	}

	 

	
	
	function nomCommande(c) { return c.nom || (typeof c.client === 'string' ? c.client : '') || 'Client'; }
	function selectionDepuisCommande(c) {
		var f = +c.formule || P.formuleDeGamme(c.gamme) || 1;
		return {
			cle: 'c:' + c.id, type: 'commande', commande: c.id,
			userid: c.userid !== undefined ? c.userid : typeof c.client === 'number' ? c.client : null,
			nom: nomCommande(c), formule: f, prix: c.prix, note: c.note || '', sexe: c.sexe
		};
	}

	function choisirCommande(c) {
		if (bloque()) return;
		P.son('clic');
		
		P.action('choisir_client', { commande: c.id });
		appliquerSelection(selectionDepuisCommande(c));
	}
	function choisirJoueur(j) {
		if (bloque()) return;
		P.son('clic');
		ui.surPlace = false;
		P.action('choisir_client', { client: j.userid });
		appliquerSelection({ cle: 'j:' + j.userid, type: 'client', commande: null, userid: j.userid, nom: j.nom || 'Client', formule: 0, note: '', sexe: j.sexe });
	}

	function appliquerSelection(sel) {
		var change = !ui.selection || ui.selection.cle !== sel.cle;
		if (change && pave && brouillon()) brouillon().pave = pave.sauver();
		ui.selection = sel;
		ui.fini = null;
		if (change) {
			
			Object.keys(photos).forEach(function (k) { if (k.indexOf('portrait:') === 0) delete photos[k]; });
			dernierPortrait = '';
			var b = brouillon();
			ui.filtre = b.identite.sexe;
			ui.etape = 1;
			ui.face = 'recto';
			demanderPortrait(b.tenue);
		}
		tout();
	}

	function bloque() { return !!(ui.envoi || impressionEnCours()); }

	 

	function demanderPortrait(tenue) {
		var cle = 'portrait:' + cleTenue(tenue);
		if (photos[cle]) { attentePortrait = null; return; }
		attentePortrait = { cle: cle, depuis: Date.now() };
		P.action('apercu_tenue', { tenue: tenue === undefined ? null : tenue, client: ui.selection ? ui.selection.userid : null });
		clearTimeout(demanderPortrait.minuterie);
		demanderPortrait.minuterie = setTimeout(function () {
			if (attentePortrait && attentePortrait.cle === cle) { attentePortrait.lent = true; majPhotoPanneau(); }
		}, 9000);
	}

	 

	function rendreBarre() {
		var nav = P.vider($('#etapes'));
		var sel = !!ui.selection;
		for (var n = 1; n <= 4; n++) {
			(function (n) {
				var classes = 'etape' + (sel && ui.etape === n ? ' ici' : '') + (sel && ui.etape > n ? ' faite' : '');
				var b = el('button.' + classes.split(' ').join('.'), {
					disabled: !sel || (bloque() && n !== 4) || ui.fini,
					onclick: function () { allerA(n); }
				}, [el('span.pastille', { texte: n }), NOMS_ETAPES[n]]);
				nav.appendChild(b);
			})(n);
		}
		var papier = Math.max(0, +serveur.papier || 0), film = Math.max(0, +serveur.film || 0);
		var jp = $('#jauge-papier'), jf = $('#jauge-film');
		$('.jauge-val', jp).textContent = papier + '/10';
		$('.jauge-plein', jp).style.width = Math.min(100, papier * 10) + '%';
		jp.classList.toggle('vide', papier === 0);
		$('.jauge-val', jf).textContent = film + '/5';
		$('.jauge-plein', jf).style.width = Math.min(100, film * 20) + '%';
		jf.classList.toggle('vide', film === 0 && formule() === 3);
	}

	function allerA(n) {
		if (!ui.selection || n === ui.etape) return;
		P.son('clic');
		ui.etape = n;
		tout();
	}

	 

	function avatar(nom) {
		var t = TEINTES[P.hacher(nom) % TEINTES.length];
		return el('div.avatar', { texte: P.initiales(nom), style: { background: 'linear-gradient(160deg,' + t[0] + ',' + t[1] + ')' } });
	}

	function badgeDistance(c) {
		if (c.etat === 'fabrication') return el('span.badge.ambre', { texte: 'en impression' });
		if (typeof c.distance === 'number') {
			var m = P.metres(c.distance);
			if (m <= 15) return el('span.badge.proche', { texte: 'à ' + Math.max(1, Math.round(m)) + ' m' });
		} else if (c.sur_place) return el('span.badge.proche', { texte: 'sur place' });
		return el('span.badge', { texte: 'en route' });
	}

	function commandesVisibles() {
		return (serveur.commandes || []).filter(function (c) {
			return !c.etat || c.etat === 'acceptee' || c.etat === 'fabrication';
		});
	}

	function rendreClients() {
		var liste = P.vider($('#clients-liste'));
		var cmds = commandesVisibles();
		$('#clients-compte').textContent = cmds.length ? cmds.length + (cmds.length > 1 ? ' réservations' : ' réservation') : '';
		if (!cmds.length) {
			liste.appendChild(el('div.clients-vide', { texte: "Aucune réservation acceptée pour l'instant. Tu les acceptes depuis le Pressing, sur ton téléphone." }));
		}
		cmds.forEach(function (c) {
			var choisi = !!ui.selection && String(ui.selection.commande) === String(c.id);
			var f = P.FORMULES[+c.formule || P.formuleDeGamme(c.gamme)] || P.FORMULES[1];
			var carteClient = el('button.client' + (choisi ? '.choisi' : ''), { onclick: function () { choisirCommande(c); } }, [
				el('div.client-ligne', null, [
					avatar(nomCommande(c)),
					el('div.client-infos', null, [
						el('div.client-nom', { texte: nomCommande(c) }),
						el('div.client-formule', { texte: f.nom + ' · ' + P.dureeTexte(f.couverture) })
					]),
					badgeDistance(c)
				]),
				c.note ? el('div.client-note', { texte: '« ' + c.note + ' »' }) : null
			]);
			liste.appendChild(carteClient);
		});

		var bouton = $('#bouton-sur-place');
		bouton.classList.toggle('ouvert', ui.surPlace);
		bouton.textContent = ui.surPlace ? 'Fermer la liste' : '+ Client sur place';
		var zone = P.vider($('#sur-place'));
		zone.classList.toggle('cache', !ui.surPlace);
		if (ui.surPlace) {
			var joueurs = serveur.sur_place || [];
			zone.appendChild(el('div.sur-place-titre', { texte: 'Près de la presse, sans réservation' }));
			if (!joueurs.length) zone.appendChild(el('div.sur-place-vide', { texte: "Personne n'attend près de la presse. Le client doit se tenir à côté de toi." }));
			joueurs.forEach(function (j) {
				zone.appendChild(el('button.joueur', { onclick: function () { choisirJoueur(j); } }, [
					avatar(j.nom || '?'), el('span.joueur-nom', { texte: j.nom || 'Joueur' }), el('span.joueur-choisir', { texte: 'Choisir' })
				]));
			});
		}

		rendreTarif();
	}

	function rendreTarif() {
		var zone = P.vider($('#tarif'));
		var t = tarifs();
		var ligne = function (a, b) { return el('div.tarif-ligne', null, [el('span', { texte: a }), el('span', { texte: b })]); };
		if (!ui.selection) {
			zone.appendChild(el('div.tarif-titre', { texte: 'TES TARIFS' }));
			for (var k = 1; k <= 3; k++) zone.appendChild(ligne(P.FORMULES[k].nom, P.argent(t[k - 1])));
			zone.appendChild(ligne('Paiement', 'à la remise'));
			return;
		}
		if (ui.selection.type === 'client') {
			zone.appendChild(el('div.tarif-titre', { texte: 'FORMULE' }));
			var boutons = el('div.formules');
			for (var f = 1; f <= 3; f++) {
				(function (f) {
					boutons.appendChild(el('button' + (formule() === f ? '.actif' : ''), {
						texte: P.FORMULES[f].nom, disabled: bloque(),
						onclick: function () {
							if (brouillon().formule === f) return;
							P.son('clic');
							brouillon().formule = f;
							if (f === 1 && brouillon().tenue !== null) { brouillon().tenue = null; demanderPortrait(null); }
							tout();
						}
					}));
				})(f);
			}
			zone.appendChild(boutons);
		}
		zone.appendChild(ligne('Ton tarif', P.argent(prix())));
		zone.appendChild(ligne('Couverture', P.dureeTexte(P.FORMULES[formule()].couverture)));
		zone.appendChild(ligne('Paiement', 'à la remise'));
	}

	 

	function rendreEtabli() {
		var etabli = $('#etabli');
		var enCours = impressionEnCours();
		etabli.classList.toggle('sans-client', !ui.selection && !enCours && !ui.fini);
		etabli.classList.toggle('fini', !!ui.fini);
		if (ui.fini) {
			$('.bac-texte', etabli).textContent = ui.fini.client
				? 'Elle est au nom de ' + ui.fini.client + '. Les ' + P.argent(ui.fini.prix) + ' sont payés quand elle est ramassée.'
				: 'Le client la ramasse et paie en la prenant.';
		}
		var faces = $('#faces');
		Array.prototype.forEach.call(faces.children, function (b) {
			b.classList.toggle('actif', b.getAttribute('data-face') === ui.face);
			b.disabled = !ui.selection;
		});
		rendreCarte();
	}

	function rendreCarte() {
		var d = donneesCarte();
		if (impressionEnCours() && !ui.selection) d.vierge = true;
		carte.maj(d);
	}

	 

	function rendrePanneau() {
		var cle = ui.selection ? ui.selection.cle + '|' + ui.etape + '|' + formule() : 'vide';
		if (cle !== panneauConstruit) {
			if (pave && brouillon()) brouillon().pave = pave.sauver();
			pave = null;
			panneauConstruit = cle;
			var zone = P.vider($('#panneau-contenu'));
			if (!ui.selection) construireVide(zone);
			else if (ui.etape === 1) construireIdentite(zone);
			else if (ui.etape === 2) construireTenue(zone);
			else if (ui.etape === 3) construireSignature(zone);
			else construireImpression(zone);
		} else if (ui.selection) {
			if (ui.etape === 2) { majPhotoPanneau(); majGrilleTenues(); }
			if (ui.etape === 4) majImpressionPanneau();
		}
		rendreActions();
	}

	function construireVide(zone) {
		if (impressionEnCours()) {
			zone.appendChild(el('div.p-titre', { texte: 'Impression' }));
			zone.appendChild(el('div.p-texte', { texte: 'La presse termine une carte. Attends la fin avant de passer au client suivant.' }));
			zone.appendChild(el('div#bloc-progression'));
			majImpressionPanneau();
			return;
		}
		zone.appendChild(el('div.p-titre', { texte: 'Nouvelle carte' }));
		zone.appendChild(el('div.p-texte', { texte: 'Choisis un client à gauche pour commencer. Rien ne sort de la presse avant la dernière étape.' }));
		var liste = el('div.p-vide');
		[
			['1', 'Identité', 'Nom, prénoms, date et lieu de naissance, taille.'],
			['2', 'Tenue et photo', 'La tenue qu\'il portera en sortant. La Retouche n\'en comprend pas.'],
			['3', 'Signature', 'À la souris, ou tracée par la presse.'],
			['4', 'Impression', 'Une feuille de papier sécurisé, un film holo pour la Grande maison.']
		].forEach(function (e) {
			liste.appendChild(el('div.p-vide-etape', null, [el('span.pastille', { texte: e[0] }), el('div', null, [el('b', { texte: e[1] }), el('span', { texte: e[2] })])]));
		});
		zone.appendChild(liste);
	}

	 

	function construireIdentite(zone) {
		var b = brouillon();
		zone.appendChild(el('div.p-titre', { texte: 'Identité' }));
		zone.appendChild(el('div.p-texte', { texte: "Ce qui sera imprimé sur la carte. Rien n'est définitif avant l'impression." }));
		var champs = el('div.champs');

		function champTexte(cle, etiquette, options) {
			options = options || {};
			var input = el('input' + (options.mono ? '.mono' : ''), {
				type: 'text', spellcheck: 'false', autocomplete: 'off', maxlength: options.max || 40,
				placeholder: options.exemple || '', 'data-cle': cle
			});
			input.value = b.identite[cle] || '';
			input.addEventListener('keydown', function (e) {
				if (e.key === 'Escape') return;
				if (e.key === 'Enter') { e.preventDefault(); suivant(); return; }
				if (e.key.length === 1 || e.key === 'Backspace' || e.key === 'Delete') P.son('frappe');
			});
			input.addEventListener('input', function () {
				if (options.masque) {
					var avant = input.value;
					var apres = options.masque(avant);
					if (apres !== avant) input.value = apres;
				}
				b.identite[cle] = input.value;
				if (b.erreurs[cle]) { delete b.erreurs[cle]; majErreur(cle); }
				rendreCarte();
			});
			if (options.finSaisie) input.addEventListener('blur', function () {
				var v = options.finSaisie(input.value);
				if (v !== input.value) { input.value = v; b.identite[cle] = v; rendreCarte(); }
			});
			return el('label.champ', { 'data-champ': cle }, [etiquette, input]);
		}

		champs.appendChild(champTexte('nom', 'NOM', { max: 24 }));
		champs.appendChild(champTexte('prenoms', 'PRÉNOMS', { max: 32, exemple: 'Deux prénoms : séparés par une virgule' }));

		var sexe = el('div.bascule');
		['M', 'F'].forEach(function (s) {
			sexe.appendChild(el('button' + (b.identite.sexe === s ? '.actif' : ''), {
				texte: s, 'data-sexe': s,
				onclick: function () {
					if (b.identite.sexe === s) return;
					P.son('clic');
					b.identite.sexe = s;
					ui.filtre = s;
					Array.prototype.forEach.call(sexe.children, function (x) { x.classList.toggle('actif', x.getAttribute('data-sexe') === s); });
					rendreCarte();
				}
			}));
		});
		champs.appendChild(el('div.deux', null, [
			el('div.champ', null, ['SEXE', sexe]),
			champTexte('naissance', 'NÉ(E) LE', { mono: true, max: 10, exemple: 'JJ MM AAAA', masque: masqueDate })
		]));
		champs.appendChild(el('div.lieu-taille', null, [
			champTexte('lieu', 'LIEU DE NAISSANCE', { max: 28 }),
			champTexte('taille', 'TAILLE', { max: 6, exemple: '1,78 m', masque: masqueTaille, finSaisie: tailleNormale })
		]));

		var origine = P.origineDeNote(ui.selection.note);
		champs.appendChild(el('button.bouton-outil', { onclick: proposer }, [
			(function () {
				var s = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
				s.setAttribute('width', '16'); s.setAttribute('height', '16'); s.setAttribute('viewBox', '0 0 16 16');
				s.innerHTML = '<rect x="2" y="2" width="12" height="12" rx="3" stroke="#E6EAEC" stroke-width="1.4" fill="none"/><circle cx="5.5" cy="5.5" r="1.1" fill="#E6EAEC"/><circle cx="10.5" cy="10.5" r="1.1" fill="#E6EAEC"/><circle cx="8" cy="8" r="1.1" fill="#E6EAEC"/>';
				return s;
			})(),
			'Proposer un nom'
		]));
		if (origine) {
			var indice = el('div.indice');
			indice.appendChild(document.createTextNode('La note du client est suivie : origine '));
			indice.appendChild(el('b', { texte: P.nomOrigine(origine) }));
			indice.appendChild(document.createTextNode(' en priorité.'));
			champs.appendChild(indice);
		}
		zone.appendChild(champs);
		Object.keys(b.erreurs).forEach(majErreur);
	}

	function masqueDate(v) {
		var c = v.replace(/\D/g, '').slice(0, 8);
		if (c.length > 4) return c.slice(0, 2) + ' ' + c.slice(2, 4) + ' ' + c.slice(4);
		if (c.length > 2) return c.slice(0, 2) + ' ' + c.slice(2);
		return c;
	}
	function masqueTaille(v) {
		var c = v.replace(/[^\d,.]/g, '').replace('.', ',');
		var chiffres = c.replace(/,/g, '').slice(0, 3);
		if (chiffres.length > 1) return chiffres.charAt(0) + ',' + chiffres.slice(1);
		return chiffres;
	}

	function majErreur(cle) {
		var champ = document.querySelector('[data-champ="' + cle + '"]');
		if (!champ) return;
		var msg = brouillon().erreurs[cle];
		champ.classList.toggle('faux', !!msg);
		var ancien = champ.querySelector('.champ-erreur');
		if (ancien) ancien.parentNode.removeChild(ancien);
		if (msg) champ.appendChild(el('div.champ-erreur', { texte: msg }));
	}

	function proposer() {
		var b = brouillon();
		P.son('clic');
		b.tirages++;
		var id = P.proposerIdentite(b.identite.sexe, P.origineDeNote(ui.selection.note), b.graine + b.tirages * 7919);
		['nom', 'prenoms', 'naissance', 'lieu', 'taille'].forEach(function (k) { b.identite[k] = id[k]; });
		b.erreurs = {};
		panneauConstruit = '';
		rendrePanneau();
		rendreCarte();
	}

	 

	function construireTenue(zone) {
		var b = brouillon();
		var prenom = P.prenomDe(ui.selection.nom);
		zone.appendChild(el('div.p-titre', { texte: 'Tenue et photo' }));
		zone.appendChild(el('div.p-texte', {
			texte: formule() === 1
				? 'La photo est prise avec la tenue que ' + prenom + ' porte en ce moment.'
				: 'La photo est prise avec la tenue choisie. ' + prenom + ' la portera en sortant.'
		}));
		zone.appendChild(el('div.photo-boite#photo-boite'));
		if (formule() === 1) {
			zone.appendChild(el('div.note-formule', { texte: 'La Retouche ne comprend pas de tenue : ' + prenom + ' garde la sienne. Pour changer de tenue, il faut le Sur-mesure ou la Grande maison.' }));
		}
		var filtre = el('div.bascule');
		[['M', 'Homme'], ['F', 'Femme']].forEach(function (g) {
			filtre.appendChild(el('button' + (ui.filtre === g[0] ? '.actif' : ''), {
				texte: g[1], 'data-genre': g[0], disabled: formule() === 1,
				onclick: function () {
					if (ui.filtre === g[0]) return;
					P.son('clic');
					ui.filtre = g[0];
					Array.prototype.forEach.call(filtre.children, function (x) { x.classList.toggle('actif', x.getAttribute('data-genre') === ui.filtre); });
					majGrilleTenues(true);
				}
			}));
		});
		zone.appendChild(el('div.tenues-tete', null, [filtre, el('span.tenues-compte#tenues-compte')]));
		zone.appendChild(el('div.grille-tenues.defile#grille-tenues'));
		majPhotoPanneau();
		majGrilleTenues(true);
		if (!photos['portrait:' + cleTenue(b.tenue)] && !attentePortrait) demanderPortrait(b.tenue);
	}

	function majPhotoPanneau() {
		var boite = $('#photo-boite');
		if (!boite) return;
		var b = brouillon();
		var cle = 'portrait:' + cleTenue(b.tenue);
		var src = photos[cle];
		var etat = src ? 'photo:' + cle + ':' + src.length : attentePortrait && attentePortrait.lent ? 'lent' : 'attente';
		if (boite.getAttribute('data-etat') === etat) return;
		boite.setAttribute('data-etat', etat);
		P.vider(boite);
		if (src) {
			boite.appendChild(el('img', { src: src, alt: '' }));
			boite.appendChild(el('div.photo-legende', { texte: nomTenue(b.tenue) }));
		} else if (etat === 'lent') {
			boite.appendChild(el('div.photo-attente', null, [
				el('div.attente-texte', { texte: "La photo n'arrive pas." }),
				el('button.reessayer', { texte: 'Reprendre la photo', onclick: function () { P.son('clic'); attentePortrait = null; demanderPortrait(b.tenue); majPhotoPanneau(); } })
			]));
		} else {
			boite.appendChild(el('div.photo-balayage'));
			boite.appendChild(el('div.photo-attente', null, [el('div.obturateur'), el('div.attente-texte', { texte: 'Prise de la photo…' })]));
		}
	}

	var PICTO_TENUE = '<svg width="40" height="52" viewBox="0 0 150 200" aria-hidden="true"><path d="M8 200c2-40 18-60 42-66l25 18 25-18c24 6 40 26 42 66z" fill="#5B6168"/><ellipse cx="75" cy="86" rx="30" ry="37" fill="#9C8F86"/></svg>';
	var PICTO_GARDER = '<svg width="40" height="52" viewBox="0 0 150 200" aria-hidden="true"><path d="M8 200c2-40 18-60 42-66l25 18 25-18c24 6 40 26 42 66z" fill="none" stroke="#8A949B" stroke-width="6" stroke-dasharray="14 10"/><ellipse cx="75" cy="86" rx="30" ry="37" fill="#9C8F86"/></svg>';

	function majGrilleTenues(force) {
		var grille = $('#grille-tenues');
		if (!grille) return;
		var b = brouillon();
		var verrou = formule() === 1;
		var liste = serveur.tenues.filter(function (t) { var g = genreTenue(t); return !g || g === ui.filtre; });
		var signature = [ui.filtre, cleTenue(b.tenue), verrou, liste.length, Object.keys(photos).length].join('|');
		if (!force && grille.getAttribute('data-sig') === signature) return;
		grille.setAttribute('data-sig', signature);
		var defilement = grille.scrollTop;
		P.vider(grille);
		$('#tenues-compte').textContent = verrou ? '' : liste.length + (liste.length > 1 ? ' tenues' : ' tenue');

		function tuile(id, nom, picto) {
			var vignette = id !== null ? photos['vignette:' + id] : null;
			var choisie = cleTenue(b.tenue) === cleTenue(id);
			var bouton = el('button.tenue' + (choisie ? '.choisie' : '') + (vignette ? '.avec-vignette' : ''), {
				disabled: verrou && id !== null,
				onclick: function () {
					if (choisie || bloque()) return;
					P.son('clic');
					b.tenue = id;
					demanderPortrait(id);
					majGrilleTenues(true);
					majPhotoPanneau();
					rendreCarte();
				}
			});
			if (vignette) bouton.appendChild(el('img', { src: vignette, alt: '' }));
			else bouton.insertAdjacentHTML('beforeend', picto);
			bouton.appendChild(el('span.tenue-nom', { texte: nom }));
			return bouton;
		}
		grille.appendChild(tuile(null, 'Garder sa tenue', PICTO_GARDER));
		liste.forEach(function (t) { grille.appendChild(tuile(t.id, t.nom, PICTO_TENUE)); });
		grille.scrollTop = defilement;
	}

	 

	function construireSignature(zone) {
		var b = brouillon();
		var id = identitePropre();
		zone.appendChild(el('div.p-titre', { texte: 'Signature' }));
		zone.appendChild(el('div.p-texte', { texte: 'Signe à la souris dans le cadre, ou laisse la presse en fabriquer une.' }));
		var guide = id.nom ? (id.prenoms ? id.prenoms.charAt(0) + '. ' : '') + id.nom : '';
		var cadre = el('div.pave', null, [
			el('div.pave-ligne'), el('div.pave-croix', { texte: '×' }),
			el('div.pave-guide', { texte: guide }),
			el('div.pave-aide', { texte: 'Maintiens le clic gauche pour écrire' })
		]);
		zone.appendChild(cadre);
		var etat = el('div.etat-signature');
		zone.appendChild(el('div.boutons-deux', null, [
			el('button', { texte: 'Effacer', onclick: function () { P.son('clic'); pave.effacer(); } }),
			el('button', {
				texte: 'Signature auto',
				onclick: function () {
					P.son('clic');
					b.tirages++;
					var id2 = identitePropre();
					pave.automatique(id2.prenoms, id2.nom || ui.selection.nom, b.graine + b.tirages * 104729);
				}
			})
		]));
		zone.appendChild(etat);
		function majEtat() {
			etat.classList.toggle('ok', !!b.signature);
			etat.textContent = b.signature ? 'Signature enregistrée, elle apparaît sur la carte.' : "Pas encore de signature. Sans elle, la carte ne part pas à l'impression.";
		}
		pave = P.Pave(cadre, function (chemin) {
			b.signature = chemin;
			b.pave = pave ? pave.sauver() : null;
			majEtat();
			rendreCarte();
		});
		if (b.pave) pave.charger(b.pave);
		majEtat();
	}

	 

	function manques() {
		var liste = [];
		var e = valider();
		if (Object.keys(e).length) liste.push(["L'identité est incomplète", 1]);
		if (!brouillon().signature) liste.push(['Il manque la signature', 3]);
		if ((+serveur.papier || 0) < 1) liste.push(['Plus de papier sécurisé : pose une ramette contre la presse', 0]);
		if (formule() === 3 && (+serveur.film || 0) < 1) liste.push(['Plus de film holo : la Grande maison en demande un', 0]);
		return liste;
	}

	function construireImpression(zone) {
		var id = identitePropre();
		var f = formule();
		zone.appendChild(el('div.p-titre', { texte: 'Impression' }));
		zone.appendChild(el('div.p-texte', { texte: "La presse imprime, plastifie et découpe. L'enveloppe tombe dans le bac au nom de " + ui.selection.nom + " : personne d'autre ne peut la prendre." }));
		var prenomSeul = id.prenoms.split(',')[0].trim();
		var recap = el('div.recap');
		var ligne = function (a, b, manque) {
			return el('div.recap-ligne', null, [el('span', { texte: a }), el('span' + (manque ? '.manque' : ''), { texte: b })]);
		};
		recap.appendChild(ligne('Client', ui.selection.nom));
		recap.appendChild(ligne('Nouvelle identité', (prenomSeul + ' ' + id.nom).trim() || 'à remplir', !id.nom));
		recap.appendChild(ligne('Tenue', f === 1 ? 'La sienne (Retouche)' : nomTenue(brouillon().tenue)));
		recap.appendChild(ligne('Consommé', f === 3 ? '1 feuille, 1 film holo' : '1 feuille'));
		recap.appendChild(ligne('À encaisser', P.argent(prix())));
		zone.appendChild(recap);
		zone.appendChild(el('div#bloc-progression'));
		majImpressionPanneau();
	}

	function majImpressionPanneau() {
		var bloc = $('#bloc-progression');
		if (!bloc) return;
		var enCours = impressionEnCours();
		var sig;
		if (ui.fini) sig = 'fini';
		else if (enCours) sig = 'cours';
		else sig = 'attente:' + manques().map(function (m) { return m[0]; }).join('|');
		if (bloc.getAttribute('data-sig') !== sig) {
			bloc.setAttribute('data-sig', sig);
			P.vider(bloc);
			if (sig === 'fini') {
				bloc.appendChild(el('div.fin-texte', { texte: "L'enveloppe est dans le bac. Le client la ramasse et paie en la prenant ; sa couverture commence à ce moment-là." }));
			} else if (enCours) {
				bloc.appendChild(el('div.progression', null, [
					el('div.progression-tete', null, [el('span.phase-nom'), el('span.phase-pourcent')]),
					el('div.progression-fond', null, [el('div.progression-plein')]),
					el('div.phases', null, PHASES.map(function (p) { return el('span', { texte: p[0] }); }))
				]));
			} else {
				var m = manques();
				if (m.length) {
					var ul = el('ul');
					m.forEach(function (x) { ul.appendChild(el('li', { texte: x[0] + '.' })); });
					bloc.appendChild(el('div.alerte', null, ["Avant d'imprimer :", ul]));
				}
			}
		}
		if (enCours) majProgression(avancement());
	}

	function majProgression(p) {
		var bloc = $('#bloc-progression');
		if (!bloc) return;
		var nom = bloc.querySelector('.phase-nom');
		if (!nom) return;
		var ici = 0;
		for (var i = 0; i < PHASES.length; i++) if (p >= PHASES[i][1]) ici = i;
		var ph = PHASES[ici];
		var local = Math.min(1, Math.max(0, (p - ph[1]) / (ph[2] - ph[1])));
		nom.textContent = ph[0];
		bloc.querySelector('.phase-pourcent').textContent = Math.floor(local * 100) + ' %';
		bloc.querySelector('.progression-plein').style.width = (p * 100).toFixed(1) + '%';
		Array.prototype.forEach.call(bloc.querySelectorAll('.phases span'), function (s, i) {
			s.className = i < ici ? 'faite' : i === ici ? 'ici' : '';
		});
	}

	 

	function rendreActions() {
		var retour = $('#retour'), suiv = $('#suivant');
		var actions = $('#panneau-actions');
		actions.classList.toggle('cache', !ui.selection && !ui.fini);
		retour.disabled = !ui.selection || ui.etape === 1 || bloque() || !!ui.fini;
		retour.classList.toggle('cache', !!ui.fini);
		suiv.disabled = false;
		if (ui.fini) { suiv.textContent = 'Nouvelle carte'; return; }
		if (!ui.selection) return;
		if (ui.etape === 1) suiv.textContent = 'Suivant : la tenue';
		else if (ui.etape === 2) suiv.textContent = 'Suivant : la signature';
		else if (ui.etape === 3) suiv.textContent = "Suivant : l'impression";
		else if (impressionEnCours()) { suiv.textContent = 'Impression en cours…'; suiv.disabled = true; }
		else if (ui.envoi) { suiv.textContent = 'Envoi à la presse…'; suiv.disabled = true; }
		else {
			suiv.textContent = "Lancer l'impression · " + P.FORMULES[formule()].impression + ' s';
			suiv.disabled = manques().some(function (m) { return m[1] === 0; });
		}
	}

	function precedent() {
		if (!ui.selection || ui.etape <= 1 || bloque()) return;
		P.son('clic');
		ui.etape--;
		tout();
	}

	function suivant() {
		if (ui.fini) { nouvelleCarte(); return; }
		if (!ui.selection || bloque()) return;
		var b = brouillon();
		if (ui.etape === 1) {
			b.erreurs = valider();
			if (Object.keys(b.erreurs).length) {
				P.son('erreur');
				Object.keys({ nom: 1, prenoms: 1, naissance: 1, lieu: 1, taille: 1 }).forEach(majErreur);
				var premier = document.querySelector('.champ.faux input');
				if (premier) premier.focus();
				return;
			}
		}
		if (ui.etape < 4) { P.son('clic'); ui.etape++; tout(); return; }
		imprimer();
	}

	function imprimer() {
		var b = brouillon();
		var m = manques();
		if (m.length) {
			P.son('erreur');
			var aCorriger = m.filter(function (x) { return x[1] > 0; });
			if (aCorriger.length) {
				b.erreurs = valider();
				notifier(aCorriger[0][0] + '.', true);
				ui.etape = aCorriger[0][1];
				tout();
			} else notifier(m[0][0] + '.', true);
			return;
		}
		var id = identitePropre();
		var f = formule();
		var donnees = {
			ent: serveur.ent, commande: ui.selection.commande || null, client: ui.selection.userid,
			identite: id, tenue: f === 1 ? null : b.tenue, signature: b.signature,
			formule: f, numero: P.numeroCarte(id)
		};
		P.son('imprimer');
		ui.envoi = { depuis: Date.now() };
		P.action('imprimer', donnees);
		clearTimeout(imprimer.minuterie);
		imprimer.minuterie = setTimeout(function () {
			if (ui.envoi && !impressionEnCours()) {
				ui.envoi = null;
				P.son('erreur');
				notifier("La presse n'a pas démarré. Le message du serveur dit pourquoi.", true);
				tout();
			}
		}, 5000);
		tout();
	}

	function nouvelleCarte() {
		P.son('clic');
		if (ui.selection) delete brouillons[ui.selection.cle];
		ui.selection = null;
		ui.fini = null;
		ui.etape = 1;
		ui.face = 'recto';
		arreterAnimation();
		tout();
	}

	 

	function impressionEnCours() {
		return !!(impressionLocale && !ui.fini);
	}
	function avancement() {
		if (!impressionLocale) return 0;
		var d = Math.max(1, +impressionLocale.duree || 1);
		return Math.min(1, Math.max(0, (heureServeur() - impressionLocale.debut) / d));
	}

	
	
	var horlogeCalee = false;
	function recevoirImpression(imp, maintenant) {
		if (imp && typeof imp.maintenant === 'number') maintenant = imp.maintenant;
		if (typeof maintenant === 'number') { decalageHorloge = maintenant - Date.now() / 1000; horlogeCalee = true; }
		var actif = !!(imp && (imp.en_cours === undefined || imp.en_cours) && imp.debut);
		if (actif) {
			var nouveau = !impressionLocale || impressionLocale.debut !== +imp.debut;
			if (nouveau && !horlogeCalee) decalageHorloge = +imp.debut - Date.now() / 1000;
			impressionLocale = { debut: +imp.debut, duree: +imp.duree || 30, client_nom: imp.client_nom || '' };
			if (nouveau) {
				ui.envoi = null;
				ui.fini = null;
				if (ui.selection) ui.etape = 4;
				demarrerAnimation();
			}
		} else if (impressionLocale) {
			finImpression();
		}
	}

	function finImpression() {
		if (!impressionLocale) return;
		ui.fini = { client: impressionLocale.client_nom || (ui.selection && ui.selection.nom) || '', prix: prix(), sexe: ui.selection && ui.selection.sexe };
		impressionLocale = null;
		arreterAnimation();
		poserCalques(1);
		tout();
	}

	var animation = 0;
	function demarrerAnimation() {
		if (animation) return;
		var boucle = function () {
			animation = 0;
			if (!impressionLocale) return;
			var p = avancement();
			poserCalques(p);
			majProgression(p);
			if (p >= 1) { finImpression(); return; }
			animation = requestAnimationFrame(boucle);
		};
		animation = requestAnimationFrame(boucle);
	}
	function arreterAnimation() {
		if (animation) cancelAnimationFrame(animation);
		animation = 0;
		poserCalques(null);
	}

	
	function poserCalques(p) {
		var support = $('#support');
		var feuille = $('.impr-feuille'), tete = $('.impr-tete'), reflet = $('.impr-reflet');
		var porte = $('#porte-carte');
		if (p === null || p >= 1) {
			support.classList.remove('imprime', 'decoupe');
			porte.style.transform = '';
			porte.style.opacity = '';
			return;
		}
		support.classList.add('imprime');
		var i = Math.min(1, p / 0.45);
		feuille.style.top = (i * 100).toFixed(2) + '%';
		tete.style.top = (i * 391 - 1).toFixed(1) + 'px';
		tete.style.opacity = p < 0.45 ? '1' : '0';
		var pl = (p - 0.45) / 0.27;
		if (pl > 0 && pl < 1) {
			reflet.style.opacity = String(Math.sin(pl * Math.PI));
			reflet.style.transform = 'translateX(' + (-120 + pl * 360).toFixed(1) + '%) skewX(-12deg)';
		} else reflet.style.opacity = '0';
		support.classList.toggle('decoupe', p >= 0.72 && p < 0.86);
		var pli = Math.max(0, (p - 0.86) / 0.14);
		porte.style.transform = pli > 0 ? 'translateY(' + (pli * 40).toFixed(1) + 'px) scale(' + (1 - pli * 0.06).toFixed(3) + ')' : '';
		porte.style.opacity = pli > 0 ? String(1 - pli * 0.85) : '';
	}

	 

	var minuterieToast = 0;
	function notifier(texte, erreur) {
		var t = $('#toast');
		t.textContent = texte;
		t.classList.toggle('erreur', !!erreur);
		t.classList.add('visible');
		clearTimeout(minuterieToast);
		minuterieToast = setTimeout(function () { t.classList.remove('visible'); }, 3400);
	}

	function tout() {
		rendreBarre();
		rendreClients();
		rendreEtabli();
		rendrePanneau();
	}

	
	function brancherHolo() {
		var porte = $('#porte-carte');
		porte.addEventListener('mousemove', function (e) {
			var r = porte.getBoundingClientRect();
			var x = (e.clientX - r.left) / Math.max(1, r.width), y = (e.clientY - r.top) / Math.max(1, r.height);
			carte.el.style.setProperty('--holo', Math.round(20 + (x - 0.5) * 140 + (y - 0.5) * 60) + 'deg');
		});
		porte.addEventListener('mouseleave', function () { carte.el.style.removeProperty('--holo'); });
	}

	 

	function recevoirEtat(d) {
		if (!d || typeof d !== 'object') return;
		['ent', 'papier', 'film', 'gamme', 'maintenant'].forEach(function (k) { if (d[k] !== undefined) serveur[k] = d[k]; });
		if (Array.isArray(d.commandes)) serveur.commandes = d.commandes;
		if (Array.isArray(d.sur_place)) serveur.sur_place = d.sur_place;
		if (Array.isArray(d.tenues)) serveur.tenues = d.tenues;
		if (d.tarifs) serveur.tarifs = d.tarifs;
		
		if (Array.isArray(d.formules)) d.formules.forEach(function (f, i) {
			var loc = P.FORMULES[i + 1];
			if (!loc || !f) return;
			if (f.nom) loc.nom = f.nom;
			if (f.duree) loc.couverture = +f.duree;
			if (f.impression) loc.impression = +f.impression;
		});
		if (d.fiche !== undefined) serveur.client = d.fiche;
		else if (d.client !== undefined) serveur.client = d.client;
		ui.recu = true;

		
		if (ui.selection && ui.selection.type === 'commande' && !ui.fini && !impressionLocale && !ui.envoi) {
			var trouvee = null;
			(serveur.commandes || []).forEach(function (c) { if (String(c.id) === String(ui.selection.commande)) trouvee = c; });
			if (!trouvee || (trouvee.etat && trouvee.etat !== 'acceptee' && trouvee.etat !== 'fabrication')) {
				notifier('La réservation de ' + ui.selection.nom + " n'est plus valable.", true);
				ui.selection = null;
			} else {
				var s = selectionDepuisCommande(trouvee);
				ui.selection.formule = s.formule;
				ui.selection.prix = s.prix;
				ui.selection.note = s.note;
				ui.selection.nom = s.nom;
			}
		}
		
		var fiche = serveur.client;
		if (fiche && ui.selection && (String(fiche.userid) === String(ui.selection.userid) || (fiche.commande && fiche.commande === ui.selection.commande))) {
			if (fiche.nom) ui.selection.nom = fiche.nom;
			if (fiche.prix && ui.selection.type === 'commande') ui.selection.prix = fiche.prix;
			if (ui.selection.type === 'commande' && (fiche.formule || fiche.gamme)) ui.selection.formule = +fiche.formule || P.formuleDeGamme(fiche.gamme) || ui.selection.formule;
			if (fiche.sexe && !ui.selection.sexe) {
				ui.selection.sexe = fiche.sexe;
				var b = brouillon();
				if (!b.identite.nom && !b.identite.prenoms) { b.identite.sexe = fiche.sexe === 'F' ? 'F' : 'M'; ui.filtre = b.identite.sexe; panneauConstruit = ''; }
			}
		}
		if (d.impression !== undefined) recevoirImpression(d.impression, d.maintenant);
		else if (typeof d.maintenant === 'number') { decalageHorloge = d.maintenant - Date.now() / 1000; horlogeCalee = true; }
		tout();
	}

	function recevoirPhoto(d) {
		if (!d || !d.cle || !d.dataURL) return;
		var cle = String(d.cle);
		
		if (cle === 'client') cle = 'portrait:garder';
		else if (cle.indexOf('tenue:') === 0) cle = 'portrait:' + cle.slice(6);
		if (cle === 'portrait') cle = attentePortrait ? attentePortrait.cle : 'portrait:' + cleTenue(brouillon() ? brouillon().tenue : null);
		photos[cle] = d.dataURL;
		if (attentePortrait && attentePortrait.cle === cle) attentePortrait = null;
		if (cle.indexOf('portrait:') === 0) { rendreCarte(); majPhotoPanneau(); }
		else majGrilleTenues();
	}

	window.KP = {
		recevoir: function (type, donnees) {
			try {
				if (typeof donnees === 'string') { try { donnees = JSON.parse(donnees); } catch (e) {   } }
				if (type === 'etat') recevoirEtat(donnees);
				else if (type === 'photo') recevoirPhoto(donnees);
				else if (type === 'impression') { recevoirImpression(donnees, donnees && donnees.maintenant); tout(); }
				else if (type === 'erreur') {
					ui.envoi = null;
					P.son('erreur');
					notifier((donnees && donnees.texte) || "La presse a refusé l'impression.", true);
					tout();
				}
			} catch (e) {
				if (window.console) console.error('[presse] ' + type + ' : ' + (e && e.stack || e));
			}
		},
		carte: function (donnees) { P.modeCarte(donnees); }
	};

	 

	P.modeCarte = function (d) {
		d = typeof d === 'string' ? JSON.parse(d) : d || {};
		arreterAnimation();
		document.documentElement.className = 'mode-carte';
		P.vider(document.body);
		var c = P.carte.creer();
		c.maj({
			gamme: d.gamme, face: d.face === 'verso' ? 'verso' : 'recto', nom: d.nom, prenoms: d.prenoms, sexe: d.sexe,
			naissance: d.naissance, lieu: d.lieu, taille: d.taille, numero: d.numero, signature: d.signature,
			photo: d.photo, delivree: d.delivree, adresse: d.adresse, maintenant: d.maintenant, fin: d.fin, duree: d.duree
		});
		document.body.appendChild(c.el);
		var attentes = [document.fonts && document.fonts.ready ? document.fonts.ready : Promise.resolve()];
		if (d.photo && d.face !== 'verso') {
			attentes.push(new Promise(function (ok) {
				var img = c.photoImg;
				if (img.complete && img.naturalWidth) ok();
				else { img.onload = ok; img.onerror = ok; }
			}));
		}
		
		if (document.fonts && document.fonts.load) {
			attentes.push(document.fonts.load('600 15px Geist').catch(function () {}));
			attentes.push(document.fonts.load('500 15px "Geist Mono"').catch(function () {}));
		}
		Promise.all(attentes).then(function () {
			requestAnimationFrame(function () { requestAnimationFrame(function () { P.action('carte_prete', {}); }); });
		});
	};

	 

	function demarrer() {
		carte = P.carte.creer();
		$('#porte-carte').insertBefore(carte.el, $('#impression-calques'));
		$('#fermer').addEventListener('click', function () { P.son('clic'); P.action('fermer', {}); });
		$('#retour').addEventListener('click', precedent);
		$('#suivant').addEventListener('click', suivant);
		$('#bouton-sur-place').addEventListener('click', function () {
			if (bloque()) return;
			P.son('clic');
			ui.surPlace = !ui.surPlace;
			rendreClients();
		});
		Array.prototype.forEach.call($('#faces').children, function (b) {
			b.addEventListener('click', function () {
				var f = b.getAttribute('data-face');
				if (f === ui.face) return;
				P.son('clic');
				ui.face = f;
				rendreEtabli();
			});
		});
		document.addEventListener('keydown', function (e) {
			if (e.key === 'Escape' || e.keyCode === 27) { e.preventDefault(); P.action('fermer', {}); }
		});
		document.addEventListener('contextmenu', function (e) { e.preventDefault(); });
		brancherHolo();
		tout();
		P.action('pret', {});
	}

	if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', demarrer);
	else demarrer();
})(window.Presse);

</script>
</body>
</html>
]==]

