# Builds the hex sticker: man/figures/logo.png, used by the R help index and
# the README. Run from the repository root on a machine with R and hexSticker.
library(hexSticker)

sticker(
  subplot = "man/figures/logo.svg",
  package = "hcesfort",
  p_size = 22,
  p_color = "#0f766e",
  p_family = "sans",
  s_x = 1,
  s_y = 1.1,
  s_width = 0.62,
  h_fill = "#ffffff",
  h_color = "#0f766e",
  filename = "man/figures/logo.png",
  dpi = 300
)
