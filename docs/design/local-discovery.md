# Local discovery and address recovery

Linkpad uses mDNS to find nearby computers and reconnect to paired computers whose network address changes. The saved address is the first connection path. mDNS also finds the current listener port, so recovery works without a DHCP reservation or a fixed hostname. It depends on reachable local multicast and the phone's local network permissions. QR and manual pairing remain available when discovery is unavailable.

## What the server advertises

After binding its listener, the Go server advertises `_linkpad._tcp.local.` with the actual port and a stable instance name derived from its certificate fingerprint. TXT records carry `v=1` and the full public fingerprint in `fp`. Loopback-only listeners skip mDNS. The advertiser replaces records when interface addresses change and withdraws them on shutdown. The listener keeps serving if advertisement fails. See the [Go advertiser](../../server/internal/discovery/advertise.go).

## How the phone uses advertisements

The phone validates service metadata and resolved addresses, then builds the `wss://host:port/ws` endpoint. Nearby browsing deduplicates by fingerprint and hides saved computers. Recovery keeps multiple address candidates for a saved fingerprint so one stale address cannot hide a working route. See the [Flutter discovery code](../../app/lib/server_discovery.dart).

For a saved computer, discovery supplies connection candidates. The phone verifies each candidate's actual TLS certificate against the saved fingerprint and waits for the authenticated `ready` response before saving a new address. A certificate mismatch at the old address does not prevent trying the original identity elsewhere. The saved name and fingerprint carry over, and recovery sends no pairing secret. Explicit disconnect, backgrounding, switching computers, and forgetting entries cancel outstanding work so late responses cannot restore a connection or a deleted entry. See the [peer client](../../app/lib/peer_client.dart) and [saved-computer store](../../app/lib/computer_store.dart).

For a new computer, the **Pair** action can request that the desktop show a QR code. The scanner checks that the invitation matches the selected fingerprint. Enrollment still requires the short-lived invitation and an authenticated connection. See the [pairing protocol](../protocol/pairing.md#requesting-a-qr-on-the-desktop).
