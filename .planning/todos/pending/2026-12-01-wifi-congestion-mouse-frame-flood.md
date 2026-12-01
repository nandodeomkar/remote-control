---
created: 2026-12-01T15:30:55Z
title: Lag and drops on busy/public WiFi — mouse frames have no coalescing or backpressure
area: app
files:
  - app/remote_control/lib/trackpad/trackpad_core.dart:284
  - app/remote_control/lib/trackpad/move_sender.dart:30
  - app/remote_control/lib/net/connection_service.dart:720
  - app/remote_control/lib/net/connection_service.dart:1163
  - app/remote_control/lib/hud/latency_probe.dart:93
  - server/server-core/src/transport/session.rs:91
---

## Problem

Owner report (2026-12-01): connections "often get dropped and slow down a lot on public wifi or wifi with a lot of connected devices." Code-read diagnosis (no device):

- Every raw pointer-move event becomes one 9-byte WebSocket frame (`Listener.onPointerMove` → `sendMove`; `move_sender.dart` is a documented "raw 1:1 passthrough"). The only gate is `shouldSendVolatile()` == authed — ~120 frames/s on a 120 Hz digitizer, the worst shape for contended WiFi airtime.
- `_addToSink` is `_channel?.sink.add(frame)` with no backpressure check anywhere in `lib/net` or `lib/trackpad`. On a congested link the socket's own buffer grows, stale deltas arrive seconds late, and the cursor keeps moving after the finger stops. `send_policy.dart` deliberately never queues volatile frames — but that covers only its own queue, not the transport's.
- Liveness: the client pings every 2 s and declares death after 3 missed pongs (6 s of unbroken silence); the server kills after 10 s (`LIVENESS_TIMEOUT`), so the client always gives up first. Delayed-but-flowing pongs keep resetting the window, so the flood does not kill the session directly — it makes a >6 s stall likelier and recovery slower. The 6 s window is tuned for a quiet LAN.

## Solution sketch

Coalesce moves to one frame per display frame (sum the deltas: same cursor, half the frames), skip sending while the socket hasn't drained and drop stale deltas rather than deliver them, and make the dead window adapt to measured RTT. Verify on a congested network before and after.
