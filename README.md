# pdf-craft

Builds the web version of [PdfCraft](https://github.com/storytold/pdfcraft) into a small nginx image and publishes it to `ghcr.io/crcgroupltd/pdfcraft-web`.

- Checks PdfCraft's `main` branch every night and builds only when there is a new commit.
- Run it by hand any time from **Actions → Build image → Run workflow**.
- Tags: `latest`, plus the first 12 characters of the PdfCraft commit it was built from.
- Images for `linux/amd64` and `linux/arm64`.

Deploy with `docker-compose.yml`, then open `http://<server>:8080`. Use HTTPS through a reverse proxy so copy and paste works.

PdfCraft is MIT OR Apache-2.0. This repo only holds the build files.
