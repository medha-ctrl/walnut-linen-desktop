PIXEL SUCCULENT — Walnut & Linen
================================

A local KDE Plasma desktop plasmoid. Both the art and the source
are included in the package; no external service, network calls,
shell commands, or third-party Python dependency is used.

Install only the package matching your Plasma major version:
   plasmashell --version
   kpackagetool6 --type Plasma/Applet --install Pixel_Succulent_Plasma6.plasmoid
or
   kpackagetool5 --type Plasma/Applet --install Pixel_Succulent_Plasma5.plasmoid

Alternatively use Add Widgets > Get New Widgets > Install From Local File.
Search for Pixel Succulent in Add Widgets, drag it onto the desktop, and
use desktop edit mode to resize/move it. The widget has a transparent
background, automatically preserves its artwork ratio, and uses nearest-
neighbour scaling. Approximate initial size: 224 x 287 logical pixels.

Data:
  The existing KDE KSysGuard sensors cpu/all/usage and
  memory/physical/usedPercent provide current CPU and physical RAM
  usage. The readouts are rounded percentages (0-100).
  -- means a sensor is not yet available. A gray dot indicates at least
  one sensor is unavailable; no zero value is fabricated.
  State is based on the higher of the two available percentages,
  exponentially smoothed every 2 seconds (alpha=0.45); thresholds are
  60, 80 and 90%. A 5-point hysteresis is used when recovering.
  Healthy <60%; Thirsty >=60; Wilting >=80; Stressed >=90.
  These visual states indicate utilization, not actual hardware damage.

Debian dependencies if the sensors are missing:
  Plasma 6: qml6-module-org-kde-ksysguard
  Plasma 5 (5.27): qml-module-org-kde-ksysguard
  The existing Plasma system monitor should normally provide them.

Uninstall the matching version:
  kpackagetool6 --type Plasma/Applet --remove org.medha.pixelsucculent
  kpackagetool5 --type Plasma/Applet --remove org.medha.pixelsucculent

Validation: the package layout, metadata, artwork and JavaScript
pressure-state transitions have been checked. Running the QML inside
an actual Plasma desktop session is not available in the build
environment; installation and live sensor behavior must be checked
on the target device.
