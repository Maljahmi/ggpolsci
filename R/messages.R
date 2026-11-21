# Messages shown once per session: the readability message of the scales and
# the not-found message. Printing the same plot again then stays quiet, while
# a different problem still gives its own message.

# Hashes of the message texts shown so far in this session
shown_messages <- new.env(parent = emptyenv())

# Classes of messages that are given but not marked as shown, because the
# caller holds them back (see with_unmarked_messages())
message_state <- new.env(parent = emptyenv())
message_state$unmarked <- character()

# Give `msg` (plain text, kept on one line) unless the same text was shown
# before in this session. The rlang option `rlib_message_verbosity` works as
# for rlang's messages: "verbose" shows the message every time, "quiet" never.
inform_once <- function(msg, class) {
  verbosity <- getOption("rlib_message_verbosity", "default")
  if (identical(verbosity, "quiet")) return(invisible(FALSE))
  once <- !identical(verbosity, "verbose")
  if (once) {
    key <- rlang::hash(msg)
    if (exists(key, envir = shown_messages, inherits = FALSE)) {
      return(invisible(FALSE))
    }
    if (!class %in% message_state$unmarked) {
      assign(key, TRUE, envir = shown_messages)
    }
  }
  # no wrapping, so fixed phrases stay on one line
  old <- options(cli.width = max(80L, nchar(msg, type = "width") + 10L))
  on.exit(options(old))
  if (once) {
    note <- "This message is shown once per session."
    cli::cli_inform(c("{msg}", i = "{note}"), class = class)
  } else {
    cli::cli_inform("{msg}", class = class)
  }
  invisible(TRUE)
}

# Forget the messages shown so far, so each one can come again
forget_shown_messages <- function() {
  rm(list = ls(shown_messages, all.names = TRUE), envir = shown_messages)
  invisible(NULL)
}

# Evaluate `expr` with messages of `class` not marked as shown. For code that
# holds such messages back, so the user still sees them later.
with_unmarked_messages <- function(class, expr) {
  old <- message_state$unmarked
  message_state$unmarked <- union(old, class)
  on.exit(message_state$unmarked <- old)
  expr
}
