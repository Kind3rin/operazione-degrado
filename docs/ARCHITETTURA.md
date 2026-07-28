# Architettura

```mermaid
flowchart LR
    B1["Browser / Windows · Host"] -->|WSS + JSON v3| S["Fastify + ws"]
    B2["Browser / Windows · Guest"] -->|WSS + JSON v3| S
    S --> R["RoomManager · max 2"]
    R --> T["Simulazione 30 Hz"]
    T -->|Snapshot 15 Hz| B1
    T -->|Snapshot 15 Hz| B2
```

Il client Godot gestisce menu, input, rendering e la modalità offline. In
online invia esclusivamente input normalizzati; il server possiede giocatori,
proiettili amici e ostili, props distruttibili, nemici, danni, fasi del boss e Meme Meter. Le stanze vivono in memoria e vengono eliminate quando
l'host esce o dopo trenta minuti di inattività.

Gli speciali di Bilancia e Grossista sono macchine a stati server-side:
`pendingAttack` apre il telegraph, `telegraph` ne misura la finestra di reazione,
poi il server genera Timbro, Scanner, Cassa o carica dell'Ape con traiettoria,
danno e finestra di reazione propri. Il
client usa gli stessi campi esclusivamente per animazione e feedback.

Le coperture sono entità autorevoli con `kind`, posizione, dimensioni, HP e
HP massimi. Il banco mercato usa una collisione 72×52, passa allo stato visivo
collassato quando il server lo rimuove e resta come maceria non collidente.

## Protocollo v3

La creazione e l'ingresso in stanza includono `characterId`. Gli input
includono anche `special`; snapshot e riconciliazione riportano personaggio,
statistiche e cooldown autorevoli.

Client: `create_room`, `join_room`, `input`, `ping`.

Server: `room_created`, `room_joined`, `snapshot`, `event`, `pong`, `error`.

Ogni messaggio è JSON, massimo 1024 byte. Gli input sono limitati a 60 al
secondo, con sequenza intera crescente. Il server accoda un comando per tick,
restituisce `lastSeq` negli snapshot e limita la coda per assorbire picchi senza
alterare la velocità di simulazione.

Il client predice il giocatore locale a 30 Hz, elimina gli input confermati da
`lastSeq`, rigioca quelli pendenti e smussa la correzione visiva. I giocatori
remoti e il boss vengono interpolati tra snapshot a 15 Hz.

Il server esegue una sola istanza gratuita; non è previsto bilanciamento
orizzontale e lo stato termina con la stanza.
