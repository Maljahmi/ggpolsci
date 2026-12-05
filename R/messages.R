# Messages shown once per session: the readability message of the scales and
# the not-found message. Printing the same plot again then stays quiet, while
# a different problem still gives its own message.

# Hashes of the message texts shown so far in this session
shown_messages <- new.env(parent = emptyenv())

# Classes of messages that are given but not marked as shown, because the
# caller holds them back (see with_unmarked_messages())
message_state <- new.env(parent = emptyenv())
message_state$unmarked <- character()

# Whether the note "shown once per session" was given yet. It comes with the
# first message only, so later messages are not longer than they need to be.
message_state$note_shown <- FALSE

# Give `msg` (plain text, kept on one line) unless the same message was shown
# before in this session. The message is identified by its text, or by `key`
# (any object, hashed together with `class`) when the text can differ for the
# same content, for example because it names the function that gave it. The
# note that the message is shown once per session comes with the first message
# of the session only. `lines` are further lines of the message (shown as
# information bullets). The rlang option `rlib_message_verbosity` works as for
# rlang's messages: "verbose" shows the message every time, "quiet" never.
inform_once <- function(msg, class, key = NULL, lines = character()) {
  verbosity <- getOption("rlib_message_verbosity", "default")
  if (identical(verbosity, "quiet")) return(invisible(FALSE))
  once <- !identical(verbosity, "verbose")
  give_note <- FALSE
  if (once) {
    id <- if (is.null(key)) rlang::hash(msg) else rlang::hash(list(class, key))
    if (exists(id, envir = shown_messages, inherits = FALSE)) {
      return(invisible(FALSE))
    }
    give_note <- !isTRUE(message_state$note_shown)
    if (!class %in% message_state$unmarked) {
      assign(id, TRUE, envir = shown_messages)
      # a message held back for later has not used up the note
      if (give_note) message_state$note_shown <- TRUE
    }
  }
  # no wrapping, so fixed phrases stay on one line
  width <- max(nchar(c(msg, lines), type = "width"))
  old <- options(cli.width = max(80L, width + 10L))
  on.exit(options(old))
  if (give_note) {
    lines <- c(lines, "This message is shown once per session.")
  }
  body <- "{msg}"
  if (length(lines) > 0) {
    body <- c(body, stats::setNames(paste0("{lines[", seq_along(lines), "]}"),
                                    rep("i", length(lines))))
  }
  cli::cli_inform(body, class = class)
  invisible(TRUE)
}

# Forget the messages shown so far, so each one can come again
forget_shown_messages <- function() {
  rm(list = ls(shown_messages, all.names = TRUE), envir = shown_messages)
  message_state$note_shown <- FALSE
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
