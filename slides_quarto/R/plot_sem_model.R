#' Plot a fitted lavaan model as a path diagram
#'
#' Wrapper around semPlot::semPaths() with consistent styling for
#' the SEM workshop slides. Use this to visualize fitted model results.
#'
#' @param fit A fitted lavaan object (from cfa(), sem(), bsem(), bcfa())
#' @param what_labels What to display on edges: "std" (standardized),
#'   "est" (unstandardized), "name" (parameter names), "no" (none)
#' @param layout Layout algorithm: "tree2" (default, top-down),
#'   "circle", "spring", "tree"
#' @param residuals Show residual variances? Default TRUE
#' @param title Optional title above the diagram
#' @param palette Color palette: "uzh" (default) or "bw"
#' @param edge_label_size Size of edge labels. Default 0.9
#' @param node_man Size of manifest variable nodes. Default 7
#' @param node_lat Size of latent variable nodes. Default 10
#' @param ... Additional arguments passed to semPaths()
#'
#' @examples
#' library(lavaan)
#' model <- "visual =~ x1 + x2 + x3"
#' fit <- cfa(model, data = HolzingerSwineford1939)
#' plot_sem_model(fit, what_labels = "std")
plot_sem_model <- function(fit,
                           what_labels = "std",
                           layout = "tree2",
                           residuals = TRUE,
                           title = NULL,
                           palette = "bollen",
                           edge_label_size = 0.9,
                           node_man = 7,
                           node_lat = 10,
                           ...) {

  if (!requireNamespace("semPlot", quietly = TRUE)) {
    stop("Package 'semPlot' is required. Install with: install.packages('semPlot')")
  }

  # Color palettes
  palettes <- list(
    bollen = list(
      lat = "#ffffff", man = "#ffffff",
      border = "#000000", edge = "#000000",
      title_col = "#000000"
    ),
    uzh = list(
      lat = "#d4e1f5", man = "#f5f5f5",
      border = "#0028a5", edge = "#444444",
      title_col = "#0028a5"
    ),
    bw = list(
      lat = "#e8e8e8", man = "#ffffff",
      border = "#333333", edge = "#333333",
      title_col = "#333333"
    )
  )
  pal <- palettes[[palette]]
  if (is.null(pal)) pal <- palettes[["bollen"]]

  # Extra top margin for title
  top_mar <- if (!is.null(title)) 6 else 2

  semPlot::semPaths(fit,
    whatLabels  = what_labels,
    layout      = layout,
    sizeMan     = node_man,
    sizeLat     = node_lat,
    sizeInt     = 3,
    style       = "lisrel",
    residuals   = residuals,
    intercepts  = FALSE,
    thresholds  = FALSE,
    edge.label.cex = edge_label_size,
    edge.width  = 1.2,
    curve       = 2.5,
    curvePivot  = TRUE,
    fade        = FALSE,
    color       = list(lat = pal$lat, man = pal$man),
    border.color = pal$border,
    border.width = 1.5,
    edge.color  = pal$edge,
    nCharNodes  = 0,
    mar         = c(2, 8, top_mar, 8),
    ...
  )

  if (!is.null(title)) {
    title(title, cex.main = 1.1, col.main = pal$title_col, line = 2.5)
  }

  invisible(fit)
}

#' Plot a model from a lavaan syntax file
#'
#' Reads model syntax from a file, fits it to data (or simulates data
#' if the model has fixed parameters), then plots the path diagram.
#'
#' @param model_file Path to a .txt file with lavaan model syntax
#' @param data Optional data frame. If NULL and model has fixed
#'   parameters, data is simulated.
#' @param n_sim Sample size for simulation. Default 500.
#' @param ... Additional arguments passed to plot_sem_model()
#'
#' @examples
#' plot_sem_from_file("models/HS_model.txt",
#'                    data = lavaan::HolzingerSwineford1939)
plot_sem_from_file <- function(model_file,
                               data = NULL,
                               n_sim = 500,
                               ...) {

  model_syntax <- paste(readLines(model_file), collapse = "\n")

  if (is.null(data)) {
    data <- tryCatch(
      lavaan::simulateData(model_syntax, sample.nobs = n_sim),
      error = function(e) {
        stop("Cannot simulate data from model. Provide a data argument.",
             call. = FALSE)
      }
    )
  }

  fit <- tryCatch(
    lavaan::sem(model_syntax, data = data),
    error = function(e) lavaan::cfa(model_syntax, data = data)
  )

  plot_sem_model(fit, ...)
}
