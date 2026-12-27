#include <moonbit.h>
#include <stdint.h>

typedef struct { int32_t live; } ReproTracker;
typedef struct { ReproTracker *tracker; } ReproToken;

static void tracker_finalized(void *object) { (void)object; }
static void token_finalized(void *object) {
  ReproToken *token = object;
  token->tracker->live--;
  moonbit_decref(token->tracker);
}

MOONBIT_FFI_EXPORT ReproTracker *repro_tracker_new(void) {
  ReproTracker *tracker = moonbit_make_external_object(
    tracker_finalized, sizeof(ReproTracker));
  tracker->live = 0;
  return tracker;
}
MOONBIT_FFI_EXPORT int32_t repro_tracker_count(ReproTracker *tracker) {
  return tracker->live;
}
MOONBIT_FFI_EXPORT ReproToken *repro_tracker_capture(ReproTracker *tracker) {
  ReproToken *token = moonbit_make_external_object(
    token_finalized, sizeof(ReproToken));
  moonbit_incref(tracker);
  token->tracker = tracker;
  tracker->live++;
  return token;
}
MOONBIT_FFI_EXPORT void repro_token_touch(ReproToken *token) {
  (void)token;
}
