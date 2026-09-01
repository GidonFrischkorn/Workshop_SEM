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
#' @param edge_label_size Size of edge labels. Default 0.95
#' @param stagger_labels Cycle edge labels through positions 0.35/0.6/0.8
#'   along their edges so neighboring labels never collide. Default TRUE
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
                           edge_label_size = 0.95,
                           node_man = 8,
                           node_lat = 11,
                           stagger_labels = TRUE,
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

  # Extra top margin for title (factor-covariance arcs need headroom too)
  top_mar <- if (!is.null(title)) 11 else 9

  args <- list(fit,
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
    edge.label.bg = "white",
    edge.width  = 1.2,
    curve       = 1.1,
    curvePivot  = FALSE,
    fade        = FALSE,
    color       = list(lat = pal$lat, man = pal$man),
    border.color = pal$border,
    border.width = 1.5,
    edge.color  = pal$edge,
    nCharNodes  = 0,
    mar         = c(5, 5, top_mar, 5),
    ...
  )

  # Build the qgraph object without plotting, then adjust label positions
  # and covariance connect points on the object and plot it. (semPaths
  # computes edgeConnectPoints internally, so they can only be changed on
  # the returned object, not via arguments.)
  g <- do.call(semPlot::semPaths, c(args, list(DoNotPlot = TRUE)))

  if (isTRUE(stagger_labels)) {
    g <- tryCatch(stagger_sem_edges(g), error = function(e) g)
  }

  plot(g)

  if (!is.null(title)) {
    title(title, cex.main = 1.1, col.main = pal$title_col, line = 2.5)
  }

  invisible(fit)
}

