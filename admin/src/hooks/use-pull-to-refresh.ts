import { useEffect, useRef, useState, type RefObject } from "react";

/** How far (after damping) the content must be pulled to refresh on release. */
export const PULL_THRESHOLD = 72;
const PULL_MAX = 112;
/** Finger travel to indicator travel: the pull feels heavier the further it goes. */
const DAMPING = 0.5;

export interface PullToRefresh {
  /** Indicator travel in px: 0 at rest, PULL_THRESHOLD while refreshing. */
  distance: number;
  /** The finger is down: the indicator follows it without easing. */
  dragging: boolean;
  refreshing: boolean;
}

/**
 * Pull-to-refresh on a scroll container (Android swipe-to-refresh): pulling down from the top
 * moves an indicator, and releasing past PULL_THRESHOLD runs `onRefresh` until it settles. Touch
 * only, so mice and trackpads never trigger it. Give the container `overscroll-y-contain` so the
 * browser's own pull-to-refresh doesn't fire as well.
 */
export function usePullToRefresh(
  ref: RefObject<HTMLElement | null>,
  onRefresh: () => Promise<unknown>,
  enabled: boolean,
): PullToRefresh {
  const [state, setState] = useState<PullToRefresh>({
    distance: 0,
    dragging: false,
    refreshing: false,
  });
  const onRefreshRef = useRef(onRefresh);
  const refreshingRef = useRef(false);

  useEffect(() => {
    onRefreshRef.current = onRefresh;
  }, [onRefresh]);

  useEffect(() => {
    const element = ref.current;
    if (!element || !enabled) return;
    let startY: number | null = null;
    let distance = 0;

    const onStart = (event: TouchEvent) => {
      const touch = event.touches[0];
      if (refreshingRef.current || event.touches.length !== 1 || !touch || element.scrollTop > 0) {
        startY = null;
        return;
      }
      startY = touch.clientY;
      distance = 0;
    };

    const onMove = (event: TouchEvent) => {
      const touch = event.touches[0];
      if (startY === null || !touch) return;
      const travel = touch.clientY - startY;
      // Scrolling up, or the content scrolled after all: this isn't a pull.
      if (travel <= 0 || element.scrollTop > 0) {
        if (distance > 0) setState({ distance: 0, dragging: false, refreshing: false });
        distance = 0;
        return;
      }
      distance = Math.min(PULL_MAX, travel * DAMPING);
      setState({ distance, dragging: true, refreshing: false });
    };

    const onEnd = () => {
      if (startY === null) return;
      startY = null;
      if (distance < PULL_THRESHOLD) {
        distance = 0;
        setState({ distance: 0, dragging: false, refreshing: false });
        return;
      }
      distance = 0;
      refreshingRef.current = true;
      setState({ distance: PULL_THRESHOLD, dragging: false, refreshing: true });
      void onRefreshRef.current().finally(() => {
        refreshingRef.current = false;
        setState({ distance: 0, dragging: false, refreshing: false });
      });
    };

    element.addEventListener("touchstart", onStart, { passive: true });
    element.addEventListener("touchmove", onMove, { passive: true });
    element.addEventListener("touchend", onEnd);
    element.addEventListener("touchcancel", onEnd);
    return () => {
      element.removeEventListener("touchstart", onStart);
      element.removeEventListener("touchmove", onMove);
      element.removeEventListener("touchend", onEnd);
      element.removeEventListener("touchcancel", onEnd);
    };
  }, [ref, enabled]);

  return state;
}
