# Prototipo 01 — Character controller isometrico

Prototipo per mettere a punto la sensazione dei controlli: movimento, mira, dash e combo con il braccio-lama. Godot 4.5, GDScript con tipi statici, solo mesh primitive.

Scena principale: `res://scenes/main/test_arena.tscn` (si avvia con F5).

> **Aggiornato con il prototipo 02.** Il braccio-lama ora è un'arma del sistema di armi modulari: armi, moduli e fusioni sono descritti in [`prototype_02_weapons_notes.md`](prototype_02_weapons_notes.md). Le parti di questo documento cambiate sono segnate con *(02)*.

## Comandi

| Tasto | Azione (Input Map) |
|---|---|
| W A S D | Movimento relativo allo schermo (`move_up/down/left/right`) |
| Mouse | Mira: il personaggio guarda sempre il cursore |
| Tasto sinistro | Attacco leggero (`attack_light`) |
| Tasto destro | Attacco pesante (`attack_heavy`) |
| Spazio / Shift sinistro | Dash (`dash`) |
| F1 | Mostra/nasconde hitbox (rosse) e hurtbox (blu) (`toggle_hitbox_debug`) |
| F2 | Mostra/nasconde l'interfaccia di debug, nascosta all'avvio (`toggle_debug_hud`) |
| E, Tab | *(02)* Raccogli un'arma, menu armi: vedi le note del prototipo 02 |

I tasti sono definiti nell'Input Map di `project.godot` (Progetto → Impostazioni → Mappa input). Gli script usano solo i nomi delle azioni.

### Albero delle combo

| Sequenza | Attacco | File |
|---|---|---|
| L | Taglio | `light_1.tres` |
| L-L | Rovescio | `light_2.tres` |
| L-L-L | Affondo largo (finale) | `light_3.tres` |
| L-H | Squarcio ascendente | `light_heavy.tres` |
| L-L-H | Spuntone (area frontale lunga) | `light_light_heavy.tres` |
| H | Fendente pesante | `heavy_1.tres` |
| H-L | Colpo di ritorno | `heavy_light.tres` |
| H-H | Schianto a terra (area circolare) | `heavy_heavy.tres` |

Tutti i file sono in `res://data/attacks/`.

L'interfaccia di debug in alto a sinistra è nascosta all'avvio: si mostra con F2. Per averla visibile da subito, attiva `show_on_start` sul nodo **DebugHUD** di `test_arena.tscn`. Mostra:
- lo stato del giocatore;
- l'attacco corrente con fase e tempo;
- la combo in corso (es. `L > L`) e il tempo rimasto nella finestra;
- il contenuto del buffer degli input;
- le cariche e la ricarica del dash, e se il giocatore è invulnerabile.

## Dove si regolano i parametri

Tutti i valori di bilanciamento sono `@export` e si modificano dall'Inspector, anche mentre il gioco è in esecuzione: seleziona il nodo nella scheda *Remoto* dell'albero della scena.

| Cosa | Dove |
|---|---|
| Velocità massima, accelerazione, frenata, cambio di direzione, velocità di rotazione, gravità | `player.tscn` → nodo **Movement** |
| Distanza, durata, curva di velocità, cooldown, numero di cariche, velocità in uscita, invulnerabilità | `player.tscn` → nodo **Dash** |
| Se il dash interrompe il recupero, la fase attiva o l'anticipazione di un attacco | **Dash** → gruppo *Interruzione degli attacchi* |
| Durata del buffer degli input di attacco, moltiplicatore danni, inizio dell'affondo | `player.tscn` → nodo **Combat** |
| *(02)* Attacchi iniziali della combo (`root_light` / `root_heavy`) | il `WeaponData` dell'arma, es. `data/weapons/blade_arm.tres` |
| Buffer del dash, intensità globale di hitstop e tremolio | `player.tscn` → nodo **Player** (radice). *(02)* Hitstop e tremolio di ogni colpo arrivano dal suo `HitPayload`: dall'attacco per il melee, dallo spawn per proiettili e aree |
| Tutti i valori di un singolo attacco (danno, tempi, hitbox, affondo, aspetto) | il suo `.tres` in `data/attacks/` |
| Angolo dei fendenti, durata dell'arco, afterimage, escrescenze | `player.tscn` → nodo **Visuals**. *(02)* Colore e forma a riposo del braccio vengono dal `WeaponData` impugnato |
| Angolo (yaw/pitch), `ortho_size`, smorzamento, tremolio della camera | `test_arena.tscn` → nodo **IsometricCamera** |
| Salute e rigenerazione dei manichini | `training_dummy.tscn` → nodo **Health** |
| Knockback, ritorno in posizione, lampeggio, tempo di rinascita dei manichini | `training_dummy.tscn` → radice **TrainingDummy** |

