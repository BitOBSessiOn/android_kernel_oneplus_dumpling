# AGENTS.md

Instructions for AI coding agents working on this repository. Humans: see
`README.md` and `CREDITS.md`.

## What this repository is

A Linux 4.14 kernel tree for the OnePlus 5/5T (`dumpling`) carrying the
Kali NetHunter patch sets, made to boot on LineageOS 24 (Android 17) and to be
packaged with AnyKernel3. The binaries are published as GitHub/Gitea releases;
the source is the branch.

## Branches

| Branch | Rule |
|---|---|
| `main` | Pristine copy of `OnePlus-5-T/4.14-kernel-oneplus-msm8998` at `3719013ea210`. **Never commit here**, never rebase it. It exists to make `git diff main..nethunter` readable and to ease rebasing onto newer bases. |
| `nethunter` | Default branch. Integration of the NetHunter patch sets plus device config. All work happens here. |

Tags identify published binaries as `nethunter-<kernel version>-<YYYYMMDD>`
(for example `nethunter-4.14.355-20261206`). Do not invent other schemes.

## Build

```sh
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
export CLANG_TRIPLE=aarch64-linux-gnu-
make O=out msm8998_oneplus_nh_defconfig
make O=out -j"$(nproc)" Image.gz-dtb
```

Toolchain: Android clang `r458507` (15.0.1) with the matching
`aarch64-linux-android-` binutils. Build output (`out/`) is git-ignored — never
commit objects, `Image.gz-dtb`, `.ko` files or `Module.symvers`.

## Lint every patch before committing

```sh
scripts/checkpatch.pl --no-tree --strict -f <file>      # files
scripts/checkpatch.pl --no-tree - < patch.diff          # diffs
```

Warnings that already exist in the base tree are not your problem; new ones are.

## Commit conventions

- Subject: `<subsystem>: <imperative summary>` (kernel style, under 72 chars).
- Body: why the change is needed, what was verified, and where the code came
  from. Wrap at 72 columns.
- Trailers, in this order: `Ported from:`, `Link:`, `Co-developed-by:`,
  `Assisted-by:`, `Signed-off-by:`.

## Attribution rules (binding)

This tree is GPL-2.0 and full of third-party patches. Getting attribution
wrong is the one mistake this repository does not tolerate.

1. **Preserve original authorship.** When a commit carries a patch set, use
   `git commit --author="Original Author <email>"`. The patch header
   (`From:`/`Subject:`) is the source of truth. If the patch has no recorded
   author, say so in the body and name the exact patch file.
2. **Never claim third-party work.** If you cannot establish authorship, the
   commit body must state where the code came from, and `CREDITS.md` must list
   the affected files.
3. **`Signed-off-by` is human-only.** An AI agent must not add a
   `Signed-off-by` tag: only a human can certify the Developer Certificate of
   Origin (see `Documentation/process/coding-assistants.rst`). The human
   submitter reviews the change, checks licensing and signs off.
4. **Disclose tool use.** Per
   `Documentation/process/generated-content.rst`, when a meaningful amount of
   the content was produced by a tool, describe in the changelog which tool was
   used, which portions it affected and how the result was tested. An
   `Assisted-by:` trailer is welcome as a machine-readable marker; it is not a
   substitute for the explanation.
5. **Update `CREDITS.md`** whenever you add a file that originates elsewhere.

## Do not touch

- `COPYING`, and the copyright headers of any file.
- `main`.
- Anything under `out/`.
- Release assets: binaries are uploaded to releases, never committed.

## Definition of done

- The tree builds with the toolchain above and adds no new warnings.
- `checkpatch.pl` reports no new problems.
- The commit message states the origin of the code and what was verified on
  device (boot, monitor mode, USB gadgets — say explicitly what you could not
  test).
- `CREDITS.md` reflects any new external material.
