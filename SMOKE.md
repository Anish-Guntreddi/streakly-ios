# Streakly — Manual Smoke Checklist

Run on iPhone 17 Pro simulator (iOS 26.2), fresh install for step 1.

## 1. First launch & seed data
- [ ] Launches to Today tab: 5 habits (Meditate, Read 20 minutes, Workout, Journal,
      Drink water), "3 of 5 done today" header, flame streak badges.
- [ ] Stats tab: streak bar chart + weekly completion chart populated.

## 2. Complete habit → streak updates
- [ ] Tap Meditate's circle: spring/bounce animation, haptic, row shows done,
      header becomes 4 of 5.
- [ ] Open Meditate detail: Current Streak increased; today's heatmap cell filled.
- [ ] Un-toggle: streak reverts.

## 3. Heatmap & grace rules
- [ ] Workout detail (grace day enabled): every-other-day history still shows a
      long current streak.
- [ ] Heatmap shows ~16 weeks, scrolled to the most recent week.

## 4. Daily review
- [ ] Review tab walks habit cards with slide transitions; Done marks completion;
      Skip advances; summary screen shows N of 5 done.

## 5. Reminders
- [ ] Edit "Read 20 minutes": reminder is on (9:00 PM). Change time, save.
- [ ] Settings tab: notification status "Authorized" after allowing permission.

## 6. Widgets (the headline feature)
- [ ] Home screen → add widget → Streakly "Today's Habits": small + medium render
      in the gallery.
- [ ] Medium widget: tapping a habit's circle completes it WITHOUT opening the app
      (App Intent); flame/count update in place.
- [ ] App reflects the widget-made completion after foregrounding.
- [ ] Lock screen → customize → add Streakly accessory widgets (circular gauge +
      rectangular "Next:") and verify they render.

## Known limitations
- Habits are daily-cadence only (complex schedules out of v1 scope).
- Widget shows up to 4 habits (medium) / 1 (small).
