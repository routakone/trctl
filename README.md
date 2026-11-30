# trctl
[![AUR version](https://img.shields.io/aur/version/trctl)](https://aur.archlinux.org/packages/trctl/)
[![Crate](https://img.shields.io/crates/v/trctl.svg)](https://crates.io/crates/trctl)

<p align="center">
<img src="res/notification.png">
</p>

A transmission daemon torrent client

* Fast way to command common torrent actions such as querying/filtering, adding,
  starting, stopping, erasing and removing (with data).

* Fast way to work with torrents in batches.

* Makes it possible to directly send torrents to the transmission daemon from
  your web browser (desktop files included). A torrent file is removed once the
  daemon has the torrent.

* The torrents are added in a stopped state if the disk space would not be
  enough to hold all the downloading torrents when they are finished (taking
  account the chosen files).

* Download directory is prefixed with the torrent hash to avoid name collisions.

* A completion script for transmission daemon is included that moves the files
  from the download directory. Compared to transmission's default behavior it
  does not stop the torrent, avoids overwriting files with the same name, avoids
  filling the destination disk space and uses nicer IO.

## Installing

- Copy aur/PKGBUILD to project root, modify it as need and run `makepkg`

## Setup

- Configuration file is created in `~/.config/trctl` for the cli and in
  `/etc/trctl/completed.toml` for the torrent completion script.
- Configure transmission to use the provided completion script `/usr/lib/trctl/completed.sh`
- Transmission daemon and the client used should use the `torrent` group created.
  `/etc/trctl/completed.toml` can hold the rpc password and is readable only
  through that group.
- List the directories the completion script moves the torrents to in
  `/etc/trctl/completed.conf`. The next one is tried when one is too full. The
  user to mail when a torrent completes is set there too.
- Create the directories the move expects under the `base_dir` of the
  configuration (`/var/cache/torrents` by default), writable by the `torrent`
  group:
    - `locks` for the lock files
    - `torrents` for the torrent files of the moved torrents, unless `copydir`
      names another directory for them

  Give them the setgid bit (`install -d -m 2770 -g torrent <dir>`) unless
  `torrent` is the primary group of everyone who moves torrents: a lock file
  belongs to the group of the one who made it, and the others have to open it
  too.

## Developing

Generate completion file with:
```
trctl gen-completions zsh > _trctl
```

## Similar projects

* [Stig](https://github.com/rndusr/stig) provides both a text user interface and
  a command line interface. Is much more featureful than mine :D. Maybe it's not
  as fast to start as a python client however 😤. Haven't tried it.

* [Tremc](https://github.com/tremc/tremc) is a resourceful curses client. It does not
  provide a command line interface however. I use it when I need to do see more
  information about the torrent or apply some more esoteric actions.

## Attributes

* [Bit torrent icons created by Rahat - Flaticon](https://www.flaticon.com/free-icons/bit-torrent)
