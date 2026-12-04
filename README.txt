AutoMaster 9.0.1 MAX Dual — Repair Engine timeout/format fix

1. Export history in app settings. Save old deployed Worker (or keep previous deployment available for rollback).
2. Cloudflare → automaster-ai → Edit code. Replace code with worker.js, Deploy. Keep ACCESS_CODE, GEMINI_API_KEY, AI binding. No new key or paid service.
3. On Windows extract all files. Run PowerShell in this directory:
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\prepare-update.ps1
4. Script downloads existing 9.0 HTML and v900 SW, checks markers, saves backups and generates upload-to-github. If a marker fails, STOP: source changed. Upload ONLY index.html, sw.js, worker.js from upload-to-github to https://github.com/dimabadulin13-gif/automaster-ai/upload/main.
5. Open https://dimabadulin13-gif.github.io/automaster-ai/?v=901 ; Settings → connect, verify server 9.0.1-max-dual and client 9.0.1 MAX Dual. Reopen old failed complex maintenance record. Unstarted records with selected tasks are converted to separate operations without deleting draft/history. Existing records with answers or completed steps are left alone. For those use a new complex maintenance record if needed. Select one operation, not one giant request. Do not clear browser data.

Worker supports old and new JSON formats; structured responses validated before commitment; retry on invalid format; heartbeat every 2.5 s; structured client idle timeout 60 s, total 150 s; worker deadline 115 s. Simple text retains streaming. Actual upstream API and VPN/network access still need live tests. Longer timeout is not a speed improvement, and extra retries may use additional free quota. JSON validation does not certify repair accuracy. Local tests simulated provider responses; Windows script and entire iPhone UI not executed here.
