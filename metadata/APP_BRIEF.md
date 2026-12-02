<!-- gf-brief source=f19a36b9b4db05db27699fa52aaabb778891e2d4017e739584e85676d373a338 written=2026-12-02T23:57:32+03:00 -->
# SweetFocus

## What it is

SweetFocus is a focus timer and task list for people who want to work or study in timed intervals with optional breaks. Each completed focus session grows one fruit, and the app records sessions so users can review their time and progress by day or week.

## Launch and onboarding

1. A dark launch screen shows “SweetFocus” with no controls.
2. On first launch, a three-page illustrated welcome opens. Each page shows “SweetFocus” and “Skip”. “Skip” opens “Timer” immediately.
   - “Start with a bud” — “Choose a task, then start a focus interval on your garden branch.” Tap “Continue” to advance.
   - “Grow a fruit” — “Finish the interval to harvest its fruit. Tap the fruit to revisit the session.” Tap “Continue” to advance.
   - “Make time to focus” — “Your first branch is ready. Start when you’re ready, or choose a task first.” Tap “Go to the garden” to open “Timer”.
3. Swipe left or right to move between pages, or tap a page dot. The dots are announced as “Page 1 of 3”, “Page 2 of 3” and “Page 3 of 3”. The back arrow on pages two and three is announced as “Back”. Swiping forward from the last page also opens “Timer”.
4. Later cold launches go from the brand screen straight to “Timer” after the welcome has been completed or skipped. The fresh timer opens in “Apple Orchard” with “Focus session”, “Ready when you are” and “25:00”.

## Screens

Labels below use US English unless a regional variant is identified. Icon-only controls are identified by their accessibility labels. The four tabs are “Timer”, “Tasks”, “Garden” and “Week”.

### “Timer”

- Shows “SweetFocus”, the current garden name, an illustrated branch, a countdown and progress bar. The phase reads “Focus session” or “Break”. The state reads “Ready when you are”, “One thing at a time” while running, or “Paused”. The countdown is announced with “Remaining” followed by the duration.
- “Start focusing” starts the focus countdown. “Pause” freezes it and “Resume” continues it. When the branch shows a bud, tapping it performs the same action as the main timer button. Its accessibility label starts with “Focus branch · ” followed by the current action.
- A completed focus interval adds one fruit automatically, shows “A little focus, a fresh fruit.” and makes a break available. Tap “Start break” to time the break or “Skip break” to return to a ready focus timer. A completed break shows “Refreshed. Ready for the next session.” and brings back “Start focusing”. Starting another focus session is manual.
- While a timer is running or paused, “Discard session” opens “Discard this session?” with “Discard session” and “Cancel”. For focus, the message is “Elapsed focus time will appear in history as an interrupted session.” For a break, it is “End this break and return to focus.”
- When the branch shows a fruit, tap it to open that fruit’s “Focus session” record. The fruit is announced as “View your fruit · ” followed by the task name or “Focus session”.
- The leaf button, announced as “Choose a garden”, opens the garden gallery. “Focus rituals” opens the preset list. An assigned ritual’s name and cue appear below the controls.
- “CURRENT TASK” shows the assigned task name or “A clear mind. An open page.” “Choose a task” switches to “Tasks”. The timer also shows counts such as “0 fruits today” and “0 days in a row”.
- The sliders button, announced as “Settings”, opens “Settings”.

### “Tasks”

- Shows “Choose one task for your next session. Completing a task is separate from completing a focus session.” Each row shows the task name and its “Task type”. Completed task names are struck through.
- “Add task” opens the “Add task” editor. Swipe a row to reveal “Edit”, which opens “Edit task”, and “Delete”, which removes the row and clears its selection if it was selected.
- The editor contains “What would you like to focus on?” and a “Task type” picker with “Writing”, “Study”, “Creative”, “Planning”, “Admin” and “Other”. New tasks default to “Other”. “Save” trims leading and trailing whitespace, saves the task and closes the editor. “Cancel” closes the editor. The name is limited to 200 characters.
- Tap the row’s circle to mark a task complete or reopen it. The icon is announced as “Complete” or “Reopen” followed by the task name. The selection icon is announced as “Select for focus” followed by the task name. It selects one unfinished task for the next session, and tapping the selected icon again clears the selection. Completing the selected task also clears the selection.
- The empty list shows “One thing worth doing.” and “Add a task, then give it your attention.”

