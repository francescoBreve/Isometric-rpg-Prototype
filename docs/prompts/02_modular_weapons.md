# Prompt: sistema di armi modulari (fusione)

## Contesto

Stai lavorando su un prototipo Godot **4.5** (Forward Plus, GDScript con tipi statici) di un action RPG roguelike isometrico in stile Hades, con armi di biomassa alla *Prototype*. Il prototipo 01 è finito e funziona: character controller, dash, e un **braccio-lama** con un albero di combo leggero/pesante.

**Prima di scrivere codice leggi:**
- `docs/prototype_01_notes.md`: comandi, parametri, linea temporale degli attacchi, limiti noti;
- `scripts/combat/attack_data.gd`: l'albero delle combo è definito dai dati, tramite `next_light`/`next_heavy`;
- `scripts/player/player_combat.gd`: buffer degli input, fasi dell'attacco, risoluzione della combo;
- `scripts/combat/hitbox.gd`, `hurtbox.gd`, `health_component.gd`;
- `scripts/player/player_visuals.gd` e `scenes/player/player.tscn`: forme del braccio, arco del fendente.

Mantieni lo stile esistente: componenti piccoli, tutto regolabile da `@export` o da Resource, commenti in italiano, nessun valore di bilanciamento scritto nel codice.

## Obiettivo

Trasformare il braccio-lama in una delle tante **armi modulari** del gioco, con un sistema di **fusione** ispirato ai giochi in cui un'abilità inserita come potenziamento in un'altra le dà un effetto che dipende sia da chi lo dà sia da chi lo riceve (es. *Transistor*). Non si tratta di copiarne le abilità: si riprende solo il principio di design.

1. **Ogni arma ha il suo moveset**: un attacco leggero e uno pesante, ciascuno con il proprio albero di combo (come il braccio-lama oggi).
2. **Ogni arma ha 2 slot modulo, generici**: un modulo inserito influenza tutta l'arma che lo ospita. Due moduli si sommano.
3. **Qualunque arma può fare da modulo per qualunque altra**, e il risultato deve essere **diverso e sensato per ogni coppia**. Il lanciafiamme dentro il braccio-lama non deve fare la stessa cosa che fa dentro la sacca acida.
4. **Aggiungere una nuova arma non deve richiedere di scrivere la fusione con ogni altra arma.** La nuova arma deve funzionare subito come modulo per tutte quelle esistenti, e le armi esistenti come moduli per lei, grazie a regole generiche.
5. **Sopra le regole generiche si possono definire override unici** per coppie specifiche (le "fusioni firmate"), senza toccare il codice del sistema.
6. **Il giocatore impugna una sola arma alla volta.** Le altre armi raccolte stanno nell'inventario e possono essere equipaggiate oppure inserite come moduli. I moduli si possono **togliere e riutilizzare** in qualunque momento (fuori dal combattimento attivo).

## Il modello di fusione (il cuore del lavoro)

La fusione di una coppia (modulo M → ospite H) si ottiene in **tre livelli**, applicati in ordine di specificità crescente:

### Livello 1: regole per forma (generiche, obbligatorie)

Ogni `AttackData` dichiara **una forma** presa da un vocabolario **fisso e piccolo**:

| Forma | Significato | Esempi |
|---|---|---|
| `MELEE` | Colpo ravvicinato con la hitbox del braccio | fendenti della lama, frustate |
| `PROJECTILE` | Genera uno o più proiettili | palla di fuoco, sputo acido |
| `AREA` | Genera una zona (istantanea o persistente) | anello di fuoco, pozza acida |
| `CHANNEL` | Colpi continui a intervalli | fiammata |

Ogni arma, nel suo `ModuleEffect`, fornisce **una regola per ciascuna forma**. Questa è la "traduzione" del suo potere nei quattro linguaggi d'attacco. Siccome ogni arma ospite ha un mix diverso di forme, ogni coppia produce automaticamente un risultato diverso. Per una nuova arma vanno scritte **4 regole**, non N fusioni.

La validazione (vedi "Strumenti") deve segnalare un `ModuleEffect` a cui manca la regola per una forma.

### Livello 2: regole per tag e scalatura sull'ospite

