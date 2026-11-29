# Prompt: stanza dell'orda e primi due nemici

## Contesto

Stai lavorando su un prototipo Godot **4.5** (Forward Plus, GDScript con tipi statici) di un action RPG roguelike isometrico in stile Hades, con armi di biomassa alla *Prototype*. Oggi c'è un'arena di test con:
- un personaggio completo: movimento, dash, combo;
- un sistema di armi modulari con fusioni;
- manichini di allenamento.

**Prerequisito.** Questo prompt va eseguito **dopo il prompt 03** (`docs/prompts/03_new_weapons.md`), o almeno dopo la sua **fase 0**. La fase 0 introduce:
- il danno al giocatore;
- le squadre (`CombatTeam`) e i proiettili nemici;
- il `KnockbackComponent`;
- i manichini attivi.

Controlla nelle note che cosa è stato completato.
- Se qualcosa della fase 0 manca, implementalo **come lo descrive il prompt 03**, così i due lavori non divergono.
- Se il prompt 03 è a metà, non toccare le fasi successive: lavora solo su quello che serve qui.

**Prima di scrivere codice leggi:**
- `docs/prototype_01_notes.md` e `docs/prototype_02_weapons_notes.md`, più le note del prompt 03 se esistono. Ci trovi layer di fisica, percorso dei danni (`HitPayload` → `Hurtbox`), status, ancoraggi, `AttackRun`/`AttackSpawner`;
- `scripts/combat/` (in particolare `combat_team.gd`, `knockback_component.gd`, `hurtbox.gd`, `status_effect_component.gd`, `projectile.gd`);
- `scripts/dummy/training_dummy.gd` e gli eventuali manichini attivi;
- `scenes/main/test_arena.tscn` e `scenes/player/player.tscn`;
- i test in `tests/`.

Mantieni lo stile esistente: componenti piccoli, tutto nei dati (`.tres`, `@export`), commenti in italiano, nessun valore di bilanciamento nel codice.

## Obiettivo

1. **Una stanza dell'orda** in cui il giocatore entra dall'arena di test. Dentro, i nemici arrivano **all'infinito**, e la difficoltà **cresce con il tempo** finché il giocatore muore o esce.
2. **Due tipi di nemici**: uno da **corpo a corpo** e uno **a distanza**.
3. **Tutte le armi e tutte le fusioni devono funzionare sui nemici** esattamente come sui manichini: danni, status, attrazioni, lanci, impatto contro i muri, rimbalzi, uccisioni (`ON_KILL`) e larve alleate. Non deve servire codice specifico per arma.

## Principi di design dei nemici

- **Leggibilità prima di tutto**, come in Hades. Ogni attacco nemico ha un **preavviso** ben visibile: colore, posa, una zona a terra per il melee, una linea di mira per lo sparo. Il preavviso dura abbastanza da poter reagire con un dash.
- **I nemici sono pochi tipi resi vari dai numeri.** Un nemico "élite" è lo stesso nemico con moltiplicatori, una scala più grande e un colore diverso, non un tipo nuovo.
- **I nemici sono bersagli come i manichini**: stessa `Hurtbox`, stesso `HealthComponent`, stesso `StatusEffectComponent`, stesso `KnockbackComponent`, stesso layer 4.
- **I nemici rispettano tutti gli status esistenti**:
  - stordimento → non agiscono;
  - immobilizzazione → non si muovono;
  - rallentamento → velocità ridotta;
  - danno subito modificato.

  Gli status che mancano ancora (se il prompt 03 è a metà) vanno supportati appena esistono, leggendo i campi dei dati.

## I due nemici

I nomi sono indicativi. Valori e tempi li bilanci tu, rispettando il ruolo di ciascuno.

### Divoratore (corpo a corpo)

Una massa di carne che insegue il giocatore e attacca a distanza ravvicinata. Il suo compito è mettere pressione e costringere a muoversi e a usare il dash.

- **Movimento**: insegue il giocatore con la navigazione, a circa il 70% della velocità massima del giocatore.
- **Attacco base**: un fendente frontale.
  - Parte quando il giocatore è entro ~2 m.
  - Preavviso di ~0,6 s: posa caricata, il corpo diventa rosso e compare la zona colpita a terra.
  - Poi il colpo e il recupero, durante il quale è vulnerabile.
- **Attacco di avvicinamento**: un balzo in avanti di ~4 m, con un preavviso più lungo e un cooldown, usato quando il giocatore è tra 3 e 6 m.
- **Valori di partenza**: salute media, danno medio.
- **Stagger**: i colpi lo interrompono solo oltre una soglia di **resistenza allo stagger** (*poise*): un accumulo di danno che si azzera nel tempo. Così gli attacchi leggeri non lo bloccano all'infinito, mentre i pesanti e i finali sì. La soglia sta nei dati.