### “Garden”

- Shows an illustrated garden, its name and “Choose a garden”, which opens the gallery. “Day” selects today or a past date. “Show fruits from” filters the fruit collection and its totals by “All gardens” or a named garden.
- The selected day shows fruit and focus-minute totals, such as “0 fruits collected” and “0 focus minutes”. The newest matching fruit is on the branch and additional fruits appear in rows below it. Tap a fruit or row to open its “Focus session” record. The branch fruit is announced as “View your fruit · ” followed by the task name or “Focus session”.
- “Session history” appears when the chosen day has records. It shows completed and interrupted focus sessions, newest first, across all gardens even while the fruit collection is filtered. Each row shows the task name or “Focus session”, the status “Completed” or “Interrupted”, time and duration information. Tap the row to open the record.
- When the selected day and garden filter contain no completed fruit, the collection shows “Your basket is ready.” and “Completed focus sessions appear here, one fruit at a time.”
- The sliders button, announced as “Settings”, opens “Settings”.

### “Focus session”

- A record opened from “Timer” or “Garden”. It shows a fruit for a completed session or a stop icon for an interrupted session, the task name or “Focus session”, date and time, and “Completed” or “Interrupted”.
- It displays “Task type” and “Garden” when available, plus any associated ritual and program names. “Planned” shows the configured duration and “Actual” shows the recorded time.
- The native navigation back control returns to the originating screen. The sliders button, announced as “Settings”, opens “Settings”.

### “Week”

- The arrow buttons are announced as “Previous week” and “Next week”. They move the displayed date range by one week. “A week of focus” shows a seven-day “Focus minutes” chart with today highlighted. Tap a day by its localized weekday label to open “Garden” on that date with “All gardens” selected. A day’s accessibility label is its full localized date and its value is the focus-minute count.
- The summary shows “Fruit this week”, “Focus minutes”, “Day streak” and “Best streak in days”. The fruit and minute totals follow the displayed week. The current and best streaks describe overall history.
- “Planned and actual by task type” compares “Planned” and “Actual” time for recorded categories, including “No task” for sessions without a task. “Intervals completed by day” shows counts such as “1 of 2” for days with records. Both completed and interrupted records contribute to the comparison. The chart and weekly fruit and minute totals count completed focus only. With no records, the comparison reads “Weekly comparisons appear after your first session.”
- In the current week, “Three-session challenge” shows “Finish three focus intervals this week across your chosen days.” Open “Choose days” and switch on the desired weekdays. Progress reads, for example, “0 of 3” and counts completed focus intervals on those weekdays in the current week.
- Also in the current week, “Weekly programs” offers “Choose a program”. It opens the program library. Once selected, the program’s name, cue and completion count appear here. Only completed intervals started under that program count toward its goal for the current week.
- The explanation reads “The chart counts completed focus minutes. Tap a day to see its session history.” “Export focus history” opens the system share sheet with the full session history as text and the preview title “SweetFocus – Focus history”.
- The sliders button, announced as “Settings”, opens “Settings”.

### “Choose a garden”

- An illustrated gallery with a checkmark on the selected garden. Tap “Apple Orchard”, “Citrus Terrace”, “Pear Court”, “Strawberry Beds”, “Lemon Walk”, “Grape Arbor”, “Peach Grove”, “Cherry Alley”, “Mango Courtyard”, “Melon Patch”, “Kiwi Trellis” or “Pineapple Glade” to select it for future sessions, set the fruit filter in “Garden” to that garden and close the gallery. “Done” closes the gallery.

