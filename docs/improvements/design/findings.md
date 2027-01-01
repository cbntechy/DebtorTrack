**2. Don't let the system navigation bar cover the bottom of scrollable lists**

the last item of scrollable lists gets obscured by the system navigation bar. Leave space as tall as that bar at the end of the list so the last item has a breathing room against the bar.

- Link: https://flutterpro.design/details/md/safe-area-replacement

**3. Match text selection to your app's colors**

`MaterialApp` applies default tinted colors for text selection in inputs. Match them to your brand colors instead.

- Link: https://flutterpro.design/details/md/selection-color

**6. Never show "null" on screen**

when a string field comes back `null` or empty from the API and gets displayed directly, the user sees the word "null" or a blank spot on screen. A bad experience, and something they should never see. Instead, gate those values to show "-" or "N/A".

- Link: https://flutterpro.design/details/md/never-show-null

**8. Format numbers for user's locale**

a raw `1234567` is hard to read. Users expect numbers the way their region writes them: `1,234,567` in the US, `1.234.567` in Germany. Every count, price and big number should be displayed that way.

- Link: https://flutterpro.design/details/md/format-numbers-for-humans

**11. Use tabular figures for changing numbers**

digits have different widths in most fonts, so a timer or counter jumps around as it changes. Tabular figures make every digit the same width: numbers stay still and line up.

- Link: https://flutterpro.design/details/md/tabular-figures

**13. Dismiss the keyboard when the user scrolls**

the user finishes typing and scrolls to see the rest, but the keyboard stays covering half the screen. Scrolling means they're done with the field, so close it for them.

- Link: https://flutterpro.design/details/md/dismiss-keyboard-on-scroll

**14. Show the app version in settings**

when a user reports a bug, the first question is which version they're on, and the app has no place to answer it.

- Link: https://flutterpro.design/details/md/show-app-version

**17. Format dates for user's locale**

`2016-06-24 14:44:00.000` is what `DateTime` prints, and no user should read a date like that. Show `24 July 2016, 14:44` instead, in the user's language.

- Link: https://flutterpro.design/details/md/format-date-times

**21. Unfocus the text field before opening a modal**

opening a modal while a text field is focused brings the keyboard back when the modal closes, even though the user was done typing. Unfocus before opening and it stays away.

- Link: https://flutterpro.design/details/md/unfocus-before-modal

**22. Show a friendly view when a widget breaks**

when a widget fails to build, users see an empty grey box in release. Show a friendly "Something went wrong" in the app's own colors instead.

- Link: https://flutterpro.design/details/md/friendly-error-view

**24. Give every text field the right keyboard action**

users should be able to fill a form and submit it with the keyboard's action key alone: it moves them to the next field, and on the last one, submits. No tapping each field by hand.

- Link: https://flutterpro.design/details/md/text-input-action

**26. Don't let amount fields go over the limit**

when a text field has an amount limit, letting the user type past it and then showing an error is needless friction. A field that simply never accepts more than the limit is better.

- Link: https://flutterpro.design/details/md/max-amount-formatter