### Linea temporale di un attacco

```
|--- startup ---|-- active --|------ recovery ------|---- combo_window ----|
                 hitbox accesa       ^                 giocatore libero,
                                     combo_open_time   la combo prosegue
                                     (da qui si può già concatenare)
```

- **`startup_time` / `active_time` / `recovery_time`**: anticipazione, colpo e recupero. La hitbox è accesa solo durante `active_time`.
- **`combo_open_time`**: secondi dall'inizio del recupero dopo i quali il prossimo attacco della combo può interrompere il recupero. Se è uguale a `recovery_time`, si concatena solo a fine attacco. Questo campo non era nel prompt: l'ho aggiunto per separare quanto un colpo "impegna" da quanto dura la finestra.
- **`combo_window`**: dopo la fine dell'attacco, il tempo in cui un nuovo input prosegue la combo. Scaduto questo tempo, si riparte dall'attacco iniziale.
- **Buffer**: un input premuto fino a `input_buffer_time` (0,2 s) prima dell'apertura viene eseguito appena possibile. Un input premuto prima viene scartato.
- **`lunge_distance`**: l'affondo parte al 40% dell'anticipazione (`lunge_start_ratio` su **Combat**) e finisce con la fase attiva.

## Come aggiungere un attacco o un ramo di combo

L'albero è definito solo dai dati: non serve toccare il codice.

1. Nel FileSystem duplica un `.tres` simile in `data/attacks/` (tasto destro → Duplica) e dagli un nome nuovo.
2. Aprilo e modifica `id`, `display_name`, i tempi, il danno, la hitbox e l'aspetto:
   - *(02)* `form` (MELEE, PROJECTILE, AREA, CHANNEL) e `tags`: sono ciò che leggono le regole dei moduli;
   - `arm_form`: lama, massa, spuntone o *(02)* canna;
   - `swing_style`: orizzontale, ascendente, dall'alto o affondo;
   - i campi `slash_*` per l'arco del fendente.
3. Collegalo all'attacco precedente: nel `.tres` padre trascina il nuovo file in `next_light` o `next_heavy`.
4. Per un nuovo attacco **iniziale**, assegnalo a `root_light` o `root_heavy` del `WeaponData` dell'arma *(02: non più sul nodo Combat)*.
5. *(02)* Rigenera la matrice delle fusioni (`tools/generate_fusion_matrix.gd`) per vedere come i moduli trattano il nuovo attacco.

Regole:
- `null` in `next_light` / `next_heavy` vuol dire fine combo. Dopo il recupero si riparte da capo.
- Se nella finestra di combo si preme un tasto che non ha un ramo, la combo riparte dall'attacco iniziale di quel tasto.
- **Niente cicli**: un attacco non può puntare, direttamente o indirettamente, a uno che lo precede (es. `light_3 → light_1`). Godot non sa caricare Resource che si riferiscono a vicenda. Per far "ricominciare" una combo basta lasciare `null`.
- Tieni `active_time` ≥ 0,05 s circa (vedi i limiti noti).

## Struttura

```
scenes/main/test_arena.tscn       arena, camera, interfaccia di debug
scenes/player/player.tscn         giocatore e componenti
scenes/dummy/training_dummy.tscn  manichino
scripts/player/                   player.gd (stati), player_input.gd, player_movement.gd,
                                  player_dash.gd, player_combat.gd, player_visuals.gd, aim_indicator.gd
scripts/combat/                   attack_data.gd, hitbox.gd, hurtbox.gd, health_component.gd
                                  (02: più payload, status, spawn, proiettili e aree)
scripts/weapons/, scripts/fusion/ (02) armi, moduli e sistema di fusione
scripts/camera/                   isometric_camera.gd
scripts/dummy/                    training_dummy.gd
scripts/ui/                       debug_hud.gd, damage_number.gd
data/attacks/                     gli 8 AttackData della lama (02: più flame/, acid/, fusion/)
shaders/grid_floor.gdshader       pavimento a griglia
```

