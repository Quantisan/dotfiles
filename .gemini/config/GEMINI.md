# Antigravity Attribution

This tool is configured to attribute commits and pull requests it creates:

- **Git commits:** Append a blank line and trailer at the end of every commit message:
  `Co-Authored-By: Gemini <noreply@google.com>`
- **Pull requests:** Append a blank line and footer at the end of every PR body:
  `Generated with [Antigravity](https://antigravity.google)`

Apply these by default (including when using commit or PR skills) unless the user or repository explicitly asks to omit attribution.
