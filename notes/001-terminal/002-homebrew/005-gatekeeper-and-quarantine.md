# Gatekeeper and Quarantine

## The Symptom

A cask that worked yesterday stops working right after `brew upgrade`:

* a desktop app shows *"cannot be opened because Apple cannot check it"* (or *"not approved"*)
* a command-line tool run from a shell is killed with **exit 137** and prints nothing, because there is no window to show the prompt in. In one observed case the binary was also gone from its Caskroom folder afterwards.

Many casks hitting it at once means many casks were just reinstalled, not that something on the Mac changed.

## What Is Going On

**Quarantine** is an extended attribute, `com.apple.quarantine`, that macOS puts on anything downloaded. It does nothing by itself; it tells **Gatekeeper** to check the file the first time it is launched.

**Gatekeeper** checks two things: that the code is signed by an identified developer (a *Developer ID*), and that it is **notarized**, meaning Apple has scanned that exact build and issued a ticket for it.

Homebrew sets the quarantine attribute on every cask it downloads, on every install and every upgrade, because each version lands in a new Caskroom folder ([Concepts](001-concepts.md)). Formulae are not flagged: of 563 formula executables checked, none carried it.

So the attribute is on almost every cask, and it only matters when the check fails:

::: {.table-responsive}

| Gatekeeper verdict                         | What happens                                   | What I do                                        |
| ------------------------------------------ | ---------------------------------------------- | ------------------------------------------------ |
| `accepted source=Notarized Developer ID`   | Runs; the check passes silently                | Nothing                                          |
| `rejected source=Unnotarized Developer ID` | Blocked: dialog for an app, exit 137 for a CLI | Clear the attribute, after reading the signature |
| `rejected` with no valid signature         | Blocked                                        | Leave it blocked                                 |

:::

## Check Before Launching

Gatekeeper's verdict can be read without running the file:

::: {.term}

```{#cb1 .shell .number-lines}
# a .app bundle
spctl -a -vv /Applications/<App>.app

# a bare command-line binary — the plain form says "does not seem to be an app"
spctl -a -vv -t open --context context:primary-signature "$(readlink -f "$(which <command>)")"

# who signed it, and whether the signature is intact
codesign -dv --verbose=2 <file> 2>&1 | grep -E 'Authority|TeamIdentifier'
codesign --verify -vv <file>
```

:::

::: {.term}

```{#cb2 .shell .number-lines}
xattr <file>                    # lists com.apple.quarantine if flagged
```

:::

## Unblock

Clear the attribute on the cask's whole Caskroom folder:

::: {.term}

```{#cb3 .shell .number-lines}
xattr -dr com.apple.quarantine /opt/homebrew/Caskroom/<cask>/
```

:::

It lasts until the next upgrade of that cask, which arrives flagged again. Anything that upgrades casks automatically should re-run the check and the unblock after each upgrade, gated on the verdict table above.

### Allowed / Not Allowed

::: {.table-responsive}

| Allowed                                                                                                                         | Not Allowed                                                                                                                        |
| ------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| Clearing the attribute on an `Unnotarized Developer ID` file whose `codesign --verify` passes and whose Team ID is the vendor's | Clearing it on an unsigned file, or one whose signature fails to verify --- that is exactly the download Gatekeeper exists to stop |
| Clearing it on one cask's Caskroom folder                                                                                       | `xattr -dr com.apple.quarantine /opt/homebrew/Caskroom/` or `/Applications/` wholesale                                             |
| Approving an app once via *System Settings → Privacy & Security → Open Anyway*                                                  | Disabling Gatekeeper system-wide (`spctl --master-disable`)                                                                        |

:::

Clearing the attribute skips Apple's notarization check for that build. The Developer ID signature is what is left vouching for it, so read it every time.

---

[Last modified: 2026-12-04]{.note-modified}
