.onLoad <- function(libname, pkgname) {
  ns <- getNamespace(pkgname)

  # When installed from a repository with a hyphenated name
  # (e.g. GitHub: perou-lab/Breast-Cancer-Modules), R cannot resolve the
  # package namespace during lazy-data deserialisation (hyphens are not
  # valid R identifiers), so the closures inside special_model_functions
  # end up with .GlobalEnv as their enclosing environment.  This prevents
  # them from finding internal helpers such as proliferation_11_mean.
  #
  # Re-point every closure to the correct namespace here, before the
  # namespace is sealed and before any user code can reach
  # calculate_special_models().
  smf <- get("special_model_functions", envir = ns, inherits = TRUE)
  smf_fixed <- lapply(smf, function(f) {
    if (is.function(f)) environment(f) <- ns
    f
  })
  assign("special_model_functions", smf_fixed, envir = ns)
}
