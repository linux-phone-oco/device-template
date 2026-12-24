# kernel - what this phone's kernel is made of

`topics.toml`: the lists of topic branches of linux-phone-oco/linux the kernel is assembled from by `rhizoid assemble`,
`[lists.proven]` and one list for each candidate. `*.config`: the config fragments over arm64 defconfig; `phone.config`
is the base every build merges (`parts/core.toml` and device.toml `[layer.kernel] config` name it). A kernel change is a
topic branch of the kernel fork, never a patch file here.
