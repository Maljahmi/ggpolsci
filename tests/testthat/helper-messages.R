# Forget the messages shown so far, so each one can come again
forget_shown_messages <- function() {
  rm(list = ls(shown_messages, all.names = TRUE), envir = shown_messages)
  message_state$note_shown <- FALSE
  invisible(NULL)
}

# Default verbosity and an empty cache for the rest of the calling test
local_once_messages <- function(env = parent.frame()) {
  withr::local_options(rlib_message_verbosity = "default", .local_envir = env)
  forget_shown_messages()
  withr::defer(forget_shown_messages(), envir = env)
}
