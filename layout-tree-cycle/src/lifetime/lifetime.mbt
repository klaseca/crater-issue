///|
/// RC sentinels shared by the standalone reproductions.
pub type Tracker

///|
pub type Token

///|
pub extern "c" fn Tracker::new() -> Tracker = "repro_tracker_new"

///|
#borrow(self)
pub extern "c" fn Tracker::count(self : Tracker) -> Int32 = "repro_tracker_count"

///|
#borrow(self)
pub extern "c" fn Tracker::capture(self : Tracker) -> Token = "repro_tracker_capture"

///|
#borrow(self)
pub extern "c" fn Token::touch(self : Token) -> Unit = "repro_token_touch"
