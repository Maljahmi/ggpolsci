# The readability and not-found messages are shown once per session. Many
# tests expect a message from the same plot more than once, so show every
# message every time while the tests run. test-messages-once.R sets the
# default back where it tests the once-per-session rule.
withr::local_options(rlib_message_verbosity = "verbose",
                     .local_envir = testthat::teardown_env())
