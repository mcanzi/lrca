slide_repo <- "lrca"
slide_palette <- list(
  mist = "#e6f1f2",
  strong = "#f1f6f6",
  moss = "#749395",
  muted = "#89a4ab",
  vine = "#2c3e3f",
  pandan = "#81c6d6",
  kingfisher = "#d16853",
  hornbill = "#e0b84f",
  orchid = "#9677ca",
  floor_col = "#051415",
  dim_col = "#112122"
)
slide_variables <- c(mist = "mist", strong = "strong", moss = "moss", muted = "muted", vine = "vine", pandan = "series-1", kingfisher = "series-2", hornbill = "series-3", orchid = "series-4", floor_col = "floor", dim_col = "raised")
slide_width <- 1050
slide_text_size <- 26
slide_small_size <- 22
slide_fine_size <- 18
if (!l10n_info()[["UTF-8"]]) invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))

list2env(slide_palette, envir = environment())

knitr::opts_chunk$set(
  comment = "",
  collapse = FALSE,
  class.output = "r-output",
  class.message = "r-output r-message",
  class.warning = "r-output r-message"
)

plot_font <- ""
heading_font <- ""
if (requireNamespace("systemfonts", quietly = TRUE)) {
  plot_font <- "Fira Sans Slides"
  if (!plot_font %in% systemfonts::registry_fonts()$family) {
    systemfonts::register_font(
      plot_font,
      plain = "fonts/FiraSans-Regular.ttf",
      bold = "fonts/FiraSans-Bold.ttf"
    )
  }
  heading_font <- "Charis Slides"
  if (!heading_font %in% systemfonts::registry_fonts()$family) {
    systemfonts::register_font(heading_font, plain = "fonts/Charis-Regular.ttf")
  }
}

plot_text_size <- 72 * 10 * slide_text_size / slide_width
plot_small_size <- plot_text_size * slide_small_size / slide_text_size
plot_fine_size <- plot_text_size * slide_fine_size / slide_text_size
ggplot2::theme_set(
  ggplot2::theme_minimal(base_size = plot_text_size, base_family = plot_font) +
    ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = "transparent", colour = NA),
      panel.background = ggplot2::element_rect(fill = "transparent", colour = NA),
      panel.grid = ggplot2::element_line(colour = vine),
      panel.grid.minor = ggplot2::element_blank(),
      text = ggplot2::element_text(colour = mist),
      geom = ggplot2::element_geom(ink = mist, paper = floor_col, accent = pandan),
      axis.text = ggplot2::element_text(colour = muted, size = plot_small_size),
      strip.text = ggplot2::element_text(colour = mist, hjust = 0, size = ggplot2::rel(1)),
      legend.title = ggplot2::element_text(size = plot_small_size),
      legend.text = ggplot2::element_text(size = plot_small_size),
      plot.title = ggplot2::element_text(size = ggplot2::rel(1)),
      plot.caption = ggplot2::element_text(size = plot_small_size),
      legend.position = "bottom"
    )
)
for (geom in c("text", "label")) {
  ggplot2::update_geom_defaults(geom, list(family = plot_font, size = plot_text_size / ggplot2::.pt))
}
plot_series <- c(kingfisher, pandan, hornbill, orchid, strong)
options(ggplot2.discrete.colour = plot_series, ggplot2.discrete.fill = plot_series)

svg_line_height <- 1.1
svg_text <- function(x, y, label, class) {
  lines <- strsplit(as.character(label), "\n", fixed = TRUE)
  inner <- mapply(\(x, lines) {
    if (length(lines) < 2) return(htmltools::htmlEscape(paste(lines, collapse = "")))
    dy <- c(-(length(lines) - 1) * svg_line_height / 2, rep(svg_line_height, length(lines) - 1))
    paste(sprintf('<tspan x="%.1f" dy="%.2fem">%s</tspan>', x, dy, htmltools::htmlEscape(lines)), collapse = "")
  }, x, lines)
  sprintf('<text class="%s" x="%.1f" y="%.1f">%s</text>', class, x, y, inner)
}
svg_rect <- function(x, y, width, height, class) {
  sprintf('<rect class="%s" x="%.1f" y="%.1f" width="%.1f" height="%.1f"/>', class, x, y, width, height)
}
svg_line <- function(x1, x2, y1, y2, class) {
  sprintf('<line class="%s" x1="%.1f" x2="%.1f" y1="%.1f" y2="%.1f"/>', class, x1, x2, y1, y2)
}
svg_block <- function(classes, alt, width, height, body, after = character(), id = knitr::opts_current$get("label")) {
  svg <- paste0(sprintf('<svg viewBox="0 0 %g %g" role="img" aria-labelledby="%s-title">', width, height, id),
                sprintf('<title id="%s-title">%s</title>', id, htmltools::htmlEscape(alt)),
                paste(body, collapse = ""), "</svg>")
  paste(c(sprintf("::: {.svg-chart %s}", classes), "```{=html}", svg, "```", "", after, ":::"), collapse = "\n")
}
svg_chart <- function(class, alt, height = attr(body, "height"), body, after = character(),
                      width = attr(body, "width") %||% slide_width) {
  cat(svg_block(paste0(".", class), alt, width, height, body, after), "\n", sep = "")
}

