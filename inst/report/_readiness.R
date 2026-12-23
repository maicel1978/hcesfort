# Exhibits of the readiness report (docs/design-reports-v3.md, section
# 4.1). Sourced by readiness.qmd after _inputs.R, _chain.R, _tables.R,
# _figures.R and _exhibits.R; do not edit. Each builder named in
# exhibits.csv takes the instance and returns the list that show_exhibit()
# prints; tables have code column names, shares in percent and differences
# of shares in points. Every word comes from terms.csv or labels.csv.

labels <- read_labels("labels.csv", needed = list(
  domain = choices$domains,
  domain_value = lapply(stats::setNames(nm = domains),
                        function(d) unique(as.character(households[[d]]))),
  nutrient = choices$nutrients
))
decisions <- read_decisions("decisions.csv")

# ---- D2 and DA1. Variables -------------------------------------------

# `needed_by` is one term of type `needed_by` ("domain" is followed by
# the label of the domain) or a list of sections.
format_inventory <- function(inv) {
  single <- terms$code[terms$type == "needed_by"]
  needed <- vapply(seq_len(nrow(inv)), function(i) {
    v <- strsplit(inv$needed_by[[i]], ", ", fixed = TRUE)[[1]]
    if (length(v) == 1 && v == "domain") {
      return(paste(term(v, "needed_by"),
                   tolower(lab(inv$variable[[i]], "domain"))))
    }
    if (length(v) == 1 && v %in% single) {
      return(term(v, "needed_by"))
    }
    collapse(term(v, "section"))
  }, character(1))
  data.frame(table = inv$table, variable = inv$variable,
             role = term(inv$role, "role"),
             present = term(inv$present, "flag"),
             share_missing = pct(inv$share_missing), needed_by = needed)
}

# The essential variables, and the optional ones absent or partly missing
# (DR13).
variables_table <- function(instance) {
  partly <- !is.na(inventory$share_missing) & inventory$share_missing > 0
  keep <- inventory$role == "essential" | !inventory$present | partly
  list(table = format_inventory(inventory[keep, ]),
       note = term("inventory", "note"))
}

inventory_table <- function(instance) {
  list(table = format_inventory(inventory))
}

# ---- D3 to D6. Checks, missing values, ladder and work queue ---------

# The detail of a check is a household status, a nutrient or a domain.
format_checks <- function(ch) {
  detail <- rep(NA_character_, nrow(ch))
  s <- ch$check == "household_status"
  detail[s] <- term(ch$detail[s], "household_status")
  v <- ch$check == "composition_value"
  detail[v] <- as.character(lab(ch$detail[v], "nutrient"))
  d <- ch$check == "domain_cells"
  detail[d] <- as.character(lab(ch$detail[d], "domain"))
  data.frame(check = term(ch$check, "check"), detail = detail, n = ch$n,
             value = pct(ch$value), threshold = pct(ch$threshold),
             met = term(ch$met, "flag"))
}

checks_table <- function(instance) {
  list(table = format_checks(checks))
}

# The foods without a composition value for the nutrients assessed, in
# rank order within each nutrient (P162).
missing_table <- function(instance) {
  m <- no_value
  out <- data.frame(nutrient = as.character(lab(m$nutrient, "nutrient")),
                    rank = m$rank, food_code = m$food_code,
                    composition_id = m$composition_id,
                    n_records = m$n_records, n_households = m$n_households,
                    share_grams_no_value = pct(m$share_grams),
                    cum_share_grams_value = pct(m$cum_share_grams))
  list(table = out, note = term("missing_values", "note"),
       after = if (nrow(out) == 0) term("missing_empty", "sentence"))
}

# Without expenditure its column is dropped and a sentence says why.
ladder_table <- function(instance) {
  out <- data.frame(step = term(ladder$step, "step"),
                    n_records = ladder$n_records,
                    n_households = ladder$n_households,
                    share_records = pct(ladder$share_records),
                    share_grams = pct(ladder$share_grams),
                    share_expenditure = pct(ladder$share_expenditure))
  after <- fill(term("not_included", "sentence"),
                n = format_n(sum(!acquisitions$include)))
  if (has_expenditure) {
    none <- is.na(acquisitions$expenditure_lcu[acquisitions$include])
    after <- c(after, fill(term("no_expenditure_records", "sentence"),
                           n = format_n(sum(none))))
  } else {
    out$share_expenditure <- NULL
    after <- c(after, term("no_expenditure", "sentence"))
  }
  list(table = out, note = term("ladder", "note"), after = after)
}