#' Stagger edge labels and covariance connect points on a qgraph object
#'
#' Internal helper for plot_sem_model(). Two adjustments:
#' 1. Edge labels cycle through positions 0.35/0.6/0.8 along their edge so
#'    neighboring labels (e.g. loadings of one factor) sit at different
#'    heights; latent-covariance labels sit at the midpoint (0.5).
#' 2. Latent-covariance arcs attach to each latent circle at 30-degree
#'    increments from the top (qgraph convention: 0 = top, positive =
#'    clockwise), toward the side of the partner and ordered by distance,
#'    instead of all arriving at the same point.
#'
#' @param g A qgraph object from semPaths(..., DoNotPlot = TRUE)
#' @return The modified qgraph object
stagger_sem_edges <- function(g) {
  from <- g$Edgelist$from
  to <- g$Edgelist$to
  bid <- g$Edgelist$bidirectional
  shape <- g$graphAttributes$Nodes$shape
  xy <- g$layout
  n <- length(from)

  lat <- which(shape == "circle")
  cov_e <- which(bid == 1 & from %in% lat & to %in% lat & from != to)

  pos <- rep(c(0.35, 0.6, 0.8), length.out = n)
  pos[cov_e] <- 0.5
  # latent-to-latent loadings (e.g. hierarchical g-factor): keep the label
  # mid-edge, clear of the residual-variance label drawn at the lower node
  resid_e <- g$graphAttributes$Edges$residEdge
  if (is.null(resid_e)) resid_e <- rep(FALSE, n)
  lat_load <- which(bid == 0 & !resid_e &
                      from %in% lat & to %in% lat & from != to)
  pos[lat_load] <- 0.45
  g$graphAttributes$Edges$edge.label.position <- pos

  ecp <- g$graphAttributes$Edges$edgeConnectPoints
  if (length(cov_e)) {
    # One angular magnitude per covariance PAIR, applied mirrored at both
    # endpoints (same offset from the top of each circle, toward the
    # partner). Magnitude = 30 degrees x rank, where the rank at a node
    # orders that node's same-side covariances by span, farthest first --
    # so the longest arc attaches closest to the top and arcs never cross.
    pair_id <- paste(pmin(from[cov_e], to[cov_e]),
                     pmax(from[cov_e], to[cov_e]))
    pairs <- unique(pair_id)
    span <- vapply(pairs, function(p) {
      e <- cov_e[match(p, pair_id)]
      abs(xy[from[e], 1] - xy[to[e], 1])
    }, 0)
    mag <- setNames(rep(1L, length(pairs)), pairs)
    for (nd in lat) {
      for (sd in c(-1, 1)) {
        es <- cov_e[(from[cov_e] == nd &
                       sign(xy[to[cov_e], 1] - xy[nd, 1]) == sd) |
                      (to[cov_e] == nd &
                         sign(xy[from[cov_e], 1] - xy[nd, 1]) == sd)]
        if (!length(es)) next
        partner <- ifelse(from[es] == nd, to[es], from[es])
        ps <- unique(pair_id[match(es, cov_e)][
          order(abs(xy[partner, 1] - xy[nd, 1]), decreasing = TRUE)])
        mag[ps] <- pmax(mag[ps], seq_along(ps))
      }
    }
    # resolve remaining same-node, same-side, same-magnitude collisions by
    # pushing the shorter arc further from the top
    for (i in 1:10) {
      bumped <- FALSE
      for (nd in lat) {
        for (sd in c(-1, 1)) {
          es <- cov_e[(from[cov_e] == nd &
                         sign(xy[to[cov_e], 1] - xy[nd, 1]) == sd) |
                        (to[cov_e] == nd &
                           sign(xy[from[cov_e], 1] - xy[nd, 1]) == sd)]
          ps <- unique(pair_id[match(es, cov_e)])
          if (length(ps) < 2) next
          for (m in unique(mag[ps])) {
            clash <- ps[mag[ps] == m]
            if (length(clash) > 1) {
              clash <- clash[order(span[clash])]
              mag[clash[-length(clash)]] <-
                mag[clash[-length(clash)]] + 1L
              bumped <- TRUE
            }
          }
        }
      }
      if (!bumped) break
    }
    for (e in cov_e) {
      a <- mag[[pair_id[match(e, cov_e)]]] * pi / 6
      ecp[e, 1] <- sign(xy[to[e], 1] - xy[from[e], 1]) * a
      ecp[e, 2] <- sign(xy[from[e], 1] - xy[to[e], 1]) * a
    }
  }
  g$graphAttributes$Edges$edgeConnectPoints <- ecp

  # Residual stubs (drawn at Nodes$loopRotation, 0 = top, clockwise): if a
  # latent's stub points along an incident edge or an assigned covariance
  # connect point, rotate it to the first sufficiently free diagonal.
  ang_dist <- function(a, b) {
    d <- abs(a - b) %% (2 * pi)
    pmin(d, 2 * pi - d)
  }
  loop_rot <- g$graphAttributes$Nodes$loopRotation
  for (nd in lat) {
    partners <- unique(c(to[from == nd & to != nd],
                         from[to == nd & from != nd]))
    occupied <- numeric(0)
    if (length(partners)) {
      occupied <- atan2(xy[partners, 1] - xy[nd, 1],
                        xy[partners, 2] - xy[nd, 2]) %% (2 * pi)
    }
    occupied <- c(occupied,
                  ecp[cov_e[from[cov_e] == nd], 1],
                  ecp[cov_e[to[cov_e] == nd], 2]) %% (2 * pi)
    if (!length(occupied)) next
    cur <- loop_rot[nd] %% (2 * pi)
    if (min(ang_dist(cur, occupied)) >= pi / 9) next
    cand <- c(pi / 4, 7 * pi / 4, pi / 2, 3 * pi / 2,
              3 * pi / 4, 5 * pi / 4, 0, pi)
    free <- vapply(cand, function(a) min(ang_dist(a, occupied)), 0)
    ok <- which(free >= pi / 4)
    loop_rot[nd] <- if (length(ok)) cand[ok[1]] else cand[which.max(free)]
  }
  g$graphAttributes$Nodes$loopRotation <- loop_rot

  g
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
