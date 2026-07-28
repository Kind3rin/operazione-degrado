# Architettura

```mermaid
flowchart LR
    B1["Browser / Windows · Host"] -->|WSS + JSON v1| S["Fastify + ws"]
    B2["Browser / Windows · Guest"] -->|WSS + JSON v1| S
    S --> R["RoomManager · max 2"]
    R --> T["Simulazione 30 Hz"]
    T -->|Snapshot 15 Hz| B1
    T -->|Snapshot 15 Hz| B2
```

Il client Godot gestisce menu, input, rendering e la modalità offline. In
online invia esclusivamente input normalizzati; il server possiede giocatori,
proiettili, nemici, danni, boss e Meme Meter. Le stanze vivono in memoria e vengono eliminate quando
l'host esce o dopo trenta minuti di inattività.

## Protocollo v1

Client: `create_room`, `join_room`, `input`, `ping`.

Server: `room_created`, `room_joined`, `snapshot`, `event`, `pong`, `error`.

Ogni messaggio è JSON, massimo 1024 byte. Gli input sono limitati a 60 al
secondo, con sequenza crescente. Il server esegue una sola istanza gratuita;
non è previsto bilanciamento orizzontale.

## Limite noto della 0.1

Il client interpola gli snapshot ma non applica ancora predizione e
riconciliazione degli input. Con latenza elevata il controllo online risulta
meno immediato; la modalità offline non è influenzata.
