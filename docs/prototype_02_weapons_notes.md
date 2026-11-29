# Prototipo 02: armi modulari e fusione

Il braccio-lama è diventato una delle armi del gioco. Ogni arma ha il suo moveset e 2 slot modulo, e qualunque arma può fare da modulo per qualunque altra. Il risultato di una coppia nasce da **regole generiche per forma**, da **regole per tag** con valori scalati sull'ospite e, solo dove serve, da **fusioni firmate** per coppie specifiche.

Il controller, il dash e la linea temporale degli attacchi sono quelli del prototipo 01: vedi [`prototype_01_notes.md`](prototype_01_notes.md).

## Comandi nuovi

| Tasto | Azione (Input Map) |
|---|---|
| E | Raccogli un'arma a terra (`interact`). I pickup dell'arena si raccolgono anche solo passandoci sopra. |
| Tab | Menu armi di debug (`toggle_weapon_menu`). Il gioco va in pausa. Si chiude con Tab o Esc. |
| F2 | Mostra/nasconde l'interfaccia di debug (`toggle_debug_hud`), nascosta all'avvio: arma, moduli, regole e fusioni applicate all'attacco corrente. |

Il menu armi si usa **trascinando le icone**:

| Trascini | Su | Effetto |
|---|---|---|
| un'arma dell'inventario | **In mano** | la impugni; se era in uno slot ne esce, e l'ospite tiene gli altri moduli |
| un'arma dell'inventario | uno **slot modulo** | la inserisci nell'arma impugnata; se lo slot era occupato, l'occupante torna libero |
| un modulo | l'altro slot | lo sposta; se l'altro slot era occupato, i due moduli si scambiano |
| un modulo | l'**inventario** | lo togli dallo slot |

Scorciatoie: **doppio clic** su un'arma per impugnarla, **tasto destro** su un modulo per toglierlo.

Durante il trascinamento la casella sotto il cursore diventa **verde** (rilascio valido) o **rossa** (non valido). La ragione del rifiuto compare subito, prima di rilasciare.

Il pannello di destra mostra un'anteprima:
- passando sopra un'arma, cosa farà come modulo dell'arma impugnata, attacco per attacco, con il nome della fusione firmata se c'è;
- passando sopra "In mano", il moveset dell'arma.

Le icone sono disegnate in codice dai dati dell'arma: colore del modulo, colore e forma a riposo del braccio, escrescenza. Per usare un'immagine vera basta assegnare una texture al campo `icon` del `WeaponData`. I pallini colorati in basso a destra di un'icona sono i moduli inseriti in quell'arma.

**Per provare in fretta**, sul nodo **Arsenal** di `player.tscn` attiva `debug_unlock_all`: tutte le armi sono nell'inventario fin dall'avvio.

**Strumenti** (dalla cartella del progetto):

```
godot --headless --path . -s tests/test_fusion.gd                      # test della risoluzione
godot --headless --path . --fixed-fps 60 -s tests/test_gameplay_smoke.gd  # prova di fumo del gameplay
godot --headless --path . -s tools/generate_fusion_matrix.gd            # rigenera docs/fusion_matrix.md
```

## Le armi