- **Tag liberi** sugli attacchi (`finisher`, `opener`, `thrust`, `slash`, ecc.). Il `ModuleEffect` può avere regole in più selezionate per tag, per esempio "sui `finisher`: esplosione all'impatto".
- **Valori scalati sull'ospite**: i numeri di una regola non sono assoluti, ma possono dipendere dall'attacco ospite tramite un tipo `ScaledValue` (`base` + `factor` × grandezza dell'ospite). Le grandezze disponibili sono: danno, dimensione della hitbox, durata totale dell'attacco, numero di colpi o di proiettili.

  Esempio: la Bruciatura data dal lanciafiamme scala con il danno del colpo ospite, e l'esplosione scala con la sua hitbox. Su un'arma rapida diventa tante piccole fiammate, su un pugno lento una grande esplosione. È così che la stessa regola "suona" diversa su ospiti diversi.
- **Punti di ancoraggio**: le regole generano effetti in punti astratti (`IMPACT` = dove è avvenuto il colpo, `WEAPON_TIP`, `PLAYER`, `PROJECTILE_END`), che ogni forma e ogni attacco sanno risolvere. Una regola non conosce mai la geometria specifica dell'arma ospite.

### Livello 3: override di coppia (opzionali, le "fusioni firmate")

- Una Resource **`FusionOverride`** identificata da `module_weapon` + `host_weapon`, con un selettore opzionale sugli attacchi (id, tag, forma).
- La modalità è una delle due:
  - **`EXTEND`**: si aggiunge al risultato generico;
  - **`REPLACE`**: sostituisce il risultato generico per gli attacchi selezionati.
- Può avere:
  - un **nome della fusione**, per esempio "Lama Incandescente", da mostrare nell'interfaccia;
  - degli **attacchi sostitutivi**. Un `AttackData` di sostituzione rimpiazza statistiche e aspetto di un attacco ospite, **ma i collegamenti `next_light`/`next_heavy` restano quelli dell'originale**, così l'albero delle combo dell'ospite non cambia mai.
- Per ciò che i dati non riescono a esprimere, un override (e anche un `ModuleEffect` generico) può indicare uno **script di comportamento** che estende una classe base **`FusionBehavior`**. La classe ha degli hook virtuali vuoti: `on_attack_started`, `on_hit`, `on_spawn_created`, `on_attack_finished`.

  È l'unico punto in cui si scrive codice per una fusione specifica, e non richiede modifiche al sistema.
- Gli override si **caricano automaticamente** da `res://data/fusions/` all'avvio. Usa `ResourceLoader.list_directory()` (Godot 4.4+), che funziona anche nei build esportati; `DirAccess` su `res://` vede i file `.remap`. Aggiungere un override = aggiungere un file `.tres`.

### Ordine di risoluzione

Per ogni attacco ospite, al suo avvio, si parte dall'`AttackData` base (oppure da quello sostitutivo di un override `REPLACE`). Poi, per ogni modulo nell'ordine degli slot, si applicano in sequenza:

1. effetti globali del modulo;
2. la regola della forma dell'attacco;
3. le regole per tag che corrispondono;
4. gli override `EXTEND` della coppia.

Un override `REPLACE` della coppia salta i passi 1–3 per gli attacchi che seleziona.

## Regole di gioco (rispettale)

- **Niente moduli annidati**: un'arma con moduli inseriti non può essere inserita a sua volta come modulo. Prima va svuotata. In alternativa, la si inserisce e i suoi moduli tornano nell'inventario: scegli una delle due soluzioni e documentala.
- Ogni arma è un **oggetto unico** nell'inventario. Si trova in un solo posto alla volta: impugnata, in uno slot, oppure libera. Un'arma non può stare in un proprio slot.
- **Impugnare un'arma che è dentro uno slot** la toglie da quello slot. L'arma che la ospitava tiene gli altri suoi moduli.
- Cambiare arma o cambiare moduli **azzera la combo** ed è vietato durante un attacco o un dash.
- **Due moduli diversi** applicano entrambi i loro effetti, nell'ordine slot 1 e poi slot 2. Per l'aspetto prevale il modulo dello slot 1, mentre il secondo aggiunge un dettaglio secondario: per esempio particelle o un'escrescenza di un altro colore. Le interazioni specifiche tra due moduli presenti nello stesso ospite sono fuori scope, ma non chiudere il design in modo da impedirle.
- **I file `.tres` di armi, attacchi, moduli e override non vanno mai modificati a runtime.** La fusione produce oggetti di runtime: copie oppure un contesto per l'attacco.

## Contenuti da creare

Le descrizioni qui sotto indicano l'intenzione di design. Valori, nomi e dettagli li bilanci tu.

### 1. Braccio-lama (già esistente, da migrare)

- Diventa un'arma: il suo `WeaponData` usa gli 8 `AttackData` esistenti, che devono **continuare a funzionare esattamente come ora**.
- Tutti i suoi attacchi esistenti sono `MELEE`. Aggiungi i tag: `light_3` e `heavy_heavy` sono `finisher`, `light_light_heavy` è `thrust`, e così via.
- **Come modulo, "Taglio osseo":**

| Forma | Effetto |
|---|---|
| MELEE | +portata della hitbox e Sanguinamento (scala con il danno) |
| PROJECTILE | i proiettili perforano +1 bersaglio e applicano Sanguinamento |
| AREA | alla fine dell'area, degli spuntoni ossei escono dal terreno |
| CHANNEL | ogni N colpi parte un piccolo fendente nella direzione del canale |
| tag `finisher` | un fendente circolare attorno a `PLAYER` |

### 2. Ghiandola lanciafiamme (nuova)

Come arma impugnata, albero indicativo:

```
L      palla di fuoco (PROJECTILE, esplode all'impatto o a fine gittata)
L-L    palla di fuoco più rapida
L-L-L  tre palle a ventaglio (finisher)
H      fiammata: cono frontale (CHANNEL), il giocatore rallenta molto
L-H    getto di fuoco dritto e lungo (CHANNEL)
H-H    anello di fuoco attorno al giocatore (AREA, finisher)
```

**Come modulo, "Combustione":**

| Forma | Effetto |
|---|---|
| MELEE | danno bonus da fuoco, Bruciatura, arco del fendente infuocato |
| PROJECTILE | i proiettili lasciano una scia infuocata ed esplodono in piccolo a `PROJECTILE_END` |
| AREA | le aree bruciano più a lungo e applicano Bruciatura a ogni colpo |
| CHANNEL | ogni colpo aggiunge cariche di Bruciatura in più |
| tag `finisher` | esplosione a `IMPACT`, con raggio scalato sulla hitbox ospite |

### 3. Sacca acida (nuova)

Serve a provare davvero i 2 slot, la combinazione di due moduli e gli override. Moveset piccolo:

```
L      sputo acido (PROJECTILE)
L-L    doppio sputo
H      pozza acida a terra davanti al giocatore (AREA persistente, colpi a intervalli)
H-H    esplosione della pozza (AREA, finisher)
```

**Come modulo, "Corrosione":**

| Forma | Effetto |
|---|---|
| MELEE | applica Corrosione (+X% di danno subito dal bersaglio) |
| PROJECTILE | una piccola pozza a `PROJECTILE_END` |
| AREA | aree più grandi, che rallentano i bersagli |
| CHANNEL | la Corrosione si accumula più velocemente |
| tag `finisher` | una pozza acida a `IMPACT` |

### 4. Override di esempio (almeno tre, uno per ogni meccanismo)

- **`EXTEND` (solo dati)** — Lanciafiamme → Sacca acida, **"Napalm"**: oltre all'effetto generico, le pozze acide diventano infuocate e infliggono Bruciatura.
- **`REPLACE` con attacco sostitutivo** — Lanciafiamme → Braccio-lama, **"Lama Incandescente"**: `light_light_heavy` (lo spuntone) diventa un affondo incandescente che lascia una linea di fuoco a terra. La combo resta L-L-H.
- **`FusionBehavior` (script)** — Sacca acida → Ghiandola lanciafiamme, **"Fiamma Corrosiva"**: un bersaglio con Corrosione colpito dal fuoco esplode e consuma lo status (una reazione). Serve a dimostrare che una meccanica nuova si aggiunge con un solo script, senza toccare il sistema.

Bilancia tempi, danni e dimensioni in modo che ogni arma abbia un ritmo diverso: la lama è rapida e da mischia, la ghiandola lavora a media distanza ed è più lenta nei pesanti, la sacca serve al controllo della zona.

## Architettura richiesta

I nomi sono indicativi: puoi cambiarli se motivi la scelta, ma la separazione delle responsabilità va mantenuta.

### Dati (Resource, in `.tres`)

- **`WeaponData`**: `id`, `display_name`, `root_light`, `root_heavy`, `module_effect: ModuleEffect`, aspetto (colore del braccio, forma a riposo, colore e forma dell'escrescenza quando fa da modulo).
- **`AttackData`** (estendi quello esistente, senza rompere i `.tres` attuali):
  - `form` (default `MELEE`) e `tags: Array[StringName]`;
  - `melee_hitbox_enabled: bool` (default `true`);
  - `spawns: Array[AttackSpawn]`: proiettili, aree, esplosioni, con momento di partenza, ancoraggio, offset, ventaglio e numero di copie;
  - `damage_type` e `on_hit_effects` di base;
  - `hit_interval`, per i colpi multipli dei `CHANNEL` e delle aree persistenti.
- **`AttackSpawn`**: una scena o un tipo (`Projectile`, `HitArea`, `Explosion`) con i suoi parametri (velocità, gittata, perforazione, raggio, durata, intervallo). Anche questi parametri possono essere `ScaledValue`.
- **`ModuleEffect`**:
  - `display_name` del modulo;
  - `global` (una `ModuleRule` opzionale);
  - `form_rules`: una `ModuleRule` per ogni forma, obbligatorie;
  - `tag_rules: Array[ModuleRule]`;
  - `behavior: Script` opzionale (`FusionBehavior`).
- **`ModuleRule`**:
  - selettore (tag `any`/`all`, tipo L/H, forma);
  - modifiche alle statistiche (moltiplicatori e somme, anche `ScaledValue`);
  - `on_hit_effects`;
  - `extra_spawns`;
  - tinta;
  - un **`description`** con segnaposto, per esempio `"Esplosione di fuoco ({radius} m) all'impatto"`. Si compila con i valori risolti sull'ospite, ed è usata da interfaccia e strumenti.
- **`ScaledValue`**: `base`, `factor`, `source` (NONE, HOST_DAMAGE, HOST_HITBOX_SIZE, HOST_TOTAL_TIME, HOST_HIT_COUNT), più un clamp minimo e massimo.
- **`FusionOverride`**: come descritto nel livello 3.
- **`HitEffect`** / **`StatusEffectData`**: danno bonus di un tipo, applicazione di uno status (Bruciatura, Corrosione, Sanguinamento) con durata, intensità e regola di cumulo.

### Runtime

- **`WeaponInstance`** (`RefCounted`): un riferimento a un `WeaponData` e `slots: Array[WeaponInstance]` di dimensione 2. Fornisce `can_insert(module, slot)`, che restituisce anche la ragione del rifiuto, e poi `insert` e `remove`.
- **`PlayerArsenal`**: un nuovo componente del Player. Tiene l'inventario e l'arma impugnata, ed emette i segnali `weapon_equipped` e `modules_changed`. Il braccio-lama c'è all'avvio ed è impugnato.
- **`FusionRegistry`**: carica gli override all'avvio e li indicizza per coppia. Va bene un autoload solo se motivato; altrimenti un oggetto di proprietà dell'arsenale.
- **`FusionResolver`**: è il cuore del sistema e va scritto come **logica pura, testabile senza scena**.
  - Input: un `WeaponInstance` impugnato, un `AttackData`, il registro.
  - Output: un **`ResolvedAttack`** con statistiche effettive, effetti, spawn, tinta, nome della fusione eventualmente attiva, l'elenco delle regole e degli override applicati (per il debug), e i behavior da notificare.
  - Calcolalo quando cambiano arma o moduli, tenendo una cache per attacco, oppure all'avvio dell'attacco: scegli e motiva.
- **`PlayerCombat`**:
  - legge `root_light`/`root_heavy` dall'arma impugnata e usa il `ResolvedAttack` per hitbox, danni e spawn;
  - lascia identici buffer, fasi, finestre di combo e cancellazione con il dash;
  - gli hook di `FusionBehavior` partono da qui e dai proiettili e dalle aree.
- **Danni**: sostituisci `receive_hit(damage, knockback, source)` con un oggetto **`HitPayload`** (danno, tipo, knockback, sorgente, effetti, hitstop, riferimento al `ResolvedAttack`). Melee, proiettili e aree usano tutti lo stesso percorso. Aggiorna i manichini e i numeri di danno, che vanno colorati per tipo di danno.
- **`StatusEffectComponent`**: un nuovo componente sui bersagli per gli status attivi. Deve permettere a un behavior di leggere e consumare uno status, che serve per "Fiamma Corrosiva".
- **Proiettili e aree**: scene riutilizzabili in `scenes/combat/` che usano `Hitbox`/`Hurtbox` e i layer di fisica esistenti (la hitbox del giocatore colpisce solo il layer 4, i muri sono sul layer 1). Hitstop e screen shake vengono dal payload: valori bassi per i proiettili.
- **Aspetto**: il braccio cambia colore e forma in base all'arma impugnata. Ogni modulo inserito aggiunge sul braccio una piccola **escrescenza visibile** del colore del modulo, e tinge archi e proiettili. Restano valide solo mesh primitive, tween e particelle semplici.

## Strumenti e interfaccia

- **Validazione** (all'avvio in debug e nei test). Segnala con `push_warning`:
  - i `ModuleEffect` a cui manca una regola di forma;
  - gli override che puntano ad armi o attacchi inesistenti;
  - i segnaposto di `description` senza valore;
  - gli `AttackData` senza `form` coerente con i suoi spawn.
- **Matrice delle fusioni**: uno script headless (`tools/generate_fusion_matrix.gd`) che genera `docs/fusion_matrix.md`.
  - Contiene una tabella **ospite × modulo** in cui ogni cella riporta il nome della fusione, se esiste un override, e le descrizioni risolte, raggruppate per attacco o per forma.
  - È lo strumento con cui il game designer verifica a colpo d'occhio che ogni coppia sia diversa e sensata. Va rigenerato dopo ogni modifica ai dati.
- **Raccolta in arena**: nella `test_arena.tscn`, un pickup per la ghiandola lanciafiamme e uno per la sacca acida, che si raccolgono passandoci sopra o con `interact` (E).
- **Menu armi di debug** (`Tab`, azione `toggle_weapon_menu`). Il gioco va in pausa mentre è aperto. Il menu permette di:
  - vedere inventario, arma impugnata e i suoi 2 slot;
  - impugnare un'arma, inserire un modulo e toglierlo;
  - vedere la ragione di un inserimento rifiutato;
  - **vedere un'anteprima di cosa farà un modulo prima di inserirlo**: le descrizioni risolte sull'arma impugnata e il nome della fusione firmata, se c'è.

  Per provare in fretta aggiungi il toggle `debug_unlock_all`, che mette tutte le armi nell'inventario all'avvio.
- **Debug HUD**: arma impugnata, moduli, e per l'attacco corrente la forma, i tag, le regole e gli override applicati e il nome della fusione. Sui manichini, gli status attivi (etichetta e tinta).

## Test automatici

Crea `tests/test_fusion.gd`, eseguibile con `godot --headless --path . -s tests/test_fusion.gd`. Deve verificare almeno:

- braccio-lama senza moduli → risultato identico all'`AttackData` di base;
- lama + lanciafiamme: `light_3` (finisher) riceve l'esplosione e la Bruciatura, `light_1` la Bruciatura ma non l'esplosione, `light_light_heavy` è sostituito da "Lama Incandescente" e i suoi `next_light`/`next_heavy` sono quelli originali;
- **ogni coppia** ospite ≠ modulo tra le 3 armi produce almeno una modifica rispetto alla base;
- **per ogni modulo**, i risultati su ospiti diversi sono diversi tra loro (confronta le descrizioni risolte o un'impronta del `ResolvedAttack`);
- **scalatura**: la stessa regola su due attacchi con danno o hitbox diversi produce valori diversi e dentro i clamp;
- lama + lanciafiamme + acida: entrambi gli effetti, nell'ordine degli slot;
- l'override `EXTEND` si somma al generico e il `REPLACE` lo sostituisce solo sugli attacchi selezionati;
- **un'arma di test creata solo nel test** (`WeaponData` + `ModuleEffect` costruiti in codice, senza override) funziona come modulo per tutte le armi esistenti e come ospite per tutti i moduli esistenti. È la prova che una nuova arma non richiede fusioni dedicate;
- inserimenti rifiutati: un'arma in se stessa, la stessa arma in due posti, moduli annidati;
- i `.tres` originali non vengono modificati dalla risoluzione.

## Ordine di lavoro consigliato

Procedi per passi. **Alla fine di ogni passo il gioco deve partire senza errori.**

1. **Refactor senza cambiamenti di comportamento.** Introduci `HitPayload`, `form` e `tags`, `WeaponData` per la lama, e `PlayerArsenal` con la sola lama. Il gameplay deve restare identico.
2. **Proiettili, aree, colpi multipli e `StatusEffectComponent`.**
3. **Ghiandola lanciafiamme come arma impugnabile, e pickup.**
4. **`ModuleEffect` con regole di forma e tag, `ScaledValue`, `FusionResolver`, test** (senza override).
5. **`FusionOverride`, `FusionRegistry`, `FusionBehavior` e i tre override di esempio.**
6. **Sacca acida, menu armi con anteprima, aspetto dei moduli, debug HUD, matrice delle fusioni.**

## Fuori scope

Nemici con IA, rarità o generazione casuale delle armi, un'economia o un costo per i moduli, il salvataggio, l'interfaccia definitiva, l'audio, il gamepad, le interazioni dedicate tra due moduli nello stesso ospite. Prevedi però che più avanti i moduli potranno avere **livelli** o **varianti**, e che potranno esserci regole che dipendono dalla presenza di un altro modulo: non chiudere il design in modo da impedirlo.

## Verifica e consegna

1. Esegui `godot --headless --path . --import` e poi la scena principale headless per qualche centinaio di frame: nessun errore e nessun warning negli script, con lo stesso livello di warning del prototipo 01.
2. Esegui i test e riporta l'output, poi genera la matrice delle fusioni.
3. Controlla che tutti i percorsi `res://` di `.tscn` e `.tres` esistano.
4. Crea `docs/prototype_02_weapons_notes.md` con:
   - i nuovi comandi;
   - lo schema dati e l'ordine di risoluzione, con un diagramma testuale;
   - **una guida passo-passo per aggiungere una nuova arma**: moveset, `ModuleEffect` con le 4 regole di forma, eventuali tag, e verifica con la matrice;
   - **una guida per aggiungere una fusione firmata**, in tre versioni: solo dati `EXTEND`, `REPLACE` con attacco sostitutivo, e con `FusionBehavior`;
   - le scelte che hai preso dove il prompt lasciava libertà;
   - cosa non hai potuto verificare e i limiti noti.

   Aggiorna anche `docs/prototype_01_notes.md` dove è diventato inesatto.
5. Nel report finale distingui chiaramente ciò che hai **verificato**, cioè eseguito e controllato, da ciò che hai solo **implementato**.

## Criteri di accettazione

- [ ] Con solo il braccio-lama, combo, tempi, danni e sensazione sono identici al prototipo 01.
- [ ] La ghiandola lanciafiamme e la sacca acida si raccolgono, si impugnano e hanno un moveset giocabile.
- [ ] Tutte le 6 coppie ospite/modulo tra le 3 armi funzionano in gioco e sono visibilmente diverse tra loro.
- [ ] Le tre fusioni firmate ("Napalm", "Lama Incandescente", "Fiamma Corrosiva") funzionano e il loro nome compare nel menu e nell'HUD.
- [ ] Con due moduli nella stessa arma, entrambi gli effetti sono attivi e visibili.
- [ ] L'anteprima nel menu descrive correttamente cosa farà un modulo sull'arma impugnata.
- [ ] Una nuova arma si aggiunge creando solo `.tres` (moveset + `ModuleEffect`) e funziona subito con tutte le altre; una fusione firmata si aggiunge con un `.tres` in `data/fusions/` ed eventualmente un solo script `FusionBehavior`.
- [ ] I test passano e `docs/fusion_matrix.md` è generato.