enter <- function(layer, how = c("fade", "pop", "grow", "draw", "move"), step = 1, delay = NULL, duration = NULL,
                  from = NULL, transient = FALSE) {
  how <- match.arg(how)
  if (how == "grow" && !inherits(layer$geom, "GeomBar")) stop("Only bars can grow. Use \"pop\", \"fade\" or \"draw\".")
  if (how == "move" && !inherits(layer$geom, "GeomPoint")) stop("Only points can move.")
  if ((how == "move") != (length(from) > 0)) stop("`from` gives the old position of points that \"move\", such as `aes(x = before)`.")
  if (!all(names(from) %in% c("x", "y"))) stop("`from` takes only `x` and `y`.")
  if (length(step) != 1 || !step %in% 1:12) stop("`step` must be a whole number from 1 to 12.")
  mapping <- layer$mapping
  if (how == "move") {
    names(from) <- paste0(names(from), "end")
    mapping <- utils::modifyList(if (is.null(mapping)) ggplot2::aes() else mapping, from)
  }
  ggplot2::ggproto(NULL, layer, mapping = mapping, draw_geom = function(self, data, layout) {
    if (!length(delay) %in% c(0, 1, nrow(data))) {
      stop(sprintf("`delay` needs one value or %d, one for each row of the layer.", nrow(data)))
    }
    draw <- \(rows) ggplot2::ggproto_parent(layer, self)$draw_geom(rows, layout)
    grobs <- draw(data)
    before <- data
    for (name in names(from)) before[[sub("end", "", name)]] <- data[[name]]
    origins <- if (how == "move") draw(before)
    lapply(seq_along(grobs), \(i) {
      shown <- which(data$PANEL == i)
      entry <- list(how = how, step = step, duration = duration, transient = transient, arrow = !is.null(layer$geom_params$arrow),
                    delay = if (length(delay) > 1) delay[shown] else delay,
                    origin = if (how == "grow") bar_origin(data[shown, ], inherits(layout$coord, "CoordFlip")))
      marker <- \(label) grid::textGrob(paste0("@@", label), 0, 0)
      start <- marker(jsonlite::toJSON(entry, auto_unbox = TRUE, null = "null"))
      if (is.null(origins)) return(grid::grobTree(start, grobs[[i]], marker("end")))
      grid::grobTree(start, grobs[[i]], marker("from"), origins[[i]], marker("end"), marker("end"))
    })
  })
}
enter_by <- function(data, column, layers, first = 2) {
  groups <- unique(data[[column]])
  lapply(seq_along(groups), \(i) layers(data[data[[column]] == groups[i], ], first + i - 1))
}
bar_origin <- function(bars, flipped) {
  below <- ifelse(bars$flipped_aes, bars$xmin, bars$ymin) < 0
  sideways <- xor(bars$flipped_aes, flipped)
  ifelse(sideways, ifelse(below, "right center", "left center"), ifelse(below, "center top", "center bottom"))
}
mark_points <- function(marks) {
  lapply(strsplit(trimws(xml2::xml_attr(marks, "points")), "[ ,]+"), as.numeric)
}
mark_corner <- function(marks) {
  points <- mark_points(marks)
  read <- \(name) as.numeric(xml2::xml_attr(marks, name))
  corner <- \(axis, i) dplyr::coalesce(read(paste0("c", axis)), read(axis), vapply(points, `[`, numeric(1), i))
  cbind(x = corner("x", 1), y = corner("y", 2))
}
mark_delays <- function(shape, delay) {
  unsplit(lapply(split(shape, shape), \(marks) {
    n <- length(marks)
    if (is.null(delay)) return((seq_len(n) - 1) * min(0.13, 1.6 / n))
    if (n %% length(delay) > 0) stop("`delay` needs one value for each mark that is drawn.")
    rep(delay, each = n / length(delay))
  }), shape)
}
share_styles <- function(lines) {
  pattern <- "^(<(?:line|polyline|polygon|circle|rect|path) [^>]*?) style='([^']*)'( ?/>)$"
  style <- ifelse(grepl(pattern, lines, perl = TRUE), sub(pattern, "\\2", lines, perl = TRUE), NA)
  runs <- rle(ifelse(is.na(style), paste("line", seq_along(lines)), style))
  last <- cumsum(runs$lengths)
  first <- last - runs$lengths + 1
  long <- runs$lengths > 2
  inside <- rep(long, runs$lengths)
  lines[inside] <- sub(pattern, "\\1\\3", lines[inside], perl = TRUE)
  lines[first[long]] <- paste0("<g style='", runs$values[long], "'>", lines[first[long]])
  lines[last[long]] <- paste0(lines[last[long]], "</g>")
  lines
}
add_style <- function(nodes, style) {
  before <- dplyr::coalesce(xml2::xml_attr(nodes, "style"), "")
  xml2::xml_attr(nodes[nzchar(style)], "style") <- paste0(before, style)[nzchar(style)]
}
mark_step <- function(group, entry, steps) {
  xml2::xml_attr(group, "data-enter") <- NULL
  until <- if (entry$transient) steps[steps > entry$step][1]
  if (anyNA(until)) stop("A transient layer needs a later step that replaces it.")
  xml2::xml_attr(group, "class") <- paste(c("step", sprintf("step-%d", entry$step), if (entry$step > 1) "fragment custom",
                                            sprintf("until-%d", until)), collapse = " ")
  if (entry$step > 1) xml2::xml_attr(group, "data-fragment-index") <- entry$step - 1
}
refuse_dashes <- function(layer) {
  dashed <- xml2::xml_find_all(layer, ".//*[contains(@style, 'stroke-dasharray')]")
  if (length(dashed)) stop("A dashed line cannot be drawn. Use \"fade\".")
}
animate_marks <- function(group, entry, steps) {
  layer <- xml2::xml_find_all(group, "./g")
  mark_step(group, entry, steps)
  before <- xml2::xml_find_all(layer, "./g[@data-from]")
  origins <- mark_corner(xml2::xml_find_all(before, ".//*[not(self::g)]"))
  xml2::xml_remove(before)
  marks <- xml2::xml_find_all(layer, ".//*[not(self::g or ancestor-or-self::defs)]")
  if (length(marks) == 0) return()
  shape <- xml2::xml_name(marks)
  heads <- entry$arrow & seq_along(marks) %% 2 == 0
  motion <- switch(entry$how,
    pop = ifelse(shape == "text", "fade", "pop"),
    grow = ifelse(grepl("center$", entry$origin), "grow-x", "grow-y"),
    draw = ifelse(shape %in% c("line", "polyline") & !heads, "draw", "fade"),
    rep(entry$how, length(marks))
  )
  if ("draw" %in% motion) refuse_dashes(layer)
  offset <- if (entry$how == "move") round(origins - mark_corner(marks), 1)
  values <- list(
    delay = sprintf("%.2fs", mark_delays(shape, entry$delay)),
    duration = if (!is.null(entry$duration)) sprintf("%.2fs", entry$duration),
    origin = entry$origin,
    dx = if (!is.null(offset)) sprintf("%.1fpx", offset[, "x"]),
    dy = if (!is.null(offset)) sprintf("%.1fpx", offset[, "y"]),
    lag = if (any(heads)) ifelse(heads, sprintf("%.2fs", c(entry$duration, 0.6)[1]), NA)
  )
  values <- Filter(length, values)
  same <- vapply(values, \(value) length(unique(value)) == 1, logical(1))
  written <- Map(\(name, value) ifelse(is.na(value), "", sprintf("--%s:%s;", name, value)), names(values), values)
  add_style(layer, paste(vapply(written[same], `[`, character(1), 1), collapse = ""))
  if (!all(same)) add_style(marks, do.call(paste0, unname(written[!same])))
  moves_together <- all(same) && length(unique(motion)) == 1 && motion[1] %in% c("fade", "move")
  if (moves_together) xml2::xml_attr(layer, "class") <- motion[1]
  else xml2::xml_attr(marks, "class") <- motion
  xml2::xml_attr(marks[motion == "draw"], "pathLength") <- "1"
}
mixed_colours <- function(svg) {
  hexes <- unique(unlist(regmatches(svg, gregexpr("#[0-9A-Fa-f]{6}", svg))))
  levels <- grDevices::col2rgb(hexes)
  from <- grDevices::col2rgb(slide_palette$floor_col)[, 1]
  way <- grDevices::col2rgb(slide_palette$mist)[, 1] - from
  share <- pmin(1, pmax(0, colSums((levels - from) * way) / sum(way^2)))
  for (i in which(apply(abs(levels - from - way %*% t(share)), 2, max) <= 2)) {
    svg <- gsub(hexes[i], sprintf("color-mix(in srgb, var(--mist) %.0f%%, var(--floor))", 100 * share[i]), svg, fixed = TRUE)
  }
  svg
}
png_colours <- function(bytes) {
  number <- function(at) sum(as.integer(bytes[at + 0:3]) * 256^(3:0))
  at <- 9
  data <- raw()
  while (at < length(bytes)) {
    size <- number(at)
    if (rawToChar(bytes[at + 4:7]) == "IDAT") data <- c(data, bytes[at + 7 + seq_len(size)])
    at <- at + size + 12
  }
  wide <- number(17)
  depth <- c(NA, NA, 3, NA, NA, NA, 4)[as.integer(bytes[26]) + 1]
  lines <- matrix(as.integer(memDecompress(data, "gzip")), wide * depth + 1)
  rows <- matrix(0, wide * depth, ncol(lines))
  above <- numeric(wide * depth)
  for (row in seq_len(ncol(lines))) {
    way <- lines[1, row]
    line <- lines[-1, row]
    if (way == 2) line <- (line + above) %% 256
    if (way %in% c(1, 3, 4)) for (k in seq_along(line)) {
      left <- if (k > depth) line[k - depth] else 0
      corner <- if (k > depth) above[k - depth] else 0
      off <- abs(c(above[k] - corner, left - corner, left + above[k] - 2 * corner))
      line[k] <- (line[k] + switch(way, left, NA, (left + above[k]) %/% 2, c(left, above[k], corner)[which.min(off)])) %% 256
    }
    rows[, row] <- above <- line
  }
  unique(matrix(rows, ncol = depth, byrow = TRUE)[, 1:3])
}
themed_raster <- function(tag, id) {
  uri <- regmatches(tag, regexpr("data:image/png;base64,[^'\"]+", tag))
  colours <- png_colours(jsonlite::base64_dec(sub(".*,", "", uri))) / 255
  channels <- function(name) grDevices::col2rgb(slide_palette[[name]])[, 1] / 255
  for (low in c("dim_col", "floor_col")) for (high in c("pandan", "kingfisher", "hornbill", "orchid")) {
    from <- channels(low)
    way <- channels(high) - from
    share <- pmin(1, pmax(0, colours %*% way - sum(from * way)) / sum(way^2))
    if (max(abs(colours - rep(from, each = nrow(colours)) - share %*% t(way))) > 0.05) next
    weights <- sprintf("%.4f", c(way, -sum(from * way)) / sum(way^2))
    area <- paste(regmatches(tag, gregexpr(" (x|y|width|height|transform)=(['\"])[^'\"]*\\2", tag, perl = TRUE))[[1]], collapse = "")
    return(paste0("<filter id='", id, "' x='0' y='0' width='1' height='1' color-interpolation-filters='sRGB'><feColorMatrix values='0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 ",
                  paste(weights[1:3], collapse = " "), " 0 ", weights[4], "' result='share'/><feFlood style='flood-color: var(--", slide_variables[[high]],
                  ")'/><feComposite in2='share' operator='in'/></filter><rect", area, " style='stroke: none; fill: var(--", slide_variables[[low]], ")'/>",
                  sub("<image", sprintf("<image filter='url(#%s)'", id), tag, fixed = TRUE)))
  }
  tag
}
themed_svg <- function(drawing, id) {
  svg <- paste(share_styles(strsplit(paste(drawing, collapse = "\n"), "\n", fixed = TRUE)[[1]]), collapse = "\n")
  colours <- unlist(slide_palette)
  for (name in names(colours)) {
    svg <- gsub(colours[[name]], sprintf("var(--%s)", slide_variables[[name]]), svg, ignore.case = TRUE)
  }
  images <- gregexpr("<image[^>]*/>", svg)
  found <- regmatches(svg, images)[[1]]
  regmatches(svg, images) <- list(vapply(seq_along(found), \(i) themed_raster(found[i], paste0(id, "-mask-", i)), character(1)))
  svg <- gsub(" font-family: [^;]+;", "", mixed_colours(svg))
  svg <- gsub("(?<![r]=')(?<=[' ,])(-?\\d+\\.\\d)\\d(?=[' ,])(?=[^<>]*>)", "\\1", svg, perl = TRUE)
  gsub("(id='|url\\(#)cp", sprintf("\\1%s-cp", id), svg)
}
svg_content <- function(svg) {
  body <- xml2::xml_children(xml2::xml_ns_strip(xml2::read_xml(svg)))
  list(body = body, text = \() as.character(xml2::xml_find_all(body, "./*[not(self::defs[style])]"), options = ""))
}
draw_svg <- function(plot, width, height) {
  drawing <- svglite::svgstring(width, height, bg = "transparent", fix_text_size = FALSE)
  tryCatch(print(plot), finally = grDevices::dev.off())
  drawing()
}
animate_plot <- function(plot, alt) {
  opts <- knitr::opts_current$get()
  svg <- themed_svg(draw_svg(plot, opts$fig.width, opts$fig.height), opts$label)
  svg <- gsub("<text[^>]*>@@end</text>", "</g></g>", svg)
  svg <- gsub("<text[^>]*>@@from</text>", "<g data-from=''><g>", svg)
  svg <- gsub("<text[^>]*>@@([^<]*)</text>", "<g data-enter='\\1'><g>", svg)
  content <- svg_content(svg)
  groups <- xml2::xml_find_all(content$body, ".//g[@data-enter]")
  entries <- lapply(xml2::xml_attr(groups, "data-enter"), jsonlite::fromJSON)
  steps <- sort(unique(vapply(entries, \(entry) entry$step, numeric(1))))
  for (i in seq_along(groups)) {
    animate_marks(groups[[i]], entries[[i]], steps)
  }
  svg_chart("plot-chart", alt, 72 * opts$fig.height, content$text(), width = 72 * opts$fig.width)
}
still_plot <- function(drawing, id, alt, width, height, classes = "") {
  svg_block(paste(".plot-chart", classes), alt, 72 * width, 72 * height, svg_content(themed_svg(drawing, id))$text(), id = id)
}
knitr::opts_chunk$set(dev = "svglite", dev.args = list(bg = "transparent", fix_text_size = FALSE))
knitr::knit_hooks$set(plot = function(file, options) {
  id <- paste(c(options$label, if (options$fig.num > 1) options$fig.cur), collapse = "-")
  alt <- options$fig.alt %||% stop(sprintf("The plot of the chunk \"%s\" needs a `fig-alt`.", options$label))
  chart <- still_plot(readLines(file), id, rep_len(alt, options$fig.num)[options$fig.cur], options$fig.width, options$fig.height)
  paste0("\n\n::: {.cell-output-display}\n", chart, "\n:::\n\n")
})
frames <- function(plots, alt) {
  opts <- knitr::opts_current$get()
  n <- length(plots)
  classes <- c(".fragment .fade-out", rep(".fragment .fade-in-then-out", max(n - 2, 0)), ".fragment")
  charts <- vapply(seq_len(n), \(i) still_plot(
    draw_svg(plots[[i]], opts$fig.width, opts$fig.height), paste(opts$label, i, sep = "-"), rep_len(alt, n)[i],
    opts$fig.width, opts$fig.height, sprintf("%s fragment-index=%d", classes[i], max(1, i - 1))
  ), character(1))
  cat("::: {.r-stack}", charts, ":::", sep = "\n\n")
}
shrinkage_plot <- function(estimates, average) {
  ggplot2::ggplot(dplyr::arrange(estimates, group), ggplot2::aes(y = group)) +
    ggplot2::geom_vline(xintercept = average, colour = mist, linetype = "dashed") +
    enter(ggplot2::geom_segment(ggplot2::aes(x = own, xend = model, yend = group), colour = moss,
                                arrow = grid::arrow(length = grid::unit(0.15, "cm"))), "draw", 2, duration = 0.9) +
    enter(ggplot2::geom_point(ggplot2::aes(x = model), colour = kingfisher, size = 2.5), "move", 2, duration = 0.9,
          from = ggplot2::aes(x = own)) +
    ggplot2::geom_point(ggplot2::aes(x = own), colour = orchid, shape = 17, size = 2.5) +
    ggplot2::labs(y = NULL) +
    ggplot2::theme(axis.text.y = ggplot2::element_text(size = plot_fine_size))
}

