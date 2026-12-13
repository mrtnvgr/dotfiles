{ basePkgs, ... }:
# yabridge 5.1.1 lets Wine hand JUCE popup menus (created as `WS_POPUP |
# WS_SYSMENU` windows) to the window manager, which makes dropdowns in
# plugins like Superior Drummer 3 close instantly or stall XWayland input
# handling. This patch strips `WS_SYSMENU` from those popups so Wine maps
# them as override-redirect windows.
# https://github.com/robbert-vdh/yabridge/issues/521
#
# Re-check this when yabridge is updated upstream. The workaround can be
# disabled at runtime with `YABRIDGE_NO_POPUP_FIX=1`, and
# `YABRIDGE_DEBUG_LEVEL=2+editor` logs every window whose style is changed.
basePkgs.yabridge.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./yabridge-popup-menu-fix.patch ];

  # yabridge is tracked in nixpkgs and updated through flake.lock. Its
  # inherited update script points at the nixpkgs source tree, which
  # nix-update rejects when run against this flake. Disable it so CI does not
  # try to update the package from the wrong repository.
  passthru = (old.passthru or { }) // {
    updateScript = null;
  };
})