### Sputatore (a distanza)

Una sacca gonfia che si tiene a distanza e spara proiettili di biomassa. Il suo compito è punire chi sta fermo e obbligare a scegliere le priorità.

- **Movimento**: cerca di stare tra ~7 e ~10 m dal giocatore. Se il giocatore si avvicina sotto i ~5 m indietreggia, oppure si sposta lateralmente se dietro ha un muro.
- **Linea di vista**: spara solo se la vede libera (raycast sul layer 1). Altrimenti si riposiziona.
- **Attacco**: si ferma e mostra un preavviso di ~0,7 s (si gonfia, compare una linea di mira verso il giocatore), poi spara un **proiettile lento** che si può schivare e che usa la squadra nemica. Più avanti nella partita può sparare una raffica di 3 colpi a ventaglio (vedi la difficoltà).
- **Valori di partenza**: salute bassa e poco knockback ricevuto, quindi facile da raggiungere e da uccidere.
- **I suoi proiettili** devono poter essere **riflessi** dalla parata perfetta del Carapace e **distrutti** dai proiettili con `destroys_enemy_projectiles`, se queste funzionalità esistono.

### In comune

- **Comparsa**: prima appare sul terreno un cerchio di preavviso, poi il nemico emerge (~0,8 s). Durante la comparsa non attacca e non può essere colpito.
- **Feedback**:
  - lampeggio al colpo e numeri di danno, come i manichini;
  - status visibili sul nemico, come i manichini;
  - una piccola barra della vita, che appare solo dopo il primo colpo;
  - morte con un dissolvimento breve.
- **Morte**: emetti un segnale `died(enemy, killer_payload)` che il direttore dell'orda conta. Il segnale deve funzionare anche con l'attribuzione `ON_KILL` delle armi.
- **Aspetto**: solo mesh primitive e materiali semplici, come il resto del prototipo. I due tipi devono essere riconoscibili a colpo d'occhio dalla sagoma: il Divoratore basso e largo, lo Sputatore alto con una sacca. Per l'élite: scala ×1,3, un bordo o emissione colorati, la barra della vita sempre visibile.

## Architettura dei nemici

- **Una scena base** `scenes/enemies/enemy_base.tscn`, un `CharacterBody3D` sul layer 3, con questi componenti:
  - `HealthComponent`;
  - `Hurtbox` (layer 4);
  - `StatusEffectComponent`;
  - `KnockbackComponent`;
  - `NavigationAgent3D`;
  - le visuali.

  I due nemici sono **scene ereditate** con dati diversi.
- **`EnemyData` (Resource)**: salute, velocità, distanze preferite, soglia di poise, i loro attacchi, aspetto, peso e costo per il direttore (vedi sotto).
- **Gli attacchi dei nemici usano `AttackData`** con la squadra nemica. Riusa `AttackRun`/`AttackSpawner` (hitbox, proiettili, preavviso) senza moduli. **Il percorso dei danni non va duplicato**: se l'`AttackRun` attuale è troppo legato al giocatore, generalizzalo in modo neutro e documenta cosa hai cambiato.
- **Un `EnemyBrain`**: una macchina a stati piccola con gli stati `SPAWNING`, `CHASE`/`POSITION`, `WINDUP`, `ATTACK`, `RECOVER`, `STAGGER`, `STUNNED`, `DEAD`. Ogni stato è guidato dai valori di `EnemyData`. Il comportamento specifico del Divoratore e dello Sputatore (quale attacco scegliere, dove stare) sta in due script piccoli sopra la base, oppure in dati: scegli e motiva.
- **Navigazione**:
  - `NavigationRegion3D` nella stanza, con la navmesh cotta;
  - `NavigationAgent3D` con l'**avoidance** attivo, così i nemici non si sovrappongono in un unico mucchio;
  - aggiorna il percorso a intervalli, non a ogni frame.

  Il giocatore deve potersi muovere tra i nemici senza restare incastrato in modo frustrante. Valuta se i nemici debbano bloccare fisicamente il giocatore, e documentalo.
- **Prestazioni**: con 40 nemici vivi il gioco deve restare fluido.
  - Limita le query costose: linea di vista e ripianificazione a intervalli sfalsati tra i nemici.
  - Valuta un pool per i proiettili nemici.
  - Misura il tempo di un frame fisico con 40 nemici in un test headless e riportalo.

## La stanza dell'orda

### Accesso e uscita