# The work queue, in rank order.
format_queue <- function(queue) {
  out <- data.frame(
    rank = queue$rank, food_code = queue$food_code,
    reasons = term_list(queue$reasons, "reason", "; "),
    units_no_grams = queue$units_no_grams,
    n_not_linked = queue$n_not_linked,
    share_grams = pct(queue$share_grams),
    share_expenditure = pct(queue$share_expenditure),
    cum_share_grams = pct(queue$cum_share_grams),
    cum_share_expenditure = pct(queue$cum_share_expenditure)
  )
  if (!has_expenditure) {
    out$share_expenditure <- out$cum_share_expenditure <- NULL
  }
  out
}

queue_table <- function(instance) {
  list(table = format_queue(queue),
       after = if (nrow(queue) == 0) term("queue_empty", "sentence"))
}

queue_curve <- function(instance) {
  d <- format_queue(queue)
  measures <- c(grams = term("grams", "measure"))
  if (has_expenditure) {
    measures <- c(measures, expenditure = term("expenditure", "measure"))
  }
  g <- fig_coverage_curve(d, measures,
                          threshold = 100 * choices$min_linked_share,
                          xlab = term("queue_x", "axis"),
                          ylab = term("queue_y", "axis"),
                          colour_lab = term("measure", "header"))
  list(table = d, figure = g, rows = 10, note = term("queue", "note"))
}

# ---- D7 and D8. Stopping rule and the unlinked share -----------------

# Share not linked by measure, national (`by = NULL`) or by one domain,
# with the difference from the other households.
unlinked_table <- function(by = NULL) {
  measures <- c("grams", if (has_expenditure) "expenditure")
  dplyr::bind_rows(lapply(measures, function(m) {
    e <- estimate_unlinked(design, content, by = by, measure = m,
                           level = level)
    out <- data.frame(measure = term(rep(m, nrow(e)), "measure"), n = e$n,
                      unlinked = pct(e$estimate), ci_low = pct(e$ci_low),
                      ci_high = pct(e$ci_high))
    if (is.null(by)) {
      return(out)
    }
    cbind(data.frame(domain_value = domain_label(e[[by]], by)), out,
          data.frame(rest = pct(e$rest_estimate),
                     difference = pct(e$difference),
                     difference_ci_low = pct(e$difference_ci_low),
                     difference_ci_high = pct(e$difference_ci_high),
                     differs = term(e$differs, "flag")))
  }))
}

# A minimum of 0% is met by any data: the note says so.
stopping_table <- function(instance) {
  rule <- checks[checks$check %in% c("linked_grams", "linked_expenditure"), ]
  met <- all(rule$met %in% TRUE | is.na(rule$value))
  lead <- fill(term("rule", "sentence"),
               threshold = 100 * choices$min_linked_share,
               expenditure = if (has_expenditure) {
                 paste0(" ", term("rule_expenditure", "sentence"))
               } else {
                 ""
               },
               status = term(if (met) "met" else "not_met", "sentence"))
  list(table = unlinked_table(), lead = lead,
       note = if (choices$min_linked_share == 0) term("rule_zero", "note"))
}

# The tables by domain, computed once by show_unlinked_domains().
unlinked_by <- new.env()

unlinked_by_domain <- function(instance) {
  d <- unlinked_by[[instance]]
  list(table = d,
       headers = c(domain_value = as.character(lab(instance, "domain"))),
       note = c(fill(term("differs", "note"), level = 100 * level),
                fill(term("differs_rounding", "note"), level = 100 * level),
                if (anyNA(d$differs)) term("not_compared", "note")))
}

# The sentence of the domain variable `domain`, whose table `d` has rows
# without a comparison and none that differs. It names the values not
# compared, with the measure where only one of them lacks the comparison.
not_compared_sentence <- function(d, domain) {
  absent <- is.na(d$differs)
  name <- as.character(lab(domain, "domain"))
  if (all(absent)) {
    return(fill(term("domain_not_compared", "sentence"), domain = name))
  }
  value <- as.character(d$domain_value)
  values <- vapply(unique(value[absent]), function(v) {
    m <- d$measure[absent & value == v]
    if (length(m) == sum(value == v)) {
      return(v)
    }
    paste0(v, " (", collapse(lower_first(m)), ")")
  }, character(1), USE.NAMES = FALSE)
  fill(term("domain_partly_compared", "sentence"), domain = name,
       values = collapse(values))
}

