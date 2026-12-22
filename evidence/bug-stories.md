senses
RAM alert missing: DESIGN.md says mem_pct >= 85 logs an alert, but get_mood in collect.sh never checks memory. Fix: add the check and log ram_high, or remove the rule from DESIGN.md.
Extra metric mismatch: DESIGN.md says the extra metric is the USB device count, but the extra column holds system-wide open files. Fix: pick one and make the code and docs match.
face
fallbackMood always returns "scared": in app.js, +d.extra >= 1 is true for any open-files count (hundreds). Fix: remove that line, or use the guard's real USB/event data.
"Last 5 alerts" shows duplicates: history.csv repeats the same alert on every row while it lasts, so you get five identical lines. Fix: read data/alerts.log instead (it's already served through the ./data mount).
Required files empty: README.md and AI_LOG.md have no content. These aren't bugs, but they cost marks.
brain
No big bug found. I tested prediction.sh and it gave a correct prediction with a reason. The remaining job is to test it on your real stress-diary data and explain in decisions.md why this method fits.
guard-dog
Failed-login check does nothing in Docker: /var/log/auth.log isn't mounted into the container, so check_failed_logins returns early. Fix: mount the host log read-only, or drop the check and rely on the others.
usb_extra is written but never read: this is the same issue as the extra-metric mismatch above, seen from the guard side.
