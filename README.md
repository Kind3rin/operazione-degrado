# Operazione Degrado

Run-and-gun 2D cooperativo ambientato nell'Archivio Nazionale del Degrado.
Questa repository contiene una vertical slice originale: **Missione 01 — Il
Mercato dei Limoni**.

> Stato: prototipo pubblico. Pixel art e audio originali, nessun asset o
> personaggio tratto da opere e video esistenti.

> Demo 0.3: giocabile ma non stabile. Limiti e bug visivi sono elencati in
> [docs/DEMO_0.3.md](docs/DEMO_0.3.md).

## Giocare

- `A/D` o frecce: movimento
- `Spazio` / pulsante A: salto
- `J`, click sinistro / pulsante X: fuoco
- `K`, click destro / pulsante B: speciale del personaggio
- `W/S` o stick destro: mira verticale

La modalità singola non richiede rete. Online, un giocatore crea una stanza e
condivide il codice di cinque caratteri con il secondo giocatore.

Prima della partita si sceglie fra Gina Citrina, Nico Centotrenta, Hackerino e
Andonio. Velocità, resistenza, arma primaria e speciale cambiano davvero e la
scelta viene sincronizzata anche online.

## Avvio locale

Requisiti: Godot 4.4.x e Node.js 22+.

1. Apri un terminale in `server`.
2. Esegui `npm install`, poi `npm run dev`.
3. Avvia Godot dalla cartella `game`.
4. Per usare il server locale, imposta `OPERAZIONE_DEGRADO_SERVER=ws://localhost:3000/ws`
   prima di avviare Godot. Nel browser usa `?server=ws%3A%2F%2Flocalhost%3A3000%2Fws`.

Controlli qualità:

```text
cd server
npm run check
npm test
npm run build
```

La CI esegue anche il probe di predizione/riconciliazione Godot e un test
end-to-end con server reale e due client distinti.

Su Windows, il collaudo reale host/guest avvia server e due processi Godot:

```text
powershell -ExecutionPolicy Bypass -File tools/run_multiplayer_e2e.ps1
```

Se Godot non è nel `PATH`, aggiungi `-GodotPath C:\percorso\godot.exe`.

## Stack e distribuzione

- Godot 4, GDScript, renderer Compatibility
- Fastify, TypeScript e WebSocket `ws`
- GitHub Pages per la build web
- Render per il server effimero

Il servizio gratuito può richiedere circa un minuto al primo collegamento dopo
un periodo di inattività. Le stanze sono in memoria, accettano due giocatori e
non salvano dati personali.

## Licenze

Il codice è distribuito con licenza [MIT](LICENSE). Titolo, personaggi, grafica
e audio seguono [ASSETS_LICENSE.md](ASSETS_LICENSE.md).

Lo [screening preliminare del titolo](docs/TITLE_SCREENING.md) consente l'uso
come titolo di lavoro; prima di un lancio commerciale è richiesta una verifica
professionale.

Contributi tecnici sono benvenuti. Non inviare materiale protetto, volti, voci
o citazioni riconducibili a persone reali senza autorizzazione verificabile.

---

## English

**Operazione Degrado** is an original 2D cooperative run-and-gun prototype.
Play solo offline or create a private two-player room. The client uses Godot 4
and the authoritative room server uses TypeScript and WebSockets.

Requirements: Godot 4.4.x and Node.js 22+. Run `npm install && npm run dev` in
`server/`, then open `game/` with Godot. Code is MIT licensed; original
characters, title, art and audio are rights reserved.
