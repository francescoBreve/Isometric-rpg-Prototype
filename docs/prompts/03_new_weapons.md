# Prompt: otto nuove armi di biomassa

## Contesto

Stai lavorando su un prototipo Godot **4.5** (Forward Plus, GDScript con tipi statici) di un action RPG roguelike isometrico in stile Hades, con armi di biomassa alla *Prototype*.

Il prototipo 02 è finito e verificato: 3 armi (braccio-lama, ghiandola lanciafiamme, sacca acida), sistema di fusione a tre livelli (regole di forma, regole per tag e `ScaledValue`, override firmati), test automatici e matrice delle fusioni.

**Prima di scrivere codice leggi tutto questo:**
- `docs/prototype_02_weapons_notes.md`: schema dati, ordine di risoluzione, ancoraggi, scelte prese, limiti noti. È **la tua specifica di partenza**;
- `docs/prototype_01_notes.md`: controller, linea temporale degli attacchi, layer di fisica;
- `docs/fusion_matrix.md`: com'è fatta oggi una coppia risolta;
- gli script in `scripts/weapons/`, `scripts/fusion/` e `scripts/combat/`;
- `tests/test_fusion.gd` e `tests/test_gameplay_smoke.gd`;
- almeno un'arma completa in `data/weapons/` con i suoi attacchi, per esempio `flame_gland.tres`.

Mantieni lo stile esistente: componenti piccoli, tutto nei dati (`.tres`, `@export`), commenti in italiano, nessun valore di bilanciamento nel codice, nessuna fusione scritta a mano per coppia salvo gli override firmati.

## Obiettivo

Aggiungere **8 nuove armi**, ognuna con:
- il suo moveset leggero/pesante e le sue combo;
- il suo **effetto da modulo**, con le 4 regole di forma obbligatorie più le regole per tag.

Ogni nuova meccanica richiesta dalle armi va implementata come **funzionalità generica del sistema**: un campo di dati, uno status, un tipo di spawn, un componente. Così sarà riutilizzabile da tutte le armi e da tutti i moduli, e non resterà codice specifico dell'arma.

Alla fine il gioco avrà 11 armi e 110 coppie ospite/modulo, tutte funzionanti, diverse tra loro e leggibili nella matrice.

**Il principio guida è questo.** Ogni arma porta **un'idea meccanica** (portata e critico, velocità, impatto, rimbalzo, marchio e detonazione, controllo, difesa, evocazioni). La sua regola di modulo deve tradurre quell'idea in ciascuna delle 4 forme d'attacco. Le idee di due moduli diversi non devono sovrapporsi: se due celle della matrice dicono la stessa cosa con parole diverse, una delle due va ripensata.

## Vincoli

- **Il vocabolario delle forme resta di 4 elementi**: `MELEE`, `PROJECTILE`, `AREA`, `CHANNEL`. Balzi, cariche, parate, prese ed evocazioni si esprimono con **tag** e con campi nuovi, non con nuove forme. Una forma in più obbligherebbe a riscrivere tutti i moduli.
- **Le 3 armi esistenti, le 6 coppie esistenti e le 3 fusioni firmate devono continuare a funzionare come oggi.** I test esistenti devono restare verdi: aggiornali solo dove un cambiamento è voluto, e motivalo.
- **Ogni nuovo campo deve avere un default neutro.** I `.tres` esistenti non vanno toccati per continuare a funzionare.
- **Tag condivisi**: riusa `finisher`, `opener`, `slash`, `thrust`, `pool`. Introduci solo i tag nuovi che servono e documentali in una tabella, insieme a quelli esistenti: `sweet_spot`, `pull`, `leap`, `charge`, `chain`, `pin`, `grab`, `guard`, `summon`, `detonate`.
- **Niente generatori casuali non controllati.** Le probabilità (per esempio "possibilità di immobilizzare") usano un RNG che i test possono fissare con un seed.

## Funzionalità di sistema da aggiungere

