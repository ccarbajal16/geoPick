# Utility helpers for geoPick package

#' Get current memory usage in MB
#'
#' @return Memory usage of the R process in megabytes, or `NA` if the
#'   operating system does not report it
#' @export
#' @rdname get_memory_usage
get_memory_usage <- function() {
  tryCatch({
    if (.Platform$OS.type == "windows") {
      output <- system(
        paste0("tasklist /FI \"PID eq ", Sys.getpid(), "\" /FO CSV /NH"),
        intern = TRUE
      )
      parse_tasklist_memory(output)
    } else {
      # ps reports resident memory in KB
      output <- system(paste("ps -o rss= -p", Sys.getpid()), intern = TRUE)
      if (length(output) == 0) NA_real_ else as.numeric(output[1]) / 1024
    }
  }, error = function(e) NA_real_, warning = function(w) NA_real_)
}

#' Read the memory column of Windows tasklist output
#'
#' @param output Character vector: CSV output of `tasklist` without a header
#'
#' @return Memory in megabytes, or `NA` if it cannot be read
#' @noRd
parse_tasklist_memory <- function(output) {
  # Fields are quoted: name, PID, session name, session number, memory. The
  # memory field holds a localized thousands separator, such as "123,456 K".
  row <- grep('^"', output, value = TRUE)
  if (length(row) == 0) return(NA_real_)
  fields <- strsplit(gsub('^"|"\\s*$', "", row[1]), '","', fixed = FALSE)[[1]]
  if (length(fields) < 5) return(NA_real_)
  as.numeric(gsub("[^0-9]", "", fields[5])) / 1024
}

#' Report progress as a message
#'
#' Joins its arguments like [cat()], but signals a message so that callers can
#' silence it with [suppressMessages()].
#'
#' @param ... Values to report
#'
#' @return Invisible NULL
#' @noRd
inform <- function(...) {
  parts <- lapply(list(...), function(x) {
    if (is.double(x)) x <- signif(x, 7)
    as.character(x)
  })
  text <- paste(unlist(parts), collapse = " ")
  message(gsub(" \n", "\n", text, fixed = TRUE), appendLF = FALSE)
}
