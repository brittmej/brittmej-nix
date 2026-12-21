{ ... }:

# Celluloid video player (installed in system/desktop.nix, the default for
# videos). mpv decodes in software unless asked; auto-safe uses the 4060 Ti
# (NVDEC) when it can and falls back to the CPU otherwise.
{
  dconf.settings."io/github/celluloid-player/celluloid" = {
    mpv-options = "--hwdec=auto-safe";
  };
}
