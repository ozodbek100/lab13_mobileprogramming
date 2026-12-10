# Motion Lab: Lab Notes

## Part 1: Setup

1. **First question of the decision tree** on docs.flutter.dev/ui/animations: `<copy the first question from the page>`
2. **Three rows that are really explicit:** Pre-canned (`OpenContainer`, `FadeThroughTransition`), Shared element (`Hero`) and Animated list (`AnimatedList`). They use controllers and animations internally, even though I never create a controller myself.
3. **With `timeDilation = 5.0`:** the page transition of `Navigator.push` also became 5x slower, as did the FAB and the ripple effects. These are built-in animations I did not write.

---

## Part 2: Implicit and tween

- **T4, `easeOutBack` on `AnimatedPadding`:** it overshoots the final padding a little and then settles back, which gives the change a small "pop".
- **T5, `AnimatedSwitcher` without the `ValueKey(count)`:** the number changes but nothing animates. `Text('1')` and `Text('2')` have the same type and no key, so Flutter treats them as the same widget with new text. The key makes each number a new widget, so the old one fades out and the new one fades in.
- **Tapping the FAB twice quickly:** the box turns around from where it is. It does not jump and does not restart. An implicit animation starts from the currently displayed value, not from the old end value.
- **`begin: 0.5`:** `begin` is used only on the first build of the widget (after restarting the screen the logo starts at 0.5). After that, every new `end` animates from the current value and `begin` is ignored.
- **Curve that goes past the end and back:** `Curves.elasticOut`. It is still a tween between two values. The curve outputs numbers above 1 and the tween extrapolates, so the curve shapes the time, the tween only maps 0 to 1 onto begin and end.

---

## Part 3: Explicit, staggered, physics

- **Commenting out `dispose()` with Repeat running, then going back:** the console shows `_ExplicitDemoState was disposed with an active Ticker`. The missing `_controller.dispose();` in `dispose()` causes it, because the controller's ticker keeps running after the State is gone. In release mode there is no error, but the ticker leaks. (I put the line back afterwards.)
- **`damping: 12` vs `damping: 30`:** with 12 the card overshoots the centre and wobbles a few times (underdamped). With 30 it returns slowly and never passes the centre (overdamped). Critical damping = 2 × √(180 × 1) ≈ 26.8, so any damping of 26.8 or more gives no overshoot.
- **Parts that run at the same time:** the width (0.25 to 0.6) and the border radius (0.5 to 0.8) overlap between 0.5 and 0.6. The radius and the colour (0.75 to 1.0) overlap between 0.75 and 0.8. To make every part strictly sequential: opacity `Interval(0.0, 0.25)`, width `Interval(0.25, 0.5)`, radius `Interval(0.5, 0.75)`, colour `Interval(0.75, 1.0)`.
- **`AnimatedBuilder` vs `setState` in `addListener`:** `setState` in a listener runs the State's whole `build` on every frame (Scaffold, AppBar and everything else, about 60 times a second). `AnimatedBuilder` rebuilds only its own `builder` subtree (the `Text` or the `Container`).
- **T10, gravity then bounce:** `GravitySimulation(2.0, 0, 1, 0)` moves the ball from 0 to 1 (distance = ½·a·t², so it lands after 1 second). When the status is `completed`, a `SpringSimulation` starts the bounce. A `_falling` flag stops the listener from starting the bounce again, because the spring also ends with `completed`. The State uses `TickerProviderStateMixin` because it has two controllers, and both are disposed.

---

## Part 4: Hero, Material motion, lists

- **T12, a better flight:** both Hero children are wrapped in a `ClipRRect` with the same `borderRadius`, so the corners stay rounded during the flight. The label Hero (`title-$i`) is wrapped in a transparent `Material`, because a flying Hero is drawn in the overlay without a `Scaffold`, and the text would lose its style.
- **T13:** onboarding uses `SharedAxisTransition` (horizontal) inside a `PageTransitionSwitcher`, with `reverse: true` for Back. The dialog uses `showModal` with `FadeScaleTransitionConfiguration`.
- **Two Heroes with the same tag on one screen:** Flutter throws "There are multiple heroes that share the same tag within a subtree". It appears when I navigate, at the moment the flight starts, not when the screen is first built.
- **Why `removeItem` needs a builder:** the item is already gone from `_items`, but `AnimatedList` must keep drawing it while it animates out. The list can no longer read it from the data, so I give it a builder that captured the removed item. It builds that widget on every frame of the exit.
- **`FadeThroughTransition` or `SharedAxisTransition`:** `SharedAxisTransition` tells the user that two screens are next to each other in space. I would use it for the onboarding steps or the pages of one settings flow. `FadeThroughTransition` is for screens with no spatial relationship, like the bottom-navigation tabs (Inbox and Starred).
- **T14 item 5, `AnimatedGrid` instead of `AnimatedList`:**
  1. `AnimatedList` becomes `AnimatedGrid`, and the key type becomes `GlobalKey<AnimatedGridState>`.
  2. A `gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2)` is added.
  3. `insertItem`, `removeItem` and `itemBuilder` keep the same signature, so the logic stays the same.
  4. The tile layout changes, because a cell is nearly square (for example a `Card` with a `Column` instead of a `ListTile`).

