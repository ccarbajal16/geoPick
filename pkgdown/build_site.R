pkgdown::build_site(new_process = FALSE, preview = FALSE)
coc <- file.path("docs", "CODE_OF_CONDUCT.html")
if (file.exists(coc)) unlink(coc)
pkgdown::build_search()
