# Piano di sviluppo

## Stato globale

| Fase | Stato | Avanzamento |
| --- | --- | ---: |
| 1. Repository, stack, CI e documentazione | Completata | 100% |
| 2. Greybox offline e combattimento | Completata | 100% |
| 3. Multiplayer, lobby e riconnessione | Completata | 100% |
| 4. Arena, nemici, miniboss e boss | Completata funzionalmente | 100% |
| 5. Arte, animazioni, audio, accessibilità e UX | Base tecnica completata, rework gameplay aperto | 65% |
| 6. Collaudo web/Windows e nuova pubblicazione | Build tecnica verificata, pubblicazione sospesa | 70% |
| 7. Roster e combat loop arcade | Completata | 100% |
| 8. Missione a segmenti, veicolo e boss completo | Pianificata | 0% |

Infrastruttura tecnica: **92%**. Gameplay della vertical slice: **60%**.
La build non è ancora una vertical slice presentabile: il rework è descritto
in `docs/GAMEPLAY_REWORK.md`.

## Vertical slice 0.1

- [x] Repository, licenze, monorepo e documentazione bilingue
- [x] Client Godot Compatibility 480×270
- [x] Movimento, salto, mira, Sparalimoni, HP e Meme Meter
- [x] Quattro nemici, Bilancia Truccata e Il Grossista
- [x] Singolo offline e lobby con codice stanza
- [x] Server TypeScript WebSocket, stanze effimere, movimento e combattimento autorevoli
- [x] Validazione protocollo, rate limit, heartbeat applicativo e cleanup
- [x] Pipeline CI, export web/Windows e Render Blueprint

## Backlog 0.2

- [x] Direzione artistica documentata e palette condivisa
- [x] Menu ridisegnato con UI nativa, pixel font e fondale mercato
- [x] Gina: idle e corsa PixelLab integrate
- [x] Venditore Contaminato, Bilancia Truccata e Il Grossista integrati
- [x] Arena riallineata alla direzione artistica senza tileset ridondante
- [x] Gina: salto/atterraggio, sparo, colpo subito, KO e modalità virale
- [x] Venditore: camminata, attacco, hit flash e KO
- [x] Bilancia: locomozione, pugno, Timbro telegrafato, hit flash e distruzione
- [x] Grossista: guida, tenaglia, scanner, lancio casse, fase 2 e KO
- [x] VFX: proiettili, impatti, telegraph speciali e Meme Meter
- [x] Props: cassa limoni e banco mercato con stato distrutto, collisioni e HP autorevoli
- [x] Audio originale: colpi, impatti, nemici, UI, loop, mixer e modalità Streamer
- [x] Accessibilità: flash ridotti, volumi separati e leggibilità HUD
- [ ] Revisione locale di Luca prima di commit o pubblicazione
- [x] Predizione client, interpolazione remota e riconciliazione tramite sequenza input
- [x] Fasi multiple e attacchi telegrafati del Grossista
- [x] Veicolo Ape corazzata: telegraph, carica, salto difensivo e coperture distruttibili
- [x] Effetti audio e musica originali con modalità Streamer
- [x] Test end-to-end con due processi Godot headless, host/guest e server locale
- [x] Screening preliminare del titolo documentato in `docs/TITLE_SCREENING.md`

## Rework 0.3 — priorità attuale

- [x] Selezione fra Gina, Nico, Hackerino e Andonio
- [x] Statistiche, primaria e speciale distinti
- [ ] Accovacciamento, corpo a corpo e abilità mobilità
- [ ] Pickup arma, munizioni, ostaggi, combo e checkpoint
- [ ] Missione in mercato, parcheggio e deposito
- [ ] Ape guidabile
- [ ] Grossista a parti distruttibili e tre fasi
- [ ] Sincronizzazione online di pickup e veicolo
- [x] Sincronizzazione online di roster, statistiche, proiettili e speciali
- [x] Nico, Hackerino e Andonio: idle, corsa, sparo, salto, danno, KO e speciale

## Gate di pubblicazione

- [x] Build web e Windows riproducibili localmente e dalla CI
- [x] Nessun segreto o asset di terzi nel repository
- [x] Partita singola avviabile senza server
- [x] Creazione e ingresso verificati con due processi Godot reali
- [x] Stanza piena, input alterati e disconnessione coperti dai test server
- [x] Demo web configurata esclusivamente tramite `wss://`
- [ ] Revisione visiva e giocata completa di Luca
- [x] Pubblicazione della demo 0.3 autorizzata con bug noti documentati

## Evidenze ultimo collaudo locale

- Server: TypeScript check, 20 test e build completati.
- Multiplayer: host e guest Godot separati nella stessa stanza, snapshot a due
  giocatori diversi, ack input, roster e movimento autorevole verificati.
- Client: probe headless di predizione, salto, ack e replay completato.
- Web: export release avviato in browser, menu e arena renderizzati senza errori
  o warning console; verificati selettore a quattro, Nico e Overdrive 130.
- Windows: export release e avvio headless completati.
