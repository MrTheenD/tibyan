/// How many words ahead of the cursor tasmee listens to: the word the
/// reader is on and the one after it.
///
/// With the cursor on the first unsettled word `c`, only an observed
/// position at `c` or `c + 1` may reveal or settle anything (`c + 1`
/// tolerates one word the recogniser dropped). A position at `c + 2` or
/// further — the reader skipped ahead, for example two whole ayahs — must
/// not reveal, settle, or move the cursor over the words in between:
/// those words were not recited, and the reader is sent back to `c`.
const int tasmeeFollowWindow = 2;

/// Whether [index] is inside the follow window that starts at [cursor]:
/// the cursor word itself, the next word, or any word already passed
/// (a late or repeated report of a settled word is never "far").
bool isWithinFollowWindow({
  required int cursor,
  required int index,
  int window = tasmeeFollowWindow,
}) => index < cursor + window;

/// Whether [index] lies beyond the follow window that starts at
/// [cursor]: at least [window] words ahead of the first unsettled word.
bool isBeyondFollowWindow({
  required int cursor,
  required int index,
  int window = tasmeeFollowWindow,
}) => !isWithinFollowWindow(cursor: cursor, index: index, window: window);
