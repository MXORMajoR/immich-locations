# Running Immige on Unraid

Immige is a fork of Immich that adds **Locations**: folders you point it at (for example a phone backup's `Screenshots`) become their own albums, hidden from the main Photos timeline and listed in a sidebar tree.

It runs **next to** an existing Immich install without touching it: its own containers, database, Redis, volumes and network, and its own port (**2284** instead of 2283).

- Image: `ghcr.io/mxormajor/immige-server:0.1.1`
- Repository: https://github.com/MXORMajoR/immich-locations
- Releases: https://github.com/MXORMajoR/immich-locations/releases

> Immige 0.1.1 is the first release and has only been built, not yet tested on a real server. Do not point it at the only copy of your photos. External Libraries are read-only, but keep your backups.

---

## Quick start: one container (recommended)

The image `ghcr.io/mxormajor/immige` contains the server, the database and Redis, so you only add one container. Smart search and face recognition (machine learning) are **not** included yet. Everything else, including Locations, works.

1. On GitHub, open your profile, **Packages**, `immige`, **Package settings**, and set visibility to **Public**.
2. In Unraid open **Docker**, **Add Container**, and fill in only:

   | Field | Value |
   | --- | --- |
   | Name | `Immige` |
   | Repository | `ghcr.io/mxormajor/immige:latest` (or a version such as `ghcr.io/mxormajor/immige:0.2.0`) |
   | Network Type | `bridge` |
   | Port | container `2283` to host `2284` |
   | Path | container `/data` to host `/mnt/user/appdata/immige/data` |
   | Path | container `/config` to host `/mnt/user/appdata/immige/config` (the database; keep it on SSD/cache) |
   | Path (read-only) | container `/mnt/locations` to host `/mnt/user/data` (or whichever share holds your photos), access mode **Read Only**. Immige lists the sub folders of this path so you can pick them in the web UI. |

3. Click **Apply**. The first start takes a minute or two while it creates the database.
4. Open `http://<unraid-ip>:2284`, create the admin account, and continue at section 4 below to set up a location.

**Prefilled form (optional):** in Unraid **Docker**, scroll to **Template repositories**, add `https://github.com/MXORMajoR/immich-locations`, save, then **Add Container** and pick **Immige** from the template list. The fields above are already filled in.

**Without a machine-learning container**, open **Administration**, **Settings**, **Machine Learning Settings** and turn the machine learning switch **off**, so background jobs do not keep failing.

Everything below this line (sections 1 to 3) is the older multi-container setup. Skip it unless you want separate containers.

---

## 1. Before you start

1. **Make the image public.** On GitHub open your profile, **Packages**, `immige-server`, **Package settings**, then at the bottom set visibility to **Public**. Unraid cannot pull a private image without a login.
2. Pick where Immige keeps its data, **separate from any Immich folders**. This guide uses:

   | Purpose | Path |
   | --- | --- |
   | Uploads | `/mnt/user/appdata/immige/library` |
   | Database | `/mnt/user/appdata/immige/postgres` |
   | Model cache (optional) | `/mnt/user/appdata/immige/model-cache` |

   Keep the database folder on your cache/SSD pool, not on the array.

---

## 2. Recommended: Docker Compose Manager

This starts all four parts (server, database, Redis, machine learning) together.

1. In **Apps** (Community Applications) install **Docker Compose Manager**.
2. **Docker** tab, scroll down, **Add New Stack**, name it `immige`.
3. **Edit Stack**, **Compose File** and paste the contents of [`docker-compose.yml`](docker-compose.yml) from this folder. Save.
4. **Edit Stack**, **Env File** and paste [`example.env`](example.env), then change at least:

   ```
   IMMIGE_VERSION=0.1.1
   DB_PASSWORD=pick_a_long_password_letters_and_digits_only
   UPLOAD_LOCATION=/mnt/user/appdata/immige/library
   DB_DATA_LOCATION=/mnt/user/appdata/immige/postgres
   IMMIGE_PORT=2284
   TZ=Your/Timezone
   ```

5. Optionally add folders to import. In the compose file, under `immige-server` then `volumes`, add read-only lines like:

   ```yaml
   - /mnt/user/phone-backup/Screenshots:/mnt/locations/screenshots:ro
   - /mnt/user/phone-backup/Camera:/mnt/locations/camera:ro
   ```

   Left side is the real Unraid path, right side is the path Immige sees. The paths are not "locations" until you set them up in step 4 below.
6. Click **Compose Up**. The first start pulls the images and creates the database. Wait a minute or two.
7. Open `http://<unraid-ip>:2284`, create the admin account and sign in.

---

## 3. Alternative: individual Unraid containers

Use this only if you do not want Compose Manager. All containers must share one custom network so they can find each other by name.

**Create the network** (Unraid terminal):

```
docker network create immige
```

Then add these containers with **Docker**, **Add Container**. Set **Network Type** to **Custom: immige** on each, and use the exact container names below.

**a) Database**