no_notes <- tibble::tibble(x = numeric(), y = numeric(), label = character())
node_table <- function(...) tibble::tribble(~id, ~x, ~y, ~label, ~colour, ...)
link_table <- function(...) tibble::tribble(~from, ~to, ~label, ...)
svg_bezier <- function(p, t) (1 - t)^3 * p[1] + 3 * (1 - t)^2 * t * p[2] + 3 * (1 - t) * t^2 * p[3] + t^3 * p[4]
svg_slope <- function(p, t) 3 * (1 - t)^2 * (p[2] - p[1]) + 6 * (1 - t) * t * (p[3] - p[2]) + 3 * t^2 * (p[4] - p[3])
svg_zone_boxes <- function(zones, parts, boundary, pad) {
  side <- 1 + ((parts$left + parts$right) / 2 > boundary)
  label_width <- svg_box_size(names(zones), slide_text_size, 0, 0, heading_font)$width
  boxes <- lapply(1:2, \(z) {
    inside <- parts[side == z, ]
    if (nrow(inside) == 0) stop(sprintf("The zone \"%s\" holds no node.", names(zones)[z]))
    xmin <- min(inside$left) - pad
    c(xmin = xmin, xmax = max(max(inside$right) + pad, xmin + label_width[z] + 40))
  })
  boxes <- tibble::tibble(xmin = vapply(boxes, `[[`, numeric(1), "xmin"), xmax = vapply(boxes, `[[`, numeric(1), "xmax"),
                          label = names(zones), palette = names(slide_palette)[match(zones, slide_palette)])
  overlap <- boxes$xmax[1] + 16 - boxes$xmin[2]
  if (overlap > 0) stop(sprintf("The zones overlap by %.0f px. Move their nodes apart or move `split`.", overlap))
  boxes
}