### “Focus rituals”

- Each row is a preset with a title, an instruction and durations prefixed by “Focus session · ” and “Break · ”. Tap a row to apply both durations, clear any selected weekly program and return to “Timer”. “Done” closes the list.
- The choices below show focus and break minutes in that order.

| Choices | Choices | Choices |
|---|---|---|
| “Clear Start” 5/1 | “Admin Sweep” 17/4 | “First Draft” 30/6 |
| “Quick Replies” 6/2 | “Practice Set” 18/4 | “Build an Example” 32/6 |
| “Open Page” 7/2 | “Frame the Problem” 19/4 | “Trace a Problem” 34/7 |
| “Priority Sort” 8/2 | “Revision Pass” 20/4 | “Deep Reading” 36/7 |
| “Reading Scan” 9/2 | “Compare Concepts” 21/4 | “Design Pass” 38/8 |
| “Desk Reset” 10/2 | “Clean a Sample” 22/5 | “Analysis Block” 40/8 |
| “Two Sketches” 11/3 | “Source Check” 23/5 | “Long Draft” 42/8 |
| “Distill Notes” 12/3 | “Small Prototype” 24/5 | “Focused Build” 45/9 |
| “Task Breakdown” 13/3 | “Classic Focus” 25/5 | “Case Study” 48/10 |
| “Recall Pass” 14/3 | “Sort Feedback” 26/5 | “Deep Work” 50/10 |
| “One Section” 15/3 | “Chapter Map” 27/5 | “Review Cycle” 55/10 |
| “Rough Diagram” 16/3 | “Plan Tomorrow” 28/6 | “Long Form” 60/12 |

### “Weekly programs”

- Each row shows a title, an instruction, its preset focus and break durations and a line such as “Weekly goal · 3 sessions”. Tap a row to apply the program and its durations and return to “Week”. “Done” closes the list.
- Three-session choices are “A Gentle Start”, “Early Window”, “Lunch Window”, “Late Window”, “Quiet Inbox”, “Draft in Order”, “Proof Notes”, “Long Document”, “Slow Reading”, “Teach It Back”, “Find the Difference”, “Study Map”, “Learn from Errors”, “Take Stock”, “Define Success”, “Tools Ready”, “One Constraint”, “Quick Prototypes”, “Feedback Week”, “Testable Work”, “Clean Inputs”, “Evidence Week”, “Case Comparison”, “Revisit a Decision”, “Protected Block”, “One Deliverable”, “Review Before Sending”, “Better Breaks”, “Hard Thing First”, “Restart Notes”, “Clean Handoff”, “End of Week Review”, “A Lighter Week” and “Keep What Worked”.
- Four-session choices are “Close Open Loops”, “Draft Starts”, “Tidy Language”, “Read for Questions”, “Learn by Doing”, “Remember Tomorrow”, “Draw Relationships”, “Reduce Scope”, “Tomorrow Ready”, “Fewer Switches”, “Fresh Ideas”, “Fix a Snag”, “Compare Workdays”, “Attention Audit” and “Steady Progress”.
- Five-session choices are “Finish the Pages”, “Repeat the Checkpoint” and “Small Finishes”.

### “Settings”

