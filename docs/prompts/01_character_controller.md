# Prompt: prototipo character controller isometrico

## Contesto

Stai lavorando in un progetto Godot **4.5** (renderer Forward Plus) appena creato e vuoto: c'è solo `project.godot` e `icon.svg`. La cartella del progetto è la root del workspace.

Il gioco è un **action RPG roguelike in visuale isometrica**, con un combattimento rapido e reattivo nello stile di Hades. L'ambientazione è sci-fi body-horror alla *Prototype*: il protagonista trasforma il proprio corpo in armi di biomassa (braccio-lama, artigli, tentacoli, spuntoni). Questo primo prototipo serve solo a mettere a punto la **sensazione dei controlli** (game feel): non serve grafica definitiva.

## Obiettivo

Crea una scena giocabile in cui un personaggio, in visuale isometrica:

1. si muove con **WASD**;
2. mira con il **mouse** e si gira sempre verso il cursore;
3. fa uno **scatto (dash)** nella direzione del movimento, con un tempo di ricarica (cooldown);
4. ha un **attacco leggero** e un **attacco pesante** con il braccio-lama, che si possono concatenare in **combo** miste leggero/pesante.

Premendo F5 deve partire la scena di test e tutto quanto sopra deve funzionare.

## Scelte tecniche (rispettale)

- **Linguaggio: GDScript con tipi statici** (`var speed: float = 6.0`, funzioni con tipi di ritorno). Usa solo l'API di Godot 4.x, mai la sintassi di Godot 3 (`move_and_slide()` senza argomenti, `@export`, `@onready`, `signal.connect(callable)`).
- **Scena 3D con camera ortografica isometrica**, non tilemap 2D. Personaggio = `CharacterBody3D`.
- Tutti i valori da bilanciare (velocità, accelerazioni, distanza e durata del dash, cooldown, tempi degli attacchi, danni, dimensioni delle hitbox) vanno esposti con `@export` o in Resource, **mai scritti fissi nel codice**: voglio poterli regolare dall'Inspector mentre provo.
- Definisci le azioni di input nell'Input Map di `project.godot`, non come tasti scritti fissi negli script:
  - `move_up` W, `move_down` S, `move_left` A, `move_right` D
  - `dash` Spazio (e Shift sinistro)
  - `attack_light` tasto sinistro del mouse
  - `attack_heavy` tasto destro del mouse
- Non modificare la cartella `.godot/`.

## Requisiti dettagliati

### Camera

- `Camera3D` in proiezione ortografica, con un angolo fisso tipo Hades: rotazione orizzontale (yaw) di 45° e inclinazione verso il basso di circa 50–60°. L'angolo e la `size` della camera vanno esportati.
- Segue il personaggio con un leggero smorzamento (lerp), senza ruotare mai.
- Il movimento è **relativo alla camera**: W porta il personaggio verso l'alto dello schermo, non verso il -Z del mondo.

### Movimento

- Accelerazione e decelerazione regolabili (un movimento scattante ma non istantaneo), velocità massima regolabile.
- Normalizza l'input in diagonale.
- Gravità applicata, così il personaggio resta appoggiato al pavimento.

### Mira e rotazione

- Ogni frame proietta la posizione del mouse su un **piano matematico** (`Plane`) all'altezza del personaggio, intersecandolo con il raggio della camera (`project_ray_origin` / `project_ray_normal`). Non usare un raycast fisico: la mira deve funzionare anche sopra i buchi o gli ostacoli.
- Il personaggio ruota verso il punto mirato con una velocità di rotazione alta ma regolabile (non istantanea, ma quasi).
- Durante il dash il personaggio guarda nella direzione del dash. Durante un attacco resta orientato nella direzione bloccata all'inizio dell'attacco (vedi sotto).
- Mostra un piccolo indicatore a terra (decal o mesh piatta) sotto il cursore e/o una freccia di mira attorno al personaggio.

### Dash

- La direzione è quella dell'**input di movimento**. Se non c'è input, il dash va nella direzione in cui il personaggio sta guardando.
- Il dash copre una distanza fissa in un tempo breve (per esempio 0,15–0,2 s) con una curva di velocità regolabile. Non è un teletrasporto: rispetta le collisioni con i muri.
- Ha un cooldown regolabile (default intorno a 0,8 s). Prevedi già il supporto a più **cariche** di dash (`dash_charges`, default 1), che si ricaricano una alla volta.
- Durante il dash il personaggio è **invulnerabile** (i-frames): un flag `is_invulnerable` che più avanti verrà letto dal sistema dei danni.
- Il dash **può interrompere un attacco** durante la sua fase di recupero (come in Hades). Che possa interromperlo anche durante la fase attiva lo decide un flag esportato.
- Emetti i segnali `dash_started`, `dash_ended` e `dash_ready`.

### Attacchi e combo

Ogni attacco è descritto da un **Resource `AttackData`** (`.tres`) con almeno questi campi:
- `id`, `damage`, `knockback`
- `startup_time`, `active_time`, `recovery_time` (anticipazione, colpo, recupero)
- `combo_window`: la finestra, alla fine dell'attacco, in cui un nuovo input fa proseguire la combo
- `lunge_distance`: lo spostamento in avanti durante l'attacco
- `move_speed_multiplier`: quanto ci si può ancora muovere durante l'attacco
- forma, dimensione e offset della hitbox
- `next_light: AttackData` e `next_heavy: AttackData`: le transizioni dell'albero delle combo (`null` = fine combo)

L'albero delle combo è quindi **definito dai dati**, non dal codice. Crea questo albero iniziale (i nomi sono indicativi):

