# Changelog

## 2.1 (2026-12-27)

**Message list and reader**

- Attachments sit right below the message header instead of at the bottom of the message. Click the attachment bar to show or hide the list; the expand arrow is gone. The expanded list has the same background as the header, takes at most an eighth of the reader (Thunderbird allows a quarter) and scrolls; it can no longer be resized by dragging. To have the list open by default, right-click the attachment bar and tick "Initially Show Attachment Pane" (Thunderbird's own setting).
- Dark themes: the mail surface is a touch darker (#18181b), the colour Thunderbird's dark message mode uses for the message itself, so the message no longer sits on a slightly different shade from the header and the list.
- Dark themes: unread messages no longer look highlighted, in card and table view. They are bold, with the unread dot, on the same background as read ones, and unread cards lose their drop shadow (in light themes too).

**All themes**

- No lines between the panes (folder pane, message list, reader, Today Pane; address book; calendar and tasks) in Clean Light, Dark and Auto either, as in the Mono themes. The colour change between the panes sets them apart. Hovering or dragging a divider still highlights it.

**Compose window**

- Attachments sit right below the address and subject fields, above the formatting bar and the message, instead of at the bottom. The list takes at most about an eighth of the window and scrolls; it can no longer be resized by dragging. The expand arrow is gone here too; click the attachment bar to show or hide the list.
- Toolbar: Attach and add-on buttons (a Nextcloud share, for example) sit right after Spelling, Save and Contacts instead of at the far right.
- The formatting bar (paragraph style, font, bold, …) sits close above the message it formats, with a gap between it and the fields or attachments above.

## 2.0 (2026-12-25)

First release of bdietermann's fork of Tamás Baka's Clean themes. Made and tested with Thunderbird 162 on Windows; Linux and macOS are untested.

**Install and updates**

- New theme ids (`…@bdietermann.clean-themes`): the themes install next to the original Clean themes instead of replacing them. Install a 2.x release by hand once and remove the originals; later versions arrive on their own from this repository's GitHub releases.
- New version numbers: a new major version after the original 1.x. Releases are numbered `2.0.1`, `2.0.2`, …; this changelog lists minor versions (2.0, 2.1, …), each covering all its releases.

**New themes**

- Clean Mono Extreme Light, Dark and Auto: one surface from edge to edge, window header and spaces bar included. The active tab is a tinted pill, the only tint in the window chrome.
- Clean Mono Light, Dark and Auto now keep the tinted window header and spaces bar of Clean Light and Dark; only the panes below are one surface.

**Accent colour**

- The accent follows Thunderbird's own setting (Settings > Appearance > Accent colour) instead of always the system colour. The default, following the system, looks as before.
- Account icons in the folder pane use the accent, or the colour set for the account in Account Settings.

**Window header and tabs**

- The menu bar (File, Edit, …) sits on the same row as the search toolbar, to its left, instead of on a row of its own. The search field is narrower, a quarter of the window width.
- Menus are highlighted like toolbar buttons. With the spaces bar hidden, the Spaces button sits before File.
- The menu bar no longer moves when the spaces bar is collapsed.
- The active tab's title is bold. Tab icons are outlines without the tinted fill.
- A tab's close button (×) appears only while the pointer is over the tab.

**Spaces bar**

- Transparent in every theme, so it takes the colour of what lies behind it.
- The spaces (Mail, Address Book, Calendar, …) sit at the bottom of the bar.
- Icons in the spaces bar and in the spaces menu are outlines without the tinted fill.

**Folder pane**

- No folder icons; account icons stay. Account names are bold, with a gap between accounts.
- Unread and total counts are the same size as folder names.
- The new-mail star sits left of the folder name, where the expand arrow is, instead of covering its first letters. Adjusted spacing between the arrow and the name.

**Message list and reader**

- Clean Light, Dark and Auto have thin divider lines between the folder pane and the message list, and between the message list and the reader in the three-column layout. The Mono themes have none.
- Card view: no lines between messages; spacing alone separates them. The attachment, tag and star icons at the bottom right sit a little higher.
- The column header row above the message list has no background of its own.
- Message header buttons (Reply, Forward, Archive, Junk, Delete, More) are icons only, without outline or tinted fill; the tooltip still names each one. More space between the buttons and the sender.

**Calendar, tasks and Today pane**

- The headers of the calendar views and the task list have no background of their own.
- The events section of the Today pane has no lines between its parts, and the current-date box has no gray tint. The New Event button is centred. The Mono themes add space at the pane's left and right edges.
- Task list: no lines above and below the column headers, which are bold.

## 1.1.7 (2026-10-30)

- Automatic updates: the themes now update themselves like any other add-on. Thunderbird checks once a day, or right away with Check for Updates in the Add-ons and Themes gear menu. Install 1.1.7 by hand once; later versions arrive on their own. The look is unchanged.

## 1.1.6 (2026-10-30)

- Compose window on macOS: the toolbar slid up into the title bar, so the buttons overlapped the window title and the traffic lights. It now sits below the title again. Other systems are unchanged.

## 1.1.5 (2026-10-28)

- Compose window: restyled to match the main window. Only the toolbar is tinted, with a filled accent Send button and accent icons. The From, To and Subject fields are borderless rows divided by thin lines, addresses are soft pills without the unknown-contact dot, and Cc/Bcc sit at the end of the From row. The formatting bar has accent icons, and the message body is a rounded, framed card with space around it. Attachments are pills, and the contacts sidebar uses the window tint with pill-shaped To/Cc/Bcc buttons. The menu bar stays visible. Thanks to u/oslogrolls for the idea.
- Reminder window: reminders sit on the page colour as rows with a soft hover, the selected one is a pill, and the Snooze and Dismiss buttons are pills.

## 1.1.4 (2026-10-22)

- Conversations stylesheet: the notification bars (blocked remote content, junk, outbox, calendar invitations) get a faint accent tint, rounded corners and pill-shaped buttons instead of the add-on's cyan. The scam and OpenPGP warnings are a soft red tint instead of a solid red bar. The themes themselves are unchanged.

## 1.1.3 (2026-10-22)

- Window buttons on Linux: hovering minimise or maximise filled the button with the text colour and hid the icon on KDE. They now get a light tint instead. Close keeps its own hover colour.
- Dialog windows on macOS: the title bar of dialogs such as folder properties showed the window behind it, and the reminder window was see-through. Their background is now painted.

## 1.1.2 (2026-10-13)

- Tabs: the selected tab carries an empty `selected` attribute, so the tab rules now check that it is present instead of looking for `selected="true"`. The active tab gets the content colour, hovering it no longer tints it, and in the Mono themes only inactive tabs are gray. Thanks to u/KenzieDamage.

## 1.1.1 (2026-10-13)

- All themes and the Conversations stylesheet use the system accent colour instead of Betterbird's blue. Icons and accent-coloured text are lightened in dark mode so a dark accent stays readable. Thanks to u/KenzieDamage.
- The status bar is painted in every theme. In the Auto themes it could show the desktop through it. Thanks to u/KenzieDamage.

## 1.1.0 (2026-10-13)

- New themes: Clean Auto and Clean Mono Auto, which follow the system's light or dark setting.

## 1.0.0 (2026-10-08)

- First release: Clean Light, Clean Dark, Clean Mono Light and Clean Mono Dark, and the Conversations stylesheet.