Sono le fondamenta: ogni voce va pensata per **tutti** gli ospiti e i moduli, non solo per l'arma che la introduce. I nomi sono indicativi.

### Bersagli, danno al giocatore, nemici di prova

Serve al Carapace (parata, super armor), allo Stordimento e alle larve alleate.

- **`KnockbackComponent`** (estratto dal manichino e riutilizzabile dai nemici futuri). Gestisce:
  - spinta, attrazione verso la sorgente (`PULL_TO_SOURCE`), attrazione verso un punto (`PULL_TO_POINT`) e lancio (`LAUNCH`);
  - **impatto contro i muri**: oltre una velocità soglia contro il layer 1, infligge danno (`wall_slam_damage` nel payload, `ScaledValue`);
  - il **corpo lanciato**: durante un `LAUNCH` il bersaglio diventa un proiettile che colpisce gli altri nemici che urta, con un payload derivato da quello del lancio.

  Estendi `AttackData.KnockbackMode` (o un campo nuovo `displacement`) di conseguenza, mantenendo `FORWARD`/`RADIAL` come oggi.
- **Danno al giocatore.** La hurtbox del giocatore (layer 5) riceve `HitPayload` dai nemici. Serve anche:
  - una **reazione al colpo** (stagger breve che interrompe l'attacco in corso, salvo super armor);
  - pochi i-frame dopo il colpo;
  - una barra della vita nell'HUD di debug;
  - un toggle `debug_god_mode`.
- **Squadre e proiettili nemici.** `Projectile`/`HitArea` ricevono una squadra (giocatore, nemici, alleati) che ne decide la maschera. Un proiettile **riflesso** cambia squadra e direzione.
- **Due manichini attivi**, nessuna IA vera, per l'arena:
  - **manichino torretta**: ogni N secondi spara un proiettile lento verso il giocatore, con un preavviso visivo;
  - **manichino aggressore**: se il giocatore è entro 2,5 m fa un colpo melee telegrafato (anticipazione ben visibile). Non si muove.

  Entrambi si fermano se sono storditi. Si attivano e disattivano dal Debug HUD (tasto `F2`).
- **Layer nuovo** `allies` per le larve alleate. Aggiorna la tabella dei layer nelle note.

### Estensioni degli status (`StatusEffectData`, `HitEffect`, `StatusEffectComponent`)

- **Status sul giocatore**: aggiungi uno `StatusEffectComponent` al Player. `HitEffect.apply_to_source: bool` applica lo status a chi colpisce invece che al bersaglio (Frenesia, Corazza).
- **Nuovi modificatori in `StatusEffectData`**:
  - `attack_speed_bonus` per carica;
  - `damage_taken_bonus` anche **negativo** (riduzione del danno);
  - `stuns: bool`: il bersaglio non agisce;
  - `roots: bool`: il bersaglio non si sposta e ignora attrazione e spinta. Decidi tu se ignora anche il lancio, e documentalo.
- **Trabocco** (`overflow_at_stacks`, `overflow_status`, `consume_on_overflow`): a N cariche lo status si consuma e ne applica un altro. Esempi: Shock → Stordimento, Avviluppato → Immobilizzato.
- **Consumo e detonazione** in `HitEffect`:
  - `consume_status` consuma lo status;
  - `damage_per_consumed_stack` (`ScaledValue`) infligge danno per carica consumata;
  - `heal_source_per_consumed_stack` cura chi colpisce;
  - opzionale: uno `AttackSpawn` generato sul bersaglio.

  Spine, larve e Frenesia lo usano. Valuta se "Fiamma Corrosiva" si possa esprimere ora solo con i dati: se sì, **lascia comunque il behavior com'è**, perché è la prova del meccanismo script. Annotalo e basta.
- **Condizionali** in `HitEffect`:
  - `chance` (0–1, default 1);
  - `bonus_vs_status` + `bonus_vs_status_multiplier`: danno extra se il bersaglio ha uno status.
- **Visualizzazione delle cariche** sul bersaglio, per gli status che lo richiedono: piccole mesh conficcate (spine), larve attaccate, scintille (Shock). Un campo di aspetto nello `StatusEffectData`.

### Estensioni degli attacchi (`AttackData`, `PlayerCombat`)

- **Zona critica** (`sweet_spot`): una fascia di distanza lungo la direzione dell'attacco (per esempio l'ultimo 25% della portata) con un moltiplicatore di danno. Per i proiettili, la fascia è una frazione della gittata percorsa. Il payload porta `is_critical`; il numero di danno critico è più grande e di un altro colore.
- **Movimento dell'attacco** (`movement_mode`):
  - `LUNGE` (quello attuale);
  - `LEAP_TO_AIM`: balzo verso il punto mirato, con distanza massima, arco visivo, invulnerabilità opzionale durante il volo, e rispetto dei muri.

  `PlayerCombat` deve ricevere il **punto mirato**, non solo la direzione.
