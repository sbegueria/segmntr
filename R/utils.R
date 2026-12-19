# utils.R
# -----------------------------------------------------------------------------
# Small utilities for the segmntr notebooks (benchmarking, etc.).
# Source after spar.R / spatial.R.
# -----------------------------------------------------------------------------

#' Gather basic system / session details for benchmarking.
#'
#' CPU model and RAM come from the `benchmarkme` package when it is installed
#' (cross-platform); otherwise OS-specific fallbacks are used (sysctl on macOS,
#' /proc/meminfo on Linux). Core counts come from `parallel::detectCores()`.
#'
#' @return A named list: os, cpu, cores, ram, r.
#' @export
system_info <- function() {
  si  <- Sys.info()
  cpu <- NA_character_
  ram <- NA_character_

  if (requireNamespace('benchmarkme', quietly = TRUE)) {
    cpu <- tryCatch(benchmarkme::get_cpu()$model_name,
                    error = function(e) NA_character_)
    ram <- tryCatch(paste0(round(as.numeric(benchmarkme::get_ram()) / 1024^3, 1),
                           ' GiB'),
                    error = function(e) NA_character_)
  }

  # CPU fallback (macOS)
  if (is.na(cpu) && si[['sysname']] == 'Darwin')
    cpu <- tryCatch(system('sysctl -n machdep.cpu.brand_string', intern = TRUE),
                    error = function(e) NA_character_)

  # RAM fallback (macOS / Linux)
  if (is.na(ram)) {
    bytes <- tryCatch({
      if (si[['sysname']] == 'Darwin') {
        as.numeric(system('sysctl -n hw.memsize', intern = TRUE))
      } else if (si[['sysname']] == 'Linux') {
        kb <- as.numeric(gsub('\\D', '',
                grep('MemTotal', readLines('/proc/meminfo'), value = TRUE)))
        kb * 1024
      } else NA
    }, error = function(e) NA)
    if (!is.na(bytes)) ram <- paste0(round(bytes / 1024^3, 1), ' GiB')
  }

  list(
    os    = paste(si[['sysname']], si[['release']]),
    cpu   = cpu,
    cores = sprintf('%s physical / %s logical',
                    parallel::detectCores(logical = FALSE),
                    parallel::detectCores(logical = TRUE)),
    ram   = ram,
    r     = R.version.string
  )
}

#' Print a benchmarking block: system details + total wall-clock time.
#'
#' @param t_start POSIXct captured at the start of the run (e.g. `Sys.time()`).
#' @param t_end   POSIXct at the end (defaults to now).
#' @return Invisibly, the `system_info()` list.
#' @export
benchmark_report <- function(t_start, t_end = Sys.time()) {
  si <- system_info()
  el <- as.numeric(difftime(t_end, t_start, units = 'secs'))
  cat('System & benchmark\n')
  cat('  OS    :', si$os, '\n')
  cat('  CPU   :', si$cpu, '\n')
  cat('  Cores :', si$cores, '\n')
  cat('  RAM   :', si$ram, '\n')
  cat('  R     :', si$r, '\n')
  cat(sprintf('  Total elapsed: %.1f s  (%.2f min)\n', el, el / 60))
  invisible(si)
}