svg_wrap <- function(text, width, size) {
  vapply(strsplit(text, " ", fixed = TRUE), \(words) {
    if (length(words) == 0) return("")
    lines <- words[1]
    for (word in words[-1]) {
      longer <- paste(lines[length(lines)], word)
      if (systemfonts::string_width(longer, family = plot_font, size = size) <= width) lines[length(lines)] <- longer
      else lines <- c(lines, word)
    }
    paste(lines, collapse = "\n")
  }, character(1))
}
svg_box_size <- function(label, size, pad_x, pad_y, family = plot_font) {
  lines <- strsplit(label, "\n", fixed = TRUE)
  list(width = vapply(lines, \(l) max(0, systemfonts::string_width(l, family = family, size = size)), numeric(1)) +
         2 * pad_x,
       height = lengths(lines) * size * svg_line_height + 2 * pad_y)
}
svg_ports <- function(nodes, links, gap) {
  pairs <- dplyr::distinct(links, from, to)
  a <- nodes[match(pairs$from, nodes$id), ]
  b <- nodes[match(pairs$to, nodes$id), ]
  dx <- b$cx - a$cx
  dy <- b$cy - a$cy
  across <- abs(dx) - (a$width + b$width) / 2 > abs(dy) - (a$height + b$height) / 2
  ends <- tibble::tibble(pair = rep(seq_len(nrow(pairs)), 2), node = c(pairs$from, pairs$to),
                         other = c(pairs$to, pairs$from), nx = c(1, -1) %x% (across * sign(dx)),
                         ny = c(1, -1) %x% ((!across) * sign(dy)))
  facing <- nodes[match(ends$other, nodes$id), ]
  ends$along <- ifelse(ends$nx != 0, facing$cy, facing$cx)
  ends <- ends |>
    dplyr::group_by(node, nx, ny) |>
    dplyr::mutate(slot = match(other, unique(other[order(along)])), slots = dplyr::n_distinct(other)) |>
    dplyr::ungroup()
  n <- nodes[match(ends$node, nodes$id), ]
  shift <- (ends$slot / (ends$slots + 1) - 0.5) * ifelse(ends$nx != 0, n$height, n$width)
  ends <- dplyr::mutate(ends, x = n$cx + nx * (n$width / 2 + gap) + (nx == 0) * shift,
                        y = n$cy + ny * (n$height / 2 + gap) + (ny == 0) * shift)
  key <- match(paste(links$from, links$to), paste(pairs$from, pairs$to))
  list(start = ends[key, ], end = ends[key + nrow(pairs), ])
}
svg_label_spot <- function(label, width, height, x, y, bend, taken, left, right, gap = 10) {
  wire <- seq(0, 1, 0.01)
  wire_x <- svg_bezier(x, wire)
  wire_y <- svg_bezier(y, wire)
  clear <- \(cx, cy) min(sqrt(pmax(0, abs(wire_x - cx) - width / 2)^2 + pmax(0, abs(wire_y - cy) - height / 2)^2))
  apart <- \(cx, cy) all(abs(taken$cx - cx) >= (taken$width + width) / 2 + gap |
                          abs(taken$cy - cy) >= (taken$height + height) / 2 + gap)
  for (t in 0.5 + seq(0, 0.35, 0.01) %x% c(-1, 1)) {
    tx <- svg_slope(x, t)
    ty <- svg_slope(y, t)
    side <- if (bend != 0) bend * c(y[4] - y[1], x[1] - x[4]) else if (abs(tx) >= abs(ty)) c(0, -1) else c(-1, 0)
    normal <- c(-ty, tx) / sqrt(tx^2 + ty^2)
    if (sum(normal * side) < 0) normal <- -normal
    reach <- abs(normal[1]) * width / 2 + abs(normal[2]) * height / 2 + gap
    repeat {
      cx <- svg_bezier(x, t) + normal[1] * reach
      cy <- svg_bezier(y, t) + normal[2] * reach
      if (clear(cx, cy) >= gap) break
      reach <- reach + 1
    }
    if (any(cx - width / 2 - 12 >= left & cx + width / 2 + 12 <= right) && apart(cx, cy)) return(c(cx, cy))
  }
  stop(sprintf("The label \"%s\" finds no place beside its link inside one zone. Move its nodes or `split`.", label))
}
svg_diagram <- function(zones, nodes, links, notes = no_notes, split = 6.45, captions = character(),
                        transient = FALSE, bend = 0) {
  unit <- 10 / 3 * slide_text_size
  sx <- \(x) x * unit
  sy <- \(y) (4.4 - y) * unit
  pad <- 0.93 * slide_text_size
  boundary <- sx(split)
  if (!"step" %in% names(nodes)) nodes$step <- 1
  if (!"step" %in% names(links)) links$step <- 1
  if (!"bend" %in% names(links)) links$bend <- bend
  nodes <- dplyr::mutate(nodes, cx = sx(x), cy = sy(y), palette = names(slide_palette)[match(colour, slide_palette)],
                         as.data.frame(svg_box_size(label, slide_text_size, 0.67 * slide_text_size, 0.47 * slide_text_size)))
  source_node <- nodes[match(links$from, nodes$id), ]
  ports <- svg_ports(nodes, links, 8)
  start <- ports$start
  end <- ports$end
  reach <- 0.4 * abs((end$x - start$x) * start$nx + (end$y - start$y) * start$ny)
  lift_x <- links$bend * (end$y - start$y)
  lift_y <- -links$bend * (end$x - start$x)
  c1_x <- start$x + start$nx * reach + lift_x
  c1_y <- start$y + start$ny * reach + lift_y
  c2_x <- end$x + end$nx * reach + lift_x
  c2_y <- end$y + end$ny * reach + lift_y
  span <- sqrt((end$x - c2_x)^2 + (end$y - c2_y)^2)
  ux <- (end$x - c2_x) / span
  uy <- (end$y - c2_y) / span
  chip <- svg_box_size(links$label, slide_fine_size, 0.4 * slide_fine_size, 0.25 * slide_fine_size)
  links <- dplyr::mutate(links, palette = source_node$palette, target = match(to, nodes$id),
                         path = sprintf("M%.1f %.1f C%.1f %.1f %.1f %.1f %.1f %.1f", start$x, start$y, c1_x, c1_y,
                                        c2_x, c2_y, end$x - 9 * ux, end$y - 9 * uy),
                         head = sprintf("%.1f,%.1f %.1f,%.1f %.1f,%.1f %.1f,%.1f", end$x, end$y,
                                        end$x - 17 * ux - 8 * uy, end$y - 17 * uy + 8 * ux,
                                        end$x - 11 * ux, end$y - 11 * uy,
                                        end$x - 17 * ux + 8 * uy, end$y - 17 * uy - 8 * ux),
                         chip_x = NA, chip_y = NA, chip_width = chip$width, chip_height = chip$height)
  labelled <- which(nzchar(links$label))
  for (i in labelled) {
    placed <- which(!is.na(links$chip_x) & (!transient | links$step == links$step[i]))
    taken <- rbind(nodes[c("cx", "cy", "width", "height")],
                   tibble::tibble(cx = links$chip_x[placed], cy = links$chip_y[placed], width = chip$width[placed],
                                  height = chip$height[placed]))
    links[i, c("chip_x", "chip_y")] <- as.list(svg_label_spot(
      links$label[i], chip$width[i], chip$height[i], c(start$x[i], c1_x[i], c2_x[i], end$x[i]),
      c(start$y[i], c1_y[i], c2_y[i], end$y[i]), links$bend[i], taken, c(-Inf, boundary + 20), c(boundary - 20, Inf)))
  }
  t <- seq(0, 1, 0.05)
  wire_y <- unlist(lapply(seq_len(nrow(links)), \(i) svg_bezier(c(start$y[i], c1_y[i], c2_y[i], end$y[i]), t)))
  note <- svg_box_size(notes$label, slide_small_size, 0, 0)
  chips <- links[labelled, ]
  parts <- tibble::tibble(
    left = c(nodes$cx - nodes$width / 2, chips$chip_x - chips$chip_width / 2, sx(notes$x) - note$width / 2),
    right = c(nodes$cx + nodes$width / 2, chips$chip_x + chips$chip_width / 2, sx(notes$x) + note$width / 2),
    top = c(nodes$cy - nodes$height / 2, chips$chip_y - chips$chip_height / 2, sy(notes$y) - note$height / 2),
    bottom = c(nodes$cy + nodes$height / 2, chips$chip_y + chips$chip_height / 2, sy(notes$y) + note$height / 2)
  )
  top <- min(parts$top, wire_y) - pad - 2 * slide_text_size
  bottom <- max(parts$bottom, wire_y) + pad
  boxes <- svg_zone_boxes(zones, parts, boundary, pad)
  shift <- (slide_width - boxes$xmax[2] + boxes$xmin[1]) / 2 - boxes$xmin[1]
  excess <- boxes$xmax[2] - boxes$xmin[1] - slide_width
  if (excess > 0) stop(sprintf("The diagram is %.0f px wider than the slide. Move its nodes closer.", excess))
  captions <- svg_wrap(captions, slide_width, slide_text_size)
  caption_height <- svg_box_size(captions, slide_text_size, 0, 0)$height
  caption_y <- bottom + 30 + caption_height / 2
  node_svg <- \(n) sprintf('<g class="node pop %s"><rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="10"/>%s</g>',
                            n$palette, n$cx - n$width / 2, n$cy - n$height / 2, n$width, n$height,
                            svg_text(n$cx, n$cy, n$label, "node-label"))
  link_svg <- \(l, delay) {
    target <- nodes[l$target, ]
    paste0(
      sprintf('<g class="link %s delay-%d">', l$palette, delay),
      sprintf('<path class="wire draw" pathLength="1" d="%s"/>', l$path),
      sprintf('<circle class="pulse" r="7" style="offset-path: path(\'%s\')"/>', l$path),
      sprintf('<polygon class="arrowhead fade" points="%s"/>', l$head),
      sprintf('<rect class="glow" filter="url(#%s-glow)" x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="10"/>',
              knitr::opts_current$get("label"), target$cx - target$width / 2, target$cy - target$height / 2, target$width, target$height),
      if (nzchar(l$label)) paste0(
        sprintf('<g class="chip fade"><rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="8"/>',
                l$chip_x - l$chip_width / 2, l$chip_y - l$chip_height / 2, l$chip_width, l$chip_height),
        svg_text(l$chip_x, l$chip_y, l$label, "chip-label fine-text"), "</g>"),
      "</g>")
  }
  yielding <- \(svg) paste0('<g class="transient">', paste(svg, collapse = ""), "</g>")
  numbers <- sort(unique(c(nodes$step, links$step)))
  if (length(captions) > 0 && length(captions) < max(numbers)) {
    stop(sprintf("The diagram has %d steps but %d captions.", max(numbers), length(captions)))
  }
  steps <- vapply(numbers, \(s) {
    shown <- dplyr::filter(nodes, step == s)
    drawn <- dplyr::filter(links, step == s)
    delay <- 3 * (seq_len(nrow(drawn)) - (nrow(shown) == 0))
    wires <- vapply(seq_len(nrow(drawn)), \(i) link_svg(drawn[i, ], delay[i]), character(1))
    paste0(
      sprintf('<g class="step%s">', if (s > 1) " fragment custom" else ""),
      if (transient) yielding(wires) else paste(wires, collapse = ""),
      if (length(captions) > 0) yielding(svg_text(slide_width / 2 - shift, caption_y[s], captions[s], "diagram-caption fade")),
      paste(vapply(seq_len(nrow(shown)), \(i) node_svg(shown[i, ]), character(1)), collapse = ""),
      "</g>"
    )
  }, character(1))
  body <- c(sprintf('<filter id="%s-glow" x="-50%%" y="-50%%" width="200%%" height="200%%"><feGaussianBlur stdDeviation="6"/></filter>',
                    knitr::opts_current$get("label")),
            sprintf('<g transform="translate(%.1f %.1f)">', shift, 2 - top),
            sprintf('<rect class="zone %s" x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="16"/>', boxes$palette,
                    boxes$xmin, top, boxes$xmax - boxes$xmin, bottom - top),
            svg_text(boxes$xmin + 20, top + 1.3 * slide_text_size, boxes$label, paste("zone-label", boxes$palette)),
            svg_text(sx(notes$x), sy(notes$y), notes$label, "note diagram-note small-text"),
            steps, "</g>")
  structure(body, height = max(bottom, bottom + 30 + caption_height) - top + 8, width = slide_width)
}