---

## Part 5: Custom, Lottie, Rive

- **Removing `super(repaint: progress)`:** the wave stops moving. It is painted once and never again. Changing `shouldRepaint` to `true` does not fix it, because `shouldRepaint` is only called when the widget is rebuilt with a new painter object. The animation does not rebuild the widget (there is no `AnimatedBuilder` above the `CustomPaint`), so `shouldRepaint` is never called.
- **`fr`, `ip`, `op` in my Lottie JSON:** `fr = <value>`, `ip = <value>`, `op = <value>`. Length in seconds = (op − ip) / fr = `<result>` s. `composition.duration` shows `<value>`, which matches (`<comment>`).
- **Something a Rive state machine can do that Lottie cannot:** react to inputs at runtime (a bool, a number or a trigger set from Flutter) and switch between states, so the animation is interactive. A Lottie file is only a timeline that plays forward, backward or to a given point.
- **When a `CustomPainter` beats a Lottie file:** the painter is only code (no file to ship, so it is smaller), it can use the app's theme colours, and it can draw from data (a progress ring, a chart, a value that changes), which a fixed exported file cannot.
- **T16 to T19:** `<short note on the ring, loading dots, Lottie like button and Rive input: what you built and which input name you used>`

### Asset sources and licences

| File | Source (URL) | Author | Licence |
|------|--------------|--------|---------|
| `assets/lottie/<name>.json` | `<LottieFiles URL>` | `<author>` | `<licence, for example Lottie Simple License>` |
| `assets/rive/<name>.riv` | `<Rive community URL>` | `<author>` | `<licence, for example CC BY 4.0>` |

---

## Checkpoint questions

**1. Trace one frame of the explicit demo.**
The screen refresh calls the engine's frame callback, and `SchedulerBinding` calls every active `Ticker`. The `Ticker` is created by `SingleTickerProviderStateMixin` in `_ExplicitDemoState` (`lib/demos/explicit_demo.dart`) when `vsync: this` is passed. The ticker calls the `AnimationController` (`_controller`, same file), which computes its new linear value from the elapsed time and notifies its listeners. The `CurvedAnimation` (`_turns`, same file) applies `Curves.easeInOut` to that value. `RotationTransition` (created in `build` of the same file) listens to `_turns`, so it marks itself dirty and rebuilds. It builds a `Transform` widget with the new angle. The `RenderTransform` render object (created by the framework from that widget) is updated and repaints, so the logo appears rotated on the next frame.

**2. Implicit or explicit.**
Implicit: `ImplicitDemo` (`AnimatedContainer`, `AnimatedOpacity`). It fits because I only move between two states with one tap and need no control over the animation. Explicit: `ExplicitDemo` (`AnimationController`). It fits because I need forward, reverse, repeat, stop and scrubbing. I would switch from implicit to explicit when I need to repeat or reverse on demand, stop or scrub, run several animations from one clock (staggered), react to the status, or use a simulation.

**3. Tween and Curve.**
A Tween decides which values are produced (begin to end, for example 100 to 200 or orange to teal). A Curve decides how fast the animation gets there (the shape of the progress over time). For `Tween<double>(begin: 100, end: 200)` at half the duration, `Curves.linear` gives 150. `Curves.easeIn` gives a smaller value (about 131), because it starts slowly.

**4. Hero and AnimatedList.**
A Hero needs a Hero with the same tag on the old route and on the new route (and the tag must be unique within each route). Without a partner there is no flight, just a normal page change. With duplicate tags in one route, Flutter throws a "multiple heroes share the same tag" error. `AnimatedList` needs a `GlobalKey<AnimatedListState>` and an `insertItem` or `removeItem` call with the same index for every change of the data. Without the key and the calls it does not animate and keeps its old item count, so the list shows the wrong item or throws a range error.

**5. Dispose and vsync.**
A controller owns a ticker. If it is not disposed, the ticker keeps running after the State is gone, which gives the error "disposed with an active Ticker" in debug and a leak in release. The `vsync` argument is required because it ties the ticker to the screen refresh and to this widget: the ticker is muted while the screen is not visible (no wasted battery) and it is stopped with the State. Without `vsync`, an animation would keep producing frames for a screen nobody can see.