- Nell'arena di test aggiungi un **portale** o una porta organica ben visibile, con la scritta "E: Entra nell'orda" quando sei vicino.
- **Lo stato del giocatore va mantenuto** tra arena e stanza: arma impugnata, moduli, inventario. Salute e status si ripristinano all'ingresso.

  L'approccio consigliato è di non cambiare scena con `change_scene_to_*`, perché ricreerebbe il Player perdendo l'arsenale. Istanzia invece la stanza come scena figlia (anche lontana nello spazio), sposta il giocatore e aggiorna la camera di colpo. Alla fine liberala. Un'altra soluzione va bene se mantiene lo stato e i test esistenti: motivala.
- **All'ingresso**: un breve conto alla rovescia (3 s), poi parte l'orda. Il portale d'ingresso si chiude.
- **Uscita volontaria**: un portale d'uscita sempre presente nella stanza, che si attiva **tenendo premuto E per ~1,5 s**, per evitare uscite accidentali in mezzo alla mischia.
- **Morte del giocatore**: un pannello di fine partita con tempo sopravvissuto, uccisioni e livello massimo raggiunto, più il record. I pulsanti sono "Riprova" (riparte la stanza) e "Torna all'arena". Il gioco è in pausa mentre il pannello è aperto.
- Uscendo o morendo, tutti i nemici, i proiettili, le aree e le larve alleate della stanza vengono rimossi.

### La stanza

- Dimensioni circa 30×30 m. Muri tutto intorno, e 3–5 pilastri o ostacoli che servono a più cose: interrompere la linea di vista degli Sputatori, permettere l'impatto contro i muri, creare corridoi.
- **8–12 punti di comparsa** (`Marker3D` in un gruppo) distribuiti lungo il perimetro e tra gli ostacoli.
- Un aspetto diverso dall'arena di test (pavimento organico, rossastro, luce più cupa), sempre con mesh primitive e shader semplici. La griglia del pavimento attuale si può riusare con altri colori.

## Il direttore dell'orda

**`HordeDirector`**, un nodo della stanza, è guidato da una Resource **`HordeConfig`** (`.tres`). Tutto quello che segue sta nei dati.

- **Livello di difficoltà**: sale di 1 ogni N secondi (default ~30 s), senza limite massimo.
- **Budget**: il direttore accumula punti al secondo, e il tasso cresce con il livello (una `Curve` o una formula con parametri esportati). Ogni tipo di nemico ha un **costo**. Il direttore spende il budget per far comparire nemici, scegliendo il tipo con **pesi** che possono cambiare con il livello: all'inizio solo Divoratori, poi entrano gli Sputatori.
- **Limiti**:
  - un massimo di nemici vivi, che sale con il livello fino a un tetto;
  - una **quota massima di Sputatori** sul totale (per esempio 35%), per non trasformare la stanza in un bullet hell.
- **Scalatura dei nemici con il livello**: moltiplicatori di salute e di danno, e una **probabilità di élite** che parte da 0. Le capacità extra (per esempio la raffica a ventaglio dello Sputatore) si sbloccano dal livello X.
- **Ondate**: ogni ~45 s, un'ondata più grande segnalata con un avviso a schermo, seguita da qualche secondo di pausa. Il ritmo tensione/respiro è importante.
- **Scelta del punto di comparsa**:
  - mai entro ~6 m dal giocatore;
  - preferibilmente fuori dallo schermo o ai margini;
  - mai lo stesso punto due volte di fila;
  - con un piccolo sfasamento casuale.
- **Casualità controllata**: usa un RNG con seed (quello del prompt 03, se esiste, cioè `CombatRng`) così i test sono riproducibili.

### HUD della stanza

- Tempo sopravvissuto, livello, uccisioni, nemici vivi, e un avviso di ondata.
- Record personale (tempo e uccisioni) salvato con `ConfigFile` in `user://horde_records.cfg`.
- Debug HUD (aggiungi al pannello esistente): budget, prossima ondata, pesi correnti, frame fisico medio.

### Comandi di debug (solo nella stanza)

| Tasto | Azione |
|---|---|
| `F3` | mette in pausa o riprende il direttore |
| `F4` | +1 livello |
| `F6` | fa comparire subito un'ondata |
| `F7` | uccide tutti i nemici vivi |

Aggiungi anche `debug_start_level` su `HordeConfig` oppure sulla stanza. Mantieni `debug_god_mode` del giocatore.

Definisci le azioni nell'Input Map e controlla che non vadano in conflitto con i tasti esistenti (F1, F2, Tab, E).

## Test

**Crea `tests/test_horde.gd`** (headless, con seed fisso). Deve verificare almeno:

**Direttore:**
- con il tempo crescono il budget per secondo e il livello;
- il numero massimo di nemici vivi e la quota di Sputatori sono rispettati;
- nessuna comparsa entro la distanza minima dal giocatore;
- l'ondata parte al momento giusto;
- con lo stesso seed, la sequenza di comparse è identica.

