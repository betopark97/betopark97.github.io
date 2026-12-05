---
title: Setup
description: "Homebrew installation and verification on a new Mac."
---
## Install

The installer asks follow-up questions; they are self-explanatory.

```shell
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

## Verify

```shell
brew --version
brew doctor        # warns about anything misconfigured
```

## References

Everything else is in the official documentation: <https://docs.brew.sh/>

***

[Last modified: 2026-12-04]{.note-modified}
