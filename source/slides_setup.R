source("theme.R", local = environment())

lecture_label <- sub("Lecture", "Part", lecture_label)
part_url <- function(file) paste0(dirname(slides_url), "/", file)
part_qr <- function(file, alt, label) {
  knitr::asis_output(sprintf(paste0('<div class="qr-block">\n<img src="%s" alt="%s">\n<div>\n<p>%s</p>\n',
                                    '<p class="qr-link">mcanzi.de/<wbr>%s</p>\n</div>\n</div>'),
                             qr_for(part_url(file)), alt, label, slide_repo))
}

provider_zones <- c("Your computer" = kingfisher, "Model provider" = pandan)
minus <- function(x) sub("^-", "\u2212", x)

timeline_layers <- function(points) {
  points <- dplyr::mutate(points, status = ifelse(frontier, "frontier", "other"), day = as.numeric(date - min(date)),
                          delay = 1.6 * day / max(1, day), .by = era)
  leading <- dplyr::filter(points, frontier)
  lapply(sort(unique(points$era)), \(i) {
    shown <- dplyr::filter(points, era == i)
    labelled <- dplyr::filter(shown, !is.na(label))
    trail <- rbind(utils::tail(dplyr::filter(leading, era < i), 1), dplyr::filter(leading, era == i))
    list(
      enter(ggplot2::geom_line(data = trail, colour = kingfisher, alpha = 0.6, linewidth = 0.7), "draw", i,
            delay = 0, duration = 1.7),
      if ("low" %in% names(shown)) {
        enter(ggplot2::geom_linerange(ggplot2::aes(ymin = low, ymax = high, colour = status), shown, alpha = 0.5,
                                      linewidth = 0.8, show.legend = FALSE), "draw", i, shown$delay)
      },
      enter(ggplot2::geom_point(ggplot2::aes(colour = status), shown, size = 3.4), "pop", i, shown$delay),
      enter(ggplot2::geom_segment(ggplot2::aes(label_date, label_y, xend = date, yend = y), labelled,
                                  colour = muted, linewidth = 0.35), "fade", i, labelled$delay),
      enter(ggplot2::geom_label(ggplot2::aes(label_date, label_y, label = label,
                                             hjust = ifelse(label_date < date, 1, 0.5)), labelled, fill = floor_col,
                                border.colour = NA, label.padding = ggplot2::unit(0.15, "lines")),
            "fade", i, labelled$delay)
    )
  })
}

timeline_style <- function(labels, legend_top) {
  list(
    ggplot2::scale_colour_manual(values = c(frontier = kingfisher, other = muted), labels = labels, name = NULL),
    ggplot2::coord_cartesian(expand = FALSE, clip = "off"),
    ggplot2::theme(legend.position = "inside", legend.position.inside = c(0.02, legend_top),
                   legend.justification = c(0, 1), plot.caption = ggplot2::element_text(colour = muted, hjust = 0))
  )
}