```
L  → L2 → L3 (finale: affondo largo)
L  → H  (L-H:   squarcio ascendente)
L2 → H  (L-L-H: spuntone che esce dal braccio, area frontale)
H  (fendente pesante lento)
H  → L  (H-L:   colpo rapido di ritorno)
H  → H  (H-H:   schianto a terra con piccola area circolare)
```

Regole:
- **Buffer degli input**: un input di attacco premuto fino a circa 0,2 s prima che si apra la finestra di combo viene memorizzato ed eseguito appena possibile. La durata del buffer è esportata.
- All'inizio di ogni attacco la direzione viene **bloccata verso il cursore** e il personaggio si gira subito in quella direzione.
- La hitbox (`Area3D`) è attiva **solo durante `active_time`** e colpisce ogni bersaglio **una sola volta per attacco**.
- Se la finestra di combo scade senza nuovi input, la combo si azzera e torna all'attacco iniziale.
- Emetti i segnali `attack_started(attack: AttackData)`, `attack_hit(target, attack)` e `combo_reset`.

### Tono visivo provvisorio (biomassa)

Niente asset esterni: usa solo mesh primitive e materiali semplici.
- Il personaggio è una capsula scura con un "braccio" (un box o un prisma allungato) di colore rosso/carne.
- Il braccio si **deforma** per ogni attacco, con tween su scala e forma: una lama sottile e lunga per i leggeri, più massiccia per i pesanti, uno spuntone per L-L-H.
- Mostra un'animazione dell'arco del fendente (anche solo una mesh che compare e svanisce) durante la fase attiva.
- Durante il dash fai comparire una scia o delle immagini residue (afterimage) semplici.

### Arena di test

- Un pavimento abbastanza grande, qualche ostacolo (box) per verificare le collisioni del movimento e del dash.
- 2–3 **manichini di allenamento** (`StaticBody3D` o `CharacterBody3D`) con un componente di salute minimo: quando vengono colpiti lampeggiano, subiscono il knockback, mostrano un numero di danno fluttuante e poi si rigenerano. Servono solo a vedere che le hitbox e le combo funzionano.
- Un'interfaccia di debug (Label) che mostri: lo stato corrente, l'attacco o il passo di combo corrente, le cariche e il cooldown del dash, il contenuto del buffer degli input.
- Un tasto (`F1`) per mostrare/nascondere la visualizzazione delle hitbox.

## Architettura

Tienila semplice ma estendibile: dopo questo prototipo arriveranno nemici, altre armi di biomassa e potenziamenti in stile roguelike.

- Una **macchina a stati** leggera per il giocatore, con gli stati `Idle`, `Move`, `Dash` e `Attack`. Va bene un enum dentro lo script del giocatore, oppure stati come nodi figli: scegli tu, ma motiva la scelta in un commento in cima allo script.
- Separa le responsabilità in componenti (nodi figli o script separati): input/mira, movimento, dash, combat/combo, hitbox, salute. Il giocatore li coordina.
- Comunicazione tramite segnali dove ha senso; niente singleton (autoload) se non servono.

Struttura di cartelle suggerita:

```
res://
  scenes/
    main/test_arena.tscn
    player/player.tscn
    dummy/training_dummy.tscn
  scripts/
    player/ (player.gd, player_movement.gd, player_dash.gd, player_combat.gd, ...)
    combat/ (attack_data.gd, hitbox.gd, hurtbox.gd, health_component.gd)
    camera/isometric_camera.gd
  data/attacks/ (*.tres)
```

Imposta `test_arena.tscn` come scena principale del progetto.

## Fuori scope (non farlo)

Nemici con IA, generazione procedurale delle stanze, interfaccia di gioco definitiva, audio, menu, salvataggi, supporto al gamepad. Organizza però l'input in modo che il gamepad (mira con lo stick destro) si possa aggiungere in seguito senza riscrivere il codice.

## Verifica e consegna

1. Se l'eseguibile di Godot è disponibile nel PATH (cerca `godot`, `godot4` o un percorso indicato dall'utente), esegui `godot --headless --path . --quit` e correggi tutti gli errori di parsing e i warning degli script. Se non è disponibile, dillo esplicitamente nel report finale invece di dichiarare che tutto funziona.
2. Controlla che ogni `.tscn` e ogni `.tres` faccia riferimento a percorsi `res://` esistenti.
3. Alla fine scrivi un breve `docs/prototype_01_notes.md` con:
   - i comandi e i controlli;
   - dove si regolano i parametri principali (quali nodi e quali Resource);
   - come aggiungere un nuovo attacco o un nuovo ramo di combo;
   - cosa non hai potuto verificare e i limiti noti.

## Criteri di accettazione

- [ ] Premendo F5 parte l'arena, con il personaggio visibile al centro dalla camera isometrica.
- [ ] WASD muove il personaggio relativamente allo schermo, con accelerazione e frenata morbide; in diagonale non è più veloce.
- [ ] Il personaggio guarda sempre il cursore quando non sta scattando.
- [ ] Spazio fa scattare il personaggio nella direzione dell'input (o in quella in cui guarda, se non c'è input), con un cooldown visibile nell'interfaccia di debug; il dash non attraversa i muri.
- [ ] Sinistro e destro del mouse eseguono attacchi diversi; tutte le sequenze dell'albero delle combo sono eseguibili e riconoscibili a schermo.
- [ ] Il buffer degli input rende fluide le combo premendo con un ritmo naturale.
- [ ] Il dash interrompe un attacco durante la sua fase di recupero.
- [ ] I manichini reagiscono ai colpi, una volta sola per attacco.
- [ ] Ogni parametro di bilanciamento si regola dall'Inspector senza toccare il codice.
