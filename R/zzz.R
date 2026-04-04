.onAttach <- function(libname, pkgname) {
  ns <- getNamespace(pkgname)

  # When installed from a repository with a hyphenated name
  # (e.g. GitHub: perou-lab/Breast-Cancer-Modules), R cannot resolve the
  # package namespace during lazy-data serialisation (hyphens are not valid
  # R identifiers), so the closures inside special_model_functions end up
  # with .GlobalEnv as their enclosing environment.  This prevents them
  # from finding internal helpers such as proliferation_11_mean at call time.
  #
  # .onAttach fires after loadNamespace() completes, at which point the
  # lazy-data environment has already been parented into ns and
  # special_model_functions is accessible.  We re-point every closure to
  # the correct namespace and write the fixed list back to whichever parent
  # environment holds the binding (assignInNamespace cannot reach it because
  # it only looks in ns itself).
  smf <- tryCatch(
    get("special_model_functions", envir = ns, inherits = TRUE),
    error = function(e) NULL
  )
  if (is.null(smf)) return(invisible(NULL))

  smf_fixed <- lapply(smf, function(f) {
    if (is.function(f)) environment(f) <- ns
    f
  })

  # Walk the parent chain to find the env that actually holds the binding.
  e <- ns
  while (!exists("special_model_functions", envir = e, inherits = FALSE)) {
    e <- parent.env(e)
    if (identical(e, emptyenv())) return(invisible(NULL))
  }
  assign("special_model_functions", smf_fixed, envir = e)
}