| Arma | Ritmo | Moveset |
|---|---|---|
| **Braccio-lama** | rapida, da mischia | 8 attacchi `MELEE` del prototipo 01. Tag: `finisher` (L-L-L, H-H), `thrust` (L-L-H), `slash`, `opener`, ecc. |
| **Ghiandola lanciafiamme** | media distanza, pesanti lenti | L palla di fuoco (`PROJECTILE`, esplode all'impatto) → L-L palla rapida → L-L-L tre palle a ventaglio (`finisher`). H fiammata a cono (`CHANNEL`, il giocatore va a 0,2× della velocità) → H-H anello di fuoco (`AREA`, `finisher`). L-H getto lungo (`CHANNEL`). |
| **Sacca acida** | controllo della zona | L sputo acido (`PROJECTILE`) → L-L doppio sputo. H pozza acida persistente (`AREA`, colpisce ogni 0,5 s per 4 s) → H-H esplosione della pozza (`AREA`, `finisher`). |

### Le armi come moduli

| Forma dell'attacco ospite | Braccio-lama: "Taglio osseo" | Ghiandola: "Combustione" | Sacca: "Corrosione" |
|---|---|---|---|
| `MELEE` | +20% portata, Sanguinamento (intensità scalata sul danno) | +danno da fuoco e Bruciatura (scalati sul danno), arco infuocato | Corrosione (+12% danni subiti per carica) |
| `PROJECTILE` | perforazione +1, Sanguinamento | scia infuocata, scoppio a `PROJECTILE_END` (raggio scalato) | pozza acida a `PROJECTILE_END` |
| `AREA` | spuntoni ossei ad `AREA_END` (raggio e danno scalati) | aree +50% di durata, Bruciatura a ogni colpo | aree +30% di raggio, Rallentamento |
| `CHANNEL` | ogni 3 colpi un fendente osseo volante | ogni colpo +2 cariche di Bruciatura | Corrosione x2 a ogni colpo |
| tag `finisher` | fendente circolare attorno a `PLAYER` | esplosione a `IMPACT` (raggio scalato sulla hitbox) | pozza acida a `IMPACT` |

### Fusioni firmate

| Nome | Coppia (modulo → ospite) | Meccanismo | Effetto |
|---|---|---|---|
| **Napalm** | Ghiandola → Sacca | `EXTEND`, solo dati | Si somma al generico: sugli attacchi con tag `pool` aggiunge Bruciatura x2 e allunga le pozze del 25%. |
| **Lama Incandescente** | Ghiandola → Braccio-lama | `REPLACE` con attacco sostitutivo | L-L-H diventa "Affondo incandescente" (`data/attacks/fusion/incandescent_thrust.tres`), che lascia una linea di fuoco a terra. La combo resta L-L-H. |
| **Fiamma Corrosiva** | Sacca → Ghiandola | `FusionBehavior` | Un bersaglio che aveva già almeno 2 cariche di Corrosione, colpito dal fuoco, esplode: l'esplosione consuma la Corrosione e fa 8 danni per carica. Script: `scripts/fusions/corrosive_flame_behavior.gd`. |

Il quadro completo, coppia per coppia, con i valori risolti, è in [`fusion_matrix.md`](fusion_matrix.md).

## Schema dati

```
WeaponData (data/weapons/*.tres)
├─ root_light / root_heavy ──▶ AttackData ──next_light / next_heavy──▶ AttackData ...
│                               ├─ form: MELEE | PROJECTILE | AREA | CHANNEL
│                               ├─ tags: [StringName]
│                               ├─ damage_type, on_hit_effects: [HitEffect]
│                               ├─ melee_hitbox_enabled, hit_interval (colpi multipli)
│                               └─ spawns: [AttackSpawn] ──end_spawns──▶ [AttackSpawn]
├─ aspetto: colore e forma a riposo del braccio, escrescenza da impugnata e da modulo
└─ module_effect: ModuleEffect
     ├─ global_rule ............. ModuleRule (opzionale)
     ├─ melee_rule, projectile_rule, area_rule, channel_rule ... ModuleRule (obbligatorie)
     ├─ tag_rules: [ModuleRule] ── selector: AttackSelector (tag any/all, forma, L/H, id)
     └─ behavior: Script (FusionBehavior) + behavior_params

ModuleRule
├─ statistiche: damage_add (ScaledValue), damage/knockback_multiplier, hitbox_scale,
│               pierce_add, area_radius_multiplier, area_duration_multiplier
├─ on_hit_effects: [HitEffect] ──▶ StatusEffectData (Bruciatura, Sanguinamento, ...)
├─ extra_spawns: [AttackSpawn]
├─ tint
└─ description, con segnaposto: "Esplosione di fuoco ({radius} m, {spawn_damage} danni)"

FusionOverride (data/fusions/*.tres, caricati da soli)
├─ module_weapon + host_weapon (+ selector opzionale)
├─ mode: EXTEND | REPLACE
├─ fusion_name, description
├─ rule: ModuleRule
├─ replacements: [AttackReplacement (original_id, attack)]
└─ behavior: Script (FusionBehavior) + behavior_params

ScaledValue = base + factor × grandezza dell'ospite, con clamp opzionale.
  Grandezze: HOST_DAMAGE, HOST_HITBOX_SIZE, HOST_TOTAL_TIME, HOST_HIT_COUNT.
```

### Runtime

```
PlayerArsenal ── inventory: [WeaponInstance], equipped, registry: FusionRegistry
     │
 attacco ──▶ FusionResolver.resolve(equipped, attacco, L/H, registry) ──▶ ResolvedAttack
     │         (logica pura: nessun nodo, nessuna modifica ai .tres)
     ▼
 AttackRun ── spawn a tempo / all'impatto / a fine proiettile o area ──▶ AttackSpawner
     │         notifica i FusionBehavior                                ──▶ Projectile, HitArea
     ▼
 ogni colpo (hitbox del braccio, proiettile, area) ──▶ HitPayload ──▶ Hurtbox.receive_hit()
     ──▶ HealthComponent (danno per tipo) + StatusEffectComponent (status, Corrosione)
```

### Ordine di risoluzione

```
attacco ospite
  └─ un override REPLACE della coppia lo seleziona? ─sì─▶ base = attacco sostitutivo
                                                          (next_* restano quelli dell'originale)
  per ogni modulo, nell'ordine degli slot:
     1. regola globale del modulo        ┐ saltati per gli attacchi selezionati
     2. regola della forma dell'attacco  │ da un REPLACE di questo modulo
     3. regole per tag che corrispondono ┘
     4. override della coppia (regola EXTEND/REPLACE e behavior)
  infine: le modifiche accumulate si applicano a hitbox e spawn; gli spawn a
  PROJECTILE_* / AREA_END si agganciano ai proiettili e alle aree dell'attacco
```

### Ancoraggi

Le regole non conoscono mai la geometria dell'arma ospite: generano effetti in punti astratti.

| Ancoraggio | Dove e quando |
|---|---|
| `PLAYER` | piedi del giocatore, inizio della fase attiva (+ `delay`) |
| `WEAPON_TIP` | sotto il centro della hitbox dell'attacco, inizio della fase attiva |
| `IMPACT` | dove un colpo dell'attacco ha raggiunto un bersaglio (`max_triggers`, `spawn_on_miss`) |
| `PROJECTILE_END` | dove finisce ogni proiettile dell'attacco (bersaglio, muro, gittata) |
| `PROJECTILE_PATH` | lungo il volo di ogni proiettile, ogni `repeat_interval` secondi |
| `AREA_END` | alla fine di ogni area o esplosione dell'attacco |

Con `every_n_hits` > 0 uno spawn parte ogni N colpi invece che a tempo.

## Guida: aggiungere una nuova arma (solo `.tres`)

1. **Moveset.** Crea gli attacchi in `data/attacks/<arma>/`, duplicando un `.tres` simile. Per ogni attacco:
   - imposta `form`: deve essere coerente con quello che fa, perché la validazione controlla che un `PROJECTILE` abbia uno spawn proiettile, un `AREA` uno spawn area o esplosione, un `CHANNEL` un `hit_interval`;
   - aggiungi i `tags`; usa `finisher` per i finali, così i moduli esistenti li riconoscono;
   - per gli attacchi che colpiscono solo con gli spawn, metti `melee_hitbox_enabled = false` e compila `spawns`;
   - collega i rami con `next_light` / `next_heavy`.
2. **Arma.** Crea un `WeaponData` in `data/weapons/` con:
   - un `id` unico;
   - `root_light` / `root_heavy`;
   - l'aspetto: colore e forma a riposo del braccio, escrescenza da impugnata, `growth_shape` e `growth_color` da modulo.
3. **Effetto da modulo.** Nel `WeaponData` crea un `ModuleEffect` con `display_name`, `tint` e **le 4 regole di forma**. È la traduzione del potere dell'arma in mischia, proiettili, aree e canali: con queste 4 regole l'arma funziona subito con tutte le altre. Aggiungi `tag_rules` per i `finisher` o per altri tag. Usa gli `ScaledValue` per far scalare i numeri sull'ospite, e i segnaposto nelle `description` (l'elenco è in testa a `scripts/weapons/module_rule.gd`).
4. **Ottenerla in gioco.** Aggiungi l'arma a `unlockable_weapons` del nodo **Arsenal** (`player.tscn`). Serve anche perché la validazione all'avvio la consideri. Per raccoglierla a terra, metti un `scenes/world/weapon_pickup.tscn` nell'arena e impostane `weapon`.
5. **Verifica.**
   - Avvia il gioco: la validazione segnala con un warning `[Fusione]` le regole di forma mancanti, i segnaposto senza valore e le forme incoerenti.
   - Rigenera la matrice: la nuova arma compare da sola come riga e come colonna, perché lo strumento carica tutto `data/weapons/`. Controlla che ogni cella sia diversa e sensata.
   - Lancia i test: `test_fusion.gd` contiene già una prova (un'arma costruita solo in codice) che una nuova arma funziona con tutte le altre senza fusioni dedicate.

## Guida: aggiungere una fusione firmata

Basta creare un `FusionOverride` in `data/fusions/`: si carica da solo all'avvio. Imposta `module_weapon`, `host_weapon`, `fusion_name` e `description`; il nome compare nel menu, nell'HUD e nella matrice. Poi rigenera la matrice.

**A. `EXTEND`, solo dati** (esempio: `napalm.tres`)
1. Imposta `mode = EXTEND`.
2. Opzionale: un `selector` limita gli attacchi coinvolti (Napalm usa il tag `pool`); senza selettore vale per tutti.
3. In `rule` crea una `ModuleRule` con ciò che si aggiunge: effetti, spawn, statistiche, tinta. La regola generica del modulo resta attiva.

**B. `REPLACE` con attacco sostitutivo** (esempio: `lama_incandescente.tres`)
1. Duplica l'attacco originale dell'ospite in `data/attacks/fusion/` e modificalo: tempi, danni, aspetto, spawn. I suoi `next_light` / `next_heavy` vengono **ignorati**, quindi la combo dell'ospite non cambia mai.
2. Nell'override imposta `mode = REPLACE`. In `replacements` aggiungi un `AttackReplacement` con l'`original_id` dell'attacco da sostituire e il nuovo `attack`.
3. Per gli attacchi selezionati, globale, forma e tag di **quel** modulo vengono saltati. Gli altri attacchi dell'ospite restano generici. Un `rule` opzionale si applica comunque.

**C. Con `FusionBehavior`** (esempio: `fiamma_corrosiva.tres` + `scripts/fusions/corrosive_flame_behavior.gd`)
1. Crea uno script che `extends FusionBehavior` e ridefinisci solo gli hook che servono:
   - `on_attack_started(run)`
   - `on_hit(run, hurtbox, payload)`
   - `on_spawn_created(run, node)`
   - `on_attack_finished(run)`
2. Strumenti disponibili:
   - `run.resolved`, `run.source`, `run.direction`;
   - `run.spawn_extra(spawn, posizione, direzione, danno)` per generare effetti;
   - sul bersaglio, `hurtbox.status` con `get_stacks()` e `consume()`.
3. Metti i numeri in `behavior_params` dell'override, non nello script: `get_param_float("chiave", riserva)`.
4. Assegna lo script al campo `behavior` dell'override. Il sistema non va toccato; ogni attacco crea una nuova istanza del behavior.

## Scelte prese dove il prompt lasciava libertà

- **Moduli annidati: rifiutati.** Un'arma con moduli non entra in uno slot finché non viene svuotata, e un'arma che è già un modulo non può ospitarne altri. È più prevedibile che svuotarla in silenzio.
- **Quando si risolve: all'avvio di ogni attacco, senza cache.** Costa poche regole, è sempre coerente con armi e moduli correnti e non c'è nulla da invalidare.
- **`FusionRegistry` non è un autoload.** Lo crea e lo possiede il `PlayerArsenal`; test e strumenti ne creano uno proprio. Così il resolver resta puro e si testa senza scena.
- **Status**: Bruciatura (fuoco, danno nel tempo, fino a 5 cariche), Sanguinamento (fisico, danno nel tempo, fino a 8 cariche), Corrosione (+12% danni subiti per carica, fino a 4) e un quarto status, Rallentamento, per la regola `AREA` della sacca ("aree che rallentano"). Ho scelto il Sanguinamento invece di un bonus piatto: il componente degli status è generico, quindi uno status in più costa solo un `.tres`.
- **Due ancoraggi in più**: `PROJECTILE_PATH` per la scia infuocata e `AREA_END` per gli spuntoni ossei. Se l'attacco ospite non ha proiettili o aree, questi spawn ripiegano su `WEAPON_TIP`.
- **Colpi primari e secondari.** Solo i colpi dell'attacco stesso (hitbox del braccio e spawn di base) attivano gli spawn `IMPACT` / `every_n_hits` e contano per "ogni N colpi". I colpi degli spawn aggiunti dai moduli e delle reazioni no: così un'esplosione non genera esplosioni all'infinito.
- **Come si applicano le statistiche dei moduli:**
  - `damage_add` vale per il colpo del braccio e per gli spawn di base;
  - `damage_multiplier` vale per tutto;
  - `hitbox_scale` scala dimensione e distanza della hitbox;
  - i moltiplicatori delle aree valgono per tutte le aree dell'attacco, anche quelle aggiunte da altri moduli;
  - `pierce_add` vale per tutti i proiettili.
- **Effetti ereditati**: gli spawn portano gli effetti dell'attacco (`inherit_attack_effects`, attivo di default). Gli spawn dei moduli di solito lo disattivano e usano i propri.
- **Aspetto dei due slot:**
  - slot 1: tinge l'arco e gli spawn di base, e aggiunge un'escrescenza;
  - slot 2: aggiunge un'escrescenza e particelle del suo colore sul braccio (`secondary_color` nel `ResolvedAttack`);
  - gli spawn aggiunti da un modulo tengono il loro colore.
- **REPLACE di due moduli sullo stesso attacco**: vince lo slot 1 per l'attacco sostitutivo.
- **Anello di fuoco e pozze come spawn**, non come hitbox del braccio, per essere coerenti con la forma `AREA`. L'esplosione della pozza (H-H) esplode nel punto in cui la H mette la pozza; non fa esplodere le pozze già presenti.
- **`spawn_on_miss` solo per gli attacchi con hitbox del braccio.** I proiettili esplodono "all'impatto" solo se colpiscono qualcosa.
- **Fiamma Corrosiva**: per evitare reazioni a raffica con i colpi multipli, scatta solo se le cariche c'erano *prima* del colpo, con un cooldown per bersaglio di 1 s in tempo di gioco.
- **Pickup**: si raccolgono passandoci sopra; con `auto_pickup` spento serve E.
- **Menu**: inserisce i moduli solo negli slot dell'arma impugnata. L'anteprima mostra il modulo da solo nell'arma impugnata, a prescindere da cosa c'è nell'altro slot.
- **Drag & drop permissivo, regole invariate.** Rilasciare su uno slot occupato sostituisce l'occupante, e trascinare un modulo tra i due slot lo sposta o li scambia (`PlayerArsenal.place_module`). Con i pulsanti del prototipo andavano tolti a mano. Le regole restano quelle di sempre: niente moduli annidati, niente arma in se stessa, niente cambi durante attacco o dash, un'arma in un solo posto alla volta. `WeaponInstance.can_insert` resta rigido per default; lo spostamento e la sostituzione si attivano con due parametri opzionali.
- **Dati generati una volta da uno script** (fuori dal progetto). Da ora i `.tres` sono la fonte di verità e si modificano dall'Inspector.

## Verifica

**Verificato** (eseguito e controllato con Godot 4.5.1):
- `--import` senza errori né warning.
- Tutti gli script, compresi `tests/` e `tools/`, controllati con `--check-only` con i warning GDScript promossi a errori, come nel prototipo 01: nessun warning.
- Scena principale eseguita headless per 600 frame: nessun errore. Anche la validazione all'avvio non segnala nulla.
- `tests/test_fusion.gd`: **70 controlli su 70 superati**:
  - lama senza moduli identica alla base;
  - lama + ghiandola: esplosione e Bruciatura, sostituzione di L-L-H con l'albero invariato;
  - ogni coppia modifica qualcosa, e ogni modulo dà risultati diversi su ospiti diversi;
  - scalatura e clamp;
  - ordine degli slot con due moduli;
  - EXTEND e REPLACE;
  - un'arma creata solo in codice che funziona con tutte;
  - gli inserimenti rifiutati;
  - i `.tres` invariati, sia come valori sia come hash dei file.
- `tests/test_gameplay_smoke.gd`: **40 controlli su 40 superati**:
  - combo della lama come nel 01;
  - pickup;
  - cambio vietato durante un attacco;
  - tutte le 6 coppie in gioco sui manichini;
  - le 3 fusioni firmate in gioco (sostituzione di L-L-H, linea di fuoco a terra, Corrosione consumata);
  - due moduli insieme;
  - impugnare un modulo lo toglie dallo slot;
  - il menu: pausa, anteprima, inserimento, rifiuto, rimozione;
  - il drag & drop, simulato con le stesse chiamate che fa Godot: inserimento, sostituzione, spostamento tra slot, rifiuto mostrato durante il trascinamento, rimozione, impugnatura;
  - la morte di un manichino per danno nel tempo con più status attivi.
- Screenshot reali del menu (gioco avviato in finestra): icone, caselle vuote, badge, pallini dei moduli e anteprima sono disegnati correttamente.
- `docs/fusion_matrix.md` generato: 3 armi, 3 fusioni firmate, 0 problemi.
- Tutti i 67 percorsi `res://` citati da `.tscn` e `.tres` esistono.

**Non verificato:**
- **Tutto ciò che si vede.** In headless non c'è rendering: archi tinti, particelle, escrescenze, sacca pulsante, aspetto di proiettili e aree, leggibilità dell'HUD e del menu, colori dei numeri di danno.
- **La sensazione e il bilanciamento**, compresa la richiesta che con la sola lama "la sensazione sia identica". I numeri della lama non sono cambiati e i test lo confermano, ma la prova a mano resta da fare.
- **La mira reale con il mouse.** Nei test la direzione di mira è quella di un cursore fermo.
- **Il trascinamento fatto davvero con il mouse** (anteprima che segue il cursore, colori delle caselle mentre trascini): i test chiamano le stesse funzioni di Godot, ma il gesto vero non è stato provato.

## Limiti noti

- **Editor aperto durante il lavoro**: ho modificato `player.tscn`, `training_dummy.tscn`, `test_arena.tscn` e `project.godot` mentre l'editor era aperto. Se l'editor ha queste scene aperte e le salva, può sovrascrivere le modifiche: ricarica il progetto (Progetto → Ricarica progetto corrente).
- **Un solo input nel buffer**, come nel prototipo 01: premere tre tasti molto in fretta tiene solo l'ultimo.
- **Spawn per frame**: tanti proiettili con scia e pozze creano molti nodi. Le prestazioni con molti nemici non sono misurate.
- **Gli status non ricevono modificatori dai moduli** (per esempio "Bruciatura più lunga"). Si potrà aggiungere come campo di `ModuleRule`.
- **Niente interazioni dedicate tra i due moduli dello stesso ospite** (fuori scope). Il punto di estensione previsto è un nuovo criterio dell'`AttackSelector`, per esempio "presente il modulo X".
- **Livelli o varianti dei moduli** (fuori scope): si possono aggiungere come più `ModuleEffect` per `WeaponData`, scelti da un campo `level` del `WeaponInstance`.
- **Due limiti di Godot aggirati:**
  - `AttackSpawn.end_spawns` è `Array[Resource]` invece di `Array[AttackSpawn]`, perché un array tipizzato sulla propria classe fa trattenere lo script all'uscita (leak). Nell'Inspector accetta qualunque Resource, ma vengono usati solo gli `AttackSpawn`.
  - `HitEffect` è solo dati e la risoluzione sta in `ResolvedHitEffect`, per evitare un riferimento ciclico tra script con lo stesso effetto.
- **I proiettili volano a 1 m da terra** e si fermano solo contro il layer 1. Gli ostacoli più bassi di 1 m non li fermerebbero (nell'arena non ce ne sono).
