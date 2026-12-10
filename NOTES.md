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

## Part 3: Explicit, staggered and physics

**1. Comment out `_controller.dispose()`, press Repeat, go back to the home list.**
The console shows an error that `_ExplicitDemoState` was disposed with an active Ticker. The cause is the missing `_controller.dispose();` line in `dispose()`. The controller owns a ticker, and the ticker was still running when the State was destroyed. In release mode there is no error message, but the ticker leaks. I put the line back afterwards.

**2. Change `damping: 12` to `damping: 30`.**
With 12 the card overshoots the centre and wobbles a few times before it settles. With 30 it returns slowly and never passes the centre. Critical damping is 2 × √(stiffness × mass) = 2 × √(180 × 1) ≈ 26.8. Any damping at or above 26.8 gives no overshoot. 26.8 is the fastest return without overshoot, and 30 is overdamped (slower). 12 is below 26.8, so it is underdamped and wobbles.

**3. Which parts of the staggered animation run at the same time?**
The width (0.25 to 0.6) and the border radius (0.5 to 0.8) overlap between 0.5 and 0.6. The border radius (until 0.8) and the colour (from 0.75) overlap between 0.75 and 0.8.
To make every part run strictly after the previous one, I changed two intervals:

```dart
// width
const Interval(0.25, 0.5, curve: Curves.easeOut)
// border radius
const Interval(0.5, 0.75)
```

Now the four parts run in order: opacity 0 to 0.25, width 0.25 to 0.5, radius 0.5 to 0.75, colour 0.75 to 1.0.

**4. Why `AnimatedBuilder` and not `setState` inside an `addListener`?**
With `setState` in a listener, the whole State's `build` runs on every frame, so the Scaffold, AppBar and every other widget is rebuilt about 60 times per second. With `AnimatedBuilder`, only its own `builder` subtree (the `Text` or the `Container`) is rebuilt.

**Extra notes**
- T8: `controller.value = v` stops the running animation and jumps to the value, so the slider scrubs it. The status text comes from `addStatusListener`.
- T10: `GravitySimulation(2.0, 0, 1, 0)` drops the ball in about 1 second (distance = ½·a·t²). A `_falling` flag stops the bounce spring from restarting itself, because the spring also ends with status `completed`. The State uses `TickerProviderStateMixin` because it has two controllers.

## Part 5: Asset sources and licences
- Lottie file: <name, URL, licence>
- Rive file: <name, URL, licence>