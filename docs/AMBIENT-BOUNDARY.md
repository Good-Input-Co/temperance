# Temperance boundary with Tettegouche's Ambient

What Temperance shows and what Ambient shows. Ambient is the strip beside
Tettegouche's search dot.

- **Temperance shows what changed:** notifications, in the ticker, important
  banners and the history, with the sender's own buttons.
- **Ambient shows what is going on now:** media playing, transfers and their
  progress, with live controls.

Both follow these rules:

- The app or service that does the work holds its state and actions.
- Temperance never makes up a notification about something still in progress. It
  doesn't read progress out of notification text, track jobs, or keep repeating
  what media is playing.
- Ambient removes an activity when its source says it has ended. A quiet
  filesystem or a missing source doesn't mean it finished.
- A finished activity may also arrive as a notification, but the person sees the
  outcome only once.
- The end of a transfer (`transfer.complete`, `transfer.error`) and a drive
  plugged in (`device.added`) go only to the history. Ambient has already shown
  each for a minute.
- Change Temperance for Ambient only for a handoff proven to work, to hide
  duplicates, or to share the panel's space. Ambient is built in Tettegouche.

## Panel geometry

The task manager stays centered on the panel. Temperance measures and resizes only
within its own side. Tettegouche's launcher and Ambient are on the other side.
Neither moves, sizes or configures the other.

Temperance updates its size on events. It never polls the panel, writes spacer
settings or takes the center. Spare width goes outside whole groups of controls,
never between the items in one.
