# Dear Data 100 – My Daily Steps

A Processing sketch that shows my daily step count, taken from Apple Health on my iPhone.

- **Data:** `data/data.csv`, one row per day (`date,value`), oldest first.
- **Code:** each row becomes a `Day` object (the `Day` tab). The object stores the date and step count and draws itself.
- **Encoding:** dot size shows steps, colour shows the day of the week, and a ring means I hit 10,000 steps that day.
- **Views:** press SPACE to switch between a sunflower spiral (time grows outwards from the centre) and a calendar grid (one row per week). Press R to replay the days appearing in order. Hover over a dot to see the details for that day.

## Log
- 2026-11-04: first sketch and 30 days of data (5 Oct – 3 Nov)
- 2026-12-09: rebuilt around a `Day` class, added calendar view, goal rings and replay animation
