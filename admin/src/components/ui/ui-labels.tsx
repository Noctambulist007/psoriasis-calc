/** Fixed English copy used inside the shared components (the reference app translates these). */
const LABELS = {
  panel: {
    previous: "Previous",
    next: "Next",
    expand: "Expand",
    collapse: "Collapse",
    close: "Close",
    discardTitle: "Discard changes?",
    discardDescription: "You have unsaved changes. If you close now they will be lost.",
    discardConfirm: "Discard",
    keepEditing: "Keep editing",
  },
  confirm: {
    reason: "Reason",
    reasonHint: "At least 3 characters.",
    cancel: "Cancel",
  },
  states: {
    emptyTitle: "Nothing here yet",
    emptyDescription: "Records you add will show up here.",
    errorTitle: "Something went wrong",
    errorDescription: "We couldn't load this. Check your connection and try again.",
    retry: "Try again",
  },
};

export function useUiLabels() {
  return LABELS;
}
