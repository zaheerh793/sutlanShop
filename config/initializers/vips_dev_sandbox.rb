# This dev sandbox has no system libvips and no root/apt access to install one,
# which made every ActiveStorage image variant (product thumbnails, etc.) 500.
# Installed a self-contained copy via micromamba (no root needed) into the
# user's home directory. `bin/rails` sets LD_LIBRARY_PATH to that env's lib
# dir *before* this process starts (see the comment there for why it has to
# happen that early), which is what actually lets both libvips.so.42 and its
# own dependencies (notably libhwy, which needs a newer libgcc_s than this
# machine's system one — the conda env bundles a compatible one) resolve
# correctly. The explicit preload below is just a belt-and-suspenders backup
# for anything invoking Ruby without going through bin/rails.
#
# Never allowed to crash boot: this is a local dev nicety, not a real
# dependency — worst case without it is broken image thumbnails (the original,
# tolerable state), not an app that won't start.
vips_path = "/home/noor/.local/micromamba/root/envs/vipsenv/lib/libvips.so.42"
if File.exist?(vips_path)
  begin
    require "fiddle"
    Fiddle.dlopen(vips_path)
  rescue Fiddle::DLError => e
    Rails.logger.warn("[vips_dev_sandbox] Could not preload #{vips_path}: #{e.message}")
  end
end