- **Velocità d'attacco**: un moltiplicatore runtime che accorcia anticipazione, fase attiva, recupero e `combo_open_time`, ma non la finestra di combo né il buffer. Viene da statistiche del `ResolvedAttack` e dagli status sul giocatore. Anche i tween delle visuali devono seguirlo.
- **Attacchi a pressione prolungata** (`hold_mode: NONE | CHARGE | GUARD`). Serve l'evento di rilascio dell'input.
  - `CHARGE`: tempo minimo e massimo di carica. La carica (0–1) moltiplica le statistiche che l'attacco dichiara (danno, raggio degli spawn, knockback) **prima** di calcolare le `HostMetrics`, così i moduli che scalano sull'ospite scalano anche con la carica. Rilasciando prima del minimo parte una versione debole. Il movimento è rallentato mentre carichi, e un dash annulla la carica.
  - `GUARD`: mentre tieni premuto blocchi frontalmente (arco e riduzione del danno nei dati), e i primi `perfect_window` secondi sono una **parata perfetta**. La parata perfetta riflette i proiettili verso il cursore, stordisce l'aggressore melee e apre i rami `counter_light`/`counter_heavy`: attacchi di contrattacco disponibili solo per una breve finestra dopo una parata perfetta.
  - Un attacco a pressione prolungata in buffer parte solo se il tasto è ancora premuto quando può partire.
- **Super armor e riduzione del danno durante l'attacco**: campi del `ResolvedAttack`, alimentati dai dati dell'attacco e dalle regole dei moduli.

### Estensioni di spawn, regole e risoluzione

