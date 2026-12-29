# qemu-sparc64

`qemu-system-sparc64` for Linux x86_64 with two fixes that QEMU does not have yet. Without them a sun4u guest (OpenBSD, NetBSD) loses interrupts under load and freezes.

- [softint-race.patch](patches/softint-race.patch): the timers and the CPU change `softint` from two threads without a common lock. A lost timer interrupt stops the clock of the guest for good.
- [sabre-irq-clobber.patch](patches/sabre-irq-clobber.patch), by [anyvm-org/openbsd-builder](https://github.com/anyvm-org/openbsd-builder): a request of a PCI device overwrites a waiting one of the disk. Both devices lose their interrupts.

The [releases](https://github.com/dmezhnov/qemu-sparc64/releases) hold the program, built on Ubuntu 24.04, and the sources of its QEMU. The archive has the layout of the one AnyVM downloads for its sparc64 guests.

## Building

```sh
docker run --rm -v "$PWD:/w" -w /w ubuntu:24.04 ./build.sh out
```

## Releasing

```sh
gh workflow run release.yml -f tag=v10.2.3-1
```

## Licence

QEMU and the patches are under the GPL, version 2. `build.sh` derives from a script of anyvm-org under the [MIT License](LICENSE-build.sh.txt).