title_bar <- function(title) {
  circles <- sprintf('<circle cx="%d" cy="6" r="5"/>', c(6, 26, 46))
  sprintf('<div class="title-bar"><svg viewBox="0 0 52 12" aria-hidden="true">%s</svg>%s</div>', paste(circles, collapse = ""), title)
}
terminal <- function(folder, commands, responses) {
  lines <- strsplit(responses, "\n", fixed = TRUE)
  start <- c(0.8, rep(0, length(commands) - 1))
  typed_at <- start + nchar(commands) * 0.06
  waits <- c(0, typed_at + 0.3 * lengths(lines) + 0.3)
  prompt <- \(command, start = 0) sprintf(
    '<div class="command"><span class="folder">%s</span> $ <span class="typed" style="--characters: %d; --start: %.1fs">%s</span></div>',
    folder, nchar(command), start, htmltools::htmlEscape(command)
  )
  steps <- vapply(seq_along(commands), \(i) {
    output <- sprintf('<div class="output" style="--at: %.2fs">%s</div>', typed_at[i] + 0.3 * seq_along(lines[[i]]),
                      htmltools::htmlEscape(lines[[i]]))
    sprintf('<div class="step%s" style="--wait: %.2fs; --sent: %.2fs">%s%s</div>', if (i > 1) " fragment custom" else "",
            waits[i], typed_at[i] + 0.2, prompt(commands[i], start[i]), paste(output, collapse = ""))
  }, character(1))
  cat("```{=html}\n", sprintf('<div class="window terminal" data-pause="cursor" role="group" aria-label="Terminal in the folder %s">', folder),
      title_bar(folder), '<div class="screen">', steps,
      sprintf('<div style="--wait: %.2fs">%s</div>', waits[length(waits)], prompt("")), "</div></div>", "\n```\n", sep = "")
}

