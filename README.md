# Operazione Degrado

Run-and-gun 2D cooperativo ambientato nell'Archivio Nazionale del Degrado.
Questa repository contiene una vertical slice originale: **Missione 01 — Il
Mercato dei Limoni**.

> Stato: prototipo pubblico. Grafica vettoriale temporanea originale, nessun
> asset o personaggio tratto da opere e video esistenti.

## Giocare

- `A/D` o frecce: movimento
- `Spazio` / pulsante A: salto
- `J`, click sinistro / pulsante X: fuoco
- `W/S` o stick destro: mira verticale

La modalità singola non richiede rete. Online, un giocatore crea una stanza e
condivide il codice di cinque caratteri con il secondo giocatore.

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

