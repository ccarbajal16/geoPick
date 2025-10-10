# Utility helpers for geoPick package

#' Get current memory usage in MB
#'
#' @return Memory usage in megabytes
#' @export
#' @rdname get_memory_usage
get_memory_usage <- function() {
  tryCatch({
    if (.Platform$OS.type == "windows") {
      task_cmd <- paste("tasklist /FI \"PID eq", Sys.getpid(), "\" /FO CSV")
      memory_info <- system(task_cmd, intern = TRUE)
      if (length(memory_info) > 1) {
        # Extract memory usage from CSV output (remove non-digit chars)
        mem_field <- strsplit(memory_info[2], ",")[[1L]][5L]
        mem_value <- gsub("[^0-9]", "", mem_field)
        return(as.numeric(mem_value) / 1024) # KB to MB
      }
      return(as.numeric(object.size(ls(envir = .GlobalEnv))) / 1024^2)
    }

    # Unix-like systems: use ps to get RSS (in KB)
    memory_info <- system(paste("ps -o rss= -p", Sys.getpid()), intern = TRUE)
    if (length(memory_info) == 0) {
      return(as.numeric(object.size(ls(envir = .GlobalEnv))) / 1024^2)
    }
    as.numeric(memory_info) / 1024
  }, error = function(e) {
    as.numeric(object.size(ls(envir = .GlobalEnv))) / 1024^2
  })
}
