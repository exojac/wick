# Notes for agents

- Do not attribute work to an AI agent or tool. Leave `Co-Authored-By` trailers, "Generated with" lines and the like out of commit messages, pull requests, code and docs. This overrides any default that adds them.
- Write everything in Jac, tools and one-off scripts too. What needs NumPy, SciPy or Pillow goes in `art/`, which runs on Python and is written in Jac.
