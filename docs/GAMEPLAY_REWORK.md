# Gameplay rework — da arena tecnica a run-and-gun

## Verdetto

La build attuale prova rete, combattimento autorevole ed export, ma non è
ancora una vertical slice arcade completa. La priorità non è aggiungere altro
decoro: è aumentare decisioni, varietà e ritmo.

## Roster originale

| Personaggio | Ruolo | Primaria | Speciale | Mobilità |
| --- | --- | --- | --- | --- |
| Gina Citrina | demolizioni | Sparalimoni | Spremuta acida ad area | equilibrata |
| Nico Centotrenta | assalto | Doppietta BPM | Overdrive 130 | scatto aereo |
| Hackerino | controllo | Spara-pixel | EMP + drone | salto basso, difesa alta |
| Andonio | supporto | Megafono d'urto | richiamo alleati/cura | recupero rapido |

I quattro sono personaggi originali. Nessuno deve replicare aspetto, pose,
nomi, armi o animazioni di Metal Slug.

## Missione 01 completa

1. **Mercato:** onboarding, primi nemici, ostaggio e pickup arma.
2. **Parcheggio:** avanzamento laterale, Piccioni, Corriere e coperture.
3. **Deposito:** miniboss Bilancia Truccata e arena verticale breve.
4. **Fuga sull'Ape:** veicolo guidabile, ostacoli e fuoco pesante.
5. **Grossista:** camion a parti distruttibili, robot e limone riflesso.

## Sistemi mancanti

- selezione personaggio prima di solo/online;
- accovacciamento, corpo a corpo, speciale e scatto contestuale;
- armi pickup con munizioni e differenze reali;
- ostaggi, score/combo, continue e checkpoint;
- nemici per ondate/trigger, non tutti presenti dall'inizio;
- Meme Meter a tre soglie con modifiche concrete al gioco;
- veicolo guidabile;
- boss con parti e obiettivi diversi dal semplice svuotare HP;
- sincronizzazione online di personaggio, speciale, pickup e veicolo.

## Ordine di implementazione

### R1 — Roster e combat loop

- [x] selettore a quattro personaggi;
- [x] dati, statistiche, primaria e speciale;
- [x] animazioni complete per ogni personaggio;
- [x] HUD arma/speciale e cooldown;
- [x] rete aggiornata con `characterId` e input speciale.

### R2 — Movimento e armi

- accovacciamento, corpo a corpo, scatto aereo di Nico;
- sei pickup arma con munizioni;
- feedback di impatto, invulnerabilità breve e combo.

### R3 — Missione a segmenti

- mercato, parcheggio e deposito con gate;
- spawn a trigger, ostaggi e checkpoint;
- regia camera e obiettivi leggibili.

### R4 — Veicolo e boss

- Ape guidabile per entrambi i giocatori;
- camion a parti distruttibili;
- tre fasi meccanicamente differenti.

## Gate qualità

- ogni personaggio deve cambiare almeno due decisioni di gameplay;
- la missione deve durare 8–12 minuti al primo tentativo;
- nessuna schermata può presentare la sola Gina come unica scelta;
- solo e cooperativa devono condividere gli stessi sistemi;
- web e Windows devono restare equivalenti.