- **Macchina a stati**: un enum in `player.gd` (`IDLE`, `MOVE`, `DASH`, `ATTACK`). La motivazione è nel commento in cima allo script.
- **Componenti**: ognuno fa una cosa sola e il `Player` li coordina.
- **`PlayerInput`** è l'unico script che legge l'input. Per il gamepad basta aggiungere gli eventi all'Input Map e una sorgente di mira in `PlayerInput._update_aim()`, per esempio lo stick destro.
- **Layer di fisica**:

  | Layer | Uso |
  |---|---|
  | 1 | world |
  | 2 | player |
  | 3 | enemies |
  | 4 | enemy_hurtbox |
  | 5 | player_hurtbox |

  La hitbox del giocatore colpisce solo il layer 4.

## Verifica

**Verificato:**
- `godot --headless --path . --import` (Godot 4.5.1): tutte le 15 classi registrate, nessun errore.
- Scena principale eseguita headless per 180 frame: nessun errore a runtime.
- Tutti gli script controllati con `--check-only`, con tutti i warning GDScript attivi di default promossi a errori: nessun warning. Le impostazioni sono state messe solo temporaneamente in `project.godot` e poi ripristinate.
- Percorsi `res://` di `.tscn` e `.tres`: tutti esistenti, come conferma l'import senza errori.
- Test manuale di Francesco: tutto funzionante.

**Non verificato nel prototipo 01:** un test automatico del comportamento (movimento, dash, albero delle combo, buffer, colpi singoli, collisioni) era stato scritto ma è stato interrotto prima della fine.

*(02)* Ora `tests/test_gameplay_smoke.gd` verifica in automatico le combo L-L-L, L-L-H e H-H del braccio-lama con il buffer, e che i manichini ricevano danni. Movimento, dash e collisioni restano verificati solo a mano.

Avviare Godot rigenera da solo `.godot/` e crea i file `*.gd.uid` accanto agli script. Non sono modifiche manuali: i `.uid` vanno inclusi nel controllo di versione.

## Limiti noti

- **Hitbox a polling**: la hitbox controlla le sovrapposizioni ogni frame fisico. Il primo frame dopo l'accensione non vede ancora nulla. Una fase attiva più corta di circa 2 frame (0,033 s) potrebbe non colpire.
- **Hitstop globale**: usa `Engine.time_scale`, quindi rallenta tutto (anche animazioni di interfaccia future). Con i nemici converrà un hitstop per entità. *(02)* Il valore arriva dal `HitPayload` di ogni colpo.
- **Physics interpolation disattivata**: sui monitor sopra i 60 Hz il movimento può sembrare leggermente a scatti. Si attiva in `physics/common/physics_interpolation`, ma prima vanno controllati i tween sulle trasformazioni (braccio, arco, numeri di danno).
- **Dash durante la fase attiva**: con `cancels_attack_active` spento, il dash non è perso. Resta in buffer per `dash_input_buffer` (0,15 s) e parte appena inizia il recupero. Analogamente, un attacco premuto durante il dash parte alla fine del dash.
- **Collisione con i manichini**: il giocatore si scontra con i manichini e non può attraversarli con il dash.
- **Prospettiva isometrica**: il movimento verso l'alto e verso il basso dello schermo sembra più lento di quello laterale. È tipico della proiezione e non è compensato.
- **Salute del giocatore**: ci sono già `Health` e `Hurtbox`, con l'invulnerabilità durante il dash collegata, ma per ora niente infligge danni al giocatore.
- **Solo tastiera e mouse**: il gamepad è previsto nell'architettura ma non implementato.
- **Aspetto provvisorio**: l'arco del fendente si genera al volo con `SurfaceTool`; per gli archi verticali (L-H, H-H) la parte sotto il pavimento resta nascosta. Le afterimage sono copie della mesh del corpo e del braccio aggiunte alla scena corrente.
- **Nota sul prompt**: il prompt indicava `@export`, `@onready` e `signal.connect(callable)` come sintassi di Godot 3. In realtà sono la sintassi corretta di Godot 4 e sono state usate. Anche `move_and_slide()` senza argomenti è la forma di Godot 4.