- “Your rhythm” has “Focus session” and “Break” steppers. Use the minus and plus controls to set 1–120 focus minutes and 1–60 break minutes. The defaults are 25 and 5 minutes. Changing either duration clears the selected ritual and program. The section reads “Adjust durations between sessions. Breaks start manually and never add fruit.”
- “Gentle reminders” reads “Allow notifications for session endings and optional reminders. Everything is scheduled on this device, without a server.” “Allow notifications” requests system permission. “Open system settings” opens the app’s settings in iOS.
- “Daily focus reminder” toggles a daily notification. “Reminder time” sets its time, initially 9:00 a.m. “Productive day reminder” toggles an evening prompt for days without completed focus. “Evening reminder” changes the hour, initially 7:00 p.m. Both switches start off. The section reads “Evening reminders are prepared for the next seven days and refreshed when you open the app. Today’s reminder is removed after your first fruit.”
- Notification status reads “Notifications have not been requested.”, “Notifications are available.”, “Notifications are off. You can enable them in system settings.” or “Could not schedule a reminder. Try again.”
- “Export file” opens the system file picker to save a transferable session-history file. “Import file” opens the system picker to select a SweetFocus history export. It merges completed and interrupted records and skips records already present. The controls report “File imported”, “The file couldn’t be exported. Try again.” or “The file couldn’t be imported. Choose a valid SweetFocus history file.”
- “Privacy” reads “SweetFocus has no advertising, purchases, tracking or analytics. Your tasks and focus history are stored locally. Choose a file to open, or send a copy directly to someone. Changes stay on this device until you share again. No data is sent to the developer.” It also reads “Live Activities show the current countdown and selected task on your Lock Screen. You can disable them in system settings.” The version line is “SweetFocus · 1.2.3 (284)”.
- “Done” closes “Settings”. The sheet can also be dragged down to dismiss it.

### Widgets and Live Activities

- The “SweetFocus” widget is available in Home Screen and Lock Screen sizes. Its gallery description is “Your session countdown, daily basket and weekly focus, available offline.” Depending on size, it shows the countdown, “Open to begin”, “Start break”, “Focus session”, “Break”, “Fruit today”, “A little progress, every day.”, “A week of focus” or “Day streak”, alongside the relevant counts. Tap it to open “Timer”.
- When Live Activities are enabled, a running or paused timer can appear on the Lock Screen and on Dynamic Island on supported iPhones. It shows the countdown and, where space allows, “Focus session” or “Break” and the selected task. A finished or expired activity can show “Session complete” with a checkmark. Tap the activity to open “Timer”.

## Features

- “Focus session” and “Break” countdowns with “Pause”, “Resume”, “Skip break” and “Discard session”.
- “Tasks” with one selected task per session, six task types and separate task completion.
- “Choose a garden” with 12 illustrated gardens and one automatic fruit per completed focus interval.
- “Session history” with date and garden browsing, “Completed” and “Interrupted” records, and “Planned” and “Actual” time.
- “Week” with daily completed focus minutes, day drill-down, current and best streaks, time by task type and daily completion counts.
- “Focus rituals” with 36 presets, “Weekly programs” with 52 plans and a “Three-session challenge” with selectable weekdays.
- “Gentle reminders” for timer endings, an optional “Daily focus reminder” and an optional “Productive day reminder”.
- “Export focus history” for sharing, plus “Export file” and “Import file” for transferring history offline.
- Home Screen and Lock Screen widgets and timer Live Activities.

## Behaviours that can look like bugs

