# hivemind

A collection of NixOS flakes for my Linux systems.

- `borealis`: Tailscale, Docker, and other services

Deploying configs remotely:

```sh
rsync -a --delete ./ renan@borealis:hivemind/ \
  && ssh -t renan@borealis switch-flake
```

--- 

*required half-life freehoun yaoi*

![](.github/hl1.jpg)
![](.github/hl2.jpg)