qr_for <- function(url) {
  modules <- qrcode::qr_code(url)
  runs <- unlist(lapply(seq_len(nrow(modules)), \(row) {
    line <- rle(modules[row, ])
    width <- line$lengths[line$values]
    sprintf("M%d %dh%dv1h-%dz", (cumsum(line$lengths) - line$lengths)[line$values], row - 1L, width, width)
  }))
  size <- nrow(modules)
  svg <- sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" shape-rendering="crispEdges"><path fill="%s" d="%s"/></svg>',
                 size, size, floor_col, paste(runs, collapse = ""))
  file <- tempfile(fileext = ".svg")
  writeLines(svg, file)
  xfun::base64_uri(file)
}

lecture_file <- sub("\\..*$", ".html", sub("^tutorial_", "tutorials/", basename(knitr::current_input())))
lecture_number <- if (grepl("^[0-9]{2}_", lecture_file)) as.integer(substr(lecture_file, 1, 2)) else 0L
lecture_count <- if (lecture_number > 0) length(list.files(pattern = "^[0-9]{2}_.*\\.qmd$")) else 0L
lecture_label <- if (lecture_number > 0) sprintf('"Lecture %d of %d"', lecture_number, lecture_count) else "none"
slides_url <- if (nzchar(slide_repo)) paste0("https://mcanzi.de/", slide_repo, "/", lecture_file)
qr_uri <- if (nzchar(slide_repo)) qr_for(slides_url)

title_style <- function() {
  deck <- knitr::knit_global()
  style <- sprintf(paste0('<style>:root { --qr: url("%s"); --qr-label: "mcanzi.de/\\200B %s"; --lecture: %s; ',
                          '--lecture-number: %d; --lecture-count: %d; }</style>'),
                   deck$qr_uri, slide_repo, deck$lecture_label, deck$lecture_number, deck$lecture_count)
  c("", "```{=html}", style, "```", "")
}

if (nzchar(slide_repo) && identical(knitr::pandoc_to(), "revealjs")) knitr::knit_hooks$set(document = \(x) c(x, title_style()))
