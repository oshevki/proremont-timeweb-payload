# ProRemont Timeweb payload

Static deployment payload for `proremont.co.il`.

This repository intentionally contains no credentials. Timeweb cron downloads
`deploy.sh`, which then downloads `proremont-core-static-deploy.tar.gz`,
backs up the current static files, and extracts the new package.
