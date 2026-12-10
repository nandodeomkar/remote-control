---
created: 2026-12-01T15:30:55Z
title: README install section points at old releases and a private-repo invite
area: docs
files:
  - README.md
  - DISTRIBUTION.md
---

## Problem

README's Install section names `RemoteControl-Setup-v1.3.2.exe` / `RemoteControl-v1.3.2.apk`, links to this repo's own Releases page (whose latest there is v1.4.0), and says the project is private and needs an invite. Current releases go to the public mirror `nandodeomkar/remote-control-releases` (latest v1.8.0) and the in-app updater is the normal route (DISTRIBUTION.md §5). Also: the GitHub API reports `nandodeomkar/remote-control` itself as **public**, while DISTRIBUTION.md §2 calls it private.

## Solution sketch

Point Install at the mirror's latest release without version numbers, drop the invite step, mention Settings → Updates, and correct (or act on) the repo-visibility statement.

## Resolution (2026-12-10)

README Install now links the mirror's latest release (`nandodeomkar/remote-control-releases`) with version-free file names, the private-repo invite step is gone, and a new "Updating" section points at Settings → Updates (which lists the PC too). DISTRIBUTION.md §2 no longer calls the source repo private: GitHub reports it public, and nothing in the release path depends on it being private. Whether to make it private again is the owner's call, not a docs fix.
