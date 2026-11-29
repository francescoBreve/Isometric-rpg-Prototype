# Prototipo 03: otto nuove armi (IN CORSO)

> **Stato: interrotto a metà per eseguire il prompt 04.** Questo documento dice da dove riprendere. La versione completa delle note (tabelle delle 11 armi, tag, scelte) va scritta alla ripresa.

## Fatto e verificato

- **Fase 0** (prerequisito del prompt 04):
  - danno al giocatore: `Hurtbox` sul layer 5, reazione al colpo (stato `STAGGER`), i-frame, `debug_god_mode`;
  - squadre (`CombatTeam`): decidono la maschera di hitbox, proiettili, aree, catene ed evocazioni;
  - proiettili riflettibili e distruggibili;
  - `KnockbackComponent`: spinta, attrazione verso la sorgente o verso un punto, lancio con corpo che colpisce, impatto contro i muri;
  - manichini attivi: torretta e aggressore (`ActiveDummy`), si accendono con F3 o con il pulsante nell'HUD.
- **Funzionalità di sistema:**
  - status: trabocco, stordimento, immobilizzazione, velocità d'attacco, status a chi colpisce, consumo e detonazione, `chance` con `CombatRng`, `bonus_vs_status`, cariche visibili;
  - attacchi: zona critica, `LEAP_TO_AIM`, velocità d'attacco, carica, parata con parata perfetta e contrattacchi, super armor;
  - spawn: `CHAIN`, `MINION`, `follow_source`, ancoraggi `ON_KILL` e `LAUNCH_END`;
  - regole dei moduli: i campi nuovi e i rispettivi segnaposto;
  - `DamageType`: `ELECTRIC` e `BIO`.
- **Dati:**
  - 8 armi in `data/weapons/` con i loro attacchi in `data/attacks/<arma>/`;
  - 9 status nuovi;
  - 4 fusioni firmate nuove;
  - il behavior `scripts/fusions/bastion_fist_behavior.gd`.

  Le 8 armi sono tra le `unlockable_weapons` e hanno un pickup ciascuna sulla rastrelliera dell'arena.
- **Verifica:**
  - `tools/check_scripts.gd` (tutti gli script compilati in un processo, warning come errori): nessun problema;
  - la validazione all'avvio non segnala nulla;
  - `tests/test_fusion.gd`: 140/140, compresi neutralità (90 impronte identiche al prototipo 02), le 110 coppie, l'unicità nelle due direzioni, la scalatura con la carica e i 4 override nuovi;
  - `tests/test_gameplay_smoke.gd` del prototipo 02: verde.

## Da fare per chiudere il prompt 03

1. **Test di gameplay delle meccaniche nuove**: il codice è pronto in `tests/pending/smoke_p03_mechanics.gd.txt`. Va incollato in fondo a `tests/test_gameplay_smoke.gd`, poi bisogna chiamare `await _test_prototype_03()` prima della stampa del risultato, eseguirlo e correggere ciò che non passa. Non è mai stato eseguito.
2. **Revisione della matrice** (`docs/fusion_matrix.md`, già rigenerata con 11 armi) alla ricerca di celle troppo simili, e correzione dei dati.
3. **Screenshot e prova a mano**: forme del braccio, icone, cariche visibili, scudo, catene, larve.
4. **Note complete**: tabella dei tag, delle 11 armi e delle 7 fusioni, layer aggiornati (6 = `allies`), scelte prese.

Il generatore usato per i dati del prototipo 03 è in `tests/pending/build_data_03.gd.txt`. È solo un riferimento: i `.tres` sono la fonte di verità.

## Scelte già prese (da riportare nelle note complete)

- **Immobilizzato** ignora spinte, attrazioni **e lanci**.
- **`ON_KILL`** vale solo per le uccisioni dovute a un colpo diretto dell'attacco: hitbox o spawn di base, non gli spawn aggiunti dai moduli né il danno nel tempo.
- **`HOST_CHARGE` non serve**: la carica produce una copia scalata dell'attacco prima delle `HostMetrics`.
- **Verifica degli script**: `--check-only` file per file è stato sostituito da `tools/check_scripts.gd`. Caricando gli script uno alla volta, i riferimenti incrociati tra classi facevano segnalare a Godot 4.5 risorse trattenute all'uscita, o lo facevano andare in crash, anche con script corretti.
- **Riferimenti ciclici evitati** per lo stesso problema di Godot: `HitEffect.consume_spawn` è `Resource`, `HostMetrics` non dipende da altri script, `ScaledValue.evaluate()` accetta un `Object`.