# Table D8 for each domain variable with a value that differs from the
# other households (DR10); one sentence naming those where every value was
# compared and none differs, one for each with values that could not be
# compared, and one for each absent from the households table.
show_unlinked_domains <- function() {
  same <- character(0)
  not_compared <- character(0)
  for (d in domains) {
    unlinked_by[[d]] <- unlinked_table(d)
    state <- contrast_state(unlinked_by[[d]])
    if (state == "differs") {
      show_exhibit("D8", d)
    } else if (state == "same") {
      same <- c(same, d)
    } else {
      not_compared <- c(not_compared,
                        not_compared_sentence(unlinked_by[[d]], d))
    }
  }
  print_sentences(c(
    if (length(same) > 0) {
      fill(term("no_domain_differs", "sentence"),
           domains = collapse(tolower(lab(same, "domain"))))
    },
    not_compared,
    vapply(setdiff(choices$domains, domains), function(d) {
      fill(term("domain_absent", "sentence"),
           domain = as.character(lab(d, "domain")))
    }, character(1))
  ))
}

# ---- D9. Energy plausibility -----------------------------------------

# Median apparent energy per AFE and share of households outside the
# plausible range, national.
energy_table <- function() {
  est <- function(value, statistic) {
    estimate_households(design, flagged, value, statistic = statistic,
                        level = level)
  }
  m <- est(energy_column, "median")
  o <- est("energy_outside", "proportion")
  data.frame(n = m$n, median = round(m$estimate),
             ci_low = round(m$ci_low), ci_high = round(m$ci_high),
             pct_reference = pct(m$estimate / reference_kcal),
             outside = pct(o$estimate), outside_ci_low = pct(o$ci_low),
             outside_ci_high = pct(o$ci_high))
}

# One sentence and a weighted histogram (% of all households) with the
# bounds and the reference energy (DR10: no by-domain exhibit). Households
# above the upper bound are not drawn, only counted in the note (V-D21);
# none leaves the data or the estimates.
energy_histogram <- function(instance) {
  e <- energy_table()
  h <- flagged[!is.na(flagged[[energy_column]]), ]
  w <- households$weight[match(h$household_id, households$household_id)]
  if (anyNA(w)) {
    template_abort("Internal: a household of the intake has no weight.")
  }
  h$share <- 100 * w / sum(w)
  above <- h[[energy_column]] > choices$energy_upper
  g <- fig_histogram(h[!above, ], energy_column, "share",
                     bounds = c(choices$energy_lower, choices$energy_upper),
                     reference = reference_kcal,
                     xlab = term("energy_x", "axis"),
                     ylab = term("energy_y", "axis"))
  lead <- fill(term("energy", "sentence"), median = format_n(e$median),
               low = format_n(e$ci_low), high = format_n(e$ci_high),
               pct = e$pct_reference, level = 100 * level,
               reference = format_n(round(reference_kcal)),
               lower = format_n(choices$energy_lower),
               upper = format_n(choices$energy_upper), outside = e$outside,
               outside_low = e$outside_ci_low,
               outside_high = e$outside_ci_high)
  hidden <- if (any(above)) {
    fill(term("energy_hidden", "note"), n = format_n(sum(above)),
         upper = format_n(choices$energy_upper))
  }
  list(table = e, figure = g, rows = 10, lead = lead,
       note = c(term("energy_lines", "note"), hidden, energy_notes()))
}

# What the results do with the households outside the range (P148), which
# figures are weighted and which are counts, and where the range comes from.
energy_notes <- function() {
  c(term(paste0("energy_", choices$energy_action), "note"),
    fill(term("energy_counts", "note"), level = 100 * level,
         n = format_n(sum(flagged$energy_outside %in% TRUE))),
    fill(term("energy_source", "note"),
         lower = format_n(choices$energy_lower),
         upper = format_n(choices$energy_upper)))
}

# ---- D10. Decisions --------------------------------------------------

decisions_table <- function(instance) {
  list(table = as.data.frame(decisions), note = term("decisions", "note"))
}

if (ready) {
  queue <- unmatched_foods(content, households)
  no_value <- missing_values(content, households, choices$nutrients)
}