- **`AttackSpawn.Kind.CHAIN`** (rimbalzo). Parte da un punto o da un bersaglio e salta sul nemico più vicino non ancora colpito entro un raggio. Ha un numero di salti, un fattore di danno per salto ed effetti per ogni salto. La visuale è una linea spezzata. Usa una query fisica sul layer 4, non una scansione di tutti i nodi.
- **`AttackSpawn.Kind.MINION`** (evocazione). Genera una scena alleata con un'IA minima: cerca il nemico più vicino entro un raggio, lo raggiunge, gli si attacca e infligge un `HitEffect` per una durata, poi scompare. Prevedi un massimo di evocazioni vive per tipo (nei dati), oltre il quale si toglie la più vecchia.
- **`follow_source`** sugli spawn area: l'area segue il giocatore.
- **Nuovo ancoraggio `ON_KILL`**: dove muore un bersaglio ucciso da un colpo **diretto** dell'attacco. Documenta se valgono anche le morti per danno nel tempo, e come le attribuisci.
- **Nuovi campi di `ModuleRule`**, tutti con default neutro:
  - `range_multiplier` (portata di proiettili e canali);
  - `projectile_speed_multiplier`;
  - `projectile_radius_multiplier`;
  - `hit_interval_multiplier`;
  - `attack_speed_multiplier`;
  - `sweet_spot_add` (aggiunge o potenzia una zona critica);
  - `displacement` (aggiunge un'attrazione o un lancio ai colpi);
  - `wall_slam_damage`;
  - `grants_super_armor`;
  - `damage_taken_multiplier_during_attack`;
  - `lifesteal`;
  - `destroys_enemy_projectiles`.

  Aggiungi anche i segnaposto corrispondenti per le `description`, e aggiornane l'elenco in testa a `module_rule.gd`.
- **`ScaledValue`**: aggiungi la sorgente `HOST_CHARGE` solo se ti serve davvero dopo aver fatto passare la carica per le `HostMetrics`. Motiva la scelta.
- **`DamageType`**: aggiungi `ELECTRIC` e `BIO`, ciascuno con il suo colore per i numeri di danno.

## Le otto armi

Valori, nomi e dettagli sono indicativi: li bilanci tu, ma **rispetta il ritmo e l'idea** di ogni arma. Per ogni attacco indica nel `.tres` la `form` e i `tags`.

### 1. Coda frusta: portata e precisione

Media distanza (3,5–4,5 m), archi ampi. Premia chi colpisce con la punta.

```
L      frustata orizzontale lunga        MELEE  slash, sweet_spot (ultimo 25%: ×1,75)
L-L    frustata di ritorno               MELEE  slash, sweet_spot
L-L-L  schiocco: colpo dritto lunghissimo MELEE thrust, sweet_spot ampio, finisher
H      aggancio: il primo bersaglio colpito viene tirato verso il giocatore
                                         MELEE  grab, pull
H-L    frustata circolare a 360°         MELEE  slash
H-H    sferzata a terra in linea con piccola onda  MELEE + AREA spawn, finisher
```

**Modulo "Portata":**

| Forma | Effetto |
|---|---|
| MELEE | +30% di portata (hitbox) e una zona critica sull'ultimo 25% della hitbox ospite |
| PROJECTILE | +30% di gittata; colpo critico nell'ultimo 30% della gittata |
| AREA | +20% di raggio; all'apparire l'area attira i nemici verso il proprio centro |
| CHANNEL | +30% di lunghezza; ogni colpo tira leggermente i bersagli verso il giocatore |
| tag `finisher` | attira i nemici entro X m (scalato sulla hitbox) verso `IMPACT` |

### 2. Artigli uncinati: velocità

Corto raggio, rapidissima, tanti colpi piccoli. È l'arma che applica gli status più in fretta.

```
L          graffio                       MELEE  slash, opener
L-L        graffio inverso               MELEE  slash
L-L-L      raffica: 4 colpi in ~0,4 s    MELEE  slash (hit_interval)
L-L-L-L    squarcio a X                  MELEE  finisher
H          balzo verso il cursore (max ~6 m), impatto ad area all'atterraggio
                                         MELEE  leap (hitbox sferica all'arrivo)
H-L        raffica rotante dopo il balzo MELEE  slash
H-H        secondo balzo corto + schianto MELEE leap, finisher
```

**Modulo "Frenesia"** (status sul giocatore: +X% di velocità d'attacco per carica, massimo N cariche, si azzera quando la combo si azzera):

| Forma | Effetto |
|---|---|
| MELEE | ogni colpo +1 Frenesia |
| PROJECTILE | +30% di velocità dei proiettili; ogni proiettile che colpisce +1 Frenesia |
| AREA | le aree colpiscono più spesso (`hit_interval` ×0,7) |
| CHANNEL | canale più fitto (`hit_interval` ×0,7); +1 Frenesia ogni 3 colpi |
| tag `finisher` | consuma tutta la Frenesia: tanti graffi rapidi a `IMPACT` quante erano le cariche |

### 3. Pugno tumorale: impatto

Lenta e pesantissima, con un grande knockback. Ci si usano i muri.

```
L      gancio lento                      MELEE  opener
L-L    montante                          MELEE
L-L-L  doppio pugno a terra + onda d'urto piccola   MELEE + AREA spawn, finisher
H      carica (tieni premuto fino a ~1,2 s): onda d'urto frontale con danno, raggio
       e knockback proporzionali alla carica        AREA  charge
H-H    carica più rapida, pugno con affondo lungo   MELEE charge, thrust, finisher
L-H    schianto a terra ad area           AREA
```

**Modulo "Impatto":**

| Forma | Effetto |
|---|---|
| MELEE | knockback ×1,5; danno da impatto contro i muri (scalato sul danno) |
| PROJECTILE | proiettili più pesanti: knockback ×2 e danno da impatto contro i muri |
| AREA | knockback radiale ×1,5; piccola onda d'urto ad `AREA_END` |
| CHANNEL | ogni N colpi una spinta forte (esplosione a `WEAPON_TIP` con knockback) |
| tag `finisher` | onda d'urto a `IMPACT` con danno da impatto contro i muri |

### 4. Organo bioelettrico: rimbalzo e stordimento

Distanza media. Danno `ELECTRIC`. Accumula **Shock** (fino a 5 cariche); al massimo trabocca in **Stordimento** (~1,5 s).

```
L      arco elettrico: proiettile rapidissimo che all'impatto rimbalza su 2 nemici
                                         PROJECTILE  chain
L-L    arco con 3 rimbalzi               PROJECTILE  chain
L-L-L  tre archi a ventaglio             PROJECTILE  chain, finisher
H      scarica ad area attorno a sé, Shock x2         AREA
L-H    fulmine globulare: proiettile lento che fulmina i vicini durante il volo
                                         PROJECTILE  chain (spawn CHAIN a PROJECTILE_PATH)
H-H    campo elettrico persistente che segue il giocatore   AREA  follow_source, finisher
```

**Modulo "Conduzione":**

| Forma | Effetto |
|---|---|
| MELEE | ogni colpo rimbalza su 1 nemico vicino con il 30% del danno; +1 Shock |
| PROJECTILE | all'impatto rimbalzo su 2 nemici con il 25% del danno; +1 Shock |
| AREA | ogni colpo dell'area lancia un arco verso un nemico **fuori** dall'area |
| CHANNEL | +2 Shock per colpo (stordimento rapido) |
| tag `finisher` | fulmine a catena tra tutti i bersagli con Shock entro 8 m |

### 5. Lanciaspine dorsale: marchio e detonazione

Distanza. Applica **Spina**, uno status a cariche senza danno nel tempo e visibile sul bersaglio. Le detonazioni consumano le Spine e fanno danno per carica.

```
L      raffica di 3 aghi                 PROJECTILE  (ogni ago +1 Spina)
L-L    raffica di 5 aghi                 PROJECTILE
L-L-L  ago grande che fa detonare le Spine del bersaglio colpito
                                         PROJECTILE  detonate, finisher
H      spina grande e lenta che inchioda (Immobilizzato ~1,5 s)   PROJECTILE  pin
H-H    corona di spine: 8 aghi a 360°, poi detonazione di tutte le Spine entro 6 m
                                         PROJECTILE + AREA spawn  detonate, finisher
```

**Modulo "Spine":**

| Forma | Effetto |
|---|---|
| MELEE | ogni colpo lascia 1 Spina |
| PROJECTILE | ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali (`PROJECTILE_END`) |
| AREA | ogni colpo dell'area lascia 1 Spina; a fine area detona le Spine dei bersagli ancora dentro |
| CHANNEL | +1 Spina ogni 3 colpi |
| tag `finisher` | detona tutte le Spine dei bersagli colpiti (danno per carica scalato sul danno) |

Attenzione a non sovrapporsi al braccio-lama come modulo, che ad `AREA_END` genera spuntoni ossei: qui il punto è la detonazione, non gli spuntoni.

### 6. Massa tentacolare: controllo

Media distanza. Afferra, lancia, immobilizza. Lo status **Avviluppato** si accumula e trabocca in **Immobilizzato**.

```
L      presa e lancio: tentacolo dritto (~3,5 m); il primo bersaglio viene lanciato
       nella direzione di mira e danneggia chi urta        MELEE  grab, thrust
L-L    sferzata tentacolare ampia che spinge               MELEE  slash
L-L-L  doppia presa: lancia fino a 2 nemici               MELEE  grab, finisher
H      campo di tentacoli davanti al giocatore (~4 m): colpi a intervalli, Avviluppato
                                         AREA  pool
H-H    stritolamento: area che fa danno extra ai bersagli immobilizzati (`bonus_vs_status`)
                                         AREA  finisher
```

**Modulo "Presa":**

| Forma | Effetto |
|---|---|
| MELEE | 15% di possibilità di Immobilizzato breve (~0,6 s) |
| PROJECTILE | a `PROJECTILE_END` spunta un piccolo tentacolo che immobilizza chi è vicino |
| AREA | ogni colpo dell'area applica Avviluppato |
| CHANNEL | ogni colpo +1 Avviluppato (trabocca in Immobilizzato) |
| tag `finisher` | un tentacolo a `IMPACT` trattiene i nemici (area che immobilizza ~2 s) |

### 7. Carapace: difesa

Corto raggio. Richiede il danno al giocatore e i manichini attivi (vedi le funzionalità di sistema). Lo status **Corazza**, sul giocatore, riduce il danno subito per carica.

```
L      colpo di scudo (bash) che stordisce brevemente   MELEE  opener
L-L    bash con spinta                   MELEE
L-L-L  carica dello scudo: affondo lungo, knockback forte, stordimento   MELEE  thrust, finisher
H      parata (tieni premuto): blocco frontale; parata perfetta nei primi ~0,15 s
       → riflette i proiettili, stordisce l'aggressore, apre il contrattacco
                                         MELEE  guard
counter_light  contrattacco rapido       MELEE
counter_heavy  contraccolpo ad area      AREA   finisher
```

**Modulo "Carapace":**

| Forma | Effetto |
|---|---|
| regola globale (selettore: pesanti) | super armor e −30% di danno subito durante l'attacco |
| MELEE | ogni colpo +1 Corazza (−5% danno subito per carica, massimo 4) |
| PROJECTILE | +40% di raggio dei proiettili, che distruggono i proiettili nemici che incontrano |
| AREA | −25% di danno subito finché il giocatore è dentro una propria area |
| CHANNEL | super armor per tutto il canale |
| tag `finisher` | stordisce per ~0,5 s i bersagli colpiti |

### 8. Nido parassita: evocazioni

Distanza. Danno `BIO`. Lo status **Larva** (a cariche, danno nel tempo) è visibile sul bersaglio.

```
L      larva: proiettile lento che si attacca (+1 Larva)   PROJECTILE  opener
L-L    due larve                         PROJECTILE
L-L-L  sciame: 5 larve a ventaglio       PROJECTILE  finisher
H      richiamo: consuma tutte le Larve sui nemici entro ~12 m, danno per carica
       e cura per carica; le larve "tornano" visivamente al giocatore
                                         AREA  detonate
H-H    covata: genera 2 larve alleate (MINION)   AREA  summon, finisher
```

**Modulo "Infestazione":**

| Forma | Effetto |
|---|---|
| MELEE | colpi +1 Larva; le uccisioni generano 1 larva alleata (`ON_KILL`) |
| PROJECTILE | i proiettili che uccidono generano 2 larve alleate |
| AREA | l'area genera 1 larva alleata ogni 3 colpi |
| CHANNEL | furto di vita (`lifesteal`) del X% del danno |
| tag `finisher` | consuma le Larve dei bersagli colpiti e cura il giocatore per carica |

### Aspetto

Restano valide solo mesh primitive, tween e particelle semplici, come nel prototipo 02.

- Estendi `AttackData.ArmForm` e le visuali del braccio con una forma riconoscibile per ogni arma:

| Arma | Forma del braccio |
|---|---|
| Coda frusta | catena di segmenti che si stende |
| Artigli uncinati | tre uncini |
| Pugno tumorale | sfera gonfia |
| Organo bioelettrico | globo luminoso con scintille |
| Lanciaspine dorsale | spine sulla schiena o sull'avambraccio |
| Massa tentacolare | più cilindri sottili |
| Carapace | piastra piatta sull'avambraccio |
| Nido parassita | baccello con sfere piccole |

- Ogni arma ha la sua escrescenza da modulo (`growth_shape`, `growth_color`) e la sua icona generata, per il menu.

## Fusioni firmate nuove

Ne bastano quattro, che coprono tutti i meccanismi di override:

| Nome | Coppia (modulo → ospite) | Meccanismo | Effetto |
|---|---|---|---|
| **Frusta Voltaica** | Organo bioelettrico → Coda frusta | `EXTEND`, solo dati | i colpi critici della punta lanciano anche una catena da 3 rimbalzi |
| **Spine Incendiarie** | Ghiandola lanciafiamme → Lanciaspine | `EXTEND`, solo dati | le detonazioni delle Spine sono di fuoco e applicano Bruciatura per carica consumata |
| **Lancio Devastante** | Pugno tumorale → Massa tentacolare | `REPLACE` con attacco sostitutivo | L-L-L diventa un lancio unico potentissimo, con impatto contro i muri doppio e onda d'urto all'atterraggio; la combo resta L-L-L |
| **Pugno Bastione** | Carapace → Pugno tumorale | `FusionBehavior` | durante la carica di H il giocatore blocca frontalmente; una parata perfetta durante la carica la porta subito al 100% |

## Arena di test

- Un pickup per ogni nuova arma, magari raccolti in una "rastrelliera" a lato. `debug_unlock_all` le sblocca tutte.
- Aggiungi gruppi di 3–4 manichini ravvicinati (per rimbalzi, attrazioni e lanci), muri contro cui scagliarli, e i due manichini attivi.
- **Debug HUD**: velocità d'attacco corrente, carica in corso, stato della parata e finestra di contrattacco, status sul giocatore, larve alleate vive.

## Test

**Estendi `tests/test_fusion.gd`:**
- **Unicità**: con 11 armi, per ogni modulo, i risultati su ospiti diversi sono diversi; e **per ogni ospite, moduli diversi danno risultati diversi**. L'impronta del `ResolvedAttack` deve includere i campi nuovi.
- **Copertura**: ogni nuovo `ModuleEffect` ha le 4 regole di forma, e la validazione all'avvio non segnala nulla.
- **Scalatura con la carica**: lo stesso modulo su H del pugno caricato al 20% e al 100% produce valori diversi.
- **Neutralità**: le 3 armi originali senza moduli risolvono esattamente come prima (confronto con le impronte attuali, che vanno salvate **prima** di iniziare).
- I 4 override nuovi si applicano solo alle coppie e agli attacchi giusti.

**Estendi `tests/test_gameplay_smoke.gd`** con almeno un controllo per meccanica:
- zona critica;
- attrazione verso la sorgente e verso un punto;
- lancio con danno a un secondo manichino;
- impatto contro un muro;
- balzo verso il punto mirato, fermato da un muro;
- velocità d'attacco con la Frenesia (l'attacco dura meno);
- carica minima e massima, e annullamento con il dash;
- parata normale, parata perfetta con riflesso di un proiettile della torretta, contrattacco;
- super armor contro il colpo dell'aggressore;
- catena che non colpisce due volte lo stesso bersaglio;
- trabocco Shock → Stordimento, con l'aggressore che smette di attaccare;
- Immobilizzato che ignora l'attrazione;
- detonazione delle Spine con danno per carica;
- `chance` con seed fisso;
- `ON_KILL` che genera una larva alleata che raggiunge un manichino;
- furto di vita.

**Regressione**: tutti i controlli esistenti restano verdi.

## Ordine di lavoro

Ogni fase termina con:
- il gioco che parte senza errori né warning;
- tutti i test verdi;
- la matrice rigenerata;
- le note aggiornate, con lo stato raggiunto.

Se il lavoro si interrompe a metà, le note devono dire esattamente da dove riprendere.

0. **Preparazione**: salva le impronte attuali delle 3 armi (per il test di neutralità). Estrai il `KnockbackComponent`, aggiungi il danno al giocatore, le squadre dei proiettili e i due manichini attivi.
1. **Coda frusta**: zona critica, attrazioni, `range_multiplier`.
2. **Pugno tumorale**: `hold_mode CHARGE`, impatto contro i muri, carica nelle `HostMetrics`.
3. **Artigli uncinati**: `LEAP_TO_AIM`, velocità d'attacco, status sul giocatore, consumo di cariche sul giocatore.
4. **Organo bioelettrico**: `CHAIN`, trabocco, Stordimento, `follow_source`, `DamageType.ELECTRIC`.
5. **Lanciaspine dorsale**: consumo e detonazione, Immobilizzato, visualizzazione delle cariche.
6. **Massa tentacolare**: `LAUNCH` con corpo lanciato, `chance`, `bonus_vs_status`.
7. **Carapace**: `hold_mode GUARD`, parata perfetta, riflesso, rami di contrattacco, super armor, Corazza, distruzione dei proiettili nemici.
8. **Nido parassita**: `MINION`, `ON_KILL`, cura e furto di vita, `DamageType.BIO`.
9. **Fusioni firmate**, arena, rifinitura dell'HUD; revisione della matrice completa alla ricerca di celle troppo simili, e correzione dei dati dove serve.

Ogni arma della fase N deve funzionare anche come modulo di tutte le armi già presenti, e come ospite dei loro moduli, **prima** di passare alla fase N+1.

## Fuori scope

IA vera dei nemici, navigazione, pathfinding delle larve oltre "vai verso il bersaglio", rarità e livelli dei moduli, interazioni dedicate tra due moduli nello stesso ospite, interfaccia definitiva, audio, gamepad.

## Verifica e consegna

1. Esegui `--import`, `--check-only` con i warning promossi a errori, la scena principale headless per 600 frame, i due test e la generazione della matrice. Riporta l'output.
2. Controlla che tutti i percorsi `res://` esistano.
3. Aggiorna `docs/prototype_02_weapons_notes.md`, oppure crea `docs/prototype_03_weapons_notes.md` se diventa troppo lungo, con:
   - le nuove funzionalità di sistema e i loro campi;
   - la tabella dei tag;
   - la tabella delle 11 armi (moveset e modulo) e delle 7 fusioni firmate;
   - la tabella dei layer aggiornata;
   - le scelte prese dove questo prompt lasciava libertà;
   - le celle della matrice che hai corretto perché troppo simili.
4. Nel report finale distingui ciò che hai **verificato**, cioè eseguito e controllato, da ciò che hai solo **implementato**. Tutto l'aspetto visivo e la sensazione di gioco vanno nella seconda categoria, salvo screenshot reali.

## Criteri di accettazione

- [ ] Le 8 nuove armi si raccolgono, si impugnano e hanno moveset e combo giocabili, con un ritmo riconoscibile per ciascuna.
- [ ] Ogni nuova meccanica (zona critica, attrazione, lancio, impatto contro i muri, balzo, velocità d'attacco, carica, parata e riflesso, super armor, rimbalzo, trabocco e Stordimento, Immobilizzato, detonazione, evocazioni, furto di vita) è una funzionalità di sistema configurabile dai dati, usata da almeno un modulo **e** da almeno un moveset.
- [ ] Tutte le 110 coppie funzionano, e la matrice non mostra due celle equivalenti.
- [ ] Le 3 armi e le 3 fusioni firmate originali si comportano come prima; i test di neutralità e quelli esistenti passano.
- [ ] Le 4 nuove fusioni firmate funzionano e il loro nome compare nel menu e nell'HUD.
- [ ] I manichini attivi permettono di provare parata, super armor, Stordimento e larve alleate.
- [ ] Aggiungere una dodicesima arma richiede ancora solo `.tres`: un moveset e un `ModuleEffect` con le 4 regole di forma.
