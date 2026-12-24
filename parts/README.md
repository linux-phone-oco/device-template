# parts - the phone's own osfact parts

One file is one part: what one piece of an image needs, listed once; its name is its path here without `.toml`
(linux-phone-oco/lab-tools `osfact/docs/design.md`). device.toml `[[composition]]` says which the image takes and the
run that proved each. `lab/` holds only this lab's values (the lab machine's way in, the health check's `health.env` and
own checks). A part that is the same on two phones lives in lab-tools `parts/` (`health/suite`, `health/awake`,
`console/readable`, ...) and is named, never copied; check a tree with `osfact check`.
