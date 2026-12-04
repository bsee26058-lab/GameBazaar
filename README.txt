GAMEBAZAAR - local test server
==============================

Your laptop becomes the server. The site, the accounts, and every game and mod
you upload are stored on this laptop's drive. Nothing goes to the cloud.

1. START IT (host laptop)
   - Install Node.js (LTS) from https://nodejs.org  (version 18 or newer).
   - Windows: double-click start.bat      Mac/Linux: ./start.sh
   - It prints two addresses:
       http://localhost:3000            for you
       http://192.168.x.x:3000          for your friend (your laptop's network address)
   - The first time, Windows asks about the firewall. Tick "Private networks"
     and click Allow, or friends cannot reach it.

2. FRIEND'S LAPTOP (same Wi-Fi or router)
   - Open the second address in any browser. Nothing to install.
   - They need internet too: the page loads its fonts and styling from the web.

3. FRIEND ON ANOTHER NETWORK - THE EASY WAY
   Windows: double-click  start-with-link.bat  instead of start.bat.
   - First time only, it downloads the free Cloudflare tunnel tool (about 40 MB).
   - After a few seconds a box shows a link like https://word-word-word.trycloudflare.com
     and copies it to your clipboard. Send it to your friend. They just open it.
   - Keep both windows open. Closing either one stops the link.
   - A new link is made every time. Your laptop must stay on and online.
   - Mac/Linux: ./start-with-link.sh (needs cloudflared installed).
   - The free tunnel refuses any single file bigger than about 100 MB, so do big
     uploads on your own laptop at http://localhost:3000. Downloads are fine.
   The page itself needs no outside websites, only the tunnel to reach your laptop.
   (Fonts load from Google if reachable and fall back to normal fonts if not.)
   Other options (all keep the files on your laptop):
   - Second free tunnel, no download on Windows 10/11, with the server running:
       ssh -o ServerAliveInterval=30 -R 80:localhost:3000 nokey@localhost.run
     It prints a link ending in .lhr.life. Keep that window open and send the link.
   - Tailscale (free, easiest): install it on both laptops, sign in, then your
     friend opens http://<your Tailscale IP>:3000
   - Cloudflare quick tunnel: install cloudflared, run
       cloudflared tunnel --url http://localhost:3000
     and send your friend the https address it prints. It lasts while it runs.
   Do not open port 3000 on your router to the whole internet.

4. SIGN IN
   Admins are Polarity and Orbit (the second name is a placeholder).
   Only admins can upload, approve, delist and ban.
   Change a password:   node server.js passwd Polarity "new password here"
   Rename your friend:  node server.js rename Orbit TheirName
   (stop the server first, then start it again)
   Everyone else makes their own account on the sign-in screen.

5. UPLOADING A GAME AND TELLING PLAYERS WHAT TO RUN
   Admin Panel > Upload a game. Choose the build as a file or a folder.
   - "Which file starts the game": pick the .exe. If your folder has exactly one,
     it is filled in for you. If you upload a .zip, type the path inside it
     (for example MyGame/game.exe).
   - "Where players should put it": optional, for example C:\Games\MyGame.
   You can change both later: Admin Panel > Store catalogue > "Runs: ..." link.
   Players who own the game see an Install button on the game page (see the next
   section). Files are downloaded by the launcher straight into a folder, no zip.
   If you upload a single .zip, the launcher unpacks it for the player.

5c. POSTERS AND SCREENSHOTS (automatic)
   - When you upload a game with no cover, the server reads the .exe's name and
     details, finds the game on the Steam store (public API, no account) and saves
     the real poster and 3 screenshots on this computer. It also fills a blank
     description. The host PC needs internet at that moment only.
   - Admin panel > Store catalogue: under each game it says what was matched. If
     it picked nothing or the wrong game, type the game's name there and press
     "Find images". Your own uploaded cover always wins until you press that.
   - Games that are not on Steam (your own indie games) keep the generated cover.
   - On every start the server also looks up any game that has no images yet.

5b. THE GAMEBAZAAR LAUNCHER (Windows 10/11, nothing to install)
   - It is the store in its own window plus a small background helper. Press
     "Get launcher" in the top bar (first time only), double-click
     GameBazaar-Launcher.cmd, click Run / More info > Run anyway if Windows asks,
     and press Yes in the box that asks to connect to this site.
   - From then on the website shows live state: the top bar says "Launcher",
     game pages show Install / progress / Play / Open folder / Uninstall, and the
     Library lists what is installed. Files go straight into the games folder
     (change it in Library) and a Desktop shortcut is made. No zip.
   - Play starts the file the admin picked as "run file" when uploading.
   - The helper only listens on this PC (127.0.0.1:47600) and only for sites you
     said Yes to. Chrome/Edge may ask once to allow "local network access".
   - If something fails, send me the screenshot and
     %LOCALAPPDATA%\GameBazaar\launcher.log.


6. WHERE THINGS LIVE
   data/db.json          accounts (hashed passwords), catalogue, orders, listings
   data/files/           uploaded games and mods, stored as normal files
   data/webhook-secret.txt   the key that signs payment confirmations
   To keep files on another drive:
       Windows:  set DATA_DIR=D:\GameBazaarData  then run start.bat
       Mac/Linux: DATA_DIR=/Volumes/Big/gb ./start.sh
   To back up or move everything, copy that data folder.
   To start fresh, stop the server and delete the data folder.

7. WHAT IS REAL AND WHAT IS NOT
   Real:  accounts and sign-in, admin-only actions checked on the server, file
          uploads and downloads (only owners and admins can download), bans,
          purchases, Preloved listings, mods, and the payment webhook checks
          (signature, amount, no double-unlock).
   Not:   money. The "Backend Webhook Ping" button plays the part of JazzCash or
          NayaPay. The real addresses exist already:
              POST /api/webhooks/jazzcash   and   /api/webhooks/nayapay
          with an x-signature header (HMAC-SHA256 of the body using
          data/webhook-secret.txt). Connecting a real gateway means pointing it there.
   Plain http is fine on your home network. Before real users, put it behind
   https (a Cloudflare tunnel does that for you).

Port busy? Use another:  PORT=4000 ./start.sh     (Windows: set PORT=4000)
