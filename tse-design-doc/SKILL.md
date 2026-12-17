---
name: tse-design-doc
description: Deprecated, renamed to tse-doc. Only for when the user types /tse-design-doc; everything else goes straight to tse-doc.
---

# tse-design-doc (deprecated)

This skill was renamed to **`tse-doc`**, which writes design docs and handoffs in the same fixed look. Nothing here is maintained.

When it is invoked:

1. Tell the user in one line: "`/tse-design-doc` is deprecated; use `/tse-doc design` from now on."
2. Invoke the `tse-doc` skill with `design` followed by the same arguments, and follow it. If `tse-doc` isn't installed, say to pull `tse-skills` and run the README install loop.

This folder will be removed in a later release.