**Divoratore:**
- raggiunge il giocatore e lo colpisce, con il god mode attivo e i danni contati;
- il preavviso precede sempre il colpo;
- il poise è rispettato: un colpo leggero non lo interrompe, un finisher sì.

**Sputatore:**
- si tiene nella fascia di distanza;
- non spara senza linea di vista;
- il suo proiettile colpisce il giocatore fermo e manca un giocatore che fa un dash di lato.

**Status e meccaniche:**
- un nemico stordito non attacca, uno immobilizzato non si muove;
- attrazione, lancio e impatto contro i muri funzionano sui nemici;
- un'uccisione attiva `ON_KILL` e viene contata dal direttore;
- solo per le meccaniche già presenti nel progetto; segnala le altre come non testabili.

**Stanza:**
- entrare e uscire conserva arma, moduli e inventario;
- la morte mostra il pannello;
- "Riprova" riparte da zero;
- uscendo, la stanza è pulita: nessun nemico, proiettile o area residua.

**Prestazioni:** il tempo medio di un frame fisico con 40 nemici vivi, solo riportato.

**Regressione:** tutti i test esistenti restano verdi.

## Ordine di lavoro

Alla fine di ogni passo il gioco deve partire senza errori e i test esistenti devono passare.

1. **Verifica dei prerequisiti** del prompt 03 (fase 0) e completamento di ciò che manca.
2. **`enemy_base`, `EnemyData`, `EnemyBrain`, Divoratore.** Provali nell'arena di test, accanto ai manichini, prima di costruire la stanza.
3. **Sputatore** e proiettili nemici.
4. **Stanza, navigazione, portali, mantenimento dello stato del giocatore.**
5. **`HordeDirector`, `HordeConfig`, ondate, HUD, record.**
6. **Pannello di fine partita, comandi di debug, test, misura delle prestazioni, rifinitura.**

## Fuori scope

Altri tipi di nemici, boss, ricompense o drop di armi nella stanza, generazione procedurale delle stanze, progressione della run, audio, gamepad. Prevedi però che `HordeDirector` e `EnemyData` possano accogliere nuovi tipi di nemici **solo aggiungendo `.tres` e scene ereditate**. Prevedi anche che la stanza possa diventare in futuro una "stanza a ondate finite" con ricompensa: un campo come `infinite: bool` più un numero di ondate basta.

## Verifica e consegna

1. Esegui:
   - `--import`;
   - `--check-only` con i warning promossi a errori;
   - la scena principale headless per 600 frame;
   - tutti i test.

   Riporta l'output.
2. Controlla che tutti i percorsi `res://` esistano.
3. Crea `docs/prototype_04_horde_notes.md` con:
   - comandi e comandi di debug;
   - come funzionano il direttore e la `HordeConfig` (con un esempio di come rendere l'orda più facile o più difficile);
   - **come aggiungere un nuovo tipo di nemico** (dati, scena ereditata, peso e costo);
   - la tabella dei layer aggiornata;
   - le scelte prese dove questo prompt lasciava libertà;
   - le prestazioni misurate;
   - cosa non hai potuto verificare e i limiti noti.
4. Nel report finale distingui ciò che hai **verificato**, cioè eseguito e controllato, da ciò che hai solo **implementato**. Tutto l'aspetto visivo, la leggibilità dei preavvisi e la sensazione della difficoltà vanno nella seconda categoria, salvo screenshot reali.

## Criteri di accettazione

- [ ] Dall'arena si entra nella stanza dal portale, e si esce tenendo premuto E sul portale d'uscita oppure morendo. Arma, moduli e inventario sono conservati.
- [ ] Nella stanza i nemici arrivano senza fine, e dopo qualche minuto la pressione è chiaramente maggiore: più nemici, più Sputatori, élite.
- [ ] Il Divoratore insegue, avvisa e colpisce, e si può evitare sempre con un dash al momento giusto.
- [ ] Lo Sputatore si tiene a distanza, avvisa e spara proiettili schivabili, e non spara attraverso i muri.
- [ ] Le armi e le fusioni esistenti funzionano sui nemici come sui manichini, senza codice specifico per arma.
- [ ] Il pannello di fine partita mostra tempo, uccisioni e livello, e il record viene salvato.
- [ ] Con 40 nemici il gioco resta fluido, misurato almeno in headless.
- [ ] Un nuovo tipo di nemico si aggiunge con un `EnemyData`, una scena ereditata e una voce nella `HordeConfig`.
- [ ] I test nuovi e quelli esistenti passano.
