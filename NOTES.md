# Motion Lab: Notes

## Part 1: Setup
1. First question of the decision tree on docs.flutter.dev/ui/animations: <copy it from the page>
2. The three rows that are really explicit: Pre-canned (OpenContainer, FadeThroughTransition), Shared element (Hero), Animated list (AnimatedList). They use controllers/animations internally.
3. With timeDilation = 5.0 the page transition of Navigator.push also became slow, as did the FAB and ripple effects.

## Part 2: Implicit and tween
- Tapping the FAB twice quickly: the box turns around from its current size. An implicit animation starts from the currently displayed value.
- begin: 0.5: begin is used only on the first build. After that a new end animates from the current value.
- Curve that goes past the end and back: Curves.elasticOut. It is still a tween between two values; the curve shapes the time.
- easeOutBack on AnimatedPadding: it overshoots slightly and then settles, which gives a small "pop".
- AnimatedSwitcher without the ValueKey: the number changes but nothing animates, because Flutter sees the same widget type with new text.

## Part 3
...

## Part 5: Asset sources and licences
- Lottie file: <name, URL, licence>
- Rive file: <name, URL, licence>