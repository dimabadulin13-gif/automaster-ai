AutoMaster 8.1 Stability — 04.12.2026

1. BACKUP: Export repair history in AutoMaster. In Cloudflare copy your current worker code into a local file before replacing. No secrets need to be changed or sent to anyone.
2. CLOUDFLARE: Workers & Pages -> automaster-ai -> Edit code. Replace the code with worker.js and Deploy. Existing ACCESS_CODE and GEMINI_API_KEY must stay. Old 8.0 client is supported.
3. OPTIONAL RESERVE: Add a Workers AI binding with variable name AI in the Worker Bindings tab. Stay on Free plan. Check quota; do not activate paid billing unless desired. The reserve model processes text only and receives the same non-personal repair context. Without the binding, two Gemini models still work.
4. TEST: Open existing AutoMaster, Settings -> Connect. Try a short request without a photo and then a normal repair question. If it fails, do not replace the client yet. Check Cloudflare deployment and logs.
5. CLIENT UPDATE (Windows): Extract all files from this archive. Right click the folder, open Terminal/PowerShell in that folder, then run:
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\prepare-update.ps1
   The script downloads the current public index.html from your repository (or uses original-index.html if already provided), saves a backup, checks unique source markers, and prepares upload-to-github/index.html and upload-to-github/sw.js. It never writes to GitHub or changes Windows settings. If raw.githubusercontent.com is blocked, manually download the raw current index.html as original-index.html in this folder and rerun. If markers differ, the script stops: do not overwrite your site with an older source.
6. Upload only the two files from upload-to-github to https://github.com/dimabadulin13-gif/automaster-ai/upload/main and commit. Open https://dimabadulin13-gif.github.io/automaster-ai/?v=811 in Safari, reload and inspect Settings (version 8.1 Stability). Test on iPhone.
7. Rollback: Restore the previous worker code via Cloudflare Deployments or paste the saved original. Revert the GitHub commit if necessary. Do not clear Safari storage; repair history is local.

Implemented: Gemini SSE stream, NDJSON heartbeats, fallback on transient failures before any text, explicit timeouts, old JSON compatibility, optional Workers AI text fallback, local connectivity diagnostics, shorter history, more compressed JPEG, saved draft text, offline shell cache. The existing app already has local history. Structured repair JSON is parsed only when complete; text follow-up preview is provisional. No independent factory repair database or offline generation; no custom domain migration; no guarantee VPN is unnecessary. Existing repair instructions still require manual verification against manufacturer documentation. No photo fallback. Live provider integration, full source patch execution on Windows and iOS, and measured speed not verified.

Catalog update / Каталог без фотографий:
- Модели и поколения отображаются компактным текстовым списком; годы поколений и фильтр по году сохранены.
- Логотипы марок, поиск, ручной выбор, фото диагностики, VIN, разметка, дневник и поиск ремонтных иллюстраций сохранены.
- Удалены загрузка фотографий каталога, очередь и переключатель фото. Общий кеш ремонтных иллюстраций не очищается.
- Если сервер 8.1 уже установлен, повторно менять worker.js не требуется. Для каталога нужны только index.html и sw.js из upload-to-github.
