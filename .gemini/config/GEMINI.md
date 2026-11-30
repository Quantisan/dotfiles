# Antigravity Attribution

This tool is configured to attribute commits it creates using an RFC-822 Git trailer:

- **Git commits:** Append a blank line and trailer at the end of every commit message:
  `Assisted-by: Antigravity`
- **Pull requests:** Do not append `Generated with ...` or other marketing/attribution footers to PR bodies.

Apply this by default (including when using commit or PR skills) unless the user or repository explicitly asks otherwise. Never use `Co-Authored-By:` or `Signed-off-by:` for AI attribution.
