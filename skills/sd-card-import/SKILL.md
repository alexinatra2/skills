---
name: sd-card-import
description: Use when copying photos off a Kodak Charmera SD card into a new fotos directory and uploading them to Immich.
---

# SD Card Import

One directory per card fill, under `~/kodak-charmera/fotos-<n>`, files flat.

## Find the card

`lsblk -o NAME,SIZE,TYPE,FSTYPE,HOTPLUG,LABEL` — it is the hotplug vfat
partition (`/dev/mmcblk0p1`, ~29 GB). If no device shows up, ask the user to
reseat it: this reader drops the card after idle power-save
(`mmc0: error -110 doing runtime resume`, then `card ... removed`).

## Copy

1. `udisksctl mount -b /dev/mmcblk0p1 -o ro` mounts at
   `/run/media/$USER/<label>`. udisksctl needs no sudo; sudo here is
   password-protected, so it cannot be used from a session.
2. Target is the next free index: `fotos`, `fotos-1`, … → next one up (`fotos1`
   is a historical typo, not a pattern).
3. `cp -nv "$mnt"/*.jpg "$mnt"/*.avi "$target"/` — flat, never overwrite, and
   report every `not overwritten` line rather than hiding a collision. Never
   pipe this through `head`: the SIGPIPE kills `cp` mid-copy and leaves a
   partial directory that looks complete.
4. Verify: `md5sum "$mnt"/* > /tmp/card.md5` and the same in the target, diff
   the two. 575 files ≈ 1.1 GB was one card fill.
5. `udisksctl unmount -b /dev/mmcblk0p1` only after the copy exits 0 and the
   checksums match.

## Upload to Immich

The sops key at `/run/secrets/rendered/immich/env` is read-only (`403 Missing
required permission: user.read` / `asset.upload`); both tools below refuse with
it. Ask the user for a key that has `asset.upload`, then:

```sh
export IMMICH_INSTANCE_URL=https://immich.woodservant.com
export IMMICH_API_KEY=<upload-capable key>
"$(nix eval --raw nixpkgs#immich-cli)/bin/immich" upload \
  --recursive --no-progress --album-name "fotos-$n" "$target"
```

- Album name matches the directory, as the woodgrain service does.
- Uploads are hashed and duplicates skipped, so re-running an import is safe;
  the server dedupes against every earlier `fotos-*` import too.
- `immich-go upload from-folder --into-album "fotos-$n" "$target"` is the
  older equivalent (used for the 2026-09-04 bulk import).
- `curl -s https://immich.woodservant.com/api/server/ping` returns 200 when the
  server is reachable.
