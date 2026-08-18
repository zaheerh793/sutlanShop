# This dev sandbox has no system libvips and no root/apt access to install one,
# which made every ActiveStorage image variant (product thumbnails, etc.) 500.
# Installed a self-contained copy via micromamba (no root needed) into the
# user's home directory, and preload it here by absolute path — ruby-vips's
# later `ffi_lib(['vips.so.42', 'libvips.so.42'])` by-name lookup then finds it
# already resident in the process (the dynamic linker reuses an already-loaded
# library matching the same soname, regardless of search path), without
# needing LD_LIBRARY_PATH set at process start (setting it via ENV/dotenv
# *after* the process has already booted does not affect dlopen resolution).
#
# Harmless no-op anywhere a real system libvips is already installed —
# production already has one via the Dockerfile, so this file does nothing there.
vips_path = "/home/noor/.local/micromamba/root/envs/vipsenv/lib/libvips.so.42"
if File.exist?(vips_path)
  require "fiddle"
  Fiddle.dlopen(vips_path)
end
