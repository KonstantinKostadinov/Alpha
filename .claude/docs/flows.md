# Flows designed in the app

These screens were missing from the design file and were designed directly in SwiftUI, after Apple's guidelines and the MVP plan. They are not based on research of other apps.

## 1. After a training (coach)

Goal: note and advice sent in under a minute, right after the session.

1. **Calendar.** A finished training without a note has a yellow bar and "Чака бележка". Tap it.
2. **Training.** Summary, player, plan. Main action: "Напиши бележка и съвети". Upcoming trainings have edit and "Отмени тренировката" here instead.
3. **After the training (sheet).** Note, advice, due date, notify switch. The due date starts at the next training with this player. Saving needs a note or at least one piece of advice. Closing with unsaved text asks first.
4. Back on **Training**, now "Проведена", with the note and advice. The pencil edits them.

## 2. My log (player)

1. **Training** that is done and has no log: "Добави запис" in the section "Моят запис".
2. **How it went (sheet).** Stars and text. Coaches always see it, only solo sessions can be private.
3. The "…" menu edits or deletes the log. Deleting asks first.

## 2b. Diary (player)

Goal: the player finds any past session and sees how often and how well they train.

1. **Diary**, its own tab. Three numbers for the last 30 days: sessions, hours, average rating. They follow the filters.
2. Filters: all, with coach, solo, and sport when there are two.
3. Sessions by month, newest first. A coached session without a log shows "Добави запис".
4. A tap opens the training, or the form of a solo session, with "Изтрий тренировката" at the bottom.
5. "+" logs a solo session. After saving, the app shows the diary, so the player sees where it went.

Empty diary: explanation and "Запиши тренировка". Nothing for a filter: advice to change it.

## 3. Calendar block (coach)

1. **Calendar**, "+": "Тренировка" or "Блок".
2. **Block (sheet).** Kind, all day, start, end, note. Moving the start keeps the length. A block can span days.
3. **Booked trainings in that time** are listed in the sheet. "Отмени тренировките" is off at first; when on, it cancels all of them and offers a message to the players. Only trainings that have not started. They don't come back when the block is deleted.
4. Tapping a block opens **its own screen**, like a training: pencil to edit, "Изтрий блока" at the bottom. A swipe on the row deletes it too.

In the calendar a dot means a training, also with a player filter. A date is red only when one block takes the whole day.

## 4. Forgotten password

1. **Email**, filled in from the sign-in form. The text never says whether an account exists.
2. **Code**, 6 digits, offered by the keyboard from Mail. Wrong code: error under the field. "Изпрати отново" after 30 seconds.
3. **New password**, twice, same rules as registration. Then the user is signed in.

Going back keeps what was typed. A code was chosen over a link because it needs no web page and works on any device.

## 5. Notifications (player)

1. The bell on **Home** shows the number of unread.
2. **Notifications:** "Нови" and "По-рано". A tap marks it read and opens the training, the advice or the coach. Swipe deletes. Empty state when there are none.

Ask for push permission after the first coach is linked, never at launch.

## 5b. Request to a coach (player)

1. **Coach's profile:** "Изпрати заявка".
2. **Request (sheet).** Optional message, up to 300 characters.
3. The coach sees it in **Players**, above "Приеми" and "Откажи".

## 5c. Advice by deadline (player)

Open advice has a section per deadline, the closest first. Today, tomorrow and overdue: red. In 2 days: yellow. Later: plain header.

## 6. Profile

- **Phone:** required for coaches, also at sign-up, optional for players. Only connected people see it: on the coach's profile for their players, on the player's progress for their coaches. Never in search or on a request.
- **Name:** asked at email sign-up. Apple and Google give it, so it isn't asked again after them.
- **City:** asked at every sign-up, required for coaches, optional for players. A player's city is the city filter in "Треньори", without one there is no city filter. Players change it in Edit profile, coaches in Public profile.
- **Edit profile (sheet),** both roles: photo, name, phone, and city for players. The photo picker is the system one and needs no permission. The email is read-only.
- **Public profile (sheet),** coach: city, and optionally club, specialties, bio up to 300 characters. Opens from the pencil on the coach's own public profile.
- **Language:** the row in Settings and the globe on the welcome screen open the app's page in iOS Settings. iOS restarts the app in the new language.
- **Terms and Privacy:** a sheet. The legal text has to come from a lawyer.
