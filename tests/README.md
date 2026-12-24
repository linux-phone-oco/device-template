# tests - checks of this lab, by where they run

`ci/` in CI on every PR; `host/` on the lab machine; `health/` on the phone, this phone's own health checks; `fixtures/`
captured phone text the checks are held to. The reports the phone writes are kept on the lab machine
(`~/.local/state/devlab/CODENAME/reports/`), never here.

A check of a proven image needs what device.toml has no key for: the kernel topics of the one part the image adds, and
the plan of its runs. google-walleye-lab says them in `host/proven-images.toml` (the plans under `research/`), until the
manifest takes those keys.
