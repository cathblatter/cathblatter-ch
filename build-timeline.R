# Rebuilds _timeline.html (the git-branch timeline on the About page) from
# timeline-data.csv. Run from the project root: source("build-timeline.R")
# Edit the CSV to add commits; `url` makes a node clickable, `short` is the label
# in the horizontal layout, `tag` adds a [label] in the vertical layout.
library(htmltools)

# "horizontal": time runs left to right, one lane per row.
# "vertical": newest on top like `git log`, one lane per column.
layout <- "vertical"

# Branches shown on the page. Rows in the CSV for other branches (publications,
# software) are kept but skipped; add them back here, e.g.
# publications = "#45A086", software = "#B5621F".
cols <- c(main = "#0F5C78", education = "#E8641A", teaching = "#E8C25A",
          talks = "#7FB0CC", service = "#8A9A3A")

ev <- read.csv("timeline-data.csv", stringsAsFactors = FALSE, na.strings = "")
ev <- ev[ev$branch %in% names(cols), ]
ev$branch <- factor(ev$branch, names(cols))
if (layout == "vertical") ev <- ev[order(-ev$date, ev$branch), ] else ev <- ev[order(ev$date, ev$branch), ]
ev$branch <- as.character(ev$branch)
ev$i <- seq_len(nrow(ev))
n <- nrow(ev)

lane_g <- function(b, line, fork) {
  sprintf(paste0('<g class="tl-lane" data-b="%s"><title>Highlight %s</title>',
                 '<path d="%s" stroke="transparent" stroke-width="16" fill="none"/>',
                 '<path d="%s" stroke="%s" stroke-width="2.5" fill="none"/>',
                 '<path d="%s" stroke="%s" stroke-width="2.5" fill="none"/></g>'),
          b, b, line, line, cols[[b]], fork, cols[[b]])
}
dot_g <- function(r, x, y) {
  col <- cols[[r$branch]]
  sprintf('<circle cx="%g" cy="%g" r="5.5" fill="%s" stroke="%s" stroke-width="2"/>',
          x, y, if (isTRUE(r$upcoming)) "#fff" else col, col)
}
commit_g <- function(r, inner) {
  if (!is.na(r$url)) inner <- sprintf('<a href="%s" target="_blank" rel="noopener">%s</a>', r$url, inner)
  sprintf('<g class="tl-commit" data-b="%s"><title>%s</title>%s</g>', r$branch, htmlEscape(r$label), inner)
}

if (layout == "vertical") {
  rowh <- 30; padt <- 30
  lx <- function(b) 20 + (match(b, names(cols)) - 1) * 22
  tx <- lx(tail(names(cols), 1)) + 30
  ev$y <- padt + (ev$i - 1) * rowh
  W <- 820; H <- padt + n * rowh + 10
  lanes <- vapply(names(cols), function(b) {
    sub <- ev[ev$branch == b, ]; x <- lx(b)
    y1 <- if (b == "main") 8 else min(sub$y); y2 <- if (b == "main") H - 8 else max(sub$y)
    fork <- if (b == "main") "" else
      sprintf("M%g %g C%g %g %g %g %g %g", lx("main"), y2 + rowh * .9, lx("main"), y2 + rowh * .35, x, y2 + rowh * .5, x, y2)
    lane_g(b, sprintf("M%g %g V%g", x, y1, y2), fork)
  }, "")
  commits <- vapply(seq_len(n), function(k) {
    r <- ev[k, ]; col <- cols[[r$branch]]
    tag <- if (!is.na(r$tag)) sprintf('<tspan font-size="10.5" font-weight="700" fill="%s"> [%s]</tspan>', col, htmlEscape(r$tag)) else ""
    txt <- sprintf('<text x="%g" y="%g" font-size="13" dominant-baseline="middle"><tspan font-family="monospace" class="tl-year">%d</tspan><tspan dx="8">%s</tspan>%s</text>',
                   tx, r$y, floor(r$date), htmlEscape(r$label), tag)
    commit_g(r, paste0(dot_g(r, lx(r$branch), r$y), txt))
  }, "")
  wrap_open <- ""; wrap_close <- ""; svg_style <- ""
} else {
  colw <- 40; laneh <- 105; x0 <- 40; padt <- 125
  X <- function(i) x0 + (i - 1) * colw
  ly <- function(b) padt + (match(b, names(cols)) - 1) * laneh
  W <- X(n) + 170; H <- padt + (length(cols) - 1) * laneh + 30
  lanes <- vapply(names(cols), function(b) {
    sub <- ev[ev$branch == b, ]; y <- ly(b)
    xa <- if (b == "main") x0 - 20 else X(min(sub$i)); xb <- if (b == "main") X(n) + 20 else X(max(sub$i))
    fork <- if (b == "main") "" else {
      xs <- X(min(sub$i)); xf <- xs - colw * .6; ym <- ly("main"); dy <- y - ym
      sprintf("M%g %g C%g %g %g %g %g %g", xf, ym, xf, ym + dy * .55, xs, y - dy * .55, xs, y)
    }
    lane_g(b, sprintf("M%g %g H%g", xa, y, xb), fork)
  }, "")
  commits <- vapply(seq_len(n), function(k) {
    r <- ev[k, ]; x <- X(r$i); y <- ly(r$branch)
    lab <- if (is.na(r$short)) r$label else r$short
    txt <- sprintf('<text x="%g" y="%g" font-size="11.5" transform="rotate(-35 %g %g)"><tspan class="tl-year">%d</tspan><tspan dx="5">%s</tspan></text>',
                   x + 3, y - 13, x + 3, y - 13, floor(r$date), htmlEscape(lab))
    commit_g(r, paste0(dot_g(r, x, y), txt))
  }, "")
  wrap_open <- '<div class="tl-scroll">'; wrap_close <- "</div>"
  svg_style <- sprintf(' style="width:%gpx;max-width:none"', W)
}

pills <- sprintf('<button type="button" class="tl-pill" data-b="%s" style="--c:%s" aria-pressed="false">%s</button>',
                 names(cols), cols, names(cols))

html <- c(
  "```{=html}",
  sprintf('<div class="tl tl-%s">', layout),
  paste0('<div class="tl-pills" role="group" aria-label="Highlight a branch">', paste(pills, collapse = ""), "</div>"),
  '<p class="tl-status" aria-live="polite">Click a branch to highlight it.</p>',
  wrap_open,
  sprintf('<svg viewBox="0 0 %g %g"%s role="img" aria-label="Career timeline drawn as a git branch graph">', W, H, svg_style),
  lanes, commits, "</svg>", wrap_close, "</div>",
  '<script src="../assets/timeline.js" defer></script>',
  "```"
)
writeLines(html, "_timeline.html")
message("Wrote _timeline.html (", n, " commits, ", layout, " layout)")
