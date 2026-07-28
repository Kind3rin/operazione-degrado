# Piano di sviluppo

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

- [ ] Predizione client e riconciliazione tramite sequenza input
- [ ] Fasi multiple e attacchi telegrafati del Grossista
- [ ] Veicolo Ape corazzata
- [ ] Effetti audio e musica originali con modalità Streamer
- [ ] Test end-to-end con due client Godot headless
- [ ] Verifica del titolo prima di logo, dominio o distribuzione commerciale

## Gate di pubblicazione

- Build web e Windows riproducibili dalla CI
- Nessun segreto o asset di terzi nel repository
- Partita singola completabile senza server
- Creazione, ingresso, stanza piena e disconnessione testati
- Demo web collegata esclusivamente tramite `wss://`