| Field | Value |
| --- | --- |
| Name | `immige_postgres` |
| Repository | `ghcr.io/immich-app/postgres:14-vectorchord0.4.3-pgvectors0.2.0` |
| Path | container `/var/lib/postgresql/data` to host `/mnt/user/appdata/immige/postgres` |
| Variable | `POSTGRES_USER` = `postgres` |
| Variable | `POSTGRES_PASSWORD` = your password |
| Variable | `POSTGRES_DB` = `immige` |
| Variable | `POSTGRES_INITDB_ARGS` = `--data-checksums` |

**b) Redis**

| Field | Value |
| --- | --- |
| Name | `immige_redis` |
| Repository | `docker.io/valkey/valkey:9` |

**c) Machine learning (optional, needed for smart search and faces)**

| Field | Value |
| --- | --- |
| Name | `immige_machine_learning` |
| Repository | `ghcr.io/immich-app/immich-machine-learning:v3` |
| Path | container `/cache` to host `/mnt/user/appdata/immige/model-cache` |

**d) Immige server**

| Field | Value |
| --- | --- |
| Name | `immige_server` |
| Repository | `ghcr.io/mxormajor/immige-server:0.1.1` |
| Port | container `2283` to host `2284` |
| Path | container `/data` to host `/mnt/user/appdata/immige/library` |
| Path (optional, read-only) | container `/mnt/locations/screenshots` to host `/mnt/user/phone-backup/Screenshots`, access mode **Read Only** |
| Variable | `DB_HOSTNAME` = `immige_postgres` |
| Variable | `DB_USERNAME` = `postgres` |
| Variable | `DB_PASSWORD` = same password as above |
| Variable | `DB_DATABASE_NAME` = `immige` |
| Variable | `REDIS_HOSTNAME` = `immige_redis` |
| Variable | `IMMICH_MACHINE_LEARNING_URL` = `http://immige_machine_learning:3003` |
| Variable | `TZ` = your timezone |

Start the database and Redis first, then machine learning, then the server.

---

## 4. Set up your first location

1. Sign in as the admin and open **Administration**, **External Libraries**.
2. **Create library**, choose your user as the owner.
3. Open the library and click **Add folder**. A folder list appears under the path box: it starts at `/mnt/locations` (your mapped share), and you click folders to go down and **Up one level** to go back. The clicked folder is filled in as the path, so you can also type a path instead. When creating a new library you can pick the folder right in the **Create library** dialog.
4. Open the library menu, **Edit**, then:
   - Turn on **Show as a separate location**.
   - Optionally set a **Group** (for example `Phone Backup`) so related locations sit together in the sidebar tree.
   - Save.
5. Run a **Scan**. Immige imports the files, creates an album named after the library, and hides those photos from the main **Photos** timeline.
6. In the sidebar, the new **Locations** entry shows your locations. Click one to open its album.

Add more locations by repeating the steps with another library and folder.

> Turning the switch **off** returns the library's photos to the Photos timeline. The album stays and can be deleted by hand.

---

## 5. Updating to a new version

When a new release appears on GitHub:

- **Compose:** change `IMMIGE_VERSION` in the env file to the new number, then **Compose Down** and **Compose Up** (or **Update Stack**).
- **Single containers:** edit the `immige_server` container and change the tag in **Repository**.

Back up `/mnt/user/appdata/immige/postgres` before upgrading.

---

## 6. Troubleshooting

| Problem | What to check |
| --- | --- |
| Unraid says it cannot pull the image | The package is still private (see step 1). |
| Server restarts in a loop | Check its log. Usually the database password does not match, or the database container is not up. |
| `Connection refused` to the database | In single-container mode, all containers must be on the `immige` network and named exactly as above. |
| Port already in use | Change `IMMIGE_PORT` (compose) or the host port (single container). 2283 is probably used by your Immich. |
| Library scan finds nothing | The folder is not mounted into the container, or you entered the Unraid path instead of the container path. |
| Photos still appear in Photos | Confirm **Show as a separate location** is on for that library, and run a scan again. |
| Smart search or faces not working | The machine learning container is not running or the URL is wrong. This does not affect the rest of Immige. |

Container logs: **Docker** tab, click the container, **Logs**.

---

## 7. Removing Immige

This only removes Immige and never touches your Immich install or your original photos (External Libraries are read-only).

- **Compose:** **Compose Down**, then delete the stack.
- **Single containers:** remove the four `immige_*` containers.
- Optionally delete `/mnt/user/appdata/immige` and run `docker network rm immige`.
