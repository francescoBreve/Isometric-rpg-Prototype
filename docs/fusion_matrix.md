# Matrice delle fusioni

Generata da `tools/generate_fusion_matrix.gd` il 2026-11-29 19:51:39. **Non modificarla a mano**: rigenerala dopo ogni modifica ai dati.

Righe = arma **ospite** (impugnata), colonne = arma inserita come **modulo** (da sola, nello slot 1). Ogni cella elenca la fusione firmata (se c'è) e le regole del modulo che si attivano, con il numero di attacchi dell'ospite su cui agiscono.

| Ospite \ Modulo | Sacca acida (Corrosione) | Organo bioelettrico (Conduzione) | Braccio-lama (Taglio osseo) | Carapace (Carapace) | Ghiandola lanciafiamme (Combustione) | Artigli uncinati (Frenesia) | Nido parassita (Infestazione) | Lanciaspine dorsale (Spine) | Massa tentacolare (Presa) | Pugno tumorale (Impatto) | Coda frusta (Portata) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **Sacca acida** | — | forma PROJECTILE (Conduttore) ×2<br>forma AREA (Archi esterni) ×2<br>Fulmine a catena ×1 | forma PROJECTILE (Schegge ossee) ×2<br>forma AREA (Spuntoni) ×2<br>Fendente circolare ×1 | forma PROJECTILE (Scudo volante) ×2<br>globale ×2<br>forma AREA (Riparo) ×2<br>Stordire ×1 | **★ Napalm**<br>forma PROJECTILE (Scia e scoppio) ×2<br>forma AREA (Braci) ×2<br>Napalm ×2<br>Esplosione finale ×1 | forma PROJECTILE (Proiettili rapidi) ×2<br>forma AREA (Colpi fitti) ×2<br>Scarica di furia ×1 | forma PROJECTILE (Nidiata) ×2<br>forma AREA (Schiusa) ×2<br>Banchetto ×1 | forma PROJECTILE (Aghi laterali) ×2<br>forma AREA (Spine e detonazione) ×2<br>Detonazione ×1 | forma PROJECTILE (Tentacolo a fine corsa) ×2<br>forma AREA (Avvolgere) ×2<br>Trattenere ×1 | forma PROJECTILE (Proiettili pesanti) ×2<br>forma AREA (Onda d'urto) ×2<br>Onda d'impatto ×1 | forma PROJECTILE (Gittata) ×2<br>forma AREA (Risucchio) ×2<br>Richiamo ×1 |
| **Organo bioelettrico** | forma PROJECTILE (Pozza a fine corsa) ×4<br>Pozza finale ×2<br>forma AREA (Zona corrosiva) ×2 | — | forma PROJECTILE (Schegge ossee) ×4<br>Fendente circolare ×2<br>forma AREA (Spuntoni) ×2 | forma PROJECTILE (Scudo volante) ×4<br>Stordire ×2<br>globale ×3<br>forma AREA (Riparo) ×2 | forma PROJECTILE (Scia e scoppio) ×4<br>Esplosione finale ×2<br>forma AREA (Braci) ×2 | forma PROJECTILE (Proiettili rapidi) ×4<br>Scarica di furia ×2<br>forma AREA (Colpi fitti) ×2 | forma PROJECTILE (Nidiata) ×4<br>Banchetto ×2<br>forma AREA (Schiusa) ×2 | forma PROJECTILE (Aghi laterali) ×4<br>Detonazione ×2<br>forma AREA (Spine e detonazione) ×2 | forma PROJECTILE (Tentacolo a fine corsa) ×4<br>Trattenere ×2<br>forma AREA (Avvolgere) ×2 | forma PROJECTILE (Proiettili pesanti) ×4<br>Onda d'impatto ×2<br>forma AREA (Onda d'urto) ×2 | forma PROJECTILE (Gittata) ×4<br>Richiamo ×2<br>forma AREA (Risucchio) ×2 |
| **Braccio-lama** | forma MELEE (Lama corrosiva) ×8<br>Pozza finale ×2 | forma MELEE (Arco) ×8<br>Fulmine a catena ×2 | — | forma MELEE (Corazza) ×8<br>Stordire ×2<br>globale ×4 | **★ Lama Incandescente**<br>forma MELEE (Lama infuocata) ×7<br>Esplosione finale ×2<br>sostituito: L-L-H → Affondo incandescente | forma MELEE (Furia) ×8<br>Scarica di furia ×2 | forma MELEE (Uova) ×8<br>Banchetto ×2 | forma MELEE (Spine) ×8<br>Detonazione ×2 | forma MELEE (Morsa) ×8<br>Trattenere ×2 | forma MELEE (Colpo pesante) ×8<br>Onda d'impatto ×2 | forma MELEE (Punta) ×8<br>Richiamo ×2 |
| **Carapace** | forma MELEE (Lama corrosiva) ×5<br>Pozza finale ×2<br>forma AREA (Zona corrosiva) ×1 | forma MELEE (Arco) ×5<br>Fulmine a catena ×2<br>forma AREA (Archi esterni) ×1 | forma MELEE (Lama ossea) ×5<br>Fendente circolare ×2<br>forma AREA (Spuntoni) ×1 | — | forma MELEE (Lama infuocata) ×5<br>Esplosione finale ×2<br>forma AREA (Braci) ×1 | forma MELEE (Furia) ×5<br>Scarica di furia ×2<br>forma AREA (Colpi fitti) ×1 | forma MELEE (Uova) ×5<br>Banchetto ×2<br>forma AREA (Schiusa) ×1 | forma MELEE (Spine) ×5<br>Detonazione ×2<br>forma AREA (Spine e detonazione) ×1 | forma MELEE (Morsa) ×5<br>Trattenere ×2<br>forma AREA (Avvolgere) ×1 | forma MELEE (Colpo pesante) ×5<br>Onda d'impatto ×2<br>forma AREA (Onda d'urto) ×1 | forma MELEE (Punta) ×5<br>Richiamo ×2<br>forma AREA (Risucchio) ×1 |
| **Ghiandola lanciafiamme** | **★ Fiamma Corrosiva**<br>forma PROJECTILE (Pozza a fine corsa) ×3<br>Pozza finale ×2<br>forma CHANNEL (Corrosione rapida) ×2<br>forma AREA (Zona corrosiva) ×1 | forma PROJECTILE (Conduttore) ×3<br>Fulmine a catena ×2<br>forma CHANNEL (Sovraccarico) ×2<br>forma AREA (Archi esterni) ×1 | forma PROJECTILE (Schegge ossee) ×3<br>Fendente circolare ×2<br>forma CHANNEL (Fendenti volanti) ×2<br>forma AREA (Spuntoni) ×1 | forma PROJECTILE (Scudo volante) ×3<br>Stordire ×2<br>globale ×3<br>forma CHANNEL (Canale corazzato) ×2<br>forma AREA (Riparo) ×1 | — | forma PROJECTILE (Proiettili rapidi) ×3<br>Scarica di furia ×2<br>forma CHANNEL (Canale fitto) ×2<br>forma AREA (Colpi fitti) ×1 | forma PROJECTILE (Nidiata) ×3<br>Banchetto ×2<br>forma CHANNEL (Sanguisuga) ×2<br>forma AREA (Schiusa) ×1 | forma PROJECTILE (Aghi laterali) ×3<br>Detonazione ×2<br>forma CHANNEL (Spine lente) ×2<br>forma AREA (Spine e detonazione) ×1 | forma PROJECTILE (Tentacolo a fine corsa) ×3<br>Trattenere ×2<br>forma CHANNEL (Avvinghiare) ×2<br>forma AREA (Avvolgere) ×1 | forma PROJECTILE (Proiettili pesanti) ×3<br>Onda d'impatto ×2<br>forma CHANNEL (Spinta) ×2<br>forma AREA (Onda d'urto) ×1 | forma PROJECTILE (Gittata) ×3<br>Richiamo ×2<br>forma CHANNEL (Strattoni) ×2<br>forma AREA (Risucchio) ×1 |
| **Artigli uncinati** | forma MELEE (Lama corrosiva) ×7<br>Pozza finale ×2 | forma MELEE (Arco) ×7<br>Fulmine a catena ×2 | forma MELEE (Lama ossea) ×7<br>Fendente circolare ×2 | forma MELEE (Corazza) ×7<br>Stordire ×2<br>globale ×2 | forma MELEE (Lama infuocata) ×7<br>Esplosione finale ×2 | — | forma MELEE (Uova) ×7<br>Banchetto ×2 | forma MELEE (Spine) ×7<br>Detonazione ×2 | forma MELEE (Morsa) ×7<br>Trattenere ×2 | forma MELEE (Colpo pesante) ×7<br>Onda d'impatto ×2 | forma MELEE (Punta) ×7<br>Richiamo ×2 |
| **Nido parassita** | forma PROJECTILE (Pozza a fine corsa) ×3<br>Pozza finale ×2<br>forma AREA (Zona corrosiva) ×2 | forma PROJECTILE (Conduttore) ×3<br>Fulmine a catena ×2<br>forma AREA (Archi esterni) ×2 | forma PROJECTILE (Schegge ossee) ×3<br>Fendente circolare ×2<br>forma AREA (Spuntoni) ×2 | forma PROJECTILE (Scudo volante) ×3<br>Stordire ×2<br>globale ×2<br>forma AREA (Riparo) ×2 | forma PROJECTILE (Scia e scoppio) ×3<br>Esplosione finale ×2<br>forma AREA (Braci) ×2 | forma PROJECTILE (Proiettili rapidi) ×3<br>Scarica di furia ×2<br>forma AREA (Colpi fitti) ×2 | — | forma PROJECTILE (Aghi laterali) ×3<br>Detonazione ×2<br>forma AREA (Spine e detonazione) ×2 | forma PROJECTILE (Tentacolo a fine corsa) ×3<br>Trattenere ×2<br>forma AREA (Avvolgere) ×2 | forma PROJECTILE (Proiettili pesanti) ×3<br>Onda d'impatto ×2<br>forma AREA (Onda d'urto) ×2 | forma PROJECTILE (Gittata) ×3<br>Richiamo ×2<br>forma AREA (Risucchio) ×2 |
| **Lanciaspine dorsale** | forma PROJECTILE (Pozza a fine corsa) ×5<br>Pozza finale ×2 | forma PROJECTILE (Conduttore) ×5<br>Fulmine a catena ×2 | forma PROJECTILE (Schegge ossee) ×5<br>Fendente circolare ×2 | forma PROJECTILE (Scudo volante) ×5<br>Stordire ×2<br>globale ×2 | **★ Spine Incendiarie**<br>forma PROJECTILE (Scia e scoppio) ×5<br>Esplosione finale ×2<br>Spine Incendiarie ×2 | forma PROJECTILE (Proiettili rapidi) ×5<br>Scarica di furia ×2 | forma PROJECTILE (Nidiata) ×5<br>Banchetto ×2 | — | forma PROJECTILE (Tentacolo a fine corsa) ×5<br>Trattenere ×2 | forma PROJECTILE (Proiettili pesanti) ×5<br>Onda d'impatto ×2 | forma PROJECTILE (Gittata) ×5<br>Richiamo ×2 |
| **Massa tentacolare** | forma MELEE (Lama corrosiva) ×3<br>Pozza finale ×2<br>forma AREA (Zona corrosiva) ×2 | forma MELEE (Arco) ×3<br>Fulmine a catena ×2<br>forma AREA (Archi esterni) ×2 | forma MELEE (Lama ossea) ×3<br>Fendente circolare ×2<br>forma AREA (Spuntoni) ×2 | forma MELEE (Corazza) ×3<br>Stordire ×2<br>globale ×2<br>forma AREA (Riparo) ×2 | forma MELEE (Lama infuocata) ×3<br>Esplosione finale ×2<br>forma AREA (Braci) ×2 | forma MELEE (Furia) ×3<br>Scarica di furia ×2<br>forma AREA (Colpi fitti) ×2 | forma MELEE (Uova) ×3<br>Banchetto ×2<br>forma AREA (Schiusa) ×2 | forma MELEE (Spine) ×3<br>Detonazione ×2<br>forma AREA (Spine e detonazione) ×2 | — | **★ Lancio Devastante**<br>forma MELEE (Colpo pesante) ×2<br>forma AREA (Onda d'urto) ×2<br>Onda d'impatto ×1<br>sostituito: L-L-L → Lancio devastante | forma MELEE (Punta) ×3<br>Richiamo ×2<br>forma AREA (Risucchio) ×2 |
| **Pugno tumorale** | forma MELEE (Lama corrosiva) ×4<br>Pozza finale ×2<br>forma AREA (Zona corrosiva) ×2 | forma MELEE (Arco) ×4<br>Fulmine a catena ×2<br>forma AREA (Archi esterni) ×2 | forma MELEE (Lama ossea) ×4<br>Fendente circolare ×2<br>forma AREA (Spuntoni) ×2 | **★ Pugno Bastione**<br>forma MELEE (Corazza) ×4<br>Stordire ×2<br>globale ×3<br>forma AREA (Riparo) ×2 | forma MELEE (Lama infuocata) ×4<br>Esplosione finale ×2<br>forma AREA (Braci) ×2 | forma MELEE (Furia) ×4<br>Scarica di furia ×2<br>forma AREA (Colpi fitti) ×2 | forma MELEE (Uova) ×4<br>Banchetto ×2<br>forma AREA (Schiusa) ×2 | forma MELEE (Spine) ×4<br>Detonazione ×2<br>forma AREA (Spine e detonazione) ×2 | forma MELEE (Morsa) ×4<br>Trattenere ×2<br>forma AREA (Avvolgere) ×2 | — | forma MELEE (Punta) ×4<br>Richiamo ×2<br>forma AREA (Risucchio) ×2 |
| **Coda frusta** | forma MELEE (Lama corrosiva) ×6<br>Pozza finale ×2 | **★ Frusta Voltaica**<br>forma MELEE (Arco) ×6<br>Frusta Voltaica ×6<br>Fulmine a catena ×2 | forma MELEE (Lama ossea) ×6<br>Fendente circolare ×2 | forma MELEE (Corazza) ×6<br>Stordire ×2<br>globale ×2 | forma MELEE (Lama infuocata) ×6<br>Esplosione finale ×2 | forma MELEE (Furia) ×6<br>Scarica di furia ×2 | forma MELEE (Uova) ×6<br>Banchetto ×2 | forma MELEE (Spine) ×6<br>Detonazione ×2 | forma MELEE (Morsa) ×6<br>Trattenere ×2 | forma MELEE (Colpo pesante) ×6<br>Onda d'impatto ×2 | — |

## Dettaglio per coppia

### Organo bioelettrico → dentro Sacca acida

- L Sputo acido [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (2.3 danni), +1 Shock
- L-L Doppio sputo [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (2 danni), +1 Shock
- H Pozza acida [AREA] — forma AREA (Archi esterni): Ogni colpo lancia un arco verso un nemico fuori dall'area (3.2 danni)
- H-H Esplosione della pozza [AREA] — forma AREA (Archi esterni): Ogni colpo lancia un arco verso un nemico fuori dall'area (9.8 danni); Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (14.4 danni)

### Braccio-lama → dentro Sacca acida

- L Sputo acido [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1
- L-L Doppio sputo [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1
- H Pozza acida [AREA] — forma AREA (Spuntoni): Spuntoni ossei a fine area (1.4 m, 5.4 danni)
- H-H Esplosione della pozza [AREA] — forma AREA (Spuntoni): Spuntoni ossei a fine area (1.8 m, 13.1 danni); Fendente circolare: Fendente circolare attorno al giocatore (2.9 m, 15.1 danni)

### Carapace → dentro Sacca acida

- L Sputo acido [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici
- L-L Doppio sputo [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici
- H Pozza acida [AREA] — globale: Sui pesanti: super armor e -30% di danni subiti; forma AREA (Riparo): -25% di danni subiti finché sei dentro le tue aree
- H-H Esplosione della pozza [AREA] — globale: Sui pesanti: super armor e -30% di danni subiti; forma AREA (Riparo): -25% di danni subiti finché sei dentro le tue aree; Stordire: Stordimento di 0.5 s sui bersagli colpiti

### Ghiandola lanciafiamme → dentro Sacca acida

- Fusione firmata: Napalm
- L Sputo acido [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.4 m, 5.7 danni) e scia infuocata
- L-L Doppio sputo [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.4 m, 5.4 danni) e scia infuocata
- H Pozza acida [AREA] — forma AREA (Braci): Aree +50% di durata, Bruciatura a ogni colpo; Napalm: Le pozze bruciano: Bruciatura x2, durata +25%
- H-H Esplosione della pozza [AREA] — forma AREA (Braci): Aree +50% di durata, Bruciatura a ogni colpo; Esplosione finale: Esplosione di fuoco all'impatto (2.9 m, 19 danni); Napalm: Le pozze bruciano: Bruciatura x2, durata +25%

### Artigli uncinati → dentro Sacca acida

- L Sputo acido [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno
- L-L Doppio sputo [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno
- H Pozza acida [AREA] — forma AREA (Colpi fitti): Le aree colpiscono il 30% più spesso
- H-H Esplosione della pozza [AREA] — forma AREA (Colpi fitti): Le aree colpiscono il 30% più spesso; Scarica di furia: Consuma la Frenesia: 4.6 danni e un graffio all'impatto per carica

### Nido parassita → dentro Sacca acida

- L Sputo acido [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate
- L-L Doppio sputo [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate
- H Pozza acida [AREA] — forma AREA (Schiusa): Ogni 3 colpi dell'area nasce una larva alleata
- H-H Esplosione della pozza [AREA] — forma AREA (Schiusa): Ogni 3 colpi dell'area nasce una larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica

### Lanciaspine dorsale → dentro Sacca acida

- L Sputo acido [PROJECTILE] — forma PROJECTILE (Aghi laterali): Ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali
- L-L Doppio sputo [PROJECTILE] — forma PROJECTILE (Aghi laterali): Ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali
- H Pozza acida [AREA] — forma AREA (Spine e detonazione): Ogni colpo lascia 1 Spina; a fine area detona le Spine (2.7 m)
- H-H Esplosione della pozza [AREA] — forma AREA (Spine e detonazione): Ogni colpo lascia 1 Spina; a fine area detona le Spine (3.6 m); Detonazione: Detona le Spine dei bersagli colpiti (9.5 danni per carica)

### Massa tentacolare → dentro Sacca acida

- L Sputo acido [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m)
- L-L Doppio sputo [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m)
- H Pozza acida [AREA] — forma AREA (Avvolgere): Ogni colpo dell'area applica 1 Avviluppato
- H-H Esplosione della pozza [AREA] — forma AREA (Avvolgere): Ogni colpo dell'area applica 1 Avviluppato; Trattenere: Un tentacolo all'impatto trattiene i nemici (2.3 m, 2 s)

### Pugno tumorale → dentro Sacca acida

- L Sputo acido [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 8.4 danni contro i muri
- L-L Doppio sputo [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 7.8 danni contro i muri
- H Pozza acida [AREA] — forma AREA (Onda d'urto): Knockback radiale +50%, onda d'urto a fine area (1.9 m)
- H-H Esplosione della pozza [AREA] — forma AREA (Onda d'urto): Knockback radiale +50%, onda d'urto a fine area (2.3 m); Onda d'impatto: Onda d'urto all'impatto (2.8 m) che sbatte contro i muri

### Coda frusta → dentro Sacca acida

- L Sputo acido [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6)
- L-L Doppio sputo [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6)
- H Pozza acida [AREA] — forma AREA (Risucchio): Aree +20% di raggio che attirano verso il centro (2.5 m)
- H-H Esplosione della pozza [AREA] — forma AREA (Risucchio): Aree +20% di raggio che attirano verso il centro (2.5 m); Richiamo: Attira i nemici entro 4.1 m verso l'impatto

### Sacca acida → dentro Organo bioelettrico

- L Arco elettrico [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (1.0 m, 2.5 s)
- L-L Arco a tre rimbalzi [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (1.0 m, 2.5 s)
- L-L-L Tre archi [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (1.0 m, 2.5 s); Pozza finale: Pozza acida all'impatto (1.2 m, 3 s)
- L-H Fulmine globulare [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (1.2 m, 2.5 s)
- H Scarica [AREA] — forma AREA (Zona corrosiva): Aree +30% di raggio, Rallentamento
- H-H Campo elettrico [AREA] — forma AREA (Zona corrosiva): Aree +30% di raggio, Rallentamento; Pozza finale: Pozza acida all'impatto (1.9 m, 3 s)

### Braccio-lama → dentro Organo bioelettrico

- L Arco elettrico [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1
- L-L Arco a tre rimbalzi [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1
- L-L-L Tre archi [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1; Fendente circolare: Fendente circolare attorno al giocatore (2.2 m, 8.4 danni)
- L-H Fulmine globulare [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1
- H Scarica [AREA] — forma AREA (Spuntoni): Spuntoni ossei a fine area (2.0 m, 7.5 danni)
- H-H Campo elettrico [AREA] — forma AREA (Spuntoni): Spuntoni ossei a fine area (1.8 m, 5.4 danni); Fendente circolare: Fendente circolare attorno al giocatore (2.9 m, 7.4 danni)

### Carapace → dentro Organo bioelettrico

- L Arco elettrico [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici
- L-L Arco a tre rimbalzi [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici
- L-L-L Tre archi [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici; Stordire: Stordimento di 0.5 s sui bersagli colpiti
- L-H Fulmine globulare [PROJECTILE] — globale: Sui pesanti: super armor e -30% di danni subiti; forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici
- H Scarica [AREA] — globale: Sui pesanti: super armor e -30% di danni subiti; forma AREA (Riparo): -25% di danni subiti finché sei dentro le tue aree
- H-H Campo elettrico [AREA] — globale: Sui pesanti: super armor e -30% di danni subiti; forma AREA (Riparo): -25% di danni subiti finché sei dentro le tue aree; Stordire: Stordimento di 0.5 s sui bersagli colpiti

### Ghiandola lanciafiamme → dentro Organo bioelettrico

- L Arco elettrico [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.2 m, 5.1 danni) e scia infuocata
- L-L Arco a tre rimbalzi [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.2 m, 5.1 danni) e scia infuocata
- L-L-L Tre archi [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.2 m, 5.1 danni) e scia infuocata; Esplosione finale: Esplosione di fuoco all'impatto (1.2 m, 9.5 danni)
- L-H Fulmine globulare [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.5 m, 6 danni) e scia infuocata
- H Scarica [AREA] — forma AREA (Braci): Aree +50% di durata, Bruciatura a ogni colpo
- H-H Campo elettrico [AREA] — forma AREA (Braci): Aree +50% di durata, Bruciatura a ogni colpo; Esplosione finale: Esplosione di fuoco all'impatto (2.9 m, 8 danni)

### Artigli uncinati → dentro Organo bioelettrico

- L Arco elettrico [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno
- L-L Arco a tre rimbalzi [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno
- L-L-L Tre archi [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno; Scarica di furia: Consuma la Frenesia: 2.7 danni e un graffio all'impatto per carica
- L-H Fulmine globulare [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno
- H Scarica [AREA] — forma AREA (Colpi fitti): Le aree colpiscono il 30% più spesso
- H-H Campo elettrico [AREA] — forma AREA (Colpi fitti): Le aree colpiscono il 30% più spesso; Scarica di furia: Consuma la Frenesia: 2.4 danni e un graffio all'impatto per carica

### Nido parassita → dentro Organo bioelettrico

- L Arco elettrico [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate
- L-L Arco a tre rimbalzi [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate
- L-L-L Tre archi [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica
- L-H Fulmine globulare [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate
- H Scarica [AREA] — forma AREA (Schiusa): Ogni 3 colpi dell'area nasce una larva alleata
- H-H Campo elettrico [AREA] — forma AREA (Schiusa): Ogni 3 colpi dell'area nasce una larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica

### Lanciaspine dorsale → dentro Organo bioelettrico

- L Arco elettrico [PROJECTILE] — forma PROJECTILE (Aghi laterali): Ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali
- L-L Arco a tre rimbalzi [PROJECTILE] — forma PROJECTILE (Aghi laterali): Ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali
- L-L-L Tre archi [PROJECTILE] — forma PROJECTILE (Aghi laterali): Ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali; Detonazione: Detona le Spine dei bersagli colpiti (4.8 danni per carica)
- L-H Fulmine globulare [PROJECTILE] — forma PROJECTILE (Aghi laterali): Ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali
- H Scarica [AREA] — forma AREA (Spine e detonazione): Ogni colpo lascia 1 Spina; a fine area detona le Spine (4 m)
- H-H Campo elettrico [AREA] — forma AREA (Spine e detonazione): Ogni colpo lascia 1 Spina; a fine area detona le Spine (3.6 m); Detonazione: Detona le Spine dei bersagli colpiti (4 danni per carica)

### Massa tentacolare → dentro Organo bioelettrico

- L Arco elettrico [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m)
- L-L Arco a tre rimbalzi [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m)
- L-L-L Tre archi [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m); Trattenere: Un tentacolo all'impatto trattiene i nemici (1.6 m, 2 s)
- L-H Fulmine globulare [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m)
- H Scarica [AREA] — forma AREA (Avvolgere): Ogni colpo dell'area applica 1 Avviluppato
- H-H Campo elettrico [AREA] — forma AREA (Avvolgere): Ogni colpo dell'area applica 1 Avviluppato; Trattenere: Un tentacolo all'impatto trattiene i nemici (2.3 m, 2 s)

### Pugno tumorale → dentro Organo bioelettrico

- L Arco elettrico [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 7.2 danni contro i muri
- L-L Arco a tre rimbalzi [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 7.2 danni contro i muri
- L-L-L Tre archi [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 7.2 danni contro i muri; Onda d'impatto: Onda d'urto all'impatto (1.5 m) che sbatte contro i muri
- L-H Fulmine globulare [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 9 danni contro i muri
- H Scarica [AREA] — forma AREA (Onda d'urto): Knockback radiale +50%, onda d'urto a fine area (2.5 m)
- H-H Campo elettrico [AREA] — forma AREA (Onda d'urto): Knockback radiale +50%, onda d'urto a fine area (2.3 m); Onda d'impatto: Onda d'urto all'impatto (2.8 m) che sbatte contro i muri

### Coda frusta → dentro Organo bioelettrico

- L Arco elettrico [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6)
- L-L Arco a tre rimbalzi [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6)
- L-L-L Tre archi [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6); Richiamo: Attira i nemici entro 2.5 m verso l'impatto
- L-H Fulmine globulare [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6)
- H Scarica [AREA] — forma AREA (Risucchio): Aree +20% di raggio che attirano verso il centro (2.5 m)
- H-H Campo elettrico [AREA] — forma AREA (Risucchio): Aree +20% di raggio che attirano verso il centro (2.5 m); Richiamo: Attira i nemici entro 4.1 m verso l'impatto

### Sacca acida → dentro Braccio-lama

- L Taglio [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L Rovescio [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L-L Affondo largo [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica); Pozza finale: Pozza acida all'impatto (1.6 m, 3 s)
- L-L-H Spuntone [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-H Squarcio ascendente [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- H Fendente pesante [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- H-L Colpo di ritorno [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- H-H Schianto a terra [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica); Pozza finale: Pozza acida all'impatto (1.8 m, 3 s)

### Organo bioelettrico → dentro Braccio-lama

- L Taglio [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (3 danni), +1 Shock
- L-L Rovescio [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (3.6 danni), +1 Shock
- L-L-L Affondo largo [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (6 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (12 danni)
- L-L-H Spuntone [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (8.4 danni), +1 Shock
- L-H Squarcio ascendente [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (6.6 danni), +1 Shock
- H Fendente pesante [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (7.5 danni), +1 Shock
- H-L Colpo di ritorno [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (4.2 danni), +1 Shock
- H-H Schianto a terra [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (10.5 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (18 danni)

### Carapace → dentro Braccio-lama

- L Taglio [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- L-L Rovescio [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- L-L-L Affondo largo [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica); Stordire: Stordimento di 0.5 s sui bersagli colpiti
- L-L-H Spuntone [MELEE] — globale: Sui pesanti: super armor e -30% di danni subiti; forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- L-H Squarcio ascendente [MELEE] — globale: Sui pesanti: super armor e -30% di danni subiti; forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- H Fendente pesante [MELEE] — globale: Sui pesanti: super armor e -30% di danni subiti; forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- H-L Colpo di ritorno [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- H-H Schianto a terra [MELEE] — globale: Sui pesanti: super armor e -30% di danni subiti; forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica); Stordire: Stordimento di 0.5 s sui bersagli colpiti

### Ghiandola lanciafiamme → dentro Braccio-lama

- Fusione firmata: Lama Incandescente
- L Taglio [MELEE] — forma MELEE (Lama infuocata): +3.5 danni da fuoco, Bruciatura x1 (intensità 1)
- L-L Rovescio [MELEE] — forma MELEE (Lama infuocata): +4 danni da fuoco, Bruciatura x1 (intensità 1.1)
- L-L-L Affondo largo [MELEE] — forma MELEE (Lama infuocata): +6 danni da fuoco, Bruciatura x1 (intensità 1.5); Esplosione finale: Esplosione di fuoco all'impatto (2.1 m, 16 danni)
- L-L-H Spuntone [MELEE] — sostituito da "Affondo incandescente"
- L-H Squarcio ascendente [MELEE] — forma MELEE (Lama infuocata): +6.5 danni da fuoco, Bruciatura x1 (intensità 1.6)
- H Fendente pesante [MELEE] — forma MELEE (Lama infuocata): +7.3 danni da fuoco, Bruciatura x1 (intensità 1.8)
- H-L Colpo di ritorno [MELEE] — forma MELEE (Lama infuocata): +4.5 danni da fuoco, Bruciatura x1 (intensità 1.2)
- H-H Schianto a terra [MELEE] — forma MELEE (Lama infuocata): +9.8 danni da fuoco, Bruciatura x1 (intensità 2.3); Esplosione finale: Esplosione di fuoco all'impatto (2.8 m, 23.5 danni)

### Artigli uncinati → dentro Braccio-lama

- L Taglio [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- L-L Rovescio [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- L-L-L Affondo largo [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia; Scarica di furia: Consuma la Frenesia: 4 danni e un graffio all'impatto per carica
- L-L-H Spuntone [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- L-H Squarcio ascendente [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- H Fendente pesante [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- H-L Colpo di ritorno [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- H-H Schianto a terra [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia; Scarica di furia: Consuma la Frenesia: 5.5 danni e un graffio all'impatto per carica

### Nido parassita → dentro Braccio-lama

- L Taglio [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L Rovescio [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L-L Affondo largo [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica
- L-L-H Spuntone [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-H Squarcio ascendente [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- H Fendente pesante [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- H-L Colpo di ritorno [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- H-H Schianto a terra [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica

### Lanciaspine dorsale → dentro Braccio-lama

- L Taglio [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L Rovescio [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L-L Affondo largo [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina; Detonazione: Detona le Spine dei bersagli colpiti (8 danni per carica)
- L-L-H Spuntone [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-H Squarcio ascendente [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- H Fendente pesante [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- H-L Colpo di ritorno [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- H-H Schianto a terra [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina; Detonazione: Detona le Spine dei bersagli colpiti (11.8 danni per carica)

### Massa tentacolare → dentro Braccio-lama

- L Taglio [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- L-L Rovescio [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- L-L-L Affondo largo [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s); Trattenere: Un tentacolo all'impatto trattiene i nemici (2.0 m, 2 s)
- L-L-H Spuntone [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- L-H Squarcio ascendente [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- H Fendente pesante [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- H-L Colpo di ritorno [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- H-H Schianto a terra [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s); Trattenere: Un tentacolo all'impatto trattiene i nemici (2.2 m, 2 s)

### Pugno tumorale → dentro Braccio-lama

- L Taglio [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 9 danni contro i muri
- L-L Rovescio [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 10 danni contro i muri
- L-L-L Affondo largo [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 14 danni contro i muri; Onda d'impatto: Onda d'urto all'impatto (2.2 m) che sbatte contro i muri
- L-L-H Spuntone [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 18 danni contro i muri
- L-H Squarcio ascendente [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 15 danni contro i muri
- H Fendente pesante [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 16.5 danni contro i muri
- H-L Colpo di ritorno [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 11 danni contro i muri
- H-H Schianto a terra [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 21.5 danni contro i muri; Onda d'impatto: Onda d'urto all'impatto (2.6 m) che sbatte contro i muri

### Coda frusta → dentro Braccio-lama

- L Taglio [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- L-L Rovescio [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- L-L-L Affondo largo [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6); Richiamo: Attira i nemici entro 3.2 m verso l'impatto
- L-L-H Spuntone [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- L-H Squarcio ascendente [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- H Fendente pesante [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- H-L Colpo di ritorno [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- H-H Schianto a terra [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6); Richiamo: Attira i nemici entro 3.9 m verso l'impatto

### Sacca acida → dentro Carapace

- L Colpo di scudo [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L Spinta dello scudo [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L-L Carica dello scudo [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica); Pozza finale: Pozza acida all'impatto (1.3 m, 3 s)
- H Parata [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- H-cL Contrattacco [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- H-cH Contraccolpo [AREA] — forma AREA (Zona corrosiva): Aree +30% di raggio, Rallentamento; Pozza finale: Pozza acida all'impatto (2.0 m, 3 s)

### Organo bioelettrico → dentro Carapace

- L Colpo di scudo [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (2.4 danni), +1 Shock
- L-L Spinta dello scudo [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (3 danni), +1 Shock
- L-L-L Carica dello scudo [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (5.4 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (11.2 danni)
- H Parata [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (0 danni), +1 Shock
- H-cL Contrattacco [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (4.8 danni), +1 Shock
- H-cH Contraccolpo [AREA] — forma AREA (Archi esterni): Ogni colpo lancia un arco verso un nemico fuori dall'area (8.6 danni); Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (12.8 danni)

### Braccio-lama → dentro Carapace

- L Colpo di scudo [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 0.9)
- L-L Spinta dello scudo [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1)
- L-L-L Carica dello scudo [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.5); Fendente circolare: Fendente circolare attorno al giocatore (2.3 m, 12.3 danni)
- H Parata [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 0.5)
- H-cL Contrattacco [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.4)
- H-cH Contraccolpo [AREA] — forma AREA (Spuntoni): Spuntoni ossei a fine area (2.0 m, 11.7 danni); Fendente circolare: Fendente circolare attorno al giocatore (3.0 m, 13.7 danni)

### Ghiandola lanciafiamme → dentro Carapace

- L Colpo di scudo [MELEE] — forma MELEE (Lama infuocata): +3 danni da fuoco, Bruciatura x1 (intensità 0.9)
- L-L Spinta dello scudo [MELEE] — forma MELEE (Lama infuocata): +3.5 danni da fuoco, Bruciatura x1 (intensità 1)
- L-L-L Carica dello scudo [MELEE] — forma MELEE (Lama infuocata): +5.5 danni da fuoco, Bruciatura x1 (intensità 1.4); Esplosione finale: Esplosione di fuoco all'impatto (1.3 m, 15 danni)
- H Parata [MELEE] — forma MELEE (Lama infuocata): +1 danni da fuoco, Bruciatura x1 (intensità 0.5)
- H-cL Contrattacco [MELEE] — forma MELEE (Lama infuocata): +5 danni da fuoco, Bruciatura x1 (intensità 1.3)
- H-cH Contraccolpo [AREA] — forma AREA (Braci): Aree +50% di durata, Bruciatura a ogni colpo; Esplosione finale: Esplosione di fuoco all'impatto (3.3 m, 17 danni)

### Artigli uncinati → dentro Carapace

- L Colpo di scudo [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- L-L Spinta dello scudo [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- L-L-L Carica dello scudo [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia; Scarica di furia: Consuma la Frenesia: 3.8 danni e un graffio all'impatto per carica
- H Parata [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- H-cL Contrattacco [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- H-cH Contraccolpo [AREA] — forma AREA (Colpi fitti): Le aree colpiscono il 30% più spesso; Scarica di furia: Consuma la Frenesia: 4.2 danni e un graffio all'impatto per carica

### Nido parassita → dentro Carapace

- L Colpo di scudo [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L Spinta dello scudo [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L-L Carica dello scudo [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica
- H Parata [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- H-cL Contrattacco [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- H-cH Contraccolpo [AREA] — forma AREA (Schiusa): Ogni 3 colpi dell'area nasce una larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica

### Lanciaspine dorsale → dentro Carapace

- L Colpo di scudo [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L Spinta dello scudo [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L-L Carica dello scudo [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina; Detonazione: Detona le Spine dei bersagli colpiti (7.5 danni per carica)
- H Parata [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- H-cL Contrattacco [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- H-cH Contraccolpo [AREA] — forma AREA (Spine e detonazione): Ogni colpo lascia 1 Spina; a fine area detona le Spine (4 m); Detonazione: Detona le Spine dei bersagli colpiti (8.5 danni per carica)

### Massa tentacolare → dentro Carapace

- L Colpo di scudo [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- L-L Spinta dello scudo [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- L-L-L Carica dello scudo [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s); Trattenere: Un tentacolo all'impatto trattiene i nemici (1.7 m, 2 s)
- H Parata [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- H-cL Contrattacco [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- H-cH Contraccolpo [AREA] — forma AREA (Avvolgere): Ogni colpo dell'area applica 1 Avviluppato; Trattenere: Un tentacolo all'impatto trattiene i nemici (2.4 m, 2 s)

### Pugno tumorale → dentro Carapace

- L Colpo di scudo [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 8 danni contro i muri
- L-L Spinta dello scudo [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 9 danni contro i muri
- L-L-L Carica dello scudo [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 13 danni contro i muri; Onda d'impatto: Onda d'urto all'impatto (1.7 m) che sbatte contro i muri
- H Parata [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 4 danni contro i muri
- H-cL Contrattacco [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 12 danni contro i muri
- H-cH Contraccolpo [AREA] — forma AREA (Onda d'urto): Knockback radiale +50%, onda d'urto a fine area (2.5 m); Onda d'impatto: Onda d'urto all'impatto (3 m) che sbatte contro i muri

### Coda frusta → dentro Carapace

- L Colpo di scudo [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- L-L Spinta dello scudo [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- L-L-L Carica dello scudo [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6); Richiamo: Attira i nemici entro 2.5 m verso l'impatto
- H Parata [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- H-cL Contrattacco [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- H-cH Contraccolpo [AREA] — forma AREA (Risucchio): Aree +20% di raggio che attirano verso il centro (2.5 m); Richiamo: Attira i nemici entro 4.5 m verso l'impatto

### Sacca acida → dentro Ghiandola lanciafiamme

- Fusione firmata: Fiamma Corrosiva
- L Palla di fuoco [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (1.0 m, 2.5 s)
- L-L Palla di fuoco rapida [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (1.0 m, 2.5 s)
- L-L-L Ventaglio di fuoco [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (1.0 m, 2.5 s); Pozza finale: Pozza acida all'impatto (1.2 m, 3 s)
- L-H Getto di fuoco [CHANNEL] — forma CHANNEL (Corrosione rapida): Corrosione x2 a ogni colpo
- H Fiammata [CHANNEL] — forma CHANNEL (Corrosione rapida): Corrosione x2 a ogni colpo
- H-H Anello di fuoco [AREA] — forma AREA (Zona corrosiva): Aree +30% di raggio, Rallentamento; Pozza finale: Pozza acida all'impatto (2.1 m, 3 s)

### Organo bioelettrico → dentro Ghiandola lanciafiamme

- L Palla di fuoco [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (3 danni), +1 Shock
- L-L Palla di fuoco rapida [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (2.5 danni), +1 Shock
- L-L-L Ventaglio di fuoco [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (2.5 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (8 danni)
- L-H Getto di fuoco [CHANNEL] — forma CHANNEL (Sovraccarico): +2 Shock per colpo: stordimento rapido
- H Fiammata [CHANNEL] — forma CHANNEL (Sovraccarico): +2 Shock per colpo: stordimento rapido
- H-H Anello di fuoco [AREA] — forma AREA (Archi esterni): Ogni colpo lancia un arco verso un nemico fuori dall'area (8.6 danni); Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (12.8 danni)

### Braccio-lama → dentro Ghiandola lanciafiamme

- L Palla di fuoco [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1
- L-L Palla di fuoco rapida [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1
- L-L-L Ventaglio di fuoco [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1; Fendente circolare: Fendente circolare attorno al giocatore (2.2 m, 9.5 danni)
- L-H Getto di fuoco [CHANNEL] — forma CHANNEL (Fendenti volanti): Ogni 3 colpi un fendente osseo (9 danni)
- H Fiammata [CHANNEL] — forma CHANNEL (Fendenti volanti): Ogni 3 colpi un fendente osseo (9 danni)
- H-H Anello di fuoco [AREA] — forma AREA (Spuntoni): Spuntoni ossei a fine area (2.0 m, 11.7 danni); Fendente circolare: Fendente circolare attorno al giocatore (3.1 m, 13.7 danni)

### Carapace → dentro Ghiandola lanciafiamme

- L Palla di fuoco [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici
- L-L Palla di fuoco rapida [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici
- L-L-L Ventaglio di fuoco [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici; Stordire: Stordimento di 0.5 s sui bersagli colpiti
- L-H Getto di fuoco [CHANNEL] — globale: Sui pesanti: super armor e -30% di danni subiti; forma CHANNEL (Canale corazzato): Super armor per tutto il canale
- H Fiammata [CHANNEL] — globale: Sui pesanti: super armor e -30% di danni subiti; forma CHANNEL (Canale corazzato): Super armor per tutto il canale
- H-H Anello di fuoco [AREA] — globale: Sui pesanti: super armor e -30% di danni subiti; forma AREA (Riparo): -25% di danni subiti finché sei dentro le tue aree; Stordire: Stordimento di 0.5 s sui bersagli colpiti

### Artigli uncinati → dentro Ghiandola lanciafiamme

- L Palla di fuoco [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno
- L-L Palla di fuoco rapida [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno
- L-L-L Ventaglio di fuoco [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno; Scarica di furia: Consuma la Frenesia: 3 danni e un graffio all'impatto per carica
- L-H Getto di fuoco [CHANNEL] — forma CHANNEL (Canale fitto): Colpi il 30% più fitti, +1 Frenesia ogni 3 colpi
- H Fiammata [CHANNEL] — forma CHANNEL (Canale fitto): Colpi il 30% più fitti, +1 Frenesia ogni 3 colpi
- H-H Anello di fuoco [AREA] — forma AREA (Colpi fitti): Le aree colpiscono il 30% più spesso; Scarica di furia: Consuma la Frenesia: 4.2 danni e un graffio all'impatto per carica

### Nido parassita → dentro Ghiandola lanciafiamme

- L Palla di fuoco [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate
- L-L Palla di fuoco rapida [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate
- L-L-L Ventaglio di fuoco [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica
- L-H Getto di fuoco [CHANNEL] — forma CHANNEL (Sanguisuga): Furto di vita del 15% del danno
- H Fiammata [CHANNEL] — forma CHANNEL (Sanguisuga): Furto di vita del 15% del danno
- H-H Anello di fuoco [AREA] — forma AREA (Schiusa): Ogni 3 colpi dell'area nasce una larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica

### Lanciaspine dorsale → dentro Ghiandola lanciafiamme

- L Palla di fuoco [PROJECTILE] — forma PROJECTILE (Aghi laterali): Ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali
- L-L Palla di fuoco rapida [PROJECTILE] — forma PROJECTILE (Aghi laterali): Ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali
- L-L-L Ventaglio di fuoco [PROJECTILE] — forma PROJECTILE (Aghi laterali): Ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali; Detonazione: Detona le Spine dei bersagli colpiti (5.5 danni per carica)
- L-H Getto di fuoco [CHANNEL] — forma CHANNEL (Spine lente): +1 Spina ogni 3 colpi
- H Fiammata [CHANNEL] — forma CHANNEL (Spine lente): +1 Spina ogni 3 colpi
- H-H Anello di fuoco [AREA] — forma AREA (Spine e detonazione): Ogni colpo lascia 1 Spina; a fine area detona le Spine (4 m); Detonazione: Detona le Spine dei bersagli colpiti (8.5 danni per carica)

### Massa tentacolare → dentro Ghiandola lanciafiamme

- L Palla di fuoco [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m)
- L-L Palla di fuoco rapida [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m)
- L-L-L Ventaglio di fuoco [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m); Trattenere: Un tentacolo all'impatto trattiene i nemici (1.6 m, 2 s)
- L-H Getto di fuoco [CHANNEL] — forma CHANNEL (Avvinghiare): Ogni colpo +1 Avviluppato: al massimo trabocca in Immobilizzato
- H Fiammata [CHANNEL] — forma CHANNEL (Avvinghiare): Ogni colpo +1 Avviluppato: al massimo trabocca in Immobilizzato
- H-H Anello di fuoco [AREA] — forma AREA (Avvolgere): Ogni colpo dell'area applica 1 Avviluppato; Trattenere: Un tentacolo all'impatto trattiene i nemici (2.5 m, 2 s)

### Pugno tumorale → dentro Ghiandola lanciafiamme

- L Palla di fuoco [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 10.2 danni contro i muri
- L-L Palla di fuoco rapida [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 9 danni contro i muri
- L-L-L Ventaglio di fuoco [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 9 danni contro i muri; Onda d'impatto: Onda d'urto all'impatto (1.5 m) che sbatte contro i muri
- L-H Getto di fuoco [CHANNEL] — forma CHANNEL (Spinta): Ogni 4 colpi una spinta forte (6 danni)
- H Fiammata [CHANNEL] — forma CHANNEL (Spinta): Ogni 4 colpi una spinta forte (6 danni)
- H-H Anello di fuoco [AREA] — forma AREA (Onda d'urto): Knockback radiale +50%, onda d'urto a fine area (2.6 m); Onda d'impatto: Onda d'urto all'impatto (3.1 m) che sbatte contro i muri

### Coda frusta → dentro Ghiandola lanciafiamme

- L Palla di fuoco [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6)
- L-L Palla di fuoco rapida [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6)
- L-L-L Ventaglio di fuoco [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6); Richiamo: Attira i nemici entro 2.5 m verso l'impatto
- L-H Getto di fuoco [CHANNEL] — forma CHANNEL (Strattoni): +30% di lunghezza, ogni colpo tira verso di te (0.6 m)
- H Fiammata [CHANNEL] — forma CHANNEL (Strattoni): +30% di lunghezza, ogni colpo tira verso di te (0.6 m)
- H-H Anello di fuoco [AREA] — forma AREA (Risucchio): Aree +20% di raggio che attirano verso il centro (2.5 m); Richiamo: Attira i nemici entro 4.7 m verso l'impatto

### Sacca acida → dentro Artigli uncinati

- L Graffio [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L Graffio inverso [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L-L Raffica [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L-L-L Squarcio a X [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica); Pozza finale: Pozza acida all'impatto (1.4 m, 3 s)
- H Balzo [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- H-L Raffica rotante [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- H-H Secondo balzo [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica); Pozza finale: Pozza acida all'impatto (1.8 m, 3 s)

### Organo bioelettrico → dentro Artigli uncinati

- L Graffio [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (1.8 danni), +1 Shock
- L-L Graffio inverso [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (1.8 danni), +1 Shock
- L-L-L Raffica [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (1.2 danni), +1 Shock
- L-L-L-L Squarcio a X [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (4.8 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (10.4 danni)
- H Balzo [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (4.2 danni), +1 Shock
- H-L Raffica rotante [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (1.2 danni), +1 Shock
- H-H Secondo balzo [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (6 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (12 danni)

### Braccio-lama → dentro Artigli uncinati

- L Graffio [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 0.8)
- L-L Graffio inverso [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 0.8)
- L-L-L Raffica [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 0.6)
- L-L-L-L Squarcio a X [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.4); Fendente circolare: Fendente circolare attorno al giocatore (2.4 m, 11.6 danni)
- H Balzo [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.2)
- H-L Raffica rotante [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 0.6)
- H-H Secondo balzo [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.6); Fendente circolare: Fendente circolare attorno al giocatore (2.8 m, 13 danni)

### Carapace → dentro Artigli uncinati

- L Graffio [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- L-L Graffio inverso [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- L-L-L Raffica [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- L-L-L-L Squarcio a X [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica); Stordire: Stordimento di 0.5 s sui bersagli colpiti
- H Balzo [MELEE] — globale: Sui pesanti: super armor e -30% di danni subiti; forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- H-L Raffica rotante [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- H-H Secondo balzo [MELEE] — globale: Sui pesanti: super armor e -30% di danni subiti; forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica); Stordire: Stordimento di 0.5 s sui bersagli colpiti

### Ghiandola lanciafiamme → dentro Artigli uncinati

- L Graffio [MELEE] — forma MELEE (Lama infuocata): +2.5 danni da fuoco, Bruciatura x1 (intensità 0.8)
- L-L Graffio inverso [MELEE] — forma MELEE (Lama infuocata): +2.5 danni da fuoco, Bruciatura x1 (intensità 0.8)
- L-L-L Raffica [MELEE] — forma MELEE (Lama infuocata): +2 danni da fuoco, Bruciatura x1 (intensità 0.7)
- L-L-L-L Squarcio a X [MELEE] — forma MELEE (Lama infuocata): +5 danni da fuoco, Bruciatura x1 (intensità 1.3); Esplosione finale: Esplosione di fuoco all'impatto (1.5 m, 14 danni)
- H Balzo [MELEE] — forma MELEE (Lama infuocata): +4.5 danni da fuoco, Bruciatura x1 (intensità 1.2)
- H-L Raffica rotante [MELEE] — forma MELEE (Lama infuocata): +2 danni da fuoco, Bruciatura x1 (intensità 0.7)
- H-H Secondo balzo [MELEE] — forma MELEE (Lama infuocata): +6 danni da fuoco, Bruciatura x1 (intensità 1.5); Esplosione finale: Esplosione di fuoco all'impatto (2.8 m, 16 danni)

### Nido parassita → dentro Artigli uncinati

- L Graffio [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L Graffio inverso [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L-L Raffica [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L-L-L Squarcio a X [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica
- H Balzo [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- H-L Raffica rotante [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- H-H Secondo balzo [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica

### Lanciaspine dorsale → dentro Artigli uncinati

- L Graffio [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L Graffio inverso [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L-L Raffica [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L-L-L Squarcio a X [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina; Detonazione: Detona le Spine dei bersagli colpiti (7 danni per carica)
- H Balzo [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- H-L Raffica rotante [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- H-H Secondo balzo [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina; Detonazione: Detona le Spine dei bersagli colpiti (8 danni per carica)

### Massa tentacolare → dentro Artigli uncinati

- L Graffio [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- L-L Graffio inverso [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- L-L-L Raffica [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- L-L-L-L Squarcio a X [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s); Trattenere: Un tentacolo all'impatto trattiene i nemici (1.8 m, 2 s)
- H Balzo [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- H-L Raffica rotante [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- H-H Secondo balzo [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s); Trattenere: Un tentacolo all'impatto trattiene i nemici (2.2 m, 2 s)

### Pugno tumorale → dentro Artigli uncinati

- L Graffio [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 7 danni contro i muri
- L-L Graffio inverso [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 7 danni contro i muri
- L-L-L Raffica [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 6 danni contro i muri
- L-L-L-L Squarcio a X [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 12 danni contro i muri; Onda d'impatto: Onda d'urto all'impatto (1.8 m) che sbatte contro i muri
- H Balzo [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 11 danni contro i muri
- H-L Raffica rotante [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 6 danni contro i muri
- H-H Secondo balzo [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 14 danni contro i muri; Onda d'impatto: Onda d'urto all'impatto (2.6 m) che sbatte contro i muri

### Coda frusta → dentro Artigli uncinati

- L Graffio [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- L-L Graffio inverso [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- L-L-L Raffica [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- L-L-L-L Squarcio a X [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6); Richiamo: Attira i nemici entro 2.5 m verso l'impatto
- H Balzo [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- H-L Raffica rotante [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- H-H Secondo balzo [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6); Richiamo: Attira i nemici entro 3.9 m verso l'impatto

### Sacca acida → dentro Nido parassita

- L Larva [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (1 m, 2.5 s)
- L-L Due larve [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (1 m, 2.5 s)
- L-L-L Sciame [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (1 m, 2.5 s); Pozza finale: Pozza acida all'impatto (1.2 m, 3 s)
- H Richiamo [AREA] — forma AREA (Zona corrosiva): Aree +30% di raggio, Rallentamento
- H-H Covata [AREA] — forma AREA (Zona corrosiva): Aree +30% di raggio, Rallentamento; Pozza finale: Pozza acida all'impatto (1.5 m, 3 s)

### Organo bioelettrico → dentro Nido parassita

- L Larva [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (1 danni), +1 Shock
- L-L Due larve [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (1 danni), +1 Shock
- L-L-L Sciame [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (1 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (5.6 danni)
- H Richiamo [AREA] — forma AREA (Archi esterni): Ogni colpo lancia un arco verso un nemico fuori dall'area (2 danni)
- H-H Covata [AREA] — forma AREA (Archi esterni): Ogni colpo lancia un arco verso un nemico fuori dall'area (2.9 danni); Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (5.2 danni)

### Braccio-lama → dentro Nido parassita

- L Larva [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1
- L-L Due larve [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1
- L-L-L Sciame [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1; Fendente circolare: Fendente circolare attorno al giocatore (2.2 m, 7.4 danni)
- H Richiamo [AREA] — forma AREA (Spuntoni): Spuntoni ossei a fine area (3 m, 4 danni)
- H-H Covata [AREA] — forma AREA (Spuntoni): Spuntoni ossei a fine area (1.3 m, 5.0 danni); Fendente circolare: Fendente circolare attorno al giocatore (2.5 m, 7.0 danni)

### Carapace → dentro Nido parassita

- L Larva [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici
- L-L Due larve [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici
- L-L-L Sciame [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici; Stordire: Stordimento di 0.5 s sui bersagli colpiti
- H Richiamo [AREA] — globale: Sui pesanti: super armor e -30% di danni subiti; forma AREA (Riparo): -25% di danni subiti finché sei dentro le tue aree
- H-H Covata [AREA] — globale: Sui pesanti: super armor e -30% di danni subiti; forma AREA (Riparo): -25% di danni subiti finché sei dentro le tue aree; Stordire: Stordimento di 0.5 s sui bersagli colpiti

### Ghiandola lanciafiamme → dentro Nido parassita

- L Larva [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.3 m, 4.2 danni) e scia infuocata
- L-L Due larve [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.3 m, 4.2 danni) e scia infuocata
- L-L-L Sciame [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.3 m, 4.2 danni) e scia infuocata; Esplosione finale: Esplosione di fuoco all'impatto (1.2 m, 8 danni)
- H Richiamo [AREA] — forma AREA (Braci): Aree +50% di durata, Bruciatura a ogni colpo
- H-H Covata [AREA] — forma AREA (Braci): Aree +50% di durata, Bruciatura a ogni colpo; Esplosione finale: Esplosione di fuoco all'impatto (2.0 m, 7.5 danni)

### Artigli uncinati → dentro Nido parassita

- L Larva [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno
- L-L Due larve [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno
- L-L-L Sciame [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno; Scarica di furia: Consuma la Frenesia: 2.4 danni e un graffio all'impatto per carica
- H Richiamo [AREA] — forma AREA (Colpi fitti): Le aree colpiscono il 30% più spesso
- H-H Covata [AREA] — forma AREA (Colpi fitti): Le aree colpiscono il 30% più spesso; Scarica di furia: Consuma la Frenesia: 2.3 danni e un graffio all'impatto per carica

### Lanciaspine dorsale → dentro Nido parassita

- L Larva [PROJECTILE] — forma PROJECTILE (Aghi laterali): Ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali
- L-L Due larve [PROJECTILE] — forma PROJECTILE (Aghi laterali): Ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali
- L-L-L Sciame [PROJECTILE] — forma PROJECTILE (Aghi laterali): Ogni proiettile lascia 1 Spina e all'impatto rilascia 2 aghi laterali; Detonazione: Detona le Spine dei bersagli colpiti (4 danni per carica)
- H Richiamo [AREA] — forma AREA (Spine e detonazione): Ogni colpo lascia 1 Spina; a fine area detona le Spine (4 m)
- H-H Covata [AREA] — forma AREA (Spine e detonazione): Ogni colpo lascia 1 Spina; a fine area detona le Spine (2.5 m); Detonazione: Detona le Spine dei bersagli colpiti (3.8 danni per carica)

### Massa tentacolare → dentro Nido parassita

- L Larva [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m)
- L-L Due larve [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m)
- L-L-L Sciame [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m); Trattenere: Un tentacolo all'impatto trattiene i nemici (1.6 m, 2 s)
- H Richiamo [AREA] — forma AREA (Avvolgere): Ogni colpo dell'area applica 1 Avviluppato
- H-H Covata [AREA] — forma AREA (Avvolgere): Ogni colpo dell'area applica 1 Avviluppato; Trattenere: Un tentacolo all'impatto trattiene i nemici (2.0 m, 2 s)

### Pugno tumorale → dentro Nido parassita

- L Larva [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 5.4 danni contro i muri
- L-L Due larve [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 5.4 danni contro i muri
- L-L-L Sciame [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 5.4 danni contro i muri; Onda d'impatto: Onda d'urto all'impatto (1.5 m) che sbatte contro i muri
- H Richiamo [AREA] — forma AREA (Onda d'urto): Knockback radiale +50%, onda d'urto a fine area (3 m)
- H-H Covata [AREA] — forma AREA (Onda d'urto): Knockback radiale +50%, onda d'urto a fine area (1.8 m); Onda d'impatto: Onda d'urto all'impatto (2.1 m) che sbatte contro i muri

### Coda frusta → dentro Nido parassita

- L Larva [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6)
- L-L Due larve [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6)
- L-L-L Sciame [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6); Richiamo: Attira i nemici entro 2.5 m verso l'impatto
- H Richiamo [AREA] — forma AREA (Risucchio): Aree +20% di raggio che attirano verso il centro (2.5 m)
- H-H Covata [AREA] — forma AREA (Risucchio): Aree +20% di raggio che attirano verso il centro (2.5 m); Richiamo: Attira i nemici entro 3 m verso l'impatto

### Sacca acida → dentro Lanciaspine dorsale

- L Raffica di aghi [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (0.9 m, 2.5 s)
- L-L Raffica di cinque aghi [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (0.9 m, 2.5 s)
- L-L-L Ago detonatore [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (1.0 m, 2.5 s); Pozza finale: Pozza acida all'impatto (1.2 m, 3 s)
- H Spina inchiodante [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (1.1 m, 2.5 s)
- H-H Corona di spine [PROJECTILE] — forma PROJECTILE (Pozza a fine corsa): Pozza acida a fine corsa (0.9 m, 2.5 s); Pozza finale: Pozza acida all'impatto (1.2 m, 3 s)

### Organo bioelettrico → dentro Lanciaspine dorsale

- L Raffica di aghi [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (1 danni), +1 Shock
- L-L Raffica di cinque aghi [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (1 danni), +1 Shock
- L-L-L Ago detonatore [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (3 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (8.8 danni)
- H Spina inchiodante [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (3.5 danni), +1 Shock
- H-H Corona di spine [PROJECTILE] — forma PROJECTILE (Conduttore): All'impatto rimbalzo su 2 nemici (1 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (5.6 danni)

### Braccio-lama → dentro Lanciaspine dorsale

- L Raffica di aghi [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1
- L-L Raffica di cinque aghi [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1
- L-L-L Ago detonatore [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1; Fendente circolare: Fendente circolare attorno al giocatore (2.2 m, 10.2 danni)
- H Spina inchiodante [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1
- H-H Corona di spine [PROJECTILE] — forma PROJECTILE (Schegge ossee): Perforazione +1, Sanguinamento x1; Fendente circolare: Fendente circolare attorno al giocatore (2.2 m, 7.4 danni)

### Carapace → dentro Lanciaspine dorsale

- L Raffica di aghi [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici
- L-L Raffica di cinque aghi [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici
- L-L-L Ago detonatore [PROJECTILE] — forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici; Stordire: Stordimento di 0.5 s sui bersagli colpiti
- H Spina inchiodante [PROJECTILE] — globale: Sui pesanti: super armor e -30% di danni subiti; forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici
- H-H Corona di spine [PROJECTILE] — globale: Sui pesanti: super armor e -30% di danni subiti; forma PROJECTILE (Scudo volante): Proiettili +40% di raggio che distruggono i proiettili nemici; Stordire: Stordimento di 0.5 s sui bersagli colpiti

### Ghiandola lanciafiamme → dentro Lanciaspine dorsale

- Fusione firmata: Spine Incendiarie
- L Raffica di aghi [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.1 m, 4.2 danni) e scia infuocata
- L-L Raffica di cinque aghi [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.1 m, 4.2 danni) e scia infuocata
- L-L-L Ago detonatore [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.3 m, 6.6 danni) e scia infuocata; Esplosione finale: Esplosione di fuoco all'impatto (1.2 m, 12 danni); Spine Incendiarie: Le detonazioni sono di fuoco: +1 Bruciatura per carica consumata
- H Spina inchiodante [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.4 m, 7.2 danni) e scia infuocata
- H-H Corona di spine [PROJECTILE] — forma PROJECTILE (Scia e scoppio): Scoppio di fuoco a fine corsa (1.1 m, 4.2 danni) e scia infuocata; Esplosione finale: Esplosione di fuoco all'impatto (1.2 m, 8 danni); Spine Incendiarie: Le detonazioni sono di fuoco: +1 Bruciatura per carica consumata

### Artigli uncinati → dentro Lanciaspine dorsale

- L Raffica di aghi [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno
- L-L Raffica di cinque aghi [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno
- L-L-L Ago detonatore [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno; Scarica di furia: Consuma la Frenesia: 3.2 danni e un graffio all'impatto per carica
- H Spina inchiodante [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno
- H-H Corona di spine [PROJECTILE] — forma PROJECTILE (Proiettili rapidi): +30% velocità dei proiettili, +1 Frenesia per proiettile a segno; Scarica di furia: Consuma la Frenesia: 2.4 danni e un graffio all'impatto per carica

### Nido parassita → dentro Lanciaspine dorsale

- L Raffica di aghi [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate
- L-L Raffica di cinque aghi [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate
- L-L-L Ago detonatore [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica
- H Spina inchiodante [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate
- H-H Corona di spine [PROJECTILE] — forma PROJECTILE (Nidiata): I proiettili che uccidono generano 2 larve alleate; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica

### Massa tentacolare → dentro Lanciaspine dorsale

- L Raffica di aghi [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m)
- L-L Raffica di cinque aghi [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m)
- L-L-L Ago detonatore [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m); Trattenere: Un tentacolo all'impatto trattiene i nemici (1.6 m, 2 s)
- H Spina inchiodante [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m)
- H-H Corona di spine [PROJECTILE] — forma PROJECTILE (Tentacolo a fine corsa): A fine corsa un tentacolo immobilizza chi è vicino (1.2 m); Trattenere: Un tentacolo all'impatto trattiene i nemici (1.5 m, 2 s)

### Pugno tumorale → dentro Lanciaspine dorsale

- L Raffica di aghi [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 5.4 danni contro i muri
- L-L Raffica di cinque aghi [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 5.4 danni contro i muri
- L-L-L Ago detonatore [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 10.2 danni contro i muri; Onda d'impatto: Onda d'urto all'impatto (1.5 m) che sbatte contro i muri
- H Spina inchiodante [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 11.4 danni contro i muri
- H-H Corona di spine [PROJECTILE] — forma PROJECTILE (Proiettili pesanti): Proiettili pesanti: knockback +100% e 5.4 danni contro i muri; Onda d'impatto: Onda d'urto all'impatto (1.5 m) che sbatte contro i muri

### Coda frusta → dentro Lanciaspine dorsale

- L Raffica di aghi [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6)
- L-L Raffica di cinque aghi [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6)
- L-L-L Ago detonatore [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6); Richiamo: Attira i nemici entro 2.5 m verso l'impatto
- H Spina inchiodante [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6)
- H-H Corona di spine [PROJECTILE] — forma PROJECTILE (Gittata): +30% gittata, critico nell'ultimo 30% del volo (x1.6); Richiamo: Attira i nemici entro 2.5 m verso l'impatto

### Sacca acida → dentro Massa tentacolare

- L Presa e lancio [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L Sferzata tentacolare [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L-L Doppia presa [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica); Pozza finale: Pozza acida all'impatto (1.6 m, 3 s)
- H Campo di tentacoli [AREA] — forma AREA (Zona corrosiva): Aree +30% di raggio, Rallentamento
- H-H Stritolamento [AREA] — forma AREA (Zona corrosiva): Aree +30% di raggio, Rallentamento; Pozza finale: Pozza acida all'impatto (1.8 m, 3 s)

### Organo bioelettrico → dentro Massa tentacolare

- L Presa e lancio [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (3 danni), +1 Shock
- L-L Sferzata tentacolare [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (3.6 danni), +1 Shock
- L-L-L Doppia presa [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (4.2 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (9.6 danni)
- H Campo di tentacoli [AREA] — forma AREA (Archi esterni): Ogni colpo lancia un arco verso un nemico fuori dall'area (3.2 danni)
- H-H Stritolamento [AREA] — forma AREA (Archi esterni): Ogni colpo lancia un arco verso un nemico fuori dall'area (6.8 danni); Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (10.4 danni)

### Braccio-lama → dentro Massa tentacolare

- L Presa e lancio [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1)
- L-L Sferzata tentacolare [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.1)
- L-L-L Doppia presa [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.2); Fendente circolare: Fendente circolare attorno al giocatore (2.6 m, 10.9 danni)
- H Campo di tentacoli [AREA] — forma AREA (Spuntoni): Spuntoni ossei a fine area (1.5 m, 5.4 danni)
- H-H Stritolamento [AREA] — forma AREA (Spuntoni): Spuntoni ossei a fine area (1.7 m, 9.6 danni); Fendente circolare: Fendente circolare attorno al giocatore (2.8 m, 11.6 danni)

### Carapace → dentro Massa tentacolare

- L Presa e lancio [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- L-L Sferzata tentacolare [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- L-L-L Doppia presa [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica); Stordire: Stordimento di 0.5 s sui bersagli colpiti
- H Campo di tentacoli [AREA] — globale: Sui pesanti: super armor e -30% di danni subiti; forma AREA (Riparo): -25% di danni subiti finché sei dentro le tue aree
- H-H Stritolamento [AREA] — globale: Sui pesanti: super armor e -30% di danni subiti; forma AREA (Riparo): -25% di danni subiti finché sei dentro le tue aree; Stordire: Stordimento di 0.5 s sui bersagli colpiti

### Ghiandola lanciafiamme → dentro Massa tentacolare

- L Presa e lancio [MELEE] — forma MELEE (Lama infuocata): +3.5 danni da fuoco, Bruciatura x1 (intensità 1)
- L-L Sferzata tentacolare [MELEE] — forma MELEE (Lama infuocata): +4 danni da fuoco, Bruciatura x1 (intensità 1.1)
- L-L-L Doppia presa [MELEE] — forma MELEE (Lama infuocata): +4.5 danni da fuoco, Bruciatura x1 (intensità 1.2); Esplosione finale: Esplosione di fuoco all'impatto (2.2 m, 13 danni)
- H Campo di tentacoli [AREA] — forma AREA (Braci): Aree +50% di durata, Bruciatura a ogni colpo
- H-H Stritolamento [AREA] — forma AREA (Braci): Aree +50% di durata, Bruciatura a ogni colpo; Esplosione finale: Esplosione di fuoco all'impatto (2.8 m, 14 danni)

### Artigli uncinati → dentro Massa tentacolare

- L Presa e lancio [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- L-L Sferzata tentacolare [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- L-L-L Doppia presa [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia; Scarica di furia: Consuma la Frenesia: 3.4 danni e un graffio all'impatto per carica
- H Campo di tentacoli [AREA] — forma AREA (Colpi fitti): Le aree colpiscono il 30% più spesso
- H-H Stritolamento [AREA] — forma AREA (Colpi fitti): Le aree colpiscono il 30% più spesso; Scarica di furia: Consuma la Frenesia: 3.6 danni e un graffio all'impatto per carica

### Nido parassita → dentro Massa tentacolare

- L Presa e lancio [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L Sferzata tentacolare [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L-L Doppia presa [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica
- H Campo di tentacoli [AREA] — forma AREA (Schiusa): Ogni 3 colpi dell'area nasce una larva alleata
- H-H Stritolamento [AREA] — forma AREA (Schiusa): Ogni 3 colpi dell'area nasce una larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica

### Lanciaspine dorsale → dentro Massa tentacolare

- L Presa e lancio [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L Sferzata tentacolare [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L-L Doppia presa [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina; Detonazione: Detona le Spine dei bersagli colpiti (6.5 danni per carica)
- H Campo di tentacoli [AREA] — forma AREA (Spine e detonazione): Ogni colpo lascia 1 Spina; a fine area detona le Spine (3 m)
- H-H Stritolamento [AREA] — forma AREA (Spine e detonazione): Ogni colpo lascia 1 Spina; a fine area detona le Spine (3.4 m); Detonazione: Detona le Spine dei bersagli colpiti (7 danni per carica)

### Pugno tumorale → dentro Massa tentacolare

- Fusione firmata: Lancio Devastante
- L Presa e lancio [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 9 danni contro i muri
- L-L Sferzata tentacolare [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 10 danni contro i muri
- L-L-L Doppia presa [MELEE] — sostituito da "Lancio devastante"
- H Campo di tentacoli [AREA] — forma AREA (Onda d'urto): Knockback radiale +50%, onda d'urto a fine area (2 m)
- H-H Stritolamento [AREA] — forma AREA (Onda d'urto): Knockback radiale +50%, onda d'urto a fine area (2.2 m); Onda d'impatto: Onda d'urto all'impatto (2.6 m) che sbatte contro i muri

### Coda frusta → dentro Massa tentacolare

- L Presa e lancio [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- L-L Sferzata tentacolare [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- L-L-L Doppia presa [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6); Richiamo: Attira i nemici entro 3.3 m verso l'impatto
- H Campo di tentacoli [AREA] — forma AREA (Risucchio): Aree +20% di raggio che attirano verso il centro (2.5 m)
- H-H Stritolamento [AREA] — forma AREA (Risucchio): Aree +20% di raggio che attirano verso il centro (2.5 m); Richiamo: Attira i nemici entro 3.9 m verso l'impatto

### Sacca acida → dentro Pugno tumorale

- L Gancio [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L Montante [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L-L Doppio pugno a terra [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica); Pozza finale: Pozza acida all'impatto (1.3 m, 3 s)
- L-H Schianto a terra [AREA] — forma AREA (Zona corrosiva): Aree +30% di raggio, Rallentamento
- H Carica d'urto [AREA] — forma AREA (Zona corrosiva): Aree +30% di raggio, Rallentamento
- H-H Pugno caricato [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica); Pozza finale: Pozza acida all'impatto (1.3 m, 3 s)

### Organo bioelettrico → dentro Pugno tumorale

- L Gancio [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (5.4 danni), +1 Shock
- L-L Montante [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (6 danni), +1 Shock
- L-L-L Doppio pugno a terra [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (6.6 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (12.8 danni)
- L-H Schianto a terra [AREA] — forma AREA (Archi esterni): Ogni colpo lancia un arco verso un nemico fuori dall'area (8.6 danni)
- H Carica d'urto [AREA] — forma AREA (Archi esterni): Ogni colpo lancia un arco verso un nemico fuori dall'area (14 danni)
- H-H Pugno caricato [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (10.2 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (17.6 danni)

### Braccio-lama → dentro Pugno tumorale

- L Gancio [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.5)
- L-L Montante [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.6)
- L-L-L Doppio pugno a terra [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.7); Fendente circolare: Fendente circolare attorno al giocatore (2.3 m, 13.7 danni)
- L-H Schianto a terra [AREA] — forma AREA (Spuntoni): Spuntoni ossei a fine area (2.0 m, 11.7 danni)
- H Carica d'urto [AREA] — forma AREA (Spuntoni): Spuntoni ossei a fine area (1.3 m, 18 danni)
- H-H Pugno caricato [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 2.4); Fendente circolare: Fendente circolare attorno al giocatore (2.3 m, 17.9 danni)

### Carapace → dentro Pugno tumorale

- Fusione firmata: Pugno Bastione
- L Gancio [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- L-L Montante [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- L-L-L Doppio pugno a terra [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica); Stordire: Stordimento di 0.5 s sui bersagli colpiti
- L-H Schianto a terra [AREA] — globale: Sui pesanti: super armor e -30% di danni subiti; forma AREA (Riparo): -25% di danni subiti finché sei dentro le tue aree
- H Carica d'urto [AREA] — globale: Sui pesanti: super armor e -30% di danni subiti; forma AREA (Riparo): -25% di danni subiti finché sei dentro le tue aree
- H-H Pugno caricato [MELEE] — globale: Sui pesanti: super armor e -30% di danni subiti; forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica); Stordire: Stordimento di 0.5 s sui bersagli colpiti

### Ghiandola lanciafiamme → dentro Pugno tumorale

- L Gancio [MELEE] — forma MELEE (Lama infuocata): +5.5 danni da fuoco, Bruciatura x1 (intensità 1.4)
- L-L Montante [MELEE] — forma MELEE (Lama infuocata): +6 danni da fuoco, Bruciatura x1 (intensità 1.5)
- L-L-L Doppio pugno a terra [MELEE] — forma MELEE (Lama infuocata): +6.5 danni da fuoco, Bruciatura x1 (intensità 1.6); Esplosione finale: Esplosione di fuoco all'impatto (1.3 m, 17 danni)
- L-H Schianto a terra [AREA] — forma AREA (Braci): Aree +50% di durata, Bruciatura a ogni colpo
- H Carica d'urto [AREA] — forma AREA (Braci): Aree +50% di durata, Bruciatura a ogni colpo
- H-H Pugno caricato [MELEE] — forma MELEE (Lama infuocata): +9.5 danni da fuoco, Bruciatura x1 (intensità 2.2); Esplosione finale: Esplosione di fuoco all'impatto (1.3 m, 23 danni)

### Artigli uncinati → dentro Pugno tumorale

- L Gancio [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- L-L Montante [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- L-L-L Doppio pugno a terra [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia; Scarica di furia: Consuma la Frenesia: 4.2 danni e un graffio all'impatto per carica
- L-H Schianto a terra [AREA] — forma AREA (Colpi fitti): Le aree colpiscono il 30% più spesso
- H Carica d'urto [AREA] — forma AREA (Colpi fitti): Le aree colpiscono il 30% più spesso
- H-H Pugno caricato [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia; Scarica di furia: Consuma la Frenesia: 5.4 danni e un graffio all'impatto per carica

### Nido parassita → dentro Pugno tumorale

- L Gancio [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L Montante [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L-L Doppio pugno a terra [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica
- L-H Schianto a terra [AREA] — forma AREA (Schiusa): Ogni 3 colpi dell'area nasce una larva alleata
- H Carica d'urto [AREA] — forma AREA (Schiusa): Ogni 3 colpi dell'area nasce una larva alleata
- H-H Pugno caricato [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica

### Lanciaspine dorsale → dentro Pugno tumorale

- L Gancio [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L Montante [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L-L Doppio pugno a terra [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina; Detonazione: Detona le Spine dei bersagli colpiti (8.5 danni per carica)
- L-H Schianto a terra [AREA] — forma AREA (Spine e detonazione): Ogni colpo lascia 1 Spina; a fine area detona le Spine (4 m)
- H Carica d'urto [AREA] — forma AREA (Spine e detonazione): Ogni colpo lascia 1 Spina; a fine area detona le Spine (2.5 m)
- H-H Pugno caricato [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina; Detonazione: Detona le Spine dei bersagli colpiti (11.5 danni per carica)

### Massa tentacolare → dentro Pugno tumorale

- L Gancio [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- L-L Montante [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- L-L-L Doppio pugno a terra [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s); Trattenere: Un tentacolo all'impatto trattiene i nemici (1.7 m, 2 s)
- L-H Schianto a terra [AREA] — forma AREA (Avvolgere): Ogni colpo dell'area applica 1 Avviluppato
- H Carica d'urto [AREA] — forma AREA (Avvolgere): Ogni colpo dell'area applica 1 Avviluppato
- H-H Pugno caricato [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s); Trattenere: Un tentacolo all'impatto trattiene i nemici (1.7 m, 2 s)

### Coda frusta → dentro Pugno tumorale

- L Gancio [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- L-L Montante [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6)
- L-L-L Doppio pugno a terra [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6); Richiamo: Attira i nemici entro 2.5 m verso l'impatto
- L-H Schianto a terra [AREA] — forma AREA (Risucchio): Aree +20% di raggio che attirano verso il centro (2.5 m)
- H Carica d'urto [AREA] — forma AREA (Risucchio): Aree +20% di raggio che attirano verso il centro (2.5 m)
- H-H Pugno caricato [MELEE] — forma MELEE (Punta): +30% portata, zona critica sull'ultimo 25% (x1.6); Richiamo: Attira i nemici entro 2.5 m verso l'impatto

### Sacca acida → dentro Coda frusta

- L Frustata [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L Frustata di ritorno [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- L-L-L Schiocco [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica); Pozza finale: Pozza acida all'impatto (1.9 m, 3 s)
- H Aggancio [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- H-L Frustata circolare [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica)
- H-H Sferzata a terra [MELEE] — forma MELEE (Lama corrosiva): Corrosione x1 (+12% danni subiti per carica); Pozza finale: Pozza acida all'impatto (1.7 m, 3 s)

### Organo bioelettrico → dentro Coda frusta

- Fusione firmata: Frusta Voltaica
- L Frustata [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (3.3 danni), +1 Shock; Frusta Voltaica: I critici della punta lanciano una catena da 3 rimbalzi (5.5 danni)
- L-L Frustata di ritorno [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (3.6 danni), +1 Shock; Frusta Voltaica: I critici della punta lanciano una catena da 3 rimbalzi (6 danni)
- L-L-L Schiocco [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (6 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (12 danni); Frusta Voltaica: I critici della punta lanciano una catena da 3 rimbalzi (10 danni)
- H Aggancio [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (2.7 danni), +1 Shock; Frusta Voltaica: I critici della punta lanciano una catena da 3 rimbalzi (4.5 danni)
- H-L Frustata circolare [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (4.2 danni), +1 Shock; Frusta Voltaica: I critici della punta lanciano una catena da 3 rimbalzi (7 danni)
- H-H Sferzata a terra [MELEE] — forma MELEE (Arco): Ogni colpo rimbalza su 1 nemico vicino (5.4 danni), +1 Shock; Fulmine a catena: Fulmine a catena tra i bersagli con Shock entro 8 m (11.2 danni); Frusta Voltaica: I critici della punta lanciano una catena da 3 rimbalzi (9 danni)

### Braccio-lama → dentro Coda frusta

- L Frustata [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.1)
- L-L Frustata di ritorno [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.1)
- L-L-L Schiocco [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.6); Fendente circolare: Fendente circolare attorno al giocatore (2.9 m, 13 danni)
- H Aggancio [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 0.9)
- H-L Frustata circolare [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.2)
- H-H Sferzata a terra [MELEE] — forma MELEE (Lama ossea): +20% portata, Sanguinamento x1 (intensità 1.5); Fendente circolare: Fendente circolare attorno al giocatore (2.7 m, 12.3 danni)

### Carapace → dentro Coda frusta

- L Frustata [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- L-L Frustata di ritorno [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- L-L-L Schiocco [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica); Stordire: Stordimento di 0.5 s sui bersagli colpiti
- H Aggancio [MELEE] — globale: Sui pesanti: super armor e -30% di danni subiti; forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- H-L Frustata circolare [MELEE] — forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica)
- H-H Sferzata a terra [MELEE] — globale: Sui pesanti: super armor e -30% di danni subiti; forma MELEE (Corazza): Ogni colpo +1 Corazza a te (-5% danni subiti per carica); Stordire: Stordimento di 0.5 s sui bersagli colpiti

### Ghiandola lanciafiamme → dentro Coda frusta

- L Frustata [MELEE] — forma MELEE (Lama infuocata): +3.8 danni da fuoco, Bruciatura x1 (intensità 1.1)
- L-L Frustata di ritorno [MELEE] — forma MELEE (Lama infuocata): +4 danni da fuoco, Bruciatura x1 (intensità 1.1)
- L-L-L Schiocco [MELEE] — forma MELEE (Lama infuocata): +6 danni da fuoco, Bruciatura x1 (intensità 1.5); Esplosione finale: Esplosione di fuoco all'impatto (2.9 m, 16 danni)
- H Aggancio [MELEE] — forma MELEE (Lama infuocata): +3.3 danni da fuoco, Bruciatura x1 (intensità 0.9)
- H-L Frustata circolare [MELEE] — forma MELEE (Lama infuocata): +4.5 danni da fuoco, Bruciatura x1 (intensità 1.2)
- H-H Sferzata a terra [MELEE] — forma MELEE (Lama infuocata): +5.5 danni da fuoco, Bruciatura x1 (intensità 1.4); Esplosione finale: Esplosione di fuoco all'impatto (2.4 m, 15 danni)

### Artigli uncinati → dentro Coda frusta

- L Frustata [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- L-L Frustata di ritorno [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- L-L-L Schiocco [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia; Scarica di furia: Consuma la Frenesia: 4 danni e un graffio all'impatto per carica
- H Aggancio [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- H-L Frustata circolare [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia
- H-H Sferzata a terra [MELEE] — forma MELEE (Furia): Ogni colpo +1 Frenesia; Scarica di furia: Consuma la Frenesia: 3.8 danni e un graffio all'impatto per carica

### Nido parassita → dentro Coda frusta

- L Frustata [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L Frustata di ritorno [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- L-L-L Schiocco [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica
- H Aggancio [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- H-L Frustata circolare [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata
- H-H Sferzata a terra [MELEE] — forma MELEE (Uova): Colpi +1 Larva; le uccisioni generano 1 larva alleata; Banchetto: Consuma le Larve dei bersagli colpiti: +3 vita per carica

### Lanciaspine dorsale → dentro Coda frusta

- L Frustata [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L Frustata di ritorno [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- L-L-L Schiocco [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina; Detonazione: Detona le Spine dei bersagli colpiti (8 danni per carica)
- H Aggancio [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- H-L Frustata circolare [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina
- H-H Sferzata a terra [MELEE] — forma MELEE (Spine): Ogni colpo lascia 1 Spina; Detonazione: Detona le Spine dei bersagli colpiti (7.5 danni per carica)

### Massa tentacolare → dentro Coda frusta

- L Frustata [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- L-L Frustata di ritorno [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- L-L-L Schiocco [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s); Trattenere: Un tentacolo all'impatto trattiene i nemici (2.3 m, 2 s)
- H Aggancio [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- H-L Frustata circolare [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s)
- H-H Sferzata a terra [MELEE] — forma MELEE (Morsa): 15% di possibilità di Immobilizzato (0.6 s); Trattenere: Un tentacolo all'impatto trattiene i nemici (2.1 m, 2 s)

### Pugno tumorale → dentro Coda frusta

- L Frustata [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 9.5 danni contro i muri
- L-L Frustata di ritorno [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 10 danni contro i muri
- L-L-L Schiocco [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 14 danni contro i muri; Onda d'impatto: Onda d'urto all'impatto (2.7 m) che sbatte contro i muri
- H Aggancio [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 8.5 danni contro i muri
- H-L Frustata circolare [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 11 danni contro i muri
- H-H Sferzata a terra [MELEE] — forma MELEE (Colpo pesante): Knockback +50%, 13 danni contro i muri; Onda d'impatto: Onda d'urto all'impatto (2.4 m) che sbatte contro i muri

## Fusioni firmate

- **Fiamma Corrosiva** (EXTEND): Sacca acida → Ghiandola lanciafiamme. Un bersaglio corroso colpito dal fuoco esplode e consuma la Corrosione. · behavior `corrosive_flame_behavior.gd`
- **Frusta Voltaica** (EXTEND): Organo bioelettrico → Coda frusta. I colpi critici della punta lanciano anche una catena elettrica da 3 rimbalzi.
- **Lama Incandescente** (REPLACE): Ghiandola lanciafiamme → Braccio-lama. Lo spuntone (L-L-H) diventa un affondo incandescente che lascia una linea di fuoco.
- **Lancio Devastante** (REPLACE): Pugno tumorale → Massa tentacolare. L-L-L diventa un lancio unico potentissimo, con impatto contro i muri doppio e onda d'urto all'atterraggio.
- **Napalm** (EXTEND): Ghiandola lanciafiamme → Sacca acida. Le pozze acide prendono fuoco e infliggono Bruciatura.
- **Pugno Bastione** (EXTEND): Carapace → Pugno tumorale. Durante la carica di H si blocca frontalmente; una parata perfetta porta subito la carica al 100%. · behavior `bastion_fist_behavior.gd`
- **Spine Incendiarie** (EXTEND): Ghiandola lanciafiamme → Lanciaspine dorsale. Le detonazioni delle Spine sono di fuoco e applicano Bruciatura per carica consumata.

## Validazione

Nessun problema.
