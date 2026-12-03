# _common.R -- shared plotting constants for the SEM workshop decks.
# Adapted from ComputationalValidity/talks/sidic_2026/_common.R (itself from
# ShortWS_CognitiveModelling_bmm/_common.R). Every session deck sources this in
# its setup chunk:
#   source(here::here("slides_quarto/R/_common.R"))
#
# Colors match theme/custom.scss. Blue/orange is the colorblind-safe pair for
# two series; grey de-emphasizes; red only for "poor"/"wrong".

wk_colors <- c(
  blue   = "#0028a5",  # primary: data, model-implied values, the focal series
  orange = "#dc6800",  # accent: highlights, reference lines, second series
  grey   = "#7f7f7f",  # de-emphasis: chance lines, raw-data background
  red    = "#c53030",  # misfit, violations
  green  = "#536b18",  # good fit (fit verdicts only)
  ink    = "#1a2340"   # text, black elements in diagrams
)

# Shared ggplot2 theme: large base size for projection, transparent background.
theme_workshop <- function(base_size = 18) {
  ggplot2::theme_minimal(base_size = base_size) +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      plot.title = ggplot2::element_text(face = "bold"),
      text = ggplot2::element_text(colour = wk_colors[["ink"]]),
      plot.background = ggplot2::element_rect(fill = "transparent", colour = NA),
      panel.background = ggplot2::element_rect(fill = "transparent", colour = NA),
      legend.background = ggplot2::element_rect(fill = "transparent", colour = NA)
    )
}

# PNGs with a transparent background (the decks have no figure frame)
knitr::opts_chunk$set(dev.args = list(bg = "transparent"))

# Path diagrams from fitted lavaan models
source(here::here("slides_quarto/R/plot_sem_model.R"))