- “Go to the garden” opens “Timer”. The welcome wording suggests choosing a task first, and “Start focusing” also works with “A clear mind. An open page.”
- “Save” is disabled for an empty or whitespace-only name. Enter a task name to enable it. “Select for focus” is disabled on completed rows. Tap “Reopen” on the row, then select it. A task change during a countdown applies to the next session. The current session keeps the task details captured at its start.
- During a running or paused interval, the “Timer” leaf button, “Focus rituals”, “Choose a program”, and both duration steppers are disabled. Finish the interval or use “Discard session” to enable them. “Choose a garden” is still available from “Garden”. The current timer keeps the garden it started with.
- After finishing focus, the timer waits for “Start break” or “Skip break”. Tapping the fruit opens the record. After finishing a break, the timer waits for “Start focusing”. Breaks add zero fruit and zero focus history records.
- “Discard session” during focus preserves elapsed time as “Interrupted” and returns to a ready focus timer. Finish a full focus interval to earn fruit. Discarding a break returns to focus without a history entry.
- An empty “Tasks” list shows “One thing worth doing.” Use “Add task”. “Your basket is ready.” can also appear on a date with interrupted records only, or when the garden filter excludes the day’s fruit. Complete a focus interval, pick another “Day”, or switch to “All gardens”. Changing the fruit filter still leaves the full day’s “Session history” visible.
- “Next week” is disabled when already on the current week, and future days in the chart cannot be tapped. “Three-session challenge” and “Weekly programs” appear on the current week only. The challenge starts with zero weekdays selected. Open “Choose days” to select weekdays, then complete intervals on those days. The counts recalculate by week, while weekday and program selections persist. A ritual selection or manual duration change clears the program selection.
- “Day streak” counts consecutive days with at least one completed focus session. If today has zero, it can still show the streak ending yesterday. “Best streak in days” is the historical maximum.
- With notifications off, the reminder controls still accept changes. Tap “Allow notifications” or “Open system settings” to enable delivery. If “Could not schedule a reminder. Try again.” appears, reopen the app or change a reminder setting to retry scheduling.
- If “Storage needs attention” appears, the alert reads “Your latest changes could not be saved. Please check available device storage.” Tap “OK” to dismiss it.

## Starter content and resume

A fresh installation starts with zero tasks, fruits and session records. Built-in content consists of the 12 gardens, 36 focus rituals and 52 weekly programs. “Apple Orchard” is selected by default, with a 25-minute “Focus session” and a 5-minute “Break”.

A running timer continues counting down while the app is closed and is reconciled when the app is reopened. If its end time passed, the app moves to the appropriate next phase and records a completed focus session when applicable. A paused timer keeps its remaining time across launches and can be continued with “Resume”. Saved tasks, selections, settings and history persist. An unsaved task editor draft is lost on a cold relaunch.

## Permissions

Notifications are the only permission the app requests. The system prompt is triggered by “Allow notifications” under “Settings” → “Gentle reminders” while permission is undecided. The request covers alerts, sounds and badges. There is no custom usage-description string for this prompt. The app’s explanation is “Allow notifications for session endings and optional reminders. Everything is scheduled on this device, without a server.”

With permission, the app can show these title and body pairs:

- “A fruit for your focus” — “Your focus session is complete. Open your basket and take a break.”
- “Break complete” — “Ready for a fresh session? Start when it suits you.”
- “Make room for focus” — “One task. One session. Your basket is waiting.”
- “A small moment for today” — “A focus session can make today a productive day.”

Live Activities follow the system’s setting for the app. The timer works when they are disabled.

## Absent

- Absent are login or accounts, in-app purchase, ads, analytics, an account deletion flow and an App Tracking Transparency prompt.
- User-generated content is limited to private task names and the session records generated from use. There is no public posting or in-app community. Users can share their own history through the system share sheet or a file export.

## Data and support

Tasks, timer state, preferences and focus history are stored on the device. Core features work offline. There is no automatic cloud sync or developer data transfer. “Export focus history” shares the full focus record as text through the system share sheet. “Export file” and “Import file” transfer session history, including task names recorded with sessions. They do not transfer the task list, active timer or preferences. The app has no on-screen contact or support control.

## Scanning and health

None.

## Platform

- Minimum iOS version is 17.4. The app supports iPhone and iPad. iPhone supports portrait and both landscape orientations. iPad also supports upside-down portrait.
- The app name is “SweetFocus” in every supported localization. The interface follows the first supported language in the device’s language preferences. It uses regional date, time and number formatting, and the device calendar for week boundaries. If no preferred language is supported, it falls back to US English. There is no in-app region selector or region-based feature switch.
- Supported localizations cover US, UK, Canadian and Australian English, Canadian and France French, German, Italian, Dutch, Japanese, Korean, Swedish, Danish, Norwegian Bokmål, Finnish and Brazilian Portuguese. UK English shows “Weekly programmes” and “Choose a programme”. UK and Australian English show “Distil Notes”.

## Category

Productivity.
